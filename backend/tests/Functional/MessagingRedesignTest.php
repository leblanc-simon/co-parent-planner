<?php

declare(strict_types=1);

namespace App\Tests\Functional;

use ApiPlatform\Test\Client;
use App\Entity\Child;
use App\Entity\Family;
use App\Entity\Membership;
use App\Entity\Right;
use App\Entity\User;
use App\Enum\MembershipRole;
use App\Enum\MembershipStatus;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Enum\UserStatus;
use App\Message\SendNotification;
use App\MessageHandler\SendNotificationHandler;
use App\Repository\FamilyRepository;
use Symfony\Bridge\Twig\Mime\TemplatedEmail;
use Symfony\Component\Clock\Clock;
use Symfony\Component\Mailer\EventListener\MessageLoggerListener;
use Symfony\Component\Messenger\Transport\InMemory\InMemoryTransport;
use Symfony\Component\PasswordHasher\Hasher\UserPasswordHasherInterface;
use Symfony\Component\Uid\Uuid;

/**
 * Refonte de la messagerie, étape 1 (`specs/refonte-messagerie-2026-12.md`) : mots et sujets à
 * suivre, accusé « Bien noté » (M-2), mots invisibles du rôle enfant (M-3), chiffrement de `title`
 * et `body` (M-4), archivage des mots (M-5), horizon et ligne d'état des sujets, promotion d'un mot.
 */
final class MessagingRedesignTest extends ApiAuthTestCase
{
    /** @return array{0: Client, 1: array<string,string>, 2: string, 3: string} client, en-têtes scopés, familyId, childId */
    private function family(string $email): array
    {
        [$client, $token] = $this->authenticatedClient($email);
        $auth = $this->bearer($token);
        $familyId = $client->request('POST', '/api/families', [
            'json' => ['name' => 'Famille Messages', 'type' => 'separated'],
            'headers' => $auth,
        ])->toArray()['id'];
        $childId = $this->addChild($familyId, 'Jules');

        return [$client, $auth + ['X-Family-Id' => $familyId], $familyId, $childId];
    }

    private function addChild(string $familyId, string $firstName): string
    {
        $child = (new Child())->setFamily($this->findFamily($familyId))->setFirstName($firstName);
        $this->em()->persist($child);
        $this->em()->flush();

        return (string) $child->getId();
    }

    /**
     * Ajoute un membre et renvoie ses en-têtes scopés (connexion comprise), plus `_membershipId`.
     *
     * @return array<string, string>
     */
    private function member(Client $client, string $familyId, string $email, MembershipRole $role, RightLevel $exchanges = RightLevel::Edit): array
    {
        $hasher = self::getContainer()->get(UserPasswordHasherInterface::class);
        self::assertInstanceOf(UserPasswordHasherInterface::class, $hasher);
        $user = (new User())->setEmail($email)->setFullName(ucfirst(strtok($email, '@') ?: $email))->setStatus(UserStatus::Active)->setEmailVerifiedAt(Clock::get()->now());
        $user->setPasswordHash($hasher->hashPassword($user, self::PASSWORD));
        $membership = (new Membership())->setUser($user)->setFamily($this->findFamily($familyId))->setRole($role)->setStatus(MembershipStatus::Active);
        $membership->addRight(new Right(RightDomain::Exchanges, $exchanges));
        $this->em()->persist($user);
        $this->em()->persist($membership);
        $this->em()->flush();

        return $this->bearer($this->login($client, $email)) + ['X-Family-Id' => $familyId, '_membershipId' => (string) $membership->getId(), '_userId' => (string) $user->getId()];
    }

    private function findFamily(string $familyId): Family
    {
        $families = self::getContainer()->get(FamilyRepository::class);
        self::assertInstanceOf(FamilyRepository::class, $families);
        $family = $families->find(Uuid::fromString($familyId));
        self::assertInstanceOf(Family::class, $family);

        return $family;
    }

    /**
     * En-têtes HTTP seuls (sans la clé de commodité `_membershipId`).
     *
     * @param array<string, string> $h
     *
     * @return array<string, string>
     */
    private static function headers(array $h): array
    {
        unset($h['_membershipId'], $h['_userId']);

        return $h;
    }

    /**
     * @param array<string, string> $h
     *
     * @return array<string, mixed>
     */
    private function memo(Client $client, string $familyId, array $h, string $text, ?string $childId = null): array
    {
        $res = $client->request('POST', '/api/families/'.$familyId.'/exchanges', [
            'json' => ['nature' => 'memo', 'body' => $text, 'childId' => $childId],
            'headers' => self::headers($h),
        ]);
        self::assertSame(201, $res->getStatusCode(), $res->getContent(false));

        return $res->toArray();
    }

