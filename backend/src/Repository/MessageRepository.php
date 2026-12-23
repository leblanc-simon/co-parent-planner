<?php

declare(strict_types=1);

namespace App\Repository;

use App\Entity\Exchange;
use App\Entity\Membership;
use App\Entity\Message;
use App\Entity\User;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\DBAL\ArrayParameterType;
use Doctrine\Persistence\ManagerRegistry;

/**
 * @extends ServiceEntityRepository<Message>
 */
class MessageRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry)
    {
        parent::__construct($registry, Message::class);
    }

    /** @return list<Message> fil ordonné (§3.6) : `sent_at ASC, id ASC` (départage déterministe). */
    public function findForExchange(Exchange $exchange): array
    {
        /** @var list<Message> $result */
        $result = $this->createQueryBuilder('m')
            ->andWhere('m.exchange = :exchange')->setParameter('exchange', $exchange)
            ->orderBy('m.sentAt', 'ASC')
            ->addOrderBy('m.id', 'ASC')
            ->getQuery()->getResult();

        return $result;
    }

    /**
     * Fils de plusieurs échanges en **une** requête (flux des mots, §8.2 : les réponses s'affichent
     * repliées sous chaque mot), dans l'ordre du fil.
     *
     * @param list<Exchange> $exchanges
     *
     * @return array<string, list<Message>> par identifiant d'échange
     */
    public function findForExchanges(array $exchanges): array
    {
        if ([] === $exchanges) {
            return [];
        }
        /** @var list<Message> $messages */
        $messages = $this->createQueryBuilder('m')
            ->andWhere('m.exchange IN (:exchanges)')->setParameter('exchanges', $exchanges)
            ->orderBy('m.sentAt', 'ASC')
            ->addOrderBy('m.id', 'ASC')
            ->getQuery()->getResult();

        $byExchange = [];
        foreach ($messages as $message) {
            $byExchange[(string) $message->getExchange()->getId()][] = $message;
        }

        return $byExchange;
    }

    /** Rejeu scopé à l'**auteur** du message, jamais au seul échange (revue 2026-08 C10). */
    public function findOneByIdempotencyKey(Exchange $exchange, Membership $author, string $key): ?Message
    {
        return $this->findOneBy(['exchange' => $exchange, 'authorMembership' => $author, 'idempotencyKey' => $key]);
    }

    /**
     * Messages dont l'utilisateur est l'auteur (export RGPD, portabilité — §3.5).
     *
     * @return list<Message>
     */
    public function findByAuthorUser(User $user): array
    {
        /** @var list<Message> $result */
        $result = $this->createQueryBuilder('m')
            ->join('m.authorMembership', 'am')
            ->andWhere('am.user = :user')
            ->setParameter('user', $user)
            ->orderBy('m.sentAt', 'ASC')
            ->getQuery()->getResult();

        return $result;
    }

    /**
     * Décompte + dernier horodatage par échange (évite le N+1 dans la liste).
     *
     * @param list<Exchange> $exchanges
     *
     * @return array<string, array{count: int, last: ?\DateTimeImmutable}>
     */
    public function statsFor(array $exchanges): array
    {
        if ([] === $exchanges) {
            return [];
        }

        /** @var list<array{eid: string, cnt: int, last: ?string}> $rows */
        $rows = $this->createQueryBuilder('m')
            ->select('IDENTITY(m.exchange) AS eid', 'COUNT(m.id) AS cnt', 'MAX(m.sentAt) AS last')
            ->andWhere('m.exchange IN (:exchanges)')->setParameter('exchanges', $exchanges)
            ->groupBy('m.exchange')
            ->getQuery()->getResult();

        $stats = [];
        foreach ($rows as $row) {
            $stats[$row['eid']] = [
                'count' => (int) $row['cnt'],
                'last' => null !== $row['last'] ? new \DateTimeImmutable($row['last']) : null,
            ];
        }

        return $stats;
    }

    /**
     * Identifiant du **dernier message** de chaque échange — repère du marqueur de non-lu (X5).
     *
     * Une requête pour toute la liste, comme les décomptes. En SQL natif : les identifiants sont des
     * `Uuid::v7` (ordonnés dans le temps), or PostgreSQL 16 n'a pas d'agrégat `max(uuid)` — d'où le
     * `DISTINCT ON`, qui répond exactement à la question posée sans transtypage.
     *
     * @param list<Exchange> $exchanges
     *
     * @return array<string, string> identifiant d'échange => identifiant du dernier message
     */
    public function lastIdsFor(array $exchanges): array
    {
        if ([] === $exchanges) {
            return [];
        }

        /** @var list<array{exchange_id: string, id: string}> $rows */
        $rows = $this->getEntityManager()->getConnection()->fetchAllAssociative(
            'SELECT DISTINCT ON (exchange_id) exchange_id, id FROM messages WHERE exchange_id IN (?) ORDER BY exchange_id, id DESC',
            [array_map(static fn (Exchange $e): string => (string) $e->getId(), $exchanges)],
            [ArrayParameterType::STRING],
        );

        $ids = [];
        foreach ($rows as $row) {
            $ids[$row['exchange_id']] = $row['id'];
        }

        return $ids;
    }

    /**
     * Nombre de réponses **non lues** par [$viewer], par échange (refonte messagerie §8.2 : le fil
     * d'un mot se déplie de lui-même s'il en porte).
     *
     * Même repère que le marqueur de non-lu (X5) : l'identifiant du dernier message lu, pas une date.
     * Jamais lu ⇒ tous les messages comptent ; ses propres messages ne comptent jamais.
     *
     * @param list<Exchange> $exchanges
     *
     * @return array<string, int> identifiant d'échange => nombre de réponses non lues (absent = 0)
     */
    public function unreadCountsFor(Membership $viewer, array $exchanges): array
    {
        if ([] === $exchanges) {
            return [];
        }

        /** @var list<array{exchange_id: string, cnt: int|string}> $rows */
        $rows = $this->getEntityManager()->getConnection()->fetchAllAssociative(
            <<<'SQL'
                SELECT m.exchange_id, COUNT(*) AS cnt
                  FROM messages m
                  LEFT JOIN exchange_reads r ON r.exchange_id = m.exchange_id AND r.membership_id = :viewer
                 WHERE m.exchange_id IN (:ids)
                   AND m.author_membership_id IS DISTINCT FROM :viewer
                   AND (r.last_read_message_id IS NULL OR m.id > r.last_read_message_id)
                 GROUP BY m.exchange_id
                SQL,
            ['viewer' => (string) $viewer->getId(), 'ids' => array_map(static fn (Exchange $e): string => (string) $e->getId(), $exchanges)],
            ['ids' => ArrayParameterType::STRING],
        );

        $counts = [];
        foreach ($rows as $row) {
            $counts[$row['exchange_id']] = (int) $row['cnt'];
        }

        return $counts;
    }

    /**
     * Dernier message d'un échange, ou `null` si le fil est vide.
     *
     * Trié par identifiant : les `Uuid::v7` sont ordonnés dans le temps, là où `sentAt` est stocké à
     * la seconde — deux messages de la même seconde s'y départagent (X5).
     */
    public function lastFor(Exchange $exchange): ?Message
    {
        /** @var ?Message $message */
        $message = $this->createQueryBuilder('m')
            ->andWhere('m.exchange = :exchange')->setParameter('exchange', $exchange)
            ->orderBy('m.id', 'DESC')
            ->setMaxResults(1)
            ->getQuery()->getOneOrNullResult();

        return $message;
    }

    /**
     * Une autre réponse du même auteur dans ce mot depuis `$since` (anti-rafale, §7).
     */
    public function hasReplyByAuthorSince(Exchange $exchange, Membership $author, Message $except, \DateTimeImmutable $since): bool
    {
        return (int) $this->createQueryBuilder('m')
            ->select('COUNT(m.id)')
            ->andWhere('m.exchange = :exchange')->setParameter('exchange', $exchange)
            ->andWhere('m.authorMembership = :author')->setParameter('author', $author)
            ->andWhere('m.sentAt >= :since')->setParameter('since', $since)
            ->andWhere('m.id <> :except')->setParameter('except', $except->getId(), 'uuid')
            ->getQuery()->getSingleScalarResult() > 0;
    }
}
