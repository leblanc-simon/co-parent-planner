<?php

declare(strict_types=1);

namespace App\Service\Custody;

use App\Entity\CustodyPattern;
use App\Entity\HolidayProposal;
use App\Entity\HolidayProposalVersion;
use App\Entity\Membership;
use App\Entity\SchoolHoliday;
use App\Security\Custody\CustodyAccess;
use Symfony\Component\Clock\ClockInterface;

/**
 * Lecture d'une période pour l'API comme pour le web (spec planning-vacances §3.1) : son **état**,
 * dérivé et jamais stocké, et le fil d'une discussion version par version, chacune avec son
 * décompte et ce qu'elle change par rapport à la précédente.
 */
final class HolidayPlanPresenter
{
    public const string TO_PLAN = 'to_plan';
    public const string DRAFT = 'draft';
    public const string AWAITING_ME = 'awaiting_me';
    public const string AWAITING_OTHER = 'awaiting_other';
    public const string PLANNED = 'planned';
    public const string PAST = 'past';

    public function __construct(
        private readonly HolidayPlanPreviewer $previewer,
        private readonly ClockInterface $clock,
    ) {
    }

    /**
     * État de la période **vu par ce membre**. Une discussion n'existe que pour les deux parents
     * du rythme : tout autre membre voit le planning en vigueur, comme si de rien n'était.
     * `$hasDraft` : ce membre a un brouillon privé sur la période.
     */
    public function state(SchoolHoliday $holiday, ?HolidayProposal $open, ?CustodyPattern $pattern, Membership $viewer, bool $hasDraft = false): string
    {
        $today = $this->clock->now()->setTimezone(new \DateTimeZone($holiday->getFamily()->getTimezone()))->format('Y-m-d');
        if ($holiday->getEndDate()->format('Y-m-d') < $today) {
            return self::PAST;
        }
        if (null !== $open && null !== CustodyAccess::slotOf($pattern, $viewer)) {
            $mine = true === $open->lastVersion()?->getAuthorMembership()?->getId()->equals($viewer->getId());

            return $mine ? self::AWAITING_OTHER : self::AWAITING_ME;
        }
        // Hors discussion, un brouillon en cours prime : c'est le geste que son auteur a laissé en plan.
        if ($hasDraft) {
            return self::DRAFT;
        }

        return null !== $holiday->getRule() ? self::PLANNED : self::TO_PLAN;
    }

    /**
     * Le fil, dans l'ordre d'envoi. La première version se compare au planning en vigueur, les
     * suivantes à celle qui les précède — c'est ce que l'autre parent veut savoir en la lisant.
     *
     * @return list<array{version: HolidayProposalVersion, authorSlot: 'A'|'B'|null, preview: HolidayPlanPreview, changes: list<array{startDate: string, endDate: string, fromSlot: string, toSlot: string}>}>
     */
    public function thread(CustodyPattern $pattern, HolidayProposal $proposal): array
    {
        $holiday = $proposal->getSchoolHoliday();
        $thread = [];
        $previous = null;
        foreach ($proposal->getVersions() as $version) {
            $preview = $this->previewer->preview($pattern, $holiday, $version->getPlan());
            $thread[] = [
                'version' => $version,
                'authorSlot' => CustodyAccess::slotOf($pattern, $version->getAuthorMembership()),
                'preview' => $preview,
                'changes' => null === $previous ? $preview->changes : HolidayPlanPreviewer::changes($previous->days, $preview->days),
            ];
            $previous = $preview;
        }

        return $thread;
    }
}
