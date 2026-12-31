import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/generated/exports.dart' as api;
import '../../../core/error/api_exception.dart';
import '../../../core/error/error_text.dart';
import '../../../core/sync/outbox_queued_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/util/civil_date.dart';
import '../../../core/util/date_labels.dart';
import '../../../core/util/detached_providers.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../../children/data/children_repository.dart';
import '../../family/application/family_context.dart';
import '../../members/data/members_repository.dart';
import '../../../core/session/session_scope.dart';
import '../application/custody_palette.dart';
import '../application/holiday_plan_spec.dart';
import '../data/custody_repository.dart';
import '../data/holiday_plan_repository.dart';
import 'holiday_plan_editor_screen.dart';
import 'holiday_plan_widgets.dart';
import 'parent_initials.dart';

/// Garde › Vacances › une période (spec planning-vacances §9) : le planning en vigueur, la
/// proposition en cours entre les deux parents, et les contraintes notées.
///
/// Un planning de vacances n'est **pas** un échange de garde : rien ici ne crée d'exception, et
/// une proposition n'applique rien tant qu'elle n'est pas acceptée.
class HolidayPlanScreen extends ConsumerWidget {
  const HolidayPlanScreen({required this.holiday, super.key});

  final api.SchoolHoliday holiday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final planAsync = ref.watch(holidayPlanProvider(holiday.id));