    /**
     * @param array<string, string> $h
     * @param array<string, mixed>  $json
     *
     * @return array<string, mixed>
     */
    private function topic(Client $client, string $familyId, array $h, array $json): array
    {
        $res = $client->request('POST', '/api/families/'.$familyId.'/exchanges', [
            'json' => $json + ['type' => 'discussion'],
            'headers' => self::headers($h),
        ]);
        self::assertSame(201, $res->getStatusCode(), $res->getContent(false));

        return $res->toArray();
    }

    /**
     * @param array<string, string> $h
     *
     * @return list<array<string, mixed>>
     */
    private function list(Client $client, string $familyId, array $h, string $query = ''): array
    {
        $res = $client->request('GET', '/api/families/'.$familyId.'/exchanges'.$query, ['headers' => self::headers($h)]);
        self::assertSame(200, $res->getStatusCode(), $res->getContent(false));
        $items = $res->toArray();
        self::assertTrue(array_is_list($items), 'La collection est une liste JSON.');

        return array_values(array_filter($items, \is_array(...)));
    }

    /** Date `Y-m-d` relative à aujourd'hui, dans le fuseau des familles de test. */
    private static function day(string $modifier): string
    {
        return Clock::get()->now()->setTimezone(new \DateTimeZone('Europe/Paris'))->modify($modifier)->format('Y-m-d');
    }

    // ---- Mots ----

    public function testMemoIsCreatedWithoutTitleNorType(): void
    {
        [$client, $h, $familyId, $childId] = $this->family('msg-memo@example.com');
        $memo = $this->memo($client, $familyId, $h, 'Pense aux devoirs de Jules dimanche.', $childId);

        self::assertSame('memo', $memo['nature']);
        self::assertNull($memo['title']);
        self::assertNull($memo['type']);
        self::assertSame('Pense aux devoirs de Jules dimanche.', $memo['body']);
        self::assertSame('Jules', $memo['childName']);
        self::assertNull($memo['horizon']);
        self::assertFalse($memo['canAcknowledge'], 'L\'auteur n\'accuse pas réception de son propre mot.');
    }

    public function testMemoValidation(): void
    {
        [$client, $h, $familyId] = $this->family('msg-memo-invalid@example.com');
        $post = static fn (array $json): int => $client->request('POST', '/api/families/'.$familyId.'/exchanges', ['json' => $json, 'headers' => $h])->getStatusCode();

        self::assertSame(422, $post(['nature' => 'memo', 'body' => '   ']));
        self::assertSame(422, $post(['nature' => 'memo', 'body' => str_repeat('a', 2001)]));
        self::assertSame(422, $post(['nature' => 'memo', 'body' => 'Texte', 'title' => 'Un titre']));
        self::assertSame(422, $post(['nature' => 'memo', 'body' => 'Texte', 'deadline' => self::day('+3 days')]));
        self::assertSame(422, $post(['nature' => 'note', 'body' => 'Texte']));
    }

    /** Liste par défaut = sujets : les clients antérieurs à la refonte ne voient jamais un mot sans titre. */
    public function testDefaultListKeepsMemosOut(): void
    {
        [$client, $h, $familyId] = $this->family('msg-default-list@example.com');
        $memo = $this->memo($client, $familyId, $h, 'Sac de piscine récupéré.');
        $topic = $this->topic($client, $familyId, $h, ['title' => 'Vacances de printemps']);

        $default = array_column($this->list($client, $familyId, $h), 'id');
        self::assertContains($topic['id'], $default);
        self::assertNotContains($memo['id'], $default);

        $memos = array_column($this->list($client, $familyId, $h, '?nature=memo'), 'id');
        self::assertSame([$memo['id']], $memos);
    }

    public function testTitleAndBodyAreEncryptedAtRest(): void
    {
        [$client, $h, $familyId] = $this->family('msg-encrypted@example.com');
        $memo = $this->memo($client, $familyId, $h, 'Clémence privée de téléphone ce week-end.');
        $topic = $this->topic($client, $familyId, $h, ['title' => 'Réunion parents-profs', 'body' => 'Qui y va ?']);

        $rows = $this->em()->getConnection()->fetchAllAssociative(
            'SELECT title, body FROM exchanges WHERE id IN (?, ?)',
            [$memo['id'], $topic['id']],
        );
        self::assertCount(2, $rows);
        foreach ($rows as $row) {
            foreach (['title', 'body'] as $column) {
                if (null !== $row[$column]) {
                    self::assertStringStartsWith('enc:v2:', $row[$column], "exchanges.$column doit être chiffré au repos.");
                }
            }
        }
    }

