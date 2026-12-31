<?php

declare(strict_types=1);

namespace App\Tests\Functional\Web;

use App\Entity\Child;
use App\Entity\CustodyPattern;
use App\Entity\Family;
use App\Entity\HolidayConstraint;
use App\Entity\HolidayProposal;
use App\Entity\HolidayProposalVersion;
use App\Entity\HolidayRule;
use App\Entity\Membership;
use App\Entity\Right;
use App\Entity\SchoolHoliday;
use App\Entity\User;
use App\Enum\CustodyPatternKind;
use App\Enum\FamilyType;
use App\Enum\HolidayRuleKind;
use App\Enum\HolidaySource;
use App\Enum\MembershipRole;
use App\Enum\MembershipStatus;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Enum\UserStatus;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\KernelBrowser;
use Symfony\Bundle\FrameworkBundle\Test\WebTestCase;
use Symfony\Component\Clock\Clock;
use Symfony\Component\PasswordHasher\Hasher\UserPasswordHasherInterface;

/**
 * Écran « Planning des vacances » (spec planning-vacances §8, étape 2) : liste des périodes, éditeur
 * en `GET` (rien n'est écrit par ces pages) et planning en vigueur en lecture. Le droit `custody`
 * est vérifié ici aussi : un écran rendu côté serveur fuit facilement ce que l'API refuse.
 */
final class HolidayPlanWebTest extends WebTestCase
{
    private const string PASSWORD = 'CorrectHorse42!';

    public function testListShowsPeriodsAndIsReachableFromCustody(): void
    {
        $client = $this->client();
        $holiday = $this->seed();

        $client->request('GET', '/garde');
        self::assertStringContainsString('href="/garde/vacances"', (string) $client->getResponse()->getContent());

        $client->request('GET', '/garde/vacances');
        self::assertResponseIsSuccessful();
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Vacances d&#039;été', $html);
        self::assertStringContainsString('À planifier', $html);
        self::assertStringContainsString('Le rythme habituel s&#039;applique', $html);
        self::assertStringContainsString('/garde/vacances/'.$holiday->getId(), $html);
        self::assertStringContainsString('>'."\n".'                    Planifier', $html);
    }

    public function testEditorStartsEmptyThenUnrollsATemplate(): void
    {
        $client = $this->client();
        $holiday = $this->seed();
        $url = '/garde/vacances/'.$holiday->getId();

        // Sans planning, la page s'ouvre directement sur l'éditeur, vide.
        $client->request('GET', $url);
        self::assertResponseIsSuccessful();
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Choisissez un modèle', $html);
        self::assertStringNotContainsString('holiday-plan#apply', $html);

        $client->request('GET', $url.'?edit=1&template=fixed_parent&first=B');
        $html = (string) $client->getResponse()->getContent();
        self::assertSame(1, substr_count($html, 'holiday-plan__segment holiday-plan__segment--b'));
        self::assertStringNotContainsString('holiday-plan__segment holiday-plan__segment--a', $html);
        self::assertStringContainsString('holiday-plan#apply', $html);
        // Le planning à appliquer est transmis au contrôleur Stimulus, déjà normalisé.
        self::assertStringContainsString('&quot;firstSlot&quot;:&quot;B&quot;', $html);
        self::assertStringContainsString('toute la période chez web-b@example.com', $html);

        // Rien n'a été écrit : la période n'a toujours pas de règle.
        $this->em()->clear();
        self::assertNull($this->em()->find(SchoolHoliday::class, $holiday->getId())?->getRule());
    }

