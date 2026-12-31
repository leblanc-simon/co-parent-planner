<?php

declare(strict_types=1);

namespace App\Service\Custody;

use App\Entity\CustodyPattern;
use App\Entity\HolidayPlanDraft;
use App\Entity\HolidayProposal;
use App\Entity\HolidayProposalVersion;
use App\Entity\HolidayRule;
use App\Entity\Membership;
use App\Entity\SchoolHoliday;
use App\Enum\AuditAction;
use App\Enum\HolidayRuleKind;
use App\Enum\MembershipStatus;
use App\Enum\NotificationType;
use App\Exception\CustodyConflictException;
use App\Exception\CustodyForbiddenException;
use App\Exception\CustodyInputException;
use App\Message\RegenerateCustody;
use App\Repository\CustodyPatternRepository;
use App\Repository\HolidayPlanDraftRepository;
use App\Repository\HolidayProposalRepository;
use App\Security\Auth\AuditLogger;
use App\Service\Notification\NotificationEmitter;
use Doctrine\DBAL\Exception\UniqueConstraintViolationException;
use Doctrine\ORM\EntityManagerInterface;
use Doctrine\ORM\OptimisticLockException;
use Symfony\Component\Clock\ClockInterface;
use Symfony\Component\HttpFoundation\RequestStack;
use Symfony\Component\Messenger\MessageBusInterface;

/**
 * Cycle d'une proposition de planning de vacances (spec planning-vacances §3.2) : envoi d'une
 * version, acceptation, clôture sans accord. Les appelants ont déjà établi que le membre est l'un
 * des deux parents du rythme (`CustodyAccess::negotiate`).
 *
 * Seule l'**acceptation** touche à la garde : elle remplace la règle de la période et relance la
 * génération, comme une modification de règle. Un envoi ou une clôture ne changent rien au
 * planning en vigueur.
 */
final class HolidayPlanNegotiation
{
    public const int MAX_NOTE = 500;

    public function __construct(
        private readonly EntityManagerInterface $em,
        private readonly HolidayProposalRepository $proposals,
        private readonly HolidayPlanDraftRepository $drafts,
        private readonly CustodyPatternRepository $patterns,
        private readonly RuleValidator $validator,
        private readonly MessageBusInterface $bus,
        private readonly AuditLogger $audit,
        private readonly NotificationEmitter $notifier,
        private readonly CustodyPublisher $publisher,
        private readonly ClockInterface $clock,
        private readonly RequestStack $requestStack,
    ) {
    }

    /**
     * L'autre parent du rythme, s'il peut répondre (membre actif). `null` sinon : on ne propose pas
     * un planning à quelqu'un qui ne le verra jamais — reste l'application directe.
     */
    public static function counterpart(?CustodyPattern $pattern, Membership $me): ?Membership
    {
        $a = $pattern?->getParentA();
        $b = $pattern?->getParentB();
        $other = match (true) {
            true === $a?->getId()->equals($me->getId()) => $b,
            true === $b?->getId()->equals($me->getId()) => $a,
            default => null,
        };

        return null !== $other && MembershipStatus::Active === $other->getStatus() ? $other : null;
    }

    /**
     * Envoie une version : première proposition, réponse, ou correction de sa propre version.
     *
     * @param array<string, mixed> $plan
     */
    public function send(Membership $me, SchoolHoliday $holiday, array $plan, ?string $note): HolidayProposal
    {
        $other = self::counterpart($this->patterns->findOneByFamily($holiday->getFamily()), $me)
            ?? throw new CustodyConflictException('custody.error.plan_other_parent_missing');
        $note = $this->checked($holiday, $plan, $note);

        $proposal = $this->proposals->findOpen($holiday);
        if (null === $proposal) {
            $proposal = (new HolidayProposal())->setFamily($holiday->getFamily())->setSchoolHoliday($holiday)->setOpenedBy($me);
            $this->em->persist($proposal);
        }
        $version = (new HolidayProposalVersion())
            ->setAuthorMembership($me)
            ->setPlan(HolidayPlanPreviewer::normalize($plan))
            ->setNote($note)
            ->setSentAt($this->clock->now());
        $proposal->addVersion($version);
        // Le brouillon a servi : il ne doit pas réapparaître après l'envoi.
        $own = $this->drafts->findOwn($holiday, $me);
        if (null !== $own) {
            $this->em->remove($own);
        }

        $this->commit(AuditAction::CustodyPlanProposed, $me, $proposal, ['number' => $version->getNumber()]);
        $this->notify(NotificationType::HolidayPlanProposed, $me, $other, $holiday, (string) $version->getId());

        return $proposal;
    }

    /** Accepte la version `$number` — celle que l'appelant a sous les yeux — et l'applique. */
    public function accept(Membership $me, SchoolHoliday $holiday, int $number): HolidayProposal
    {
        $proposal = $this->proposals->findOpen($holiday) ?? throw new CustodyConflictException('custody.error.plan_no_discussion');
        $last = $proposal->lastVersion();
        if (null === $last || $last->getNumber() !== $number) {
            throw new CustodyConflictException('custody.error.plan_version_outdated');
        }
        // On n'accepte pas sa propre proposition : l'accord est celui de l'autre parent.
        if (true === $last->getAuthorMembership()?->getId()->equals($me->getId())) {
            throw new CustodyForbiddenException('custody.error.plan_own_version');
        }
        $this->assertUpcoming($holiday);
        // Les dates de la période ont pu changer depuis l'envoi (réimport) : on revalide.
        $this->validator->validate(HolidayRuleKind::Planned, $last->getPlan(), $holiday->getStartDate(), $holiday->getEndDate());

        $rule = $holiday->getRule() ?? new HolidayRule();
        $rule->setKind(HolidayRuleKind::Planned)->setParams($last->getPlan());
        $holiday->setRule($rule);
        $this->em->persist($rule);
        $proposal->accept($last);

        $this->commit(AuditAction::CustodyPlanAccepted, $me, $proposal, ['number' => $number]);
        // Le planning est arrêté : les brouillons des deux parents portaient sur l'ancien état.
        $this->drafts->deleteForHoliday($holiday);
        $this->bus->dispatch(new RegenerateCustody((string) $holiday->getFamily()->getId()));
        if (null !== $last->getAuthorMembership()) {
            $this->notify(NotificationType::HolidayPlanAccepted, $me, $last->getAuthorMembership(), $holiday, (string) $proposal->getId());
        }

        return $proposal;
    }

