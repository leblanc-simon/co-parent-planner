<?php

declare(strict_types=1);

namespace App\Exception;

/** Geste de garde interdit à ce membre, pour une raison que le message nomme → 403. */
final class CustodyForbiddenException extends AbstractProblemException
{
    public const string TYPE = '/errors/forbidden';

    public function __construct(string $detailKey)
    {
        parent::__construct(403, self::TYPE, $detailKey);
    }
}
