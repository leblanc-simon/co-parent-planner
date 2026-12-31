import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/generated/exports.dart' as api;
import '../../../core/error/api_exception.dart';
import '../../../core/error/error_text.dart';
import '../../../core/session/session_scope.dart';
import '../../../core/sync/outbox_queued_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/util/civil_date.dart';
import '../../../core/util/date_labels.dart';
import '../../../core/widgets/app_filter_chip.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../../family/application/family_context.dart';
import '../../members/data/members_repository.dart';
import '../application/custody_palette.dart';
import '../application/holiday_plan_spec.dart';
import '../data/custody_repository.dart';
import '../data/holiday_plan_repository.dart';
import 'holiday_plan_widgets.dart';
import 'parent_initials.dart';

/// Éditeur du planning d'une période (spec planning-vacances §9) : un modèle de départ, puis des
/// passages ajoutés, déplacés ou retirés dans une feuille. Pas de glisser-déposer.
///
/// L'aperçu — qui a les enfants chaque jour, le décompte, les conflits — est **toujours demandé
/// au serveur** : le moteur de garde n'existe qu'en PHP, et le rejouer ici ferait deux vérités.
/// Rend `true` quand quelque chose a été enregistré, envoyé ou appliqué.
class HolidayPlanEditorScreen extends ConsumerStatefulWidget {
  const HolidayPlanEditorScreen({
    required this.holiday,
    required this.plan,
    this.initial,
    this.initialNote,
    super.key,
  });

  final api.SchoolHoliday holiday;
  final api.HolidayPlan plan;

  /// Planning de départ (en vigueur, brouillon, ou dernière version d'une discussion) ; `null`
  /// pour partir d'un modèle.
  final HolidayPlanSpec? initial;
  final String? initialNote;

  @override
  ConsumerState<HolidayPlanEditorScreen> createState() =>
      _HolidayPlanEditorScreenState();
}

