<?php

declare(strict_types=1);

namespace App\Exception;

/**
 * Conflit d'état sur la garde → 409 : planning en discussion, version de proposition dépassée,
 * discussion déjà terminée. Reçoit une clé de traduction ICU `custody.error.*`.
 */
final class CustodyConflictException extends AbstractProblemException
{
    public const string TYPE = '/errors/conflict';

    public function __construct(string $detailKey)
    {
        parent::__construct(409, self::TYPE, $detailKey);
    }
}
