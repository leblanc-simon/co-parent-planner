import 'package:coparentplanner/core/session/session_scope.dart';
import 'package:coparentplanner/core/theme/app_colors.dart';
import 'package:coparentplanner/core/sync/read_cache.dart';
import 'package:coparentplanner/api/generated/exports.dart' as api;
import 'package:coparentplanner/features/agenda/data/agenda_repository.dart';
import 'package:coparentplanner/features/messages/application/exchanges_realtime.dart';
import 'package:coparentplanner/features/messages/data/exchanges_repository.dart';
import 'package:coparentplanner/features/auth/application/auth_controller.dart';
import 'package:coparentplanner/features/auth/application/auth_state.dart';
import 'package:coparentplanner/features/custody/application/current_custody.dart';
import 'package:coparentplanner/features/family/application/family_context.dart';
import 'package:coparentplanner/features/members/data/members_repository.dart';
import 'package:coparentplanner/features/home/shell/home_tab.dart';
import 'package:coparentplanner/features/home/shell/settings_tab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/pump.dart';

const _user = UserProfile(
  id: 'u1',
  email: 'alice@b.fr',
  emailVerified: true,
  status: 'active',
  fullName: 'Alice',
);

class _AuthStub extends AuthController {
  _AuthStub(this._state);
  final AuthState _state;
  @override
  AuthState build() => _state;
}

class _FamilyStub extends FamilyContextController {
  _FamilyStub(this._family);
  final FamilyContext? _family;
  @override
  FamilyContext? build() => _family;
}

List<Override> _overrides(
  AuthState auth,
  FamilyContext? family, {
  List<api.Event> events = const [],
  int attention = 0,
  List<api.Exchange> topics = const [],
  List<api.Exchange> memos = const [],
  CurrentCustody? custody,
}) => [
  authControllerProvider.overrideWith(() => _AuthStub(auth)),
  currentUserIdProvider.overrideWithValue('u-test'),
  familyContextProvider.overrideWith(() => _FamilyStub(family)),
  // Neutralise les appels réseau de l'agenda : la liste mensuelle (mini-semaine,
  // pastilles) et la fenêtre dédiée du bloc « À venir » (constats C38/C45).
  familyEventsProvider.overrideWith(
    (ref) => CachedResult<api.Event>.fresh(events),
  ),
  upcomingEventsProvider.overrideWith((ref) => events),
  // Neutralise l'appel réseau de la carte Messages (badge « ce qui m'attend »).
  messagesAttentionProvider.overrideWith((ref) => attention),
  // Encart « À suivre » : sujets fournis, sans abonnement temps réel.
  familyExchangesProvider.overrideWith((ref) => topics),
  exchangesListSignalProvider.overrideWith((ref) => const Stream.empty()),
  // Encart « Mots à noter ».
  pendingMemosProvider.overrideWith((ref) => memos),
  memosSignalProvider.overrideWith((ref, watch) => const Stream.empty()),
  familyMembersProvider.overrideWith((ref) => const <api.Member>[]),
  // Garde du jour de la carte héro : `null` = inconnue, la carte reste neutre
  // (constat C59). Les cas colorés la surchargent avec une valeur.
  currentCustodyProvider.overrideWith((ref) => custody),
];

