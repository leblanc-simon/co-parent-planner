<?php

declare(strict_types=1);

namespace App\State\Custody;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProviderInterface;
use App\Dto\Custody\HolidayPlanResource;
use App\Exception\CustodyNotFoundException;
use App\Repository\SchoolHolidayRepository;
use App\Security\Custody\CustodyAccess;

/**
 * Planning d'une période (custody:view) ; la discussion n'y figure que pour les parents du rythme.
 *
 * @implements ProviderInterface<HolidayPlanResource>
 */
final class HolidayPlanProvider implements ProviderInterface
{
    public function __construct(
        private readonly CustodyAccess $access,
        private readonly SchoolHolidayRepository $holidays,
        private readonly HolidayPlanReader $reader,
    ) {
    }

    public function provide(Operation $operation, array $uriVariables = [], array $context = []): HolidayPlanResource
    {
        $ctx = $this->access->read();
        $holiday = $this->holidays->findInFamily($uriVariables['id'] ?? null, $ctx->family) ?? throw new CustodyNotFoundException();

        return $this->reader->read($holiday, $ctx->membership);
    }
}
