<?php

declare(strict_types=1);

namespace App\Service\Custody;

/**
 * Modèles de pré-remplissage d'un planning de vacances (spec planning-vacances §3.3). Un modèle ne
 * fait que **générer des passages** : le résultat est un planning `planned` ordinaire, que
 * l'utilisateur ajuste ensuite. Logique pure (sans BD).
 */
final class HolidayPlanTemplates
{
    /**
     * Un premier bloc peut être écourté d'au plus ce nombre de jours pour tomber sur le jour de
     * passage : des quinzaines qui commencent un lundi basculent le samedi 12 jours plus tard, pas
     * 19.
     */
    private const int FIRST_BLOCK_TOLERANCE = 3;

    /**
     * @param 'A'|'B' $firstSlot
     * @param int     $weekday   jour de passage, 0 = dimanche … 6 = samedi (convention du moteur)
     * @param ?string $time      heure des passages (`HH:MM`), `null` = heure de la famille
     *
     * @return array{template: string, firstSlot: string, handovers: list<array{date: string, time: ?string}>}
     */
    public function build(string $template, string $firstSlot, int $weekday, ?string $time, \DateTimeImmutable $start, \DateTimeImmutable $end): array
    {
        $start = self::day($start);
        $end = self::day($end);
        $dates = match ($template) {
            'split_50_50' => $this->split($weekday, $start, $end),
            'fortnights' => $this->every(14, $weekday, $start, $end),
            'alternating_weeks' => $this->every(7, $weekday, $start, $end),
            'by_month' => $this->byMonth($weekday, $start, $end),
            default => [],
        };

        return [
            'template' => $template,
            'firstSlot' => $firstSlot,
            'handovers' => array_map(static fn (string $date): array => ['date' => $date, 'time' => $time], $dates),
        ];
    }

    /**
     * Un passage au milieu de la période, ramené au jour de passage le plus proche.
     *
     * @return list<string>
     */
    private function split(int $weekday, \DateTimeImmutable $start, \DateTimeImmutable $end): array
    {
        $total = CustodyDateMath::daysBetween($start, $end) + 1;
        // Dernier jour de la première moitié : c'est lui qui porte le passage (convention de transmission).
        $middle = $start->modify('+'.max(0, intdiv($total, 2) - 1).' days');

        return $this->within([$this->nearest($middle, $weekday)], $start, $end);
    }

    /**
     * Un passage tous les `$period` jours, calé sur le jour de passage.
     *
     * @return list<string>
     */
    private function every(int $period, int $weekday, \DateTimeImmutable $start, \DateTimeImmutable $end): array
    {
        $cursor = $start->modify('+'.($period - self::FIRST_BLOCK_TOLERANCE).' days');
        $cursor = $cursor->modify('+'.((($weekday - CustodyDateMath::weekday($cursor)) + 7) % 7).' days');
        $dates = [];
        while ($cursor < $end) {
            $dates[] = $cursor;
            $cursor = $cursor->modify("+{$period} days");
        }

        return $this->within($dates, $start, $end);
    }

    /**
     * Un passage au jour de passage le plus proche de chaque 1ᵉʳ du mois compris dans la période.
     *
     * @return list<string>
     */
    private function byMonth(int $weekday, \DateTimeImmutable $start, \DateTimeImmutable $end): array
    {
        $dates = [];
        $first = $start->modify('first day of next month');
        while ($first <= $end) {
            // Le passage a lieu la veille du 1ᵉʳ : le mois suivant commence chez l'autre parent.
            $dates[] = $this->nearest($first->modify('-1 day'), $weekday);
            $first = $first->modify('first day of next month');
        }

        return $this->within($dates, $start, $end);
    }

    /** Date portant `$weekday` la plus proche de `$date` (à égalité : la plus tôt). */
    private function nearest(\DateTimeImmutable $date, int $weekday): \DateTimeImmutable
    {
        $forward = (($weekday - CustodyDateMath::weekday($date)) + 7) % 7;

        return $forward <= 3 ? $date->modify("+{$forward} days") : $date->modify('-'.(7 - $forward).' days');
    }

    /**
     * Ne garde que les passages de `[début, fin[`, uniques et triés.
     *
     * @param list<\DateTimeImmutable> $dates
     *
     * @return list<string>
     */
    private function within(array $dates, \DateTimeImmutable $start, \DateTimeImmutable $end): array
    {
        $keys = [];
        foreach ($dates as $date) {
            if ($date >= $start && $date < $end) {
                $keys[$date->format('Y-m-d')] = true;
            }
        }
        ksort($keys);

        return array_keys($keys);
    }

    private static function day(\DateTimeImmutable $date): \DateTimeImmutable
    {
        $day = \DateTimeImmutable::createFromFormat('!Y-m-d', $date->format('Y-m-d'), new \DateTimeZone('UTC'));
        \assert(false !== $day);

        return $day;
    }
}
