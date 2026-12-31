<?php

declare(strict_types=1);

namespace App\Tests\Functional\Web;

use App\Entity\Child;
use App\Entity\CustodyDay;
use App\Entity\CustodyPattern;
use App\Entity\Exchange;
use App\Entity\Family;
use App\Entity\Membership;
use App\Entity\Message;
use App\Entity\Right;
use App\Entity\User;
use App\Enum\CustodyDaySource;
use App\Enum\CustodyPatternKind;
use App\Enum\ExchangeStatus;
use App\Enum\ExchangeType;
use App\Enum\FamilyType;
use App\Enum\MembershipRole;
use App\Enum\MembershipStatus;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Enum\UserStatus;
use App\Repository\ExchangeReadRepository;
use App\Repository\MessageRepository;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\KernelBrowser;
use Symfony\Bundle\FrameworkBundle\Test\WebTestCase;
use Symfony\Component\Clock\Clock;
use Symfony\Component\PasswordHasher\Hasher\UserPasswordHasherInterface;

/**
 * Liste « Reste à traiter » de `specs/revue-web-desktop-2026-07.md` — finitions P2/P3.
 *
 * Elles ont un point commun : chacune fait **dire à l'écran quelque chose de faux ou de vide** —
 * un libellé que rien n'associe à son champ, un badge qui emprunte la couleur d'un parent, un
 * marqueur sans légende, un volet qui demande de sélectionner ce qui n'existe pas.
 */
final class WebFinishingTouchesTest extends WebTestCase
{
    private const string PASSWORD = 'CorrectHorse42!';

    // ───────────────────────── Accessibilité ─────────────────────────

    /** Lien d'évitement (WCAG 2.4.1) : la barre latérale porte huit liens, retraversés à chaque page. */
    public function testSkipLinkTargetsTheMainContent(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $this->login($client);

        $crawler = $client->request('GET', '/');
        self::assertResponseIsSuccessful();
        $skip = $crawler->filter('a.skip-link');
        self::assertSame(1, $skip->count());
        self::assertSame('#main', $skip->attr('href'));
        self::assertSame(1, $crawler->filter('main#main')->count());
    }

    /** Le sélecteur de famille annonce son état et sa nature (il n'annonçait rien). */
    public function testFamilySwitcherAnnouncesItsState(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $this->login($client);

        $crawler = $client->request('GET', '/');
        $button = $crawler->filter('.family-select__button');
        self::assertSame('false', $button->attr('aria-expanded'));
        self::assertSame('true', $button->attr('aria-haspopup'));
        self::assertSame('menu', $crawler->filter('.family-select__menu')->attr('role'));
        // `hidden` plutôt qu'une classe : l'état est le même pour l'œil et pour l'assistance.
        self::assertNotNull($crawler->filter('.family-select__menu')->attr('hidden'));
    }

    /**
     * Panneau d'édition d'un événement : chaque libellé était posé avant son champ, sans `for` et
     * sans l'envelopper — rien ne les associait (WCAG 1.3.1/4.1.2).
     */
    public function testEventEditionLabelsAreBoundToTheirField(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $this->seedEvent();
        $this->login($client);

        $crawler = $client->request('GET', '/agenda');
        self::assertResponseIsSuccessful();

        $panel = $crawler->filter('form.agenda-edit')->first();
        self::assertGreaterThan(0, $panel->count(), 'Aucun panneau d\'édition rendu.');
        $labels = $panel->filter('label')->each(
            static fn ($node): array => ['for' => (string) $node->attr('for'), 'text' => trim($node->text())],
        );
        self::assertNotEmpty($labels);
        foreach ($labels as $label) {
            self::assertNotSame('', $label['for'], 'Un libellé du panneau d\'édition n\'est lié à aucun champ.');
            self::assertSame(
                1,
                $crawler->filter('#'.$label['for'])->count(),
                \sprintf('Le libellé « %s » désigne un champ inexistant (%s).', $label['text'], $label['for']),
            );
        }
    }

    // ───────────────────────── Signaux trompeurs ─────────────────────────

