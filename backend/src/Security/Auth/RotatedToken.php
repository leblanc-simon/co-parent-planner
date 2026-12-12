<?php

declare(strict_types=1);

namespace App\Security\Auth;

use App\Entity\User;
use Symfony\Component\Uid\Uuid;

/** Résultat d'une rotation de refresh token : l'utilisateur, le nouveau jeton clair et la session. */
final readonly class RotatedToken
{
    public function __construct(
        public User $user,
        public string $plaintext,
        /** Session (famille de refresh tokens) à reporter dans le claim `sid` du nouveau JWT. */
        public Uuid $sessionId,
    ) {
    }
}