void main() {
  testWidgets('HomeTab : famille separee -> encart garde en etat vide', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const HomeTab(),
      overrides: _overrides(
        const AuthAuthenticated(_user),
        const FamilyContext(
          familyId: 'f1',
          familyName: 'Maison',
          type: 'separated',
        ),
      ),
    );
    expect(find.textContaining('Bonjour'), findsOneWidget);
    // La carte Garde est une entrée de navigation vers le planning.
    expect(find.byKey(const ValueKey('home-custody-card')), findsOneWidget);
    expect(find.text('Ouvrir le planning'), findsOneWidget);
  });

  testWidgets('HomeTab : bloc « À venir » liste les prochains événements', (
    tester,
  ) async {
    final soon = DateTime.now()
        .add(const Duration(days: 2))
        .toIso8601String()
        .substring(0, 19);
    await pumpScreen(
      tester,
      const HomeTab(),
      overrides: _overrides(
        const AuthAuthenticated(_user),
        const FamilyContext(
          familyId: 'f1',
          familyName: 'Maison',
          type: 'separated',
        ),
        events: [
          api.Event(
            id: 'e1',
            title: 'Cours de tennis',
            category: 'sport',
            startsAt: '$soon+02:00',
          ),
        ],
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('home-upcoming-card')), findsOneWidget);
    expect(find.text('Cours de tennis'), findsOneWidget);
  });

  testWidgets(
    'HomeTab : carte Messages affiche le badge « ce qui m\'attend »',
    (tester) async {
      await pumpScreen(
        tester,
        const HomeTab(),
        overrides: _overrides(
          const AuthAuthenticated(_user),
          const FamilyContext(
            familyId: 'f1',
            familyName: 'Maison',
            type: 'separated',
          ),
          attention: 2,
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('home-exchanges-card')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('home-exchanges-badge')),
        findsOneWidget,
      );
      expect(find.text('2'), findsOneWidget);
      expect(find.text('2 choses vous attendent'), findsOneWidget);
    },
  );

  group('carte héro « Garde de la semaine » (C59)', () {
    // Le liseré était figé sur `accent`, la couleur du parent A du §8, et le corps
    // répétait « Ouvrir le planning » : le parent B lisait, toute la semaine où il
    // avait les enfants, un signal chromatique désignant l'autre parent.
    const separated = FamilyContext(
      familyId: 'f1',
      familyName: 'Maison',
      type: 'separated',
    );

    Color stripeColor(WidgetTester tester) {
      final container = tester.widget<Container>(
        find.byKey(const ValueKey('home-custody-stripe')),
      );

      return container.color!;
    }

    testWidgets('semaine du parent B : liseré teal et phrase nommée', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const HomeTab(),
        overrides: _overrides(
          const AuthAuthenticated(_user),
          separated,
          custody: const CurrentCustody(
            slot: 'B',
            parentName: 'Marc Durand',
            isSelf: false,
            handoverDate: '2026-06-28',
            handoverName: 'Alice',
            handoverTime: '19:00',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(stripeColor(tester), AppColors.positive);
      expect(
        find.text('Les enfants sont chez Marc Durand cette semaine.'),
        findsOneWidget,
      );
      // US-CUST-6 : la carte dit aussi quand ils changent de foyer.
      expect(
        find.textContaining('Retour chez Alice le dimanche 28 juin à 19:00'),
        findsOneWidget,
      );
    });

    testWidgets(
      'semaine du membre courant : liseré terracotta et « avec vous »',
      (tester) async {
        await pumpScreen(
          tester,
          const HomeTab(),
          overrides: _overrides(
            const AuthAuthenticated(_user),
            separated,
            custody: const CurrentCustody(
              slot: 'A',
              parentName: 'Alice',
              isSelf: true,
              handoverDate: null,
              handoverName: null,
              handoverTime: null,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(stripeColor(tester), AppColors.accent);
        expect(
          find.text('Les enfants sont avec vous cette semaine.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('garde inconnue : liseré neutre, aucune couleur de parent', (
      tester,
    ) async {
      // Chargement, hors-ligne, ou jour hors de l'horizon généré : mieux vaut ne
      // rien dire que d'arborer la couleur d'un parent au hasard.
      await pumpScreen(
        tester,
        const HomeTab(),
        overrides: _overrides(const AuthAuthenticated(_user), separated),
      );
      await tester.pumpAndSettle();

      expect(stripeColor(tester), AppColors.border);
      expect(find.text('Ouvrir le planning'), findsOneWidget);
    });
  });

  testWidgets('HomeTab : famille unie -> « toute la famille reunie »', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const HomeTab(),
      overrides: _overrides(
        const AuthAuthenticated(_user),
        const FamilyContext(
          familyId: 'f1',
          familyName: 'Maison',
          type: 'intact',
        ),
      ),
    );
    expect(find.text('Toute la famille réunie.'), findsOneWidget);
  });

  testWidgets('SettingsTab : affiche famille active + bouton de deconnexion', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const SettingsTab(),
      overrides: _overrides(
        const AuthAuthenticated(_user),
        const FamilyContext(
          familyId: 'f1',
          familyName: 'Maison',
          type: 'separated',
        ),
      ),
    );
    expect(find.text('Maison'), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-logout')), findsOneWidget);
  });

  // ---- Régressions de la revue mobile 2026-08 (étape 6) ----

  testWidgets(
    'À venir : un événement de nuit garde son jour civil famille (C20/C36)',
    (tester) async {
      await pumpScreen(
        tester,
        const HomeTab(),
        overrides: _overrides(
          const AuthAuthenticated(_user),
          const FamilyContext(
            familyId: 'f1',
            familyName: 'Maison',
            type: 'separated',
          ),
          // Mercredi 1er juillet 2026, 00:30, fuseau famille UTC+2.
          // `DateTime.parse` donne 2026-06-30T22:30Z : la tuile affichait
          // « MAR 30 » juste à côté de l'heure « 00:30 ».
          events: const [
            api.Event(
              id: 'e1',
              title: 'Départ en colonie',
              category: 'autre',
              startsAt: '2026-07-01T00:30:00+02:00',
              wholeFamily: true,
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('MER.'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('00:30'), findsOneWidget);
      expect(find.text('MAR.'), findsNothing);
      expect(find.text('30'), findsNothing);
    },
  );

  testWidgets(
    'À venir : un événement journée entière ne recule pas d\'un jour (C36)',
    (tester) async {
      await pumpScreen(
        tester,
        const HomeTab(),
        overrides: _overrides(
          const AuthAuthenticated(_user),
          const FamilyContext(
            familyId: 'f1',
            familyName: 'Maison',
            type: 'separated',
          ),
          // Les journées entières sont sérialisées au début du jour local, donc
          // T00:00:00+02:00 : TOUTES reculaient d'un jour sous Europe/Paris.
          events: const [
            api.Event(
              id: 'e1',
              title: 'Vacances',
              category: 'autre',
              startsAt: '2026-06-23T00:00:00+02:00',
              allDay: true,
              wholeFamily: true,
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('MAR.'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
    },
  );

  // ---- Refonte messagerie, étape 5 : encart « À suivre » ----

  const separated = FamilyContext(
    familyId: 'f1',
    familyName: 'Maison',
    type: 'separated',
  );

  testWidgets('À suivre : les 3 prochains sujets ouverts, sous leur horizon', (
    tester,
  ) async {
    api.Exchange topic(String id, String title, String horizon) => api.Exchange(
      id: id,
      nature: 'topic',
      type: 'todo',
      title: title,
      status: 'open',
      horizon: horizon,
    );
    await pumpScreen(
      tester,
      const HomeTab(),
      size: const Size(400, 2000),
      overrides: _overrides(
        const AuthAuthenticated(_user),
        separated,
        topics: [
          const api.Exchange(
            id: 't0',
            title: 'Inscription au judo',
            status: 'done',
          ),
          topic('t1', 'Choisir le centre aéré', 'overdue'),
          topic('t2', 'Rendez-vous orthodontiste', 'this_week'),
          topic('t3', 'Photo de classe', 'this_week'),
          topic('t4', 'Renouveler le passeport', 'undated'),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('À SUIVRE'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-horizon-overdue')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-horizon-this_week')),
      findsOneWidget,
    );
    expect(find.text('Choisir le centre aéré'), findsOneWidget);
    expect(find.text('Photo de classe'), findsOneWidget);
    expect(find.text('Renouveler le passeport'), findsNothing, reason: '3 max');
    expect(find.text('Inscription au judo'), findsNothing, reason: 'réglé');
    expect(find.byKey(const ValueKey('home-topics-all')), findsOneWidget);
  });

  testWidgets('À suivre : rien d\'ouvert -> état vide', (tester) async {
    await pumpScreen(
      tester,
      const HomeTab(),
      size: const Size(400, 2000),
      overrides: _overrides(const AuthAuthenticated(_user), separated),
    );
    await tester.pump();

    expect(find.text('Rien à suivre pour le moment.'), findsOneWidget);
  });

  testWidgets('Mots à noter : entre « À suivre » et les notes, « Bien noté »', (
    tester,
  ) async {
    final repo = MockExchangesRepository();
    when(() => repo.acknowledge(any(), any(), any())).thenAnswer((_) async {});
    await pumpScreen(
      tester,
      const HomeTab(),
      size: const Size(400, 2000),
      overrides: [
        ..._overrides(
          const AuthAuthenticated(_user),
          separated,
          memos: [
            const api.Exchange(
              id: 'm1',
              nature: 'memo',
              body: 'Le doudou est resté chez moi.',
              authorName: 'Marc',
              canAcknowledge: true,
            ),
          ],
        ),
        exchangesRepositoryProvider.overrideWithValue(repo),
      ],
    );
    await tester.pump();

    double top(Finder f) => tester.getTopLeft(f).dy;
    final block = find.text('MOTS À NOTER');
    expect(block, findsOneWidget);
    expect(find.text('Le doudou est resté chez moi.'), findsOneWidget);
    expect(top(block), greaterThan(top(find.text('À SUIVRE'))));
    expect(top(block), lessThan(top(find.text('DERNIÈRES NOTES'))));

    await tester.tap(find.byKey(const ValueKey('home-memo-ack-m1')));
    await tester.pump();
    verify(() => repo.acknowledge('u-test', 'f1', 'm1')).called(1);
  });

  testWidgets('Mots à noter : encart absent quand tout est noté', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const HomeTab(),
      overrides: _overrides(const AuthAuthenticated(_user), separated),
    );
    await tester.pump();

    expect(find.text('MOTS À NOTER'), findsNothing);
  });
}
