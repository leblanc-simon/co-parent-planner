<?php

declare(strict_types=1);

namespace App\EventSubscriber;

use App\Entity\User;
use App\Web\ActiveFamilyResolver;
use Symfony\Bundle\SecurityBundle\Security;
use Symfony\Component\EventDispatcher\Attribute\AsEventListener;
use Symfony\Component\HttpKernel\Event\ResponseEvent;
use Symfony\Component\HttpKernel\KernelEvents;

/**
 * En-tête `X-Cpp-Scope: <utilisateur>|<famille>` sur les pages web, lu par le service worker.
 *
 * Le SW rangeait une page sous le périmètre (utilisateur, famille) que la page **précédente** lui
 * avait transmis : la navigation qui suit un changement de famille était donc mise en cache sous
 * l'ancienne, et hors ligne on pouvait voir la famille B alors que A était sélectionnée (revue
 * 2026-12). Porté par la réponse elle-même, le périmètre est celui de la page mise en cache.
 * Mêmes valeurs que `data-pwa-user-value` / `data-pwa-family-value` (base.html.twig).
 */
#[AsEventListener(event: KernelEvents::RESPONSE)]
final class PwaScopeHeaderSubscriber
{
    public const string HEADER = 'X-Cpp-Scope';

    public function __construct(
        private readonly Security $security,
    ) {
    }

    public function __invoke(ResponseEvent $event): void
    {
        $request = $event->getRequest();
        if (!$event->isMainRequest() || 'GET' !== $request->getMethod() || str_starts_with($request->getPathInfo(), '/api')) {
            return;
        }
        $response = $event->getResponse();
        if (!str_starts_with((string) $response->headers->get('Content-Type', 'text/html'), 'text/html')) {
            return;
        }

        $user = $this->security->getUser();
        $family = $request->cookies->get(ActiveFamilyResolver::COOKIE);
        $response->headers->set(self::HEADER, \sprintf(
            '%s|%s',
            $user instanceof User ? (string) $user->getId() : '',
            \is_string($family) ? $family : '',
        ));
    }
}
