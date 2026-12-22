<?php

declare(strict_types=1);

namespace App\Twig;

use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\Translation\TranslatorBagInterface;
use Symfony\Contracts\Translation\LocaleAwareInterface;
use Twig\Extension\AbstractExtension;
use Twig\TwigFunction;

/**
 * Expose aux contrôleurs Stimulus les messages `web.js.*` du catalogue (cdc §4.6).
 *
 * Le JS n'a pas accès au traducteur : `base.html.twig` sérialise ces messages dans la page, et
 * `assets/i18n.js` les relit (`t('garde.exception_added')`). Le préfixe `web.js.` est retiré des
 * clés. Une clé absente de la locale courante est prise dans les catalogues de repli.
 */
final class JsTranslationsExtension extends AbstractExtension
{
    private const string PREFIX = 'web.js.';

    public function __construct(
        #[Autowire(service: 'translator')]
        private readonly TranslatorBagInterface&LocaleAwareInterface $translator,
    ) {
    }

    public function getFunctions(): array
    {
        return [new TwigFunction('js_translations', $this->messages(...))];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        $out = [];
        $catalogue = $this->translator->getCatalogue($this->translator->getLocale());
        while (null !== $catalogue) {
            foreach ($catalogue->all('messages') as $key => $message) {
                $key = (string) $key;
                if (str_starts_with($key, self::PREFIX)) {
                    $out[substr($key, \strlen(self::PREFIX))] ??= $message;
                }
            }
            $catalogue = $catalogue->getFallbackCatalogue();
        }
        ksort($out);

        return $out;
    }
}
