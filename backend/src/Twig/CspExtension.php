<?php

declare(strict_types=1);

namespace App\Twig;

use App\Web\ContentSecurityPolicy;
use Twig\Extension\AbstractExtension;
use Twig\TwigFunction;

/** Fonction `csp_nonce()` : nonce CSP de la requête, pour les seuls scripts inline autorisés. */
final class CspExtension extends AbstractExtension
{
    public function __construct(
        private readonly ContentSecurityPolicy $csp,
    ) {
    }

    /**
     * @return list<TwigFunction>
     */
    public function getFunctions(): array
    {
        return [
            new TwigFunction('csp_nonce', $this->csp->nonce(...)),
        ];
    }
}
