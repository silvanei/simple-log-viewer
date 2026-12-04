# Development stage
FROM dunglas/frankenphp:1.14.1-php8.6.0-alpine AS development

ENV TZ="America/Sao_Paulo"

WORKDIR /app

# Install composer
COPY --from=composer:2.11.3 /usr/bin/composer /usr/local/bin/composer

# Install mbstring (not bundled in the PHP 8.6 image; required by PHPUnit)
RUN install-php-extensions mbstring

# Build turbocov (coverage engine; impersonates PCOV for PHPUnit and Infection)
# Pinned to 0.1.3 (commit 3ebc1ec0ac19ece166f7f112a1df0adc39a89099), verified by SHA256.
RUN apk add --no-cache $PHPIZE_DEPS linux-headers \
    && wget -qO /tmp/turbocov.tar.gz \
        https://github.com/shipmonk-rnd/turbocov/archive/refs/tags/0.1.3.tar.gz \
    && echo "c7a7e73e1c968ac638331742b1bb01fb5f567b1b7f276d9b1021b5e167855dab  /tmp/turbocov.tar.gz" | sha256sum -c - \
    && tar xzf /tmp/turbocov.tar.gz -C /tmp \
    && cd /tmp/turbocov-0.1.3 \
    && phpize \
    && ./configure --enable-turbocov --enable-turbocov-impersonate-pcov \
    && make -j"$(nproc)" \
    && make install \
    && echo "extension=turbocov.so" > /usr/local/etc/php/conf.d/zz-turbocov.ini \
    && echo "pcov.directory=/app/src" >> /usr/local/etc/php/conf.d/zz-turbocov.ini \
    && apk del $PHPIZE_DEPS \
    && rm -rf /tmp/turbocov*

# Install git-cliff for changelog generation
RUN apk add --no-cache wget \
    && wget -O /tmp/git-cliff.tar.gz \
        https://github.com/orhun/git-cliff/releases/download/v2.14.2/git-cliff-2.14.2-x86_64-unknown-linux-musl.tar.gz \
    && tar xzf /tmp/git-cliff.tar.gz -C /tmp/ \
    && mv /tmp/git-cliff-2.14.2/git-cliff /usr/local/bin/ \
    && rm -rf /tmp/git-cliff* /var/cache/* \
    && apk del wget

# Install dependencies
COPY composer.json composer.lock /app/
RUN COMPOSER_ALLOW_SUPERUSER=1 composer install --prefer-dist --no-scripts --no-dev --no-autoloader \
    && composer clear-cache \
    && rm -rf /var/cache/* \
    && rm -Rf /tmp/*

COPY . /app

# Finish composer
RUN COMPOSER_ALLOW_SUPERUSER=1 composer dump-autoload --no-scripts --no-dev --optimize \
    && rm -Rf /tmp/* \
    && composer clear-cache

EXPOSE 8080 443 443/udp

CMD ["frankenphp", "run", "--config", "/app/Caddyfile.dev"]

# Production builder stage
FROM dunglas/frankenphp:1.14.1-php8.6.0-alpine AS builder

WORKDIR /build

# Install composer
COPY --from=composer:2.11.3 /usr/bin/composer /usr/local/bin/composer

# Install dependencies
COPY composer.json composer.lock /build/
RUN COMPOSER_ALLOW_SUPERUSER=1 composer install --prefer-dist --no-scripts --no-dev --optimize-autoloader \
    && composer clear-cache \
    && rm -rf /var/cache/* /tmp/*

COPY . /build

# Generate optimized autoloader
RUN COMPOSER_ALLOW_SUPERUSER=1 composer dump-autoload --no-scripts --no-dev --optimize

# Production stage
FROM dunglas/frankenphp:1.14.1-php8.6.0-alpine AS production

ENV TZ="America/Sao_Paulo"

WORKDIR /app

# Copy only vendor and autoloader from builder (no composer binary)
COPY --from=builder /build/vendor/ /app/vendor/

# Copy application files
COPY . /app

# Give www-data ownership of directories needed by Caddy/Mercure
RUN chown -R www-data:www-data /data/caddy /config/caddy

# Create and set ownership for application storage
RUN mkdir -p /data/storage && chown -R www-data:www-data /data/storage

USER www-data
EXPOSE 8080 443 443/udp

CMD ["frankenphp", "run", "--config", "/app/Caddyfile"]