    /** Clôt la discussion sans accord : le planning en vigueur ne change pas. */
    public function close(Membership $me, SchoolHoliday $holiday): HolidayProposal
    {
        $proposal = $this->proposals->findOpen($holiday) ?? throw new CustodyConflictException('custody.error.plan_no_discussion');
        $proposal->close($me);

        $this->commit(AuditAction::CustodyPlanClosed, $me, $proposal);
        $other = self::counterpart($this->patterns->findOneByFamily($holiday->getFamily()), $me);
        if (null !== $other) {
            $this->notify(NotificationType::HolidayPlanClosed, $me, $other, $holiday, (string) $proposal->getId());
        }

        return $proposal;
    }

    /**
     * Enregistre le brouillon **privé** du membre (un seul par période) : ni audit de contenu, ni
     * notification, ni signal temps réel — personne d'autre ne doit savoir qu'il existe.
     *
     * @param array<string, mixed> $plan
     */
    public function saveDraft(Membership $me, SchoolHoliday $holiday, array $plan, ?string $note): HolidayPlanDraft
    {
        $note = $this->checked($holiday, $plan, $note);
        $draft = $this->drafts->findOwn($holiday, $me)
            ?? (new HolidayPlanDraft())->setSchoolHoliday($holiday)->setAuthorMembership($me);
        $draft->setPlan(HolidayPlanPreviewer::normalize($plan))->setNote($note)->setUpdatedAt($this->clock->now());
        $this->em->persist($draft);
        try {
            $this->em->flush();
        } catch (UniqueConstraintViolationException) {
            throw new CustodyConflictException('custody.error.plan_version_outdated');
        }

        return $draft;
    }

    /** Abandonne le brouillon du membre ; sans effet s'il n'en a pas. */
    public function discardDraft(Membership $me, SchoolHoliday $holiday): void
    {
        $draft = $this->drafts->findOwn($holiday, $me);
        if (null !== $draft) {
            $this->em->remove($draft);
            $this->em->flush();
        }
    }

    /**
     * Valide un planning et son mot ; renvoie le mot nettoyé (`null` s'il est vide).
     *
     * @param array<string, mixed> $plan
     */
    private function checked(SchoolHoliday $holiday, array $plan, ?string $note): ?string
    {
        $this->assertUpcoming($holiday);
        $this->validator->validate(HolidayRuleKind::Planned, $plan, $holiday->getStartDate(), $holiday->getEndDate());
        $note = null === $note ? '' : trim($note);
        if (mb_strlen($note) > self::MAX_NOTE) {
            throw new CustodyInputException('custody.error.plan_note_too_long');
        }

        return '' === $note ? null : $note;
    }

    private function assertUpcoming(SchoolHoliday $holiday): void
    {
        $today = $this->clock->now()->setTimezone(new \DateTimeZone($holiday->getFamily()->getTimezone()))->format('Y-m-d');
        if ($holiday->getEndDate()->format('Y-m-d') < $today) {
            throw new CustodyInputException('custody.error.plan_period_past');
        }
    }

    /**
     * Écrit, journalise (identifiants seulement, jamais le mot 🔒) et prévient l'écran de l'autre.
     * Deux gestes concurrents sur la même discussion : le second échoue en `409`.
     *
     * @param array<string, int> $metadata
     */
    private function commit(AuditAction $action, Membership $me, HolidayProposal $proposal, array $metadata = []): void
    {
        try {
            $this->audit->log(
                $action,
                $me->getUser(),
                $proposal->getFamily(),
                ip: $this->requestStack->getCurrentRequest()?->getClientIp(),
                metadata: $metadata + ['holiday' => (string) $proposal->getSchoolHoliday()->getId()],
                entityType: 'HolidayProposal',
                entityId: (string) $proposal->getId(),
            ); // flush
        } catch (OptimisticLockException|UniqueConstraintViolationException) {
            throw new CustodyConflictException('custody.error.plan_version_outdated');
        }
        // Simple signal de rafraîchissement, sans contenu : la page relit ce que le membre a le droit de voir.
        $this->publisher->publish($proposal->getFamily());
    }

    private function notify(NotificationType $type, Membership $author, Membership $recipient, SchoolHoliday $holiday, string $factId): void
    {
        // Seuls des identifiants et le nom de la période (non chiffré) voyagent dans la file ; le nom
        // de l'auteur est relu au rendu, le mot d'accompagnement n'y figure jamais.
        $this->notifier->emitTo($type, $holiday->getFamily(), $recipient, $factId, [
            'authorId' => (string) $author->getId(),
            'title' => $holiday->getLabel(),
            'holidayId' => (string) $holiday->getId(),
        ]);
    }
}