    /**
     * Le marqueur « famille liée » était un point plein `#9C6FB0` — la teinte que le §8 donne AUSSI
     * à la catégorie « Musique ». Le §8 fixant les deux couleurs, on distingue par la forme.
     */
    public function testCalendarLegendExplainsItsMarkers(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->seedCustodyFamily();
        $this->login($client);

        $client->request('GET', '/garde');
        self::assertResponseIsSuccessful();
        $html = (string) $client->getResponse()->getContent();

        // « vac. » se répétait sur les cases sans qu'aucune légende ne le nomme.
        self::assertStringContainsString('garde-legend__tag', $html);
        self::assertStringContainsString('Vacances scolaires', $html);
    }

    /** Les jours sans couleur sont expliqués — le mois semblait à moitié cassé. */
    public function testCalendarExplainsUnattributedDays(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->seedCustodyFamily();
        $this->login($client);

        $client->request('GET', '/garde');
        $html = (string) $client->getResponse()->getContent();
        // Un seul jour est matérialisé : tous les autres du mois sont sans couleur.
        self::assertStringContainsString('Les jours sans couleur ne sont pas attribués', $html);
    }

    /** Une fois le rythme configuré, l'écran mène enfin à son éditeur. */
    public function testGardeLinksToTheRhythmEditorOnceConfigured(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->seedCustodyFamily();
        $this->login($client);

        $crawler = $client->request('GET', '/garde');
        $edit = $crawler->filter('.garde-cal__edit');
        self::assertSame(1, $edit->count());
        self::assertStringContainsString('tab=garde', (string) $edit->attr('href'));
    }

    // ───────────────────────── Cohérence visuelle ─────────────────────────

    /**
     * Le déclencheur de création avait trois apparences pour un même geste. Il n'en a plus qu'une,
     * partagée par l'agenda, les échanges et les enfants.
     */
    public function testCreationTriggerLooksTheSameEverywhere(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $this->login($client);

        foreach (['/agenda', '/children'] as $screen) {
            $crawler = $client->request('GET', $screen);
            self::assertResponseIsSuccessful();
            self::assertSame(
                1,
                $crawler->filter('details.create-panel > summary.create-panel__cta')->count(),
                \sprintf('%s : déclencheur de création non conforme.', $screen),
            );
        }
    }

    /** Une seule couleur d'action : `btn--ink` a été fondu dans `btn--primary`. */
    public function testNoScreenKeepsTheOldSecondPrimaryButton(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $this->login($client);

        foreach (['/', '/agenda', '/messages', '/children', '/settings', '/settings?tab=famille'] as $screen) {
            $client->request('GET', $screen);
            self::assertStringNotContainsString('btn--ink', (string) $client->getResponse()->getContent(), $screen);
        }
    }

    // ───────────────────────── Parcours et états vides ─────────────────────────

    /** Un sujet ouvert apparaît dans la colonne « À suivre », sans rien à sélectionner. */
    public function testTopicsAreListedToFollow(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $this->seedExchange();
        $this->login($client);

        $crawler = $client->request('GET', '/messages');
        self::assertResponseIsSuccessful();
        self::assertSame(1, $crawler->filter('.messages-topics .topic-card')->count());
        self::assertStringContainsString('Vacances de février', $crawler->filter('.messages-topics')->text());
        // Sans date : rangé sous « Sans date », pas mêlé aux échéances.
        self::assertSame(1, $crawler->filter('.horizon-group--undated .topic-card')->count());
    }

    /** Famille neuve : le volet ne demande plus de sélectionner ce qui n'existe pas. */
    public function testEmptyPanesDoNotAskToSelectAnAbsentItem(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $this->login($client);

        $client->request('GET', '/children');
        $html = (string) $client->getResponse()->getContent();
        self::assertStringNotContainsString('Sélectionnez un enfant', $html);
        self::assertStringContainsString('Aucun enfant enregistré', $html);

        $client->request('GET', '/messages');
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Aucun mot pour le moment', $html);
        self::assertStringContainsString('Rien à suivre pour le moment', $html);
    }

    // ───────────────────────── E1 — association parent ↔ beau-parent ─────────────────────────

