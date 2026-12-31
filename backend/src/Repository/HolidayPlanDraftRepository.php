<?php

declare(strict_types=1);

namespace App\Repository;

use App\Entity\Family;
use App\Entity\HolidayPlanDraft;
use App\Entity\Membership;
use App\Entity\SchoolHoliday;
use App\Entity\User;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;

/**
 * @extends ServiceEntityRepository<HolidayPlanDraft>
 */
class HolidayPlanDraftRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry)
    {
        parent::__construct($registry, HolidayPlanDraft::class);
    }

    public function findOwn(SchoolHoliday $holiday, Membership $author): ?HolidayPlanDraft
    {
        return $this->findOneBy(['schoolHoliday' => $holiday, 'authorMembership' => $author]);
    }

    /**
     * Identifiants des périodes de la famille où ce membre a un brouillon.
     *
     * @return array<string, true>
     */
    public function holidayIdsOf(Family $family, Membership $author): array
    {
        $out = [];
        foreach ($this->findBy(['authorMembership' => $author]) as $draft) {
            if ($draft->getSchoolHoliday()->getFamily()->getId()->equals($family->getId())) {
                $out[(string) $draft->getSchoolHoliday()->getId()] = true;
            }
        }

        return $out;
    }

    /**
     * Brouillons d'un utilisateur, toutes familles confondues (export RGPD).
     *
     * @return list<HolidayPlanDraft>
     */
    public function findByAuthorUser(User $user): array
    {
        /** @var list<HolidayPlanDraft> $result */
        $result = $this->createQueryBuilder('d')
            ->join('d.authorMembership', 'am')
            ->andWhere('am.user = :user')
            ->setParameter('user', $user)
            ->orderBy('d.updatedAt', 'ASC')
            ->getQuery()->getResult();

        return $result;
    }

    /** Retire tous les brouillons d'une période : le planning vient d'être arrêté. */
    public function deleteForHoliday(SchoolHoliday $holiday): void
    {
        $this->createQueryBuilder('d')->delete()
            ->andWhere('d.schoolHoliday = :holiday')
            ->setParameter('holiday', $holiday)
            ->getQuery()->execute();
    }

    /** Purge des brouillons laissés sans modification depuis `$before`. Renvoie le nombre retiré. */
    public function deleteStale(\DateTimeImmutable $before): int
    {
        $count = $this->createQueryBuilder('d')->delete()
            ->andWhere('d.updatedAt < :before')
            ->setParameter('before', $before)
            ->getQuery()->execute();

        return \is_int($count) ? $count : 0;
    }
}
