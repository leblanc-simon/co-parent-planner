<?php

declare(strict_types=1);

namespace App\Entity;

use App\Attribute\PersonalData;
use App\Doctrine\Type\EncryptedStringType;
use App\Entity\Concern\TimestampableTrait;
use App\Enum\DataCategory;
use App\Enum\HolidayConstraintKind;
use App\Repository\HolidayConstraintRepository;
use Doctrine\ORM\Mapping as ORM;
use Symfony\Bridge\Doctrine\Types\UuidType;
use Symfony\Component\Uid\Uuid;

/**
 * Contrainte à prendre en compte dans le planning d'une période de vacances (spec
 * planning-vacances §2.4) : un camp, un mariage, un séjour chez les grands-parents.
 *
 * Elle appartient à la **période**, pas à une version de planning, et **n'attribue pas la garde** :
 * elle se dessine sous la frise et, si son auteur souhaite avoir les enfants à ces dates
 * (`needsCustody`), signale un conflit quand le planning les confie à l'autre parent.
 *
 * `label` est **chiffré au repos** 🔒 — d'où l'absence de tout tri ou filtre SQL sur lui (le tri
 * porte sur `start_date`). Aucun champ typé santé.
 */
#[ORM\Entity(repositoryClass: HolidayConstraintRepository::class)]
#[ORM\Table(name: 'holiday_constraints')]
#[ORM\Index(name: 'idx_holiday_constraint_holiday', columns: ['school_holiday_id', 'start_date'])]
#[ORM\HasLifecycleCallbacks]
class HolidayConstraint
{
    use TimestampableTrait;

    #[ORM\Id]
    #[ORM\Column(type: UuidType::NAME, unique: true)]
    private Uuid $id;

    #[ORM\ManyToOne(targetEntity: Family::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private Family $family;

    #[ORM\ManyToOne(targetEntity: SchoolHoliday::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private SchoolHoliday $schoolHoliday;

    /** Auteur ; **nullable + SET NULL** pour survivre à l'anonymisation d'un membre. */
    #[ORM\ManyToOne(targetEntity: Membership::class)]
    #[ORM\JoinColumn(name: 'author_membership_id', nullable: true, onDelete: 'SET NULL')]
    private ?Membership $authorMembership = null;

    /** Enfant concerné, ou toute la famille si `null`. */
    #[ORM\ManyToOne(targetEntity: Child::class)]
    #[ORM\JoinColumn(name: 'child_id', nullable: true, onDelete: 'SET NULL')]
    private ?Child $child = null;

    #[ORM\Column(length: 8, enumType: HolidayConstraintKind::class, options: ['default' => 'other'])]
    private HolidayConstraintKind $kind = HolidayConstraintKind::Other;

    /** Libellé libre, borné à 120 caractères en PHP (`HolidayConstraintWriter`). */
    #[PersonalData(
        category: DataCategory::Content,
        purpose: 'Noter une contrainte à prendre en compte dans le planning des vacances.',
        legalBasis: 'Exécution du contrat (coordination parentale).',
        retention: 'Durée de vie de la période de vacances ; purge RGPD (Lot 8).',
        recipients: 'Membres habilités de la famille (custody ≥ view), jamais le rôle enfant.',
        encrypted: true,
    )]
    #[ORM\Column(type: EncryptedStringType::NAME)]
    private string $label = '';

    #[ORM\Column(type: 'date_immutable')]
    private \DateTimeImmutable $startDate;

    #[ORM\Column(type: 'date_immutable')]
    private \DateTimeImmutable $endDate;

    /** « Je souhaite avoir les enfants à ces dates » — seule source de conflit. */
    #[ORM\Column(options: ['default' => false])]
    private bool $needsCustody = false;

    public function __construct()
    {
        $this->id = Uuid::v7();
    }

    public function getId(): Uuid
    {
        return $this->id;
    }

    public function getFamily(): Family
    {
        return $this->family;
    }

    public function setFamily(Family $family): static
    {
        $this->family = $family;

        return $this;
    }

    public function getSchoolHoliday(): SchoolHoliday
    {
        return $this->schoolHoliday;
    }

    public function setSchoolHoliday(SchoolHoliday $schoolHoliday): static
    {
        $this->schoolHoliday = $schoolHoliday;

        return $this;
    }

    public function getAuthorMembership(): ?Membership
    {
        return $this->authorMembership;
    }

    public function setAuthorMembership(?Membership $authorMembership): static
    {
        $this->authorMembership = $authorMembership;

        return $this;
    }

    public function getChild(): ?Child
    {
        return $this->child;
    }

    public function setChild(?Child $child): static
    {
        $this->child = $child;

        return $this;
    }

    public function getKind(): HolidayConstraintKind
    {
        return $this->kind;
    }

    public function setKind(HolidayConstraintKind $kind): static
    {
        $this->kind = $kind;

        return $this;
    }

    public function getLabel(): string
    {
        return $this->label;
    }

    public function setLabel(string $label): static
    {
        $this->label = $label;

        return $this;
    }

    public function getStartDate(): \DateTimeImmutable
    {
        return $this->startDate;
    }

    public function setStartDate(\DateTimeImmutable $startDate): static
    {
        $this->startDate = $startDate;

        return $this;
    }

    public function getEndDate(): \DateTimeImmutable
    {
        return $this->endDate;
    }

    public function setEndDate(\DateTimeImmutable $endDate): static
    {
        $this->endDate = $endDate;

        return $this;
    }

    public function needsCustody(): bool
    {
        return $this->needsCustody;
    }

    public function setNeedsCustody(bool $needsCustody): static
    {
        $this->needsCustody = $needsCustody;

        return $this;
    }
}
