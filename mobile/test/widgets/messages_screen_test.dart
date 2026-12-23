import 'package:coparentplanner/api/generated/exports.dart' as api;
import 'package:coparentplanner/core/session/session_scope.dart';
import 'package:coparentplanner/core/sync/outbox_queued_exception.dart';
import 'package:coparentplanner/features/children/data/children_repository.dart';
import 'package:coparentplanner/features/family/application/family_context.dart';
import 'package:coparentplanner/features/members/data/members_repository.dart';
import 'package:coparentplanner/features/messages/application/exchanges_realtime.dart';
import 'package:coparentplanner/features/messages/data/exchanges_repository.dart';
import 'package:coparentplanner/features/messages/presentation/exchange_detail_screen.dart';
import 'package:coparentplanner/features/messages/presentation/messages_screen.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/pump.dart';

class _Family extends FamilyContextController {
  @override
  FamilyContext build() => const FamilyContext(
    familyId: 'f1',
    familyName: 'Famille Test',
    type: 'separated',
  );
}

const _claire = api.Member(
  id: 'm-claire',
  role: 'parent',
  fullName: 'Claire',
  self: true,
);
const _marc = api.Member(id: 'm-marc', role: 'parent', fullName: 'Marc');

String _iso(DateTime d) => d.toUtc().toIso8601String();

