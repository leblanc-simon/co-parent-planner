# Registre des données personnelles — CoParentPlanner

> **Source de vérité vivante** (cdc §7.1). Décrit, pour chaque champ personnel, sa catégorie, sa
> sensibilité, sa base légale, sa finalité, sa durée de conservation et ses destinataires.
>
> **Obligation (DoD de chaque lot)** : tout ajout d'un champ personnel ⇒ attribut `#[PersonalData]`
> sur la propriété d'entité **ET** une ligne ici. Le test `App\Tests\Rgpd\PersonalDataRegistryTest`
> échoue en CI si un champ marqué personnel n'a pas d'entrée, ou si un champ chiffré 🔒 n'est pas
> marqué personnel.
>
> 🔒 = chiffré au repos (AES-256-GCM, clé hors base — cdc §5.3).
> La clé `Entité.champ` doit apparaître telle quelle dans la colonne « Champ ».

Dernière mise à jour : 2026-09-23 (Lot 11 — push mobile).

## Champs (Lot 0)

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `User.email` | Contact | Standard (citext, unique) | Exécution du contrat | Identifiant de connexion + contact transactionnel | Durée de vie du compte ; anonymisé à la suppression | Interne |
| `User.passwordHash` | Authentification | Haché (Argon2id, non réversible) | Exécution du contrat + obligation de sécurité (art. 32) | Authentification | Durée de vie du compte | Interne (jamais exposé) |
| `User.fullName` | Identité | 🔒 Chiffré | Exécution du contrat | Affichage du nom dans la famille | Durée de vie du compte ; anonymisé à la suppression | Membres habilités de la famille |
| `User.phone` | Contact | 🔒 Chiffré | Consentement (champ facultatif) | Coordonnée de contact optionnelle | Durée de vie du compte ; anonymisé à la suppression | Membres habilités de la famille |
| `Invitation.email` | Contact | 🔒 Chiffré | Intérêt légitime (coordination) ; consentement à l'acceptation | Invitation nominative à rejoindre une famille | Jusqu'à acceptation/expiration ; purge des invitations périmées (Lot 8) | Invité destinataire ; membres habilités |
| `AuditLog.ip` | Technique | Standard | Obligation légale / intérêt légitime (sécurité, art. 32) | Traçabilité et preuve d'accès (détection d'abus) | Selon la politique de rétention des journaux (Lot 8) | Administration technique |

## Champs (Lot 1)

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `Invitation.emailHash` | Contact | Pseudonyme (HMAC keyé, non réversible sans clé) | Intérêt légitime (intégrité des invitations) | Unicité « un pending par (famille, e-mail) » sans déchiffrer | Identique à l'invitation (acceptation/expiration ; purge Lot 8) | Interne (jamais exposé) |

## Champs (Lot 2)

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `Child.firstName` | Identité (mineur) | 🔒 Chiffré | Exécution du contrat | Identifier/afficher l'enfant | Durée de vie du profil ; purge RGPD (Lot 8) | Membres habilités de la famille |
| `Child.schoolLabel` | Identité (mineur) | 🔒 Chiffré | Exécution du contrat | Situer l'enfant (classe, établissement) pour la garde et l'agenda | Durée de vie du profil ; purge RGPD (Lot 8) | Membres habilités de la famille |
| `Child.info` | Contenu | 🔒 Chiffré (paires libres, **aucune donnée de santé**) | Exécution du contrat | Informations pratiques libres | Durée de vie du profil ; purge RGPD (Lot 8) | Membres habilités de la famille |
| `Note.text` | Contenu | 🔒 Chiffré | Exécution du contrat | Partage d'informations entre co-parents | Durée de vie de la note ; anonymisation auteur / purge (Lot 8) | Membres habilités (children_notes ≥ view) |

> `Child.birthDate` (date de naissance) : donnée d'un mineur ; portée par l'entité `Child` au même
> titre que `firstName`/`info` ci-dessus (non marquée `#[PersonalData]` séparément car simple date,
> couverte par la finalité du profil). Aucun champ médical typé n'est créé (invariant permanent).

