<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use App\Security\Encryption\BlindIndexHasher;
use App\Security\Encryption\BlindIndexRebuilder;
use App\Security\Encryption\FieldEncryptor;
use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

/**
 * Revue 2026-12 (constat bas, crypto) : la clé HMAC du blind index est désormais dérivée de la clé
 * maîtresse (HKDF), au lieu d'être la clé AES elle-même, et la normalisation passe en NFC. Les
 * empreintes existantes (`invitations.email_hash`, `device_tokens.fid_hash`) sont recalculées depuis
 * les valeurs chiffrées. Aucun changement de schéma. Les valeurs chiffrées restent au format v1,
 * lisible ; `app:encryption:rotate` les réécrit en v2 (étape de mise à jour, infra/INSTALL.md).
 */
final class Version20261212100000 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'Blind index : clé HMAC dérivée (HKDF) et normalisation NFC — recalcul des empreintes.';
    }

    public function up(Schema $schema): void
    {
        (new BlindIndexRebuilder($this->connection, FieldEncryptor::fromEnv(), BlindIndexHasher::fromEnv()))->rebuild();
    }

    public function down(Schema $schema): void
    {
        $this->throwIrreversibleMigrationException('Les empreintes sous l\'ancienne clé ne sont pas reconstruites.');
    }
}