class _HolidayPlanEditorScreenState
    extends ConsumerState<HolidayPlanEditorScreen> {
  static const _templates = [
    'split_50_50',
    'fortnights',
    'alternating_weeks',
    'by_month',
    'fixed_parent',
    'bespoke',
  ];

  late final TextEditingController _note;
  HolidayPlanSpec? _spec;
  api.HolidayPlanPreview? _preview;
  String _firstSlot = 'A';
  bool _loading = false;
  bool _busy = false;
  String? _error;

  /// Numéro de la dernière demande d'aperçu : une réponse plus ancienne qui arrive après une
  /// plus récente est ignorée.
  int _request = 0;

  String get _holidayId => widget.holiday.id;

  @override
  void initState() {
    super.initState();
    _note = TextEditingController(text: widget.initialNote ?? '');
    final initial = widget.initial;
    if (initial != null) {
      _spec = initial;
      _firstSlot = initial.firstSlot;
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshPreview());
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  static String _templateLabel(AppL10n l, String template) =>
      switch (template) {
        'split_50_50' => l.holidayPlanTemplateSplit5050,
        'fortnights' => l.holidayPlanTemplateFortnights,
        'alternating_weeks' => l.holidayPlanTemplateAlternatingWeeks,
        'by_month' => l.holidayPlanTemplateByMonth,
        'fixed_parent' => l.holidayPlanTemplateFixedParent,
        _ => l.holidayPlanTemplateBespoke,
      };

  Future<void> _load(Future<api.HolidayPlanPreview> Function() call) async {
    final l = AppL10n.of(context);
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final preview = await call();
      if (!mounted || request != _request) return;
      setState(() {
        _preview = preview;
        // Le serveur renvoie le planning normalisé (passages triés, modèle retenu) : c'est lui
        // qui devient l'état de saisie.
        _spec = HolidayPlanSpec.fromJson(preview.plan.toJson());
        _firstSlot = _spec!.firstSlot;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _error = e.localized(l);
      });
    }
  }

  Future<void> _refreshPreview() {
    final spec = _spec;
    if (spec == null) return Future.value();
    return _load(
      () => ref
          .read(holidayPlanRepositoryProvider)
          .preview(_holidayId, plan: spec),
    );
  }

  Future<void> _applyTemplate(String template) => _load(
    () => ref
        .read(holidayPlanRepositoryProvider)
        .preview(_holidayId, template: template, firstSlot: _firstSlot),
  );

  void _startWith(String slot) {
    if (slot == _firstSlot) return;
    setState(() {
      _firstSlot = slot;
      _spec = _spec?.startingWith(slot);
    });
    _refreshPreview();
  }

  void _edit(HolidayPlanSpec? next) {
    if (next == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppL10n.of(context).holidayPlanEditorDuplicate)),
      );
      return;
    }
    setState(() => _spec = next);
    _refreshPreview();
  }

  /// Ouvre la feuille d'un passage : [index] pour en modifier un, sinon création à [date].
  Future<void> _openHandover({int? index, String? date}) async {
    final spec = _spec;
    if (spec == null) return;
    final l = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final existing = index == null ? null : spec.handovers[index];
    final initialDate =
        existing?.date ??
        date ??
        spec.firstFreeDate(widget.holiday.startDate, widget.holiday.endDate);
    if (initialDate == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.holidayPlanEditorNoFreeDate)),
      );
      return;
    }
    final result = await showModalBottomSheet<_HandoverResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _HandoverSheet(
        date: initialDate,
        time: existing?.time,
        firstDate: widget.holiday.startDate,
        lastDate: widget.holiday.endDate,
        removable: existing != null,
      ),
    );
    if (result == null || !mounted) return;
    if (result.remove) {
      _edit(spec.removeAt(index!));
    } else if (index == null) {
      _edit(spec.add(result.handover!));
    } else {
      _edit(spec.replaceAt(index, result.handover!));
    }
  }

  void _tapDay(PlanDay day) {
    final spec = _spec;
    if (spec == null) return;
    final index = spec.handovers.indexWhere((h) => h.date == day.date);
    // Le dernier jour ne peut pas porter de passage : il ne répartirait plus rien.
    if (index < 0 && day.date == widget.holiday.endDate) return;
    _openHandover(index: index < 0 ? null : index, date: day.date);
  }

  /// Geste final : appel, message, retour à la période. L'erreur du serveur reste à l'écran.
  Future<void> _finish(
    Future<void> Function(HolidayPlanRepository) call,
    String done,
  ) async {
    final l = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await call(ref.read(holidayPlanRepositoryProvider));
      messenger.showSnackBar(SnackBar(content: Text(done)));
      navigator.pop(true);
    } on OutboxQueuedException {
      messenger.showSnackBar(SnackBar(content: Text(l.offlineQueued)));
      navigator.pop(true);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.localized(l);
        });
      }
    }
  }

  Future<void> _saveDraft() async {
    final spec = _spec;
    final family = ref.read(familyContextProvider);
    final userId = ref.read(currentUserIdProvider);
    if (spec == null || family == null || userId == null) return;
    await _finish(
      (r) => r.saveDraft(
        userId,
        family.familyId,
        _holidayId,
        plan: spec,
        note: _note.text,
      ),
      AppL10n.of(context).holidayPlanDraftSaved,
    );
  }

  Future<void> _send(String otherName) async {
    final spec = _spec;
    if (spec == null) return;
    await _finish(
      (r) => r.send(_holidayId, plan: spec, note: _note.text),
      AppL10n.of(context).holidayPlanProposalSent(otherName),
    );
  }

  Future<void> _applyDirect() async {
    final spec = _spec;
    if (spec == null) return;
    final l = AppL10n.of(context);
    final confirmed = await confirmAction(
      context,
      title: l.holidayPlanEditorApplyDirect,
      body: l.holidayPlanEditorApplyConfirm(widget.holiday.label),
      confirmLabel: l.holidayPlanEditorApplyDirect,
      confirmKey: const ValueKey('holiday-plan-apply-confirm'),
    );
    if (!confirmed || !mounted) return;
    await _finish(
      (r) => r.applyDirect(_holidayId, spec),
      l.holidayPlanEditorApplied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final markers = ref.watch(parentMarkersProvider);
    final colors = ref.watch(custodyPaletteProvider);
    final pattern = ref
        .watch(familyCustodyPatternProvider)
        .maybeWhen(data: (p) => p, orElse: () => null);
    final me = ref.watch(currentMembershipIdProvider);
    final canEdit = ref.watch(custodyCanEditProvider);
    final mySlot = me != null && me == pattern?.parentBMembershipId ? 'B' : 'A';
    final otherName = planParentName(l, markers, mySlot == 'A' ? 'B' : 'A');

    final spec = _spec;
    final preview = _preview;
    final plan = widget.plan;
    final inDiscussion = plan.discussion != null;
    final canPropose = plan.canNegotiate && plan.canPropose;
    final canApply = !inDiscussion && canEdit;
    final ready = spec != null && preview != null && !_loading && !_busy;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.holidayPlanEditorTitle(widget.holiday.label)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(l.holidayPlanEditorTemplates, style: AppTypography.eyebrow),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final template in _templates)
                AppFilterChip(
                  key: ValueKey('holiday-plan-template-$template'),
                  label: _templateLabel(l, template),
                  selected: spec?.template == template,
                  onTap: () => _applyTemplate(template),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l.holidayPlanEditorStartsWith, style: AppTypography.eyebrow),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final slot in const ['A', 'B'])
                AppFilterChip(
                  key: ValueKey('holiday-plan-first-$slot'),
                  label: planParentName(l, markers, slot),
                  selected: _firstSlot == slot,
                  color: colors.forSlot(slot).ink,
                  onTap: () => _startWith(slot),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_error != null) ...[
            ErrorBanner(_error!),
            const SizedBox(height: 12),
          ],
          if (spec == null && !_loading)
            Text(
              l.holidayPlanEditorChooseTemplate,
              style: const TextStyle(fontSize: 13.5, color: AppColors.ink2),
            ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(),
            ),
          if (spec != null && preview != null) ...[
            Text(
              l.holidayPlanEditorUnsaved,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            _Frise(
              weeks: planWeeks([
                for (final d
                    in preview.days ?? const <api.HolidayPlanPreviewDaysItem>[])
                  (date: d.date, slot: d.slot),
              ], spec),
              markers: markers,
              colors: colors,
              onTap: _busy ? null : _tapDay,
            ),
            const SizedBox(height: 10),
            Text(
              l.holidayPlanCounts(
                planParentName(l, markers, 'A'),
                preview.countA,
                planParentName(l, markers, 'B'),
                preview.countB,
              ),
              key: const ValueKey('holiday-plan-counts'),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            for (final conflict
                in preview.conflicts ??
                    const <api.HolidayPlanPreviewConflictsItem>[])
              _ConflictLine(holidayId: _holidayId, conflict: conflict),
            const SizedBox(height: 16),
            Text(l.holidayPlanEditorHandovers, style: AppTypography.eyebrow),
            const SizedBox(height: 4),
            if (spec.handovers.isEmpty)
              Text(
                l.holidayPlanNoHandover(
                  planParentName(l, markers, spec.firstSlot),
                ),
                style: const TextStyle(fontSize: 13.5, color: AppColors.ink2),
              ),
            for (var i = 0; i < spec.handovers.length; i++)
              ListTile(
                key: ValueKey('holiday-plan-handover-$i'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  spec.handovers[i].time == null
                      ? l.holidayPlanHandoverUsual(
                          DateLabels.isoDayOfMonth(
                            l.localeName,
                            spec.handovers[i].date,
                          ),
                        )
                      : l.holidayPlanHandoverAt(
                          DateLabels.isoDayOfMonth(
                            l.localeName,
                            spec.handovers[i].date,
                          ),
                          spec.handovers[i].time!,
                        ),
                ),
                subtitle: Text(
                  l.holidayPlanEditorDirection(
                    planParentName(
                      l,
                      markers,
                      spec.slotAfter(i) == 'A' ? 'B' : 'A',
                    ),
                    planParentName(l, markers, spec.slotAfter(i)),
                  ),
                ),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: _busy ? null : () => _openHandover(index: i),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('holiday-plan-handover-add'),
                onPressed: _busy ? null : _openHandover,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l.holidayPlanEditorAdd),
              ),
            ),
            const SizedBox(height: 8),
            HolidayPlanChanges(
              title: l.holidayPlanProposalChangesCurrent,
              empty: l.holidayPlanEditorNoChange,
              changes: [
                for (final c
                    in preview.changes ??
                        const <api.HolidayPlanPreviewChangesItem>[])
                  (
                    start: c.startDate,
                    end: c.endDate,
                    from: c.fromSlot,
                    to: c.toSlot,
                  ),
              ],
              markers: markers,
            ),
            const SizedBox(height: 20),
          ],
          if (canPropose && spec != null) ...[
            TextField(
              key: const ValueKey('holiday-plan-note'),
              controller: _note,
              maxLength: 500,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.holidayPlanProposalNoteLabel(otherName),
                hintText: l.holidayPlanProposalNoteHint,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const ValueKey('holiday-plan-send'),
              onPressed: ready ? () => _send(otherName) : null,
              child: Text(
                inDiscussion
                    ? l.holidayPlanProposalSend(otherName)
                    : l.holidayPlanProposalPropose(otherName),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (plan.canNegotiate && spec != null) ...[
            OutlinedButton(
              key: const ValueKey('holiday-plan-draft-save'),
              // Le brouillon n'attend pas l'aperçu : il doit pouvoir partir hors ligne.
              onPressed: _busy ? null : _saveDraft,
              child: Text(l.holidayPlanDraftSave),
            ),
            const SizedBox(height: 8),
          ],
          if (canApply && spec != null)
            canPropose
                ? TextButton(
                    key: const ValueKey('holiday-plan-apply'),
                    onPressed: ready ? _applyDirect : null,
                    child: Text(l.holidayPlanEditorApplyDirect),
                  )
                : FilledButton(
                    key: const ValueKey('holiday-plan-apply'),
                    onPressed: ready ? _applyDirect : null,
                    child: Text(l.holidayPlanEditorApplyDirect),
                  ),
        ],
      ),
    );
  }
}

