<?php

declare(strict_types=1);

namespace App\Service\Exchange;

use App\Dto\Exchange\CreateExchangeRequest;
use App\Dto\Exchange\PromoteRequest;
use App\Dto\Exchange\UpdateExchangeRequest;
use App\Entity\Child;
use App\Entity\Exchange;
use App\Entity\ExchangeOption;
use App\Entity\Family;
use App\Entity\Membership;
use App\Enum\ExchangeNature;
use App\Enum\ExchangeStatus;
use App\Enum\ExchangeType;
use App\Enum\MembershipRole;
use App\Exception\ExchangeConflictException;
use App\Exception\ExchangeInputException;
use App\Repository\ChildRepository;
use App\Repository\ExchangeOptionRepository;
use App\Repository\ExchangeReadRepository;
use App\Repository\MembershipRepository;
use App\Repository\MessageRepository;
use Doctrine\ORM\EntityManagerInterface;
use Psr\Clock\ClockInterface;
use Symfony\Component\Uid\Uuid;

/**
 * Valide et construit / met à jour un `Exchange` (Lot 6 §3.1, §3.3, §6 ; refonte messagerie §3).
 *
 * Deux natures (M-1) :
 *
 * - **mot** (`memo`) : un texte (1 à 2 000 caractères) et, éventuellement, un enfant. Rien d'autre —
 *   ni titre, ni type, ni date, ni option : un mot qui en a besoin **passe à suivre** (`promote`).
 *   Son auteur peut corriger le texte pendant 15 minutes, avant toute réponse ou accusé ;
 * - **sujet** (`topic`) : titre, type, dates (échéance, date concernée, rappel), responsable pour un
 *   `todo` ou un `appointment`, ≥ 2 options pour une décision.
 *
 * PATCH d'un sujet : dates, responsable, clôture d'une discussion (`decided`, forme historique),
 * forçage d'une décision (`decidedOptionId`), sujet réglé (`done`) et sa réouverture. Une décision
 * tranchée ne se rouvre jamais (§4.5, §6.2).
 */
final class ExchangeWriter
{
    /** Format des dates : date pure `Y-m-d`. */
    private const string DATE_FORMAT = 'Y-m-d';

    /* Bornes validées en PHP : `title` et `body` sont chiffrés (🔒), la longueur d'une colonne ne
     * veut plus rien dire sur un ciphertext. Sans elles, une saisie trop longue traversait toute
     * l'application (revue 2026-08 C6). */
    private const int MAX_TITLE = 200;
    private const int MAX_BODY = 5000;
    private const int MAX_MEMO = 2000;
    private const int MAX_OPTION_LABEL = 200;
    private const int MAX_OPTION_SUB = 255;

    /** Délai pendant lequel l'auteur d'un mot peut encore le corriger (§3.1). */
    private const string MEMO_EDIT_WINDOW = '+15 minutes';

    /** Types de sujet qui ont un responsable. */
    private const array ASSIGNABLE = [ExchangeType::Todo, ExchangeType::Appointment];

    public function __construct(
        private readonly EntityManagerInterface $em,
        private readonly ChildRepository $children,
        private readonly ExchangeOptionRepository $options,
        private readonly MembershipRepository $memberships,
        private readonly MessageRepository $messages,
        private readonly ExchangeReadRepository $reads,
        private readonly ClockInterface $clock,
    ) {
    }

    public function build(Family $family, Membership $author, CreateExchangeRequest $data): Exchange
    {
        $nature = null === $data->nature || '' === $data->nature ? ExchangeNature::Topic : ExchangeNature::tryFrom($data->nature);
        if (null === $nature) {
            throw new ExchangeInputException('exchange.error.nature_invalid');
        }

        $exchange = (new Exchange())
            ->setFamily($family)
            ->setNature($nature)
            ->setAuthorMembership($author)
            ->setChild($this->resolveChild($family, $data->childId))
            ->setStatus(ExchangeStatus::Open);

        if (ExchangeNature::Memo === $nature) {
            $this->assertNoTopicFields($data);
            $exchange->setType(null)->setTitle(null)->setBody($this->memoText($data->body));
            $this->em->persist($exchange);

            return $exchange;
        }

        $type = $this->topicFields($exchange, $data->type, $data->title, $data->deadline, $data->concernedStart, $data->concernedEnd, $data->assigneeMembershipId, $data->remindOn);
        $exchange->setBody($this->optionalBody($data->body));
        $this->em->persist($exchange);

        if (ExchangeType::Decision === $type) {
            $this->buildOptions($exchange, $data->options);
        }

        return $exchange;
    }

