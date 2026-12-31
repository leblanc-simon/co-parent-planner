<?php

declare(strict_types=1);

namespace App\Enum;

/** État d'une discussion sur le planning d'une période de vacances (spec planning-vacances §2.3). */
enum HolidayProposalStatus: string
{
    case Open = 'open';
    case Accepted = 'accepted';
    /** Close sans accord : le planning en vigueur n'a pas changé. */
    case Closed = 'closed';
}
