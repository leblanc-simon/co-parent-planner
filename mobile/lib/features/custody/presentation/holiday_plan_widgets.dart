import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/util/date_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../application/custody_palette.dart';
import '../application/holiday_plan_spec.dart';
import 'parent_initials.dart';

/// Nom affiché d'un parent du rythme ; « Parent A »/« Parent B » tant que les membres ne sont
/// pas chargés.
String planParentName(AppL10n l, ParentMarkers markers, String? slot) {
  final name = markers.nameForSlot(slot == 'B' ? 'B' : 'A');
  if (name.isNotEmpty) return name;
  return slot == 'B' ? l.custodyParentB : l.custodyParentA;
}

/// Libellé d'un état de planning (spec planning-vacances §3.1), ou `null` pour un état inconnu.
String? planStateLabel(AppL10n l, String? state, String otherName) =>
    switch (state) {
      'to_plan' => l.holidayPlanStateToPlan,
      'draft' => l.holidayPlanStateDraft,
      'planned' => l.holidayPlanStatePlanned,
      'past' => l.holidayPlanStatePast,
      'awaiting_me' => l.holidayPlanStateAwaitingMe,
      'awaiting_other' => l.holidayPlanStateAwaitingOther(otherName),
      _ => null,
    };

/// Pastille d'état : terracotta quand un geste est attendu de l'utilisateur, neutre sinon.
class HolidayPlanStatePill extends StatelessWidget {
  const HolidayPlanStatePill({
    required this.state,
    required this.label,
    super.key,
  });

  final String state;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (state) {
      'awaiting_me' => (AppColors.accentSoft2, AppColors.accentStrong),
      'planned' => (AppColors.positiveSoft, AppColors.positiveStrong),
      _ => (AppColors.catOtherSoft, AppColors.ink2),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// Un planning lu tranche par tranche : chez qui, de quand à quand, et l'heure de chaque passage.
///
/// Lisible hors ligne : il ne dépend que du planning lui-même, pas d'un aperçu du serveur.
class HolidayPlanSummary extends StatelessWidget {
  const HolidayPlanSummary({
    required this.spec,
    required this.startDate,
    required this.endDate,
    required this.markers,
    required this.colors,
    super.key,
  });

  final HolidayPlanSpec spec;
  final String startDate;
  final String endDate;
  final ParentMarkers markers;
  final CustodySlotColors colors;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final locale = l.localeName;
    if (spec.handovers.isEmpty) {
      return Text(
        l.holidayPlanNoHandover(planParentName(l, markers, spec.firstSlot)),
        style: const TextStyle(fontSize: 13.5, color: AppColors.ink2),
      );
    }
    final segments = spec.segments(startDate, endDate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < segments.length; i++) ...[
          _SegmentRow(
            tint: colors.forSlot(segments[i].slot),
            marker: markers.markerForSlot(segments[i].slot),
            text: l.holidayPlanSegment(
              DateLabels.isoDayMonth(locale, segments[i].start),
              DateLabels.isoDayMonth(locale, segments[i].end),
              planParentName(l, markers, segments[i].slot),
            ),
          ),
          if (i < spec.handovers.length)
            Padding(
              padding: const EdgeInsets.only(left: 38, top: 2, bottom: 6),
              child: Text(
                spec.handovers[i].time == null
                    ? l.holidayPlanHandoverUsual(
                        DateLabels.isoDayOfMonth(
                          locale,
                          spec.handovers[i].date,
                        ),
                      )
                    : l.holidayPlanHandoverAt(
                        DateLabels.isoDayOfMonth(
                          locale,
                          spec.handovers[i].date,
                        ),
                        spec.handovers[i].time!,
                      ),
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
            ),
        ],
      ],
    );
  }
}

class _SegmentRow extends StatelessWidget {
  const _SegmentRow({
    required this.tint,
    required this.marker,
    required this.text,
  });

  final CustodyTint tint;
  final String marker;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // L'initiale double la couleur : l'information ne passe jamais par la teinte seule (§8.1).
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tint.soft,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: tint.border),
          ),
          child: ExcludeSemantics(
            child: Text(
              marker,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: tint.ink,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, color: AppColors.ink),
          ),
        ),
      ],
    );
  }
}

/// Lignes « du … au … : chez X au lieu de Y » d'une comparaison de plannings.
class HolidayPlanChanges extends StatelessWidget {
  const HolidayPlanChanges({
    required this.title,
    required this.empty,
    required this.changes,
    required this.markers,
    super.key,
  });

  final String title;
  final String empty;
  final List<({String start, String end, String from, String to})> changes;
  final ParentMarkers markers;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final locale = l.localeName;
    const style = TextStyle(fontSize: 13, color: AppColors.ink2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.label,
          ),
        ),
        const SizedBox(height: 4),
        if (changes.isEmpty)
          Text(empty, style: style)
        else
          for (final c in changes)
            Text(
              c.start == c.end
                  ? l.holidayPlanEditorChangeDay(
                      DateLabels.isoDayMonth(locale, c.start),
                      planParentName(l, markers, c.to),
                      planParentName(l, markers, c.from),
                    )
                  : l.holidayPlanEditorChange(
                      DateLabels.isoDayMonth(locale, c.start),
                      DateLabels.isoDayMonth(locale, c.end),
                      planParentName(l, markers, c.to),
                      planParentName(l, markers, c.from),
                    ),
              style: style,
            ),
      ],
    );
  }
}
