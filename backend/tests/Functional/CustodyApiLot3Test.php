<?php

declare(strict_types=1);

namespace App\Tests\Functional;

use ApiPlatform\Test\Client;
use App\Entity\Family;
use App\Entity\Membership;
use App\Entity\User;
use App\Enum\MembershipRole;
use App\Enum\MembershipStatus;
use App\Enum\UserStatus;
use App\Message\PurgeStaleHolidayDrafts;
use App\Message\SendNotification;
use App\MessageHandler\PurgeStaleHolidayDraftsHandler;
use App\Repository\FamilyRepository;
use App\Rgpd\Export\UserDataExporter;
use App\Service\Custody\CustodyGenerator;
use Symfony\Bundle\FrameworkBundle\Console\Application;
use Symfony\Component\Clock\Clock;
use Symfony\Component\Clock\Test\ClockSensitiveTrait;
use Symfony\Component\Console\Tester\CommandTester;
use Symfony\Component\Messenger\Transport\InMemory\InMemoryTransport;
use Symfony\Component\PasswordHasher\Hasher\UserPasswordHasherInterface;
use Symfony\Component\Uid\Uuid;

/**
 * Lot 3 — endpoints garde : pattern, days, exceptions, stats ; famille unie (404/409) ; droits.
 */
final class CustodyApiLot3Test extends ApiAuthTestCase
{
    use ClockSensitiveTrait;

    /** @return array{0: Client, 1: array<string,string>, 2: string, 3: string, 4: string} */
    private function separatedFamilyWithTwoParents(string $email): array
    {
        [$client, $token] = $this->authenticatedClient($email);
        $auth = $this->bearer($token);
        $familyId = $client->request('POST', '/api/families', [
            'json' => ['name' => 'Famille Garde', 'type' => 'separated'],
            'headers' => $auth,
        ])->toArray()['id'];

        // Membership du créateur (parent A).
        $members = $client->request('GET', '/api/families/'.$familyId.'/members', [
            'headers' => $auth + ['X-Family-Id' => $familyId],
        ])->toArray();
        $parentA = $members[0]['id'];

        // Parent B seedé directement.
        $parentB = $this->addParent($familyId, 'b-'.$email);

        return [$client, $auth + ['X-Family-Id' => $familyId], $familyId, $parentA, $parentB];
    }

    private function addParent(string $familyId, string $email): string
    {
        $hasher = self::getContainer()->get(UserPasswordHasherInterface::class);
        $families = self::getContainer()->get(FamilyRepository::class);
        self::assertInstanceOf(UserPasswordHasherInterface::class, $hasher);
        self::assertInstanceOf(FamilyRepository::class, $families);
        $family = $families->find(Uuid::fromString($familyId));
        self::assertInstanceOf(Family::class, $family);

        // Compte actif : certains tests se connectent ensuite avec ce membre.
        $u = (new User())->setEmail($email)->setStatus(UserStatus::Active)->setEmailVerifiedAt(Clock::get()->now());
        $u->setPasswordHash($hasher->hashPassword($u, self::PASSWORD));
        $m = (new Membership())->setUser($u)->setFamily($family)->setRole(MembershipRole::Parent)->setStatus(MembershipStatus::Active);
        $this->em()->persist($u);
        $this->em()->persist($m);
        $this->em()->flush();

        return (string) $m->getId();
    }

    private function addChild(string $familyId, string $email): string
    {
        $hasher = self::getContainer()->get(UserPasswordHasherInterface::class);
        $families = self::getContainer()->get(FamilyRepository::class);
        self::assertInstanceOf(UserPasswordHasherInterface::class, $hasher);
        self::assertInstanceOf(FamilyRepository::class, $families);
        $family = $families->find(Uuid::fromString($familyId));
        self::assertInstanceOf(Family::class, $family);

        // Compte actif : certains tests se connectent ensuite avec ce membre.
        $u = (new User())->setEmail($email)->setStatus(UserStatus::Active)->setEmailVerifiedAt(Clock::get()->now());
        $u->setPasswordHash($hasher->hashPassword($u, self::PASSWORD));
        $m = (new Membership())->setUser($u)->setFamily($family)->setRole(MembershipRole::Child)->setStatus(MembershipStatus::Active);
        $this->em()->persist($u);
        $this->em()->persist($m);
        $this->em()->flush();

        return (string) $m->getId();
    }

    public function testRejectsFutureAnchorAndNonParentExceptionTarget(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $parentA, $parentB] = $this->separatedFamilyWithTwoParents('cust-guard@example.com');

        // P2-A : une date d'ancrage future est refusée (422) — sinon jours obsolètes non régénérés.
        $future = $client->request('PUT', '/api/families/'.$familyId.'/custody/pattern', [
            'json' => ['kind' => 'alternating', 'anchorDate' => '2026-12-01', 'handoverWeekday' => 0, 'handoverTime' => '19:00', 'parentAMembershipId' => $parentA, 'parentBMembershipId' => $parentB],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ]);
        self::assertSame(422, $future->getStatusCode(), 'ancre future refusée');

