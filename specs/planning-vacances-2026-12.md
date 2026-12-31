# Planning des vacances personnalisé et proposition entre parents — spécification d'implémentation (décembre 2026)

> **Document de conception.** Il a été écrit en lisant le code réel (`SchoolHoliday`, `HolidayRule`,
> `HolidayRuleKind`, `HolidayRuleResolver`, `RuleValidator`, `CustodyGenerator`, `DaySegments`,
> `CustodyException`, `settings.html.twig`, `garde.html.twig`, `_garde_day.html.twig`,
> `garde_controller.js`) et les sources de vérité (`specs/cdc.md` §2.4, §3.3, §4.4 ;
> `specs/lots/lot-3-garde-moteur-vacances.md` ; invariants de `CLAUDE.md`).
>
> **Rien n'est implémenté à ce stade.** Les arbitrages du §1 ont été **rendus le 2026-12-22 : toutes
> les recommandations sont retenues.** La maquette de référence est
> `specs/design/planning-vacances.html` (desktop, données fictives).

---

## 0. Le problème

Aujourd'hui, une période de vacances (`SchoolHoliday`) porte au plus une règle (`HolidayRule`),
choisie dans **Paramètres › Garde** parmi quatre types (`alternating_weeks`, `split_50_50`,
`fixed_parent`, `eve_alternating`) et un parent de départ. Quatre limites en découlent :

1. **Pas d'ajustement possible sans exception.** Dès que le partage réel s'écarte du type choisi (un
   week-end de mariage, un départ le samedi plutôt que le dimanche), il faut empiler des
   `CustodyException`. Le calendrier les affiche alors comme des **échanges exceptionnels** (bordure
   pointillée, source `exception`), alors qu'il s'agit du planning normal des vacances.
2. **Le type `custom` existe mais n'a pas d'écran.** Le moteur et l'API acceptent une attribution
   jour par jour (`params.assignments`), que le formulaire ne propose pas.
3. **Aucune validation à deux.** La règle s'applique immédiatement, par tout membre ayant
   `custody = edit`. L'autre parent découvre le planning une fois appliqué.
4. **Les contraintes ne sont notées nulle part.** Un camp de vacances, un mariage ou un séjour chez
   les grands-parents se négocient hors de l'application, alors qu'ils déterminent le découpage.

L'enjeu porte surtout sur les **vacances d'été** : huit à neuf semaines, plusieurs passages, des
contraintes des deux côtés.

---

## 1. Arbitrages rendus (2026-12-22)

| # | Question | Décision retenue | Alternative écartée |
|---|---|---|---|
| V-1 | La validation par l'autre parent est-elle obligatoire ? | **Non.** L'éditeur offre « Proposer à … » **et** « Appliquer sans proposition » (comportement actuel). | Validation imposée : bloquerait les familles où un seul parent utilise l'application. |
| V-2 | Contrainte portant sur un seul enfant (camp) | **Informative.** Elle s'affiche sur la frise et dans le fil, sans modifier la garde : `CustodyDay` reste unique par `(famille, date)`. | Garde par enfant : chantier à part sur le moteur, les statistiques et tous les écrans. |
| V-3 | Heure de passage | **Propre à chaque passage** du planning de vacances (« samedi 17 juillet à 14:00 »), avec repli sur l'heure de la famille. | Jours entiers uniquement : oblige à revenir aux exceptions pour un départ en journée. |
| V-4 | Modification d'un planning validé | **Nouvelle proposition** (ou nouvelle application directe). Le planning en vigueur reste appliqué tant que la nouvelle version n'est pas acceptée. Les `CustodyException` restent réservées aux imprévus ponctuels. | Édition libre après validation : viderait la validation de son sens. |

Décisions de conception complémentaires, prises pour rendre ces arbitrages implémentables :

- **V-5 — Qui propose, qui accepte.** Seuls les deux parents du rythme (`CustodyPattern.parentA` et
  `parentB`) proposent, répondent et acceptent. Les autres membres ayant `custody ≥ view` lisent le
  planning en vigueur, jamais le fil de proposition.
- **V-6 — Brouillon privé.** Un brouillon n'est visible que de son auteur tant qu'il n'est pas
  envoyé.
- **V-7 — Pas d'application directe pendant une discussion.** Tant qu'une proposition est ouverte,
  « Appliquer sans proposition » est refusé (`409`). Chacun des deux parents peut **clore la
  discussion** ; l'autre en est notifié.
- **V-8 — Contraintes et rôle `child`.** Les contraintes et le fil de proposition ne sont jamais
  visibles du rôle `child` (même raisonnement que M-3 de la refonte messagerie).

---

## 2. Modèle de données

### 2.1 `HolidayRule` : nouveau type `planned`

Le planning personnalisé reste porté par la `HolidayRule` de la période (relation 1-1 inchangée).
Les jours générés gardent donc la source `holiday` : **ni bordure pointillée, ni exception**, et la
priorité exception > vacances > base n'est pas touchée.

`HolidayRuleKind` gagne le cas `Planned = 'planned'`. Ses `params` :

```json
{
  "template": "fortnights",
  "firstSlot": "A",
  "handovers": [
    { "date": "2027-07-17", "time": "14:00" },
    { "date": "2027-07-31", "time": null },
    { "date": "2027-08-14", "time": "14:00" }
  ]
}
```

- `firstSlot` : le parent (`A` | `B`) chez qui la période commence.
- `handovers` : les **passages**, triés par date strictement croissante. Chaque passage bascule la
  garde vers l'autre parent. `time` (`HH:MM`) est l'heure de ce passage ; `null` renvoie à
  `CustodyPattern.handoverTime`.