    public function testEditorAdjustsHandovers(): void
    {
        $client = $this->client();
        $holiday = $this->seed();
        $url = '/garde/vacances/'.$holiday->getId();
        $day = static fn (int $offset): string => $holiday->getStartDate()->modify("+{$offset} days")->format('Y-m-d');

        // Un passage saisi à la main, à une heure propre : deux plages, une poignée.
        $client->request('GET', $url.'?'.http_build_query(['edit' => 1, 'first' => 'A', 'tpl' => 'fixed_parent', 'd' => [$day(2)], 't' => ['14:00']]));
        $html = (string) $client->getResponse()->getContent();
        self::assertSame(2, substr_count($html, 'class="holiday-plan__segment '));
        self::assertSame(1, substr_count($html, 'class="holiday-plan__handle"'));
        self::assertStringContainsString('value="'.$day(2).'"', $html);
        self::assertStringContainsString('value="14:00"', $html);
        self::assertStringContainsString('&quot;template&quot;:&quot;bespoke&quot;', $html, 'un modèle ajusté à la main devient « sur mesure »');
        self::assertStringContainsString('Ce qui change par rapport au planning actuel', $html);

        // Ajouter puis retirer un passage.
        $client->request('GET', $url.'?'.http_build_query(['edit' => 1, 'first' => 'A', 'd' => [$day(2)], 't' => [''], 'op' => 'add']));
        self::assertSame(2, substr_count((string) $client->getResponse()->getContent(), 'name="d[]"'));
        $client->request('GET', $url.'?'.http_build_query(['edit' => 1, 'first' => 'A', 'd' => [$day(2)], 't' => [''], 'op' => 'remove-0']));
        self::assertSame(0, substr_count((string) $client->getResponse()->getContent(), 'name="d[]"'));

        // Un passage le dernier jour est refusé : la saisie reste, l'application disparaît.
        $client->request('GET', $url.'?'.http_build_query(['edit' => 1, 'first' => 'A', 'd' => [$day(6)], 't' => ['']]));
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Un passage doit tomber pendant la période', $html);
        self::assertStringContainsString('value="'.$day(6).'"', $html);
        self::assertStringNotContainsString('holiday-plan#apply', $html);
    }

    public function testAppliedPlanIsShownReadOnlyUntilEdited(): void
    {
        $client = $this->client();
        $holiday = $this->seed(planned: true);
        $url = '/garde/vacances/'.$holiday->getId();

        $client->request('GET', $url);
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Planning en vigueur', $html);
        self::assertStringContainsString('Planning personnalisé', $html);
        self::assertStringContainsString('Modifier le planning', $html);
        self::assertStringNotContainsString('data-holiday-plan-target="form"', $html);
        self::assertSame(2, substr_count($html, 'class="holiday-plan__segment '));

        // L'éditeur repart du planning en vigueur.
        $client->request('GET', $url.'?edit=1');
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('value="'.$holiday->getStartDate()->modify('+3 days')->format('Y-m-d').'"', $html);
        self::assertStringContainsString('Identique au planning actuel.', $html);

        $client->request('GET', '/garde/vacances');
        self::assertStringContainsString('Planifié', (string) $client->getResponse()->getContent());
    }

    public function testReadOnlyMemberCannotOpenTheEditor(): void
    {
        $client = $this->client();
        $holiday = $this->seed(custody: RightLevel::View, planned: true);

        $client->request('GET', '/garde/vacances/'.$holiday->getId().'?edit=1&template=fixed_parent');
        self::assertResponseIsSuccessful();
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Planning en vigueur', $html);
        self::assertStringNotContainsString('data-holiday-plan-target="form"', $html);
        self::assertStringNotContainsString('Modifier le planning', $html);
    }

    public function testNoCustodyRightRevealsNothing(): void
    {
        $client = $this->client();
        $holiday = $this->seed(custody: RightLevel::None, planned: true);

        foreach (['/garde/vacances', '/garde/vacances/'.$holiday->getId()] as $url) {
            $client->request('GET', $url);
            self::assertResponseIsSuccessful();
            $html = (string) $client->getResponse()->getContent();
            self::assertStringContainsString('Vous n&#039;avez pas accès au planning de garde', $html);
            self::assertStringNotContainsString('Vacances d&#039;été', $html);
        }
    }

    public function testUnknownOrForeignPeriodIsNotFound(): void
    {
        $client = $this->client();
        $this->seed();
        $other = (new Family())->setName('Autre')->setType(FamilyType::Separated);
        $foreign = (new SchoolHoliday())->setFamily($other)->setLabel('Ailleurs')->setSource(HolidaySource::Manual)
            ->setStartDate($this->today()->modify('+10 days'))->setEndDate($this->today()->modify('+12 days'));
        $this->em()->persist($other);
        $this->em()->persist($foreign);
        $this->em()->flush();

        $client->request('GET', '/garde/vacances/'.$foreign->getId());
        self::assertResponseStatusCodeSame(404);
    }

    public function testPastPeriodIsReadOnly(): void
    {
        $client = $this->client();
        $holiday = $this->seed(planned: true, startOffset: -20);

        $client->request('GET', '/garde/vacances/'.$holiday->getId().'?edit=1');
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Cette période est terminée', $html);
        self::assertStringNotContainsString('data-holiday-plan-target="form"', $html);

        $client->request('GET', '/garde/vacances');
        self::assertStringContainsString('1 période passée', (string) $client->getResponse()->getContent());
    }

    // ───────────────────────── Jeu de données ─────────────────────────

