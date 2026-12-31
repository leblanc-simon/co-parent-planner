<?php

declare(strict_types=1);

namespace App\Tests\Functional;

use Symfony\Bundle\FrameworkBundle\Test\KernelTestCase;
use Symfony\Component\Finder\Finder;
use Symfony\Component\Translation\TranslatorBagInterface;

/**
 * Cohérence entre les écrans web et le catalogue (cdc §4.6 : toutes les chaînes externalisées).
 *
 * Les gabarits Twig et leurs contrôleurs ne portent plus de texte : ils référencent des clés
 * `web.*`. Une clé absente du catalogue s'afficherait telle quelle à l'écran (« web.home.title »)
 * sans qu'aucun autre test ne s'en aperçoive ; une clé que plus rien n'utilise est du texte mort
 * qu'un traducteur traduirait pour rien.
 *
 * Les contrôleurs Stimulus (`assets/`) lisent, eux, les clés `web.js.*` par `t()`.
 *
 * Une clé construite par concaténation (`'web.home.dow.' ~ n`) est reconnue à son préfixe, qui se
 * termine par un point.
 */
final class WebTranslationKeysTest extends KernelTestCase
{
    public function testEveryUsedKeyExistsAndEveryKeyIsUsed(): void
    {
        self::bootKernel();
        $translator = self::getContainer()->get('translator');
        self::assertInstanceOf(TranslatorBagInterface::class, $translator);
        $projectDir = self::getContainer()->getParameter('kernel.project_dir');
        self::assertIsString($projectDir);

        $catalogue = array_values(array_filter(
            array_map(strval(...), array_keys($translator->getCatalogue('fr')->all('messages'))),
            static fn (string $key): bool => str_starts_with($key, 'web.'),
        ));
        self::assertNotEmpty($catalogue, 'Le catalogue fr ne contient aucune clé web.* : est-il chargé ?');

        $used = [];
        $prefixes = [];
        foreach ((new Finder())->files()->in([$projectDir.'/templates', $projectDir.'/src'])->name(['*.twig', '*.php']) as $file) {
            preg_match_all("/'(web\\.[a-z0-9_.]+)'/", $file->getContents(), $matches);
            foreach ($matches[1] as $key) {
                // `JsTranslationsExtension` nomme la racine `web.js.` pour la sérialiser : ce n'est pas
                // un usage, et le compter rendrait toute clé `web.js.*` vivante par construction.
                if ('web.js.' === $key) {
                    continue;
                }
                if (str_ends_with($key, '.')) {
                    $prefixes[$key] = $file->getRelativePathname();
                } else {
                    $used[$key] = $file->getRelativePathname();
                }
            }
        }

        // Contrôleurs Stimulus : `t('garde.moment')` lit `web.js.garde.moment` (assets/i18n.js) ;
        // un gabarit littéral (t(`garde.dow.${day}`)) ne donne qu'un préfixe.
        foreach ((new Finder())->files()->in($projectDir.'/assets')->name('*.js')->notPath('vendor') as $file) {
            preg_match_all("/\\bt\\((['`])([a-z0-9_.]+)(\\$\\{)?/", $file->getContents(), $matches, \PREG_SET_ORDER);
            foreach ($matches as $match) {
                if (isset($match[3])) {
                    $prefixes['web.js.'.$match[2]] = $file->getRelativePathname();
                } else {
                    $used['web.js.'.$match[2]] = $file->getRelativePathname();
                }
            }
        }

        $missing = [];
        foreach ($used as $key => $where) {
            if (!\in_array($key, $catalogue, true)) {
                $missing[] = $key.' ('.$where.')';
            }
        }
        foreach ($prefixes as $prefix => $where) {
            if ([] === array_filter($catalogue, static fn (string $key): bool => str_starts_with($key, $prefix))) {
                $missing[] = $prefix.'* ('.$where.')';
            }
        }
        self::assertSame([], $missing, 'Clés utilisées par les écrans web mais absentes de translations/messages+intl-icu.fr.yaml.');

        $unused = array_values(array_filter($catalogue, static function (string $key) use ($used, $prefixes): bool {
            if (isset($used[$key])) {
                return false;
            }
            foreach (array_keys($prefixes) as $prefix) {
                if (str_starts_with($key, $prefix)) {
                    return false;
                }
            }

            return true;
        }));
        self::assertSame([], $unused, 'Clés web.* du catalogue que plus aucun gabarit, contrôleur PHP ni contrôleur Stimulus n\'utilise.');
    }
}