    // ---- M-3 : les mots ne sont jamais visibles du rôle enfant ----

    public function testChildNeverSeesMemos(): void
    {
        [$client, $h, $familyId] = $this->family('msg-child-parent@example.com');
        $hChild = $this->member($client, $familyId, 'msg-child@example.com', MembershipRole::Child, RightLevel::Edit);
        $memo = $this->memo($client, $familyId, $h, 'Clémence a été privée de téléphone.');
        $topic = $this->topic($client, $familyId, $h, ['title' => 'Fête de l\'école']);

        self::assertSame([], $this->list($client, $familyId, $hChild, '?nature=memo'));
        self::assertSame([$topic['id']], array_column($this->list($client, $familyId, $hChild), 'id'));

        $hc = self::headers($hChild);
        // 404 non révélateur sur chaque route : l'enfant ne doit pas pouvoir déduire qu'un mot existe.
        self::assertSame(404, $client->request('GET', '/api/exchanges/'.$memo['id'], ['headers' => $hc])->getStatusCode());
        self::assertSame(404, $client->request('POST', '/api/exchanges/'.$memo['id'].'/acknowledge', ['headers' => $hc])->getStatusCode());
        self::assertSame(404, $client->request('POST', '/api/exchanges/'.$memo['id'].'/read', ['headers' => $hc])->getStatusCode());
        self::assertSame(404, $client->request('POST', '/api/exchanges/'.$memo['id'].'/messages', ['json' => ['text' => 'Hé !'], 'headers' => $hc])->getStatusCode());
        self::assertSame(404, $client->request('PATCH', '/api/exchanges/'.$memo['id'], [
            'json' => ['body' => 'x'], 'headers' => $hc + ['Content-Type' => 'application/merge-patch+json'],
        ])->getStatusCode());
        self::assertSame(200, $client->request('GET', '/api/exchanges/'.$topic['id'], ['headers' => $hc])->getStatusCode());
    }

    // ---- M-2 : « Bien noté » ----

    public function testAcknowledgeIsExplicitIdempotentAndVisibleToTheAuthor(): void
    {
        [$client, $hA, $familyId] = $this->family('msg-ack-a@example.com');
        $hB = $this->member($client, $familyId, 'marc@example.com', MembershipRole::Parent);
        $memo = $this->memo($client, $familyId, $hA, 'Exposé sur les volcans à rendre lundi.');

        // Ouvrir n'est pas accuser réception (pas d'accusé passif).
        $client->request('POST', '/api/exchanges/'.$memo['id'].'/read', ['headers' => self::headers($hB)]);
        $seen = $client->request('GET', '/api/exchanges/'.$memo['id'], ['headers' => self::headers($hA)])->toArray();
        self::assertSame([], $seen['acknowledgedBy']);

        $before = $client->request('GET', '/api/exchanges/'.$memo['id'], ['headers' => self::headers($hB)])->toArray();
        self::assertTrue($before['canAcknowledge']);

        $res = $client->request('POST', '/api/exchanges/'.$memo['id'].'/acknowledge', ['headers' => self::headers($hB)]);
        self::assertSame(200, $res->getStatusCode());
        $acked = $res->toArray();
        self::assertFalse($acked['canAcknowledge']);
        self::assertNotNull($acked['myAcknowledgedAt']);

        // Rejeu : idempotent, un seul accusé.
        self::assertSame(200, $client->request('POST', '/api/exchanges/'.$memo['id'].'/acknowledge', ['headers' => self::headers($hB)])->getStatusCode());

        $fromAuthor = $this->list($client, $familyId, $hA, '?nature=memo')[0];
        self::assertCount(1, $fromAuthor['acknowledgedBy']);
        self::assertSame($hB['_membershipId'], $fromAuthor['acknowledgedBy'][0]['membershipId']);
        self::assertSame('Marc', $fromAuthor['acknowledgedBy'][0]['name']);
    }

    public function testAcknowledgeIsRefusedToTheAuthorAndOnTopics(): void
    {
        [$client, $h, $familyId] = $this->family('msg-ack-refused@example.com');
        $memo = $this->memo($client, $familyId, $h, 'Mot.');
        $topic = $this->topic($client, $familyId, $h, ['title' => 'Sujet']);

        self::assertSame(409, $client->request('POST', '/api/exchanges/'.$memo['id'].'/acknowledge', ['headers' => $h])->getStatusCode());
        self::assertSame(409, $client->request('POST', '/api/exchanges/'.$topic['id'].'/acknowledge', ['headers' => $h])->getStatusCode());
    }

