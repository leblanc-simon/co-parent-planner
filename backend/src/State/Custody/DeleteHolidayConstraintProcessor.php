<?php

declare(strict_types=1);

namespace App\State\Custody;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProcessorInterface;
use App\Enum\AuditAction;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Exception\CustodyNotFoundException;
use App\Exception\DomainAccessDeniedException;
use App\Repository\HolidayConstraintRepository;
use App\Security\Auth\AuditLogger;
use App\Security\Custody\CustodyAccess;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Component\HttpFoundation\RequestStack;

/**
 * Supprime une contrainte de vacances. Par son auteur ; une contrainte **orpheline** (auteur
 * parti de la famille) peut l'être par l'un ou l'autre parent du rythme, faute de quoi elle
 * resterait indélébile.
 *
 * @implements ProcessorInterface<mixed, null>
 */
final class DeleteHolidayConstraintProcessor implements ProcessorInterface
{
    public function __construct(
        private readonly EntityManagerInterface $em,
        private readonly CustodyAccess $access,
        private readonly HolidayConstraintRepository $constraints,
        private readonly AuditLogger $audit,
        private readonly RequestStack $requestStack,
    ) {
    }

    public function process(mixed $data, Operation $operation, array $uriVariables = [], array $context = []): null
    {
        [$ctx] = $this->access->negotiate();
        $constraint = $this->constraints->findInFamily($uriVariables['id'] ?? null, $ctx->family) ?? throw new CustodyNotFoundException();
        $author = $constraint->getAuthorMembership();
        if (null !== $author && !$author->getId()->equals($ctx->membership->getId())) {
            throw new DomainAccessDeniedException(RightDomain::Custody, RightLevel::Edit);
        }

        $id = (string) $constraint->getId();
        $this->em->remove($constraint);
        $this->audit->log(
            AuditAction::CustodyConstraintDeleted,
            $ctx->user(),
            $ctx->family,
            ip: $this->requestStack->getCurrentRequest()?->getClientIp(),
            entityType: 'HolidayConstraint',
            entityId: $id,
        ); // flush

        return null;
    }
}
