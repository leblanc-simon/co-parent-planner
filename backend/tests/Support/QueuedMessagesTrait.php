<?php

declare(strict_types=1);

namespace App\Tests\Support;

use Symfony\Component\Messenger\Envelope;

/**
 * Lecture typée des messages en file sur un transport `in-memory://` (test), par-dessus les
 * helpers Messenger de Symfony 8.2 (`getQueuedMessages()`, fournis par `KernelTestCase`).
 */
trait QueuedMessagesTrait
{
    /**
     * Messages d'une classe donnée, dans l'ordre de mise en file.
     *
     * @template T of object
     *
     * @param class-string<T> $class
     *
     * @return list<T>
     */
    private static function queuedMessages(string $class, string $transport = 'async'): array
    {
        $out = [];
        foreach (self::getQueuedMessages($transport) as $envelope) {
            $message = $envelope->getMessage();
            if ($message instanceof $class) {
                $out[] = $message;
            }
        }

        return $out;
    }

    /**
     * Enveloppes (avec leurs stamps) des messages d'une classe donnée.
     *
     * @param class-string $class
     *
     * @return list<Envelope>
     */
    private static function queuedEnvelopes(string $class, string $transport = 'async'): array
    {
        return array_values(array_filter(
            self::getQueuedMessages($transport),
            static fn (Envelope $envelope): bool => $envelope->getMessage() instanceof $class,
        ));
    }
}