> **Décision PO du 2026-08-27, livrée le 2026-09-17 — les informations sur les enfants sont
> chiffrées au repos.** `Child.firstName`, `Child.schoolLabel` et `Child.info` sont en 🔒
> (AES-256-GCM applicatif, comme `User.fullName` ou `Note.text`) : ce sont des données de **mineurs**,
> et elles étaient les dernières à rendre un dump SQL brut lisible. Cela **révise la décision §5.4 #4**
> (« non chiffré, tri/recherche serveur conservés »). Ce que la livraison a demandé :
>
> - le type Doctrine `encrypted_string` pour les deux chaînes, et un type `encrypted_json`
>   (`App\Doctrine\Type\EncryptedJsonType`) pour `info` — le JSON est sérialisé **puis** chiffré,
>   et la colonne devient du TEXT ; les opérateurs JSON de PostgreSQL sont perdus sur cette colonne,
>   qu'aucune requête n'interrogeait ;
> - une migration qui **reprend les lignes existantes** (`Version20260917204656`, `postUp()` chiffre,
>   `preDown()` déchiffre) : sans elle, une base déjà peuplée serait restée en clair ;
> - **le tri sur le prénom**, seul vrai point dur : `ORDER BY first_name` trierait désormais des
>   ciphertexts. Il passe en PHP (`App\Service\Child\ChildSorter`, `Collator` de la locale active,
>   identifiant en départage), et `ChildRepository::findByFamily()` devient le point de passage unique
>   pour lister les enfants d'une famille. Un index aveugle (`BlindIndexHasher`) n'aurait pas convenu :
>   un HMAC répond à l'égalité, pas à l'ordre — et aucune requête ne cherche un enfant par son prénom.

## Champs (Lot 4 — Agenda)

> **Décision verrouillée (§5, §7.7-7.8)** : l'agenda **n'introduit aucun champ marqué `#[PersonalData]`
> ni chiffré 🔒**. `Event.title`, `Event.location` et `Event.description` sont du **texte libre de
> coordination familiale**, non typé et non sensible ; la catégorie d'agenda `sante` est un simple
> libellé (jamais une donnée de santé typée — invariant permanent). Documenté ici par exhaustivité.

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `Event.title` / `Event.location` / `Event.description` | Contenu (coordination) | Standard (texte libre, **aucune donnée de santé typée**) | Exécution du contrat (coordination parentale) | Planifier et documenter les activités des enfants | Durée de vie de l'événement ; purge RGPD (Lot 8) | Membres habilités de la famille (agenda ≥ view) |

### Références à des personnes (sans champ personnel direct)

