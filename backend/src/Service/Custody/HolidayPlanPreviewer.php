<?php

declare(strict_types=1);

namespace App\Service\Custody;

use App\Entity\CustodyPattern;
use App\Entity\SchoolHoliday;
use App\Enum\CustodyDaySource;
use App\Enum\HolidayRuleKind;

/**
 * Calcule ce qu'un planning de vacances donnera **sans rien écrire** (spec planning-vacances §3.4) :
 * attribution jour par jour, décompte par parent, écarts avec le planning en vigueur.
 *
 * Il s'appuie sur les classes mêmes du moteur (`HolidayRuleResolver`, `DaySegments`) : l'écran
 * n'explique jamais un planning autrement que `CustodyGenerator` ne le matérialisera. Les
 * exceptions ne sont pas superposées — elles restent prioritaires et se lisent sur le calendrier.
 */
final class HolidayPlanPreviewer
{
    public function __construct(
        private readonly HolidayRuleResolver $rules,
        private readonly BasePatternResolver $base,
    ) {
    }

    /**
     * @param array<string, mixed> $plan planning `planned` **déjà validé** (`RuleValidator`)
     */
    public function preview(CustodyPattern $pattern, SchoolHoliday $holiday, array $plan): HolidayPlanPreview
    {
        $start = $holiday->getStartDate();
        $end = $holiday->getEndDate();
        $nominal = $this->rules->assignments(HolidayRuleKind::Planned, $plan, $start, $end);
        $days = $this->countedDays(
            $pattern,
            $nominal,
            $this->rules->handoverMinutes(HolidayRuleKind::Planned, $plan, $start, $end),
            $end,
        );

        return new HolidayPlanPreview(
            self::normalize($plan),
            $days,
            self::blocks($nominal),
            \count(array_keys($days, 'A', true)),
            \count(array_keys($days, 'B', true)),
            self::changes($this->currentDays($pattern, $holiday), $days),
        );
    }

    /**
     * Le planning en vigueur relu comme un planning `planned` — point de départ de l'éditeur pour
     * une période qui porte une règle d'un genre historique. `null` sans règle.
     *
     * @return array{template: string, firstSlot: string, handovers: list<array{date: string, time: ?string}>}|null
     */
    public function currentPlan(CustodyPattern $pattern, SchoolHoliday $holiday): ?array
    {
        $rule = $holiday->getRule();
        if (null === $rule) {
            return null;
        }
        if (HolidayRuleKind::Planned === $rule->getKind()) {
            return self::normalize($rule->getParams());
        }

        $nominal = $this->currentNominal($pattern, $holiday);
        $dates = array_keys($nominal);
        $handovers = [];
        foreach ($dates as $i => $date) {
            $next = $dates[$i + 1] ?? null;
            if (null !== $next && $nominal[$next] !== $nominal[$date]) {
                $handovers[] = ['date' => $date, 'time' => null];
            }
        }

        return [
            'template' => match ($rule->getKind()) {
                HolidayRuleKind::AlternatingWeeks => 'alternating_weeks',
                HolidayRuleKind::Split5050 => 'split_50_50',
                HolidayRuleKind::FixedParent => 'fixed_parent',
                default => 'bespoke',
            },
            'firstSlot' => [] === $dates ? 'A' : $nominal[$dates[0]],
            'handovers' => $handovers,
        ];
    }

    /**
     * Jours comptés du planning **en vigueur** sur la période : la règle posée, sinon le rythme.
     *
     * @return array<string, string>
     */
    private function currentDays(CustodyPattern $pattern, SchoolHoliday $holiday): array
    {
        $rule = $holiday->getRule();
        $handovers = null === $rule ? [] : $this->rules->handoverMinutes(
            $rule->getKind(),
            $rule->getParams(),
            $holiday->getStartDate(),
            $holiday->getEndDate(),
        );

        return $this->countedDays($pattern, $this->currentNominal($pattern, $holiday), $handovers, $holiday->getEndDate());
    }

    /**
     * Attribution nominale en vigueur : le rythme, recouvert par la règle de la période.
     *
     * @return array<string, string>
     */
    private function currentNominal(CustodyPattern $pattern, SchoolHoliday $holiday): array
    {
        $start = $holiday->getStartDate();
        $end = $holiday->getEndDate();
        $nominal = [];
        for ($cursor = self::day($start), $last = self::day($end); $cursor <= $last; $cursor = $cursor->modify('+1 day')) {
            $nominal[$cursor->format('Y-m-d')] = $this->base->slotFor($pattern, $cursor);
        }
        $rule = $holiday->getRule();
        if (null !== $rule) {
            foreach ($this->rules->assignments($rule->getKind(), $rule->getParams(), $start, $end) as $date => $slot) {
                $nominal[$date] = $slot;
            }
        }

        return $nominal;
    }

