// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppL10nFr extends AppL10n {
  AppL10nFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'CoParentPlanner';

  @override
  String get actionContinue => 'Continuer';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get actionSave => 'Enregistrer';

  @override
  String get genericError => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get networkUnreachable =>
      'Connexion impossible. Vérifiez votre réseau.';

  @override
  String get fieldRequired => 'Ce champ est requis.';

  @override
  String get emailLabel => 'Adresse e-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get invalidEmail => 'Adresse e-mail invalide.';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get loginSubtitle => 'Accédez à l\'espace de votre famille.';

  @override
  String get loginAction => 'Se connecter';

  @override
  String get loginForgot => 'Mot de passe oublié ?';

  @override
  String get loginNoAccount => 'Pas encore de compte ?';

  @override
  String get loginRegisterLink => 'Créer un compte';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get registerSubtitle => 'Quelques informations pour démarrer.';

  @override
  String get registerFullName => 'Nom complet (optionnel)';

  @override
  String get registerPhone => 'Téléphone (optionnel)';

  @override
  String get registerAction => 'Créer mon compte';

  @override
  String get registerHasAccount => 'Déjà un compte ?';

  @override
  String get registerLoginLink => 'Se connecter';

  @override
  String get passwordPolicyHint => 'Au moins 12 caractères.';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit comporter au moins 12 caractères.';

  @override
  String get checkEmailTitle => 'Vérifiez votre e-mail';

  @override
  String checkEmailBody(String email) {
    return 'Un e-mail de vérification a été envoyé à $email. Ouvrez le lien qu\'il contient pour activer votre compte.';
  }

  @override
  String get checkEmailBackToLogin => 'Revenir à la connexion';

  @override
  String get forgotTitle => 'Mot de passe oublié';

  @override
  String get forgotSubtitle =>
      'Saisissez votre e-mail pour recevoir un lien de réinitialisation.';

  @override
  String get forgotAction => 'Envoyer le lien';

  @override
  String get forgotGenericSuccess =>
      'Si un compte existe pour cette adresse, un e-mail de réinitialisation vient d\'être envoyé.';

  @override
  String get resetTitle => 'Nouveau mot de passe';

  @override
  String get resetSubtitle => 'Choisissez un nouveau mot de passe.';

  @override
  String get resetNewPassword => 'Nouveau mot de passe';

  @override
  String get resetConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get resetAction => 'Réinitialiser';

  @override
  String get resetPasswordsMismatch =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get resetSuccess =>
      'Votre mot de passe a été réinitialisé. Vous pouvez vous connecter.';

  @override
  String get verifyInProgress => 'Vérification en cours…';

  @override
  String get verifySuccess =>
      'Votre adresse e-mail est vérifiée. Vous pouvez vous connecter.';

  @override
  String get verifyError => 'Lien invalide ou expiré.';

  @override
  String get verifyGoToLogin => 'Aller à la connexion';

  @override
  String get emailNotVerified =>
      'Veuillez vérifier votre adresse e-mail avant de vous connecter.';

  @override
  String get sessionExpired => 'Session expirée, veuillez vous reconnecter.';

  @override
  String get onboardingTitle => 'Bienvenue';

  @override
  String get onboardingSubtitle =>
      'Créez votre première famille ou rejoignez-en une via une invitation.';

  @override
  String get onboardingCreate => 'Créer une famille';

  @override
  String get onboardingJoin => 'Rejoindre via une invitation';

  @override
  String get onboardingPickExisting => 'Reprendre une famille existante';

  @override
  String get onboardingSubtitleWithFamilies =>
      'Choisissez la famille à ouvrir, ou créez-en une nouvelle.';

  @override
  String get createFamilyTitle => 'Créer une famille';

  @override
  String get familyNameLabel => 'Nom de la famille';

  @override
  String get familyTypeLabel => 'Type de famille';

  @override
  String get familyTypeSeparated => 'Parents séparés';

  @override
  String get familyTypeIntact => 'Famille unie';

  @override
  String get createFamilyAction => 'Créer la famille';

  @override
  String get joinFamilyTitle => 'Rejoindre une famille';

  @override
  String get joinFamilySubtitle => 'Saisissez le code d\'invitation reçu.';

  @override
  String get invitationTokenLabel => 'Code d\'invitation';

  @override
  String get joinFamilyAction => 'Rejoindre';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabCustody => 'Garde';

  @override
  String get tabAgenda => 'Agenda';

  @override
  String get tabNotes => 'Enfants';

  @override
  String get tabSettings => 'Réglages';

  @override
  String get homeGreeting => 'Bonjour';

  @override
  String get homeAllAgenda => 'Tout l\'agenda';

  @override
  String get homeUpcomingTitle => 'À venir';

  @override
  String get homeUpcomingEmpty => 'Aucun événement à venir.';

  @override
  String get homeTopicsTitle => 'À suivre';

  @override
  String get homeTopicsAll => 'Tous les sujets';

  @override
  String get homeTopicsEmpty => 'Rien à suivre pour le moment.';

  @override
  String get homeMemosTitle => 'Mots à noter';

  @override
  String get homeMemosAll => 'Tous les mots';

  @override
  String get homeNotesTitle => 'Dernières notes';

  @override
  String get homeNotesEmpty => 'Aucune note pour le moment.';

  @override
  String get homeCustodyTitle => 'Garde de la semaine';

  @override
  String get homeCustodyEmpty => 'Aucun planning de garde pour le moment.';

  @override
  String get homeCustodyWithYou => 'Les enfants sont avec vous cette semaine.';

  @override
  String homeCustodyWithParent(String parent) {
    return 'Les enfants sont chez $parent cette semaine.';
  }

  @override
  String get homeFamilyIntact => 'Toute la famille réunie.';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsProfile => 'Profil';

  @override
  String get settingsFullName => 'Nom complet';

  @override
  String get settingsPhone => 'Téléphone';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageValue => 'Français (fr-FR)';

  @override
  String get settingsLogout => 'Se déconnecter';

  @override
  String get settingsProfileUpdated => 'Profil mis à jour.';

  @override
  String get settingsActiveFamily => 'Famille active';

  @override
  String get settingsSwitchFamily => 'Changer de famille';

  @override
  String get settingsMembers => 'Membres de la famille';

  @override
  String get membersTitle => 'Membres';

  @override
  String get membersEmpty => 'Aucun membre.';

  @override
  String get membersRoleParent => 'Parent';

  @override
  String get membersRoleStepParent => 'Beau-parent';

  @override
  String get membersRoleChild => 'Enfant';

  @override
  String membersPartnerOf(String name) {
    return 'Conjoint·e de $name';
  }

  @override
  String get membersAdminBadge => 'admin';

  @override
  String get membersInvite => 'Inviter une personne';

  @override
  String get membersPending => 'Invitations en attente';

  @override
  String get membersRevoke => 'Révoquer';

  @override
  String get membersInvited => 'Invitation envoyée.';

  @override
  String get membersRevokeConfirmTitle => 'Révoquer cette invitation ?';

  @override
  String membersRevokeConfirmBody(String email) {
    return 'L\'invitation envoyée à $email ne sera plus valable. Vous pourrez réinviter cette adresse.';
  }

  @override
  String get membersRevoked => 'Invitation révoquée.';

  @override
  String get inviteTitle => 'Inviter une personne';

  @override
  String get inviteEmail => 'Adresse e-mail';

  @override
  String get inviteRole => 'Rôle';

  @override
  String get inviteSend => 'Envoyer l\'invitation';

  @override
  String get inviteRightAgenda => 'Agenda';

  @override
  String get inviteRightCustody => 'Garde';

  @override
  String get inviteRightNotes => 'Notes enfants';

  @override
  String get inviteChildNoEdit =>
      'Un compte enfant ne peut jamais modifier : ses droits sont limités à la consultation.';

  @override
  String get inviteRightExchanges => 'Échanges';

  @override
  String get rightNone => 'Aucun';

  @override
  String get rightView => 'Lecture';

  @override
  String get rightEdit => 'Édition';

  @override
  String get settingsChildren => 'Enfants';

  @override
  String get childrenTitle => 'Enfants';

  @override
  String get childrenEmpty => 'Aucun enfant pour le moment.';

  @override
  String childAge(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '$count an',
      zero: 'Moins d\'un an',
    );
    return '$_temp0';
  }

  @override
  String get childInfoTitle => 'Informations';

  @override
  String get childSchool => 'Scolarité';

  @override
  String get childNotesTitle => 'Notes';

  @override
  String get childNotesEmpty => 'Aucune note.';

  @override
  String get childAddNote => 'Ajouter une note';

  @override
  String get childNotePlaceholder => 'Saisir une note…';

  @override
  String get childNoteSend => 'Publier';

  @override
  String get childHealthWarning =>
      'Ne saisissez pas de données de santé (allergies, traitements, diagnostics). Informations pratiques générales uniquement.';

  @override
  String get custodyTitle => 'Garde';

  @override
  String get custodyScreenTitle => 'Planning de garde';

  @override
  String custodyRuleHandover(String weekday, String time) {
    return 'Échange le $weekday à $time';
  }

  @override
  String get custodyActivity => 'Activité';

  @override
  String get custodyPrevMonth => 'Mois précédent';

  @override
  String get custodyNextMonth => 'Mois suivant';

  @override
  String get custodyToday => 'Aujourd\'hui';

  @override
  String get custodyKindMidweek => 'Milieu de semaine + week-ends';

  @override
  String get custodyKindUnknown => 'Rythme de garde';

  @override
  String custodyDaySemantics(String date, String parent) {
    return '$date — chez $parent';
  }

  @override
  String custodyDaySplitSemantics(String date, String slices) {
    return '$date — $slices';
  }

  @override
  String custodyDaySlice(String parent, String from, String to) {
    return 'chez $parent de $from à $to';
  }

  @override
  String get custodySharedDay =>
      'Journée partagée : le filet marque l\'heure du passage d\'un parent à l\'autre';

  @override
  String custodySharedDayDetail(String slices) {
    return 'Journée partagée · $slices';
  }

  @override
  String get custodyColorsTitle => 'Couleurs du planning';

  @override
  String get custodyColorsHint =>
      'Ces teintes ne changent que votre affichage : l\'autre parent garde les siennes. L\'initiale de chaque parent reste affichée sur les cases.';

  @override
  String get custodyColorsSaved => 'Couleurs du planning enregistrées.';

  @override
  String custodyColorFor(String parent) {
    return 'Couleur de $parent';
  }

  @override
  String get inviteCopyRightsFrom => 'Reprendre les droits de';

  @override
  String get inviteCopyRightsNone => '— partir de zéro —';

  @override
  String get custodyAtParent => 'Chez';

  @override
  String custodyWithPartner(String partner) {
    return 'avec $partner';
  }

  @override
  String custodyHandover(String parent, String date, String time) {
    return 'Retour chez $parent le $date à $time';
  }

  @override
  String get custodyDayUnassigned => 'Ce jour n\'est pas encore attribué.';

  @override
  String get custodyDayUnplanned =>
      'Jour non planifié — hors de la période générée';

  @override
  String get custodyRuleHabitual => 'Rythme habituel';

  @override
  String custodyRuleDuring(String label) {
    return 'pendant $label';
  }

  @override
  String get custodyDayActivities => 'Activités du jour';

  @override
  String get custodyDayActivitiesEmpty => 'Aucune activité ce jour.';

  @override
  String get custodyAllDay => 'Journée';

  @override
  String get custodyEditPattern => 'Modifier la garde';

  @override
  String get custodyPastNoSwap => 'Un jour passé ne peut plus être échangé';

  @override
  String get custodySwapReason => 'Échange';

  @override
  String get custodyHolidayNoRule =>
      'Aucune règle de partage — le rythme habituel s\'applique.';

  @override
  String get holidayRuleAlternatingWeeks => 'Une semaine sur deux';

  @override
  String get holidayRuleSplit5050 => 'Moitié / moitié';

  @override
  String get holidayRuleFixedParent => 'Toujours chez le même parent';

  @override
  String get holidayRuleEveAlternating => 'Réveillons en alternance';

  @override
  String get holidayRuleCustom => 'Répartition personnalisée';

  @override
  String get holidayRulePlanned => 'Planning personnalisé';

  @override
  String get custodyMidweekTitle => 'Jours de la semaine';

  @override
  String get custodyMidweekHint =>
      'Chaque jour de semaine reste chez le même parent. Touchez un jour pour basculer parent A → parent B → week-end alterné.';

  @override
  String get custodyWeekend => 'Week-end';

  @override
  String get custodyWeekendStart => 'Le week-end commence chez';

  @override
  String get custodyMidweekInvalid =>
      'Gardez au moins un jour de week-end et au plus trois.';

  @override
  String get custodyOpen => 'Ouvrir le planning';

  @override
  String get custodyIntact =>
      'La garde ne s\'applique qu\'aux familles séparées.';

  @override
  String get custodyNoPattern => 'Aucun rythme de garde configuré.';

  @override
  String get custodyConfigure => 'Configurer le rythme';

  @override
  String get custodyParentA => 'Parent A';

  @override
  String get custodyParentB => 'Parent B';

  @override
  String get custodyExceptional => 'Exceptionnel';

  @override
  String get custodyHoliday => 'Vacances';

  @override
  String get custodyStatsTitle => 'Statistiques du mois';

  @override
  String custodyStatsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
      zero: 'aucun jour',
    );
    return '$_temp0';
  }

  @override
  String get custodyDayDetailTitle => 'Détail du jour';

  @override
  String get custodySource => 'Origine';

  @override
  String get custodySourceBase => 'Rythme de base';

  @override
  String get custodySourceHoliday => 'Vacances';

  @override
  String get custodySourceException => 'Exception';

  @override
  String get custodySwapDay => 'Échanger ce jour';

  @override
  String get custodyAssignedTo => 'Confié à';

  @override
  String get custodyNoParent => 'Non attribué';

  @override
  String get custodySwapped => 'Jour échangé.';

  @override
  String get custodyRevertSwap => 'Annuler l\'échange';

  @override
  String custodySwapIntro(String parent) {
    return 'Confier ce jour à $parent, sur le créneau de votre choix.';
  }

  @override
  String get custodyDayStartTime => 'Heure de début de journée';

  @override
  String custodyDayStartTimeHint(String time) {
    return '$time — proposée lorsqu\'un jour est échangé sans reprendre la garde de la veille.';
  }

  @override
  String custodyHandoverTimeHint(String time) {
    return '$time — les enfants changent de foyer à cette heure-là, le dernier jour de chaque période.';
  }

  @override
  String get custodySwapFrom => 'Début';

  @override
  String get custodySwapTo => 'Fin';

  @override
  String get custodySwapConfirm => 'Confirmer l\'échange';

  @override
  String custodySwapDayBefore(String date) {
    return 'la veille ($date)';
  }

  @override
  String custodySwapSameDay(String date) {
    return 'le jour même ($date)';
  }

  @override
  String custodySwapDayAfter(String date) {
    return 'le lendemain ($date)';
  }

  @override
  String get custodyReverted =>
      'Échange annulé — le jour revient au rythme habituel.';

  @override
  String get custodySwapUnavailable =>
      'Échange impossible : l\'autre parent n\'est pas défini.';

  @override
  String get custodyParentsRequired => 'Choisissez deux parents distincts.';

  @override
  String get custodyExceptionsTitle => 'Exceptions';

  @override
  String get custodyExceptionsEmpty => 'Aucune exception.';

  @override
  String get custodyAddException => 'Ajouter une exception';

  @override
  String get custodyStartDate => 'Début';

  @override
  String get custodyEndDate => 'Fin';

  @override
  String get custodyParent => 'Parent';

  @override
  String get custodyReason => 'Motif (optionnel)';

  @override
  String get custodyDelete => 'Supprimer';

  @override
  String get custodyExceptionAdded => 'Exception ajoutée.';

  @override
  String get custodyExceptionDeleted => 'Exception supprimée.';

  @override
  String get custodyHolidaysTitle => 'Vacances scolaires';

  @override
  String get custodyHolidaysEmpty => 'Aucune période de vacances.';

  @override
  String get custodyImportHolidays => 'Importer les vacances officielles';

  @override
  String get custodyHolidaysImported => 'Import des vacances lancé.';

  @override
  String custodyHolidaysPast(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count périodes passées',
      one: '$count période passée',
    );
    return '$_temp0';
  }

  @override
  String get custodySettingsTitle => 'Rythme de garde';

  @override
  String get custodyKind => 'Modèle';

  @override
  String get custodyKindAlternating => 'Une semaine sur deux';

  @override
  String get custodyKind223 => '2-2-3';

  @override
  String get custodyKindCustom => 'Personnalisé (14 jours)';

  @override
  String get custodyAnchorDate => 'Date d\'ancrage';

  @override
  String get custodyHandoverWeekday => 'Jour d\'échange';

  @override
  String get custodyHandoverTime => 'Heure d\'échange';

  @override
  String get custodyCustomPattern => 'Motif personnalisé (14 nuits)';

  @override
  String get custodySave => 'Enregistrer le rythme';

  @override
  String get custodySaved => 'Rythme enregistré.';

  @override
  String get custodyPatternSaving => 'Génération du planning en cours…';

  @override
  String get weekdaySunday => 'Dimanche';

  @override
  String get weekdayMonday => 'Lundi';

  @override
  String get weekdayTuesday => 'Mardi';

  @override
  String get weekdayWednesday => 'Mercredi';

  @override
  String get weekdayThursday => 'Jeudi';

  @override
  String get weekdayFriday => 'Vendredi';

  @override
  String get weekdaySaturday => 'Samedi';

  @override
  String get agendaTitle => 'Agenda';

  @override
  String get agendaEmpty => 'Aucun événement ce mois-ci.';

  @override
  String get agendaFilterAll => 'Tout';

  @override
  String agendaDayEvents(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements',
      one: '$count événement',
      zero: 'Aucun événement',
    );
    return '$_temp0';
  }

  @override
  String get agendaNew => 'Nouvel événement';

  @override
  String get agendaCreate => 'Créer';

  @override
  String get agendaCreated => 'Événement créé.';

  @override
  String get agendaFieldTitle => 'Titre';

  @override
  String get agendaCategory => 'Catégorie';

  @override
  String get agendaResponsible => 'Responsable';

  @override
  String get agendaWholeFamily => 'Toute la famille';

  @override
  String get agendaChildren => 'Enfant(s)';

  @override
  String get agendaAllDay => 'Journée entière';

  @override
  String get agendaStart => 'Début';

  @override
  String get agendaEnd => 'Fin (optionnelle)';

  @override
  String get agendaLocation => 'Lieu';

  @override
  String get agendaAllDayLabel => 'Journée';

  @override
  String get agendaUpcomingSee => 'Voir l\'agenda';

  @override
  String get agendaMonthPrevious => 'Mois précédent';

  @override
  String get agendaMonthNext => 'Mois suivant';

  @override
  String get agendaMonthToday => 'Aujourd\'hui';

  @override
  String agendaEmptyMonth(String month) {
    return 'Aucun événement sur $month.';
  }

  @override
  String agendaCreatedOtherMonth(String date) {
    return 'Créé le $date — hors du mois affiché.';
  }

  @override
  String get agendaDelete => 'Supprimer';

  @override
  String get agendaDeleteConfirmTitle => 'Supprimer cet événement ?';

  @override
  String agendaDeleteConfirmBody(String title) {
    return '« $title » sera supprimé pour tous les membres de la famille.';
  }

  @override
  String get agendaDeleted => 'Événement supprimé.';

  @override
  String get agendaSeriesReadOnly =>
      'Cet événement fait partie d\'une série : sa modification et sa suppression par portée se font depuis le web.';

  @override
  String get agendaLinkedReadOnly =>
      'Événement d\'une famille liée : consultation seule.';

  @override
  String get agendaRecurrenceWebOnly =>
      'Les événements récurrents se créent depuis le web.';

  @override
  String get tabExpenses => 'Dépenses';

  @override
  String get expensesTitle => 'Dépenses partagées';

  @override
  String get expensesSubtitle =>
      'Frais des enfants · répartition et remboursements';

  @override
  String get expensesEmpty => 'Aucune dépense pour l\'instant.';

  @override
  String get expensesFilterAll => 'Toutes';

  @override
  String get expensesFilterDue => 'À régler';

  @override
  String get expensesFilterSettled => 'Réglées';

  @override
  String get expensesNew => 'Nouvelle dépense';

  @override
  String get expensesCreate => 'Enregistrer';

  @override
  String get expensesCreated => 'Dépense enregistrée.';

  @override
  String get expensesFieldTitle => 'Libellé';

  @override
  String get expensesCategory => 'Catégorie';

  @override
  String get expensesAmount => 'Montant (€)';

  @override
  String get expensesDate => 'Date';

  @override
  String get expensesPayer => 'Payé par';

  @override
  String get expensesChildren => 'Enfant(s) concerné(s)';

  @override
  String get expensesNoChild =>
      'Ajoutez d\'abord un enfant pour enregistrer une dépense.';

  @override
  String expensesPaidBy(String payer) {
    return '$payer a payé';
  }

  @override
  String get expensesDeletedMember => 'Membre supprimé';

  @override
  String get expensesStatusSettled => 'Réglée';

  @override
  String get expensesStatusDue => 'À régler';

  @override
  String get expensesSettle => 'Marquer réglée';

  @override
  String get expensesSettled => 'Dépense marquée réglée.';

  @override
  String get expensesRemind => 'Relancer';

  @override
  String get expensesReminded => 'Rappel envoyé.';

  @override
  String get expensesReminderPending =>
      'Un rappel vient d\'être envoyé pour cette dépense.';

  @override
  String get expensesDelete => 'Supprimer';

  @override
  String get expensesDeleteConfirmTitle => 'Supprimer cette dépense ?';

  @override
  String expensesDeleteConfirmBody(String title) {
    return '« $title » sera supprimée pour tous les membres de la famille.';
  }

  @override
  String get expensesDeleted => 'Dépense supprimée.';

  @override
  String get expensesBalanceTitle => 'Solde courant';

  @override
  String get expensesBalanced => 'Comptes équilibrés';

  @override
  String expensesOwes(String debtor, String amount, String creditor) {
    return '$debtor doit $amount à $creditor';
  }

  @override
  String expensesBalanceExcluded(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses sont exclues du solde (compte supprimé).',
      one: '$count dépense est exclue du solde (compte supprimé).',
    );
    return '$_temp0';
  }

  @override
  String get expensesBalanceUnavailable => 'Solde indisponible hors connexion.';

  @override
  String get expensesByCategory => 'Par catégorie';

  @override
  String get expensesTotal => 'Total engagé';

  @override
  String get expensesRemaining => 'Reste à régler';

  @override
  String get expensesAmountInvalid => 'Saisissez un montant supérieur à zéro.';

  @override
  String get expensesChildRequired => 'Sélectionnez au moins un enfant.';

  @override
  String get expCatHealth => 'Santé';

  @override
  String get expCatSchooling => 'Scolarité';

  @override
  String get expCatActivities => 'Activités';

  @override
  String get expCatClothing => 'Vêtements';

  @override
  String get expCatOther => 'Autre';

  @override
  String get catSport => 'Sport';

  @override
  String get catMusic => 'Musique';

  @override
  String get catSchool => 'École';

  @override
  String get catHealth => 'Santé';

  @override
  String get catOther => 'Autre';

  @override
  String get overlaySectionTitle => 'Overlay familles liées';

  @override
  String get overlayLinkedFamily => 'Famille liée';

  @override
  String overlayToggle(String name) {
    return 'Overlay famille liée · $name';
  }

  @override
  String get overlayEmpty =>
      'Aucune activité de la famille liée sur cette période.';

  @override
  String get exchangeOverdue => 'En retard';

  @override
  String get exchangeDecided => 'Décidé';

  @override
  String get exchangeSetDeadline => 'Fixer une échéance';

  @override
  String get exchangeChangeDeadline => 'Modifier l\'échéance';

  @override
  String get exchangeClearDeadline => 'Retirer';

  @override
  String get exchangeDeadlineSaved => 'Échéance enregistrée.';

  @override
  String get exchangeDeadlineCleared => 'Échéance retirée.';

  @override
  String get exchangeAnonymous => 'Membre supprimé';

  @override
  String exchangeDeadlineLabel(String date) {
    return 'Échéance : $date';
  }

  @override
  String get exchangeThread => 'Fil de discussion';

  @override
  String get exchangeThreadEmpty => 'Aucun message pour l\'instant.';

  @override
  String get exchangeMessagePlaceholder => 'Écrire un message…';

  @override
  String get exchangeDecidedBanner => 'Décision tranchée';

  @override
  String get exchangeChooseOption => 'Valider mon choix';

  @override
  String get exchangeChangeChoice => 'Changer mon choix';

  @override
  String get exchangeMyChoice => 'votre choix';

  @override
  String get exchangeSettle => 'Retenir cette option et clore';

  @override
  String get exchangeSettleConfirmTitle => 'Trancher la décision ?';

  @override
  String exchangeSettleConfirmBody(String label) {
    return 'L\'option « $label » sera retenue et l\'échange clos. Cette action est irréversible.';
  }

  @override
  String get exchangeVoteMaySettleTitle => 'Votre choix peut trancher';

  @override
  String get exchangeVoteMaySettleBody =>
      'Tous les autres membres ont voté : votre choix peut trancher définitivement cette décision.';

  @override
  String exchangeStatusDecided(String label) {
    return 'Décidé : $label';
  }

  @override
  String get exchangeStatusMaySettle =>
      'Votre choix peut trancher la décision.';

  @override
  String exchangeStatusAwaiting(String names) {
    return 'En attente de $names.';
  }

  @override
  String exchangeStatusAwaitingEditable(String names) {
    return 'En attente de $names — votre choix reste modifiable.';
  }

  @override
  String exchangeStatusDeadline(String date) {
    return 'Réponse attendue avant le $date.';
  }

  @override
  String exchangeVotesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count validations',
      one: '$count validation',
      zero: 'Aucune validation',
    );
    return '$_temp0';
  }

  @override
  String get exchangeConflict => 'Cette décision est déjà tranchée.';

  @override
  String get exchangeClosed => 'Échange clôturé.';

  @override
  String get exchangeFieldBody => 'Message ou contexte (optionnel)';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmailSection => 'Notifications e-mail';

  @override
  String get notifCategoryCustody => 'Garde';

  @override
  String get notifCategoryAgenda => 'Agenda';

  @override
  String get notifCategoryExchanges => 'Messages';

  @override
  String get notifCategoryInvitation => 'Invitations';

  @override
  String get notifCategoryExpenses => 'Dépenses';

  @override
  String get notificationsPushSection => 'Notifications sur ce téléphone';

  @override
  String get notificationsPushHint =>
      'Recevez une notification même application fermée, pour les sujets choisis.';

  @override
  String get notificationsPushAsk =>
      'Activer un sujet demandera au téléphone l\'autorisation d\'afficher des notifications.';

  @override
  String get notificationsPushDenied =>
      'Les notifications de CoParentPlanner sont désactivées dans les réglages du téléphone.';

  @override
  String get notificationsPushOpenSettings => 'Ouvrir les réglages';

  @override
  String get notificationsPushUnavailable =>
      'Les notifications push ne sont pas disponibles sur cet appareil.';

  @override
  String get notificationsDevicesSection => 'Appareils';

  @override
  String get notificationsDevicesHint =>
      'Ces appareils reçoivent vos notifications push. Retirez celui que vous n\'utilisez plus ou que vous avez perdu.';

  @override
  String get notificationsDevicesEmpty =>
      'Aucun appareil ne reçoit vos notifications push.';

  @override
  String get notificationsDeviceThis => 'Cet appareil';

  @override
  String get notificationsDeviceIos => 'iPhone ou iPad';

  @override
  String get notificationsDeviceAndroid => 'Appareil Android';

  @override
  String notificationsDeviceLastSeen(String date) {
    return 'Dernière activité : $date';
  }

  @override
  String get notificationsDeviceRevoke => 'Retirer';

  @override
  String get notificationsDeviceRevokeTitle => 'Retirer cet appareil ?';

  @override
  String get notificationsDeviceRevokeBody =>
      'Il ne recevra plus de notification push. Il suffira de se reconnecter dessus pour le réactiver.';

  @override
  String get notificationsDeviceRevoked => 'Appareil retiré.';

  @override
  String get pushOpen => 'Ouvrir';

  @override
  String get pushTargetUnavailable =>
      'Ce contenu n\'est plus accessible depuis votre compte.';

  @override
  String get notificationsQuietSection => 'Heures silencieuses';

  @override
  String get notificationsQuietHint =>
      'Ni e-mail ni notification push pendant cette plage (fuseau de la famille) : ils partent à la fin.';

  @override
  String get notificationsQuietStart => 'Début';

  @override
  String get notificationsQuietEnd => 'Fin';

  @override
  String get notificationsQuietUnset => 'Non définie';

  @override
  String get notificationsQuietSave => 'Enregistrer la plage';

  @override
  String get notificationsQuietSaved => 'Heures silencieuses enregistrées.';

  @override
  String get offlineBanner =>
      'Hors-ligne — affichage des données mises en cache';

  @override
  String get offlineUnavailable => 'Données non disponibles hors-ligne';

  @override
  String get offlineQueued => 'Enregistré — en attente de synchro';

  @override
  String get syncPendingBadge => 'En attente';

  @override
  String get agendaPendingSyncHelp =>
      'Cet événement est enregistré sur cet appareil et sera envoyé au retour du réseau. Il n\'existe pas encore côté serveur.';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications en attente de synchro',
      one: '1 modification en attente de synchro',
      zero: 'Tout est synchronisé',
    );
    return '$_temp0';
  }

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications refusées',
      one: '1 modification refusée',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get syncRejectedTitle => 'Modifications refusées';

  @override
  String get syncRejectedHelp =>
      'Le serveur a refusé ces modifications enregistrées hors-ligne. Relancez-les ou abandonnez-les.';

  @override
  String syncRejectedReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'conflict': 'Conflit : la donnée a changé entre-temps',
      'forbidden': 'Droits insuffisants',
      'invalid': 'Contenu refusé par le serveur',
      'gone': 'L\'élément n\'existe plus',
      'other': 'Refusé par le serveur',
    });
    return '$_temp0';
  }

  @override
  String get syncRejectedAction => 'Voir';

  @override
  String get actionDiscard => 'Abandonner';

  @override
  String get syncRejectedEmpty => 'Aucune modification refusée.';

  @override
  String get privacyTitle => 'Confidentialité & données';

  @override
  String get privacyExportSection => 'Exporter mes données';

  @override
  String get privacyExportHint =>
      'Recevez une archive de vos données personnelles (droit d\'accès et de portabilité).';

  @override
  String get privacyExportButton => 'Demander l\'export';

  @override
  String get privacyExportPending => 'Export en cours de préparation…';

  @override
  String get privacyExportRefresh => 'Actualiser le statut';

  @override
  String get privacyExportReady => 'Votre export est prêt (lien temporaire) :';

  @override
  String get privacyDeleteSection => 'Supprimer mon compte';

  @override
  String get privacyDeleteHint =>
      'Vos données personnelles sont anonymisées de façon irréversible. Vos messages et notes sont conservés sous « Membre supprimé » pour préserver les fils.';

  @override
  String get privacyDeleteButton => 'Supprimer mon compte';

  @override
  String get privacyDeleteConfirmTitle => 'Supprimer définitivement ?';

  @override
  String get privacyDeleteConfirmBody =>
      'Cette action est irréversible : votre compte sera anonymisé et vous serez déconnecté.';

  @override
  String get privacyDeleteConfirm => 'Supprimer';

  @override
  String get messagesTitle => 'Messages';

  @override
  String messagesBadge(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count choses vous attendent',
      one: 'Une chose vous attend',
    );
    return '$_temp0';
  }

  @override
  String get messagesSegmentDaily => 'Au quotidien';

  @override
  String messagesSegmentTopics(num count) {
    return 'À suivre · $count';
  }

  @override
  String messagesComposerHint(String name) {
    return 'Un mot pour $name…';
  }

  @override
  String get messagesComposerHintFamily => 'Un mot pour la famille…';

  @override
  String get messagesComposerFollow => 'Suivre jusqu\'à une date';

  @override
  String get messagesComposerSend => 'Envoyer';

  @override
  String get messagesConcerns => 'Concerne';

  @override
  String get messagesWholeFamily => 'Toute la famille';

  @override
  String get messagesMemoSent => 'Mot envoyé.';

  @override
  String get messagesReplySent => 'Réponse envoyée.';

  @override
  String get messagesFeedEmpty => 'Aucun mot pour le moment.';

  @override
  String get messagesArchivedEmpty => 'Aucun mot archivé.';

  @override
  String get messagesToday => 'Aujourd\'hui';

  @override
  String get messagesYesterday => 'Hier';

  @override
  String get messagesNew => 'Nouveau';

  @override
  String get messagesUnreadSemantics => 'Non lu';

  @override
  String messagesReplies(num count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réponses',
      one: '1 réponse',
    );
    return '$_temp0 · dernière de $name';
  }

  @override
  String get messagesReply => 'Répondre';

  @override
  String get messagesReplyHint => 'Votre réponse…';

  @override
  String get messagesAcknowledge => 'Bien noté';

  @override
  String messagesAcknowledged(String names) {
    return 'Bien noté par $names';
  }

  @override
  String get messagesYou => 'vous';

  @override
  String get messagesMore => 'Plus d\'actions';

  @override
  String get messagesMenuFollow => 'Suivre jusqu\'à une date';

  @override
  String get messagesMenuCopy => 'Copier le texte';

  @override
  String get messagesCopied => 'Texte copié.';

  @override
  String get messagesPending => 'En attente d\'envoi';

  @override
  String get messagesShowArchived => 'Voir les mots archivés';

  @override
  String get messagesHideArchived => 'Revenir aux mots récents';

  @override
  String get messagesArchivedTitle => 'Mots archivés';

  @override
  String get messagesNextTopic => 'Prochain sujet';

  @override
  String get messagesTopicsEmpty => 'Rien à suivre pour le moment.';

  @override
  String get messagesTopicsIntro =>
      'Ce qui engage les mois à venir, rangé par date — pas par dernier message.';

  @override
  String get messagesNewTopic => 'Nouveau sujet à suivre';

  @override
  String get messagesSettledRecently => 'Réglés récemment';

  @override
  String get messagesHorizonOverdue => 'En retard';

  @override
  String get messagesHorizonThisWeek => 'Cette semaine';

  @override
  String get messagesHorizonNext3Months => 'D\'ici 3 mois';

  @override
  String get messagesHorizonLater => 'Plus tard';

  @override
  String get messagesHorizonUndated => 'Sans date';

  @override
  String get messagesTypeDiscussion => 'À discuter';

  @override
  String get messagesTypeDecision => 'À décider';

  @override
  String get messagesTypeTodo => 'À faire';

  @override
  String get messagesTypeAppointment => 'Rendez-vous';

  @override
  String get messagesStateAwaitingMe => 'Votre réponse est attendue';

  @override
  String messagesStateAwaitingOther(String name) {
    return 'En attente de $name';
  }

  @override
  String messagesStateAssignedTo(String name) {
    return 'Pris en charge par $name';
  }

  @override
  String get messagesStateUnassigned => 'Personne n\'est désigné';

  @override
  String messagesStateOptionsNoChoice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count options',
      one: '$count option',
    );
    return '$_temp0 · aucun choix';
  }

  @override
  String messagesStateMessages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
      zero: 'Aucun message',
    );
    return '$_temp0';
  }

  @override
  String messagesInDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'demain',
    );
    return '$_temp0';
  }

  @override
  String messagesInMonths(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count mois',
      one: 'dans 1 mois',
    );
    return '$_temp0';
  }

  @override
  String messagesDeadlineShort(String date) {
    return 'avant le $date';
  }

  @override
  String messagesDateSemantics(String date, String relative) {
    return '$date, $relative';
  }

  @override
  String get messagesSettled => 'Réglé';

  @override
  String get messagesDecided => 'Décidé';

  @override
  String get messagesTopicSheetTitle => 'Nouveau sujet à suivre';

  @override
  String get messagesPromoteTitle => 'Suivre ce mot jusqu\'à une date';

  @override
  String get messagesPromoteHint =>
      'Le texte du mot devient la description du sujet.';

  @override
  String get messagesFieldTitle => 'Titre du sujet';

  @override
  String get messagesFieldType => 'Type';

  @override
  String get messagesFieldConcerned => 'Date concernée';

  @override
  String get messagesFieldDeadline => 'Réponse avant';

  @override
  String get messagesFieldOptions => 'Options · au moins deux';

  @override
  String messagesOptionLabel(num index) {
    return 'Option $index';
  }

  @override
  String get messagesAddOption => 'Ajouter une option';

  @override
  String get messagesNoDate => 'Aucune';

  @override
  String get messagesClearDate => 'Retirer la date';

  @override
  String get messagesOpenTopic => 'Ouvrir le sujet';

  @override
  String get messagesPromoteSubmit => 'Passer à suivre';

  @override
  String get messagesTopicCreated => 'Sujet ouvert.';

  @override
  String get messagesPromoted => 'Le mot est passé à suivre.';

  @override
  String get messagesMarkDone => 'Marquer réglé';

  @override
  String get messagesMarkedDone => 'Sujet réglé.';

  @override
  String get messagesReopen => 'Rouvrir';

  @override
  String get messagesReopened => 'Sujet rouvert.';

  @override
  String messagesConcernedLabel(String date) {
    return 'Date concernée : $date';
  }

  @override
  String get messagesNothingAwaits => 'Rien ne vous attend.';

  @override
  String get holidayPlanStateToPlan => 'À planifier';

  @override
  String get holidayPlanStateDraft => 'Brouillon';

  @override
  String get holidayPlanStatePlanned => 'Planifié';

  @override
  String get holidayPlanStatePast => 'Terminé';

  @override
  String get holidayPlanStateAwaitingMe => 'Votre réponse est attendue';

  @override
  String holidayPlanStateAwaitingOther(String name) {
    return 'En attente de $name';
  }

  @override
  String get holidayPlanStale =>
      'Hors ligne — dernier état connu de ce planning.';

  @override
  String get holidayPlanUnavailable =>
      'Ce planning n\'est pas disponible hors ligne.';

  @override
  String get holidayPlanInForce => 'Planning en vigueur';

  @override
  String get holidayPlanNone =>
      'Aucun planning pour cette période : le rythme habituel s\'applique.';

  @override
  String get holidayPlanPast =>
      'Cette période est terminée : son planning ne peut plus être modifié.';

  @override
  String get holidayPlanNoPattern =>
      'Définissez d\'abord le rythme de garde : il fixe les deux parents et l\'heure habituelle de passage.';

  @override
  String get holidayPlanEdit => 'Modifier le planning';

  @override
  String get holidayPlanPlan => 'Planifier cette période';

  @override
  String holidayPlanSegment(String start, String end, String name) {
    return '$start → $end · $name';
  }

  @override
  String holidayPlanHandoverAt(String date, String time) {
    return 'Passage le $date à $time';
  }

  @override
  String holidayPlanHandoverUsual(String date) {
    return 'Passage le $date, à l\'heure habituelle';
  }

  @override
  String holidayPlanNoHandover(String name) {
    return 'Aucun passage : toute la période chez $name.';
  }

  @override
  String holidayPlanCounts(String nameA, num countA, String nameB, num countB) {
    String _temp0 = intl.Intl.pluralLogic(
      countA,
      locale: localeName,
      other: '$countA jours',
      one: '$countA jour',
    );
    String _temp1 = intl.Intl.pluralLogic(
      countB,
      locale: localeName,
      other: '$countB jours',
      one: '$countB jour',
    );
    return '$nameA $_temp0 · $nameB $_temp1';
  }

  @override
  String get holidayPlanDraftTitle => 'Brouillon en cours';

  @override
  String holidayPlanDraftSavedAt(String date) {
    return 'Enregistré le $date. Vous seul le voyez.';
  }

  @override
  String get holidayPlanDraftResume => 'Reprendre le brouillon';

  @override
  String get holidayPlanDraftDiscardTitle => 'Abandonner le brouillon ?';

  @override
  String get holidayPlanDraftDiscardConfirm =>
      'Le brouillon sera supprimé. Le planning en vigueur ne change pas.';

  @override
  String get holidayPlanDraftDiscarded => 'Brouillon abandonné.';

  @override
  String get holidayPlanDraftSave => 'Enregistrer le brouillon';

  @override
  String get holidayPlanDraftSaved => 'Brouillon enregistré.';

  @override
  String get holidayPlanProposalTitle => 'Proposition en cours';

  @override
  String get holidayPlanProposalIntro =>
      'Rien n\'est appliqué tant que la proposition n\'est pas acceptée : le planning en vigueur reste celui du calendrier.';

  @override
  String holidayPlanProposalVersion(num number) {
    return 'Version $number';
  }

  @override
  String holidayPlanProposalBy(String name) {
    return 'envoyée par $name';
  }

  @override
  String get holidayPlanProposalByMe => 'envoyée par vous';

  @override
  String get holidayPlanProposalByFormer => 'envoyée par un ancien membre';

  @override
  String get holidayPlanProposalChangesSince =>
      'Ce qui change par rapport à la version précédente';

  @override
  String get holidayPlanProposalChangesCurrent =>
      'Ce qui change par rapport au planning actuel';

  @override
  String get holidayPlanProposalSame => 'Même répartition qu\'avant.';

  @override
  String get holidayPlanProposalAccept => 'Accepter ce planning';

  @override
  String holidayPlanProposalAcceptConfirm(String label) {
    return 'Accepter ce planning pour $label ? Il sera appliqué au calendrier de garde.';
  }

  @override
  String get holidayPlanProposalAccepted =>
      'Planning accepté — le calendrier de la période est recalculé.';

  @override
  String get holidayPlanProposalReply => 'Modifier et répondre';

  @override
  String get holidayPlanProposalAmend => 'Corriger ma proposition';

  @override
  String get holidayPlanProposalClose => 'Clore sans accord';

  @override
  String get holidayPlanProposalCloseConfirm =>
      'Clore la discussion sans accord ? Le planning en vigueur ne changera pas.';

  @override
  String get holidayPlanProposalClosed =>
      'Discussion close. Le planning en vigueur n\'a pas changé.';

  @override
  String holidayPlanProposalPropose(String name) {
    return 'Proposer à $name';
  }

  @override
  String holidayPlanProposalSend(String name) {
    return 'Envoyer à $name';
  }

  @override
  String holidayPlanProposalSent(String name) {
    return 'Proposition envoyée à $name.';
  }

  @override
  String holidayPlanProposalNoteLabel(String name) {
    return 'Un mot pour $name (facultatif)';
  }

  @override
  String get holidayPlanProposalNoteHint =>
      'Pourquoi ce planning, ce qui reste ouvert…';

  @override
  String holidayPlanEditorTitle(String label) {
    return 'Planifier · $label';
  }

  @override
  String get holidayPlanEditorTemplates => 'Modèle de départ';

  @override
  String get holidayPlanTemplateSplit5050 => 'Moitié-moitié';

  @override
  String get holidayPlanTemplateFortnights => 'Quinzaines';

  @override
  String get holidayPlanTemplateAlternatingWeeks => 'Semaines alternées';

  @override
  String get holidayPlanTemplateByMonth => 'Mois par mois';

  @override
  String get holidayPlanTemplateFixedParent => 'Un seul parent';

  @override
  String get holidayPlanTemplateBespoke => 'Sur mesure';

  @override
  String get holidayPlanEditorStartsWith => 'Commence chez';

  @override
  String get holidayPlanEditorChooseTemplate =>
      'Choisissez un modèle pour pré-remplir le planning. Vous pourrez ensuite déplacer, ajouter ou retirer des passages.';

  @override
  String get holidayPlanEditorUnsaved =>
      'Aperçu · rien n\'est appliqué tant que vous ne validez pas';

  @override
  String get holidayPlanEditorHandovers => 'Passages';

  @override
  String get holidayPlanEditorHandoverTitle => 'Passage';

  @override
  String get holidayPlanEditorHandoverDate => 'Date du passage';

  @override
  String get holidayPlanEditorHandoverTime => 'Heure du passage';

  @override
  String get holidayPlanEditorUsualTime => 'Heure habituelle de la famille';

  @override
  String holidayPlanEditorDirection(String from, String to) {
    return '$from → $to';
  }

  @override
  String get holidayPlanEditorRemove => 'Retirer ce passage';

  @override
  String get holidayPlanEditorAdd => 'Ajouter un passage';

  @override
  String get holidayPlanEditorNoFreeDate =>
      'Chaque jour de la période porte déjà un passage.';

  @override
  String get holidayPlanEditorDuplicate =>
      'Un passage existe déjà à cette date.';

  @override
  String holidayPlanEditorChange(
    String start,
    String end,
    String to,
    String from,
  ) {
    return '$start → $end : chez $to au lieu de $from';
  }

  @override
  String holidayPlanEditorChangeDay(String start, String to, String from) {
    return '$start : chez $to au lieu de $from';
  }

  @override
  String get holidayPlanEditorNoChange => 'Identique au planning actuel.';

  @override
  String holidayPlanEditorConflict(String label, String start, String end) {
    return 'Conflit avec « $label » : du $start au $end, les enfants sont chez l\'autre parent.';
  }

  @override
  String get holidayPlanEditorApplyDirect => 'Appliquer sans proposition';

  @override
  String holidayPlanEditorApplyConfirm(String label) {
    return 'Appliquer ce planning pour $label ? Le calendrier de la période sera recalculé.';
  }

  @override
  String get holidayPlanEditorApplied =>
      'Planning appliqué — le calendrier de la période est recalculé.';

  @override
  String holidayPlanEditorDayLabel(String date, String name) {
    return '$date · chez $name';
  }

  @override
  String get holidayConstraintTitle => 'Contraintes à prendre en compte';

  @override
  String get holidayConstraintIntro =>
      'Un camp, un mariage, un séjour : notez-les ici pour les avoir sous les yeux en planifiant. Une contrainte ne modifie pas la garde.';

  @override
  String get holidayConstraintEmpty =>
      'Aucune contrainte notée pour cette période.';

  @override
  String get holidayConstraintWholeFamily => 'Toute la famille';

  @override
  String get holidayConstraintKindStay => 'Séjour ou camp';

  @override
  String get holidayConstraintKindEvent => 'Événement';

  @override
  String get holidayConstraintKindOther => 'Autre';

  @override
  String holidayConstraintNeedsCustody(String name) {
    return '$name souhaite avoir les enfants à ces dates';
  }

  @override
  String get holidayConstraintNeedsCustodyFormer =>
      'Garde souhaitée à ces dates';

  @override
  String get holidayConstraintAddTitle => 'Noter une contrainte';

  @override
  String get holidayConstraintLabel => 'Libellé';

  @override
  String get holidayConstraintLabelHint => 'Mariage, camp d\'été…';

  @override
  String get holidayConstraintKindLabel => 'Nature';

  @override
  String get holidayConstraintWho => 'Concerne';

  @override
  String get holidayConstraintStart => 'Du';

  @override
  String get holidayConstraintEnd => 'Au';

  @override
  String get holidayConstraintNeedsCustodyLabel =>
      'Je souhaite avoir les enfants à ces dates';

  @override
  String get holidayConstraintHealthWarning =>
      'Ne saisissez aucune information de santé (allergies, traitements, diagnostics…).';

  @override
  String get holidayConstraintAdd => 'Ajouter la contrainte';

  @override
  String holidayConstraintRemove(String label) {
    return 'Retirer la contrainte « $label »';
  }

  @override
  String get holidayConstraintRemoveTitle => 'Retirer cette contrainte ?';

  @override
  String get holidayConstraintRemoveConfirm =>
      'Elle disparaîtra pour les deux parents.';

  @override
  String get holidayConstraintRemoveAction => 'Retirer';

  @override
  String get holidayConstraintAdded => 'Contrainte ajoutée.';

  @override
  String get holidayConstraintRemoved => 'Contrainte retirée.';

  @override
  String get holidayConstraintLabelRequired =>
      'Donnez un libellé à la contrainte.';
}
