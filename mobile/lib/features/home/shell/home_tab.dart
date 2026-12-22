import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../api/generated/exports.dart' as api;
import '../../../core/error/api_exception.dart';
import '../../../core/error/error_text.dart';
import '../../../core/session/session_scope.dart';
import '../../../core/sync/outbox_queued_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/util/civil_date.dart';
import '../../../core/util/date_labels.dart';
import '../../../core/util/detached_providers.dart';
import '../../../core/widgets/initial_avatar.dart';
import '../../../core/widgets/large_title_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/routes.dart';
import '../../agenda/data/agenda_repository.dart';
import '../../agenda/presentation/agenda_screen.dart' show CategoryPill;
import '../../auth/application/auth_controller.dart';
import '../../custody/application/current_custody.dart';
import '../../custody/application/custody_palette.dart';
import '../../auth/application/auth_state.dart';
import '../../messages/application/exchanges_realtime.dart';
import '../../messages/data/exchanges_repository.dart';
import '../../messages/presentation/exchange_detail_screen.dart';
import '../../messages/presentation/messages_format.dart';
import '../../messages/presentation/messages_screen.dart';
import '../../messages/presentation/topic_card.dart';
import '../../family/application/family_context.dart';
import '../../family/presentation/family_switcher.dart';
import '../../members/data/members_repository.dart';
import 'settings_tab.dart';

/// US-HOME-1 : accueil = perspective de la famille active + encarts en etat vide
/// (le contenu reel arrive aux lots metier 2/3/4/6). L'encart « garde » est
/// masque pour une famille unie (`intact`).
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final family = ref.watch(familyContextProvider);
    final auth = ref.watch(authControllerProvider);
    final name = switch (auth) {
      AuthAuthenticated(:final user) =>
        (user.fullName?.isNotEmpty ?? false) ? user.fullName! : user.email,
      _ => '',
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // U1-01/02/03 : eyebrow date + greeting, pilule famille + engrenage.
            LargeTitleHeader(
              eyebrow: DateLabels.dayOfMonth(l.localeName, DateTime.now()),
              title: '${l.homeGreeting}, $name',
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (family != null) ...[
                    _FamilyPill(
                      name: family.familyName,
                      onTap: () => showFamilySwitcher(context, ref),
                    ),
                    const SizedBox(width: 8),
                  ],
                  _SettingsButton(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsTab(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (family != null && !family.isIntact)
              _CustodyHeroCard(
                key: const ValueKey('home-custody-card'),
                title: l.homeCustodyTitle,
                onTap: () => context.go(Routes.custody),
              )
            else if (family != null && family.isIntact)
              _EmptyCard(
                title: l.homeCustodyTitle,
                message: l.homeFamilyIntact,
                positive: true,
              ),
            const SizedBox(height: 16),
            const _UpcomingSection(),
            const SizedBox(height: 16),
            const _ExchangesCard(),
            const SizedBox(height: 16),
            const _TopicsSection(),
            const _PendingMemosSection(),
            _EmptyCard(title: l.homeNotesTitle, message: l.homeNotesEmpty),
          ],
        ),
      ),
    );
  }
}

/// Pilule blanche du sélecteur de famille (U1-02) : nom + double chevron.
class _FamilyPill extends StatelessWidget {
  const _FamilyPill({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const ValueKey('home-family-pill'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 5, 10, 5),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(color: AppColors.border2),
          boxShadow: AppShadows.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppFonts.body,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.unfold_more, size: 16, color: AppColors.muted2),
          ],
        ),
      ),
    );
  }
}

/// Bouton rond « engrenage » d'accès aux Paramètres (U1-03).
class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return InkWell(
      key: const ValueKey('home-settings-button'),
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Tooltip(
        message: l.settingsTitle,
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.card,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border2),
            boxShadow: AppShadows.pill,
          ),
          child: const Icon(
            Icons.settings_outlined,
            size: 19,
            color: AppColors.ink2,
          ),
        ),
      ),
    );
  }
}

