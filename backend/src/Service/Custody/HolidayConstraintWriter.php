<?php

declare(strict_types=1);

namespace App\Service\Custody;

use App\Dto\Custody\HolidayConstraintRequest;
use App\Entity\Child;
use App\Entity\HolidayConstraint;
use App\Enum\HolidayConstraintKind;
use App\Exception\CustodyInputException;
use App\Repository\ChildRepository;
use Symfony\Component\Uid\Uuid;

/**
 * Valide une saisie de contrainte de vacances et la reporte sur l'entité (création comme
 * remplacement). Toutes les erreurs sont des clés i18n `custody.error.*`.
 */
final class HolidayConstraintWriter
{
    public const int MAX_LABEL = 120;

    public function __construct(private readonly ChildRepository $children)
    {
    }

    public function apply(HolidayConstraint $constraint, HolidayConstraintRequest $data): void
    {
        $holiday = $constraint->getSchoolHoliday();
        $label = trim((string) $data->label);
        if ('' === $label || mb_strlen($label) > self::MAX_LABEL) {
            throw new CustodyInputException('custody.error.constraint_label_invalid');
        }
        $kind = HolidayConstraintKind::tryFrom((string) $data->kind) ?? throw new CustodyInputException('custody.error.constraint_kind_invalid');
        $start = self::date($data->startDate);
        $end = self::date($data->endDate);
        if ($end < $start) {
            throw new CustodyInputException('custody.error.range_invalid');
        }
        // La plage doit recouper la période : une contrainte hors vacances n'y a pas sa place.
        if ($end->format('Y-m-d') < $holiday->getStartDate()->format('Y-m-d')
            || $start->format('Y-m-d') > $holiday->getEndDate()->format('Y-m-d')) {
            throw new CustodyInputException('custody.error.constraint_out_of_period');
        }

        $constraint
            ->setLabel($label)
            ->setKind($kind)
            ->setStartDate($start)
            ->setEndDate($end)
            ->setNeedsCustody($data->needsCustody)
            ->setChild($this->child($data->childId, $constraint));
    }

    private function child(?string $id, HolidayConstraint $constraint): ?Child
    {
        if (null === $id || '' === $id) {
            return null;
        }
        $child = Uuid::isValid($id) ? $this->children->find(Uuid::fromString($id)) : null;
        // Un enfant d'une autre famille se signale comme un enfant inconnu (anti-énumération).
        if (!$child instanceof Child || !$child->getFamily()->getId()->equals($constraint->getFamily()->getId())) {
            throw new CustodyInputException('custody.error.constraint_child_invalid');
        }

        return $child;
    }

    private static function date(?string $raw): \DateTimeImmutable
    {
        $date = null !== $raw ? \DateTimeImmutable::createFromFormat('!Y-m-d', $raw) : false;
        if (false === $date || $date->format('Y-m-d') !== $raw) {
            throw new CustodyInputException('custody.error.date_invalid');
        }

        return $date;
    }
}
