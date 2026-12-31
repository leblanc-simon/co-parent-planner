<?php

declare(strict_types=1);

namespace App\Security\Agenda;

use App\Entity\FamilyLink;
use App\Entity\Membership;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Repository\FamilyLinkRepository;
use App\Repository\MembershipRepository;

/**
 * Habilitation à l'overlay d'une famille liée (Lot 5 §3.2, règle durcie le 2026-12-22).
 *
 * Le lien unit deux familles entières, mais l'overlay est réservé aux personnes **membres des deux** :
 * l'ex-conjoint qui ne partage que l'une d'elles ne voit de l'autre ni les événements, ni l'existence
 * d'un overlay. Il faut aussi pouvoir lire l'agenda **dans l'autre famille** : l'overlay ne doit pas
 * montrer ce que cette famille refuse à ce membre.
 *
 * Le droit `agenda:view` dans la famille active reste vérifié par l'appelant (scope).
 */
final class OverlayAccess
{
    public function __construct(
        private readonly FamilyLinkRepository $links,
        private readonly MembershipRepository $memberships,
    ) {
    }

    public function allows(FamilyLink $link, Membership $viewer): bool
    {
        $family = $viewer->getFamily();
        $involved = $link->getFamily()->getId()->equals($family->getId())
            || $link->getLinkedFamily()->getId()->equals($family->getId());
        if (!$involved || !$link->getStatus()->isActive()) {
            return false;
        }
        $other = $this->memberships->findActive($viewer->getUser(), $link->otherFamily($family)->getId());

        return null !== $other && $other->can(RightDomain::Agenda, RightLevel::View);
    }

    /**
     * Liens dont [$viewer] peut afficher l'overlay depuis sa famille.
     *
     * @return list<FamilyLink>
     */
    public function linksFor(Membership $viewer): array
    {
        return array_values(array_filter(
            $this->links->findForFamily($viewer->getFamily()),
            fn (FamilyLink $link): bool => $this->allows($link, $viewer),
        ));
    }
}