/// Carte héro « garde de la semaine » (U1-07/08) : liseré gauche 5px **de la
/// couleur de garde du jour**, rayon `cardLg`.
///
/// Le liseré était figé sur `accent`, la couleur du parent A, et le corps répétait
/// « Ouvrir le planning » : la carte ne disait ni chez qui sont les enfants, ni
/// quand ils changent de foyer (constat C59). Tant que la garde du jour n'est pas
/// connue — chargement, hors-ligne, jour hors de l'horizon généré — la carte reste
/// **neutre** plutôt que d'arborer la couleur d'un parent au hasard.
class _CustodyHeroCard extends ConsumerWidget {
  const _CustodyHeroCard({required this.title, required this.onTap, super.key});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final custody = ref.watch(currentCustodyProvider).value;
    final slot = custody?.slot;
    final parent = switch (custody?.parentName) {
      final String name when name.isNotEmpty => name,
      _ => slot == 'B' ? l.custodyParentB : l.custodyParentA,
    };

    // Liseré à la couleur du parent qui a les enfants, dans la palette DU SPECTATEUR (cdc §8.2).
    final stripe = slot == null
        ? AppColors.border
        : ref.watch(custodyPaletteProvider).forSlot(slot).border;
    final message = switch (slot) {
      null => l.custodyOpen,
      _ when custody!.isSelf => l.homeCustodyWithYou,
      _ => l.homeCustodyWithParent(parent),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.cardLg),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.cardLg),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadii.cardLg),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.soft,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  key: const ValueKey('home-custody-stripe'),
                  width: 5,
                  color: stripe,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title.toUpperCase(),
                                style: AppTypography.eyebrow,
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.muted,
                              size: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          message,
                          // Phrase d'état en Bricolage 21 w600 (maquette), et non
                          // plus une ligne de corps grise.
                          style: slot == null
                              ? const TextStyle(
                                  fontFamily: AppFonts.body,
                                  fontSize: 14,
                                  color: AppColors.muted,
                                )
                              : AppTypography.textTheme.titleLarge,
                        ),
                        if (custody != null && custody.hasHandover) ...[
                          const SizedBox(height: 6),
                          Text(
                            l.custodyHandover(
                              custody.handoverName!,
                              DateLabels.isoDayOfMonth(
                                l.localeName,
                                custody.handoverDate!,
                              ),
                              custody.handoverTime!,
                            ),
                            style: const TextStyle(
                              fontFamily: AppFonts.body,
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.title,
    required this.message,
    this.positive = false,
    this.onTap,
  });

  final String title;
  final String message;
  final bool positive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title.toUpperCase(), style: AppTypography.eyebrow),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          message,
          style: TextStyle(
            fontFamily: AppFonts.body,
            fontSize: 14,
            color: positive ? AppColors.positiveStrong : AppColors.muted,
          ),
        ),
      ],
    );

    if (onTap == null) {
      return AppCard(child: content);
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: AppCard(child: content),
    );
  }
}

/// Carte d'accès aux Messages (US-EX-7, refonte messagerie §9) : une carte sur l'accueil plutôt
/// qu'un onglet supplémentaire (la barre compte déjà jusqu'à cinq onglets, la limite iOS). Porte
/// le badge **« ce qui m'attend »** (§3.3, calculé par le serveur) ; masqué à zéro. Ouvre l'écran
/// Messages par push.
class _ExchangesCard extends ConsumerWidget {
  const _ExchangesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final open = ref
        .watch(messagesAttentionProvider)
        .maybeWhen(data: (n) => n, orElse: () => 0);

