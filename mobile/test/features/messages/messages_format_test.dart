import 'package:coparentplanner/api/generated/exports.dart' as api;
import 'package:coparentplanner/features/messages/presentation/messages_format.dart';
import 'package:coparentplanner/l10n/app_localizations.dart';
import 'package:coparentplanner/l10n/app_localizations_fr.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Formats de l'écran Messages (refonte §9) : « maintenant » est toujours passé en argument, aucun
/// test ne dépend de la date du jour.
void main() {
  final AppL10n l = AppL10nFr();
  final now = DateTime(2026, 12, 12, 9, 30);

  setUpAll(() => initializeDateFormatting('fr'));

  test('intercalaires relatifs, puis jour en toutes lettres', () {
    expect(dayLabel(l, DateTime(2026, 12, 12, 0, 5), now), "Aujourd'hui");
    expect(dayLabel(l, DateTime(2026, 12, 11, 23, 59), now), 'Hier');
    expect(dayLabel(l, DateTime(2026, 12, 9, 8), now), 'mercredi 9 décembre');
  });

  test("heure seule le jour de l'intercalaire, date et heure sinon", () {
    final day = DateTime(2026, 12, 12);
    expect(memoStamp(l, DateTime(2026, 12, 12, 0, 13), day), '00:13');
    expect(memoStamp(l, DateTime(2026, 12, 10, 21, 11), day), '10 déc. 21:11');
  });

  test(
    'compte à rebours : jours, mois, aujourd\'hui ; rien une fois passé',
    () {
      expect(relativeFuture(l, DateTime(2026, 12, 13), now), 'demain');
      expect(relativeFuture(l, DateTime(2026, 12, 17), now), 'dans 5 jours');
      expect(relativeFuture(l, DateTime(2027, 4, 12), now), 'dans 4 mois');
      expect(relativeFuture(l, DateTime(2027, 1, 11), now), 'dans 30 jours');
      expect(relativeFuture(l, DateTime(2026, 12, 12), now), "Aujourd'hui");
      expect(relativeFuture(l, DateTime(2026, 12, 10), now), isNull);
    },
  );

  test(
    'ligne d\'état résolue depuis la clé serveur, jamais affichée brute',
    () {
      api.Exchange t(String? key, [Map<String, String>? params]) =>
          api.Exchange(id: 't', stateKey: key, stateParams: params);

      expect(topicStateLine(l, t('awaiting_me')), 'Votre réponse est attendue');
      expect(
        topicStateLine(l, t('awaiting_other', {'name': 'Marc'})),
        'En attente de Marc',
      );
      expect(
        topicStateLine(l, t('assigned_to', {'name': 'Marc'})),
        'Pris en charge par Marc',
      );
      expect(topicStateLine(l, t('unassigned')), "Personne n'est désigné");
      expect(
        topicStateLine(l, t('options_no_choice', {'count': '3'})),
        '3 options · aucun choix',
      );
      expect(topicStateLine(l, t('messages', {'count': '0'})), 'Aucun message');
      expect(topicStateLine(l, t('une_cle_future')), isNull);
      expect(topicStateLine(l, t(null)), isNull);
    },
  );

  test('regroupement par jour dans l\'ordre reçu', () {
    final groups = groupByDay(const [
      api.Exchange(id: 'a', lastActivityAt: '2026-12-12T08:00:00+01:00'),
      api.Exchange(id: 'b', lastActivityAt: '2026-12-12T07:00:00+01:00'),
      api.Exchange(id: 'c', lastActivityAt: '2026-12-10T20:00:00+01:00'),
    ]);
    expect(groups.map((g) => g.memos.map((m) => m.id).toList()), [
      ['a', 'b'],
      ['c'],
    ]);
  });

  test('réglés récemment : clos depuis moins de 30 jours seulement', () {
    final settled = recentlySettled(const [
      api.Exchange(
        id: 'open',
        status: 'open',
        lastActivityAt: '2026-12-11T10:00:00+01:00',
      ),
      api.Exchange(
        id: 'done',
        status: 'done',
        lastActivityAt: '2026-12-01T10:00:00+01:00',
      ),
      api.Exchange(
        id: 'old',
        status: 'decided',
        lastActivityAt: '2026-10-01T10:00:00+02:00',
      ),
    ], now);
    expect(settled.map((t) => t.id), ['done']);
  });

  test('libellés de type et d\'horizon', () {
    expect(topicTypeLabel(l, 'todo'), 'À faire');
    expect(topicTypeLabel(l, 'appointment'), 'Rendez-vous');
    expect(topicTypeLabel(l, null), 'À discuter');
    expect(horizonOrder.map((h) => horizonLabel(l, h)), [
      'En retard',
      'Cette semaine',
      "D'ici 3 mois",
      'Plus tard',
      'Sans date',
    ]);
  });
}
