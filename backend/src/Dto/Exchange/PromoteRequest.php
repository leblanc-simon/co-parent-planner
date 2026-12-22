<?php

declare(strict_types=1);

namespace App\Dto\Exchange;

/**
 * Passage d'un mot à suivre (refonte messagerie §3.1, §4) : ce qu'un sujet a de plus qu'un mot.
 * Le texte du mot devient la description ; ses réponses restent dans le fil. `title` et `type` sont
 * obligatoires, le reste suit les règles de création d'un sujet (`CreateExchangeRequest`).
 */
class PromoteRequest
{
    public ?string $type = null;
    public ?string $title = null;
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
