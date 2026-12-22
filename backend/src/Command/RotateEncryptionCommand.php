<?php

declare(strict_types=1);

namespace App\Command;

use App\Doctrine\Type\EncryptedJsonType;
use App\Doctrine\Type\EncryptedStringType;
use App\Security\Encryption\BlindIndexRebuilder;
use App\Security\Encryption\FieldEncryptor;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Attribute\Option;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Style\SymfonyStyle;

/**
 * Réécrit toutes les valeurs chiffrées au format et sous la clé courants, puis recalcule les index
 * aveugles (revue 2026-12).
 *
 * Trois usages : migrer le format `enc:v1:` vers `enc:v2:` et chiffrer d'éventuels clairs hérités
 * (étape de mise à jour, à lancer juste après `doctrine:migrations:migrate` : la lecture refuse
 * désormais une valeur non chiffrée), et **changer de
 * clé maîtresse** — nouvelle clé dans `APP_ENCRYPTION_KEY`, ancienne dans
 * `APP_ENCRYPTION_PREVIOUS_KEYS`, puis cette commande ; l'ancienne clé peut ensuite être retirée.
 * Les colonnes sont découvertes depuis le mapping Doctrine (types `encrypted_string` et
 * `encrypted_json`) : un champ 🔒 ajouté plus tard est couvert sans modifier la commande.
 * Idempotente ; une transaction par table.
 */
#[AsCommand(name: 'app:encryption:rotate', description: 'Rechiffre les champs 🔒 sous la clé courante et recalcule les index aveugles.')]
final class RotateEncryptionCommand
{
    public function __construct(
        private readonly EntityManagerInterface $em,
        private readonly FieldEncryptor $encryptor,
        private readonly BlindIndexRebuilder $blindIndexes,
    ) {
    }

    public function __invoke(
        SymfonyStyle $io,
        #[Option('Compter sans rien écrire.')]
        bool $dryRun = false,
    ): int {
        $connection = $this->em->getConnection();
        $total = 0;

        foreach ($this->em->getMetadataFactory()->getAllMetadata() as $metadata) {
            $columns = [];
            foreach ($metadata->getFieldNames() as $field) {
                $type = $metadata->getTypeOfField($field);
                if (\in_array($type, [EncryptedStringType::NAME, EncryptedJsonType::NAME], true)) {
                    $columns[] = $metadata->getColumnName($field);
                }
            }
            if ([] === $columns || 1 !== \count($metadata->getIdentifierColumnNames())) {
                continue;
            }
            $table = $metadata->getTableName();
            $id = $metadata->getIdentifierColumnNames()[0];

            $rewritten = $connection->transactional(function () use ($connection, $table, $id, $columns, $dryRun): int {
                $count = 0;
                foreach ($columns as $column) {
                    $rows = $connection->fetchAllAssociative(\sprintf('SELECT %s AS id, %s AS v FROM %s WHERE %s IS NOT NULL FOR UPDATE', $id, $column, $table, $column));
                    foreach ($rows as $row) {
                        $stored = (string) $row['v'];
                        if (!$this->encryptor->needsReencryption($stored)) {
                            continue;
                        }
                        ++$count;
                        if (!$dryRun) {
                            $connection->executeStatement(
                                \sprintf('UPDATE %s SET %s = :v WHERE %s = :id', $table, $column, $id),
                                // Une valeur non préfixée est un clair hérité (antérieur au chiffrement
                                // de la colonne) : elle est chiffrée, la lecture stricte la refuserait.
                                ['v' => $this->encryptor->encrypt($this->encryptor->isEncrypted($stored) ? $this->encryptor->decrypt($stored) : $stored), 'id' => $row['id']],
                            );
                        }
                    }
                }

                return $count;
            });
            if ($rewritten > 0) {
                $io->writeln(\sprintf('%s : %d valeur(s) %s', $table, $rewritten, $dryRun ? 'à rechiffrer' : 'rechiffrée(s)'));
            }
            $total += $rewritten;
        }

        $hashes = $dryRun ? 0 : $this->blindIndexes->rebuild();
        $io->success(\sprintf('%d valeur(s) %s, %d empreinte(s) recalculée(s).', $total, $dryRun ? 'à rechiffrer' : 'rechiffrée(s)', $hashes));

        return Command::SUCCESS;
    }
}
