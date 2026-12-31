import 'package:coparentplanner/api/generated/exports.dart' as api;
import 'package:coparentplanner/core/error/api_exception.dart';
import 'package:coparentplanner/core/session/session_scope.dart';
import 'package:coparentplanner/core/sync/outbox_queued_exception.dart';
import 'package:coparentplanner/core/sync/read_cache.dart';
import 'package:coparentplanner/features/children/data/children_repository.dart';
import 'package:coparentplanner/features/custody/application/holiday_plan_spec.dart';
import 'package:coparentplanner/features/custody/data/custody_repository.dart';
import 'package:coparentplanner/features/custody/data/holiday_plan_repository.dart';
import 'package:coparentplanner/features/custody/presentation/holiday_plan_screen.dart';
import 'package:coparentplanner/features/family/application/family_context.dart';
import 'package:coparentplanner/features/members/data/members_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/pump.dart';

class _FixedFamilyContext extends FamilyContextController {
  @override
  FamilyContext build() => const FamilyContext(
    familyId: 'fam-1',
    familyName: 'Famille Test',
    type: 'separated',
  );
}

const _holiday = api.SchoolHoliday(
  id: 'h1',
  label: 'Été',
  startDate: '2026-07-06',
  endDate: '2026-07-12',
);

const _pattern = api.CustodyPattern(
  id: 'p1',
  kind: 'alternating',
  anchorDate: '2026-06-21',
  handoverWeekday: 0,
  handoverTime: '19:00',
  parentAMembershipId: 'mA',
  parentBMembershipId: 'mB',
);

Map<String, Object?> _planSpec(String date, {String? time}) => {
  'template': 'bespoke',
  'firstSlot': 'A',
  'handovers': [
    {'date': date, 'time': time},
  ],
};

api.HolidayPlan _plan({
  String state = 'to_plan',
  bool canNegotiate = true,
  Map<String, Object?>? currentPlan,
  Map<String, Object?>? discussion,
  Map<String, Object?>? draft,
}) => api.HolidayPlan.fromJson({
  'id': 'h1',
  'state': state,
  'ruleKind': currentPlan == null ? null : 'planned',
  'currentPlan': currentPlan,
  'canNegotiate': canNegotiate,
  'canPropose': canNegotiate,
  'discussion': discussion,
  'draft': draft,
});

/// Une proposition de Marc (parent B), accompagnée d'un mot : c'est à Sophie de répondre.
final _discussion = {
  'id': 'd1',
  'versions': [
    {
      'number': 1,
      'authorMembershipId': 'mB',
      'authorSlot': 'B',
      'plan': _planSpec('2026-07-09', time: '18:00'),
      'note': 'Je pars le 9 au soir.',
      'sentAt': '2026-06-20T08:00:00+00:00',
      'countA': 3,
      'countB': 4,
      'changes': [
        {
          'startDate': '2026-07-09',
          'endDate': '2026-07-12',
          'fromSlot': 'A',
          'toSlot': 'B',
        },
      ],
    },
  ],
};

api.HolidayPlanPreview _preview(
  HolidayPlanSpec spec, {
  List<String> b = const [],
}) => api.HolidayPlanPreview.fromJson({
  'id': 'h1',
  'plan': spec.toJson(),
  'currentPlan': null,
  'days': [
    for (var d = 6; d <= 12; d++)
      {
        'date': '2026-07-${d.toString().padLeft(2, '0')}',
        'slot': b.contains('2026-07-${d.toString().padLeft(2, '0')}')
            ? 'B'
            : 'A',
      },
  ],
  'blocks': <Object?>[],
  'countA': 7 - b.length,
  'countB': b.length,
  'changes': <Object?>[],
  'conflicts': <Object?>[],
});

