<?php

declare(strict_types=1);

namespace App\Web;

use App\Entity\Child;
use App\Entity\CustodyPattern;
use App\Entity\HolidayConstraint;
use App\Entity\Membership;
use App\Entity\SchoolHoliday;
use App\Security\Custody\CustodyAccess;
use App\Service\Child\ChildSorter;
use App\Service\Custody\CustodyDateMath;

/**
 * Contraintes d'une période, prêtes pour l'écran (spec planning-vacances §8.2) : la liste, et les
 * couloirs dessinés sous la frise — un par enfant concerné, puis « Toute la famille ».
 *
 * Ne produit aucun libellé d'interface : le gabarit traduit. Les prénoms sont déchiffrés ici et
 * triés en PHP (`ChildSorter`), jamais en SQL.
 */
final class HolidayPlanConstraints
{
    /**
     * @param list<HolidayConstraint>                                        $constraints    triées par date de début
     * @param array<string, list<array{startDate: string, endDate: string}>> $conflicts      par identifiant de contrainte
     * @param bool                                                           $showChildNames faux si le membre n'a pas le droit de lire les fiches enfants
     *
     * @return array{
     *     items: list<array{id: string, label: string, kind: string, startDate: string, endDate: string, needsCustody: bool, hasChild: bool, childName: ?string, authorSlot: ?string, otherSlot: ?string, deletable: bool, conflicts: list<array{startDate: string, endDate: string}>}>,
     *     lanes: list<array{childName: ?string, family: bool, bands: list<array{id: string, label: string, startDate: string, endDate: string, left: float, width: float, conflict: bool}>}>
     * }
     */
    public static function build(SchoolHoliday $holiday, array $constraints, array $conflicts, ?CustodyPattern $pattern, Membership $viewer, bool $showChildNames): array
    {
        $start = $holiday->getStartDate();
        $end = $holiday->getEndDate();
        $total = CustodyDateMath::daysBetween($start, $end) + 1;
        $pct = static fn (int $days): float => round($days / $total * 100, 3);
        $viewerSlot = CustodyAccess::slotOf($pattern, $viewer);

        $items = [];
        $bands = [];
        $children = [];
        foreach ($constraints as $constraint) {
            $id = (string) $constraint->getId();
            $author = $constraint->getAuthorMembership();
            $authorSlot = CustodyAccess::slotOf($pattern, $author);
            $child = $constraint->getChild();
            $items[] = [
                'id' => $id,
                'label' => $constraint->getLabel(),
                'kind' => $constraint->getKind()->value,
                'startDate' => $constraint->getStartDate()->format('Y-m-d'),
                'endDate' => $constraint->getEndDate()->format('Y-m-d'),
                'needsCustody' => $constraint->needsCustody(),
                'hasChild' => null !== $child,
                'childName' => null !== $child && $showChildNames ? $child->getFirstName() : null,
                'authorSlot' => $authorSlot,
                'otherSlot' => null === $authorSlot ? null : ('A' === $authorSlot ? 'B' : 'A'),
                // Même règle que l'API : l'auteur, ou un parent du rythme si l'auteur est parti.
                'deletable' => null !== $viewerSlot && (null === $author || $author->getId()->equals($viewer->getId())),
                'conflicts' => $conflicts[$id] ?? [],
            ];

            // Sur la frise, la bande est rognée aux bornes de la période.
            $from = max($start, $constraint->getStartDate());
            $to = min($end, $constraint->getEndDate());
            if ($from > $to) {
                continue;
            }
            $lane = null === $child ? '' : (string) $child->getId();
            if (null !== $child) {
                $children[$lane] = $child;
            }
            $bands[$lane][] = [
                'id' => $id,
                'label' => $constraint->getLabel(),
                'startDate' => $from->format('Y-m-d'),
                'endDate' => $to->format('Y-m-d'),
                'left' => $pct(CustodyDateMath::daysBetween($start, $from)),
                'width' => $pct(CustodyDateMath::daysBetween($from, $to) + 1),
                'conflict' => isset($conflicts[$id]),
            ];
        }

        $lanes = [];
        foreach (ChildSorter::byFirstName($children) as $child) {
            $lanes[] = [
                'childName' => $showChildNames ? $child->getFirstName() : null,
                'family' => false,
                'bands' => $bands[(string) $child->getId()],
            ];
        }
        if (isset($bands[''])) {
            $lanes[] = ['childName' => null, 'family' => true, 'bands' => $bands['']];
        }

        return ['items' => $items, 'lanes' => $lanes];
    }

    /**
     * Enfants proposés dans le formulaire d'ajout, par prénom.
     *
     * @param iterable<Child> $children
     *
     * @return list<array{id: string, name: string}>
     */
    public static function childOptions(iterable $children): array
    {
        return array_map(
            static fn (Child $child): array => ['id' => (string) $child->getId(), 'name' => $child->getFirstName()],
            ChildSorter::byFirstName($children),
        );
    }
}
