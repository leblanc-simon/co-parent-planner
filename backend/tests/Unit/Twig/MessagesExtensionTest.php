<?php

declare(strict_types=1);

namespace App\Tests\Unit\Twig;

use App\Twig\MessagesExtension;
use PHPUnit\Framework\TestCase;
use Symfony\Component\Clock\MockClock;
use Symfony\Component\Translation\Loader\YamlFileLoader;
use Symfony\Component\Translation\Translator;

/**
 * Dates de l'écran Messages (refonte §8) : intercalaires relatifs, heure seule pour un mot du jour
 * de l'intercalaire, date courte sinon, et compte à rebours d'un sujet — le tout dans le fuseau de la
 * famille, à partir d'une horloge figée (aucune date en dur côté application).
 */
final class MessagesExtensionTest extends TestCase
{
    private const string TZ = 'Europe/Paris';

    private MessagesExtension $extension;

    protected function setUp(): void
    {
        $translator = new Translator('fr');
        $translator->addLoader('yaml', new YamlFileLoader());
        $translator->addResource('yaml', \dirname(__DIR__, 3).'/translations/messages+intl-icu.fr.yaml', 'fr', 'messages+intl-icu');
        // 23 h 30 UTC le 11 = 0 h 30 le 12 à Paris : le jour se juge dans le fuseau de la famille.
        $this->extension = new MessagesExtension($translator, new MockClock('2026-12-11T23:30:00+00:00'));
    }

    public function testDayLabelsAreRelativeInTheFamilyTimezone(): void
    {
        self::assertSame('Aujourd\'hui', $this->extension->dayLabel('2026-12-11T23:10:00+00:00', self::TZ));
        self::assertSame('Hier', $this->extension->dayLabel('2026-12-11T12:00:00+00:00', self::TZ));
        self::assertSame('mercredi 9 décembre', $this->extension->dayLabel('2026-12-09T08:00:00+00:00', self::TZ));
    }

    public function testStampShowsTheDayOnlyWhenItDiffersFromTheSeparator(): void
    {
        $day = '2026-12-12T00:10:00+01:00';
        self::assertSame('00:10', $this->extension->stamp('2026-12-11T23:10:00+00:00', $day, self::TZ));
        self::assertSame('10 déc. 21:11', $this->extension->stamp('2026-12-10T20:11:00+00:00', $day, self::TZ));
    }

    public function testTopicDateCountsDownAndStaysSilentOncePast(): void
    {
        $soon = $this->extension->topicDate('2026-12-17', self::TZ);
        self::assertSame('17', $soon['day']);
        self::assertSame('dans 5 jours', $soon['relative']);
        self::assertSame('jeudi 17 décembre 2026', $soon['long']);

        self::assertSame('dans 4 mois', $this->extension->topicDate('2027-04-12', self::TZ)['relative']);
        self::assertSame('Aujourd\'hui', $this->extension->topicDate('2026-12-12', self::TZ)['relative']);
        self::assertNull($this->extension->topicDate('2026-12-10', self::TZ)['relative']);
    }
}
