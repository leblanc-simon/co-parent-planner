<?php

declare(strict_types=1);

namespace App\Rgpd\Export;

use App\Entity\User;
use App\Repository\DeviceTokenRepository;
use App\Repository\ExchangeRepository;
use App\Repository\ExpenseRepository;
use App\Repository\HolidayConstraintRepository;
use App\Repository\HolidayPlanDraftRepository;
use App\Repository\HolidayProposalVersionRepository;
use App\Repository\MembershipRepository;
use App\Repository\MessageRepository;
use App\Repository\NoteRepository;
use App\Repository\NotificationPrefRepository;
use Psr\Clock\ClockInterface;

/**
 * Assemble les données personnelles d'un sujet pour l'export RGPD (droit d'accès / portabilité, §3.5).
 *
 * Minimisation : champs 🔒 **déchiffrés pour le sujet uniquement** (l'ORM déchiffre en mémoire) ;
 * on n'expose jamais les données personnelles d'autrui (on liste les familles/rôles du sujet, ses
 * propres notes/messages, ses préférences — pas les identités des autres membres). Aucune date codée
 * en dur : `generatedAt` vient de l'horloge.
 */
final class UserDataExporter
{
    public function __construct(
        private readonly MembershipRepository $memberships,
        private readonly ExpenseRepository $expenses,
        private readonly NoteRepository $notes,
        private readonly MessageRepository $messages,
        private readonly ExchangeRepository $exchanges,
        private readonly HolidayConstraintRepository $holidayConstraints,
        private readonly HolidayProposalVersionRepository $holidayPlanVersions,
        private readonly HolidayPlanDraftRepository $holidayPlanDrafts,
        private readonly NotificationPrefRepository $notificationPrefs,
        private readonly DeviceTokenRepository $deviceTokens,
        private readonly ClockInterface $clock,
    ) {
    }

    /**
     * @return array<string, mixed> structure sérialisable JSON
     */
    public function build(User $user): array
    {
        return [
            'generatedAt' => $this->clock->now()->format(\DateTimeInterface::ATOM),
            'format' => 'coparentplanner-rgpd-export/v1',
            'subject' => [
                'id' => (string) $user->getId(),
                'email' => $user->getEmail(),
                'fullName' => $user->getFullName(),
                'phone' => $user->getPhone(),
                'locale' => $user->getLocale(),
                'status' => $user->getStatus()->value,
                'createdAt' => $user->getCreatedAt()->format(\DateTimeInterface::ATOM),
            ],
            'memberships' => $this->memberships($user),
            'notes' => $this->notesOf($user),
            'exchanges' => $this->exchangesOf($user),
            'messages' => $this->messagesOf($user),
            'holidayConstraints' => $this->holidayConstraintsOf($user),
            'holidayPlanVersions' => $this->holidayPlanVersionsOf($user),
            'holidayPlanDrafts' => $this->holidayPlanDraftsOf($user),
            'expenses' => $this->expensesOf($user),
            'notificationPreferences' => $this->preferences($user),
            'devices' => $this->devicesOf($user),
        ];
    }

    /**
     * Brouillons de planning du sujet, mot 🔒 déchiffré pour lui seul.
     *
     * @return list<array<string, mixed>>
     */
    private function holidayPlanDraftsOf(User $user): array
    {
        $out = [];
        foreach ($this->holidayPlanDrafts->findByAuthorUser($user) as $draft) {
            $out[] = [
                'id' => (string) $draft->getId(),
                'familyId' => (string) $draft->getSchoolHoliday()->getFamily()->getId(),
                'holidayId' => (string) $draft->getSchoolHoliday()->getId(),
                'plan' => $draft->getPlan(),
                'note' => $draft->getNote(),
                'updatedAt' => $draft->getUpdatedAt()->format(\DateTimeInterface::ATOM),
            ];
        }

        return $out;
    }

    /** @return list<array<string, mixed>> */
    private function memberships(User $user): array
    {
        $out = [];
        foreach ($this->memberships->findActiveForUser($user) as $membership) {
            $family = $membership->getFamily();
            $out[] = [
                'familyId' => (string) $family->getId(),
                'familyName' => $family->getName(),
                'role' => $membership->getRole()->value,
                'isAdmin' => $membership->isAdmin(),
                'displayColor' => $membership->getDisplayColor(),
                'rights' => $membership->effectiveRights(),
            ];
        }

        return $out;
    }

    /** @return list<array<string, mixed>> */
    private function notesOf(User $user): array
    {
        $out = [];
        foreach ($this->notes->findByAuthorUser($user) as $note) {
            $out[] = [
                'id' => (string) $note->getId(),
                'childId' => (string) $note->getChild()->getId(),
                'noteDate' => $note->getNoteDate()->format('Y-m-d'),
                'text' => $note->getText(),
                'createdAt' => $note->getCreatedAt()->format(\DateTimeInterface::ATOM),
            ];
        }

        return $out;
    }

    /**
     * Mots et sujets écrits par le sujet (refonte messagerie §5) : titre et texte 🔒 déchiffrés pour
     * lui seul ; les réponses des autres membres n'y figurent pas.
     *
     * @return list<array<string, mixed>>
     */
    private function exchangesOf(User $user): array
    {
        $out = [];
        foreach ($this->exchanges->findByAuthorUser($user) as $exchange) {
            $out[] = [
                'id' => (string) $exchange->getId(),
                'familyId' => (string) $exchange->getFamily()->getId(),
                'nature' => $exchange->getNature()->value,
                'type' => $exchange->getType()?->value,
                'title' => $exchange->getTitle(),
                'body' => $exchange->getBody(),
                'status' => $exchange->getStatus()->value,
                'createdAt' => $exchange->getCreatedAt()->format(\DateTimeInterface::ATOM),
            ];
        }

        return $out;
    }

