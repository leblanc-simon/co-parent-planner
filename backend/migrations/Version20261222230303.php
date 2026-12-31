<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

/**
 * Planning des vacances, étape 4 (specs/planning-vacances-2026-12.md §2.3) : discussions de
 * planning et leurs versions. Une seule discussion ouverte par période (index unique partiel) ;
 * `note` est chiffrée au repos. Aucune reprise de données.
 */
final class Version20261222230303 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'Propositions de planning de vacances (holiday_proposals, holiday_proposal_versions).';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('CREATE TABLE holiday_proposal_versions (id UUID NOT NULL, number INT NOT NULL, plan JSON NOT NULL, note TEXT DEFAULT NULL, sent_at TIMESTAMP(0) WITHOUT TIME ZONE NOT NULL, proposal_id UUID NOT NULL, author_membership_id UUID DEFAULT NULL, PRIMARY KEY (id))');
        $this->addSql('CREATE UNIQUE INDEX uniq_holiday_proposal_version_number ON holiday_proposal_versions (proposal_id, number)');
        $this->addSql('CREATE INDEX IDX_D0AFDDB7F4792058 ON holiday_proposal_versions (proposal_id)');
        $this->addSql('CREATE INDEX IDX_D0AFDDB72CEECB20 ON holiday_proposal_versions (author_membership_id)');
        $this->addSql('CREATE TABLE holiday_proposals (id UUID NOT NULL, status VARCHAR(8) NOT NULL, version INT DEFAULT 1 NOT NULL, created_at TIMESTAMP(0) WITHOUT TIME ZONE NOT NULL, updated_at TIMESTAMP(0) WITHOUT TIME ZONE NOT NULL, family_id UUID NOT NULL, school_holiday_id UUID NOT NULL, opened_by_id UUID DEFAULT NULL, closed_by_id UUID DEFAULT NULL, accepted_version_id UUID DEFAULT NULL, PRIMARY KEY (id))');
        $this->addSql('CREATE UNIQUE INDEX uniq_holiday_proposal_open ON holiday_proposals (school_holiday_id) WHERE ((status)::text = \'open\'::text)');
        $this->addSql('CREATE INDEX IDX_3D8F90C3C35E566A ON holiday_proposals (family_id)');
        $this->addSql('CREATE INDEX IDX_3D8F90C336ABBE32 ON holiday_proposals (school_holiday_id)');
        $this->addSql('CREATE INDEX IDX_3D8F90C3AB159F5 ON holiday_proposals (opened_by_id)');
        $this->addSql('CREATE INDEX IDX_3D8F90C3E1FA7797 ON holiday_proposals (closed_by_id)');
        $this->addSql('CREATE INDEX IDX_3D8F90C3862B247B ON holiday_proposals (accepted_version_id)');
        $this->addSql('ALTER TABLE holiday_proposal_versions ADD CONSTRAINT FK_D0AFDDB7F4792058 FOREIGN KEY (proposal_id) REFERENCES holiday_proposals (id) ON DELETE CASCADE NOT DEFERRABLE');
        $this->addSql('ALTER TABLE holiday_proposal_versions ADD CONSTRAINT FK_D0AFDDB72CEECB20 FOREIGN KEY (author_membership_id) REFERENCES memberships (id) ON DELETE SET NULL NOT DEFERRABLE');
        $this->addSql('ALTER TABLE holiday_proposals ADD CONSTRAINT FK_3D8F90C3C35E566A FOREIGN KEY (family_id) REFERENCES families (id) ON DELETE CASCADE NOT DEFERRABLE');
        $this->addSql('ALTER TABLE holiday_proposals ADD CONSTRAINT FK_3D8F90C336ABBE32 FOREIGN KEY (school_holiday_id) REFERENCES school_holidays (id) ON DELETE CASCADE NOT DEFERRABLE');
        $this->addSql('ALTER TABLE holiday_proposals ADD CONSTRAINT FK_3D8F90C3AB159F5 FOREIGN KEY (opened_by_id) REFERENCES memberships (id) ON DELETE SET NULL NOT DEFERRABLE');
        $this->addSql('ALTER TABLE holiday_proposals ADD CONSTRAINT FK_3D8F90C3E1FA7797 FOREIGN KEY (closed_by_id) REFERENCES memberships (id) ON DELETE SET NULL NOT DEFERRABLE');
        $this->addSql('ALTER TABLE holiday_proposals ADD CONSTRAINT FK_3D8F90C3862B247B FOREIGN KEY (accepted_version_id) REFERENCES holiday_proposal_versions (id) ON DELETE SET NULL NOT DEFERRABLE');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('ALTER TABLE holiday_proposal_versions DROP CONSTRAINT FK_D0AFDDB7F4792058');
        $this->addSql('ALTER TABLE holiday_proposal_versions DROP CONSTRAINT FK_D0AFDDB72CEECB20');
        $this->addSql('ALTER TABLE holiday_proposals DROP CONSTRAINT FK_3D8F90C3C35E566A');
        $this->addSql('ALTER TABLE holiday_proposals DROP CONSTRAINT FK_3D8F90C336ABBE32');
        $this->addSql('ALTER TABLE holiday_proposals DROP CONSTRAINT FK_3D8F90C3AB159F5');
        $this->addSql('ALTER TABLE holiday_proposals DROP CONSTRAINT FK_3D8F90C3E1FA7797');
        $this->addSql('ALTER TABLE holiday_proposals DROP CONSTRAINT FK_3D8F90C3862B247B');
        $this->addSql('DROP TABLE holiday_proposal_versions');
        $this->addSql('DROP TABLE holiday_proposals');
    }
}
