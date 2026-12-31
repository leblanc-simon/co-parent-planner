<?php

declare(strict_types=1);

namespace App\Tests\Functional;

use ApiPlatform\Test\Client;
use App\Entity\Family;
use App\Entity\Membership;
use App\Entity\Right;
use App\Enum\MembershipRole;
use App\Enum\MembershipStatus;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use Symfony\Component\Uid\Uuid;

/**
 * Lot 1 — liens entre familles (US-LINK-1/2/3) : proposer (pending), activer (destinataire),
 * lister sans données internes, auto-lien (422), doublon bidirectionnel (409), déliaison.
 */
final class FamilyLinkLot1Test extends ApiAuthTestCase
{
    /** @return array{0: Client, 1: array<string,string>, 2: string} client, bearer, family id */
    private function adminWithFamily(string $email, string $familyName): array
    {
        [$client, $token] = $this->authenticatedClient($email);
        $auth = $this->bearer($token);
        $familyId = $client->request('POST', '/api/families', [
            'json' => ['name' => $familyName, 'type' => 'separated'],
            'headers' => $auth,
        ])->toArray()['id'];
        self::assertIsString($familyId);

        return [$client, $auth, $familyId];
    }

    public function testFullLinkLifecycle(): void
    {
        [$clientA, $authA, $f1] = $this->adminWithFamily('linkA@example.com', 'Famille A');
        [$clientB, $authB, $f2] = $this->adminWithFamily('linkB@example.com', 'Famille B');

        // A propose le lien F1 -> F2.
        $create = $clientA->request('POST', '/api/families/'.$f1.'/links', [
            'json' => ['linkedFamilyId' => $f2],
            'headers' => $authA + ['X-Family-Id' => $f1],
        ]);
        self::assertSame(201, $create->getStatusCode());
        $link = $create->toArray();
        self::assertSame('pending', $link['status']);
        self::assertSame($f2, $link['otherFamilyId']);
        // Tant que B n'a pas accepté, l'initiateur n'apprend pas le nom de B (revue 2026-12) :
        // connaître un identifiant ne doit pas suffire à lire le nom d'une famille.
        self::assertSame('', $link['otherFamilyName']);
        self::assertTrue($link['initiatedByMe']);

        // B voit le lien entrant (pending), du point de vue F2.
        $listB = $clientB->request('GET', '/api/families/'.$f2.'/links', [
            'headers' => $authB + ['X-Family-Id' => $f2],
        ])->toArray();
        self::assertCount(1, $listB);
        self::assertFalse($listB[0]['initiatedByMe']);
        self::assertSame('Famille A', $listB[0]['otherFamilyName']);
        $linkId = $listB[0]['id'];

        // B (destinataire) active.
        $activate = $clientB->request('POST', '/api/families/'.$f2.'/links/'.$linkId.'/activate', [
            'headers' => $authB + ['X-Family-Id' => $f2],
        ]);
        self::assertSame(200, $activate->getStatusCode());
        self::assertSame('active', $activate->toArray()['status']);

        // Une fois actif, le nom est révélé aux deux côtés.
        $listA = $clientA->request('GET', '/api/families/'.$f1.'/links', [
            'headers' => $authA + ['X-Family-Id' => $f1],
        ])->toArray();
        self::assertSame('Famille B', $listA[0]['otherFamilyName']);

        // Déliaison par A (effet bidirectionnel).
        $delete = $clientA->request('DELETE', '/api/families/'.$f1.'/links/'.$linkId, [
            'headers' => $authA + ['X-Family-Id' => $f1],
        ]);
        self::assertSame(204, $delete->getStatusCode());

        $listAfter = $clientB->request('GET', '/api/families/'.$f2.'/links', [
            'headers' => $authB + ['X-Family-Id' => $f2],
        ])->toArray();
        self::assertCount(0, $listAfter);
    }

    public function testSelfLinkForbidden(): void
    {
        [$client, $auth, $f1] = $this->adminWithFamily('selflink@example.com', 'Famille Solo');

        $response = $client->request('POST', '/api/families/'.$f1.'/links', [
            'json' => ['linkedFamilyId' => $f1],
            'headers' => $auth + ['X-Family-Id' => $f1],
        ]);
        self::assertSame(422, $response->getStatusCode());
        self::assertSame('/errors/self-link-forbidden', $response->toArray(false)['type']);
    }

    /** Un identifiant en majuscules désignant sa propre famille reste un auto-lien (422), pas un 500. */
    public function testSelfLinkWithUppercaseIdIsStillForbidden(): void
    {
        [$client, $auth, $f1] = $this->adminWithFamily('selflinkcase@example.com', 'Famille Casse');

        $response = $client->request('POST', '/api/families/'.$f1.'/links', [
            'json' => ['linkedFamilyId' => strtoupper($f1)],
            'headers' => $auth + ['X-Family-Id' => $f1],
        ]);
        self::assertSame(422, $response->getStatusCode());
        self::assertSame('/errors/self-link-forbidden', $response->toArray(false)['type']);
    }

