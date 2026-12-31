<?php

declare(strict_types=1);

namespace App\State\Custody;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProviderInterface;
use App\Dto\Custody\HolidayConstraintResource;
use App\Exception\CustodyNotFoundException;
use App\Repository\HolidayConstraintRepository;
use App\Repository\SchoolHolidayRepository;
use App\Security\Custody\CustodyAccess;

/**
 * Contraintes d'une période de vacances (custody:view, jamais le rôle enfant).
 *
 * @implements ProviderInterface<HolidayConstraintResource>
 */
final class HolidayConstraintsProvider implements ProviderInterface
{
    public function __construct(
        private readonly CustodyAccess $access,
        private readonly SchoolHolidayRepository $holidays,
        private readonly HolidayConstraintRepository $constraints,
    ) {
    }

    /**
     * @return list<HolidayConstraintResource>
     */
    public function provide(Operation $operation, array $uriVariables = [], array $context = []): array
    {
        $ctx = $this->access->readPlanning();
        $holiday = $this->holidays->findInFamily($uriVariables['id'] ?? null, $ctx->family) ?? throw new CustodyNotFoundException();

        return array_map(
            static fn ($c) => HolidayConstraintResource::fromConstraint($c),
            $this->constraints->findByHoliday($holiday),
        );
    }
}