void main() {
  late MockHolidayPlanRepository plans;
  late MockCustodyRepository custody;
  late MockMembersRepository members;

  setUpAll(() {
    registerFallbackValue(
      const HolidayPlanSpec(template: 'bespoke', firstSlot: 'A', handovers: []),
    );
  });

  void stubMembers({String custodyRight = 'edit'}) {
    when(() => members.listMembers('fam-1')).thenAnswer(
      (_) async => [
        api.Member(
          id: 'mA',
          role: 'parent',
          fullName: 'Sophie Martin',
          self: true,
          rights: {'custody': custodyRight},
        ),
        const api.Member(id: 'mB', role: 'parent', fullName: 'Marc Durand'),
      ],
    );
  }

  void stubPlan(api.HolidayPlan plan, {bool stale = false}) {
    when(() => plans.getPlan('u-test', 'fam-1', 'h1'))
        .thenAnswer((_) async => HolidayPlanView(plan: plan, stale: stale));
  }

  void stubConstraints([List<api.HolidayConstraint> items = const []]) {
    when(
      () => plans.listConstraints('u-test', 'fam-1', 'h1'),
    ).thenAnswer((_) async => CachedResult<api.HolidayConstraint>.fresh(items));
  }

  setUp(() {
    plans = MockHolidayPlanRepository();
    custody = MockCustodyRepository();
    members = MockMembersRepository();
    when(() => custody.getPattern('fam-1')).thenAnswer((_) async => _pattern);
    when(() => custody.listColors(any(), any()))
        .thenAnswer((_) async => const []);
    stubMembers();
    stubConstraints();
  });

  List<Override> overrides() => [
    holidayPlanRepositoryProvider.overrideWithValue(plans),
    custodyRepositoryProvider.overrideWithValue(custody),
    membersRepositoryProvider.overrideWithValue(members),
    familyChildrenProvider.overrideWith((ref) async => const <api.Child>[]),
    currentUserIdProvider.overrideWithValue('u-test'),
    familyContextProvider.overrideWith(_FixedFamilyContext.new),
  ];

  Future<void> open(WidgetTester tester) async {
    await pumpScreen(
      tester,
      const HolidayPlanScreen(holiday: _holiday),
      overrides: overrides(),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('une proposition reçue se lit, puis s\'accepte sur son numéro', (
    tester,
  ) async {
    stubPlan(_plan(state: 'awaiting_me', discussion: _discussion));
    when(() => plans.accept('h1', 1))
        .thenAnswer((_) async => _plan(state: 'planned'));

    await open(tester);

    expect(find.text('Votre réponse est attendue'), findsOneWidget);
    expect(find.text('Version 1'), findsOneWidget);
    expect(find.textContaining('envoyée par Marc Durand'), findsOneWidget);
    expect(find.text('Je pars le 9 au soir.'), findsOneWidget);
    expect(
      find.text('Sophie Martin 3 jours · Marc Durand 4 jours'),
      findsOneWidget,
    );
    expect(
      find.text(
        '9 juil. → 12 juil. : chez Marc Durand au lieu de Sophie Martin',
      ),
      findsOneWidget,
    );
    // Pendant une discussion, le planning en vigueur ne se modifie plus directement.
    expect(find.byKey(const ValueKey('holiday-plan-edit')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('holiday-plan-accept')));
    await tester.pumpAndSettle();
    verifyNever(() => plans.accept(any(), any()));
    await tester.tap(find.byKey(const ValueKey('holiday-plan-accept-confirm')));
    await tester.pumpAndSettle();

    verify(() => plans.accept('h1', 1)).called(1);
    expect(
      find.text(
        'Planning accepté — le calendrier de la période est recalculé.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'ma proposition en attente : je peux la corriger ou clore, pas l\'accepter',
    (tester) async {
      final mine = <String, Object?>{
        'id': 'd1',
        'versions': [
          <String, Object?>{
            ...((_discussion['versions']! as List).first as Map)
                .cast<String, Object?>(),
            'authorMembershipId': 'mA',
            'authorSlot': 'A',
          },
        ],
      };
      stubPlan(_plan(state: 'awaiting_other', discussion: mine));
      when(() => plans.close('h1')).thenAnswer((_) async => _plan());

      await open(tester);

      expect(find.text('En attente de Marc Durand'), findsOneWidget);
      expect(find.textContaining('envoyée par vous'), findsOneWidget);
      expect(find.byKey(const ValueKey('holiday-plan-accept')), findsNothing);
      expect(find.text('Corriger ma proposition'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('holiday-plan-close')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('holiday-plan-close-confirm')),
      );
      await tester.pumpAndSettle();

      verify(() => plans.close('h1')).called(1);
    },
  );

  testWidgets(
    'une version dépassée affiche le refus du serveur et relit le fil',
    (tester) async {
      stubPlan(_plan(state: 'awaiting_me', discussion: _discussion));
      when(() => plans.accept('h1', 1)).thenThrow(
        ApiException(
          statusCode: 409,
          detail: 'La proposition a changé entre-temps.',
        ),
      );

      await open(tester);
      await tester.tap(find.byKey(const ValueKey('holiday-plan-accept')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('holiday-plan-accept-confirm')),
      );
      await tester.pumpAndSettle();

      expect(find.text('La proposition a changé entre-temps.'), findsOneWidget);
      verify(() => plans.getPlan('u-test', 'fam-1', 'h1')).called(2);
    },
  );

  testWidgets('un membre en lecture seule voit le planning, sans aucun geste', (
    tester,
  ) async {
    stubMembers(custodyRight: 'view');
    stubPlan(
      _plan(
        state: 'planned',
        canNegotiate: false,
        currentPlan: _planSpec('2026-07-09', time: '18:00'),
      ),
    );
    stubConstraints(const [
      api.HolidayConstraint(
        id: 'c1',
        holidayId: 'h1',
        authorMembershipId: 'mB',
        kind: 'stay',
        label: 'Camp scout',
        startDate: '2026-07-07',
        endDate: '2026-07-10',
        needsCustody: true,
      ),
    ]);

    await open(tester);

    expect(find.text('Planifié'), findsOneWidget);
    expect(find.text('6 juil. → 9 juil. · Sophie Martin'), findsOneWidget);
    expect(find.text('Passage le jeudi 9 juillet à 18:00'), findsOneWidget);
    expect(find.text('Camp scout'), findsOneWidget);
    expect(
      find.text('Marc Durand souhaite avoir les enfants à ces dates'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('holiday-plan-edit')), findsNothing);
    expect(find.byKey(const ValueKey('holiday-constraint-add')), findsNothing);
    expect(
      find.byKey(const ValueKey('holiday-constraint-remove-c1')),
      findsNothing,
    );
  });

  testWidgets('hors ligne : dernier état connu, gestes retirés', (
    tester,
  ) async {
    stubPlan(_plan(state: 'awaiting_me', discussion: _discussion), stale: true);

    await open(tester);

    expect(
      find.text('Hors ligne — dernier état connu de ce planning.'),
      findsOneWidget,
    );
    expect(find.text('Version 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('holiday-plan-accept')), findsNothing);
  });

  testWidgets(
    'planifier : modèle, passage ajouté sur la frise, puis proposition',
    (tester) async {
      stubPlan(_plan());
      when(
        () => plans.preview(
          'h1',
          plan: any(named: 'plan'),
          template: any(named: 'template'),
          firstSlot: any(named: 'firstSlot'),
        ),
      ).thenAnswer((invocation) async {
        final spec =
            invocation.namedArguments[#plan] as HolidayPlanSpec? ??
            const HolidayPlanSpec(
              template: 'fixed_parent',
              firstSlot: 'A',
              handovers: [],
            );
        // Le parent B a les jours à partir du premier passage.
        final from = spec.handovers.isEmpty ? null : spec.handovers.first.date;
        return _preview(
          spec,
          b: [
            for (var d = 6; d <= 12; d++)
              if (from != null &&
                  '2026-07-${d.toString().padLeft(2, '0')}'.compareTo(from) > 0)
                '2026-07-${d.toString().padLeft(2, '0')}',
          ],
        );
      });
      when(
        () => plans.send(
          'h1',
          plan: any(named: 'plan'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => _plan(state: 'awaiting_other'));

      await open(tester);
      expect(find.text('À planifier'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('holiday-plan-edit')));
      await tester.pumpAndSettle();

      // Rien à envoyer tant qu'aucun modèle n'est choisi.
      expect(find.byKey(const ValueKey('holiday-plan-send')), findsNothing);
      await tester.tap(
        find.byKey(const ValueKey('holiday-plan-template-fixed_parent')),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Sophie Martin 7 jours · Marc Durand 0 jour'),
        findsOneWidget,
      );
      expect(
        find.text('Aucun passage : toute la période chez Sophie Martin.'),
        findsOneWidget,
      );

      // Un appui sur un jour de la frise y pose un passage.
      await tester.tap(
        find.byKey(const ValueKey('holiday-plan-day-2026-07-09')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('holiday-plan-handover-save')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text("Passage le jeudi 9 juillet, à l'heure habituelle"),
        findsOneWidget,
      );
      expect(find.text('Sophie Martin → Marc Durand'), findsOneWidget);
      expect(
        find.text('Sophie Martin 4 jours · Marc Durand 3 jours'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('holiday-plan-note')),
        'Qu\'en dis-tu ?',
      );
      expect(find.text('Proposer à Marc Durand'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('holiday-plan-send')));
      await tester.pumpAndSettle();

      final sent =
          verify(
                () => plans.send(
                  'h1',
                  plan: captureAny(named: 'plan'),
                  note: 'Qu\'en dis-tu ?',
                ),
              ).captured.single
              as HolidayPlanSpec;
      expect(sent.handovers.single.date, '2026-07-09');
      expect(sent.template, 'bespoke');
      // Retour à la période, relue.
      expect(find.byKey(const ValueKey('holiday-plan-send')), findsNothing);
      expect(find.text('Proposition envoyée à Marc Durand.'), findsOneWidget);
      verify(() => plans.getPlan('u-test', 'fam-1', 'h1')).called(2);
    },
  );

  testWidgets(
    'reprendre un brouillon, le retoucher, l\'enregistrer hors ligne',
    (tester) async {
      stubPlan(
        _plan(
          state: 'draft',
          draft: {
            'plan': _planSpec('2026-07-08'),
            'note': 'À relire',
            'updatedAt': '2026-06-20T08:00:00+00:00',
          },
        ),
      );
      when(
        () => plans.preview(
          'h1',
          plan: any(named: 'plan'),
          template: any(named: 'template'),
          firstSlot: any(named: 'firstSlot'),
        ),
      ).thenAnswer(
        (invocation) async =>
            _preview(invocation.namedArguments[#plan] as HolidayPlanSpec),
      );
      when(
        () => plans.saveDraft(
          'u-test',
          'fam-1',
          'h1',
          plan: any(named: 'plan'),
          note: any(named: 'note'),
        ),
      ).thenThrow(const OutboxQueuedException());

      await open(tester);
      expect(find.text('Brouillon'), findsOneWidget);
      expect(
        find.text('Enregistré le 20 juin 2026. Vous seul le voyez.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('holiday-plan-draft-resume')));
      await tester.pumpAndSettle();

      expect(find.text('À relire'), findsOneWidget);
      // Retirer le seul passage du brouillon.
      await tester.tap(find.byKey(const ValueKey('holiday-plan-handover-0')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('holiday-plan-handover-remove')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('holiday-plan-handover-0')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('holiday-plan-draft-save')));
      await tester.pumpAndSettle();

      final saved =
          verify(
                () => plans.saveDraft(
                  'u-test',
                  'fam-1',
                  'h1',
                  plan: captureAny(named: 'plan'),
                  note: 'À relire',
                ),
              ).captured.single
              as HolidayPlanSpec;
      expect(saved.handovers, isEmpty);
      expect(find.text('Enregistré — en attente de synchro'), findsOneWidget);
    },
  );

  testWidgets(
    'l\'aperçu refusé par le serveur reste à l\'écran, rien ne part',
    (tester) async {
      stubPlan(_plan(currentPlan: _planSpec('2026-07-08'), state: 'planned'));
      when(
        () => plans.preview(
          'h1',
          plan: any(named: 'plan'),
          template: any(named: 'template'),
          firstSlot: any(named: 'firstSlot'),
        ),
      ).thenThrow(
        ApiException(
          statusCode: 422,
          detail: 'Un passage doit tomber pendant la période.',
        ),
      );

      await open(tester);
      await tester.tap(find.byKey(const ValueKey('holiday-plan-edit')));
      await tester.pumpAndSettle();

      expect(
        find.text('Un passage doit tomber pendant la période.'),
        findsOneWidget,
      );
      final send = tester.widget<FilledButton>(
        find.byKey(const ValueKey('holiday-plan-send')),
      );
      expect(send.onPressed, isNull);
    },
  );

  testWidgets('noter une contrainte, avec le rappel sur les données de santé', (
    tester,
  ) async {
    stubPlan(_plan());
    when(
      () => plans.createConstraint(
        'u-test',
        'fam-1',
        'h1',
        kind: any(named: 'kind'),
        label: any(named: 'label'),
        startDate: any(named: 'startDate'),
        endDate: any(named: 'endDate'),
        needsCustody: any(named: 'needsCustody'),
        childId: any(named: 'childId'),
      ),
    ).thenAnswer(
      (_) async => const api.HolidayConstraint(
        id: 'c9',
        holidayId: 'h1',
        kind: 'stay',
        label: 'Mariage',
        startDate: '2026-07-06',
        endDate: '2026-07-12',
        needsCustody: true,
      ),
    );

    await open(tester);
    expect(
      find.text('Aucune contrainte notée pour cette période.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('holiday-constraint-add')));
    await tester.pumpAndSettle();

    expect(find.textContaining('aucune information de santé'), findsOneWidget);
    // Sans libellé, rien ne part.
    await tester.tap(find.byKey(const ValueKey('holiday-constraint-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Donnez un libellé à la contrainte.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('holiday-constraint-label')),
      'Mariage',
    );
    await tester.tap(
      find.byKey(const ValueKey('holiday-constraint-needs-custody')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('holiday-constraint-submit')));
    await tester.pumpAndSettle();

    verify(
      () => plans.createConstraint(
        'u-test',
        'fam-1',
        'h1',
        kind: 'stay',
        label: 'Mariage',
        startDate: '2026-07-06',
        endDate: '2026-07-12',
        needsCustody: true,
        childId: null,
      ),
    ).called(1);
    expect(find.text('Contrainte ajoutée.'), findsOneWidget);
    verify(() => plans.listConstraints('u-test', 'fam-1', 'h1')).called(2);
  });

  testWidgets('je retire ma contrainte, pas celle de l\'autre parent', (
    tester,
  ) async {
    stubPlan(_plan());
    stubConstraints(const [
      api.HolidayConstraint(
        id: 'mine',
        holidayId: 'h1',
        authorMembershipId: 'mA',
        kind: 'event',
        label: 'Mariage',
        startDate: '2026-07-11',
        endDate: '2026-07-11',
        needsCustody: false,
      ),
      api.HolidayConstraint(
        id: 'theirs',
        holidayId: 'h1',
        authorMembershipId: 'mB',
        kind: 'stay',
        label: 'Camp',
        startDate: '2026-07-07',
        endDate: '2026-07-10',
        needsCustody: false,
      ),
    ]);
    when(() => plans.deleteConstraint('mine')).thenAnswer((_) async {});

    await open(tester);

    expect(
      find.byKey(const ValueKey('holiday-constraint-remove-theirs')),
      findsNothing,
    );
    await tester.tap(
      find.byKey(const ValueKey('holiday-constraint-remove-mine')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('holiday-constraint-remove-confirm')),
    );
    await tester.pumpAndSettle();

    verify(() => plans.deleteConstraint('mine')).called(1);
    expect(find.text('Contrainte retirée.'), findsOneWidget);
  });
}