    /** Étape 3 : couloirs sous la frise, liste, conflit signalé en toutes lettres, saisie réservée. */
    public function testConstraintsAreDrawnListedAndFlagConflicts(): void
    {
        $client = $this->client();
        $holiday = $this->seed(planned: true);
        $child = (new Child())->setFamily($holiday->getFamily())->setFirstName('Nina');
        $this->em()->persist($child);
        // Passage le 4e jour à 14:00 : les trois derniers jours sont chez B. A y tient un mariage.
        $mine = $this->constraint($holiday, 'web@example.com', 'Mariage de Léa', 5, 5, needsCustody: true);
        $this->constraint($holiday, 'web-b@example.com', 'Camp nature', 0, 2, child: $child);

        $client->request('GET', '/garde/vacances/'.$holiday->getId());
        self::assertResponseIsSuccessful();
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Contraintes à prendre en compte', $html);
        self::assertSame(2, substr_count($html, 'holiday-plan__track--lane'), 'un couloir pour Nina, un pour la famille');
        self::assertSame(1, substr_count($html, 'class="holiday-plan__constraint holiday-plan__constraint--conflict"'));
        self::assertStringContainsString('Nina', $html);
        self::assertStringContainsString('les enfants sont chez web-b@example.com', $html);
        self::assertStringContainsString('noté par web-b@example.com', $html);
        // Chacun ne retire que les siennes ; les deux parents du rythme peuvent en ajouter.
        self::assertSame(1, substr_count($html, 'data-action="holiday-constraints#remove"'));
        self::assertStringContainsString('data-id="'.$mine->getId().'"', $html);
        self::assertStringContainsString('submit->holiday-constraints#add', $html);
        self::assertStringContainsString('Ne saisissez aucune information de santé', $html);

        // Dans l'éditeur, le conflit suit le planning saisi : avec B d'abord, il disparaît.
        $date = $holiday->getStartDate()->modify('+3 days')->format('Y-m-d');
        $client->request('GET', '/garde/vacances/'.$holiday->getId().'?edit=1&tpl=bespoke&first=B&d[]='.$date.'&t[]=14:00&op=refresh');
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Mariage de Léa', $html);
        self::assertStringNotContainsString('holiday-plan__constraint--conflict', $html);
    }

    public function testConstraintsAreReadOnlyOutsideTheRhythmAndHiddenFromChildren(): void
    {
        $client = $this->client();
        $holiday = $this->seed(custody: RightLevel::View, planned: true);
        $this->constraint($holiday, 'web-a@example.com', 'Mariage de Léa', 5, 5, needsCustody: true);

        $client->request('GET', '/garde/vacances/'.$holiday->getId());
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Mariage de Léa', $html);
        self::assertStringNotContainsString('holiday-constraints#remove', $html);
        self::assertStringNotContainsString('holiday-constraints#add', $html);
        self::assertStringContainsString('Seuls les deux parents du rythme', $html);

        // Rôle enfant : le planning se lit, les contraintes non (spec V-8).
        $me = $this->em()->getRepository(Membership::class)->findOneBy(['role' => MembershipRole::StepParent]);
        self::assertInstanceOf(Membership::class, $me);
        $me->setRole(MembershipRole::Child);
        $this->em()->flush();
        $client->request('GET', '/garde/vacances/'.$holiday->getId());
        self::assertResponseIsSuccessful();
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Planning en vigueur', $html);
        self::assertStringNotContainsString('Mariage de Léa', $html);
        self::assertStringNotContainsString('holiday-constraints', $html);
        self::assertStringNotContainsString('holiday-plan__track--lane', $html);
    }