    public function testAcknowledgeNeedsOnlyViewRight(): void
    {
        [$client, $hA, $familyId] = $this->family('msg-ack-view@example.com');
        $hV = $this->member($client, $familyId, 'msg-ack-viewer@example.com', MembershipRole::StepParent, RightLevel::View);
        $memo = $this->memo($client, $familyId, $hA, 'Mot.');

        self::assertSame(200, $client->request('POST', '/api/exchanges/'.$memo['id'].'/acknowledge', ['headers' => self::headers($hV)])->getStatusCode());
    }

    // ---- Réponses non lues ----

    public function testUnreadReplyCountDropsOnceRead(): void
    {
        [$client, $hA, $familyId] = $this->family('msg-unread-a@example.com');
        $hB = $this->member($client, $familyId, 'msg-unread-b@example.com', MembershipRole::Parent);
        $memo = $this->memo($client, $familyId, $hA, 'Clémence privée de téléphone.');

        foreach (['Je prolonge jusqu\'à mercredi.', 'On lui dit ensemble ?'] as $text) {
            $client->request('POST', '/api/exchanges/'.$memo['id'].'/messages', ['json' => ['text' => $text], 'headers' => self::headers($hB)]);
        }

        self::assertSame(2, $this->list($client, $familyId, $hA, '?nature=memo')[0]['unreadReplyCount']);
        self::assertSame(0, $this->list($client, $familyId, $hB, '?nature=memo')[0]['unreadReplyCount'], 'Ses propres réponses ne comptent pas.');

        $client->request('POST', '/api/exchanges/'.$memo['id'].'/read', ['headers' => $hA]);
        self::assertSame(0, $this->list($client, $familyId, $hA, '?nature=memo')[0]['unreadReplyCount']);
    }

    // ---- Correction d'un mot ----

    public function testMemoTextIsEditableByItsAuthorUntilSomeoneAnswers(): void
    {
        [$client, $hA, $familyId] = $this->family('msg-edit-a@example.com');
        $hB = $this->member($client, $familyId, 'msg-edit-b@example.com', MembershipRole::Parent);
        $memo = $this->memo($client, $familyId, $hA, 'Exposé lundi.');
        $patch = static fn (array $h, array $json): int => $client->request('PATCH', '/api/exchanges/'.$memo['id'], [
            'json' => $json, 'headers' => self::headers($h) + ['Content-Type' => 'application/merge-patch+json'],
        ])->getStatusCode();

        self::assertSame(200, $patch($hA, ['body' => 'Exposé mardi.']));
        self::assertSame(409, $patch($hB, ['body' => 'Pas à moi de corriger.']));
        self::assertSame(422, $patch($hA, ['status' => 'done']), 'Un mot n\'a pas de statut à régler.');

        $client->request('POST', '/api/exchanges/'.$memo['id'].'/messages', ['json' => ['text' => 'Noté'], 'headers' => self::headers($hB)]);
        self::assertSame(409, $patch($hA, ['body' => 'Trop tard.']));
    }

    // ---- Promotion ----

    public function testMemoIsPromotedToATopicWithoutBeingRewritten(): void
    {
        [$client, $hA, $familyId, $childId] = $this->family('msg-promote@example.com');
        $hB = $this->member($client, $familyId, 'msg-promote-b@example.com', MembershipRole::Parent);
        $memo = $this->memo($client, $familyId, $hB, 'Inscriptions au stage de foot avant le 15 janvier.', $childId);
        $client->request('POST', '/api/exchanges/'.$memo['id'].'/messages', ['json' => ['text' => 'Je le mets à suivre.'], 'headers' => $hA]);

        $promote = static fn (array $json): \Symfony\Contracts\HttpClient\ResponseInterface => $client->request('POST', '/api/exchanges/'.$memo['id'].'/promote', ['json' => $json, 'headers' => $hA]);
        self::assertSame(422, $promote(['type' => 'todo'])->getStatusCode(), 'Un sujet a un titre.');

        $res = $promote(['type' => 'todo', 'title' => 'Inscription au stage de foot', 'deadline' => self::day('+30 days'), 'assigneeMembershipId' => $hB['_membershipId']]);
        self::assertSame(200, $res->getStatusCode(), $res->getContent(false));
        $topic = $res->toArray();
        self::assertSame('topic', $topic['nature']);
        self::assertSame('todo', $topic['type']);
        self::assertSame('Inscriptions au stage de foot avant le 15 janvier.', $topic['body']);
        self::assertSame($childId, $topic['childId']);
        self::assertNotNull($topic['promotedAt']);
        self::assertCount(1, $topic['messages'], 'Les réponses restent dans le fil.');
        self::assertSame('assigned_to', $topic['stateKey']);

        self::assertSame(409, $promote(['type' => 'todo', 'title' => 'Encore'])->getStatusCode());
        self::assertSame([], $this->list($client, $familyId, $hA, '?nature=memo'));
        self::assertContains($memo['id'], array_column($this->list($client, $familyId, $hA), 'id'));
    }

