import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/generated/exports.dart' as api;
import '../../../core/error/api_exception.dart';
import '../../../core/error/error_text.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/util/detached_providers.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../../children/data/children_repository.dart';
import '../../family/application/family_context.dart';
import '../data/exchanges_repository.dart';
import 'messages_format.dart';

/// Ouvre la feuille « Nouveau sujet à suivre », ou « Suivre ce mot jusqu'à une date » quand
/// [promote] désigne un mot (refonte §9 : *sheet* de promotion). [body] et [childId] préremplissent
/// la création depuis la saisie du composeur.
Future<void> showTopicSheet(
  BuildContext context, {
  api.Exchange? promote,
  String? body,
  String? childId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => TopicSheet(promote: promote, body: body, childId: childId),
);

class TopicSheet extends ConsumerStatefulWidget {
  const TopicSheet({this.promote, this.body, this.childId, super.key});

  final api.Exchange? promote;
  final String? body;
  final String? childId;

  @override
  ConsumerState<TopicSheet> createState() => _TopicSheetState();
}

class _TopicSheetState extends ConsumerState<TopicSheet> {
  final _title = TextEditingController();
  late final _body = TextEditingController(text: widget.body ?? '');
  final _options = [TextEditingController(), TextEditingController()];
  String _type = 'discussion';
  late String? _childId = widget.childId;
  DateTime? _concerned;
  DateTime? _deadline;
  bool _busy = false;
  String? _error;

  bool get _promoting => widget.promote != null;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> get _filledOptions => [
    for (final c in _options)
      if (c.text.trim().isNotEmpty) c.text.trim(),
  ];

  bool get _canSubmit =>
      _title.text.trim().isNotEmpty &&
      (_type != 'decision' || _filledOptions.length >= 2);

  Future<void> _pick(DateTime? current, void Function(DateTime) set) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (date == null || !mounted) return;
    setState(() => set(date));
  }

  Future<void> _submit() async {
    final family = ref.read(familyContextProvider);
    if (family == null) return;
    final l = AppL10n.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final providers = context.providers;
    final draft = TopicDraft(
      type: _type,
      title: _title.text.trim(),
      body: _body.text.trim().isEmpty ? null : _body.text.trim(),
      childId: _childId,
      concernedStart: _concerned == null ? null : exchangeDateOnly(_concerned!),
      deadline: _deadline == null ? null : exchangeDateOnly(_deadline!),
      options: _type == 'decision' ? _filledOptions : null,
    );
    final repo = ref.read(exchangesRepositoryProvider);
    try {
      if (_promoting) {
        await repo.promote(widget.promote!.id, draft);
      } else {
        await repo.create(
          family.familyId,
          type: draft.type,
          title: draft.title,
          body: draft.body,
          childId: draft.childId,
          deadline: draft.deadline,
          concernedStart: draft.concernedStart,
          options: draft.options
              ?.map((label) => (label: label, sub: null as String?))
              .toList(),
        );
      }
      providers
        ..invalidate(familyExchangesProvider)
        ..invalidate(familyMemosProvider)
        ..invalidate(pendingMemosProvider)
        ..invalidate(messagesAttentionProvider);
      if (navigator.canPop()) navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _promoting ? l.messagesPromoted : l.messagesTopicCreated,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final children = ref
        .watch(familyChildrenProvider)
        .maybeWhen(data: (c) => c, orElse: () => const <api.Child>[]);

    Widget dateRow(
      String key,
      String label,
      DateTime? value,
      void Function(DateTime?) set,
    ) => ListTile(
      key: ValueKey(key),
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(
        value == null
            ? l.messagesNoDate
            : exchangeDate(l.localeName, exchangeDateOnly(value)),
      ),
      trailing: value == null
          ? const Icon(Icons.event)
          : IconButton(
              tooltip: l.messagesClearDate,
              icon: const Icon(Icons.clear),
              onPressed: () => setState(() => set(null)),
            ),
      onTap: () => _pick(value, set),
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _promoting ? l.messagesPromoteTitle : l.messagesTopicSheetTitle,
                style: AppTypography.textTheme.titleLarge,
              ),
              if (_promoting) ...[
                const SizedBox(height: 10),
                Container(
                  key: const ValueKey('topic-sheet-quote'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      left: BorderSide(color: AppColors.accent, width: 3),
                    ),
                  ),
                  child: Text(
                    widget.promote!.body ?? '',
                    style: const TextStyle(color: AppColors.ink2),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.messagesPromoteHint,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
              const SizedBox(height: 12),
              if (_error != null) ...[
                ErrorBanner(_error!),
                const SizedBox(height: 12),
              ],
              TextField(
                key: const ValueKey('topic-sheet-title'),
                controller: _title,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.messagesFieldTitle),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const ValueKey('topic-sheet-type'),
                initialValue: _type,
                decoration: InputDecoration(labelText: l.messagesFieldType),
                items: [
                  for (final t in const [
                    'discussion',
                    'decision',
                    'todo',
                    'appointment',
                  ])
                    DropdownMenuItem(
                      value: t,
                      child: Text(topicTypeLabel(l, t)),
                    ),
                ],
                onChanged: (v) => setState(() => _type = v ?? 'discussion'),
              ),
              if (!_promoting) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('topic-sheet-body'),
                  controller: _body,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: l.exchangeFieldBody),
                ),
                if (children.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    key: const ValueKey('topic-sheet-child'),
                    initialValue: _childId,
                    decoration: InputDecoration(labelText: l.messagesConcerns),
                    items: [
                      DropdownMenuItem(child: Text(l.messagesWholeFamily)),
                      for (final c in children)
                        DropdownMenuItem(value: c.id, child: Text(c.firstName)),
                    ],
                    onChanged: (v) => setState(() => _childId = v),
                  ),
                ],
              ],
              const SizedBox(height: 4),
              dateRow(
                'topic-sheet-concerned',
                l.messagesFieldConcerned,
                _concerned,
                (d) => _concerned = d,
              ),
              dateRow(
                'topic-sheet-deadline',
                l.messagesFieldDeadline,
                _deadline,
                (d) => _deadline = d,
              ),
              if (_type == 'decision') ...[
                const SizedBox(height: 8),
                Text(l.messagesFieldOptions, style: AppTypography.eyebrow),
                const SizedBox(height: 4),
                for (var i = 0; i < _options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      key: ValueKey('topic-sheet-option-$i'),
                      controller: _options[i],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l.messagesOptionLabel(i + 1),
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const ValueKey('topic-sheet-add-option'),
                    onPressed: () =>
                        setState(() => _options.add(TextEditingController())),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l.messagesAddOption),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('topic-sheet-submit'),
                  onPressed: _busy || !_canSubmit ? null : _submit,
                  child: Text(
                    _promoting ? l.messagesPromoteSubmit : l.messagesOpenTopic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