    /**
     * Lister les liens demande `family_settings ≥ view` ; un membre qui n'a que l'agenda ne voit
     * que les liens dont il peut afficher l'overlay (actifs, et lui dans l'autre famille), et un membre sans aucun des deux : 403.
     */
    public function testListingLinksRequiresRights(): void
    {
        [$clientA, $authA, $f1] = $this->adminWithFamily('rightsA@example.com', 'Droits A');
        [$clientB, $authB, $f2] = $this->adminWithFamily('rightsB@example.com', 'Droits B');
        [, , $f3] = $this->adminWithFamily('rightsC@example.com', 'Droits C');

        $linkId = $clientA->request('POST', '/api/families/'.$f1.'/links', [
            'json' => ['linkedFamilyId' => $f2],
            'headers' => $authA + ['X-Family-Id' => $f1],
        ])->toArray()['id'];
        $clientB->request('POST', '/api/families/'.$f2.'/links/'.$linkId.'/activate', [
            'headers' => $authB + ['X-Family-Id' => $f2],
        ]);
        $clientA->request('POST', '/api/families/'.$f1.'/links', [
            'json' => ['linkedFamilyId' => $f3],
            'headers' => $authA + ['X-Family-Id' => $f1],
        ]);

        $family = $this->em()->find(Family::class, Uuid::fromString($f1));
        self::assertInstanceOf(Family::class, $family);
        $agendaOnly = $this->createActiveUser('rights-agenda@example.com');
        $this->em()->persist((new Membership())->setUser($agendaOnly)->setFamily($family)
            ->setRole(MembershipRole::StepParent)->setStatus(MembershipStatus::Active)
            ->addRight(new Right(RightDomain::Agenda, RightLevel::View)));
        $agendaElsewhere = $this->createActiveUser('rights-one-family@example.com');
        $this->em()->persist((new Membership())->setUser($agendaElsewhere)->setFamily($family)
            ->setRole(MembershipRole::StepParent)->setStatus(MembershipStatus::Active)
            ->addRight(new Right(RightDomain::Agenda, RightLevel::View)));
        $linked = $this->em()->find(Family::class, Uuid::fromString($f2));
        self::assertInstanceOf(Family::class, $linked);
        $this->em()->persist((new Membership())->setUser($agendaOnly)->setFamily($linked)
            ->setRole(MembershipRole::StepParent)->setStatus(MembershipStatus::Active)
            ->addRight(new Right(RightDomain::Agenda, RightLevel::View)));
        $nothing = $this->createActiveUser('rights-none@example.com');
        $this->em()->persist((new Membership())->setUser($nothing)->setFamily($family)
            ->setRole(MembershipRole::StepParent)->setStatus(MembershipStatus::Active));
        $this->em()->flush();

        $admin = $clientA->request('GET', '/api/families/'.$f1.'/links', [
            'headers' => $authA + ['X-Family-Id' => $f1],
        ])->toArray();
        self::assertCount(2, $admin);

        $agenda = $clientA->request('GET', '/api/families/'.$f1.'/links', [
            'headers' => $this->bearer($this->login($clientA, 'rights-agenda@example.com')) + ['X-Family-Id' => $f1],
        ])->toArray();
        self::assertCount(1, $agenda);
        self::assertSame('active', $agenda[0]['status']);

        self::assertSame([], $clientA->request('GET', '/api/families/'.$f1.'/links', [
            'headers' => $this->bearer($this->login($clientA, 'rights-one-family@example.com')) + ['X-Family-Id' => $f1],
        ])->toArray(), 'absent de la famille liée : le lien n\'est pas annoncé');

        $denied = $clientA->request('GET', '/api/families/'.$f1.'/links', [
            'headers' => $this->bearer($this->login($clientA, 'rights-none@example.com')) + ['X-Family-Id' => $f1],
        ]);
        self::assertSame(403, $denied->getStatusCode());
    }

    public function testDuplicateLinkConflictsRegardlessOfDirection(): void
    {
        [$clientA, $authA, $f1] = $this->adminWithFamily('dupA@example.com', 'Dup A');
        [$clientB, $authB, $f2] = $this->adminWithFamily('dupB@example.com', 'Dup B');

        $clientA->request('POST', '/api/families/'.$f1.'/links', [
            'json' => ['linkedFamilyId' => $f2],
            'headers' => $authA + ['X-Family-Id' => $f1],
        ]);

        // B tente de créer le lien dans l'autre sens → 409 (paire canonique).
        $reverse = $clientB->request('POST', '/api/families/'.$f2.'/links', [
            'json' => ['linkedFamilyId' => $f1],
            'headers' => $authB + ['X-Family-Id' => $f2],
        ]);
        self::assertSame(409, $reverse->getStatusCode());
        self::assertSame('/errors/link-already-exists', $reverse->toArray(false)['type']);
    }

    public function testLinkToUnknownFamilyIsNotEnumerable(): void
    {
        [$client, $auth, $f1] = $this->adminWithFamily('unknownlink@example.com', 'Famille X');

        $response = $client->request('POST', '/api/families/'.$f1.'/links', [
            'json' => ['linkedFamilyId' => Uuid::v4()->toRfc4122()],
            'headers' => $auth + ['X-Family-Id' => $f1],
        ]);
        self::assertSame(404, $response->getStatusCode());
        self::assertSame('/errors/link-not-found', $response->toArray(false)['type']);
    }
}
