<?php

declare(strict_types=1);

namespace App\Entity;

use App\Entity\Concern\TimestampableTrait;
use App\Enum\HolidayProposalStatus;
use App\Repository\HolidayProposalRepository;
use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\ORM\Mapping as ORM;
use Symfony\Bridge\Doctrine\Types\UuidType;
use Symfony\Component\Uid\Uuid;

/**
 * Discussion entre les deux parents du rythme sur le planning d'une période de vacances (spec
 * planning-vacances §2.3) : une suite de versions (allers et retours) jusqu'à l'accord ou la
 * clôture. **Une seule discussion ouverte par période** (index unique partiel) ; les discussions
 * terminées restent comme historique.
 *
 * « À qui le tour » n'est pas stocké : c'est le parent qui n'a pas écrit la dernière version.
 */
#[ORM\Entity(repositoryClass: HolidayProposalRepository::class)]
#[ORM\Table(name: 'holiday_proposals')]
#[ORM\UniqueConstraint(name: 'uniq_holiday_proposal_open', columns: ['school_holiday_id'], options: ['where' => "((status)::text = 'open'::text)"])]
#[ORM\HasLifecycleCallbacks]
class HolidayProposal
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

    #[ORM\Column(length: 8, enumType: HolidayProposalStatus::class)]
    private HolidayProposalStatus $status = HolidayProposalStatus::Open;

    #[ORM\ManyToOne(targetEntity: Membership::class)]
    #[ORM\JoinColumn(name: 'opened_by_id', nullable: true, onDelete: 'SET NULL')]
    private ?Membership $openedBy = null;

    #[ORM\ManyToOne(targetEntity: Membership::class)]
    #[ORM\JoinColumn(name: 'closed_by_id', nullable: true, onDelete: 'SET NULL')]
    private ?Membership $closedBy = null;

    #[ORM\ManyToOne(targetEntity: HolidayProposalVersion::class)]
    #[ORM\JoinColumn(name: 'accepted_version_id', nullable: true, onDelete: 'SET NULL')]
    private ?HolidayProposalVersion $acceptedVersion = null;

    /** @var Collection<int, HolidayProposalVersion> */
    #[ORM\OneToMany(targetEntity: HolidayProposalVersion::class, mappedBy: 'proposal', cascade: ['persist'])]
    #[ORM\OrderBy(['number' => 'ASC'])]
    private Collection $versions;

    /** Verrou optimiste : une acceptation et un envoi concurrents ne passent pas tous les deux. */
    #[ORM\Version]
    #[ORM\Column(type: 'integer')]
    private int $version = 1;

    public function __construct()
    {
        $this->id = Uuid::v7();
        $this->versions = new ArrayCollection();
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

    public function getStatus(): HolidayProposalStatus
    {
        return $this->status;
    }

    public function isOpen(): bool
    {
        return HolidayProposalStatus::Open === $this->status;
    }

    public function getOpenedBy(): ?Membership
    {
        return $this->openedBy;
    }

    public function setOpenedBy(?Membership $openedBy): static
    {
        $this->openedBy = $openedBy;

        return $this;
    }

    public function getClosedBy(): ?Membership
    {
        return $this->closedBy;
    }

    public function getAcceptedVersion(): ?HolidayProposalVersion
    {
        return $this->acceptedVersion;
    }

    /** @return list<HolidayProposalVersion> dans l'ordre d'envoi */
    public function getVersions(): array
    {
        return array_values($this->versions->toArray());
    }

    public function lastVersion(): ?HolidayProposalVersion
    {
        $last = $this->versions->last();

        return $last instanceof HolidayProposalVersion ? $last : null;
    }

    /** Ajoute une version en lui attribuant le numéro suivant. Touche le verrou optimiste. */
    public function addVersion(HolidayProposalVersion $version): static
    {
        $version->setProposal($this)->setNumber((int) $this->lastVersion()?->getNumber() + 1);
        $this->versions->add($version);
        $this->touchTimestamp();

        return $this;
    }

    public function accept(HolidayProposalVersion $version): static
    {
        $this->status = HolidayProposalStatus::Accepted;
        $this->acceptedVersion = $version;

        return $this;
    }

    public function close(?Membership $by): static
    {
        $this->status = HolidayProposalStatus::Closed;
        $this->closedBy = $by;

        return $this;
    }
}