Ces entités **référencent** des personnes via des clés étrangères mais ne stockent pas de champ
personnel en propre (donc pas d'attribut `#[PersonalData]`) ; l'anonymisation Lot 8 neutralisera
les références (`SET NULL`) sans casser les liens/audits :

- **`Membership`** : lie `User` ↔ `Family` (rôle, droits, couleur). Identité affichée déchiffrée à
  la lecture depuis `User.fullName`/`phone` 🔒 (déjà au registre).
- **`Right`** : niveau par domaine, rattaché à un `Membership` (pas de donnée personnelle directe).
- **`FamilyLink`** : `createdBy` → `User` (nullable, `SET NULL`) ; n'expose aucune donnée de l'autre famille.
- **`Invitation.invitedBy`** : `User` (nullable, `SET NULL`).
- **`Event`** (Lot 4) : `responsibleMembership` et `createdByMembership` → `Membership` (nullable, `SET NULL` :
  l'événement survit à l'anonymisation d'un membre) ; `family` (`CASCADE`).
- **`event_child`** (Lot 4) : table de liaison N-N `Event` ↔ `Child` (FK en `CASCADE` des deux côtés) ;
  aucune donnée personnelle propre (que des références).
- **`OverlayPreference`** (Lot 5) : opt-in d'affichage overlay par (`Membership`, `FamilyLink`, `view`).
  **Donnée technique de préférence**, non personnelle, non 🔒 ; FK en `CASCADE`. Aucun champ identité/contenu.
- **`CustodyDay.segments`** (échanges horaires, 2026-09-11) : découpage horaire de la journée,
  `[{from, to, parent, source}, …]` — le `parent` y est un **identifiant de membership**, jamais un
  nom ; les heures sont des données d'organisation, pas d'identité. Colonne dérivée, **régénérable**
  par le moteur : l'anonymisation d'un membre annule `parent_membership_id` (`SET NULL`) et la
  régénération suivante réécrit les tranches. Rien de nouveau à protéger, aucun champ `#[PersonalData]`.
- **`CustodyException.start_time` / `end_time`** (échanges horaires, 2026-09-11) : bornes horaires
  d'un échange ponctuel. Donnée d'**organisation** (comme les dates déjà présentes), non identifiante,
  non 🔒 ; visible des seuls membres habilités `custody`.
- **`CustodyPattern.day_start_time`** : réglage de famille (« heure à laquelle la journée commence »),
  au même titre que `handover_time`. Aucune donnée personnelle.

## Champs (Lot 5 — Familles liées / overlay)

> **Nouveau flux de destinataire** (cdc §7.1.1) : l'overlay expose, **en lecture seule et en projection
> minimale**, une partie des événements d'agenda d'une famille à une **famille liée active**. Aucun
> nouveau champ n'est créé ; c'est la **liste des destinataires** des champs d'événement surfacés qui
> s'élargit. Projection stricte (Lot 5 §3.6) : **seuls** `starts_at`/`ends_at`/`all_day`, `category` et
> `title` sont transmis ; `responsible`, `event_child`/enfants, `description`, `location`, `series_id`
> ne le sont **jamais** (anti-fuite testée).

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `Event.title` / `Event.category` / horaires (`starts_at`,`ends_at`,`all_day`) — **via overlay** | Contenu (coordination) | Standard (projection minimale RO) | Exécution du contrat (coordination inter-foyers) | Coordonner les activités des enfants entre les deux foyers | Durée de vie de l'événement ; purge RGPD (Lot 8) | Membres habilités (agenda ≥ view) **de la famille liée active** (RO) |

## Champs (Lot 6 — Échanges)

> Les échanges (`Exchange`, `ExchangeOption`, `OptionVote`) portent du **texte métier libre** —
> **aucune donnée de santé typée**. `Message.text` (contenu du fil) est **chiffré au repos** 🔒 : un
> dump SQL brut ne révèle aucun message. Depuis la refonte de la messagerie (2026-12),
> `Exchange.title` et `Exchange.body` le sont aussi (section dédiée plus bas) ; les libellés
> d'options (`label`, `sub`) restent en clair. Le clair n'est exposé qu'à un membre habilité (API) ou poussé au topic Mercure protégé
> (§3.7). L'auteur (`Membership`) est en `ON DELETE SET NULL` : anonymisation « membre supprimé » (Lot 8).

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `Message.text` | Contenu | 🔒 Chiffré (AES-256-GCM) | Exécution du contrat (coordination parentale) | Échanger des messages sur un sujet enfant/famille | Durée de vie de l'échange ; anonymisation auteur / purge RGPD (Lot 8) | Membres habilités de la famille (exchanges ≥ view) |

## Champs (Lot 7 — Notifications e-mail)

> Préférences de notification et plage de silence = **données personnelles** (non chiffrées, non
> sensibles). Le canal `push` est actif depuis le Lot 11, la catégorie `expenses` depuis le Lot 10. Aucun contenu 🔒
> n'est stocké par ce lot ; les champs chiffrés (`Invitation.email`, `Message.text`…) sont déchiffrés
> **uniquement en mémoire** pour le rendu d'un e-mail, jamais journalisés en clair.

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `NotificationPref.enabled` (par `category`/`channel`) | Préférence | Standard | Exécution du contrat / intérêt légitime | Router les notifications selon le choix de l'utilisateur | Durée de vie du compte ; purge RGPD (Lot 8) | Interne (usage serveur) |
| `User.quietHoursStart` / `User.quietHoursEnd` | Préférence | Standard (`HH:MM`) | Intérêt légitime (confort) | Reporter les e-mails hors de la plage de silence | Durée de vie du compte | Interne |

## Lot 8 — RGPD Manager (export, effacement, anonymisation, purge)

> Le Lot 8 **active** le RGPD Manager sans introduire de nouveau champ personnel. Il consomme et
> protège les champs déjà déclarés ci-dessus :
>
> - **Export (`POST /me/export`)** : les champs 🔒 du sujet sont déchiffrés **en mémoire** pour le sujet
>   uniquement, sérialisés dans une archive ZIP servie par **lien signé temporaire** (jamais les données
>   d'autrui). Artefact à TTL court (stockage objet UE en prod ; filesystem local hors web-root en dev),
>   purgé par la purge planifiée (scope `expired_exports`).
> - **Effacement (`DELETE /me`) / anonymisation** : neutralisation **irréversible** de `User.fullName`,
>   `User.phone` (→ null), `User.email` (pseudonymisé), `passwordHash` (écrasé) ; les fils (`Message.text`,
>   `Note.text` 🔒) sont **conservés**, l'auteur passant à « Membre supprimé » via le `ON DELETE SET NULL`
>   des FK auteur. Dernier admin protégé (409). Sessions révoquées.
> - **Purge planifiée** : durées de rétention **déclaratives** (config versionnée `RetentionPolicy`,
>   surchargeables par env), bornes calculées en fuseau Europe/Paris. Comptes inactifs → anonymisation
>   (hors dernier admin / admin technique) ; invitations/journaux/notifications/OTT expirés → suppression.
> - **`User.technicalAdmin`** : booléen **technique, non personnel** (rôle `ROLE_ADMIN` dérivé, cdc §6.2) —
>   pas d'attribut `#[PersonalData]`, hors registre.
> - **Audit** : chaque opération RGPD (export/erasure/anonymize/purge) et chaque accès admin sont
>   journalisés dans `AuditLog` (append-only), **sans clair sensible** dans `metadata` (identifiants seuls).
> - **Idempotence serveur (§6.3)** : la réponse mémorisée d'une mutation rejouée est **chiffrée au repos**
>   (elle peut contenir des données déchiffrées pour le sujet) et purgée par TTL court.

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `IdempotencyKey.responseBody` | Contenu | 🔒 Chiffré (AES-256-GCM) | Exécution du contrat (fiabilité de la synchro hors-ligne) | Rejouer à l'identique une mutation idempotente (dédoublonnage réseau) | TTL court (défaut 48 h) ; purge planifiée RGPD (scope `idempotency_keys`) | Interne (usage serveur), jamais exposé |

## Champs à venir (rappel, autres lots)

- `Note.text` 🔒 (Lot 2 — contenu), `Message.text` 🔒 (Lot 6 — contenu).
- `Child.firstName` / `Child.schoolLabel` / `Child.info` 🔒 (Lot 2 — infos pratiques libres ;
  **aucune donnée de santé typée**, cf. invariant) : chiffrés depuis le 2026-09-17.

> À chaque introduction, ajouter l'attribut `#[PersonalData]` + une ligne ci-dessus (DoD du lot).

## Champs (évolution E1 — association parent ↔ beau-parent)

> `Membership.partnerMembership` relie **deux personnes identifiées** de la même famille et
> énonce une information de **vie privée** (« Bob est le conjoint de Sophie »). Ce n'est pas un
> simple drapeau technique : il entre au registre. Il n'est pas chiffrable — c'est une clé
> étrangère, et la chiffrer casserait la jointure comme l'unicité 1 ↔ 1 ; sa protection tient au
> contrôle d'accès (visible des seuls membres habilités à lire la liste des membres) et au fait
> qu'un dump brut ne révèle que deux UUID, dont les identités restent 🔒.
>
> Il n'accorde **aucun droit** : ce que chacun voit reste décidé par les Voters.

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `Membership.partnerMembership` | Identité (relation entre personnes) | Standard (UUID ; les identités liées restent 🔒) | Exécution du contrat (coordination du foyer recomposé) | Situer un beau-parent par rapport au parent qu'il accompagne : affichage, foyer de garde, droits proposés | Durée de vie du membership ; `SET NULL` au retrait du parent visé ; effacée avec le membre à la suppression de compte | Membres de la famille habilités à voir la liste des membres |

## Champs (revue UX des échanges — X5, non-lus)

> `ExchangeRead.lastReadAt` dit **quand une personne identifiée était devant son écran**. C'est peu,
> mais ce n'est pas rien : la règle du projet est d'inscrire plutôt que d'arbitrer au cas par cas.
> La donnée n'est **jamais exposée aux autres membres** — l'API ne renvoie que `hasUnread`, du seul
> point de vue de l'appelant ; personne ne peut savoir quand l'autre parent a ouvert un fil.
>
> `lastReadMessage` est le repère effectif du marqueur (un identifiant de message, pas une date) :
> les horodatages du schéma sont à la seconde, et une réponse postée dans la même seconde qu'une
> lecture passait pour déjà lue.

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `ExchangeRead.lastReadAt` | Technique (horodatage d'activité) | Standard | Exécution du contrat (coordination parentale) | Distinguer les échanges qui ont du nouveau de ceux déjà lus | Durée de vie de l'échange ou du membership (`CASCADE`) ; purge RGPD (Lot 8) | Interne (usage serveur) — jamais exposé aux autres membres |

## Champs (refonte de la messagerie — décembre 2026)

> `specs/refonte-messagerie-2026-12.md`. Un échange est désormais un **mot du quotidien** (`memo`)
> ou un **sujet à suivre** (`topic`). Un mot dit souvent quelque chose d'intime sur un enfant
> (« Clémence a été privée de téléphone ») : son texte et le titre d'un sujet sont **chiffrés au
> repos** 🔒 (M-4), et les mots ne sont **jamais visibles du rôle enfant** (M-3), ni en liste ni en
> détail (404 non révélateur).
>
> L'accusé « Bien noté » (`ExchangeRead.acknowledgedAt`) est, lui, **montré aux autres membres** :
> c'est un geste volontaire, à la différence de `lastReadAt` qui n'est jamais exposé (M-2 : pas
> d'accusé de lecture passif). Le responsable d'un sujet (`assignee_membership_id`) est une clé
> étrangère vers un membre, sans donnée nouvelle.

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `Exchange.title` | Contenu | 🔒 Chiffré (AES-256-GCM) | Exécution du contrat (coordination parentale) | Intituler un sujet à suivre (enfant/famille) | Durée de vie de l'échange ; purge RGPD (Lot 8) | Membres habilités de la famille (exchanges ≥ view) |
| `Exchange.body` | Contenu | 🔒 Chiffré (AES-256-GCM) | Exécution du contrat (coordination parentale) | Texte d'un mot du quotidien ou description d'un sujet | Durée de vie de l'échange ; purge RGPD (Lot 8) | Membres habilités de la famille (exchanges ≥ view) ; mots : jamais le rôle enfant |
| `ExchangeRead.acknowledgedAt` | Technique (horodatage d'un geste volontaire) | Standard | Exécution du contrat (coordination parentale) | Accuser réception d'un mot (« Bien noté ») | Durée de vie de l'échange ou du membership (`CASCADE`) ; purge RGPD (Lot 8) | Membres habilités de la famille (exchanges ≥ view), hors rôle enfant |

## Champs (planning des vacances — décembre 2026)

> Une contrainte de vacances (camp, mariage, séjour) se note à côté du planning d'une période ; elle
> n'attribue pas la garde. Son libellé est un **texte libre chiffré au repos** 🔒 ; le formulaire
> rappelle de ne pas y saisir d'information de santé et `kind` (`stay`, `event`, `other`) ne porte
> aucune valeur médicale. Les dates, la nature et l'indicateur « je souhaite avoir les enfants »
> restent en clair (tri par date, calcul des conflits) et ne sont pas personnels pris isolément.
> L'auteur est en `ON DELETE SET NULL` (anonymisation « membre supprimé »), l'enfant concerné aussi.
> Le rôle enfant ne lit jamais ces contraintes, quel que soit son droit `custody`.
>
> Une **proposition de planning** (`HolidayProposal`, `HolidayProposalVersion`) ne porte qu'un champ
> personnel : le mot d'accompagnement d'une version, **chiffré au repos** 🔒 et lu par les deux
> parents du rythme seulement. Le planning lui-même (dates et créneaux A/B) n'est pas personnel.
> Auteur, ouvreur et « clos par » sont en `ON DELETE SET NULL`. Les notifications ne transportent
> que des identifiants et le nom de la période : jamais ce mot.

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `HolidayPlanDraft.note` | Contenu | 🔒 Chiffré (AES-256-GCM) | Exécution du contrat (coordination parentale) | Préparer le mot qui accompagnera une proposition de planning de vacances | Jusqu'à l'envoi ou l'abandon ; purge après 30 jours sans modification | L'auteur du brouillon uniquement |
| `HolidayProposalVersion.note` | Contenu | 🔒 Chiffré (AES-256-GCM) | Exécution du contrat (coordination parentale) | Accompagner une proposition de planning de vacances | Durée de vie de la période de vacances ; purge RGPD (Lot 8) | Les deux parents du rythme de garde |
| `HolidayConstraint.label` | Contenu | 🔒 Chiffré (AES-256-GCM) | Exécution du contrat (coordination parentale) | Noter une contrainte à prendre en compte dans le planning des vacances | Durée de vie de la période de vacances ; purge RGPD (Lot 8) | Membres habilités de la famille (custody ≥ view), jamais le rôle enfant |

## Champs (Lot 10 — dépenses partagées, v2)

> Une dépense dit **ce qui a été acheté pour un enfant, par qui et pour quel montant**. Prise isolément
> chaque ligne est anodine ; accumulées, elles dessinent le train de vie d'un foyer et les besoins d'un
> mineur. Elles entrent donc au registre, bien qu'aucune ne soit chiffrée.
>
> **Pas de chiffrement 🔒 au Lot 10, et ce n'est pas un oubli** : le cdc §5.2 ne marque aucun champ
> de dépense, et le libellé est un intitulé fonctionnel (« Cantine septembre »), pas un contenu
> rédigé comme un message ou une note. Le chiffrer coûterait par ailleurs les agrégats SQL dont vit
> l'écran. Si une analyse ultérieure le demandait, ce serait une évolution explicite — comme l'a été
> le passage des informations enfants en 🔒 le 2026-09-17.
>
> **`category = sante` n'est pas une donnée de santé** (invariant cdc §1.4.1) : c'est une ligne de
> compte, au même titre que « scolarité » ou « vêtements ». Elle ne décrit aucun état de l'enfant, et
> rien dans le modèle ne permet d'en inférer un.
>
> **Suppression de compte** : les dépenses ne sont pas effacées (intégrité des comptes partagés, même
> traitement que les messages et les notes). Les FK `payer_membership_id` et
> `expense_shares.membership_id` passent à `NULL` — le membre devient « membre supprimé » — et la
> dépense **sort alors du solde** faute de contrepartie identifiable, tout en restant au total engagé.

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `Expense.title` | Contenu (coordination) | Standard (intitulé fonctionnel, **aucune donnée de santé typée**) | Exécution du contrat (coordination parentale) | Identifier la dépense engagée pour les enfants | Durée de vie de la dépense ; purge RGPD (Lot 8) | Membres habilités de la famille (expenses ≥ view ; **jamais un enfant**) |
| `Expense.amountCents` | Contenu (financier) | Standard (entier en centimes, devise EUR) | Exécution du contrat (coordination parentale) | Calculer le solde « qui doit quoi » et les totaux engagés | Durée de vie de la dépense ; purge RGPD (Lot 8) | Membres habilités de la famille (expenses ≥ view ; **jamais un enfant**) |
| `ExpenseShare.value` | Contenu (financier) | Standard (pourcentage ou centimes) | Exécution du contrat (coordination parentale) | Répartir une dépense entre les parents | Durée de vie de la dépense (`CASCADE`) ; purge RGPD (Lot 8) | Membres habilités de la famille (expenses ≥ view ; **jamais un enfant**) |

> Tables techniques associées : `expense_child` (liaison N-N `Expense` ↔ `Child`, `CASCADE` des deux
> côtés) porte un rattachement, pas un contenu ; `Expense.payerMembership` et
> `Expense.createdByMembership` sont des FK `SET NULL` vers `Membership` (identités déjà 🔒 côté `User`).

## Champs (Lot 11 — push mobile, v2)

> L'appareil est adressé par son **FID** (Firebase Installation ID, cible FCM « direct-send », qui a
> remplacé le jeton d'enregistrement FCM le 2026-12-11). C'est un identifiant technique, mais il est
> rattaché à une personne et suffit à lui pousser du contenu : il entre au registre, **chiffré au
> repos** 🔒. Son empreinte HMAC (`fidHash`, clé hors base) sert seule à l'unicité et à la recherche.
>
> **Sous-traitant** : l'acheminement passe par **Firebase Cloud Messaging (Google)**, qui relaie vers
> **APNs (Apple)** pour les appareils iOS. Ils reçoivent le FID et le contenu du push — un titre
> court et le titre non chiffré de la ressource, **jamais** un champ 🔒 (texte de message, prénom,
> nom de foyer) — plus des identifiants techniques (`eventId`, `familyId`, `exchangeId`).
>
> **Base légale : consentement**, matérialisé deux fois — la permission système accordée sur
> l'appareil (sans elle, aucun FID n'est enregistré) et la préférence push, **désactivée par défaut**
> pour chaque catégorie (`NotificationPref` canal `push`).
>
> **Effacement** : à l'anonymisation du compte, tous ses appareils sont **supprimés** (pas anonymisés —
> ils n'ont aucune valeur pour la cohérence des fils). **Purge planifiée** (scope `device_tokens`) :
> appareils révoqués ou invalides au-delà de `RGPD_RETENTION_DEVICE_TOKENS_DAYS` (30 j), et appareils
> actifs muets au-delà de `RGPD_RETENTION_DORMANT_DEVICES_DAYS` (270 j). L'export RGPD liste les
> appareils **sans** le FID. `AuditLog` (`device.registered|revoked|reassigned|invalidated`) ne porte
> jamais le FID.

| Champ | Catégorie | Sensibilité | Base légale | Finalité | Conservation | Destinataires |
|---|---|---|---|---|---|---|
| `DeviceToken.fid` | Technique (identifiant d'installation Firebase) | 🔒 Chiffré (AES-256-GCM) | Consentement (permission système + préférence push) | Acheminer les notifications push vers l'appareil | Tant que l'appareil est actif ; révoqué/invalide purgé après 30 j, dormant après 270 j ; supprimé à l'effacement | Sous-traitants FCM (Google) et APNs (Apple) |
| `DeviceToken.fidHash` | Technique | Pseudonyme (HMAC keyé, non réversible sans clé) | Intérêt légitime (intégrité du routage) | Unicité « un seul compte par FID actif » et recherche sans déchiffrer | Identique au FID | Interne (jamais exposé) |
| `DeviceToken.installationId` | Technique | Standard (identifiant aléatoire généré par l'app) | Intérêt légitime (un seul FID actif par installation) | Détecter la rotation du FID sur une même installation | Identique au FID | Interne (jamais exposé) |
| `DeviceToken.deviceModel` | Technique | Standard | Intérêt légitime (gestion des appareils) | Permettre à l'utilisateur de reconnaître un appareil avant de le révoquer | Identique au FID | L'utilisateur lui-même |

> Champs de diagnostic non personnels (hors registre) : `platform`, `appVersion`, `locale`, `status`
> et les horodatages du cycle de vie.
