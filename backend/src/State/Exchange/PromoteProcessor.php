<?php

declare(strict_types=1);

namespace App\State\Exchange;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProcessorInterface;
use App\Dto\Exchange\ExchangeResource;
use App\Dto\Exchange\PromoteRequest;
use App\Enum\AuditAction;
use App\Exception\ExchangeConflictException;
use App\Security\Auth\AuditLogger;
use App\Security\Exchanges\ExchangeAccess;
use App\Service\Exchange\ExchangeAssembler;
use App\Service\Exchange\ExchangePublisher;
use App\Service\Exchange\ExchangeWriter;
use Doctrine\DBAL\LockMode;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Component\HttpFoundation\RequestStack;

/**
 * Un mot **passe à suivre** (refonte messagerie §3.1, §4) : il devient un sujet sans être réécrit —
 * le texte du mot devient la description, les réponses restent dans le fil, l'enfant concerné aussi.
 *
 * `exchanges:edit`. Sérialisé par un verrou pessimiste : deux promotions simultanées du même mot ne
 * doivent pas créer deux jeux d'options. 409 si l'échange n'est plus (ou n'a jamais été) un mot.
 *
 * Le mot quitte le flux et entre dans la liste « À suivre » : les deux listes sont rafraîchies.
 *
 * @implements ProcessorInterface<PromoteRequest, ExchangeResource>
 */
final class PromoteProcessor implements ProcessorInterface
{
    public function __construct(
        private readonly EntityManagerInterface $em,
        private readonly ExchangeAccess $access,
        private readonly ExchangeWriter $writer,
        private readonly ExchangeAssembler $assembler,
        private readonly ExchangePublisher $publisher,
        private readonly AuditLogger $audit,
        private readonly RequestStack $requestStack,
    ) {
    }

    public function process(mixed $data, Operation $operation, array $uriVariables = [], array $context = []): ExchangeResource
    {
        \assert($data instanceof PromoteRequest);

        $ctx = $this->access->write();
        $tz = new \DateTimeZone($ctx->family->getTimezone());
        $exchange = $this->access->loadInFamily($uriVariables['id'] ?? null, $ctx->membership);

        $this->em->wrapInTransaction(function () use ($exchange, $data, $ctx): void {
            $this->em->lock($exchange, LockMode::PESSIMISTIC_WRITE);
            $this->em->refresh($exchange);
            if (!$exchange->isMemo()) {
                throw new ExchangeConflictException('exchange.error.not_a_memo');
            }

            $this->writer->promote($exchange, $data);
            $this->audit->persist(
                AuditAction::ExchangePromoted,
                $ctx->user(),
                $ctx->family,
                ip: $this->requestStack->getCurrentRequest()?->getClientIp(),
                entityType: 'Exchange',
                entityId: (string) $exchange->getId(),
            );
        });

        $this->publisher->publishPromoted($exchange);

        return $this->assembler->detail($exchange, $tz, $ctx->membership);
    }
}
