<?php

declare(strict_types=1);

namespace App\Dto\Exchange;

use App\Entity\ExchangeRead;

/**
 * Un accusé « Bien noté » sur un mot (arbitrage M-2) : qui, et quand. Seul l'accusé **volontaire**
 * est exposé ; la date de lecture (`ExchangeRead.lastReadAt`) ne l'est jamais.
 */
class AcknowledgementView
{
    public string $membershipId = '';
    public string $name = '';
    public string $at = '';

    public static function fromEntity(ExchangeRead $read, \DateTimeZone $tz): self
    {
        $at = $read->getAcknowledgedAt();
        \assert(null !== $at);
        $user = $read->getMembership()->getUser();

        $view = new self();
        $view->membershipId = (string) $read->getMembership()->getId();
        $view->name = $user->getFullName() ?: $user->getEmail();
        $view->at = $at->setTimezone($tz)->format(\DateTimeInterface::ATOM);

        return $view;
    }
}
