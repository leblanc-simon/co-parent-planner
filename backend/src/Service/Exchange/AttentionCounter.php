<?php

declare(strict_types=1);

namespace App\Service\Exchange;

use App\Entity\Membership;
use App\Enum\ExchangeStatus;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Repository\ExchangeRepository;
use App\Security\Exchanges\ExchangeAccess;
use Psr\Clock\ClockInterface;

/**
 * Badge de navigation « ce qui m'attend » (refonte messagerie §3.3).
 *
 * Il comptait les échanges ouverts : un sujet dormant à six mois pesait autant qu'une question
 * posée ce matin, et le badge ne disait plus rien. Il compte désormais ce qui demande un geste du
 * membre :
 *
 *  - les **mots non lus** (jamais ouverts, ou dont une réponse est arrivée depuis), hors archives —
 *    jamais pour le rôle enfant, qui ne voit pas les mots (M-3) ;
 *  - les **sujets ouverts** où son vote est attendu, qui lui sont assignés, ou en retard.
 *
 * Un seul calcul, partagé par tous les écrans : la règle « qu'est-ce qui m'attend » ne doit pas
 * diverger d'un endroit à l'autre. Les états viennent de {@see ExchangeAssembler}, qui les calcule
 * déjà pour les cartes — même source, même verdict.
 */
final class AttentionCounter
{
    /** Au-delà, le badge affiche « 9+ » : inutile de lire plus loin que ce qu'il peut dire. */
    private const int MEMO_SCAN_LIMIT = 100;

    public function __construct(
        private readonly ExchangeRepository $exchanges,
        private readonly ExchangeAssembler $assembler,
        private readonly ClockInterface $clock,
    ) {
    }

    /** `null` sans droit de lecture sur les échanges : ni badge ni onglet. */
    public function count(Membership $viewer): ?int
    {
        if (!$viewer->can(RightDomain::Exchanges, RightLevel::View)) {
            return null;
        }
        $family = $viewer->getFamily();
        $tz = new \DateTimeZone($family->getTimezone());
        $now = $this->clock->now();
        $viewerId = (string) $viewer->getId();

        $count = 0;
        if (ExchangeAccess::canSeeMemos($viewer)) {
            $memos = $this->exchanges->listMemos($family, null, false, $now, limit: self::MEMO_SCAN_LIMIT);
            foreach ($this->assembler->list($memos, $tz, $viewer) as $memo) {
                if ($memo->hasUnread && $memo->authorMembershipId !== $viewerId) {
                    ++$count;
                }
            }
        }

        $topics = $this->exchanges->listTopics($family, [ExchangeStatus::Open], null, $now->setTimezone($tz));
        foreach ($this->assembler->list($topics, $tz, $viewer) as $topic) {
            if ($topic->overdue
                || 'awaiting_me' === $topic->stateKey
                || $topic->assigneeMembershipId === $viewerId) {
                ++$count;
            }
        }

        return $count;
    }
}