- `template` : le modèle qui a servi à pré-remplir (`split_50_50` | `fortnights` |
  `alternating_weeks` | `by_month` | `fixed_parent` | `bespoke`). Purement indicatif (libellé
  d'affichage) ; le moteur ne lit que `firstSlot` et `handovers`.

Règles de validation (`RuleValidator`, `422` sinon) :

- `firstSlot` vaut `A` ou `B` ;
- chaque `date` est comprise dans `[startDate, endDate[` de la période (un passage le dernier jour
  n'a pas de sens : la sortie de vacances suit la convention habituelle) ;
- les dates sont uniques et croissantes ; `time` est `null` ou un `HH:MM` valide ;
- au plus 31 passages par période (garde-fou).

Avec deux parents, la liste de passages décrit **tout** planning possible. « Confier une plage à
l'autre parent » revient à supprimer ou ajouter des passages : l'éditeur s'en charge, pas le modèle.

Les quatre types existants et `custom` restent lus par le moteur tels quels (aucune migration de
données). Ils sont convertis en `planned` **à la première modification dans l'éditeur** : le
résultat de `HolidayRuleResolver::assignments()` est relu pour en déduire `firstSlot` et les
passages. `eve_alternating` garde son intérêt (alternance automatique d'une année sur l'autre) et
reste proposé comme modèle pour les vacances de Noël ; s'il est ensuite ajusté, il devient `planned`
pour cette période seulement.

### 2.2 Moteur : heure propre à un passage

`HolidayRuleResolver` expose, en plus de `assignments()`, la carte des heures de passage :

```php
/** @return array<string, int> 'Y-m-d' → minutes depuis minuit, pour les seuls jours de passage */
public function handoverMinutes(HolidayRuleKind $kind, array $params, …): array
```

- Pour `planned`, `assignments()` attribue à chaque jour `firstSlot` basculé autant de fois qu'il y
  a de passages de date **strictement antérieure**. Le jour du passage reste donc nominalement au
  parent sortant, ce qui est exactement la convention actuelle (« le parent du jour jusqu'à l'heure
  de transmission, celui du lendemain ensuite »).
- `CustodyGenerator::rebuildWindow()` passe aujourd'hui la même heure à tous les jours
  (`DaySegment::minutesOf($pattern->getHandoverTime())`). Il lit désormais l'heure du jour dans la
  carte, avec repli sur celle du rythme. `DaySegments::nominal()` n'a pas à changer de signature.
- Comme pour les autres règles, le calcul porte sur la **période complète**, jamais clampée à la
  fenêtre régénérée (idempotence).
- L'entrée en vacances et la sortie ne sont pas des passages : elles suivent la convention et
  l'heure de la famille, comme aujourd'hui.
- **Passé figé** : inchangé. Une nouvelle version ne peut modifier que les jours `≥ aujourd'hui` ;
  les passages déjà passés sont repris tels quels et verrouillés dans l'éditeur.

### 2.3 `HolidayProposal` et `HolidayProposalVersion`

Table `holiday_proposals` — une **discussion** sur le planning d'une période :

| Colonne | Type | Notes |
|---|---|---|
| `id` | uuid v7 | |
| `family_id` | FK `CASCADE` | scope famille |
| `school_holiday_id` | FK `CASCADE` | |
| `status` | enum `open` \| `accepted` \| `closed` | |
| `opened_by_id` | FK `Membership`, `SET NULL` | |
| `closed_by_id` | FK `Membership`, `SET NULL` | renseigné sur `closed` |
| `accepted_version_id` | FK version, `SET NULL` | renseigné sur `accepted` |
| `version` | int, `#[ORM\Version]` | verrou optimiste (acceptation et envoi concurrents) |
| `created_at`, `updated_at` | | `TimestampableTrait` |

Index unique partiel `(school_holiday_id) WHERE status = 'open'` : **une seule discussion ouverte
par période**. Les discussions terminées sont conservées (historique).

Table `holiday_proposal_versions` — un **aller** ou un **retour** :

| Colonne | Type | Notes |
|---|---|---|
| `id` | uuid v7 | |
| `proposal_id` | FK `CASCADE` | |
| `number` | int, nullable | attribué à l'envoi (1, 2, 3…) ; `null` pour un brouillon |
| `author_membership_id` | FK `Membership`, `SET NULL` | survit à l'anonymisation |
| `plan` | json | même schéma que `HolidayRule.params` du type `planned` |
| `note` 🔒 | `EncryptedStringType`, nullable | mot d'accompagnement, ≤ 500 caractères (borne en PHP) |
| `sent_at` | datetime, nullable | `null` = brouillon |

Contraintes : unique `(proposal_id, number)` ; unique partiel
`(proposal_id, author_membership_id) WHERE sent_at IS NULL` (un brouillon par auteur).

Un brouillon posé **sans discussion ouverte** (premier jet) crée la discussion à l'envoi seulement.
Pour le porter avant cela, `proposal_id` est nullable et la version référence alors directement
`school_holiday_id` ; l'envoi crée la `HolidayProposal` et y rattache la version.

« À qui le tour » n'est pas stocké : c'est le parent qui **n'est pas** l'auteur de la dernière
version envoyée.

### 2.4 `HolidayConstraint`

Table `holiday_constraints` :

| Colonne | Type | Notes |
|---|---|---|
| `id` | uuid v7 | |
| `family_id` | FK `CASCADE` | scope famille |
| `school_holiday_id` | FK `CASCADE` | |
| `author_membership_id` | FK `Membership`, `SET NULL` | |
| `child_id` | FK `Child`, `SET NULL`, nullable | `null` = toute la famille |
| `kind` | enum `stay` \| `event` \| `other` | pictogramme seulement (séjour ou camp, événement, autre) |
| `label` 🔒 | `EncryptedStringType` | ≤ 120 caractères (borne en PHP) |
| `start_date`, `end_date` | date | en clair ; la plage doit recouper la période |
| `needs_custody` | bool, défaut `false` | « Je souhaite avoir les enfants à ces dates » |

- **Aucun champ typé santé** : `kind` ne contient pas de valeur médicale et `label` est un texte
  libre. Le formulaire rappelle de ne pas y saisir d'information de santé.
- Aucun `ORDER BY` ni `WHERE` SQL sur `label` : le tri porte sur `start_date`.
- Une contrainte appartient à la **période**, pas à une version : elle reste visible d'un aller au
  retour suivant, et après validation.

**Conflit.** Une contrainte est en conflit quand `needs_custody` est vrai et qu'au moins un de ses
jours est attribué (parent majoritaire) à l'autre parent que son auteur dans le planning affiché.
Une contrainte sans `needs_custody` (camp, séjour) ne produit jamais de conflit. Le conflit est
**calculé**, jamais stocké, et **ne bloque rien** : il est signalé, avec une action de correction
proposée dans l'éditeur.

### 2.5 Registre des données personnelles

Deux entrées à ajouter (attribut `#[PersonalData]` + `backend/docs/registre-donnees.md`) :

| Champ | Catégorie | Finalité | Chiffré |
|---|---|---|---|
| `HolidayProposalVersion.note` | Contenu | Accompagner une proposition de planning de vacances | oui |
| `HolidayConstraint.label` | Contenu | Noter une contrainte à prendre en compte dans le planning | oui |

Base légale, durée et destinataires : alignés sur `Exchange.body` (exécution du contrat ; durée de
vie de la période ; les deux parents du rythme, plus les membres `custody ≥ view` hors rôle `child`
pour les contraintes).

### 2.6 Migration

Création des trois tables et de leurs index. Aucune reprise de données : les `HolidayRule`
existantes restent valides. Le test de cohérence du registre doit passer avec les deux nouveaux
champs.

---

## 3. Règles métier

### 3.1 États d'une période

L'état affiché est **dérivé**, jamais stocké :

| État | Condition | Libellé |
|---|---|---|
| `to_plan` | pas de règle, pas de discussion ouverte, période à venir | « À planifier » — le rythme habituel s'applique |
| `draft` | l'utilisateur a un brouillon non envoyé | « Brouillon » (vu de lui seul) |
| `awaiting_me` | discussion ouverte, dernière version envoyée par l'autre parent | « Votre réponse attendue » |
| `awaiting_other` | discussion ouverte, dernière version envoyée par moi | « En attente de {prénom} » |
| `planned` | une règle est en vigueur, pas de discussion ouverte | « Validé » ou « Appliqué par {prénom} » |
| `past` | période terminée | lecture seule |

Une période peut être à la fois `planned` et en discussion (modification d'un planning validé,
V-4) : l'état de discussion l'emporte à l'affichage, et la ligne précise « planning actuel
inchangé ».

### 3.2 Cycle d'une proposition

1. **Brouillon.** Un parent choisit un modèle, ajuste les passages, note ses contraintes. Rien n'est
   visible de l'autre parent, rien n'est appliqué.
2. **Envoi.** La version reçoit son numéro. La discussion passe (ou reste) à `open`. L'autre parent
   est notifié.
3. **Réponse.** L'autre parent peut :
   - **accepter** la dernière version (uniquement s'il n'en est pas l'auteur) ;
   - **modifier et renvoyer** : il part d'une copie de la dernière version, qui devient la version
     suivante ; un mot d'accompagnement est possible ;
   - **clore la discussion** sans accord.
4. **Acceptation.** Dans une seule transaction : la `HolidayRule` de la période est remplacée par
   une règle `planned` issue de la version acceptée, la discussion passe à `accepted`, l'audit est
   écrit, la fenêtre de la période est régénérée (`CustodyGenerator`, comme une modification de
   règle aujourd'hui) et le temps réel publié.
5. **Clôture sans accord.** La discussion passe à `closed`. Le planning en vigueur (règle
   précédente, ou rythme habituel) ne change pas.

Garde-fous :

- **Acceptation concurrente.** `accept` porte le numéro de version que l'utilisateur a sous les
  yeux. Si une version plus récente existe, `409` et l'écran se recharge.
- **Auteur de la dernière version.** Il ne peut pas accepter sa propre version (`403`). Il peut la
  remplacer par une nouvelle version (correction) ou clore.
- **Autre parent absent.** Si `parentB` (ou `parentA`) n'est pas un membre actif disposant d'un
  compte, « Proposer » est masqué : seule l'application directe reste.
- **Application directe (V-1).** `custody = edit` requis, comme aujourd'hui. Refusée (`409`,
  `custody.error.plan_in_discussion`) si une discussion est ouverte (V-7). Elle notifie l'autre
  parent (`custody_changed`, déjà existant) et s'affiche « Appliqué par {prénom} ».
- **Exceptions présentes.** Les `CustodyException` qui recoupent la période restent prioritaires.
  L'éditeur les dessine par-dessus la frise, non modifiables, avec la mention « exception — se gère
  depuis le calendrier ».
- **Dates de la période modifiées** (réimport officiel, édition manuelle). Les passages hors bornes
  sont ignorés par le moteur ; la période est signalée « planning à revoir » tant qu'elle n'a pas
  été rouverte dans l'éditeur.

### 3.3 Modèles de pré-remplissage

Un modèle **génère des passages**, que l'utilisateur ajuste ensuite. Paramètres communs : parent de
départ, jour de passage (défaut : `CustodyPattern.handoverWeekday`), heure de passage (défaut :
`handoverTime`).

| Modèle | Passages générés |
|---|---|
| `split_50_50` — moitié-moitié | un passage au milieu, ramené au jour de passage le plus proche |
| `fortnights` — quinzaines | un passage tous les 14 jours à partir du premier jour de passage |
| `alternating_weeks` — semaines alternées | un passage chaque semaine |
| `by_month` — juillet / août | un passage au jour de passage le plus proche du 1ᵉʳ du mois |
| `fixed_parent` — un seul parent | aucun passage |
| `bespoke` — sur mesure | aucun passage ; l'utilisateur les pose |

Dès qu'un passage est déplacé à la main, `template` passe à `bespoke` (le libellé affiché devient
« Sur mesure, d'après Quinzaines »).

### 3.4 Aperçu, décompte et écarts

Le serveur calcule, pour un `plan` donné, sans rien écrire :

- l'attribution jour par jour (mêmes classes que le moteur : `HolidayRuleResolver` puis
  `DaySegments`) ;
- le **décompte en jours entiers par parent**, crédités au parent majoritaire (règle de
  `CustodyStatsCalculator`, §2.4 du cdc) ;
- les **conflits** de contraintes (§2.4) ;
- l'**écart** avec une autre attribution (version précédente, ou planning en vigueur) : liste de
  plages « du … au … : chez X au lieu de Y ».

Un service unique `HolidayPlanPreviewer` sert l'éditeur, le fil et l'API : l'écran n'explique jamais
un planning autrement que le moteur ne le générera.

---

## 4. API (API Platform, scope `X-Family-Id`, Voter `custody`)

| Méthode | Route | Rôle | Droit |
|---|---|---|---|
| `GET` | `/families/{familyId}/holidays` | existant ; gagne `planState` (§3.1) | `view` |
| `GET` | `/holidays/{id}/plan` | règle en vigueur, discussion ouverte et ses versions, brouillon de l'appelant, contraintes, aperçu | `view` (fil et brouillon : parents du rythme) |
| `POST` | `/holidays/{id}/plan/preview` | aperçu d'un `plan` non enregistré (§3.4) | parent du rythme |
| `PUT` | `/holidays/{id}/plan/draft` | crée ou remplace le brouillon de l'appelant | parent du rythme |
| `DELETE` | `/holidays/{id}/plan/draft` | abandonne le brouillon | parent du rythme |
| `POST` | `/holidays/{id}/plan/versions` | envoie le brouillon (proposition ou réponse), `note` facultative | parent du rythme |
| `POST` | `/holidays/{id}/plan/accept` | accepte la version `number` | parent du rythme, non auteur |
| `POST` | `/holidays/{id}/plan/close` | clôt la discussion sans accord | parent du rythme |
| `PUT` | `/holidays/{id}/rule` | existant ; accepte `kind = planned` (application directe) | `edit` |
| `GET` `POST` | `/holidays/{id}/constraints` | liste, création | `view` hors `child` / parent du rythme |
| `PATCH` `DELETE` | `/holiday-constraints/{id}` | modification, suppression | auteur |

- Les envois, acceptations et clôtures acceptent `Idempotency-Key` (convention du Lot 6).
- Erreurs : clés `custody.error.*` (`plan_in_discussion`, `plan_version_outdated`,
  `plan_own_version`, `plan_handover_out_of_range`, `constraint_out_of_period`).
- **Contrat** : exporter l'OpenAPI et régénérer le client Dart (drift = CI rouge).

Autorisation : le Voter `custody` est étendu d'un attribut `HOLIDAY_PLAN_NEGOTIATE`, vrai pour les
seuls `parentA` et `parentB` du rythme de la famille active. La vérification se fait sur **chaque**
ressource (période, version, contrainte), jamais sur la seule route.

---

## 5. Sécurité, chiffrement, RGPD

- `note` et `label` chiffrés au repos (AES-256-GCM applicatif). Un dump SQL ne révèle que des dates
  et des identifiants.
- **Export RGPD** : les versions envoyées dont le membre est l'auteur, et ses contraintes.
- **Anonymisation** : `author_membership_id`, `opened_by_id`, `closed_by_id` passent à `NULL` ; le
  planning appliqué n'est pas touché.
- **Audit** (`AuditAction`) : `custody.plan.proposed`, `custody.plan.accepted`,
  `custody.plan.closed`, `custody.plan.applied` (application directe), `custody.constraint.created`
  et `custody.constraint.deleted`. Aucun contenu 🔒 dans le journal.
- **Purge** : une discussion et ses versions suivent la période (`CASCADE`). Les brouillons jamais
  envoyés sont supprimés 30 jours après la fin de la période (tâche planifiée existante de purge).

---

## 6. Temps réel (Mercure)

Topic existant `/families/{id}/custody`, complété :

- **version envoyée, discussion close** : `turbo-stream` de la ligne de période et du fil, délivré
  aux deux parents du rythme uniquement (topic privé par membre, comme les mots de la messagerie) ;
- **acceptation, application directe** : `refresh` du calendrier, déjà émis par la régénération ;
- **contrainte ajoutée ou retirée** : `turbo-stream` de la bande de contraintes.

Un brouillon ne publie rien.

---

## 7. Notifications (Lot 7 / Lot 11)

| Type | Destinataire | Canal |
|---|---|---|
| `holiday_plan_proposed` | l'autre parent, à chaque version envoyée | e-mail + push |
| `holiday_plan_accepted` | l'auteur de la version acceptée | e-mail + push |
| `holiday_plan_closed` | l'autre parent | e-mail + push |
| `custody_changed` (existant) | l'autre parent, sur application directe | inchangé |

- Catégorie `custody` de `NotificationPref` (pas de nouvelle préférence).
- **Sujets et titres génériques** (M-4) : « Camille vous propose un planning pour les vacances
  d'été ». Ni le mot d'accompagnement ni le libellé d'une contrainte ne partent dans un sujet
  d'e-mail ou une notification push.
- Lien profond vers la période (`/garde/vacances/{id}`, et son équivalent mobile).

---

## 8. Front web (Twig + Turbo + Stimulus)

Maquette de référence : `specs/design/planning-vacances.html`.

### 8.1 Structure

- **`/garde/vacances`** — liste des périodes à venir, une ligne par période avec son état (§3.1) et
  l'action attendue. Les périodes passées sont repliées (`<details>`).
- **`/garde/vacances/{id}`** — une seule page pour la période, dont le contenu dépend de l'état :
  éditeur (brouillon ou réponse), fil de proposition, ou planning validé en lecture.
- **Garde** : l'encart « périodes spéciales » renvoie vers la période ; les jours d'une période en
  discussion portent la mention « en discussion » dans la fiche du jour.
- **Paramètres › Garde › Vacances scolaires** : garde l'import officiel et l'ajout manuel d'une
  période ; le formulaire de règle en ligne est remplacé par un lien « Planifier ».
- **Accueil** : une carte « Votre réponse est attendue » tant qu'une version de l'autre parent est
  sans réponse.

### 8.2 Éditeur

Trois zones, dans cet ordre :

1. **Modèle** : puces de modèle, parent de départ, jour et heure de passage par défaut.
2. **Frise** : une barre continue par plage (couleurs `--slot-a` / `--slot-b`, initiale du parent
   toujours affichée, §8.1 du cdc), graduée par semaine. Sous la frise, une ligne par enfant et une
   ligne « Toute la famille » portent les contraintes ; une contrainte en conflit est signalée par
   une icône **et** un texte, jamais par la seule couleur.
3. **Passages** : la liste des passages (date, heure, « de X vers Y »), avec ajout et suppression.

**La liste des passages est la source de vérité du formulaire.** Chaque modification soumet le
formulaire dans un `<turbo-frame>` : le serveur recalcule frise, décompte, écarts et conflits
(`HolidayPlanPreviewer`). L'écran fonctionne donc sans JavaScript dédié et reste utilisable au
clavier.

Le glisser-déposer d'une limite sur la frise est une **amélioration progressive** : un contrôleur
Stimulus `holiday-plan` met à jour le champ date du passage correspondant puis soumet le cadre. Ses
libellés lui arrivent traduits par attributs `data-`.

Pied d'éditeur : « Enregistrer le brouillon », « Appliquer sans proposition » (confirmation), et
l'action principale « Proposer à {prénom} » (ou « Renvoyer à {prénom} » en réponse).

### 8.3 Fil de proposition

Une entrée par version envoyée, la plus récente en bas : auteur, date, mot d'accompagnement, et
**« Ce qui change »** par rapport à la version précédente (§3.4). La dernière version affiche sa
frise complète. Actions selon le tour : « Accepter la version N », « Modifier et renvoyer »,
« Clore la discussion ».

### 8.4 Planning validé

Frise en lecture, décompte, contraintes, et le bouton « Proposer une modification » (V-4), qui ouvre
l'éditeur pré-rempli avec le planning en vigueur. L'historique des discussions est replié.

### 8.5 CSS

Nouveau bloc `holiday-plan` dans `app.css`, en **CSS imbriqué natif** : modificateurs écrits
`&.holiday-plan__segment--a` (l'élément porte les deux classes), déclarations avant les règles
imbriquées, `@media` imbriqués dans le composant. Aucune nouvelle couleur : `--slot-a*`,
`--slot-b*`, `--linked` pour les contraintes, `--cat-health` pour un conflit.

---

## 9. Mobile (Flutter)

- **Garde › Vacances** : même liste d'états. Détail d'une période en trois sections (planning,
  contraintes, fil).
- **Éditeur** : frise verticale par semaine ; les passages s'éditent dans une feuille (date,
  heure). Pas de glisser-déposer en première version.
- **Aperçu** : toujours demandé au serveur (`/plan/preview`), pour ne pas dupliquer le moteur en
  Dart.
- **Hors ligne** : lecture du planning, des contraintes et du fil depuis le cache Drift. L'envoi,
  l'acceptation et la clôture exigent le réseau (pas d'outbox : une acceptation rejouée plus tard
  sur une version dépassée n'aurait pas de sens). Le brouillon et les contraintes passent par
  l'outbox existante.
- Client régénéré depuis l'OpenAPI ; libellés dans les ARB.

---

## 10. Hors périmètre (suites possibles)

- Garde par enfant (V-2).
- Échéance de réponse et relance automatique d'une proposition restée sans suite.
- Reconduction d'une année sur l'autre (« comme l'été dernier, parents inversés »).
- Lien automatique entre une contrainte et un événement de l'agenda.
- Plus de deux parents dans le rythme.

---

## 11. i18n

Toutes les chaînes passent par le traducteur, au format ICU, sous une racine propre :

- `holiday_plan.list.*`, `holiday_plan.editor.*`, `holiday_plan.thread.*`,
  `holiday_plan.constraint.*` pour les écrans ;
- `holiday_plan.state.*` pour les états (§3.1) et `holiday_plan.template.*` pour les modèles —
  racines transverses, réutilisées par la liste, la fiche du jour et les notifications ;
- `custody.error.*` pour les erreurs d'API ; `notif.holiday_plan_*` pour les e-mails et le push.

`HolidayPlanPreviewer` renvoie des **clés et des paramètres** (dates, prénoms), que le gabarit
résout : « du {start} au {end} : chez {to} au lieu de {from} » est une seule clé, jamais une
concaténation. Les libellés français en dur encore présents autour des vacances dans
`settings.html.twig`, `garde.html.twig` et `_garde_day.html.twig` (dont la table
`holidayRuleLabel`) sont externalisés au passage.

---

## 12. Tests et définition de fait

- **Unitaires** : `HolidayRuleResolver` (type `planned`, heure par passage, conversion des types
  historiques), `RuleValidator`, `HolidayPlanPreviewer` (décompte, écarts, conflits), modèles de
  pré-remplissage.
- **Moteur** : idempotence d'une régénération avec un planning `planned` ; exception par-dessus un
  planning de vacances ; passé figé ; heure de passage propre le jour du passage et heure de la
  famille les autres jours.
- **API** : cycle complet (brouillon, envoi, réponse, acceptation), `409` sur version dépassée,
  `403` sur sa propre version, `409` sur application directe pendant une discussion, brouillon
  invisible de l'autre parent, rien de visible pour le rôle `child`, scope famille.
- **Chiffrement** : un dump brut ne contient ni `note` ni `label` ; test de cohérence du registre.
- **E2E web (Playwright)** : un parent propose, l'autre modifie et renvoie, le premier accepte ; le
  calendrier affiche la période en source `holiday`, sans bordure d'exception.
- **Flutter** : écrans liste, détail et éditeur ; couverture ≥ 70 %.
- DoD générale : migrations, OpenAPI et client Dart à jour, i18n câblée, registre à jour, analyse
  statique propre, conformité au design system §8. `INSTALL.md` inchangé (aucune dépendance).

---

## 13. Découpage proposé

| Étape | Contenu | Livrable visible |
|---|---|---|
| 1 | Type `planned`, heure par passage dans le moteur, `HolidayPlanPreviewer`, modèles, API d'aperçu et d'application directe | aucun écran ; contrat OpenAPI |
| 2 | Web : liste des périodes, éditeur, planning validé, application directe ; externalisation des libellés vacances | un parent personnalise seul son planning d'été |
| 3 | Contraintes (modèle, API, bandes sur la frise, conflits) | les contraintes sont notées et signalées |
| 4 | Propositions (modèle, API, fil web, temps réel, notifications) | les allers-retours jusqu'à validation |
| 5 | Mobile : liste, détail, éditeur, fil | parité mobile |

Les étapes 1 et 2 répondent déjà au premier besoin (planning personnalisé sans exception) et
peuvent être livrées avant le reste.

---

## 14. Avancement

### Étape 1 — moteur, aperçu et application directe : livrée en code le 2026-12-22 (backend et client mobile généré)

Branche `feat/planning-vacances`, créée depuis `feat/refonte-messagerie`.

- **Type `planned`** : `HolidayRuleKind::Planned`, résolu par `HolidayRuleResolver` (`assignments()`
  et nouvelle `handoverMinutes()`), validé par `RuleValidator` contre les bornes de la période.
- **Moteur** : `CustodyGenerator` découpe le jour d'un passage à son heure propre, avec repli sur
  celle du rythme. Aucune migration (la colonne `kind` est une chaîne).
- **Modèles** : `HolidayPlanTemplates` (§3.3). Un premier bloc peut être écourté de trois jours au
  plus pour tomber sur le jour de passage.
- **Aperçu** : `HolidayPlanPreviewer` (jours comptés, plages, décompte, écarts, relecture d'une
  règle historique en passages) et `POST /holidays/{id}/plan/preview`.
- **Application directe** : `PUT /holidays/{id}/rule` accepte `kind = planned`.
- **Écrans existants** : libellé « Planning personnalisé » ajouté aux tables web et à l'ARB mobile,
  pour qu'une règle `planned` ne s'affiche pas sous son nom technique.

Écarts et reports :

- L'aperçu exige `custody = edit`. L'attribut `HOLIDAY_PLAN_NEGOTIATE` (parents du rythme) arrive
  avec les propositions, à l'étape 4.
- L'aperçu ne renvoie pas encore les conflits de contraintes (étape 3), ni les exceptions qui
  recoupent la période (étape 2, avec l'éditeur).
- Sur l'été de la maquette (3 juillet → 31 août, passages le samedi), le modèle « Quinzaines » pose
  **quatre** passages (17 et 31 juillet, 14 et 28 août) ; la maquette n'en dessine que trois.
- `GET /holidays/{id}/plan` et `planState` ne sont pas exposés : ils n'ont de sens qu'avec les
  discussions (étape 4).

### Étape 2 — écran web : livrée en code le 2026-12-22

- **Pages** : `/garde/vacances` (liste, périodes passées repliées) et `/garde/vacances/{id}`
  (planning en vigueur en lecture, ou éditeur) — `HolidayPlanController`.
- **Éditeur** : formulaire `GET` rechargé dans un `<turbo-frame>` (`HolidayPlanForm` relit l'état
  depuis la chaîne de requête, `HolidayPlanFrise` calcule la géométrie). Modèles, parent de départ,
  passages datés avec heure propre, ajout et retrait, décompte, « ce qui change », exceptions
  dessinées par-dessus. Les passages déjà passés sont verrouillés.
- **Stimulus `holiday-plan`** : soumission au changement d'un champ, glisser d'une limite sur la
  frise, application par `PUT /api/holidays/{id}/rule`. Libellés reçus par attributs `data-`.
- **Liens** : bouton « Planning des vacances » dans l'en-tête de Garde, périodes cliquables dans
  « Périodes spéciales », lien « Personnaliser » dans Paramètres › Vacances scolaires.
- **i18n** : racine `holiday_plan.*` et `format.weekday.*` ; les libellés de vacances de
  `settings.html.twig`, `garde.html.twig` et `_garde_day.html.twig` passent par le traducteur, et la
  table `holidayRuleLabel` a disparu.
- **CSS** : bloc `holiday-plan` imbriqué dans `app.css`, sans couleur nouvelle.

Écarts et reports :

- **Le formulaire de règle rapide reste dans Paramètres** (§8.1 prévoyait de le remplacer par un
  lien). `eve_alternating` n'a pas encore d'équivalent dans l'éditeur : le retirer aurait supprimé
  la seule façon de poser des réveillons en alternance.
- **Pas de carte d'accueil ni de mention « en discussion »** : elles n'ont de sens qu'avec les
  propositions (étape 4). De même, le bouton du planning validé s'appelle « Modifier le planning »
  et applique directement ; il deviendra « Proposer une modification » à l'étape 4.
- **Modèle « Juillet / août »** libellé « Mois par mois » : il vaut pour toute période à cheval sur
  deux mois.
- **Messages de confirmation de `garde_controller.js`** (import, ajout de période, règle rapide)
  toujours en dur dans le JavaScript : hors du périmètre « gabarits » de cette étape.
- **Pas de temps réel sur la page** : elle ne s'abonne pas au topic `custody`. Sans effet tant que
  l'application est le fait d'un seul parent ; à brancher avec les propositions.
- **E2E** : le parcours est ajouté à `web-e2e/tests/lot3-garde-advanced.spec.ts` mais **n'a pas été
  exécuté** (le script local arrête le serveur de développement déjà en cours). Le glisser sur la
  frise n'est couvert par aucun test.

### Étape 3 — contraintes : livrée en code le 2026-12-23

- **Modèle** : `HolidayConstraint` (`label` 🔒, `kind` `stay`/`event`/`other`, dates, enfant
  facultatif, `needs_custody`), migration `Version20261222225138`, entrée de registre, export RGPD
  (`holidayConstraints`), actions d'audit `custody.constraint.created` / `.deleted`.
- **API** : `GET` `POST /holidays/{id}/constraints`, `PUT` `DELETE /holiday-constraints/{id}`.
  Lecture `custody` ≥ view hors rôle enfant (`CustodyAccess::readPlanning`) ; écriture réservée aux
  deux parents du rythme (`CustodyAccess::negotiate`, qui servira aussi aux propositions).
- **Conflits** : `HolidayConstraintConflicts`, renvoyés par l'aperçu (`conflicts`) et affichés sur
  la page, en lecture comme dans l'éditeur où ils suivent le planning saisi.
- **Web** : couloirs sous la frise (un par enfant concerné, puis « Toute la famille »), carte
  « Contraintes à prendre en compte » avec liste, retrait et saisie ; Stimulus
  `holiday-constraints`. Le prénom d'un enfant n'est affiché qu'à qui peut lire les fiches enfants.
- **Contrat** : OpenAPI réexporté, client Dart régénéré (dossier `holiday_constraint/`).

Écarts et reports :

- **`PUT` au lieu de `PATCH`** (§4) : le remplacement complet évite l'ambiguïté d'un `childId`
  absent (inchangé ?) ou `null` (toute la famille). Le web n'offre pas la modification : on retire
  et on recrée.
- **Contrainte orpheline** : quand son auteur a quitté la famille, l'un ou l'autre parent du rythme
  peut la retirer (§4 ne prévoyait que l'auteur, ce qui la rendait indélébile). Elle ne produit
  plus de conflit.
- **Pas d'action de correction proposée** sur un conflit (§2.4) : il est signalé, à l'utilisateur
  de déplacer le passage.
- **Pas de temps réel** (§6) : ajouter ou retirer une contrainte ne pousse rien ; l'autre parent la
  voit au rechargement. À brancher avec les propositions (étape 4), comme le reste de la page.
- **Sans planning affiché, pas de couloirs** : tant qu'aucun modèle n'est choisi, les contraintes
  n'apparaissent que dans la liste.
- **Période passée** : l'écran masque la saisie, l'API ne la refuse pas.

### Étape 4 — propositions : livrée en code le 2026-12-23

- **Modèle** : `HolidayProposal` (statut, verrou optimiste, une seule discussion ouverte par
  période) et `HolidayProposalVersion` (`plan`, `note` 🔒), migration `Version20261222230303`,
  entrée de registre, export RGPD (`holidayPlanVersions`).
- **Cycle** (`HolidayPlanNegotiation`) : envoi d'une version, acceptation de la version que l'on a
  sous les yeux (`409` si dépassée, `403` sur sa propre version), clôture sans accord. Seule
  l'acceptation remplace la règle et relance la génération.
- **API** : `GET /holidays/{id}/plan` (état vu par l'appelant, planning en vigueur, discussion pour
  les deux parents du rythme), `POST …/plan/versions`, `…/plan/accept`, `…/plan/close`.
  `PUT /holidays/{id}/rule` répond `409` (`plan_in_discussion`) tant qu'une discussion est ouverte.
- **Notifications** : `holiday_plan_proposed`, `_accepted`, `_closed`, adressées au seul autre
  parent, e-mail et push, catégorie `custody`. La file ne transporte que des identifiants et le nom
  de la période ; le lien mène à `/garde/vacances/{id}`.
- **Audit** : `custody.plan.proposed`, `.accepted`, `.closed` (identifiants et numéro de version).
- **Web** : fil des versions (mot, frise, décompte, écarts avec la version précédente), « Accepter
  ce planning », « Modifier et répondre », « Clore sans accord » ; l'éditeur offre « Proposer à … »
  avec un mot facultatif, et « Appliquer sans proposition » hors discussion. La liste affiche
  « Votre réponse est attendue » ou « En attente de … ». Hors édition, la page se recharge sur le
  signal temps réel de la garde.

Écarts et reports :

- **Pas de brouillon côté serveur** (§2.3, §4 : `PUT`/`DELETE …/plan/draft`, V-6). Sur le web, le
  brouillon est l'URL de l'éditeur, privée par nature ; `POST …/plan/versions` reçoit directement
  le planning. Le brouillon persistant, sa purge à 30 jours et l'état `draft` sont à reprendre avec
  le mobile (étape 5), qui en a besoin hors ligne.
- **Pas d'attribut de Voter `HOLIDAY_PLAN_NEGOTIATE`** (§4) : la même règle vit dans
  `CustodyAccess::negotiate()`, appelée par chaque processeur sur la période de la famille active.
- **Temps réel** (§6) : un simple `refresh` sur le topic garde de la famille, sans contenu, au
  lieu de `turbo-stream` ciblés sur un topic privé par membre. La page relue ne montre le fil
  qu'aux deux parents ; les autres abonnés du topic apprennent seulement que quelque chose a bougé.
- **`planState` absent de `GET /families/{id}/holidays`** (§4) : l'état se lit période par période
  sur `GET /holidays/{id}/plan`.
- **Non faits** : carte « Votre réponse est attendue » sur l'Accueil, mention « en discussion »
  dans la fiche du jour de Garde, signalement « planning à revoir » après un changement de dates
  (§3.2), action d'audit `custody.plan.applied` (l'application directe reste journalisée
  `custody.rule.updated`), libellé « Appliqué par {prénom} ».
- **Passé figé** : l'éditeur verrouille les passages déjà passés, le serveur ne le vérifie pas ; le
  moteur ne réécrit de toute façon pas les jours passés.
- **Membre avec `custody = edit` hors rythme** : il ne voit pas la discussion, et son application
  directe est refusée avec le message « une proposition est en cours ».

### Étape 5 — mobile et brouillon : livrée en code le 2026-12-31

- **Brouillon côté serveur** (V-6, reporté de l'étape 4) : entité `HolidayPlanDraft` (un par parent
  et par période, `note` 🔒), `PUT`/`DELETE /holidays/{id}/plan/draft`, champ `draft` de
  `GET /holidays/{id}/plan`, état `draft`. Privé à son auteur : ni audit de contenu, ni
  notification, ni signal temps réel. Il disparaît à l'envoi d'une version par son auteur, à
  l'acceptation (pour les deux parents), ou après trente jours sans modification
  (`PurgeStaleHolidayDrafts`, quotidien). Export RGPD (`holidayPlanDrafts`) et registre à jour ;
  migration `Version20261231020142`.
- **`planState` dans `GET /families/{id}/holidays`** (écart de l'étape 4 levé) : l'état de chaque
  période vu par l'appelant, pour que la liste mobile n'ait pas un appel par période.
- **Mobile — liste** : chaque carte de vacances de l'onglet Garde porte l'état quand il appelle un
  geste (« À planifier », « Brouillon », « Votre réponse est attendue », « En attente de … ») et
  ouvre l'écran de la période.
- **Mobile — période** (`HolidayPlanScreen`) : planning en vigueur lu tranche par tranche, fil de
  la proposition (mot, décompte, écarts), « Accepter ce planning », « Modifier et répondre » ou
  « Corriger ma proposition », « Clore sans accord », carte de brouillon (reprendre, abandonner),
  contraintes (lecture, ajout dans une feuille avec le rappel « aucune donnée de santé », retrait
  des siennes).
- **Mobile — éditeur** (`HolidayPlanEditorScreen`) : modèle de départ, parent de départ, frise par
  semaine du lundi au dimanche (teinte **et** initiale du parent, jour de passage cerclé), passages
  édités dans une feuille (date, heure propre ou habituelle), décompte, conflits et écarts venus
  de l'aperçu serveur. « Proposer à … »/« Envoyer à … » avec un mot, « Enregistrer le brouillon »,
  « Appliquer sans proposition » hors discussion.
- **Hors ligne** : planning, fil et contraintes relus depuis le cache (bandeau « dernier état
  connu », gestes retirés) ; brouillon et ajout de contrainte mis en file dans l'outbox avec la
  même `Idempotency-Key` ; envoi, acceptation, clôture et application exigent le réseau.

Écarts et reports :

- **Table dédiée plutôt que version sans numéro** (§2.3) : le brouillon vit dans
  `holiday_plan_drafts`, pas dans `holiday_proposal_versions` avec `number`/`sent_at` nuls. Les
  versions restent immuables et leur numérotation simple ; un premier jet n'a pas besoin d'une
  discussion pour exister.
- **Le web ignore le brouillon** : il ne le lit ni ne l'écrit, et sa liste n'affiche pas l'état
  `draft`. Un brouillon enregistré sur mobile ne se reprend que sur mobile ; il disparaît tout de
  même si son auteur envoie une version depuis le web.
- **L'éditeur a besoin du réseau** : l'aperçu est toujours calculé par le serveur (§9), donc
  éditer hors ligne ne montre ni frise ni décompte à jour. Seul l'enregistrement du brouillon
  part hors ligne.
- **Pas d'effet optimiste** : une contrainte ou un brouillon en file n'apparaît à l'écran qu'après
  synchronisation (message « en attente de synchro »), contrairement aux événements d'agenda.
- **Retrait de contrainte et abandon de brouillon** : réseau obligatoire, pas d'outbox.
- **Pas de temps réel mobile** : l'écran se relit au tirage ou après un geste ; l'onglet Garde
  mobile n'écoute pas Mercure. Une notification push de proposition ouvre l'onglet Garde, pas
  directement la période.
- **Lecture sans frise** : hors de l'éditeur, un planning se lit en tranches datées (lisibles hors
  ligne) ; la frise jour par jour n'existe que dans l'éditeur, où l'aperçu est disponible.
- **Modèles** : le jour et l'heure des passages d'un modèle sont ceux du rythme ; l'éditeur mobile
  ne propose pas de les changer avant de dérouler le modèle (le web le fait).
