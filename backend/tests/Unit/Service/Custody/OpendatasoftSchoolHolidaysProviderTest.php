<?php

declare(strict_types=1);

namespace App\Tests\Unit\Service\Custody;

use App\Service\Custody\Holidays\OpendatasoftSchoolHolidaysProvider;
use PHPUnit\Framework\TestCase;
use Psr\Log\NullLogger;
use Symfony\Bridge\PhpUnit\Attribute\UseRecord;
use Symfony\Bridge\PhpUnit\HttpRecorder;
use Symfony\Component\Cache\Adapter\ArrayAdapter;
use Symfony\Component\HttpClient\HttpClient;
use Symfony\Component\HttpClient\MockHttpClient;
use Symfony\Component\HttpClient\RecorderHttpClient;
use Symfony\Component\HttpClient\Response\MockResponse;

/**
 * Adaptateur vacances via double HTTP (DoD §8.1) : mapping des champs réels, filtrage population,
 * filtrage académie, conversion UTC→Europe/Paris (sinon décalage d'un jour).
 */
final class OpendatasoftSchoolHolidaysProviderTest extends TestCase
{
    /**
     * Contrat avec la **vraie** API : la réponse rejouée est un enregistrement HAR d'un appel réel
     * (`OpendatasoftSchoolHolidaysProviderTest/testMapsTheRealApiResponse.har`), pas un double écrit
     * à la main — si le schéma supposé par l'adaptateur diverge du schéma réel, ce test le voit.
     * Aucun accès réseau en temps normal (une requête absente du fichier fait échouer le test).
     *
     * Rafraîchir l'enregistrement (réseau requis), puis relire le diff du `.har` :
     *   SYMFONY_HTTP_RECORDER=record php bin/phpunit --filter testMapsTheRealApiResponse
     */
    #[UseRecord]
    public function testMapsTheRealApiResponse(): void
    {
        $http = new RecorderHttpClient(HttpClient::create(), new HttpRecorder());
        $provider = new OpendatasoftSchoolHolidaysProvider($http, new ArrayAdapter(), new NullLogger());

        $result = $provider->fetch('A', 'Bordeaux', '2025-2026');

        $byLabel = [];
        foreach ($result as $holiday) {
            self::assertSame('A', $holiday->zone);
            self::assertSame('Bordeaux', $holiday->academy);
            self::assertSame('2025-2026', $holiday->schoolYear);
            self::assertLessThanOrEqual($holiday->endDate, $holiday->startDate);
            $byLabel[$holiday->label] = [$holiday->startDate->format('Y-m-d'), $holiday->endDate->format('Y-m-d')];
        }

        // Calendrier officiel 2025-2026, zone A (arrêté du 7 décembre 2022 modifié) : du samedi qui
        // suit la fin des cours à la veille de la rentrée.
        self::assertSame(['2025-10-18', '2025-11-02'], $byLabel['Vacances de la Toussaint'] ?? null);
        self::assertSame(['2025-12-20', '2026-01-04'], $byLabel['Vacances de Noël'] ?? null);
        self::assertSame(['2026-02-07', '2026-02-22'], $byLabel["Vacances d'Hiver"] ?? null);
        self::assertSame(['2026-04-04', '2026-04-19'], $byLabel['Vacances de Printemps'] ?? null);
    }

