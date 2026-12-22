<?php

declare(strict_types=1);

namespace App\Tests\Functional\Web;

use App\Entity\Family;
use App\Entity\Membership;
use App\Entity\RefreshToken;
use App\Entity\User;
use App\Enum\FamilyType;
use App\Enum\MembershipRole;
use App\Enum\MembershipStatus;
use App\Enum\UserStatus;
use App\Repository\RefreshTokenRepository;
use App\Security\Auth\Exception\RefreshReuseException;
use App\Security\Auth\RefreshTokenManager;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\KernelBrowser;
use Symfony\Bundle\FrameworkBundle\Test\WebTestCase;
use Symfony\Component\Clock\Clock;
use Symfony\Component\HttpFoundation\Cookie;
use Symfony\Component\PasswordHasher\Hasher\UserPasswordHasherInterface;

/**
 * Revue 2026-12 — cycle de vie des sessions.
 *
 * - H1 : le JWT d'accès est rattaché à sa session (`sid`) ; révoquer la session (reset du mot de
 *   passe, déconnexion) coupe aussi le JWT, y compris la session web glissante qui le ré-émettait
 *   sans fin.
 * - M1 : la déconnexion révoque la session côté serveur (le cookie `refresh_token` n'est jamais
 *   envoyé à `/logout`), et efface le cookie d'abonnement Mercure.
 * - M2 : une rotation concurrente du même refresh token est traitée comme un rejeu.
 */
final class SessionRevocationTest extends WebTestCase
{
    private const string EMAIL = 'session@example.com';
    private const string PASSWORD = 'CorrectHorse42!';
    private const array SAME_ORIGIN = ['HTTP_SEC_FETCH_SITE' => 'same-origin'];

    public function testRevokingAllSessionsEndsTheSlidingWebSession(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $user = $this->createUser();
        $this->login($client);

        $client->request('GET', '/');
        self::assertResponseIsSuccessful();

        // Ce que fait le reset du mot de passe (ResetPasswordProcessor) : révocation globale.
        $this->refreshTokens()->revokeAllForUser($user);

        // Le navigateur garde son cookie d'accès, encore dans son TTL : il ne doit plus authentifier,
        // ni être prolongé — il est effacé, et le visiteur traité en anonyme (redirection, pas 401).
        $client->request('GET', '/');
        self::assertResponseRedirects('/login');
        $cleared = $this->responseCookies($client)['access_token'] ?? null;
        self::assertInstanceOf(Cookie::class, $cleared);
        self::assertEmpty($cleared->getValue());

        // Et la page de connexion comme la connexion restent accessibles (pas de 401 sur cookie révoqué).
        $client->request('GET', '/login');
        self::assertResponseIsSuccessful();
        $this->login($client);
        $client->request('GET', '/');
        self::assertResponseIsSuccessful();
    }

    public function testWebLogoutRevokesTheSessionServerSide(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $user = $this->createUser();
        $this->login($client);
        $access = $client->getCookieJar()->get('access_token', '/')?->getValue();
        self::assertIsString($access);

        $client->request('GET', '/');
        $field = $client->getCrawler()->filter('input[name="_csrf_token"]')->first();
        self::assertGreaterThan(0, $field->count());
        $client->request('POST', '/logout', parameters: ['_csrf_token' => (string) $field->attr('value')], server: self::SAME_ORIGIN);
        self::assertResponseRedirects('/login');

        // Plus aucun refresh token utilisable pour ce compte (le cookie n'était pas envoyé).
        self::assertSame(0, $this->activeRefreshTokens($user));

        // Le cookie Mercure est effacé avec les cookies d'auth.
        $mercure = $this->responseCookies($client)['mercure_access_token'] ?? null;
        self::assertInstanceOf(Cookie::class, $mercure, 'Le cookie d\'abonnement Mercure doit être effacé.');
        self::assertSame('/.well-known/mercure', $mercure->getPath());
        self::assertLessThan(Clock::get()->now()->getTimestamp(), $mercure->getExpiresTime());

        // Un JWT d'accès copié avant la déconnexion n'authentifie plus.
        $client->getCookieJar()->clear();
        $client->request('GET', '/api/me', server: ['HTTP_AUTHORIZATION' => 'Bearer '.$access, 'HTTP_ACCEPT' => 'application/json']);
        self::assertResponseStatusCodeSame(401);
    }

    public function testApiLogoutInvalidatesTheBearerToken(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $this->login($client);
        $tokens = json_decode((string) $client->getResponse()->getContent(), true, flags: \JSON_THROW_ON_ERROR);
        self::assertIsArray($tokens);
        $bearer = ['HTTP_AUTHORIZATION' => 'Bearer '.$tokens['accessToken'], 'HTTP_ACCEPT' => 'application/json'];
        $client->getCookieJar()->clear();

        $client->request('GET', '/api/me', server: $bearer);
        self::assertResponseIsSuccessful();

        $client->request('POST', '/api/auth/logout', server: $bearer + ['CONTENT_TYPE' => 'application/json'], content: '{}');
        self::assertResponseIsSuccessful();

        $client->request('GET', '/api/me', server: $bearer);
        self::assertResponseStatusCodeSame(401);

        // Le refresh token de la session est révoqué lui aussi.
        $client->request('POST', '/api/auth/refresh', server: ['CONTENT_TYPE' => 'application/json', 'HTTP_ACCEPT' => 'application/json'],
            content: json_encode(['refreshToken' => $tokens['refreshToken']], \JSON_THROW_ON_ERROR));
        self::assertResponseStatusCodeSame(401);
    }

