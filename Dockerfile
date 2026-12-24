# syntax=docker/dockerfile:1
ARG php_ver=8.5
ARG alpine_ver=
ARG base_image=php:${base_image:-${php_ver}-fpm-alpine${alpine_ver}}
FROM $base_image
# credit for important parts of this to https://gist.github.com/Baldinof/8af17f09c7a57aa468e1b6c66d4272a3

ARG Grav_tag=main

# TODO: deprecate composer_args which never parsed/escaped properly ..
ARG \
  composer_args \
  composer_install_options \
  grav_install_options

ARG php_ini=production
ARG extra_php_extensions=yaml
ARG network_clone_hack=42

# NB: ENV vars for Caddy2, should have no effect on Caddy1 builds
# CHECKME: is there a case for declaring these as build ARGs??
ENV XDG_DATA_HOME=/data
ENV XDG_CONFIG_HOME=/config

# redeclare in new scope ..
ARG base_image

LABEL org.opencontainers.image.source=https://github.com/hughbris/cadaver
LABEL maintainer="Hugh Barnes"
LABEL org.opencontainers.image.documentation=https://github.com/hughbris/cadaver/blob/main/README.md
LABEL org.opencontainers.image.url=https://github.com/hughbris/cadaver/pkgs/container/cadaver
LABEL org.opencontainers.image.authors="Hugh Barnes"
LABEL org.opencontainers.image.licenses=MIT
LABEL org.opencontainers.image.title=Cadaver
LABEL org.opencontainers.image.description="Run Grav CMS under Caddy webserver in a docker container."
LABEL org.opencontainers.image.ref.name=ghcr.io/hughbris/cadaver
LABEL org.opencontainers.image.base.name="$base_image"

# PHP www-user UID and GID
ARG PUID="1000"
ARG PGID="1000"

# Let's Encrypt Agreement
# FIXME: hmm, do I need this?
ENV ACME_AGREE="false"

ENV COMPOSER_CACHE_DIR=/tmp/composer-cache

RUN --mount=type=cache,target=/var/cache/apk \
  ln -s /var/cache/apk /etc/apk/cache && \
  apk add --update-cache \
    autoconf \
    g++ \
    git \
    icu-dev \
    make \
    openssl-dev \
    pcre-dev \
    tzdata \
    && \
  if [[ $network_clone_hack -ne 0 ]]; then \
    apk add --update-cache yq; \
  fi

ADD --chmod=0755 https://github.com/mlocati/install-php-extensions/releases/latest/download/install-php-extensions /usr/local/bin/
COPY --from=caddy /usr/bin/caddy /usr/local/bin/caddy

# Required extensions probably installed depending on base image
RUN install-php-extensions \
  curl \
  ctype \
  dom \
  json \
  libxml \
  mbstring \
  openssl \
  session \
  simplexml
# Recommended extensions probably installed depending on base image
RUN install-php-extensions \
  fileinfo \
  pdo_sqlite

# Required extensions probably not installed depending on base image
RUN install-php-extensions \
  gd \
  zip
# Recommended extensions probably not installed depending on base image
RUN install-php-extensions \
  exif \
  intl

# Optional extensions, can be provided using extra_php_extensions build ARG
# apcu, opcache (probably installed), yaml, xdebug
# see https://learn.getgrav.org/2/basics/requirements#optional-modules

# install extra PHP modules provided in $extra_php_extensions
RUN install-php-extensions $(echo $extra_php_extensions | tr "," " ")

RUN apk del --purge \
  autoconf \
  g++ \
  make
RUN ln -s "php.ini-${php_ini}" "$PHP_INI_DIR/php.ini"

# Add a PHP www-user instead of nobody
RUN <<EOT
  addgroup -g ${PGID} www-user &&
  adduser -D -H -u ${PUID} -G www-user www-user &&
  sed -i "s|^user = .*|user = www-user|g" "/usr/local/etc/php-fpm.d/www.conf" &&
  sed -i "s|^group = .*|group = www-user|g" "/usr/local/etc/php-fpm.d/www.conf"
EOT

WORKDIR /var/www
ADD --chown=www-user:www-user https://github.com/getgrav/grav.git#${Grav_tag} ./grav-src

WORKDIR /var/www/grav-src
USER www-user

RUN <<EOT
  if [[ $network_clone_hack -ne 0 ]]; then
    for i in $(yq '.git.[] | path | .[-1]' < .dependencies); do
      url=$(yq ".git.$i | .url" .dependencies).git
      path=$(yq ".git.$i | .path" .dependencies)
      branch=$(yq ".git.$i | .branch" .dependencies)
      clone_cmd="git clone -b ${branch} -v --depth 1 -- ${url} ./${path}"

      $clone_cmd
      if [[ $? -ne 0 ]]; then
        # github's just shy, try again bro ..
        $clone_cmd
      fi
    done
  fi
EOT

RUN --mount=type=cache,target=$COMPOSER_CACHE_DIR,uid=$PUID,gid=$PGID <<EOT

  ConvertOptions() {
    local inopts="$1"
    local opt, prefix, outopt

    for opt in $(echo $inopts | tr "," " "); do
      if [[ ${#opt} -eq 1 ]]; then
        prefix="-"
      else
        prefix="--"
      fi
      outopt="${outopt} ${prefix}${opt}"
    done
    echo $outopt
  }

  GRAV_INSTALL_OPTIONS="$(ConvertOptions ${grav_install_options})"

  bin/grav install ${GRAV_INSTALL_OPTIONS} || exit 1;

  # TODO: deprecate composer_args
  if [[ -n "${composer_args}${composer_install_options}" ]]; then
    COMPOSER_INSTALL_OPTIONS="${composer_args} $(ConvertOptions ${composer_install_options})"
    echo Running composer again with passed build args: \`composer install ${COMPOSER_INSTALL_OPTIONS}\`
    bin/composer.phar install ${COMPOSER_INSTALL_OPTIONS}
  fi
EOT

USER root

RUN if [[ $network_clone_hack -ne 0 ]]; then \
      apk del --purge yq; \
    fi

EXPOSE 80 443 2015

COPY Caddyfile /etc/
COPY extras /tmp/extras
COPY scripts /grav/
RUN rmdir /var/www/html && \
    ln -s grav /var/www/html

RUN caddy validate --config /etc/Caddyfile

# TODO: invoke USER here?? (https://docs.docker.com/reference/dockerfile/#user)
# RUN exec php-fpm -D

# TODO: add a HEALTHCHECK?? (https://docs.docker.com/reference/dockerfile/#healthcheck)

WORKDIR /var/www/grav
RUN ln -s /var/www/grav/bin/composer.phar /usr/bin/composer

ENTRYPOINT ["/bin/sh", "/grav/init.sh"]
