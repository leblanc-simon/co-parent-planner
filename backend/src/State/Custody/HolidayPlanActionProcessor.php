<?php

declare(strict_types=1);

namespace App\State\Custody;

use ApiPlatform\Metadata\Operation;
use ApiPlatform\State\ProcessorInterface;
use App\Dto\Custody\HolidayPlanAcceptRequest;
use App\Dto\Custody\HolidayPlanResource;
use App\Dto\Custody\HolidayPlanVersionRequest;
use App\Exception\CustodyInputException;
use App\Exception\CustodyNotFoundException;
use App\Repository\SchoolHolidayRepository;
use App\Security\Custody\CustodyAccess;
use App\Service\Custody\HolidayPlanNegotiation;

/**
 * Gestes d'une discussion de planning : envoyer une version, accepter, clore. Réservés aux deux
 * parents du rythme, vérifiés sur la période de la famille active. Rejouables (`Idempotency-Key`).
 *
 * @implements ProcessorInterface<mixed, HolidayPlanResource>
 */
final class HolidayPlanActionProcessor implements ProcessorInterface
{
    public function __construct(
        private readonly CustodyAccess $access,
        private readonly SchoolHolidayRepository $holidays,
        private readonly HolidayPlanNegotiation $negotiation,
        private readonly HolidayPlanReader $reader,
    ) {
    }

    public function process(mixed $data, Operation $operation, array $uriVariables = [], array $context = []): HolidayPlanResource
    {
        [$ctx] = $this->access->negotiate();
        $holiday = $this->holidays->findInFamily($uriVariables['id'] ?? null, $ctx->family) ?? throw new CustodyNotFoundException();

        if ($data instanceof HolidayPlanVersionRequest) {
            $this->negotiation->send($ctx->membership, $holiday, $data->plan ?? throw new CustodyInputException('custody.error.rule_params_invalid'), $data->note);
        } elseif ($data instanceof HolidayPlanAcceptRequest) {
            $this->negotiation->accept($ctx->membership, $holiday, $data->number ?? throw new CustodyInputException('custody.error.rule_params_invalid'));
        } else {
            $this->negotiation->close($ctx->membership, $holiday);
        }

        return $this->reader->read($holiday, $ctx->membership);
    }
}
