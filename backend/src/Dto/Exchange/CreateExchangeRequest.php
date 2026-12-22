<?php

declare(strict_types=1);

namespace App\Dto\Exchange;

/**
 * Charge utile de création d'un échange (Lot 6 §6.3 ; refonte messagerie §4).
 *
 * - `nature` = `memo` (mot du quotidien) : seuls `body` (obligatoire) et `childId` sont admis.
 * - `nature` = `topic` (défaut, forme historique) : `type` = `discussion|decision|todo|appointment`,
 *   `title` obligatoire ; `options` requis (≥ 2) si décision ; `childId` nul = « toute la famille » ;
 *   dates `Y-m-d` facultatives (`deadline` = répondre avant, `concernedStart`/`concernedEnd` = date
 *   de l'événement, `remindOn` = rappel) ; `assigneeMembershipId` pour un `todo` ou un `appointment`.
 */
class CreateExchangeRequest
{
    public ?string $nature = null;
    public ?string $type = null;
    public ?string $title = null;
    public ?string $body = null;
    public ?string $childId = null;
    public ?string $deadline = null;
    public ?string $concernedStart = null;
    public ?string $concernedEnd = null;
    public ?string $assigneeMembershipId = null;
    public ?string $remindOn = null;

    /**
     * @var array<int, array{label?: string|null, sub?: string|null, position?: int|null}>|null
     */
    public ?array $options = null;
}
