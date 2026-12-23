<?php

declare(strict_types=1);

namespace App\Dto\Exchange;

/**
 * Charge utile d'édition d'un échange (Lot 6 §6.1 ; refonte messagerie §4).
 *
 * Pour chaque champ : `null` = inchangé ; pour les dates et le responsable, `''` efface.
 *
 * - `status` : `decided` clôt une discussion (forme historique) ; `done` règle un sujet hors
 *   décision ; `open` rouvre un sujet réglé (jamais une décision tranchée, §4.5).
 * - `decidedOptionId` force une décision.
 * - `deadline`, `concernedStart`, `concernedEnd`, `remindOn` : `Y-m-d`.
 * - `assigneeMembershipId` : responsable d'un `todo` ou d'un `appointment`.
 * - `body` : texte d'un **mot**, par son auteur, dans les 15 minutes et avant toute réponse ou
 *   accusé de réception.
 * - `expectedVersion` arme le verrou optimiste.
 */
class UpdateExchangeRequest
{
    public ?string $status = null;
    public ?string $decidedOptionId = null;
    public ?string $deadline = null;
    public ?string $concernedStart = null;
    public ?string $concernedEnd = null;
    public ?string $assigneeMembershipId = null;
    public ?string $remindOn = null;
    public ?string $body = null;
    public ?int $expectedVersion = null;
}
