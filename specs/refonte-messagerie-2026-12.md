# Refonte de la messagerie — spécification d'implémentation (décembre 2026)

> **Document de conception.** Il fait suite à la revue UX/UI du 2026-12-11 et aux maquettes du canevas
> « Refonte messagerie CoParentPlanner » (web : page Messages + détail d'un sujet ; mobile : vues
> *Au quotidien* et *À suivre*). Il a été écrit en lisant le code réel (`Exchange`, `Message`,
> `ExchangeRead`, `ExchangeRepository`, `ExchangeAssembler`, `SendDeadlineRemindersHandler`,
> `echanges.html.twig`, `features/exchanges/` côté Flutter) et les sources de vérité (`specs/cdc.md`
> §2.6, §3.6, §4.4, §5.2, §6.2 ; `specs/lots/lot-6-echanges-temps-reel.md` ;
> `specs/revue-echanges-ux-2026-09.md` ; invariants de `CLAUDE.md`).
>
> **Rien n'est implémenté à ce stade.** Les arbitrages du §1 ont été **rendus le 2026-12-11 :
> toutes les recommandations sont retenues.** Le reste du document est la conception à implémenter.

---

## 0. Le problème

Aujourd'hui, tout passe par un **Échange** (`discussion` | `decision`). Il exige un type, un titre et
un message d'introduction, et il est trié par statut puis par échéance. Deux usages très différents
s'y mélangent :

| | **Le quotidien** | **Ce qui est à suivre** |
|---|---|---|
| Exemples | « Pense aux devoirs de Jules dimanche », « Clémence a été privée de téléphone chez nous » | « Échange des vacances de printemps (avril) », « Rendez-vous à prévoir pour Jules avant juin » |
| Durée de vie | Quelques jours | Des semaines, voire des mois |
| Ce qui compte | Que l'autre parent **ait reçu** l'info | **La date** et ce qu'il reste à faire ou à décider |
| Forme attendue | Une note courte, sans titre | Un dossier : titre, date, responsable, options |
| Réponses | Rares, souvent aucune | Un fil qui s'étale dans le temps |

Le format unique pénalise les deux. Un mot rapide demande trop de saisie, et un sujet à long terme se
noie parmi les fils récents. Le rendu en bulles façon SMS met en avant la conversation, alors que
l'enjeu est surtout l'accusé de réception (pour les mots) et la date (pour les sujets).

Trois défauts relevés par la revue débordent l'UX et sont traités ici :

1. **`Exchange.title` et `Exchange.body` sont stockés en clair.** Seul `Message.text` est 🔒. Une
   information comme « Clémence privée de téléphone » doit être chiffrée.
2. **Les titres des échanges partent en clair dans les sujets d'e-mail.** C'est le cas de
   `notif.exchange_*.subject: "… {title}"`, envoyé à un fournisseur de messagerie tiers.
3. **`echanges.html.twig` ne passe pas par le traducteur.** Ses chaînes sont en français en dur
   (constat général sur `templates/app/*.twig` : seuls `children` et `settings` appellent `trans`).

---

## 1. Arbitrages rendus (2026-12-11)

Les sept recommandations ci-dessous ont été **validées telles quelles** par le PO. La colonne
« Alternative » est conservée pour mémoire.

| # | Question | Décision retenue | Alternative écartée |
|---|---|---|---|
| M-1 | Modèle : une entité ou deux ? | **Une seule entité `Exchange`, avec un champ `nature` (`memo` \| `topic`).** Le fil, la lecture, le temps réel, le Voter, l'export RGPD, l'anonymiseur et les notifications existent déjà et sont réutilisés tels quels. « Passer à suivre » se résume à changer `nature`, sans copier de données. | Créer une entité `Memo` séparée : plus pur, mais tout le reste serait à dupliquer, et la promotion d'un mot deviendrait une copie. |
| M-2 | Accusé de réception | **Uniquement explicite (« Bien noté »).** Pas de « Vu par X à 07:58 » déduit de l'ouverture : entre co-parents en conflit, un accusé de lecture passif devient un outil de surveillance (« tu l'as vu, tu n'as rien dit »). | Accusé passif (le fil `last_read_at` existe déjà). *(Maquettes corrigées le 2026-12-11 : « Bien noté par Marc ».)* |
| M-3 | Qui voit les mots ? | **Les mots ne sont jamais visibles du rôle `child`**, quel que soit son droit `exchanges`. Ils parlent souvent de l'enfant lui-même. Les sujets suivent le droit actuel. | Ajouter un champ d'audience par message (`adults` \| `family`) : plus souple, mais un choix de plus à chaque envoi. |
| M-4 | Contenu des e-mails et des notifications push | **Sujets d'e-mail génériques, sans titre ni texte** (« Nouveau mot de Marc », « Un sujet à suivre approche »). Le titre d'un sujet n'apparaît que dans le corps de l'e-mail ; le texte d'un mot n'apparaît jamais. Même règle pour le push (écran verrouillé). | Conserver le titre dans le sujet de l'e-mail : contredit le chiffrement au repos du §5. |
| M-5 | Archivage des mots | **Les mots sortent du flux 30 jours après leur dernière activité**, par simple filtrage de requête, sans écriture en base. Ils restent consultables dans « Mots archivés » et dans l'export RGPD. | Une purge réelle : relève de la rétention RGPD, et non de l'UX. |
| M-6 | Recoupement avec les notes enfant (§2.8) | **Pas de fusion.** Les notes enfant gardent les informations **durables** de la fiche (« dort avec la lumière allumée »). Les mots portent la **communication datée** entre parents. Un lien « Voir les mots sur Jules » est ajouté sur la fiche enfant. | Fusionner notes et mots : casse le modèle de droits `children_notes`, distinct de `exchanges`. |
| M-7 | Nom de l'onglet | **« Messages »** (clé `nav.messages`). « Échanges » se confond avec l'échange de garde. La route `/echanges` redirige en 301 vers `/messages`. | Garder « Échanges ». |

