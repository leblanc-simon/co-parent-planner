<?php

declare(strict_types=1);

namespace App\State\Messages;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProviderInterface;
use App\Dto\Messages\MessagesAttentionResource;
use App\Security\Exchanges\ExchangeAccess;
use App\Service\Exchange\AttentionCounter;

/**
 * Badge « ce qui m'attend » de la famille active (exchanges:view, scope X-Family-Id).
 *
 * @implements ProviderInterface<MessagesAttentionResource>
 */
final class MessagesAttentionProvider implements ProviderInterface
{
    public function __construct(
        private readonly ExchangeAccess $access,
        private readonly AttentionCounter $counter,
    ) {
    }

    public function provide(Operation $operation, array $uriVariables = [], array $context = []): MessagesAttentionResource
    {
        $ctx = $this->access->read();

        $resource = new MessagesAttentionResource();
        $resource->familyId = (string) $ctx->family->getId();
        $resource->count = $this->counter->count($ctx->membership) ?? 0;

        return $resource;
    }
}
