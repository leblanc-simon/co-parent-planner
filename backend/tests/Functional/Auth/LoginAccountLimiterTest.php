<?php

declare(strict_types=1);

namespace App\Tests\Functional\Auth;

use ApiPlatform\Metadata\Post;
use App\Dto\Auth\LoginRequest;
use App\Security\Auth\Exception\TooManyAttemptsException;
use App\Security\Encryption\BlindIndexHasher;
use App\State\Auth\LoginProcessor;
use App\Tests\Functional\ApiAuthTestCase;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\RequestStack;
use Symfony\Component\RateLimiter\RateLimiterFactoryInterface;

/**
 * Limite de connexion **par compte**, indépendante de l'IP (revue 2026-12) : la limite par
 * (IP, e-mail) se contournait en changeant d'adresse source. Une fois le quota du compte épuisé,
 * même le bon mot de passe est refusé, depuis une adresse jamais vue.
 */
final class LoginAccountLimiterTest extends ApiAuthTestCase
{
    public function testAccountQuotaBlocksLoginFromAnyAddress(): void
    {
        self::bootKernel();
        $this->createActiveUser('account-limit@example.com');
        $processor = self::getContainer()->get(LoginProcessor::class);
        self::assertInstanceOf(LoginProcessor::class, $processor);
        $blind = self::getContainer()->get(BlindIndexHasher::class);
        self::assertInstanceOf(BlindIndexHasher::class, $blind);

        // Le limiteur effectivement câblé dans le processeur (le conteneur de test en instancierait
        // un autre, sur un autre pool mémoire).
        $factory = (new \ReflectionProperty(LoginProcessor::class, 'loginAccountLimiter'))->getValue($processor);
        self::assertInstanceOf(RateLimiterFactoryInterface::class, $factory);
        $limiter = $factory->create($blind->hash('account-limit@example.com'));
        // Épuise le quota comme l'auraient fait des essais venus d'autres adresses.
        while ($limiter->consume(1)->isAccepted()) {
        }

        $requests = self::getContainer()->get(RequestStack::class);
        self::assertInstanceOf(RequestStack::class, $requests);
        $requests->push(Request::create('/api/auth/login', 'POST', server: ['REMOTE_ADDR' => '203.0.113.9']));

        $login = new LoginRequest();
        $login->email = 'Account-Limit@Example.com';
        $login->password = self::PASSWORD;

        $this->expectException(TooManyAttemptsException::class);
        $processor->process($login, new Post());
    }
}
