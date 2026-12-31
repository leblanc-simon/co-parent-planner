<?php

declare(strict_types=1);

namespace App\Service\Custody;

use App\Enum\HolidayRuleKind;
use App\Exception\CustodyInputException;

/**
 * Valide les `params` d'une `HolidayRule` selon son `kind` (Lot 3 §5.1). 422 si incohérent.
 */
final class RuleValidator
{
    /** Modèles de pré-remplissage d'un planning `planned` (spec planning-vacances §3.3). */
    public const array TEMPLATES = ['split_50_50', 'fortnights', 'alternating_weeks', 'by_month', 'fixed_parent', 'bespoke'];

    /** Garde-fou : une période ne porte pas plus d'un passage par jour d'un mois. */
    public const int MAX_HANDOVERS = 31;

    /**
     * `$start`/`$end` sont les bornes de la période : un planning `planned` se valide contre elles
     * (un passage hors période n'a pas de sens).
     *
     * @param array<string, mixed> $params
     */
    public function validate(HolidayRuleKind $kind, array $params, ?\DateTimeImmutable $start = null, ?\DateTimeImmutable $end = null): void
    {
        if (HolidayRuleKind::Planned === $kind) {
            $this->validatePlanned($params, $start, $end);

            return;
        }

        $ok = match ($kind) {
            HolidayRuleKind::FixedParent => $this->slot($params['parent'] ?? null),
            HolidayRuleKind::Split5050 => $this->slot($params['firstHalf'] ?? null) && $this->slot($params['secondHalf'] ?? null),
            HolidayRuleKind::AlternatingWeeks => $this->slot($params['startParent'] ?? null),
            HolidayRuleKind::EveAlternating => $this->slot($params['evenParent'] ?? null),
            HolidayRuleKind::Custom => $this->validCustom($params['assignments'] ?? null),
        };

        if (!$ok) {
            throw new CustodyInputException('custody.error.rule_params_invalid');
        }
    }

    /**
     * Planning personnalisé : parent de départ, puis passages **strictement croissants** dans
     * `[début, fin[`. Le dernier jour est exclu : la sortie de vacances suit la convention du rythme.
     *
     * @param array<string, mixed> $params
     */
    private function validatePlanned(array $params, ?\DateTimeImmutable $start, ?\DateTimeImmutable $end): void
    {
        $template = $params['template'] ?? 'bespoke';
        $handovers = $params['handovers'] ?? [];
        if (null === $start || null === $end
            || !$this->slot($params['firstSlot'] ?? null)
            || !\in_array($template, self::TEMPLATES, true)
            || !\is_array($handovers) || !array_is_list($handovers) || \count($handovers) > self::MAX_HANDOVERS) {
            throw new CustodyInputException('custody.error.rule_params_invalid');
        }

        $startKey = $start->format('Y-m-d');
        $endKey = $end->format('Y-m-d');
        $previous = '';
        foreach ($handovers as $handover) {
            $date = \is_array($handover) ? ($handover['date'] ?? null) : null;
            $time = \is_array($handover) ? ($handover['time'] ?? null) : null;
            if (!\is_string($date) || !$this->validDate($date) || $date <= $previous || !$this->validTime($time)) {
                throw new CustodyInputException('custody.error.rule_params_invalid');
            }
            if ($date < $startKey || $date >= $endKey) {
                throw new CustodyInputException('custody.error.plan_handover_out_of_range');
            }
            $previous = $date;
        }
    }

    private function validDate(string $date): bool
    {
        $parsed = \DateTimeImmutable::createFromFormat('!Y-m-d', $date);

        return false !== $parsed && $parsed->format('Y-m-d') === $date;
    }

    /** `null` (heure de la famille) ou un `HH:MM` strictement dans la journée. */
    private function validTime(mixed $time): bool
    {
        if (null === $time) {
            return true;
        }
        if (!\is_string($time) || 1 !== preg_match('/^\d{2}:\d{2}$/', $time)) {
            return false;
        }
        $minutes = DaySegment::minutesOf($time);

        return null !== $minutes && $minutes > 0 && $minutes < DaySegment::MINUTES_PER_DAY;
    }

    private function slot(mixed $value): bool
    {
        return 'A' === $value || 'B' === $value;
    }

    private function validCustom(mixed $assignments): bool
    {
        if (!\is_array($assignments) || [] === $assignments) {
            return false;
        }
        foreach ($assignments as $date => $slot) {
            if (!\is_string($date) || 1 !== preg_match('/^\d{4}-\d{2}-\d{2}$/', $date) || !$this->slot($slot)) {
                return false;
            }
        }

        return true;
    }
}
