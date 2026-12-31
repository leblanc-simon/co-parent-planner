<?php

declare(strict_types=1);

namespace App\Repository;

use App\Entity\Family;
use App\Entity\HolidayConstraint;
use App\Entity\SchoolHoliday;
use App\Entity\User;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;
use Symfony\Component\Uid\Uuid;

/**
 * @extends ServiceEntityRepository<HolidayConstraint>
 */
class HolidayConstraintRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry)
    {
        parent::__construct($registry, HolidayConstraint::class);
    }

    /**
     * Contraintes d'une période, par date de début (jamais par libellé : il est chiffré).
     *
     * @return list<HolidayConstraint>
     */
    public function findByHoliday(SchoolHoliday $holiday): array
    {
        /** @var list<HolidayConstraint> $result */
        $result = $this->createQueryBuilder('c')
            ->andWhere('c.schoolHoliday = :holiday')
            ->setParameter('holiday', $holiday)
            ->orderBy('c.startDate', 'ASC')
            ->addOrderBy('c.id', 'ASC')
            ->getQuery()->getResult();

        return $result;
    }

    /** Contrainte `$id` de la famille, ou `null` (identifiant invalide, inconnu, ou d'une autre famille). */
    public function findInFamily(mixed $id, Family $family): ?HolidayConstraint
    {
        if (!\is_string($id) || !Uuid::isValid($id)) {
            return null;
        }
        $constraint = $this->find(Uuid::fromString($id));

        return $constraint instanceof HolidayConstraint && $constraint->getFamily()->getId()->equals($family->getId()) ? $constraint : null;
    }

    /**
     * Contraintes écrites par un utilisateur, toutes familles confondues (export RGPD).
     *
     * @return list<HolidayConstraint>
     */
    public function findByAuthorUser(User $user): array
    {
        /** @var list<HolidayConstraint> $result */
        $result = $this->createQueryBuilder('c')
            ->join('c.authorMembership', 'am')
            ->andWhere('am.user = :user')
            ->setParameter('user', $user)
            ->orderBy('c.createdAt', 'ASC')
            ->getQuery()->getResult();

        return $result;
    }
}
