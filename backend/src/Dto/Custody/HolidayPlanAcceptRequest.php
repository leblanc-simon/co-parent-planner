<?php

declare(strict_types=1);

namespace App\Dto\Custody;

/** Acceptation de la version que l'appelant a sous les yeux. */
final class HolidayPlanAcceptRequest
{
    /** Numéro de la version acceptée ; `409` si une version plus récente existe. */
    public ?int $number = null;
}
