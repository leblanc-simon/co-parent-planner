<?php

declare(strict_types=1);

namespace App\Security;

/**
 * Refuse de démarrer en `prod` avec un secret de développement versionné (revue 2026-12 M3).
 *
 * `.env` est commité et définit des valeurs de dev pour tous les secrets ; un déploiement qui
 * oublie d'en surcharger un (ou qui fait `composer dump-env prod`) héritait silencieusement d'une
 * valeur publique : chiffrement au repos inopérant (`APP_ENCRYPTION_KEY`), JWT Mercure forgeables
 * (`MERCURE_JWT_SECRET`), etc. Le contrôle d'absence de `FieldEncryptor` ne se déclenchait jamais,
 * puisque `.env` fournit toujours une valeur.
 *
 * Seules des **empreintes SHA-256** des valeurs connues figurent ici (dépôt : `.env`, `.env.dev`,
 * `infra/docker-compose.yml`, CI) : la liste se complète si une nouvelle valeur de dev est commitée.
 */
final class ProductionSecretsGuard
{
    /** Variables contrôlées. */
    public const array VARIABLES = ['APP_SECRET', 'APP_ENCRYPTION_KEY', 'JWT_PASSPHRASE', 'MERCURE_JWT_SECRET'];

    /** SHA-256 des valeurs de développement versionnées dans le dépôt. */
    private const array KNOWN_DEV_FINGERPRINTS = [
        '2341624fa8fd6a4c50a2ead0bab8f07119d9ede07d89893795c552160fbb7843', // APP_SECRET (.env, infra)
        'ddae2dc0f602ad0dbbe10f0c3db975352cfaf188440e8ec27c615d1cc71cd683', // APP_SECRET (.env.dev)
        'ef9b4e1c423d94ce93f7202104ff63efde71bc112cbfce66d09bf9254f08552e', // APP_ENCRYPTION_KEY (.env, infra, CI)
        'c293763bdfface778c04c1eac957441d2826146c3b9e7583130c340de15c9056', // JWT_PASSPHRASE (.env)
        'ce434ae0f053279e36b7f93f55befb97a9006920d6f57a958f6968dacd02d79b', // JWT_PASSPHRASE (CI)
        '82640871d80ad525d0214e4c9cf5484471f779070760efc06a7f983aeda71436', // MERCURE_JWT_SECRET (.env, infra, CI)
    ];

    /**
     * @param array<string, mixed> $env variables d'environnement résolues ($_SERVER / $_ENV)
     *
     * @throws \RuntimeException si une variable vaut une valeur de développement connue
     */
    public static function assertNoDevSecrets(array $env): void
    {
        $offending = [];
        foreach (self::VARIABLES as $name) {
            $value = $env[$name] ?? null;
            if (\is_string($value) && \in_array(hash('sha256', $value), self::KNOWN_DEV_FINGERPRINTS, true)) {
                $offending[] = $name;
            }
        }

        if ([] !== $offending) {
            throw new \RuntimeException(\sprintf('Refus de démarrer en prod : %s vaut une valeur de développement versionnée dans le dépôt. Définir une valeur propre au déploiement (voir infra/INSTALL.md).', implode(', ', $offending)));
        }
    }
}