    return InkWell(
      key: const ValueKey('home-exchanges-card'),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const MessagesScreen())),
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.messagesTitle.toUpperCase(),
                    style: AppTypography.eyebrow,
                  ),
                ),
                if (open > 0) ...[
                  Container(
                    key: const ValueKey('home-exchanges-badge'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      open > 9 ? '9+' : '$open',
                      semanticsLabel: l.messagesBadge(open),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.muted,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              open > 0 ? l.messagesBadge(open) : l.messagesNothingAwaits,
              style: const TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 14,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Encart « À suivre » (refonte messagerie §13.5, ex-« À décider ensemble ») : les
/// trois prochains sujets ouverts, sous leur horizon (« En retard », « Cette
/// semaine »…), avec la carte de Messages. Masqué sans accès aux échanges (erreur
/// de l'API) ; état vide sinon.
class _TopicsSection extends ConsumerWidget {
  const _TopicsSection();

  static const _shown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final topics = ref.watch(familyExchangesProvider).asData?.value;
    if (topics == null) return const SizedBox.shrink();
    // Temps réel : un sujet ouvert, réglé ou redaté par l'autre parent rafraîchit
    // l'encart (et le badge) sans quitter l'accueil.
    ref.watch(exchangesListSignalProvider);

    void openAll() => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const MessagesScreen(initialSegment: MessagesSegment.topics),
      ),
    );

    // La liste arrive triée par horizon (serveur) : les trois premiers ouverts.
    final next = topics.where((t) => t.status == 'open').take(_shown).toList();
    if (next.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _EmptyCard(
          title: l.homeTopicsTitle,
          message: l.homeTopicsEmpty,
          onTap: openAll,
        ),
      );
    }

    final now = DateTime.now();
    return Padding(
      key: const ValueKey('home-topics'),
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 2, bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.homeTopicsTitle.toUpperCase(),
                    style: AppTypography.eyebrow,
                  ),
                ),
                InkWell(
                  key: const ValueKey('home-topics-all'),
                  onTap: openAll,
                  child: Text(
                    l.homeTopicsAll,
                    style: const TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final horizon in horizonOrder)
            if (next.where((t) => (t.horizon ?? 'undated') == horizon)
                case final group when group.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
                child: Text(
                  horizonLabel(l, horizon),
                  key: ValueKey('home-horizon-$horizon'),
                  style: TextStyle(
                    fontFamily: AppFonts.body,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: horizon == 'overdue'
                        ? AppColors.accentStrong
                        : AppColors.muted,
                  ),
                ),
              ),
              for (final topic in group)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TopicCard(
                    topic: topic,
                    now: now,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ExchangeDetailScreen(exchangeId: topic.id),
                      ),
                    ),
                  ),
                ),
            ],
        ],
      ),
    );
  }
}

/// Encart « Mots à noter » : les mots reçus sans « Bien noté », à noter d'ici. Masqué quand il n'y
/// en a pas, sans accès aux échanges, et pour un enfant (le serveur ne lui sert aucun mot, M-3).
class _PendingMemosSection extends ConsumerWidget {
  const _PendingMemosSection();

  static const _shown = 5;

  Future<void> _acknowledge(
    BuildContext context,
    WidgetRef ref,
    api.Exchange memo,
  ) async {
    final family = ref.read(familyContextProvider);
    final userId = ref.read(currentUserIdProvider);
    if (family == null || userId == null) return;
    final l = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final providers = context.providers;
    try {
      await ref
          .read(exchangesRepositoryProvider)
          .acknowledge(userId, family.familyId, memo.id);
      messenger.showSnackBar(SnackBar(content: Text(l.messagesAcknowledge)));
    } on OutboxQueuedException {
      messenger.showSnackBar(SnackBar(content: Text(l.offlineQueued)));
    } on ApiException catch (e) {
      if (context.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
      }
    } finally {
      providers
        ..invalidate(pendingMemosProvider)
        ..invalidate(familyMemosProvider)
        ..invalidate(messagesAttentionProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final role = ref
        .watch(familyMembersProvider)
        .maybeWhen(
          data: (m) => m.where((x) => x.self).firstOrNull?.role,
          orElse: () => null,
        );
    ref.watch(memosSignalProvider(role != null && role != 'child'));
    final memos =
        ref.watch(pendingMemosProvider).asData?.value ?? const <api.Exchange>[];
    if (memos.isEmpty) return const SizedBox.shrink();

    void openAll() => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const MessagesScreen()));

    return Padding(
      key: const ValueKey('home-memos'),
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 2, bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.homeMemosTitle.toUpperCase(),
                    style: AppTypography.eyebrow,
                  ),
                ),
                InkWell(
                  key: const ValueKey('home-memos-all'),
                  onTap: openAll,
                  child: Text(
                    l.homeMemosAll,
                    style: const TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final memo in memos.take(_shown))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PendingMemoTile(
                memo: memo,
                onTap: openAll,
                onAcknowledge: () => _acknowledge(context, ref, memo),
              ),
            ),
        ],
      ),
    );
  }
}

