<?php

declare(strict_types=1);

namespace App\EventSubscriber;

use App\Web\ContentSecurityPolicy;
use Symfony\Component\EventDispatcher\Attribute\AsEventListener;
use Symfony\Component\HttpKernel\Event\ResponseEvent;
use Symfony\Component\HttpKernel\KernelEvents;

/**
 * En-têtes de sécurité HTTP posés sur toutes les réponses (revue 2026-12 M5).
 *
 * Aucun n'était envoyé : les pages authentifiées pouvaient être affichées dans une iframe tierce
 * (clickjacking sur « Supprimer », « Délier »…) et une éventuelle XSS n'avait aucune défense en
 * profondeur. Un en-tête déjà posé par un contrôleur (ex. `Referrer-Policy: no-referrer` de
 * l'aperçu d'invitation) n'est jamais écrasé.
 */
#[AsEventListener(event: KernelEvents::RESPONSE, priority: -16)]
final class SecurityHeadersSubscriber
{
    public function __construct(
        private readonly ContentSecurityPolicy $csp,
    ) {
    }

    public function __invoke(ResponseEvent $event): void
    {
        if (!$event->isMainRequest()) {
            return;
        }

        $headers = $event->getResponse()->headers;
        $defaults = [
            'X-Content-Type-Options' => 'nosniff',
            'X-Frame-Options' => 'DENY',
            'Referrer-Policy' => 'same-origin',
            'Permissions-Policy' => 'camera=(), microphone=(), geolocation=(), payment=()',
            'Content-Security-Policy' => $this->csp->header($this->csp->issuedNonce()),
        ];
        // HSTS : seulement sur une réponse servie en HTTPS (sinon ignoré, et trompeur en dev).
        if ($event->getRequest()->isSecure()) {
            $defaults['Strict-Transport-Security'] = 'max-age=31536000; includeSubDomains';
        }

        foreach ($defaults as $name => $value) {
            if (!$headers->has($name)) {
                $headers->set($name, $value);
            }
        }
    }
}