    /** Étape 4 : l'éditeur propose à l'autre parent, la page montre le fil et à qui est le tour. */
    public function testDiscussionShowsTheThreadAndWhoseTurnItIs(): void
    {
        $client = $this->client();
        $holiday = $this->seed();
        $url = '/garde/vacances/'.$holiday->getId();
        $date = $holiday->getStartDate()->modify('+2 days')->format('Y-m-d');

        // Sans discussion : proposer, ou appliquer directement.
        $client->request('GET', $url.'?template=split_50_50');
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Proposer à web-b@example.com', $html);
        self::assertStringContainsString('Appliquer sans proposition', $html);
        self::assertStringContainsString('data-holiday-plan-target="note"', $html);

        // L'autre parent a envoyé une version : c'est à moi de répondre.
        $proposal = $this->propose($holiday, 'web-b@example.com', $date, 'Je pars le 3e jour.');
        $client->request('GET', $url);
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Proposition en cours', $html);
        self::assertStringContainsString('Votre réponse est attendue', $html);
        self::assertStringContainsString('Je pars le 3e jour.', $html);
        self::assertStringContainsString('envoyée par web-b@example.com', $html);
        self::assertStringContainsString('data-action="holiday-plan#accept" data-number="1"', $html);
        self::assertStringContainsString('Modifier et répondre', $html);
        self::assertStringContainsString('turbo-mercure-stream-source', $html);
        // Rien n'est appliqué, et on ne modifie pas le planning à côté de la discussion.
        self::assertStringContainsString('À planifier', $html);
        self::assertStringNotContainsString('Planifier cette période', $html);

        $client->request('GET', '/garde/vacances');
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('Votre réponse est attendue', $html);
        self::assertStringContainsString('Répondre', $html);

        // La réponse part de la version reçue ; pas d'application directe pendant la discussion.
        $client->request('GET', $url.'?edit=1');
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('value="'.$date.'"', $html);
        self::assertStringContainsString('Envoyer à web-b@example.com', $html);
        self::assertStringNotContainsString('holiday-plan#apply"', $html);
        self::assertStringNotContainsString('turbo-mercure-stream-source', $html, 'pas de rechargement en pleine saisie');

        // J'ai répondu : j'attends, je ne peux pas accepter ma propre version.
        $proposal = $this->em()->getRepository(HolidayProposal::class)->find($proposal->getId());
        self::assertInstanceOf(HolidayProposal::class, $proposal);
        $proposal->addVersion((new HolidayProposalVersion())->setAuthorMembership($this->member('web@example.com'))
            ->setPlan(['template' => 'bespoke', 'firstSlot' => 'B', 'handovers' => [['date' => $date, 'time' => null]]])
            ->setSentAt(Clock::get()->now()));
        $this->em()->flush();
        $client->request('GET', $url);
        $html = (string) $client->getResponse()->getContent();
        self::assertStringContainsString('En attente de web-b@example.com', $html);
        self::assertStringContainsString('Version 2', $html);
        self::assertStringContainsString('envoyée par vous', $html);
        self::assertStringContainsString('Ce qui change par rapport à la version précédente', $html);
        self::assertStringNotContainsString('holiday-plan#accept', $html);
        self::assertStringContainsString('Corriger ma proposition', $html);
        self::assertStringContainsString('holiday-plan#close', $html);
    }

    public function testDiscussionIsInvisibleOutsideTheRhythm(): void
    {
        $client = $this->client();
        $holiday = $this->seed(custody: RightLevel::View);
        $this->propose($holiday, 'web-b@example.com', $holiday->getStartDate()->modify('+2 days')->format('Y-m-d'), 'Entre nous.');

        $client->request('GET', '/garde/vacances/'.$holiday->getId());
        self::assertResponseIsSuccessful();
        $html = (string) $client->getResponse()->getContent();
        self::assertStringNotContainsString('Proposition en cours', $html);
        self::assertStringNotContainsString('Entre nous.', $html);
        self::assertStringContainsString('À planifier', $html);

        $client->request('GET', '/garde/vacances');
        self::assertStringNotContainsString('En attente', (string) $client->getResponse()->getContent());
    }

    private function member(string $email): Membership
    {
        foreach ($this->em()->getRepository(Membership::class)->findAll() as $membership) {
            if ($membership->getUser()->getEmail() === $email) {
                return $membership;
            }
        }
        self::fail('Membre introuvable : '.$email);
    }

    private function propose(SchoolHoliday $holiday, string $authorEmail, string $date, string $note): HolidayProposal
    {
        // Après une requête, l'entité reçue du seed n'est plus suivie : on la relit.
        $holiday = $this->em()->getRepository(SchoolHoliday::class)->find($holiday->getId());
        self::assertInstanceOf(SchoolHoliday::class, $holiday);
        $author = $this->member($authorEmail);
        $proposal = (new HolidayProposal())->setFamily($holiday->getFamily())->setSchoolHoliday($holiday)->setOpenedBy($author);
        $proposal->addVersion((new HolidayProposalVersion())->setAuthorMembership($author)->setNote($note)
            ->setPlan(['template' => 'bespoke', 'firstSlot' => 'A', 'handovers' => [['date' => $date, 'time' => null]]])
            ->setSentAt(Clock::get()->now()));
        $this->em()->persist($proposal);
        $this->em()->flush();

        return $proposal;
    }

