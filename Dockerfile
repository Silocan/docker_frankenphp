# syntax=docker/dockerfile:1

FROM dunglas/frankenphp:1-php8.6-alpine

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ENV COMPOSER_ALLOW_SUPERUSER=1 \
    COMPOSER_NO_INTERACTION=1 \
    XDEBUG_MODE=off

# curl, pdo et xml sont déjà compilés dans l'image. install-php-extensions
# installe les libs -dev et les retire tout seul.
RUN --mount=type=cache,target=/etc/apk/cache,sharing=locked \
    set -eux; \
    apk add --no-cache mariadb-client; \
    install-php-extensions \
        amqp \
        bcmath \
        calendar \
        gd \
        intl \
        ldap \
        mongodb \
        mysqli \
        opcache \
        pdo_mysql \
        pdo_pgsql \
        pdo_sqlsrv \
        redis \
        soap \
        sockets \
        xdebug \
        xsl \
        zip

WORKDIR /var/www

# Sécurité : ne pas exposer la version de PHP (en-tête X-Powered-By)
RUN printf "; Durcissement sécurité\nexpose_php = Off\n" > "$PHP_INI_DIR/conf.d/zz-security.ini"
