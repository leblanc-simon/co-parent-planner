<?php

declare(strict_types=1);

namespace App\Service\Agenda;

use App\Dto\Agenda\OverlayEventResource;
use App\Entity\FamilyLink;
use App\Entity\Membership;
use App\Enum\EventCategory;
use App\Exception\OverlayLinkInvalidException;
use App\Repository\FamilyLinkRepository;
use App\Security\Agenda\OverlayAccess;
use Symfony\Component\Uid\Uuid;

/**
 * Overlay des familles liées (Lot 5 §3.2/§3.3) : résout les liens **actifs** désignés par `overlay=`
 * et projette leurs événements en lecture seule (§3.6). L'habilitation `agenda:view` est vérifiée en
 * amont par l'appelant (scope famille active) ; ici on valide la **liaison active** et l'appartenance
 * du lecteur aux deux familles ({@see OverlayAccess}).
 *
 * Politique multi-valeurs (§4.4) : chaque id est validé indépendamment ; les non habilités sont ignorés.
 * Si des ids sont demandés mais qu'**aucun** n'est affichable → 422 uniforme (non-énumération).
 */
final class OverlayReader
{
    public function __construct(
        private readonly FamilyLinkRepository $links,
        private readonly AgendaReader $reader,
        private readonly OverlayAccess $access,
    ) {
    }

    /**
     * @return list<FamilyLink> liens actifs valides (dédupliqués)
     *
     * @throws OverlayLinkInvalidException si des ids sont demandés mais aucun n'est affichable
     */
    public function resolveLinks(Membership $viewer, ?string $overlayParam): array
    {
        $family = $viewer->getFamily();
        if (null === $overlayParam || '' === trim($overlayParam)) {
            return [];
        }

        $requested = array_values(array_filter(
            array_map('trim', explode(',', $overlayParam)),
            static fn (string $id): bool => '' !== $id,
        ));
        if ([] === $requested) {
            return [];
        }

        /** @var array<string, FamilyLink> $valid */
        $valid = [];
        foreach ($requested as $id) {
            if (!Uuid::isValid($id)) {
                continue;
            }
            $link = $this->links->findActiveBetween($family, Uuid::fromString($id));
            if (null !== $link && $this->access->allows($link, $viewer)) {
                // Dédup par identité du lien (pas la chaîne brute) : deux formes du même UUID
                // (casse/encodage) désignent le même lien et ne doivent pas doubler les événements.
                $valid[(string) $link->getId()] = $link;
            }
        }

        if ([] === $valid) {
            throw new OverlayLinkInvalidException();
        }

        return array_values($valid);
    }

    /**
     * Événements projetés (RO) des familles liées actives sur [from, to].
     *
     * @param list<EventCategory>|null $categories
     *
     * @return list<OverlayEventResource>
     */
    public function overlayEvents(
        Membership $viewer,
        ?string $overlayParam,
        \DateTimeImmutable $from,
        \DateTimeImmutable $to,
        ?array $categories,
    ): array {
        $family = $viewer->getFamily();
        $tz = new \DateTimeZone($family->getTimezone());
        $out = [];
        foreach ($this->resolveLinks($viewer, $overlayParam) as $link) {
            $other = $link->otherFamily($family);
            $linkedId = (string) $other->getId();
            // Expansion dans le fuseau de la famille liée (AgendaReader), affichage dans celui de A.
            foreach ($this->reader->occurrences($other, $from, $to, $categories) as $occurrence) {
                $out[] = OverlayEventResource::fromOccurrence($occurrence, $tz, $linkedId);
            }
        }

        return $out;
    }
}
