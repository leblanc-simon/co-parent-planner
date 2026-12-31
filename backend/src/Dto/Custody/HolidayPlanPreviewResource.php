<?php

declare(strict_types=1);

namespace App\Dto\Custody;

use ApiPlatform\Metadata\ApiResource;
use ApiPlatform\Metadata\Post;
use App\Service\Custody\HolidayPlanPreview;
use App\State\Custody\PreviewHolidayPlanProcessor;

/**
 * Aperçu d'un planning de vacances, calculé par le moteur **sans rien écrire** (spec
 * planning-vacances §3.4) : ce que le calendrier affichera si ce planning est appliqué.
 */
#[ApiResource(
    shortName: 'HolidayPlanPreview',
    operations: [
        new Post(
            uriTemplate: '/holidays/{id}/plan/preview',
            status: 200,
            input: HolidayPlanPreviewRequest::class,
            read: false,
            processor: PreviewHolidayPlanProcessor::class,
        ),
    ],
)]
class HolidayPlanPreviewResource
{
    /** Identifiant de la période. */
    public string $id = '';

    /**
     * Le planning prévisualisé, normalisé (passages triés) — à renvoyer tel quel pour l'appliquer.
     *
     * @var array{template: string, firstSlot: string, handovers: list<array{date: string, time: string|null}>}
     */
    public array $plan = ['template' => 'bespoke', 'firstSlot' => 'A', 'handovers' => []];

    /**
     * Le planning en vigueur relu sous la même forme ; `null` si la période n'a pas de règle.
     *
     * @var array{template: string, firstSlot: string, handovers: list<array{date: string, time: string|null}>}|null
     */
    public ?array $currentPlan = null;

    /**
     * Un élément par jour de la période ; `slot` est le parent à qui le jour est **compté**.
     *
     * @var list<array{date: string, slot: string}>
     */
    public array $days = [];

    /**
     * Plages successives. `endDate` est le jour du passage, où commence aussi la plage suivante.
     *
     * @var list<array{slot: string, startDate: string, endDate: string}>
     */
    public array $blocks = [];

    public int $countA = 0;

    public int $countB = 0;

    /**
     * Écarts avec le planning en vigueur (règle posée, sinon rythme), en jours comptés.
     *
     * @var list<array{startDate: string, endDate: string, fromSlot: string, toSlot: string}>
     */
    public array $changes = [];

    /**
     * Contraintes que ce planning contrarie : leur auteur souhaite avoir les enfants, et ces jours
     * sont comptés à l'autre parent. Purement indicatif. Vide pour le rôle enfant.
     *
     * @var list<array{constraintId: string, startDate: string, endDate: string}>
     */
    public array $conflicts = [];

    /**
     * @param array{template: string, firstSlot: string, handovers: list<array{date: string, time: string|null}>}|null $currentPlan
     * @param array<string, list<array{startDate: string, endDate: string}>>                                           $conflicts
     */
    public static function fromPreview(string $holidayId, HolidayPlanPreview $preview, ?array $currentPlan, array $conflicts = []): self
    {
        $dto = new self();
        $dto->id = $holidayId;
        $dto->plan = $preview->plan;
        $dto->currentPlan = $currentPlan;
        foreach ($preview->days as $date => $slot) {
            $dto->days[] = ['date' => $date, 'slot' => $slot];
        }
        $dto->blocks = $preview->blocks;
        $dto->countA = $preview->countA;
        $dto->countB = $preview->countB;
        $dto->changes = $preview->changes;
        foreach ($conflicts as $constraintId => $ranges) {
            foreach ($ranges as $range) {
                $dto->conflicts[] = ['constraintId' => (string) $constraintId, ...$range];
            }
        }

        return $dto;
    }
}
