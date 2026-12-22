import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

import '../../../api/generated/exports.dart' as api;
import '../../../core/error/api_exception.dart';
import '../../../core/network/api_clients.dart';
import '../../../core/session/session_scope.dart';
import '../../../core/sync/idempotency_scope.dart';
import '../../../core/sync/outbox_queued_exception.dart';
import '../../../core/sync/outbox_service.dart';
import '../../../core/sync/read_cache.dart';
import '../../family/application/family_context.dart';
import '../../members/data/members_repository.dart';
import 'pending_memos.dart';

/// Accès aux échanges (Lot 6) de la famille active. Le scope `X-Family-Id` est
/// posé par l'intercepteur réseau.
///
/// Deux contraintes assumées, cohérentes avec l'agenda (Lot 4) :
///  - **Filtre de statut client** : le client généré `GET /families/{id}/exchanges`
///    n'expose pas le paramètre `?status=` ; on récupère donc la collection complète
///    et on filtre/trie côté client (cf. [sortExchanges] / [filterByStatus]).
///  - **Temps réel différé** : pas d'infra SSE mobile (comme aux Lots 3/4) — le
///    rafraîchissement se fait par pull-to-refresh et par invalidation après action.
///    Le backend émet déjà les événements Mercure ; l'abonnement mobile est reporté.
class ExchangesRepository {
  ExchangesRepository(this._clients, this._cache, this._outbox);

  final ApiClients _clients;
  final ReadCache _cache;
  final OutboxService _outbox;

  /// US-EX-4 — liste des échanges de la famille (résumés, sans fil). Repli **cache local**
  /// cloisonné famille hors-ligne (Lot 8 §2.2, US-OFF-1).
  Future<List<api.Exchange>> list(String userId, String familyId) async {
    final result = await _cache.list<api.Exchange>(
      userId: userId,
      familyId: familyId,
      endpoint: 'exchanges',
      networkCall: () => _clients.exchanges
          .apiFamiliesFamilyIdexchangesGetCollection(familyId: familyId),
      toJson: (e) => e.toJson(),
      fromJson: api.Exchange.fromJson,
    );
    return result.items;
  }

  /// Refonte §9 — flux des **mots** (réponses comprises), courant ou archivé. Repli cache local
  /// hors ligne ; les mots, réponses et accusés encore en file y sont fusionnés (effet optimiste).
  /// Vide pour le rôle enfant (M-3, filtré par le serveur).
  Future<List<api.Exchange>> memos(
    String userId,
    String familyId, {
    bool archived = false,
    PendingAuthor me = (membershipId: null, name: null, color: null),
  }) async {
    final result = await _cache.list<api.Exchange>(
      userId: userId,
      familyId: familyId,
      endpoint: archived ? 'memos-archived' : 'memos',
      networkCall: () =>
          _clients.exchanges.apiFamiliesFamilyIdexchangesGetCollection(
            familyId: familyId,
            nature: api.ApiFamiliesFamilyIdexchangesGetCollectionNature.memo,
            archived: archived
                ? api.ApiFamiliesFamilyIdexchangesGetCollectionArchived.field1
                : null,
          ),
      toJson: (e) => e.toJson(),
      fromJson: api.Exchange.fromJson,
    );
    if (archived) return result.items;

    return applyPendingToMemos(
      result.items,
      await _outbox.localEntries(userId),
      familyId: familyId,
      me: me,
    );
  }

