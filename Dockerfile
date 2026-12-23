# syntax=docker/dockerfile:1

FROM dunglas/frankenphp:1-php8.6-alpine

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ENV COMPOSER_ALLOW_SUPERUSER=1 \
    COMPOSER_NO_INTERACTION=1

# PHP 8.6 : l'image de base n'embarque plus pear/pecl, requis par
# install-php-extensions pour les extensions PECL (amqp, mongodb...).
# Non supportées par PHP 8.6 à ce jour : xdebug (<= 8.5), pdo_sqlsrv (erreurs de compilation).
# redis : install-php-extensions échoue avec redis 6.4.0 (phpser), on passe par pecl sans phpser.
RUN --mount=type=cache,target=/etc/apk/cache,sharing=locked \
    set -eux; \
    apk add --no-cache ca-certificates curl mariadb-client; \
    curl -fsSL -o /tmp/go-pear.phar https://raw.githubusercontent.com/pear/pearweb_phars/master/go-pear.phar; \
    php /tmp/go-pear.phar </dev/null; \
    rm -f /tmp/go-pear.phar; \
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
        soap \
        sockets \
        xsl \
        zip; \
    apk add --no-cache --virtual .redis-build-deps $PHPIZE_DEPS lz4-dev zstd-dev; \
    apk add --no-cache lz4-libs zstd-libs; \
    printf 'no\nyes\nyes\nno\nno\nyes\n' | pecl install redis-6.4.0; \
    docker-php-ext-enable redis; \
    apk del --no-network .redis-build-deps; \
    rm -rf /tmp/pear ~/.pearrc

WORKDIR /var/www

# Sécurité : ne pas exposer la version de PHP (en-tête X-Powered-By)
RUN printf "; Durcissement sécurité\nexpose_php = Off\n" > "$PHP_INI_DIR/conf.d/zz-security.ini"