    /**
     * Passe du nominal au jour **compté** : chaque journée est découpée à son heure de passage
     * (convention de transmission), puis créditée au parent majoritaire — la règle du moteur.
     *
     * @param array<string, string> $nominal   'Y-m-d' → créneau, sur toute la période
     * @param array<string, int>    $handovers heures propres aux jours de passage
     *
     * @return array<string, string>
     */
    private function countedDays(CustodyPattern $pattern, array $nominal, array $handovers, \DateTimeImmutable $end): array
    {
        $default = DaySegment::minutesOf($pattern->getHandoverTime());
        // Le lendemain du dernier jour revient au rythme : c'est lui qui clôt la dernière journée.
        $after = $this->base->slotFor($pattern, self::day($end)->modify('+1 day'));
        $dates = array_keys($nominal);
        $days = [];
        foreach ($dates as $i => $date) {
            $next = isset($dates[$i + 1]) ? $nominal[$dates[$i + 1]] : $after;
            $segments = DaySegments::nominal(
                $nominal[$date],
                $next,
                $handovers[$date] ?? $default,
                CustodyDaySource::Holiday,
                CustodyDaySource::Holiday,
            );
            $days[$date] = $segments->majorityParentId() ?? $nominal[$date];
        }

        return $days;
    }

    /**
     * Plages nominales successives. Le jour du passage ferme une plage et ouvre la suivante.
     *
     * @param array<string, string> $nominal
     *
     * @return list<array{slot: string, startDate: string, endDate: string}>
     */
    private static function blocks(array $nominal): array
    {
        $blocks = [];
        $current = null;
        foreach ($nominal as $date => $slot) {
            if (null !== $current && $current['slot'] !== $slot) {
                $blocks[] = $current;
                // Le jour du passage (dernier jour de la plage close) ouvre la plage suivante.
                $current = ['slot' => $slot, 'startDate' => $current['endDate'], 'endDate' => $date];
                continue;
            }
            $current = ['slot' => $slot, 'startDate' => $current['startDate'] ?? $date, 'endDate' => $date];
        }
        if (null !== $current) {
            $blocks[] = $current;
        }

        return $blocks;
    }

    /**
     * Écarts entre deux attributions, regroupés en plages contiguës de même sens.
     *
     * @param array<string, string> $before
     * @param array<string, string> $after
     *
     * @return list<array{startDate: string, endDate: string, fromSlot: string, toSlot: string}>
     */
    public static function changes(array $before, array $after): array
    {
        $changes = [];
        $open = false;
        foreach ($after as $date => $slot) {
            $from = $before[$date] ?? $slot;
            if ($from === $slot) {
                $open = false;
                continue;
            }
            $last = array_key_last($changes);
            if ($open && null !== $last && $changes[$last]['toSlot'] === $slot) {
                $changes[$last]['endDate'] = $date;
            } else {
                $changes[] = ['startDate' => $date, 'endDate' => $date, 'fromSlot' => $from, 'toSlot' => $slot];
            }
            $open = true;
        }

        return $changes;
    }

    /**
     * @param array<string, mixed> $plan
     *
     * @return array{template: string, firstSlot: string, handovers: list<array{date: string, time: ?string}>}
     */
    public static function normalize(array $plan): array
    {
        $template = $plan['template'] ?? 'bespoke';
        $handovers = [];
        foreach (HolidayRuleResolver::handovers($plan) as $date => $time) {
            $handovers[] = ['date' => $date, 'time' => $time];
        }

        return [
            'template' => \is_string($template) ? $template : 'bespoke',
            'firstSlot' => 'B' === ($plan['firstSlot'] ?? 'A') ? 'B' : 'A',
            'handovers' => $handovers,
        ];
    }

    private static function day(\DateTimeImmutable $date): \DateTimeImmutable
    {
        $day = \DateTimeImmutable::createFromFormat('!Y-m-d', $date->format('Y-m-d'), new \DateTimeZone('UTC'));
        \assert(false !== $day);

        return $day;
    }
}
