<?php

declare(strict_types=1);

namespace App\Tests\Functional\Web;

use App\Entity\Child;
use App\Entity\Exchange;
use App\Entity\ExchangeRead;
use App\Entity\Family;
use App\Entity\Membership;
use App\Entity\Message;
use App\Entity\Right;
use App\Entity\User;
use App\Enum\ExchangeNature;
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
 * Écran web Messages (refonte messagerie, étape 2 — `specs/refonte-messagerie-2026-12.md` §8) :
 * fil replié sauf réponses non lues (§8.2, sans JS), mots invisibles du rôle enfant (M-3) jusque dans
 * l'abonnement temps réel, badge « ce qui m'attend » (§3.3), filtre par enfant et archives (M-5).
 */
final class MessagesWebTest extends WebTestCase
{
    private const string PASSWORD = 'CorrectHorse42!';

    public function testRepliesAreFoldedUnlessSomethingIsUnread(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        [$alice, $marc] = $this->seedFamily();
        $memo = $this->memo($marc, 'Clémence privée de téléphone ce week-end.');
        $this->reply($memo, $marc, 'Je te laisse voir si tu prolonges.');
        $mine = $this->memo($alice, 'Pense aux devoirs de Jules dimanche.');
        $this->login($client, 'alice@example.com');

        $crawler = $client->request('GET', '/messages');
        self::assertResponseIsSuccessful();
        $card = $crawler->filter('#memo-'.$memo->getId());
        // Réponse jamais lue : le serveur ouvre le fil, sans JavaScript.
        self::assertSame(1, $card->filter('details.memo-card__replies[open]')->count());
        self::assertStringContainsString('1 réponse · dernière de Marc', $card->filter('summary')->text());
        // Son propre mot, sans réponse : un simple « Répondre », replié, et pas de « Bien noté ».
        $own = $crawler->filter('#memo-'.$mine->getId());
        self::assertSame(0, $own->filter('details[open]')->count());
        self::assertSame('Répondre', trim($own->filter('summary')->text()));
        self::assertSame(0, $own->filter('[data-action="messages#acknowledge"]')->count());
        self::assertSame(1, $card->filter('[data-action="messages#acknowledge"]')->count());
        // Le marquage lu est un POST du navigateur, jamais un effet du rendu (X5).
        self::assertStringContainsString((string) $memo->getId(), (string) $crawler->filter('[data-controller="messages"]')->attr('data-messages-unread-ids-value'));

        $this->markRead($alice, $memo);
        $crawler = $client->request('GET', '/messages');
        self::assertSame(0, $crawler->filter('#memo-'.$memo->getId().' details[open]')->count());
    }

    public function testAuthorSeesWhoAcknowledged(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        [$alice, $marc] = $this->seedFamily();
        $memo = $this->memo($alice, 'Exposé sur les volcans à rendre lundi.');
        $read = new ExchangeRead($marc, $memo, Clock::get()->now());
        $read->acknowledge(Clock::get()->now());
        $this->em()->persist($read);
        $this->em()->flush();
        $this->login($client, 'alice@example.com');

        $crawler = $client->request('GET', '/messages');
        self::assertStringContainsString('Bien noté par Marc', $crawler->filter('#memo-'.$memo->getId().' .memo-card__acked')->text());
    }

    /** M-3 : un enfant ne voit aucun mot — ni colonne, ni page, ni abonnement temps réel. */
    public function testChildNeverSeesMemos(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        [, $marc] = $this->seedFamily();
        $this->addMember('leo@example.com', 'Léo', MembershipRole::Child);
        $memo = $this->memo($marc, 'Clémence privée de téléphone ce week-end.');
        $topic = $this->topic($marc, 'Fête de l\'école');
        $this->login($client, 'leo@example.com');

        $crawler = $client->request('GET', '/messages');
        self::assertResponseIsSuccessful();
        $html = (string) $client->getResponse()->getContent();
        self::assertSame(0, $crawler->filter('.messages-feed')->count());
        self::assertStringNotContainsString('privée de téléphone', $html);
        self::assertStringNotContainsString('/memos', (string) $crawler->filter('turbo-mercure-stream-source')->attr('src'));
        self::assertStringContainsString('Fête de l\'école', $crawler->filter('.messages-topics')->text());
        // Il peut ouvrir un sujet depuis la colonne « À suivre », jamais écrire un mot.
        self::assertSame(1, $crawler->filter('.messages-topics form.memo-composer--topic')->count());

        $client->request('GET', '/messages/sujets/'.$memo->getId());
        self::assertResponseStatusCodeSame(404);
        self::assertCount(0, $client->request('GET', '/')->filter('.home-memos'), 'Ni sur l\'accueil (M-3).');
        $client->request('GET', '/messages/sujets/'.$topic->getId());
        self::assertResponseIsSuccessful();
    }

