<?php

declare(strict_types=1);

namespace App\Web;

use Symfony\Contracts\Translation\TranslatorInterface;

/**
 * Dates en toutes lettres des écrans web (« dimanche 28 juin 2026 »), dans la locale courante.
 *
 * Noms de jours, de mois et ordre des éléments viennent du catalogue (`web.common.date.*`) :
 * ajouter une langue ne demande aucun changement de code (cdc §4.6). Le jour et l'année sont
 * passés en chaînes pour échapper au formatage numérique ICU (« 2 026 »).
 */
final readonly class DateLabels
{
    public function __construct(private TranslatorInterface $translator)
    {
    }

    /** « dimanche 28 juin 2026 ». */
    public function longDate(\DateTimeInterface $date): string
    {
        return $this->translator->trans('web.common.date.long', $this->parts($date));
    }

    /** « dimanche 28 juin ». */
    public function dayMonth(\DateTimeInterface $date): string
    {
        return $this->translator->trans('web.common.date.day_month', $this->parts($date));
    }

    /** « juin 2026 ». */
    public function month(\DateTimeInterface $date): string
    {
        return $this->translator->trans('web.common.date.month_year', $this->parts($date));
    }

    /**
     * @return array{weekday: string, day: string, month: string, year: string}
     */
    private function parts(\DateTimeInterface $date): array
    {
        return [
            'weekday' => $this->translator->trans('web.common.date.weekday.'.$date->format('w')),
            'day' => $date->format('j'),
            'month' => $this->translator->trans('web.common.date.month.'.$date->format('n')),
            'year' => $date->format('Y'),
        ];
    }
}
