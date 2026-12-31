<?php

declare(strict_types=1);

namespace App\MessageHandler;

use App\Message\PurgeStaleHolidayDrafts;
use App\Repository\HolidayPlanDraftRepository;
use Psr\Log\LoggerInterface;
use Symfony\Component\Clock\ClockInterface;
use Symfony\Component\Messenger\Attribute\AsMessageHandler;

/** Retire les brouillons de planning restés sans modification (spec planning-vacances V-6). Idempotent. */
#[AsMessageHandler]
final class PurgeStaleHolidayDraftsHandler
{
    public const string RETENTION = '-30 days';

    public function __construct(
        private readonly HolidayPlanDraftRepository $drafts,
        private readonly ClockInterface $clock,
        private readonly LoggerInterface $logger,
    ) {
    }

    public function __invoke(PurgeStaleHolidayDrafts $message): void
    {
        $count = $this->drafts->deleteStale($this->clock->now()->modify(self::RETENTION));
        if ($count > 0) {
            $this->logger->info('Brouillons de planning purgés.', ['count' => $count]);
        }
    }
}