    /** Accueil : les mots reçus sans « Bien noté », entre « À suivre » et les notes. */
    public function testHomeListsMemosAwaitingAcknowledgement(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        [$alice, $marc] = $this->seedFamily();
        $this->memo($marc, 'Mot à noter.');
        $read = $this->memo($marc, 'Lu mais pas noté.');
        $this->markRead($alice, $read);
        $this->memo($alice, 'Mon propre mot.');
        $acked = $this->memo($marc, 'Déjà noté.');
        $this->em()->persist((new ExchangeRead($alice, $acked, Clock::get()->now()))->acknowledge(Clock::get()->now()));
        $this->em()->flush();
        $this->login($client, 'alice@example.com');

        $crawler = $client->request('GET', '/');
        self::assertResponseIsSuccessful();
        $block = $crawler->filter('.home-memos');
        self::assertCount(2, $block->filter('.memo-brief'));
        self::assertStringContainsString('Mot à noter.', $block->text());
        self::assertStringContainsString('Lu mais pas noté.', $block->text(), 'Lire ne vaut pas « Bien noté » (M-2).');
        self::assertCount(2, $block->filter('button[data-action="messages#acknowledge"]'));
        self::assertCount(1, $crawler->filterXPath('//section[contains(@class,"home-topics")]/following-sibling::section[1][contains(@class,"home-memos")]'));

        // Marc n'a que le mot d'Alice à noter.
        $this->login($client, 'marc@example.com');
        self::assertSame(['Mon propre mot.'], $client->request('GET', '/')->filter('.memo-brief__text')->each(static fn ($n): string => $n->text()));
    }

    /** Un mot n'a pas de page : son lien mène au flux, sur sa carte. */
    public function testMemoLinkLeadsToItsCardInTheFeed(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        [, $marc] = $this->seedFamily();
        $memo = $this->memo($marc, 'Sac de piscine récupéré.');
        $this->login($client, 'alice@example.com');

        $client->request('GET', '/messages/sujets/'.$memo->getId());
        self::assertResponseRedirects('/messages#memo-'.$memo->getId());
    }

    /** §3.3 — le badge compte ce qui demande un geste, pas tout ce qui est ouvert. */
    public function testBadgeCountsWhatAwaitsMe(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        [$alice, $marc] = $this->seedFamily();
        $this->memo($marc, 'Un mot non lu.');                                   // compte
        $this->topic($marc, 'En retard', deadline: '-2 days');                   // compte
        $this->topic($marc, 'À moi', type: ExchangeType::Todo, assignee: $alice); // compte
        $this->topic($marc, 'À Marc', type: ExchangeType::Todo, assignee: $marc); // ne compte pas
        $this->topic($marc, 'Dans six mois', concerned: '+6 months');           // ne compte pas
        $this->login($client, 'alice@example.com');

        $crawler = $client->request('GET', '/messages');
        $badge = $crawler->filter('#messages-badge');
        self::assertStringStartsWith('3', trim($badge->text()));
        self::assertStringContainsString('3 choses vous attendent', $badge->attr('title') ?? '');
    }

    public function testChildFilterAndArchives(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        [, $marc] = $this->seedFamily();
        $family = $this->family();
        $jules = (new Child())->setFamily($family)->setFirstName('Jules');
        $clemence = (new Child())->setFamily($family)->setFirstName('Clémence');
        $this->em()->persist($jules);
        $this->em()->persist($clemence);
        $this->em()->flush();
        $this->memo($marc, 'Devoirs de Jules.', $jules);
        $this->memo($marc, 'Téléphone de Clémence.', $clemence);
        $this->memo($marc, 'Sac de piscine.');
        $old = $this->memo($marc, 'Un très vieux mot.');
        $this->em()->getConnection()->executeStatement(
            "UPDATE exchanges SET last_activity_at = NOW() - INTERVAL '40 days' WHERE id = ?",
            [(string) $old->getId()],
        );
        $this->login($client, 'alice@example.com');

        $feed = $client->request('GET', '/messages?child='.$jules->getId())->filter('.messages-feed')->text();
        self::assertStringContainsString('Devoirs de Jules.', $feed);
        self::assertStringContainsString('Sac de piscine.', $feed, 'Un mot « toute la famille » concerne aussi Jules.');
        self::assertStringNotContainsString('Téléphone de Clémence.', $feed);
        self::assertStringNotContainsString('Un très vieux mot.', $feed);

        $archives = $client->request('GET', '/messages?archived=1')->filter('.messages-feed')->text();
        self::assertStringContainsString('Un très vieux mot.', $archives);
        self::assertStringNotContainsString('Sac de piscine.', $archives);
    }

