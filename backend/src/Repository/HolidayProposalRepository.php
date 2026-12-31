<?php

declare(strict_types=1);

namespace App\Repository;

use App\Entity\Family;
use App\Entity\HolidayProposal;
use App\Entity\SchoolHoliday;
use App\Enum\HolidayProposalStatus;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;

/**
 * @extends ServiceEntityRepository<HolidayProposal>
 */
class HolidayProposalRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry)
    {
        parent::__construct($registry, HolidayProposal::class);
    }

    /** La discussion ouverte de la période, s'il y en a une (au plus une, par index unique). */
    public function findOpen(SchoolHoliday $holiday): ?HolidayProposal
    {
        return $this->findOneBy(['schoolHoliday' => $holiday, 'status' => HolidayProposalStatus::Open]);
    }

    /** La dernière discussion terminée de la période — pour dire comment le planning a été arrêté. */
    public function findLastEnded(SchoolHoliday $holiday): ?HolidayProposal
    {
        /** @var HolidayProposal|null $result */
        $result = $this->createQueryBuilder('p')
            ->andWhere('p.schoolHoliday = :holiday')
            ->andWhere('p.status != :open')
            ->setParameter('holiday', $holiday)
            ->setParameter('open', HolidayProposalStatus::Open)
            ->orderBy('p.updatedAt', 'DESC')
            ->addOrderBy('p.id', 'DESC')
            ->setMaxResults(1)
            ->getQuery()->getOneOrNullResult();

        return $result;
    }

    /**
     * Discussions ouvertes de la famille, indexées par identifiant de période.
     *
     * @return array<string, HolidayProposal>
     */
    public function findOpenByFamily(Family $family): array
    {
        $out = [];
        foreach ($this->findBy(['family' => $family, 'status' => HolidayProposalStatus::Open]) as $proposal) {
            $out[(string) $proposal->getSchoolHoliday()->getId()] = $proposal;
        }

        return $out;
    }
}
