import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/generated/exports.dart' as api;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../core/util/civil_date.dart';
import '../../../core/util/date_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../application/exchange_headline.dart';
import 'messages_format.dart';

/// Carte d'un sujet « À suivre » (refonte §9) : vignette date, titre, type et enfant, ligne d'état.
/// Le tap ouvre le détail.
class TopicCard extends StatelessWidget {
  const TopicCard({
    required this.topic,
    required this.now,
    required this.onTap,
    super.key,
  });

  final api.Exchange topic;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final state = topic.status == 'open'
        ? topicStateLine(l, topic)
        : (topic.status == 'decided' ? l.messagesDecided : l.messagesSettled);
    final urgent =
        topic.horizon == 'overdue' || topic.stateKey == 'awaiting_me';
    final positive = topic.status != 'open' || topic.stateKey == 'assigned_to';

    return InkWell(
      key: ValueKey('topic-card-${topic.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TopicDateTile(
              date: topicAnchorDate(topic),
              now: now,
              soon: topic.horizon == 'overdue' || topic.horizon == 'this_week',
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          topic.headline,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      if (topic.hasUnread)
                        Semantics(
                          label: l.messagesUnreadSemantics,
                          child: Container(
                            key: const ValueKey('topic-unread'),
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      MessagesChip(label: topicTypeLabel(l, topic.type)),
                      MessagesChip(
                        label: topic.childName ?? l.messagesWholeFamily,
                      ),
                      if (topic.deadline != null &&
                          topic.concernedStart != null)
                        Text(
                          l.messagesDeadlineShort(
                            DateLabels.isoDayMonth(
                              l.localeName,
                              topic.deadline!,
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                  if (state != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      state,
                      key: const ValueKey('topic-state'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: urgent
                            ? AppColors.accentStrong
                            : positive
                            ? AppColors.positiveStrong
                            : AppColors.ink2,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vignette date d'un sujet : mois abrégé sur un bandeau, jour en grand. Sans date : un tiret.
///
/// Lue par l'assistance comme « 10 avril 2027, dans 4 mois » (§9 accessibilité) : la vignette est
/// graphique, son sens ne doit pas en dépendre.
class TopicDateTile extends StatelessWidget {
  const TopicDateTile({
    required this.date,
    required this.now,
    this.soon = false,
    super.key,
  });

  final String? date;
  final DateTime now;
  final bool soon;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final parsed = date == null ? null : CivilDate.of(date!);
    final band = parsed == null
        ? AppColors.muted2
        : soon
        ? AppColors.accent
        : AppColors.ink2;
    final relative = parsed == null ? null : relativeFuture(l, parsed, now);
    final spoken = parsed == null
        ? l.messagesHorizonUndated
        : relative == null
        ? DateLabels.longDate(l.localeName, parsed)
        : l.messagesDateSemantics(
            DateLabels.longDate(l.localeName, parsed),
            relative,
          );

    return Semantics(
      label: spoken,
      excludeSemantics: true,
      child: Container(
        width: 46,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border2),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: band,
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                parsed == null
                    ? ''
                    : DateFormat.MMM(l.localeName).format(parsed).toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                parsed == null ? '–' : '${parsed.day}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pastille discrète (type, enfant) des cartes de la messagerie.
class MessagesChip extends StatelessWidget {
  const MessagesChip({required this.label, this.strong = false, super.key});

  final String label;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: strong ? AppColors.accent : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: strong ? Colors.white : AppColors.ink2,
        ),
      ),
    );
  }
}