    return Scaffold(
      appBar: AppBar(title: Text(holiday.label)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(holidayConstraintsProvider(holiday.id));
          ref.invalidate(holidayPlanProvider(holiday.id));
          // L'erreur éventuelle est rendue par l'écran, pas par le geste de tirage.
          await ref
              .read(holidayPlanProvider(holiday.id).future)
              .then<void>((_) {}, onError: (Object _) {});
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Text(
              DateLabels.isoRange(
                l.localeName,
                holiday.startDate,
                holiday.endDate,
              ),
              style: const TextStyle(fontSize: 13.5, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            planAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => ErrorBanner(errorText(context, e)),
              data: (view) => view == null
                  ? Text(l.holidayPlanUnavailable)
                  : _PlanBody(holiday: holiday, view: view),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanBody extends ConsumerStatefulWidget {
  const _PlanBody({required this.holiday, required this.view});

  final api.SchoolHoliday holiday;
  final HolidayPlanView view;

  @override
  ConsumerState<_PlanBody> createState() => _PlanBodyState();
}

class _PlanBodyState extends ConsumerState<_PlanBody> {
  bool _busy = false;

  api.HolidayPlan get _plan => widget.view.plan;
  String get _holidayId => widget.holiday.id;

  /// Tout ce qu'un planning arrêté ou une proposition fait bouger ailleurs dans l'onglet Garde.
  void _refresh(ProviderContainer providers) {
    providers.invalidate(holidayPlanProvider(_holidayId));
    providers.invalidate(familyHolidaysProvider);
    providers.invalidate(familyCustodyDaysProvider);
    providers.invalidate(familyCustodyStatsProvider);
  }

  Future<void> _openEditor(HolidayPlanSpec? initial, {String? note}) async {
    final providers = context.providers;
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => HolidayPlanEditorScreen(
          holiday: widget.holiday,
          plan: _plan,
          initial: initial,
          initialNote: note,
        ),
      ),
    );
    if (changed ?? false) _refresh(providers);
  }

  /// Geste réseau : confirmation, appel, message, puis relecture — ou l'erreur du serveur.
  Future<void> _act({
    required String title,
    required String body,
    required String confirmLabel,
    required Key confirmKey,
    required Future<void> Function(HolidayPlanRepository) call,
    required String done,
    bool destructive = false,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final providers = context.providers;
    final l = AppL10n.of(context);
    final repository = ref.read(holidayPlanRepositoryProvider);
    final confirmed = await confirmAction(
      context,
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      confirmKey: confirmKey,
      destructive: destructive,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await call(repository);
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.localized(l))));
    } finally {
      // Succès comme refus : une version dépassée (409) se corrige en relisant le fil.
      _refresh(providers);
      if (mounted) setState(() => _busy = false);
    }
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
    final mySlot = me == null
        ? null
        : me == pattern?.parentAMembershipId
        ? 'A'
        : me == pattern?.parentBMembershipId
        ? 'B'
        : null;
    final otherName = planParentName(l, markers, mySlot == 'A' ? 'B' : 'A');

    final plan = _plan;
    final past = plan.state == 'past';
    final discussion = plan.discussion;
    final current = plan.currentPlan == null
        ? null
        : HolidayPlanSpec.fromJson(plan.currentPlan!.toJson());
    final draft = plan.draft;
    final stateLabel = planStateLabel(l, plan.state, otherName);
    final editable = !past && !widget.view.stale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.view.stale) ...[
          _Notice(l.holidayPlanStale),
          const SizedBox(height: 12),
        ],
        if (stateLabel != null)
          Align(
            alignment: Alignment.centerLeft,
            child: HolidayPlanStatePill(
              key: const ValueKey('holiday-plan-state'),
              state: plan.state,
              label: stateLabel,
            ),
          ),
        const SizedBox(height: 12),
        if (discussion != null) ...[
          _Thread(
            holiday: widget.holiday,
            discussion: discussion,
            me: me,
            markers: markers,
            colors: colors,
          ),
          if (plan.canNegotiate && editable) ...[
            const SizedBox(height: 12),
            ..._discussionActions(l, plan, discussion, otherName),
          ],
          const SizedBox(height: 16),
        ],
        if (draft != null && !past) ...[
          AppCard(
            radius: 16,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.holidayPlanDraftTitle,
                  style: AppTypography.textTheme.bodyLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  l.holidayPlanDraftSavedAt(
                    DateLabels.isoDayMonthYear(
                      l.localeName,
                      CivilDate.ymd(draft.updatedAt),
                    ),
                  ),
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                if (editable) ...[
                  const SizedBox(height: 10),
                  FilledButton(
                    key: const ValueKey('holiday-plan-draft-resume'),
                    onPressed: _busy
                        ? null
                        : () => _openEditor(
                            HolidayPlanSpec.fromJson(draft.plan),
                            note: draft.note,
                          ),
                    child: Text(l.holidayPlanDraftResume),
                  ),
                  TextButton(
                    key: const ValueKey('holiday-plan-draft-discard'),
                    onPressed: _busy
                        ? null
                        : () => _act(
                            title: l.holidayPlanDraftDiscardTitle,
                            body: l.holidayPlanDraftDiscardConfirm,
                            confirmLabel: l.actionDiscard,
                            confirmKey: const ValueKey(
                              'holiday-plan-draft-discard-confirm',
                            ),
                            destructive: true,
                            call: (r) => r.discardDraft(_holidayId),
                            done: l.holidayPlanDraftDiscarded,
                          ),
                    child: Text(l.actionDiscard),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        AppCard(
          radius: 16,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.holidayPlanInForce, style: AppTypography.eyebrow),
              const SizedBox(height: 10),
              if (current == null)
                Text(
                  pattern == null ? l.holidayPlanNoPattern : l.holidayPlanNone,
                  style: const TextStyle(fontSize: 13.5, color: AppColors.ink2),
                )
              else
                HolidayPlanSummary(
                  spec: current,
                  startDate: widget.holiday.startDate,
                  endDate: widget.holiday.endDate,
                  markers: markers,
                  colors: colors,
                ),
              if (past) ...[
                const SizedBox(height: 10),
                Text(
                  l.holidayPlanPast,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
              // Pendant une discussion, on répond à la proposition : le planning en vigueur
              // ne se modifie plus directement (le serveur le refuse, V-7).
              if (editable &&
                  discussion == null &&
                  pattern != null &&
                  (canEdit || plan.canNegotiate)) ...[
                const SizedBox(height: 12),
                FilledButton(
                  key: const ValueKey('holiday-plan-edit'),
                  onPressed: _busy ? null : () => _openEditor(current),
                  child: Text(
                    current == null ? l.holidayPlanPlan : l.holidayPlanEdit,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Constraints(
          holiday: widget.holiday,
          canWrite: plan.canNegotiate && editable,
          me: me,
        ),
      ],
    );
  }

  List<Widget> _discussionActions(
    AppL10n l,
    api.HolidayPlan plan,
    api.HolidayPlanDiscussion discussion,
    String otherName,
  ) {
    final last = discussion.versions.last;
    final lastSpec = HolidayPlanSpec.fromJson(last.plan);
    final awaitingMe = plan.state == 'awaiting_me';
    return [
      if (awaitingMe)
        FilledButton(
          key: const ValueKey('holiday-plan-accept'),
          onPressed: _busy
              ? null
              : () => _act(
                  title: l.holidayPlanProposalAccept,
                  body: l.holidayPlanProposalAcceptConfirm(
                    widget.holiday.label,
                  ),
                  confirmLabel: l.holidayPlanProposalAccept,
                  confirmKey: const ValueKey('holiday-plan-accept-confirm'),
                  // Le numéro est celui que l'utilisateur a sous les yeux : si l'autre parent
                  // a renvoyé une version entre-temps, le serveur refuse (409).
                  call: (r) => r.accept(_holidayId, last.number),
                  done: l.holidayPlanProposalAccepted,
                ),
          child: Text(l.holidayPlanProposalAccept),
        ),
      if (awaitingMe) const SizedBox(height: 8),
      OutlinedButton(
        key: const ValueKey('holiday-plan-reply'),
        onPressed: _busy ? null : () => _openEditor(lastSpec),
        child: Text(
          awaitingMe ? l.holidayPlanProposalReply : l.holidayPlanProposalAmend,
        ),
      ),
      TextButton(
        key: const ValueKey('holiday-plan-close'),
        onPressed: _busy
            ? null
            : () => _act(
                title: l.holidayPlanProposalClose,
                body: l.holidayPlanProposalCloseConfirm,
                confirmLabel: l.holidayPlanProposalClose,
                confirmKey: const ValueKey('holiday-plan-close-confirm'),
                destructive: true,
                call: (r) => r.close(_holidayId),
                done: l.holidayPlanProposalClosed,
              ),
        child: Text(l.holidayPlanProposalClose),
      ),
    ];
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.catOtherSoft,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: AppColors.ink2),
      ),
    );
  }
}

/// Le fil d'une proposition, version par version, la plus récente en dernier.
class _Thread extends StatelessWidget {
  const _Thread({
    required this.holiday,
    required this.discussion,
    required this.me,
    required this.markers,
    required this.colors,
  });

  final api.SchoolHoliday holiday;
  final api.HolidayPlanDiscussion discussion;
  final String? me;
  final ParentMarkers markers;
  final CustodySlotColors colors;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final versions = discussion.versions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.holidayPlanProposalTitle, style: AppTypography.eyebrow),
        const SizedBox(height: 4),
        Text(
          l.holidayPlanProposalIntro,
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
        for (var i = 0; i < versions.length; i++) ...[
          const SizedBox(height: 10),
          _VersionCard(
            key: ValueKey('holiday-plan-version-${versions[i].number}'),
            holiday: holiday,
            version: versions[i],
            first: i == 0,
            latest: i == versions.length - 1,
            me: me,
            markers: markers,
            colors: colors,
          ),
        ],
      ],
    );
  }
}

class _VersionCard extends StatelessWidget {
  const _VersionCard({
    required this.holiday,
    required this.version,
    required this.first,
    required this.latest,
    required this.me,
    required this.markers,
    required this.colors,
    super.key,
  });

