<?php

declare(strict_types=1);

namespace App\Security\Encryption;

/**
 * Chiffrement applicatif des champs marqués 🔒 (cdc §5.3, invariant CLAUDE.md).
 *
 * AES-256-GCM (authentifié). La clé maîtresse (32 octets) provient de l'environnement
 * (`APP_ENCRYPTION_KEY`, base64) et n'est JAMAIS stockée en base. Un dump SQL brut ne
 * révèle donc ni identités ni contenus.
 *
 * Format courant (revue 2026-12) : `enc:v2:<kid>:` . base64( nonce(12) || tag(16) || ciphertext ).
 * - La clé AES est **dérivée** de la clé maîtresse (HKDF-SHA256, contexte propre) : elle n'est plus
 *   partagée avec le HMAC du blind index ({@see BlindIndexHasher}), qui dérive la sienne.
 * - `<kid>` identifie la clé maîtresse : on peut changer de clé en gardant l'ancienne dans
 *   `APP_ENCRYPTION_PREVIOUS_KEYS` (lecture seule) le temps de tout rechiffrer
 *   (`app:encryption:rotate`).
 * - L'en-tête `enc:v2:<kid>` est authentifié (AAD) : version et clé ne peuvent être substituées.
 *
 * L'ancien format `enc:v1:` (clé maîtresse brute) reste **lisible** ; il est réécrit en v2 par
 * `app:encryption:rotate`. Une valeur **non préfixée** est désormais refusée : la tolérance aux
 * données « héritées en clair » permettait d'injecter du clair, non authentifié, dans un champ 🔒.
 */
final class FieldEncryptor
{
    private const string CIPHER = 'aes-256-gcm';
    private const string PREFIX_V1 = 'enc:v1:';
    private const string PREFIX_V2 = 'enc:v2:';
    private const int NONCE_LEN = 12;
    private const int TAG_LEN = 16;
    private const string FIELD_KEY_INFO = 'coparentplanner/field-encryption/v2';
    private const string KEY_ID_INFO = 'coparentplanner/key-id';

    /** Identifiant de la clé maîtresse courante. */
    private readonly string $currentKid;

    /** @var array<string, string> kid → clé AES dérivée */
    private array $fieldKeys = [];

    /** @var list<string> clés maîtresses brutes (courante d'abord), pour lire le format v1 */
    private array $masterKeys = [];

    /**
     * @param string       $key          clé maîtresse courante, 32 octets bruts
     * @param list<string> $previousKeys anciennes clés maîtresses brutes (lecture seule, rotation)
     */
    public function __construct(string $key, array $previousKeys = [])
    {
        foreach ([$key, ...$previousKeys] as $master) {
            if (32 !== \strlen($master)) {
                throw new \InvalidArgumentException('La clé de chiffrement doit faire exactement 32 octets (256 bits).');
            }
            $this->masterKeys[] = $master;
            $this->fieldKeys[self::keyId($master)] = hash_hkdf('sha256', $master, 32, self::FIELD_KEY_INFO);
        }
        $this->currentKid = self::keyId($key);
    }

    /**
     * Instancie depuis l'environnement, pour les contextes hors conteneur (types Doctrine, migrations).
     */
    public static function fromEnv(): self
    {
        $b64 = $_SERVER['APP_ENCRYPTION_KEY'] ?? $_ENV['APP_ENCRYPTION_KEY'] ?? '';
        if (!\is_string($b64) || '' === $b64) {
            throw new \RuntimeException('APP_ENCRYPTION_KEY absente : démarrage refusé (fail-fast, cdc §4.10).');
        }
        $raw = base64_decode($b64, true);
        if (false === $raw) {
            throw new \RuntimeException('APP_ENCRYPTION_KEY invalide (base64 attendu).');
        }
        $previous = $_SERVER['APP_ENCRYPTION_PREVIOUS_KEYS'] ?? $_ENV['APP_ENCRYPTION_PREVIOUS_KEYS'] ?? null;

        return new self($raw, self::decodeKeyList(\is_string($previous) ? $previous : null));
    }

    /** Fabrique du conteneur : clé courante brute + anciennes clés en base64 (CSV, optionnel). */
    public static function fromKeys(string $key, ?string $previousKeysCsv = null): self
    {
        return new self($key, self::decodeKeyList($previousKeysCsv));
    }

