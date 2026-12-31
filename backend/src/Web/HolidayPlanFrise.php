<?php

declare(strict_types=1);

namespace App\Web;

use App\Entity\CustodyException;
use App\Entity\SchoolHoliday;
use App\Service\Custody\CustodyDateMath;
use App\Service\Custody\HolidayPlanPreview;

/**
 * Géométrie de la frise d'un planning de vacances (spec planning-vacances §8.2) : tout est exprimé
 * en **jours** et en **pourcentages de la période**, pour que le gabarit n'ait aucun calcul de date
 * à faire. Aucun libellé ici — les dates sont rendues et traduites par le gabarit.
 */
final class HolidayPlanFrise
{
    /**
     * @param list<CustodyException> $exceptions exceptions qui recoupent la période
     *
     * @return array{
     *     total: int,
     *     segments: list<array{slot: string, startDate: string, endDate: string, days: int}>,
     *     handles: list<array{index: int, left: float}>,
     *     months: list<array{date: string, left: float}>,
     *     weeks: float,
     *     exceptions: list<array{startDate: string, endDate: string, left: float, width: float}>
     * }
     */
    public static function build(SchoolHoliday $holiday, HolidayPlanPreview $preview, array $exceptions): array
    {
        $start = $holiday->getStartDate();
        $end = $holiday->getEndDate();
        $total = CustodyDateMath::daysBetween($start, $end) + 1;
        $pct = static fn (int $days): float => round($days / $total * 100, 3);

        $segments = [];
        $handles = [];
        $covered = 0;
        foreach ($preview->blocks as $i => $block) {
            // Le jour du passage ferme une plage et ouvre la suivante : il n'est compté qu'une fois,
            // dans la plage qu'il ferme.
            $days = CustodyDateMath::daysBetween(new \DateTimeImmutable($block['startDate']), new \DateTimeImmutable($block['endDate'])) + (0 === $i ? 1 : 0);
            $segments[] = $block + ['days' => $days];
            $covered += $days;
            if ($covered < $total) {
                $handles[] = ['index' => $i, 'left' => $pct($covered)];
            }
        }

        $months = [['date' => $start->format('Y-m-d'), 'left' => 0.0]];
        for ($first = $start->modify('first day of next month'); $first <= $end; $first = $first->modify('first day of next month')) {
            $months[] = ['date' => $first->format('Y-m-d'), 'left' => $pct(CustodyDateMath::daysBetween($start, $first))];
        }

        $bands = [];
        foreach ($exceptions as $exception) {
            $from = max($start, $exception->getStartDate());
            $to = min($end, $exception->getEndDate());
            if ($from > $to) {
                continue;
            }
            $bands[] = [
                'startDate' => $from->format('Y-m-d'),
                'endDate' => $to->format('Y-m-d'),
                'left' => $pct(CustodyDateMath::daysBetween($start, $from)),
                'width' => $pct(CustodyDateMath::daysBetween($from, $to) + 1),
            ];
        }

        return [
            'total' => $total,
            'segments' => $segments,
            'handles' => $handles,
            'months' => $months,
            'weeks' => $pct(7),
            'exceptions' => $bands,
        ];
    }
}