---

## 2. Modèle de données

### 2.1 `Exchange` : colonnes ajoutées ou modifiées

| Colonne | Type | Règle |
|---|---|---|
| `nature` | `varchar(8)`, enum `ExchangeNature` (`memo`, `topic`), **non nul**, défaut migration `topic` | Indexé avec `family_id`. |
| `type` | enum `ExchangeType` étendu : `discussion`, `decision`, **`todo`**, **`appointment`** | **Nul pour un mot**, obligatoire pour un sujet. Les lignes existantes gardent leur valeur. |
| `title` | `text` **🔒 chiffré** (`EncryptedStringType`), **nullable** | Nul pour un mot, obligatoire pour un sujet (≤ 200 caractères, validé en PHP : la longueur SQL ne veut plus rien dire sur un ciphertext). |
| `body` | `text` **🔒 chiffré** | **Obligatoire pour un mot** (1 à 2 000 caractères), facultatif pour un sujet. |
| `concerned_start` | `date`, nullable | **Date concernée** : celle de l'événement, distincte de l'échéance. Le 10 avril pour les vacances de printemps. |
| `concerned_end` | `date`, nullable, ≥ `concerned_start` | Pour une plage (10 → 25 avril). |
| `deadline` | `date` (inchangé) | Garde son sens : **répondre ou agir avant le**. |
| `assignee_membership_id` | FK `memberships`, nullable, `ON DELETE SET NULL` | Responsable d'un sujet `todo` ou `appointment`. Doit être un membre `parent` ou `step_parent` de la famille. |
| `remind_on` | `date`, nullable | Rappel choisi, envoyé aux parents habilités ce jour-là, à 08:00 dans le fuseau de la famille. |
| `status` | enum `ExchangeStatus` étendu : `open`, `decided`, **`done`** | `done` = sujet « réglé » (hors décision). Un mot n'a jamais d'autre statut que `open`. |
| `promoted_at` | `datetime_immutable`, nullable | Date à laquelle un mot est passé à suivre (badge « Passé à suivre » dans le flux). |
| `last_activity_at` | `datetime_immutable`, **non nul**, indexé `(family_id, nature, last_activity_at)` | Mis à jour à la création, à chaque message et à chaque vote. Il trie le flux et pilote l'archivage (M-5). Il remplace le calcul de `lastMessageAt` par sous-requête dans `ExchangeAssembler`. |

**Aucun `ORDER BY` ni `WHERE` SQL sur `title` ni `body`** (invariant 🔒). Les tris portent sur
`last_activity_at`, `concerned_start` et `deadline`, toutes en clair.

### 2.2 `ExchangeRead` : accusé de réception

Ajouter `acknowledged_at` (`datetime_immutable`, nullable). On réutilise la ligne
`(membership, exchange)` existante, sans nouvelle table. L'accusé est **idempotent**, n'est **pas
réversible** et n'est pas proposé à l'auteur du mot.

### 2.3 Registre des données personnelles

- `Exchange.title` et `Exchange.body` : attribut `#[PersonalData(category: Content, encrypted: true, …)]`
  calqué sur `Message.text`, plus les entrées correspondantes dans `backend/docs/registre-donnees.md`.
  Le test CI de cohérence doit passer.
- `assignee_membership_id` : référence à un membre, sans donnée nouvelle. Pas d'entrée requise ;
  à vérifier contre la règle du test.

### 2.4 Migration

Elle suit le modèle de `Version20260917204656` (chiffrement des enfants) :

1. DDL : nouvelles colonnes, `title`/`body` en `TEXT` nullable, `nature` défaut `topic`,
   `last_activity_at` initialisé à `COALESCE(MAX(messages.sent_at), exchanges.created_at)`.
2. `postUp()` : chiffrement en place de `title` et `body`, **idempotent** (préfixe `enc:v1:`).
3. `down()` : déchiffrement, puis retour au schéma précédent.
4. Toutes les lignes existantes deviennent des sujets (`nature = topic`). On ne tente aucune
   reclassification automatique en mots : elle serait hasardeuse.

---

## 3. Règles métier

### 3.1 Mot (`memo`)

- **Création** : `body` obligatoire, enfant facultatif (nul = toute la famille), rien d'autre.
- **Droits** : écrire demande `exchanges:edit`, lire `exchanges:view`. **Rôle `child` : jamais (M-3)**,
  appliqué dans `ExchangesVoter` et dans le filtre de liste (`ExchangeRepository`). Un enfant ne doit
  pas pouvoir déduire l'existence d'un mot : `404`, et non `403`.
- **Réponses** : `POST /api/exchanges/{id}/messages`, inchangé.
- **Bien noté** : seuls les membres autres que l'auteur peuvent le donner, et une seule fois par membre.
- **Archivage** : exclu du flux si `last_activity_at < now − 30 j` (M-5), sauf avec `?archived=1`.
- **Passer à suivre** (§4) : le mot devient un sujet. Son `body` devient la description, ses
  réponses restent dans le fil, et on fournit un `title` et un `type` (`concerned_start` facultatif).
- **Modification** : le texte d'un mot est modifiable par son auteur pendant 15 minutes, et jamais
  après une réponse ou un « Bien noté ». Pas de suppression (cohérence du fil, comme les messages).

### 3.2 Sujet (`topic`)

- **Types** : `discussion` (à discuter), `decision` (à décider, avec options et vote, règles
  `DecisionEngine` inchangées), `todo` (à faire), `appointment` (rendez-vous).
- **Horizon** : calculé par un service `TopicHorizonClassifier`, dans le **fuseau de la famille** et à
  partir de l'horloge injectée (`ClockInterface`, jamais de date en dur). La date de référence est
  `concerned_start ?? deadline`.

  | Clé | Règle |
  |---|---|
  | `overdue` | `deadline` dépassée et sujet ouvert (réutilise `OverdueChecker`) |
  | `this_week` | date de référence ≤ aujourd'hui + 7 j |
  | `next_3_months` | ≤ aujourd'hui + 3 mois |
  | `later` | au-delà |
  | `undated` | aucune date |

  L'API renvoie la clé ; web et mobile n'en recalculent pas les bornes.
