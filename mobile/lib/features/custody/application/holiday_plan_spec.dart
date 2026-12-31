import '../../../core/util/civil_date.dart';

/// Un passage d'un planning de vacances : les enfants changent de parent ce jour-là.
class PlanHandover {
  const PlanHandover({required this.date, this.time});

  /// Date civile `AAAA-MM-JJ`.
  final String date;

  /// Heure propre `HH:MM`, ou `null` pour l'heure habituelle de la famille.
  final String? time;

  Map<String, Object?> toJson() => {'date': date, 'time': time};
}

/// Planning `planned` d'une période, tel que le serveur l'échange (spec planning-vacances §2.2) :
/// un modèle de départ, le parent chez qui la période commence, et la liste des passages.
///
/// Objet **de saisie** : l'écran y ajoute, déplace ou retire des passages, puis demande l'aperçu
/// au serveur. Aucune règle de garde n'est rejouée ici — le moteur n'existe qu'en PHP.
class HolidayPlanSpec {
  const HolidayPlanSpec({
    required this.template,
    required this.firstSlot,
    required this.handovers,
  });

  /// Lit la forme JSON du contrat ; tolère les champs absents (planning vide chez A).
  factory HolidayPlanSpec.fromJson(Map<String, Object?> json) {
    final handovers = <PlanHandover>[];
    final raw = json['handovers'];
    if (raw is List) {
      for (final item in raw) {
        if (item is! Map) continue;
        final date = item['date'];
        final time = item['time'];
        if (date is String && date.isNotEmpty) {
          handovers.add(
            PlanHandover(
              date: date,
              time: time is String && time.isNotEmpty ? time : null,
            ),
          );
        }
      }
    }
    final template = json['template'];
    return HolidayPlanSpec(
      template: template is String && template.isNotEmpty
          ? template
          : 'bespoke',
      firstSlot: json['firstSlot'] == 'B' ? 'B' : 'A',
      handovers: handovers,
    ).._sort();
  }

  final String template;
  final String firstSlot;
  final List<PlanHandover> handovers;

  void _sort() => handovers.sort((a, b) => a.date.compareTo(b.date));

  Map<String, Object?> toJson() => {
    'template': template,
    'firstSlot': firstSlot,
    'handovers': [for (final h in handovers) h.toJson()],
  };

  /// Un ajustement manuel fait du planning un planning « sur mesure ».
  HolidayPlanSpec _edited(List<PlanHandover> next) => HolidayPlanSpec(
    template: 'bespoke',
    firstSlot: firstSlot,
    handovers: next,
  ).._sort();

  /// Remplace le passage d'indice [index] ; refuse un doublon de date (`null`).
  HolidayPlanSpec? replaceAt(int index, PlanHandover handover) {
    for (var i = 0; i < handovers.length; i++) {
      if (i != index && handovers[i].date == handover.date) return null;
    }
    return _edited([
      for (var i = 0; i < handovers.length; i++)
        i == index ? handover : handovers[i],
    ]);
  }

  /// Ajoute un passage ; refuse une date déjà prise (`null`).
  HolidayPlanSpec? add(PlanHandover handover) {
    if (handovers.any((h) => h.date == handover.date)) return null;
    return _edited([...handovers, handover]);
  }

  HolidayPlanSpec removeAt(int index) => _edited([
    for (var i = 0; i < handovers.length; i++)
      if (i != index) handovers[i],
  ]);

  /// Tranches de la période entre deux passages, chacune chez un parent. Découpe **d'affichage**
  /// seulement : le jour d'un passage appartient aux deux tranches, et c'est le serveur qui dit
  /// à qui il est compté.
  List<({String start, String end, String slot})> segments(
    String startDate,
    String endDate,
  ) {
    final bounds = [startDate, for (final h in handovers) h.date, endDate];
    final other = firstSlot == 'A' ? 'B' : 'A';
    return [
      for (var i = 0; i < bounds.length - 1; i++)
        (
          start: bounds[i],
          end: bounds[i + 1],
          slot: i.isEven ? firstSlot : other,
        ),
    ];
  }

  HolidayPlanSpec startingWith(String slot) => HolidayPlanSpec(
    template: template,
    firstSlot: slot == 'B' ? 'B' : 'A',
    handovers: [...handovers],
  );

  /// Parent qui **reçoit** les enfants au passage d'indice [index].
  String slotAfter(int index) {
    final flips = index + 1;
    final other = firstSlot == 'A' ? 'B' : 'A';
    return flips.isOdd ? other : firstSlot;
  }

  /// Première date libre pour un nouveau passage, entre [startDate] (exclue) et [endDate]
  /// (exclue : un passage le dernier jour ne répartirait plus rien). `null` si tout est pris.
  String? firstFreeDate(String startDate, String endDate) {
    final start = CivilDate.of(startDate);
    final end = CivilDate.of(endDate);
    if (start == null || end == null) return null;
    final taken = {for (final h in handovers) h.date};
    for (
      var day = DateTime(start.year, start.month, start.day + 1);
      day.isBefore(end);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      final iso = CivilDate.format(day);
      if (!taken.contains(iso)) return iso;
    }
    return null;
  }
}

/// Un jour de la frise : sa date, le parent compté, et s'il porte un passage.
class PlanDay {
  const PlanDay({required this.date, required this.slot, this.handover});

  final String date;
  final String slot;
  final PlanHandover? handover;
}

/// Découpe les jours d'un aperçu en **semaines du lundi au dimanche** pour la frise verticale
/// (spec §9). Les cases hors période valent `null` : la première et la dernière semaine sont
/// complétées, jamais décalées — un mardi reste dans la colonne du mardi.
List<List<PlanDay?>> planWeeks(
  Iterable<({String date, String slot})> days,
  HolidayPlanSpec? spec,
) {
  final handovers = {
    for (final h in spec?.handovers ?? const <PlanHandover>[]) h.date: h,
  };
  final weeks = <List<PlanDay?>>[];
  for (final day in days) {
    final date = CivilDate.of(day.date);
    if (date == null) continue;
    final column = date.weekday - 1; // lundi = 0
    if (weeks.isEmpty || column == 0) {
      weeks.add(List<PlanDay?>.filled(7, null));
    }
    weeks.last[column] = PlanDay(
      date: day.date,
      slot: day.slot,
      handover: handovers[day.date],
    );
  }
  return weeks;
}
