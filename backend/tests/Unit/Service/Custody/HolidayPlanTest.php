<?php

declare(strict_types=1);

namespace App\Tests\Unit\Service\Custody;

use App\Entity\CustodyPattern;
use App\Entity\HolidayConstraint;
use App\Entity\HolidayRule;
use App\Entity\Membership;
use App\Entity\SchoolHoliday;
use App\Enum\CustodyPatternKind;
use App\Enum\HolidayRuleKind;
use App\Exception\CustodyInputException;
use App\Service\Custody\BasePatternResolver;
use App\Service\Custody\HolidayConstraintConflicts;
use App\Service\Custody\HolidayPlanPreviewer;
use App\Service\Custody\HolidayPlanTemplates;
use App\Service\Custody\HolidayRuleResolver;
use App\Service\Custody\RuleValidator;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

/**
 * Planning de vacances personnalisé (spec planning-vacances §2.1, §2.2, §3.3, §3.4) : règle
 * `planned`, validation, modèles de pré-remplissage et aperçu.
 */
final class HolidayPlanTest extends TestCase
{
    private function d(string $s): \DateTimeImmutable
    {
        return new \DateTimeImmutable($s);
    }

    /**
     * @param list<array{date: string, time: ?string}> $handovers
     *
     * @return array{template: string, firstSlot: string, handovers: list<array{date: string, time: ?string}>}
     */
    private function plan(string $firstSlot, array $handovers): array
    {
        return ['template' => 'bespoke', 'firstSlot' => $firstSlot, 'handovers' => $handovers];
    }

    private function holiday(string $start, string $end): SchoolHoliday
    {
        return (new SchoolHoliday())->setLabel('Été')->setStartDate($this->d($start))->setEndDate($this->d($end));
    }

    /** Rythme alterné, échange le dimanche à 19:00 — du 4 au 10 juillet 2027 chez A, puis chez B. */
    private function pattern(): CustodyPattern
    {
        return (new CustodyPattern())
            ->setKind(CustodyPatternKind::Alternating)
            ->setAnchorDate($this->d('2027-07-04'))
            ->setHandoverWeekday(0)
            ->setHandoverTime('19:00');
    }

    public function testPlannedKeepsTheHandoverDayWithTheOutgoingParent(): void
    {
        $resolver = new HolidayRuleResolver();
        $plan = $this->plan('A', [['date' => '2027-07-06', 'time' => '14:00'], ['date' => '2027-07-08', 'time' => null]]);

        $map = $resolver->assignments(HolidayRuleKind::Planned, $plan, $this->d('2027-07-05'), $this->d('2027-07-10'));

        self::assertSame(
            ['2027-07-05' => 'A', '2027-07-06' => 'A', '2027-07-07' => 'B', '2027-07-08' => 'B', '2027-07-09' => 'A', '2027-07-10' => 'A'],
            $map,
        );
        // Seul le passage qui porte une heure la surcharge ; l'autre suit celle de la famille.
        self::assertSame(
            ['2027-07-06' => 840],
            $resolver->handoverMinutes(HolidayRuleKind::Planned, $plan, $this->d('2027-07-05'), $this->d('2027-07-10')),
        );
    }

    public function testPlannedIgnoresHandoversOutsideThePeriod(): void
    {
        $resolver = new HolidayRuleResolver();
        // Période raccourcie après coup : le passage du 20 n'a plus cours.
        $plan = $this->plan('B', [['date' => '2027-07-20', 'time' => '10:00']]);

        $map = $resolver->assignments(HolidayRuleKind::Planned, $plan, $this->d('2027-07-05'), $this->d('2027-07-07'));

        self::assertSame(['B', 'B', 'B'], array_values($map));
        self::assertSame([], $resolver->handoverMinutes(HolidayRuleKind::Planned, $plan, $this->d('2027-07-05'), $this->d('2027-07-07')));
        self::assertSame([], $resolver->handoverMinutes(HolidayRuleKind::FixedParent, ['parent' => 'A'], $this->d('2027-07-05'), $this->d('2027-07-07')));
    }

    public function testValidatorAcceptsAWellFormedPlan(): void
    {
        $this->expectNotToPerformAssertions();
        (new RuleValidator())->validate(
            HolidayRuleKind::Planned,
            ['template' => 'fortnights', 'firstSlot' => 'A', 'handovers' => [['date' => '2027-07-05', 'time' => '14:00'], ['date' => '2027-07-09', 'time' => null]]],
            $this->d('2027-07-05'),
            $this->d('2027-07-10'),
        );
    }

