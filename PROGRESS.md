# Avancement d'implémentation — CoParentPlanner

> **Document de reprise.** Mis à jour régulièrement pour reprendre le travail facilement entre
> sessions. Source de vérité fonctionnelle : `specs/cdc.md` + `specs/lots/`. Invariants : `CLAUDE.md`.
> Maquettes (rendu visuel fait foi) : `specs/design/` (`CoParentPlanner Desktop.dc.html`, variante
> mobile, `ios-frame.jsx`, `screenshots/`).

Dernier ajout : **2026-12-22** — l'overlay des familles liées est **réservé aux membres des deux familles** (`OverlayAccess`, `FamilyLink.overlayAvailable`, Lot 5 §3.2) ; l'accueil liste les « Mots à noter » (web et mobile) ; le responsable d'un nouvel événement est par défaut la personne qui l'ajoute.

En cours : **2026-12-12** — **Refonte de la messagerie** (`specs/refonte-messagerie-2026-12.md`, avancement au §14) : étape 1 (socle de données, API, client Dart), étape 2 (écran web `/messages` en deux colonnes « Au quotidien » / « À suivre », détail `/messages/sujets/{id}`, `/echanges` redirigé en 301) et étape 3 (écran mobile `MessagesScreen`, badge `GET …/messages/attention`, mots, réponses et accusés hors ligne) et étape 4 (notifications `memo_posted` / `memo_replied` / `topic_reminder`, adultes seulement, anti-rafale de 10 min, sujets d'e-mail et push génériques M-4) et étape 5 (encart d'accueil « À suivre » : 3 prochains sujets par horizon, web et mobile) livrées. La refonte est complète en code (branche `feat/refonte-messagerie`, revue de sécurité 2026-12 intégrée) ; reste la recette sur appareil.

Dernière mise à jour : **2026-12-22** — **Nouveautés Symfony 8.2 adoptées, et les écrans web ne portent plus aucun texte.** (1) *Gains rapides* : intégrité SRI `sha384` sur l'importmap et âge minimal de 7 jours pour `importmap:update` ; blocs `when@test` de `security.yaml`/`validator.yaml` supprimés (implicites avec `framework.test`). `logout_button()` **écarté** : il suppose une section `logout:` sur le pare-feu, donc une refonte de `SecurityController::logout`. (2) *Tests* : assertions Messenger natives (`QueuedMessagesTrait` par-dessus `getQueuedMessages()`), et un test de contrat de `OpendatasoftSchoolHolidaysProvider` rejoué depuis un **enregistrement HAR réel** (`#[UseRecord]`, `symfony/phpunit-bridge` en dev ; rafraîchir avec `SYMFONY_HTTP_RECORDER=record`). (3) *i18n* : tous les gabarits Twig **et** les contrôleurs Stimulus lisent le catalogue — clés `web.*` (`web.common`, un bloc par écran, `web.js.*` sérialisé dans la page par `js_translations()` et lu par `t()` de `assets/i18n.js`) ; `FrenchDate` devient le service `DateLabels` ; phrases à balises par `trans_html`. Rendu français inchangé (comparaison avant/après de 166 pages servies par la suite fonctionnelle), à l'échappement des apostrophes près. `WebTranslationKeysTest` échoue sur une clé absente ou morte. (4) *E2E* : `waitForTurboVisit` — le parcours agenda continuait sur l'**aperçu en cache** de Turbo, remplacé ensuite par la réponse du serveur ; course déjà présente, intermittente. **Reste** : libellés des enums côté PHP sans appelant (`CustodyPalette::label()`), statut technique des familles liées affiché brut (`pending`/`active`).