- **Tri de la liste « À suivre »** : `overdue` d'abord, puis date de référence croissante (`NULLS
  LAST`), puis `last_activity_at` décroissant. Le tri reste en SQL : les colonnes sont en clair.
- **« Où on en est »** : une ligne d'état calculée par `ExchangeAssembler` et renvoyée sous forme de
  **clé de traduction + paramètres** (exigence i18n). Par ordre de priorité :
  `awaiting_me` (mon vote est attendu), `awaiting_other` {name}, `assigned_to` {name},
  `unassigned`, `options_no_choice` {count}, `messages` {count}.
- **Clôture** : `decision` → `decided` (inchangé) ; autres types → `done` (« Marquer comme réglé »).
  Un sujet `done` peut être rouvert par un parent (`open`). Une décision tranchée ne peut pas l'être
  (§4.5 du cdc, inchangé).
- **Lien avec la garde** (maquette « Lié à la garde ») : **hors périmètre de cette refonte**, voir §10.
  On se limite à un lien « Voir ces dates dans la garde » vers `/garde?date={concerned_start}`.

### 3.3 Badge de navigation

Aujourd'hui, il compte les échanges ouverts. Il compte désormais **ce qui m'attend** :
`mots non lus` + `sujets ouverts où mon vote est attendu, ou qui me sont assignés, ou en retard`.
Le badge est calculé côté serveur (un seul service, partagé par le web, l'API et Mercure).

---

## 4. API (API Platform, scope `X-Family-Id`, Voter `exchanges`)

| Méthode | Route | Changement |
|---|---|---|
| GET | `/api/families/{id}/exchanges?nature=memo&child=&archived=0&before={cursor}` | **Flux des mots** : pagination par curseur sur `(last_activity_at, id)`, 30 par page. |
| GET | `/api/families/{id}/exchanges?nature=topic&status=open&child=` | **Liste « À suivre »**, triée comme au §3.2, avec `horizon` sur chaque élément. `status=done,decided` pour « Réglés récemment ». |
| POST | `/api/families/{id}/exchanges` | Accepte `nature`. Validation conditionnelle (§3). Garde `Idempotency-Key`. |
| GET/PATCH | `/api/exchanges/{id}` | PATCH accepte `concernedStart`, `concernedEnd`, `assigneeMembershipId`, `remindOn`, `status` (`done`/`open`) et `body` (auteur d'un mot, dans les 15 minutes). Verrou optimiste `version` inchangé. |
| POST | `/api/exchanges/{id}/acknowledge` | **Nouveau.** `204`, idempotent. `409` si l'appelant est l'auteur. |
| POST | `/api/exchanges/{id}/promote` | **Nouveau.** Corps `{title, type, concernedStart?, concernedEnd?, deadline?, options?}`. `409` si ce n'est pas un mot. |
| POST | `/api/exchanges/{id}/messages`, `/decide`, `/read` | Inchangés. |

`ExchangeResource` gagne : `nature`, `concernedStart`, `concernedEnd`, `assigneeMembershipId`,
`assigneeName`, `remindOn`, `horizon`, `stateKey`, `stateParams`, `promotedAt`,
`acknowledgedBy[]` (`{membershipId, name, at}`), `myAcknowledgedAt`, `canAcknowledge`,
`unreadReplyCount`. `title` devient nullable dans le contrat.

**Contrat** : réexporter `contracts/openapi.json`, régénérer le client Dart (`swagger_parser` +
`build_runner`). Le drift est contrôlé en CI.

---

## 5. Sécurité, chiffrement, RGPD

- `title` et `body` sont 🔒 (§2.1). Contrôle : un `pg_dump` de la table `exchanges` ne doit plus
  contenir aucun texte lisible. À ajouter au test existant de vérification du chiffrement au repos
  (Lot 8).
- Le Voter interdit les mots au rôle `child` (M-3) : test fonctionnel dédié, sur la liste **et** sur
  chaque route item.
- `UserDataExporter` exporte mots et sujets (déchiffrés) de l'utilisateur, ainsi que ses accusés.
  `Anonymizer` traite les mots comme des messages : auteur anonymisé, texte conservé.
- `AuditLog` : ajouter `exchange.promoted`, `exchange.acknowledged` et `exchange.done`.

---

## 6. Temps réel (Mercure)

On garde les topics existants (`/families/{id}/exchanges`, `/families/{id}/exchanges/{exchangeId}`).

| Événement | Web (Turbo Stream) | Mobile (SSE JSON) |
|---|---|---|
| Mot créé | `prepend` de `_memo_card` dans `#memo-feed-{date}`, plus mise à jour du badge | invalidation du flux |
| Réponse à un mot | `replace` de la carte (compteur, `<details open>` si non lu) | idem |
| Bien noté | `replace` de la ligne d'accusé de la carte | idem |
| Promotion | `remove` de la carte du flux, `append` dans le bon groupe d'horizon | les deux listes |
| Sujet modifié (date, statut) | `replace` de `_topic_card`, déplacée si son horizon change | liste « À suivre » |

Les fragments poussés sont rendus **par destinataire** pour respecter M-3 : un enfant abonné au topic
famille ne reçoit pas les mots. À vérifier dans `ExchangePublisher`, qui publie aujourd'hui un seul
fragment par topic. Il faudra soit un topic dédié aux adultes (`/families/{id}/memos`, autorisé par
`RealtimeTokenProvider` aux seuls rôles non-enfants), soit un rendu par membre. **Décision (découle de M-3) :
le topic dédié**, plus simple et suffisant.

---

## 7. Notifications (Lot 7 / Lot 11)

