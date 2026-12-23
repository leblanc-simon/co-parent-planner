<?php

declare(strict_types=1);

namespace App\Security\Exchanges;

use App\Entity\Exchange;
use App\Entity\Membership;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Exception\ExchangeNotFoundException;
use App\Repository\ExchangeRepository;
use App\Security\FamilyContext;
use App\Security\FamilyScope;
use Symfony\Component\Uid\Uuid;

/**
 * Résolution + autorisation des ressources d'échange (Lot 6 §7). Scope X-Family-Id via
 * {@see FamilyScope}, Voter `exchanges` par niveau. Les échanges s'appliquent à **tous les types de
 * famille** (séparée comme unie, §0.4). Un échange d'une autre famille est masqué en `404` (§4.4).
 */
final class ExchangeAccess
{
    public function __construct(
        private readonly FamilyScope $scope,
        private readonly ExchangeRepository $exchanges,
    ) {
    }

    /** Lecture : exige `exchanges:view`. */
    public function read(): FamilyContext
    {
        $ctx = $this->scope->require();
        $this->scope->denyUnless($ctx, RightDomain::Exchanges, RightLevel::View);

        return $ctx;
    }

    /** Mutation : exige `exchanges:edit`. */
    public function write(): FamilyContext
    {
        $ctx = $this->scope->require();
        $this->scope->denyUnless($ctx, RightDomain::Exchanges, RightLevel::Edit);

        return $ctx;
    }

    /**
     * Charge un échange en vérifiant son appartenance à la famille de [$viewer] et sa visibilité pour
     * lui (sinon 404 non révélateur).
     *
     * Arbitrage M-3 (`specs/refonte-messagerie-2026-12.md`) : un **mot** n'est jamais visible du rôle
     * `child`, quel que soit son droit `exchanges` — les mots parlent souvent de l'enfant lui-même.
     * 404 et non 403 : l'enfant ne doit pas pouvoir déduire qu'un mot existe.
     */
    public function loadInFamily(mixed $id, Membership $viewer): Exchange
    {
        if (!\is_string($id) || !Uuid::isValid($id)) {
            throw new ExchangeNotFoundException();
        }
        $exchange = $this->exchanges->find(Uuid::fromString($id));
        if (!$exchange instanceof Exchange
            || !$exchange->getFamily()->getId()->equals($viewer->getFamily()->getId())
            || !self::isVisibleTo($exchange, $viewer)) {
            throw new ExchangeNotFoundException();
        }

        return $exchange;
    }

    /** Les mots sont réservés aux adultes (M-3) ; les sujets suivent le droit `exchanges`. */
    public static function isVisibleTo(Exchange $exchange, Membership $viewer): bool
    {
        return !$exchange->isMemo() || self::canSeeMemos($viewer);
    }

    public static function canSeeMemos(Membership $viewer): bool
    {
        return !$viewer->getRole()->isChild();
    }
}
