<?php

declare(strict_types=1);

namespace App\State\Exchange;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProcessorInterface;
use App\Dto\Exchange\ExchangeResource;
use App\Dto\Exchange\UpdateExchangeRequest;
use App\Enum\AuditAction;
use App\Enum\NotificationType;
use App\Exception\ExchangeConflictException;
use App\Security\Auth\AuditLogger;
use App\Security\Exchanges\ExchangeAccess;
use App\Service\Exchange\ExchangeAssembler;
use App\Service\Exchange\ExchangePublisher;
use App\Service\Exchange\ExchangeWriter;
use App\Service\Notification\NotificationEmitter;
use Doctrine\DBAL\LockMode;
use Doctrine\ORM\EntityManagerInterface;
use Doctrine\ORM\OptimisticLockException;
use Symfony\Component\HttpFoundation\RequestStack;

/**
 * US-EX-6 — clôture / édite un échange (exchanges:edit) : clôture d'une discussion (`status=decided`),
 * forçage d'une décision (`decidedOptionId`), dates, responsable, sujet réglé (`done`) et sa
 * réouverture, texte d'un mot par son auteur (refonte messagerie §4) ; une décision tranchée ne se
 * rouvre jamais (§4.5).
 * Verrou optimiste via `expectedVersion`. Fan-out détail (+ liste si passage à `decided`).
 *
 * @implements ProcessorInterface<UpdateExchangeRequest, ExchangeResource>
 */
final class UpdateExchangeProcessor implements ProcessorInterface
{
    public function __construct(
        private readonly EntityManagerInterface $em,
        private readonly ExchangeAccess $access,
        private readonly ExchangeWriter $writer,
        private readonly ExchangeAssembler $assembler,
        private readonly ExchangePublisher $publisher,
        private readonly NotificationEmitter $notifier,
        private readonly AuditLogger $audit,
        private readonly RequestStack $requestStack,
    ) {
    }

    public function process(mixed $data, Operation $operation, array $uriVariables = [], array $context = []): ExchangeResource
    {
        \assert($data instanceof UpdateExchangeRequest);

        $ctx = $this->access->write();
        $tz = new \DateTimeZone($ctx->family->getTimezone());
        $exchange = $this->access->loadInFamily($uriVariables['id'] ?? null, $ctx->membership);

        if (null !== $data->expectedVersion) {
            try {
                $this->em->lock($exchange, LockMode::OPTIMISTIC, $data->expectedVersion);
            } catch (OptimisticLockException) {
                throw new ExchangeConflictException();
            }
        }

        try {
            $transition = $this->writer->applyPatch($exchange, $data, $ctx->membership);
            $action = match ($transition) {
                'decided' => AuditAction::ExchangeClosed,
                'done' => AuditAction::ExchangeDone,
                'reopened' => AuditAction::ExchangeReopened,
                default => null,
            };
            if (null !== $action) {
                $this->audit->log(
                    $action,
                    $ctx->user(),
                    $ctx->family,
                    ip: $this->requestStack->getCurrentRequest()?->getClientIp(),
                    entityType: 'Exchange',
                    entityId: (string) $exchange->getId(),
                ); // flush (commit)
            } else {
                $this->em->flush();
            }
        } catch (OptimisticLockException) {
            throw new ExchangeConflictException();
        }

        $this->publisher->publishExchange($exchange);
        // Le statut, les dates et le responsable déplacent un sujet dans la liste « À suivre » (horizon,
        // ligne d'état) : la liste se rafraîchit à chaque PATCH, plus seulement à la clôture.
        $this->publisher->publishListOf($exchange);
        if (\in_array($transition, ['decided', 'done'], true)) {
            // Notification e-mail (Lot 7) : sujet clos, tranché ou réglé → membres habilités (hors auteur).
            $this->notifier->emit(NotificationType::ExchangeClosed, $ctx->family, $ctx->membership, (string) $exchange->getId(), [
                'exchangeId' => (string) $exchange->getId(),
                'title' => $exchange->requireTitle(),
            ]);
        }

        return $this->assembler->detail($exchange, $tz, $ctx->membership);
    }
}