    /**
     * Contraintes de vacances notées par le sujet (spec planning-vacances §5) : libellé 🔒 déchiffré
     * pour lui seul ; l'enfant concerné n'y figure que par son identifiant.
     *
     * @return list<array<string, mixed>>
     */
    private function holidayConstraintsOf(User $user): array
    {
        $out = [];
        foreach ($this->holidayConstraints->findByAuthorUser($user) as $constraint) {
            $out[] = [
                'id' => (string) $constraint->getId(),
                'familyId' => (string) $constraint->getFamily()->getId(),
                'holidayId' => (string) $constraint->getSchoolHoliday()->getId(),
                'childId' => $constraint->getChild() ? (string) $constraint->getChild()->getId() : null,
                'kind' => $constraint->getKind()->value,
                'label' => $constraint->getLabel(),
                'startDate' => $constraint->getStartDate()->format('Y-m-d'),
                'endDate' => $constraint->getEndDate()->format('Y-m-d'),
                'needsCustody' => $constraint->needsCustody(),
                'createdAt' => $constraint->getCreatedAt()->format(\DateTimeInterface::ATOM),
            ];
        }

        return $out;
    }

    /**
     * Versions de planning de vacances envoyées par le sujet : le planning proposé et son mot
     * d'accompagnement 🔒, déchiffré pour lui seul. Les réponses de l'autre parent n'y figurent pas.
     *
     * @return list<array<string, mixed>>
     */
    private function holidayPlanVersionsOf(User $user): array
    {
        $out = [];
        foreach ($this->holidayPlanVersions->findByAuthorUser($user) as $version) {
            $proposal = $version->getProposal();
            $out[] = [
                'id' => (string) $version->getId(),
                'familyId' => (string) $proposal->getFamily()->getId(),
                'holidayId' => (string) $proposal->getSchoolHoliday()->getId(),
                'number' => $version->getNumber(),
                'plan' => $version->getPlan(),
                'note' => $version->getNote(),
                'sentAt' => $version->getSentAt()->format(\DateTimeInterface::ATOM),
            ];
        }

        return $out;
    }

    /** @return list<array<string, mixed>> */
    private function messagesOf(User $user): array
    {
        $out = [];
        foreach ($this->messages->findByAuthorUser($user) as $message) {
            $out[] = [
                'id' => (string) $message->getId(),
                'exchangeId' => (string) $message->getExchange()->getId(),
                'text' => $message->getText(),
                'sentAt' => $message->getSentAt()->format(\DateTimeInterface::ATOM),
            ];
        }

        return $out;
    }

    /**
     * Dépenses où le sujet est partie prenante (Lot 10 §4.9). On expose sa **propre** part et le
     * montant total, jamais l'identité des autres parents : le droit d'accès porte sur ses données,
     * pas sur celles du co-parent.
     *
     * @return list<array<string, mixed>>
     */
    private function expensesOf(User $user): array
    {
        $out = [];
        foreach ($this->expenses->findInvolvingUser($user) as $expense) {
            $own = null;
            foreach ($expense->getShares() as $share) {
                if ($share->getMembership()?->getUser()->getId()->equals($user->getId()) ?? false) {
                    $own = $share;
                }
            }

            $out[] = [
                'id' => (string) $expense->getId(),
                'familyId' => (string) $expense->getFamily()->getId(),
                'title' => $expense->getTitle(),
                'category' => $expense->getCategory()->value,
                'amountCents' => $expense->getAmountCents(),
                'currency' => $expense->getCurrency(),
                'expenseDate' => $expense->getExpenseDate()->format('Y-m-d'),
                'settled' => $expense->isSettled(),
                'paidBySubject' => $expense->getPayerMembership()?->getUser()->getId()->equals($user->getId()) ?? false,
                'ownShareType' => $own?->getShareType()->value,
                'ownShareValue' => $own?->getValue(),
            ];
        }

        return $out;
    }

    /**
     * Appareils enregistrés pour le push (Lot 11). Le FID n'est pas exporté : c'est un secret
     * d'acheminement, pas une information sur la personne, et un export circule hors de l'app.
     *
     * @return list<array<string, mixed>>
     */
    private function devicesOf(User $user): array
    {
        $out = [];
        foreach ($this->deviceTokens->findForUser($user) as $device) {
            $out[] = [
                'id' => (string) $device->getId(),
                'platform' => $device->getPlatform()->value,
                'status' => $device->getStatus()->value,
                'deviceModel' => $device->getDeviceModel(),
                'appVersion' => $device->getAppVersion(),
                'locale' => $device->getLocale(),
                'createdAt' => $device->getCreatedAt()->format(\DateTimeInterface::ATOM),
                'lastSeenAt' => $device->getLastSeenAt()?->format(\DateTimeInterface::ATOM),
            ];
        }

        return $out;
    }

    /** @return list<array<string, mixed>> */
    private function preferences(User $user): array
    {
        $out = [];
        foreach ($this->notificationPrefs->findForUser($user) as $pref) {
            $out[] = [
                'category' => $pref->getCategory()->value,
                'channel' => $pref->getChannel()->value,
                'enabled' => $pref->isEnabled(),
            ];
        }

        return $out;
    }
}
