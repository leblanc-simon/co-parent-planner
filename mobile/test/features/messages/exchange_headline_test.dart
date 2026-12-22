import 'package:coparentplanner/api/generated/exports.dart' as api;
import 'package:coparentplanner/features/messages/application/exchange_headline.dart';
import 'package:flutter_test/flutter_test.dart';

api.Exchange _exchange({String? title, String? body}) => api.Exchange.fromJson({
  'id': 'e1',
  'nature': title == null ? 'memo' : 'topic',
  'title': title,
  'body': body,
  'status': 'open',
  'createdAt': '2026-12-11T10:00:00+00:00',
  'lastActivityAt': '2026-12-11T10:00:00+00:00',
});

void main() {
  test('un sujet s\'intitule par son titre', () {
    expect(
      _exchange(title: 'Vacances de printemps', body: 'On inverse ?').headline,
      'Vacances de printemps',
    );
  });

  test('un mot, sans titre, s\'intitule par son texte', () {
    expect(
      _exchange(body: 'Pense aux devoirs de Jules dimanche.').headline,
      'Pense aux devoirs de Jules dimanche.',
    );
  });

  test('ni titre ni texte : chaîne vide plutôt qu\'un plantage', () {
    expect(_exchange().headline, '');
  });
}
