import 'package:material_ui/material_ui.dart';

import '../../../api/generated/exports.dart' as api;
import '../../../core/sync/pending_local.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../core/widgets/initial_avatar.dart';
import '../../../l10n/app_localizations.dart';
import 'messages_format.dart';
import 'topic_card.dart' show MessagesChip;

/// Actions du menu ⋯ d'un mot.
enum MemoAction { follow, copy }

/// Carte d'un **mot** du quotidien (refonte §9).
///
/// Les réponses sont repliées dans un `ExpansionTile` — dépliées d'office quand l'une n'a pas été
/// lue (le web fait de même avec `<details open>`). « Bien noté » n'est offert qu'à qui le peut
/// (`canAcknowledge` : pas l'auteur, pas déjà fait) ; l'auteur, lui, voit qui l'a dit.
class MemoCard extends StatefulWidget {
  const MemoCard({
    required this.memo,
    required this.separatorDay,
    required this.myMembershipId,
    required this.onAcknowledge,
    required this.onReply,
    required this.onAction,
    super.key,
  });

  final api.Exchange memo;
  final DateTime separatorDay;
  final String? myMembershipId;
  final VoidCallback onAcknowledge;

  /// Envoie une réponse ; `true` si elle est partie (ou mise en file), pour vider le champ.
  final Future<bool> Function(String text) onReply;
  final void Function(MemoAction action) onAction;

  @override
  State<MemoCard> createState() => _MemoCardState();
}

class _MemoCardState extends State<MemoCard> {
  final _reply = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _reply.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final sent = await widget.onReply(text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (sent) _reply.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final memo = widget.memo;
    final pending = PendingLocal.isPending(memo.id);
    final mine =
        widget.myMembershipId != null &&
        memo.authorMembershipId == widget.myMembershipId;
    final author = mine
        ? l.messagesYou
        : (memo.authorName ?? l.exchangeAnonymous);
    final at = localInstant(memo.createdAt);
    final replies = memo.messages ?? const <api.MessageView>[];
    final acked = memo.acknowledgedBy ?? const <api.AcknowledgementView>[];
    final ackNames = [
      for (final a in acked)
        a.membershipId == widget.myMembershipId ? l.messagesYou : a.name,
      if (memo.myAcknowledgedAt != null &&
          !acked.any((a) => a.membershipId == widget.myMembershipId))
        l.messagesYou,
    ];
    final unread = memo.hasUnread && !mine && !pending;

    return AppCard(
      key: ValueKey('memo-card-${memo.id}'),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 8),
      border: unread ? AppColors.accentSoft2 : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialAvatar.from(
                hexColor: memo.authorColor,
                label: memo.authorName ?? author,
                size: 28,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  author[0].toUpperCase() + author.substring(1),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              if (at != null)
                Text(
                  memoStamp(l, at, widget.separatorDay),
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              const SizedBox(width: 6),
              if (memo.childName != null) MessagesChip(label: memo.childName!),
              if (unread) ...[
                const SizedBox(width: 6),
                Semantics(
                  label: l.messagesUnreadSemantics,
                  child: MessagesChip(
                    key: const ValueKey('memo-new'),
                    label: l.messagesNew,
                    strong: true,
                  ),
                ),
              ],
              const Spacer(),
              if (!pending)
                PopupMenuButton<MemoAction>(
                  key: ValueKey('memo-menu-${memo.id}'),
                  tooltip: l.messagesMore,
                  icon: const Icon(Icons.more_horiz, color: AppColors.muted),
                  onSelected: widget.onAction,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      key: const ValueKey('memo-menu-follow'),
                      value: MemoAction.follow,
                      child: Text(l.messagesMenuFollow),
                    ),
                    PopupMenuItem(
                      key: const ValueKey('memo-menu-copy'),
                      value: MemoAction.copy,
                      child: Text(l.messagesMenuCopy),
                    ),
                  ],
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(36, 4, 8, 0),
            child: Text(
              memo.body ?? '',
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: AppColors.ink,
              ),
            ),
          ),
          if (pending)
            Padding(
              padding: const EdgeInsets.fromLTRB(36, 8, 8, 4),
              child: Text(
                l.messagesPending,
                key: const ValueKey('memo-pending'),
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            )
          else ...[
            Theme(
              // Ni trait de séparation ni marge propre : le repli s'inscrit dans la carte.
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: PageStorageKey('memo-replies-${memo.id}'),
                initiallyExpanded: memo.unreadReplyCount > 0,
                tilePadding: const EdgeInsets.only(left: 36, right: 8),
                childrenPadding: const EdgeInsets.only(left: 36, right: 8),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                title: Text(
                  replies.isEmpty
                      ? l.messagesReply
                      : l.messagesReplies(
                          replies.length,
                          replies.last.authorMembershipId ==
                                  widget.myMembershipId
                              ? l.messagesYou
                              : (replies.last.authorName ??
                                    l.exchangeAnonymous),
                        ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentStrong,
                  ),
                ),
                children: [
                  for (final r in replies)
                    _Reply(
                      reply: r,
                      mine: r.authorMembershipId == widget.myMembershipId,
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: ValueKey('memo-reply-field-${memo.id}'),
                          controller: _reply,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: l.messagesReplyHint,
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        key: ValueKey('memo-reply-send-${memo.id}'),
                        tooltip: l.messagesComposerSend,
                        onPressed: _sending ? null : _send,
                        icon: const Icon(Icons.send, color: AppColors.accent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 36, right: 8),
              child: Row(
                children: [
                  if (ackNames.isNotEmpty)
                    Expanded(
                      child: Text(
                        l.messagesAcknowledged(ackNames.join(', ')),
                        key: const ValueKey('memo-acked'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.positiveStrong,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  if (memo.canAcknowledge)
                    TextButton.icon(
                      key: ValueKey('memo-ack-${memo.id}'),
                      onPressed: widget.onAcknowledge,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                      ),
                      icon: const Icon(Icons.check, size: 18),
                      label: Text(l.messagesAcknowledge),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Reply extends StatelessWidget {
  const _Reply({required this.reply, required this.mine});

  final api.MessageView reply;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final pending = PendingLocal.isPending(reply.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InitialAvatar.from(
            hexColor: reply.authorColor,
            label: reply.authorName ?? l.exchangeAnonymous,
            size: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mine
                      ? l.messagesYou
                      : (reply.authorName ?? l.exchangeAnonymous),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink2,
                  ),
                ),
                Text(
                  reply.text,
                  style: const TextStyle(fontSize: 14, color: AppColors.ink),
                ),
                if (pending)
                  Text(
                    l.messagesPending,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
