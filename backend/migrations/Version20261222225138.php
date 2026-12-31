<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

/**
 * Planning des vacances, étape 3 (specs/planning-vacances-2026-12.md §2.4) : contraintes d'une période
 * de vacances. `label` est chiffré au repos (TEXT) ; aucune reprise de données.
 */
final class Version20261222225138 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'Contraintes de vacances (holiday_constraints).';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('CREATE TABLE holiday_constraints (id UUID NOT NULL, kind VARCHAR(8) DEFAULT \'other\' NOT NULL, label TEXT NOT NULL, start_date DATE NOT NULL, end_date DATE NOT NULL, needs_custody BOOLEAN DEFAULT false NOT NULL, created_at TIMESTAMP(0) WITHOUT TIME ZONE NOT NULL, updated_at TIMESTAMP(0) WITHOUT TIME ZONE NOT NULL, family_id UUID NOT NULL, school_holiday_id UUID NOT NULL, author_membership_id UUID DEFAULT NULL, child_id UUID DEFAULT NULL, PRIMARY KEY (id))');
        $this->addSql('CREATE INDEX idx_holiday_constraint_holiday ON holiday_constraints (school_holiday_id, start_date)');
        $this->addSql('CREATE INDEX IDX_224BC47FC35E566A ON holiday_constraints (family_id)');
        $this->addSql('CREATE INDEX IDX_224BC47F36ABBE32 ON holiday_constraints (school_holiday_id)');
        $this->addSql('CREATE INDEX IDX_224BC47F2CEECB20 ON holiday_constraints (author_membership_id)');
        $this->addSql('CREATE INDEX IDX_224BC47FDD62C21B ON holiday_constraints (child_id)');
        $this->addSql('ALTER TABLE holiday_constraints ADD CONSTRAINT FK_224BC47FC35E566A FOREIGN KEY (family_id) REFERENCES families (id) ON DELETE CASCADE NOT DEFERRABLE');
        $this->addSql('ALTER TABLE holiday_constraints ADD CONSTRAINT FK_224BC47F36ABBE32 FOREIGN KEY (school_holiday_id) REFERENCES school_holidays (id) ON DELETE CASCADE NOT DEFERRABLE');
        $this->addSql('ALTER TABLE holiday_constraints ADD CONSTRAINT FK_224BC47F2CEECB20 FOREIGN KEY (author_membership_id) REFERENCES memberships (id) ON DELETE SET NULL NOT DEFERRABLE');
        $this->addSql('ALTER TABLE holiday_constraints ADD CONSTRAINT FK_224BC47FDD62C21B FOREIGN KEY (child_id) REFERENCES children (id) ON DELETE SET NULL NOT DEFERRABLE');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('ALTER TABLE holiday_constraints DROP CONSTRAINT FK_224BC47FC35E566A');
        $this->addSql('ALTER TABLE holiday_constraints DROP CONSTRAINT FK_224BC47F36ABBE32');
        $this->addSql('ALTER TABLE holiday_constraints DROP CONSTRAINT FK_224BC47F2CEECB20');
        $this->addSql('ALTER TABLE holiday_constraints DROP CONSTRAINT FK_224BC47FDD62C21B');
        $this->addSql('DROP TABLE holiday_constraints');
    }
}