    /**
     * @return iterable<string, array{array<string, mixed>, string}>
     */
    public static function invalidPlans(): iterable
    {
        $h = static fn (string $date, ?string $time = null): array => ['date' => $date, 'time' => $time];

        yield 'parent de départ absent' => [['handovers' => []], 'custody.error.rule_params_invalid'];
        yield 'modèle inconnu' => [['template' => 'nope', 'firstSlot' => 'A', 'handovers' => []], 'custody.error.rule_params_invalid'];
        yield 'dates non croissantes' => [['firstSlot' => 'A', 'handovers' => [$h('2027-07-08'), $h('2027-07-06')]], 'custody.error.rule_params_invalid'];
        yield 'date en double' => [['firstSlot' => 'A', 'handovers' => [$h('2027-07-06'), $h('2027-07-06')]], 'custody.error.rule_params_invalid'];
        yield 'date impossible' => [['firstSlot' => 'A', 'handovers' => [$h('2027-02-30')]], 'custody.error.rule_params_invalid'];
        yield 'heure invalide' => [['firstSlot' => 'A', 'handovers' => [$h('2027-07-06', '25:00')]], 'custody.error.rule_params_invalid'];
        yield 'minuit' => [['firstSlot' => 'A', 'handovers' => [$h('2027-07-06', '00:00')]], 'custody.error.rule_params_invalid'];
        yield 'avant la période' => [['firstSlot' => 'A', 'handovers' => [$h('2027-07-04')]], 'custody.error.plan_handover_out_of_range'];
        yield 'dernier jour' => [['firstSlot' => 'A', 'handovers' => [$h('2027-07-10')]], 'custody.error.plan_handover_out_of_range'];
    }

    /**
     * @param array<string, mixed> $plan
     */
    #[DataProvider('invalidPlans')]
    public function testValidatorRejects(array $plan, string $expectedKey): void
    {
        try {
            (new RuleValidator())->validate(HolidayRuleKind::Planned, $plan, $this->d('2027-07-05'), $this->d('2027-07-10'));
            self::fail('Le planning aurait dû être refusé.');
        } catch (CustodyInputException $e) {
            self::assertSame($expectedKey, $e->detailKey());
        }
    }

    public function testValidatorRequiresThePeriodBounds(): void
    {
        $this->expectException(CustodyInputException::class);
        (new RuleValidator())->validate(HolidayRuleKind::Planned, $this->plan('A', []));
    }

    /**
     * @return iterable<string, array{string, list<string>}>
     */
    public static function templates(): iterable
    {
        // Été 2027 : du samedi 3 juillet au mardi 31 août, passages le samedi.
        yield 'quinzaines' => ['fortnights', ['2027-07-17', '2027-07-31', '2027-08-14', '2027-08-28']];
        yield 'semaines alternées' => ['alternating_weeks', ['2027-07-10', '2027-07-17', '2027-07-24', '2027-07-31', '2027-08-07', '2027-08-14', '2027-08-21', '2027-08-28']];
        yield 'moitié-moitié' => ['split_50_50', ['2027-07-31']];
        yield 'juillet / août' => ['by_month', ['2027-07-31']];
        yield 'un seul parent' => ['fixed_parent', []];
        yield 'sur mesure' => ['bespoke', []];
    }

    /**
     * @param list<string> $expected
     */
    #[DataProvider('templates')]
    public function testTemplateGeneratesHandovers(string $template, array $expected): void
    {
        $plan = (new HolidayPlanTemplates())->build($template, 'B', 6, '14:00', $this->d('2027-07-03'), $this->d('2027-08-31'));

        self::assertSame($template, $plan['template']);
        self::assertSame('B', $plan['firstSlot']);
        self::assertSame($expected, array_column($plan['handovers'], 'date'));
        self::assertSame(array_fill(0, \count($expected), '14:00'), array_column($plan['handovers'], 'time'));
        // Un modèle produit toujours un planning que le validateur accepte.
        (new RuleValidator())->validate(HolidayRuleKind::Planned, $plan, $this->d('2027-07-03'), $this->d('2027-08-31'));
    }

    public function testFortnightsShortenTheFirstBlockToReachTheHandoverDay(): void
    {
        // Début un lundi, passages le samedi : premier passage 12 jours plus tard, pas 19.
        $plan = (new HolidayPlanTemplates())->build('fortnights', 'A', 6, null, $this->d('2027-07-05'), $this->d('2027-08-15'));

        self::assertSame(['2027-07-17', '2027-07-31', '2027-08-14'], array_column($plan['handovers'], 'date'));
        self::assertSame([null, null, null], array_column($plan['handovers'], 'time'));
    }

