<?php

declare(strict_types=1);

namespace App\Security\Custody;

use App\Entity\CustodyPattern;
use App\Entity\Membership;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Exception\CustodyNotApplicableException;
use App\Exception\CustodyNotFoundException;
use App\Exception\DomainAccessDeniedException;
use App\Repository\CustodyPatternRepository;
use App\Security\FamilyContext;
use App\Security\FamilyScope;

/**
 * Résolution + autorisation des ressources de garde (Lot 3). Scope X-Family-Id (FamilyScope),
 * convention famille unie figée (lecture → 404, mutation → 409), Voter `custody` par niveau.
 */
final class CustodyAccess
{
    public function __construct(
        private readonly FamilyScope $scope,
        private readonly CustodyPatternRepository $patterns,
    ) {
    }

    /** Contexte famille active (header X-Family-Id validé). */
    public function context(): FamilyContext
    {
        return $this->scope->require();
    }

    /** Lecture : une famille unie masque la garde (404 non révélateur). */
    public function read(): FamilyContext
    {
        $ctx = $this->scope->require();
        if (!$ctx->family->getType()->hasCustody()) {
            throw new CustodyNotFoundException();
        }
        $this->scope->denyUnless($ctx, RightDomain::Custody, RightLevel::View);

        return $ctx;
    }

    /** Mutation : une famille unie interdit la garde (409 conflit d'état), puis exige custody:edit. */
    public function write(): FamilyContext
    {
        $ctx = $this->scope->require();
        if (!$ctx->family->getType()->hasCustody()) {
            throw new CustodyNotApplicableException();
        }
        $this->scope->denyUnless($ctx, RightDomain::Custody, RightLevel::Edit);

        return $ctx;
    }

    /**
     * Lecture de ce qui entoure le planning des vacances (contraintes) : `custody` ≥ view, et
     * **jamais le rôle enfant**, quel que soit son droit (spec planning-vacances V-8) — une
     * contrainte parle souvent des adultes, ou de l'enfant lui-même.
     */
    public function readPlanning(): FamilyContext
    {
        $ctx = $this->read();
        if ($ctx->membership->getRole()->isChild()) {
            throw new DomainAccessDeniedException(RightDomain::Custody, RightLevel::View);
        }

        return $ctx;
    }

    /**
     * Réservé aux **deux parents du rythme** (spec planning-vacances V-5) : eux seuls posent des
     * contraintes et négocient le planning. Renvoie aussi le créneau (`A`/`B`) de l'appelant.
     *
     * @return array{FamilyContext, 'A'|'B'}
     */
    public function negotiate(): array
    {
        $ctx = $this->readPlanning();
        $slot = self::slotOf($this->patterns->findOneByFamily($ctx->family), $ctx->membership);
        if (null === $slot) {
            throw new DomainAccessDeniedException(RightDomain::Custody, RightLevel::Edit);
        }

        return [$ctx, $slot];
    }

    /**
     * Créneau d'un membre dans le rythme, ou `null` s'il n'est aucun des deux parents.
     *
     * @return 'A'|'B'|null
     */
    public static function slotOf(?CustodyPattern $pattern, ?Membership $membership): ?string
    {
        if (null === $pattern || null === $membership) {
            return null;
        }
        if (true === $pattern->getParentA()?->getId()->equals($membership->getId())) {
            return 'A';
        }

        return true === $pattern->getParentB()?->getId()->equals($membership->getId()) ? 'B' : null;
    }
}
