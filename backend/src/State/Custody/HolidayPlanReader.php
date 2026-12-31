<?php

declare(strict_types=1);

namespace App\State\Custody;

use App\Dto\Custody\HolidayPlanResource;
use App\Entity\Membership;
use App\Entity\SchoolHoliday;
use App\Repository\CustodyPatternRepository;
use App\Repository\HolidayPlanDraftRepository;
use App\Repository\HolidayProposalRepository;
use App\Security\Custody\CustodyAccess;
use App\Service\Custody\HolidayPlanNegotiation;
use App\Service\Custody\HolidayPlanPresenter;
use App\Service\Custody\HolidayPlanPreviewer;

/**
 * Compose la ressource `HolidayPlan` pour un membre donné. La discussion n'est jointe que pour
 * les deux parents du rythme : la vérification porte sur la ressource, pas sur la route.
 */
final class HolidayPlanReader
{
    public function __construct(
        private readonly CustodyPatternRepository $patterns,
        private readonly HolidayProposalRepository $proposals,
        private readonly HolidayPlanDraftRepository $drafts,
        private readonly HolidayPlanPresenter $presenter,
        private readonly HolidayPlanPreviewer $previewer,
    ) {
    }

    public function read(SchoolHoliday $holiday, Membership $viewer): HolidayPlanResource
    {
        $pattern = $this->patterns->findOneByFamily($holiday->getFamily());
        $negotiator = null !== CustodyAccess::slotOf($pattern, $viewer);
        $open = $negotiator ? $this->proposals->findOpen($holiday) : null;

        $dto = new HolidayPlanResource();
        $dto->id = (string) $holiday->getId();
        $draft = $negotiator ? $this->drafts->findOwn($holiday, $viewer) : null;
        $dto->state = $this->presenter->state($holiday, $open, $pattern, $viewer, null !== $draft);
        $dto->ruleKind = $holiday->getRule()?->getKind()->value;
        $dto->currentPlan = null === $pattern ? null : $this->previewer->currentPlan($pattern, $holiday);
        $dto->canNegotiate = $negotiator;
        $dto->canPropose = null !== HolidayPlanNegotiation::counterpart($pattern, $viewer);
        if (null !== $draft) {
            $dto->draft = [
                'plan' => $draft->getPlan(),
                'note' => $draft->getNote(),
                'updatedAt' => $draft->getUpdatedAt()->format(\DateTimeInterface::ATOM),
            ];
        }
        if (null !== $open && null !== $pattern) {
            $versions = [];
            foreach ($this->presenter->thread($pattern, $open) as $entry) {
                $version = $entry['version'];
                $versions[] = [
                    'number' => $version->getNumber(),
                    'authorMembershipId' => $version->getAuthorMembership() ? (string) $version->getAuthorMembership()->getId() : null,
                    'authorSlot' => $entry['authorSlot'],
                    'plan' => $version->getPlan(),
                    'note' => $version->getNote(),
                    'sentAt' => $version->getSentAt()->format(\DateTimeInterface::ATOM),
                    'countA' => $entry['preview']->countA,
                    'countB' => $entry['preview']->countB,
                    'changes' => $entry['changes'],
                ];
            }
            $dto->discussion = ['id' => (string) $open->getId(), 'versions' => $versions];
        }

        return $dto;
    }
}
