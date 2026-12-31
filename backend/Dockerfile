# Image applicative CoParentPlanner — FrankenPHP (sert l'app web + l'API), réutilisée par le
# worker Messenger et le scheduler (commande différente). Cf. cdc §4.8.
# Version exacte épinglée : un tag flottant (`1-php8.x`) restait figé sur l'image en cache local
# (`docker build` ne la retélécharge pas), si bien qu'une build pouvait garder un PHP vulnérable.
# 1.14.3 embarque PHP 8.5.14 (dont CVE-2026-128988, CVE-2026-151070) et le hub Mercure 1.1.10.
FROM dunglas/frankenphp:1.14.3-php8.5

# Sert en HTTP simple sur :80 en dev (TLS terminé en amont en prod).
ENV SERVER_NAME=:80 \
    APP_ENV=dev

# Extensions PHP requises + Composer.
RUN install-php-extensions pdo_pgsql intl zip opcache apcu redis @composer

WORKDIR /app

# Dépendances (couche cachable).
COPY composer.json composer.lock symfony.lock ./
RUN composer install --no-scripts --no-interaction --prefer-dist --no-progress

# Code applicatif (vendor/var/.git exclus via .dockerignore).
COPY . .
RUN composer dump-autoload --no-interaction

COPY docker/entrypoint.sh /usr/local/bin/entrypoint
RUN chmod +x /usr/local/bin/entrypoint \
 && mkdir -p var/cache var/log config/jwt \
 && chown -R www-data:www-data var config/jwt

ENTRYPOINT ["entrypoint"]
# Sert l'app via le Caddyfile par défaut de l'image (racine public/, SERVER_NAME=:80).
CMD ["frankenphp", "run", "--config", "/etc/caddy/Caddyfile"]