  final api.SchoolHoliday holiday;
  final api.HolidayPlanDiscussionVersionsItem version;
  final bool first;
  final bool latest;
  final String? me;
  final ParentMarkers markers;
  final CustodySlotColors colors;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final author = version.authorMembershipId == null
        ? l.holidayPlanProposalByFormer
        : version.authorMembershipId == me
        ? l.holidayPlanProposalByMe
        : l.holidayPlanProposalBy(
            planParentName(l, markers, version.authorSlot),
          );
    final note = version.note;

    return AppCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      // Seule la dernière version peut être acceptée : c'est elle qu'on distingue.
      border: latest ? AppColors.accent : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.holidayPlanProposalVersion(version.number),
            style: AppTypography.textTheme.bodyLarge,
          ),
          Text(
            '$author · ${DateLabels.isoDayMonthYear(l.localeName, CivilDate.ymd(version.sentAt))}',
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.field),
              ),
              child: Text(
                note,
                style: const TextStyle(fontSize: 14, color: AppColors.ink),
              ),
            ),
          ],
          const SizedBox(height: 10),
          HolidayPlanSummary(
            spec: HolidayPlanSpec.fromJson(version.plan),
            startDate: holiday.startDate,
            endDate: holiday.endDate,
            markers: markers,
            colors: colors,
          ),
          const SizedBox(height: 8),
          Text(
            l.holidayPlanCounts(
              planParentName(l, markers, 'A'),
              version.countA,
              planParentName(l, markers, 'B'),
              version.countB,
            ),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.ink2,
            ),
          ),
          const SizedBox(height: 8),
          HolidayPlanChanges(
            title: first
                ? l.holidayPlanProposalChangesCurrent
                : l.holidayPlanProposalChangesSince,
            empty: l.holidayPlanProposalSame,
            changes: [
              for (final c in version.changes)
                (
                  start: c.startDate,
                  end: c.endDate,
                  from: c.fromSlot,
                  to: c.toSlot,
                ),
            ],
            markers: markers,
          ),
        ],
      ),
    );
  }
}

