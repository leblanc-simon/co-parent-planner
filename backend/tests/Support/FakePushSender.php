<?php

declare(strict_types=1);

namespace App\Tests\Support;

use App\Entity\DeviceToken;
use App\Service\Notification\Push\PushContent;
use App\Service\Notification\Push\PushResult;
use App\Service\Notification\Push\PushSender;

/**
 * Passerelle push de test (Lot 11 DoD) : aucun appel réseau. Enregistre chaque envoi et rend,
 * jeton par jeton, l'issue scriptée par le test (`Delivered` par défaut).
 */
final class FakePushSender implements PushSender
{
    public bool $enabled = true;

    /** @var list<array{fid: string, platform: string, content: PushContent}> */
    public array $sent = [];

    /** @var array<string, PushResult> issue forcée par FID */
    private array $results = [];

    public function isEnabled(): bool
    {
        return $this->enabled;
    }

    public function send(DeviceToken $device, PushContent $content): PushResult
    {
        $result = $this->results[$device->getFid()] ?? PushResult::Delivered;
        if (PushResult::Delivered === $result) {
            $this->sent[] = ['fid' => $device->getFid(), 'platform' => $device->getPlatform()->value, 'content' => $content];
        }

        return $result;
    }

    public function willAnswer(string $fid, PushResult $result): void
    {
        $this->results[$fid] = $result;
    }

    /** @return list<string> FID effectivement servis */
    public function sentFids(): array
    {
        return array_map(static fn (array $s): string => $s['fid'], $this->sent);
    }
}
