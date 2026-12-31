<?php

declare(strict_types=1);

namespace App\Entity;

use App\Attribute\PersonalData;
use App\Doctrine\Type\EncryptedStringType;
use App\Enum\DataCategory;
use App\Repository\HolidayProposalVersionRepository;
use Doctrine\ORM\Mapping as ORM;
use Symfony\Bridge\Doctrine\Types\UuidType;
use Symfony\Component\Uid\Uuid;

/**
 * Un aller ou un retour dans une discussion de planning (spec planning-vacances §2.3) : le
 * planning proposé, et un mot d'accompagnement **chiffré au repos** 🔒. Immuable une fois envoyée.
 */
#[ORM\Entity(repositoryClass: HolidayProposalVersionRepository::class)]
#[ORM\Table(name: 'holiday_proposal_versions')]
#[ORM\UniqueConstraint(name: 'uniq_holiday_proposal_version_number', columns: ['proposal_id', 'number'])]
class HolidayProposalVersion
{
    #[ORM\Id]
    #[ORM\Column(type: UuidType::NAME, unique: true)]
    private Uuid $id;

    #[ORM\ManyToOne(targetEntity: HolidayProposal::class, inversedBy: 'versions')]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private HolidayProposal $proposal;

    /** Rang dans la discussion (1, 2, 3…). */
    #[ORM\Column(type: 'integer')]
    private int $number = 0;

    /** Auteur ; **nullable + SET NULL** pour survivre à l'anonymisation d'un membre. */
    #[ORM\ManyToOne(targetEntity: Membership::class)]
    #[ORM\JoinColumn(name: 'author_membership_id', nullable: true, onDelete: 'SET NULL')]
    private ?Membership $authorMembership = null;

    /**
     * Même schéma que `HolidayRule.params` du type `planned`.
     *
     * @var array<string, mixed>
     */
    #[ORM\Column(type: 'json')]
    private array $plan = [];

    /** Mot d'accompagnement libre, borné à 500 caractères en PHP (`HolidayPlanNegotiation`). */
    #[PersonalData(
        category: DataCategory::Content,
        purpose: 'Accompagner une proposition de planning de vacances.',
        legalBasis: 'Exécution du contrat (coordination parentale).',
        retention: 'Durée de vie de la période de vacances ; purge RGPD (Lot 8).',
        recipients: 'Les deux parents du rythme de garde.',
        encrypted: true,
    )]
    #[ORM\Column(type: EncryptedStringType::NAME, nullable: true)]
    private ?string $note = null;

    #[ORM\Column(type: 'datetime_immutable')]
    private \DateTimeImmutable $sentAt;

    public function __construct()
    {
        $this->id = Uuid::v7();
    }

    public function getId(): Uuid
    {
        return $this->id;
    }

    public function getProposal(): HolidayProposal
    {
        return $this->proposal;
    }

    public function setProposal(HolidayProposal $proposal): static
    {
        $this->proposal = $proposal;

        return $this;
    }

    public function getNumber(): int
    {
        return $this->number;
    }

    public function setNumber(int $number): static
    {
        $this->number = $number;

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

    public function getSentAt(): \DateTimeImmutable
    {
        return $this->sentAt;
    }

    public function setSentAt(\DateTimeImmutable $sentAt): static
    {
        $this->sentAt = $sentAt;

        return $this;
    }
}
