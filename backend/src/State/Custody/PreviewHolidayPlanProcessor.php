<?php

declare(strict_types=1);

namespace App\State\Custody;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProcessorInterface;
use App\Dto\Custody\HolidayPlanPreviewRequest;
use App\Dto\Custody\HolidayPlanPreviewResource;
use App\Enum\HolidayRuleKind;
use App\Exception\CustodyInputException;
use App\Exception\CustodyNotFoundException;
use App\Repository\CustodyPatternRepository;
use App\Repository\HolidayConstraintRepository;
use App\Repository\SchoolHolidayRepository;
use App\Security\Custody\CustodyAccess;
use App\Service\Custody\DaySegment;
use App\Service\Custody\HolidayConstraintConflicts;
use App\Service\Custody\HolidayPlanPreviewer;
use App\Service\Custody\HolidayPlanTemplates;
use App\Service\Custody\RuleValidator;

/**
 * Aperçu d'un planning de vacances (spec planning-vacances §4) — `custody:edit`, aucune écriture.
 * Le planning est validé comme à l'application : un aperçu accepté s'applique sans surprise.
 *
 * @implements ProcessorInterface<HolidayPlanPreviewRequest, HolidayPlanPreviewResource>
 */
final class PreviewHolidayPlanProcessor implements ProcessorInterface
{
    public function __construct(
        private readonly CustodyAccess $access,
        private readonly SchoolHolidayRepository $holidays,
        private readonly CustodyPatternRepository $patterns,
        private readonly RuleValidator $validator,
        private readonly HolidayPlanTemplates $templates,
        private readonly HolidayPlanPreviewer $previewer,
        private readonly HolidayConstraintRepository $constraints,
        private readonly HolidayConstraintConflicts $conflicts,
    ) {
    }

    public function process(mixed $data, Operation $operation, array $uriVariables = [], array $context = []): HolidayPlanPreviewResource
    {
        \assert($data instanceof HolidayPlanPreviewRequest);
        $ctx = $this->access->write();
        $holiday = $this->holidays->findInFamily($uriVariables['id'] ?? null, $ctx->family) ?? throw new CustodyNotFoundException();
        // Sans rythme, il n'y a ni parents A/B ni heure de passage : rien à prévisualiser.
        $pattern = $this->patterns->findOneByFamily($ctx->family) ?? throw new CustodyInputException('custody.error.plan_pattern_required');

        $plan = $data->plan ?? $this->fromTemplate($data, $pattern->getHandoverWeekday(), $holiday->getStartDate(), $holiday->getEndDate());
        $this->validator->validate(HolidayRuleKind::Planned, $plan, $holiday->getStartDate(), $holiday->getEndDate());

        $preview = $this->previewer->preview($pattern, $holiday, $plan);

        return HolidayPlanPreviewResource::fromPreview(
            (string) $holiday->getId(),
            $preview,
            $this->previewer->currentPlan($pattern, $holiday),
            // Les contraintes ne se montrent jamais au rôle enfant, leurs conflits non plus.
            $ctx->membership->getRole()->isChild()
                ? []
                : $this->conflicts->find($pattern, $this->constraints->findByHoliday($holiday), $preview->days),
        );
    }

    /**
     * @return array<string, mixed>
     */
    private function fromTemplate(HolidayPlanPreviewRequest $data, int $defaultWeekday, \DateTimeImmutable $start, \DateTimeImmutable $end): array
    {
        $weekday = $data->weekday ?? $defaultWeekday;
        if (!\in_array($data->template, RuleValidator::TEMPLATES, true)
            || !\in_array($data->firstSlot, ['A', 'B'], true)
            || $weekday < 0 || $weekday > 6) {
            throw new CustodyInputException('custody.error.rule_params_invalid');
        }
        if (null !== $data->time && null === DaySegment::minutesOf($data->time)) {
            throw new CustodyInputException('custody.error.time_invalid');
        }

        return $this->templates->build($data->template, $data->firstSlot, $weekday, $data->time, $start, $end);
    }
}