    /**
     * L'écran Membres offre le sélecteur de conjoint et affiche la mention des deux côtés
     * (évolution E1, `specs/evolutions-2026-09.md`).
     */
    public function testMembersScreenExposesThePartnerAssociation(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $step = $this->addStepParent();
        $this->login($client);

        $crawler = $client->request('GET', '/settings?tab=famille');
        self::assertResponseIsSuccessful();

        // Le sélecteur ne propose que le rôle opposé : un couple relie un parent et un beau-parent.
        $select = $crawler->filter('form[data-membership-id="'.$step->getId().'"] select[name="partnerMembershipId"]');
        self::assertSame(1, $select->count());
        $options = $select->filter('option')->each(static fn ($o): string => trim($o->text()));
        self::assertContains('Alice Web', $options);

        // Une fois l'association posée, la mention se lit sur les DEUX lignes.
        // Les entités chargées AVANT une requête HTTP sont détachées par la réinitialisation des
        // services du client de test : les modifier ne produirait aucun UPDATE. On les relit.
        $step = $this->em()->find(Membership::class, $step->getId());
        self::assertInstanceOf(Membership::class, $step);
        $parent = $this->em()->getRepository(Membership::class)
            ->findOneBy(['family' => $this->family(), 'role' => MembershipRole::Parent]);
        self::assertInstanceOf(Membership::class, $parent);
        $step->setPartnerMembership($parent);
        $this->em()->flush();

        $client->request('GET', '/settings?tab=famille');
        $html = (string) $client->getResponse()->getContent();
        self::assertSame(2, substr_count($html, 'Conjoint·e de'));
    }

    // ───────────────────────── Messages : sujet, fil et non-lus ─────────────────────────

    /**
     * Le fil d'un sujet distingue ses propres messages (X3), la carte nomme l'enfant (X4).
     */
    public function testTopicThreadAndCardFollowTheMockup(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $exchange = $this->seedExchangeWithMessages();
        $this->login($client);

        $crawler = $client->request('GET', '/messages/sujets/'.$exchange->getId());
        self::assertResponseIsSuccessful();
        self::assertSame(1, $crawler->filter('.topic-thread__item--mine')->count());
        self::assertSame(2, $crawler->filter('.topic-thread__item')->count());
        self::assertStringContainsString('Léa', $crawler->filter('.topic-page__chips')->text());

        $crawler = $client->request('GET', '/messages');
        $card = $crawler->filter('#topic-card-'.$exchange->getId());
        self::assertSame(1, $card->count());
        self::assertStringContainsString('Léa', $card->text());
        self::assertStringNotContainsString('Un enfant', $card->text());
    }

    /**
     * X5 — un sujet qui a bougé se distingue sans être ouvert ; c'est le navigateur qui marque lu,
     * par POST, jamais le rendu (un préchargement au survol ferait sinon tomber le marqueur).
     */
    public function testUnreadTopicsAreMarkedInTheList(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $exchange = $this->seedExchangeWithMessages();
        $this->login($client);

        $crawler = $client->request('GET', '/messages');
        self::assertSame(1, $crawler->filter('.topic-card--unread')->count());

        $client->request('GET', '/messages/sujets/'.$exchange->getId());
        self::assertStringContainsString(
            'data-messages-unread-ids-value="[&quot;'.$exchange->getId().'&quot;]"',
            (string) $client->getResponse()->getContent(),
        );

        $this->markRead($exchange);
        $crawler = $client->request('GET', '/messages');
        self::assertSame(0, $crawler->filter('.topic-card--unread')->count());
    }

    /**
     * Les dates d'un sujet se corrigent depuis son détail (point 7 de la revue des échanges), et le
     * composeur n'ouvre ses champs de sujet que sur demande (point 8).
     */
    public function testTopicDatesAreEditableAndComposerIsProgressive(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $exchange = $this->seedExchangeWithMessages();
        $this->login($client);

        $crawler = $client->request('GET', '/messages/sujets/'.$exchange->getId());
        self::assertResponseIsSuccessful();
        self::assertSame(4, $crawler->filter('.topic-actions__dates input[type="date"]')->count());
        self::assertStringContainsString('messages#updateDates', (string) $client->getResponse()->getContent());

        $crawler = $client->request('GET', '/messages');
        self::assertSame(1, $crawler->filter('#memo-composer .memo-composer__follow input[type="checkbox"]:not([checked])')->count());
        self::assertSame(1, $crawler->filter('#memo-composer .memo-composer__topic [name="title"]')->count());
    }

