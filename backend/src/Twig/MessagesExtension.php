<?php

declare(strict_types=1);

namespace App\Twig;

use Psr\Clock\ClockInterface;
use Symfony\Contracts\Translation\TranslatorInterface;
use Twig\Extension\AbstractExtension;
use Twig\TwigFunction;

/**
 * Dates de l'écran Messages (refonte messagerie §8), mises en mots dans la langue du traducteur :
 * intercalaires du flux (« Aujourd'hui », « Hier », sinon la date), heure d'un mot, vignette
 * mois/jour d'un sujet et son échéance relative (« dans 4 mois »).
 *
 * Les dates arrivent de l'API sous forme de chaînes (ATOM ou `Y-m-d`) : elles sont relues **dans le
 * fuseau de la famille**, jamais dans celui de PHP (UTC), qui décalait les heures de la soirée au
 * lendemain. « Aujourd'hui » vient de l'horloge injectée : aucune date en dur.
 */
final class MessagesExtension extends AbstractExtension
{
    public function __construct(
        private readonly TranslatorInterface $translator,
        private readonly ClockInterface $clock,
    ) {
    }

    public function getFunctions(): array
    {
        return [
            new TwigFunction('messages_day_label', $this->dayLabel(...)),
            new TwigFunction('messages_time', $this->time(...)),
            new TwigFunction('messages_stamp', $this->stamp(...)),
            new TwigFunction('messages_short_date', $this->shortDate(...)),
            new TwigFunction('messages_topic_date', $this->topicDate(...)),
        ];
    }

    /** Intercalaire du flux pour l'instant [$atom] : « Aujourd'hui », « Hier », sinon la date longue. */
    public function dayLabel(string $atom, string $timezone): string
    {
        $tz = new \DateTimeZone($timezone);
        $day = (new \DateTimeImmutable($atom))->setTimezone($tz)->format('Y-m-d');
        $today = $this->clock->now()->setTimezone($tz);

        return match ($day) {
            $today->format('Y-m-d') => $this->translator->trans('format.today'),
            $today->modify('-1 day')->format('Y-m-d') => $this->translator->trans('format.yesterday'),
            default => $this->format(new \DateTimeImmutable($day, $tz), 'EEEE d MMMM', $tz),
        };
    }

    /** Heure seule (`HH:mm`) d'un instant, dans le fuseau de la famille. */
    public function time(string $atom, string $timezone): string
    {
        $tz = new \DateTimeZone($timezone);

        return $this->format((new \DateTimeImmutable($atom))->setTimezone($tz), 'HH:mm', $tz);
    }

    /**
     * Horodatage d'un écrit affiché sous l'intercalaire du jour [$dayAt] : l'heure seule s'il est de
     * ce jour-là, sinon « 10 déc. 22:11 » — un mot ancien remonté par une réponse récente ne doit
     * pas passer pour un mot du jour.
     */
    public function stamp(string $atom, string $dayAt, string $timezone): string
    {
        $tz = new \DateTimeZone($timezone);
        $at = (new \DateTimeImmutable($atom))->setTimezone($tz);
        $day = (new \DateTimeImmutable($dayAt))->setTimezone($tz);

        return $at->format('Y-m-d') === $day->format('Y-m-d')
            ? $this->format($at, 'HH:mm', $tz)
            : $this->format($at, 'd MMM HH:mm', $tz);
    }

    /** Date courte d'un jour civil (`Y-m-d`) ou d'un instant : « 15 janv. ». */
    public function shortDate(string $date, string $timezone): string
    {
        $tz = new \DateTimeZone($timezone);

        return $this->format((new \DateTimeImmutable($date, $tz))->setTimezone($tz), 'd MMM', $tz);
    }

    /**
     * Vignette d'un sujet pour sa date de référence (`Y-m-d`).
     *
     * @return array{month: string, day: string, long: string, relative: ?string}
     */
    public function topicDate(string $ymd, string $timezone): array
    {
        $tz = new \DateTimeZone($timezone);
        $date = new \DateTimeImmutable($ymd, $tz);
        $today = new \DateTimeImmutable($this->clock->now()->setTimezone($tz)->format('Y-m-d'), $tz);

        $relative = null;
        if ($date == $today) {
            $relative = $this->translator->trans('format.today');
        } elseif ($date > $today) {
            $diff = $today->diff($date);
            $months = $diff->y * 12 + $diff->m;
            $relative = $this->translator->trans('format.relative_future', [
                'months' => $months,
                'days' => false === $diff->days ? 0 : $diff->days,
            ]);
        }

        return [
            'month' => $this->format($date, 'MMM', $tz),
            'day' => $date->format('j'),
            'long' => $this->format($date, 'EEEE d MMMM y', $tz),
            'relative' => $relative,
        ];
    }

    private function format(\DateTimeInterface $date, string $pattern, \DateTimeZone $tz): string
    {
        $formatter = new \IntlDateFormatter(
            $this->translator->getLocale(),
            \IntlDateFormatter::NONE,
            \IntlDateFormatter::NONE,
            $tz,
            null,
            $pattern,
        );

        return (string) $formatter->format($date);
    }
}
