<?php

declare(strict_types=1);

namespace App\Entity;

use App\Attribute\PersonalData;
use App\Doctrine\Type\EncryptedStringType;
use App\Entity\Concern\TimestampableTrait;
use App\Enum\DataCategory;
use App\Enum\ExchangeNature;
use App\Enum\ExchangeStatus;
use App\Enum\ExchangeType;
use App\Repository\ExchangeRepository;
use Doctrine\ORM\Mapping as ORM;
use Symfony\Bridge\Doctrine\Types\UuidType;
use Symfony\Component\Clock\Clock;
use Symfony\Component\Uid\Uuid;

/**
 * Échange de coordination co-parentale (cdc §2.6, Lot 6) : une **discussion** (fil ouvert) ou une
 * **décision** (≥ 2 options à trancher). Scopé famille. L'auteur est un `Membership` en
 * `ON DELETE SET NULL` (l'échange survit à l'anonymisation d'un membre, §4.8). Rattaché à un enfant
 * (`child_id`) **ou** à toute la famille (`child_id = null`). L'échéance (`deadline`) est une **date** ;
 * le marqueur « en retard » est **dérivé** (jamais matérialisé, fuseau famille §3.4).
 *
 * Refonte messagerie (`specs/refonte-messagerie-2026-12.md`) : un échange est un **mot du quotidien**
 * (`nature = memo` : ni titre ni type, un texte) ou un **sujet à suivre** (`nature = topic`). Le titre
 * et le corps sont **chiffrés au repos** 🔒 — d'où l'absence de tout tri ou filtre SQL sur eux. Les
 * tris portent sur `last_activity_at`, `concerned_start` et `deadline`, en clair.
 */
#[ORM\Entity(repositoryClass: ExchangeRepository::class)]
#[ORM\Table(name: 'exchanges')]
#[ORM\Index(name: 'idx_exchange_family_status', columns: ['family_id', 'status'])]
#[ORM\Index(name: 'idx_exchange_family_nature_activity', columns: ['family_id', 'nature', 'last_activity_at'])]
// Idempotence de création (Idempotency-Key outbox mobile §4.2) : au plus un échange par
// (famille, AUTEUR, clé) — l'auteur fait partie du périmètre (revue 2026-08 C10).
#[ORM\UniqueConstraint(name: 'uniq_exchange_idempotency', columns: ['family_id', 'author_membership_id', 'idempotency_key'], options: ['where' => '(idempotency_key IS NOT NULL)'])]
#[ORM\HasLifecycleCallbacks]
class Exchange
{
    use TimestampableTrait;

    #[ORM\Id]
    #[ORM\Column(type: UuidType::NAME, unique: true)]
    private Uuid $id;

    #[ORM\ManyToOne(targetEntity: Family::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private Family $family;

    #[ORM\Column(length: 8, enumType: ExchangeNature::class, options: ['default' => 'topic'])]
    private ExchangeNature $nature = ExchangeNature::Topic;

    /** Type d'un sujet ; **`null` pour un mot**. */
    #[ORM\Column(length: 16, nullable: true, enumType: ExchangeType::class)]
    private ?ExchangeType $type = ExchangeType::Discussion;

