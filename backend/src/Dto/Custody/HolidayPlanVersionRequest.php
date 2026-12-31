<?php

declare(strict_types=1);

namespace App\Dto\Custody;

/** Envoi d'une version de planning à l'autre parent : première proposition, réponse ou correction. */
final class HolidayPlanVersionRequest
{
    /**
     * Planning `planned`, tel que renvoyé par l'aperçu.
     *
     * @var array<string, mixed>|null
     */
    public ?array $plan = null;

    /** Mot d'accompagnement facultatif, 500 caractères au plus. Chiffré au repos. */
    public ?string $note = null;
}