    // ───────────────────────── fixtures ─────────────────────────

    /** @return array{0: Membership, 1: Membership} Alice (admin) et Marc, parents de « Famille Web ». */
    private function seedFamily(): array
    {
        $family = (new Family())->setName('Famille Web')->setType(FamilyType::Separated);
        $this->em()->persist($family);
        $this->em()->flush();
        $alice = $this->addMember('alice@example.com', 'Alice', MembershipRole::Parent, admin: true);
        $marc = $this->addMember('marc@example.com', 'Marc', MembershipRole::Parent);

        return [$alice, $marc];
    }

    private function addMember(string $email, string $name, MembershipRole $role, bool $admin = false): Membership
    {
        $hasher = static::getContainer()->get(UserPasswordHasherInterface::class);
        self::assertInstanceOf(UserPasswordHasherInterface::class, $hasher);
        $user = (new User())->setEmail($email)->setFullName($name)
            ->setStatus(UserStatus::Active)->setEmailVerifiedAt(Clock::get()->now());
        $user->setPasswordHash($hasher->hashPassword($user, self::PASSWORD));
        $membership = (new Membership())->setUser($user)->setFamily($this->family())
            ->setRole($role)->setIsAdmin($admin)->setStatus(MembershipStatus::Active);
        if (MembershipRole::Child === $role) {
            $membership->addRight(new Right(RightDomain::Exchanges, RightLevel::Edit));
        }
        $this->em()->persist($user);
        $this->em()->persist($membership);
        $this->em()->flush();

        return $membership;
    }

    private function memo(Membership $author, string $text, ?Child $child = null): Exchange
    {
        $memo = (new Exchange())->setFamily($this->family())->setNature(ExchangeNature::Memo)
            ->setBody($text)->setChild($child)->setAuthorMembership($author);
        $this->em()->persist($memo);
        // L'auteur a lu ce qu'il écrit (comme à la création par l'API).
        $this->em()->persist(new ExchangeRead($author, $memo, Clock::get()->now()));
        $this->em()->flush();

        return $memo;
    }

    private function reply(Exchange $memo, Membership $author, string $text): void
    {
        $this->em()->persist((new Message())->setExchange($memo)->setAuthorMembership($author)
            ->setText($text)->setSentAt(Clock::get()->now()));
        $this->em()->flush();
    }

    private function topic(
        Membership $author,
        string $title,
        ExchangeType $type = ExchangeType::Discussion,
        ?string $deadline = null,
        ?string $concerned = null,
        ?Membership $assignee = null,
    ): Exchange {
        $today = Clock::get()->now()->setTimezone(new \DateTimeZone('Europe/Paris'))->setTime(0, 0);
        $topic = (new Exchange())->setFamily($this->family())->setType($type)->setTitle($title)
            ->setAuthorMembership($author)->setAssigneeMembership($assignee)
            ->setDeadline(null !== $deadline ? $today->modify($deadline) : null)
            ->setConcernedStart(null !== $concerned ? $today->modify($concerned) : null);
        $this->em()->persist($topic);
        $this->em()->flush();

        return $topic;
    }

    private function markRead(Membership $viewer, Exchange $exchange): void
    {
        $reads = static::getContainer()->get(ExchangeReadRepository::class);
        $messages = static::getContainer()->get(MessageRepository::class);
        self::assertInstanceOf(ExchangeReadRepository::class, $reads);
        self::assertInstanceOf(MessageRepository::class, $messages);
        $viewer = $this->em()->find(Membership::class, $viewer->getId());
        $exchange = $this->em()->find(Exchange::class, $exchange->getId());
        self::assertInstanceOf(Membership::class, $viewer);
        self::assertInstanceOf(Exchange::class, $exchange);
        $reads->markRead($viewer, $exchange, Clock::get()->now(), $messages->lastFor($exchange));
        $this->em()->flush();
    }

    private function family(): Family
    {
        $family = $this->em()->getRepository(Family::class)->findOneBy(['name' => 'Famille Web']);
        self::assertInstanceOf(Family::class, $family);

        return $family;
    }

    private function em(): EntityManagerInterface
    {
        $em = static::getContainer()->get(EntityManagerInterface::class);
        self::assertInstanceOf(EntityManagerInterface::class, $em);

        return $em;
    }

    private function login(KernelBrowser $client, string $email): void
    {
        $client->request('POST', '/api/auth/login', server: [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_ACCEPT' => 'application/json',
        ], content: json_encode(['email' => $email, 'password' => self::PASSWORD], \JSON_THROW_ON_ERROR));
        self::assertResponseIsSuccessful();
    }
}
