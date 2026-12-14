<?php

declare(strict_types=1);

namespace App\EventSubscriber;

use App\Repository\RefreshTokenRepository;
use App\Security\Auth\SessionTokens;
use Lexik\Bundle\JWTAuthenticationBundle\Event\JWTDecodedEvent;
use Lexik\Bundle\JWTAuthenticationBundle\Events;
use Symfony\Component\EventDispatcher\Attribute\AsEventListener;
use Symfony\Component\HttpFoundation\RequestStack;
use Symfony\Component\Uid\Uuid;

/**
 * Révocation effective des JWT d'accès : un JWT n'authentifie que si sa session (`sid`, famille
 * de refresh tokens) a encore un refresh token non révoqué et non expiré ({@see SessionTokens}).
 *
 * Sans ce contrôle, un JWT restait valide jusqu'à son `exp` quoi qu'il arrive aux refresh tokens,
 * et la session web glissante le ré-émettait sans fin : ni le reset du mot de passe ni la
 * déconnexion ne coupaient un navigateur resté connecté (revue 2026-12 H1). Un JWT sans `sid`
 * (émis avant ce correctif) est refusé : reconnexion unique.
 */
#[AsEventListener(event: Events::JWT_DECODED)]
final class SessionClaimListener
{
    public function __construct(
        private readonly RefreshTokenRepository $refreshTokens,
        private readonly RequestStack $requestStack,
    ) {
    }

    public function __invoke(JWTDecodedEvent $event): void
    {
        $sid = $event->getPayload()[SessionTokens::CLAIM] ?? null;
        if (!\is_string($sid) || !Uuid::isValid($sid)) {
            $event->markAsInvalid();

            return;
        }

        $sessionId = Uuid::fromString($sid);
        if (!$this->refreshTokens->isSessionActive($sessionId)) {
            $event->markAsInvalid();

            return;
        }

        $this->requestStack->getCurrentRequest()?->attributes->set(SessionTokens::REQUEST_ATTRIBUTE, $sessionId);
    }
}