    private function markRead(Exchange $exchange): void
    {
        $family = $this->family();
        // La famille compte aussi un beau-parent : sans ce critère, la base peut renvoyer l'un ou l'autre.
        $me = $this->em()->getRepository(Membership::class)->findOneBy(['family' => $family, 'role' => MembershipRole::Parent]);
        self::assertInstanceOf(Membership::class, $me);
        $reads = self::getContainer()->get(ExchangeReadRepository::class);
        self::assertInstanceOf(ExchangeReadRepository::class, $reads);
        $messages = self::getContainer()->get(MessageRepository::class);
        self::assertInstanceOf(MessageRepository::class, $messages);
        $fresh = $this->em()->find(Exchange::class, $exchange->getId());
        self::assertInstanceOf(Exchange::class, $fresh);
        $reads->markRead($me, $fresh, Clock::get()->now(), $messages->lastFor($fresh));
        $this->em()->flush();
    }

    // ───────────────────────── fixtures ─────────────────────────

    private function em(): EntityManagerInterface
    {
        $em = static::getContainer()->get(EntityManagerInterface::class);
        self::assertInstanceOf(EntityManagerInterface::class, $em);

        return $em;
    }

    /** Beau-parent de la famille, éligible à une association de couple. */
    private function addStepParent(): Membership
    {
        $hasher = static::getContainer()->get(UserPasswordHasherInterface::class);
        self::assertInstanceOf(UserPasswordHasherInterface::class, $hasher);

        $user = (new User())->setEmail('step@example.com')->setFullName('Bob Beau')
            ->setStatus(UserStatus::Active)->setEmailVerifiedAt(Clock::get()->now());
        $user->setPasswordHash($hasher->hashPassword($user, self::PASSWORD));
        $membership = (new Membership())->setUser($user)->setFamily($this->family())
            ->setRole(MembershipRole::StepParent)->setStatus(MembershipStatus::Active);
        $this->em()->persist($user);
        $this->em()->persist($membership);
        $this->em()->flush();

        return $membership;
    }

    // ───────────────────────── Foyer (E2) : les droits du parent, proposés ─────────────────────────

    /**
     * Préremplissage des droits (E2) : à l'invitation, l'admin peut reprendre ceux d'un parent —
     * **commodité de saisie, jamais une autorisation**. Le serveur normalise ensuite selon le rôle
     * (`RightsNormalizer::capForRole`), et le champ n'est même pas envoyé.
     *
     * L'association elle-même n'est pas posée là : elle relie deux memberships, or celui de la
     * personne invitée n'existe qu'à l'acceptation. Elle se déclare depuis la liste des membres.
     */
    public function testInviteFormOffersToCopyAParentRights(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $this->login($client);

        $crawler = $client->request('GET', '/settings?tab=famille');
        self::assertResponseIsSuccessful();

        $copy = $crawler->filter('#i-copy option[data-rights]');
        self::assertSame(1, $copy->count(), 'le seul parent de la famille est proposé');
        $rights = json_decode((string) $copy->attr('data-rights'), true);
        self::assertIsArray($rights);
        // Le rôle `parent` force `edit` partout : c'est bien ce que l'écran propose de reprendre.
        self::assertSame('edit', $rights['custody'] ?? null);
    }

    /**
     * Une fois le couple déclaré, la ligne du beau-parent offre de reprendre les droits de « son »
     * parent. Rien n'est accordé tant que le formulaire n'est pas enregistré.
     */
    public function testStepParentRowOffersToCopyThePartnerRights(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $user = $this->createUser();
        $this->seedPartnerOf($user);
        $this->login($client);

        $crawler = $client->request('GET', '/settings?tab=famille');
        self::assertResponseIsSuccessful();

        $button = $crawler->filter('.member-row__copy');
        self::assertSame(1, $button->count(), 'seule la ligne du beau-parent porte la reprise');
        self::assertStringContainsString('Alice Web', $button->text());
    }

