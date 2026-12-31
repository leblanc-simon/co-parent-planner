import 'package:coparentplanner/features/custody/application/holiday_plan_spec.dart';
import 'package:flutter_test/flutter_test.dart';

/// Modèle de saisie d'un planning de vacances : il ne rejoue aucune règle de garde, mais il ne
/// doit ni perdre un passage, ni en dupliquer un, ni se tromper de sens.
void main() {
  HolidayPlanSpec spec([
    List<String> dates = const ['2026-07-20', '2026-08-03'],
  ]) => HolidayPlanSpec.fromJson({
    'template': 'fortnights',
    'firstSlot': 'A',
    'handovers': [
      for (final d in dates) {'date': d, 'time': null},
    ],
  });

  test('fromJson trie les passages et tolère une forme incomplète', () {
    final parsed = HolidayPlanSpec.fromJson({
      'firstSlot': 'B',
      'handovers': [
        {'date': '2026-08-03', 'time': '18:30'},
        {'date': '2026-07-20', 'time': ''},
        {'time': '10:00'},
        'bruit',
      ],
    });

    expect(parsed.template, 'bespoke');
    expect(parsed.firstSlot, 'B');
    expect(parsed.handovers.map((h) => h.date), ['2026-07-20', '2026-08-03']);
    expect(parsed.handovers.first.time, isNull);
    expect(parsed.handovers.last.time, '18:30');
    expect(HolidayPlanSpec.fromJson(const {}).handovers, isEmpty);
  });

  test('toJson rend la forme du contrat', () {
    expect(spec(['2026-07-20']).toJson(), {
      'template': 'fortnights',
      'firstSlot': 'A',
      'handovers': [
        {'date': '2026-07-20', 'time': null},
      ],
    });
  });

  test('un ajustement manuel fait un planning sur mesure, trié', () {
    final added = spec().add(const PlanHandover(date: '2026-07-27'))!;

    expect(added.template, 'bespoke');
    expect(added.handovers.map((h) => h.date), [
      '2026-07-20',
      '2026-07-27',
      '2026-08-03',
    ]);
    expect(added.removeAt(1).handovers.length, 2);
  });

  test('deux passages ne tombent jamais le même jour', () {
    expect(spec().add(const PlanHandover(date: '2026-07-20')), isNull);
    expect(spec().replaceAt(1, const PlanHandover(date: '2026-07-20')), isNull);
    // Changer l'heure d'un passage sans changer sa date reste permis.
    final retimed = spec().replaceAt(
      0,
      const PlanHandover(date: '2026-07-20', time: '10:00'),
    )!;
    expect(retimed.handovers.first.time, '10:00');
  });

  test('chaque passage alterne le parent qui reçoit les enfants', () {
    expect(spec().slotAfter(0), 'B');
    expect(spec().slotAfter(1), 'A');
    expect(spec().startingWith('B').slotAfter(0), 'A');
  });

  test('les tranches couvrent toute la période, en alternance', () {
    expect(spec().segments('2026-07-06', '2026-08-30'), [
      (start: '2026-07-06', end: '2026-07-20', slot: 'A'),
      (start: '2026-07-20', end: '2026-08-03', slot: 'B'),
      (start: '2026-08-03', end: '2026-08-30', slot: 'A'),
    ]);
    expect(spec(const []).segments('2026-07-06', '2026-07-12'), [
      (start: '2026-07-06', end: '2026-07-12', slot: 'A'),
    ]);
  });

  test('première date libre : ni le premier jour, ni le dernier, ni une date prise', () {
    expect(
      spec(['2026-07-07']).firstFreeDate('2026-07-06', '2026-07-12'),
      '2026-07-08',
    );
    expect(
      spec(['2026-07-07']).firstFreeDate('2026-07-06', '2026-07-08'),
      isNull,
    );
  });

  test('la frise range les jours du lundi au dimanche sans les décaler', () {
    // Du mercredi 8 au mardi 14 juillet 2026.
    final days = [
      for (var d = 8; d <= 14; d++)
        (
          date: '2026-07-${d.toString().padLeft(2, '0')}',
          slot: d < 11 ? 'A' : 'B',
        ),
    ];
    final weeks = planWeeks(days, spec(['2026-07-10']));

    expect(weeks.length, 2);
    expect(weeks[0].take(2), [null, null]);
    expect(weeks[0][2]!.date, '2026-07-08');
    expect(weeks[0][4]!.handover, isNotNull);
    expect(weeks[0][6]!.slot, 'B');
    expect(weeks[1][0]!.date, '2026-07-13');
    expect(weeks[1].skip(2), everyElement(isNull));
  });
}