  /// Badge « ce qui m'attend » (§3.3), calculé par le serveur — la règle n'existe qu'à un endroit.
  Future<int> attention(String familyId) async {
    try {
      final res = await _clients.messagesAttention
          .apiFamiliesFamilyIdmessagesattentionGet(familyId: familyId);
      return res.count;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Écrit un **mot**. Hors ligne : mis en file (même `Idempotency-Key`), [OutboxQueuedException].
  Future<void> createMemo(
    String userId,
    String familyId, {
    required String body,
    String? childId,
  }) => _queueable(
    userId: userId,
    familyId: familyId,
    path: exchangesCreatePath(familyId),
    body: {'nature': 'memo', 'body': body, 'childId': childId},
    online: () => _clients.exchanges.apiFamiliesFamilyIdexchangesPost(
      familyId: familyId,
      body: api.ExchangeCreateExchangeRequest(
        nature: 'memo',
        body: body,
        childId: childId,
      ),
    ),
  );

  /// Répond dans le fil d'un mot. Hors ligne : mis en file.
  Future<void> reply(
    String userId,
    String familyId,
    String exchangeId,
    String text,
  ) => _queueable(
    userId: userId,
    familyId: familyId,
    path: exchangeRepliesPath(exchangeId),
    body: {'text': text},
    online: () => _clients.messages.apiExchangesExchangeIdmessagesPost(
      exchangeId: exchangeId,
      body: api.MessageCreateMessageRequest(text: text),
    ),
  );

  /// « Bien noté » (M-2). Idempotent côté serveur ; hors ligne : mis en file.
  Future<void> acknowledge(String userId, String familyId, String exchangeId) =>
      _queueable(
        userId: userId,
        familyId: familyId,
        path: exchangeAcknowledgePath(exchangeId),
        body: null,
        online: () =>
            _clients.exchanges.apiExchangesIdacknowledgePost(id: exchangeId),
      );

  /// Passe un mot « à suivre » : il devient un sujet, son texte en est la description. **En ligne
  /// seulement** (le serveur fait autorité, cdc §4.4) : la promotion change la nature de l'objet.
  Future<api.Exchange> promote(String exchangeId, TopicDraft draft) async {
    try {
      return await _clients.exchanges.apiExchangesIdpromotePost(
        id: exchangeId,
        body: api.ExchangePromoteRequest(
          type: draft.type,
          title: draft.title,
          deadline: draft.deadline,
          concernedStart: draft.concernedStart,
          options: draft.options == null
              ? null
              : [
                  for (var i = 0; i < draft.options!.length; i++)
                    api.ExchangePromoteRequestOptionsItem(
                      label: draft.options![i],
                      position: i,
                    ),
                ],
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Envoie en ligne, ou met en file hors ligne avec la clé déjà tirée (C13) : un envoi qui expire
  /// après traitement serveur est dédoublonné au rejeu au lieu de partir deux fois.
  Future<void> _queueable({
    required String userId,
    required String familyId,
    required String path,
    required Map<String, dynamic>? body,
    required Future<Object?> Function() online,
  }) async {
    final idempotencyKey = const Uuid().v4();
    try {
      await IdempotencyScope.run(idempotencyKey, online);
    } on DioException catch (e) {
      if (e.response != null) throw ApiException.fromDio(e);
      await _outbox.enqueue(
        userId: userId,
        method: 'POST',
        path: path,
        body: body,
        xFamilyId: familyId,
        idempotencyKey: idempotencyKey,
      );
      throw const OutboxQueuedException();
    }
  }

  /// US-EX-5 — détail d'un échange (options + décomptes + fil en clair).
  Future<api.Exchange> detail(String exchangeId) async {
    try {
      return await _clients.exchanges.apiExchangesIdGet(id: exchangeId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// US-EX-1 — crée une discussion ou une décision. Pour une décision, [options]
  /// porte des paires `{label, sub?, position}` (≥ 2, validées serveur).
  Future<api.Exchange> create(
    String familyId, {
    required String type,
    required String title,
    String? body,
    String? childId,
    String? deadline,
    String? concernedStart,
    List<({String label, String? sub})>? options,
  }) async {
    try {
      return await _clients.exchanges.apiFamiliesFamilyIdexchangesPost(
        familyId: familyId,
        body: api.ExchangeCreateExchangeRequest(
          nature: 'topic',
          concernedStart: concernedStart,
          type: type,
          title: title,
          body: body,
          childId: childId,
          deadline: deadline,
          options: options == null
              ? null
              : [
                  for (var i = 0; i < options.length; i++)
                    api.ExchangeCreateExchangeRequestOptionsItem(
                      label: options[i].label,
                      sub: options[i].sub?.isEmpty ?? true
                          ? null
                          : options[i].sub,
                      position: i,
                    ),
                ],
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// US-EX-2 — poste un message dans le fil (texte chiffré au repos côté serveur).
  Future<api.Message> postMessage(String exchangeId, String text) async {
    try {
      return await _clients.messages.apiExchangesExchangeIdmessagesPost(
        exchangeId: exchangeId,
        body: api.MessageCreateMessageRequest(text: text),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// US-EX-3 — valide une option d'une décision. Un `409` (décision déjà tranchée)
  /// remonte tel quel via [ApiException.statusCode] pour réalignement client.
  Future<api.Exchange> decide(String exchangeId, String optionId) async {
    try {
      return await _clients.exchanges.apiExchangesIddecidePost(
        id: exchangeId,
        body: api.ExchangeDecideRequest(optionId: optionId),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// X5 — marque l'échange lu par l'appelant. **Silencieux** : un échec ne coûte
  /// qu'une pastille qui reste, jamais un message d'erreur — l'utilisateur n'a rien
  /// demandé, il a seulement ouvert un fil.
  Future<void> markRead(String exchangeId) async {
    try {
      await _clients.exchanges.apiExchangesIdreadPost(id: exchangeId);
    } on DioException {
      // Ignoré volontairement (y compris hors-ligne) : rien à rejouer, la prochaine
      // ouverture réessaiera. Aucune entrée d'outbox — une lecture périmée n'a pas
      // de valeur à la resynchronisation.
    }
  }

  /// US-EX-6 — clôture / édition d'un échange (statut, option retenue, dates).
  Future<api.Exchange> patch(
    String exchangeId, {
    String? status,
    String? decidedOptionId,
    String? deadline,
    String? concernedStart,
  }) async {
    try {
      return await _clients.exchanges.apiExchangesIdPatch(
        id: exchangeId,
        body: api.ExchangeUpdateExchangeRequestJsonMergePatch(
          status: status,
          decidedOptionId: decidedOptionId,
          deadline: deadline,
          concernedStart: concernedStart,
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

/// Sujet en cours de saisie : création depuis « Nouveau sujet à suivre », ou promotion d'un mot.
class TopicDraft {
  const TopicDraft({
    required this.type,
    required this.title,
    this.body,
    this.childId,
    this.deadline,
    this.concernedStart,
    this.options,
  });

  /// `discussion`, `decision`, `todo` ou `appointment`.
  final String type;
  final String title;
  final String? body;
  final String? childId;

  /// Dates civiles `Y-m-d`.
  final String? deadline;
  final String? concernedStart;

  /// Libellés des options d'une décision (au moins deux, validées serveur).
  final List<String>? options;
}

/// Restreint une liste au statut donné (`''` = tous). Filtrage client (le client
/// généré n'expose pas `?status=`).
List<api.Exchange> filterByStatus(List<api.Exchange> items, String status) =>
    status.isEmpty ? items : items.where((e) => e.status == status).toList();

/// Tri par défaut (§3.6) : ouverts d'abord, puis échéance la plus proche en tête
/// (`deadline` nulle en dernier), puis date de création décroissante. Pur et
/// testable.
List<api.Exchange> sortExchanges(List<api.Exchange> items) {
  final sorted = [...items];
  sorted.sort((a, b) {
    // 1) ouverts avant décidés.
    final aOpen = a.status == 'open';
    final bOpen = b.status == 'open';
    if (aOpen != bOpen) return aOpen ? -1 : 1;
    // 2) échéance la plus proche en tête ; nulle en dernier.
    final ad = a.deadline;
    final bd = b.deadline;
    if (ad != bd) {
      if (ad == null) return 1;
      if (bd == null) return -1;
      final byDeadline = ad.compareTo(bd);
      if (byDeadline != 0) return byDeadline;
    }
    // 3) création décroissante (plus récent d'abord).
    return b.createdAt.compareTo(a.createdAt);
  });
  return sorted;
}

/// Nombre d'échanges ouverts (badge, US-EX-7).
int openCount(List<api.Exchange> items) =>
    items.where((e) => e.status == 'open').length;

final exchangesRepositoryProvider = Provider<ExchangesRepository>(
  (ref) => ExchangesRepository(
    ref.watch(apiClientsProvider),
    ref.watch(readCacheProvider),
    ref.watch(outboxServiceProvider),
  ),
);

/// Échanges de la famille active (recalculés à la bascule de famille).
final familyExchangesProvider = FutureProvider<List<api.Exchange>>((ref) async {
  final family = ref.watch(familyContextProvider);
  final userId = ref.watch(currentUserIdProvider);
  if (family == null || userId == null) return const [];
  return ref.watch(exchangesRepositoryProvider).list(userId, family.familyId);
});

/// Détail d'un échange (fil + options), rechargé après chaque action.
final exchangeDetailProvider = FutureProvider.family<api.Exchange, String>((
  ref,
  exchangeId,
) async {
  ref.watch(currentUserIdProvider); // recalcul à la bascule de compte (C22)
  return ref.watch(exchangesRepositoryProvider).detail(exchangeId);
});

/// Le flux des mots affiche-t-il les mots archivés (sans activité depuis 30 jours) ?
final memosArchivedProvider = StateProvider<bool>((ref) => false);

/// Flux des mots de la famille active (refonte §9), réponses comprises.
final familyMemosProvider = FutureProvider<List<api.Exchange>>(
  (ref) => _loadMemos(ref, archived: ref.watch(memosArchivedProvider)),
);

/// Mots reçus que le membre courant n'a pas marqués « Bien noté » (accueil). Indépendant du filtre
/// « archivés » de l'écran Messages ; `canAcknowledge` vient du serveur (ni l'auteur, ni déjà fait).
final pendingMemosProvider = FutureProvider<List<api.Exchange>>((ref) async {
  final memos = await _loadMemos(ref, archived: false);

  return [
    for (final m in memos)
      if (m.canAcknowledge) m,
  ];
});

Future<List<api.Exchange>> _loadMemos(Ref ref, {required bool archived}) async {
  final family = ref.watch(familyContextProvider);
  final userId = ref.watch(currentUserIdProvider);
  if (family == null || userId == null) return const [];
  final members = ref
      .watch(familyMembersProvider)
      .maybeWhen(data: (m) => m, orElse: () => const <api.Member>[]);
  final self = members.where((m) => m.self).firstOrNull;

  return ref
      .watch(exchangesRepositoryProvider)
      .memos(
        userId,
        family.familyId,
        archived: archived,
        me: (
          membershipId: self?.id,
          name: self?.fullName,
          color: self?.displayColor,
        ),
      );
}

/// Badge « ce qui m'attend » de la famille active (§3.3). `0` hors ligne : un badge périmé
/// mentirait, un badge absent se contente de se taire.
final messagesAttentionProvider = FutureProvider<int>((ref) async {
  final family = ref.watch(familyContextProvider);
  if (family == null) return 0;
  try {
    return await ref
        .watch(exchangesRepositoryProvider)
        .attention(family.familyId);
  } on ApiException {
    return 0;
  }
});
