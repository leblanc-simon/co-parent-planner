<?php

declare(strict_types=1);

namespace App\Enum;

/**
 * Nature d'une contrainte de vacances (spec planning-vacances §2.4) — ne sert qu'au pictogramme.
 * **Aucune valeur de santé** : l'invariant « pas de données de santé » vaut ici aussi.
 */
enum HolidayConstraintKind: string
{
    /** Séjour ou camp : l'enfant (ou la famille) est ailleurs. */
    case Stay = 'stay';
    /** Événement daté : mariage, fête, compétition. */
    case Event = 'event';
    case Other = 'other';
}
