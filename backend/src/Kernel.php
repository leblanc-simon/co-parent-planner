<?php

declare(strict_types=1);

namespace App;

use App\Security\ProductionSecretsGuard;
use Symfony\Bundle\FrameworkBundle\Kernel\MicroKernelTrait;
use Symfony\Component\HttpKernel\Kernel as BaseKernel;

class Kernel extends BaseKernel
{
    use MicroKernelTrait;

    public function boot(): void
    {
        if (!$this->booted && 'prod' === $this->environment) {
            ProductionSecretsGuard::assertNoDevSecrets($_SERVER + $_ENV);
        }

        parent::boot();
    }
}