Antérieur : **2026-09-23** — **Lot 11 livré en code : le canal push mobile existe, de bout en bout, et attend ses identifiants.** Backend (`DeviceToken` 🔒, `/api/me/devices`, préférences `push` en opt-in, `SendPushNotification` idempotent par appareil, passerelle FCM HTTP v1, purge et effacement RGPD), mobile (permission demandée sur un geste, enregistrement et rotation du jeton, outbox hors-ligne, tap → bon écran et bonne famille, bannière de premier plan sans doublon, liste des appareils révocables), configuration native iOS/Android et relais des identifiants par le `Fastfile`. **Arbitrage du 2026-09-23 : tout passe par FCM**, qui relaie APNs — le backend n'a qu'un compte de service, pas de clé APNs ; écart assumé au §0.2 de la spec (pas d'`ApnsSender`). **Reste hors code** : créer le projet Firebase, déposer la clé APNs, cocher la capacité Push de l'App ID et régénérer les profils match, puis valider sur un iPhone réel via TestFlight (`infra/INSTALL.md §G`). Détail : §6, entrée du 2026-09-23 (Lot 11).

Antérieur : **2026-09-18** — **Lot 10 livré : les dépenses partagées existent, module par module.** Backend (entités `Expense`/`ExpenseShare`/`expense_child`, Voter, solde, agrégats, rappel), front web (`/depenses`, grille 2 colonnes du §8), mobile (5ᵉ onglet conditionnel, saisie hors-ligne), E2E et contrat. **Trois arbitrages PO rendus le 2026-09-18** : `DELETE /api/expenses/{id}` et `POST /api/expenses/{id}/reminder` sont exposés (extensions assumées du cdc §6.2) ; la **pondération par enfant est écartée** — neutre sur le partage entre parents par linéarité (§3.1.D), une pondération non persistée n'aurait été observable nulle part, `expense_child` reste donc la table nue du cdc §5.2 ; cooldown de rappel à **72 h** par dépense. **Ce que les tests ont trouvé** : un titulaire de part anonymisé faisait porter **tout** le montant au parent survivant (le balayage d'arrondi l'a pris en défaut), un partage ré-édité heurtait l'unicité `(expense_id, membership_id)` en 500, et `read: false` sur le GET du solde renvoyait `null` en 200. Détail : §6, entrée du 2026-09-18 (Lot 10).

Antérieur : **2026-09-18** — **Les deux dettes techniques sont soldées, et l'une d'elles cachait un vrai défaut.** (1) Un test E2E **exerce** enfin une mise à jour poussée de bout en bout : écran ouvert, mutation faite hors de la page, aucune navigation déclenchée par le test — ce qui apparaît ne peut venir que du hub. Il a été vérifié en panne des deux côtés (poussée coupée, puis retour au `<turbo-stream-source>` du défaut C2). (2) L'overlay agenda mobile passe au **client généré** : le blocage n'était pas le mobile mais le contrat, qui déclarait une seule forme là où `overlay=` en renvoie deux ; `EventResource` porte désormais le discriminant `source`/`color`/`editable`/`linkedFamilyId`. **Défaut trouvé en chemin** : sur un écran temps réel, la poussée déclenchée par sa *propre* mutation remplaçait le corps de la page et **effaçait la confirmation de succès** — celle-ci avait déjà été consommée du `sessionStorage` par son premier affichage. C'est ce qui rendait la suite E2E instable à cache froid, instabilité que `retries: 1` masquait en CI. Détail : §6, entrée du 2026-09-18.

Antérieur : **2026-09-17** — **Les informations sur les enfants sont chiffrées au repos.** `Child.firstName`, `Child.schoolLabel` et `Child.info` passent en 🔒 (AES-256-GCM applicatif) : ce sont des données de **mineurs**, et elles étaient les dernières à rendre un dump SQL brut lisible. La décision PO du 2026-08-27 attendait depuis trois semaines parce qu'elle bute sur un vrai point dur — **le tri sur le prénom**, qu'un `ORDER BY` ne peut plus rendre. Il passe en PHP (`ChildSorter`, `Collator` de la locale active) et `ChildRepository::findByFamily()` devient le **point de passage unique** pour lister les enfants ; l'index aveugle, envisagé dans le registre, a été écarté — un HMAC répond à l'égalité, pas à l'ordre. Nouveau type Doctrine `encrypted_json` pour `info` (JSON sérialisé **puis** chiffré, colonne TEXT). Migration `Version20260917204656` avec **reprise des lignes existantes**, aller-retour vérifié sur 191 enfants réels. Détail : §6, entrée du 2026-09-17.

Antérieur : **2026-09-11** — **La garde se compte désormais en heures, plus en journées.** « Échanger ce jour » demande *quand* : jour et heure de début (la veille ou le jour même), jour et heure de fin (le jour même ou le lendemain), **préremplis avec le créneau que la famille vivrait** — prolongation depuis la transmission de la veille quand le parent avait déjà les enfants, reprise le matin même sinon (nouvelle heure de famille `day_start_time`, 08:00 par défaut). Le moteur **matérialise le découpage horaire** de chaque journée (`CustodyDay.segments`) : une case porte une, deux ou trois teintes, avec un filet par frontière. **Convention de transmission révisée** : elle se lit sur la **dernière** case d'un bloc — « A jusqu'au 25, B du 26 au 28, échange 18:00 » met les enfants chez A jusqu'au 25 à 18:00, et c'est la case du **25** qui est bicolore (la version d'hier décalait le planning d'un jour). La journée est **comptée au parent majoritaire en heures** (initiale de la case et statistiques). Amendements écrits au **cdc §3.3 (US-CUST-10), §5.2 et §8.3**. Détail : §6, entrée du 2026-09-11.

Antérieur : **2026-09-10** — **Ré-échanger un jour DÉFAIT l'échange au lieu de l'empiler.** « Échanger ce jour » créait une exception d'un jour ; le refaire sur la même date en créait une **seconde**, en sens inverse : deux exceptions contradictoires que seul l'ordre d'application du moteur départageait, et que l'écran Réglages listait toutes les deux. La fiche de jour propose désormais **« Annuler l'échange »** quand le jour tient son attribution d'une exception qui ne porte que lui — l'exception est **retirée**, le jour revient au rythme (ou à sa règle de vacances). Garde-fou côté serveur, pour tout client : une création d'exception sur une plage **déjà** occupée par une exception de plage identique la **remplace**, et un rejeu à l'identique (même plage, même parent) rend l'existante au lieu d'une jumelle. Une exception de **plusieurs** jours n'est pas annulable depuis la fiche d'un seul — la retirer là toucherait des dates non regardées. Détail : §6, entrée du 2026-09-10.

Antérieur : **2026-09-10** — **Le jour d'échange se partage entre les deux parents.** Le moteur attribue chaque `CustodyDay` à **un** parent, celui qui **reçoit** les enfants : une case peinte en entier à sa couleur donnait à un échange de 19:00 l'apparence d'une journée pleine, alors que 79,2 % s'étaient passés chez l'autre. Les cases d'un jour d'échange portent désormais les **deux teintes**, au prorata de `handover_time`, séparées par un **filet** — une forme, seul canal qui survive aux niveaux de gris et au contraste forcé, où les deux fonds se confondent (§8.1). Trois surfaces des deux côtés : calendrier `/garde`, mini-semaine de l'accueil, fiche de jour (qui **écrit** le partage plutôt que de le laisser à la couleur). **Rien du moteur ni des statistiques n'a bougé** : c'est un partage d'affichage, les jours restent comptés entiers. Amendement écrit au **cdc §8.3**. Détail : §6, entrée du 2026-09-10.

Antérieur : **2026-09-10** — **Session web : une heure d'inactivité tolérée.** Le JWT d'accès vivait 15 min *depuis la connexion* : une navigation après une pause — ou même après 15 min de lecture — renvoyait à `/login`, sans rattrapage possible (le cookie `refresh_token` est limité au chemin `/api/auth/refresh`, il n'accompagne donc pas un GET de page ; seules les mutations JS savaient rejouer après un refresh). `ACCESS_TOKEN_TTL` passe à **3600 s** et, surtout, `SlidingSessionSubscriber` **ré-émet le JWT à chaque navigation** authentifiée : le délai se compte désormais depuis la **dernière activité**, pas depuis la connexion. Le refresh token n'est **pas** tourné au passage (deux onglets parallèles seraient pris pour un rejeu et invalideraient toute la famille de jetons). Détail : §6, entrée du 2026-09-10.

Antérieur : **2026-09-10** — **Import des vacances scolaires : l'horizon, pas la seule année en cours.** L'import n'interrogeait la source que pour l'année scolaire retournée par `currentSchoolYear()` (bascule en septembre) : lancé en été, il ramenait l'année qui s'achève — d'où le « ça récupère les anciennes vacances ». Il couvre désormais toutes les années traversées par l'horizon glissant de 18 mois, une année non publiée renvoyant une liste vide (mise en cache 1 jour au lieu de 7, et sans jamais balayer les périodes déjà importées). Deux effets de bord du même symptôme corrigés : les périodes révolues, qui ouvraient la liste des réglages, sont repliées à part ; et l'onglet « garde » des réglages s'abonne au topic temps réel `/families/{id}/custody`, faute de quoi le rechargement qui suit le 202 de l'import précédait toujours la fin du worker. Enfin, l'été n'apparaissait pas non plus : tant que la rentrée suivante n'est pas fixée, la source ne publie qu'un marqueur ponctuel « Début des Vacances d'Été » (`start == end`), écarté comme période vide — il est désormais matérialisé jusqu'au 31 août sous son libellé définitif, fin provisoire que le prochain import rectifiera sans détruire la règle de garde. Détail : §6, entrée du 2026-09-10.

Antérieur : **2026-09-08** — **Évolutions E2, E3 et E5 livrées : les cinq lots de `specs/evolutions-2026-09.md` sont clos**. **`E2` — le foyer** : un service unique, `Household`, nomme le foyer d'un parent (« Sophie », ou « Sophie et Bob ») et répond à « qui accompagne ce parent ? » **quel que soit le côté qui porte la relation** — la colonne vit sur le beau-parent, la question se pose depuis le parent. Trois surfaces : fiche de jour (« Chez Sophie » / « avec Bob »), sélecteur de responsable d'activité (« Bob · conjoint·e de Sophie », qui situe enfin les quatre adultes d'un foyer recomposé) et préremplissage des droits. **Le moteur de garde n'a pas bougé** : `CustodyDay` désigne toujours le seul parent, la priorité exception > vacances > base est intacte, les statistiques restent sur les jours effectifs — le rattachement est de la présentation, rien n'est compté au conjoint. Le préremplissage reste **une commodité de saisie** : rien n'est accordé avant soumission, `RightsNormalizer::capForRole` plafonne, et côté mobile la reprise rabaisse elle-même `edit` à `view` pour un rôle enfant (sans quoi elle contournerait C50). **Limite assumée** : l'association n'est pas posée à l'invitation — elle relie deux memberships, celui de l'invité·e n'existe qu'à l'acceptation ; elle se déclare depuis la liste des membres. **`E3` — nommer le foyer dans l'e-mail** : quand la modification porte sur **un jour identifié**, le corps dit « Le 12 septembre 2026 est désormais chez Sophie et Bob » au lieu du générique ; sur une période ou un changement de rythme, la phrase serait fausse, le corps générique est conservé. **Le payload ne transporte que des identifiants** : le nom est résolu à l'envoi, un payload Messenger vivant en clair dans `messenger_messages` — y recopier un `full_name` 🔒 le ferait fuiter dans un dump SQL brut. Aucune ligne de diffusion écrite (arbitrage A-3 : `RecipientResolver` satisfaisait déjà la règle). **`E5` — le rendu des couleurs** : le web lit `--slot-a*`/`--slot-b*`, posés **côté serveur** sur le conteneur applicatif ; conséquence heureuse, la page mise en cache par le service worker embarque ses couleurs et le planning ne change pas d'apparence en mode avion — l'exigence hors-ligne satisfaite sans une ligne de JS. Mobile : `custodyPaletteProvider` + cache de lecture. Choix dans **Paramètres › Planning de garde sous `custody ≥ view`** des deux côtés ; côté mobile l'écran porte deux sections sous **deux droits différents**, le formulaire de rythme s'y masque lui-même — le droit est vérifié là où il s'applique, pas à l'entrée du chemin. **Trois défauts trouvés par les garde-fous** : la règle « deux slots distincts » ne comparait qu'aux préférences **enregistrées**, si bien que sur un planning vierge on pouvait peindre B en terracotta alors que A l'est par défaut (trouvé par l'E2E ; la comparaison porte désormais sur les teintes **effectives**) ; le sélecteur de responsable **débordait de 74 px** faute d'`isExpanded` (trouvé par le test widget) ; deux tests de l'écran de réglages mobile **ne déclaraient aucun droit** et ne passaient que parce que le chemin d'accès était réservé à `custody:edit`. **Écart de rendu assumé, écrit au cdc §8.2** : la table des huit teintes devient la source unique (CSS, enum PHP, catalogue Dart) ; le fond du parent A passe de `#FBF4EE` (presque blanc) à `#F6E7DE`, ce qui **égalise** les deux slots — initiale à 6,8:1, chiffre de statistique à 4,5:1 en texte large. Le §8.1 s'applique sans exception : l'initiale reste affichée quelle que soit la palette (vérifié web, mobile et E2E sous contraste forcé). Portes : backend **457 tests / 4 074 assertions**, couverture **87,3 %**, PHPStan 0, cs-fixer 0, Twig 38 ; mobile **431 tests**, couverture **83,3 %**, analyze 0, format 0 ; **E2E 23/23**. **Contrat OpenAPI inchangé** (aucun champ nouveau) — client Dart non régénéré ; registre des données inchangé ; aucune dépendance ajoutée, `INSTALL.md` inchangé.

Antérieur : **2026-09-05** — **Revue UX/UI des échanges CLOSE : X6 livré, 9 points sur 9** (`specs/revue-echanges-ux-2026-09.md`). **Point 7** — l'échéance se corrige depuis l'écran : le serveur l'acceptait depuis toujours (`''` efface, `null` = inchangée), aucune UI ne l'offrait ; la nuance `''`/`null`, tout le contrat de cet endpoint, n'était couverte par aucun test — elle l'est, y compris « un PATCH qui ne parle pas d'échéance ne l'efface pas ». **Point 8** — le formulaire de création ne demande plus que type, titre et message ; l'enfant et l'échéance se déplient derrière « Plus d'options », et **d'eux-mêmes** quand on choisit « Décision » (qui a presque toujours une date). On déplie, jamais on ne replie. **Point 9 — temps réel mobile**, le vrai reste à faire : les Lots 3/4/6 l'avaient différé, défendable pour la garde et l'agenda, beaucoup moins là où deux personnes s'écrivent. Quatre décisions : le serveur pousse un **signal** (`<turbo-stream action="refresh">`) et non une charge utile, donc le mobile **relit l'état canonique** comme après une mutation — aucun contenu ne transite par un chemin non testé ; les topics lisibles restent décidés par le serveur (`/api/realtime/token`, scopé famille, §3.12) ; l'abonnement vit dans un provider **`autoDispose`** et non dans un `State` d'écran — il se ferme quand plus personne n'écoute et se rouvre à la bascule de famille, un abonnement survivant écouterait les topics de l'ancienne ; une **coupure est la situation normale** d'un flux long, reprise à attente croissante plafonnée. Le découpage SSE est isolé (`core/realtime/sse.dart`) et couvert par six tests : compter les battements de cœur de Mercure ferait recharger l'écran toutes les quinze secondes. **Aucune dépendance ajoutée** (l'abonnement tient sur `dio`) — `INSTALL.md` inchangé. Portes : backend **445 tests / 3 947 assertions**, PHPStan 0, cs-fixer 0, Twig 38 ; mobile **418 tests**, couverture **83,0 %**, analyze 0, format 0 ; **E2E 23/23** (le parcours Lot 6 exerce la correction d'échéance de bout en bout).

Antérieur : **2026-09-05** — **Revue des échanges : X3, X4 et X5 livrés** (`specs/revue-echanges-ux-2026-09.md`). **`X3`** — le fil posait tous les messages à gauche, avatar compris : deux parents qui s'écrivent lisaient un journal, pas un dialogue ; les siens passent à droite, sans avatar ni signature (on sait qui l'on est). **`X4`** — la carte de liste écrivait « Un enfant » alors qu'elle avait l'identifiant sans le prénom, et taisait l'auteur : `ExchangeResource.childName` entre au contrat, parce que le mobile le résolvait depuis la liste des enfants, qui n'est pas toujours chargée — un échange concernant Léa s'annonçait alors « Toute la famille » ; le test web a levé un oubli au passage, le **détail** disait lui aussi « Un enfant concerné ». **`X5`** — **non-lus** : nouvelle entité `ExchangeRead` (membre × échange), `POST /api/exchanges/{id}/read`, `hasUnread` sur la ressource. Quatre décisions : le marquage est un **POST**, jamais un effet de bord du `GET` (précédent du projet sur l'aperçu d'invitation — et surtout, Turbo précharge les liens au survol, un GET écrivant aurait fait tomber les pastilles de fils jamais ouverts) ; le repère est un **identifiant de message**, pas une date — la première version comparait des horodatages et **le test l'a prise en défaut**, le schéma les stockant à la seconde, si bien qu'une réponse de la même seconde qu'une lecture passait pour déjà lue (`DISTINCT ON` pour toute la liste : PostgreSQL 16 n'a pas d'agrégat `max(uuid)`) ; **écrire vaut lire** (créer un échange ou y poster marque son auteur lecteur, sinon il retrouve ses propres écrits en gras) ; **`exchanges:view` suffit** et rien n'est publié sur Mercure — la lecture est strictement personnelle, l'API ne renvoie que `hasUnread` du point de vue de l'appelant. Marqueur jamais seulement chromatique (§8.1) : pastille, graisse du titre et « Non lu » pour les lecteurs d'écran, des deux côtés. Entrée de registre ajoutée (`ExchangeRead.lastReadAt`). Portes : backend **443 tests / 3 906 assertions**, PHPStan 0, cs-fixer 0, Twig 38 ; mobile **404 tests**, couverture **82,9 %**, analyze 0, format 0 ; **E2E 23/23** ×2.

Antérieur : **2026-09-05** — **Évolutions E1 et E4 livrées** (`specs/evolutions-2026-09.md`). **`E1`** — association parent ↔ beau-parent : `Membership.partner_membership_id`, auto-référence nullable **portée par le beau-parent**, `SET NULL` et index unique (1 ↔ 1) ; `PartnerWriter` centralise les quatre refus (cible hors famille, rôles incompatibles, auto-association, parent déjà pris) et **accepte les deux sens de saisie** — l'admin désigne le conjoint depuis l'une ou l'autre ligne, sans savoir de quel côté la relation est stockée ; un changement de rôle qui rend le couple absurde le retire de lui-même ; rendu **des deux côtés** par un index miroir construit en une passe. **Entrée au registre des données personnelles** : le champ relie deux personnes identifiées et énonce une information de vie privée, il n'est pas chiffrable (clé étrangère) et sa protection tient au contrôle d'accès. **`E4`** — couleurs du planning par spectateur : **§8 amendé (nouveau §8.2) avant l'implémentation**, comme prévu — tokens du §8 en valeurs par défaut, personnalisation locale au spectateur, palette fermée de 8 teintes, §8.1 sans exception (les initiales restent affichées) ; `CustodyColorPreference` est clé sur **(spectateur, membre observé)** et non sur le slot A/B ; deux règles serveur (teinte hors catalogue refusée, deux parents jamais de la même couleur) ; lecture et écriture sous **`custody ≥ view`**, car choisir ses couleurs est une préférence personnelle offerte à qui **voit** le planning. **Deux pièges d'outillage** : le cache de métadonnées d'API Platform survit à l'ajout d'une propriété (le champ était écrit en base mais absent des réponses ET de l'OpenAPI — `cache:clear` dev et test), et les entités chargées avant une requête HTTP sont **détachées** par la réinitialisation du client de test (leurs modifications ne produisent aucun `UPDATE`, en silence). **Deux garde-fous ont mordu** : la porte de drift du client Dart (C67) a vu les fichiers générés non suivis, et le test de contrat des routes mobiles (C17) a exigé de décider explicitement du scope famille de la nouvelle route. Course E2E `lot6-echanges` corrigée au passage (une confirmation de succès attendue après un **clic de navigation**). Portes : backend **435 tests / 3 727 assertions** (421 avant), PHPStan 0, cs-fixer 0, Twig 38 ; mobile **393 tests**, couverture 82,5 % ; **E2E 23/23** ; OpenAPI ré-exporté, client Dart régénéré, deux migrations, registre à jour. **Restent E2, E3 et E5.**

Antérieur : **2026-09-05** — **Revue web CLOSE : la liste « Reste à traiter » (finitions P2/P3) est traitée, soit 39 constats sur 39.** **Sept des vingt-deux points étaient déjà corrigés** par les étapes 1 à 6 — la liste datait du 27/07 — et chacun a été re-vérifié dans le code avant d'être écarté : `aria-label` des cases (livré avec 6.1), barres A/B 50/50, bande morte de 348 px, champs de série visibles hors récurrence (le vrai coupable était le `[hidden]` de la feuille UA), parent bénéficiaire des exceptions, prénoms tronqués des cartes-nuit (devenues des initiales), « Parent A/B » avant le premier enregistrement ; cartes imbriquées vérifiées par analyse de l'arbre des gabarits. **Accessibilité** : les libellés du panneau d'édition d'événement étaient posés avant leur champ sans `for` ni enveloppe — rien ne les associait (WCAG 1.3.1/4.1.2), la clé combinant désormais l'événement **et** la date d'occurrence puisque le panneau se répète ; **lien d'évitement** sur chaque écran ; le sélecteur de famille annonce son état (`aria-expanded`), sa nature (`role="menu"`) et se ferme par **Échap** en rendant le focus — sa seule sortie était un clic ailleurs, geste qu'un utilisateur au clavier n'a pas. **Signaux trompeurs** : le marqueur « famille liée » était un point plein `#9C6FB0`, teinte que le §8 donne **aussi** à « Musique » — indiscernables sur une case portant une activité musicale ; le §8 fixant les deux couleurs, on distingue par la **forme** (anneau) et par une légende, qui nomme enfin « vac. » ; les badges de droit portaient les couleurs des parents A et B (« Lecture » arborait le teal du parent B et se lisait comme le plus fort des deux) — un niveau de droit n'est pas un slot de garde ; les jours non attribués du mois sont expliqués, le calendrier semblait à moitié cassé. **Cohérence** : la maquette ne porte **aucun** bouton terracotta ni **aucune** pilule d'action (`999px` y est réservé aux avatars et badges) — une seule apparence d'action subsiste, en encre, rayon 12 px, `btn--ink` fondu dans `btn--primary` ; le déclencheur de création avait **trois** apparences, il n'en a plus qu'une (`create-panel`) ; traitements de champ compacts fusionnés ; mois n'apparaissant plus deux fois sur l'agenda. **Parcours** : `/echanges` présélectionne le premier échange comme `/children` le fait depuis toujours, les volets distinguent « rien à montrer » de « rien de sélectionné », et `/garde` mène enfin à l'éditeur de rythme une fois celui-ci configuré. **10 tests fonctionnels**, dont celui des libellés vérifié en retirant un `for`. Portes : backend **421 tests / 3 510 assertions** (411 avant), PHPStan 0, cs-fixer 0, Twig 38 ; **E2E 23/23**. Aucun changement d'API, d'OpenAPI, de migration ni de registre RGPD. **Les deux revues sont closes : mobile 68/68, web 39/39.**

Antérieur : **2026-09-04** — **Revue web, étape 6 CLOSE : la vague 3 livre les trois derniers écarts (6.5, 6.4, 6.3), soit 12 sur 12.** **`6.5`** : la carte héro de l'accueil portait un liseré constant — donc la couleur du parent A une semaine sur deux à celui qui avait pourtant les enfants — et ne disait ni chez qui ils sont, ni quand ils changent de foyer ; elle reprend la maquette (liseré de la couleur du jour, phrase 25 px, sous-ligne horloge « Retour chez X …, 19:00 », avatars des enfants), la garde du jour et la transmission étant lues par **`DayDetailReader`, le même service que la fiche de jour de `/garde`** — les deux écrans ne peuvent pas se contredire, et la transmission reste omise plutôt qu'inventée en bout d'horizon ; jour non matérialisé → liseré neutre. **Extraction au passage** : les tables de jours et de mois français vivaient en **quatre exemplaires** (`AgendaController`, `GardeController`) et une cinquième s'apprêtait à naître — `App\Web\FrenchDate` les remplace, pendant web de `DateLabels` côté mobile. **`6.4`** : `/settings` empilait neuf sections sur 4 094 px sans jamais marquer la position courante ; master-détail à trois onglets exclusifs (Mon compte · Famille · Planning de garde, ce dernier absent pour une famille unie), **l'onglet vivant dans l'URL** (partageable, mis en favori), les liens internes désignant leur onglet — sans quoi leur ancre pointerait vers une section non rendue —, un onglet forgé retombant sur le compte, et `aria-current="page"` sur l'actif. **`6.3`** : « Mon compte » n'était qu'un affichage et **aucun écran RGPD n'existait côté web** — exercer son droit d'accès ou d'effacement demandait d'installer l'application mobile ; profil éditable (`PATCH /api/me`), changement de mot de passe par le parcours existant (lien envoyé à l'adresse **vérifiée**, jamais à une adresse saisie sur la page), section « Confidentialité & données » avec export suivi jusqu'à son lien signé et suppression sous confirmation. Deux détails qui comptent : l'identifiant d'export est conservé en `sessionStorage` (l'API n'expose aucune liste des opérations du sujet — même piège que le constat mobile C52), et la suppression **ferme la session**, faute de quoi les cookies JWT auraient continué d'authentifier un compte anonymisé. La locale est volontairement hors du formulaire (seule `fr` est livrée) et l'e-mail reste en lecture seule (changer d'adresse demanderait une re-vérification, hors contrat). **8 tests fonctionnels + 1 E2E**, et les **22 navigations E2E vers `/settings`** routées vers leur onglet. Portes : backend **411 tests / 3 380 assertions** (403 avant), PHPStan 0, cs-fixer 0, Twig 38 ; **E2E 23/23** (22 avant). Aucun changement d'API, d'OpenAPI, de migration ni de registre RGPD — les opérations existaient, c'est l'interface qui manquait. **Revue web : étape 6 close (12/12)**, reste la liste « Reste à traiter » (P2/P3 de finition).

Antérieur : **2026-09-04** — **Revue web, étape 6 vague 2 livrée : les trois parcours cassés (6.8, 6.10, 6.6).** Les trois se ressemblent — la fonctionnalité existe côté serveur, mais **aucun chemin d'interface n'y mène** ; aucun test d'API ne pouvait les voir. **`6.8`** : les six contrôleurs web redirigeaient vers `/login` **sans conserver la page demandée**, et le formulaire renvoyait invariablement à l'accueil — un lien d'e-mail `/echanges?exchange=…`, ouvert le plus souvent depuis une session expirée, obligeait à retrouver à la main l'échange dont on venait de vous parler ; la cible voyage désormais en `next`, assaini par `NextTarget` (jamais de tremplin vers un domaine tiers : `//evil`, `/\evil`, saut de ligne), le socle Stimulus faisant de même sur son 401. Second volet : `ProblemExceptionSubscriber` ne traite que `/api` et `templates/bundles/` n'existait pas, si bien que **toute URL web inconnue tombait sur la page par défaut de Symfony** (« Oops! An Error Occurred », en anglais, sans retour) — deux gabarits d'override, dont le test vérifie qu'ils sont **au bon endroit**, la faute la plus silencieuse (vérifié en déplaçant le dossier). **`6.10`** : `/onboarding` répondait 200 mais aucun gabarit ne le liait et le sélecteur de famille n'offrait aucune action ; le menu porte désormais la création, l'écran s'adapte (« votre première famille » n'a de sens qu'une fois), et **un trou découvert en chemin** est fermé — la famille créée ne devenait pas la famille active, le cookie de scope ne bougeant pas, si bien que « Créer ma famille » ramenait sur l'accueil de l'ancienne (forme du cookie extraite dans `family_scope.js`, écrite jusqu'ici à deux endroits). **`6.6`** : le formulaire réclamait « l'UUID de la famille », valeur qu'aucun écran n'affichait — lier deux familles était impossible de bout en bout ; l'identifiant devient un **code de partage** montré dans les réglages, en lecture seule et copiable, réservé aux admins, la réponse de l'API restant non énumérante. **Flakiness E2E préexistante corrigée** (vérifiée sur l'arbre avant modification) : `lot5-overlay` échouait sur `net::ERR_ABORTED`, la bascule d'overlay étant la seule mutation sans confirmation visible — le test naviguait en collision avec le rechargement du socle Stimulus ; `waitForReload` ferme le piège, déjà documenté dans `waitForSaved`. **16 tests fonctionnels + 1 E2E** (la partie décisive de 6.10 étant en JavaScript). Portes : backend **403 tests / 3273 assertions** (387 avant), PHPStan 0, cs-fixer 0, Twig 38 ; **E2E 22/22** (21 avant). Aucun changement d'API, d'OpenAPI, de migration ni de registre RGPD. **Revue web : 9 des 12 écarts de l'étape 6 livrés**, restent 6.5, 6.4, 6.3 puis la liste « Reste à traiter ».

Antérieur : **2026-09-04** — **Revue mobile CLOSE : étape 11 (portes qualité) livrée avec `C11`, soit 68 constats sur 68.** **`C11`** — l'effet optimiste sans état parallèle : plutôt qu'écrire une entité fantôme dans le cache Drift (qu'il aurait fallu retirer à la confirmation, remplacer par la version serveur, rouler en arrière au refus), l'événement créé hors-ligne est **reconstitué à la lecture depuis l'entrée outbox qui le porte déjà** — il vit donc exactement aussi longtemps que sa mutation, sans rien à réconcilier. Identifiant synthétique `pending:<entrée>`, badge « En attente » sur la tuile, **suppression retirée** (le serveur ne connaît pas encore cet événement), invalidation ajoutée sur le chemin outbox, et priorité de la saisie locale sur l'état « données non disponibles » de C14. **`C71`** : 9 tests sur les écritures du Lot 6 (envoi de message, envoi refusé avec **saisie conservée**, création, décision à deux options, plus le contrat HTTP de `create`/`postMessage`/`decide`/`patch`) — couverture d'`exchanges_repository` 46,9 % → **83 %**, d'`exchange_detail_screen` 46,2 % → **89 %**. **`C72`** : 13 tests sur `CustodyRepository` monté avec un `ScriptedAdapter` — le `404 → null` qui porte l'état vide « aucun rythme » (premier écran de toute famille séparée) n'était jamais exécuté, un mock le court-circuitait ; couverture 33,8 % → **80 %**. **`C69`** : 6 tests de `DeepLinkHandler` sur un `GoRouter` réel, et le jeton passe par `Uri` au lieu d'être concaténé (vérifié : un jeton `a&b=c d` arrivait tronqué à `a`). **`C67`** : `git diff --exit-code` ne voit que les fichiers **suivis** — angle mort reproduit (`touch lib/api/generated/x.dart` → exit **0**), remplacé par `git status --porcelain`. **`C68`** : le dénominateur ignorait les 10 fichiers qu'aucun test ne charge ; `test/coverage_barrel_test.dart` les charge tous **et se vérifie lui-même** (ajouter un fichier sans l'importer fait échouer le test avec la ligne à ajouter), `check_coverage.py` applique la même règle depuis l'autre bord. **Le taux monte à 82,5 %, et c'est le point à ne pas mal lire** : charger un fichier exécute ses déclarations de haut niveau, `main.dart` restant à 0/9 et `app.dart` à 1/15 — désormais **comptés** ; ce que le barrel corrige est le dénominateur, pas le chiffre. Code mort supprimé (`notes_tab.dart`, placeholder du Lot 0) et correction d'i18n au passage (`syncRejectedReason` rendait « Lélément nexiste plus », apostrophes retirées par crainte de l'échappement ICU — `gen-l10n` les accepte telles quelles). Portes mobile : **390 tests** (349 avant), couverture **82,5 %**, `dart analyze --fatal-infos --fatal-warnings` 0, format 0. Aucun changement de contrat, de client Dart ni de backend. **Revue mobile : 68/68, close.** Reste le front web (vague 2 de l'étape 6).

Antérieur : **2026-09-04** — **Revue mobile, étape 10 (typographie) livrée : `C54`.** Les deux polices du design system sont **variables**, et Flutter ne pilote pas leurs axes depuis `TextStyle.fontWeight` : déclarées en un seul fichier sans descripteur `weight:`, elles ne rendaient que leur instance par défaut — pour Bricolage Grotesque `wght=800 / opsz=96`, soit le même ExtraBold display pour tous les titres. **Démontré, pas seulement argumenté** : une sonde chargeant la police par `FontLoader` et mesurant la largeur d'un même texte donne `fontWeight: w400` et `w800` **strictement identiques** (238,14 px), là où `fontVariations wght=200` rend 217,08 px — `fontWeight` ne touche pas l'axe `wght`, et le défaut rendu est bien le 800. **Correction : coupes statiques** (6 instances figées depuis les sources variables par `tool/build_fonts.py` / fonttools, déclarées une par une avec leur `weight:` — Bricolage 600/700/800, Hanken 400/600/700) plutôt que `fontVariations`, qui aurait laissé faux **tous** les `fontWeight` écrits dans les écrans (37 `w600`, 17 `w700`, 1 `w800`) : un style d'écran hérite les `fontVariations` de son parent, jamais la graisse qu'il demande. L'axe `opsz` est figé sur la taille où chaque graisse est employée (21 / 24 / 18) — une coupe statique ne peut pas suivre la taille du texte comme `font-optical-sizing: auto` côté web ; sources variables conservées sous `assets/fonts/src/` (non embarquées), table des coupes dans `assets/fonts/README.md`. Poids embarqué : **484 Ko** contre 528 Ko. **Garde-fou CI vérifié en échec** (`test/fonts_weight_test.dart`) : les coupes testées sont lues **dans le `pubspec.yaml` réel**, et deux graisses de largeur identique font échouer le test — rétabli l'ancien pubspec, il tombe sur « Expected: an object with length of <3> / Actual: Set:[238.14] ». Portes mobile : **349 tests** (346 avant), couverture **79,7 %**, `dart analyze --fatal-infos --fatal-warnings` 0, format 0 ; `flutter build bundle` vérifié (le `FontManifest.json` porte les six coupes et leurs graisses). Une dépendance de **développement** ajoutée (`yaml`, déjà transitive) et `fonttools` documenté comme outil optionnel — `infra/INSTALL.md` à jour. **Avancement revue mobile : 62/68**, restent `C11` et l'étape 11 (portes qualité).

Antérieur : **2026-09-04** — **Revue mobile, étape 9 (garde-fous d'action et respect des droits) livrée : 9 constats.** Les neuf symptômes tenaient à **trois manques structurels**, corrigés une fois pour toutes plutôt que neuf fois : `DetachedProviders` (`context.providers`), un conteneur Riverpod **détaché du widget** capturé avant l'`await` — `ref.invalidate` d'un `ConsumerState` démonté lève un `StateError` réel, actif en release, alors que l'invalidation doit précisément survivre au démontage puisque la mutation a réussi (**13 sites migrés**, dont deux que la fiche du constat ne citait pas) ; `confirmAction(...)`, idiome unique de confirmation nommée, là où l'app en avait deux copies pour deux actions et aucune pour les deux plus irréversibles ; `AppFilterChip`, pastille de filtre partagée par l'agenda et les échanges qui en portaient chacun une copie. **`C47`** : la révocation d'invitation tenait dans un `onPressed: () async { await … }` sans `try/catch` — l'échec partait en erreur de `Future` non attendue, sans message ni invalidation, l'écran strictement identique ; désormais confirmation, verrou, message, et la section **dit** son erreur de chargement au lieu de disparaître. **`C46`** : clôture d'échange sous confirmation nommée (le serveur interdit la réouverture, §4.5) + verrous anti-double-tap ; la confirmation s'arrête là — `decide` est un *vote* upserté, pas un geste définitif, seul le verrou lui manquait. **`C48`** : le composeur de note n'apparaît qu'avec `children_notes = edit`, comme le web. **`C50`** : rôle enfant — « Modifier » retiré du menu et **droits déjà saisis rabaissés** au passage sur ce rôle, que le serveur rabaissait sans le dire. **`C52`** : l'identifiant d'export RGPD est persisté (effacé à la déconnexion et une fois l'archive livrée), relu à l'ouverture et scruté tant qu'il vaut `pending` — l'API n'offrant aucune liste des opérations du sujet, le quitter perdait l'archive. **`C59`** : la carte héro de l'accueil dérive sa couleur et sa phrase de la garde du **jour** (nouveau `currentCustodyProvider`, volontairement indépendant du mois affiché par l'écran Garde) ; garde inconnue → liseré **neutre** plutôt qu'une couleur de parent au hasard. **`C60`**/**`C61`** : débordement de la ligne « auteur · date » et cibles tactiles portées à 44 pt sans changer l'aspect. **24 nouveaux tests, dont deux exercés à l'envers** en réintroduisant le défaut (débordement `RenderFlex overflowed by 618 pixels` ; cache périmé après sortie d'écran). Portes mobile : **346 tests** (322 avant), couverture **79,6 %**, `dart analyze --fatal-infos --fatal-warnings` 0, format 0. Aucun changement de contrat, de client Dart ni de backend. **Avancement revue mobile : 61/68** (le compteur précédent, 51, oubliait `C66` livré hors étape), restent `C11`, l'étape 10 et le reste de l'étape 11.

Antérieur : **2026-08-28** — **Revue mobile, étape 8 (i18n et formatage des dates) livrée : 8 constats, plus deux garde-fous CI.** La cause racine est confirmée par la correction : `intl`/`DateFormat` n'était utilisé nulle part hors du code généré, et **quatre** tables de noms de jours et de mois français littérales vivaient dans les écrans (accueil, agenda, garde, échanges), dont deux en double exemplaire — l'abréviation du jour venait même d'un `substring(0, 3)` sur le nom français, découpe qui n'a de sens qu'en français. Toutes supprimées au profit de `DateLabels`, paramétré par la locale de l'écran ; les symboles de date sont chargés par `GlobalMaterialLocalizations`, déjà dans les délégués — rien à appeler au démarrage, contrairement à ce que supposait la fiche du constat. **`C57`** : 49 valeurs du catalogue réaccentuées (la moitié haute du fichier, Lots 0/1, était saisie sans diacritiques quand la moitié basse était correcte). **`C19`** : les trois littéraux français du code disparaissent — `ApiException` n'expose plus de `message` composé en français dans une couche sans `BuildContext`, mais un `serverMessage` et un discriminant neutre `isConnectionFailure` ; un helper `errorText(context, error)` résout le repli dans la locale de l'écran (**26 sites d'appel migrés**), et corrige au passage un défaut voisin : les écrans affichaient `e.toString()` pour toute erreur non-HTTP, soit le texte technique d'une exception Dart montré tel quel à l'utilisateur. **`C51`** : rôle d'invitation et type de famille traduits (« step_parent », « separated » s'affichaient bruts), une valeur inconnue rendant désormais une chaîne vide plutôt que la clé technique ; les deux feuilles de bascule de famille, dupliquées et déjà divergentes, sont mutualisées. **`C53`/`C58`** : date des notes enfant formatée. **`C62`** : la ligne « Langue » n'est plus « Francais (fr-FR) » en dur. **Deux garde-fous CI dont il a été vérifié qu'ils échouent réellement** (chaque défaut réintroduit puis retiré) : aucune valeur ARB sans son accent, et **aucune chaîne accentuée en dur hors du catalogue** — critère précis et sans faux positif, une chaîne utilisateur portant presque toujours un accent en français, une chaîne technique jamais. Portes mobile : **322 tests** (309 avant), couverture **77,9 %**, `dart analyze --fatal-infos` 0, format 0 ; client généré **sans drift**. Aucun changement de contrat ni de backend. **Avancement revue mobile : 51/68**, restent `C11` et les étapes 9 à 11.

Antérieur : **2026-08-28** — **Revue mobile, étape 7 (garde) livrée : 9 constats, plus la parité des pastilles d'activité avec le planning web.** **`C26` s'est révélé plus grave qu'écrit, et le défaut venait du contrat** : une famille en rythme `midweek_weekends` ne pouvait pas même **charger** son rythme sur mobile — API Platform n'inférant rien du `array<string, mixed>` du DTO, `settings` était publié en `additionalProperties: {type: string}`, le modèle Dart généré portait `Map<String, String?>` et `CustodyPattern.fromJson` levait `type 'List<int>' is not a subtype of type 'String?'` sur `weekend_days` ; l'écran Garde entier tombait en erreur. Même cause structurelle qu'à l'étape 6 (`from`/`to` non déclarés) : le contrat doit décrire ce qui circule réellement. `settings` est désormais un **objet libre** (`additionalProperties: true` + exemple) plutôt que ses trois clés en `properties`, qui faisaient générer trois classes anonymes `Settings`/`Settings2`/`Settings3` renumérotées au moindre objet inline ajouté ailleurs ; la forme reste validée par `PatternWriter::validateSettings()`. Le reste de l'étape : **`C29`** droits — `rightProvider`/`canViewProvider`/`canEditProvider` sur `Member.rights`, que **aucun** écran ne lisait ; toutes les actions de mutation de la garde sont masquées sans `custody:edit`, avec une règle asymétrique assumée (un **bouton** reste masqué tant que le droit est inconnu, un **onglet** reste visible) ; **`C33`** onglet Garde masqué pour une famille `intact` et pour un domaine explicitement `none` (Agenda et Enfants compris), les quatre branches de l'`indexedStack` restant en place ; **`C27`** navigation de mois réellement câblée (`custodyMonthProvider` + `from`/`to` sur `custody/days` **et** `custody/stats`, sur la même fenêtre), la grille étant bâtie sur le mois **demandé** — sinon un mois hors période générée effaçait le calendrier et ses chevrons ; **`C32`** fiche de jour reconstruite en transposition du fragment web (nom en clair, origine de l'attribution, **transmission** dérivée des `CustodyDay` matérialisés sur 45 jours et **omise** en bout d'horizon, activités du jour, actions sous droit, bouton **inerte** sur un jour passé que l'API refuse) ; **`C55`** premier `Semantics` de toute l'app — les cases s'annoncent « mercredi 1 juillet 2026 — chez Sophie Martin » au lieu de « 23, So » (cdc §8.1) ; **`C28`** `'223'` → `'pattern_2_2_3'` et repli localisé, plus aucune clé technique à l'écran ; **`C30`** barre 50/50 retirée comme sur le web ; **`C34`** l'anneau « famille liée » ne recouvre plus l'icône de vacances. **Parité pastilles** : indexation par jour **couvert** (un séjour de trois jours n'apparaissait que le premier), une pastille **par catégorie** au lieu d'un point gris, fenêtre du planning et non de l'agenda, domaine `agenda` résolu séparément de `custody`. Deux corrections d'i18n indissociables prises au passage (part garde de C31/C58 via `DateLabels`, premier usage d'`intl` du projet ; part garde de C62). Portes mobile : **309 tests** (283 avant), couverture **77,3 %**, `dart analyze --fatal-infos` 0, format 0 ; backend **387 tests / 3196 assertions**, PHPStan 0, cs-fixer 0 ; contrat + client Dart régénérés, génération **idempotente**. **Avancement revue mobile : 43/68**, restent `C11` et les étapes 8 à 11.

Antérieur : **2026-08-28** — **Constat 6.1 de la revue web de juillet livré : activités d'agenda en pastilles sur `/garde` + fiche de jour (US-CUST-6).** Le planning de garde n'affichait **aucune** activité et une case n'était qu'un `<div>` inerte : `GardeController` ne lisait jamais l'agenda de la famille (seul l'overlay des familles **liées** produisait une pastille), et le seul geste offert par une case était un `swapDay` qui réattribuait durablement le jour derrière un `confirm()` — un membre `custody=view`, lui, n'avait aucune interaction. **Pastilles** : les occurrences du mois sont indexées par jour **couvert** (et non par jour de début, sinon un séjour de trois jours n'apparaît que le premier), dans le fuseau de la famille, point coloré par catégorie + titre tronqué, « +N » au-delà de deux, libellés masqués sous 900 px où la case tombe à ~55 px. **Fiche de jour** : nouvelle route `GET /garde/jour/{date}` rendant un **fragment** chargé à la demande dans un `<turbo-frame>` au sein d'un `<dialog>` natif (fond modal, piège à focus, Échap et restauration du focus fournis par le navigateur ; rendre les 31 fiches du mois dans la page aurait fait calculer 31 fois transmission et activités pour un jour consulté). Elle porte le parent **en clair**, l'origine de l'attribution (exception avec sa raison > vacances avec sa règle > rythme habituel), la **transmission** « Retour chez {Parent} le {date} à {handoverTime} » — dérivée des `CustodyDay` **matérialisés** qui suivent, donc exceptions et règles de vacances comprises, et **omise** en bout d'horizon plutôt qu'inventée — les activités du jour, et les actions « Échanger ce jour » / « Modifier la garde » sous `custody=edit` seulement. **Deux domaines de droit, vérifiés séparément** : `custody` ouvre la fiche (403 sinon, refus rendu *dans* le frame), `agenda` ouvre les activités — sans lui la section entière disparaît, son état vide révélant déjà s'il y a des activités. Un jour passé présente « Échanger ce jour » **inerte** avec sa raison, l'API refusant l'exception rétroactive (422). Deux corrections de détail au passage : `text-transform: capitalize` donnait « Mercredi 2 Septembre 2026 » (le mois ne prend pas de majuscule en français), et `/garde` transmet enfin les noms des parents au contrôleur Stimulus, qui confirmait un échange par « l'autre parent ». Portes : backend **387 tests / 3196 assertions** (371 avant, dont 16 nouveaux sur ce seul constat) / couverture **86,4 %** / PHPStan 0 / cs-fixer 0 / Twig 36 ; **E2E 21/21** (parcours garde étendu : pastille sur la case, fiche, Échap, échange depuis la fiche). **Aucun changement d'API, d'OpenAPI, de client Dart, de migration, de registre RGPD ni de dépendance** — route web pure. **Non traité : le mobile**, dont la fiche de jour existe mais reste incomplète (constats de `specs/revue-mobile-flutter-2026-08.md`).

Antérieur : **2026-08-28** — **Fusion des deux chantiers de revue** (`web-review` → `main`) : la revue web (22 constats, close) et la revue mobile (68 constats, étapes 1 à 6 sur 11) sont désormais sur la même branche. Le seul conflit de fond portait sur le **contrat** : les deux branches avaient déclaré `from`/`to`/`overlay` de `GET /families/{id}/events`, sous deux formes incompatibles, et l'`openapi.json` fusionné portait les paramètres **en double**. Arbitrage : la forme `QueryParameter` de la revue web (seule à déclarer aussi `category`) **avec** le typage de la revue mobile — `type: string` + `pattern ^\d{4}-\d{2}-\d{2}$` et non `format: date`, que le générateur Dart mappe sur `DateTime` puis sérialise en ISO 8601 complet, ce que le serveur refuse en 422 ; `overlay` en **CSV d'identifiants**, ce que lit réellement `EventsProvider` (ni booléen, ni uuid unique). Même correction étendue à `custody/days` et `custody/stats`, arrivés de `web-review` avec le même `format: date`. Contrat ré-exporté, client Dart régénéré. Portes après fusion : backend **371 tests / 3074 assertions** / couverture **86,4 %** / PHPStan 0 / cs-fixer 0 ; mobile **283 tests** / **76,0 %** / `dart analyze` 0 / `dart format` 0 ; **E2E web 21/21** ; génération OpenAPI + client Dart **idempotente**.

Chantier web, **2026-08-27** — **Revue web `specs/revue-web-2026-08.md` : les 22 constats corrigés (C1 → C22), tests de non-régression et vérification navigateur à l'appui.** **C1 (P0)** : le pare-feu web passe en `stateless: true` — la session ne recopie plus le token, `POST /logout` porte un jeton CSRF (C22) et invalide toute session résiduelle ; après déconnexion, tous les écrans privés répondent 302 et le cache de pages du service worker est purgé. **C2 (P1)** : le temps réel web fonctionne pour la première fois de bout en bout — l'attribut `private` seul ne suffisait pas (le `<turbo-stream-source>` de Turbo ouvre `new EventSource(src)` sans `withCredentials` et ignore `private`) ; les quatre écrans rendent désormais `<turbo-mercure-stream-source private>` de UX Turbo, et une publication `private` sur le topic `custody` a été **reçue et rendue** dans Chrome. **C3 (P1)** : 9 opérations déclarent leurs paramètres de requête (`from`/`to`/`category`/`overlay`/`scope`/`recurrenceDate`/`status`/`schoolYear`/`dryRun`…) — OpenAPI ré-exporté, **client Dart régénéré** (les params sont maintenant typés côté mobile, le contournement `?overlay=` en appel dio brut peut être retiré au prochain passage mobile). **C4 (P1)** : le service worker cloisonne son cache par **utilisateur** (et non plus par famille seule), ne mémorise jamais une réponse `redirected`, et vide `cpp-pages-*` au logout comme au changement de compte. **C5 (P1)** : « toute la série » applique désormais les champs descriptifs aux occurrences déjà personnalisées (`EventWriter::applyDescriptiveFields`), sans toucher leur horaire propre. **P2/P3** : 422 au lieu de 500 sur les champs non bornés (échanges, locale) sans fuite du schéma ; `/garde` s'arrête avant tout rendu sans droit `custody` (plus de fuite du rythme, plus de cookie d'abonnement) ; message d'autorisation interpolé (l'apostrophe ICU échappait `{right}`) ; `recurrenceDate` accepte l'instant ISO que l'API renvoie, avec un message distinct pour un format invalide ; clé d'idempotence scopée à l'**auteur** (migration `Version20260827204815`) ; hub Mercure exerçable en dev (`SERVER_NAME=':80'`, port hôte 3000, `.env` sans domaine tiers) **et** échec du temps réel signalé à l'utilisateur (nouveau contrôleur Stimulus `realtime`) ; messages de validation métier sur les écrans d'auth (`Sequentially`, plus de nom technique ni de doublon) ; rythme de garde pré-rempli sur deux parents distincts avec options croisées désactivées ; heures d'agenda interprétées dans le fuseau **de la famille** ; parties `text/plain` des cinq e-mails avec l'URL en clair ; « Statistiques du mois » disant sur combien de jours elles portent ; `version` exposée en lecture (verrou optimiste enfin utilisable) ; pluriel ICU. Portes : backend **371 tests / 3074 assertions** (351 avant) / couverture **86,2 %** / PHPStan 0 / cs-fixer 0 / Twig 35 ; mobile **180 tests** / **75,9 %** / `dart analyze` 0 ; **E2E 21/21** ; OpenAPI + client Dart régénérés ; `infra/INSTALL.md` et le job CI `web-e2e` à jour (hub Mercure en dev, en E2E et en CI). **Arbitrage PO rendu le 2026-08-27** : les informations sur les enfants (`children.first_name`, `school_label`, `info`) **seront chiffrées au repos** — décision consignée au contrat (cdc §5.2, les trois champs passent 🔒) et au registre, **implémentation différée à un lot dédié** (rien n'est chiffré à ce jour).

Chantier mobile, **2026-08-27** — **Revue de code de l'application mobile Flutter : revue conduite (68 constats) et étapes 1 à 6 du plan livrées.** L'étape 6 est partie du **contrat** : `from`/`to` n'étaient pas déclarés à l'OpenAPI, donc absents du client généré, donc l'agenda mobile restait bloqué sur le mois courant. Au passage, `contracts/openapi.json` avait dérivé du backend depuis `0bc6f6d` — la porte de drift du job CI **backend** était rouge, elle est réparée. Le P0 et les trois bloqueurs sont corrigés : l'app mobile répond de nouveau en ligne, un build release émet des requêtes, et un démarrage hors-ligne ne déconnecte plus. Portes : `dart analyze --fatal-infos` 0 issue, **283 tests mobiles** (180 au départ) et **341 tests backend**, couverture mobile **76,0 %**, client OpenAPI sans drift. Revue statique exhaustive des 13 251 lignes de Dart écrit à la main (hors `lib/api/generated/`) + 4 005 lignes de tests + ARB + configuration Android/iOS + job CI `mobile`, croisée avec `contracts/openapi.json` et le backend PHP concerné. Workflow multi-agents : **9 axes en parallèle** (sécurité/auth/stockage · offline/outbox/cache · réseau/intercepteurs/dépôts · état Riverpod/routage/cycle de vie async · garde · agenda+overlay · écrans métier · design system/i18n/a11y · tests et conformité projet), puis **vérification adversariale** par lots de 4 avec consigne de réfuter par défaut — 29 agents, 857 appels d'outils, 3,07 M tokens. **81 constats explorés, 73 après dédoublonnage, 68 confirmés** (1 P0, 14 P1, 40 P2, 13 P3), **5 réfutés**. Plan ordonné en 11 étapes : **`specs/revue-mobile-flutter-2026-08.md`** ; détail intégral (preuve, panne, correction, verdict) : **`specs/revue-mobile-flutter-2026-08-annexes.md`**. **Constat structurant : l'app mobile ne fonctionne aujourd'hui ni en ligne ni en release**, pour trois causes indépendantes, chacune suffisante — (1) **P0 `C17`** : `ApiRoutes.isFamilyScoped()` classe par `contains` et dé-scope donc `/api/families/{familyId}/…`, c'est-à-dire **toutes** les ressources métier, que le serveur refuse en 400 `/errors/family-scope-required` (`FamilyScope.php:59`) → agenda, garde, enfants, échanges, membres, invitations, liens, overlay : aucun écran métier en ligne ne répond ; (2) **P1 `C4`/`C63`** : la permission `INTERNET` n'est déclarée que dans les manifestes `debug` et `profile` → un APK/AAB **release** n'émet aucune requête ; (3) **P1 `C1`** : `restoreSession()` purge les jetons sur une simple erreur réseau → démarrer hors-ligne déconnecte et ferme l'accès au cache du Lot 8. Ces deux premiers ont été **re-vérifiés à la main hors chaîne d'agents** avant rédaction. **Cause structurelle** : il n'existe **aucun test de bout en bout mobile contre un backend réel** — les 180 tests montent des écrans sur dépôts mockés ou `HttpClientAdapter` scripté, le client n'a jamais parlé au serveur ; le seul test du scope famille interroge `/api/custody`, **chemin absent du contrat**. S'y ajoutent **deux tests verts couvrant du code mort** (`retry()` et `purgeSynced()` n'ont aucun appelant de production), une CI qui **n'applique aucun lint** (`dart analyze` sans `--fatal-infos`) et un **dénominateur de couverture faux** (un fichier jamais importé par un test est absent de `lcov`). ⚠️ Ce chantier nuance fortement le « Lot 8 TERMINÉ / v1 complète » ci-dessous **côté mobile**. Portes inchangées à ce stade (aucune modification de code) : `dart analyze` 0 issue, **180 tests verts**, couverture **75,8 %**. **Reprise : étape 1 (`ApiRoutes`) puis étape 2 (manifeste Android)** — une trentaine de lignes qui débloquent l'application entière et doivent précéder tout le reste.

Antérieur : **2026-08-03** — **Revue web desktop : étape 5 livrée (accessibilité de la palette, web + mobile).** Arbitrage produit rendu sur les trois questions ouvertes : **(a) ne pas assombrir** la palette livrée, **(b)** marqueur = **initiale du parent**, **(c) amender** le §8 — d'où le nouveau **`cdc §8.1`**. **5.5 corrigé** (le constat central) : les fonds A/B ne se distinguaient que par la teinte — **1,12:1 de luminance en vision normale**, **1,08:1 en protanopie simulée** sur les bordures, fonds écrasés en `forced-colors` — donc la couleur était le **seul** canal portant *chez quel parent est l'enfant*. Marqueur textuel `initiale du prénom` (capitale, accent conservé ; **deux lettres** en collision `Sophie`/`Simon` → `So`/`Si` ; repli `A`/`B`), livré sur **`/garde` + mini-semaine de l'accueil** (web) **et `CustodyScreen`** (Flutter), règle dupliquée PHP/Dart à **jeux de tests jumeaux** (22 cas identiques). Plafond à 2 lettres = défaut trouvé en cours de route (sans lui, deux parents sans nom produisaient « Web »/« Web2 » dans une case de 53px). Légende refondue : elle **porte le marqueur** et reproduit l'aspect de la case, le blanc sur `--accent` ne valant que 4,05:1. **5.1 à 5.4 conservés en divergence assumée** et documentés au §8.1 ratios à l'appui (dont `.form-error` à 3,61:1, tous les messages d'erreur), avec pour contrepartie un **`@media (prefers-contrast: more)`** en opt-in système, conforme AA sur les **quatre** fonds possibles — `--muted`/`--muted-2` y convergent, la hiérarchie à trois gris tombant à deux dans ce mode seulement. **Garde-fous** (la revue notait « aucun test de contraste ») : `ContrastTokensTest` recalcule les ratios **depuis le CSS** et a été **vérifié négativement** ; `WebPagesTest::testGardeCarriesNonColourParentMarker` ; test widget Flutter ; E2E sous `forcedColors: 'active'`. Portes : backend **338 tests / 2740 assertions** (313 avant) / couverture **85,6 %** / PHPStan 0 / cs-fixer 0 / Twig 30 ; mobile **180 tests** (157 avant) / **75,9 %** / analyze 0 ; **E2E 21/21**. **Aucun changement d'API, d'OpenAPI, de client Dart, de migration, de registre RGPD ni de dépendance.** **Reste l'étape 6** (12 écarts de périmètre) + la liste « Reste à traiter ». — Antérieur : **2026-07-28** — **Revue de l'application web desktop : étapes 1 à 4 du plan de correction livrées.** Revue conduite dans Chrome sur la stack de dev (6 écrans, 1320 px = gabarit §8 **et** 1920 px, points de rupture mesurés par iframes) + revue croisée multi-agents (6 dimensions, 42 constats explorés, **39 confirmés** par vérification adversariale, 3 réfutés). Plan ordonné et journal détaillé : **`specs/revue-web-desktop-2026-07.md`**. **Étape 1** — socle `assets/api_base.js` (`ApiController`) dont héritent les **6** contrôleurs Stimulus : les 6 `_send()` copiés-collés disparaissent, avec eux la double soumission (bouton désactivé + `aria-busy`), le 401 silencieux au bout de 15 min (refresh + rejeu à clé d'idempotence constante, saisie conservée), l'absence de confirmation de succès (cible `notice` via `sessionStorage`), le `scrollTo(0)` qui masquait l'erreur, et l'affichage brut du `detail` RFC 7807. **Étape 2** — CSS : `width:100%` ne s'applique plus aux cases à cocher ni au sélecteur de couleur ; `minmax(0,1fr)` généralisé ; **débordement horizontal éliminé sur 6 écrans × 9 largeurs (390→1440 px)**, contre 135 px à 1320 px et 481 px à 415 px avant. Deux causes racines plus larges que le constat initial : `[hidden]` était défait par tout `display` d'auteur (d'où les champs de série visibles pour un événement ponctuel), et **le bloc `@media (max-width:900px)` était déclaré avant les composants qu'il replie** — le repli de `/garde`, `/settings` et `/echanges` n'avait donc **jamais** fonctionné. **Étape 3** — i18n : `default_locale` valait `en` (redéclaration dans `translation.yaml`, chargé après `framework.yaml`) → le **bandeau anti-données-de-santé**, invariant `CLAUDE.md`, affichait `child.health_warning` ; nouveau catalogue `validators+intl-icu.fr.yaml` (le Validator traduit dans `validators`, pas `messages`) → fin des clés brutes dans les violations, **web et mobile** ; dictionnaires FR dans `shell.html.twig` (plus aucune valeur d'enum ni `snake_case` à l'écran) ; fuseau Europe/Paris rétabli sur l'heure des messages (02:21 s'affichait « 00:21 ») ; dates de notes en `d/m/Y` ; périodes spéciales filtrées sur le mois affiché, avec année et parent bénéficiaire. **Étape 4** — garde-fous destructifs : confirmation de suppression d'événement **libellée selon la portée** (série = occurrence pivot + toutes les suivantes), confirmation nommée de l'échange de jour + `aria-label` des cases, parent de départ des règles de vacances **préselectionné** (« Appliquer » le remettait sur A et régénérait plusieurs semaines de garde), variante `.btn--danger` sur 7 boutons, et `User::setFullName()` normalisant la chaîne vide en `null` (un membre sans nom était signé « Membre supprimé »). **Dette de test fermée** : `responsive.spec.ts` ne couvrait que `/login` ; il vérifie désormais les **6 écrans authentifiés** sur les deux projets Playwright (Desktop Chrome et Pixel 7). Portes : backend **313 tests / 2585 assertions** (303 avant) / PHPStan 0 / cs-fixer 0 / Twig 30 OK ; **E2E Playwright 21/21** (19 avant) ; aucun changement d'API, d'OpenAPI, de migration ni de registre RGPD. **Restent les étapes 5 (contrastes — arbitrage produit requis, le §8 prescrit des paires qui échouent AA) et 6 (écarts de périmètre : fiche de jour + activités sur `/garde`, champ Commentaire, écran RGPD web, `/settings` en onglets, UUID des familles liées).** — Antérieur : **2026-07-13** — **Flux d'invitation simplifié (web + mobile via OpenAPI).** Le parcours d'un·e invité·e passe de ~8 écrans / 2 e-mails à **2 écrans / 1 e-mail** et **arrive connecté·e**. Le token d'invitation (opaque 256 bits, usage unique, expirant, livré dans la seule boîte de l'invité·e) **prouve la possession de la boîte** : sur ce chemin uniquement, on **supprime la vérification d'e-mail redondante** et la **reconnexion** — création de compte / connexion + acceptation + ouverture de session en **un POST**. Deux endpoints publics (`POST /api/auth/register-and-accept-invitation` compte neuf, `POST /api/auth/login-and-accept-invitation` compte existant — **mot de passe exigé**, frontière de sécurité contre un lien transféré) ; cœur d'acceptation mutualisé (`InvitationAccepter`, usage unique/expiry/verrou FOR UPDATE conservés). `HomeController` route selon l'état (join / login_to_join / accept / **mismatch** « se déconnecter et continuer ») ; **GET = aperçu non consommant** + `Referrer-Policy: no-referrer` ; compte `Pending` **activé** via preuve du token sans jamais écraser le mot de passe (décision PO). **Sécurité : zéro régression** (compte existant protégé par mot de passe, single-use/expiry/anti-énumération/chiffrement/cookies HttpOnly préservés) ; seul recul assumé (lien transféré → création d'un compte pour un e-mail **sans** compte préexistant, déjà vrai de toute vérif par lien, mitigé TTL 7 j + usage unique + révocation). Conçu via **workflow adversarial** (3 approches indépendantes + critique sécurité/UX). Portes : backend **303 tests** (dont +9 API onboarding) / PHPStan 0 / cs-fixer 0 / Twig OK / registre RGPD inchangé (aucun nouveau champ perso) ; **OpenAPI ré-exporté** (+2 endpoints) → **client Dart régénéré** (`swagger_parser`) / `dart analyze` 0 / **157 tests Flutter** ; **E2E Playwright 19/19** (parcours anonyme « 1 lien → 1 formulaire → bienvenue connecté » de bout en bout). — Antérieur : **2026-07-10** — **Correctif UX (web) : parcours d'invitation « register-first ».** Le lien d'invitation reçu par e-mail, ouvert **sans être connecté**, ne renvoie plus vers `/login` (où l'invité·e ne savait pas quoi faire) : il présente désormais un **formulaire de création de compte contextualisé** (`app/join.html.twig` — nom de la famille, e-mail nominatif pré-rempli en lecture seule) avec un lien « déjà un compte ? se connecter ». Le token est mémorisé **en session** (seulement s'il est valide) et **survit** au parcours register → vérif e-mail → login ; après connexion, l'invité·e est ramené·e sur un **écran de confirmation explicite** (« Rejoindre {famille} », plus d'acceptation silencieuse) qui consomme l'invitation, le token n'étant purgé qu'au **succès confirmé** (route `app_invitation_accepted`). **Revue adversariale** (workflow 7 dimensions, 19 agents, 12 constats confirmés) → tous traités : P1 token invalide mémorisé avant validation (corrigé : stockage session conditionné à la validité) ; P2 acceptation silencieuse + purge prématurée du token (corrigé : confirmation explicite + purge au retour de succès) ; P2 non-énumération prouvée par test ; couverture des branches session/expiré/non-pending/défaut login ajoutée. **i18n** : « vérification des traductions de la création de compte » → l'UI web est **100 % FR codée en dur** (divergence *assumée et documentée* au Lot 5 ; l'i18n ICU vit sur l'API + le mobile + les e-mails) — copie FR de l'écran vérifiée correcte, aucune migration i18n (décision verrouillée). Portes : backend **170 tests fonctionnels** (+10) / PHPStan 0 / cs-fixer 0 / Twig OK ; **E2E Playwright 2/2** (`lot1-family`, dont le nouveau parcours register-first de bout en bout via Mailpit) ; **aucun changement d'API/OpenAPI ni de mobile** (routes web pures). — Antérieur : **Lot 9 (CI/CD & build iOS sans Mac) — OUTILLAGE LIVRÉ.** Deux pipelines CI **interchangeables** produisant un `.ipa` iOS signé sans poste Mac : GitHub Actions (`.github/workflows/build-ios.yml`, `macos-latest`, principal) + Codemagic (`codemagic.yaml`, secours), tous deux appelant la **même** logique — un `Fastfile` unique (`mobile/ios/fastlane/Fastfile`, lanes `build`/`release`/`certificates`) et le **même** dépôt de certificats **Fastlane match**. Signature via match (dépôt Git privé chiffré, secrets CI, **jamais** de `.p12`/`.p8`/passphrase en clair), auth ASC par **clé API** (`.p8` base64), CI **toujours `readonly`** sur les certificats, déclenchement **manuel** (`workflow_dispatch`/dashboard) ou tag `v*`, **jamais d'upload TestFlight sur simple commit**, job `mobile-tests` (Linux) **gating** le build signé (§3.4). Livrables : `Fastfile`/`Matchfile`/`Appfile`/`Gemfile`/`ExportOptions.plist` + les deux fichiers de CI + `infra/INSTALL.md §E` (bandeau « À VENIR » retiré, secrets + rotation synchronisée documentés) + `CLAUDE.md` (Outillage). YAML (build-ios + codemagic) et plist **validés**. **Non exécutable de bout en bout depuis ce dépôt** : les runs CI réels exigent un compte Apple Developer, une clé API ASC et le dépôt `match` initialisés hors dépôt (action mainteneur, §E.1) — sans eux chaque pipeline échoue tôt et proprement (secrets manquants listés). **Aucun code produit, aucune migration, aucun endpoint, registre RGPD inchangé** (lot purement infra). CI existante (backend/web-e2e/mobile) **inchangée** (job additif). — Antérieur : **Lot 8** — chantiers **RGPD Manager**, **idempotence serveur** et **PWA web** TERMINÉS. (1) **RGPD** : registre, `RetentionPolicy`, Anonymiseur (irréversible, fils préservés, dernier admin, scrub invitations), Purger (dry-run/live, isolation d'erreur, bornes UTC), export async (ZIP + lien signé HMAC), `DELETE /me`, admin technique + step-up rate-limité, endpoints `/admin/rgpd/*`, test chiffrement au repos. (2) **Idempotence serveur** (§3.1/§6.3) : middleware `IdempotencySubscriber` sur POST `/api` avec `Idempotency-Key`, scope (user, endpoint, clé) + empreinte payload, **corps de réponse chiffré au repos**, store `IdempotencyKey` (TTL/purge). (3) **PWA** : manifest, service worker (précache shell + écrans RO cloisonnés famille, blocage mutations, page offline), contrôleur Stimulus `pwa` (install + bannière online/offline), **polices OFL auto-hébergées**, icônes. (4) **Offline mobile riche** : outbox statuts `pending/inFlight/synced/rejected` (autorité serveur : 2xx→synced, 409/403/422/404/410→rejected, 5xx/réseau/401→pending), cache de lecture générique cloisonné famille (agenda + enfants + échanges), rejeu auto, bannière hors-ligne + compteur, migration Drift v2. (5) **E2E Playwright PWA** : installabilité + hors-ligne RO + blocage mutation (503) + reconnexion. (6) **UI mobile RGPD** : Paramètres › Confidentialité (export async + lien signé ; suppression de compte, refus dernier admin). **Revues adversariales** : RGPD 8 corrigés / idempotence 2 P1/P2 corrigés. Portes : backend **280 tests** / PHPStan 0 / cs-fixer 0 / schéma sync ; mobile **157 tests** / couverture 75,5 % / analyze 0 / client canonique ; **E2E Playwright 18/18** ; OpenAPI inchangé. **Lot 8 TERMINÉ — Lots 0→8 TERMINÉS (v1 complète). Prochains : Lot 9 CI/CD & build iOS sans Mac (outillage infra), Lot 10 Dépenses (v2), Lot 11 Push mobile (v2).**

Antérieur : **Lot 6 (Échanges temps réel) TERMINÉ** : backend (entités Exchange/ExchangeOption/Message🔒/OptionVote, 6 endpoints, moteur de décision par consensus + verrou pessimiste, Mercure post-commit, RGPD, i18n) + contrat OpenAPI + client Dart + UI web (écran /echanges maître-détail + badge nav + temps réel) + UI mobile (écran Échanges + badge accueil) + E2E + revue ciblée. Portes : backend **241 tests** / PHPStan 0 / cs-fixer 0 / Twig 22 ; **E2E Playwright 14/14** ; mobile **140 tests** / `dart analyze` 0 / couverture 75,2 % ; client généré intact. Avant : **Revue graphique (conformité maquettes §8) APPLIQUÉE** (113 écarts, 3 P2 différés justifiés). **Lots 0→6 TERMINÉS. Prochain lot : Lot 7 — Notifications e-mail.**

---

## 0. Où en est-on ?

**Les deux chantiers de revue sont clos** : mobile 68/68 (2026-09-04), web 39/39 (2026-09-05).

**A. Revue de code de l'application mobile Flutter** (`specs/revue-mobile-flutter-2026-08.md`,
détail : `...-annexes.md`) — **ouverte le 2026-08-27, close le 2026-09-04 : 68 constats confirmés, 68 corrigés**. Plan en
11 étapes. L'ordre était imposé par le constat structurant — l'app mobile ne fonctionnait **ni en
ligne** (P0 `C17`, scope famille jamais posé sur `/api/families/{familyId}/…`) **ni en release**
(`C4`/`C63`, permission `INTERNET` absente du manifeste `main`), et son démarrage hors-ligne
déconnectait l'utilisateur (`C1`) : **ces trois bloqueurs sont corrigés** (étapes 1 à 4).

| Étape | Objet | Constats |
|---|---|---|
| **1** ✅ | `ApiRoutes` : classification par `contains` → scope famille cassé | C17 (**P0**), C18 |
| **2** ✅ | Build Android : release inerte, `allowBackup`, clé de debug | C4·C63, C6, C73 |
| **3** ✅ | Cloisonnement des données locales entre comptes (rien n'est purgé) | C2·C9, C3·C8, C22, C5, C25 |
| **4** ✅ | Démarrage & session (réseau traité comme jeton invalide) | C1, C21, C24 |
| **5** ✅ | Machine d'état de l'outbox (C11 livré avec l'étape 11) | C7, C10·C64, C13, C12, C14, C16·C65, C11 |
| **6** ✅ | Agenda : fenêtre de lecture bornée au mois, dates en UTC | C37, C38·C45, C20·C36, C39, C41, C43, C44 |
| **7** ✅ | Garde : écran, droits `custody:edit`, §8.1 (nom du parent) | C26, C29, C33, C27, C28, C55, C30, C32, C34 |
| **8** ✅ | i18n & formatage (`intl` jamais utilisé, ARB sans diacritiques) | C57, C19, C40, C51, C31·C56·C58·C53, C62 |
| **9** ✅ | Écrans métier : garde-fous d'action, droits, `mounted` | C47, C46, C48, C50, C52, C23, C59, C60, C61 |
| **10** ✅ | Typographie : polices variables sans axe de graisse | C54 |
| **11** ✅ | Portes qualité : lint appliqué, drift non aveugle, dénominateur complet | C66, C71, C72, C67, C68, C69 |

**B. Revue de l'application web desktop** (`specs/revue-web-desktop-2026-07.md`) — **close le
2026-09-05, 39 constats confirmés, 39 corrigés** : **étapes 1 à 5 livrées** (socle Stimulus · CSS/débordements · i18n ·
garde-fous destructifs · accessibilité de la palette + marqueur non chromatique A/B web & mobile,
`cdc §8.1`). **Étape 6 (12 écarts de périmètre) ✅ CLOSE — 12 sur 12** : vague 1 (6.7 famille à un seul
parent, boucle `/settings` ↔ `/garde` fermée · 6.9 réglage d'échange inerte supprimé · 6.11 barre
latérale collante · 6.12 UI alignée sur les droits, extension Twig `can()` · 6.2 champ Commentaire),
6.1 (fiche de jour + pastilles d'activité sur `/garde`), vague 2 (6.8 cible des liens d'e-mail
conservée + pages d'erreur web · 6.10 seconde famille créable depuis le sélecteur · 6.6 code de
partage des familles liées) et vague 3 (6.5 phrase de garde et transmission sur l'accueil · 6.4
`/settings` en trois onglets exclusifs · 6.3 profil modifiable + écran RGPD web). **Reste** la
liste « Reste à traiter » (P2/P3 de finition).

### Point de reprise immédiat (au 2026-08-28)

Dépôt **propre**, branche `main`, **les deux chantiers de revue fusionnés** (`web-review` → `main`).
Portes vertes après fusion : backend **371 tests / 3074 assertions**, couverture **86,4 %**,
PHPStan niv.8 0, cs-fixer 0 ; mobile `dart analyze --fatal-infos --fatal-warnings` 0, `dart format`
0, **283 tests**, couverture **76,0 %** ; **E2E web 21/21** ; OpenAPI ré-exporté et client Dart
régénéré, génération **idempotente**.

**Évolutions produit : les cinq lots E1→E5 sont livrés** (E1 et E4 le 2026-09-05, E2/E3/E5 le 2026-09-08, commit `cf004f6`).

**Revue UX/UI de l'écran Échanges** (`specs/revue-echanges-ux-2026-09.md`, 2026-09-05) — 9 points,
dont deux P1 sur le vote. **X1 et X2 livrés le 2026-09-05** : vote en deux gestes (choix local
réversible, puis engagement), état du tour porté par le contrat (`myVotedOptionId`,
`awaitingVoters`, `myVoteMaySettle`) et calculé là où la règle vit déjà, confirmation demandée
**seulement** quand le vote peut trancher, et action « retenir cette option et clore » qu'aucun écran
n'offrait alors que le serveur l'acceptait. **X3, X4 et X5 livrés le 2026-09-05** : fil en bulles
asymétriques (les siennes à droite, sans avatar ni son propre nom), carte de liste qui nomme l'auteur
et l'enfant (`ExchangeResource.childName` — le mobile le résolvait depuis une liste d'enfants pas
toujours chargée), et **non-lus** (`ExchangeRead`, `POST /api/exchanges/{id}/read`, `hasUnread`) :
marquage par POST et jamais par effet de bord du GET (Turbo précharge au survol), repère par
**identifiant de message** et non par date — un test a pris la première règle en défaut, les
horodatages étant stockés à la seconde —, écrire vaut lire, `exchanges:view` suffit, rien n'est
publié sur Mercure (la lecture est strictement personnelle). **X6 livré le 2026-09-05 — la revue
est CLOSE, 9 points sur 9** : échéance modifiable depuis l'écran (`''` efface, `null` = inchangée —
nuance que rien ne couvrait), formulaire de création réduit à type/titre/message (l'enfant et
l'échéance derrière « Plus d'options », dépliées d'office pour une décision), et **temps réel
mobile** — les Lots 3/4/6 l'avaient différé, ce qui se défendait pour la garde et l'agenda mais pas
sur l'écran où deux personnes s'écrivent. Ce que le serveur pousse est un **signal**, pas une charge
utile : le mobile relit l'état canonique, donc rien de ce qui arrive par le réseau n'est affiché tel
quel. Topics décidés par le serveur (`/api/realtime/token`, scopé famille) ; abonnement dans un
provider `autoDispose` (fermé quand plus personne n'écoute, rouvert à la bascule de famille) ;
coupure traitée comme normale, avec reprise à attente croissante. Découpage SSE isolé et testé — un
battement de cœur pris pour un événement rechargerait l'écran toutes les quinze secondes.
(`specs/evolutions-2026-09.md`, arbitrages rendus le 2026-09-05) : **A** associer un parent et un
beau-parent (relation `partner_membership_id` 1↔1 déclarée par un admin, quatre finalités —
affichage, foyer, droits proposés, nommage du foyer dans les e-mails) et **B** choisir la couleur du
planning de garde **par spectateur** (préférence locale sur le modèle d'`OverlayPreference`, tokens
du §8 en valeurs par défaut). Découpage en 5 lots E1→E5. **Huit arbitrages rendus, plus aucune question de
conception ouverte** — et une vérification qui vide un lot de sa substance : la règle de diffusion
demandée pour les notifications (« le conjoint reçoit sous son droit ») est **déjà celle du code**
(`RecipientResolver` retient tout membre actif ayant `view` sur le domaine), E3 se réduit donc au
nommage du foyer dans les e-mails.

**Plus aucun chantier de revue ouvert** : la **revue mobile** est close (68/68, 2026-09-04) et la
**revue web** l'est à son tour (39/39, 2026-09-05) — étapes 1 à 6 **et** liste de finition P2/P3.

**Lot 10 — Dépenses (v2) : ✅ LIVRÉ le 2026-09-18** (backend + web + mobile + E2E + contrat).
**Lot 11 — Push mobile (v2) : ✅ LIVRÉ EN CODE le 2026-09-23** (backend + mobile + contrat + config
native + CI). **Tous les lots du catalogue sont implémentés.** Reste une **recette sur appareil**,
suspendue à des actions mainteneur : projet Firebase, clé APNs déposée dans Firebase, capacité Push
de l'App ID + profils match régénérés, `FCM_CREDENTIALS_FILE` côté serveur, variables `FIREBASE_*`
au build — puis un iPhone réel via TestFlight (APNs ne fonctionne pas sur simulateur). Pas à pas :
`infra/INSTALL.md §G`.
Depuis le **2026-12-11**, l'appareil est adressé par son **FID** (Firebase Installation ID, envoi
« direct-send » `message.fid`) et non plus par le jeton FCM déprécié : la recette doit aussi valider
ce mode (points listés en fin de §G.4).

**Pièges à connaître dans ce dépôt** :
- Ne **jamais** passer `dart format` sur `mobile/lib/api/generated` — le générateur produit un style
  différent, et c'est ce que la porte de drift de la CI compare. Formater avec la liste de chemins du
  job CI (`lib/core lib/features lib/routing lib/app.dart lib/main.dart test`).
- **Worktree neuf** : `composer install` dans `/backend` **et** `php bin/console
  lexik:jwt:generate-keypair` (les `*.pem` ne sont pas committés), sinon 156 tests fonctionnels
  échouent sur « error while trying to encode the JWT token ».
- Migration Drift **v3** livrée (colonne `userId` sur l'outbox et le cache) : après un `git pull`,
  `dart run build_runner build --force-jit`.
- Toucher au contrat impose la chaîne complète : `api:openapi:export` → `dart run swagger_parser` →
  `dart run build_runner build --force-jit`.
- Après une **fusion** (ou tout changement de branche), `symfony console cache:clear` en `dev` **et**
  en `--env=test` avant d'exporter l'OpenAPI ou de lancer PHPUnit : des métadonnées API Platform
  périmées amputent le contrat et font échouer des tests fonctionnels à tort.
- **Suite E2E instable à cache froid** (observé le 2026-09-17) : ce n'était **pas** un défaut de
  test. Le cache froid ne faisait qu'élargir la fenêtre d'une course réelle entre le rechargement
  d'une mutation et la poussée temps réel qu'elle provoque — corrigé le 2026-09-18 (journal §6).
  À retenir de l'épisode : avant d'incriminer la suite, **couper la publication Mercure**
  (`MERCURE_URL` vers un port mort, `MERCURE_PUBLIC_URL` intact) ; si tout repasse au vert, le
  défaut est dans le temps réel, pas dans les tests.
- **`cache:clear` ne suffit pas toujours avant `api:openapi:export`** : des métadonnées API Platform
  survivent et le contrat exporté est alors amputé des champs qu'on vient d'ajouter — sans la
  moindre erreur. En cas de doute, `rm -rf var/cache/dev` (constaté le 2026-09-17).

### Point de reprise du chantier web (au 2026-08-27)

**Seconde revue web, tests réels à l'appui** (`specs/revue-web-2026-08.md`, 2026-08-27) — **22 constats,
tous corrigés le 2026-08-27** (détail en tête de ce fichier et section « État des corrections » du
rapport). Distincts des 7 constats ouverts de la revue de juillet, qui restent à traiter.

Deux enseignements à retenir de ce chantier :

1. **Le temps réel web n'avait jamais tourné** : `<turbo-stream-source>` (Turbo) et
   `<turbo-mercure-stream-source>` (UX Turbo) se ressemblent, mais seul le second honore `private`
   et transmet le cookie d'abonnement. Le défaut a survécu à un lot « terminé » parce que ni la suite
   E2E ni la stack de dev ne pouvaient l'exercer. La stack de dev le peut maintenant (hub en HTTP,
   port 3000) ; **la suite E2E ne couvre toujours pas le temps réel** — c'est la dette la plus utile
   à fermer ensuite. **Fait dans la foulée** : le hub est désormais démarré par
   `web-e2e/scripts/e2e-local.sh` **et** par le job `web-e2e` de la CI — sans quoi la suite testait
   un front dégradé (abonnement en échec, bandeau « Mises à jour en direct indisponibles » affiché).
   Effet de bord instructif : les 31 `waitForLoadState('networkidle')` de la suite **ne peuvent pas
   aboutir** face à un flux SSE permanent ; ils sont remplacés par des attentes déterministes
   (`web-e2e/helpers/page.ts`), ce qui fait au passage tomber la suite de 4 min 30 à 42 s. Reste à
   écrire un test E2E qui **exerce** réellement une mise à jour poussée.
2. **Un cookie d'abonnement Mercure est une autorisation** : il est désormais posé par un service
   unique (`App\Web\MercureSubscription`), borné dans le temps, et seulement après vérification du
   droit du domaine — les quatre contrôleurs le dupliquaient, avec les mêmes deux défauts.

### Suites décidées & 7 constats web restants

La revue `specs/revue-web-2026-08.md` est **close** ; reprendre sur les **7 constats de juillet**
ci-dessous, en commençant par la vague 2 de l'étape 6 (6.8, 6.10, 6.6). (Portes à jour : voir le
point de reprise en tête de section.)

**✅ Chantier livré le 2026-09-17 — chiffrer les informations sur les enfants** (décision PO du
2026-08-27) : `Child.firstName`, `Child.schoolLabel`, `Child.info` sont 🔒, migration avec reprise des
lignes existantes, `schoolLabel` ajouté au registre, tri du prénom passé en PHP (`ChildSorter`).
Détail : §6, entrée du 2026-09-17.

Deux tâches héritées de la revue d'août — **soldées le 2026-09-18** :
**(a)** `web-e2e/tests/realtime.spec.ts` exerce une mise à jour poussée de bout en bout (et une
seconde poussée qui ne doit pas effacer la confirmation en cours) ;
**(b)** l'overlay agenda mobile passe par le client généré — ce qui a demandé de compléter le
contrat, `GET /events?overlay=` renvoyant deux formes pour un seul schéma déclaré.
**6 constats restants**, dans cet ordre (**6.1 livré le 2026-08-28** — pastilles d'activité +
fiche de jour sur `/garde`, voir le journal) :

| # | Constat | Nature |
|---|---|---|
| **6.8** | Liens des e-mails de notification perdant leur cible (redirection `/login` sans `next`, redirection en dur vers l'accueil) **et** page d'erreur brute de Symfony sur toute URL web inconnue (`ProblemExceptionSubscriber` ne traite que `/api`, `templates/bundles/` absent) | parcours cassé |
| **6.10** | Impossible de créer ou rejoindre une **seconde famille** depuis l'UI (`/onboarding` répond 200 mais aucun template ne le lie ; le menu du sélecteur n'offre aucune action) | parcours cassé |
| **6.6** | **Familles liées** inutilisables : le formulaire réclame un UUID que l'UI n'affiche nulle part | parcours cassé |
| **6.5** | Accueil sans **phrase de garde** ni prochain échange (maquette : phrase 25 px, sous-ligne horloge « Retour chez X dimanche 28 juin, 19h00 », avatars enfants ; `custodyWeek()` ne calcule pas l'information) | développement |
| **6.4** | `/settings` en **master-détail à trois onglets** au lieu d'une page unique de 4 094 px à 9 ancres dont aucune active | développement |
| **6.3** | Aucun **écran RGPD ni gestion de compte** web, alors que l'API expose `POST /api/me/export`, `DELETE /api/me`, `PATCH /api/me` et que le mobile a l'écran — **Lot 8** (`cdc.md:531`) | développement |

**⚠️ Question ouverte à trancher avec le PO avant de coder 6.4** : la maquette impose *trois* onglets
exclusifs, mais `/settings` porte aujourd'hui **neuf** sections (Compte, Notifications, Famille,
Rythme de garde, Exceptions, Vacances, Membres, Invitations, Familles liées). Le regroupement en trois
n'est pas déductible du constat — lire la maquette aux lignes `:581/630/720` et **faire valider le
découpage** plutôt que d'inventer une taxonomie. Noter que 6.3 (écran RGPD/compte) ajoutera du contenu
à l'onglet « Compte » : traiter 6.3 **avant** 6.4 évite de refondre `/settings` deux fois.

**Lot 9 — CI/CD & build iOS sans Mac** (`specs/lots/lot-9-cicd-build-ios-sans-mac.md`) : ✅ **OUTILLAGE LIVRÉ** (lot purement infra, aucun code produit). Deux pipelines CI interchangeables (GitHub Actions principal + Codemagic secours) appelant un `Fastfile` unique et le même dépôt `match` ; signature sans secret en clair ; job `mobile-tests` gating ; docs INSTALL.md/CLAUDE.md à jour ; YAML/plist validés. **Exécution de bout en bout = action mainteneur** (compte Apple + clé API ASC + dépôt `match` + secrets, §E.1) — non réalisable depuis ce dépôt (voir journal §6, 2026-07-10). CI existante inchangée.

**Lot 0 — Fondations** : ✅ **TERMINÉ**.
**Lot 1 — Familles/membres/droits/invitations/liens** : ✅ **TERMINÉ** (+ revue de code).
**Lot 2 — Enfants & notes** : ✅ **TERMINÉ** (+ revue de code).

**Lot 8 — PWA / offline mobile / RGPD Manager** (`specs/lots/lot-8-*.md`) : ✅ **TERMINÉ** — RGPD Manager complet (registre, rétention config, anonymiseur irréversible, purge dry-run/live, export lien signé, `DELETE /me`, admin technique + step-up), idempotence serveur générique (§6.3), PWA web (manifest + service worker + offline dégradé), offline mobile riche (outbox + cache cloisonné famille + résolution de conflits autorité serveur), UI mobile RGPD. **DoD vérifiée** (voir journal §6, 2026-07-10) : 2 revues adversariales (RGPD 8 corrigés, idempotence 2 P1/P2 corrigés) ; backend 280 / mobile 157 / E2E 18 ; test chiffrement au repos + cohérence registre verts. **v1 COMPLÈTE (Lots 0→8).**

**Lot 3 — Garde (moteur + vacances)** (`specs/lots/lot-3-*.md`) : ✅ **TERMINÉ** (backend + moteur + adaptateur vacances + async/scheduler + endpoints + contrat OpenAPI + client Dart + UI web + E2E + temps réel + UI mobile + **revue de code + corrections**).

**Lot 4 — Agenda** (`specs/lots/lot-4-agenda.md`) : ✅ **TERMINÉ** — backend + moteur + endpoints + UI web + UI mobile + E2E + temps réel + revue de code adversariale.

**Lot 7 — Notifications e-mail** (`specs/lots/lot-7-notifications-email.md`) : ✅ **TERMINÉ** (préférences + pipeline async + déclencheurs garde/agenda/échanges + rappels planifiés + templates + UI web/mobile + E2E) — détail dans le journal §6 (2026-07-09). Simplifications assumées documentées : invitation conserve son handler dédié (déjà async+localisé) ; coalescence fine des rafales et rappels d'agenda récurrents non implémentés (anti-spam de masse fait à l'émission).

**Lot 6 — Échanges (temps réel)** (`specs/lots/lot-6-echanges-temps-reel.md`) : ✅ **TERMINÉ** (backend + contrat + UI web + UI mobile + E2E + revue ciblée) — détail dans le journal §6 (2026-07-05).

**Lot 5 — Familles liées & overlay** (`specs/lots/lot-5-familles-liees-overlay.md`) : ✅ **TERMINÉ** (backend + contrat + UI web + UI mobile + E2E).
- **UI web** : `/agenda` — toggle « Overlay famille liée » par lien actif (Stimulus `toggleOverlay` → PUT préférence + reload), événements liés en **lecture seule** (badge « Famille liée », couleur `#9C6FB0`), fusion par jour, état vide localisé. `/garde` — pastilles d'activité `#9C6FB0` par jour (dérivées des événements projetés, garde jamais modifiée) + toggle custody. CSS `--linked`. **Note** : libellés overlay hardcodés en FR dans les Twig (cohérent avec l'UI web existante, 100 % hardcodée ; l'API et le mobile utilisent l'i18n). WebPagesTest : rendu overlay (événement lié + badge + toggle). Backend **218 tests**, couverture 85,6 %.
- **UI mobile** : `OverlayRepository` (liens actifs + préférences via clients générés ; événements projetés via appel dio brut car `?overlay=` non exposé par le client généré) + providers (`overlayEventsProvider` agenda, `overlayGardeDatesProvider` garde). Écran agenda : section toggles par lien + événements liés **RO** (badge « Famille liée », `#9C6FB0`). Écran garde : toggles vue garde + **pastilles `#9C6FB0`** par jour (multi-jours spannés, garde jamais modifiée) + légende. i18n ARB `overlay*`. Lecture overlay **best-effort** (un échec n'impacte pas l'agenda/garde propres). Mobile **124 tests**, couverture 77,9 %, `dart analyze` propre ; contrat inchangé (pas de régénération).
- **E2E web** (`web-e2e/tests/lot5-overlay.spec.ts`) : deux familles A/B, événement chez B, B propose le lien / A l'active (setup via API `page.request` — cookie JWT partagé + `X-Family-Id`), puis toggle overlay via l'UI : activation → « Judo du second foyer » visible en **lecture seule** (badge « Famille liée », ni formulaire ni bouton d'édition) ; désactivation → masqué. **1 test vert.**
- **DoD Lot 5 satisfaite** : tests unit/fonctionnels + E2E web + tests Flutter verts, migration `OverlayPreference` fournie, OpenAPI à jour + client Dart régénéré, i18n câblée (API/mobile) , registre RGPD à jour (destinataire « famille liée » + `OverlayPreference`), analyse statique propre (PHPStan 8 / `dart analyze` / cs-fixer). Aucune nouvelle dépendance → INSTALL.md inchangé.
- **Modèle** : entité `OverlayPreference` (opt-in par membre/lien/vue, unicité `(membership,link,view)`) ; migration `Version20260701213830`.
- **Habilitation & projection** : `FamilyLinkRepository::findActiveBetween` (bidirectionnel, refuse soi/pending) ; `OverlayReader` (résolution multi-liens, 422 uniforme si tous invalides, dédup par identité de lien) ; **projection anti-fuite `OverlayEventResource`** (uniquement horaires/catégorie/titre + source=linked/#9C6FB0/editable=false ; **aucun** enfant/responsable/description/lieu/série/id). Activation du `?overlay=` dans `EventsProvider` (fusion + tri), expansion en fuseau B → affichage fuseau A.
- **Endpoints** : `GET/PUT /families/{id}/overlay-preferences` (scopé membre courant, upsert idempotent sérialisé par advisory lock = last-write-wins §4.2, valide lien actif). RO strict : aucune route d'écriture overlay ; mutation cross-famille refusée (scope). Garde jamais modifiée (pastilles dérivées des événements projetés).
- **Revue adversariale sécurité** (5 dimensions : anti-fuite, habilitation/scope, RO, préférences, modèle/fuseau/RGPD) : **0 P0/P1/P2**, **2 P3 corrigés** (dédup lien par identité ; upsert préférence en last-write-wins). Registre RGPD à jour (destinataire « famille liée » + `OverlayPreference` technique), i18n `overlay.*`.
- **Portes (backend, étape A)** : backend **217 tests / 1761 assertions, couverture 86,0 %**, PHPStan niv.8, cs-fixer ; OpenAPI exporté + client Dart régénéré (`overlay_preference_client`), mobile **120 tests** sans drift.
- **UI mobile** : feature `lib/features/agenda` — `AgendaRepository` (+ providers scopés famille), `AgendaScreen` (occurrences du mois groupées par jour, pastilles catégorie §8, `CategoryPill`), formulaire de création (ponctuel : titre, catégorie, responsable, cible enfant(s)/famille, all-day, date/heure → ISO 8601 avec offset appareil, lieu), bloc « À venir » (4 prochains) sur `HomeTab`. Onglet Agenda déjà dans le shell. Client `events` ajouté à `ApiClients`. **Contrainte assumée** : création limitée aux ponctuels (le modèle généré `recurrence` = `Map<String,String?>` perd le typage int/bool ; séries et édition par portée = web ; offline riche = Lot 8, §0.3). **120 tests mobiles** verts, couverture **78,5 %** (≥70 %), `dart analyze`/`format` propres, client généré sans drift. i18n ARB `agenda*`/`cat*`.
- **UI web** : écran `/agenda` (`AgendaController` + `app/agenda.html.twig`) — occurrences groupées par jour, filtres catégorie (pills §8), formulaire création (ponctuel/série, all-day, récurrence until|count, exclusion vacances), édition par portée (occurrence/série) et suppression via Stimulus `agenda` (datetime-local → ISO 8601 avec offset), `turbo-stream-source` + cookie Mercure agenda. Onglet « Agenda » dans la sidebar (tous types de famille). Bloc « À venir » (4 prochains) sur l'Accueil (`HomeController` + `UpcomingEventsFinder`, masqué si agenda=none). Backend **209 tests** (WebPagesTest : `/agenda` vide + avec événement + accueil « À venir »), couverture 85,7 %, PHPStan/cs-fixer/lint Twig verts.
- **Modèle** : entité `Event` (ponctuel/série, overrides+EXDATE rattachés par `series_id`, `whole_family`, verrou optimiste, `idempotency_key`), table de liaison `event_child` (N-N, 1er ManyToMany du projet — cf. §5.2), enums `EventCategory`/`RecurrenceFreq` ; migration `Version20260701192550` (FK famille/enfant CASCADE, responsable/auteur SET NULL, index uniques partiels override/EXDATE/idempotency). Schéma en sync (dev+test).
- **Moteur** (`Service/Agenda/`) : `OccurrenceExpander` **pur** (expansion depuis l'ancre, clamp mensuel, DST gap→forward/overlap→première, until inclusif, count, borne MAX), `RecurrenceRule`/`OccurrenceInstant`/`Occurrence` (VO), `HolidayExcluder` (exclusion vacances Lot 3, préserve les overrides explicites), `AgendaReader` (assemblage + tri §3.6), `EventWriter` (validation création), `OccurrenceEditor` (override/EXDATE §3.4), `SeriesSplitter` (this-and-future + scission idempotente §3.5), `UpcomingEventsFinder` (§3.7), `AgendaPublisher`.
- **Endpoints** : `GET/POST /families/{id}/events`, `PATCH/DELETE /events/{id}?scope=occurrence|series` ; Voter `agenda` (existant) via `AgendaAccess`, scope `X-Family-Id`, RFC 7807 (`AgendaInputException`/`NotFound`/`Conflict`), `Idempotency-Key` (durable en base), verrou optimiste `expectedVersion`→409. Topic Mercure `/families/{id}/agenda` ajouté aux claims (`agenda ≥ view`).
- **Tests** : unitaires expansion (13), intégration reader (3), matrice Voter agenda (RBAC), fonctionnels API (32 : CRUD, override/EXDATE, scission, validations 422, idempotence, autz, scope, régressions de revue). **Backend 207 tests / 1609 assertions, couverture 85,3 %**, PHPStan niv.8 (0), cs-fixer. OpenAPI exporté + client Dart régénéré (event_client), mobile 116 tests verts. Registre RGPD à jour (Event/event_child documentés, aucun champ `#[PersonalData]`/🔒 introduit — décision §5/§7). i18n `agenda.*` ICU.
- **Revue de code adversariale (backend)** : workflow 7 dimensions → vérification adversariale. **6 constats confirmés, tous corrigés** : **P1** idempotence concurrente (Idempotency-Key : 500 → 201 rejoué, sérialisée par `pg_advisory_xact_lock`) ; **P2** overrides orphelins après changement de `freq` (ignorés au rendu §4.11), scission `freq=none` (le « tail » dégénère proprement en ponctuel), verrou optimiste TOCTOU (`em->lock(OPTIMISTIC)` + capture `OptimisticLockException` → 409), titre en espaces (422 après trim), dates non-ISO8601/sans offset (422). 2 P3 réfutés (timestamptz vs timestamp = précédent Lot 3 accepté ; `findBySeriesId` non scopé = tous les appelants passent déjà un maître scopé).
- **E2E web** : `tests/lot4-agenda.spec.ts` (création événement, série hebdo, filtre catégorie, édition, suppression, « À venir » Accueil). **Playwright 13/13 verts.** Temps réel non testé en E2E (hub Mercure absent de la stack `e2e-local.sh`, comme au Lot 3) — couvert côté backend (`RealtimeTokenTest` topic agenda + `AgendaPublisher`).
- **Correctif i18n** trouvé par l'E2E : une chaîne YAML mal échappée (`\'` en apostrophes simples au lieu de `''`/double-quotes) cassait le parsing du catalogue fr → échec de l'e-mail d'inscription (async→sync en E2E). Corrigé + garde-fou `TranslationCatalogTest` (les tests fonctionnels ne parsaient pas le catalogue).
- **Fixtures démo** : différées (cohérent avec Lots 2-3, `AppFixtures` stub ; seeding manuel dans les tests).

- **Backend** : **158 tests / 1137 assertions**, couverture **85,6 %** (≥80 %), PHPStan niv.8, cs-fixer, schéma en sync.
- **Mobile** : feature `custody` (repo + providers scopés + écran calendrier + écran Paramètres › Garde). **116 tests** verts, couverture **78,3 %** (≥70 %), `dart analyze`/`format` propres, client sans drift.
- **Revue de code (workflow adversarial, 7 dimensions)** : 15 constats confirmés (0 P0). **Corrigés** : 2 P1 (règles vacances calculées sur période complète et non la fenêtre clampée → idempotence ; `end_date` Opendatasoft = jour de rentrée exclusif, −1 jour), 5 P2 (ancre future refusée ; balayage idempotent de l'import ; normalisation fuseau calendaire Europe/Paris dans le moteur ; itération calendrier mobile insensible au DST ; exception refusant un titulaire non-parent), 5 P3 (accessibilité clavier du calendrier web ; `?month` invalide rejeté ; retours d'erreur mobile sur échange/enregistrement impossibles ; ancre mobile par défaut = aujourd'hui). **Reportés (justifiés)** : nichage de la route `PUT /holidays/{id}/rule` (maintenabilité, accès déjà re-vérifié), noms de mois en dur mobile (cohérent avec `frenchMonth` web, unique locale fr-FR livrée).
- **UI web Garde** : écran `GET /garde` (calendrier mensuel coloré A/B, jours exceptionnels en bordure pointillée, marqueur vacances, stats du mois, « échanger ce jour » au clic, builder de rythme dont `custom` 14 jours, exceptions par plage, import + règles vacances), onglet masqué si famille unie, Voter `custody`. **Temps réel** câblé : `CustodyPublisher` (Turbo Stream `refresh` sur `/families/{id}/custody`) sur les 3 chemins de mutation + `<turbo-stream-source>` + cookie Mercure scopé. **E2E Playwright : 7/7** (dont parcours Garde complet).
- **UI mobile Garde** : feature `lib/features/custody` — `CustodyScreen` (calendrier mensuel coloré A/B déterministe à partir des jours du mois courant, jours exceptionnels/vacances distingués, légende, stats, liste d'exceptions + suppression, section vacances + import, détail du jour + « Échanger ce jour ») et `CustodySettingsScreen` (builder de rythme `alternating`/`2-2-3`/`custom` 14 nuits, ancrage, jour/heure d'échange, parents A/B). Entrée via la carte « Garde » de l'accueil (masquée pour famille unie). Pull-to-refresh (SSE mobile reportée). 4 nouveaux clients dans `ApiClients`.
- **Reste Lot 3** : revue de code (comme Lots 1 & 2).

### Surface backend Lot 3 livrée
- **Moteur** (`Service/Custody/`) : `BasePatternResolver` (4 modèles, motif 2_2_3 figé), `HolidayRuleResolver` (5 genres dont `eve_alternating` ancré année civile), `CustodyDateMath` (dates calendaires — **bug de fuseau évité** : comparaison Y-m-d, pas d'instants), `CustodyGenerator` (pipeline base→vacances→exceptions, **upsert idempotent** `(family,date)`, advisory lock, **passé figé**, priorité exception>holiday>base), `CustodyStatsCalculator`, `PatternWriter`/`ExceptionWriter`/`RuleValidator`.
- **Adaptateur vacances isolé** (`Holidays/`) : interface `SchoolHolidaysProvider` + impl Opendatasoft v2.1 (UTC→Paris, filtrage population, cache, pagination) + `SchoolHolidayImporter` (upsert idempotent) + double de test.
- **Async/Scheduler** : messages `RegenerateCustody`/`ImportSchoolHolidays`/`ExtendCustodyHorizon`/`RefreshSchoolHolidays` + handlers, routés async ; Scheduler (horizon quotidien, vacances mensuel).
- **Endpoints** : `GET/PUT /custody/pattern`, `GET /custody/days`, `GET/POST/DELETE /custody/exceptions`, `GET /custody/stats`, `GET/POST /holidays`, `POST /holidays/import` (202), `PUT /holidays/{id}/rule`. Scope + Voter `custody` ; famille `intact` → **404 lecture / 409 mutation** ; topic Mercure custody dans les claims.
- **Modèle** : `CustodyPattern`/`CustodyDay`/`CustodyException`/`SchoolHoliday`/`HolidayRule` (+ enums) ; migration `Version20260630222450` (unicité `(family,date)`, clé naturelle vacances, FK membres en `SET NULL`).

### Surface Lot 2 livrée
- Entités **Child** (first_name au registre non chiffré §5.4#4, info jsonb paires libres, verrou optimiste) et **Note** (`text` 🔒 chiffré) ; migration `Version20260630205954`.
- Politique `ChildNotesPolicy` 4 actions (CHILD_VIEW/CHILD_MANAGE/NOTE_VIEW/NOTE_EDIT, garde-fou child≠structure §3.3) + `canMutateNote` (auteur/parent §3.7) ; services `AgeCalculator` (horloge injectable), `InfoNormalizer`, `NoteDateValidator`, `AccessRightsBuilder`, `ChildAccess` (résolution scopée 404), `ChildWriter`, `NoteWriter`, `NotePublisher` (Mercure best-effort).
- Endpoints : `GET/POST /families/{id}/children`, `GET/PATCH/DELETE /children/{id}`, `GET /children/{id}/access`, `GET/POST /children/{id}/notes`, `PATCH/DELETE /notes/{id}` (auteur/parent).
- Temps réel : push Turbo Stream sur `/families/{id}/notes` après commit ; topic ajouté aux claims Mercure si `children_notes ≥ view` (`RealtimeTokenProvider`).
- Web : écran Enfants master-détail (`/children`) — fiche, infos pratiques, **bandeau anti-données-de-santé**, notes (+ `turbo-stream-source` Mercure + cookie d'abonnement), bloc Accès & droits. Stimulus `children`.
- Mobile : écran Enfants + fiche (notes, bandeau anti-santé) via `ChildrenRepository`, branchés dans Réglages.
- Registre RGPD : `Child.firstName`, `Child.info`, `Note.text` 🔒. OpenAPI exporté + client Dart régénéré.
- E2E harness : `e2e-local.sh` vide désormais `cache.app` (compteurs rate-limit) avant les tests.

- **Backend** : **101 tests / 748 assertions**, couverture **88,4 %** (≥80 %), PHPStan niv.8, cs-fixer verts, schéma en sync.
- **Mobile** : client régénéré depuis l'OpenAPI Lot 1 (sans drift), **108 tests** verts, couverture **81 %** (≥70 %), `dart analyze`/`format` propres.
- **E2E web (Playwright)** : **5 tests verts** (Lot 0 auth + responsive + **Lot 1 : créer famille → réglages → inviter → accepter (Mailpit) → vérifier accès → ajuster droits**).
- **UI web** : `/settings` (Paramètres › Compte & Famille) — réglages famille (admin), membres + matrice de droits, invitation + récap droits, invitations en attente + révocation, familles liées (créer/activer/délier) ; sélecteur de famille persisté (cookie `cpp_family`) ; page web `/invitations/accept`.
- **UI mobile** : écran Membres (liste + invitations en attente + révocation), formulaire d'invitation (rôle + droits), bascule de famille active (→ X-Family-Id), branchés dans l'onglet Réglages.
- **Correctif Lot 0** : `data-controller="auth-form"` était sur la carte d'onboarding (et non le `<form>`) → création de famille via le front cassée ; déplacé sur le formulaire.

### Surface backend Lot 1 livrée
- `PATCH /api/families/{id}` (réglages, `family_settings:edit`), réglages garde **persistés** (settings jsonb), non interprétés.
- `GET /api/families/{id}/members` (matrice de droits effectifs, identité 🔒 déchiffrée).
- `PATCH /api/memberships/{id}` (rôle/admin/droits/couleur ; invariant `is_admin⇒parent` 422 ; dernier admin 409 ; couleur self sans droit), `DELETE /api/memberships/{id}` (retrait/auto-départ).
- `POST|GET /api/families/{id}/invitations`, `DELETE /api/invitations/{id}`, `POST /api/invitations/accept` durci (expiré 410, déjà-membre 409, mismatch 403, concurrence FOR UPDATE, droits normalisés, admin honoré si parent). E-mail d'invitation async (Messenger + Twig localisé). Purge planifiée (Scheduler).
- `GET|POST /api/families/{id}/links`, `POST .../links/{linkId}/activate`, `DELETE .../links/{linkId}` (paire canonique unique, anti-auto-lien, **sans overlay**).
- Scope `X-Family-Id` durci : cohérence path/header (`/errors/family-scope-mismatch`), `FamilyScope` (service partagé providers/processors) + `FamilyContextResolver` (contrôleurs).
- Services : `RightsNormalizer`, `MembershipWriter` (invariant §3.7), `LastAdminGuard` (FOR UPDATE), `BlindIndexHasher` (email_hash).
- Modèle : entité **FamilyLink** + enum `FamilyLinkStatus` ; `Invitation.emailHash` (blind index) + `proposedAdmin` ; CHECK `is_admin=false OR role='parent'` ; index unique partiel `pending` ; migration `Version20260630193850`.
- Exceptions RFC 7807 déclaratives (`ProblemException` + `AbstractProblemException`) ; registre RGPD à jour (`Invitation.emailHash`) ; OpenAPI exporté + client Dart régénéré.

- **Backend** : **68 tests / 428 assertions**, couverture **86,9 %** (≥ seuil D8 80 %), PHPStan niv.8, cs-fixer verts.
- **Mobile** : **105 tests**, couverture **84,3 %** (≥ seuil D8 70 %), `dart analyze`/`format` propres, client OpenAPI sans drift.
- **E2E web (Playwright)** : **4 tests verts** (inscription → vérif e-mail Mailpit → connexion ; identifiants invalides ; responsive desktop+mobile).
- **CI** : `.github/workflows/ci.yml` (jobs backend + web-e2e + mobile), garde-fous de couverture + drift OpenAPI/client.

---

## 1. Environnement vérifié (poste de dev)

| Outil | Version | | Outil | Version |
|---|---|---|---|---|
| PHP | 8.5.7 (NTS) | | Symfony (framework) | **8.2.1 stable** |
| Composer | 2.10.1 | | API Platform | 5.0.14 |
| Symfony CLI | 5.17.1 | | lexik/jwt | 3.2.0 |
| Node / npm | 25.9.0 / 11.12.1 | | Mercure / bundle | 0.10.0 / 0.7.0 |
| Docker / Compose | 29.5.3 / v5.1.4 | | Flutter / Dart | 3.50.1 / 3.14.0 |
| PostgreSQL (client) | 16.14 | | git | 2.43.0 |

Extensions PHP présentes : pdo_pgsql, pgsql, sodium, openssl, intl, redis, apcu, mbstring, zip.

---

## 2. Décisions tranchées (Lot 0 §0.5) — à respecter

- **D1** Aucun token avant vérification e-mail. Login d'un compte `pending` → 403.
- **D2** Web en Bearer JWT mais cookies `HttpOnly/Secure/SameSite=Lax` ; refresh sur cookie dédié ; pas de session PHP ; CSRF sur formulaires web.
- **D3** Refresh strict (pas de grâce) ; réutilisation → invalidation de la famille de tokens.
- **D4** `Membership.child_id` = UUID nullable SANS FK au Lot 0 (FK au Lot 2). ✅ implémenté ainsi.
- **D5** Lien e-mail = page web `GET /verify-email?token=…` → `POST /api/auth/verify-email` ; deep link mobile `coparentplanner://verify-email?token=…`. Idem reset.
- **D6** État mobile : **Riverpod**.
- **D7** Endpoints non implémentés mais dans l'OpenAPI → **501** (jamais 404).
- **D8** Couverture : backend ≥ 80 %, mobile ≥ 70 %.

---

## 3. Suivi des tâches Lot 0

| # | Tâche | Statut | Vérifié |
|---|---|---|---|
| 1 | Monorepo skeleton + PROGRESS.md | ✅ | — |
| 2 | Backend Symfony 8.1 + bundles (API Platform, JWT, Mercure, rate-limiter, PHPStan, php-cs-fixer, Foundry…) | ✅ | kernel boot OK |
| 4 | Entités + enums + migration | ✅ | `schema:validate` en sync |
| 5 | Chiffrement AES-256-GCM des champs 🔒 | ✅ | 7 tests unitaires |
| 7 | Voters par domaine + scope X-Family-Id | ✅ | 6 Voters + `FamilyContextResolver` ; RBAC + resolver unit-testés (header requis / UUID / membre / anti-énum) |
| 9 | Mercure + /api/realtime/token (claims vides) | ✅ | JWT Mercure scopé famille, `subscribe` vide au Lot 0, recalcul à la bascule ; 3 tests fonctionnels |
| 3 | Infra docker-compose dev + INSTALL.md | ✅ | stack complète (app FrankenPHP + worker + scheduler + PG + Redis + Mercure + Mailpit) **vérifiée** ; `INSTALL.md` Docker+bare-metal ; Scheduler + job de santé |
| 6 | Auth HTTP + compte + onboarding | ✅ | 7 endpoints auth + `/api/me` + `/api/families` + `/api/invitations/accept` + endpoints 501 RGPD ; audit sécu passé |
| 8 | i18n fr-FR ICU + Mailer localisé + Messenger async | ✅ | catalogue ICU, 3 e-mails Twig localisés, envoi async (cœur Lot 0 ; prefs notif détaillées = Lot 7) |
| 10 | Squelette RGPD + registre-donnees + test cohérence CI | ✅ | registre + test cohérence + attribut PersonalData + endpoints 501 (D7) ; RGPD Manager complet = Lot 8 |
| 11 | Front web : shell + design system + écrans auth | ✅ | tokens §8, shell sidebar responsive + sélecteur famille, écrans auth (login/register/forgot/reset/verify) + onboarding + accueil ; auth par cookie JWT (D2) testée. Polish visuel fin vs maquette = ultérieur |
| 12 | App mobile Flutter : squelette + client généré + auth | ✅ | projet iOS+Android, client **dio/retrofit généré depuis l'OpenAPI** (swagger_parser, pur Dart), Riverpod, Drift (outbox), deep links, i18n ARB, thème §8 ; **105 tests, couverture 84,3 %** |
| 13 | Harnais tests + CI + INSTALL.md | ✅ | **CI** `.github/workflows/ci.yml` (backend+web-e2e+mobile). **Backend** : 68 tests, couverture **86,9 %** (garde-fou `bin/coverage-gate.php`). **E2E** Playwright `/web-e2e` (4 tests : inscription→vérif Mailpit→connexion + responsive). **Mobile** : 105 tests, 84,3 %, drift client vérifié. INSTALL.md à jour |

**Portes qualité actuellement vertes** (toutes encodées dans `.github/workflows/ci.yml`)
- **Backend** : `phpunit` (**68 tests / 428 assertions**), couverture **86,9 %** (≥80 %, `php bin/coverage-gate.php`), `phpstan` (niveau 8, 0), `php-cs-fixer --dry-run` (0), drift OpenAPI (`api:openapi:export` + `git diff`).
- **Mobile** (`/mobile`) : `flutter test` (**105 tests**), couverture **84,3 %** (≥70 %, `python3 tool/check_coverage.py`), `dart analyze` (0), `dart format` (0), drift client (`git diff lib/api/generated`).
- **E2E web** (`/web-e2e`, Playwright) : **4 tests verts** ; lancement local : `web-e2e/scripts/e2e-local.sh` (DB + Mailpit + `symfony serve` avec `async`→`sync://`).

> ⚠️ **Le conteneur DB doit tourner** pour les tests fonctionnels : `cd backend && docker compose up -d database` (il n'est pas auto-démarré ; sans lui, `symfony` retombe sur un PostgreSQL local 5432 et l'auth échoue).

Légende : ⬜ à faire · 🟡 en cours · ✅ fait

---

## 4. Ce qui est en place (détail backend)

```
backend/src/
  Attribute/PersonalData.php            # registre RGPD déclaratif (cdc §7.1)
  Doctrine/Type/{CitextType,EncryptedStringType}.php
  Enum/                                 # 14 enums backed (FamilyType, MembershipRole, RightDomain/Level, …)
  Entity/                               # User, RefreshToken, OneTimeToken, Family, Membership, Right,
                                        #   Invitation, NotificationPref, AuditLog(append-only), RgpdOperation
  Entity/Concern/TimestampableTrait.php # created/updated via Symfony Clock (UTC)
  Repository/                           # User, Family, Membership, RefreshToken, OneTimeToken, Invitation, AuditLog
  Security/Encryption/FieldEncryptor.php
  Security/FamilyContext.php + FamilyContextResolver.php   # scope X-Family-Id (§3.6)
  Security/Voter/                       # AbstractDomainVoter + 6 Voters (un par domaine)
  Exception/Family{ScopeRequired,AccessDenied}Exception.php
backend/tests/Unit/Security/            # FieldEncryptorTest (7), RbacTruthTableTest (5)
backend/migrations/Version20260623202428.php   # schéma initial + extension citext
```

Config clé : `config/packages/doctrine.yaml` (types citext/encrypted_string), `framework.yaml`
(default_locale fr, enabled_locales [fr]), `services.yaml` (FieldEncryptor ← env base64),
`.env` (APP_ENCRYPTION_KEY dev, TTL tokens, MAILER→Mailpit).

**Points d'attention / dette connue :**
- `Invitation.invitedBy` pointe vers `User` (au lieu de Membership) — à reconsidérer au Lot 1.
- Couche offline mobile, PWA, RGPD complet = lots ultérieurs (8) — hors Lot 0.

**Audit sécurité du module auth (2026-06-24)** — risque résiduel faible après corrections :
- ✅ Corrigés : `trusted_proxies` (IP fiable pour le rate-limit), atomicité `ResetPasswordProcessor`
  (transaction), **jeton OTT chiffré en transit** dans Messenger, validation `locale`, forgot limité
  aux comptes actifs, flag cookie `Secure` forçable (`COOKIE_SECURE`).
- ⏸️ Conservés (décisions assumées) : login `403` si e-mail non vérifié = **imposé par D1/§3.2**
  (UX > anti-énumération stricte) ; secrets dans `.env` = **valeurs dev-only** (prod via vault, cdc §4.8) ;
  `lock_factory: null` des rate-limiters = OK mono-instance, **à passer en Redis pour la prod multi-instance**
  (à documenter dans INSTALL.md) ; rate-limit sur verify-email/reset non ajouté (jetons 256 bits non brute-forçables).

---

## 5. Comment reprendre

> Le §3 ci-dessus est le **suivi du Lot 0**, entièrement ✅ ; il est conservé comme archive. Le
> chantier courant n'est plus un lot mais la **revue web desktop** (§0), dont le plan et le journal
> détaillé vivent dans `specs/revue-web-desktop-2026-07.md`.

1. Lire le §0 (« Où en est-on ? ») puis le **journal de `specs/revue-web-desktop-2026-07.md`**, de la
   fin vers le début : la dernière entrée porte le point de reprise exact.
2. Démarrer la base : `cd backend && docker compose up -d database` (+ `mercure mailer` au besoin).
   **Sans le conteneur, `symfony` retombe sur un PostgreSQL local et l'auth échoue.**
3. Vérifier l'état sain avant de toucher au code (toutes ces portes doivent être vertes) :
   ```bash
   cd backend && symfony php bin/phpunit                 # 341 tests / 2778 assertions
   vendor/bin/phpstan analyse --memory-limit=1G          # niveau 8, 0
   PHP_CS_FIXER_IGNORE_ENV=1 vendor/bin/php-cs-fixer fix --dry-run
   symfony console lint:twig templates                   # 30 fichiers
   cd ../web-e2e && ./scripts/e2e-local.sh               # 21/21
   cd ../mobile && flutter test && dart analyze          # 180 tests, 0 issue
   ```
4. **Point de reprise : étape 6, vague 2.** Voir « Point de reprise immédiat » au §0.
5. **Re-vérifier chaque constat dans le code avant de le corriger.** Les constats datent du
   2026-07-27 et les étapes 1 à 5 ont beaucoup remanié ces fichiers ; certains ont évolué, et la
   vague 1 a montré que des tests existants pouvaient *valider* le défaut décrit.
6. À chaque jalon : MAJ du §0 + de la date en tête + une entrée dans le journal de la revue.

### Commandes réelles (validées)
```bash
# Base de données (port hôte auto-mappé, détecté par le binaire symfony)
cd backend && docker compose up -d database

# Console Symfony avec env Docker auto-câblé (DATABASE_URL, etc.)
symfony console <commande>            # ex: doctrine:migrations:migrate -n
symfony console doctrine:schema:validate

# Tests
symfony php bin/phpunit                # TOUT (passe par l'env Docker → bon port DB). 19 tests verts.
php bin/phpunit tests/Unit             # unitaires/RGPD seuls (sans DB)
# Base de test (une fois) :
symfony console --env=test doctrine:database:create --if-not-exists
symfony console --env=test doctrine:migrations:migrate -n

# Clés JWT (déjà générées dans config/jwt/, non committées)
php bin/console lexik:jwt:generate-keypair --overwrite -n
```
# Qualité (verts)
vendor/bin/phpstan analyse --memory-limit=1G          # niveau 8, 0 erreur
PHP_CS_FIXER_IGNORE_ENV=1 vendor/bin/php-cs-fixer fix --dry-run --diff
php bin/console lint:container
```

### Mobile (`/mobile`) — commandes réelles (validées)
```bash
cd mobile && flutter pub get
# Regenerer le client depuis l'OpenAPI (apres un export backend) :
dart run swagger_parser                                   # OpenAPI -> sources retrofit/dio
dart run build_runner build --delete-conflicting-outputs --force-jit
#   ^ --force-jit OBLIGATOIRE : des deps (sqlite3, path_provider_foundation) ont un
#     hook/build.dart natif qui casse l'AOT du script build_runner sous Dart 3.10.
flutter gen-l10n                                          # ARB -> AppL10n (si chaines i18n modifiees)
# Qualite & tests :
dart analyze                                              # 0 issue (exclut lib/api/generated)
dart format --output=none --set-exit-if-changed lib/core lib/features lib/routing lib/app.dart lib/main.dart test
flutter test --coverage                                   # 105 tests ; couverture 84,3% (hors genere)
```
### E2E web (`/web-e2e`, Playwright) — commandes réelles (validées)
```bash
cd web-e2e && npm install && npx playwright install chromium
# Stack + tests en une commande (DB conteneur + Mailpit + symfony serve, async->sync://) :
web-e2e/scripts/e2e-local.sh                  # 4 tests verts (desktop + mobile)
web-e2e/scripts/e2e-local.sh --project=desktop  # seulement le parcours desktop
```

(Lancer l'app mobile sur un device : `flutter run` ; l'émulateur Android utilise
`API_BASE_URL=http://10.0.2.2:8000`, surchargeable par `--dart-define`.)

---

## 6. Journal (du plus récent au plus ancien)

### 2027-01-01 — Installation de production sans Docker (`co-parent-planner.fr`)

`infra/bare-metal/` : pool PHP-FPM, vhost nginx, hub Mercure 1.1.10, unités systemd (hub, worker,
scheduler) et modèle de `.env.local` ; procédure dans `INSTALL.md §B.3`. Le hub est servi sous le
domaine de l'app, tourne sous l'utilisateur `mercure` et ne garde **aucun historique** (le HTML des
notes y passe en clair). Corrigé dans la doc : `APP_ENCRYPTION_KEY="$(openssl …)"` était réexécuté par
Dotenv à chaque chargement, donc avec une clé différente à chaque fois.

### 2026-12-12 — Revue de sécurité : constats bas corrigés

Suite de la revue du jour, constats de sévérité basse :

- **Chiffrement v2.** Format `enc:v2:<kid>:…`, en-tête authentifié (AAD) ; clés AES et HMAC
  dérivées par HKDF de `APP_ENCRYPTION_KEY` (elles étaient identiques) ; rotation par
  `APP_ENCRYPTION_PREVIOUS_KEYS` + `app:encryption:rotate` ; le `enc:v1` reste lisible ; une valeur
  non préfixée est refusée au lieu d'être rendue telle quelle. Empreinte d'e-mail normalisée
  (trim + NFC + minuscules) ; migration `Version20261212100000` qui recalcule `invitations.email_hash`
  et `device_tokens.fid_hash`.
- **Connexion** : plafond par compte toutes IP confondues (`RL_LOGIN_ACCOUNT_LIMIT`, aussi sur
  `login-and-accept-invitation`) ; inscription d'une adresse existante au même coût (hachage factice).
- **Liens entre familles** : nom de la famille cible caché à l'initiateur tant que le lien est en
  attente ; liste réservée à `family_settings ≥ view` (agenda/garde : liens actifs seulement) ;
  auto-lien comparé en `Uuid` (un identifiant en majuscules donnait un 500) ; 20 demandes/h/famille.
- **Idempotence** : un rejeu revérifie l'appartenance à la famille et le module Dépenses.
- **RGPD** : archives d'export en 0600 (répertoire 0700) et supprimées à l'effacement du compte.
- **Web** : le service worker range une page sous le périmètre porté par sa réponse (`X-Cpp-Scope`),
  plus celui de la page précédente (après un changement de famille, la nouvelle page était rangée sous
  l'ancienne) ; copies hors ligne de plus de 7 jours ignorées et supprimées. Bandeau « pas de données
  de santé » aussi pour qui n'édite que les notes. Liens des e-mails de notification porteurs de
  `family=`, honoré seulement pour une famille dont l'utilisateur est membre (`FamilyQuerySelector`).

Portes : backend **636 tests / 56 050 assertions**, PHPStan 0, cs-fixer 0, Twig 39, conteneur
valide, OpenAPI inchangé. **Mise à jour** : `app:encryption:rotate` après la migration (fait par
l'entrypoint Docker ; à lancer à la main en bare-metal, `INSTALL.md §B.2`).

**Non corrigé, par choix ou faute de moyen** : AAD liée à la colonne (les types Doctrine ne
connaissent pas leur colonne) ; `email_hash` historiques de `audit_logs` (non recalculables) ;
historique du hub Mercure non vérifié ; SQLCipher mobile et clés Mercure éditeur/abonné distinctes
(chantiers dédiés) ; i18n du front web (qualité, hors sécurité).

### 2026-12-12 — Revue de sécurité : constats haute et moyenne corrigés

Revue sécurité et qualité de tout le dépôt (4 angles : authentification, autorisation, front web,
données/infra/mobile). Aucun constat critique ; cloisonnement famille, Voters, module dépenses,
dernier admin et chiffrement 🔒 jugés sains. Corrigés :

- **H1 — session révocable.** Le JWT d'accès porte `sid` (famille de refresh tokens) ;
  `SessionClaimListener` refuse un JWT dont la session n'a plus de refresh token actif. Le reset du
  mot de passe, la déconnexion et la détection de rejeu coupent donc aussi les JWT déjà émis et la
  session web glissante, qui se prolongeait jusque-là indéfiniment. Corollaire : une session web
  dure au plus `REFRESH_TOKEN_TTL` (30 j) sans passage par `/api/auth/refresh`.
  `RevokedSessionCookieListener` écarte avant le pare-feu un cookie révoqué mais encore dans son TTL
  (sinon lexik répondait 401 JSON partout, `/login` compris : trouvé par `AuthFlowTest`).
- **H2 — file Messenger.** `SendEmailMessage` n'est plus routé vers `async` : l'e-mail **rendu**
  (liens de reset et d'invitation, adresse 🔒) était sérialisé en clair dans `messenger_messages`, et
  sans limite dans `failed`. L'envoi se fait dans le handler (worker) ; `SendInvitationEmail.toEmail`
  est chiffré. Mailer `null://` en test, e-mails observés via `mailer.message_logger_listener`.
- **M1** — déconnexion : révocation de la session par `sid` (le cookie `refresh_token` n'atteint
  jamais `/logout`), effacement du cookie Mercure. **M2** — rotation de refresh token et jetons à
  usage unique atomiques (`UPDATE … WHERE … IS NULL`). **M3** — `ProductionSecretsGuard` : refus de
  démarrer en prod avec un secret de dev versionné. **M4** — stacks Docker de dev publiées sur
  127.0.0.1. **M5** — en-têtes de sécurité, CSP à nonce : l'import CSS de `app.js` (remplacé par un
  module `data:` bloqué par la CSP, ce qui cassait tout le JS — vu en navigateur) devient un `<link>`.
  **M6** — iOS : base Drift dans `Application Support/offline`, exclu de la sauvegarde. **M7** — CI :
  job de signature sous l'environment `ios-signing`, actions tierces épinglées par SHA.

Portes : backend **623 tests / 55 914 assertions**, PHPStan 0, cs-fixer 0, Twig 39, OpenAPI
inchangé ; front vérifié en navigateur (connexion + 6 écrans, aucune violation CSP). **Non exécutés** :
E2E Playwright (stack Mailpit/Mercure non disponible ici) et mobile (Flutter absent) — à passer en CI.
**Action mainteneur** : créer l'environment GitHub `ios-signing` et y déplacer les secrets
(`INSTALL.md §E.2`). **Reste ouvert** (constats bas) : clés Mercure éditeur/abonné distinctes,
SQLCipher mobile, séparation des clés AES/HMAC, i18n du front web.

### 2026-12-11 — Push : du jeton FCM au FID (« direct-send »)

Firebase Messaging 17 déprécie `getToken()`, `deleteToken()` et `onTokenRefresh` au profit de
`register()` / `unregister()` / `onRegistered` / `onUnregistered`, qui remettent un **Firebase
Installation ID**. Documentation officielle vérifiée (référence `projects.messages`, guides
*send-message*, *manage-tokens*, clients Android/iOS, notes de version) :
- le `Message` HTTP v1 porte un champ **`fid`** dans l'union de cibles (`token` *deprecated*,
  `fid`, `topic`, `condition`) ; **même endpoint, même scope OAuth** — l'authentification du
  `FcmPushSender` ne change pas ;
- `token` est « deprecated and will be removed », **sans date de retrait annoncée** (seul daté :
  l'arrêt d'Instance ID, « as early as » 2027-09-29) ; pendant la transition, `token` accepte un
  FID, mais rien n'indique l'inverse ;
- un FID mort répond `UNREGISTERED` (404) comme un jeton ; `INVALID_ARGUMENT` reste ambigu
  (cible ou message) ; un appareil inactif 270 jours expire côté FCM ;
- l'inscription par FID s'active par un **drapeau natif** (`FirebaseMessagingInstallationIdEnabled`
  dans `Info.plist`, `firebase_messaging_installation_id_enabled` dans le manifeste Android) ; la clé
  APNs reste requise.

Choix :
- **Le champ stocké change de nature, donc de nom** : `DeviceToken.token`/`tokenHash` →
  **`fid`/`fidHash`** (🔒 et index aveugle inchangés), API `POST /api/me/devices` `token` → **`fid`**
  (borne 512, format non spécifié par Google), clé de traduction `device.error.fid_invalid`. Un
  client à l'ancien contrat reçoit un 422 au lieu d'être mal routé (testé). L'entité garde son nom
  de classe et sa table (`device_tokens`) : renommer n'apportait que du bruit.
- **Migration `Version20261211230000`** : renomme les colonnes et l'index unique partiel
  (`uniq_device_fid_active`), et **invalide** les lignes actives (elles portent un jeton que la cible
  `fid` n'accepte pas ; la purge RGPD les retire, l'app réenregistre son FID à la session suivante).
  Aucun appareil réel concerné : le canal n'a jamais été configuré.
- `FcmPushSender` envoie `message.fid` ; `INVALID_ARGUMENT` invalide l'appareil si le message cite
  le jeton, l'installation ou le FID (`blamesTarget`) — libellé réel à relever en recette.
- Mobile : `PushGateway` expose `register()` (FID ou `null`), `unregister()`, `onRegistered`,
  `onUnregistered`. `FirebasePushGateway.register()` déclenche l'inscription et attend l'annonce du
  FID (20 s, 3 s si un FID est déjà connu, repli sur le dernier annoncé — iOS ne le répète pas
  forcément). `PushController` réenregistre sur un FID annoncé hors de ses appels (rotation), **sans
  doubler** l'enregistrement que son propre `register()` vient de faire annoncer, et révoque côté
  serveur l'appareil dont FCM désinscrit le FID. Déconnexion : révocation serveur puis
  `unregister()`. Plus aucun `ignore: deprecated_member_use`.
- Registre des données (`DeviceToken.fid`, `fidHash`) et `infra/INSTALL.md §G` à jour.

Portes : backend **610 tests / 55 816 assertions**, PHPStan niv. 8 **0**, cs-fixer **0**, schéma
synchronisé ; OpenAPI ré-exporté → client Dart régénéré (seuls les modèles `device` changent) ;
mobile `dart analyze --fatal-infos --fatal-warnings` **0**, **532 tests**, couverture **83,0 %**.
**Non fait : la recette sur appareil** (Lot 11, prérequis mainteneur, `INSTALL.md §G.4`) — le
comportement réel de `register()`/`onRegistered` sur Android et iOS n'est donc pas encore observé.

### 2026-09-23 — Lot 11 : le push mobile

**Un arbitrage avant la première ligne : tout passe par FCM.** La spec prévoyait deux passerelles
(`ApnsSender` HTTP/2 + clé `.p8` côté serveur, `FcmSender` pour Android). Retenu : **FCM pour les
deux plateformes**, FCM relayant APNs. Le backend ne détient qu'un identifiant (le JSON d'un compte
de service, `FCM_CREDENTIALS_FILE`, hors dépôt) ; la clé APNs se dépose dans la console Firebase.
Conséquence côté mobile : `firebase_messaging` sur iOS aussi, et des identifiants Firebase
**publics** passés en `--dart-define` plutôt qu'en `google-services.json`/`GoogleService-Info.plist`
committés — un build sans eux (CI, contributeur) démarre normalement, push éteint.

**Backend.**
- `DeviceToken` : jeton 🔒 (AES-256-GCM), `tokenHash` HMAC **sensible à la casse**
  (`BlindIndexHasher::hashExact` — un jeton FCM distingue majuscules et minuscules, l'index des
  e-mails les confond), index unique **partiel** sur les lignes `active`. `DeviceRegistrar` tient les
  trois invariants du §3.1 sous verrou consultatif : un jeton actif par valeur, **un compte par
  jeton** (réenregistré par un autre compte, l'ancien est révoqué — un push n'atteint jamais le
  mauvais compte), un jeton actif par installation (rotation). `POST` répond **201 dans les deux
  cas** (création ou rafraîchissement, le §2 l'autorise) ; `Idempotency-Key` passe par le middleware
  générique du Lot 8. Appareil d'autrui → **404** non énumérant. Audit `device.*` sans le jeton.
- Préférences : `push` à côté d'`email` dans `/api/me/notification-prefs`, **opt-in** (absence de
  ligne = désactivé, l'inverse de l'e-mail). L'écran web n'expose rien du push (il ne lit que
  l'e-mail) — pas de web push, conforme au §0.3.
- Pipeline : `NotificationEmitter` fan-out **par canal** ; le message push n'est enfilé que si la
  passerelle est configurée, la préférence activée **et** qu'un appareil actif existe (pas d'appareil
  = pas de permission système). `SendPushNotificationHandler` : quiet-hours du Lot 7 (report une
  fois), **opt-in relu à l'envoi** (un push reporté au matin ne part pas si la catégorie a été coupée
  la nuit), clé d'idempotence **par appareil** `push:<événement>:<appareil>` dans
  `NotificationDispatch` — qui gagne une colonne `channel` et tient le rôle de la
  `NotificationDelivery` du §5.2 plutôt qu'une table de plus. Seul `InvalidToken` invalide un jeton ;
  une panne ou un quota lèvent **après** avoir servi les autres appareils, et le rejeu ne re-sert
  pas ceux déjà servis.
- Contenu : titre court + titre **non chiffré** de la ressource (celui de l'e-mail), coupé sur une
  frontière de **graphème** ; jamais de champ 🔒 — là où l'e-mail de garde nomme le foyer
  (« chez Sophie et Bob »), le push dit seulement que le planning a changé : il s'affiche sur l'écran
  verrouillé et transite par Google et Apple. `data` = identifiants seuls (`eventId`, `familyId`,
  `exchangeId`, `date`).
- `FcmPushSender` : OAuth 2 « JWT bearer » signé RS256 à la main (`openssl_sign`, aucune dépendance
  ajoutée), jeton d'accès en cache, message façonné par plateforme (`android.collapse_key` /
  `apns-collapse-id`). **`INVALID_ARGUMENT` n'invalide le jeton que si FCM désigne le jeton** : sinon
  c'est notre message qui est en cause, et invalider ferait taire tous les appareils pour un défaut
  serveur. Un compte de service refusé (`401`/`403`/`THIRD_PARTY_AUTH_ERROR`) est un `AuthFailure`
  qui ne touche **aucun** jeton utilisateur.
- RGPD : jetons **supprimés** (pas anonymisés) à l'effacement ; purge `device_tokens`
  (révoqués/invalides > 30 j, actifs muets > 270 j — le seuil où Google tient lui-même un jeton pour
  périmé) ; export listant les appareils **sans** le jeton ; registre à jour (FCM/APNs déclarés
  sous-traitants, base légale : consentement).
- `invitation` : **aucun push**. Aucun déclencheur ne porte cette catégorie (l'invitation s'adresse à
  une adresse e-mail, pas forcément à un compte) — le Lot 11 n'ajoute pas de déclencheur (§0.3).

**Mobile.**
- `PushGateway` (interface) : `FirebasePushGateway` en vrai, `UnavailablePushGateway` sans
  configuration ; tout le comportement se teste sans Firebase.
- `PushController` : **jamais d'invite au lancement** (iOS ne la montre qu'une fois dans la vie de
  l'app) — elle part quand l'utilisateur active son premier sujet push ; enregistrement à chaque
  ouverture de session (idempotent, entretient `last_seen_at`) ; permission retirée dans les
  réglages → révocation serveur au retour au premier plan ; déconnexion → révocation **puis**
  `deleteToken()` chez Google, qui suffit si la révocation n'a pas pu partir (session perdue,
  hors-ligne).
- `DeviceRegistration` : hors-ligne, l'enregistrement part dans l'**outbox** avec la clé de la
  tentative en ligne (C13) ; l'accès à l'outbox est **paresseux** — le construire abonne à la
  connectivité, ce qu'une déconnexion n'a pas à déclencher (un test existant l'a montré).
- `PushMessageHandler` : tap → bascule de famille si besoin, puis onglet ou **fil d'échange** ;
  famille quittée ou module Dépenses coupé → accueil **avec un message**, jamais un écran fantôme ;
  notification reçue avant la fin de la restauration de session → mise en attente. Premier plan :
  bannière discrète, sauf si l'échange concerné est **déjà affiché** (le temps réel l'a mis à jour)
  ou si l'événement a déjà été annoncé.
- Réglages › Notifications : section push (état de la permission, bouton vers les réglages du
  téléphone quand elle est refusée), sujets Dépenses seulement si le module est visible, liste des
  **appareils** révocables à distance (sauf celui-ci, qui se réenregistrerait).
- Natif : `UIBackgroundModes/remote-notification`, `Runner.entitlements` (`aps-environment`),
  **cible iOS 15** (minimum de `firebase_messaging`), icône Android monochrome dérivée de `logo.png`
  (l'icône de l'app serait devenue un carré blanc dans la barre d'état). Le bouton « Ouvrir les
  réglages » passe par un **canal natif** de dix lignes (Kotlin/Swift) : `app_settings` 8 et 9 ne
  publient plus que pour Swift Package Manager, et l'outil `flutter` refuse alors de construire un
  projet CocoaPods.
- CI : le `Fastfile` relaie `API_BASE_URL` et `FIREBASE_*` en `--dart-define` s'ils sont dans l'env
  (variables de dépôt GitHub, groupe Codemagic) — le build release n'en recevait aucune jusqu'ici.

**Portes.** Backend **602 tests** (dont 48 du lot : API appareils, préférences, pipeline, RGPD,
FCM sans réseau), PHPStan niv. 8 **0**, cs-fixer **0**, registre cohérent, schéma synchronisé.
Mobile **525 tests**, couverture **83,2 %**, `dart analyze --fatal-infos` **0**, `dart format` **0**,
client régénéré et génération idempotente. **E2E web 26/26**. OpenAPI exporté (`/api/me/devices`,
champ `push`).

**Écarts assumés à la spec du lot** : pas d'`ApnsSender` (arbitrage FCM) ; `NotificationDispatch`
+ `channel` au lieu d'une table `NotificationDelivery` ; `POST /api/me/devices` toujours 201 ; pas de
push `invitation` ; la liste mobile ne révoque pas l'appareil courant.

**Renommage (même jour, demande utilisateur)** : identifiant de l'app **`eu.coparentplanner.app`**
(Android `applicationId`/`namespace` + package Kotlin, iOS `PRODUCT_BUNDLE_IDENTIFIER`, Fastlane
`Appfile`/`Matchfile`/`Fastfile`, `ExportOptions.plist`, Codemagic) et nom affiché
**CoParentPlanner** (`android:label`, `CFBundleDisplayName`/`CFBundleName`). Fait **avant** toute
création de l'app chez Apple ou Firebase : le profil match devient `match AppStore
eu.coparentplanner.app`. Le build APK de contrôle a révélé un défaut du lot : un `--` dans deux
commentaires XML Android (`colors.xml`, manifeste), interdit par XML — corrigé, APK debug construit.

**Recette Android du 2026-09-23 (Pixel 6, stack `infra` derrière le tunnel) : ✅ notification
reçue.** Elle a d'abord échoué pour deux raisons étrangères au pipeline : la destinataire était dans
ses heures silencieuses (report voulu), et **sa préférence push n'avait jamais été enregistrée** —
l'invite système s'affichait au geste et l'appareil s'enregistrait, mais le switch attendait le
bouton « Enregistrer » en bas d'écran. **Corrigé** : chaque switch (push **et** e-mail, pour ne pas
mélanger deux comportements sur un écran) s'enregistre au geste, en file (un PUT à la fois, les
gestes rapides ne s'écrasent pas), avec retour arrière et bannière en cas de refus ; il renvoie la
plage de silence **enregistrée**, jamais celle en cours de saisie. La plage garde son bouton,
« Enregistrer la plage », actif seulement si elle a changé. Mobile : 529 tests, couverture 83,3 %.

**`MERCURE_COOKIE_DOMAIN` (même jour).** Recette du temps réel à travers deux tunnels (app et hub
sur deux sous-domaines) : le mobile s'abonnait (jeton en en-tête), le **web non** — le cookie
`mercureAuthorization` était attaché au seul hôte de l'app, donc jamais envoyé au hub. Domaine
désormais configurable (`App\Web\MercureSubscription`) ; vide = comportement inchangé. Vérifié via
les tunnels : cookie posé sur `.t.leblanc-simon.fr`, abonnement accepté par le hub. Utile aussi en
production si le hub y est servi sur un sous-domaine (`infra/INSTALL.md §D`).

**Garde restée unicolore après la migration horaire (2026-09-24).** Les familles antérieures au
2026-09-10 n'avaient **aucun** `custody_days.segments` (Carin / Flechel : 0 / 561) : la migration
comptait sur l'extension quotidienne de l'horizon pour tout recalculer, et celle-ci ne tombait
jamais — `every('1 day')` sans `from` se compte depuis l'état du scheduler dans `cache.app`, effacé
à chaque recréation du conteneur ou `cache:clear`. Trois correctifs : commande
**`app:custody:regenerate [famille]`** (idempotente, lancée par l'entrypoint Docker quand des
migrations viennent de tourner, étape de mise à jour en bare-metal) ; tâches journalières et
mensuelles **ancrées à heure fixe** (horizon 03:00, purge RGPD 03:30, vacances le 1er à 04:00,
Europe/Paris) ; healthcheck HTTP hérité de FrankenPHP désactivé sur `worker`/`scheduler`, qui
s'affichaient « unhealthy ». Bases régénérées : Carin / Flechel 153 jours partagés, horizon au
2028-03-24. Backend 605 tests, PHPStan 0, cs-fixer 0.

**CI GitHub réparée, puis bascule Mercure 1.x (2026-10-18).** Premier passage de la CI sur
GitHub : PHPStan ne trouvait pas le conteneur `dev` (job en `APP_ENV=test`), et `php -S` sous le
`php.ini` de production (`variables_order=GPCS`) laissait `$_ENV` vide — Dotenv appliquait `.env`
par-dessus l'env du job (rate-limit d'inscription à 10/h). Puis l'image `dunglas/mercure`, non
épinglée, est passée en **1.x** : 401 sur chaque abonnement. Bascule complète au **protocole 1.0** :
`symfony/mercure` 0.9, `mercure-bundle` 0.6.1, `ux-turbo` 3.6 ; jetons d'accès RFC 9068
(`authorization_details`, `iss`/`sub`/`client_id` dans `jwt.claims`, `aud` et `exp` ajoutés par le
bundle — le jeton mobile, jusqu'ici perpétuel, expire désormais) ; abonnement par **`match=`** (web et
mobile) ; détail d'échange accordé par **URL Pattern** `/exchanges/:exchangeId` (les gabarits
RFC 6570 n'existent plus — étanchéité vérifiée contre un hub 1.1.2) ; cookie
`MERCURE_COOKIE_NAME` (= `cookie_name` du hub) ; émetteur `MERCURE_JWT_ISSUER` (=
`MERCURE_TRUSTED_ISSUERS` du hub) ; hub épinglé `v1.1.2` partout, `dev.Caddyfile` et `/healthz`
retirés. Derrière un proxy TLS : `resource_identifier` à épingler (`infra/INSTALL.md`). Backend
609 tests, E2E 26/26 contre le hub 1.1.2.

**Reste (hors code, mainteneur)** — `infra/INSTALL.md §G` : projet Firebase et ses deux apps ; clé
APNs déposée dans Firebase ; capacité Push de l'App ID puis `fastlane ios certificates` ; compte de
service sur le serveur (`FCM_CREDENTIALS_FILE`) ; variables `FIREBASE_*` au build ; recette sur
Android (émulateur Google Play) et sur **iPhone réel** via TestFlight.

### 2026-09-18 — Lot 10 : les dépenses partagées

**Trois arbitrages avant la première ligne de code.** La spec du lot réservait explicitement trois
décisions au porteur produit, toutes des extensions du cdc §6.2. `DELETE /api/expenses/{id}` et
`POST /api/expenses/{id}/reminder` sont **retenus** : sans le premier, une saisie erronée resterait
au total engagé pour toujours (la « supprimer » en la déclarant réglée mentirait sur les comptes) ;
sans le second, l'action « Envoyer un rappel » du cdc §2.7 n'était routée nulle part et se serait
greffée en effet de bord d'un PATCH. La **pondération par enfant est écartée**, et c'est le
raisonnement du §3.1.D qui l'a décidé : par linéarité, appliquer un pourcentage au total ou à chaque
tranche-enfant puis sommer donne le même montant par parent — la pondération est donc **neutre** sur
le partage, et avec `share_type=amount` elle est explicitement ignorée. Non persistée, elle n'aurait
été observable nulle part : une saisie sans effet. `expense_child` reste la table de liaison nue du
cdc §5.2. Cooldown de rappel : **72 h** par dépense.

**Le module s'active, il ne se présume pas.** Trois gardes en profondeur (§3.4), et l'ordre compte :
scope famille, puis `expensesEnabled` → **404**, puis le Voter. Le 404 précède le Voter à dessein —
un 403 sur un module éteint apprendrait à un tiers que la ressource existe ailleurs. Le deuxième
niveau a demandé de **déplacer** le test `isV2()` dans `Membership::effectiveLevel()` **avant**
`forcesEdit()` : un parent y passait outre, si bien que le niveau effectif valait `edit` sur un
module inexistant. Ce niveau n'est pas décoratif — il décide de l'onglet (web **et** mobile), du
topic Mercure et des destinataires de notification. Une seule condition, `can('expenses')`, couvre
donc les trois règles du §3.4, y compris l'interdiction stricte enfant.

**Ce que les tests ont trouvé, et qu'une relecture n'aurait pas vu.**

1. *Le balayage d'arrondi* (tout montant de 1 à 2 000 centimes × cinq répartitions) a pris en défaut
   le traitement des parts **orphelines**. Quand un compte est anonymisé, la FK `SET NULL` laisse une
   part sans titulaire ; la première version l'écartait **avant** la répartition, et les 50 % du
   parent disparu se reportaient sur le survivant — anonymiser un parent doublait mécaniquement la
   dette de l'autre, et la somme restait égale au total, donc rien ne clochait à l'œil. Les parts
   sans titulaire gardent désormais leur **poids** dans le calcul et ne sont retirées qu'à la fin :
   la somme des parts résolubles tombe alors sous le total, signal dont le solde se sert pour
   **écarter la dépense entière** plutôt que d'inventer un débiteur. La conservation `Σ net == 0`
   tient, et l'écran dit combien de dépenses sont exclues — un solde amputé sans explication passe
   pour un bug.
2. *Ré-éditer un partage* répondait **500** : vider la collection pour la reconstruire heurte
   l'unicité `(expense_id, membership_id)`, Doctrine insérant les nouvelles lignes avant de supprimer
   les anciennes. La réconciliation se fait désormais **en place**.
3. *Le solde renvoyait `null` en 200* : sur un `Get` API Platform, `read: false` désactive l'étape de
   lecture — le provider n'était jamais appelé. Quatre tests tombaient sur le même symptôme.
4. *Le client Dart généré* sérialise **toutes** les clés d'un merge-patch, les non renseignées à
   `null`. Marquer une dépense réglée depuis le mobile envoie donc `title: null`, `amountCents: null`…
   C'est sans danger parce que `ExpenseWriter::update` lit `null` comme « inchangé » et jamais comme
   « efface » — mais la convention n'était écrite nulle part : un test fonctionnel envoie désormais
   exactement ce corps et vérifie que rien n'est effacé.

**Exactitude monétaire.** Centimes entiers de bout en bout, contrat compris ; la division par 100
n'a lieu qu'à l'affichage (filtre Twig `|money`, `MoneyLabels` côté Dart, tous deux ICU). La
répartition emploie la méthode du **plus grand reste**, départagée par identifiant croissant : la
somme des parts vaut exactement le montant, et le centime résiduel tombe toujours du même côté —
sans quoi le solde varierait d'un affichage à l'autre. Côté saisie, les deux clients convertissent
les euros en centimes par un **arrondi explicite** : `42.35 * 100` vaut 4234.999999999999 en virgule
flottante, soit un centime perdu à chaque saisie.

**Ce que le solde ne fait pas.** Il n'est **jamais matérialisé** : un total stocké serait à réviser à
chaque création, édition, règlement, suppression et anonymisation — cinq occasions de diverger, pour
une addition d'entiers. Sur mobile, il n'a **pas** de repli cache : un solde périmé se lit comme une
dette due, et deux parents n'ont pas à négocier sur un chiffre calculé avant la dernière saisie ;
hors-ligne, l'écran le tait et affiche la liste (qui, elle, est en cache). Enfin, le filtre de la
liste ne touche pas le solde — une dette qui change quand on clique sur « Vêtements » serait fausse.

**Web.** Écran `/depenses` en grille 2 colonnes (liste + rail de solde, cdc §8), filtres catégorie /
état / enfant, saisie avec partage personnalisé en pourcentages, statut en **texte** (« Réglée » /
« À régler ») et non par la seule couleur (WCAG 1.4.1). Une teinte de catégorie manquait au design
system — « Vêtements » `#7E9B7A`, les quatre autres sont celles de l'agenda ; elle est entrée au
mode `prefers-contrast: more` comme les autres, et `ContrastTokensTest` la vérifie. Le drapeau du
module se règle depuis Paramètres › Famille (`family_settings:edit`), et le désactiver **conserve**
les données.

**Mobile.** Cinquième onglet, rendu seulement quand le droit effectif l'autorise. Saisie hors-ligne
par l'outbox avec `Idempotency-Key` tirée **avant** la tentative réseau (un rejeu après timeout ne
doit pas créer une seconde dépense, donc un solde faux), effet optimiste reconstitué depuis l'entrée
outbox et marqué « en attente de synchro » — ces lignes n'offrent ni règlement ni relance, que le
serveur refuserait. Le partage personnalisé reste web : la saisie de pourcentages y est plus sûre.

**Deux garde-fous du dépôt ont fait leur travail** sans qu'on les sollicite : la table de
classification des routes (`api_routes_contract_test`) a exigé de **décider explicitement** si les
quatre nouveaux endpoints portent `X-Family-Id` — c'est le garde-fou né du P0 `C17` —, et le barrel
de couverture a refusé que cinq fichiers neufs échappent au dénominateur.

**RGPD.** Aucun champ 🔒 nouveau (le cdc §5.2 n'en marque aucun côté dépenses, et le libellé est un
intitulé fonctionnel, pas un contenu rédigé) ; `Expense.title`, `Expense.amountCents` et
`ExpenseShare.value` entrent au registre. `category = sante` reste une étiquette budgétaire — aucun
champ typé santé n'est créé. Les dépenses survivent à la suppression d'un compte (intégrité des
comptes partagés, même traitement que les messages et les notes) et figurent à l'export du sujet.

**Simplification assumée** : la collection n'est **pas paginée**, comme toutes les collections du
projet. Le format `json` exposé au client mobile ne transporte aucune métadonnée de page — paginer
tronquerait la liste sans que le client puisse le savoir. À revoir si le volume l'impose, avec le
reste des collections.

Portes : backend **554 tests / 55 186 assertions**, couverture **88,4 %**, PHPStan 0, cs-fixer 0 ;
mobile **478 tests**, couverture **83,2 %**, analyze 0, format 0, génération idempotente ;
**E2E 26/26**. Migration `Version20260917223309`, OpenAPI ré-exporté (+4 chemins), client Dart
régénéré, registre et `INSTALL.md` à jour (`EXPENSE_REMINDER_COOLDOWN_HOURS`).

### 2026-09-18 — Les deux dettes techniques, et le défaut que la première a révélé

**Dette (a) — un test E2E qui exerce vraiment le temps réel.** Le hub tournait dans la stack locale
et en CI depuis août, mais aucun test ne publiait : la suite prouvait que l'abonnement s'ouvrait,
jamais qu'une poussée arrivait. `web-e2e/tests/realtime.spec.ts` ouvre l'écran d'un échange, attend
que l'`EventSource` soit réellement à `OPEN` — sans quoi un échec ne dirait pas ce qui a manqué —,
poste un message **par l'API**, puis n'entreprend plus aucune navigation : ni `goto`, ni `reload`,
ni clic. Ce qui apparaît ne peut venir que du hub.

Un test qui passe ne prouve rien tant qu'il n'a pas échoué pour la bonne raison. Il a donc été
vérifié en panne **deux fois** : poussée neutralisée (il tombe sur l'assertion du message, pas
ailleurs), puis `<turbo-mercure-stream-source>` remplacé par le `<turbo-stream-source>` du défaut
historique C2 (il tombe sur l'abonnement, avec le message qui le dit).

**Dette (b) — l'overlay mobile passait par un appel dio écrit à la main.** La note de reprise disait
« maintenant que `?overlay=` figure au contrat » ; c'était insuffisant. Le paramètre était bien
déclaré, mais pas les **deux formes** que la collection renvoie quand il est posé : le schéma ne
décrivait que l'événement propre, si bien que le modèle Dart généré perdait silencieusement `source`
et `linkedFamilyId` — exactement les deux champs dont le mobile a besoin pour trier le liste du
propre. Le contournement n'était donc pas une négligence mais la conséquence d'un contrat incomplet.

Le paramètre `overlay=` sur `/events` est **verrouillé** (cdc §6.2, Lot 5 : « le paramètre `overlay=`
n'existe que sur `/events` ») : un endpoint séparé aurait contredit la spec. `EventResource` déclare
donc l'union — `source`, `color`, `editable`, `linkedFamilyId`, avec les valeurs d'un événement
propre — et le test fonctionnel fixe le discriminant **des deux côtés** : l'absence d'une clé ne se
voit pas depuis un modèle généré à valeurs par défaut. `OverlayRepository` utilise le client généré,
`Dio` disparaît de ses dépendances, et quatre tests couvrent enfin ce chemin, qui n'en avait aucun.

**Le défaut trouvé en chemin, et qui valait le détour.** La suite E2E échouait à cache froid, un à
quatre tests selon les runs, toujours sur `waitForSaved()`. La tentation était de conclure à une
lenteur de premier accès — le préchauffage du cache n'y a rien changé. Une sonde a tranché :
au moment de l'échec, la clé `sessionStorage` était **consommée** et la zone de confirmation **vide
et masquée**, page entièrement chargée.

C'est une course, et elle appartient au produit, pas aux tests : sur un écran temps réel, la
mutation qu'on vient de réussir **se pousse à soi-même**. Le rechargement de `_onSuccess()` affiche
la confirmation (et la retire du stockage) ; la poussée arrive juste après, Turbo remplace le corps
de la page, et la confirmation disparaît — ou n'apparaît jamais. L'utilisateur enregistre et ne voit
rien. Vérification décisive : publication Mercure coupée (abonnement intact, cache froid), **23/23
verts**.

Le correctif rend la confirmation **ré-affichable** plutôt que consommable : elle est stockée avec
son écran (le chemin), son contrôleur et une échéance de 5 s, et chaque `connect()` la ré-affiche
tant qu'elle vaut. Deux effets de bord réglés au passage — le lien au contrôleur évite que les
quatre panneaux de `/settings` affichent le même message (l'ancienne version s'en tirait par
accident : le premier contrôleur connecté consommait le message, fût-ce le mauvais), et la
comparaison sur le **chemin** seul laisse la confirmation suivre les mutations qui redirigent, comme
la création d'un enfant vers `/children?child=<id>`.

Un second test E2E le fixe, et **de façon déterministe** : une mutation faite à l'écran, sa
confirmation, puis une poussée venue d'ailleurs — on attend d'abord la preuve que le rendu poussé a
eu lieu, puis on vérifie que la confirmation y a survécu. Il échoue sur l'ancien code, à la bonne
ligne.

**Ce que l'épisode apprend sur la CI** : `retries: 1` rejouait le test une fois le cache chaud, si
bien que la CI restait verte en masquant un défaut de production. Trois passages **cache purgé**
donnent désormais 24, puis 25/25.

**Réessais supprimés** (2026-09-18, décision PO) : `retries: 0` en CI comme en local — un échec E2E
doit se voir. Deux conséquences traitées dans la foulée, sans quoi la CI aurait perdu sa capacité de
diagnostic au moment où elle en a le plus besoin : `trace: 'on-first-retry'` ne produisait plus rien
sans réessai (passé à `retain-on-failure`), et l'artefact d'échec pointait `playwright-report/`, que
le reporter CI (`github` + `list`) ne génère pas — il était donc **vide**. Il pointe désormais
`test-results/`, vérifié porteur des `trace.zip`, captures et contextes d'erreur.

Portes : backend **490 tests / 4 318 assertions**, couverture **87,9 %**, PHPStan 0, cs-fixer 0 ;
mobile **453 tests**, couverture **85,0 %**, analyze 0, format 0, génération idempotente ;
**E2E 25/25** (dont 3 passages sur cache froid). OpenAPI ré-exporté, client Dart régénéré.

### 2026-09-17 — Les informations sur les enfants passent chiffrées au repos

**Décision PO du 2026-08-27, restée trois semaines sans code** — non par oubli, mais parce qu'elle
bute sur une vraie question : `Child.firstName`, `Child.schoolLabel` et `Child.info` décrivent des
**mineurs** et étaient les derniers champs à rendre un dump SQL brut lisible
(`Léa | CM2 - École Jules Ferry | [{"label":"Pointure"…`), en contradiction avec l'objectif « ni
identités ni contenus » du §7.

**Le point dur était le tri, et le registre proposait une fausse piste.** Il suggérait « tri côté
PHP, ou index aveugle façon `Invitation.emailHash` ». L'index aveugle ne convient pas : un HMAC
répond à l'**égalité**, jamais à l'**ordre** — et la vérification préalable a montré qu'aucune
requête ne cherche un enfant par son prénom, donc il n'aurait rien servi du tout. Le tri passe donc
en PHP (`App\Service\Child\ChildSorter`), ce que la volumétrie autorise sans réserve : quelques
enfants par famille, tous déjà chargés. L'ordre suit le `Collator` de la **locale active**, donc
« Élise » se range avec les E et ajouter une langue ne demande aucun changement de code ;
l'identifiant départage les homonymes, sans quoi deux enfants du même prénom changeraient de place
d'un affichage à l'autre, l'ordre de lecture SQL n'étant pas garanti.

**Trois appelants triaient, dont deux le refaisaient à la main** (`AgendaController` et
`ExchangeController` portaient leur propre `['firstName' => 'ASC']`). `ChildRepository::findByFamily()`
devient le **point de passage unique** pour lister les enfants d'une famille : un tri dupliqué est un
tri qu'on oublie de corriger.

**Un type Doctrine de plus** : `encrypted_json` (`App\Doctrine\Type\EncryptedJsonType`) pour
`info`, seule colonne JSON porteuse de contenu personnel — la valeur est sérialisée **puis** chiffrée,
et la colonne devient du TEXT. Contrepartie assumée : les opérateurs JSON de PostgreSQL sont perdus
sur cette colonne, qu'aucune requête n'interrogeait (`info` n'est lu qu'entier, par l'ORM). Les deux
types partagent désormais un encryptor unique, donc une seule clé.

**La migration reprend les lignes existantes** (`Version20260917204656`) : le DDL élargit les colonnes,
`postUp()` chiffre chaque ligne, `preDown()` refait le chemin inverse pendant que les colonnes sont
encore du TEXT — sans quoi un rollback laisserait en base des valeurs illisibles. La passe est
idempotente (une valeur déjà préfixée `enc:v1:` est laissée telle quelle). **Aller-retour vérifié sur
les 191 enfants de la base de dev** : 191/191 chiffrés à la montée, texte clair identique à la
descente.

**Un garde-fou que le chiffrement rendait nécessaire** : le ciphertext change à chaque écriture
(nonce aléatoire). Si la détection de changement de l'ORM portait sur la valeur stockée plutôt que
sur la valeur PHP, tout `flush()` réécrirait les champs 🔒 et incrémenterait le **verrou optimiste**
de l'enfant — le PATCH concurrent suivant serait rejeté en 409 sans que personne n'ait rien modifié.
Un test le fixe.

**Conformité** : `schoolLabel` **entre au registre** (il n'y figurait pas), les trois champs passent
de « à chiffrer » à 🔒, et `EncryptionAtRestTest` couvre les trois nouvelles colonnes — le test de
cohérence CI refuse depuis toujours une colonne chiffrée sans entrée de registre, et il connaît
maintenant les deux types. L'invariant de `CLAUDE.md` gagne son corollaire : **aucun `ORDER BY` ni
`WHERE` SQL sur un champ 🔒**.

**Contrat et mobile inchangés** : les types exposés ne bougent pas (`firstName` reste une chaîne),
l'OpenAPI ré-exporté est identique au commité, donc ni régénération du client Dart ni retouche
mobile. `ext-intl` est déclaré dans `composer.json` (`Collator`) — il figurait déjà dans
`INSTALL.md` et dans les deux CI, qui restent inchangés.

Portes : backend **490 tests / 4 314 assertions**, couverture **87,9 %**, PHPStan 0, cs-fixer 0,
Twig 38, `lint:container` OK, schéma en sync ; **E2E 23/23** ; OpenAPI sans drift.

### 2026-09-11 — La garde à l'heure près : échanges partiels et journées découpées

**Demande** : « lorsque l'on échange un jour, il faut demander l'heure à laquelle cela commence
(ainsi que le jour — jour J ou la veille) et celle à laquelle ça finit (jour J ou le lendemain). Par
défaut, si le jour d'avant est à celui qui aura finalement la garde, il faut prendre l'heure
d'échange de la veille », avec deux exemples chiffrés.

**Une question posée avant d'implémenter, et elle valait le détour.** Les deux exemples ne
collaient pas au planning que le code produisait : ils supposaient que la transmission se lit sur la
**dernière** case d'un bloc de garde, alors que le partage livré la veille la plaçait sur la
**première** case du bloc suivant. Le planning affiché était donc décalé d'un jour par rapport à ce
que vit la famille. Trois autres arbitrages ont été rendus dans la foulée : l'heure de « début de
journée » devient un **réglage de famille** (et non une constante), une journée coupée est comptée
au **parent majoritaire en heures**, et les bornes horaires valent aussi pour le formulaire
d'exception des Réglages.

**Le modèle** — trois colonnes, une migration, aucune reprise de données :

- `custody_days.segments` (jsonb) : le **découpage horaire matérialisé**, `[{from, to, parent,
  source}, …]`, `NULL` quand la journée est unie — ce que sont toutes les lignes déjà écrites, et
  qui se relisent donc exactement comme avant.
- `custody_exceptions.start_time` / `end_time` : bornes facultatives. Absentes = journées entières,
  la forme historique ; présentes, l'exception court d'un instant à l'autre.
- `custody_patterns.day_start_time` : « heure à laquelle la journée commence » (08:00 par défaut).

**Le moteur a changé de forme.** Il enchaînait trois passes SQL dont l'ordre et les gardes
(`WHERE source <> 'exception'`) portaient la priorité. Il calcule désormais **chaque journée
entière en PHP** — nominal (rythme, puis règle de vacances), découpage à `handover_time`,
superposition des exceptions à l'heure près — et écrit **une ligne par jour**. La priorité
`exception > vacances > base` est devenue un ordre de superposition de tranches, ce qui la rend
lisible d'un coup d'œil ; `applyException()` et `recomputeWindow()` ont convergé vers le même
chemin, et la fenêtre recalculée s'élargit d'un jour **en arrière** (la fin d'une journée appartient
au parent du lendemain : changer un jour change la case du précédent).

**Deux VO purs, chacun avec son jumeau Dart** : `DaySegments` (découpage, superposition, parent
majoritaire) et `SwapDefaults` (le créneau proposé). Les deux exemples de la demande sont rejoués
tels quels en test, des deux côtés — c'est la seule protection contre la divergence des jumeaux.

**Une subtilité trouvée par les tests** : la fusion des tranches voisines doit se faire sur le
**parent**, pas sur le couple (parent, origine). Sans quoi l'échange du 28 (« B jusqu'à 8h, A
ensuite ») laissait un filet à 18:00 — la frontière entre la tranche d'échange et le rythme qui la
prolonge, chez le même parent : un passage dessiné là où personne ne bouge.

**Le rendu** : le gabarit pose `--split-stops` (les arrêts du dégradé) et une position de filet par
frontière ; côté mobile, un `LinearGradient` à N arrêts et un `CustomPainter` qui trace autant de
filets. Au plus trois tranches, donc deux filets — ce que deux pseudo-éléments savent porter. Les
lecteurs d'écran reçoivent l'énumération complète (« chez X de 00:00 à 19:00, chez Y de 19:00 à
24:00 »), le filet restant le seul canal qui survive au contraste forcé (§8.1).

**L'écran** : le formulaire d'échange est **replié** derrière son bouton (le geste courant reste
« j'accepte ce qui est proposé »), quatre champs préremplis, corrigeables. Côté mobile, une feuille
modale avec les mêmes bornes. Les Réglages gagnent l'heure de début de journée et deux champs
d'heure facultatifs sur le formulaire d'exception.

**Ce qui n'a pas bougé** : les statistiques comptent toujours des **jours entiers** — elles les
créditent simplement au parent majoritaire ; le contrat reste rétrocompatible (heures absentes =
journées entières) ; aucune dépendance ajoutée, `INSTALL.md` inchangé.

Portes : backend **483 tests / 4 282 assertions**, couverture **87,3 %**, PHPStan 0, cs-fixer 0,
Twig 38 ; mobile **449 tests**, couverture **84,6 %**, analyze 0, format 0 ; **E2E 23/23** (le
parcours Lot 3 exerce le formulaire horaire, la case bicolore et l'annulation). OpenAPI ré-exporté,
**client Dart régénéré**, une migration, registre des données complété (tranches et heures :
organisation, pas identité).

### 2026-09-10 — Ré-échanger un jour défait l'échange, il ne l'empile pas

**Demande** : « sur le planning de garde, lorsque l'on clique sur un jour puis sur "Échanger ce
jour", si l'on ré-échange ce même jour, alors il ne faut pas mettre 2 exceptions, mais supprimer
l'ancienne ».

**Le défaut** : l'action ne savait que **créer**. Un premier échange posait une exception d'un jour
(jour chez B) ; le second en posait une deuxième sur la **même date** (retour chez A). Les deux
coexistaient : `rebuildWindow` applique les exceptions triées par date de début, si bien que **l'ordre
de lecture**, et non l'intention, décidait chez qui l'enfant dormait après une régénération ; et la
liste des exceptions des Réglages affichait deux lignes contradictoires sur la même journée.

**Le geste, côté fiche** : `DayDetail::revertibleException()` (jumeau Dart
`CustodyDayDetail.revertibleException`) répond « cette exception ne porte que ce jour-là, et c'est
bien elle qui donne l'attribution courante ». Quand elle existe, la fiche remplace « Échanger ce
jour » par **« Annuler l'échange »**, qui **supprime** l'exception (`garde#revertDay` → `DELETE`,
`_revert` côté mobile) : le jour revient au rythme habituel ou à sa règle de vacances, sans trace.
Le libellé change parce que l'action change — promettre un échange pour opérer une suppression
aurait été un mensonge d'interface.

**Le garde-fou, côté serveur** — il vaut pour tout client, l'API mobile comme un appel direct :
`CreateExceptionProcessor` cherche les exceptions de **plage identique** avant de créer. Même plage
**et même parent** ⇒ l'existante est rendue telle quelle, motif mis à jour s'il a changé (l'opération
est déclarée idempotente côté clients, le serveur tient enfin la promesse) ; parent différent ⇒
l'ancienne est **supprimée**
(tracée à l'audit) et remplacée. Une plage seulement **chevauchante** n'est pas touchée : une
exception de séjour et un échange d'un jour à l'intérieur sont deux intentions distinctes.

**Limite assumée** : une exception de **plusieurs** jours ne s'annule pas depuis la fiche d'un seul
— la retirer là toucherait des dates que l'utilisateur ne regarde pas ; elle reste offerte à
l'échange (qui pose alors une exception d'un jour, prioritaire) et se supprime depuis les Réglages.

Portes : backend **481 tests / 4 220 assertions**, couverture **87,3 %**, PHPStan 0, cs-fixer 0 ;
mobile **451 tests**, couverture **84,6 %**, analyze 0, format 0 ; **E2E 23/23** (le parcours Lot 3
échange puis ré-échange la même case, et vérifie que la liste des exceptions se vide). Contrat
OpenAPI **inchangé** — client Dart non régénéré ; aucune migration, registre des données inchangé,
aucune dépendance ajoutée.

### 2026-09-10 — Le jour d'échange se partage entre les deux parents

**Demande** : « sur le planning de garde, on sauvegarde l'heure d'échange, je voudrais me baser sur
l'heure pour la couleur des jours d'échange d'enfant. Si l'échange se fait le mercredi 9 septembre à
18h, alors la case du 9 septembre doit avoir les couleurs des 2 parents proportionnellement au temps
passé ».

**Le décalage** : `CustodyDay` désigne **un** parent — l'**arrivant**, celui qui reçoit les enfants
ce jour-là. La case était peinte en entier à sa couleur, si bien qu'un échange fixé à 19:00 (défaut
du rythme) affichait comme une journée pleine un jour dont **79,2 %** s'étaient passés chez l'autre.
Le planning surestimait visuellement chaque arrivée.

**Le calcul** — un VO pur, `App\Service\Custody\HandoverSplit`, et son jumeau Dart
`handover_split.dart` (jeux de cas identiques, comme `ParentInitials`) :

- un jour est un **jour d'échange** quand son attributaire diffère de celui de la **veille**, les
  deux jours étant matérialisés ;
- la part **gauche** revient au parent qui rend les enfants (minuit → `handover_time`), la droite à
  l'arrivant ; 18:00 ⇒ 75 / 25, 19:00 ⇒ 79,2 / 20,8 ;
- **rien n'est deviné** : veille non matérialisée (début de l'horizon généré, bout de l'horizon
  glissant), heure absente, heure illisible ou échange à minuit ⇒ la case reste unie.

Conséquence pratique : les deux vues chargent **la veille du premier jour affiché** — le 1er du mois
pour `/garde` (une requête d'un jour, tenue **hors** de `$daysByDate` pour ne pas colorer une seule
case de complément de semaine), le lundi pour la mini-semaine, et côté mobile une
`custodyDaysWindow` distincte de la fenêtre des **statistiques**, qui reste le mois.

**Le rendu** : dégradé à arête franche + **filet de 2 px** à la frontière. Le filet est un
pseudo-élément à **bordure** (web) et un `CustomPainter` (mobile), jamais un fond : `forced-colors`
écrase les fonds — et avec eux le dégradé — mais force les bordures à la couleur de texte du
système. C'est donc le seul canal qui dise encore « journée partagée » en niveaux de gris et en
contraste forcé, où les deux teintes se confondent (§8.1). L'initiale de la case reste celle de
l'**attributaire** (il garde les enfants la nuit) ; les lecteurs d'écran reçoivent la phrase
entière — « chez X jusqu'à 19:00, puis chez Y » — et une entrée de légende explique le filet, mais
seulement si le mois contient effectivement une case partagée.

La **fiche de jour** ne se contente pas de la couleur : elle écrit « Journée partagée · chez Alice
jusqu'à 19:00, puis chez Bob », au-dessus de la transmission du jour suivant. Une proportion lue sur
une teinte ne se vérifie nulle part ailleurs.

**Ce que le correctif ne fait pas, délibérément** : ni le moteur (priorité exception > vacances >
base, un seul parent par `CustodyDay`) ni les **statistiques** — qui comptent des jours entiers sur
les jours effectifs — ne connaissent cette fraction. Un mois peut donc afficher « 17 / 14 jours » à
côté de cases partagées : les deux disent la même vérité à deux granularités. Compter des demi-jours
changerait le sens des statistiques et déborderait la demande.

Amendement produit écrit au **cdc §8.3** (définition, proportion, marqueur non chromatique,
surfaces, non-contamination du moteur).

Portes : backend **479 tests / 4 185 assertions**, couverture **87,3 %**, PHPStan 0, cs-fixer 0,
Twig 38 ; mobile **449 tests**, couverture **84,1 %**, analyze 0, format 0 ; **E2E 23/23**. Contrat
OpenAPI **inchangé** (le partage se dérive côté client des jours et du rythme déjà exposés) — client
Dart non régénéré ; registre des données inchangé ; aucune dépendance ajoutée.

### 2026-09-10 — Session web glissante : une heure d'inactivité tolérée

**Demande** : « augmente la durée de vie des sessions utilisateur, il faut accepter au moins 1 h
d'inactivité ».

Deux choses se cachaient derrière le symptôme, et le TTL n'en couvre qu'une :

1. **La durée était absolue, pas une inactivité.** `ACCESS_TOKEN_TTL` (900 s) borne la vie du JWT
   **depuis son émission** : quelqu'un connecté depuis 14 min était déconnecté au clic suivant,
   qu'il vienne d'agir ou non. Le porter à 1 h aurait juste déplacé le couperet.
2. **La navigation web n'avait aucun rattrapage.** Le rejeu après `POST /api/auth/refresh` vit dans
   `api_base.js` : il ne protège que les **mutations JS**. Un simple GET de page ne peut pas s'en
   servir — le cookie `refresh_token` est volontairement limité au chemin `/api/auth/refresh` et
   n'est donc pas envoyé avec la requête. Le JWT périmé ⇒ visiteur anonyme ⇒ redirection `/login`.

**Correctif** — `SlidingSessionSubscriber` (`kernel.response`, priorité 8, avant
`AuthCookieSubscriber`) : sur toute **navigation** web authentifiée (GET/HEAD, hors `^/api`,
cookie `access_token` présent, réponse < 400), le JWT d'accès est ré-émis et le cookie reposé. Le
TTL devient une **tolérance d'inactivité** : `ACCESS_TOKEN_TTL=3600` garantit l'heure demandée,
comptée depuis la dernière page vue. Cohérent avec le cookie d'abonnement Mercure, déjà à 1 h et
déjà renouvelé à chaque écran (`MercureSubscription::TTL_SECONDS`).

Ce que le correctif **ne** fait **pas**, délibérément :

- **Pas de rotation du refresh token par navigation.** `RefreshTokenManager::rotate()` traite tout
  rejeu d'un jeton déjà tourné comme un vol et invalide la famille entière. Deux onglets ouverts en
  parallèle, ou un préchargement Turbo, suffiraient à déclencher ce faux positif : le remède aurait
  déconnecté plus souvent que le mal. Seul le JWT d'accès, sans état, est renouvelé.
- **Pas de renouvellement sur `POST`** (la déconnexion doit effacer le cookie, pas le reposer),
  **ni sur `^/api`** (le mobile porte un Bearer et gère son propre refresh rotatif single-flight),
  **ni quand la réponse pose ou efface déjà les cookies** (connexion, refresh, déconnexion font
  autorité).

`AuthCookieSubscriber` accepte désormais un `_auth_tokens` **sans clé `refresh`** — les cookies
restent posés en un seul endroit.

**Portée sécurité** : la fenêtre d'exploitation d'un cookie d'accès volé passe de 15 min à 1 h. Le
reste du modèle est inchangé — cookie HttpOnly/SameSite=Lax (Secure en prod), JWT porteur de la
seule identité, **autorisation revérifiée en base à chaque requête** (§4.11), donc un retrait de
droits ou de membership reste immédiat.

**Tests** : `tests/Functional/Web/SlidingSessionTest.php` (5 tests) — ré-émission sur navigation
(cookie HttpOnly/path `/`/SameSite Lax, `exp - iat >= 3600`, jeton réutilisable), refresh token
**non** tourné, pas de cookie sur `/api/me`, rien sur page anonyme, déconnexion non contrariée.
Suite backend **465 tests verts**, PHPStan 8 et php-cs-fixer propres.

**Fichiers** : `backend/src/EventSubscriber/SlidingSessionSubscriber.php` (nouveau),
`backend/src/EventSubscriber/AuthCookieSubscriber.php`, `backend/.env`,
`backend/config/packages/lexik_jwt_authentication.yaml`, `backend/assets/api_base.js`,
`infra/docker-compose.yml`, `infra/INSTALL.md`.

### 2026-09-10 — Import des vacances scolaires : l'horizon, pas l'année en cours

**Symptôme** : « lorsque j'importe, ça récupère les anciennes vacances (pas 2026/2027) ».
`SchoolHolidayImporter::import()` n'interrogeait la source que pour **une** année scolaire, celle
retournée par `currentSchoolYear()` — qui bascule en septembre. Un import lancé le 28 août 2026 (cas
constaté en base de la stack `infra` : six périodes `2025-2026`, aucune `2026-2027`) ramenait donc
l'année scolaire **qui s'achève**, alors que le calendrier suivant est publié depuis le printemps.
Le rafraîchissement mensuel planifié (`RefreshSchoolHolidays`) souffrait du même plafond : sur un
horizon de garde de 18 mois, les règles de vacances de l'année à venir n'étaient jamais
paramétrables avant septembre.

Trois causes s'additionnaient, les trois sont traitées :

1. **Une seule année importée.** Sans année explicite, l'import couvre désormais toutes les années
   scolaires **traversées par l'horizon glissant** (`schoolYearsInHorizon()`, 18 mois, aligné sur
   `CustodyGenerator`). Une année non encore publiée renvoie une liste vide, sans dommage — et son
   absence de résultat n'est mise en cache qu'**un jour** (contre sept), pour qu'elle apparaisse dès
   sa publication. Garde-fou ajouté : une réponse vide ne déclenche **jamais** le balayage des
   périodes déjà en base (sinon un calendrier importé, et ses règles, disparaîtraient sur un simple
   trou de source).
2. **Les périodes révolues trônaient en tête de liste** (tri par date croissante) : après un import
   réussi, l'écran de réglages ouvrait sur les vacances de l'an dernier. Elles sont conservées
   (historique, statistiques) mais repliées dans un `<details>` sous la liste active.
3. **L'écran de réglages ne s'abonnait pas au temps réel.** L'import répond 202 et le Stimulus
   recharge aussitôt : le worker n'avait pas fini, la page revenait identique et se lisait comme un
   import raté. L'onglet « garde » des réglages s'abonne maintenant au topic
   `/families/{id}/custody` — celui-là même où `RegenerateCustody` pousse un `turbo-stream refresh`
   en fin d'import.

4. **Les grandes vacances annoncées mais pas encore bornées étaient perdues.** Tant que la rentrée
   suivante n'est pas fixée, la source ne publie pour l'été qu'un **marqueur ponctuel**
   (`start_date == end_date`, libellé « Début des Vacances d'Été » — vérifié : c'est le seul
   enregistrement d'été de 2026-2027, contre une période complète « Vacances d'Été » pour
   2024-2025 et 2025-2026). La convention de fin exclusive en faisait une période vide, écartée :
   l'été 2027 — deux mois, la plus longue période à répartir entre deux parents — manquait au
   planning et y serait resté des mois. Le marqueur est désormais matérialisé jusqu'au **31 août**,
   fin provisoire exacte à un jour près en métropole (la rentrée y tombe le 1er ou le 2 septembre),
   sous le libellé **normalisé** que la source emploiera une fois l'année complète : la clé
   naturelle d'upsert (label + start_date) coïncidera alors, la vraie fin remplacera la provisoire,
   et la règle de garde attachée survivra — là où un libellé différent aurait fait balayer la
   période comme obsolète, sa règle avec elle. La dérivation est bornée aux étés de l'hémisphère
   nord (début en juin ou juillet) : un « Début des Vacances d'Hiver austral » (Réunion) ou un été
   calédonien de décembre ne s'en déduit pas, et le périmètre applicatif (zones A/B/C) est de toute
   façon métropolitain. Les autres marqueurs non bornés — un `Pont de l'Ascension` encore
   provisoire, par exemple — restent ignorés, en `info` et non plus en `warning` : la source les
   précisera, aucune durée n'est inventée.

Le repli des périodes révolues est livré **web et mobile** (`_HolidaysList` dans
`custody_screen.dart`, jumeau du `<details>` de `settings.html.twig`).

Tests : `SchoolHolidayImporterTest` couvre la traversée de l'horizon et le non-balayage sur réponse
vide ; le double `FakeSchoolHolidaysProvider` ne publie plus qu'une année, comme la source réelle ;
un test widget vérifie le repli mobile. Deux fixtures datées de l'été 2026 — le test E2E
`lot3-garde-advanced` et le test widget C30 — venaient de basculer dans le passé : dates rendues
relatives (E2E) ou portées à un millésime lointain (widget), pour qu'elles cessent de dépendre du
calendrier du poste. Portes vertes : backend **460 tests**, couverture 87,3 % ; E2E web **23 tests** ;
mobile **435 tests**, couverture 83,9 % ; PHPStan niveau 8, php-cs-fixer et `dart analyze` propres ;
OpenAPI inchangé (aucun changement de contrat).

### 2026-08-28 — Fusion des chantiers `web-review` et revue mobile

Les deux revues avaient touché le même point du **contrat**, `GET /families/{id}/events` : chacune y
avait déclaré `from`/`to`/`overlay`, sous deux formes incompatibles — `openapi: new Operation(...)`
côté mobile, `parameters: [… QueryParameter]` côté web — si bien que l'`openapi.json` fusionné
portait les paramètres **en double**. Arbitrage retenu :

- **forme** : `QueryParameter` — l'idiome désormais majoritaire dans le dépôt, et la seule des deux
  déclarations à couvrir aussi `category` ;
- **dates** : `type: string` + `pattern ^\d{4}-\d{2}-\d{2}$`, **jamais** `format: date` — le
  générateur Dart mappe `format: date` sur `DateTime` et sérialise en ISO 8601 complet, que
  `AgendaRange` et `CustodyRange` refusent en 422. Correction étendue à `custody/days` et
  `custody/stats`, arrivés de `web-review` avec le même `format: date` (mêmes clients générés, même
  panne latente) ;
- **`overlay`** : CSV d'identifiants de familles liées (`type: string`) — ce que lit réellement
  `EventsProvider`, ni le booléen déclaré côté mobile, ni l'uuid unique déclaré côté web.

Les deux fichiers Dart en conflit (`event_client.dart`, `event_client.g.dart`) sont issus de la
**régénération** depuis le contrat, jamais résolus à la main. Portes après fusion : backend
**371 tests / 3074 assertions** / **86,4 %** / PHPStan 0 / cs-fixer 0 ; mobile **283 tests** /
**76,0 %** / `dart analyze` 0 / `dart format` 0 ; **E2E 21/21** ; génération OpenAPI + Dart
idempotente.

⚠️ **Piège rencontré** : le cache Symfony survit à une fusion et sert des métadonnées API Platform
périmées. Avant vérification, `cache:clear` en `dev` **et** en `test` — sans quoi
`api:openapi:export` ampute le contrat (`version`, `daysInWindow` disparus) et
`ApiReviewFixesTest::testEventReadsExposeVersion…` échoue à tort.

### 2026-08-27 — Revue mobile : étape 6 livrée (agenda) + C14

Le correctif part du **contrat** : `from`/`to` étaient lus par `AgendaRange` mais non déclarés à
l'OpenAPI, donc absents du client Dart généré — l'agenda mobile et le bloc « À venir » restaient
bornés au mois civil courant (C37, C38/C45). Déclarés en `type: string` + `pattern` et non
`format: date`, que le générateur mappe sur `DateTime` et sérialise en ISO complet (422 côté serveur).
**Drift réparé au passage** : `contracts/openapi.json` avait dérivé du backend depuis `0bc6f6d`
(`noteDateLabel`), rendant rouge la porte de drift du job CI backend.

Livré : navigation de mois (C37) ; `upcomingEventsProvider` avec fenêtre 60 j et borne `endsAt` du
serveur (C38/C45) ; `CivilDate` — la date vient des composants textuels de l'horodatage, `DateTime.parse`
d'une chaîne à offset renvoyant un instant UTC qui affichait la veille pour tout événement de nuit
**et tous les événements journée entière** (C20/C36) ; fusion triée des activités propres et liées
(C39) ; suppression d'événement avec confirmation nommée, série renvoyée au web (C41) ; pastille de
catégorie sur tuile liée (C43) ; `AlwaysScrollableScrollPhysics` sur les six écrans à
`RefreshIndicator` (C44) ; et `CachedResult` remonté aux écrans, d'où « Données non disponibles
hors-ligne » au lieu d'un faux mois vide (C14, reste de l'étape 5).

**21 nouveaux tests.** Portes : mobile analyze 0 / format 0 / **283 tests** / **76,0 %** ; backend
**341 tests / 2778 assertions** / PHPStan 0 / cs-fixer 0 ; OpenAPI et client Dart sans drift.

### 2026-08-28 — Revue mobile : étape 8 livrée (i18n et formatage des dates)

Détail : `specs/revue-mobile-flutter-2026-08.md`, §Journal. Deux points à retenir :

- **L'invariant i18n est désormais gardé par la CI, pas seulement écrit.** Deux tests échouent si une
  valeur ARB perd son accent ou si une chaîne accentuée réapparaît dans le code. Ils ont été
  **exercés à l'envers** — défaut réintroduit, test rouge, défaut retiré — parce qu'un garde-fou qui
  passe sans jamais avoir échoué ne prouve rien (c'est le reproche que la revue elle-même fait à deux
  tests verts couvrant du code mort).
- **Piège d'outillage à connaître** : `dart format lib` reformate aussi `lib/api/generated`, ce que le
  `CLAUDE.md` interdit — c'est exactement ce que compare la porte de drift de la CI. Toujours
  restreindre : `dart format $(find lib test -name '*.dart' -not -path 'lib/api/generated/*')`.

### 2026-08-28 — Revue mobile : étape 7 livrée (garde) + parité des pastilles avec le web

Détail : `specs/revue-mobile-flutter-2026-08.md`, §Journal. Les trois points à retenir :

- **Le défaut le plus grave venait du contrat, pas de l'écran.** `C26` annonçait un sélecteur
  inutilisable ; en réalité une famille en `midweek_weekends` ne pouvait pas **charger** son rythme —
  `settings`, typé `array<string, mixed>` côté PHP, était publié en `additionalProperties:
  {type: string}`, d'où un `Map<String, String?>` généré et un `TypeError` à la désérialisation de
  `weekend_days`. Troisième fois que le contrat, et non le client, est la cause racine d'un constat
  mobile : **le vérifier fait désormais partie du réflexe d'analyse**.
- **Les droits n'étaient lus par aucun écran mobile.** `Member.rights` existait au contrat depuis le
  Lot 1 sans un seul appelant. La règle retenue est asymétrique et volontaire : un **bouton** de
  mutation reste masqué tant que le droit est inconnu (un 403 est pire qu'une action qui apparaît un
  instant plus tard), un **onglet** ne disparaît que sur un `none` explicite (sinon la barre se
  viderait au démarrage et hors-ligne).
- **Premier `Semantics` de toute l'application** (`C55`) : les cases du planning s'annoncent
  « mercredi 1 juillet 2026 — chez Sophie Martin » au lieu de « 23, So ». Le §8.1 l'imposait sur web
  **et** mobile ; seul le web l'appliquait.

### 2026-08-27 — Revue mobile : étapes 1 à 5 livrées (P0 + trois bloqueurs corrigés)

Détail et journal par étape : `specs/revue-mobile-flutter-2026-08.md`. Résumé :

- **Étape 1 (le P0)** — `ApiRoutes.isFamilyScoped()` classait par `contains` et dé-scopait donc
  `/api/families/{familyId}/…`, soit **toutes** les ressources métier, que `FamilyScope.php` refuse en
  400. Règle inversée en **scopé par défaut**, comparaison par **segment complet**, normalisation du
  chemin. `/api/me` ne capture plus `/api/memberships` (C18). Le test de garde interrogeait
  `/api/custody`, **chemin absent du contrat** : remplacé par une table couvrant les **49 chemins** de
  `contracts/openapi.json`, avec contrôle de recouvrement exact.
- **Étape 2** — permission `INTERNET` au manifeste `main` (C4/C63), `allowBackup="false"` (C6),
  signature release détachée de la clé de debug (C73, `infra/INSTALL.md §F`). Trois garde-fous de test.
- **Étape 3** — schéma Drift **v3** : `userId` sur l'outbox et le cache, clé
  `userId::familyId::endpoint`, lectures filtrées par compte (C2/C9, C3/C8) ; `LocalDataPurger` purge
  à la déconnexion volontaire / après reset / après suppression de compte (C5), mais **pas** sur
  déconnexion forcée — sinon on perdrait du travail hors-ligne légitime ; `currentUserIdProvider`
  invalide les providers de compte à la bascule (C22) ; `verifyEmail` purge les jetons (C25).
- **Étape 4** — `restoreSession()` distingue « jeton refusé » de « serveur injoignable » et repart du
  dernier profil connu : démarrer hors-ligne ne déconnecte plus (C1) ; `resolveActive()` + onboarding
  listant les familles existantes ferment le piège de l'onboarding (C21) ; `main()` n'attend plus
  `GET /api/me`, nouvel état `AuthRestoring` et écran d'attente (C24).
- **Étape 5** — reprise des entrées `inFlight` orphelines (C7) ; statut `rejected` enfin branché sur
  l'UI avec relance/abandon (C10/C64) ; `flush()` sérialisé (C12) ; `IdempotencyScope` pour partager la
  clé entre tentative en ligne et rejeu (C13) ; `purgeSynced()` appelée par `flush()` (C16/C65).
  **Restent C14** (drapeau `available` jeté par les dépôts) **et C11** (effet optimiste).
- **Étape 11 (partiel)** — `dart analyze --fatal-infos --fatal-warnings` en CI (C66) : sans ce drapeau
  aucune règle de `analysis_options.yaml` n'était appliquée. Le code était déjà propre à ce niveau.

**22 nouveaux tests** ciblant chaque régression. Portes : analyse 0, format 0, **262 tests verts**
(180 au départ), couverture **75,3 %**, client OpenAPI sans drift. Aucun changement d'API, d'OpenAPI,
de migration backend ni de registre RGPD.

### 2026-08-27 — Revue de code de l'application mobile Flutter : revue conduite, plan établi

**Périmètre.** Totalité du code mobile écrit à la main : 13 251 lignes de Dart (`mobile/lib/**`, hors
`lib/api/generated/` — généré depuis l'OpenAPI, non recevable comme constat), 4 005 lignes de tests,
catalogue ARB (268 clés), `pubspec.yaml`, `analysis_options.yaml`, `tool/check_coverage.py`,
configuration Android/iOS (dont Fastlane), job CI `mobile`. Croisé avec `contracts/openapi.json` et,
pour chaque comportement dépendant du serveur, le code PHP de `backend/src/`.

**Méthode.** Workflow multi-agents : 9 axes lus **intégralement** en parallèle (sécurité/auth/stockage
· offline riche outbox+cache · réseau/intercepteurs/dépôts · état Riverpod/routage/cycle de vie async
· garde · agenda + overlay familles liées · écrans métier restants · design system §8/i18n/a11y ·
qualité des tests et conformité projet), puis **vérification adversariale** par lots de 4 constats,
chaque vérificateur mandaté pour **réfuter** (« dans le doute, réfute ») et pour **réévaluer la
gravité**. 29 agents, 857 appels d'outils, 3,07 M tokens, 16 min.

**Résultat : 81 constats explorés, 73 après dédoublonnage, 68 confirmés** (1 P0, 14 P1, 40 P2, 13 P3),
**5 réfutés**. Plan ordonné en 11 étapes : `specs/revue-mobile-flutter-2026-08.md`. Détail intégral
(preuve, scénario de panne, correction proposée, verdict et rectifications du vérificateur) :
`specs/revue-mobile-flutter-2026-08-annexes.md`.

**Constat structurant — l'app mobile ne fonctionne aujourd'hui ni en ligne ni en release.** Trois
défauts indépendants, chacun suffisant :

- **P0 `C17`** — `ApiRoutes.isFamilyScoped()` (`api_routes.dart:14`) classe les chemins par
  `contains` : `path.contains('/api/families')` dé-scope donc **toutes** les ressources métier, qui
  vivent précisément sous `/api/families/{familyId}/…` (members, children, events, exchanges,
  custody/*, holidays, links, invitations, overlay-preferences). `X-Family-Id` n'est jamais posé, et
  `FamilyScope::resolve()` (`backend/src/Security/FamilyScope.php:59-62`) répond **400
  `/errors/family-scope-required`**. Aucun dépôt ne compense (tous documentent « posé par
  l'intercepteur »). Corollaire `C18` : `/api/me` est une **sous-chaîne** de `/api/memberships`, donc
  modifier un droit ou retirer un membre part aussi sans scope.
- **P1 `C4`/`C63`** — la permission `INTERNET` n'est déclarée que dans les manifestes `debug` et
  `profile` (valeurs par défaut du template Flutter) : un APK/AAB **release** n'émet aucune requête.
  Contrôlé aussi côté fusion de manifeste — aucun plugin ne l'apporte.
- **P1 `C1`** — `restoreSession()` capture `ApiException`, qui englobe les erreurs **réseau**, et
  purge les jetons : démarrer hors-ligne **déconnecte** l'utilisateur et lui ferme l'accès au cache
  du Lot 8, annulant l'offline riche au cold start.

Les deux premiers ont été **re-vérifiés à la main, hors chaîne d'agents**, avant rédaction (lecture
des trois manifestes, des chemins réellement émis par le client généré, et de `FamilyScope.php`).

**Cause structurelle.** Il n'existe **aucun test de bout en bout mobile contre un backend réel** :
les 180 tests montent des écrans sur dépôts mockés ou `HttpClientAdapter` scripté. Le seul test du
scope famille (`test/core/network/interceptors_test.dart:31`) interroge `/api/custody`, **chemin
absent du contrat** — d'où l'aveuglement complet. S'y ajoutent **deux tests verts couvrant du code
mort** (`retry()` et `purgeSynced()` n'ont aucun appelant de production : le statut `rejected` de
l'outbox n'est branché sur aucune UI et la base locale n'est jamais purgée), une CI qui **n'applique
aucun lint** (`dart analyze` sans `--fatal-infos`, donc `analysis_options.yaml` est décoratif), et un
**dénominateur de couverture faux** (un fichier jamais importé par un test est absent de `lcov`, donc
la couverture réelle est inférieure aux 75,8 % affichés).

**Familles de défauts au-delà du structurant** : aucune donnée locale n'est purgée au changement de
compte (outbox rejouée sous l'identité suivante, cache Drift cloisonné famille seulement,
préférences de notification servies au compte suivant, `allowBackup` Android actif) ; machine d'état
de l'outbox incomplète (entrée `inFlight` orpheline jamais reprise, `Idempotency-Key` régénérée à
l'enfilement → doublon après timeout, `flush()` sans verrou) ; agenda borné au mois courant avec
dates calculées en UTC ; écran Garde sans contrôle du droit `custody:edit`, navigation de mois inerte,
et §8.1 non respecté (le nom du parent en clair n'est exposé ni visuellement ni aux lecteurs d'écran,
aucun `Semantics` dans toute l'app) ; `intl`/`DateFormat` jamais utilisé (dates ISO brutes affichées,
mois en dur) et une quarantaine de libellés ARB écrits **sans diacritiques**.

**Écartés (5)** : connectivité prétendument non initialisée (faux pour `connectivity_plus` 7.1.1) ;
divergence PHP/Dart sur les espaces Unicode (réfutée en exécutant PHP : `\s` avec le modificateur `u`
active `PCRE2_UCP`) ; récurrence agenda et outbox notes/messages (limitations explicitement assumées
et documentées) ; viewport des tests widget (aucun défaut observable démontré).

**Aucune modification de code à ce stade.** Portes inchangées : `dart analyze` 0 issue, **180 tests
verts**, couverture **75,8 %**. ⚠️ Ce chantier nuance fortement le « Lot 8 TERMINÉ / v1 complète »
**côté mobile**.

### 2026-08-27 — Revue web (API + front) avec tests réels navigateur : 22 constats

- **Livrable** : `specs/revue-web-2026-08.md`. **Revue seule — aucun code corrigé.**
- **Méthode** : parcours complets dans Chrome (extension) sur la stack locale (`symfony serve` +
  PostgreSQL + Mailpit + hub Mercure), jeu d'essai créé **par l'interface** (compte, famille séparée,
  enfant + note, invitation et inscription du 2ᵉ parent, rythme « une semaine sur deux », série
  d'événements), puis **reproduction de chaque constat en HTTP/SQL**. Deux sessions simultanées dans
  le même navigateur en exploitant le scope des cookies par hôte (`127.0.0.1` = parent A,
  `localhost` = parent B). Sonde d'autorisation : un beau-parent `agenda:view`/`exchanges:view`, sans
  `custody` ni `children_notes`.
- **P0 (1)** — **C1** : `POST /logout` efface les cookies JWT mais n'invalide pas la session ; le
  pare-feu `main` n'étant pas `stateless`, le token vit en session PHP. Avec le seul `PHPSESSID`
  survivant : `/children`, `/settings`, `/garde`, `/agenda`, `/echanges` → **200 avec le contenu**
  (prénom de l'enfant, école, texte de la note) tandis que `/api/me` → 401. Corollaires : déconnexion
  impossible, `/login` renvoyant à l'accueil, donc **acceptation d'invitation impossible** depuis un
  navigateur déjà connecté ; et « session zombie » où chaque mutation part en 401 → `/login?expired=1`
  → accueil, sans message.
- **P1 (4)** — **C2** temps réel web **inopérant partout** : UX Turbo n'active `withCredentials` que si
  la balise porte l'attribut `private` (`mercure_stream_source_element.js:6`), absent des 4
  `<turbo-stream-source>`, alors que les 4 publishers publient en `private: true` → aucune mise à jour
  n'arrive jamais (garde, agenda, échanges, notes). **C3** `contracts/openapi.json` : **70/70**
  opérations sans aucun paramètre de requête (`from`/`to`, `scope`, `recurrenceDate`, `overlay`), alors
  qu'il est la source du client Dart — le contournement `dio` brut de l'overlay en était déjà le
  symptôme. **C4** le service worker met en cache les écrans privés (`cpp-pages-*` contenait le texte
  d'une note) et les sert après déconnexion ; cache jamais purgé au logout, cloisonné par famille mais
  pas par utilisateur. **C5** `PATCH ?scope=series` laisse inchangée l'occurrence de scission si elle
  porte déjà un override (testé : 17/09 reste « Judo (gala) », les suivantes changent).
- **P2 (9)** — 500 au lieu de 422 avec fuite du schéma SQL sur deux champs non bornés
  (`Exchange.title` > 200, `locale` > 16) ; `/garde` affiche le libellé de rythme et l'heure d'échange
  à un membre `custody=none` (l'API renvoie 403 sur le même domaine) ; `"Droit {right} requis."`
  (placeholder ICU jamais interpolé) sur **tout** refus d'autorisation ; `recurrenceDate` n'accepte que
  `Y-m-d` et refuse l'instant que l'API renvoie elle-même, avec un message trompeur ; clé
  d'idempotence scopée famille et non utilisateur (B reçoit la ressource de A en 201, sa création est
  perdue) ; messages de validation bruts préfixés du nom technique et dupliqués (`/register`,
  `/verify-email`, `/onboarding`) ; formulaire « Rythme de garde » avec Parent A et Parent B
  pré-remplis identiques → échec silencieux ; heures interprétées dans le fuseau du navigateur (la
  valeur Stimulus `timezone` est fournie et jamais lue) ; temps réel inexerçable en dev.
- **P3 (8)** — cookie Mercure `custody` délivré sans le droit (topic sans contenu, portée limitée) ;
  JWT d'abonnement **sans `exp`** (capacité perpétuelle, non révocable) ; ancres `#sec-exceptions` /
  `#sec-holidays` mortes dans `/settings` ; partie `text/plain` des e-mails sans aucun lien d'action et
  entités non décodées ; « statistiques du mois » calculées sur les seuls jours matérialisés (66,7 %
  affiché sur 6 jours de 31) ; verrou optimiste inutilisable (`version` jamais exposé en lecture) ;
  pluriel « personne(s) » non ICU ; `POST /logout` sans CSRF.
- **Vérifiés conformes** : matrice d'autorisation de l'API (403 sur écriture sans `edit`, sur notes
  sans droit, sur famille non membre ; 409 « dernier administrateur ») ; chiffrement au repos
  (`full_name`, `notes.text`, `messages.text`, `invitations.email` en `enc:v1:`) ; export RGPD (ZIP
  versionné, lien signé **et** authentification exigée, 401 si hash altéré) ; anti-énumération ; jeton
  de vérification à usage unique ; pas d'open redirect sur `next` ; moteur de garde (alternance,
  bascule au jour d'échange, marqueur A/B, stats justes sur un mois complet) ; robustesse aux
  paramètres d'URL invalides.
- **Hypothèses écartées après test** (issues de la revue de code automatisée) : e-mails « en clair »
  dans `messenger_messages` (le corps ne porte qu'un titre traduit, aucun champ 🔒) ; absence de
  comparaison du payload d'idempotence (elle existe : 409) ; « décalage d'un jour » de l'agenda (non
  reproduit ; le vrai défaut est le fuseau, C14) ; toast « Nouvelle version disponible » au premier
  chargement (reliquat d'un SW antérieur).
- **Non couvert** : les tests visuels se sont arrêtés (extension Chrome déconnectée) avant l'écran
  Échanges, la PWA hors ligne, le responsive/clavier et les familles liées.
- **Arbitrage PO en attente** : `children.first_name`, `school_label` et `info` sont stockés en clair —
  conforme au cdc §5.2 (non marqués 🔒), mais contraire à l'objectif `CLAUDE.md` « un dump SQL brut ne
  doit révéler ni identités ni contenus » (un dump donne `Léa | CM2 - École Jules Ferry | …`).

### 2026-07-10 — Correctif UX (web) : parcours d'invitation « register-first » + confirmation explicite
- **Problème** : le lien d'invitation e-mail (`GET /invitations/accept?token=T`) ouvert par un invité
  **non connecté** redirigeait vers `/login`, **en perdant le token** et sans indiquer qu'il fallait
  créer un compte. L'invité·e était bloqué·e.
- **Correctif** (`HomeController::acceptInvitation` + `SecurityController::login`) :
  - **Anonyme** → nouveau template `app/join.html.twig` : formulaire de **création de compte
    contextualisé** (titre « Rejoindre {famille} », e-mail nominatif **pré-rempli en lecture seule**,
    aide « 12 caractères min. ») + lien persistant « déjà un compte ? se connecter pour rejoindre ».
    Le token est mémorisé en **session** (`HomeController::PENDING_INVITATION`) **uniquement s'il est
    valide** (sinon un lien mort réarmerait à tort la redirection post-connexion).
  - Le token **survit** à register → vérif e-mail → login (même navigateur). `SecurityController::login`
    calcule un `redirectAfter` = `app_accept_invitation` + affiche une bannière quand une invitation
    est en attente en session.
  - **Connecté** → `app/accept_invitation.html.twig` devient un **écran de confirmation explicite**
    (bouton « Rejoindre {famille} », **plus d'auto-POST silencieux**) avec état d'erreur/invalide
    propre. Le token n'est **purgé** qu'au **succès confirmé**, via la nouvelle route
    `app_invitation_accepted` (`GET /invitations/accepted`) → purge session → `app_settings`. Un échec
    (mauvaise adresse, réseau) laisse donc une **reprise** possible.
- **i18n / « vérifier les traductions création de compte »** : constat = l'UI web est **100 % FR
  codée en dur** (divergence **assumée et documentée au Lot 5** ; `|trans` côté Twig rendait la clé
  brute en test → i18n ICU portée par API + mobile + e-mails). Copie FR de l'écran register relue
  (accents/clarté OK). **Aucune migration i18n** (décision verrouillée, hors demande).
- **Revue adversariale** (workflow 7 dimensions → vérification skeptique par constat, **19 agents**) :
  16 constats bruts, **12 confirmés → tous traités**. **P1** : token invalide écrit en session avant
  validation → stockage conditionné à `preview.valid`. **P2** : acceptation silencieuse (auto-POST) +
  purge prématurée du token → confirmation explicite + purge au retour de succès. **P2** : dead-end
  « compte déjà existant » → lien de connexion persistant hors formulaire (visible après soumission).
  **P2/P3 tests** : ajout de la couverture manquante (branche session-only authentifiée de bout en
  bout ; non-énumération **prouvée** — token erroné ne fuit ni famille ni e-mail ; invitations
  expirée/acceptée/révoquée ; défaut login sans invitation ; route de succès).
- **Portes** : backend **170 tests fonctionnels** (+10, dont 10 nouveaux sur ce flux) / PHPStan 8 : 0 /
  cs-fixer : 0 / `lint:twig` OK ; **E2E Playwright `lot1-family` 2/2** (existant adapté au clic de
  confirmation + **nouveau parcours register-first** complet via Mailpit). **Aucun changement d'API,
  OpenAPI ou mobile** (routes/templates web purs) ; **registre RGPD inchangé** (aucun champ personnel
  nouveau — l'e-mail affiché provient d'une invitation existante, réaffiché via le token secret).

### 2026-07-10 — Lot 9 : CI/CD & build iOS sans Mac (outillage infra)
- **Principe directeur (§0.1/§2.4/§6.5)** : la logique de build/signature ne vit **jamais** dans la
  config d'une CI. Elle vit dans un **`Fastfile` unique** (`mobile/ios/fastlane/Fastfile`). GitHub
  Actions et Codemagic ne sont que deux **déclencheurs** appelant les mêmes lanes ; changer de CI =
  changer un fichier de déclenchement, jamais la logique métier ni le `Matchfile`.
- **Fastlane** (`mobile/ios/`) : `Fastfile` (lanes `build` = `.ipa` App Store signé readonly ;
  `release` = build + `upload_to_testflight` interne, jamais auto ; `certificates` = génération
  MANUELLE readonly:false, mainteneur habilité), `Matchfile` (storage git, type appstore, URL/passphrase/
  auth via env), `Appfile` (bundle id + team_id via env, **pas** d'Apple ID perso — auth ASC par clé
  API), `Gemfile` (fastlane + cocoapods), `ExportOptions.plist` (référence : app-store, signature
  **manuelle**, profil `match AppStore net.coparentplanner.coparentplanner`). Build : `setup_ci`
  (keychain temporaire éphémère) → `match(readonly:true)` → `update_code_signing_settings` (manuel) →
  `flutter build ios --no-codesign` → `build_app` (gym, teamID depuis secret, export vers
  `mobile/build/ios/ipa`). Clé API ASC mémoïsée (`is_key_content_base64:true`).
- **GitHub Actions** (`.github/workflows/build-ios.yml`, **principal**, `macos-latest`) : trigger
  `workflow_dispatch` (choix lane `build`/`release`) **ou** tag `v*` (→ `release`). Job **`mobile-tests`
  (Linux)** en préalable (§3.4 : `flutter test` + `dart analyze` + drift OpenAPI) → `build-ios`
  `needs: mobile-tests`. Étapes : vérif secrets (échec listant les manquants), dérivation
  `MATCH_GIT_BASIC_AUTHORIZATION` depuis `MATCH_GIT_TOKEN`, setup Flutter/Ruby(bundler-cache)/CocoaPods,
  **appel de la lane partagée** (seul point touchant la logique de build), upload artefact
  `ios-ipa-<ref>-<sha>` (traçabilité §6.7, `if-no-files-found: error`). `permissions: contents:read`.
- **Codemagic** (`codemagic.yaml`, **secours**) : workflows `ios-build` + `ios-release`, `triggering.events: []`
  (**manuel uniquement**), groupe de secrets `ios_signing`, Flutter figé `3.38.9`, mêmes étapes (ancres
  YAML `definitions` pour éviter la duplication), **même lane Fastlane**, artefacts `mobile/build/ios/ipa/*.ipa`.
- **Secrets (§4)** : mêmes noms des deux côtés — `MATCH_GIT_URL`/`MATCH_PASSWORD`/`MATCH_GIT_TOKEN`,
  `ASC_KEY_ID`/`ASC_ISSUER_ID`/`ASC_KEY_CONTENT` (`.p8` base64), `APPLE_TEAM_ID`. Aucun secret en clair
  au dépôt ni dans les logs (masqués par la CI, token converti en basic-auth). **Rotation synchronisée**
  documentée. Filet `.gitignore` fastlane (`*.p12/*.cer/*.mobileprovision/*.p8`).
- **Docs** : `infra/INSTALL.md §E` — bandeau « 🚧 À VENIR » **retiré**, aligné sur les fichiers réels
  (formats `ASC_KEY_CONTENT`/`MATCH_GIT_TOKEN`, lane `certificates`, gating `mobile-tests`, rotation) ;
  `CLAUDE.md` (§ Outillage) — commandes `bundle exec fastlane ios build|release|certificates`.
- **Revue adversariale** (workflow 7 dimensions → vérification skeptique par constat, 23 agents) :
  16 constats bruts, **5 réfutés** (tag `v*`→release conforme §3.1 ; `APP_IDENTIFIER` défaut Ruby ;
  Ruby non figé Codemagic ; `Generated.xcconfig` généré par `pub get` ; version Flutter en plage dans
  INSTALL non contradictoire), **11 confirmés/plausibles → tous corrigés** : **P1** `pod install`
  prématuré (aucun `Podfile` commité, généré par `flutter build` → étape retirée des 2 CI, redondante
  avec le Fastfile) ; **P2** filet `.gitignore` des identités confiné à `fastlane/` → règles
  `*.p8`/`*.p12`/`*.cer`/`*.mobileprovision` remontées au `.gitignore` **racine** + `.p8` référencée
  hors dépôt ; **P2** Codemagic ne répliquait pas la porte `flutter test`/`dart analyze` (§3.4 exige
  les 2 pipelines) → ancre `flutter_tests` ajoutée aux 2 workflows ; **P3** `output_name` avec
  extension (double `.ipa`) → sans extension ; `changelog` inopérant sous `skip_waiting…` → retiré ;
  `FLUTTER_VERSION` redondant Codemagic → retiré (clé `flutter:` fait foi) ; chemin artefact doc
  Codemagic `build/…`→`mobile/build/…` ; gems bornés (`fastlane ~> 2.226`, `cocoapods ~> 1.16`) +
  versions documentées (Ruby 3.3) dans INSTALL §E.5.
- **Portes** : YAML `build-ios.yml` + `codemagic.yaml` **re-validés** après correctifs (parse OK,
  gate non-régression présent dans les 2 workflows Codemagic, plus d'étape `pod install`),
  `ExportOptions.plist` **XML valide**, CI existante `ci.yml` **inchangée** (job additif). **Modèle de
  données / API / registre RGPD : non applicable** (§5, lot infra).
- **Limite assumée (hors périmètre §0.3)** : les 5 cases DoD « run réel » (produire un `.ipa` sur
  chaque CI, upload TestFlight, non-régression sur runner) exigent des **credentials Apple réels + un
  runner macOS** — indisponibles depuis ce dépôt. L'outillage est livré, validé statiquement et prêt ;
  l'exécution de bout en bout est une action de mainteneur une fois les prérequis §E.1 fournis.

### 2026-07-10 — Lot 8 (Étape F) : finitions + clôture DoD
- **UI mobile RGPD** (`lib/features/settings`) : `RgpdRepository` (export POST/GET, `DELETE /me`) +
  écran `PrivacyScreen` (Paramètres › Confidentialité) : demande d'export → statut → **lien signé
  temporaire** ; suppression de compte (dialogue de confirmation → anonymisation → déconnexion locale ;
  **refus dernier admin 409** affiché). Client `meExport` ajouté à `ApiClients`. i18n `privacy*`.
- **Cache de lecture étendu** : enfants (`listChildren`) et échanges (`list`) passent par `ReadCache`
  (repli hors-ligne cloisonné famille), en plus de l'agenda. Patron uniforme (`toJson`/`fromJson` du
  modèle généré).
- **Tests** : `privacy_screen_test` (export → lien ; suppression → refus dernier admin). **157 tests
  mobiles** verts, couverture **75,5 %**, `dart analyze` 0, format propre, client généré canonique.
- **DoD Lot 8 — vérifiée** :
  - Tests : backend **280** (unit + fonctionnels : anonymiseur/purge/export/idempotence/chiffrement) ✓ ;
    **E2E Playwright 18/18** (dont installabilité PWA + offline RO + blocage mutation) ✓ ;
    mobile **157** (outbox, cache, bannière, RGPD) ✓.
  - Test de cohérence du registre **vert** ; **test de chiffrement au repos** (dump SQL = ciphertext,
    5 champs 🔒) vert.
  - Migrations fournies (`users.technical_admin`, `idempotency_keys`) + Drift v2 ; OpenAPI exporté à jour,
    client Dart régénéré **sans drift**.
  - i18n ICU (backend + mobile ; manifest/UI web en FR hardcodé, divergence assumée Lot 5) ; registre
    `registre-donnees.md` à jour ; **INSTALL.md** à jour (env RGPD, exports, step-up) ; PHPStan 8 / cs-fixer
    / `dart analyze` propres ; design §8 respecté (palette/typos PWA, badges/bannière mobile).
  - Invariants : dernier admin protégé (409), champs 🔒 chiffrés + anonymisation irréversible, offline web
    dégradé (aucune outbox web), scope famille (caches cloisonnés), pas de données de santé.
- **Reste v1 (finitions non bloquantes, hors périmètre DoD)** : câblage outbox-écriture des autres
  écrans mobiles (garde/échanges) sur le patron agenda ; auto-héberger d'éventuelles pièces jointes
  d'export (avatars) ; store objet UE réel en prod (interface `ExportStorage` prête).

### 2026-07-10 — Lot 8 (Étape E) : E2E Playwright PWA + suite complète
- `tests/lot8-pwa.spec.ts` : (1) manifest servi/valide (`standalone`, icônes) + SW servi à la racine
  (`Service-Worker-Allowed: /`) + enregistrement effectif dans le navigateur ; (2) hors-ligne —
  écran servi depuis le cache du SW (titre applicatif, pas d'erreur brute) + bannière « Hors-ligne »,
  **mutation POST bloquée** (503 synthétique, aucune file), reconnexion → bannière masquée.
- **Bugs attrapés par l'E2E** : (a) le contrôleur `pwa` rechargeait la page à la **prise de contrôle
  initiale** du SW (`clients.claim`) → interrompait le formulaire d'inscription ; corrigé (reload gaté
  aux **mises à jour acceptées** uniquement). (b) `.pwa-banner { display:flex }` **écrasait** l'attribut
  `hidden` (bannière vide visible sur toutes les pages) → règle `.pwa-banner[hidden]{display:none}`.
- **Suite E2E complète : 18/18 verte** — aucune régression (le SW s'enregistre partout de façon
  transparente : pass-through en ligne, network-first pour les navigations).

### 2026-07-10 — Lot 8 (Étape D) : offline mobile riche (outbox + cache + UI)
- **Statuts outbox** alignés §3.1 : `pending / inFlight / synced / rejected`. Résolution **autorité
  serveur** dans `OutboxService._send` : 2xx→synced ; 409/403/422/404/410→rejected (terminal, `lastError`
  qualifié) ; 5xx/réseau/timeout/401→reste pending (retry, `attempts++`). `retry()` (relance manuelle) /
  `discard()` / `purgeSynced()`.
- **Cache de lecture générique** `CacheEntries` (clé `"$familyId::$endpoint"`, **cloisonné famille**) +
  `CacheDao` + helper `ReadCache` (stale-while-revalidate : réseau→cache ; hors-ligne→cache ; erreur
  métier HTTP→propagée). Migration Drift **v2** (+ `MigrationStrategy`).
- **Agenda = écran de référence** : `listEvents` via `ReadCache` (repli hors-ligne), `createEvent`
  routé vers l'**outbox** hors-ligne (`OutboxQueuedException` → « en attente de synchro »). Patron
  extensible aux autres écrans (garde/échanges/enfants) — non encore câblés (polish).
- **Rejeu auto** activé : `OfflineBanner` (ConsumerStatefulWidget) tient `outboxServiceProvider` vivant
  (écoute connectivité) + flush initial. **Bannière hors-ligne** + **compteur « N en attente de synchro »**
  (pluriel ICU) branchés dans le shell. Providers `pendingSyncCountProvider`/`rejectedSyncCountProvider`
  (streams Drift réactifs).
- **Tests** : outbox (transitions de statut, retry, purge, FIFO), `ReadCache` (repli hors-ligne,
  cloisonnement famille, erreur métier propagée), bannière (offline/compteur/masquée). **155 tests
  mobiles** verts, couverture **75,5 %**, `dart analyze` 0, format propre, **client généré canonique**
  (drift = ajouts RGPD uniquement). i18n ARB `offline*`/`sync*`.
- **NB** : le sous-agent délégué au départ a échoué (0 action) ; chantier réalisé directement.

### 2026-07-10 — Lot 8 (Étape C) : PWA web (manifest + service worker + offline)
- **Manifest** (`GET /manifest.webmanifest`, `PwaController`) : `standalone`, thème terracotta, icônes
  192/512 + maskable, servi à la **racine du scope**.
- **Service worker** (`GET /sw.js`, Twig-rendu, `Service-Worker-Allowed: /`) : précache du shell
  (CSS/JS digérés, polices, icônes, page offline) ; `activate` purge les caches d'anciennes versions
  (clé = empreinte des assets) ; `fetch` = **network-first + repli cache pour les navigations**
  (cache **cloisonné par famille** via message du client, §2.2), cache-first pour `/assets/`,
  **blocage des mutations hors-ligne** (503 synthétique + message, **aucune file** — cdc §4.3).
- **Contrôleur Stimulus `pwa`** : enregistrement SW + gestion de mise à jour (skip-waiting/reload),
  bannière persistante « Hors-ligne » / toast « Connexion rétablie », prompt d'installation
  (`beforeinstallprompt`), message « Action impossible hors-ligne » (via postMessage du SW).
- **Polices OFL auto-hébergées** (Bricolage/Hanken TTF, réutilisées du mobile) : suppression de l'`@import`
  CDN Google (offline réellement fonctionnel), `@font-face` réécrit par AssetMapper. Icônes PNG générées.
- **Page hors-ligne** dédiée (`GET /offline`), précachée. Libellés FR hardcodés (cohérent UI web, Lot 5).
- **Portes** : WebPagesTest +2 (manifest/sw/offline + intégration shell), lint Twig OK, `asset-map:compile`
  OK (réécriture des polices). Aucun endpoint `/api` ajouté → OpenAPI inchangé.

### 2026-07-10 — Lot 8 (Étape B) : idempotence serveur générique (§3.1/§6.3) + revue
- **Middleware** `IdempotencySubscriber` (kernel.request prio 4 après firewall / kernel.response) : sur
  `POST /api/*` (hors `/api/auth`) portant `Idempotency-Key`, scope `(user, endpoint, clé)` + empreinte
  du payload (query+body). Verrou `pg_advisory_xact_lock` sérialisant la réclamation `in_progress`.
- **Store** `IdempotencyKey` (unique `(user, clé)`) + `IdempotencyStatus` ; **corps de réponse mémorisé
  CHIFFRÉ au repos** (`#[PersonalData]` encrypted, §4.8) → un dump SQL ne révèle rien. Rejeu à l'identique
  d'une mutation aboutie ; **409** sur payload divergent (§4.2). Migration `Version20260710150000` ;
  rétention `IdempotencyKeys` réactivée dans `RetentionPolicy` + purge (TTL 48 h à l'heure près).
- **Revue adversariale ciblée** (2 dimensions → vérification) : **2 constats corrigés** — **P1** : les 4xx
  transitoires (429/403/404-réplication) étaient mémorisées et rejouées → gel/perte de mutation ⇒ **seuls
  les 2xx sont mémorisés**, toute erreur libère la clé ; **P1/P2** : une entrée `in_progress` orpheline
  (worker mort) bloquait la clé jusqu'au TTL ⇒ **bail de fraîcheur** (réclamation après 5 min).
- **Coexistence** : l'idempotence par colonne des Lots 4/6 (Event/Exchange/Message) reste en défense en
  profondeur ; le middleware court-circuite avant le contrôleur sur rejeu (aucun double effet).
- **Portes** : backend tests idempotence +5 (rejeu, scope par utilisateur, incohérence payload 409,
  clé non brûlée par une 4xx), PHPStan 0, cs-fixer 0. OpenAPI inchangé (comportement d'en-tête).

### 2026-07-10 — Lot 8 (Étape A) : backend RGPD Manager complet + revue de sécurité
- **Décisions** (validées) : rétention en **config déclarative** (`RetentionPolicy`, pas de table) ; export
  sur **filesystem local + route signée HMAC** derrière `ExportStorage` (prod → objet UE) ; auth renforcée
  par **step-up** (ré-authentification → jeton court réutilisable dans sa fenêtre).
- **Registre & rapports** : `PersonalDataRegistry` exposé via `GET /admin/rgpd/register` ; `ComplianceReporter`
  (`/admin/rgpd/compliance-report` : rétentions, écarts = champs chiffrés sans entrée, hébergement UE) ;
  journal `GET /admin/rgpd/operations` (filtré/paginé) via `RgpdOperationRepository`.
- **Anonymiseur** (`DELETE /me` + purge) : neutralisation irréversible (`fullName`/`phone`→null, e-mail
  pseudonymisé, hash écrasé), fils **préservés** (retrait des memberships → `SET NULL` auteur), **dernier
  admin protégé** (409), sessions révoquées, **invitations du sujet scrubées** (e-mail chiffré réversible),
  idempotent.
- **Purge planifiée** (`POST /admin/rgpd/purge?dryRun=`, Scheduler /jour) : dry-run par défaut (aucune
  écriture), live idempotent, **isolation d'erreur par compte**, exclusion dernier admin/admin technique,
  bornes en jours civils Europe/Paris **rendues en UTC** ; exports purgés à l'heure près (TTL).
- **Export** (`POST /me/export` 202 → worker async idempotent **réclamation atomique** → `GET /me/export/{id}`
  + **lien signé temporaire** → téléchargement `no-store`, scopé sujet, tiers 403, rate-limité).
- **Auth admin** : `User.technicalAdmin` → `ROLE_ADMIN` (dérivé de l'entité, jamais dans le JWT),
  `access_control ^/api/admin`, `AdminAccess` (step-up requis), `POST /admin/step-up` (rate-limité anti
  brute-force). Migration `Version20260710120000` (`users.technical_admin`).
- **AuditLog** : 13 actions RGPD/admin, sans clair sensible en `metadata` (avertissement ancré) ;
  test append-only. **Chiffrement au repos** : test qui prouve par lecture SQL brute que les 5 champs 🔒
  sont du ciphertext.
- **Revue de sécurité adversariale** (5 dimensions → vérification réfutatrice, 15 agents) : **8 confirmés
  corrigés** — P2 (invitations non scrubées, step-up sans rate-limit, purge sans isolation d'erreur),
  P3 (download sans `no-store`, idempotence export concurrente, sur-rétention exports, décalage fuseau
  borne/ancre, `metadata` json hors garde-fou → différé documenté). **2 réfutés** (admin `Suspended`
  inatteignable ; FK `SET NULL` append-only théorique).
- **Portes** : backend **273 tests / 2304 assertions**, PHPStan niv.8 (0), cs-fixer (0), `lint:container`,
  schéma en sync ; OpenAPI exporté (7 chemins RGPD) + client Dart régénéré (mobile **142 tests**, analyze 0).
  Registre + INSTALL.md à jour. **Reste Lot 8** : idempotence serveur générique (§6.3), PWA web, offline
  mobile riche, E2E Playwright.

### 2026-07-09 — Lot 7 : Notifications e-mail — préférences + pipeline + déclencheurs + rappels + UI
- **Préférences (US-SET-1)** : `GET/PUT /api/me/notification-prefs` (scope utilisateur) — toggles e-mail
  par catégorie v1 (`custody`/`agenda`/`exchanges`/`invitation` ; `expenses`/`push` masqués v2), quiet-hours
  `HH:MM` (validées : format, bornes complètes, plage <23 h), locale. `NotificationPref` finalisée +
  repo (opt-out par défaut §3.6) ; quiet-hours sur `User` (migration `Version20260708215230`).
- **Pipeline async (§3.1)** : `NotificationEmitter` (post-commit, **best-effort** §4.6) → `RecipientResolver`
  (memberships actifs filtrés par Voter du domaine, sécurité prime, hors auteur) → filtrage préférence →
  `SendNotification` (Messenger `async`, retry). `SendNotificationHandler` **idempotent** (`NotificationDispatch`
  clé unique), **quiet-hours** (report `DelayStamp`, plage circulaire/DST), **locale** (§3.5), rendu
  `emails/notification.html.twig` localisé, audit `notification.sent` **sans clair 🔒**. Minimisation :
  lien vers l'app, jamais le texte d'un message (`Message.text` 🔒 jamais embarqué).
- **Déclencheurs** (émission post-commit) : échanges (message, ouverture, décision tranchée, clôture),
  agenda (création/modif clé-par-version/suppression), garde (exception créée/supprimée, régénération du
  modèle → une seule notif « planning modifié »). Migration `NotificationDispatch` `Version20260708220349`.
- **Rappels d'échéance (US-NOTIF-6, §3.9)** : `SendDeadlineReminders` (Scheduler /15 min) → décisions
  ouvertes à échéance : « échéance demain » (<24 h) puis « en retard », dédup idempotente ; tranchée → rien.
- **UI web** : Paramètres › Notifications (sous-nav, toggles switch iOS, quiet-hours) via Stimulus
  `notif-prefs`. **UI mobile** (sous-agent) : écran Notifications (Switch/quiet-hours) + entrée Réglages.
- **Registre RGPD** : `NotificationPref`/quiet-hours (préférences) documentés (non chiffrés, non sensibles).
  i18n `notification.*`/`email.notif.*` ICU. Route Messenger `SendNotification → async`.
- **Revue ciblée** : la régression e2e (transport `sync` exécutant l'envoi dans la requête custody) a
  révélé le besoin du best-effort (§4.6) ; tests dédiés qui exécutent le handler + rendent le template →
  chaîne notif validée en isolation. Correctif fragilité e2e (date d'exception codée en dur → dynamique).
- **Portes** : backend **259 tests / 2149 assertions**, PHPStan niv.8 (0), cs-fixer (0), schéma en sync ;
  **E2E Playwright 15/15** ; mobile **142 tests**, couverture **75,1 %**, `dart analyze`/`format` propres,
  client généré intact. OpenAPI exporté (`notification-prefs`) + client Dart régénéré. INSTALL.md à jour.
- **Assumés documentés** : invitation garde son handler dédié (non re-routé) ; coalescence fine des rafales
  et rappels d'agenda récurrents = hors périmètre livré (anti-spam de masse assuré à l'émission).

### 2026-07-05 — Lot 6 : Échanges (temps réel) — backend + contrat + web + mobile + E2E
- **Modèle** : `Exchange` (discussion/décision, statut open/decided, échéance date, auteur/enfant
  `SET NULL`, `decidedOption`, idempotence, verrou optimiste), `ExchangeOption` (≥2, position unique),
  `Message` (`text` chiffré 🔒 AES-256-GCM, `SET NULL`), `OptionVote` (unicité `(exchange,membership)`).
  Migration `Version20260705145717` ; schéma en sync.
- **Endpoints** (API Platform) : `GET/POST /families/{id}/exchanges?status=`, `GET/PATCH /exchanges/{id}`,
  `POST /exchanges/{id}/decide`, `POST /exchanges/{exchangeId}/messages`. Voter `exchanges`, scope
  `X-Family-Id`, RFC 7807, `Idempotency-Key` (advisory lock).
- **Moteur décision** (`DecisionEngine`) : électorat = actifs `exchanges=edit` ; bascule par consensus +
  **majorité stricte** (égalité → reste ouvert) ; forçage/clôture explicite (PATCH `decidedOptionId`) ;
  `decide` sous **verrou pessimiste FOR UPDATE + refresh** (2ᵉ concurrent → 409). `OverdueChecker` dérivé
  (fin de journée fuseau famille, DST). Badge = `COUNT(status=open)`.
- **Temps réel** : `ExchangePublisher` Mercure **post-commit best-effort** (topics liste + détail).
  Choix : Turbo Stream `refresh` (morphing) — **aucun clair de message dans le payload Mercure** ; les
  clients autorisés re-fetchent via l'API (plus conservateur que la projection HTML de la spec §3.7).
  Claims Mercure `exchanges` (liste + template détail) filtrés `exchanges≥view`.
- **UI web** : `/echanges` maître-détail (`ExchangeController` + `echanges.html.twig` + Stimulus
  `exchanges`), badge nav via `ExchangeBadgeExtension`, `turbo-stream-source` + cookie Mercure.
- **UI mobile** (sous-agent) : `lib/features/exchanges` (repo + providers + écran liste/détail/création),
  carte « Échanges » + **badge** sur l'accueil. Contraintes assumées : filtrage/tri **client** (`?status`
  non exposé par le client généré), **SSE différé** (pull-to-refresh, cohérent Lots 3/4), gating `edit`
  délégué au serveur. i18n ARB `exchange*` (pluriels ICU).
- **RGPD** : `Message.text` 🔒 au registre + `#[PersonalData]` (test de cohérence vert). Audit
  `ExchangeOpened/Decided/Closed`. Aucun champ santé.
- **Revue ciblée** (concurrence decide, idempotence, anti-fuite Mercure, overdue/décidé, scope 404,
  auteur anonymisé) : aucun correctif requis.
- **Portes** : backend **241 tests / 2009 assertions**, PHPStan niv.8 (0), cs-fixer (0), lint Twig (22) ;
  **E2E Playwright 14/14** (discussion+message, décision bascule électorat=1, marqueur « en retard ») —
  temps réel hors stack E2E (Mercure absent, cf. Lots 4/5), couvert backend ; mobile **140 tests**,
  couverture **75,2 %**, `dart analyze`/`format` propres, client généré intact. OpenAPI exporté.
  Aucune dépendance ajoutée (INSTALL.md inchangé).

### 2026-07-05 — Revue graphique : application des corrections de conformité (web + mobile)
- Source : `docs/revue-graphique-maquettes.md` (113 écarts confirmés, 0 P0). Appliqués par lots A→I.
- **Composants partagés créés** : web `.avatar` (7 tailles, initiale) dans `app.css` ; mobile
  `lib/core/widgets/initial_avatar.dart` (`InitialAvatar`) + `large_title_header.dart`
  (`LargeTitleHeader`, grand titre iOS displaySmall 30px remplaçant les AppBar 22px).
- **Web** (`backend/assets/styles/app.css` + templates Twig) : tokens (eyebrow, `.main` surface,
  `.auth__card`, h1) ; Accueil (grille 1.4fr/1fr, cartes « À venir » + bloc date) ; Garde (layout
  2 col, stats tiles A/B colorées, cellules carrées, nav mois carrée, périodes spéciales, légende
  noms réels, sous-titre) ; Agenda (barre latérale catégorie, chips teintés, overlay carte +
  interrupteur iOS `.switch`, CTA compact `<details>`, colonne heure Bricolage) ; Enfants (détail
  2 col, héros, cartes notes, section Informations, avatars) ; Paramètres (sous-nav 248px, « Mon
  compte », membres cartes + badges + édition repliée, panneau invitation teinté, CTA `.btn--ink`) ;
  Shell sidebar (switcher sombre déplacé depuis les 5 en-têtes, icônes nav SVG, vignette marque,
  eyebrow « Navigation », bloc profil + déconnexion).
- **Mobile** (sous-agent) : Accueil/Garde/Agenda/Enfants/Paramètres/onglets — tous IDs mob-* traités
  (grand titre, cartes, avatars, filtres, nav mois présentationnelle, exception pointillée, overlay
  anneau, FAB encre, cartes radio rôle). Onglets = Accueil·Garde·Agenda·Enfants (Réglages via
  engrenage d'accueil) ; branche Garde toujours présente (indexedStack stable). ARB étendu
  (`tabCustody`, `homeAllAgenda`, `custodyScreenTitle`, `agendaFilterAll`, `agendaDayEvents`…).
- **Différés justifiés (3 P2)** : WP-07/WP-08 (selects droits/type famille → cartes radio : le
  contrôleur Stimulus `settings` lit ces `<select>` et l'E2E « ajuster droits » en dépend) ;
  U1-06 mobile (nom du responsable sur l'accueil : imposerait un appel réseau dans les tests
  d'accueil aux providers non surchargés — l'heure est affichée).
- **Portes** : backend **218 tests / 1772 assertions**, PHPStan niv.8 (0), cs-fixer (0), lint Twig
  (21) ; **E2E Playwright 14/14** (5 specs + 2 assertions WebPagesTest adaptées aux changements
  intentionnels : CTA repliés, overlay carte, stats noms réels, titre « Planning de garde ») ;
  mobile `dart analyze` (0), `dart format` (0), **flutter test 124**, couverture **78,0 %**, client
  généré intact. Aucune dépendance ajoutée (INSTALL.md inchangé). Divergences assumées préservées
  (dates dynamiques, pas de champs santé, dépenses v2 masquées, i18n).

### 2026-07-02 — Lot 5 (overlay) : Étape E — E2E Playwright + clôture du lot
- `lot5-overlay.spec.ts` : deux familles (A, B) via UI, événement chez B, liaison A↔B pilotée par API
  (`page.request` partage le cookie JWT ; header `X-Family-Id`) — B propose, A (destinataire) active —
  puis toggle overlay via l'UI. Assertions : activation → événement lié **RO** (badge « Famille liée »,
  0 formulaire/bouton d'édition dans la tuile) ; désactivation → tuile liée disparue. **1 test vert (6,4 s).**
- Piège évité (leçon Lot 4) : la case overlay déclenche un reload Stimulus → on force `checked` + dispatch
  `change` via `evaluate` (un clic natif serait détaché par le reload).
- **Lot 5 clôturé.** DoD complète (voir §0). Prochain : Lot 6 — Échanges temps réel.

### 2026-07-02 — Lot 5 (overlay) : Étape D — UI mobile
- `OverlayRepository` : liens actifs + préférences (clients générés) ; événements projetés via appel dio
  **brut** (`?overlay=` non exposé par le client retrofit généré) → modèle local `OverlayEvent` (projection
  RO, ne parse que titre/horaires/catégorie). Providers `overlayEventsProvider` (agenda),
  `overlayGardeEventsProvider`/`overlayGardeDatesProvider` (garde, spanne les multi-jours, garde-fou 90 j).
- Agenda : section toggles par lien (PUT préférence vue `agenda`) + événements liés **RO** fusionnés par
  jour (badge « Famille liée », `#9C6FB0`). Garde : toggles vue `garde` + **pastilles `#9C6FB0`** par jour
  + entrée de légende ; garde jamais modifiée. Lecture overlay **best-effort** (échec → n'impacte pas
  l'agenda/garde propres). i18n ARB `overlay*` (mobile fiable, pas de `default_locale` conflictuel).
- Nouveau client `OverlayPreferenceClient` câblé dans `ApiClients`. Tests existants agenda/garde : ajout
  d'un `emptyOverlayRepository()` en override (empêche tout appel réseau réel). Nouveau `overlay_test.dart`
  (agenda RO + bascule OFF→ON + section masquée sans lien ; garde pastille présente/absente + toggle).
- Portes : mobile **124 tests**, couverture **77,9 %**, `dart analyze` propre ; contrat inchangé (pas de
  régénération de client).

### 2026-07-02 — Lot 5 (overlay) : Étape C — UI web
- `/agenda` : toggle overlay par lien actif (PUT préférence + reload via Stimulus), événements liés RO
  (badge « Famille liée », `#9C6FB0`), fusion/tri par jour, état vide. `/garde` : pastilles d'activité
  `#9C6FB0` par jour + toggle custody (garde jamais modifiée). CSS `--linked`.
- Piège : les libellés overlay via `|trans` rendaient la clé brute en test (l'UI web du projet hardcode
  le FR partout, `trans` peu fiable côté web) → libellés hardcodés dans les Twig (cohérent), i18n conservé
  pour l'API/mobile. WebPagesTest overlay vert.
- Portes : backend **218 tests / 1772 assertions, couverture 85,6 %**, PHPStan niv.8, cs-fixer, lint Twig.

### 2026-07-01 — Lot 5 (familles liées / overlay) : Étape A — backend + contrat
- Entité `OverlayPreference` + migration ; `FamilyLinkRepository::findActiveBetween` (bidirectionnel).
- `OverlayReader` (habilitation lien actif, 422 uniforme non-énumérant, multi-liens) + projection RO
  **anti-fuite** `OverlayEventResource` (horaires/catégorie/titre only) ; `?overlay=` activé dans
  `EventsProvider` (fusion, expansion fuseau B → affichage fuseau A). Endpoints `GET/PUT /overlay-preferences`
  (scope membre, upsert LWW par advisory lock, lien actif validé). RO strict, garde jamais modifiée.
- **Revue adversariale sécurité** (5 dimensions) : 0 P0/P1/P2, 2 P3 corrigés (dédup lien par identité ;
  upsert préférence en last-write-wins). Registre RGPD (destinataire « famille liée ») + i18n `overlay.*`.
- Portes : backend **217 tests / 1761 assertions, couverture 86,0 %**, PHPStan niv.8, cs-fixer ;
  OpenAPI + client Dart régénérés (sans drift), mobile 120 tests. **Reste : UI web/mobile + E2E.**

### 2026-07-01 — Lot 4 (agenda) : Étape E — E2E Playwright + clôture du lot
- `tests/lot4-agenda.spec.ts` : création événement, série hebdo, filtre catégorie, édition, suppression,
  « À venir » Accueil. **13/13 E2E verts.** Temps réel hors stack E2E (Mercure absent) — couvert backend.
- **Bug attrapé par l'E2E** : chaîne YAML `recurrence_too_long` mal échappée (`\'` en single-quote)
  cassait le catalogue fr → e-mail d'inscription en échec (async→sync en E2E) → tous les parcours KO.
  Corrigé (double-quotes) + garde-fou `TranslationCatalogTest` (parse effectif du catalogue).
- Fragilités E2E corrigées : filtre via `toHaveCount` sur `.agenda-event` (liste absente si vide),
  édition/suppression via `dispatchEvent` (le clic natif se détache au `reload` Stimulus), locator CSS
  pour un bouton dans un `<details>` replié (hors arbre d'accessibilité).
- **Lot 4 clos.** Backend 210 tests / couverture 85,7 % ; mobile 120 tests / 78,5 % ; E2E 13/13.

### 2026-07-01 — Lot 4 (agenda) : Étape D — UI mobile
- Feature Flutter `lib/features/agenda` : repository + providers scopés, `AgendaScreen` (liste groupée
  par jour, pastilles catégorie §8), formulaire de création ponctuel (date/heure → ISO 8601 avec
  offset appareil), bloc « À venir » sur l'accueil. Client `events` ajouté à `ApiClients`.
- Contrainte assumée : création mobile limitée aux ponctuels (`recurrence` généré = `Map<String,String?>`,
  typage int/bool perdu) → séries/édition par portée = web ; offline riche = Lot 8 (§0.3).
- Portes : **120 tests mobiles**, couverture **78,5 %** (≥70 %), `dart analyze`/`format` propres,
  client généré **sans drift**. i18n ARB étendu.

### 2026-07-01 — Lot 4 (agenda) : Étape C — UI web
- Écran `/agenda` (Twig/Turbo/Stimulus) : occurrences groupées par jour, filtres catégorie (pills §8),
  création (ponctuel/série/all-day/récurrence), édition par portée (occurrence/série) + suppression,
  `turbo-stream-source` + cookie Mercure. Onglet sidebar. Bloc « À venir » sur l'Accueil.
- Piège évité : `datetime-local` → ISO 8601 **avec offset** via `Date.toISOString()` (le backend
  exige l'offset, fix de revue #6). WebPagesTest : `mockTime` abandonné (périmait le cookie JWT du
  cookie-jar BrowserKit) → dates relatives à « maintenant » réel.
- Portes : backend **209 tests / 1628 assertions, couverture 85,7 %**, PHPStan niv.8, cs-fixer, lint Twig/conteneur.

### 2026-07-01 — Lot 4 (agenda) : Étape A — backend complet
- **Cartographie préalable** des conventions Lot 3 (workflow 8 lecteurs parallèles) pour coller à l'idiome.
- **Modèle** : `Event` + `event_child` (N-N) + enums ; migration `Version20260701192550` (index uniques
  partiels via `#[ORM\UniqueConstraint(options:['where'])]` pour rester en sync — comme `uniq_invitation_pending`).
- **Moteur d'expansion pur** (testé DST/clamp/until/count/non-cumulatif) séparé de l'orchestration BD
  (`AgendaReader`) ; overrides/EXDATE rattachés au `series_id` (pas de matérialisation des occurrences virtuelles).
- **Scission de série** this-and-future idempotente (`SeriesSplitter`) ; override/EXDATE (`OccurrenceEditor`).
- **Idempotence** de création portée par une colonne `idempotency_key` + index unique partiel (durable ;
  le cache `array` de test ne survit pas au `reset()` du conteneur → décision de la mettre en base).
- **Endpoints** CRUD par portée, Voter `agenda` réutilisé, RFC 7807, Mercure post-commit + claims.
- **Revue adversariale** (7 dimensions → vérification) : 6 constats corrigés (1 P1 idempotence concurrente
  → `pg_advisory_xact_lock` ; 5 P2 : orphelins §4.11, scission freq=none, verrou optimiste TOCTOU→409,
  titre espaces, dates ISO8601 strictes). Régressions ajoutées.
- **Portes** : backend **207 tests / 1609 assertions, couverture 85,3 %**, PHPStan niv.8, cs-fixer ;
  OpenAPI exporté, client Dart régénéré (sans drift), mobile **116 tests**. **Reste : UI web/mobile + E2E.**

### 2026-07-01 — Lot 3 : moteur de garde + vacances + endpoints (backend)
- **Moteur idempotent** : 4 modèles (`alternating`/`pattern_2_2_3` motif figé/`midweek_weekends`/`custom`),
  5 genres de règles vacances (dont `eve_alternating` ancré sur l'**année civile**), pipeline
  base→vacances→exceptions avec **upsert `(family,date)`**, advisory lock, **passé figé**, priorité
  exception>holiday>base. Bug de fuseau **évité** (`CustodyDateMath::daysBetween` compare des dates
  calendaires Y-m-d, pas des instants — sinon off-by-one anchor UTC vs aujourd'hui Paris ; trouvé et
  corrigé via le test d'intégration).
- **Adaptateur vacances isolé** : Opendatasoft v2.1 (schéma vérifié §3.10, conversion UTC→Paris,
  filtrage population « élèves », cache, pagination) derrière une interface + double de test ;
  `SchoolHolidayImporter` upsert idempotent.
- **Async/Scheduler** : `RegenerateCustody`/`ImportSchoolHolidays`/`ExtendCustodyHorizon`/
  `RefreshSchoolHolidays` (routés async, idempotents) ; horizon glissant quotidien + vacances mensuel.
- **Endpoints** : pattern (GET/PUT), days, exceptions (GET/POST/DELETE), stats, holidays (GET/POST/import
  202), rule (PUT). Scope + Voter custody ; famille unie → 404 lecture / 409 mutation ; topic Mercure
  custody dans les claims (filtré `custody ≥ view`).
- **Tests** : moteur (4 modèles, 5 règles, priorité, idempotence, passé figé, suppression d'exception →
  recalcul), provider via `MockHttpClient`, API fonctionnelle (pattern/days/stats/exceptions/holidays/
  import/règle, validations 422, intact 404/409). **Backend 154 tests / 1096 assertions, couverture
  85,1 %.** OpenAPI exporté + client Dart régénéré (sans drift). **Reste : UI web/mobile + E2E + revue.**

### 2026-07-01 — Revue de code Lots 1 & 2 : 11 défauts confirmés corrigés
Revue multi-agents (8 dimensions → vérification adversariale). 11 confirmés / 12, tous corrigés :
- **P0** — FK `notes.author_membership_id` était `ON DELETE CASCADE` : retirer un membre **détruisait
  ses notes**. Passé en **nullable + `ON DELETE SET NULL`** (note préservée, auteur « Membre supprimé »),
  migration `Version20260630220008` + test de survie. (Invariant rétention §4.8.)
- **P1** — acceptation d'invitation : audit `invitation.accepted` manquant → ajouté **dans la
  transaction** (atomique avec `membership.created`) + test.
- **P2** — `Membership::effectiveLevel()` ignorait le statut → garde `isActive()` (défense en
  profondeur) + test ; verrou optimiste `Child.info` jamais armé → **implémenté** (`version` exposée,
  `expectedVersion` → 409) + test ; audit écrit hors transaction (retrait/maj membre, acceptation) →
  `AuditLogger::persist()` **dans** la transaction ; `AgeCalculator`/`NoteDateValidator` décalaient la
  date de naissance (fuseau ≠ UTC) → comparaison en date calendaire brute + test fuseau ouest.
- **P3** — e-mail en clair dans `audit_logs.metadata` (login verrouillé) → blind index ; `AuditLog`
  sans garde `PreRemove` → ajouté + test ; `SendInvitationEmail` non routé async → routé ; réglages
  famille : champs non effaçables (academy/zone/jour) → envoi `null` à l'effacement.
- Portes : backend **134 tests / 946 assertions, couverture 85,5 %**, PHPStan/cs-fixer ; mobile **110**,
  analyze propre ; **E2E 6/6** ; OpenAPI + client Dart régénérés (sans drift).

### 2026-06-30 — Lot 2 : enfants & notes (clos)
- **Modèle** : `Child` (info jsonb paires libres, verrou optimiste, first_name au registre non chiffré),
  `Note` (`text` chiffré AES-256-GCM) ; migration `Version20260630205954` (FK, index, cascade).
- **Autorisation** : `ChildNotesPolicy` 4 actions (séparation contenu/structure ; child jamais CHILD_MANAGE,
  §3.3) + `canMutateNote` (auteur ou parent/admin, §3.7). Services `AgeCalculator`/`InfoNormalizer`/
  `NoteDateValidator`/`AccessRightsBuilder`/`ChildAccess` (résolution scopée → 404 non révélateur).
- **API** : CRUD enfants, `/children/{id}/access`, CRUD notes (+ PATCH/DELETE auteur/parent), audit
  (child.*/note.* dont note.accessed). Push Mercure `/families/{id}/notes` après commit (best-effort,
  §3.6/§4.6) ; topic filtré par `children_notes ≥ view` dans les claims.
- **Web** : `/children` master-détail (fiche, infos, bandeau anti-santé, notes temps réel via
  `turbo-stream-source` + cookie Mercure, bloc Accès & droits) ; Stimulus `children`.
- **Mobile** : écran Enfants + fiche (notes, bandeau) via `ChildrenRepository`.
- **Tests** : backend **129 / 902** (couverture 85,8 %), mobile **110** (79,8 %), **E2E 6/6**
  (parcours Lot 2 ajouté). Registre RGPD à jour ; OpenAPI + client Dart régénérés (sans drift).
  `RealtimeTokenTest` mis à jour (topic notes désormais présent).

### 2026-06-30 — Lot 1 : familles, membres, droits, invitations, liens (clos)
- **Modèle** : entité `FamilyLink` (+ `FamilyLinkStatus`, paire canonique unique, CHECK anti-auto-lien) ;
  `Invitation.emailHash` (blind index HMAC) + `proposedAdmin` ; CHECK `is_admin=false OR role='parent'` ;
  index unique partiel `pending` ; migration `Version20260630193850`.
- **Services** : `FamilyScope` (scope X-Family-Id + cohérence path/header §3.4, partagé providers/processors),
  `RightsNormalizer` (§3.1), `MembershipWriter` (invariant `is_admin⇒parent` §3.7), `LastAdminGuard`
  (FOR UPDATE §3.2), `BlindIndexHasher`. Exceptions RFC 7807 déclaratives (`ProblemException`).
- **API** : réglages famille (`PATCH /families/{id}`), membres (`GET /families/{id}/members`,
  `PATCH`/`DELETE /memberships/{id}`), invitations (`POST`/`GET /families/{id}/invitations`,
  `DELETE /invitations/{id}`, `POST /invitations/accept` durci : expiré 410, déjà-membre 409, mismatch 403,
  concurrence FOR UPDATE), liens (`GET`/`POST /families/{id}/links`, `.../activate`, `DELETE .../{linkId}`).
  E-mail d'invitation async (Messenger + Twig localisé), purge planifiée (Scheduler).
- **Web** : page `/settings` (Compte & Famille) — réglages, membres + matrice de droits, invitation +
  récap, invitations en attente, familles liées ; sélecteur de famille persisté (cookie) ;
  `/invitations/accept`. Stimulus `settings` + `family-select`. Correctif onboarding (`auth-form`).
- **Mobile** : clients Member/Invitation/FamilyLink, `MembersRepository`, écran Membres + formulaire
  d'invitation + bascule de famille active (→ X-Family-Id). **108 tests, 81 %**.
- **Contrat** : OpenAPI ré-exporté, client Dart régénéré (sans drift). Registre RGPD : `Invitation.emailHash`.
- **Portes vertes** : backend **101 tests / 748 assertions, couverture 88,4 %**, PHPStan niv.8, cs-fixer ;
  mobile `dart analyze`/`format` ; **E2E Playwright 5/5** (dont le parcours Lot 1 complet via Mailpit).

### 2026-06-25 — CI + E2E web Playwright + couverture backend (Tâche 13 → Lot 0 clos)
- **CI GitHub Actions** `.github/workflows/ci.yml`, 3 jobs :
  - `backend` : services PostgreSQL 16 ; composer, clés JWT, php-cs-fixer, PHPStan niv.8, base de
    test + migrations, PHPUnit + **couverture pcov** + garde-fou `bin/coverage-gate.php` (≥80 %),
    **drift OpenAPI** (`api:openapi:export` + `git diff`).
  - `web-e2e` : services PostgreSQL + **Mailpit** ; serveur PHP intégré (transport `async`→`sync://`
    pour envoyer l'e-mail sans worker), Playwright (`npm test`), upload du rapport si échec.
  - `mobile` : Flutter ; **régénération du client + drift** (`swagger_parser` + `build_runner --force-jit`
    + `git diff lib/api/generated`), `dart format`/`analyze`, `flutter test --coverage` + garde-fou
    `tool/check_coverage.py` (≥70 %).
- **E2E web Playwright** dans `/web-e2e` : parcours **inscription → vérification e-mail (Mailpit) →
  connexion** (lit le lien dans l'API Mailpit), + identifiants invalides non énumérant, + smoke
  **responsive desktop & mobile**. **4 tests verts en local** via `web-e2e/scripts/e2e-local.sh`
  (DB conteneur + Mailpit + `symfony serve`, `async`→`sync://`). Navigateur installé via `npx playwright install`.
- **Couverture backend remontée 67,3 % → 86,9 %** (≥ seuil D8 80 %) : tests unitaires entités
  (round-trips getters/setters, append-only AuditLog) + `SendAuthEmailHandler` (lien e-mail), et
  fonctionnels **forgot/reset/logout** (révocation des refresh) + `GET /api/families/{id}` (200/404).
  **Backend : 68 tests / 428 assertions, PHPStan niv.8, cs-fixer verts.**
- Garde-fous de couverture réutilisables : `backend/bin/coverage-gate.php`, `mobile/tool/check_coverage.py`.
- Docs : `PROGRESS.md`, `CLAUDE.md`, `infra/INSTALL.md`, `contracts/README.md` à jour.

### 2026-06-25 — App mobile Flutter : squelette + client OpenAPI + auth (Tâche 12)
- **Projet Flutter** `/mobile` (iOS + Android), package `coparentplanner`, Dart 3.10 / Flutter 3.38.9.
- **Client HTTP généré depuis l'OpenAPI** — `swagger_parser` (**pur Dart, pas de Java/openapi-generator**)
  → clients **retrofit sur dio** + modèles `json_serializable`, dans `lib/api/generated/` (commité, non édité).
  Régénération : `dart run swagger_parser && dart run build_runner build --force-jit`. **Idempotente, drift détectable**.
- **Correctif backend lié** : `Dto/Family/CreateFamilyRequest` (`name`/`type` rendus nullables + `NotBlank`)
  — un `default: ""` exposé dans l'OpenAPI cassait la génération de l'enum côté Dart. OpenAPI ré-exporté, PHPStan/cs-fixer/test familles verts.
- **Pile réseau dio** (intercepteurs, ordre) : `Accept-Language` → `X-Family-Id` (scope §3.6, fige le header outbox)
  → `Idempotency-Key` (outbox §3.11) → **Auth Bearer + refresh rotatif single-flight** (D3, `QueuedInterceptor` + détection de token déjà rafraîchi) → retry idempotent/backoff.
- **État Riverpod** (D6) : `authController`/`AuthState` (sealed : Unauthenticated/PendingVerification/Authenticated),
  `familyContext` (X-Family-Id actif, persisté), `localeController` (négociation §3.5), providers réseau/storage.
- **Offline (squelette §3.10)** : Drift (`outbox_entry` + DAO + machine d'état pending/sending/done/conflict/failed),
  `Idempotency-Key` UUID, rejeu FIFO au retour en ligne (`connectivity_plus`). Stockage tokens : `flutter_secure_storage`.
- **Routing** go_router : guard `computeRedirect` (auth/famille), shell `StatefulShellRoute` à 4 onglets ;
  **deep links** `app_links` (`coparentplanner://verify-email|reset-password?token=…`, D5) câblés natif (AndroidManifest + Info.plist).
- **Écrans** : auth (login, register, check-email, forgot, reset, verify), onboarding (créer/rejoindre/famille),
  shell (accueil états vides — encart garde masqué si famille unie, agenda/enfants placeholders, réglages profil/langue/logout).
- **Thème §8** : tokens couleurs/typo (Bricolage+Hanken **auto-hébergées** OFL), `ThemeData` explicite, helper « liquid glass » iOS.
- **i18n** : `flutter gen-l10n` (ARB `app_fr.arb` → `AppL10n`), fr-FR livrée, fallback sans changement de code.
- **Tests** : **105 verts** (intercepteurs single-flight, outbox, ApiException RFC7807, auth/onboarding/family
  repos+controllers, redirect guard, écrans widget, intégration shell). **Couverture 84,3 %** (≥ seuil D8 70 %).
- **Dépendances figées** (Dart 3.10 / éviter les `hook/build.dart` qui cassent build_runner) :
  `flutter_riverpod 2.6.1` (la 3.x tire `test` en runtime → conflit analyzer), `sqlite3 <3.2`, `flutter_secure_storage 9.x`,
  `drift_dev 2.34.0`, build_runner lancé en **`--force-jit`** (les hooks natifs cassent l'AOT du build script).

### 2026-06-24 — Front web : design system + shell + écrans d'auth (Tâche 11)
- **Design system §8** dans `assets/styles/app.css` : tokens (couleurs/typos Bricolage+Hanken/formes),
  composants (cartes, pastilles, boutons, formulaires, sidebar, sélecteur famille), responsive.
- **Shell** (`app/shell.html.twig`) : sidebar sombre 252px + zone principale, repliable sous breakpoint ;
  **accueil** (US-HOME-1) avec sélecteur de famille (Stimulus) + encarts en état vide (encart garde
  masqué si famille unie) ; **onboarding** (créer 1re famille → POST /api/families).
- **Écrans d'auth** (login, register, forgot, reset, verify — D5) : formulaires postant en JSON à
  l'API via le contrôleur Stimulus `auth-form` ; cookies HttpOnly posés par le serveur (D2).
- **Contrôleurs** `HomeController` (/, /onboarding) + `SecurityController` (pages auth + logout
  révoquant le refresh) ; firewall web `main` (JWT en cookie).
- **WebPagesTest** (4 tests) : rendu des pages, redirections login/onboarding, **accueil authentifié
  via cookie JWT** vérifié. Suite : **40 tests / 184 assertions**, PHPStan niv.8, cs-fixer verts.

### 2026-06-24 — Infra Docker complète + INSTALL.md + Scheduler (Tâche 3)
- **`/infra/docker-compose.yml`** : app FrankenPHP + worker Messenger + scheduler + PostgreSQL 16 +
  Redis + Mercure + Mailpit. `backend/Dockerfile` (FrankenPHP, extensions), `entrypoint.sh`
  (attente DB, clés JWT, migrations), `.dockerignore`.
- **Vérifié end-to-end** (image construite + lancée) : boot, migrations, `/api/docs.json` → 200,
  `POST /api/auth/register` → 202. (Sur cette machine, ports 5432/1025/8025 pris par d'autres stacks ⇒
  utiliser des ports libres ou arrêter les autres pour `docker compose up`.)
- **Scheduler** (cdc §0.2) : `symfony/scheduler` + `src/Schedule.php` (stateful) avec un job de
  santé `HealthPing` (horaire) ; consommé par `messenger:consume scheduler_default`.
- **`/infra/INSTALL.md`** : guide Docker **et** bare-metal pas à pas + table des variables d'env.
- `CLAUDE.md` § Outillage mis à jour avec les commandes réelles (DoD §8.11).
- `api_platform.yaml` : `docs_formats` (json/jsonld/openapi/html) pour servir `/api/docs.json` (200).
- Suite : **36 tests / 161 assertions**, PHPStan niv.8, cs-fixer verts.

### 2026-06-24 — Mercure /api/realtime/token + clôture du scope (Tâches 9 & 7)
- **`GET /api/realtime/token`** : émet un JWT Mercure (via la fabrique du hub) scopé par famille
  active (X-Family-Id optionnel) ; claims `subscribe`/`publish` **vides au Lot 0** (aucun topic
  métier) ; recalcul à la bascule ; serveur seule autorité. `RealtimeTokenTest` (3 tests : émission,
  subscribe vide, scopé famille, 401).
- **Scope X-Family-Id (Tâche 7) clos** : `FamilyContextResolverTest` (unit, stubs) couvre header
  requis / UUID invalide / non-membre (403 anti-énum) / membre actif → contexte résolu.
- **Surface API backend du Lot 0 complète.** Suite : **36 tests / 161 assertions**, PHPStan niv.8,
  cs-fixer verts. OpenAPI à jour (`/api/realtime/token`).

### 2026-06-24 — Acceptation d'invitation + endpoints 501 RGPD
- **`POST /api/invitations/accept`** (US-ONB-1 sc.3-5) : auth requise, e-mail du compte = invité
  (sinon 403), token haché vérifié (sinon 400), crée le Membership (rôle + droits proposés ;
  parent = edit forcé), idempotent si déjà membre, `AuditLog invitation.accepted`.
- **Endpoints 501** (décision D7) routés et dans l'OpenAPI : `POST /api/me/export`, `DELETE /api/me`,
  `GET /api/admin/rgpd/{register,operations,compliance-report}`, `POST /api/admin/rgpd/purge`
  (`NotImplementedProvider`/`Processor`, `deserialize:false` pour les POST sans corps).
- Acceptation d'invitation désormais **non publique** (auth requise) ; exceptions invitation mappées RFC 7807.
- Base de test partagée `ApiAuthTestCase` ; `InvitationAndStubsTest` (5 tests : accept, mismatch, invalide,
  401, 501). **Suite : 28 tests / 127 assertions**, PHPStan niv.8, cs-fixer verts. OpenAPI à jour.

### 2026-06-24 — /api/me + /api/families
- **`/api/me`** (GET/PATCH) : profil + locale + `full_name`/`phone` 🔒 (déchiffrés en lecture, persistés
  chiffrés) ; `email`/`status`/`avatar_url` en lecture seule ; scopé à l'utilisateur du token.
- **`/api/families`** : `GET` (mes familles via memberships), `POST` (US-ONB-1 → crée Family +
  Membership parent+admin actif, `AuditLog family.created`), `GET /{id}` (membre actif uniquement,
  sinon 404 anti-énumération).
- DTO + Providers/Processors API Platform ; `patch_formats` (merge-patch+json + json).
- `MeAndFamiliesTest` : 4 tests (GET/PATCH me, 401 sans auth, create+list familles, 422 type invalide).
  **Suite : 23 tests / 85 assertions**, PHPStan niv.8, cs-fixer verts. OpenAPI à jour.

### 2026-06-24 — Authentification HTTP
- **7 endpoints auth** (register, login, refresh, verify-email, password/forgot, password/reset,
  logout) via **API Platform DTO + State Processors** (`src/Dto/Auth`, `src/State/Auth`) → présents
  dans l'OpenAPI exporté (`contracts/openapi.json`).
- **Sécurité** : Argon2id (sodium) ; JWT court (lexik, extracteurs header **et** cookie) ;
  **refresh rotatif + détection de réutilisation** (famille de tokens, `RefreshTokenManager`) ;
  jetons usage-unique hachés (`OneTimeTokenManager`) ; **anti-énumération** (register/login/forgot) ;
  vérification en **temps quasi-constant** (hash factice) ; **rate-limit + lockout** (login/register/forgot) ;
  refus login si e-mail non vérifié (D1) ; reset ⇒ révocation de tous les refresh ; `AuditLog` partout.
- **Cookies HttpOnly/SameSite=Lax** (web, `AuthCookieSubscriber`) + Bearer (mobile).
- **RFC 7807** localisé (`ProblemExceptionSubscriber`) ; **e-mails async** localisés (Messenger + Twig).
- **Tests** : base `app_test` + isolation **DAMA** + transport Messenger in-memory en test ;
  `AuthFlowTest` (parcours complet + anti-énum + 401 + 422) → 4 verts. Suite : **19 tests, 52 assertions**.
- Config : `security.yaml` (firewall API stateless JWT), `lexik`, `rate_limiter.yaml`, `api_platform.yaml`
  (formats json+jsonld), `cache.yaml` (array en test), bundles DAMA/Fixtures/Foundry enregistrés.
- ✅ Revue de sécurité adversariale (agent security-auditor) : 0 P0, 2 P1, 3 P2, 4 P3. Corrigés
  (trusted_proxies, atomicité reset, jeton OTT chiffré en transit, locale, forgot/actifs, cookie Secure) ;
  items conservés documentés en §4 (login 403 = D1, secrets dev, lock prod). Suite reste verte (19 tests).

### 2026-06-23 (suite)
- **Registre RGPD** : attribut `#[PersonalData]` + scanner `PersonalDataRegistry` (réflexion) +
  `docs/registre-donnees.md` (6 champs) + **test de cohérence CI** (échoue si champ personnel sans
  entrée, ou champ chiffré non marqué) — 3 tests verts.
- **Portes qualité vertes** : PHPStan niveau 8 (0 erreur, `treatPhpDocTypesAsCertain:false`),
  php-cs-fixer (@Symfony+risky, strict_types), `lint:container`. 15 tests unitaires verts.
- Corrections : signature `Voter::voteOnAttribute` (4ᵉ param `?Vote` en SF 8.1), Kernel minimal,
  garde non-vide sur `User::getUserIdentifier`/`setEmail`.

### 2026-06-23
- **Socle sécurité vérifié** : Voters par domaine + `FamilyContext`/resolver (scope X-Family-Id) ;
  12 tests unitaires verts (chiffrement round-trip/illisibilité/altération + table de vérité RBAC).
- **Modèle de données** : 10 entités + 14 enums + migration ; `CREATE EXTENSION citext` ;
  migration exécutée, `doctrine:schema:validate` → en sync.
- **Chiffrement** : `FieldEncryptor` AES-256-GCM (openssl), types Doctrine `encrypted_string`/`citext`,
  clé via env base64, attribut `#[PersonalData]` posé sur les champs personnels.
- **Backend scaffoldé** : `symfony new --webapp` (Symfony 8.1.0) + API Platform 4.3, lexik/jwt 3.2,
  Mercure, rate-limiter, uid, CORS, + dev (fixtures, PHPStan+ext, php-cs-fixer, Foundry, dama). JWT keypair généré.
- **Monorepo** : `/backend /mobile(à venir) /contracts /infra`, README, .gitignore, PROGRESS.md.
- Lecture intégrale cdc + lot-0 ; inventaire outillage (tout présent, Flutter 3.38.9).
