#!/usr/bin/env bash
# Lance la stack web minimale et exécute les tests E2E Playwright en local.
# - PostgreSQL : conteneur Docker du backend (port hôte auto, détecté par `symfony`).
# - Mailpit    : conteneur sur des ports dédiés (18025 API/UI, 11025 SMTP).
# - App        : `symfony serve` en dev, avec le transport Messenger `async` routé
#                vers `sync://` (l'e-mail d'auth part en synchrone -> pas de worker).
# Idempotent : nettoie ses ressources en sortie.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BACKEND="$ROOT/backend"
E2E="$ROOT/web-e2e"
APP_PORT="${APP_PORT:-8000}"
MAILPIT_NAME="cpp-e2e-mailpit"
MERCURE_NAME="cpp-e2e-mercure"

cleanup() {
  echo "== nettoyage =="
  (cd "$BACKEND" && symfony server:stop >/dev/null 2>&1) || true
  docker rm -f "$MAILPIT_NAME" >/dev/null 2>&1 || true
  docker rm -f "$MERCURE_NAME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "== PostgreSQL (conteneur backend) =="
(cd "$BACKEND" && docker compose up -d database >/dev/null)

echo "== Mailpit (18025 API, 11025 SMTP) =="
docker rm -f "$MAILPIT_NAME" >/dev/null 2>&1 || true
docker run -d --name "$MAILPIT_NAME" -p 18025:8025 -p 11025:1025 axllent/mailpit >/dev/null

# Hub Mercure : les écrans temps réel ouvrent un abonnement dès leur chargement. Sans hub joignable,
# le front affiche son bandeau « Mises à jour en direct indisponibles » et la suite testerait un front
# dégradé (revue 2026-08 C2/C11). `SERVER_NAME=':80'` : sans lui le hub force HTTPS vers un port fermé.
echo "== Mercure (13000) =="
docker rm -f "$MERCURE_NAME" >/dev/null 2>&1 || true
docker run -d --name "$MERCURE_NAME" -p 13000:80 \
  -e SERVER_NAME=':80' \
  -e MERCURE_PUBLISHER_JWT_KEY='!ChangeThisMercureHubJWTSecretKey!' \
  -e MERCURE_SUBSCRIBER_JWT_KEY='!ChangeThisMercureHubJWTSecretKey!' \
  -e MERCURE_TRUSTED_ISSUERS="http://127.0.0.1:$APP_PORT" \
  -e MERCURE_EXTRA_DIRECTIVES="cors_origins http://127.0.0.1:$APP_PORT
cookie_name mercure_access_token" \
  dunglas/mercure:v1.1.10 >/dev/null

echo "== Migrations (base dev) =="
(cd "$BACKEND" && symfony console doctrine:database:create --if-not-exists >/dev/null 2>&1 || true)
(cd "$BACKEND" && symfony console doctrine:migrations:migrate -n >/dev/null)

# Réinitialise les compteurs de rate-limit (cache.app), sinon les inscriptions/connexions
# cumulées entre runs successifs dans la même heure finissent par déclencher 429.
(cd "$BACKEND" && symfony console cache:pool:clear cache.app >/dev/null 2>&1 || true)

echo "== Démarrage de l'app (port $APP_PORT) =="
cd "$BACKEND"
export MESSENGER_TRANSPORT_DSN="sync://"
# Rate-limiting relâché : la suite E2E crée de nombreux comptes/connexions par run (une seule IP).
export RL_LOGIN_LIMIT=10000
export RL_LOGIN_ACCOUNT_LIMIT=10000
export RL_REGISTER_LIMIT=10000
export RL_FORGOT_LIMIT=10000
export MAILER_DSN="smtp://127.0.0.1:11025"
export MERCURE_URL="http://127.0.0.1:13000/.well-known/mercure"
export MERCURE_PUBLIC_URL="http://127.0.0.1:13000/.well-known/mercure"
export MERCURE_JWT_SECRET='!ChangeThisMercureHubJWTSecretKey!'
export MERCURE_JWT_ISSUER="http://127.0.0.1:$APP_PORT"
export MERCURE_COOKIE_NAME="mercure_access_token"
export MAILER_FROM="no-reply@coparentplanner.test"
export APP_WEB_BASE_URL="http://127.0.0.1:$APP_PORT"
symfony server:stop >/dev/null 2>&1 || true
symfony serve -d --port="$APP_PORT" --no-tls >/dev/null

echo "== Attente de l'app =="
for i in $(seq 1 30); do
  if curl -fsS "http://127.0.0.1:$APP_PORT/login" >/dev/null 2>&1; then break; fi
  sleep 1
done

echo "== Playwright =="
cd "$E2E"
export E2E_BASE_URL="http://127.0.0.1:$APP_PORT"
export MAILPIT_API="http://127.0.0.1:18025"
npx playwright test "$@"
