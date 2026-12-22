<?php

declare(strict_types=1);

namespace App\Twig;

use App\Service\Exchange\AttentionCounter;
use App\Web\ActiveFamilyResolver;
use Twig\Extension\AbstractExtension;
use Twig\TwigFunction;

/**
 * Badge de l'onglet Messages : « ce qui m'attend » (refonte messagerie §3.3), calculé par
 * {@see AttentionCounter}. Rendu serveur à chaque chargement ; sur l'écran Messages, il suit le
 * temps réel (chaque poussée re-rend la page). `null` sans `exchanges ≥ view` : onglet non rendu.
 */
final class ExchangeBadgeExtension extends AbstractExtension
{
    public function __construct(
        private readonly ActiveFamilyResolver $activeFamily,
        private readonly AttentionCounter $attention,
    ) {
    }

    public function getFunctions(): array
    {
        return [
            new TwigFunction('messages_attention_count', $this->attentionCount(...)),
        ];
    }

    public function attentionCount(): ?int
    {
        $active = $this->activeFamily->active($this->activeFamily->memberships());

        return null === $active ? null : $this->attention->count($active);
    }
}
