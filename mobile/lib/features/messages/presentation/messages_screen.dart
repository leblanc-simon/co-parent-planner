import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoSlidingSegmentedControl;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/generated/exports.dart' as api;
import '../../../core/error/api_exception.dart';
import '../../../core/error/error_text.dart';
import '../../../core/session/session_scope.dart';
import '../../../core/sync/outbox_queued_exception.dart';
import '../../../core/sync/pending_local.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/util/civil_date.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../../children/data/children_repository.dart';
import '../../family/application/family_context.dart';
import '../../members/data/members_repository.dart';
import '../application/exchange_headline.dart';
import '../application/exchanges_realtime.dart';
import '../data/exchanges_repository.dart';
import 'exchange_detail_screen.dart';
import 'memo_card.dart';
import 'messages_format.dart';
import 'topic_card.dart';
import 'topic_sheet.dart';

/// Segment affiché par l'écran Messages.
enum MessagesSegment { daily, topics }

/// Écran Messages (refonte de la messagerie, `specs/refonte-messagerie-2026-12.md` §9).
///
/// Deux vues sous un segment : **Au quotidien** (les mots, groupés par jour, composeur fixé en bas)
/// et **À suivre** (les sujets, rangés par horizon de date). Le rôle enfant ne voit pas les mots
/// (M-3) : l'écran se réduit pour lui à « À suivre », sans segment.
///
/// Temps réel : abonnement aux topics des sujets et des mots tant que l'écran est monté. Les mots
/// affichés non lus sont marqués lus par un appel silencieux (X5), sans retirer leur pastille
/// « Nouveau » sous les yeux de qui les lit.
class MessagesScreen extends ConsumerStatefulWidget {
  const MessagesScreen({
    this.initialSegment = MessagesSegment.daily,
    super.key,
  });

  final MessagesSegment initialSegment;

  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  late MessagesSegment _segment = widget.initialSegment;
  final _composer = TextEditingController();
  String? _childId;
  bool _sending = false;
  final _markedRead = <String>{};

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  // ───────────────────────── actions ─────────────────────────

  ({String userId, String familyId})? get _scope {
    final family = ref.read(familyContextProvider);
    final userId = ref.read(currentUserIdProvider);
    if (family == null || userId == null) return null;
    return (userId: userId, familyId: family.familyId);
  }

  void _refreshFeed() {
    ref
      ..invalidate(familyMemosProvider)
      ..invalidate(pendingMemosProvider)
      ..invalidate(messagesAttentionProvider);
  }

