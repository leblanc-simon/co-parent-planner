<?php

declare(strict_types=1);

namespace App\State\Custody;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProviderInterface;
use App\Dto\Custody\SchoolHolidayResource;
use App\Repository\CustodyPatternRepository;
use App\Repository\HolidayPlanDraftRepository;
use App\Repository\HolidayProposalRepository;
use App\Repository\SchoolHolidayRepository;
use App\Security\Custody\CustodyAccess;
use App\Service\Custody\HolidayPlanPresenter;

/**
 * US-CUST-3 — liste les périodes (officielles + manuelles) de la famille (custody:view, séparée).
 *
 * @implements ProviderInterface<SchoolHolidayResource>
 */
final class SchoolHolidaysProviderState implements ProviderInterface
{
    public function __construct(
        private readonly CustodyAccess $access,
        private readonly SchoolHolidayRepository $holidays,
        private readonly CustodyPatternRepository $patterns,
        private readonly HolidayProposalRepository $proposals,
        private readonly HolidayPlanDraftRepository $drafts,
        private readonly HolidayPlanPresenter $presenter,
    ) {
    }

    /**
     * @return list<SchoolHolidayResource>
     */
    public function provide(Operation $operation, array $uriVariables = [], array $context = []): array
    {
        $ctx = $this->access->read();

        // Discussions et brouillons ne se montrent qu'aux deux parents du rythme.
        $pattern = $this->patterns->findOneByFamily($ctx->family);
        $negotiator = null !== CustodyAccess::slotOf($pattern, $ctx->membership);
        $open = $negotiator ? $this->proposals->findOpenByFamily($ctx->family) : [];
        $drafts = $negotiator ? $this->drafts->holidayIdsOf($ctx->family, $ctx->membership) : [];

        $out = [];
        foreach ($this->holidays->findByFamily($ctx->family) as $holiday) {
            $id = (string) $holiday->getId();
            $dto = SchoolHolidayResource::fromHoliday($holiday);
            $dto->planState = $this->presenter->state($holiday, $open[$id] ?? null, $pattern, $ctx->membership, isset($drafts[$id]));
            $out[] = $dto;
        }

        return $out;
    }
}
