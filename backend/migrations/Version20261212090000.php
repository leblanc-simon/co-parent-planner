<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use App\Doctrine\Type\EncryptedStringType;
use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

/**
 * Refonte de la messagerie, étape 1 — socle de données (`specs/refonte-messagerie-2026-12.md` §2).
 *
 * - `exchanges.nature` (`memo` | `topic`) : **toutes les lignes existantes deviennent des sujets**,
 *   aucune reclassification automatique en mots n'est tentée (§2.4).
 * - `type` et `title` deviennent nullables (un mot n'a ni l'un ni l'autre).
 * - Date concernée (`concerned_start`/`concerned_end`), responsable, rappel, date de promotion.
 * - `last_activity_at`, initialisé au dernier message, à défaut à la création de l'échange.
 * - `exchange_reads.acknowledged_at` : l'accusé « Bien noté » (M-2).
 *
 * **`title` et `body` passent en 🔒** (M-4, §5) : un mot comme « Clémence privée de téléphone » ne
 * doit pas se lire dans un dump. Même procédure que `Version20260917204656` (enfants) : le DDL élargit
 * `title` en TEXT, puis `postUp()` chiffre chaque ligne en place, de façon **idempotente** (une valeur
 * déjà préfixée `enc:v1:` est laissée telle quelle) ; `preDown()` refait le chemin inverse avant que
 * `down()` ne rétrécisse la colonne. Aucun tri ni filtre SQL ne portait sur ces colonnes.
 */
final class Version20261212090000 extends AbstractMigration
{
    /** Colonnes de `exchanges` chiffrées au repos. */
    private const array COLUMNS = ['title', 'body'];

    public function getDescription(): string
    {
        return 'Messagerie : nature mot/sujet, date concernée, responsable, rappel, accusé ; chiffre title et body.';
    }

    public function up(Schema $schema): void
    {
        $this->addSql("ALTER TABLE exchanges ADD nature VARCHAR(8) DEFAULT 'topic' NOT NULL");
        $this->addSql('ALTER TABLE exchanges ADD concerned_start DATE DEFAULT NULL');
        $this->addSql('ALTER TABLE exchanges ADD concerned_end DATE DEFAULT NULL');
        $this->addSql('ALTER TABLE exchanges ADD remind_on DATE DEFAULT NULL');
        $this->addSql('ALTER TABLE exchanges ADD promoted_at TIMESTAMP(0) WITHOUT TIME ZONE DEFAULT NULL');
        $this->addSql('ALTER TABLE exchanges ADD last_activity_at TIMESTAMP(0) WITHOUT TIME ZONE DEFAULT NULL');
        $this->addSql('ALTER TABLE exchanges ADD assignee_membership_id UUID DEFAULT NULL');
        $this->addSql('ALTER TABLE exchanges ALTER type DROP NOT NULL');
        $this->addSql('ALTER TABLE exchanges ALTER title TYPE TEXT');
        $this->addSql('ALTER TABLE exchanges ALTER title DROP NOT NULL');

        // Dernière activité connue : le dernier message, à défaut la création de l'échange.
        $this->addSql(<<<'SQL'
            UPDATE exchanges e
               SET last_activity_at = COALESCE(
                   (SELECT MAX(m.sent_at) FROM messages m WHERE m.exchange_id = e.id),
                   e.created_at
               )
            SQL);
        $this->addSql('ALTER TABLE exchanges ALTER last_activity_at SET NOT NULL');

        $this->addSql('ALTER TABLE exchanges ADD CONSTRAINT FK_32043D231C7A2660 FOREIGN KEY (assignee_membership_id) REFERENCES memberships (id) ON DELETE SET NULL NOT DEFERRABLE');
        $this->addSql('CREATE INDEX idx_exchange_family_nature_activity ON exchanges (family_id, nature, last_activity_at)');
        $this->addSql('CREATE INDEX IDX_32043D231C7A2660 ON exchanges (assignee_membership_id)');

        $this->addSql('ALTER TABLE exchange_reads ADD acknowledged_at TIMESTAMP(0) WITHOUT TIME ZONE DEFAULT NULL');
    }

    /** Chiffre les lignes déjà écrites, une fois `title` élargi en TEXT par le DDL ci-dessus. */
    public function postUp(Schema $schema): void
    {
        $this->convertExistingRows(true);
    }

    /** Remet le clair pendant que `title` est encore du TEXT (le DDL de `down()` le rétrécit). */
    public function preDown(Schema $schema): void
    {
        $this->convertExistingRows(false);
    }

    public function down(Schema $schema): void
    {
        // Un mot n'a ni titre ni type : on ne peut pas revenir au schéma du Lot 6 en les gardant.
        $this->addSql("DELETE FROM exchanges WHERE nature = 'memo'");

        $this->addSql('ALTER TABLE exchange_reads DROP acknowledged_at');

        $this->addSql('ALTER TABLE exchanges DROP CONSTRAINT FK_32043D231C7A2660');
        $this->addSql('DROP INDEX idx_exchange_family_nature_activity');
        $this->addSql('DROP INDEX IDX_32043D231C7A2660');
        // Les statuts et types introduits par la refonte n'existent pas au Lot 6.
        $this->addSql("UPDATE exchanges SET status = 'decided' WHERE status = 'done'");
        $this->addSql("UPDATE exchanges SET type = 'discussion' WHERE type IN ('todo', 'appointment')");
        $this->addSql('ALTER TABLE exchanges ALTER title TYPE VARCHAR(200)');
        $this->addSql('ALTER TABLE exchanges ALTER title SET NOT NULL');
        $this->addSql('ALTER TABLE exchanges ALTER type SET NOT NULL');
        $this->addSql('ALTER TABLE exchanges DROP nature');
        $this->addSql('ALTER TABLE exchanges DROP concerned_start');
        $this->addSql('ALTER TABLE exchanges DROP concerned_end');
        $this->addSql('ALTER TABLE exchanges DROP remind_on');
        $this->addSql('ALTER TABLE exchanges DROP promoted_at');
        $this->addSql('ALTER TABLE exchanges DROP last_activity_at');
        $this->addSql('ALTER TABLE exchanges DROP assignee_membership_id');
    }

    private function convertExistingRows(bool $encrypt): void
    {
        $encryptor = EncryptedStringType::sharedEncryptor();
        $rows = $this->connection->fetchAllAssociative('SELECT id, title, body FROM exchanges');

        foreach ($rows as $row) {
            $changes = [];
            foreach (self::COLUMNS as $column) {
                $value = $row[$column];
                if (!\is_string($value)) {
                    continue; // NULL (corps facultatif, titre d'un mot) : rien à convertir.
                }
                $converted = $encrypt
                    ? ($encryptor->isEncrypted($value) ? null : $encryptor->encrypt($value))
                    : ($encryptor->isEncrypted($value) ? $encryptor->decrypt($value) : null);
                if (null !== $converted) {
                    $changes[$column] = $converted;
                }
            }

            if ([] === $changes) {
                continue;
            }

            $assignments = implode(', ', array_map(static fn (string $c): string => "$c = :$c", array_keys($changes)));
            $this->connection->executeStatement(
                "UPDATE exchanges SET $assignments WHERE id = :id",
                $changes + ['id' => $row['id']],
            );
        }
    }
}
