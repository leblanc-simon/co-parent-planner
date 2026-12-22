<?php

declare(strict_types=1);

namespace App\Security\Auth;

use App\Entity\User;
use Lexik\Bundle\JWTAuthenticationBundle\Services\JWTTokenManagerInterface;
use Symfony\Component\Uid\Uuid;

/**
 * Émission des jetons d'une **session** : JWT d'accès + refresh token, liés par le claim `sid`.
 *
 * `sid` est l'identifiant de la famille de refresh tokens (§3.3). Chaque JWT d'accès le porte, et
 * {@see \App\EventSubscriber\SessionClaimListener} refuse tout JWT dont la famille n'a plus de refresh
 * token utilisable. Révoquer la famille (déconnexion, reset du mot de passe, rejeu détecté) coupe
 * donc aussi les JWT d'accès déjà émis — y compris la session web glissante, qui sans ce lien se
 * prolongeait indéfiniment à partir du seul JWT présenté (revue 2026-12 H1).
 */
final class SessionTokens
{
    /** Claim JWT portant l'identifiant de session (famille de refresh tokens). */
    public const string CLAIM = 'sid';

    /** Attribut de requête où l'écouteur dépose le `sid` du JWT authentifié. */
    public const string REQUEST_ATTRIBUTE = '_auth_sid';

    public function __construct(
        private readonly JWTTokenManagerInterface $jwtManager,
        private readonly RefreshTokenManager $refreshTokens,
    ) {
    }

    /**
     * Ouvre une nouvelle session (connexion) : nouvelle famille de refresh tokens. Persiste sans flush.
     *
     * @return array{access: string, refresh: string}
     */
    public function open(User $user): array
    {
        $sessionId = Uuid::v7();
        $refresh = $this->refreshTokens->issue($user, $sessionId);

        return ['access' => $this->access($user, $sessionId), 'refresh' => $refresh];
    }

    /** JWT d'accès rattaché à une session existante (rotation, session web glissante). */
    public function access(User $user, Uuid $sessionId): string
    {
        return $this->jwtManager->createFromPayload($user, [self::CLAIM => $sessionId->toRfc4122()]);
    }
}