| Type (`NotificationType`) | Catégorie | Déclencheur | Sujet de l'e-mail (M-4) |
|---|---|---|---|
| `memo_posted` (**nouveau**) | `exchanges` | création d'un mot | « Nouveau mot de {author} » |
| `exchange_message` | `exchanges` | réponse | « Nouvelle réponse de {author} » (titre retiré du sujet) |
| `exchange_opened` | `exchanges` | création d'un sujet | « Nouveau sujet à suivre » |
| `topic_reminder` (**nouveau**) | `exchanges` | `remind_on` atteint (`SendDeadlineRemindersHandler`, passe quotidienne) | « Rappel : un sujet à suivre approche » |
| `decision_reminder`, `decision_overdue`, `exchange_decided`, `exchange_closed` | inchangés | inchangés | sujets génériques ; le titre passe dans le corps |

- Le corps d'un e-mail de mot **ne contient jamais le texte du mot** (« Marc vous a laissé un mot
  concernant Jules. Ouvrez l'application pour le lire. »).
- **Regroupement** : les mots d'un même auteur sur 10 minutes donnent une seule notification
  (anti-rafale). Les quiet hours existants s'appliquent.
- Pas de notification pour un « Bien noté », qui reste visible dans l'application.
- Clés ICU dans `translations/messages+intl-icu.fr.yaml`, sous `notif.memo_posted.*` et
  `notif.topic_reminder.*`.

---

## 8. Front web (Twig + Turbo + Stimulus)

### 8.1 Structure

- Route `app_messages` (`/messages`), avec un 301 depuis `/echanges`. Gabarit `app/messages.html.twig`
  et partiels `app/messages/_memo_card.html.twig`, `_memo_composer.html.twig`,
  `_topic_card.html.twig`, `_topic_detail.html.twig`. La nav `shell.html.twig` passe à
  `nav.messages`.
- **Disposition** (desktop ≥ 1100 px) : la colonne *Au quotidien* (`flex: 999 1 460px`) et la colonne
  *À suivre* (`flex: 1 1 340px; max-width: 430px`) dans un conteneur `flex-wrap`. En dessous, les deux
  colonnes s'empilent, *À suivre* en premier, réduite aux 3 prochains sujets avec un lien « Tout voir ».
- **Détail d'un sujet** : page `/messages/sujets/{id}` (maquette « détail d'un sujet »), dans un Turbo
  Frame pour revenir à la liste sans recharger le shell.
- **Filtres par enfant** : liens `?child=` (Tous / prénoms). Ils filtrent les deux colonnes. Le tri
  des prénoms passe par `ChildSorter` (invariant 🔒).

### 8.2 Le fil replié, sans JavaScript

