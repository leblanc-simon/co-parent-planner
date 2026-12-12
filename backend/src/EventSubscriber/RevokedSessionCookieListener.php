<?php

declare(strict_types=1);

namespace App\EventSubscriber;

use App\Repository\RefreshTokenRepository;
use App\Security\Auth\SessionTokens;
use Symfony\Component\EventDispatcher\Attribute\AsEventListener;
use Symfony\Component\HttpKernel\Event\RequestEvent;
use Symfony\Component\HttpKernel\KernelEvents;
use Symfony\Component\Uid\Uuid;

/**
 * Écarte, **avant le pare-feu**, un cookie `access_token` dont la session a été révoquée.
 *
 * Depuis que le JWT est rattaché à sa session ({@see SessionClaimListener}), un cookie peut être
 * encore dans son TTL mais ne plus authentifier (déconnexion ailleurs, reset du mot de passe). Le
 * laisser au pare-feu ferait échouer l'authentification : lexik répond alors 401 JSON sur **toute**
 * route, `/login` et la connexion comprises — le navigateur ne pourrait plus se reconnecter avant
 * l'expiration du cookie. Retiré ici, le visiteur est simplement anonyme (pages web redirigées vers
 * `/login`) et le cookie est effacé dans la réponse ({@see AuthCookieSubscriber}).
 *
 * Seul le cookie est concerné : un en-tête `Authorization` révoqué reste un 401 (le client mobile
 * tente alors un refresh, refusé, et se déconnecte). La charge utile est lue **sans** vérifier la
 * signature : on ne fait que retirer un cookie, ce qu'un jeton forgé ne peut pas exploiter.
 */
#[AsEventListener(event: KernelEvents::REQUEST, priority: 16)]
final class RevokedSessionCookieListener
{
    public const string STALE_ATTRIBUTE = '_auth_stale_cookie';
    private const string COOKIE = 'access_token';

    public function __construct(
        private readonly RefreshTokenRepository $refreshTokens,
    ) {
    }

    public function __invoke(RequestEvent $event): void
    {
        if (!$event->isMainRequest()) {
            return;
        }
        $request = $event->getRequest();
        $jwt = $request->cookies->get(self::COOKIE);
        if (!\is_string($jwt) || '' === $jwt || $request->headers->has('Authorization')) {
            return;
        }

        $sessionId = self::sessionIdOf($jwt);
        if (null !== $sessionId && $this->refreshTokens->isSessionActive($sessionId)) {
            return;
        }

        $request->cookies->remove(self::COOKIE);
        $request->attributes->set(self::STALE_ATTRIBUTE, true);
    }

    private static function sessionIdOf(string $jwt): ?Uuid
    {
        $parts = explode('.', $jwt);
        if (3 !== \count($parts)) {
            return null;
        }
        $json = base64_decode(strtr($parts[1], '-_', '+/'), true);
        $payload = false === $json ? null : json_decode($json, true);
        $sid = \is_array($payload) ? ($payload[SessionTokens::CLAIM] ?? null) : null;

        return \is_string($sid) && Uuid::isValid($sid) ? Uuid::fromString($sid) : null;
    }
}