    // ---- Sujets : tri, horizon, statut, responsable ----

    public function testTopicsAreSortedByHorizon(): void
    {
        [$client, $h, $familyId] = $this->family('msg-horizon@example.com');
        $later = $this->topic($client, $familyId, $h, ['title' => 'Vacances de printemps', 'concernedStart' => self::day('+4 months'), 'concernedEnd' => self::day('+4 months +15 days')]);
        $undated = $this->topic($client, $familyId, $h, ['title' => 'Entrée au lycée']);
        $week = $this->topic($client, $familyId, $h, ['type' => 'appointment', 'title' => 'Réunion parents-profs', 'concernedStart' => self::day('+6 days')]);
        $overdue = $this->topic($client, $familyId, $h, ['title' => 'Choisir le centre aéré', 'deadline' => self::day('-2 days')]);
        $soon = $this->topic($client, $familyId, $h, ['title' => 'Stage de foot', 'deadline' => self::day('+30 days')]);

        $list = $this->list($client, $familyId, $h, '?status=open');
        self::assertSame([$overdue['id'], $week['id'], $soon['id'], $later['id'], $undated['id']], array_column($list, 'id'));
        self::assertSame(['overdue', 'this_week', 'next_3_months', 'later', 'undated'], array_column($list, 'horizon'));
        self::assertSame('unassigned', $list[1]['stateKey']);
        self::assertSame(['count' => '0'], $list[0]['stateParams']);
    }

    public function testConcernedRangeIsValidated(): void
    {
        [$client, $h, $familyId] = $this->family('msg-range@example.com');
        $res = $client->request('POST', '/api/families/'.$familyId.'/exchanges', [
            'json' => ['type' => 'discussion', 'title' => 'Vacances', 'concernedStart' => self::day('+10 days'), 'concernedEnd' => self::day('+5 days')],
            'headers' => $h,
        ]);
        self::assertSame(422, $res->getStatusCode());
    }

    public function testTopicIsMarkedDoneThenReopened(): void
    {
        [$client, $h, $familyId] = $this->family('msg-done@example.com');
        $todo = $this->topic($client, $familyId, $h, ['type' => 'todo', 'title' => 'Renouveler le passeport']);
        $decision = $this->topic($client, $familyId, $h, ['type' => 'decision', 'title' => 'Qui y va ?', 'options' => [['label' => 'Moi'], ['label' => 'Toi']]]);
        $patch = static fn (string $id, array $json): \Symfony\Contracts\HttpClient\ResponseInterface => $client->request('PATCH', '/api/exchanges/'.$id, [
            'json' => $json, 'headers' => $h + ['Content-Type' => 'application/merge-patch+json'],
        ]);

        $done = $patch($todo['id'], ['status' => 'done']);
        self::assertSame(200, $done->getStatusCode());
        self::assertSame('done', $done->toArray()['status']);
        self::assertNull($done->toArray()['horizon']);
        self::assertSame([$todo['id']], array_column($this->list($client, $familyId, $h, '?status=done'), 'id'));

        self::assertSame('open', $patch($todo['id'], ['status' => 'open'])->toArray()['status']);
        self::assertSame(422, $patch($decision['id'], ['status' => 'done'])->getStatusCode(), 'Une décision se tranche.');
    }

    public function testAssigneeMustBeAnAdultOfTheFamilyOnATodo(): void
    {
        [$client, $h, $familyId] = $this->family('msg-assignee@example.com');
        $hB = $this->member($client, $familyId, 'msg-assignee-b@example.com', MembershipRole::StepParent);
        $hC = $this->member($client, $familyId, 'msg-assignee-c@example.com', MembershipRole::Child);
        $todo = $this->topic($client, $familyId, $h, ['type' => 'todo', 'title' => 'Inscription foot']);
        $talk = $this->topic($client, $familyId, $h, ['title' => 'Discussion']);
        $patch = static fn (string $id, ?string $assignee): \Symfony\Contracts\HttpClient\ResponseInterface => $client->request('PATCH', '/api/exchanges/'.$id, [
            'json' => ['assigneeMembershipId' => $assignee], 'headers' => $h + ['Content-Type' => 'application/merge-patch+json'],
        ]);

        $res = $patch($todo['id'], $hB['_membershipId']);
        self::assertSame(200, $res->getStatusCode());
        self::assertSame('assigned_to', $res->toArray()['stateKey']);
        self::assertSame(['name' => 'Msg-assignee-b'], $res->toArray()['stateParams']);

        self::assertSame(422, $patch($todo['id'], $hC['_membershipId'])->getStatusCode(), 'Un enfant n\'est pas responsable.');
        self::assertSame(422, $patch($talk['id'], $hB['_membershipId'])->getStatusCode(), 'Une discussion n\'a pas de responsable.');
        self::assertNull($patch($todo['id'], '')->toArray()['assigneeMembershipId']);
    }