    /**
     * Un mot passe à suivre : il devient un sujet, son texte devient la description, ses réponses
     * restent dans le fil, son enfant concerné aussi.
     */
    public function promote(Exchange $exchange, PromoteRequest $data): void
    {
        if (!$exchange->isMemo()) {
            throw new ExchangeConflictException('exchange.error.not_a_memo');
        }

        $type = $this->topicFields($exchange, $data->type, $data->title, $data->deadline, $data->concernedStart, $data->concernedEnd, $data->assigneeMembershipId, $data->remindOn);
        if (ExchangeType::Decision === $type) {
            $this->buildOptions($exchange, $data->options);
        }

        $now = $this->clock->now();
        $exchange->setNature(ExchangeNature::Topic)->setPromotedAt($now)->touchActivity($now);
    }

    /**
     * Applique un PATCH. Renvoie la transition de statut opérée — `decided` (tranché ou clos),
     * `done` (réglé), `reopened` — ou `null` : le processeur en tire l'audit et le fan-out.
     */
    public function applyPatch(Exchange $exchange, UpdateExchangeRequest $data, Membership $actor): ?string
    {
        if ($exchange->isMemo()) {
            $this->patchMemo($exchange, $data, $actor);

            return null;
        }
        if (null !== $data->body) {
            throw new ExchangeInputException('exchange.error.not_a_memo');
        }

        // Dates : chaîne '' = effacer, 'Y-m-d' = fixer, null = inchangé.
        if (null !== $data->deadline) {
            $exchange->setDeadline($this->parseDate($data->deadline, 'exchange.error.deadline_invalid'));
        }
        if (null !== $data->concernedStart) {
            $exchange->setConcernedStart($this->parseDate($data->concernedStart, 'exchange.error.concerned_invalid'));
        }
        if (null !== $data->concernedEnd) {
            $exchange->setConcernedEnd($this->parseDate($data->concernedEnd, 'exchange.error.concerned_invalid'));
        }
        $this->assertConcernedRange($exchange);
        if (null !== $data->remindOn) {
            $exchange->setRemindOn($this->parseDate($data->remindOn, 'exchange.error.remind_on_invalid'));
        }
        if (null !== $data->assigneeMembershipId) {
            $exchange->setAssigneeMembership($this->resolveAssignee($exchange->getFamily(), $exchange->getType(), $data->assigneeMembershipId));
        }

        return $this->applyStatus($exchange, $data);
    }

    private function applyStatus(Exchange $exchange, UpdateExchangeRequest $data): ?string
    {
        $forceOption = null !== $data->decidedOptionId;
        $status = $data->status;

        if ('decided' === $status || $forceOption) {
            if (!$exchange->isOpen()) {
                throw new ExchangeConflictException('exchange.error.already_decided');
            }
            if ($forceOption) {
                $exchange->setDecidedOption($this->resolveOption($exchange, (string) $data->decidedOptionId));
            } elseif ($exchange->isDecision()) {
                // Clore une décision sans option gagnante n'a pas de sens : exiger decidedOptionId.
                throw new ExchangeInputException('exchange.error.decided_option_required');
            }
            $exchange->setStatus(ExchangeStatus::Decided);

            return 'decided';
        }

        if (null === $status) {
            return null;
        }

        return match ($status) {
            'done' => $this->markDone($exchange),
            'open' => $this->reopen($exchange),
            default => throw new ExchangeInputException('exchange.error.status_invalid'),
        };
    }

    private function markDone(Exchange $exchange): ?string
    {
        if ($exchange->isDecision()) {
            throw new ExchangeInputException('exchange.error.done_decision');
        }
        if (ExchangeStatus::Done === $exchange->getStatus()) {
            return null; // idempotent
        }
        if (!$exchange->isOpen()) {
            throw new ExchangeConflictException('exchange.error.already_decided');
        }
        $exchange->setStatus(ExchangeStatus::Done);

        return 'done';
    }

