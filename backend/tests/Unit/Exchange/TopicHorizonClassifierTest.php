<?php

declare(strict_types=1);

namespace App\Tests\Unit\Exchange;

use App\Entity\Exchange;
use App\Enum\ExchangeNature;
use App\Enum\ExchangeStatus;
use App\Service\Exchange\OverdueChecker;
use App\Service\Exchange\TopicHorizonClassifier;
use PHPUnit\Framework\Attributes\CoversClass;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use Symfony\Component\Clock\MockClock;

/**
 * Refonte messagerie §3.2 — horizon d'un sujet à suivre, calculé dans le fuseau de la famille avec
 * une horloge gelée (aucune date en dur dans le code). Bornes : 7 jours, 3 mois ; date de référence =
 * date concernée, à défaut l'échéance.
 */
#[CoversClass(TopicHorizonClassifier::class)]
final class TopicHorizonClassifierTest extends TestCase
{
    private \DateTimeZone $paris;

    protected function setUp(): void
    {
        $this->paris = new \DateTimeZone('Europe/Paris');
    }

    private function classifierAt(string $nowParis): TopicHorizonClassifier
    {
        $clock = new MockClock(new \DateTimeImmutable($nowParis, $this->paris));

        return new TopicHorizonClassifier($clock, new OverdueChecker($clock));
    }

    private function topic(?string $concerned = null, ?string $deadline = null, ExchangeStatus $status = ExchangeStatus::Open): Exchange
    {
        return (new Exchange())
            ->setNature(ExchangeNature::Topic)
            ->setStatus($status)
            ->setConcernedStart(null !== $concerned ? new \DateTimeImmutable($concerned) : null)
            ->setDeadline(null !== $deadline ? new \DateTimeImmutable($deadline) : null);
    }

    /**
     * @return iterable<string, array{0: ?string, 1: ?string, 2: ?string}>
     */
    public static function horizons(): iterable
    {
        // « Aujourd'hui » = jeudi 10 décembre 2026, 12:00 à Paris (cf. classifierAt()).
        yield 'sans date' => [null, null, TopicHorizonClassifier::UNDATED];
        yield 'aujourd\'hui' => ['2026-12-10', null, TopicHorizonClassifier::THIS_WEEK];
        yield 'J+7 (borne incluse)' => ['2026-12-17', null, TopicHorizonClassifier::THIS_WEEK];
        yield 'J+8' => ['2026-12-18', null, TopicHorizonClassifier::NEXT_3_MONTHS];
        yield '3 mois pile (borne incluse)' => ['2027-03-10', null, TopicHorizonClassifier::NEXT_3_MONTHS];
        yield '3 mois et un jour' => ['2027-03-11', null, TopicHorizonClassifier::LATER];
        yield 'à défaut de date concernée, l\'échéance' => [null, '2026-12-14', TopicHorizonClassifier::THIS_WEEK];
        yield 'la date concernée prime sur l\'échéance' => ['2027-04-10', '2026-12-14', TopicHorizonClassifier::LATER];
        yield 'échéance dépassée' => [null, '2026-12-09', TopicHorizonClassifier::OVERDUE];
        yield 'retard même si l\'événement est loin' => ['2027-04-10', '2026-12-01', TopicHorizonClassifier::OVERDUE];
        yield 'date concernée passée sans échéance' => ['2026-12-01', null, TopicHorizonClassifier::THIS_WEEK];
    }

    #[DataProvider('horizons')]
    public function testHorizon(?string $concerned, ?string $deadline, ?string $expected): void
    {
        $classifier = $this->classifierAt('2026-12-10 12:00');

        self::assertSame($expected, $classifier->classify($this->topic($concerned, $deadline), $this->paris));
    }

    public function testDayBoundaryFollowsTheFamilyTimezone(): void
    {
        // 23:30 UTC le 10 = 00:30 le 11 à Paris : « aujourd'hui » est déjà le 11 pour la famille.
        $clock = new MockClock(new \DateTimeImmutable('2026-12-10 23:30', new \DateTimeZone('UTC')));
        $classifier = new TopicHorizonClassifier($clock, new OverdueChecker($clock));

        self::assertSame(TopicHorizonClassifier::THIS_WEEK, $classifier->classify($this->topic('2026-12-18'), $this->paris));
        self::assertSame(TopicHorizonClassifier::NEXT_3_MONTHS, $classifier->classify($this->topic('2026-12-18'), new \DateTimeZone('UTC')));
    }

    public function testSummerTimeSwitchDoesNotShiftTheWeek(): void
    {
        // Passage à l'heure d'été le 28 mars 2027 : la semaine compte toujours en jours calendaires.
        $classifier = $this->classifierAt('2027-03-25 09:00');

        self::assertSame(TopicHorizonClassifier::THIS_WEEK, $classifier->classify($this->topic('2027-04-01'), $this->paris));
        self::assertSame(TopicHorizonClassifier::NEXT_3_MONTHS, $classifier->classify($this->topic('2027-04-02'), $this->paris));
    }

    public function testClosedTopicsAndMemosHaveNoHorizon(): void
    {
        $classifier = $this->classifierAt('2026-12-10 12:00');

        self::assertNull($classifier->classify($this->topic('2026-12-12', null, ExchangeStatus::Done), $this->paris));
        self::assertNull($classifier->classify($this->topic('2026-12-12', null, ExchangeStatus::Decided), $this->paris));
        self::assertNull($classifier->classify((new Exchange())->setNature(ExchangeNature::Memo), $this->paris));
    }
}
