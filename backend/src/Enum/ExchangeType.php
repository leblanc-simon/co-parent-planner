<?php

declare(strict_types=1);

namespace App\Enum;

/**
 * Type d'un **sujet à suivre** (cdc §2.6, Lot 6 ; refonte messagerie §3.2). Un mot (`memo`) n'a pas
 * de type.
 *
 * - `discussion`  : à discuter, fil ouvert sans choix figé ;
 * - `decision`    : à décider, ≥ 2 options à trancher (règles `DecisionEngine`) ;
 * - `todo`        : à faire, avec un responsable éventuel ;
 * - `appointment` : rendez-vous, avec un responsable éventuel.
 */
enum ExchangeType: string
{
    case Discussion = 'discussion';
    case Decision = 'decision';
    case Todo = 'todo';
    case Appointment = 'appointment';
}
