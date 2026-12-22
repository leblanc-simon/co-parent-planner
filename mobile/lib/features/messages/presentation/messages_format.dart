import '../../../api/generated/exports.dart' as api;
import '../../../core/util/civil_date.dart';
import '../../../core/util/date_labels.dart';
import '../../../l10n/app_localizations.dart';

/// Formats de l'écran Messages (refonte §9) : purs, sans horloge cachée — « aujourd'hui » est
/// toujours passé par l'appelant, ce qui les rend testables sans date en dur.

/// Libellé d'une date `YYYY-MM-DD` du contrat, dans la locale de l'écran ; vide si inexploitable.
String exchangeDate(String locale, String? isoDate) {
  if (isoDate == null || isoDate.length < 10) return '';
  final iso = isoDate.substring(0, 10);

  return CivilDate.of(iso) == null
      ? ''
      : DateLabels.isoDayMonthYear(locale, iso);
}

/// Date « nue » au format attendu par le contrat (`Y-m-d`), sans fuseau ni heure.
String exchangeDateOnly(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Instant du contrat (ATOM) en heure locale, `null` s'il est illisible.
DateTime? localInstant(String? atom) {
  if (atom == null || atom.isEmpty) return null;

  return DateTime.tryParse(atom)?.toLocal();
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Intercalaire d'un jour du flux : « Aujourd'hui », « Hier », sinon « mercredi 9 décembre ».
String dayLabel(AppL10n l, DateTime day, DateTime now) {
  final diff = _day(now).difference(_day(day)).inDays;
  if (diff == 0) return l.messagesToday;
  if (diff == 1) return l.messagesYesterday;

  return DateLabels.dayOfMonth(l.localeName, day);
}

/// Mots regroupés par jour d'activité, dans l'ordre reçu (le plus récent d'abord).
List<({DateTime day, List<api.Exchange> memos})> groupByDay(
  List<api.Exchange> memos,
) {
  final groups = <({DateTime day, List<api.Exchange> memos})>[];
  for (final memo in memos) {
    final at =
        localInstant(memo.lastActivityAt) ?? localInstant(memo.createdAt);
    final day = at == null ? DateTime(0) : _day(at);
    if (groups.isNotEmpty && groups.last.day == day) {
      groups.last.memos.add(memo);
    } else {
      groups.add((day: day, memos: [memo]));
    }
  }

  return groups;
}

/// Heure d'un mot : seule si le mot date du jour de son intercalaire, sinon précédée de la date —
/// une heure seule sous « Aujourd'hui » pour un mot d'avant-hier induirait en erreur.
String memoStamp(AppL10n l, DateTime at, DateTime separatorDay) {
  final hm =
      '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';

  return _day(at) == _day(separatorDay)
      ? hm
      : '${DateLabels.dayMonth(l.localeName, at)} $hm';
}

/// Ordre d'affichage des horizons de « À suivre » (§3.2).
const horizonOrder = [
  'overdue',
  'this_week',
  'next_3_months',
  'later',
  'undated',
];

String horizonLabel(AppL10n l, String horizon) => switch (horizon) {
  'overdue' => l.messagesHorizonOverdue,
  'this_week' => l.messagesHorizonThisWeek,
  'next_3_months' => l.messagesHorizonNext3Months,
  'later' => l.messagesHorizonLater,
  _ => l.messagesHorizonUndated,
};

String topicTypeLabel(AppL10n l, String? type) => switch (type) {
  'decision' => l.messagesTypeDecision,
  'todo' => l.messagesTypeTodo,
  'appointment' => l.messagesTypeAppointment,
  _ => l.messagesTypeDiscussion,
};

/// Ligne « où on en est » d'un sujet ouvert, résolue depuis la clé du serveur — jamais affichée
/// brute (i18n) ; une clé inconnue d'une version plus récente du serveur se tait.
String? topicStateLine(AppL10n l, api.Exchange topic) {
  final params = topic.stateParams ?? const <String, String>{};
  String name() => params['name'] ?? '';
  int count() => int.tryParse(params['count'] ?? '') ?? 0;

  return switch (topic.stateKey) {
    'awaiting_me' => l.messagesStateAwaitingMe,
    'awaiting_other' => l.messagesStateAwaitingOther(name()),
    'assigned_to' => l.messagesStateAssignedTo(name()),
    'unassigned' => l.messagesStateUnassigned,
    'options_no_choice' => l.messagesStateOptionsNoChoice(count()),
    'messages' => l.messagesStateMessages(count()),
    _ => null,
  };
}

/// Date repère d'un sujet : la date concernée, à défaut l'échéance.
String? topicAnchorDate(api.Exchange topic) =>
    topic.concernedStart ?? topic.deadline;

/// Compte à rebours d'une date (« demain », « dans 5 jours », « dans 4 mois », « Aujourd'hui »),
/// `null` si elle est passée.
String? relativeFuture(AppL10n l, DateTime date, DateTime now) {
  final today = _day(now);
  final target = _day(date);
  final days = target.difference(today).inDays;
  if (days < 0) return null;
  if (days == 0) return l.messagesToday;
  var months = (target.year - today.year) * 12 + target.month - today.month;
  if (target.day < today.day) months--;

  return months >= 1 ? l.messagesInMonths(months) : l.messagesInDays(days);
}

/// Sujets réglés récemment (fait ou décidé, activité de moins de 30 jours).
List<api.Exchange> recentlySettled(List<api.Exchange> topics, DateTime now) =>
    topics.where((t) {
      if (t.status == 'open') return false;
      final at = localInstant(t.lastActivityAt) ?? localInstant(t.createdAt);

      return at != null && now.difference(at).inDays < 30;
    }).toList();
