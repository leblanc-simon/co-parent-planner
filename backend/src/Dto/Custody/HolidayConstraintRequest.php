<?php

declare(strict_types=1);

namespace App\Dto\Custody;

/**
 * Saisie d'une contrainte de vacances (création et remplacement). Tout est validé par
 * `HolidayConstraintWriter`, qui renvoie des clés d'erreur traduisibles.
 */
final class HolidayConstraintRequest
{
    /** Libellé libre, 1 à 120 caractères. **Aucune information de santé.** */
    public ?string $label = null;

    /** `stay` (séjour, camp), `event` (événement daté) ou `other`. */
    public string $kind = 'other';

    /** Enfant concerné ; `null` = toute la famille. */
    public ?string $childId = null;

    public ?string $startDate = null;

    public ?string $endDate = null;

    /** « Je souhaite avoir les enfants à ces dates » : seule source de conflit avec un planning. */
    public bool $needsCustody = false;
}