    /**
     * Décode une liste de clés base64 séparées par des virgules (`APP_ENCRYPTION_PREVIOUS_KEYS`).
     *
     * @return list<string>
     */
    public static function decodeKeyList(?string $csv): array
    {
        $keys = [];
        foreach (explode(',', (string) $csv) as $b64) {
            $b64 = trim($b64);
            if ('' === $b64) {
                continue;
            }
            $raw = base64_decode($b64, true);
            if (false === $raw) {
                throw new \RuntimeException('APP_ENCRYPTION_PREVIOUS_KEYS invalide (base64 attendu).');
            }
            $keys[] = $raw;
        }

        return $keys;
    }

    /** Identifiant public d'une clé maîtresse (dérivé à sens unique, ne révèle rien de la clé). */
    public static function keyId(string $masterKey): string
    {
        return bin2hex(hash_hkdf('sha256', $masterKey, 6, self::KEY_ID_INFO));
    }

    public function encrypt(?string $plaintext): ?string
    {
        if (null === $plaintext) {
            return null;
        }

        $header = self::PREFIX_V2.$this->currentKid;
        $nonce = random_bytes(self::NONCE_LEN);
        $tag = '';
        $ciphertext = openssl_encrypt(
            $plaintext,
            self::CIPHER,
            $this->fieldKeys[$this->currentKid],
            \OPENSSL_RAW_DATA,
            $nonce,
            $tag,
            $header,
            self::TAG_LEN,
        );

        if (false === $ciphertext) {
            throw new \RuntimeException('Échec du chiffrement AES-256-GCM.');
        }

        return $header.':'.base64_encode($nonce.$tag.$ciphertext);
    }

    public function decrypt(?string $stored): ?string
    {
        if (null === $stored) {
            return null;
        }

        if (str_starts_with($stored, self::PREFIX_V2)) {
            $separator = strpos($stored, ':', \strlen(self::PREFIX_V2));
            if (false === $separator) {
                throw new \RuntimeException('Donnée chiffrée corrompue.');
            }
            $header = substr($stored, 0, $separator);
            $kid = substr($header, \strlen(self::PREFIX_V2));
            $key = $this->fieldKeys[$kid] ?? throw new \RuntimeException(\sprintf('Clé de chiffrement « %s » inconnue (APP_ENCRYPTION_PREVIOUS_KEYS ?).', $kid));

            return self::open(substr($stored, $separator + 1), [$key], $header);
        }

        if (str_starts_with($stored, self::PREFIX_V1)) {
            return self::open(substr($stored, \strlen(self::PREFIX_V1)), $this->masterKeys, '');
        }

        throw new \RuntimeException('Valeur non chiffrée dans un champ chiffré : refusée.');
    }

    public function isEncrypted(string $value): bool
    {
        return str_starts_with($value, self::PREFIX_V2) || str_starts_with($value, self::PREFIX_V1);
    }

    /** Vrai si la valeur n'est pas au format et sous la clé courants (à réécrire par la rotation). */
    public function needsReencryption(string $stored): bool
    {
        return !str_starts_with($stored, self::PREFIX_V2.$this->currentKid.':');
    }

    /**
     * @param list<string> $keys clés candidates (la vérification du tag GCM désigne la bonne)
     */
    private static function open(string $payload, array $keys, string $aad): string
    {
        $raw = base64_decode($payload, true);
        if (false === $raw || \strlen($raw) < self::NONCE_LEN + self::TAG_LEN) {
            throw new \RuntimeException('Donnée chiffrée corrompue.');
        }

        $nonce = substr($raw, 0, self::NONCE_LEN);
        $tag = substr($raw, self::NONCE_LEN, self::TAG_LEN);
        $ciphertext = substr($raw, self::NONCE_LEN + self::TAG_LEN);

        foreach ($keys as $key) {
            $plaintext = openssl_decrypt($ciphertext, self::CIPHER, $key, \OPENSSL_RAW_DATA, $nonce, $tag, $aad);
            if (false !== $plaintext) {
                return $plaintext;
            }
        }

        throw new \RuntimeException('Échec du déchiffrement (clé invalide ou donnée altérée).');
    }
}
