<?php

declare(strict_types=1);

namespace App\Dto\Device;

use Symfony\Component\Validator\Constraints as Assert;

/**
 * Enregistrement ou rafraîchissement d'un appareil (Lot 11 US-PUSH-1/2). Rejouable : le même FID
 * renvoyé met à jour l'enregistrement existant au lieu d'en créer un second.
 */
final class RegisterDeviceRequest
{
    #[Assert\NotBlank(message: 'device.error.platform_invalid')]
    #[Assert\Choice(choices: ['ios', 'android'], message: 'device.error.platform_invalid')]
    public ?string $platform = null;

    /**
     * Firebase Installation ID remis par `FirebaseMessaging.onRegistered` : cible « direct-send » de
     * FCM. Son format n'est pas spécifié par Google (une vingtaine de caractères en pratique) : seule
     * une borne large est posée, la passerelle étant juge de sa validité au premier envoi.
     */
    #[Assert\NotBlank(message: 'device.error.fid_invalid')]
    #[Assert\Length(max: 512, maxMessage: 'device.error.fid_invalid')]
    public ?string $fid = null;

    /** Identifiant stable de l'installation de l'app : détecte la rotation du FID (US-PUSH-2). */
    #[Assert\Length(max: 128)]
    public ?string $installationId = null;

    #[Assert\Length(max: 32)]
    public ?string $appVersion = null;

    #[Assert\Length(max: 64)]
    public ?string $deviceModel = null;

    #[Assert\Length(max: 16)]
    #[Assert\Regex(pattern: '/^[a-zA-Z]{2,3}(-[a-zA-Z]{4})?(-([a-zA-Z]{2}|[0-9]{3}))?$/', message: 'device.error.locale_invalid')]
    public ?string $locale = null;
}
