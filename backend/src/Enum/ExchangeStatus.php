<?php

declare(strict_types=1);

namespace App\Enum;

/**
 * Cycle de vie d'un échange (cdc §2.6, Lot 6 ; refonte messagerie §3.2).
 *
 * - `open`    : en cours ;
 * - `decided` : décision tranchée, ou discussion close (forme historique du Lot 6) — **définitif** ;
 * - `done`    : sujet « réglé » (hors décision) — **réouvrable** par un membre habilité.
 *
 * Un mot reste toujours `open`.
 */
enum ExchangeStatus: string
{
    case Open = 'open';
    case Decided = 'decided';
    case Done = 'done';
}
