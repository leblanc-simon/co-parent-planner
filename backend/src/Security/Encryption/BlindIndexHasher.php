<?php

declare(strict_types=1);

namespace App\Security\Encryption;

/**
 * Index aveugle (HMAC-SHA256) pour l'égalité sur des champs chiffrés (unicité d'invitation, FID).
 *
 * La clé HMAC est **dérivée** de la clé maîtresse par HKDF avec un contexte propre : elle n'est plus
 * la clé AES elle-même (séparation des usages, revue 2026-12). Changer de clé maîtresse change donc
 * les empreintes : `app:encryption:rotate` les recalcule ({@see BlindIndexRebuilder}).
 *
 * `hash()` normalise (NFC, espaces de bord, casse) : « José » saisi décomposé (e + accent
 * combinant) ou composé donne la même empreinte. `hashExact()` ne normalise rien (identifiants
 * opaques).
 */
final class BlindIndexHasher
{
    private const string INFO = 'coparentplanner/blind-index/v2';

    private readonly string $key;

    public function __construct(string $masterKey)
    {
        if ('' === $masterKey) {
            throw new \InvalidArgumentException('La clé du blind index ne peut être vide.');
        }
        $this->key = hash_hkdf('sha256', $masterKey, 32, self::INFO);
    }

    public static function fromEnv(): self
    {
        $b64 = $_SERVER['APP_ENCRYPTION_KEY'] ?? $_ENV['APP_ENCRYPTION_KEY'] ?? '';
        $raw = \is_string($b64) ? base64_decode($b64, true) : false;
        if (false === $raw || '' === $raw) {
            throw new \RuntimeException('APP_ENCRYPTION_KEY absente ou invalide.');
        }

        return new self($raw);
    }

    public function hash(string $value): string
    {
        $value = trim($value);
        $normalized = \Normalizer::normalize($value, \Normalizer::FORM_C);

        return hash_hmac('sha256', mb_strtolower(false === $normalized ? $value : $normalized), $this->key);
    }

    public function hashExact(string $value): string
    {
        return hash_hmac('sha256', $value, $this->key);
    }
}