    public function testDecisionStateSaysWhoIsAwaited(): void
    {
        [$client, $hA, $familyId] = $this->family('msg-state-a@example.com');
        $hB = $this->member($client, $familyId, 'marc-state@example.com', MembershipRole::Parent);
        $decision = $this->topic($client, $familyId, $hA, ['type' => 'decision', 'title' => 'Vacances de printemps', 'options' => [['label' => 'On inverse'], ['label' => 'On garde le planning']]]);

        self::assertSame('awaiting_me', $this->list($client, $familyId, $hA)[0]['stateKey']);

        $client->request('POST', '/api/exchanges/'.$decision['id'].'/decide', ['json' => ['optionId' => $decision['options'][0]['id']], 'headers' => $hA]);
        $mine = $this->list($client, $familyId, $hA)[0];
        self::assertSame('awaiting_other', $mine['stateKey']);
        self::assertSame(['name' => 'Marc-state'], $mine['stateParams']);
        self::assertSame('awaiting_me', $this->list($client, $familyId, $hB)[0]['stateKey']);
    }

    // ---- Flux : filtre enfant, archivage, curseur ----

    public function testChildFilterKeepsWholeFamilyItems(): void
    {
        [$client, $h, $familyId, $julesId] = $this->family('msg-child-filter@example.com');
        $clemenceId = $this->addChild($familyId, 'Clémence');
        $jules = $this->memo($client, $familyId, $h, 'Devoirs de Jules.', $julesId);
        $family = $this->memo($client, $familyId, $h, 'Sac de piscine.');
        $this->memo($client, $familyId, $h, 'Téléphone de Clémence.', $clemenceId);

        $ids = array_column($this->list($client, $familyId, $h, '?nature=memo&child='.$julesId), 'id');
        sort($ids);
        $expected = [$jules['id'], $family['id']];
        sort($expected);
        self::assertSame($expected, $ids);
    }

    public function testOldMemosAreArchivedAndTheFeedIsPaginatedByCursor(): void
    {
        [$client, $h, $familyId] = $this->family('msg-archive@example.com');
        $old = $this->memo($client, $familyId, $h, 'Vieux mot.');
        $ids = [];
        foreach (['Un', 'Deux', 'Trois'] as $i => $text) {
            $ids[] = $this->memo($client, $familyId, $h, $text)['id'];
        }
        $this->em()->getConnection()->executeStatement(
            "UPDATE exchanges SET last_activity_at = NOW() - INTERVAL '40 days' WHERE id = ?",
            [$old['id']],
        );

        $feed = $this->list($client, $familyId, $h, '?nature=memo');
        self::assertNotContains($old['id'], array_column($feed, 'id'));
        self::assertSame([$old['id']], array_column($this->list($client, $familyId, $h, '?nature=memo&archived=1'), 'id'));

        // Curseur : tout ce qui précède strictement le premier mot reçu.
        $first = $feed[0];
        $next = $this->list($client, $familyId, $h, '?nature=memo&before='.rawurlencode($first['lastActivityAt']).'&beforeId='.$first['id']);
        self::assertSame(\array_slice(array_column($feed, 'id'), 1), array_column($next, 'id'));
        self::assertSame(422, $client->request('GET', '/api/families/'.$familyId.'/exchanges?nature=memo&before=hier', ['headers' => $h])->getStatusCode());
    }

    // ---- Mobile (étape 3) : réponses dans le flux, badge exposé ----

