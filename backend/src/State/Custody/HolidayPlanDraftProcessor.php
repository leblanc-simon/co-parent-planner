<?php

declare(strict_types=1);

namespace App\State\Custody;

use ApiPlatform\Metadata\DeleteOperationInterface;
use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProcessorInterface;
use App\Dto\Custody\HolidayPlanResource;
use App\Dto\Custody\HolidayPlanVersionRequest;
use App\Exception\CustodyInputException;
use App\Exception\CustodyNotFoundException;
use App\Repository\SchoolHolidayRepository;
use App\Security\Custody\CustodyAccess;
use App\Service\Custody\HolidayPlanNegotiation;

/**
 * Brouillon privé d'un parent du rythme : enregistrer (`PUT`, idempotent par nature) ou abandonner
 * (`DELETE`). Vérifié sur la période de la famille active.
 *
 * @implements ProcessorInterface<mixed, HolidayPlanResource|null>
 */
final class HolidayPlanDraftProcessor implements ProcessorInterface
{
    public function __construct(
        private readonly CustodyAccess $access,
        private readonly SchoolHolidayRepository $holidays,
        private readonly HolidayPlanNegotiation $negotiation,
        private readonly HolidayPlanReader $reader,
    ) {
    }

    public function process(mixed $data, Operation $operation, array $uriVariables = [], array $context = []): ?HolidayPlanResource
    {
        [$ctx] = $this->access->negotiate();
        $holiday = $this->holidays->findInFamily($uriVariables['id'] ?? null, $ctx->family) ?? throw new CustodyNotFoundException();

        if ($operation instanceof DeleteOperationInterface) {
            $this->negotiation->discardDraft($ctx->membership, $holiday);

            return null;
        }
        if (!$data instanceof HolidayPlanVersionRequest || null === $data->plan) {
            throw new CustodyInputException('custody.error.rule_params_invalid');
        }
        $this->negotiation->saveDraft($ctx->membership, $holiday, $data->plan, $data->note);

        return $this->reader->read($holiday, $ctx->membership);
    }
}
