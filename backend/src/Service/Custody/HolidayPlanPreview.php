<?php

declare(strict_types=1);

namespace App\Service\Custody;

/**
 * Aperçu d'un planning de vacances, tel que le moteur le générera (spec planning-vacances §3.4).
 * Ne porte que des dates et des créneaux `A`/`B` : les libellés sont l'affaire des gabarits.
 */
final readonly class HolidayPlanPreview
{
    /**
     * @param array{template: string, firstSlot: string, handovers: list<array{date: string, time: ?string}>} $plan
     * @param array<string, string>                                                                           $days    'Y-m-d' → créneau à qui le jour est **compté** (parent majoritaire en heures)
     * @param list<array{slot: string, startDate: string, endDate: string}>                                   $blocks  plages successives ; `endDate` est le jour du passage, où commence aussi la plage suivante
     * @param list<array{startDate: string, endDate: string, fromSlot: string, toSlot: string}>               $changes écarts avec le planning en vigueur, en jours comptés
     */
    public function __construct(
        public array $plan,
        public array $days,
        public array $blocks,
        public int $countA,
        public int $countB,
        public array $changes,
    ) {
    }
}
