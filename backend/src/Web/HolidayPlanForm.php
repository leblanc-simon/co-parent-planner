<?php

declare(strict_types=1);

namespace App\Web;

use App\Entity\CustodyPattern;
use App\Entity\SchoolHoliday;
use App\Service\Custody\CustodyDateMath;
use App\Service\Custody\DaySegment;
use App\Service\Custody\HolidayPlanTemplates;
use App\Service\Custody\RuleValidator;

/**
 * État de l'éditeur de planning de vacances, relu depuis la **chaîne de requête** (spec
 * planning-vacances §8.2). L'éditeur est un formulaire `GET` : chaque geste (choisir un modèle,
 * déplacer un passage, en ajouter ou en retirer un) recharge le cadre avec le planning recalculé
 * par le serveur. Rien n'est écrit ; l'application passe par l'API.
 *
 * Champs lus : `template` (bouton de modèle), `first`, `weekday`, `time`, `tpl` (modèle courant),
 * `d[]`/`t[]` (passages), `op` (`add`, `remove-N`).
 */
final class HolidayPlanForm
{
    /**
     * @param array{template: string, firstSlot: string, handovers: list<array{date: string, time: ?string}>}|null $plan    `null` : rien n'est encore planifié
     * @param int                                                                                                  $weekday jour de passage des modèles (0 = dimanche)
     * @param string                                                                                               $time    heure des modèles, `''` = celle de la famille
     */
    private function __construct(
        public readonly ?array $plan,
        public readonly string $firstSlot,
        public readonly int $weekday,
        public readonly string $time,
    ) {
    }

    /**
     * @param array<string, mixed>                                                                                 $query
     * @param array{template: string, firstSlot: string, handovers: list<array{date: string, time: ?string}>}|null $current planning en vigueur, point de départ sans saisie
     */
    public static function fromQuery(array $query, SchoolHoliday $holiday, CustodyPattern $pattern, HolidayPlanTemplates $templates, ?array $current): self
    {
        $first = 'B' === ($query['first'] ?? $current['firstSlot'] ?? 'A') ? 'B' : 'A';
        $weekdayRaw = $query['weekday'] ?? null;
        $weekday = \is_string($weekdayRaw) && 1 === preg_match('/^[0-6]$/', $weekdayRaw) ? (int) $weekdayRaw : $pattern->getHandoverWeekday();
        $timeRaw = $query['time'] ?? '';
        // Le champ est pré-rempli avec l'heure de la famille : la renvoyer telle quelle ne demande
        // pas une heure propre, les passages continuent de suivre le rythme.
        $time = \is_string($timeRaw) && self::validTime($timeRaw) && $timeRaw !== $pattern->getHandoverTime() ? $timeRaw : '';
        $start = $holiday->getStartDate();
        $end = $holiday->getEndDate();
        $unroll = static fn (string $template): array => $templates->build($template, $first, $weekday, '' === $time ? null : $time, $start, $end);

        // 1. Un modèle vient d'être choisi : il remplace les passages.
        $template = $query['template'] ?? null;
        if (\is_string($template) && \in_array($template, RuleValidator::TEMPLATES, true)) {
            return new self($unroll($template), $first, $weekday, $time);
        }

        // 2. Les passages ont été saisis ou ajustés.
        if (isset($query['d']) || isset($query['op'])) {
            $handovers = self::handovers($query, $holiday);
            $tpl = $query['tpl'] ?? null;
            // Le modèle reste affiché tant que les passages sont exactement les siens.
            $kept = \is_string($tpl) && \in_array($tpl, RuleValidator::TEMPLATES, true) && $unroll($tpl)['handovers'] === $handovers;

            return new self(['template' => $kept ? $tpl : 'bespoke', 'firstSlot' => $first, 'handovers' => $handovers], $first, $weekday, $time);
        }

        // 3. Ouverture de l'éditeur : le planning en vigueur, s'il existe.
        return new self(null === $current ? null : ['firstSlot' => $first] + $current, $first, $weekday, $time);
    }

    /**
     * Passages saisis, triés et dédoublonnés par date. Les lignes sans date sont ignorées ; les
     * valeurs invalides sont **conservées** pour que le validateur les signale plutôt que de les
     * faire disparaître sous les yeux de l'utilisateur.
     *
     * @param array<string, mixed> $query
     *
     * @return list<array{date: string, time: ?string}>
     */
    private static function handovers(array $query, SchoolHoliday $holiday): array
    {
        $dates = \is_array($query['d'] ?? null) ? array_values($query['d']) : [];
        $times = \is_array($query['t'] ?? null) ? array_values($query['t']) : [];
        $op = \is_string($query['op'] ?? null) ? $query['op'] : '';
        $removed = 1 === preg_match('/^remove-(\d+)$/', $op, $m) ? (int) $m[1] : null;

        $byDate = [];
        foreach ($dates as $i => $date) {
            if ($i === $removed || !\is_string($date) || '' === $date) {
                continue;
            }
            $time = $times[$i] ?? '';
            $byDate[$date] = \is_string($time) && '' !== $time ? $time : null;
        }
        if ('add' === $op) {
            $suggested = self::suggest(array_keys($byDate), $holiday);
            if (null !== $suggested && !\array_key_exists($suggested, $byDate)) {
                $byDate[$suggested] = null;
            }
        }
        ksort($byDate);

        $handovers = [];
        foreach ($byDate as $date => $time) {
            $handovers[] = ['date' => (string) $date, 'time' => $time];
        }

        return $handovers;
    }

    /**
     * Date proposée pour un nouveau passage : une semaine après le dernier, ou le milieu de la
     * période s'il n'y en a aucun — toujours avant le dernier jour.
     *
     * @param list<int|string> $dates
     */
    private static function suggest(array $dates, SchoolHoliday $holiday): ?string
    {
        $start = $holiday->getStartDate();
        $lastAllowed = $holiday->getEndDate()->modify('-1 day');
        if ($lastAllowed < $start) {
            return null;
        }
        sort($dates);
        $last = [] === $dates ? false : \DateTimeImmutable::createFromFormat('!Y-m-d', (string) end($dates));
        $candidate = false === $last
            ? $start->modify('+'.intdiv(CustodyDateMath::daysBetween($start, $lastAllowed), 2).' days')
            : $last->modify('+7 days');

        return min($candidate->format('Y-m-d'), $lastAllowed->format('Y-m-d'));
    }

    private static function validTime(string $time): bool
    {
        $minutes = 1 === preg_match('/^\d{2}:\d{2}$/', $time) ? DaySegment::minutesOf($time) : null;

        return null !== $minutes && $minutes > 0 && $minutes < DaySegment::MINUTES_PER_DAY;
    }
}
