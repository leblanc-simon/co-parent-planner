<?php

declare(strict_types=1);

namespace App\Repository;

use App\Entity\RefreshToken;
use App\Entity\User;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;
use Symfony\Component\Clock\Clock;
use Symfony\Component\Uid\Uuid;

/**
 * @extends ServiceEntityRepository<RefreshToken>
 */
class RefreshTokenRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry)
    {
        parent::__construct($registry, RefreshToken::class);
    }

    public function findOneByHash(string $tokenHash): ?RefreshToken
    {
        return $this->findOneBy(['tokenHash' => $tokenHash]);
    }

    /**
     * Révocation atomique d'un jeton lors de sa rotation : `UPDATE … WHERE revoked_at IS NULL`.
     * Retourne false si une requête concurrente l'a déjà révoqué — c'est alors un rejeu (D3), que
     * la lecture préalable non verrouillée ne suffisait pas à détecter (revue 2026-12 M2).
     */
    public function claimForRotation(RefreshToken $token, string $replacedBy): bool
    {
        $affected = $this->createQueryBuilder('t')
            ->update()
            ->set('t.revokedAt', ':now')
            ->set('t.replacedBy', ':replacedBy')
            ->andWhere('t.id = :id')
            ->andWhere('t.revokedAt IS NULL')
            ->setParameter('now', Clock::get()->now())
            ->setParameter('replacedBy', $replacedBy)
            ->setParameter('id', $token->getId(), 'uuid')
            ->getQuery()
            ->execute();

        return 1 === $affected;
    }

    /** Une session (famille) est active tant qu'elle a un refresh token non révoqué et non expiré. */
    public function isSessionActive(Uuid $tokenFamilyId): bool
    {
        $found = $this->createQueryBuilder('t')
            ->select('1')
            ->andWhere('t.tokenFamilyId = :family')
            ->andWhere('t.revokedAt IS NULL')
            ->andWhere('t.expiresAt > :now')
            ->setParameter('family', $tokenFamilyId, 'uuid')
            ->setParameter('now', Clock::get()->now())
            ->setMaxResults(1)
            ->getQuery()
            ->getOneOrNullResult();

        return null !== $found;
    }

    /** Révoque toute la famille de tokens (détection de réutilisation — §3.3). */
    public function revokeFamily(Uuid $tokenFamilyId): void
    {
        $this->createQueryBuilder('t')
            ->update()
            ->set('t.revokedAt', ':now')
            ->andWhere('t.tokenFamilyId = :family')
            ->andWhere('t.revokedAt IS NULL')
            ->setParameter('now', Clock::get()->now())
            ->setParameter('family', $tokenFamilyId, 'uuid')
            ->getQuery()
            ->execute();
    }

    /** Révoque tous les refresh tokens d'un utilisateur (reset mot de passe, suppression). */
    public function revokeAllForUser(User $user): void
    {
        $this->createQueryBuilder('t')
            ->update()
            ->set('t.revokedAt', ':now')
            ->andWhere('t.user = :user')
            ->andWhere('t.revokedAt IS NULL')
            ->setParameter('now', Clock::get()->now())
            ->setParameter('user', $user)
            ->getQuery()
            ->execute();
    }
}