/// Écran Messages (refonte §9, §12 « Mobile ») : segment, cartes de mot et de sujet, composeur,
/// rôle enfant.
void main() {
  late MockExchangesRepository repo;
  late MockMembersRepository members;
  late MockChildrenRepository children;
  final now = DateTime.now();

  setUpAll(registerMessagesFallbacks);

  setUp(() {
    repo = MockExchangesRepository();
    members = MockMembersRepository();
    children = MockChildrenRepository();
    when(() => members.listMembers('f1'))
        .thenAnswer((_) async => [_claire, _marc]);
    when(() => children.listChildren('u', 'f1')).thenAnswer(
      (_) async => const [api.Child(id: 'c-jules', firstName: 'Jules')],
    );
    when(() => repo.markRead(any())).thenAnswer((_) async {});
    when(() => repo.attention(any())).thenAnswer((_) async => 0);
    when(() => repo.list(any(), any())).thenAnswer((_) async => const []);
    when(
      () => repo.memos(
        any(),
        any(),
        archived: any(named: 'archived'),
        me: any(named: 'me'),
      ),
    ).thenAnswer((_) async => const []);
  });

  List<Override> overrides() => [
    exchangesRepositoryProvider.overrideWithValue(repo),
    membersRepositoryProvider.overrideWithValue(members),
    childrenRepositoryProvider.overrideWithValue(children),
    currentUserIdProvider.overrideWithValue('u'),
    familyContextProvider.overrideWith(_Family.new),
    exchangesListSignalProvider.overrideWith((ref) => const Stream.empty()),
    memosSignalProvider.overrideWith((ref, watch) => const Stream.empty()),
    exchangeDetailSignalProvider.overrideWith(
      (ref, id) => const Stream.empty(),
    ),
  ];

  api.Exchange memo({
    String id = 'memo-1',
    String author = 'm-marc',
    int unreadReplyCount = 0,
    bool hasUnread = false,
    bool canAcknowledge = true,
    List<api.MessageView> replies = const [],
    List<api.AcknowledgementView>? acked,
  }) => api.Exchange(
    id: id,
    nature: 'memo',
    body: 'Clémence privée de téléphone ce week-end.',
    authorMembershipId: author,
    authorName: author == 'm-marc' ? 'Marc' : 'Claire',
    childName: 'Clémence',
    status: 'open',
    createdAt: _iso(now),
    lastActivityAt: _iso(now),
    hasUnread: hasUnread,
    canAcknowledge: canAcknowledge,
    unreadReplyCount: unreadReplyCount,
    messages: replies,
    acknowledgedBy: acked,
  );

  Future<void> pump(WidgetTester tester) async {
    await pumpScreen(tester, const MessagesScreen(), overrides: overrides());
    await tester.pumpAndSettle();
  }

  testWidgets(
    'flux vide : segment, intercalaire absent, composeur adressé à Marc',
    (tester) async {
      await pump(tester);

      expect(find.byKey(const ValueKey('messages-segment')), findsOneWidget);
      expect(find.text('Au quotidien'), findsOneWidget);
      expect(find.text('À suivre · 0'), findsOneWidget);
      expect(find.text('Aucun mot pour le moment.'), findsOneWidget);
      expect(find.text('Un mot pour Marc…'), findsOneWidget);
    },
  );

  testWidgets('une réponse non lue déplie le fil ; sinon il reste replié', (
    tester,
  ) async {
    when(
      () => repo.memos(
        any(),
        any(),
        archived: any(named: 'archived'),
        me: any(named: 'me'),
      ),
    ).thenAnswer(
      (_) async => [
        memo(
          unreadReplyCount: 1,
          hasUnread: true,
          replies: const [
            api.MessageView(
              id: 'r1',
              authorName: 'Marc',
              authorMembershipId: 'm-marc',
              text: 'Tu prolonges ?',
            ),
          ],
        ),
        memo(id: 'memo-2', author: 'm-claire', canAcknowledge: false),
      ],
    );
    await pump(tester);

    expect(find.text("Aujourd'hui".toUpperCase()), findsOneWidget);
    expect(find.text('1 réponse · dernière de Marc'), findsOneWidget);
    expect(
      find.text('Tu prolonges ?'),
      findsOneWidget,
      reason: 'déplié d\'office',
    );
    expect(find.byKey(const ValueKey('memo-new')), findsOneWidget);
    // Son propre mot : replié sur « Répondre », sans « Bien noté » à donner.
    expect(find.text('Répondre'), findsOneWidget);
    expect(find.byKey(const ValueKey('memo-ack-memo-2')), findsNothing);
    // X5 : affiché non lu ⇒ marqué lu, une fois, par un appel silencieux.
    verify(() => repo.markRead('memo-1')).called(1);
  });

  testWidgets('« Bien noté » part au serveur ; l\'auteur voit qui l\'a dit', (
    tester,
  ) async {
    when(
      () => repo.memos(
        any(),
        any(),
        archived: any(named: 'archived'),
        me: any(named: 'me'),
      ),
    ).thenAnswer(
      (_) async => [
        memo(),
        memo(
          id: 'memo-2',
          author: 'm-claire',
          canAcknowledge: false,
          acked: const [
            api.AcknowledgementView(membershipId: 'm-marc', name: 'Marc'),
          ],
        ),
      ],
    );
    when(() => repo.acknowledge('u', 'f1', 'memo-1')).thenAnswer((_) async {});
    await pump(tester);

    expect(find.text('Bien noté par Marc'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('memo-ack-memo-1')));
    await tester.pumpAndSettle();
    verify(() => repo.acknowledge('u', 'f1', 'memo-1')).called(1);
  });

  testWidgets('écrire un mot hors ligne : mis en file, champ vidé, on le dit', (
    tester,
  ) async {
    when(
      () => repo.createMemo(
        'u',
        'f1',
        body: any(named: 'body'),
        childId: any(named: 'childId'),
      ),
    ).thenThrow(const OutboxQueuedException());
    await pump(tester);

    await tester.tap(find.text('Jules'));
    await tester.enterText(
      find.byKey(const ValueKey('composer-field')),
      'Sac de piscine.',
    );
    await tester.tap(find.byKey(const ValueKey('composer-send')));
    await tester.pumpAndSettle();

    verify(
      () => repo.createMemo(
        'u',
        'f1',
        body: 'Sac de piscine.',
        childId: 'c-jules',
      ),
    ).called(1);
    expect(find.text('Enregistré — en attente de synchro'), findsOneWidget);
    expect(find.text('Sac de piscine.'), findsNothing);
  });

  testWidgets('« À suivre » : sujets rangés par horizon, détail au tap', (
    tester,
  ) async {
    when(() => repo.list(any(), any())).thenAnswer(
      (_) async => [
        api.Exchange(
          id: 't-late',
          type: 'discussion',
          title: 'Choisir le centre aéré',
          status: 'open',
          horizon: 'overdue',
          deadline: '2026-12-10',
          stateKey: 'messages',
          stateParams: const {'count': '0'},
          lastActivityAt: _iso(now),
        ),
        api.Exchange(
          id: 't-later',
          type: 'todo',
          title: 'Renouveler le passeport',
          status: 'open',
          horizon: 'undated',
          stateKey: 'assigned_to',
          stateParams: const {'name': 'Marc'},
          lastActivityAt: _iso(now),
        ),
        api.Exchange(
          id: 't-done',
          type: 'todo',
          title: 'Inscription au judo',
          status: 'done',
          lastActivityAt: _iso(now),
        ),
      ],
    );
    when(() => repo.detail('t-late')).thenAnswer(
      (_) async => const api.Exchange(
        id: 't-late',
        nature: 'topic',
        type: 'discussion',
        title: 'Choisir le centre aéré',
        status: 'open',
      ),
    );
    await pump(tester);

    // Le bandeau du prochain sujet (en retard) mène à « À suivre ».
    expect(find.byKey(const ValueKey('messages-next-topic')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('messages-next-topic')));
    await tester.pumpAndSettle();

    expect(find.text('À suivre · 2'), findsOneWidget);
    expect(find.byKey(const ValueKey('horizon-overdue')), findsOneWidget);
    expect(find.byKey(const ValueKey('horizon-undated')), findsOneWidget);
    expect(find.byKey(const ValueKey('horizon-this_week')), findsNothing);
    expect(find.text('Aucun message'), findsOneWidget);
    expect(find.text('Pris en charge par Marc'), findsOneWidget);
    expect(find.text('Réglés récemment (1)'), findsOneWidget);
    expect(find.text('Inscription au judo'), findsNothing, reason: 'replié');
    expect(find.bySemanticsLabel(RegExp('Sans date')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('topic-card-t-late')));
    await tester.pumpAndSettle();
    expect(find.byType(ExchangeDetailScreen), findsOneWidget);
  });

  testWidgets('rôle enfant : ni segment, ni mots, ni composeur (M-3)', (
    tester,
  ) async {
    when(() => members.listMembers('f1')).thenAnswer(
      (_) async => const [
        api.Member(id: 'm-leo', role: 'child', fullName: 'Léo', self: true),
        _marc,
      ],
    );
    await pump(tester);

    expect(find.byKey(const ValueKey('messages-segment')), findsNothing);
    expect(find.byKey(const ValueKey('composer-field')), findsNothing);
    expect(find.byKey(const ValueKey('messages-new-topic')), findsOneWidget);
  });

  testWidgets(
    '« Suivre jusqu\'à une date » : la feuille cite le mot et le promeut',
    (tester) async {
      when(
        () => repo.memos(
          any(),
          any(),
          archived: any(named: 'archived'),
          me: any(named: 'me'),
        ),
      ).thenAnswer((_) async => [memo()]);
      when(() => repo.promote('memo-1', any()))
          .thenAnswer((_) async => const api.Exchange(id: 'memo-1'));
      await pump(tester);

      await tester.tap(find.byKey(const ValueKey('memo-menu-memo-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('memo-menu-follow')));
      await tester.pumpAndSettle();

      expect(find.text('Suivre ce mot jusqu\'à une date'), findsOneWidget);
      expect(find.byKey(const ValueKey('topic-sheet-quote')), findsOneWidget);
      final submit = find.byKey(const ValueKey('topic-sheet-submit'));
      expect(
        tester.widget<FilledButton>(submit).onPressed,
        isNull,
        reason: 'titre requis',
      );

      await tester.enterText(
        find.byKey(const ValueKey('topic-sheet-title')),
        'Téléphone de Clémence',
      );
      await tester.pump();
      await tester.tap(submit);
      await tester.pumpAndSettle();

      final draft =
          verify(() => repo.promote('memo-1', captureAny())).captured.single
              as TopicDraft;
      expect(draft.title, 'Téléphone de Clémence');
      expect(draft.type, 'discussion');
      expect(find.text('Le mot est passé à suivre.'), findsOneWidget);
    },
  );

  testWidgets(
    'nouveau sujet : une décision exige deux options, transmises dans l\'ordre',
    (tester) async {
      when(
        () => repo.create(
          any(),
          type: any(named: 'type'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          childId: any(named: 'childId'),
          deadline: any(named: 'deadline'),
          concernedStart: any(named: 'concernedStart'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => const api.Exchange(id: 't-new'));
      await pump(tester);

      await tester.tap(find.text('À suivre · 0'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('messages-new-topic')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('topic-sheet-title')),
        'Colonie',
      );
      await tester.tap(find.byKey(const ValueKey('topic-sheet-type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('À décider').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('topic-sheet-option-0')),
        'Montagne',
      );
      await tester.pump();
      final submit = find.byKey(const ValueKey('topic-sheet-submit'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('topic-sheet-option-1')),
        'Mer',
      );
      await tester.pump();
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      final options =
          verify(
                () => repo.create(
                  'f1',
                  type: 'decision',
                  title: 'Colonie',
                  body: any(named: 'body'),
                  childId: any(named: 'childId'),
                  deadline: any(named: 'deadline'),
                  concernedStart: any(named: 'concernedStart'),
                  options: captureAny(named: 'options'),
                ),
              ).captured.single
              as List<({String label, String? sub})>;
      expect(options.map((o) => o.label), ['Montagne', 'Mer']);
    },
  );
}
