<?php

declare(strict_types=1);

namespace App\Enum;

/**
 * Type précis de notification (Lot 7). Porte sa catégorie (pour le filtrage préférence + Voter) et
 * sert de clé de rendu (sujet/corps i18n `email.notif.<type>.*`).
 */
enum NotificationType: string
{
    // Échanges (Lot 6)
    case ExchangeMessage = 'exchange_message';
    case ExchangeOpened = 'exchange_opened';
    case ExchangeDecided = 'exchange_decided';
    case ExchangeClosed = 'exchange_closed';
    case DecisionReminder = 'decision_reminder';
    case DecisionOverdue = 'decision_overdue';

    // Messagerie (refonte 2026-12, §7) : mots du quotidien et rappel d'un sujet à suivre.
    case MemoPosted = 'memo_posted';
    case MemoReplied = 'memo_replied';
    case TopicReminder = 'topic_reminder';

    // Agenda (Lot 4)
    case AgendaEventCreated = 'agenda_event_created';
    case AgendaEventUpdated = 'agenda_event_updated';
    case AgendaEventDeleted = 'agenda_event_deleted';
    case AgendaReminder = 'agenda_reminder';

    // Garde (Lot 3)
    case CustodyChanged = 'custody_changed';
    // Planning des vacances (spec planning-vacances §7) : adressées à l'autre parent du rythme.
    case HolidayPlanProposed = 'holiday_plan_proposed';
    case HolidayPlanAccepted = 'holiday_plan_accepted';
    case HolidayPlanClosed = 'holiday_plan_closed';

    // Dépenses (Lot 10, v2)
    case ExpenseAdded = 'expense_added';
    case ExpenseSettled = 'expense_settled';
    case ExpenseReminder = 'expense_reminder';

    public function category(): NotificationCategory
    {
        return match ($this) {
            self::ExchangeMessage, self::ExchangeOpened, self::ExchangeDecided,
            self::ExchangeClosed, self::DecisionReminder, self::DecisionOverdue,
            self::MemoPosted, self::MemoReplied, self::TopicReminder => NotificationCategory::Exchanges,
            self::AgendaEventCreated, self::AgendaEventUpdated,
            self::AgendaEventDeleted, self::AgendaReminder => NotificationCategory::Agenda,
            self::CustodyChanged, self::HolidayPlanProposed,
            self::HolidayPlanAccepted, self::HolidayPlanClosed => NotificationCategory::Custody,
            self::ExpenseAdded, self::ExpenseSettled, self::ExpenseReminder => NotificationCategory::Expenses,
        };
    }

    /** Domaine de droit à vérifier sur le destinataire (Voter). */
    /**
     * Réservée aux adultes, quel que soit le droit déclaré : les mots ne sont jamais visibles du
     * rôle enfant (M-3), ni leur existence ; le rappel d'un sujet s'adresse aux parents (§2.1).
     * Même règle pour les propositions de planning de vacances (V-8).
     */
    public function adultsOnly(): bool
    {
        return \in_array($this, [
            self::MemoPosted, self::MemoReplied, self::TopicReminder,
            self::HolidayPlanProposed, self::HolidayPlanAccepted, self::HolidayPlanClosed,
        ], true);
    }

    public function rightDomain(): RightDomain
    {
        return match ($this->category()) {
            NotificationCategory::Custody => RightDomain::Custody,
            NotificationCategory::Agenda => RightDomain::Agenda,
            NotificationCategory::Exchanges => RightDomain::Exchanges,
            NotificationCategory::Expenses => RightDomain::Expenses,
            default => RightDomain::Agenda,
        };
    }
}
