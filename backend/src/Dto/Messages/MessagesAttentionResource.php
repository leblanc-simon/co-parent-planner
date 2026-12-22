<?php

declare(strict_types=1);

namespace App\Dto\Messages;

use ApiPlatform\Metadata\ApiResource;
use ApiPlatform\Metadata\Get;
use ApiPlatform\Metadata\Link;
use App\Dto\Family\FamilyResource;
use App\State\Messages\MessagesAttentionProvider;

/**
 * Badge de l'onglet Messages : « ce qui m'attend » (refonte messagerie §3.3).
 *
 * Même calcul que le badge web ({@see \App\Service\Exchange\AttentionCounter}) : mots non lus, et
 * sujets ouverts en retard, où mon vote est attendu ou dont je suis responsable. Exposé à part plutôt
 * que recompté par le mobile : la règle ne doit vivre qu'à un endroit, et le mobile ne charge pas
 * tous les mots pour afficher un nombre.
 */
#[ApiResource(
    shortName: 'MessagesAttention',
    operations: [
        new Get(
            uriTemplate: '/families/{familyId}/messages/attention',
            uriVariables: ['familyId' => new Link(fromClass: FamilyResource::class, identifiers: ['id'])],
            provider: MessagesAttentionProvider::class,
        ),
    ],
)]
class MessagesAttentionResource
{
    public string $familyId = '';

    /** Nombre de choses qui demandent un geste du membre appelant. */
    public int $count = 0;
}