    public function testPreviewCountsTheHandoverDayByItsOwnTime(): void
    {
        $previewer = new HolidayPlanPreviewer(new HolidayRuleResolver(), new BasePatternResolver());
        $holiday = $this->holiday('2027-07-05', '2027-07-11');

        // Passage le 7 à 14:00 : A garde les enfants 14 h ce jour-là, il lui est compté.
        $afternoon = $previewer->preview($this->pattern(), $holiday, $this->plan('A', [['date' => '2027-07-07', 'time' => '14:00']]));
        self::assertSame(3, $afternoon->countA);
        self::assertSame(4, $afternoon->countB);
        self::assertSame('A', $afternoon->days['2027-07-07']);
        self::assertSame(
            [['slot' => 'A', 'startDate' => '2027-07-05', 'endDate' => '2027-07-07'], ['slot' => 'B', 'startDate' => '2027-07-07', 'endDate' => '2027-07-11']],
            $afternoon->blocks,
        );

        // Le même passage à 09:00 : la journée revient à B.
        $morning = $previewer->preview($this->pattern(), $holiday, $this->plan('A', [['date' => '2027-07-07', 'time' => '09:00']]));
        self::assertSame(2, $morning->countA);
        self::assertSame(5, $morning->countB);
        self::assertSame('B', $morning->days['2027-07-07']);
    }

    public function testPreviewListsChangesAgainstThePlanInForce(): void
    {
        $previewer = new HolidayPlanPreviewer(new HolidayRuleResolver(), new BasePatternResolver());
        $holiday = $this->holiday('2027-07-05', '2027-07-11');

        // Sans règle : le rythme donne A jusqu'au samedi 10, B dès le dimanche 11. Le planning
        // confie la fin de semaine à B : seuls les 9 et 10 changent de parent.
        $plan = $this->plan('A', [['date' => '2027-07-08', 'time' => null]]);
        self::assertSame(
            [['startDate' => '2027-07-09', 'endDate' => '2027-07-10', 'fromSlot' => 'A', 'toSlot' => 'B']],
            $previewer->preview($this->pattern(), $holiday, $plan)->changes,
        );
        self::assertNull($previewer->currentPlan($this->pattern(), $holiday));

        // Une fois ce planning appliqué, le représenter ne change plus rien.
        $holiday->setRule((new HolidayRule())->setKind(HolidayRuleKind::Planned)->setParams($plan));
        self::assertSame([], $previewer->preview($this->pattern(), $holiday, $plan)->changes);
        self::assertSame($plan, $previewer->currentPlan($this->pattern(), $holiday));
    }

    public function testCurrentPlanReadsAHistoricRuleAsHandovers(): void
    {
        $previewer = new HolidayPlanPreviewer(new HolidayRuleResolver(), new BasePatternResolver());
        $holiday = $this->holiday('2027-07-05', '2027-07-11');
        $holiday->setRule((new HolidayRule())->setKind(HolidayRuleKind::Split5050)->setParams(['firstHalf' => 'B', 'secondHalf' => 'A']));

        // 7 jours : B les 5, 6, 7 puis A — un seul passage, le 7, à l'heure de la famille.
        self::assertSame(
            ['template' => 'split_50_50', 'firstSlot' => 'B', 'handovers' => [['date' => '2027-07-07', 'time' => null]]],
            $previewer->currentPlan($this->pattern(), $holiday),
        );
    }

    /** Spec §2.4 : seul « je souhaite avoir les enfants » produit un conflit, et seulement sur les jours de l'autre parent. */
    public function testConstraintConflictsOnlyOnDaysCountedToTheOtherParent(): void
    {
        $a = new Membership();
        $b = new Membership();
        $pattern = $this->pattern()->setParentA($a)->setParentB($b);
        $holiday = $this->holiday('2027-07-05', '2027-07-11');
        $days = ['2027-07-05' => 'A', '2027-07-06' => 'A', '2027-07-07' => 'B', '2027-07-08' => 'B', '2027-07-09' => 'A', '2027-07-10' => 'B', '2027-07-11' => 'B'];
        $constraint = fn (?Membership $author, string $start, string $end, bool $needs = true): HolidayConstraint => (new HolidayConstraint())
            ->setSchoolHoliday($holiday)->setAuthorMembership($author)->setNeedsCustody($needs)
            ->setStartDate($this->d($start))->setEndDate($this->d($end));

        $wedding = $constraint($a, '2027-07-06', '2027-07-10');
        $fine = $constraint($a, '2027-07-05', '2027-07-06');
        $camp = $constraint($a, '2027-07-07', '2027-07-08', false);
        $orphan = $constraint(null, '2027-07-07', '2027-07-08');
        $outsider = $constraint(new Membership(), '2027-07-07', '2027-07-08');
        // Déborde de la période : seuls les jours de la période comptent.
        $late = $constraint($b, '2027-07-09', '2027-07-20');

        $conflicts = (new HolidayConstraintConflicts())->find($pattern, [$wedding, $fine, $camp, $orphan, $outsider, $late], $days);

        self::assertSame([
            (string) $wedding->getId() => [
                ['startDate' => '2027-07-07', 'endDate' => '2027-07-08'],
                ['startDate' => '2027-07-10', 'endDate' => '2027-07-10'],
            ],
            (string) $late->getId() => [['startDate' => '2027-07-09', 'endDate' => '2027-07-09']],
        ], $conflicts);
    }
}