    public function testMemoFeedCarriesRepliesButTopicListDoesNot(): void
    {
        [$client, $hA, $familyId] = $this->family('msg-feed-a@example.com');
        $hB = $this->member($client, $familyId, 'msg-feed-b@example.com', MembershipRole::Parent);
        $memo = $this->memo($client, $familyId, $hA, 'Pull rouge oublié.');
        $client->request('POST', '/api/exchanges/'.$memo['id'].'/messages', ['json' => ['text' => 'Je le rapporte lundi.'], 'headers' => self::headers($hB)]);
        $topic = $this->topic($client, $familyId, $hA, ['title' => 'Stage de foot']);
        $client->request('POST', '/api/exchanges/'.$topic['id'].'/messages', ['json' => ['text' => 'On inscrit ?'], 'headers' => self::headers($hB)]);

        $feed = $this->list($client, $familyId, $hA, '?nature=memo');
        self::assertIsArray($feed[0]['messages']);
        self::assertSame(['Je le rapporte lundi.'], array_column($feed[0]['messages'], 'text'));
        self::assertSame([], $this->list($client, $familyId, $hA)[0]['messages'] ?? []);
    }

    public function testAttentionBadgeCountsWhatAwaitsTheCaller(): void
    {
        [$client, $hA, $familyId] = $this->family('msg-badge-a@example.com');
        $hB = $this->member($client, $familyId, 'msg-badge-b@example.com', MembershipRole::Parent);
        $hChild = $this->member($client, $familyId, 'msg-badge-c@example.com', MembershipRole::Child);
        $this->memo($client, $familyId, $hB, 'Un mot pour A.');
        $this->topic($client, $familyId, $hB, ['title' => 'En retard', 'deadline' => self::day('-2 days')]);
        $this->topic($client, $familyId, $hB, ['title' => 'Plus tard', 'concernedStart' => self::day('+6 months')]);

        $badge = static fn (array $h): array => $client->request('GET', '/api/families/'.$familyId.'/messages/attention', ['headers' => self::headers($h)])->toArray();
        self::assertSame(['familyId' => $familyId, 'count' => 2], array_intersect_key($badge($hA), ['familyId' => 1, 'count' => 1]));
        self::assertSame(1, $badge($hB)['count'], 'Son propre mot ne l\'attend pas ; le retard, si.');
        self::assertSame(1, $badge($hChild)['count'], 'M-3 : le mot ne compte pas pour un enfant.');
    }

    // ---- Notifications (étape 4, §7) ----

    /**
     * Notifications d'un type mises en file par la **dernière** requête (le noyau redémarre entre deux).
     *
     * @return list<SendNotification>
     */
    private function queued(string $type): array
    {
        $transport = self::getContainer()->get('messenger.transport.async');
        self::assertInstanceOf(InMemoryTransport::class, $transport);
        $out = [];
        foreach ($transport->getSent() as $envelope) {
            $message = $envelope->getMessage();
            if ($message instanceof SendNotification && $type === $message->type) {
                $out[] = $message;
            }
        }

        return $out;
    }

    public function testMemoNotifiesAdultsOnlyAndNeverCarriesItsText(): void
    {
        [$client, $h, $familyId, $childId] = $this->family('notif-memo@example.com');
        $hMarc = $this->member($client, $familyId, 'marc.notif@example.com', MembershipRole::Parent);
        $hLeo = $this->member($client, $familyId, 'leo.notif@example.com', MembershipRole::Child);

        $this->memo($client, $familyId, $h, 'Clémence privée de téléphone', $childId);

        $notifs = $this->queued('memo_posted');
        self::assertSame([$hMarc['_userId']], array_map(static fn (SendNotification $n): string => $n->recipientUserId, $notifs), 'M-3 : jamais le rôle enfant, jamais l\'auteur.');
        self::assertNotContains($hLeo['_userId'], array_map(static fn (SendNotification $n): string => $n->recipientUserId, $notifs));
        $refs = $notifs[0]->payloadRefs;
        self::assertSame($childId, $refs['childId']);
        self::assertArrayHasKey('authorId', $refs);
        $raw = json_encode($refs, \JSON_THROW_ON_ERROR | \JSON_UNESCAPED_UNICODE);
        self::assertStringNotContainsString('téléphone', $raw, 'Le texte du mot ne voyage pas.');
        self::assertStringNotContainsString('Jules', $raw, 'Le prénom (🔒) non plus : seul son identifiant.');
    }

    public function testMemosOfTheSameAuthorWithinTenMinutesNotifyOnce(): void
    {
        [$client, $h, $familyId] = $this->family('notif-burst@example.com');
        $hMarc = $this->member($client, $familyId, 'marc.burst@example.com', MembershipRole::Parent);

        // Le noyau redémarre entre deux requêtes et vide la file en mémoire : on la relève à chaque fois.
        $counts = [];
        foreach (['Premier', 'Deuxième', 'Troisième'] as $text) {
            $this->memo($client, $familyId, $h, $text);
            $counts[] = \count($this->queued('memo_posted'));
        }
        self::assertSame([1, 0, 0], $counts, 'Anti-rafale : une seule notification.');

        // Un autre auteur n'est pas concerné par la rafale du premier.
        $this->memo($client, $familyId, $hMarc, 'Bien reçu');
        self::assertCount(1, $this->queued('memo_posted'));
    }

