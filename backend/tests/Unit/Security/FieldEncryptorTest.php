<?php

declare(strict_types=1);

namespace App\Tests\Unit\Security;

use App\Security\Encryption\FieldEncryptor;
use PHPUnit\Framework\Attributes\CoversClass;
use PHPUnit\Framework\TestCase;

#[CoversClass(FieldEncryptor::class)]
final class FieldEncryptorTest extends TestCase
{
    private function encryptor(): FieldEncryptor
    {
        return new FieldEncryptor(str_repeat("\x01", 32));
    }

    public function testRoundTrip(): void
    {
        $enc = $this->encryptor();
        $plain = 'Jean Dupont — 0612345678 — éàü';

        $cipher = $enc->encrypt($plain);

        self::assertNotNull($cipher);
        self::assertNotSame($plain, $cipher, 'Le ciphertext ne doit pas être le clair.');
        self::assertStringStartsWith('enc:v2:', (string) $cipher);
        self::assertSame($plain, $enc->decrypt($cipher));
    }

    public function testNullStaysNull(): void
    {
        $enc = $this->encryptor();
        self::assertNull($enc->encrypt(null));
        self::assertNull($enc->decrypt(null));
    }

    public function testCiphertextIsNonDeterministic(): void
    {
        $enc = $this->encryptor();
        // Nonce aléatoire : deux chiffrements du même clair diffèrent (pas d'oracle d'égalité).
        self::assertNotSame($enc->encrypt('secret'), $enc->encrypt('secret'));
    }

    public function testUnprefixedValueIsRejected(): void
    {
        // Revue 2026-12 : un clair injecté dans un champ 🔒 n'est plus accepté tel quel.
        $this->expectException(\RuntimeException::class);
        $this->encryptor()->decrypt('clair');
    }

    public function testLegacyV1FormatIsStillReadable(): void
    {
        $key = str_repeat("\x01", 32);
        $nonce = random_bytes(12);
        $tag = '';
        $cipher = (string) openssl_encrypt('ancien', 'aes-256-gcm', $key, \OPENSSL_RAW_DATA, $nonce, $tag, '', 16);
        $v1 = 'enc:v1:'.base64_encode($nonce.$tag.$cipher);

        $enc = $this->encryptor();
        self::assertSame('ancien', $enc->decrypt($v1));
        self::assertTrue($enc->needsReencryption($v1));
        self::assertFalse($enc->needsReencryption((string) $enc->encrypt('neuf')));
    }

    public function testRotationKeepsOldValuesReadable(): void
    {
        $old = $this->encryptor();
        $cipher = (string) $old->encrypt('avant rotation');

        $rotated = new FieldEncryptor(str_repeat("\x02", 32), [str_repeat("\x01", 32)]);
        self::assertSame('avant rotation', $rotated->decrypt($cipher));
        self::assertTrue($rotated->needsReencryption($cipher));

        $rewritten = (string) $rotated->encrypt('avant rotation');
        self::assertStringStartsWith('enc:v2:'.FieldEncryptor::keyId(str_repeat("\x02", 32)).':', $rewritten);
        self::assertFalse($rotated->needsReencryption($rewritten));
    }

    public function testHeaderIsAuthenticated(): void
    {
        // Substituer l'identifiant de clé (même clé connue sous deux kid) casse l'authentification.
        $enc = new FieldEncryptor(str_repeat("\x01", 32), [str_repeat("\x02", 32)]);
        $cipher = (string) $enc->encrypt('lié à son en-tête');
        $swapped = str_replace(FieldEncryptor::keyId(str_repeat("\x01", 32)), FieldEncryptor::keyId(str_repeat("\x02", 32)), $cipher);

        $this->expectException(\RuntimeException::class);
        $enc->decrypt($swapped);
    }

    public function testTamperedCiphertextIsRejected(): void
    {
        $enc = $this->encryptor();
        $cipher = (string) $enc->encrypt('intègre ?');
        $tampered = substr($cipher, 0, -2).'00';

        $this->expectException(\RuntimeException::class);
        $enc->decrypt($tampered);
    }

    public function testWrongKeyCannotDecrypt(): void
    {
        $cipher = $this->encryptor()->encrypt('secret');
        $other = new FieldEncryptor(str_repeat("\x02", 32));

        $this->expectException(\RuntimeException::class);
        $other->decrypt($cipher);
    }

    public function testInvalidKeyLengthRejected(): void
    {
        $this->expectException(\InvalidArgumentException::class);
        new FieldEncryptor('trop-court');
    }
}
