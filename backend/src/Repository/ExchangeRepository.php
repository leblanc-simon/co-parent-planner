<?php

declare(strict_types=1);

namespace App\Repository;

use App\Entity\Exchange;
use App\Entity\ExchangeRead;
use App\Entity\Family;
use App\Entity\Membership;
use App\Entity\User;
use App\Enum\ExchangeNature;
use App\Enum\ExchangeStatus;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\ORM\QueryBuilder;
use Doctrine\Persistence\ManagerRegistry;
use Psr\Clock\ClockInterface;

/**
 * @extends ServiceEntityRepository<Exchange>
 */
class ExchangeRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry, private readonly ClockInterface $clock)
    {
        parent::__construct($registry, Exchange::class);
    }

    /** Nombre de mots par page du flux (`specs/refonte-messagerie-2026-12.md` §4). */
    public const int MEMO_PAGE_SIZE = 30;

    /** Ancienneté d'activité au-delà de laquelle un mot sort du flux (M-5). */
    public const string MEMO_ARCHIVE_AFTER = '-30 days';

    /**
     * Sujets à suivre de la famille (forme historique : `listForFamily`, utilisée par l'écran web du
     * Lot 6 et l'accueil, qui ne connaissent que les sujets).
     *
     * @return list<Exchange>
     */
    public function listForFamily(Family $family, ?ExchangeStatus $status): array
    {
        return $this->listTopics($family, null !== $status ? [$status] : [], null, $this->today($family));
    }

    /**
     * Sujets à suivre (§3.2) : ouverts d'abord, puis **en retard**, puis date de référence
     * (`concerned_start`, à défaut `deadline`) croissante — `NULLS LAST` —, puis dernière activité
     * décroissante. Tout en SQL : les colonnes triées sont en clair (jamais `title`/`body`, 🔒).
     *
     * [$childId] renseigné : les sujets de cet enfant **et** ceux de toute la famille, qui le
     * concernent aussi.
     *
     * @param list<ExchangeStatus> $statuses vide = tous
     *
     * @return list<Exchange>
     */
    public function listTopics(Family $family, array $statuses, ?string $childId, \DateTimeImmutable $today): array
    {
        $qb = $this->createQueryBuilder('e')
            ->andWhere('e.family = :family')->setParameter('family', $family)
            ->andWhere('e.nature = :topic')->setParameter('topic', ExchangeNature::Topic)
            ->addSelect('CASE WHEN e.status = :open THEN 0 ELSE 1 END AS HIDDEN openFirst')
            ->addSelect('CASE WHEN e.status = :open AND e.deadline < :today THEN 0 ELSE 1 END AS HIDDEN overdueFirst')
            ->addSelect('COALESCE(e.concernedStart, e.deadline) AS HIDDEN referenceDate')
            ->setParameter('open', ExchangeStatus::Open->value)
            ->setParameter('today', $today->format('Y-m-d'))
            ->orderBy('openFirst', 'ASC')
            ->addOrderBy('overdueFirst', 'ASC')
            // PostgreSQL range les NULL en dernier sur un tri ascendant : « sans date » ferme la liste.
            ->addOrderBy('referenceDate', 'ASC')
            ->addOrderBy('e.lastActivityAt', 'DESC')
            ->addOrderBy('e.id', 'DESC');

        if ([] !== $statuses) {
            $qb->andWhere('e.status IN (:statuses)')->setParameter('statuses', array_map(static fn (ExchangeStatus $s): string => $s->value, $statuses));
        }
        $this->filterChild($qb, $childId);

        /** @var list<Exchange> $result */
        $result = $qb->getQuery()->getResult();

        return $result;
    }

    /**
     * Flux des mots (§3.1) : dernière activité décroissante, pagination par **curseur**
     * (`last_activity_at`, `id`) — une page qui reçoit un mot pendant qu'on la lit ne décale pas
     * la suivante. Hors archives : activité de moins de 30 jours (M-5) ; archives : le reste.
     *
     * @return list<Exchange>
     */
    public function listMemos(
        Family $family,
        ?string $childId,
        bool $archived,
        \DateTimeImmutable $now,
        ?\DateTimeImmutable $before = null,
        ?string $beforeId = null,
        int $limit = self::MEMO_PAGE_SIZE,
    ): array {
        $cutoff = $now->modify(self::MEMO_ARCHIVE_AFTER);
        $qb = $this->createQueryBuilder('e')
            ->andWhere('e.family = :family')->setParameter('family', $family)
            ->andWhere('e.nature = :memo')->setParameter('memo', ExchangeNature::Memo)
            ->andWhere($archived ? 'e.lastActivityAt < :cutoff' : 'e.lastActivityAt >= :cutoff')
            ->setParameter('cutoff', $cutoff)
            ->orderBy('e.lastActivityAt', 'DESC')
            ->addOrderBy('e.id', 'DESC')
            ->setMaxResults($limit);

        if (null !== $before) {
            if (null !== $beforeId) {
                $qb->andWhere('e.lastActivityAt < :before OR (e.lastActivityAt = :before AND e.id < :beforeId)')
                    ->setParameter('beforeId', $beforeId, 'uuid');
            } else {
                $qb->andWhere('e.lastActivityAt < :before');
            }
            $qb->setParameter('before', $before);
        }
        $this->filterChild($qb, $childId);

        /** @var list<Exchange> $result */
        $result = $qb->getQuery()->getResult();

        return $result;
    }

    /**
     * Mots **reçus** par [$viewer] sans « Bien noté » de sa part (accueil), du plus récent au plus
     * ancien. Hors archives, comme le flux (M-5) ; ses propres mots n'ont pas à être notés.
     *
     * @return list<Exchange>
     */
    public function listUnacknowledgedMemos(Membership $viewer, \DateTimeImmutable $now, int $limit): array
    {
        /** @var list<Exchange> $result */
        $result = $this->createQueryBuilder('e')
            ->leftJoin(ExchangeRead::class, 'r', 'WITH', 'r.exchange = e AND r.membership = :viewer')
            ->andWhere('e.family = :family')->setParameter('family', $viewer->getFamily())
            ->andWhere('e.nature = :memo')->setParameter('memo', ExchangeNature::Memo)
            ->andWhere('e.lastActivityAt >= :cutoff')->setParameter('cutoff', $now->modify(self::MEMO_ARCHIVE_AFTER))
            ->andWhere('e.authorMembership IS NULL OR e.authorMembership <> :viewer')
            ->andWhere('r.acknowledgedAt IS NULL')
            ->setParameter('viewer', $viewer)
            ->orderBy('e.lastActivityAt', 'DESC')
            ->addOrderBy('e.id', 'DESC')
            ->setMaxResults($limit)
            ->getQuery()->getResult();

        return $result;
    }

    /** Aujourd'hui dans le fuseau de la famille (bornes « en retard », §3.4). */
    private function today(Family $family): \DateTimeImmutable
    {
        return $this->clock->now()->setTimezone(new \DateTimeZone($family->getTimezone()));
    }

    private function filterChild(QueryBuilder $qb, ?string $childId): void
    {
        if (null === $childId) {
            return;
        }
        $qb->andWhere('IDENTITY(e.child) = :child OR e.child IS NULL')->setParameter('child', $childId, 'uuid');
    }

    /**
     * Échanges écrits par un utilisateur, toutes familles confondues (export RGPD, §5).
     *
     * @return list<Exchange>
     */
    public function findByAuthorUser(User $user): array
    {
        /** @var list<Exchange> $result */
        $result = $this->createQueryBuilder('e')
            ->join('e.authorMembership', 'am')
            ->andWhere('am.user = :user')
            ->setParameter('user', $user)
            ->orderBy('e.createdAt', 'ASC')
            ->getQuery()->getResult();

        return $result;
    }

    /** Rejeu scopé à l'**auteur** de l'échange, jamais à la seule famille (revue 2026-08 C10). */
    public function findOneByIdempotencyKey(Family $family, Membership $author, string $key): ?Exchange
    {
        return $this->findOneBy(['family' => $family, 'authorMembership' => $author, 'idempotencyKey' => $key]);
    }

    /**
     * Décisions **ouvertes avec échéance** (rappels planifiés Lot 7 §3.9).
     *
     * @return list<Exchange>
     */
    public function findOpenDecisionsWithDeadline(): array
    {
        /** @var list<Exchange> $result */
        $result = $this->createQueryBuilder('e')
            ->andWhere('e.type = :type')->setParameter('type', \App\Enum\ExchangeType::Decision)
            ->andWhere('e.status = :open')->setParameter('open', ExchangeStatus::Open)
            ->andWhere('e.deadline IS NOT NULL')
            ->getQuery()->getResult();

        return $result;
    }

    /**
     * Un autre mot du même auteur, écrit depuis `$since` (anti-rafale des notifications, §7).
     */
    public function hasMemoByAuthorSince(Membership $author, Exchange $except, \DateTimeImmutable $since): bool
    {
        return (int) $this->createQueryBuilder('e')
            ->select('COUNT(e.id)')
            ->andWhere('e.authorMembership = :author')->setParameter('author', $author)
            ->andWhere('e.nature = :memo')->setParameter('memo', ExchangeNature::Memo)
            ->andWhere('e.createdAt >= :since')->setParameter('since', $since)
            ->andWhere('e.id <> :except')->setParameter('except', $except->getId(), 'uuid')
            ->getQuery()->getSingleScalarResult() > 0;
    }

    /**
     * Sujets ouverts dont le rappel tombe entre `$from` et `$to` (passe des rappels, §2.1).
     *
     * @return list<Exchange>
     */
    public function findOpenTopicsToRemind(\DateTimeImmutable $from, \DateTimeImmutable $to): array
    {
        /** @var list<Exchange> $result */
        $result = $this->createQueryBuilder('e')
            ->andWhere('e.nature = :topic')->setParameter('topic', ExchangeNature::Topic)
            ->andWhere('e.status = :open')->setParameter('open', ExchangeStatus::Open)
            ->andWhere('e.remindOn BETWEEN :from AND :to')
            ->setParameter('from', $from, 'date_immutable')
            ->setParameter('to', $to, 'date_immutable')
            ->getQuery()->getResult();

        return $result;
    }

    /** Nombre de **sujets** ouverts de la famille (badge §3.5 ; les mots n'y entrent pas). */
    public function countOpen(Family $family): int
    {
        return (int) $this->createQueryBuilder('e')
            ->select('COUNT(e.id)')
            ->andWhere('e.family = :family')->setParameter('family', $family)
            ->andWhere('e.nature = :topic')->setParameter('topic', ExchangeNature::Topic)
            ->andWhere('e.status = :open')->setParameter('open', ExchangeStatus::Open)
            ->getQuery()->getSingleScalarResult();
    }
}
