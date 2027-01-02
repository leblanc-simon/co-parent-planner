# Tarification : étude et conception (2027-01-02)

> **Statut : proposition, rien n'est codé.** Les arbitrages à rendre sont au §7.
> Prix relevés le 2027-01-02. « Officiel » = lu sur la page de l'éditeur ; « tiers » = repris d'un
> comparatif, lui-même publié par un concurrent.

## 1. Recommandation

| Sujet | Proposition |
|---|---|
| Modèle | Gratuit permanent + **Premium** |
| Prix | **5,99 €/mois ou 49 €/an**, pour toute la famille |
| Qui paie | **Un seul parent** ; l'autre parent, les enfants et les proches n'ont rien à payer |
| Essai | 30 jours de Premium, sans carte, à la création de la première famille |
| Paiement | Stripe, **sur le web uniquement** au lancement |
| Gratuit à vie | Droit attaché **à la personne**, accordé par commande ou par code, **sans passer par Stripe** |

## 2. Les concurrents

### 2.1 Marché francophone

| Application | Prix | Payé par | Gratuit / essai | Source |
|---|---|---|---|---|
| [2houses](https://www.2houses.com/fr/prix) | 169,99 $/an ; **99 €/an** selon des tiers | famille | essai 14 j, pas de gratuit | officiel en $, [tiers](https://copareo.com/blog/meilleures-applications-coparentalite-comparatif-2025) en € |
| [Kiido](https://www.kiido.fr/) | dès 9,99 €/mois, engagement annuel | un parent | gratuit limité à 10 messages/jour, dépenses incluses ; essai 10 j | officiel |
| [Copareo](https://copareo.com/) | 6,90 € le premier mois, puis 19,90 €/mois | non précisé | diagnostic gratuit | officiel |
| [Mental Loadless](https://mentalloadless.com/fr/pricing) | Famille 12,99 €/mois ou 129,99 €/an | famille | gratuit limité | officiel |
| [Tribe Family](https://mytribefamily.com/) | 4,99 €/mois ou 39 €/an | un parent | gratuit limité à 4 comptes | officiel |
| [MyFamiliz](https://myfamiliz.com) | 2,99 €/mois ; 32,99 €/an selon un tiers | non précisé | téléchargement gratuit | officiel (mois) |

Kiido est le concurrent le plus proche : garde, messages, dépenses, et un seul parent paie. Tribe
Family et MyFamiliz sont d'abord des organiseurs familiaux.

Non obtenus : Easy2Family, FamilyFacile et Share-Kids (sites injoignables), et le prix de 2houses en
euros sur son propre site. **À relever depuis la France avant de figer le prix.**

### 2.2 Marché américain et organiseurs familiaux

| Application | Prix (officiel) | Payé par |
|---|---|---|
| [OurFamilyWizard](https://www.ourfamilywizard.com/plans-and-pricing) | 110 à 299,88 $/an | **chaque parent** |
| [TalkingParents](https://talkingparents.com/pricing) | 7 / 16 / 32 $/mois | chaque parent |
| [AppClose](https://appclose.com/pricing) | 7,99 $/mois, 83,88 $/an | par compte |
| [Custody X Change](https://www.custodyxchange.com/signedup/pricing.php) | 72 ou 144 $/an | par personne |
| [Cozi](https://www.cozi.com/) | gratuit ; Gold 39 $/an | famille |
| [FamilyWall](https://www.familywall.com/) | gratuit ; 44,99 $/an | famille |

### 2.3 Ce que j'en retiens

- **Deux repères de prix** : 39 à 45 par an pour un organiseur familial, environ 100 € et plus pour
  un outil de coparentalité. 49 € se place juste au-dessus du premier, à la moitié du second.
- **Un seul payeur est un argument fort.** Deux parents qui se parlent mal ne se mettront pas
  d'accord pour payer chacun leur part.
- **AppClose et TalkingParents ont quitté le gratuit en 2026** (d'après des comparatifs tiers). Un
  gratuit trop généreux semble difficile à tenir : il doit donner envie du Premium.
- Les acteurs américains vendent surtout de la valeur **juridique** (registres, exports). Un export
  PDF de l'historique serait le meilleur argument Premium à ajouter ; il n'existe pas encore.

## 3. Ce qui est gratuit, ce qui est payant

| Gratuit, sans limite | Premium |
|---|---|
| Garde : rythme, exceptions, règles de vacances simples | **Dépenses partagées** |
| Agenda, enfants, notes | **Planning des vacances négocié à deux** |
| Messages et décisions | **Familles liées** et overlay |
| Notifications, mobile, hors ligne | Plus tard : export PDF, pièces jointes |
| Export et effacement RGPD | |

La base gratuite doit rester réellement utilisable : sans l'autre parent, le produit ne vaut rien, et
il ne viendra pas si c'est payant. Limiter les messages, comme Kiido, est à écarter : ils portent des
informations sur les enfants.

**Fin du Premium : rien n'est supprimé ni masqué.** Les données passent en lecture seule. On peut
toujours solder ou supprimer une dépense, retirer un lien de famille, et un planning de vacances
accepté reste appliqué. Un parent ne doit pas pouvoir priver l'autre de ses données en résiliant.

## 4. Ce que ça rapporte

Carte standard de l'EEE, [tarifs Stripe](https://stripe.com/fr/pricing) : 1,5 % + 0,25 €, plus 0,7 %
pour la gestion des abonnements.

| Formule | Frais Stripe | Net sans TVA | Net si TVA à 20 % |
|---|---|---|---|
| 49 €/an | 1,33 € (2,7 %) | 47,67 € | 39,50 € |
| 5,99 €/mois | 0,38 € (6,4 %) | 5,61 €, soit 67 €/an | 4,61 €, soit 55 €/an |

| Familles payantes (annuel) | Net sans TVA | Net si TVA à 20 % |
|---|---|---|
| 100 | 4 767 € | 3 950 € |
| 500 | 23 835 € | 19 750 € |
| 1 000 | sans objet (seuil dépassé) | 39 500 € |

- Avant charges sociales, impôt et hébergement.
- La franchise de TVA s'arrête à [37 500 € de services](https://www.legalplace.fr/guides/plafond-auto-entrepreneur/)
  (source non officielle), soit **environ 765 abonnements annuels**. Afficher des prix TTC dès le
  départ évite d'avoir à les augmenter ce jour-là.
- Mettre l'annuel en avant : frais plus faibles, et 32 % d'économie pour le client.
- Stripe Managed Payments (Stripe devient le vendeur et gère la TVA) coûte 3,5 % de plus : inutile
  tant que la vente se limite à la France.

## 5. Mise en place technique

### 5.1 Principe : le droit suit la personne, la famille en profite

> Une famille est Premium si **au moins un de ses membres actifs de rôle `parent`** détient un droit
> Premium en cours.

- Un parent qui a une famille séparée **et** une famille recomposée ne paie qu'une fois.
- Un compte gratuit à vie le reste, même s'il change de famille.
- Si le payeur s'en va, l'autre parent peut reprendre l'abonnement ; les données n'ont pas bougé.
- L'écran d'achat prévient quand la famille est déjà couverte, pour éviter de payer deux fois.

### 5.2 Modèle de données

| Entité | Champs principaux |
|---|---|
| `PremiumGrant` | `user`, `source` (`trial`, `lifetime`, `gift`), `starts_at`, `ends_at` (**null = à vie**), `revoked_at`, `granted_by`, `access_code` |
| `Subscription` | `user`, `provider`, identifiants client et abonnement, `status`, `interval`, `current_period_end`, `cancel_at_period_end` |
| `AccessCode` | `code_hash`, `grants` (à vie ou N mois), `max_uses`, `uses`, `expires_at`, `label` |
| `BillingEvent` | `provider_event_id` unique, `type`, `processed_at` |

`provider` permet d'ajouter Apple ou Google plus tard sans migration de fond. Aucune donnée de carte
ne passe par nos serveurs.

### 5.3 Contrôle d'accès

- `PremiumResolver::isPremium(Family)` : seule source de vérité. Il ne lit que notre base, jamais
  Stripe pendant une requête.
- `PremiumGate::require(Family, PremiumFeature)` est appelé **après** le scope famille, le module et
  le Voter. L'offre commerciale n'est pas un droit : elle n'entre ni dans les Voters ni dans
  `Membership::effectiveLevel()`, qui ferait disparaître l'onglet au lieu de le passer en lecture.
- Points de passage :
  - dépenses : `CreateExpenseProcessor`, `SendReminderProcessor`, `UpdateExpenseProcessor` (sauf pour solder) ;
  - vacances : `HolidayPlanDraftProcessor`, `HolidayPlanActionProcessor` (sauf refus et retrait) ;
  - liens : `CreateLinkProcessor`, `ActivateLinkProcessor`.
- **Refus en `403` avec un type `premium-required`, pas en `402`.** L'outbox mobile traite 403 comme
  définitif, alors qu'un code absent de sa liste (`outbox_service.dart`), comme 402, resterait en
  attente et serait rejoué sans fin.
- `FamilyResource` expose `premium` et `premiumUntil` ; régénérer le contrat et le client Dart.
- `BILLING_ENABLED=false` rend tout le monde Premium : on livre le code sans effet, puis on ouvre.

### 5.4 Parcours Stripe

1. L'utilisateur choisit sa formule sur `/abonnement`. Le serveur crée une session Checkout et
   **renvoie son URL en JSON** ; un contrôleur Stimulus y navigue. Un formulaire redirigé vers Stripe
   serait bloqué par notre CSP (`form-action 'self'`).
2. Stripe encaisse sur sa propre page.
3. Stripe appelle `POST /api/billing/stripe/webhook`, route publique dont la **signature** est
   vérifiée et qui doit précéder la règle générique `^/api` de `security.yaml`. L'événement est
   dédupliqué par `BillingEvent`, puis traité par Messenger.
4. Le traitement relit l'abonnement chez Stripe plutôt que de croire l'événement : l'ordre d'arrivée
   n'a alors plus d'importance.
5. Moyen de paiement, factures et résiliation passent par le portail client Stripe.

Échec de paiement : 14 jours de grâce, puis lecture seule. Une tâche quotidienne rapproche notre base
de Stripe, au cas où un webhook se perdrait.

### 5.5 Comptes gratuits à vie

**Par commande**, pour quelqu'un déjà inscrit :

```bash
php bin/console app:premium:grant personne@exemple.fr --lifetime
php bin/console app:premium:revoke personne@exemple.fr
php bin/console app:premium:list --source=lifetime
```

**Par code**, pour quelqu'un qui n'a pas encore de compte, ou pour un groupe (testeurs, association) :

```bash
php bin/console app:premium:code --lifetime --max-uses=10 --expires=2027-06-30 --label="Bêta"
```

Le code s'affiche une seule fois (seule son empreinte est stockée) et se saisit sur `/abonnement`.
Les essais sont limités en débit, et la dernière utilisation est prise sous verrou.

- **Pourquoi pas un coupon Stripe à 100 % ?** C'est possible (`duration=forever`), mais cela crée un
  client et un abonnement chez Stripe pour quelqu'un qui ne paie rien, et le droit dépendrait de
  Stripe. Chez nous, « à vie » est une ligne avec `ends_at = null`.
- **Le code ne se saisit que sur le web.** Apple interdit de débloquer des fonctions par un mécanisme
  maison comme une clé de licence (règle
  [3.1.1](https://developer.apple.com/app-store/review/guidelines/)).
- Attribution et retrait sont journalisés dans `AuditLog`. Si la personne a déjà un abonnement
  payant, la commande le signale et propose de l'arrêter.
- Un écran d'administration pourra suivre, sur `/api/admin` et son authentification renforcée. La
  commande suffit pour démarrer.

### 5.6 Applications mobiles

| | Règle | Conséquence |
|---|---|---|
| Android | Google [accepte les apps](https://support.google.com/googleplay/android-developer/answer/10281818) qui donnent accès à un service payé ailleurs | rien à vendre dans l'app |
| iOS | L'accès à un abonnement acheté ailleurs suppose en principe de le vendre **aussi** en achat intégré (3.1.3(b)) ; l'UE ouvre les [offres externes](https://developer.apple.com/support/apps-in-the-eu/) | **risque de refus, à lever avant d'ouvrir les ventes** |

Commissions Apple dans l'UE, au taux réduit (petites entreprises) : 15 % en achat intégré, 10 % sur
les ventes faites dans les 7 jours suivant un clic sur un lien externe. Sur un abonnement à 49 €,
l'achat intégré coûterait environ 7 €, contre 1,33 € avec Stripe.

Proposition : limiter l'app iOS aux stores de l'UE, accepter les conditions UE, ne mettre ni prix ni
bouton d'achat dans l'app, et poser la question à Apple avant soumission. En cas de refus, ajouter
l'achat intégré iOS (lot T4).

### 5.7 RGPD et obligations

- Entrées de registre pour les quatre entités ; Stripe ajouté comme destinataire.
- `Anonymizer` doit **résilier l'abonnement Stripe** : sinon un compte effacé continuerait d'être
  débité. Les pièces comptables se conservent 10 ans, donc hors effacement.
- La purge des comptes inactifs doit épargner un compte dont l'abonnement court encore.
- [Résiliation en ligne](https://www.inc-conso.fr/content/la-resiliation-des-abonnements-et-contrats-renouvelables-en-trois-clics)
  accessible en permanence, même hors connexion ; le portail Stripe seul risque de ne pas suffire.
- Abonnement annuel : prévenir le client par e-mail avant chaque reconduction.
- Rétractation de 14 jours. Une fonction de rétractation en ligne semble exigée depuis le
  19 juin 2026 (directive 2023/2673) ; je n'ai pas pu lire le texte officiel.
- CGV, mentions légales et médiateur de la consommation à prévoir. **Les points juridiques sont à
  faire valider** ; je ne les ai pas vérifiés sur des sources officielles.

## 6. Découpage

| Lot | Contenu | Résultat |
|---|---|---|
| **T1** Droits | `PremiumGrant`, `AccessCode`, `PremiumResolver`, commandes, `BILLING_ENABLED` | comptes à vie créables, aucun effet visible |
| **T2** Verrous | `PremiumGate`, lecture seule, essai 30 jours, écrans web et mobile | offre complète, sans paiement |
| **T3** Stripe | Checkout, webhooks, portail, résiliation, e-mails, RGPD, CGV | ouverture des ventes |
| **T4** Achat intégré iOS | seulement si Apple l'exige | |

T1 et T2 ne demandent ni compte Stripe ni statut juridique. Avant T3, il faut une structure pouvant
facturer, un compte Stripe et des CGV.

Tests indispensables : fin d'essai, payeur qui quitte la famille, webhook reçu deux fois ou dans le
désordre, code épuisé par deux personnes en même temps, compte effacé avec un abonnement actif,
saisie hors ligne rejouée après la fin du Premium.

## 7. Arbitrages à rendre

| # | Question | Proposition |
|---|---|---|
| 1 | Prix | 5,99 €/mois, 49 €/an |
| 2 | Contenu du Premium | dépenses, vacances à deux, familles liées |
| 3 | Comptes existants à l'ouverture | gratuits à vie, en remerciement |
| 4 | « À vie » couvre-t-il toutes les familles de la personne ? | oui |
| 5 | iOS au lancement | UE seule, sans achat intégré, après avis d'Apple |