    private function constraint(SchoolHoliday $holiday, string $authorEmail, string $label, int $from, int $to, bool $needsCustody = false, ?Child $child = null): HolidayConstraint
    {
        $author = null;
        foreach ($this->em()->getRepository(Membership::class)->findAll() as $membership) {
            if ($membership->getUser()->getEmail() === $authorEmail) {
                $author = $membership;
            }
        }
        self::assertInstanceOf(Membership::class, $author);
        $constraint = (new HolidayConstraint())->setFamily($holiday->getFamily())->setSchoolHoliday($holiday)
            ->setAuthorMembership($author)->setLabel($label)->setChild($child)->setNeedsCustody($needsCustody)
            ->setStartDate($holiday->getStartDate()->modify("+{$from} days"))
            ->setEndDate($holiday->getStartDate()->modify("+{$to} days"));
        $this->em()->persist($constraint);
        $this->em()->flush();

        return $constraint;
    }

    private function client(): KernelBrowser
    {
        $client = static::createClient();
        $client->disableReboot();

        return $client;
    }

    /**
     * Famille séparée, deux parents, rythme alterné, et une période de 7 jours. Le compte connecté
     * est parent A ; un droit `custody` restreint en fait un beau-parent (le rôle `parent` force
     * `edit`), un troisième membre tenant alors le rôle de parent A.
     */
    private function seed(RightLevel $custody = RightLevel::Edit, bool $planned = false, int $startOffset = 30): SchoolHoliday
    {
        $em = $this->em();
        $hasher = static::getContainer()->get(UserPasswordHasherInterface::class);
        self::assertInstanceOf(UserPasswordHasherInterface::class, $hasher);

        $user = (new User())->setEmail('web@example.com')->setStatus(UserStatus::Active)->setEmailVerifiedAt(Clock::get()->now());
        $user->setPasswordHash($hasher->hashPassword($user, self::PASSWORD));
        $family = (new Family())->setName('Famille Web')->setType(FamilyType::Separated);
        $em->persist($user);
        $em->persist($family);

        $restricted = RightLevel::Edit !== $custody;
        $me = (new Membership())->setUser($user)->setFamily($family)
            ->setRole($restricted ? MembershipRole::StepParent : MembershipRole::Parent)
            ->setIsAdmin(!$restricted)->setStatus(MembershipStatus::Active);
        if ($restricted) {
            $me->addRight(new Right(RightDomain::Custody, $custody));
        }
        $em->persist($me);

        $parent = function (string $email) use ($em, $family): Membership {
            $u = (new User())->setEmail($email)->setStatus(UserStatus::Active)->setEmailVerifiedAt(Clock::get()->now());
            $u->setPasswordHash('x');
            $m = (new Membership())->setUser($u)->setFamily($family)->setRole(MembershipRole::Parent)->setIsAdmin(true)->setStatus(MembershipStatus::Active);
            $em->persist($u);
            $em->persist($m);

            return $m;
        };
        $slotA = $restricted ? $parent('web-a@example.com') : $me;
        $slotB = $parent('web-b@example.com');

        $em->persist((new CustodyPattern())->setFamily($family)->setKind(CustodyPatternKind::Alternating)
            ->setAnchorDate($this->today()->modify('-60 days'))->setHandoverWeekday(0)->setHandoverTime('19:00')
            ->setParentA($slotA)->setParentB($slotB));

        $start = $this->today()->modify("{$startOffset} days");
        $holiday = (new SchoolHoliday())->setFamily($family)->setLabel("Vacances d'été")->setSource(HolidaySource::Manual)
            ->setStartDate($start)->setEndDate($start->modify('+6 days'));
        if ($planned) {
            $holiday->setRule((new HolidayRule())->setKind(HolidayRuleKind::Planned)->setParams([
                'template' => 'bespoke',
                'firstSlot' => 'A',
                'handovers' => [['date' => $start->modify('+3 days')->format('Y-m-d'), 'time' => '14:00']],
            ]));
        }
        $em->persist($holiday);
        $em->flush();

        $this->login();

        return $holiday;
    }

    private function login(): void
    {
        $client = static::getClient();
        self::assertInstanceOf(KernelBrowser::class, $client);
        $client->request('POST', '/api/auth/login', server: [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_ACCEPT' => 'application/json',
        ], content: json_encode(['email' => 'web@example.com', 'password' => self::PASSWORD], \JSON_THROW_ON_ERROR));
        self::assertResponseIsSuccessful();
    }

    private function today(): \DateTimeImmutable
    {
        return Clock::get()->now()->setTimezone(new \DateTimeZone('Europe/Paris'))->setTime(0, 0);
    }

    private function em(): EntityManagerInterface
    {
        $em = static::getContainer()->get(EntityManagerInterface::class);
        self::assertInstanceOf(EntityManagerInterface::class, $em);

        return $em;
    }
}