    public function testRepliesNotifyAsMemoOrTopicReplies(): void
    {
        [$client, $h, $familyId] = $this->family('notif-reply@example.com');
        $hMarc = $this->member($client, $familyId, 'marc.reply@example.com', MembershipRole::Parent);
        $hLeo = $this->member($client, $familyId, 'leo.reply@example.com', MembershipRole::Child);
        $memo = $this->memo($client, $familyId, $h, 'Sac de piscine');
        $topic = $this->topic($client, $familyId, $h, ['title' => 'Centre aéré']);

        $memoReplies = [];
        foreach (['Je le prends', 'Et la serviette'] as $text) {
            $res = $client->request('POST', '/api/exchanges/'.$memo['id'].'/messages', ['json' => ['text' => $text], 'headers' => self::headers($hMarc)]);
            self::assertSame(201, $res->getStatusCode(), $res->getContent(false));
            $memoReplies = [...$memoReplies, ...$this->queued('memo_replied')];
        }
        self::assertCount(1, $memoReplies, 'Deux réponses rapprochées : une notification.');
        self::assertArrayNotHasKey('exchangeId', $memoReplies[0]->payloadRefs, 'Un mot s\'ouvre dans le flux, pas en détail.');

        $res = $client->request('POST', '/api/exchanges/'.$topic['id'].'/messages', ['json' => ['text' => 'Inscrit ?'], 'headers' => self::headers($hMarc)]);
        self::assertSame(201, $res->getStatusCode(), $res->getContent(false));
        $topicReplies = $this->queued('exchange_message');
        self::assertCount(2, $topicReplies, 'Le créateur et l\'enfant habilité suivent le sujet.');
        self::assertContains($hLeo['_userId'], array_map(static fn (SendNotification $n): string => $n->recipientUserId, $topicReplies));
        self::assertSame($topic['id'], $topicReplies[0]->payloadRefs['exchangeId']);
        self::assertSame($hMarc['_membershipId'], $topicReplies[0]->payloadRefs['authorId']);
    }

    public function testEmailSubjectsAreGenericAndAMemoEmailNeverQuotesIt(): void
    {
        [$client, , $familyId, $childId] = $this->family('notif-email@example.com');
        $hMarc = $this->member($client, $familyId, 'marc.email@example.com', MembershipRole::Parent);
        $handler = self::getContainer()->get(SendNotificationHandler::class);
        self::assertInstanceOf(SendNotificationHandler::class, $handler);

        $handler(new SendNotification('memo_posted:e1:'.$hMarc['_userId'], $hMarc['_userId'], $familyId, 'memo_posted', [
            'authorId' => $hMarc['_membershipId'],
            'childId' => $childId,
        ]));
        $email = $this->lastEmail();
        self::assertSame('Nouveau mot de Marc.email', $email->getSubject());
        self::assertStringContainsString('Marc.email vous a laissé un mot concernant Jules. Ouvrez l\'application pour le lire.', (string) $email->getTextBody());
        self::assertStringContainsString('/messages?family='.$familyId."\n", $email->getTextBody()."\n");

        $handler(new SendNotification('exchange_opened:e2:'.$hMarc['_userId'], $hMarc['_userId'], $familyId, 'exchange_opened', [
            'exchangeId' => 'ex-1',
            'title' => 'Colonie de vacances',
            'authorId' => 'retiré-depuis',
        ]));
        $email = $this->lastEmail();
        self::assertSame('Nouveau sujet à suivre', $email->getSubject(), 'M-4 : le titre ne s\'affiche pas dans la boîte de réception.');
        self::assertStringContainsString('Un parent a ouvert le sujet « Colonie de vacances ».', (string) $email->getTextBody());
        self::assertStringContainsString('/messages/sujets/ex-1?family='.$familyId."\n", $email->getTextBody()."\n");
    }

    /** L'envoi est synchrone (revue 2026-12 H2) : l'e-mail se lit chez le Mailer, pas dans la file. */
    private function lastEmail(): TemplatedEmail
    {
        $logger = self::getContainer()->get('mailer.message_logger_listener');
        self::assertInstanceOf(MessageLoggerListener::class, $logger);
        $sent = $logger->getEvents()->getMessages();
        $email = end($sent);
        self::assertInstanceOf(TemplatedEmail::class, $email);

        return $email;
    }
}