/// Un mot à noter, en bref : auteur, date, texte sur trois lignes et « Bien noté ».
class _PendingMemoTile extends StatelessWidget {
  const _PendingMemoTile({
    required this.memo,
    required this.onTap,
    required this.onAcknowledge,
  });

  final api.Exchange memo;
  final VoidCallback onTap;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final at = localInstant(memo.createdAt);
    final author = memo.authorName ?? l.exchangeAnonymous;

    return InkWell(
      key: ValueKey('home-memo-${memo.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialAvatar.from(
                  hexColor: memo.authorColor,
                  label: author,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    author,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                if (at != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    memoStamp(l, at, DateTime.now()),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
                if (memo.childName != null) ...[
                  const SizedBox(width: 6),
                  MessagesChip(label: memo.childName!),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(
              memo.body ?? '',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: AppColors.ink,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: ValueKey('home-memo-ack-${memo.id}'),
                onPressed: onAcknowledge,
                style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                icon: const Icon(Icons.check, size: 18),
                label: Text(l.messagesAcknowledge),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section « À venir » (US-AG-7) : les 4 prochaines occurrences de la famille active,
/// en cartes individuelles (U1-04) avec bloc date à droite. En-tête avec lien
/// « Tout l'agenda » (U1-05). Fallback état vide si l'agenda est inaccessible/vide.
class _UpcomingSection extends ConsumerWidget {
  const _UpcomingSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    // Fenêtre dédiée (aujourd'hui → +60 jours), et non la liste **mensuelle** de
    // l'agenda : le 28 du mois, l'accueil annonçait « aucun événement à venir »
    // alors que le suivant tombait la semaine d'après (constats C38/C45).
    final upcoming = ref
        .watch(upcomingEventsProvider)
        .maybeWhen(data: (e) => e, orElse: () => const <api.Event>[]);

    if (upcoming.isEmpty) {
      return _EmptyCard(
        title: l.homeUpcomingTitle,
        message: l.homeUpcomingEmpty,
        onTap: () => context.go(Routes.agenda),
      );
    }

    return Column(
      key: const ValueKey('home-upcoming-card'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, right: 2, bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.homeUpcomingTitle.toUpperCase(),
                  style: AppTypography.eyebrow,
                ),
              ),
              InkWell(
                onTap: () => context.go(Routes.agenda),
                child: Text(
                  l.homeAllAgenda,
                  style: const TextStyle(
                    fontFamily: AppFonts.body,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final e in upcoming)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _UpcomingTile(event: e),
          ),
      ],
    );
  }
}

/// Carte individuelle d'un événement « à venir » (U1-04/06).
class _UpcomingTile extends StatelessWidget {
  const _UpcomingTile({required this.event});

  final api.Event event;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    // Date **civile du fuseau famille**, dérivée de la chaîne : `DateTime.parse`
    // d'un horodatage à offset renvoie un instant UTC, et en tirer `.day` /
    // `.weekday` affichait la veille — « MAR 30 » à côté de « 00:30 » pour un
    // événement du mercredi 1er, et pour **tout** événement journée entière
    // (constats C20/C36).
    final start = CivilDate.of(event.startsAt) ?? DateTime.now();
    final meta = event.allDay
        ? l.agendaAllDayLabel
        : CivilDate.hm(event.startsAt);

    return AppCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Bloc date empilé : jour abrégé + numéro Bricolage.
            SizedBox(
              width: 46,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateLabels.shortWeekday(l.localeName, start).toUpperCase(),
                    style: const TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted2,
                    ),
                  ),
                  Text(
                    '${start.day}',
                    style: const TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              margin: const EdgeInsets.symmetric(horizontal: 14),
              color: AppColors.border,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    style: const TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            CategoryPill(category: event.category),
          ],
        ),
      ),
    );
  }
}
