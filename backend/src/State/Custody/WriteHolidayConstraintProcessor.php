<?php

declare(strict_types=1);

namespace App\State\Custody;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\Metadata\Post;
use ApiPlatform\State\ProcessorInterface;
use App\Dto\Custody\HolidayConstraintRequest;
use App\Dto\Custody\HolidayConstraintResource;
use App\Entity\HolidayConstraint;
use App\Enum\AuditAction;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Exception\CustodyNotFoundException;
use App\Exception\DomainAccessDeniedException;
use App\Repository\HolidayConstraintRepository;
use App\Repository\SchoolHolidayRepository;
use App\Security\Auth\AuditLogger;
use App\Security\Custody\CustodyAccess;
use App\Service\Custody\HolidayConstraintWriter;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Component\HttpFoundation\RequestStack;

/**
 * Crée (`POST /holidays/{id}/constraints`) ou remplace (`PUT /holiday-constraints/{id}`) une
 * contrainte de vacances. Réservé aux deux parents du rythme ; le remplacement, à l'auteur.
 * La garde n'est **pas** régénérée : une contrainte n'attribue rien.
 *
 * @implements ProcessorInterface<HolidayConstraintRequest, HolidayConstraintResource>
 */
final class WriteHolidayConstraintProcessor implements ProcessorInterface
{
    public function __construct(
        private readonly EntityManagerInterface $em,
        private readonly CustodyAccess $access,
        private readonly SchoolHolidayRepository $holidays,
        private readonly HolidayConstraintRepository $constraints,
        private readonly HolidayConstraintWriter $writer,
        private readonly AuditLogger $audit,
        private readonly RequestStack $requestStack,
    ) {
    }

    public function process(mixed $data, Operation $operation, array $uriVariables = [], array $context = []): HolidayConstraintResource
    {
        \assert($data instanceof HolidayConstraintRequest);
        [$ctx] = $this->access->negotiate();
        $id = $uriVariables['id'] ?? null;

        if ($operation instanceof Post) {
            $holiday = $this->holidays->findInFamily($id, $ctx->family) ?? throw new CustodyNotFoundException();
            $constraint = (new HolidayConstraint())
                ->setFamily($ctx->family)
                ->setSchoolHoliday($holiday)
                ->setAuthorMembership($ctx->membership);
            $this->writer->apply($constraint, $data);
            $this->em->persist($constraint);
            // Le journal ne porte que l'identifiant : le libellé est chiffré et n'y a pas sa place.
            $this->audit->log(
                AuditAction::CustodyConstraintCreated,
                $ctx->user(),
                $ctx->family,
                ip: $this->requestStack->getCurrentRequest()?->getClientIp(),
                entityType: 'HolidayConstraint',
                entityId: (string) $constraint->getId(),
            ); // flush

            return HolidayConstraintResource::fromConstraint($constraint);
        }

        $constraint = $this->constraints->findInFamily($id, $ctx->family) ?? throw new CustodyNotFoundException();
        if (true !== $constraint->getAuthorMembership()?->getId()->equals($ctx->membership->getId())) {
            throw new DomainAccessDeniedException(RightDomain::Custody, RightLevel::Edit);
        }
        $this->writer->apply($constraint, $data);
        $this->em->flush();

        return HolidayConstraintResource::fromConstraint($constraint);
    }
}