    /** Titre d'un sujet ; **`null` pour un mot**. Longueur bornée en PHP (`ExchangeWriter`). */
    #[PersonalData(
        category: DataCategory::Content,
        purpose: 'Coordination co-parentale : intituler un sujet à suivre (enfant/famille).',
        legalBasis: 'Exécution du contrat (coordination parentale).',
        retention: "Durée de vie de l'échange ; purge RGPD (Lot 8).",
        recipients: 'Membres habilités de la famille (exchanges ≥ view).',
        encrypted: true,
    )]
    #[ORM\Column(type: EncryptedStringType::NAME, nullable: true)]
    private ?string $title = null;

    /** Texte d'un mot (obligatoire) ou description d'un sujet (facultative). */
    #[PersonalData(
        category: DataCategory::Content,
        purpose: "Coordination co-parentale : texte d'un mot du quotidien ou description d'un sujet.",
        legalBasis: 'Exécution du contrat (coordination parentale).',
        retention: "Durée de vie de l'échange ; purge RGPD (Lot 8).",
        recipients: 'Membres habilités de la famille (exchanges ≥ view) ; mots : jamais le rôle enfant.',
        encrypted: true,
    )]
    #[ORM\Column(type: EncryptedStringType::NAME, nullable: true)]
    private ?string $body = null;

    /** Auteur ; **nullable + SET NULL** pour survivre à l'anonymisation d'un membre (§4.8). */
    #[ORM\ManyToOne(targetEntity: Membership::class)]
    #[ORM\JoinColumn(name: 'author_membership_id', nullable: true, onDelete: 'SET NULL')]
    private ?Membership $authorMembership = null;

    /** Rattachement à un enfant **ou** « toute la famille » si `null` (§5.1). */
    #[ORM\ManyToOne(targetEntity: Child::class)]
    #[ORM\JoinColumn(name: 'child_id', nullable: true, onDelete: 'SET NULL')]
    private ?Child $child = null;

    /** Échéance : **répondre ou agir avant le** (distincte de la date concernée). */
    #[ORM\Column(type: 'date_immutable', nullable: true)]
    private ?\DateTimeImmutable $deadline = null;

    /** Date concernée : celle de l'événement (le 10 avril des vacances de printemps). */
    #[ORM\Column(type: 'date_immutable', nullable: true)]
    private ?\DateTimeImmutable $concernedStart = null;

    /** Fin d'une plage concernée (10 → 25 avril) ; ≥ `concernedStart`. */
    #[ORM\Column(type: 'date_immutable', nullable: true)]
    private ?\DateTimeImmutable $concernedEnd = null;

    /** Responsable d'un sujet (`todo`, `appointment`) : un parent ou beau-parent de la famille. */
    #[ORM\ManyToOne(targetEntity: Membership::class)]
    #[ORM\JoinColumn(name: 'assignee_membership_id', nullable: true, onDelete: 'SET NULL')]
    private ?Membership $assigneeMembership = null;

    /** Rappel choisi (envoyé à 08:00, fuseau famille — Lot 7, étape 4 de la refonte). */
    #[ORM\Column(type: 'date_immutable', nullable: true)]
    private ?\DateTimeImmutable $remindOn = null;

    /** Moment où un mot est passé à suivre (badge « Passé à suivre »). */
    #[ORM\Column(type: 'datetime_immutable', nullable: true)]
    private ?\DateTimeImmutable $promotedAt = null;

    /**
     * Dernière activité (création, message, vote, promotion). Trie le flux des mots et pilote leur
     * archivage à 30 jours (M-5), sans sous-requête sur `messages`.
     */
    #[ORM\Column(type: 'datetime_immutable')]
    private \DateTimeImmutable $lastActivityAt;

    #[ORM\Column(length: 16, enumType: ExchangeStatus::class, options: ['default' => 'open'])]
    private ExchangeStatus $status = ExchangeStatus::Open;

    /** Option retenue — renseignée uniquement pour une **décision tranchée** ; sinon `null` (§5.2). */
    #[ORM\ManyToOne(targetEntity: ExchangeOption::class)]
    #[ORM\JoinColumn(name: 'decided_option_id', nullable: true, onDelete: 'SET NULL')]
    private ?ExchangeOption $decidedOption = null;

    /** Clé d'idempotence de création (Idempotency-Key), scoped famille (§4.2). */
    #[ORM\Column(length: 128, nullable: true)]
    private ?string $idempotencyKey = null;

    /** Verrou optimiste : protège la clôture/forçage concurrent (§4.2). */
    #[ORM\Version]
    #[ORM\Column(type: 'integer')]
    private int $version = 1;

    public function __construct()
    {
        $this->id = Uuid::v7();
        $this->lastActivityAt = Clock::get()->now();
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

    public function getNature(): ExchangeNature
    {
        return $this->nature;
    }

    public function setNature(ExchangeNature $nature): static
    {
        $this->nature = $nature;

        return $this;
    }

    public function isMemo(): bool
    {
        return ExchangeNature::Memo === $this->nature;
    }

    public function getType(): ?ExchangeType
    {
        return $this->type;
    }

    public function setType(?ExchangeType $type): static
    {
        $this->type = $type;

        return $this;
    }

    public function getTitle(): ?string
    {
        return $this->title;
    }

    public function setTitle(?string $title): static
    {
        $this->title = $title;

        return $this;
    }

    /**
     * Titre d'un **sujet**, là où le code ne traite que des sujets (décisions, rappels d'échéance,
     * notifications). Un mot n'a pas de titre : l'appeler sur un mot est une erreur de programmation.
     */
    public function requireTitle(): string
    {
        if (null === $this->title) {
            throw new \LogicException(\sprintf('L\'échange %s est un mot : il n\'a pas de titre.', $this->id));
        }

        return $this->title;
    }

    public function getBody(): ?string
    {
        return $this->body;
    }

    public function setBody(?string $body): static
    {
        $this->body = $body;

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

    public function getDeadline(): ?\DateTimeImmutable
    {
        return $this->deadline;
    }

    public function setDeadline(?\DateTimeImmutable $deadline): static
    {
        $this->deadline = $deadline;

        return $this;
    }

    public function getConcernedStart(): ?\DateTimeImmutable
    {
        return $this->concernedStart;
    }

    public function setConcernedStart(?\DateTimeImmutable $concernedStart): static
    {
        $this->concernedStart = $concernedStart;

        return $this;
    }

    public function getConcernedEnd(): ?\DateTimeImmutable
    {
        return $this->concernedEnd;
    }

    public function setConcernedEnd(?\DateTimeImmutable $concernedEnd): static
    {
        $this->concernedEnd = $concernedEnd;

        return $this;
    }

    public function getAssigneeMembership(): ?Membership
    {
        return $this->assigneeMembership;
    }

    public function setAssigneeMembership(?Membership $assigneeMembership): static
    {
        $this->assigneeMembership = $assigneeMembership;

        return $this;
    }

    public function getRemindOn(): ?\DateTimeImmutable
    {
        return $this->remindOn;
    }

    public function setRemindOn(?\DateTimeImmutable $remindOn): static
    {
        $this->remindOn = $remindOn;

        return $this;
    }

    public function getPromotedAt(): ?\DateTimeImmutable
    {
        return $this->promotedAt;
    }

    public function setPromotedAt(?\DateTimeImmutable $promotedAt): static
    {
        $this->promotedAt = $promotedAt;

        return $this;
    }

    public function getLastActivityAt(): \DateTimeImmutable
    {
        return $this->lastActivityAt;
    }

    /** L'activité n'avance jamais en arrière (un rejeu tardif ne fait pas reculer le tri). */
    public function touchActivity(\DateTimeImmutable $at): static
    {
        if ($at > $this->lastActivityAt) {
            $this->lastActivityAt = $at;
        }

        return $this;
    }

    /** Date de référence d'un sujet : la date concernée, à défaut l'échéance. */
    public function referenceDate(): ?\DateTimeImmutable
    {
        return $this->concernedStart ?? $this->deadline;
    }

    public function getStatus(): ExchangeStatus
    {
        return $this->status;
    }

    public function setStatus(ExchangeStatus $status): static
    {
        $this->status = $status;

        return $this;
    }

    public function getDecidedOption(): ?ExchangeOption
    {
        return $this->decidedOption;
    }

    public function setDecidedOption(?ExchangeOption $decidedOption): static
    {
        $this->decidedOption = $decidedOption;

        return $this;
    }

    public function getIdempotencyKey(): ?string
    {
        return $this->idempotencyKey;
    }

    public function setIdempotencyKey(?string $idempotencyKey): static
    {
        $this->idempotencyKey = $idempotencyKey;

        return $this;
    }

    public function getVersion(): int
    {
        return $this->version;
    }

    public function isDecision(): bool
    {
        return ExchangeType::Decision === $this->type;
    }

    public function isOpen(): bool
    {
        return ExchangeStatus::Open === $this->status;
    }
}
