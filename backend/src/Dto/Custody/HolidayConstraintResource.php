<?php

declare(strict_types=1);

namespace App\Dto\Custody;

use ApiPlatform\Metadata\ApiResource;
use ApiPlatform\Metadata\Delete;
use ApiPlatform\Metadata\GetCollection;
use ApiPlatform\Metadata\Post;
use ApiPlatform\Metadata\Put;
use App\Entity\HolidayConstraint;
use App\State\Custody\DeleteHolidayConstraintProcessor;
use App\State\Custody\HolidayConstraintsProvider;
use App\State\Custody\WriteHolidayConstraintProcessor;

/**
 * Contrainte d'une période de vacances (spec planning-vacances §2.4) : un camp, un mariage, un
 * séjour. Elle **n'attribue pas la garde** ; elle se lit à côté du planning.
 *
 * Lecture : `custody` ≥ view, jamais le rôle enfant. Écriture : les deux parents du rythme ;
 * remplacement et suppression par l'auteur seulement.
 */
#[ApiResource(
    shortName: 'HolidayConstraint',
    operations: [
        new GetCollection(
            uriTemplate: '/holidays/{id}/constraints',
            paginationEnabled: false,
            provider: HolidayConstraintsProvider::class,
        ),
        new Post(
            uriTemplate: '/holidays/{id}/constraints',
            status: 201,
            input: HolidayConstraintRequest::class,
            read: false,
            processor: WriteHolidayConstraintProcessor::class,
        ),
        new Put(
            uriTemplate: '/holiday-constraints/{id}',
            input: HolidayConstraintRequest::class,
            read: false,
            processor: WriteHolidayConstraintProcessor::class,
        ),
        new Delete(
            uriTemplate: '/holiday-constraints/{id}',
            output: false,
            read: false,
            processor: DeleteHolidayConstraintProcessor::class,
        ),
    ],
)]
class HolidayConstraintResource
{
    public string $id = '';

    public string $holidayId = '';

    /** `null` quand l'auteur a quitté la famille. */
    public ?string $authorMembershipId = null;

    /** Enfant concerné ; `null` = toute la famille. */
    public ?string $childId = null;

    public string $kind = 'other';

    public string $label = '';

    public string $startDate = '';

    public string $endDate = '';

    public bool $needsCustody = false;

    public static function fromConstraint(HolidayConstraint $c): self
    {
        $dto = new self();
        $dto->id = (string) $c->getId();
        $dto->holidayId = (string) $c->getSchoolHoliday()->getId();
        $dto->authorMembershipId = $c->getAuthorMembership() ? (string) $c->getAuthorMembership()->getId() : null;
        $dto->childId = $c->getChild() ? (string) $c->getChild()->getId() : null;
        $dto->kind = $c->getKind()->value;
        $dto->label = $c->getLabel();
        $dto->startDate = $c->getStartDate()->format('Y-m-d');
        $dto->endDate = $c->getEndDate()->format('Y-m-d');
        $dto->needsCustody = $c->needsCustody();

        return $dto;
    }
}
