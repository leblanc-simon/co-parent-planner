<?php

declare(strict_types=1);

namespace App\Service\Custody;

use App\Entity\CustodyPattern;
use App\Entity\HolidayConstraint;
use App\Security\Custody\CustodyAccess;

/**
 * Conflits entre un planning de vacances et les contraintes de la période (spec
 * planning-vacances §2.4). Une contrainte est en conflit quand son auteur souhaite avoir les
 * enfants (`needsCustody`) et qu'au moins un de ses jours est **compté** à l'autre parent.
 *
 * Calculé, jamais stocké, et **ne bloque rien** : c'est un signalement.
 */
final class HolidayConstraintConflicts
{
    /**
     * @param iterable<HolidayConstraint> $constraints
     * @param array<string, string>       $days        'Y-m-d' → créneau à qui le jour est compté
     *
     * @return array<string, list<array{startDate: string, endDate: string}>> identifiant de contrainte → plages confiées à l'autre parent
     */
    public function find(CustodyPattern $pattern, iterable $constraints, array $days): array
    {
        $conflicts = [];
        foreach ($constraints as $constraint) {
            // Auteur parti (anonymisé) ou hors du rythme : plus personne à qui « donner » ces jours.
            $slot = CustodyAccess::slotOf($pattern, $constraint->getAuthorMembership());
            if (!$constraint->needsCustody() || null === $slot) {
                continue;
            }
            $ranges = self::ranges($constraint, $days, $slot);
            if ([] !== $ranges) {
                $conflicts[(string) $constraint->getId()] = $ranges;
            }
        }

        return $conflicts;
    }

    /**
     * @param array<string, string> $days
     *
     * @return list<array{startDate: string, endDate: string}>
     */
    private static function ranges(HolidayConstraint $constraint, array $days, string $slot): array
    {
        $ranges = [];
        $open = null;
        $end = $constraint->getEndDate()->format('Y-m-d');
        for ($d = $constraint->getStartDate(); $d->format('Y-m-d') <= $end; $d = $d->modify('+1 day')) {
            $key = $d->format('Y-m-d');
            if (isset($days[$key]) && $days[$key] !== $slot) {
                $open = ['startDate' => $open['startDate'] ?? $key, 'endDate' => $key];
                continue;
            }
            if (null !== $open) {
                $ranges[] = $open;
                $open = null;
            }
        }
        if (null !== $open) {
            $ranges[] = $open;
        }

        return $ranges;
    }
}