  /// Exécute un geste du flux et en dit l'issue ; `true` s'il est parti (ou mis en file).
  Future<bool> _run(Future<void> Function() action, String done) async {
    final l = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(done)));
      return true;
    } on OutboxQueuedException {
      messenger.showSnackBar(SnackBar(content: Text(l.offlineQueued)));
      return true;
    } on ApiException catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
      }
      return false;
    } finally {
      _refreshFeed();
    }
  }

  Future<void> _sendMemo() async {
    final text = _composer.text.trim();
    final scope = _scope;
    if (text.isEmpty || scope == null || _sending) return;
    setState(() => _sending = true);
    final sent = await _run(
      () => ref
          .read(exchangesRepositoryProvider)
          .createMemo(
            scope.userId,
            scope.familyId,
            body: text,
            childId: _childId,
          ),
      AppL10n.of(context).messagesMemoSent,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (sent) _composer.clear();
  }

  Future<bool> _reply(api.Exchange memo, String text) async {
    final scope = _scope;
    if (scope == null) return false;
    return _run(
      () => ref
          .read(exchangesRepositoryProvider)
          .reply(scope.userId, scope.familyId, memo.id, text),
      AppL10n.of(context).messagesReplySent,
    );
  }

  Future<void> _acknowledge(api.Exchange memo) async {
    final scope = _scope;
    if (scope == null) return;
    await _run(
      () => ref
          .read(exchangesRepositoryProvider)
          .acknowledge(scope.userId, scope.familyId, memo.id),
      AppL10n.of(context).messagesAcknowledge,
    );
  }

  void _memoAction(api.Exchange memo, MemoAction action) {
    switch (action) {
      case MemoAction.follow:
        showTopicSheet(context, promote: memo);
      case MemoAction.copy:
        Clipboard.setData(ClipboardData(text: memo.body ?? ''));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppL10n.of(context).messagesCopied)),
        );
    }
  }

  /// X5 — les mots non lus affichés sont marqués lus, une fois, sans bruit.
  void _markDisplayedRead(List<api.Exchange> memos, String? me) {
    final toMark = [
      for (final m in memos)
        if (m.hasUnread &&
            m.authorMembershipId != me &&
            !PendingLocal.isPending(m.id) &&
            _markedRead.add(m.id))
          m.id,
    ];
    if (toMark.isEmpty) return;
    final repo = ref.read(exchangesRepositoryProvider);
    Future.wait(toMark.map(repo.markRead)).then((_) {
      if (mounted) ref.invalidate(messagesAttentionProvider);
    });
  }

  void _openTopic(api.Exchange topic) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ExchangeDetailScreen(exchangeId: topic.id),
    ),
  );

  // ───────────────────────── rendu ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final members = ref
        .watch(familyMembersProvider)
        .maybeWhen(data: (m) => m, orElse: () => const <api.Member>[]);
    final self = members.where((m) => m.self).firstOrNull;
    // Inconnu tant que les membres chargent : on suppose un adulte, le serveur filtre de toute façon.
    final canSeeMemos = self?.role != 'child';
    ref
      ..watch(exchangesListSignalProvider)
      ..watch(memosSignalProvider(canSeeMemos));

    final topicsAsync = ref.watch(familyExchangesProvider);
    final openTopics = topicsAsync.maybeWhen(
      data: (all) => all.where((t) => t.status == 'open').toList(),
      orElse: () => const <api.Exchange>[],
    );
    final segment = canSeeMemos ? _segment : MessagesSegment.topics;

    return Scaffold(
      appBar: AppBar(title: Text(l.messagesTitle)),
      body: SafeArea(
        child: Column(
          children: [
            if (canSeeMemos)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: CupertinoSlidingSegmentedControl<MessagesSegment>(
                    key: const ValueKey('messages-segment'),
                    groupValue: segment,
                    onValueChanged: (v) {
                      if (v != null) setState(() => _segment = v);
                    },
                    children: {
                      MessagesSegment.daily: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(l.messagesSegmentDaily),
                      ),
                      MessagesSegment.topics: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(l.messagesSegmentTopics(openTopics.length)),
                      ),
                    },
                  ),
                ),
              ),
            Expanded(
              child: switch (segment) {
                MessagesSegment.daily => _dailyView(l, openTopics, self),
                MessagesSegment.topics => _topicsView(l, topicsAsync),
              },
            ),
            if (segment == MessagesSegment.daily &&
                !ref.watch(memosArchivedProvider))
              _composerBar(l, members),
          ],
        ),
      ),
    );
  }

  Widget _dailyView(
    AppL10n l,
    List<api.Exchange> openTopics,
    api.Member? self,
  ) {
    final memosAsync = ref.watch(familyMemosProvider);
    final archived = ref.watch(memosArchivedProvider);
    final now = DateTime.now();
    final next = openTopics
        .where((t) => t.horizon == 'overdue' || t.horizon == 'this_week')
        .firstOrNull;

    return memosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(20),
        child: ErrorBanner(errorText(context, e)),
      ),
      data: (memos) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _markDisplayedRead(memos, self?.id),
        );
        final groups = groupByDay(memos);

        return RefreshIndicator(
          onRefresh: () async {
            _refreshFeed();
            await ref.read(familyMemosProvider.future);
          },
          child: ListView(
            key: const PageStorageKey('messages-daily'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              if (next != null && !archived)
                _NextTopicBanner(
                  topic: next,
                  now: now,
                  onTap: () =>
                      setState(() => _segment = MessagesSegment.topics),
                ),
              if (archived)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l.messagesArchivedTitle.toUpperCase(),
                    style: AppTypography.eyebrow,
                  ),
                ),
              if (memos.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      archived ? l.messagesArchivedEmpty : l.messagesFeedEmpty,
                    ),
                  ),
                ),
              for (final group in groups) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                  child: Text(
                    dayLabel(l, group.day, now).toUpperCase(),
                    style: AppTypography.eyebrow,
                  ),
                ),
                for (final memo in group.memos)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: MemoCard(
                      memo: memo,
                      separatorDay: group.day,
                      myMembershipId: self?.id,
                      onAcknowledge: () => _acknowledge(memo),
                      onReply: (text) => _reply(memo, text),
                      onAction: (a) => _memoAction(memo, a),
                    ),
                  ),
              ],
              Center(
                child: TextButton(
                  key: const ValueKey('messages-archived-toggle'),
                  onPressed: () =>
                      ref.read(memosArchivedProvider.notifier).state =
                          !archived,
                  child: Text(
                    archived ? l.messagesHideArchived : l.messagesShowArchived,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _topicsView(AppL10n l, AsyncValue<List<api.Exchange>> topicsAsync) {
    final now = DateTime.now();

    return topicsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(20),
        child: ErrorBanner(errorText(context, e)),
      ),
      data: (all) {
        final open = all.where((t) => t.status == 'open').toList();
        final settled = recentlySettled(all, now);

        return RefreshIndicator(
          onRefresh: () async {
            ref
              ..invalidate(familyExchangesProvider)
              ..invalidate(messagesAttentionProvider);
            await ref.read(familyExchangesProvider.future);
          },
          child: ListView(
            key: const PageStorageKey('messages-topics'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              Text(
                l.messagesTopicsIntro,
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const ValueKey('messages-new-topic'),
                onPressed: () => showTopicSheet(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                ),
                icon: const Icon(Icons.add),
                label: Text(l.messagesNewTopic),
              ),
              if (open.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: Text(l.messagesTopicsEmpty)),
                ),
              for (final horizon in horizonOrder)
                if (open.where((t) => (t.horizon ?? 'undated') == horizon)
                    case final group when group.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                    child: Text(
                      horizonLabel(l, horizon).toUpperCase(),
                      key: ValueKey('horizon-$horizon'),
                      style: AppTypography.eyebrow.copyWith(
                        color: horizon == 'overdue'
                            ? AppColors.accentStrong
                            : null,
                      ),
                    ),
                  ),
                  for (final topic in group)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TopicCard(
                        topic: topic,
                        now: now,
                        onTap: () => _openTopic(topic),
                      ),
                    ),
                ],
              if (settled.isNotEmpty)
                ExpansionTile(
                  key: const ValueKey('messages-settled'),
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    '${l.messagesSettledRecently} (${settled.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink2,
                    ),
                  ),
                  children: [
                    for (final topic in settled)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TopicCard(
                          topic: topic,
                          now: now,
                          onTap: () => _openTopic(topic),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _composerBar(AppL10n l, List<api.Member> members) {
    final children = ref
        .watch(familyChildrenProvider)
        .maybeWhen(data: (c) => c, orElse: () => const <api.Child>[]);
    final recipients = [
      for (final m in members)
        if (!m.self && (m.role == 'parent' || m.role == 'step_parent'))
          m.fullName ?? m.email ?? '',
    ].where((n) => n.isNotEmpty).join(', ');

    return Material(
      color: AppColors.glassNav,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (children.isNotEmpty)
              SizedBox(
                height: 36,
                child: ListView(
                  key: const ValueKey('composer-children'),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _ChildChoice(
                      label: l.messagesWholeFamily,
                      selected: _childId == null,
                      onTap: () => setState(() => _childId = null),
                    ),
                    for (final c in children)
                      _ChildChoice(
                        label: c.firstName,
                        selected: _childId == c.id,
                        onTap: () => setState(() => _childId = c.id),
                      ),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  key: const ValueKey('composer-follow'),
                  tooltip: l.messagesComposerFollow,
                  onPressed: () => showTopicSheet(
                    context,
                    body: _composer.text.trim(),
                    childId: _childId,
                  ),
                  icon: const Icon(Icons.event_outlined, color: AppColors.ink2),
                ),
                Expanded(
                  child: TextField(
                    key: const ValueKey('composer-field'),
                    controller: _composer,
                    minLines: 1,
                    maxLines: 5,
                    maxLength: 5000,
                    buildCounter: (
                      _, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => null,
                    decoration: InputDecoration(
                      hintText: recipients.isEmpty
                          ? l.messagesComposerHintFamily
                          : l.messagesComposerHint(recipients),
                      isDense: true,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('composer-send'),
                  tooltip: l.messagesComposerSend,
                  onPressed: _sending ? null : _sendMemo,
                  icon: const Icon(Icons.send, color: AppColors.accent),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bandeau du prochain sujet (en retard ou cette semaine) en tête du flux : ce qui engage la
/// semaine ne doit pas se perdre sous les petits mots. Le tap bascule sur « À suivre ».
class _NextTopicBanner extends StatelessWidget {
  const _NextTopicBanner({
    required this.topic,
    required this.now,
    required this.onTap,
  });

  final api.Exchange topic;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final date = topicAnchorDate(topic);
    final parsed = date == null ? null : CivilDate.of(date);
    final relative = parsed == null ? null : relativeFuture(l, parsed, now);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        key: const ValueKey('messages-next-topic'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.accentSoft,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.accentSoft2),
          ),
          child: Row(
            children: [
              TopicDateTile(date: date, now: now, soon: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.messagesNextTopic.toUpperCase(),
                      style: AppTypography.eyebrow.copyWith(
                        color: AppColors.accentStrong,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      topic.headline,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    if (relative != null)
                      Text(
                        relative,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildChoice extends StatelessWidget {
  const _ChildChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.ink,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.ink2,
          fontWeight: FontWeight.w600,
        ),
        showCheckmark: false,
      ),
    );
  }
}