    public function testMapsFiltersAndConvertsTimezone(): void
    {
        $payload = [
            'total_count' => 3,
            'results' => [
                [
                    'description' => 'Vacances de la Toussaint',
                    'population' => 'Élèves',
                    // 22:00 UTC = minuit heure de Paris (début du jour local suivant) → 2025-10-18.
                    'start_date' => '2025-10-17T22:00:00+00:00',
                    'end_date' => '2025-11-02T23:00:00+00:00',
                    'location' => 'Bordeaux',
                    'zones' => 'Zone A',
                    'annee_scolaire' => '2025-2026',
                ],
                [
                    'description' => 'Réunion enseignants',
                    'population' => 'Enseignants', // ignoré
                    'start_date' => '2025-10-17T22:00:00+00:00',
                    'end_date' => '2025-10-18T22:00:00+00:00',
                    'location' => 'Bordeaux',
                    'zones' => 'Zone A',
                    'annee_scolaire' => '2025-2026',
                ],
                [
                    'description' => 'Autre académie',
                    'population' => 'Élèves',
                    'start_date' => '2025-10-17T22:00:00+00:00',
                    'end_date' => '2025-11-02T23:00:00+00:00',
                    'location' => 'Paris', // académie différente → ignoré
                    'zones' => 'Zone A',
                    'annee_scolaire' => '2025-2026',
                ],
            ],
        ];

        $http = new MockHttpClient([new MockResponse(json_encode($payload, \JSON_THROW_ON_ERROR))]);
        $provider = new OpendatasoftSchoolHolidaysProvider($http, new ArrayAdapter(), new NullLogger());

        $result = $provider->fetch('A', 'Bordeaux', '2025-2026');

        self::assertCount(1, $result, 'population Enseignants et académie différente filtrées');
        self::assertSame('Vacances de la Toussaint', $result[0]->label);
        self::assertSame('2025-10-18', $result[0]->startDate->format('Y-m-d'), 'UTC 22:00 → date Europe/Paris J+1');
        // end_date = minuit Paris du 2025-11-03 = jour de RENTRÉE (borne exclusive) → dernier jour de
        // vacances = la veille, 2025-11-02 (sinon +1 jour d'école attribué en garde à chaque période).
        self::assertSame('2025-11-02', $result[0]->endDate->format('Y-m-d'), 'end_date rentrée exclusif → veille');
        self::assertSame('A', $result[0]->zone);
        self::assertSame('Bordeaux', $result[0]->academy);
        self::assertSame('2025-2026', $result[0]->schoolYear);
    }

    public function testThrowsOnHttpFailure(): void
    {
        $http = new MockHttpClient([new MockResponse('', ['http_code' => 503])]);
        $provider = new OpendatasoftSchoolHolidaysProvider($http, new ArrayAdapter(), new NullLogger());

        $this->expectException(\RuntimeException::class);
        $provider->fetch('A', 'Bordeaux', '2025-2026');
    }

    /**
     * Année scolaire encore incomplète : la source n'annonce que le **début** des grandes vacances
     * (`start == end`, « Début des Vacances d'Été ») parce que la rentrée suivante n'est pas fixée.
     * La période est matérialisée jusqu'au 31 août sous le libellé définitif — sans quoi l'été,
     * la plus longue période à répartir, manquerait au planning pendant des mois.
     */
    public function testAnnouncedSummerHolidaysGetAProvisionalEnd(): void
    {
        $payload = [
            'total_count' => 2,
            'results' => [
                [
                    'description' => "Début des Vacances d'Été",
                    'population' => '-',
                    // Marqueur ponctuel : 22:00 UTC = 3 juillet 2027 à Paris, début et fin identiques.
                    'start_date' => '2027-07-02T22:00:00+00:00',
                    'end_date' => '2027-07-02T22:00:00+00:00',
                    'location' => 'Lille',
                    'zones' => 'Zone B',
                    'annee_scolaire' => '2026-2027',
                ],
                [
                    // Autre marqueur non borné : aucune durée à en déduire, il est ignoré.
                    'description' => "Pont de l'Ascension",
                    'population' => '-',
                    'start_date' => '2027-05-06T22:00:00+00:00',
                    'end_date' => '2027-05-06T22:00:00+00:00',
                    'location' => 'Lille',
                    'zones' => 'Zone B',
                    'annee_scolaire' => '2026-2027',
                ],
            ],
        ];

        $http = new MockHttpClient([new MockResponse(json_encode($payload, \JSON_THROW_ON_ERROR))]);
        $provider = new OpendatasoftSchoolHolidaysProvider($http, new ArrayAdapter(), new NullLogger());

        $result = $provider->fetch('B', 'Lille', '2026-2027');

        self::assertCount(1, $result);
        // Libellé normalisé vers celui de la source une fois l'année complète : la clé naturelle
        // d'upsert coïncidera, la vraie fin remplacera la provisoire sans détruire la règle.
        self::assertSame("Vacances d'Été", $result[0]->label);
        self::assertSame('2027-07-03', $result[0]->startDate->format('Y-m-d'));
        self::assertSame('2027-08-31', $result[0]->endDate->format('Y-m-d'));
    }
}