Les réponses d'un mot sont dans un `<details class="memo-card__replies">`. Le `<summary>` porte
« {count, plural, one {# réponse} other {# réponses}} · dernière de {name} ». **L'attribut `open` est
posé côté serveur si `unreadReplyCount > 0`.** Le repli par défaut et le dépliage des non-lus ne
demandent donc aucun JS. Un mot sans réponse n'a pas de `<details>`, seulement le bouton « Répondre ».

### 8.3 Stimulus

Un contrôleur `messages`, qui remplace `exchanges` pour cet écran :

- composeur : choix de l'enfant (puces radio), case « Suivre jusqu'à une date » qui déplie titre,
  type et date et fait passer `nature` à `topic` ;
- `acknowledge`, `reply`, `promote` (boîte de dialogue `<dialog>` native), marquage lu (POST
  déclenché par le navigateur, jamais par le GET ; cf. X5) ;
- libellés transmis en **attributs `data-*` déjà traduits** (`data-messages-sent-label-value`, …).

`exchanges_controller.js` est conservé pour le vote dans le détail d'un sujet de type décision, ou
fusionné : au choix de l'implémenteur, sans dupliquer la logique de vote.

### 8.4 CSS

Fichier `assets/styles/messages.css`, en **CSS imbriqué natif**. Blocs `.memo-card`,
`.memo-composer`, `.topic-card` (avec `.topic-card__date`, la vignette mois/jour), `.horizon-group`.
Modificateurs par double classe (`.memo-card.memo-card--unread`). Les `@media` sont imbriqués dans
chaque bloc. Seuls les jetons du §8 sont utilisés, plus quatre paires de couleurs de type de sujet,
qui réutilisent les catégories existantes :

| Type | Fond | Texte (contraste ≥ 4,5:1 vérifié sur la maquette) |
|---|---|---|
| `decision` | `--accent-soft` | `--accent-strong` |
| `todo` | `--cat-school-bg` | `#6E5320` |
| `appointment` | `--cat-sport-bg` | `#3F5689` |
| `discussion` | `--cat-other-bg` | `#4F493F` |

Le texte secondaire passe de `--muted` (#857E71, 3,6:1 sur `--surface`) à **#6B6458** pour les
libellés de 12 à 13 px (cf. amendement accessibilité §8.1).

### 8.5 Suppression

`echanges.html.twig` et ses styles `.exchange-*` propres à la liste sont retirés une fois l'écran
remplacé, ainsi que les filtres Tous / Ouverts / Décidés.

---

## 9. Mobile (Flutter)

- `features/exchanges/` devient `features/messages/` (renommage de dossier, mêmes repository et
  providers). L'onglet s'appelle `l.navMessages`.
- **`MessagesScreen`** : `CupertinoSlidingSegmentedControl` (paquet `cupertino_ui`) *Au quotidien* /
  *À suivre · {n}*. L'état est conservé par onglet (`PageStorageKey`).
- **Vue *Au quotidien*** :
  - un bandeau du **prochain sujet** (horizon `overdue` ou `this_week`), qui bascule sur *À suivre* ;
  - des cartes `MemoCard` groupées par jour ;
  - les réponses dans un `ExpansionTile` replié, `initiallyExpanded: unreadReplyCount > 0` ;
  - un bouton « Bien noté » ;
  - un menu ⋯ (« Suivre jusqu'à une date », « Copier ») ;
  - la saisie fixée en bas, au-dessus de la barre d'onglets (champ, bouton calendrier qui ouvre une
    *sheet* enfant + date, bouton envoyer).
- **Vue *À suivre*** : une liste groupée par `horizon`, des `TopicCard` avec la vignette date, et le
  bouton « Nouveau sujet à suivre ». Le détail réutilise `ExchangeDetailScreen`, adapté (colonne de
  repères repliée en en-tête).
- **Offline** (outbox existante, `Idempotency-Key`) : la création d'un mot, la réponse et le « Bien
  noté » passent par l'outbox. La promotion et le vote restent en ligne uniquement (le serveur fait
  autorité, cf. cdc §4.4). Le cache `CacheEntries` stocke les deux listes séparément.
- **Accessibilité** : `Semantics` sur la vignette date (« 10 avril, dans 4 mois ») et sur l'état non
  lu (cf. X5). Cibles ≥ 44 pt.
- **i18n** : clés ARB `messages*` (cf. §11). Les libellés d'état arrivent du serveur sous forme de
  `stateKey` + `stateParams` et sont résolus par un `switch` côté Dart, jamais affichés bruts.

---

## 10. Hors périmètre (suites possibles)

- **Appliquer une décision à la garde** (« Une fois validé, la garde du 10 au 25 avril est mise à
  jour ») : il faut relier une option de décision à une `CustodyException`. C'est un vrai chantier
  (conflits, priorité exception > vacances), à traiter dans un lot dédié. La maquette le montre comme
  cible.
- Créer un événement d'agenda à partir d'un sujet `appointment`.
- Pièces jointes (photo d'un mot du carnet) : stockage chiffré à concevoir.
- Passage de **tous** les gabarits web au traducteur : dette transverse, constatée ici et non traitée
  ici. Seul l'écran Messages est livré traduit.

---

## 11. i18n

Toutes les chaînes passent par le traducteur, dès la première ligne. Les clés sont en anglais et
structurées `écran.élément`. Extrait :

```yaml
nav:
    messages: "Messages"
messages:
    title: "Messages"
    eyebrow: "Coordination"
    filter:
        all: "Tous"
    feed:
        title: "Au quotidien"
        subtitle: "Les petits mots, archivés d'eux-mêmes après 30 jours"
        archived_link: "Voir les mots archivés"
        empty: "Aucun mot pour le moment."
    composer:
        placeholder: "Un mot pour {name}…"
        concerns: "Concerne"
        whole_family: "Toute la famille"
        follow_until: "Suivre jusqu'à une date…"
        send: "Envoyer"
    memo:
        replies_summary: "{count, plural, one {# réponse} other {# réponses}} · dernière de {name}"
        reply: "Répondre"
        collapse: "Replier"
        acknowledge: "Bien noté"
        acknowledged_by: "Bien noté par {name}"
        acknowledged_by_me: "Bien noté par vous"
        promoted: "Passé à suivre · {date}"
        new: "Nouveau"
    topics:
        title: "À suivre"
        subtitle: "Ce qui engage les mois à venir, rangé par date"
        new: "Sujet"
        settled_recently: "Réglés récemment ({count})"
    topic:
        type:
            discussion: "À discuter"
            decision: "À décider"
            todo: "À faire"
            appointment: "Rendez-vous"
        concerned_date: "Date concernée"
        answer_before: "Réponse avant"
        reminder: "Rappel"
        assignee: "Responsable"
        mark_done: "Marquer comme réglé"
        edit_dates: "Modifier les dates"
        see_in_custody: "Voir ces dates dans la garde"
        state:
            awaiting_me: "Votre réponse est attendue"
            awaiting_other: "En attente de {name}"
            assigned_to: "Pris en charge par {name}"
            unassigned: "Personne n'est désigné"
            options_no_choice: "{count, plural, one {# option} other {# options}} · aucun choix"
            messages: "{count, plural, one {# message} other {# messages}}"
horizon:
    overdue: "En retard"
    this_week: "Cette semaine"
    next_3_months: "D'ici 3 mois"
    later: "Plus tard"
    undated: "Sans date"
format:
    relative_future: "{months, plural, =0 {dans {days, plural, one {# jour} other {# jours}}} one {dans # mois} other {dans # mois}}"
```

Les racines `horizon.*` et `format.*` sont **transverses** : l'accueil (« À décider ensemble »
devient « À suivre ») les réutilise au lieu de les dupliquer. Les clés ARB côté mobile reprennent la
même arborescence en camelCase (`messagesFeedTitle`, `horizonThisWeek`, …).

---

## 12. Tests et définition de fait

**Backend (PHPUnit)**
- Unitaires :
  - `TopicHorizonClassifier`, avec horloge figée, fuseau `Europe/Paris` et bascule heure d'été (fin
    mars) ;
  - validation conditionnelle mot / sujet ;
  - calcul de `stateKey` ;
  - badge.
- Fonctionnels API :
  - création d'un mot ;
  - « Bien noté » : idempotent, `409` pour l'auteur ;
  - promotion : `409` si ce n'est pas un mot ;
  - flux paginé et archivage à 30 jours ;
  - **rôle `child` : `404` sur un mot, absent des listes, aucun fragment Mercure reçu** ;
  - tri « À suivre » ;
  - PATCH des dates avec verrou optimiste.
- Migration : chiffrement idempotent, puis `down()` qui rend les valeurs d'origine.
- Chiffrement : aucun texte clair de `title` ni de `body` dans un dump.
- Registre : le test de cohérence passe avec les deux nouvelles entrées.
- PHPStan niveau 8 sans erreur, php-cs-fixer propre, couverture ≥ 80 %.

**Web (Playwright)**
- Parcours : écrire un mot → l'autre parent le reçoit en temps réel → « Bien noté » → l'auteur voit
  l'accusé.
- Une réponse non lue ouvre le `<details>`.
- Passer un mot à suivre → il change de colonne.
- Viewports desktop et mobile.
- Accessibilité de base (axe) sur `/messages` et sur le détail d'un sujet.

**Mobile (Flutter)**
- Tests de widgets : `MemoCard` (repli/dépliage, accusé), `TopicCard` (vignette, état), bascule du
  segment.
- Test d'outbox : un mot créé hors ligne est rejoué une seule fois.
- Golden tests des deux vues.
- Couverture ≥ 70 %.

**Divers**
- OpenAPI réexporté et client Dart régénéré.
- `INSTALL.md` inchangé (aucune dépendance nouvelle).
- `PROGRESS.md` mis à jour.

---

## 13. Découpage proposé

Chaque étape est livrable seule et garde la CI verte.

1. **Socle de données** : migration (nature, dates, chiffrement `title`/`body`, `last_activity_at`,
   accusé), registre, Voter M-3, tri et horizon, ressource API, export OpenAPI, client Dart.
   *L'ancien écran continue de fonctionner* : tout l'existant est de nature `topic`.
2. **Web** : page `/messages` (deux colonnes, composeur, `<details>`, accusé, promotion), détail d'un
   sujet, topic Mercure dédié aux mots, i18n complète, suppression de `echanges.html.twig`, E2E.
3. **Mobile** : `MessagesScreen` (segments, flux, *À suivre*, composeur, *sheet* de promotion),
   outbox, ARB, tests.
4. **Notifications** : `memo_posted`, `topic_reminder`, sujets d'e-mail génériques (M-4),
   regroupement anti-rafale, push.
5. **Accueil** : l'encart « À décider ensemble » devient « À suivre » (3 prochains sujets, clés
   `horizon.*`).