    /**
     * Sélecteur de responsable d'une activité (E2) : un beau-parent y est présenté avec le parent
     * qu'il accompagne. Sans cette mention, une liste de quatre adultes ne dit pas de quel côté
     * chacun se range. La mention ne figure QUE sur la ligne du beau-parent : la porter aussi sur
     * celle du parent inverserait le foyer.
     */
    public function testAgendaResponsibleSelectNamesTheHousehold(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $user = $this->createUser();
        $this->seedPartnerOf($user);
        $this->login($client);

        $crawler = $client->request('GET', '/agenda');
        self::assertResponseIsSuccessful();

        $options = $crawler->filter('#a-resp option');
        self::assertSame(2, $options->count());
        $texts = $options->each(static fn ($node): string => trim($node->text()));
        self::assertContains('Alice Web', $texts, 'le parent est nommé seul');
        self::assertContains('Bob Martin · conjoint·e de Alice Web', $texts);
        self::assertSame('Alice Web', trim($crawler->filter('#a-resp option[selected]')->text()));
    }

    /** Le responsable présélectionné est la personne connectée, pas le premier de la liste. */
    public function testAgendaResponsibleDefaultsToTheViewer(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $user = $this->createUser();
        $this->seedPartnerOf($user);
        $step = $this->em()->getRepository(User::class)->findOneBy(['email' => 'web-step@example.com']);
        self::assertInstanceOf(User::class, $step);
        $hasher = static::getContainer()->get(UserPasswordHasherInterface::class);
        self::assertInstanceOf(UserPasswordHasherInterface::class, $hasher);
        $step->setPasswordHash($hasher->hashPassword($step, self::PASSWORD));
        $membership = $this->em()->getRepository(Membership::class)->findOneBy(['user' => $step]);
        self::assertInstanceOf(Membership::class, $membership);
        $this->em()->persist($membership->addRight(new Right(RightDomain::Agenda, RightLevel::Edit)));
        $this->em()->flush();
        $this->login($client, 'web-step@example.com');

        $selected = $client->request('GET', '/agenda')->filter('#a-resp option[selected]');
        self::assertCount(1, $selected);
        self::assertStringStartsWith('Bob Martin', trim($selected->text()));
    }

    /** Beau-parent actif associé au parent de [$user] (évolution E1). */
    private function seedPartnerOf(User $user): void
    {
        $em = $this->em();
        $parent = $em->getRepository(Membership::class)->findOneBy(['user' => $user]);
        self::assertInstanceOf(Membership::class, $parent);

        $stepUser = (new User())->setEmail('web-step@example.com')->setFullName('Bob Martin')
            ->setStatus(UserStatus::Active)->setEmailVerifiedAt(Clock::get()->now());
        $stepUser->setPasswordHash('x');
        // La relation est portée par le beau-parent : la vue « conjoint·e de » côté parent se
        // déduit d'un index miroir, jamais d'une seconde colonne à tenir cohérente.
        $step = (new Membership())->setUser($stepUser)->setFamily($parent->getFamily())
            ->setRole(MembershipRole::StepParent)->setStatus(MembershipStatus::Active)
            ->setPartnerMembership($parent);
        $em->persist($stepUser);
        $em->persist($step);
        $em->flush();
    }

    private function createUser(): User
    {
        $hasher = static::getContainer()->get(UserPasswordHasherInterface::class);
        self::assertInstanceOf(UserPasswordHasherInterface::class, $hasher);

        $user = (new User())->setEmail('web@example.com')->setFullName('Alice Web')
            ->setStatus(UserStatus::Active)->setEmailVerifiedAt(Clock::get()->now());
        $user->setPasswordHash($hasher->hashPassword($user, self::PASSWORD));
        $family = (new Family())->setName('Famille Web')->setType(FamilyType::Separated);
        $membership = (new Membership())->setUser($user)->setFamily($family)
            ->setRole(MembershipRole::Parent)->setIsAdmin(true)->setStatus(MembershipStatus::Active);
        $this->em()->persist($user);
        $this->em()->persist($family);
        $this->em()->persist($membership);
        $this->em()->flush();

        return $user;
    }

