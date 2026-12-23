<?php

declare(strict_types=1);

namespace App\Enum;

/**
 * Nature d'un échange (refonte messagerie, `specs/refonte-messagerie-2026-12.md` §2.1, arbitrage M-1).
 *
 * - `memo`  : un **mot du quotidien** — sans titre ni type, un texte court et, éventuellement, un
 *   enfant concerné. Jamais visible du rôle `child` (M-3).
 * - `topic` : un **sujet à suivre** — titre, type, date concernée, responsable, rappel.
 *
 * Toutes les lignes antérieures à la refonte sont des sujets : c'est le défaut de la migration.
 */
enum ExchangeNature: string
{
    case Memo = 'memo';
    case Topic = 'topic';
}