---

## 14. Avancement

### Étape 1 — socle de données : livrée le 2026-12-11 (backend et client mobile)

Ce qui est en place, et les précisions apportées en codant :

- **Migration** `Version20261212090000` : nature, dates, responsable, rappel, promotion,
  `last_activity_at`, accusé ; `title` et `body` chiffrés en place (idempotent). Vérifiée en montée,
  descente et remontée sur la base de dev (289 échanges, aucun texte clair restant). `down()` supprime
  les mots (le schéma du Lot 6 ne sait pas les représenter) et ramène `done` à `decided`.
- **Compatibilité** : la liste `GET …/exchanges` renvoie **les sujets par défaut** (`nature=topic`) :
  les clients antérieurs à la refonte ne reçoivent jamais un mot sans titre. L'écran web du Lot 6 et
  l'accueil ne voient que les sujets. `status=decided` reste accepté pour clore une discussion.
- **M-3** : appliqué dans `ExchangeAccess::loadInFamily()` (404 sur toutes les routes item) et dans la
  liste (flux vide). **Temps réel** : les mots publient sur `/families/{id}/memos` et
  `/families/{id}/memos/{eid}`, que `RealtimeTokenProvider` n'accorde pas au rôle enfant.
- **Accusé** : `POST /exchanges/{id}/acknowledge` demande `exchanges:view` (comme le marquage lu) ;
  il vaut aussi lecture. **Promotion** : `POST /exchanges/{id}/promote` renvoie 200.
- **Filtre `child`** : les échanges de l'enfant **et** ceux de toute la famille.
- **Notifications** : en attendant l'étape 4, **un mot n'émet aucune notification** (ni à sa
  création, ni sur une réponse) : les gabarits actuels citent un titre qu'un mot n'a pas, et leurs
  destinataires incluraient le rôle enfant.
- **Export RGPD** : section `exchanges` (mots et sujets écrits par le sujet, déchiffrés).
- **Badge** (§3.3) : inchangé à ce stade (sujets ouverts), il bascule avec l'écran web (étape 2).
- **Tests** : `MessagingRedesignTest` (18 tests fonctionnels), `TopicHorizonClassifierTest`
  (14 cas). Suite complète verte (642 tests), PHPStan niveau 8 et php-cs-fixer propres.

**Client mobile** : client Dart régénéré depuis `contracts/openapi.json` (`swagger_parser` +
`build_runner`). `title` et `type` y deviennent optionnels : l'extension `ExchangeHeadline`
(`features/exchanges/application/exchange_headline.dart`) affiche le texte d'un mot à défaut de
titre. Tables de contrat (`api_routes_contract_test`) et barrel de couverture complétés. `dart
analyze` propre, 537 tests Flutter verts.

### Étape 2 — écran web Messages : livrée le 2026-12-12

- **Routes** : `/messages` (`app_messages`) et `/messages/sujets/{id}` (`app_messages_topic`). Un mot
  n'a pas de page : son lien redirige vers `/messages#memo-{id}`. `/echanges` répond **301** vers
  `/messages`, ou vers le détail du sujet si `?exchange=` porte un UUID : les liens des e-mails déjà
  envoyés restent valides, connexion comprise. `echanges.html.twig` est supprimé ; les styles
  `.exchanges__*` et `.exchange-detail__*` sont retirés d'`app.css` (il ne reste que la carte de
  l'accueil et le bloc de vote), ceux de l'écran vivent dans `styles/messages.css`.
- **Badge** (§3.3) : `AttentionCounter` (mots non lus + sujets en retard, en attente de moi ou dont je
  suis responsable), exposé à Twig par `messages_attention_count()`. Il n'est **pas encore exposé à
  l'API ni au mobile** : c'est l'étape 3.
- **Mots** : `ExchangeAssembler::feed()` attache les réponses en une seule requête
  (`MessageRepository::findForExchanges`). Intercalaires par jour d'activité dans le fuseau de la
  famille ; `messages_stamp` affiche la date à côté de l'heure quand un mot date d'un autre jour que
  son intercalaire (heure seule trompeuse).
- **Écarts assumés par rapport à §8** :
  - le `<details>` sert **aussi** au « Répondre » d'un mot sans réponse (un seul mécanisme, sans JS) ;
  - le passage d'une à deux colonnes se fait par **container query** (`@container messages`), pas par
    `@media` : la colonne principale varie avec la barre latérale repliable ;
  - le détail d'un sujet est une **page**, pas un Turbo Frame (§8.1 le permettait) ;
  - le texte du composeur n'est pas `required` en HTML : obligatoire pour un mot, facultatif pour un
    sujet, le contrôleur le vérifie et lève le message natif du navigateur ;
  - pour une décision, la ligne d'état de la carte est masquée sur le détail, au profit du bloc de
    vote, qui dit « Votre choix est attendu, comme celui de … » (clé `awaiting_me_and`).