    private function reopen(Exchange $exchange): ?string
    {
        return match ($exchange->getStatus()) {
            ExchangeStatus::Open => null,
            ExchangeStatus::Done => (static function () use ($exchange): string {
                $exchange->setStatus(ExchangeStatus::Open);

                return 'reopened';
            })(),
            ExchangeStatus::Decided => throw new ExchangeConflictException('exchange.error.reopen_forbidden'),
        };
    }

    /** Seul le texte d'un mot s'édite, par son auteur, dans les 15 minutes, avant toute réponse ou accusé. */
    private function patchMemo(Exchange $exchange, UpdateExchangeRequest $data, Membership $actor): void
    {
        if (null !== $data->status || null !== $data->decidedOptionId || null !== $data->deadline
            || null !== $data->concernedStart || null !== $data->concernedEnd
            || null !== $data->assigneeMembershipId || null !== $data->remindOn) {
            throw new ExchangeInputException('exchange.error.memo_fields_forbidden');
        }
        if (null === $data->body) {
            return;
        }

        $isAuthor = null !== $exchange->getAuthorMembership() && $exchange->getAuthorMembership()->getId()->equals($actor->getId());
        $inWindow = $this->clock->now() <= $exchange->getCreatedAt()->modify(self::MEMO_EDIT_WINDOW);
        $untouched = null === $this->messages->lastFor($exchange) && [] === $this->reads->acknowledgementsFor([$exchange]);
        if (!$isAuthor || !$inWindow || !$untouched) {
            throw new ExchangeConflictException('exchange.error.memo_edit_forbidden');
        }

        $exchange->setBody($this->memoText($data->body));
    }

    /**
     * Valide et pose les champs propres à un sujet ; renvoie son type.
     */
    private function topicFields(
        Exchange $exchange,
        ?string $rawType,
        ?string $rawTitle,
        ?string $deadline,
        ?string $concernedStart,
        ?string $concernedEnd,
        ?string $assigneeId,
        ?string $remindOn,
    ): ExchangeType {
        $title = trim((string) $rawTitle);
        if ('' === $title) {
            throw new ExchangeInputException('exchange.error.title_required');
        }
        if (mb_strlen($title) > self::MAX_TITLE) {
            throw new ExchangeInputException('exchange.error.title_too_long');
        }

        $type = ExchangeType::tryFrom((string) $rawType);
        if (null === $type) {
            throw new ExchangeInputException('exchange.error.type_invalid');
        }

        $exchange
            ->setType($type)
            ->setTitle($title)
            ->setDeadline($this->parseDate($deadline, 'exchange.error.deadline_invalid'))
            ->setConcernedStart($this->parseDate($concernedStart, 'exchange.error.concerned_invalid'))
            ->setConcernedEnd($this->parseDate($concernedEnd, 'exchange.error.concerned_invalid'))
            ->setRemindOn($this->parseDate($remindOn, 'exchange.error.remind_on_invalid'))
            ->setAssigneeMembership($this->resolveAssignee($exchange->getFamily(), $type, $assigneeId));
        $this->assertConcernedRange($exchange);

        return $type;
    }

    private function assertNoTopicFields(CreateExchangeRequest $data): void
    {
        $filled = static fn (?string $v): bool => null !== $v && '' !== $v;
        if ($filled($data->type) || $filled($data->title) || $filled($data->deadline)
            || $filled($data->concernedStart) || $filled($data->concernedEnd)
            || $filled($data->assigneeMembershipId) || $filled($data->remindOn)
            || [] !== ($data->options ?? [])) {
            throw new ExchangeInputException('exchange.error.memo_fields_forbidden');
        }
    }

    private function memoText(?string $raw): string
    {
        $text = trim((string) $raw);
        if ('' === $text) {
            throw new ExchangeInputException('exchange.error.memo_text_required');
        }
        if (mb_strlen($text) > self::MAX_MEMO) {
            throw new ExchangeInputException('exchange.error.memo_text_too_long');
        }

        return $text;
    }

    private function optionalBody(?string $raw): ?string
    {
        $body = null !== $raw ? trim($raw) : null;
        $body = '' === $body ? null : $body;
        if (null !== $body && mb_strlen($body) > self::MAX_BODY) {
            throw new ExchangeInputException('exchange.error.body_too_long');
        }

        return $body;
    }