        // P2-E : un membership enfant ne peut pas être titulaire d'une exception (422).
        $childId = $this->addChild($familyId, 'child-'.uniqid().'@example.com');
        $exc = $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => ['startDate' => '2026-07-15', 'endDate' => '2026-07-15', 'parentMembershipId' => $childId],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ]);
        self::assertSame(422, $exc->getStatusCode(), 'titulaire d\'exception non-parent refusé');
    }

    /** Simule le worker asynchrone (le PUT pattern dispatche RegenerateCustody en in-memory en test). */
    private function runGeneration(string $familyId): void
    {
        $gen = self::getContainer()->get(CustodyGenerator::class);
        $families = self::getContainer()->get(FamilyRepository::class);
        self::assertInstanceOf(CustodyGenerator::class, $gen);
        self::assertInstanceOf(FamilyRepository::class, $families);
        $family = $families->find(Uuid::fromString($familyId));
        self::assertInstanceOf(Family::class, $family);
        $gen->generate($family);
    }

    public function testPatternDaysStatsAndException(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $parentA, $parentB] = $this->separatedFamilyWithTwoParents('cust1@example.com');

        // PUT pattern (alternating).
        $put = $client->request('PUT', '/api/families/'.$familyId.'/custody/pattern', [
            'json' => ['kind' => 'alternating', 'anchorDate' => '2026-06-21', 'handoverWeekday' => 0, 'handoverTime' => '19:00', 'parentAMembershipId' => $parentA, 'parentBMembershipId' => $parentB],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ]);
        self::assertSame(200, $put->getStatusCode());
        self::assertSame('alternating', $put->toArray()['kind']);

        // GET pattern.
        self::assertSame(200, $client->request('GET', '/api/families/'.$familyId.'/custody/pattern', ['headers' => $h])->getStatusCode());

        // Simule le worker → matérialise les jours.
        $this->runGeneration($familyId);

        // GET days sur juillet.
        $days = $client->request('GET', '/api/families/'.$familyId.'/custody/days?from=2026-07-01&to=2026-07-31', ['headers' => $h]);
        self::assertSame(200, $days->getStatusCode());
        self::assertCount(31, $days->toArray());

        // GET stats.
        $stats = $client->request('GET', '/api/families/'.$familyId.'/custody/stats?from=2026-07-01&to=2026-07-31', ['headers' => $h]);
        self::assertSame(200, $stats->getStatusCode());
        self::assertSame(31, $stats->toArray()['total']);

        // POST exception (un jour chez B).
        $exc = $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => ['startDate' => '2026-07-15', 'endDate' => '2026-07-15', 'parentMembershipId' => $parentB, 'reason' => 'imprévu'],
            'headers' => $h,
        ]);
        self::assertSame(201, $exc->getStatusCode());
        $excId = $exc->toArray()['id'];

        // Le jour est bien passé en exception (B).
        $july15 = array_values(array_filter(
            $client->request('GET', '/api/families/'.$familyId.'/custody/days?from=2026-07-15&to=2026-07-15', ['headers' => $h])->toArray(),
            static fn ($d) => '2026-07-15' === $d['date'],
        ))[0];
        self::assertSame('exception', $july15['source']);
        self::assertSame($parentB, $july15['parentMembershipId']);

        // DELETE exception → recalcul.
        self::assertSame(204, $client->request('DELETE', '/api/families/'.$familyId.'/custody/exceptions/'.$excId, ['headers' => $h])->getStatusCode());
    }

    /**
     * Ré-échanger la MÊME date remplace l'exception au lieu de l'empiler.
     *
     * Deux exceptions contradictoires sur un même jour laissaient l'ordre d'application du moteur
     * — non l'utilisateur — décider chez qui l'enfant dort, et l'écran Réglages en listait deux.
     */
    public function testSecondExceptionOnSameRangeReplacesTheFirst(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $parentA, $parentB] = $this->separatedFamilyWithTwoParents('cust-swap@example.com');
        $this->putPattern($client, $h, $familyId, $parentA, $parentB);
        $this->runGeneration($familyId);

        $first = $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => ['startDate' => '2026-07-15', 'endDate' => '2026-07-15', 'parentMembershipId' => $parentB, 'reason' => 'Échange'],
            'headers' => $h,
        ]);
        self::assertSame(201, $first->getStatusCode());
        $firstId = $first->toArray()['id'];

        // Même plage, même parent : rien de neuf — l'existante est rendue telle quelle.
        $replay = $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => ['startDate' => '2026-07-15', 'endDate' => '2026-07-15', 'parentMembershipId' => $parentB, 'reason' => 'Échange'],
            'headers' => $h,
        ]);
        self::assertSame($firstId, $replay->toArray()['id'], 'un rejeu à l\'identique ne crée pas de jumelle');

        // Même plage, même parent, motif corrigé : l'existante est mise à jour, pas doublée.
        $amended = $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => ['startDate' => '2026-07-15', 'endDate' => '2026-07-15', 'parentMembershipId' => $parentB, 'reason' => 'Stage de foot'],
            'headers' => $h,
        ]);
        self::assertSame($firstId, $amended->toArray()['id']);
        self::assertSame('Stage de foot', $amended->toArray()['reason']);

        // Ré-échange (retour chez A) : l'ancienne exception disparaît, une seule subsiste.
        $second = $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => ['startDate' => '2026-07-15', 'endDate' => '2026-07-15', 'parentMembershipId' => $parentA, 'reason' => 'Échange'],
            'headers' => $h,
        ]);
        self::assertSame(201, $second->getStatusCode());
        self::assertNotSame($firstId, $second->toArray()['id']);

        $list = $client->request('GET', '/api/families/'.$familyId.'/custody/exceptions', ['headers' => $h])->toArray();
        $onJuly15 = array_values(array_filter($list, static fn ($e) => '2026-07-15' === $e['startDate']));
        self::assertCount(1, $onJuly15, 'une seule exception sur la date ré-échangée');
        self::assertSame($parentA, $onJuly15[0]['parentMembershipId']);

        $july15 = array_values(array_filter(
            $client->request('GET', '/api/families/'.$familyId.'/custody/days?from=2026-07-15&to=2026-07-15', ['headers' => $h])->toArray(),
            static fn ($d) => '2026-07-15' === $d['date'],
        ))[0];
        self::assertSame($parentA, $july15['parentMembershipId']);

        // Une exception d'une AUTRE plage n'est pas touchée par le remplacement.
        $other = $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => ['startDate' => '2026-07-20', 'endDate' => '2026-07-22', 'parentMembershipId' => $parentB],
            'headers' => $h,
        ]);
        self::assertSame(201, $other->getStatusCode());
        $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => ['startDate' => '2026-07-15', 'endDate' => '2026-07-15', 'parentMembershipId' => $parentB],
            'headers' => $h,
        ]);
        $after = $client->request('GET', '/api/families/'.$familyId.'/custody/exceptions', ['headers' => $h])->toArray();
        self::assertCount(2, $after, 'seule l\'exception de plage identique est remplacée');
    }

    /**
     * Échange à l'heure près (cdc §3.4) — les deux exemples de la demande du 2026-09-11, joués de
     * bout en bout : les jours matérialisés doivent porter le découpage annoncé, et la journée
     * revenir au parent **majoritaire**.
     */
    public function testHourlySwapSlicesTheMaterialisedDays(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $parentA, $parentB] = $this->separatedFamilyWithTwoParents('cust-hourly@example.com');
        // Rythme personnalisé : A le 25/09, B les 26, 27 et 28, A le 29 — la séquence de l'exemple.
        // L'ancre tombe un dimanche, le motif est donc lu à partir de ce jour-là.
        $put = $client->request('PUT', '/api/families/'.$familyId.'/custody/pattern', [
            'json' => [
                'kind' => 'custom',
                'anchorDate' => '2026-06-21',
                'handoverWeekday' => 0,
                'handoverTime' => '18:00',
                'dayStartTime' => '08:00',
                'parentAMembershipId' => $parentA,
                'parentBMembershipId' => $parentB,
                // 96 jours séparent l'ancre du 25/09, soit l'index 12 du cycle de 14 : le motif est
                // écrit pour que 25 → A, 26/27/28 → B et 29 → A (indices 12, 13, 0, 1, 2).
                'customPattern' => ['B', 'B', 'A', 'A', 'A', 'A', 'A', 'A', 'A', 'A', 'A', 'A', 'A', 'B'],
            ],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ]);
        self::assertSame(200, $put->getStatusCode());
        $this->runGeneration($familyId);

        $daysOf = static function (string $from, string $to) use ($client, $h, $familyId): array {
            $out = [];
            foreach ($client->request('GET', '/api/families/'.$familyId.'/custody/days?from='.$from.'&to='.$to, ['headers' => $h])->toArray() as $day) {
                $out[$day['date']] = $day;
            }

            return $out;
        };

        // Le dernier jour d'un bloc porte la transmission : il est déjà partagé avant tout échange.
        $before = $daysOf('2026-09-25', '2026-09-29');
        self::assertSame(
            [['from' => '00:00', 'to' => '18:00'], ['from' => '18:00', 'to' => '24:00']],
            array_map(static fn (array $s) => ['from' => $s['from'], 'to' => $s['to']], $before['2026-09-25']['segments']),
            'le 25 est le dernier jour de A : il se partage à 18:00',
        );
        self::assertCount(1, $before['2026-09-26']['segments'], 'un jour en plein bloc reste uni');

        // Exemple 1 — « le 26 pour A » : du 25 à 18:00 au 26 à 18:00.
        $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => [
                'startDate' => '2026-09-25', 'startTime' => '18:00',
                'endDate' => '2026-09-26', 'endTime' => '18:00',
                'parentMembershipId' => $parentA, 'reason' => 'Échange',
            ],
            'headers' => $h,
        ]);

        $after = $daysOf('2026-09-25', '2026-09-29');
        // Le 25 redevient uni : A ne rend plus les enfants ce soir-là.
        self::assertCount(1, $after['2026-09-25']['segments']);
        self::assertSame($parentA, $after['2026-09-25']['parentMembershipId']);
        // Le 26 passe à A jusqu'à 18:00, puis revient à B.
        self::assertSame(
            [
                ['from' => '00:00', 'to' => '18:00', 'parent' => $parentA],
                ['from' => '18:00', 'to' => '24:00', 'parent' => $parentB],
            ],
            array_map(static fn (array $s) => ['from' => $s['from'], 'to' => $s['to'], 'parent' => $s['parent']], $after['2026-09-26']['segments']),
        );
        // 18 h sur 24 chez A : la journée lui est comptée.
        self::assertSame($parentA, $after['2026-09-26']['parentMembershipId']);
        self::assertSame('exception', $after['2026-09-26']['source']);

        // Exemple 2 — « le 28 pour A », sans veille à prolonger : du 28 à 08:00 au 28 à 18:00.
        $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => [
                'startDate' => '2026-09-28', 'startTime' => '08:00',
                'endDate' => '2026-09-28', 'endTime' => '18:00',
                'parentMembershipId' => $parentA, 'reason' => 'Échange',
            ],
            'headers' => $h,
        ]);

        $final = $daysOf('2026-09-25', '2026-09-29');
        // « B jusqu'à 8h, A ensuite » : la tranche d'échange fusionne avec le rythme qui suit.
        self::assertSame(
            [
                ['from' => '00:00', 'to' => '08:00', 'parent' => $parentB],
                ['from' => '08:00', 'to' => '24:00', 'parent' => $parentA],
            ],
            array_map(static fn (array $s) => ['from' => $s['from'], 'to' => $s['to'], 'parent' => $s['parent']], $final['2026-09-28']['segments']),
        );
        self::assertSame($parentA, $final['2026-09-28']['parentMembershipId']);
        // Le 29 reste entièrement chez A, comme avant l'échange.
        self::assertCount(1, $final['2026-09-29']['segments']);
        self::assertSame($parentA, $final['2026-09-29']['parentMembershipId']);
    }

    /** Heure illisible ou créneau vide : refus 422 plutôt qu'un échange sans effet. */
    /**
     * `app:custody:regenerate` : des jours écrits avant la matérialisation horaire (`segments`
     * NULL, une seule teinte) retrouvent leur découpage à l'heure d'échange sans attendre
     * l'extension quotidienne de l'horizon.
     */
    public function testRegenerateCommandRestoresSegmentsOfLegacyDays(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $parentA, $parentB] = $this->separatedFamilyWithTwoParents('cust-regen@example.com');
        $this->putPattern($client, $h, $familyId, $parentA, $parentB);
        $this->runGeneration($familyId);

        $db = $this->em()->getConnection();
        $countSegments = static fn (): int => (int) $db->fetchOne('SELECT COUNT(segments) FROM custody_days WHERE family_id = ?', [$familyId]);
        self::assertGreaterThan(0, $countSegments());

        // Ce qu'a laissé la migration : des jours entiers, sans découpage.
        $db->executeStatement('UPDATE custody_days SET segments = NULL WHERE family_id = ?', [$familyId]);

        self::assertNotNull(self::$kernel);
        $tester = new CommandTester((new Application(self::$kernel))->find('app:custody:regenerate'));
        self::assertSame(0, $tester->execute([]));
        self::assertGreaterThan(0, $countSegments(), 'les jours d\'échange sont de nouveau partagés');

        $split = array_filter(
            $client->request('GET', '/api/families/'.$familyId.'/custody/days?from=2026-07-01&to=2026-07-31', ['headers' => $h])->toArray(),
            static fn (array $d): bool => \count($d['segments']) > 1,
        );
        self::assertNotEmpty($split);
        foreach ($split as $day) {
            self::assertSame('19:00', $day['segments'][0]['to'], 'le partage tombe à l\'heure d\'échange');
        }

        self::assertSame(2, $tester->execute(['family' => 'pas-un-uuid']));
    }

    public function testHourlySwapRejectsUnreadableOrEmptyWindow(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $parentA, $parentB] = $this->separatedFamilyWithTwoParents('cust-hourly2@example.com');
        $this->putPattern($client, $h, $familyId, $parentA, $parentB);

        $bad = $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => ['startDate' => '2026-07-15', 'startTime' => '25:61', 'endDate' => '2026-07-15', 'parentMembershipId' => $parentA],
            'headers' => $h,
        ]);
        self::assertSame(422, $bad->getStatusCode());

        $empty = $client->request('POST', '/api/families/'.$familyId.'/custody/exceptions', [
            'json' => [
                'startDate' => '2026-07-15', 'startTime' => '18:00',
                'endDate' => '2026-07-15', 'endTime' => '08:00',
                'parentMembershipId' => $parentA,
            ],
            'headers' => $h,
        ]);
        self::assertSame(422, $empty->getStatusCode(), 'un créneau qui finit avant de commencer est refusé');
    }

    /** @param array<string, string> $h */
    private function putPattern(Client $client, array $h, string $familyId, string $pa, string $pb): void
    {
        $client->request('PUT', '/api/families/'.$familyId.'/custody/pattern', [
            'json' => ['kind' => 'alternating', 'anchorDate' => '2026-06-21', 'handoverWeekday' => 0, 'handoverTime' => '19:00', 'parentAMembershipId' => $pa, 'parentBMembershipId' => $pb],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ]);
    }

    public function testManualHolidayAndRuleAppliesToDays(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $pa, $pb] = $this->separatedFamilyWithTwoParents('cust4@example.com');
        $this->putPattern($client, $h, $familyId, $pa, $pb);

        // Période manuelle.
        $holiday = $client->request('POST', '/api/families/'.$familyId.'/holidays', [
            'json' => ['label' => 'Pont', 'startDate' => '2026-07-06', 'endDate' => '2026-07-10'],
            'headers' => $h,
        ]);
        self::assertSame(201, $holiday->getStatusCode());
        $holidayId = $holiday->toArray()['id'];

        // Règle « tout chez B ».
        $rule = $client->request('PUT', '/api/holidays/'.$holidayId.'/rule', [
            'json' => ['kind' => 'fixed_parent', 'params' => ['parent' => 'B']],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ]);
        self::assertSame(200, $rule->getStatusCode());
        self::assertSame('fixed_parent', $rule->toArray()['ruleKind']);

        $this->runGeneration($familyId);

        $day = array_values(array_filter(
            $client->request('GET', '/api/families/'.$familyId.'/custody/days?from=2026-07-08&to=2026-07-08', ['headers' => $h])->toArray(),
            static fn ($d) => '2026-07-08' === $d['date'],
        ))[0];
        self::assertSame('holiday', $day['source']);
        self::assertSame($pb, $day['parentMembershipId']);

        // Liste des périodes.
        $list = $client->request('GET', '/api/families/'.$familyId.'/holidays', ['headers' => $h]);
        self::assertSame(200, $list->getStatusCode());
        self::assertCount(1, $list->toArray());
    }

    public function testImportHolidaysAsyncViaFakeProvider(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId] = $this->separatedFamilyWithTwoParents('cust5@example.com');

        // Réglages requis pour l'import (zone + académie).
        $client->request('PATCH', '/api/families/'.$familyId, [
            'json' => ['schoolZone' => 'A', 'academy' => 'Bordeaux'],
            'headers' => $h + ['Content-Type' => 'application/merge-patch+json'],
        ]);

        // Déclenche l'import (202, asynchrone).
        $import = $client->request('POST', '/api/families/'.$familyId.'/holidays/import', ['headers' => $h]);
        self::assertSame(202, $import->getStatusCode());

        // Simule le worker (le double renvoie 2 périodes).
        $handler = self::getContainer()->get(\App\MessageHandler\ImportSchoolHolidaysHandler::class);
        self::assertInstanceOf(\App\MessageHandler\ImportSchoolHolidaysHandler::class, $handler);
        $handler(new \App\Message\ImportSchoolHolidays($familyId));

        $list = $client->request('GET', '/api/families/'.$familyId.'/holidays', ['headers' => $h]);
        self::assertCount(2, $list->toArray());
        self::assertSame('official', $list->toArray()[0]['source']);
    }

    public function testValidationErrors(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $parentA, $parentB] = $this->separatedFamilyWithTwoParents('cust2@example.com');

        // handoverTime invalide.
        $r1 = $client->request('PUT', '/api/families/'.$familyId.'/custody/pattern', [
            'json' => ['kind' => 'alternating', 'anchorDate' => '2026-06-21', 'handoverWeekday' => 0, 'handoverTime' => '25:00', 'parentAMembershipId' => $parentA, 'parentBMembershipId' => $parentB],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ]);
        self::assertSame(422, $r1->getStatusCode());

        // parents identiques.
        $r2 = $client->request('PUT', '/api/families/'.$familyId.'/custody/pattern', [
            'json' => ['kind' => 'alternating', 'anchorDate' => '2026-06-21', 'handoverWeekday' => 0, 'handoverTime' => '19:00', 'parentAMembershipId' => $parentA, 'parentBMembershipId' => $parentA],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ]);
        self::assertSame(422, $r2->getStatusCode());

        // custom de mauvaise longueur.
        $r3 = $client->request('PUT', '/api/families/'.$familyId.'/custody/pattern', [
            'json' => ['kind' => 'custom', 'anchorDate' => '2026-06-21', 'handoverWeekday' => 0, 'handoverTime' => '19:00', 'parentAMembershipId' => $parentA, 'parentBMembershipId' => $parentB, 'customPattern' => ['A', 'B']],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ]);
        self::assertSame(422, $r3->getStatusCode());
    }

    public function testIntactFamilyReadsAreNotFoundAndMutationsConflict(): void
    {
        [$client, $token] = $this->authenticatedClient('cust3@example.com');
        $auth = $this->bearer($token);
        $familyId = $client->request('POST', '/api/families', [
            'json' => ['name' => 'Famille Unie', 'type' => 'intact'],
            'headers' => $auth,
        ])->toArray()['id'];
        $h = $auth + ['X-Family-Id' => $familyId];

        // Lecture → 404 (masquage fonctionnel).
        self::assertSame(404, $client->request('GET', '/api/families/'.$familyId.'/custody/pattern', ['headers' => $h])->getStatusCode());
        self::assertSame(404, $client->request('GET', '/api/families/'.$familyId.'/custody/days', ['headers' => $h])->getStatusCode());

        // Mutation → 409 (/errors/custody-not-applicable).
        $put = $client->request('PUT', '/api/families/'.$familyId.'/custody/pattern', [
            'json' => ['kind' => 'alternating', 'anchorDate' => '2026-06-21', 'handoverWeekday' => 0, 'handoverTime' => '19:00', 'parentAMembershipId' => (string) Uuid::v4(), 'parentBMembershipId' => (string) Uuid::v4()],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ]);
        self::assertSame(409, $put->getStatusCode());
        self::assertSame('/errors/custody-not-applicable', $put->toArray(false)['type']);
    }

    /** Spec planning-vacances §2.1/§2.2 : un planning `planned` s'applique en source `holiday`, à l'heure de chaque passage. */
    public function testPlannedRuleAppliesWithItsOwnHandoverTime(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $pa, $pb] = $this->separatedFamilyWithTwoParents('plan1@example.com');
        $this->putPattern($client, $h, $familyId, $pa, $pb);
        $holidayId = $client->request('POST', '/api/families/'.$familyId.'/holidays', [
            'json' => ['label' => 'Été', 'startDate' => '2026-07-06', 'endDate' => '2026-07-12'],
            'headers' => $h,
        ])->toArray()['id'];
        $json = $h + ['Content-Type' => 'application/json'];

        // Un passage le dernier jour est refusé : la sortie de vacances suit le rythme.
        $late = $client->request('PUT', '/api/holidays/'.$holidayId.'/rule', [
            'json' => ['kind' => 'planned', 'params' => ['firstSlot' => 'A', 'handovers' => [['date' => '2026-07-12', 'time' => '14:00']]]],
            'headers' => $json,
        ]);
        self::assertSame(422, $late->getStatusCode());

        $rule = $client->request('PUT', '/api/holidays/'.$holidayId.'/rule', [
            'json' => ['kind' => 'planned', 'params' => ['template' => 'bespoke', 'firstSlot' => 'A', 'handovers' => [['date' => '2026-07-08', 'time' => '14:00']]]],
            'headers' => $json,
        ]);
        self::assertSame(200, $rule->getStatusCode());
        self::assertSame('planned', $rule->toArray()['ruleKind']);

        $this->runGeneration($familyId);

        $days = [];
        foreach ($client->request('GET', '/api/families/'.$familyId.'/custody/days?from=2026-07-07&to=2026-07-09', ['headers' => $h])->toArray() as $day) {
            $days[$day['date']] = $day;
        }
        // Veille du passage : journée entière chez A, en source vacances — pas une exception.
        self::assertSame('holiday', $days['2026-07-07']['source']);
        self::assertSame($pa, $days['2026-07-07']['parentMembershipId']);
        self::assertCount(1, $days['2026-07-07']['segments']);
        // Jour du passage : A jusqu'à 14:00 (et non 19:00, l'heure du rythme), B ensuite.
        self::assertSame('holiday', $days['2026-07-08']['source']);
        self::assertSame($pa, $days['2026-07-08']['parentMembershipId']);
        self::assertCount(2, $days['2026-07-08']['segments']);
        self::assertSame('14:00', $days['2026-07-08']['segments'][0]['to']);
        self::assertSame($pa, $days['2026-07-08']['segments'][0]['parent']);
        self::assertSame($pb, $days['2026-07-08']['segments'][1]['parent']);
        self::assertSame($pb, $days['2026-07-09']['parentMembershipId']);
    }

    /** Spec planning-vacances §3.4/§4 : l'aperçu déroule un modèle et ne touche pas à la période. */
    public function testPlanPreviewUnrollsATemplateWithoutWriting(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $pa, $pb] = $this->separatedFamilyWithTwoParents('plan2@example.com');
        $this->putPattern($client, $h, $familyId, $pa, $pb);
        $holidayId = $client->request('POST', '/api/families/'.$familyId.'/holidays', [
            'json' => ['label' => 'Été', 'startDate' => '2026-07-06', 'endDate' => '2026-07-12'],
            'headers' => $h,
        ])->toArray()['id'];
        $json = $h + ['Content-Type' => 'application/json'];

        $preview = $client->request('POST', '/api/holidays/'.$holidayId.'/plan/preview', [
            'json' => ['template' => 'split_50_50', 'firstSlot' => 'B', 'weekday' => 3],
            'headers' => $json,
        ]);
        self::assertSame(200, $preview->getStatusCode());
        $body = $preview->toArray();
        self::assertSame($holidayId, $body['id']);
        self::assertSame(['template' => 'split_50_50', 'firstSlot' => 'B', 'handovers' => [['date' => '2026-07-08', 'time' => null]]], $body['plan']);
        self::assertNull($body['currentPlan']);
        self::assertCount(7, $body['days']);
        self::assertSame(3, $body['countB']);
        self::assertSame(4, $body['countA']);
        self::assertCount(2, $body['blocks']);

        // Le plan renvoyé se représente tel quel, avec une heure propre au passage.
        $body['plan']['handovers'][0]['time'] = '09:00';
        $adjusted = $client->request('POST', '/api/holidays/'.$holidayId.'/plan/preview', ['json' => ['plan' => $body['plan']], 'headers' => $json]);
        self::assertSame(200, $adjusted->getStatusCode());
        self::assertSame(2, $adjusted->toArray()['countB'], 'passage à 09:00 : le jour du passage revient à A');

        $invalid = $client->request('POST', '/api/holidays/'.$holidayId.'/plan/preview', ['json' => ['template' => 'nope', 'firstSlot' => 'A'], 'headers' => $json]);
        self::assertSame(422, $invalid->getStatusCode());

        // Rien n'a été écrit : la période n'a toujours pas de règle.
        $list = $client->request('GET', '/api/families/'.$familyId.'/holidays', ['headers' => $h])->toArray();
        self::assertNull($list[0]['ruleKind']);
    }

    /**
     * Spec planning-vacances §2.4/§4 : les contraintes se notent à côté du planning, par les deux
     * parents du rythme ; chacun ne retire que les siennes, et l'aperçu signale les conflits.
     */
    public function testHolidayConstraintsAreWrittenByRhythmParentsAndFlagConflicts(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $pa, $pb] = $this->separatedFamilyWithTwoParents('cons1@example.com');
        $json = $h + ['Content-Type' => 'application/json'];
        $holidayId = $client->request('POST', '/api/families/'.$familyId.'/holidays', [
            'json' => ['label' => 'Été', 'startDate' => '2026-07-06', 'endDate' => '2026-07-12'],
            'headers' => $h,
        ])->toArray()['id'];
        $wedding = ['label' => '  Mariage de Léa ', 'kind' => 'event', 'startDate' => '2026-07-10', 'endDate' => '2026-07-11', 'needsCustody' => true];

        // Sans rythme, personne n'est « parent du rythme » : pas de contrainte possible.
        self::assertSame(403, $client->request('POST', '/api/holidays/'.$holidayId.'/constraints', ['json' => $wedding, 'headers' => $json])->getStatusCode());
        $this->putPattern($client, $h, $familyId, $pa, $pb);

        $created = $client->request('POST', '/api/holidays/'.$holidayId.'/constraints', ['json' => $wedding, 'headers' => $json]);
        self::assertSame(201, $created->getStatusCode());
        $constraint = $created->toArray();
        self::assertSame('Mariage de Léa', $constraint['label']);
        self::assertSame($pa, $constraint['authorMembershipId']);
        self::assertNull($constraint['childId']);
        self::assertTrue($constraint['needsCustody']);

        // Le libellé est chiffré au repos : un dump SQL brut ne le révèle pas.
        $raw = $this->em()->getConnection()->fetchOne('SELECT label FROM holiday_constraints WHERE id = ?', [$constraint['id']]);
        self::assertIsString($raw);
        self::assertStringNotContainsString('Mariage', $raw);

        // Saisies refusées, chacune avec sa clé d'erreur.
        foreach ([
            ['label' => ''],
            ['label' => str_repeat('x', 121)],
            ['kind' => 'health'],
            ['startDate' => '2026-07-20', 'endDate' => '2026-07-21'],
            ['startDate' => '2026-07-11', 'endDate' => '2026-07-10'],
            ['startDate' => '10/07/2026'],
            ['childId' => $familyId],
        ] as $override) {
            $bad = $client->request('POST', '/api/holidays/'.$holidayId.'/constraints', ['json' => $override + $wedding, 'headers' => $json]);
            self::assertSame(422, $bad->getStatusCode(), json_encode($override, \JSON_THROW_ON_ERROR));
        }

        // Aperçu : A d'abord, passage le mercredi 8 → les 10 et 11 sont chez B, le mariage de A est contrarié.
        $plan = ['template' => 'bespoke', 'firstSlot' => 'A', 'handovers' => [['date' => '2026-07-08', 'time' => null]]];
        $preview = $client->request('POST', '/api/holidays/'.$holidayId.'/plan/preview', ['json' => ['plan' => $plan], 'headers' => $json])->toArray();
        self::assertSame([['constraintId' => $constraint['id'], 'startDate' => '2026-07-10', 'endDate' => '2026-07-11']], $preview['conflicts']);
        // B d'abord : A a les enfants en fin de période, plus de conflit.
        $plan['firstSlot'] = 'B';
        self::assertSame([], $client->request('POST', '/api/holidays/'.$holidayId.'/plan/preview', ['json' => ['plan' => $plan], 'headers' => $json])->toArray()['conflicts']);

        // Parent B lit la contrainte de A, ne peut ni la remplacer ni la retirer, et pose la sienne.
        $hb = $this->bearer($this->login($client, 'b-cons1@example.com')) + ['X-Family-Id' => $familyId];
        $jsonB = $hb + ['Content-Type' => 'application/json'];
        self::assertCount(1, $client->request('GET', '/api/holidays/'.$holidayId.'/constraints', ['headers' => $hb])->toArray());
        self::assertSame(403, $client->request('PUT', '/api/holiday-constraints/'.$constraint['id'], ['json' => $wedding, 'headers' => $jsonB])->getStatusCode());
        self::assertSame(403, $client->request('DELETE', '/api/holiday-constraints/'.$constraint['id'], ['headers' => $hb])->getStatusCode());
        $camp = $client->request('POST', '/api/holidays/'.$holidayId.'/constraints', [
            'json' => ['label' => 'Camp', 'kind' => 'stay', 'startDate' => '2026-07-01', 'endDate' => '2026-07-07'],
            'headers' => $jsonB,
        ]);
        self::assertSame(201, $camp->getStatusCode(), 'une plage qui recoupe la période suffit');
        self::assertFalse($camp->toArray()['needsCustody']);

        // L'auteur remplace puis retire sa contrainte ; la liste est triée par date de début.
        $replaced = $client->request('PUT', '/api/holiday-constraints/'.$constraint['id'], ['json' => ['label' => 'Mariage', 'needsCustody' => false] + $wedding, 'headers' => $json]);
        self::assertSame(200, $replaced->getStatusCode());
        self::assertFalse($replaced->toArray()['needsCustody']);
        $list = $client->request('GET', '/api/holidays/'.$holidayId.'/constraints', ['headers' => $h])->toArray();
        self::assertSame(['Camp', 'Mariage'], array_column($list, 'label'));
        self::assertSame(204, $client->request('DELETE', '/api/holiday-constraints/'.$constraint['id'], ['headers' => $h])->getStatusCode());
        self::assertSame(404, $client->request('DELETE', '/api/holiday-constraints/'.$constraint['id'], ['headers' => $h])->getStatusCode());
        self::assertCount(1, $client->request('GET', '/api/holidays/'.$holidayId.'/constraints', ['headers' => $h])->toArray());
    }

    /** Spec planning-vacances V-8 et §5 : ni le rôle enfant ni une autre famille ne lisent les contraintes. */
    public function testHolidayConstraintsAreHiddenFromChildrenAndOtherFamilies(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $pa, $pb] = $this->separatedFamilyWithTwoParents('cons2@example.com');
        $this->putPattern($client, $h, $familyId, $pa, $pb);
        $holidayId = $client->request('POST', '/api/families/'.$familyId.'/holidays', [
            'json' => ['label' => 'Été', 'startDate' => '2026-07-06', 'endDate' => '2026-07-12'],
            'headers' => $h,
        ])->toArray()['id'];
        $constraintId = $client->request('POST', '/api/holidays/'.$holidayId.'/constraints', [
            'json' => ['label' => 'Mariage', 'startDate' => '2026-07-10', 'endDate' => '2026-07-10'],
            'headers' => $h + ['Content-Type' => 'application/json'],
        ])->toArray()['id'];

        $this->addChild($familyId, 'kid-cons2@example.com');
        // Export RGPD de l'auteur : sa contrainte y figure, libellé déchiffré.
        $exporter = self::getContainer()->get(UserDataExporter::class);
        self::assertInstanceOf(UserDataExporter::class, $exporter);
        $author = $this->em()->getRepository(User::class)->findOneBy(['email' => 'cons2@example.com']);
        self::assertInstanceOf(User::class, $author);
        $export = $exporter->build($author)['holidayConstraints'];
        self::assertSame([$constraintId], array_column($export, 'id'));
        self::assertSame('Mariage', $export[0]['label']);

        $hk = $this->bearer($this->login($client, 'kid-cons2@example.com')) + ['X-Family-Id' => $familyId];
        self::assertSame(403, $client->request('GET', '/api/holidays/'.$holidayId.'/constraints', ['headers' => $hk])->getStatusCode());
        self::assertSame(403, $client->request('DELETE', '/api/holiday-constraints/'.$constraintId, ['headers' => $hk])->getStatusCode());

        // Autre famille : la période comme la contrainte sont introuvables.
        [$other, $ho, $otherFamily, $oa, $ob] = $this->separatedFamilyWithTwoParents('cons3@example.com');
        $this->putPattern($other, $ho, $otherFamily, $oa, $ob);
        self::assertSame(404, $other->request('GET', '/api/holidays/'.$holidayId.'/constraints', ['headers' => $ho])->getStatusCode());
        self::assertSame(404, $other->request('DELETE', '/api/holiday-constraints/'.$constraintId, ['headers' => $ho])->getStatusCode());
        self::assertSame(404, $other->request('POST', '/api/holidays/'.$holidayId.'/constraints', [
            'json' => ['label' => 'Intrus', 'startDate' => '2026-07-10', 'endDate' => '2026-07-10'],
            'headers' => $ho + ['Content-Type' => 'application/json'],
        ])->getStatusCode());
    }

    /**
     * Notifications de planning enfilées **par la dernière requête** (le transport en mémoire
     * repart de zéro à chaque requête), sous la forme `type → destinataire`.
     *
     * @return list<string>
     */
    private function planNotifications(): array
    {
        $transport = self::getContainer()->get('messenger.transport.async');
        self::assertInstanceOf(InMemoryTransport::class, $transport);
        $out = [];
        foreach ($transport->getSent() as $envelope) {
            $message = $envelope->getMessage();
            if ($message instanceof SendNotification && str_starts_with($message->type, 'holiday_plan_')) {
                $user = $this->em()->getRepository(User::class)->find($message->recipientUserId);
                $out[] = $message->type.' → '.$user?->getEmail();
                // La file vit en clair en base : ni le mot d'accompagnement ni un nom n'y voyagent.
                self::assertSame(['authorId', 'title', 'holidayId'], array_keys($message->payloadRefs));
            }
        }

        return $out;
    }

    /** Spec planning-vacances §3.2 : proposition, réponse, acceptation — seule l'acceptation applique. */
    public function testHolidayPlanIsNegotiatedThenAccepted(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $pa, $pb] = $this->separatedFamilyWithTwoParents('prop1@example.com');
        $json = $h + ['Content-Type' => 'application/json'];
        $this->putPattern($client, $h, $familyId, $pa, $pb);
        $holidayId = $client->request('POST', '/api/families/'.$familyId.'/holidays', [
            'json' => ['label' => 'Été', 'startDate' => '2026-07-06', 'endDate' => '2026-07-12'],
            'headers' => $h,
        ])->toArray()['id'];
        $base = '/api/holidays/'.$holidayId.'/plan';
        $hb = $this->bearer($this->login($client, 'b-prop1@example.com')) + ['X-Family-Id' => $familyId];
        $jsonB = $hb + ['Content-Type' => 'application/json'];
        $plan = static fn (string $date, string $first = 'A'): array => ['template' => 'bespoke', 'firstSlot' => $first, 'handovers' => [['date' => $date, 'time' => null]]];

        $initial = $client->request('GET', $base, ['headers' => $h])->toArray();
        self::assertSame('to_plan', $initial['state']);
        self::assertTrue($initial['canNegotiate']);
        self::assertTrue($initial['canPropose']);
        self::assertNull($initial['discussion']);

        // Rien à accepter ni à clore tant que rien n'est proposé ; un planning invalide est refusé.
        self::assertSame(409, $client->request('POST', $base.'/accept', ['json' => ['number' => 1], 'headers' => $json])->getStatusCode());
        self::assertSame(409, $client->request('POST', $base.'/close', ['headers' => $json])->getStatusCode());
        self::assertSame(422, $client->request('POST', $base.'/versions', ['json' => ['plan' => $plan('2026-08-01')], 'headers' => $json])->getStatusCode());
        self::assertSame(422, $client->request('POST', $base.'/versions', ['json' => ['plan' => $plan('2026-07-08'), 'note' => str_repeat('x', 501)], 'headers' => $json])->getStatusCode());

        // A propose.
        $sent = $client->request('POST', $base.'/versions', ['json' => ['plan' => $plan('2026-07-08'), 'note' => ' Qu\'en dis-tu ? '], 'headers' => $json]);
        self::assertSame(201, $sent->getStatusCode());
        self::assertSame(['holiday_plan_proposed → b-prop1@example.com'], $this->planNotifications());
        $body = $sent->toArray();
        self::assertSame('awaiting_other', $body['state']);
        self::assertCount(1, $body['discussion']['versions']);
        self::assertSame(1, $body['discussion']['versions'][0]['number']);
        self::assertSame('A', $body['discussion']['versions'][0]['authorSlot']);
        self::assertSame('Qu\'en dis-tu ?', $body['discussion']['versions'][0]['note']);
        self::assertNull($body['ruleKind'], 'une proposition n\'applique rien');

        // Le mot d'accompagnement est chiffré au repos.
        $raw = $this->em()->getConnection()->fetchOne('SELECT note FROM holiday_proposal_versions LIMIT 1');
        self::assertIsString($raw);
        self::assertStringNotContainsString('dis-tu', $raw);

        // Export RGPD de l'auteur : sa version y figure, mot déchiffré.
        $exporter = self::getContainer()->get(UserDataExporter::class);
        self::assertInstanceOf(UserDataExporter::class, $exporter);
        $author = $this->em()->getRepository(User::class)->findOneBy(['email' => 'prop1@example.com']);
        self::assertInstanceOf(User::class, $author);
        $export = $exporter->build($author)['holidayPlanVersions'];
        self::assertSame([1], array_column($export, 'number'));
        self::assertSame('Qu\'en dis-tu ?', $export[0]['note']);

        // A ne peut pas accepter sa propre version ; l'application directe est gelée (V-7).
        self::assertSame(403, $client->request('POST', $base.'/accept', ['json' => ['number' => 1], 'headers' => $json])->getStatusCode());
        $direct = $client->request('PUT', '/api/holidays/'.$holidayId.'/rule', ['json' => ['kind' => 'fixed_parent', 'params' => ['parent' => 'A']], 'headers' => $json]);
        self::assertSame(409, $direct->getStatusCode());

        // B lit la proposition, répond par une autre version.
        $seenByB = $client->request('GET', $base, ['headers' => $hb])->toArray();
        self::assertSame('awaiting_me', $seenByB['state']);
        $reply = $client->request('POST', $base.'/versions', ['json' => ['plan' => $plan('2026-07-09')], 'headers' => $jsonB])->toArray();
        self::assertSame(['holiday_plan_proposed → prop1@example.com'], $this->planNotifications());
        self::assertSame('awaiting_other', $reply['state']);
        self::assertSame([1, 2], array_column($reply['discussion']['versions'], 'number'));
        self::assertNull($reply['discussion']['versions'][1]['note']);
        // La réponse se compare à la version précédente : le jeudi 9 repasse chez A.
        self::assertSame([['startDate' => '2026-07-09', 'endDate' => '2026-07-09', 'fromSlot' => 'B', 'toSlot' => 'A']], $reply['discussion']['versions'][1]['changes']);

        // A avait la version 1 sous les yeux : son acceptation arrive trop tard.
        self::assertSame(409, $client->request('POST', $base.'/accept', ['json' => ['number' => 1], 'headers' => $json])->getStatusCode());
        $accepted = $client->request('POST', $base.'/accept', ['json' => ['number' => 2], 'headers' => $json]);
        self::assertSame(200, $accepted->getStatusCode());
        self::assertSame(['holiday_plan_accepted → b-prop1@example.com'], $this->planNotifications());
        $body = $accepted->toArray();
        self::assertSame('planned', $body['state']);
        self::assertSame('planned', $body['ruleKind']);
        self::assertNull($body['discussion']);
        self::assertSame('2026-07-09', $body['currentPlan']['handovers'][0]['date']);

        // Le planning accepté est celui que le moteur génère ; la discussion terminée libère la période.
        $this->runGeneration($familyId);
        $days = $client->request('GET', '/api/families/'.$familyId.'/custody/days?from=2026-07-09&to=2026-07-10', ['headers' => $h])->toArray();
        self::assertSame(['holiday', 'holiday'], array_column($days, 'source'));
        self::assertSame([$pa, $pb], array_column($days, 'parentMembershipId'));
        self::assertSame(200, $client->request('PUT', '/api/holidays/'.$holidayId.'/rule', ['json' => ['kind' => 'fixed_parent', 'params' => ['parent' => 'A']], 'headers' => $json])->getStatusCode());
    }

    /** Spec planning-vacances V-6 : un brouillon est privé, unique par parent, et disparaît à l'envoi. */
    public function testHolidayPlanDraftIsPrivateAndConsumedBySending(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $pa, $pb] = $this->separatedFamilyWithTwoParents('draft1@example.com');
        $json = $h + ['Content-Type' => 'application/json'];
        $this->putPattern($client, $h, $familyId, $pa, $pb);
        $holidayId = $client->request('POST', '/api/families/'.$familyId.'/holidays', [
            'json' => ['label' => 'Été', 'startDate' => '2026-07-06', 'endDate' => '2026-07-12'],
            'headers' => $h,
        ])->toArray()['id'];
        $base = '/api/holidays/'.$holidayId.'/plan';
        $hb = $this->bearer($this->login($client, 'b-draft1@example.com')) + ['X-Family-Id' => $familyId];
        $plan = static fn (string $date): array => ['template' => 'bespoke', 'firstSlot' => 'A', 'handovers' => [['date' => $date, 'time' => null]]];
        $listState = static fn (array $headers): ?string => $client->request('GET', '/api/families/'.$familyId.'/holidays', ['headers' => $headers])->toArray()[0]['planState'];

        self::assertSame('to_plan', $listState($h));
        self::assertSame(422, $client->request('PUT', $base.'/draft', ['json' => ['plan' => $plan('2026-08-01')], 'headers' => $json])->getStatusCode());

        // A enregistre un brouillon, puis le remplace : il n'y en a jamais qu'un.
        $client->request('PUT', $base.'/draft', ['json' => ['plan' => $plan('2026-07-08'), 'note' => 'À relire'], 'headers' => $json]);
        $saved = $client->request('PUT', $base.'/draft', ['json' => ['plan' => $plan('2026-07-09'), 'note' => ' Presque prêt '], 'headers' => $json]);
        self::assertSame(200, $saved->getStatusCode());
        $body = $saved->toArray();
        self::assertSame('draft', $body['state']);
        self::assertSame('2026-07-09', $body['draft']['plan']['handovers'][0]['date']);
        self::assertSame('Presque prêt', $body['draft']['note']);
        self::assertNull($body['discussion']);
        self::assertSame(1, (int) $this->em()->getConnection()->fetchOne('SELECT COUNT(*) FROM holiday_plan_drafts'));
        $raw = $this->em()->getConnection()->fetchOne('SELECT note FROM holiday_plan_drafts LIMIT 1');
        self::assertIsString($raw);
        self::assertStringNotContainsString('Presque', $raw);
        self::assertSame('draft', $listState($h));
        self::assertSame([], $this->planNotifications(), 'un brouillon ne prévient personne');

        // B n'en voit rien.
        $seenByB = $client->request('GET', $base, ['headers' => $hb])->toArray();
        self::assertSame('to_plan', $seenByB['state']);
        self::assertNull($seenByB['draft']);
        self::assertSame('to_plan', $listState($hb));

        // Export RGPD de l'auteur.
        $exporter = self::getContainer()->get(UserDataExporter::class);
        self::assertInstanceOf(UserDataExporter::class, $exporter);
        $author = $this->em()->getRepository(User::class)->findOneBy(['email' => 'draft1@example.com']);
        self::assertInstanceOf(User::class, $author);
        self::assertSame(['Presque prêt'], array_column($exporter->build($author)['holidayPlanDrafts'], 'note'));

        // Abandon : rejouable sans erreur.
        self::assertSame(204, $client->request('DELETE', $base.'/draft', ['headers' => $h])->getStatusCode());
        $again = $client->request('DELETE', $base.'/draft', ['headers' => $h]);
        self::assertSame(204, $again->getStatusCode());
        self::assertSame('to_plan', $listState($h));

        // Un brouillon envoyé ne réapparaît pas.
        $client->request('PUT', $base.'/draft', ['json' => ['plan' => $plan('2026-07-08')], 'headers' => $json]);
        $sent = $client->request('POST', $base.'/versions', ['json' => ['plan' => $plan('2026-07-08')], 'headers' => $json])->toArray();
        self::assertSame('awaiting_other', $sent['state']);
        self::assertNull($sent['draft']);
        self::assertSame('awaiting_other', $listState($h));
        self::assertSame('awaiting_me', $listState($hb));

        // Purge planifiée : seuls les brouillons de plus de trente jours partent.
        $client->request('PUT', $base.'/draft', ['json' => ['plan' => $plan('2026-07-10')], 'headers' => $json]);
        $purge = self::getContainer()->get(PurgeStaleHolidayDraftsHandler::class);
        self::assertInstanceOf(PurgeStaleHolidayDraftsHandler::class, $purge);
        $purge(new PurgeStaleHolidayDrafts());
        self::assertSame(1, (int) $this->em()->getConnection()->fetchOne('SELECT COUNT(*) FROM holiday_plan_drafts'));
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00 +31 days', new \DateTimeZone('Europe/Paris')));
        $purge(new PurgeStaleHolidayDrafts());
        self::assertSame(0, (int) $this->em()->getConnection()->fetchOne('SELECT COUNT(*) FROM holiday_plan_drafts'));
    }

    /** Spec planning-vacances V-5, V-7, V-8 : clôture sans accord, et le fil reste entre les deux parents. */
    public function testHolidayPlanDiscussionIsPrivateAndCanBeClosed(): void
    {
        static::mockTime(new \DateTimeImmutable('2026-06-23 10:00', new \DateTimeZone('Europe/Paris')));
        [$client, $h, $familyId, $pa, $pb] = $this->separatedFamilyWithTwoParents('prop2@example.com');
        $json = $h + ['Content-Type' => 'application/json'];
        $this->putPattern($client, $h, $familyId, $pa, $pb);
        $holidayId = $client->request('POST', '/api/families/'.$familyId.'/holidays', [
            'json' => ['label' => 'Été', 'startDate' => '2026-07-06', 'endDate' => '2026-07-12'],
            'headers' => $h,
        ])->toArray()['id'];
        $base = '/api/holidays/'.$holidayId.'/plan';
        $plan = ['template' => 'bespoke', 'firstSlot' => 'A', 'handovers' => [['date' => '2026-07-08', 'time' => null]]];
        self::assertSame(201, $client->request('POST', $base.'/versions', ['json' => ['plan' => $plan, 'note' => 'Secret'], 'headers' => $json])->getStatusCode());

        // Un enfant (sans droit `custody`) n'atteint ni le planning, ni la discussion.
        $this->addChild($familyId, 'kid-prop2@example.com');
        $hk = $this->bearer($this->login($client, 'kid-prop2@example.com')) + ['X-Family-Id' => $familyId];
        self::assertSame(403, $client->request('GET', $base, ['headers' => $hk])->getStatusCode());
        self::assertSame(403, $client->request('POST', $base.'/close', ['headers' => $hk + ['Content-Type' => 'application/json']])->getStatusCode());
        self::assertSame(403, $client->request('POST', $base.'/versions', ['json' => ['plan' => $plan], 'headers' => $hk + ['Content-Type' => 'application/json']])->getStatusCode());

        // L'auteur corrige sa version (nouveau numéro), puis clôt : rien n'est appliqué.
        $fixed = $client->request('POST', $base.'/versions', ['json' => ['plan' => $plan], 'headers' => $json])->toArray();
        self::assertSame([1, 2], array_column($fixed['discussion']['versions'], 'number'));
        $closed = $client->request('POST', $base.'/close', ['headers' => $json]);
        self::assertSame(200, $closed->getStatusCode());
        self::assertSame(['holiday_plan_closed → b-prop2@example.com'], $this->planNotifications());
        self::assertSame('to_plan', $closed->toArray()['state']);
        self::assertNull($closed->toArray()['ruleKind']);
        self::assertSame(409, $client->request('POST', $base.'/close', ['headers' => $json])->getStatusCode());

        // Une nouvelle discussion peut s'ouvrir ensuite : elle repart à la version 1.
        $again = $client->request('POST', $base.'/versions', ['json' => ['plan' => $plan], 'headers' => $json])->toArray();
        self::assertSame([1], array_column($again['discussion']['versions'], 'number'));

        // Une autre famille ne trouve pas la période (en dernier : un second client redémarre le
        // noyau, et la file en mémoire lue plus haut avec lui).
        [$other, $ho, $otherFamily, $oa, $ob] = $this->separatedFamilyWithTwoParents('prop3@example.com');
        $this->putPattern($other, $ho, $otherFamily, $oa, $ob);
        self::assertSame(404, $other->request('GET', $base, ['headers' => $ho])->getStatusCode());
        self::assertSame(404, $other->request('POST', $base.'/close', ['headers' => $ho + ['Content-Type' => 'application/json']])->getStatusCode());
    }
}
