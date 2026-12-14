<?php

declare(strict_types=1);

namespace App\Tests\Functional\Web;

use Symfony\Bundle\FrameworkBundle\Test\WebTestCase;

/**
 * Revue 2026-12 M5 — en-têtes HTTP de sécurité (anti-clickjacking, CSP à nonce, nosniff).
 */
final class SecurityHeadersTest extends WebTestCase
{
    public function testHtmlPagesCarryASecurityPolicyWhoseNonceMatchesTheInlineScripts(): void
    {
        $client = static::createClient();
        $client->request('GET', '/login');
        self::assertResponseIsSuccessful();

        $headers = $client->getResponse()->headers;
        self::assertSame('DENY', $headers->get('X-Frame-Options'));
        self::assertSame('nosniff', $headers->get('X-Content-Type-Options'));
        self::assertSame('same-origin', $headers->get('Referrer-Policy'));
        self::assertNull($headers->get('Strict-Transport-Security'), 'HSTS uniquement en HTTPS.');

        $csp = (string) $headers->get('Content-Security-Policy');
        self::assertStringContainsString("frame-ancestors 'none'", $csp);
        self::assertStringContainsString("object-src 'none'", $csp);
        self::assertStringNotContainsString('unsafe-inline\' \'nonce', $csp);
        self::assertMatchesRegularExpression("/script-src 'self' 'nonce-([A-Za-z0-9+\\/=]+)'/", $csp);
        self::assertSame(1, preg_match("/'nonce-([^']+)'/", $csp, $m));
        $nonce = $m[1] ?? '';

        // Tous les scripts inline (importmap) portent le nonce, publié aussi pour Turbo.
        $crawler = $client->getCrawler();
        self::assertSame($nonce, $crawler->filter('meta[name="csp-nonce"]')->attr('content'));
        $inline = $crawler->filter('script:not([src])');
        self::assertGreaterThan(0, $inline->count());
        foreach ($inline as $script) {
            self::assertInstanceOf(\DOMElement::class, $script);
            self::assertSame($nonce, $script->getAttribute('nonce'), 'Script inline sans nonce : bloqué par la CSP.');
        }
    }

    public function testNonceChangesOnEveryRequest(): void
    {
        $client = static::createClient();
        $client->request('GET', '/login');
        $first = $client->getResponse()->headers->get('Content-Security-Policy');
        $client->request('GET', '/login');

        self::assertNotSame($first, $client->getResponse()->headers->get('Content-Security-Policy'));
    }

    public function testHstsOnHttps(): void
    {
        $client = static::createClient();
        $client->request('GET', '/login', server: ['HTTPS' => 'on']);

        self::assertStringStartsWith('max-age=', (string) $client->getResponse()->headers->get('Strict-Transport-Security'));
    }

    public function testApiResponsesAreProtectedToo(): void
    {
        $client = static::createClient();
        $client->request('GET', '/api/docs.json');

        self::assertSame('nosniff', $client->getResponse()->headers->get('X-Content-Type-Options'));
        self::assertStringContainsString("frame-ancestors 'none'", (string) $client->getResponse()->headers->get('Content-Security-Policy'));
    }
}