    private function assertConcernedRange(Exchange $exchange): void
    {
        $start = $exchange->getConcernedStart();
        $end = $exchange->getConcernedEnd();
        if (null !== $end && (null === $start || $end < $start)) {
            throw new ExchangeInputException('exchange.error.concerned_end_before_start');
        }
    }

    /**
     * Responsable d'un sujet : un parent ou beau-parent **actif** de la famille, et seulement pour
     * un `todo` ou un `appointment`. `null`/`''` = personne.
     */
    private function resolveAssignee(Family $family, ?ExchangeType $type, ?string $membershipId): ?Membership
    {
        if (null === $membershipId || '' === $membershipId) {
            return null;
        }
        if (!\in_array($type, self::ASSIGNABLE, true)) {
            throw new ExchangeInputException('exchange.error.assignee_type');
        }
        if (!Uuid::isValid($membershipId)) {
            throw new ExchangeInputException('exchange.error.assignee_invalid');
        }
        $member = $this->memberships->find(Uuid::fromString($membershipId));
        if (!$member instanceof Membership
            || !$member->getFamily()->getId()->equals($family->getId())
            || !$member->isActive()
            || MembershipRole::Child === $member->getRole()) {
            throw new ExchangeInputException('exchange.error.assignee_invalid');
        }

        return $member;
    }

    /**
     * @param array<int, array{label?: string|null, sub?: string|null, position?: int|null}>|null $rawOptions
     */
    private function buildOptions(Exchange $exchange, ?array $rawOptions): void
    {
        $rawOptions ??= [];
        if (\count($rawOptions) < 2) {
            throw new ExchangeInputException('exchange.error.options_min');
        }

        $position = 0;
        foreach ($rawOptions as $raw) {
            $label = trim((string) ($raw['label'] ?? ''));
            if ('' === $label) {
                throw new ExchangeInputException('exchange.error.option_label_required');
            }
            if (mb_strlen($label) > self::MAX_OPTION_LABEL) {
                throw new ExchangeInputException('exchange.error.option_label_too_long');
            }
            $sub = isset($raw['sub']) ? trim((string) $raw['sub']) : null;
            if (null !== $sub && mb_strlen($sub) > self::MAX_OPTION_SUB) {
                throw new ExchangeInputException('exchange.error.option_sub_too_long');
            }
            $option = (new ExchangeOption())
                ->setExchange($exchange)
                ->setLabel($label)
                ->setSub('' === $sub ? null : $sub)
                ->setPosition($position++);
            $this->em->persist($option);
        }
    }

    private function resolveChild(Family $family, ?string $childId): ?Child
    {
        if (null === $childId || '' === $childId) {
            return null; // toute la famille
        }
        if (!Uuid::isValid($childId)) {
            throw new ExchangeInputException('exchange.error.child_invalid');
        }
        $child = $this->children->find(Uuid::fromString($childId));
        if (!$child instanceof Child || !$child->getFamily()->getId()->equals($family->getId())) {
            throw new ExchangeInputException('exchange.error.child_invalid');
        }

        return $child;
    }

    private function resolveOption(Exchange $exchange, string $optionId): ExchangeOption
    {
        if (!$exchange->isDecision()) {
            throw new ExchangeInputException('exchange.error.not_a_decision');
        }
        if (!Uuid::isValid($optionId)) {
            throw new ExchangeInputException('exchange.error.option_invalid');
        }
        foreach ($this->options->findForExchange($exchange) as $option) {
            if ($option->getId()->equals(Uuid::fromString($optionId))) {
                return $option;
            }
        }

        throw new ExchangeInputException('exchange.error.option_invalid');
    }

    /** `null` ou `''` = pas de date ; sinon une date `Y-m-d` stricte. */
    private function parseDate(?string $raw, string $errorKey): ?\DateTimeImmutable
    {
        if (null === $raw || '' === $raw) {
            return null;
        }
        $date = \DateTimeImmutable::createFromFormat('!'.self::DATE_FORMAT, $raw);
        $errors = \DateTimeImmutable::getLastErrors();
        if (false === $date || (\is_array($errors) && ($errors['warning_count'] > 0 || $errors['error_count'] > 0))) {
            throw new ExchangeInputException($errorKey);
        }

        return $date;
    }
}
