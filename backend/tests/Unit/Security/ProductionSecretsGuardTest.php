<?php

declare(strict_types=1);

namespace App\Tests\Unit\Security;

use App\Security\ProductionSecretsGuard;
use PHPUnit\Framework\TestCase;

final class ProductionSecretsGuardTest extends TestCase
{
    public function testRejectsTheCommittedEncryptionKey(): void
    {
        $this->expectException(\RuntimeException::class);
        $this->expectExceptionMessage('APP_ENCRYPTION_KEY');

        ProductionSecretsGuard::assertNoDevSecrets(['APP_ENCRYPTION_KEY' => 'ERA17y4xejfPQrEqVvRDYXRYv8PlWwz6feNlAvXEpNs=']);
    }

    public function testEveryValueOfTheCommittedDotEnvIsRejected(): void
    {
        $dotEnv = (string) file_get_contents(\dirname(__DIR__, 3).'/.env');
        foreach (ProductionSecretsGuard::VARIABLES as $name) {
            self::assertMatchesRegularExpression('/^'.$name.'=/m', $dotEnv, $name.' doit rester déclaré dans .env');
            self::assertSame(1, preg_match('/^'.$name.'="?([^"\n]*)"?$/m', $dotEnv, $m));

            try {
                ProductionSecretsGuard::assertNoDevSecrets([$name => $m[1] ?? '']);
                self::fail($name.' : la valeur de .env doit être refusée en prod (empreinte à ajouter).');
            } catch (\RuntimeException $e) {
                self::assertStringContainsString($name, $e->getMessage());
            }
        }
    }

    public function testAcceptsDeploymentSpecificValues(): void
    {
        ProductionSecretsGuard::assertNoDevSecrets([
            'APP_SECRET' => bin2hex(random_bytes(16)),
            'APP_ENCRYPTION_KEY' => base64_encode(random_bytes(32)),
            'JWT_PASSPHRASE' => bin2hex(random_bytes(16)),
            'MERCURE_JWT_SECRET' => bin2hex(random_bytes(32)),
        ]);
        $this->addToAssertionCount(1);
    }
}