- **Accueil** : la carte pointe vers les nouvelles routes et prend le libellé de type traduit ; le
  reste de la carte est encore en dur (étape 5).
- **Tests** : `MessagesWebTest` (6 tests : fil déplié si réponse non lue, accusé visible de l'auteur,
  M-3 jusque dans l'abonnement temps réel, redirection d'un mot, badge, filtre enfant et archives),
  `MessagesExtensionTest` (3 tests unitaires, horloge figée) ; tests web du Lot 6 réécrits sur le
  nouvel écran. E2E : `messages.spec.ts` (deux parents : mot reçu en direct, « Bien noté » qui revient
  à l'auteur, réponse non lue qui déplie le fil ; un parent : promotion, règlement, vote) remplace
  `lot6-echanges.spec.ts` ; `realtime.spec.ts` et `responsive.spec.ts` visent `/messages`.
  **Portes** : PHPUnit 651 tests verts, PHPStan niveau 8 et php-cs-fixer propres, `lint:twig` et
  `lint:yaml` OK, E2E Playwright 27/27.
- **Piège d'environnement** : si le hub Mercure de dev (`docker compose up -d mercure`, port 3000)
  tourne, `symfony serve` l'injecte et il remplace celui de la pile E2E (port 13000) ; les
  abonnements sont alors refusés (401). Arrêter le hub de dev avant `e2e-local.sh`.

### Étape 3 — écran mobile Messages : livrée le 2026-12-12

- **Backend** (deux ajouts pour le mobile) :
  - `GET /api/families/{familyId}/messages/attention` → `{familyId, count}` : le badge « ce qui
    m'attend » (§3.3), servi par le même `AttentionCounter` que le web ;
  - le flux `?nature=memo` porte désormais les **réponses** de chaque mot (`messages`, une seule
    requête via `ExchangeAssembler::feed`) ; la liste des sujets reste sans fil.

  OpenAPI réexporté, client Dart régénéré (nouveau tag `messages_attention`).
- **Module** : `features/exchanges/` renommé `features/messages/`. Le dépôt, les providers et le
  détail gardent leurs noms ; l'ancienne liste `ExchangesScreen` est supprimée.
- **`MessagesScreen`** : `CupertinoSlidingSegmentedControl` *Au quotidien* / *À suivre · n*.
  - **Au quotidien** : bandeau du prochain sujet (en retard ou cette semaine), mots groupés par
    jour, `MemoCard` avec fil en `ExpansionTile` déplié d'office s'il y a une réponse non lue,
    « Bien noté », menu ⋯ (« Suivre jusqu'à une date », « Copier le texte »), mots archivés,
    composeur fixé en bas (puces enfant, bouton calendrier vers la feuille de sujet, envoi).
  - **À suivre** : sujets groupés par horizon, `TopicCard` avec vignette date (libellé accessible
    « date, compte à rebours »), « Réglés récemment » replié, « Nouveau sujet à suivre ».
  - Les mots affichés non lus sont marqués lus par un appel silencieux (X5).
  - **Rôle enfant** : ni segment, ni mots, ni composeur ; l'abonnement au topic des mots n'est pas
    ouvert (M-3).
- **Feuille de sujet** (`TopicSheet`) : création, ou promotion d'un mot (le mot est cité). Champs :
  titre, type (4), description et enfant (création seulement), date concernée, réponse avant,
  options d'une décision.
- **Détail** : titre « Messages », pastilles type et enfant, date concernée, « Marquer réglé »
  (`done`) puis « Rouvrir ».
- **Hors ligne** : écrire un mot, répondre à un mot et « Bien noté » passent par l'outbox, avec la
  même `Idempotency-Key` que la tentative en ligne. Leur effet est affiché tout de suite
  (`applyPendingToMemos` : mot « En attente d'envoi », réponse ajoutée au fil, bouton d'accusé
  retiré). Promotion et vote restent en ligne seulement. Le cache stocke séparément les sujets, les
  mots et les mots archivés.
- **Temps réel** : `memosSignalProvider` (topic `/families/{id}/memos`) ; tous les signaux
  invalident aussi le badge.
- **Écarts assumés par rapport à §9** :
  - Messages n'est **pas un onglet** : la barre compte déjà jusqu'à cinq onglets (limite iOS, avec
    Dépenses). L'accès reste la carte de l'accueil, qui affiche le badge « ce qui m'attend ».
  - **Pas de tests golden** : le projet n'a pas d'infrastructure golden (polices non chargées en
    test). Les deux vues sont couvertes par des tests de widgets.
  - Le **responsable** d'un « À faire » s'affiche mais ne se choisit pas encore depuis le mobile.
  - « Marquer réglé » ne demande plus de confirmation : l'état se rouvre, la confirmation du C46
    protégeait une clôture définitive.
  - Les réponses dans le fil d'un **sujet** (détail) restent en ligne seulement, comme avant ;
    seules les réponses aux mots passent par l'outbox.
- **i18n** : clés ARB `messages*` ; 25 clés de l'ancienne liste devenues orphelines sont retirées.
- **Tests** :
  - backend : 2 tests API (réponses dans le flux, badge selon le rôle) ;
  - mobile : `messages_format_test` (7), `pending_memos_test` (4, dont « un mot créé hors ligne est
    rejoué une seule fois »), `messages_screen_test` (8 tests de widgets) ; tests du détail, de
    l'accueil, de la navigation push et du contrat de routes adaptés.

  **Portes** : PHPUnit 653 tests, PHPStan niveau 8 et php-cs-fixer propres, contrat OpenAPI à jour ;
  `dart format` et `dart analyze --fatal-infos` propres, 548 tests Flutter, couverture 83,1 %.

### Étape 4 — notifications : livrée le 2026-12-12

- **Types** : `memo_posted`, `memo_replied` (**ajouté**, voir écarts) et `topic_reminder`, dans la
  catégorie `exchanges`. Les trois sont réservés aux adultes (`NotificationType::adultsOnly()`,
  appliqué par `RecipientResolver` et `NotificationEmitter::emitTo`) : un enfant habilité aux
  échanges ne reçoit ni l'existence d'un mot (M-3), ni le rappel d'un sujet.
- **Émission** : `MessagingNotifications` (service unique) remplace les appels directs des
  processeurs de création de sujet et de réponse. Le web passe par la même API, il n'y a donc qu'un
  point d'émission.
- **Anti-rafale** : un mot qui suit de moins de 10 minutes un autre mot du même auteur ne notifie
  pas. Même règle pour les réponses d'un même auteur dans un même mot. Un autre auteur n'est pas
  concerné.
- **Rappel** (`topic_reminder`) : ajouté à la passe `SendDeadlineReminders` (toutes les 15 min).
  Il part le jour `remind_on`, à partir de 08:00 dans le fuseau de la famille, pour un sujet
  ouvert. Clé `topic_reminder:{id}:{date}:{destinataire}` : un seul envoi par date de rappel.
- **Minimisation (M-4)** :
  - la file Messenger ne transporte que `authorId`, `childId`, `exchangeId` et le titre d'un sujet.
    Le nom de l'auteur et le prénom de l'enfant (🔒) sont résolus au rendu de l'e-mail ; un auteur
    retiré depuis devient « Un parent » ;
  - les sujets des e-mails d'échanges sont tous génériques (« Nouveau mot de Marc », « Nouveau
    sujet à suivre », « Une décision a été prise »…). Le titre d'un sujet n'apparaît que dans le
    corps ; le texte d'un mot ou d'une réponse, jamais ;
  - un e-mail de mot mène à `/messages`, celui d'un sujet à `/messages/sujets/{id}` ;
  - **push** : aucun titre, aucun texte, **aucun nom** (« Nouveau mot — Ouvrez l'application pour
    le lire »).
- **Libellés** : la catégorie de notification s'appelle désormais « Messages » (web et mobile).
- **Mobile** : le tap sur un push de mot ouvre « Au quotidien » ; celui d'un sujet ouvre son détail
  au-dessus de « À suivre ».
- **Écarts assumés par rapport à §7** :
  - `memo_replied` est un type à part, et non `exchange_message`. Sans cela, un enfant habilité aux
    échanges recevrait la notification d'une réponse à un mot qu'il ne voit pas (M-3).
  - Le **push ne nomme pas l'auteur** (« Nouveau mot » plutôt que « Nouveau mot de Marc ») : la
    règle du Lot 11 interdit tout champ 🔒 dans un push, qui transite par Google et Apple et
    s'affiche sur l'écran verrouillé. L'e-mail, lui, nomme l'auteur.
  - La promotion d'un mot en sujet ne notifie pas : les deux parents connaissent déjà le mot.
- **Tests** :
  - `MessagingRedesignTest` (+4) : destinataires adultes seulement et payload sans texte ni prénom,
    anti-rafale, réponses à un mot et à un sujet, rendu des e-mails ;
  - `DeadlineReminderLot7Test` (+2) : rappel à 08:00 locales, ni la veille, ni pour un sujet
    réglé, ni pour un enfant ;
  - `PushPipelineLot11Test` adapté (push sans titre) ; `push_navigation_test` (+1, et segment
    vérifié).

  **Portes** : PHPUnit 659 tests, PHPStan et php-cs-fixer propres, contrat OpenAPI inchangé ;
  `dart format` et `dart analyze` propres, 549 tests Flutter, couverture 83,1 %.

### Étape 5 — encart d'accueil « À suivre » : livrée le 2026-12-12

- **Web** : l'encart « À décider ensemble » devient « À suivre ». Il montre les **3 prochains sujets
  ouverts** (au lieu de 4), dans l'ordre des horizons, groupés sous les libellés transverses
  `horizon.*`. Les cartes sont celles de la colonne de Messages (`_topic_card.html.twig`), calculées
  pour le lecteur : ligne d'état (« Votre choix est attendu »), sujet non lu. Lien « Tous les
  sujets → » vers `/messages#a-suivre`.
  - Les libellés de l'encart passent par le traducteur (`home.topics.*`). Les autres encarts de
    l'accueil restent en dur : c'est hors du périmètre de la refonte.
  - Les styles de l'ancienne carte (`.exchange-card`, `.exchange-tag`, `.avatar--18`) sont retirés
    d'`app.css` : plus aucun gabarit ne les emploie.
- **Mobile** : l'accueil n'avait que la carte d'accès à Messages (badge « ce qui m'attend », qui
  reste). Un encart « À suivre » s'y ajoute, construit comme « À venir » : les 3 prochains sujets
  ouverts sous leur horizon, avec `TopicCard`. Un tap ouvre le détail ; « Tous les sujets » ouvre
  Messages sur « À suivre ». L'encart est masqué sans accès aux échanges, et vide sinon (« Rien à
  suivre pour le moment. »). Il est abonné au signal temps réel de la liste des sujets.
  - Clés ARB `homeTopics*`. Les clés `homeDecisions*`, inutilisées, sont retirées.
- **Tests** : `WebPagesTest` (encart, horizon, lien vers le détail), `home_screens_test` (+2 : trois
  sujets ouverts groupés par horizon, état vide). L'E2E `responsive.spec.ts` passe sur l'accueil.

  **Portes** : PHPUnit 659 tests, PHPStan et php-cs-fixer propres, `lint:twig` OK ;
  `dart format` et `dart analyze` propres, 551 tests Flutter, couverture 83,2 %.

**La refonte (§13, étapes 1 à 5) est complète en code (branche `feat/refonte-messagerie`, commitée le 2026-12-22).** Il reste à la vérifier sur un appareil réel.