    private function family(): Family
    {
        $family = $this->em()->getRepository(Family::class)->findOneBy(['name' => 'Famille Web']);
        self::assertInstanceOf(Family::class, $family);

        return $family;
    }

    private function seedEvent(): void
    {
        $family = $this->family();
        $child = (new Child())->setFamily($family)->setFirstName('Léa');
        $this->em()->persist($child);
        $event = (new \App\Entity\Event())->setFamily($family)->setTitle('Judo')
            ->setCategory(\App\Enum\EventCategory::Sport)->setWholeFamily(true)
            ->setStartsAt(Clock::get()->now()->setTime(18, 0));
        $this->em()->persist($event);
        $this->em()->flush();
    }

    /** Échange concernant un enfant nommé, avec un message de chaque parent. */
    private function seedExchangeWithMessages(): Exchange
    {
        $family = $this->family();
        $me = $this->em()->getRepository(Membership::class)->findOneBy(['family' => $family]);
        self::assertInstanceOf(Membership::class, $me);
        $other = $this->addStepParent();

        $child = (new Child())->setFamily($family)->setFirstName('Léa');
        $exchange = (new Exchange())->setFamily($family)->setAuthorMembership($me)
            ->setType(ExchangeType::Discussion)->setStatus(ExchangeStatus::Open)
            ->setTitle('Inscription piscine')->setChild($child);
        $this->em()->persist($child);
        $this->em()->persist($exchange);
        $this->em()->persist(
            (new Message())->setExchange($exchange)->setAuthorMembership($other)
                ->setText('On inscrit Léa ?')->setSentAt(Clock::get()->now()->modify('-1 hour')),
        );
        $this->em()->persist(
            (new Message())->setExchange($exchange)->setAuthorMembership($me)
                ->setText('Oui, je m\'en occupe.')->setSentAt(Clock::get()->now()),
        );
        $this->em()->flush();

        return $exchange;
    }

    private function seedExchange(): void
    {
        $family = $this->family();
        $author = $this->em()->getRepository(Membership::class)->findOneBy(['family' => $family]);
        self::assertInstanceOf(Membership::class, $author);
        $exchange = (new Exchange())->setFamily($family)->setAuthorMembership($author)
            ->setType(ExchangeType::Discussion)->setStatus(ExchangeStatus::Open)
            ->setTitle('Vacances de février');
        $this->em()->persist($exchange);
        $this->em()->flush();
    }

    private function seedCustodyFamily(): void
    {
        $this->createUser();
        $em = $this->em();
        $family = $this->family();
        $viewer = $em->getRepository(Membership::class)->findOneBy(['family' => $family]);
        self::assertInstanceOf(Membership::class, $viewer);

        $other = (new User())->setEmail('web-b@example.com')->setFullName('Marc Autre')
            ->setStatus(UserStatus::Active)->setEmailVerifiedAt(Clock::get()->now());
        $other->setPasswordHash('x');
        $parentB = (new Membership())->setUser($other)->setFamily($family)
            ->setRole(MembershipRole::Parent)->setIsAdmin(false)->setStatus(MembershipStatus::Active);
        $em->persist($other);
        $em->persist($parentB);

        $today = Clock::get()->now()->setTimezone(new \DateTimeZone('Europe/Paris'))->setTime(0, 0);
        $em->persist((new CustodyPattern())->setFamily($family)
            ->setKind(CustodyPatternKind::Alternating)->setAnchorDate($today)
            ->setHandoverWeekday(0)->setHandoverTime('19:00')
            ->setParentA($viewer)->setParentB($parentB));
        $em->persist((new CustodyDay())->setFamily($family)->setDate($today)
            ->setParentMembership($viewer)->setSource(CustodyDaySource::Base));
        $em->flush();
    }

    private function login(KernelBrowser $client, string $email = 'web@example.com'): void
    {
        $client->request('POST', '/api/auth/login', server: [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_ACCEPT' => 'application/json',
        ], content: json_encode(['email' => $email, 'password' => self::PASSWORD], \JSON_THROW_ON_ERROR));
        self::assertResponseIsSuccessful();
    }
}