    public function testRefreshedAccessTokenKeepsTheSession(): void
    {
        $client = static::createClient();
        $client->disableReboot();
        $this->createUser();
        $this->login($client);
        $tokens = json_decode((string) $client->getResponse()->getContent(), true, flags: \JSON_THROW_ON_ERROR);
        self::assertIsArray($tokens);
        $client->getCookieJar()->clear();

        $client->request('POST', '/api/auth/refresh', server: ['CONTENT_TYPE' => 'application/json', 'HTTP_ACCEPT' => 'application/json'],
            content: json_encode(['refreshToken' => $tokens['refreshToken']], \JSON_THROW_ON_ERROR));
        self::assertResponseIsSuccessful();
        $rotated = json_decode((string) $client->getResponse()->getContent(), true, flags: \JSON_THROW_ON_ERROR);
        self::assertIsArray($rotated);
        $client->getCookieJar()->clear();

        // Le nouveau JWT authentifie (la session a toujours un refresh token actif : le tourné).
        $client->request('GET', '/api/me', server: ['HTTP_AUTHORIZATION' => 'Bearer '.$rotated['accessToken'], 'HTTP_ACCEPT' => 'application/json']);
        self::assertResponseIsSuccessful();
    }

    public function testConcurrentRotationIsTreatedAsReuse(): void
    {
        static::createClient();
        $user = $this->createUser();
        $manager = $this->refreshTokens();
        $plaintext = $manager->issue($user);
        $this->em()->flush();

        // Charge le jeton (non révoqué) dans l'identity map, puis simule une requête concurrente
        // qui le fait tourner entre la lecture et l'écriture de celle-ci.
        $repository = static::getContainer()->get(RefreshTokenRepository::class);
        self::assertInstanceOf(RefreshTokenRepository::class, $repository);
        $token = $repository->findOneBy(['user' => $user]);
        self::assertInstanceOf(RefreshToken::class, $token);
        self::assertTrue($repository->claimForRotation($token, 'concurrent'));
        self::assertFalse($token->isRevoked(), 'Pré-condition : l\'entité en mémoire est périmée.');

        try {
            $manager->rotate($plaintext);
            self::fail('La rotation perdante doit être traitée comme un rejeu.');
        } catch (RefreshReuseException) {
        }
        self::assertSame(0, $this->activeRefreshTokens($user));
    }

    // ───────────────────────── utilitaires ─────────────────────────

    /**
     * @return array<string, Cookie>
     */
    private function responseCookies(KernelBrowser $client): array
    {
        $byName = [];
        foreach ($client->getResponse()->headers->getCookies() as $cookie) {
            $byName[$cookie->getName()] = $cookie;
        }

        return $byName;
    }

    private function activeRefreshTokens(User $user): int
    {
        return (int) $this->em()->createQuery(
            'SELECT COUNT(t.id) FROM '.RefreshToken::class.' t WHERE t.user = :user AND t.revokedAt IS NULL'
        )->setParameter('user', $user)->getSingleScalarResult();
    }

    private function refreshTokens(): RefreshTokenManager
    {
        $manager = static::getContainer()->get(RefreshTokenManager::class);
        self::assertInstanceOf(RefreshTokenManager::class, $manager);

        return $manager;
    }

    private function em(): EntityManagerInterface
    {
        $em = static::getContainer()->get(EntityManagerInterface::class);
        self::assertInstanceOf(EntityManagerInterface::class, $em);

        return $em;
    }

    private function createUser(): User
    {
        $hasher = static::getContainer()->get(UserPasswordHasherInterface::class);
        self::assertInstanceOf(UserPasswordHasherInterface::class, $hasher);
        $em = $this->em();

        $user = (new User())
            ->setEmail(self::EMAIL)
            ->setStatus(UserStatus::Active)
            ->setEmailVerifiedAt(Clock::get()->now());
        $user->setPasswordHash($hasher->hashPassword($user, self::PASSWORD));
        $family = (new Family())->setName('Famille Session')->setType(FamilyType::Separated);
        $membership = (new Membership())->setUser($user)->setFamily($family)
            ->setRole(MembershipRole::Parent)->setIsAdmin(true)->setStatus(MembershipStatus::Active);

        foreach ([$user, $family, $membership] as $entity) {
            $em->persist($entity);
        }
        $em->flush();

        return $user;
    }

    private function login(KernelBrowser $client): void
    {
        $client->request('POST', '/api/auth/login', server: [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_ACCEPT' => 'application/json',
        ], content: json_encode(['email' => self::EMAIL, 'password' => self::PASSWORD], \JSON_THROW_ON_ERROR));
        self::assertResponseIsSuccessful();
    }
}
