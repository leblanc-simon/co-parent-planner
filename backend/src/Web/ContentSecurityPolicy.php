<?php

declare(strict_types=1);

namespace App\Web;

use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\RequestStack;

/**
 * Politique de sécurité du contenu (CSP) du front web et son nonce par requête (revue 2026-12 M5).
 *
 * Les seuls scripts inline sont ceux de l'importmap (AssetMapper) : ils reçoivent le nonce, tout
 * autre script inline est refusé — une injection HTML ne s'exécute plus. Le nonce est aussi publié
 * dans `<meta name="csp-nonce">`, que Turbo applique aux éléments qu'il crée.
 *
 * `style-src 'unsafe-inline'` reste nécessaire : les couleurs de membres/catégories sont des
 * attributs `style` (valeurs validées `^#[0-9A-Fa-f]{6}$`). `connect-src` ajoute l'origine
 * publique du hub Mercure, qui peut différer de celle de l'app (dev : port 3000).
 */
final class ContentSecurityPolicy
{
    private const string ATTRIBUTE = '_csp_nonce';

    public function __construct(
        private readonly RequestStack $requestStack,
        #[Autowire('%env(default::MERCURE_PUBLIC_URL)%')]
        private readonly ?string $mercurePublicUrl = null,
    ) {
    }

    /** Nonce de la requête principale courante (créé à la première demande). */
    public function nonce(): string
    {
        $request = $this->requestStack->getMainRequest();
        if (null === $request) {
            return '';
        }
        $nonce = $request->attributes->get(self::ATTRIBUTE);
        if (!\is_string($nonce)) {
            $nonce = base64_encode(random_bytes(18));
            $request->attributes->set(self::ATTRIBUTE, $nonce);
        }

        return $nonce;
    }

    /** Nonce déjà émis pour cette requête, sans en créer (null : aucune page rendue). */
    public function issuedNonce(): ?string
    {
        $nonce = $this->requestStack->getMainRequest()?->attributes->get(self::ATTRIBUTE);

        return \is_string($nonce) ? $nonce : null;
    }

    public function header(?string $nonce): string
    {
        $scripts = null === $nonce ? "'self'" : \sprintf("'self' 'nonce-%s'", $nonce);
        $connect = trim("'self' ".$this->mercureOrigin());

        return implode('; ', [
            "default-src 'self'",
            'script-src '.$scripts,
            "style-src 'self' 'unsafe-inline'",
            "img-src 'self' data: blob:",
            "font-src 'self'",
            'connect-src '.$connect,
            "worker-src 'self'",
            "manifest-src 'self'",
            "object-src 'none'",
            "base-uri 'self'",
            "form-action 'self'",
            "frame-ancestors 'none'",
        ]);
    }

    private function mercureOrigin(): string
    {
        if (null === $this->mercurePublicUrl || '' === $this->mercurePublicUrl) {
            return '';
        }
        $parts = parse_url($this->mercurePublicUrl);
        if (!\is_array($parts) || !isset($parts['scheme'], $parts['host'])) {
            return '';
        }

        return $parts['scheme'].'://'.$parts['host'].(isset($parts['port']) ? ':'.$parts['port'] : '');
    }
}
