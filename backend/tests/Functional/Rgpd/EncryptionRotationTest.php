<?php

declare(strict_types=1);

namespace App\Tests\Functional\Rgpd;

use App\Doctrine\Type\EncryptedStringType;
use App\Entity\User;
use App\Enum\UserStatus;
use App\Security\Encryption\FieldEncryptor;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Console\Application;
use Symfony\Bundle\FrameworkBundle\Test\KernelTestCase;
use Symfony\Component\Clock\Clock;
use Symfony\Component\Console\Tester\CommandTester;

/**
 * Revue 2026-12 : `app:encryption:rotate` réécrit v1 → v2, chiffre un clair hérité, et rend la
 * lecture stricte sans risque.
 */
final class EncryptionRotationTest extends KernelTestCase
{
    public function testRotateRewritesLegacyAndPlaintextValues(): void
    {
        self::bootKernel();
        $em = self::getContainer()->get(EntityManagerInterface::class);
        self::assertInstanceOf(EntityManagerInterface::class, $em);

        $user = (new User())->setEmail('rotate@example.com')->setStatus(UserStatus::Active)
            ->setEmailVerifiedAt(Clock::get()->now())->setPasswordHash('x')->setFullName('Nom Courant');
        $em->persist($user);
        $em->flush();
        $id = (string) $user->getId();
        $connection = $em->getConnection();

        // Simule des données antérieures : format v1 (clé maîtresse brute) et clair hérité.
        $key = (string) base64_decode((string) ($_SERVER['APP_ENCRYPTION_KEY'] ?? ''), true);
        $nonce = random_bytes(12);
        $tag = '';
        $cipher = (string) openssl_encrypt('Nom Ancien', 'aes-256-gcm', $key, \OPENSSL_RAW_DATA, $nonce, $tag, '', 16);
        $connection->executeStatement('UPDATE users SET full_name = ?, phone = ? WHERE id = ?', [
            'enc:v1:'.base64_encode($nonce.$tag.$cipher), '0600000000', $id,
        ]);

        self::assertNotNull(self::$kernel);
        $tester = new CommandTester((new Application(self::$kernel))->find('app:encryption:rotate'));
        self::assertSame(0, $tester->execute([]));

        $row = $connection->fetchAssociative('SELECT full_name, phone FROM users WHERE id = ?', [$id]);
        self::assertIsArray($row);
        $encryptor = EncryptedStringType::sharedEncryptor();
        foreach (['full_name' => 'Nom Ancien', 'phone' => '0600000000'] as $column => $expected) {
            self::assertIsString($row[$column]);
            self::assertStringStartsWith('enc:v2:', $row[$column]);
            self::assertFalse($encryptor->needsReencryption($row[$column]));
            self::assertSame($expected, $encryptor->decrypt($row[$column]));
        }

        // Idempotente : un second passage ne réécrit rien.
        $tester->execute([]);
        self::assertStringContainsString('0 valeur(s)', $tester->getDisplay());
        self::assertInstanceOf(FieldEncryptor::class, $encryptor);
    }
}
