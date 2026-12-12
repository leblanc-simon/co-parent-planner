<?php

declare(strict_types=1);

namespace App\Security\Encryption;

use Doctrine\DBAL\Connection;

/**
 * Recalcule les index aveugles à partir des valeurs chiffrées qu'ils indexent.
 *
 * Nécessaire quand la clé HMAC change : passage à la clé dérivée (migration
 * `Version20261212100000`) ou rotation de la clé maîtresse (`app:encryption:rotate`). Sans état ni
 * conteneur : utilisable depuis une migration. Les empreintes d'`audit_logs.metadata.email_hash`
 * ne sont pas recalculables (l'e-mail n'y est pas conservé) et restent sous l'ancienne clé.
 */
final readonly class BlindIndexRebuilder
{
    /** table => [colonne chiffrée, colonne d'empreinte, normalisée ?] */
    private const array INDEXES = [
        'invitations' => ['email', 'email_hash', true],
        'device_tokens' => ['fid', 'fid_hash', false],
    ];

    public function __construct(
        private Connection $connection,
        private FieldEncryptor $encryptor,
        private BlindIndexHasher $hasher,
    ) {
    }

    /** @return int nombre de lignes réécrites */
    public function rebuild(): int
    {
        $updated = 0;
        foreach (self::INDEXES as $table => [$source, $hashColumn, $normalized]) {
            $rows = $this->connection->fetchAllAssociative(\sprintf('SELECT id, %s AS v FROM %s', $source, $table));
            foreach ($rows as $row) {
                $plain = $this->encryptor->decrypt(\is_string($row['v']) ? $row['v'] : null);
                if (null === $plain) {
                    continue;
                }
                $hash = $normalized ? $this->hasher->hash($plain) : $this->hasher->hashExact($plain);
                $updated += (int) $this->connection->executeStatement(
                    \sprintf('UPDATE %s SET %s = :h WHERE id = :id AND %s <> :h', $table, $hashColumn, $hashColumn),
                    ['h' => $hash, 'id' => $row['id']],
                );
            }
        }

        return $updated;
    }
}
