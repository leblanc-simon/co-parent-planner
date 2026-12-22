<?php

declare(strict_types=1);

namespace App\Service\Exchange;

use App\Entity\Exchange;
use App\Entity\Membership;
use App\Entity\Message;
use App\Enum\NotificationType;
use App\Repository\ExchangeRepository;
use App\Repository\MessageRepository;
use App\Service\Notification\NotificationEmitter;

/**
 * Notifications de la messagerie (refonte 2026-12, §7), appelées après commit.
 *
 * **Minimisation (M-4)** : les références transportées ne portent que des identifiants et, pour un
 * sujet, son titre (non chiffré). Le nom de l'auteur et le prénom de l'enfant sont des champs 🔒 :
 * le gestionnaire d'e-mail les résout au rendu depuis `authorId` / `childId`, ils ne vivent jamais
 * en clair dans la file Messenger. Le texte d'un mot ou d'une réponse n'est jamais transmis.
 *
 * **Anti-rafale** : un mot (ou une réponse à un mot) qui suit de moins de 10 minutes un autre écrit
 * du même auteur ne notifie pas — la première notification suffit à faire ouvrir l'application.
 */
final class MessagingNotifications
{
    public const string BURST_WINDOW = '-10 minutes';

    public function __construct(
        private readonly NotificationEmitter $notifier,
        private readonly ExchangeRepository $exchanges,
        private readonly MessageRepository $messages,
    ) {
    }

    public function exchangeCreated(Exchange $exchange, Membership $author): void
    {
        if ($exchange->isMemo()) {
            if ($this->exchanges->hasMemoByAuthorSince($author, $exchange, $exchange->getCreatedAt()->modify(self::BURST_WINDOW))) {
                return;
            }
            $this->notifier->emit(NotificationType::MemoPosted, $exchange->getFamily(), $author, (string) $exchange->getId(), $this->memoRefs($exchange, $author));

            return;
        }

        $this->notifier->emit(NotificationType::ExchangeOpened, $exchange->getFamily(), $author, (string) $exchange->getId(), $this->topicRefs($exchange, $author));
    }

    public function replied(Exchange $exchange, Message $message, Membership $author): void
    {
        if ($exchange->isMemo()) {
            if ($this->messages->hasReplyByAuthorSince($exchange, $author, $message, $message->getSentAt()->modify(self::BURST_WINDOW))) {
                return;
            }
            $this->notifier->emit(NotificationType::MemoReplied, $exchange->getFamily(), $author, (string) $message->getId(), $this->memoRefs($exchange, $author));

            return;
        }

        $this->notifier->emit(NotificationType::ExchangeMessage, $exchange->getFamily(), $author, (string) $message->getId(), $this->topicRefs($exchange, $author));
    }

    /**
     * Rappel `remind_on` d'un sujet (§2.1) : aux adultes habilités, une fois par date de rappel.
     */
    public function topicReminder(Exchange $exchange, \DateTimeImmutable $remindOn): void
    {
        $this->notifier->emit(
            NotificationType::TopicReminder,
            $exchange->getFamily(),
            null,
            (string) $exchange->getId().':'.$remindOn->format('Y-m-d'),
            ['exchangeId' => (string) $exchange->getId(), 'title' => $exchange->requireTitle()],
        );
    }

    /** @return array<string, string> */
    private function memoRefs(Exchange $exchange, Membership $author): array
    {
        $refs = ['authorId' => (string) $author->getId()];
        if (null !== $exchange->getChild()) {
            $refs['childId'] = (string) $exchange->getChild()->getId();
        }

        return $refs;
    }

    /** @return array<string, string> */
    private function topicRefs(Exchange $exchange, Membership $author): array
    {
        return [
            'exchangeId' => (string) $exchange->getId(),
            'title' => $exchange->requireTitle(),
            'authorId' => (string) $author->getId(),
        ];
    }
}
