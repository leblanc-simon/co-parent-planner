<?php

declare(strict_types=1);

namespace App\State\Exchange;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProcessorInterface;
use App\Dto\Exchange\ExchangeResource;
use App\Enum\AuditAction;
use App\Exception\ExchangeConflictException;
use App\Repository\ExchangeReadRepository;
use App\Repository\MessageRepository;
use App\Security\Auth\AuditLogger;
use App\Security\Exchanges\ExchangeAccess;
use App\Service\Exchange\ExchangeAssembler;
use App\Service\Exchange\ExchangePublisher;
use Doctrine\ORM\EntityManagerInterface;
use Psr\Clock\ClockInterface;
use Symfony\Component\HttpFoundation\RequestStack;

/**
 * « Bien noté » sur un mot (refonte messagerie §3.1, arbitrage M-2) : l'accusé de réception
 * **explicite**, le seul que l'application montre aux autres membres.
 *
 * `exchanges:view` suffit, comme le marquage lu : accuser réception n'écrit rien dans l'échange.
 * Idempotent (le premier accusé fait foi), non réversible, refusé à l'auteur du mot (409) et sur un
 * sujet (409). Accuser réception, c'est aussi avoir lu : le marqueur de non-lu tombe avec.
 *
 * @implements ProcessorInterface<mixed, ExchangeResource>
 */
final class AcknowledgeProcessor implements ProcessorInterface
{
    public function __construct(
        private readonly EntityManagerInterface $em,
        private readonly ExchangeAccess $access,
        private readonly ExchangeReadRepository $reads,
        private readonly MessageRepository $messages,
        private readonly ExchangeAssembler $assembler,
        private readonly ExchangePublisher $publisher,
        private readonly AuditLogger $audit,
        private readonly ClockInterface $clock,
        private readonly RequestStack $requestStack,
    ) {
    }

    public function process(mixed $data, Operation $operation, array $uriVariables = [], array $context = []): ExchangeResource
    {
        $ctx = $this->access->read();
        $tz = new \DateTimeZone($ctx->family->getTimezone());
        $exchange = $this->access->loadInFamily($uriVariables['id'] ?? null, $ctx->membership);

        if (!$exchange->isMemo()) {
            throw new ExchangeConflictException('exchange.error.not_a_memo');
        }
        $author = $exchange->getAuthorMembership();
        if (null !== $author && $author->getId()->equals($ctx->membership->getId())) {
            throw new ExchangeConflictException('exchange.error.acknowledge_own');
        }

        $now = $this->clock->now();
        $read = $this->reads->markRead($ctx->membership, $exchange, $now, $this->messages->lastFor($exchange));
        $first = null === $read->getAcknowledgedAt();
        $read->acknowledge($now);

        if ($first) {
            $this->audit->log(
                AuditAction::ExchangeAcknowledged,
                $ctx->user(),
                $ctx->family,
                ip: $this->requestStack->getCurrentRequest()?->getClientIp(),
                entityType: 'Exchange',
                entityId: (string) $exchange->getId(),
            ); // flush (commit)
            // L'accusé se voit chez l'auteur : le mot est rafraîchi, dans le détail comme dans le flux.
            $this->publisher->publishExchange($exchange);
            $this->publisher->publishMemoList($ctx->family);
        } else {
            $this->em->flush(); // rejeu : seule la lecture a pu avancer
        }

        return $this->assembler->detail($exchange, $tz, $ctx->membership);
    }
}