/// Contraintes notées sur la période : un camp, un mariage, un séjour. Elles n'agissent pas sur
/// la garde — elles se lisent en planifiant.
class _Constraints extends ConsumerWidget {
  const _Constraints({
    required this.holiday,
    required this.canWrite,
    required this.me,
  });

  final api.SchoolHoliday holiday;
  final bool canWrite;
  final String? me;

  static String kindLabel(AppL10n l, String kind) => switch (kind) {
    'stay' => l.holidayConstraintKindStay,
    'event' => l.holidayConstraintKindEvent,
    _ => l.holidayConstraintKindOther,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final async = ref.watch(holidayConstraintsProvider(holiday.id));
    // Refus (rôle enfant) ou hors ligne sans cache : la section s'efface, elle n'est pas une erreur
    // du planning.
    final result = async.maybeWhen(data: (r) => r, orElse: () => null);
    if (result == null || !result.available) return const SizedBox.shrink();

    final children = ref
        .watch(familyChildrenProvider)
        .maybeWhen(data: (c) => c, orElse: () => const <api.Child>[]);
    final members = ref
        .watch(familyMembersProvider)
        .maybeWhen(data: (m) => m, orElse: () => const <api.Member>[]);

    String who(String? childId) {
      for (final c in children) {
        if (c.id == childId) return c.firstName;
      }
      return l.holidayConstraintWholeFamily;
    }

    String? authorName(String? membershipId) {
      for (final m in members) {
        if (m.id == membershipId) {
          final name = m.fullName ?? '';
          return name.isNotEmpty ? name : m.email;
        }
      }
      return null;
    }

    return AppCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.holidayConstraintTitle, style: AppTypography.eyebrow),
          const SizedBox(height: 4),
          Text(
            l.holidayConstraintIntro,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          if (result.items.isEmpty)
            Text(
              l.holidayConstraintEmpty,
              style: const TextStyle(fontSize: 13.5, color: AppColors.ink2),
            )
          else
            for (final c in result.items)
              _ConstraintTile(
                key: ValueKey('holiday-constraint-${c.id}'),
                constraint: c,
                subtitle:
                    '${kindLabel(l, c.kind)} · ${who(c.childId)} · '
                    '${DateLabels.isoRange(l.localeName, c.startDate, c.endDate)}',
                needsCustody: !c.needsCustody
                    ? null
                    : authorName(c.authorMembershipId) == null
                    ? l.holidayConstraintNeedsCustodyFormer
                    : l.holidayConstraintNeedsCustody(
                        authorName(c.authorMembershipId)!,
                      ),
                // Chacun retire les siennes ; une contrainte orpheline (auteur parti) reste
                // retirable par un parent du rythme — même règle que le serveur.
                removable:
                    canWrite &&
                    (c.authorMembershipId == null ||
                        c.authorMembershipId == me),
                holidayId: holiday.id,
              ),
          if (canWrite) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('holiday-constraint-add'),
              onPressed: () async {
                final providers = context.providers;
                final added = await showModalBottomSheet<bool>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => _ConstraintSheet(holiday: holiday),
                );
                if (added ?? false) {
                  providers.invalidate(holidayConstraintsProvider(holiday.id));
                }
              },
              icon: const Icon(Icons.add, size: 18),
              label: Text(l.holidayConstraintAddTitle),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConstraintTile extends ConsumerWidget {
  const _ConstraintTile({
    required this.constraint,
    required this.subtitle,
    required this.needsCustody,
    required this.removable,
    required this.holidayId,
    super.key,
  });

  final api.HolidayConstraint constraint;
  final String subtitle;
  final String? needsCustody;
  final bool removable;
  final String holidayId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 38,
            margin: const EdgeInsets.only(top: 2, right: 10),
            decoration: BoxDecoration(
              color: AppColors.linked,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  constraint.label,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                  ),
                ),
                if (needsCustody != null)
                  Text(
                    needsCustody!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.ink2,
                    ),
                  ),
              ],
            ),
          ),
          if (removable)
            IconButton(
              key: ValueKey('holiday-constraint-remove-${constraint.id}'),
              tooltip: l.holidayConstraintRemove(constraint.label),
              icon: const Icon(Icons.close, size: 20),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final providers = context.providers;
                final repository = ref.read(holidayPlanRepositoryProvider);
                final confirmed = await confirmAction(
                  context,
                  title: l.holidayConstraintRemoveTitle,
                  body: l.holidayConstraintRemoveConfirm,
                  confirmLabel: l.holidayConstraintRemoveAction,
                  confirmKey: const ValueKey(
                    'holiday-constraint-remove-confirm',
                  ),
                  destructive: true,
                );
                if (!confirmed) return;
                try {
                  await repository.deleteConstraint(constraint.id);
                  messenger.showSnackBar(
                    SnackBar(content: Text(l.holidayConstraintRemoved)),
                  );
                } on ApiException catch (e) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(e.localized(l))),
                  );
                }
                providers.invalidate(holidayConstraintsProvider(holidayId));
              },
            ),
        ],
      ),
    );
  }
}

