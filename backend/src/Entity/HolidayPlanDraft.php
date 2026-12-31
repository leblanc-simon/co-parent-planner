<?php

declare(strict_types=1);

namespace App\Entity;

use App\Attribute\PersonalData;
use App\Doctrine\Type\EncryptedStringType;
use App\Enum\DataCategory;
use App\Repository\HolidayPlanDraftRepository;
use Doctrine\ORM\Mapping as ORM;
use Symfony\Bridge\Doctrine\Types\UuidType;
use Symfony\Component\Uid\Uuid;

/**
 * Brouillon de planning d'une période (spec planning-vacances V-6) : **privé à son auteur**, un
 * seul par parent et par période, jamais publié ni notifié. Il disparaît à l'envoi, à
 * l'acceptation d'une version, ou après trente jours sans modification.
 */
#[ORM\Entity(repositoryClass: HolidayPlanDraftRepository::class)]
#[ORM\Table(name: 'holiday_plan_drafts')]
#[ORM\UniqueConstraint(name: 'uniq_holiday_plan_draft_author', columns: ['school_holiday_id', 'author_membership_id'])]
class HolidayPlanDraft
{
    #[ORM\Id]
    #[ORM\Column(type: UuidType::NAME, unique: true)]
    private Uuid $id;

    #[ORM\ManyToOne(targetEntity: SchoolHoliday::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private SchoolHoliday $schoolHoliday;

    /** Un brouillon n'a de sens que pour son auteur : il part avec lui. */
    #[ORM\ManyToOne(targetEntity: Membership::class)]
    #[ORM\JoinColumn(name: 'author_membership_id', nullable: false, onDelete: 'CASCADE')]
    private Membership $authorMembership;

    /**
     * Même schéma que `HolidayRule.params` du type `planned`.
     *
     * @var array<string, mixed>
     */
    #[ORM\Column(type: 'json')]
    private array $plan = [];

    /** Mot d'accompagnement en préparation, borné à 500 caractères en PHP. */
    #[PersonalData(
        category: DataCategory::Content,
        purpose: 'Préparer le mot qui accompagnera une proposition de planning de vacances.',
        legalBasis: 'Exécution du contrat (coordination parentale).',
        retention: 'Jusqu\'à l\'envoi ou l\'abandon ; purge après 30 jours sans modification.',
        recipients: 'L\'auteur du brouillon uniquement.',
        encrypted: true,
    )]
    #[ORM\Column(type: EncryptedStringType::NAME, nullable: true)]
    private ?string $note = null;

    #[ORM\Column(type: 'datetime_immutable')]
    private \DateTimeImmutable $updatedAt;

    public function __construct()
    {
        $this->id = Uuid::v7();
    }

    public function getId(): Uuid
    {
        return $this->id;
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

    public function getAuthorMembership(): Membership
    {
        return $this->authorMembership;
    }

    public function setAuthorMembership(Membership $authorMembership): static
    {
        $this->authorMembership = $authorMembership;

        return $this;
    }

    /** @return array<string, mixed> */
    public function getPlan(): array
    {
        return $this->plan;
    }

    /** @param array<string, mixed> $plan */
    public function setPlan(array $plan): static
    {
        $this->plan = $plan;

        return $this;
    }

    public function getNote(): ?string
    {
        return $this->note;
    }

    public function setNote(?string $note): static
    {
        $this->note = $note;

        return $this;
    }

    public function getUpdatedAt(): \DateTimeImmutable
    {
        return $this->updatedAt;
    }

    public function setUpdatedAt(\DateTimeImmutable $updatedAt): static
    {
        $this->updatedAt = $updatedAt;

        return $this;
    }
}
