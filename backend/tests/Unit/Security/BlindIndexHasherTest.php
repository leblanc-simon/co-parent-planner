<?php

declare(strict_types=1);

namespace App\Tests\Unit\Security;

use App\Security\Encryption\BlindIndexHasher;
use PHPUnit\Framework\TestCase;

final class BlindIndexHasherTest extends TestCase
{
    public function testNormalizesUnicodeCaseAndSpaces(): void
    {
        $hasher = new BlindIndexHasher(str_repeat("\x01", 32));
        $composed = "jos\u{00E9}@example.com";
        $decomposed = " JOSE\u{0301}@Example.com ";

        self::assertSame($hasher->hash($composed), $hasher->hash($decomposed));
    }

    public function testKeyIsNotTheRawMasterKey(): void
    {
        // Séparation des usages : le HMAC n'utilise pas la clé AES/maîtresse brute.
        $master = str_repeat("\x01", 32);
        self::assertNotSame(hash_hmac('sha256', 'x', $master), (new BlindIndexHasher($master))->hashExact('x'));
    }
}
