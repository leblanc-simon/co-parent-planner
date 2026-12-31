<?php

declare(strict_types=1);

namespace App\Repository;

use App\Entity\HolidayProposalVersion;
use App\Entity\User;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;

/**
 * @extends ServiceEntityRepository<HolidayProposalVersion>
 */
class HolidayProposalVersionRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry)
    {
        parent::__construct($registry, HolidayProposalVersion::class);
    }

    /**
     * Versions envoyées par un utilisateur, toutes familles confondues (export RGPD).
     *
     * @return list<HolidayProposalVersion>
     */
    public function findByAuthorUser(User $user): array
    {
        /** @var list<HolidayProposalVersion> $result */
        $result = $this->createQueryBuilder('v')
            ->join('v.authorMembership', 'am')
            ->andWhere('am.user = :user')
            ->setParameter('user', $user)
            ->orderBy('v.sentAt', 'ASC')
            ->getQuery()->getResult();

        return $result;
    }
}
