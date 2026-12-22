<?php

declare(strict_types=1);

namespace App\MessageHandler;

use App\Entity\Exchange;
use App\Enum\NotificationType;
use App\Message\SendDeadlineReminders;
use App\Repository\ExchangeRepository;
use App\Service\Exchange\MessagingNotifications;
use App\Service\Notification\NotificationEmitter;
use Psr\Clock\ClockInterface;
use Symfony\Component\Messenger\Attribute\AsMessageHandler;

/**
 * Balaye les décisions ouvertes à échéance (Lot 7 §3.9, US-NOTIF-6) et émet un rappel « échéance
 * demain » (< 24 h avant la fin de journée d'échéance) puis « en retard » (échéance dépassée). La
 * déduplication est portée par la clé `(type:exchangeId:kind × destinataire)` de `NotificationDispatch`
 * : le job peut tourner souvent sans renvoyer. Une décision tranchée sort du balayage (statut ≠ open).
 *
 * Même passe pour le **rappel d'un sujet à suivre** (refonte messagerie §2.1, `topic_reminder`) : le
 * jour `remind_on`, à partir de 08:00 dans le fuseau de la famille. Un sujet réglé n'est plus rappelé.
 */
#[AsMessageHandler]
final class SendDeadlineRemindersHandler
{
    /** Heure locale (fuseau famille) à partir de laquelle part le rappel d'un sujet. */
    private const int REMIND_HOUR = 8;

    public function __construct(
        private readonly ExchangeRepository $exchanges,
        private readonly NotificationEmitter $notifier,
        private readonly MessagingNotifications $messaging,
        private readonly ClockInterface $clock,
    ) {
    }

    public function __invoke(SendDeadlineReminders $message): void
    {
        $now = $this->clock->now();

        foreach ($this->exchanges->findOpenDecisionsWithDeadline() as $exchange) {
            $deadline = $exchange->getDeadline();
            if (null === $deadline) {
                continue;
            }
            $tz = new \DateTimeZone($exchange->getFamily()->getTimezone());
            $endOfDeadline = new \DateTimeImmutable($deadline->format('Y-m-d').' 23:59:59.999999', $tz);

            [$type, $kind] = match (true) {
                $now > $endOfDeadline => [NotificationType::DecisionOverdue, 'overdue'],
                $now >= $endOfDeadline->modify('-1 day') => [NotificationType::DecisionReminder, 'before_24h'],
                default => [null, null],
            };
            if (null === $type || null === $kind) {
                continue;
            }

            $this->notify($exchange, $type, $kind);
        }

        $this->remindTopics($now);
    }

    private function remindTopics(\DateTimeImmutable $now): void
    {
        // Fenêtre large d'un jour de part et d'autre : la date locale dépend du fuseau de chaque famille.
        $utc = $now->setTimezone(new \DateTimeZone('UTC'));
        foreach ($this->exchanges->findOpenTopicsToRemind($utc->modify('-1 day'), $utc->modify('+1 day')) as $exchange) {
            $remindOn = $exchange->getRemindOn();
            if (null === $remindOn || null === $exchange->getTitle()) {
                continue;
            }
            $local = $now->setTimezone(new \DateTimeZone($exchange->getFamily()->getTimezone()));
            if ($local->format('Y-m-d') !== $remindOn->format('Y-m-d') || (int) $local->format('G') < self::REMIND_HOUR) {
                continue;
            }
            $this->messaging->topicReminder($exchange, $remindOn);
        }
    }

    private function notify(Exchange $exchange, NotificationType $type, string $kind): void
    {
        $this->notifier->emit(
            $type,
            $exchange->getFamily(),
            null, // pas d'auteur : rappel adressé à tous les participants habilités
            (string) $exchange->getId().':'.$kind,
            ['exchangeId' => (string) $exchange->getId(), 'title' => $exchange->requireTitle()],
        );
    }
}
