import 'dart:convert';

import '../../../api/generated/exports.dart' as api;
import '../../../core/storage/drift/database.dart';
import '../../../core/sync/pending_local.dart';

/// Chemin de création d'un échange (mot ou sujet) de la famille.
String exchangesCreatePath(String familyId) =>
    '/api/families/$familyId/exchanges';

/// Chemin d'une réponse dans le fil d'un échange.
String exchangeRepliesPath(String exchangeId) =>
    '/api/exchanges/$exchangeId/messages';

/// Chemin de l'accusé « Bien noté » d'un mot.
String exchangeAcknowledgePath(String exchangeId) =>
    '/api/exchanges/$exchangeId/acknowledge';

/// Auteur des saisies locales : celui qui tient le téléphone.
typedef PendingAuthor = ({String? membershipId, String? name, String? color});

/// Applique au flux des mots les mutations **encore locales** de l'outbox (refonte §9, Lot 8 §3.1).
///
/// Trois gestes passent par l'outbox hors ligne : écrire un mot, répondre, dire « Bien noté ». Sans
/// cette fusion, chacun se soldait par un message « envoyé plus tard » et un écran inchangé : on
/// réécrivait le mot, et il partait deux fois au retour du réseau.
///
///  - un **mot** en file apparaît en tête, avec un identifiant `pending:` (aucune action serveur
///    ne lui est proposée tant qu'il n'existe pas là-bas) ;
///  - une **réponse** en file s'ajoute au fil de son mot ;
///  - un **« Bien noté »** en file retire le bouton et vaut accusé.
///
/// Pur, et sans état parallèle : l'effet vit exactement aussi longtemps que l'entrée d'outbox.
List<api.Exchange> applyPendingToMemos(
  List<api.Exchange> memos,
  List<OutboxEntry> entries, {
  required String familyId,
  required PendingAuthor me,
}) {
  final created = <api.Exchange>[];
  final replies = <String, List<api.MessageView>>{};
  final acked = <String, String>{};

  for (final entry in entries) {
    if (entry.method != 'POST') continue;
    final at = entry.createdAt.toUtc().toIso8601String();
    final body = _decode(entry.body);

    if (entry.path == exchangesCreatePath(familyId)) {
      if (body == null || body['nature'] != 'memo') continue;
      created.add(
        api.Exchange(
          id: PendingLocal.id(entry.id),
          nature: 'memo',
          body: body['body']?.toString(),
          childId: body['childId']?.toString(),
          authorMembershipId: me.membershipId,
          authorName: me.name,
          authorColor: me.color,
          status: 'open',
          createdAt: at,
          lastActivityAt: at,
          messages: const [],
        ),
      );
      continue;
    }

    final reply = RegExp(r'^/api/exchanges/([^/]+)/messages$')
        .firstMatch(entry.path);
    if (reply != null && body != null) {
      (replies[reply.group(1)!] ??= []).add(
        api.MessageView(
          id: PendingLocal.id(entry.id),
          authorMembershipId: me.membershipId,
          authorName: me.name,
          authorColor: me.color,
          text: body['text']?.toString() ?? '',
          sentAt: at,
        ),
      );
      continue;
    }

    final ack = RegExp(r'^/api/exchanges/([^/]+)/acknowledge$')
        .firstMatch(entry.path);
    if (ack != null) acked[ack.group(1)!] = at;
  }

  if (created.isEmpty && replies.isEmpty && acked.isEmpty) return memos;

  final updated = [
    for (final memo in memos)
      if (!replies.containsKey(memo.id) && !acked.containsKey(memo.id))
        memo
      else
        api.Exchange.fromJson({
          ...memo.toJson(),
          if (replies[memo.id] case final mine?)
            'messages': [
              ...(memo.messages ?? const <api.MessageView>[]).map(
                (m) => m.toJson(),
              ),
              ...mine.map((m) => m.toJson()),
            ],
          if (acked[memo.id] case final at?) ...{
            'myAcknowledgedAt': at,
            'canAcknowledge': false,
          },
        }),
  ];

  // Le plus récent d'abord, comme le flux du serveur.
  return [...created.reversed, ...updated];
}

Map<String, dynamic>? _decode(String? raw) {
  if (raw == null) return null;
  try {
    final value = jsonDecode(raw);
    return value is Map<String, dynamic> ? value : null;
  } on FormatException {
    return null;
  }
}
