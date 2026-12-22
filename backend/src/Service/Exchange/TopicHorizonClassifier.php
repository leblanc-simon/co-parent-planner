<?php

declare(strict_types=1);

namespace App\Service\Exchange;

use App\Entity\Exchange;
use Psr\Clock\ClockInterface;

/**
 * Range un sujet à suivre dans son **horizon** (`specs/refonte-messagerie-2026-12.md` §3.2).
 *
 * La règle vit côté serveur, une fois : le web et le mobile affichent la clé renvoyée sans recalculer
 * de bornes — sinon deux définitions de « cette semaine » finiraient par diverger. Tout se calcule
 * dans le **fuseau de la famille**, à partir de l'horloge injectée (jamais de date en dur).
 *
 * Date de référence : la date concernée, à défaut l'échéance. Seuls les sujets **ouverts** ont un
 * horizon ; un mot ou un sujet réglé n'en a pas (`null`).
 */
final class TopicHorizonClassifier
{
    public const string OVERDUE = 'overdue';
    public const string THIS_WEEK = 'this_week';
    public const string NEXT_3_MONTHS = 'next_3_months';
    public const string LATER = 'later';
    public const string UNDATED = 'undated';

    public function __construct(
        private readonly ClockInterface $clock,
        private readonly OverdueChecker $overdue,
    ) {
    }

    public function classify(Exchange $exchange, \DateTimeZone $tz): ?string
    {
        if ($exchange->isMemo() || !$exchange->isOpen()) {
            return null;
        }
        if ($this->overdue->isOverdue($exchange, $tz)) {
            return self::OVERDUE;
        }

        $reference = $exchange->referenceDate();
        if (null === $reference) {
            return self::UNDATED;
        }

        // Comparaison de dates calendaires dans le fuseau famille : `!` remet l'heure à minuit.
        $today = \DateTimeImmutable::createFromFormat('!Y-m-d', $this->clock->now()->setTimezone($tz)->format('Y-m-d'));
        \assert($today instanceof \DateTimeImmutable);
        $day = \DateTimeImmutable::createFromFormat('!Y-m-d', $reference->format('Y-m-d'));
        \assert($day instanceof \DateTimeImmutable);

        if ($day <= $today->modify('+7 days')) {
            return self::THIS_WEEK;
        }
        if ($day <= $today->modify('+3 months')) {
            return self::NEXT_3_MONTHS;
        }

        return self::LATER;
    }
}
