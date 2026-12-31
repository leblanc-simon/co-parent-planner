<?php

declare(strict_types=1);

namespace App\Dto\Custody;

/**
 * Demande d'aperçu d'un planning de vacances (spec planning-vacances §4). Deux formes :
 * un `plan` complet (l'éditeur après un ajustement), ou un `template` à dérouler sur la période.
 */
final class HolidayPlanPreviewRequest
{
    /**
     * Planning à prévisualiser : `{template, firstSlot, handovers: [{date, time}]}`. Prioritaire sur
     * `template`.
     *
     * @var array<string, mixed>|null
     */
    public ?array $plan = null;

    /** Modèle à dérouler : `split_50_50`, `fortnights`, `alternating_weeks`, `by_month`, `fixed_parent`, `bespoke`. */
    public ?string $template = null;

    /** Parent chez qui la période commence (`A` | `B`) — pour `template`. */
    public ?string $firstSlot = null;

    /** Jour de passage, 0 = dimanche … 6 = samedi — pour `template`. Défaut : celui du rythme. */
    public ?int $weekday = null;

    /** Heure des passages (`HH:MM`) — pour `template`. Absente : celle du rythme. */
    public ?string $time = null;
}