/// Conflit entre le planning prévisualisé et une contrainte « je souhaite avoir les enfants ».
class _ConflictLine extends ConsumerWidget {
  const _ConflictLine({required this.holidayId, required this.conflict});

  final String holidayId;
  final api.HolidayPlanPreviewConflictsItem conflict;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final constraints = ref
        .watch(holidayConstraintsProvider(holidayId))
        .maybeWhen(
          data: (r) => r.items,
          orElse: () => const <api.HolidayConstraint>[],
        );
    var label = '';
    for (final c in constraints) {
      if (c.id == conflict.constraintId) label = c.label;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber, size: 18, color: AppColors.error),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l.holidayPlanEditorConflict(
                label,
                DateLabels.isoDayMonth(l.localeName, conflict.startDate),
                DateLabels.isoDayMonth(l.localeName, conflict.endDate),
              ),
              style: const TextStyle(fontSize: 13, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Frise verticale : une ligne par semaine, du lundi au dimanche. Chaque case porte la teinte
/// **et l'initiale** du parent ; un jour de passage est cerclé.
class _Frise extends StatelessWidget {
  const _Frise({
    required this.weeks,
    required this.markers,
    required this.colors,
    required this.onTap,
  });

  final List<List<PlanDay?>> weeks;
  final ParentMarkers markers;
  final CustodySlotColors colors;
  final void Function(PlanDay day)? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return Column(
      children: [
        for (final week in weeks)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                for (final day in week)
                  Expanded(
                    child: day == null
                        ? const SizedBox(height: 46)
                        : _FriseCell(
                            key: ValueKey('holiday-plan-day-${day.date}'),
                            day: day,
                            tint: colors.forSlot(day.slot),
                            marker: markers.markerForSlot(day.slot),
                            label: l.holidayPlanEditorDayLabel(
                              DateLabels.isoDayOfMonth(l.localeName, day.date),
                              planParentName(l, markers, day.slot),
                            ),
                            onTap: onTap == null ? null : () => onTap!(day),
                          ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FriseCell extends StatelessWidget {
  const _FriseCell({
    required this.day,
    required this.tint,
    required this.marker,
    required this.label,
    required this.onTap,
    super.key,
  });

  final PlanDay day;
  final CustodyTint tint;
  final String marker;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final date = CivilDate.of(day.date);
    final handover = day.handover != null;
    return Semantics(
      button: onTap != null,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 46,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: tint.soft,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: handover ? AppColors.ink : tint.border,
              width: handover ? 2 : 1,
            ),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${date?.day ?? ''}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: tint.ink,
                  ),
                ),
                Text(
                  handover ? '⇄' : marker,
                  style: TextStyle(fontSize: 10.5, color: tint.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HandoverResult {
  const _HandoverResult.save(PlanHandover this.handover) : remove = false;
  const _HandoverResult.remove() : handover = null, remove = true;

  final PlanHandover? handover;
  final bool remove;
}

/// Feuille d'un passage : sa date, et son heure si elle diffère de l'heure habituelle.
class _HandoverSheet extends StatefulWidget {
  const _HandoverSheet({
    required this.date,
    required this.time,
    required this.firstDate,
    required this.lastDate,
    required this.removable,
  });

  final String date;
  final String? time;
  final String firstDate;
  final String lastDate;
  final bool removable;

  @override
  State<_HandoverSheet> createState() => _HandoverSheetState();
}

class _HandoverSheetState extends State<_HandoverSheet> {
  late DateTime _date;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    _date = CivilDate.of(widget.date) ?? DateTime.now();
    final time = widget.time;
    if (time != null && time.length >= 5) {
      _time = TimeOfDay(
        hour: int.tryParse(time.substring(0, 2)) ?? 0,
        minute: int.tryParse(time.substring(3, 5)) ?? 0,
      );
    }
  }

  static String _hm(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final first = CivilDate.of(widget.firstDate);
    final last = CivilDate.of(widget.lastDate);
    if (first == null || last == null) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: first,
      // Jamais le dernier jour : un passage ce jour-là ne répartirait plus rien.
      lastDate: DateTime(last.year, last.month, last.day - 1),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 18, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final time = _time;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.holidayPlanEditorHandoverTitle,
            style: AppTypography.textTheme.titleLarge,
          ),
          ListTile(
            key: const ValueKey('holiday-plan-handover-date'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.holidayPlanEditorHandoverDate),
            trailing: Text(DateLabels.longDate(l.localeName, _date)),
            onTap: _pickDate,
          ),
          SwitchListTile(
            key: const ValueKey('holiday-plan-handover-usual'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.holidayPlanEditorUsualTime),
            value: time == null,
            onChanged: (usual) => setState(
              () => _time = usual ? null : const TimeOfDay(hour: 18, minute: 0),
            ),
          ),
          if (time != null)
            ListTile(
              key: const ValueKey('holiday-plan-handover-time'),
              contentPadding: EdgeInsets.zero,
              title: Text(l.holidayPlanEditorHandoverTime),
              trailing: Text(_hm(time)),
              onTap: _pickTime,
            ),
          const SizedBox(height: 8),
          FilledButton(
            key: const ValueKey('holiday-plan-handover-save'),
            onPressed: () => Navigator.of(context).pop(
              _HandoverResult.save(
                PlanHandover(
                  date: CivilDate.format(_date),
                  time: time == null ? null : _hm(time),
                ),
              ),
            ),
            child: Text(l.actionSave),
          ),
          if (widget.removable)
            TextButton(
              key: const ValueKey('holiday-plan-handover-remove'),
              onPressed: () =>
                  Navigator.of(context).pop(const _HandoverResult.remove()),
              child: Text(
                l.holidayPlanEditorRemove,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }
}
