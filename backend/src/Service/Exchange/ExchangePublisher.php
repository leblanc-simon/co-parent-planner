<?php

declare(strict_types=1);

namespace App\Service\Exchange;

use App\Entity\Exchange;
use App\Entity\Family;
use Psr\Log\LoggerInterface;
use Symfony\Component\Mercure\HubInterface;
use Symfony\Component\Mercure\Update;
use Symfony\Component\Uid\Uuid;

/**
 * Diffuse les signaux temps réel des échanges (cdc §4.4, Lot 6 §3.7) : topic **liste**
 * `/families/{id}/exchanges` (création / clôture / décision → badge + liste) et topic **détail**
 * `/families/{id}/exchanges/{eid}` (message / vote / bascule → fil + options + statut).
 *
 * Refonte messagerie (M-3) : les **mots** ont leurs propres topics, `/families/{id}/memos` et
 * `/families/{id}/memos/{eid}`, que `RealtimeTokenProvider` n'accorde jamais au rôle enfant. La
 * charge n'est qu'un signal sans contenu, mais même le rythme des mots ne regarde que les adultes.
 *
 * **Best-effort, après commit** : un échec (hub injoignable) est journalisé sans jamais faire échouer
 * la mutation. Mises à jour **privées** (seuls les abonnés autorisés `exchanges ≥ view`). Charge =
 * Turbo Stream `refresh` (Turbo 8 morphing) ; le mobile reçoit le même signal et recharge sa fenêtre.
 */
final class ExchangePublisher
{
    public function __construct(
        private readonly HubInterface $hub,
        private readonly LoggerInterface $logger,
    ) {
    }

    /** Signal sur le topic liste (badge + collection) de la famille. */
    public function publishList(Family $family): void
    {
        $this->publishTopic(\sprintf('/families/%s/exchanges', $family->getId()));
    }

    /** Signal sur le topic liste des **mots** de la famille (flux, adultes seulement). */
    public function publishMemoList(Family $family): void
    {
        $this->publishTopic(\sprintf('/families/%s/memos', $family->getId()));
    }

    /**
     * Signal de la liste qui contient [$exchange] : celle des mots ou celle des sujets.
     */
    public function publishListOf(Exchange $exchange): void
    {
        $exchange->isMemo() ? $this->publishMemoList($exchange->getFamily()) : $this->publishList($exchange->getFamily());
    }

    /** Signal sur le topic détail d'un échange (fil, options, statut). */
    public function publishExchange(Exchange $exchange): void
    {
        $this->publishTopic($this->exchangeTopic($exchange->getFamily()->getId(), $exchange->getId(), $exchange->isMemo()));
    }

    /**
     * Un mot vient de passer à suivre : il quitte le flux et entre dans « À suivre ». Les abonnés au
     * détail du mot suivaient `/memos/{id}` — ils y reçoivent un dernier signal, après quoi le sujet
     * vit sur `/exchanges/{id}`.
     */
    public function publishPromoted(Exchange $exchange): void
    {
        $familyId = $exchange->getFamily()->getId();
        $this->publishMemoList($exchange->getFamily());
        $this->publishList($exchange->getFamily());
        $this->publishTopic($this->exchangeTopic($familyId, $exchange->getId(), true));
        $this->publishTopic($this->exchangeTopic($familyId, $exchange->getId(), false));
    }

    private function exchangeTopic(Uuid $familyId, Uuid $exchangeId, bool $memo): string
    {
        return \sprintf($memo ? '/families/%s/memos/%s' : '/families/%s/exchanges/%s', $familyId, $exchangeId);
    }

    private function publishTopic(string $topic): void
    {
        try {
            $this->hub->publish(new Update($topic, '<turbo-stream action="refresh"></turbo-stream>', private: true));
        } catch (\Throwable $e) {
            $this->logger->warning('Échec de publication temps réel d\'un échange.', ['topic' => $topic, 'exception' => $e]);
        }
    }
}
