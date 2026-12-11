<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

/**
 * Push : l'appareil est désormais adressé par son FID (Firebase Installation ID, cible FCM
 * « direct-send » `message.fid`) et non plus par un jeton d'enregistrement FCM, déprécié depuis
 * Firebase Messaging 17.
 *
 * Les colonnes changent de nom avec leur nature (`token` → `fid`, `token_hash` → `fid_hash`). Les
 * enregistrements encore actifs portent un ancien jeton, que la cible `fid` n'accepte pas : ils sont
 * invalidés (la purge RGPD les retirera), et l'app réenregistre son FID à la prochaine ouverture de
 * session. Le canal push n'ayant jamais été configuré en production (Lot 11 en attente de recette),
 * aucun appareil réel n'est concerné.
 */
final class Version20261211230000 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'Push : device_tokens adressés par FID (token → fid, token_hash → fid_hash).';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('DROP INDEX uniq_device_token_active');
        $this->addSql('ALTER TABLE device_tokens RENAME COLUMN token TO fid');
        $this->addSql('ALTER TABLE device_tokens RENAME COLUMN token_hash TO fid_hash');
        $this->addSql("UPDATE device_tokens SET status = 'invalid', invalidated_at = NOW(), updated_at = NOW() WHERE status = 'active'");
        $this->addSql('CREATE UNIQUE INDEX uniq_device_fid_active ON device_tokens (fid_hash) WHERE ((status)::text = \'active\'::text)');
    }

    public function down(Schema $schema): void
    {
        // Les lignes invalidées ne sont pas rétablies : un FID n'est pas un jeton FCM.
        $this->addSql('DROP INDEX uniq_device_fid_active');
        $this->addSql('ALTER TABLE device_tokens RENAME COLUMN fid_hash TO token_hash');
        $this->addSql('ALTER TABLE device_tokens RENAME COLUMN fid TO token');
        $this->addSql('CREATE UNIQUE INDEX uniq_device_token_active ON device_tokens (token_hash) WHERE ((status)::text = \'active\'::text)');
    }
}
