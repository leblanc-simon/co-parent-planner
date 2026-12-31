<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

/**
 * Planning des vacances, étape 5 (specs/planning-vacances-2026-12.md V-6) : brouillons privés de
 * planning, un par parent et par période. `note` est chiffrée au repos. Aucune reprise de données.
 */
final class Version20261231020142 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'Brouillons de planning de vacances (holiday_plan_drafts).';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('CREATE TABLE holiday_plan_drafts (id UUID NOT NULL, plan JSON NOT NULL, note TEXT DEFAULT NULL, updated_at TIMESTAMP(0) WITHOUT TIME ZONE NOT NULL, school_holiday_id UUID NOT NULL, author_membership_id UUID NOT NULL, PRIMARY KEY (id))');
        $this->addSql('CREATE UNIQUE INDEX uniq_holiday_plan_draft_author ON holiday_plan_drafts (school_holiday_id, author_membership_id)');
        $this->addSql('CREATE INDEX IDX_32BD2E7836ABBE32 ON holiday_plan_drafts (school_holiday_id)');
        $this->addSql('CREATE INDEX IDX_32BD2E782CEECB20 ON holiday_plan_drafts (author_membership_id)');
        $this->addSql('ALTER TABLE holiday_plan_drafts ADD CONSTRAINT FK_32BD2E7836ABBE32 FOREIGN KEY (school_holiday_id) REFERENCES school_holidays (id) ON DELETE CASCADE NOT DEFERRABLE');
        $this->addSql('ALTER TABLE holiday_plan_drafts ADD CONSTRAINT FK_32BD2E782CEECB20 FOREIGN KEY (author_membership_id) REFERENCES memberships (id) ON DELETE CASCADE NOT DEFERRABLE');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('ALTER TABLE holiday_plan_drafts DROP CONSTRAINT FK_32BD2E7836ABBE32');
        $this->addSql('ALTER TABLE holiday_plan_drafts DROP CONSTRAINT FK_32BD2E782CEECB20');
        $this->addSql('DROP TABLE holiday_plan_drafts');
    }
}
