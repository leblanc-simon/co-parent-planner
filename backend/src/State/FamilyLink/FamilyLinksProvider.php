<?php

declare(strict_types=1);

namespace App\State\FamilyLink;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProviderInterface;
use App\Dto\FamilyLink\FamilyLinkResource;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Exception\DomainAccessDeniedException;
use App\Repository\FamilyLinkRepository;
use App\Security\FamilyScope;

/**
 * US-LINK-3 — liste les familles liées à la famille active (tout membre actif). Nom + statut
 * uniquement ; aucune donnée interne de l'autre famille (pas d'overlay au Lot 1).
 *
 * @implements ProviderInterface<FamilyLinkResource>
 */
final class FamilyLinksProvider implements ProviderInterface
{
    public function __construct(
        private readonly FamilyScope $scope,
        private readonly FamilyLinkRepository $links,
    ) {
    }

    /**
     * @return list<FamilyLinkResource>
     */
    public function provide(Operation $operation, array $uriVariables = [], array $context = []): array
    {
        $ctx = $this->scope->require();

        // Droits (revue 2026-12) : la gestion des liens relève de `family_settings` (cdc §6) ; tout
        // lien, en attente compris. L'overlay de l'agenda et de la garde n'a besoin que des liens
        // **actifs** : `agenda` ou `custody` ≥ view suffit pour ceux-là. Sans aucun de ces droits,
        // rien n'est lisible (un enfant ou un membre sans droit voyait jusqu'ici tous les liens).
        $all = $ctx->can(RightDomain::FamilySettings, RightLevel::View);
        if (!$all && !$ctx->can(RightDomain::Agenda, RightLevel::View) && !$ctx->can(RightDomain::Custody, RightLevel::View)) {
            throw new DomainAccessDeniedException(RightDomain::FamilySettings, RightLevel::View);
        }

        $links = $this->links->findForFamily($ctx->family);
        if (!$all) {
            $links = array_filter($links, static fn ($link): bool => $link->getStatus()->isActive());
        }

        return array_values(array_map(
            static fn ($link) => FamilyLinkResource::fromLink($link, $ctx->family),
            $links,
        ));
    }
}