/// Feuille de saisie d'une contrainte. Hors ligne, elle part dans la file d'attente.
class _ConstraintSheet extends ConsumerStatefulWidget {
  const _ConstraintSheet({required this.holiday});

  final api.SchoolHoliday holiday;

  @override
  ConsumerState<_ConstraintSheet> createState() => _ConstraintSheetState();
}

class _ConstraintSheetState extends ConsumerState<_ConstraintSheet> {
  final _label = TextEditingController();
  String _kind = 'stay';
  String? _childId;
  late DateTime _start;
  late DateTime _end;
  bool _needsCustody = false;
  bool _saving = false;
  String? _error;

  DateTime get _first => CivilDate.of(widget.holiday.startDate)!;
  DateTime get _last => CivilDate.of(widget.holiday.endDate)!;

  @override
  void initState() {
    super.initState();
    _start = _first;
    _end = _last;
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool start}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      // Une contrainte peut déborder de la période (un séjour commencé avant) : on laisse une
      // marge, le serveur vérifie qu'elle la recoupe.
      firstDate: _first.subtract(const Duration(days: 31)),
      lastDate: _last.add(const Duration(days: 31)),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
        if (_end.isBefore(_start)) _end = _start;
      } else {
        _end = picked;
        if (_start.isAfter(_end)) _start = _end;
      }
    });
  }

  Future<void> _submit() async {
    final l = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final label = _label.text.trim();
    if (label.isEmpty) {
      setState(() => _error = l.holidayConstraintLabelRequired);
      return;
    }
    final family = ref.read(familyContextProvider);
    final userId = ref.read(currentUserIdProvider);
    if (family == null || userId == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(holidayPlanRepositoryProvider)
          .createConstraint(
            userId,
            family.familyId,
            widget.holiday.id,
            kind: _kind,
            label: label,
            childId: _childId,
            startDate: CivilDate.format(_start),
            endDate: CivilDate.format(_end),
            needsCustody: _needsCustody,
          );
      messenger.showSnackBar(SnackBar(content: Text(l.holidayConstraintAdded)));
      navigator.pop(true);
    } on OutboxQueuedException {
      messenger.showSnackBar(SnackBar(content: Text(l.offlineQueued)));
      navigator.pop(false);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = e.localized(l);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final locale = l.localeName;
    final children = ref
        .watch(familyChildrenProvider)
        .maybeWhen(data: (c) => c, orElse: () => const <api.Child>[]);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.holidayConstraintAddTitle,
              style: AppTypography.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            // Invariant produit : aucune donnée de santé, et l'avertissement reste sous les yeux
            // partout où un texte libre touche aux enfants.
            _Notice(l.holidayConstraintHealthWarning),
            const SizedBox(height: 12),
            if (_error != null) ...[
              ErrorBanner(_error!),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const ValueKey('holiday-constraint-label'),
              controller: _label,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.holidayConstraintLabel,
                hintText: l.holidayConstraintLabelHint,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: const ValueKey('holiday-constraint-kind'),
              initialValue: _kind,
              decoration: InputDecoration(
                labelText: l.holidayConstraintKindLabel,
              ),
              items: [
                for (final kind in const ['stay', 'event', 'other'])
                  DropdownMenuItem(
                    value: kind,
                    child: Text(_Constraints.kindLabel(l, kind)),
                  ),
              ],
              onChanged: (v) => setState(() => _kind = v ?? _kind),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              key: const ValueKey('holiday-constraint-who'),
              initialValue: _childId,
              decoration: InputDecoration(labelText: l.holidayConstraintWho),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(l.holidayConstraintWholeFamily),
                ),
                for (final c in children)
                  DropdownMenuItem(value: c.id, child: Text(c.firstName)),
              ],
              onChanged: (v) => setState(() => _childId = v),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.holidayConstraintStart),
              trailing: Text(DateLabels.longDate(locale, _start)),
              onTap: () => _pick(start: true),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.holidayConstraintEnd),
              trailing: Text(DateLabels.longDate(locale, _end)),
              onTap: () => _pick(start: false),
            ),
            SwitchListTile(
              key: const ValueKey('holiday-constraint-needs-custody'),
              contentPadding: EdgeInsets.zero,
              title: Text(l.holidayConstraintNeedsCustodyLabel),
              value: _needsCustody,
              onChanged: (v) => setState(() => _needsCustody = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const ValueKey('holiday-constraint-submit'),
              onPressed: _saving ? null : _submit,
              child: Text(l.holidayConstraintAdd),
            ),
          ],
        ),
      ),
    );
  }
}
