import '../../../api/generated/exports.dart' as api;

/// Intitulé affichable d'un échange (refonte messagerie, `specs/refonte-messagerie-2026-12.md`).
///
/// Depuis la refonte, `title` n'est renseigné que pour un **sujet à suivre** : un **mot** du
/// quotidien n'a pas de titre, son texte en tient lieu. L'écran actuel ne liste que les sujets
/// (nature par défaut de l'API), mais un mot ouvert par lien direct doit rester lisible.
extension ExchangeHeadline on api.Exchange {
  String get headline => title ?? body ?? '';
}
