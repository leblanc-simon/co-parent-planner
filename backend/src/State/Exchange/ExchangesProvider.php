<?php

declare(strict_types=1);

namespace App\State\Exchange;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProviderInterface;
use App\Dto\Exchange\ExchangeResource;
use App\Enum\ExchangeNature;
use App\Enum\ExchangeStatus;
use App\Exception\ExchangeInputException;
use App\Repository\ExchangeRepository;
use App\Security\Exchanges\ExchangeAccess;
use App\Service\Exchange\ExchangeAssembler;
use Psr\Clock\ClockInterface;
use Symfony\Component\HttpFoundation\RequestStack;
use Symfony\Component\Uid\Uuid;

/**
 * US-EX-4 — liste les échanges de la famille active (exchanges:view). Scope X-Family-Id. Renvoie des
 * résumés (sans le fil). Refonte messagerie §4 :
 *
 * - `?nature=topic` (**défaut** — les clients antérieurs à la refonte ne connaissent que les sujets,
 *   et un mot sans titre ferait échouer leur désérialisation) : sujets à suivre, filtrables par
 *   `?status=open,done` et triés par horizon (§3.2) ;
 * - `?nature=memo` : flux des mots, paginé par curseur (`before` + `beforeId`, 30 par page), hors
 *   archives sauf `?archived=1`, **avec leurs réponses** (`messages`). **Vide pour le rôle enfant**
 *   (M-3).
 *
 * `?child=` restreint aux échanges d'un enfant et à ceux de toute la famille.
 *
 * @implements ProviderInterface<ExchangeResource>
 */
final class ExchangesProvider implements ProviderInterface
{
    public function __construct(
        private readonly ExchangeAccess $access,
        private readonly ExchangeRepository $exchanges,
        private readonly ExchangeAssembler $assembler,
        private readonly RequestStack $requestStack,
        private readonly ClockInterface $clock,
    ) {
    }

    /**
     * @return list<ExchangeResource>
     */
    public function provide(Operation $operation, array $uriVariables = [], array $context = []): array
    {
        $ctx = $this->access->read();
        $tz = new \DateTimeZone($ctx->family->getTimezone());
        $query = $this->requestStack->getCurrentRequest()?->query;
        $param = static fn (string $name): ?string => \is_string($v = $query?->get($name)) && '' !== $v ? $v : null;

        $nature = null !== ($raw = $param('nature')) ? ExchangeNature::tryFrom($raw) : ExchangeNature::Topic;
        if (null === $nature) {
            throw new ExchangeInputException('exchange.error.nature_invalid');
        }
        $childId = $this->childFilter($param('child'));
        $now = $this->clock->now();

        if (ExchangeNature::Memo === $nature) {
            if (!ExchangeAccess::canSeeMemos($ctx->membership)) {
                return []; // M-3 : ni les mots, ni le fait qu'il y en ait.
            }
            [$before, $beforeId] = $this->cursor($param('before'), $param('beforeId'));
            $list = $this->exchanges->listMemos($ctx->family, $childId, '1' === $param('archived'), $now, $before, $beforeId);

            // Un mot se lit avec ses réponses (le fil se replie sur la carte, §8.2/§9) : elles sont
            // attachées en une requête, plutôt qu'un détail par carte.
            return $this->assembler->feed($list, $tz, $ctx->membership);
        }
        $list = $this->exchanges->listTopics($ctx->family, $this->statusFilter($param('status')), $childId, $now->setTimezone($tz));

        // Le membre appelant est passé à l'assembleur : sans point de vue, pas de non-lu (X5).
        return $this->assembler->list($list, $tz, $ctx->membership);
    }

    /**
     * @return list<ExchangeStatus>
     */
    private function statusFilter(?string $raw): array
    {
        if (null === $raw) {
            return [];
        }
        $statuses = [];
        foreach (explode(',', $raw) as $part) {
            $status = ExchangeStatus::tryFrom(trim($part));
            if (null === $status) {
                throw new ExchangeInputException('exchange.error.status_invalid');
            }
            $statuses[] = $status;
        }

        return $statuses;
    }

    private function childFilter(?string $raw): ?string
    {
        if (null === $raw) {
            return null;
        }
        if (!Uuid::isValid($raw)) {
            throw new ExchangeInputException('exchange.error.child_invalid');
        }

        return $raw;
    }

    /**
     * @return array{0: ?\DateTimeImmutable, 1: ?string}
     */
    private function cursor(?string $before, ?string $beforeId): array
    {
        if (null === $before) {
            return [null, null];
        }
        $at = \DateTimeImmutable::createFromFormat(\DateTimeInterface::ATOM, $before);
        if (false === $at || (null !== $beforeId && !Uuid::isValid($beforeId))) {
            throw new ExchangeInputException('exchange.error.cursor_invalid');
        }

        // Les horodatages sont stockés en UTC (cdc §5.2) : un curseur reçu avec un autre décalage est
        // ramené à UTC, sans quoi Doctrine comparerait les chiffres sans tenir compte du fuseau.
        return [$at->setTimezone(new \DateTimeZone('UTC')), $beforeId];
    }
}
