<?php

declare(strict_types=1);

namespace App\EventSubscriber;

use App\Web\ActiveFamilyResolver;
use Symfony\Component\EventDispatcher\EventSubscriberInterface;
use Symfony\Component\HttpFoundation\Cookie;
use Symfony\Component\HttpKernel\Event\RequestEvent;
use Symfony\Component\HttpKernel\Event\ResponseEvent;
use Symfony\Component\HttpKernel\KernelEvents;

/**
 * `?family=<id>` sur une page web (liens des e-mails de notification) : sélectionne cette famille
 * comme famille active, **seulement** si l'utilisateur connecté en est membre — sinon le paramètre
 * est ignoré (pas d'oracle d'existence, pas de changement de contexte imposé par un lien tiers).
 * La sélection est persistée dans le cookie `cpp_family`, comme le ferait le sélecteur de famille.
 */
final class FamilyQuerySelector implements EventSubscriberInterface
{
    private const string ATTRIBUTE = '_cpp_family_selected';

    public function __construct(
        private readonly ActiveFamilyResolver $resolver,
    ) {
    }

    public static function getSubscribedEvents(): array
    {
        return [
            // Après le pare-feu (priorité 8) : l'utilisateur doit être connu.
            KernelEvents::REQUEST => ['onRequest', 4],
            KernelEvents::RESPONSE => 'onResponse',
        ];
    }

    public function onRequest(RequestEvent $event): void
    {
        $request = $event->getRequest();
        if (!$event->isMainRequest() || 'GET' !== $request->getMethod() || str_starts_with($request->getPathInfo(), '/api')) {
            return;
        }
        $wanted = $request->query->get('family');
        if (!\is_string($wanted) || '' === $wanted) {
            return;
        }
        foreach ($this->resolver->memberships() as $membership) {
            $id = (string) $membership->getFamily()->getId();
            if ($id === $wanted) {
                $request->cookies->set(ActiveFamilyResolver::COOKIE, $id);
                $request->attributes->set(self::ATTRIBUTE, $id);

                return;
            }
        }
    }

    public function onResponse(ResponseEvent $event): void
    {
        $id = $event->getRequest()->attributes->get(self::ATTRIBUTE);
        if (!\is_string($id)) {
            return;
        }
        // Mêmes attributs que `family_scope.js` : lisible JS (le sélecteur le réécrit), un an, Lax.
        $event->getResponse()->headers->setCookie(Cookie::create(ActiveFamilyResolver::COOKIE, $id)
            ->withExpires(new \DateTimeImmutable('+1 year'))
            ->withPath('/')
            ->withSameSite(Cookie::SAMESITE_LAX)
            ->withHttpOnly(false)
            ->withSecure($event->getRequest()->isSecure()));
    }
}
