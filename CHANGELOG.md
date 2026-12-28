# v0.2.20
## 2026-12-28

1. [](#improved)
    * Code and docs cleanups (d8ecdcd; 01b87de; 475087c; cc9100e)
    * Switch from [PECL-based PHP installer](https://github.com/mlocati/docker-php-extension-installer) to [PIE-based installer](https://github.com/mlocati/install-php-extensions) (ad4c4a9)
    * Update `robots.ai-bots.txt` (551e8ce)
    * Remove apk cache from image (f31a935)
    * Remove `network_clone_hack` build argument ([#36](https://github.com/hughbris/cadaver/issues/36); 3447c53)

1. [](#bugfix)
    * Exit build on error return value in `grav install` (a4c98dc)

# v0.2.19
## 2026-12-18

1. [](#new)
    * Add configurable sequence of stack versions to the startup logs (25f5517)
    * AI statement to README (8bcc5ae)

1. [](#improved)
    * Use Composer bundled with Grav rather than pulling from docker image (193fb93)

# v0.2.18
## 2026-12-08

1. [](#new)
    * add `grav_install_options` to pass options to the Grav installer script following [getgrav/grav@4917623](https://github.com/getgrav/grav/commit/491762339c32b2c653358067b946ce19861c4b70) (01b1ac2)
    * support for comma-delimited serialisation of `extra_php_extensions` build argument for easier command line usage (406aea6)

1. [](#improved)
    * pin major Composer version to 2.x (e8d1512)
    * update and group default PHP extensions (d33bb1a)
    * potentially improve some build times by using cache mounts for apk built step (cd55319) and grav/composer installs (96a0d2b)
    * clean up confusing remnant `/var/www/html` directory and make it a symlink to `grav` (2cd3008)
    * update `Grav_tag` build argument default to `main`, from now-removed `master` branch (1f2ced9)

1. [](#bugfix)
    * restore correct install sequence following [clarification discussion](https://github.com/getgrav/grav/issues/4422), effectively reverting 8981643 (61a8a01)
    * deprecate impractical `composer_args`, replace with more robust comma-delimited `composer_install_options` (01b1ac2)

# v0.2.17
## 2026-11-17

1. [](#bugfix)
    * fix setting important setup directory locations, preventing all kinds of first run errors (61a8a01)

# v0.2.16
## 2026-11-01

1. [](#bugfix)
    * [#SECURITY](https://getgrav.org/blog/oss-scanner-security-releases) Adapt Caddyfile for fixes in [[Grav1.7.53.8](https://github.com/getgrav/grav/commit/2fca9a3ffcd82d177436e55e5d1197e761b3c22c) and [Grav2.2.18](https://github.com/getgrav/grav/commit/9609f793726f42eeb8ce820e37f06984299c70b3)/[Grav2.2.19](https://github.com/getgrav/grav/commit/2c54423d439c1f9373483e8a78f4110ebe5a1a08), found in Anthropic security audit, oh happy days! (55aee07; c3e199b)

# v0.2.15
## 2026-09-24

1. [](#bugfix)
    * Integrate adapted upstream security updates to Caddyfile from @grav/4b41016 (decefc1; 3e91872)
    * fix changelog date formats! (61d694b)

1. [](#improved)
    * Use long composer default argument for readability (f419e70)
    * Update `robots.ai-bots.txt` (06f1ebb)

# v0.2.14
## 2026-08-31

1. [](#improved)
    * Add kludge for network build errors ([#36](https://github.com/hughbris/cadaver/issues/36) and add/document new `network_clone_hack` build argument used to toggle it (7abd150)
    * pull composer binary from GHCR instead of dockerhub (d1e29a7)
    * update `robots.ai-bots.txt` (190e2d7; 106c032)
    * minor `Dockerfile` tweaks (8981643; 08e4014)

# v0.2.13
## 2026-07-09

1. [](#bugfix)
    * Fix build errors caused by copying from an out of date php installer image; refer https://github.com/hughbris/cadaver/discussions/34 (bcf5e56)

# v0.2.12
## 2026-06-24

1. [](#bugfix)
    * [#SECURITY](https://learn.getgrav.org/17/security/user-folder-exposure): Add rules to Caddyfile to prevent some direct file access (01939b0)

# v0.2.11
## 2026-01-22

1. [](#bugfix)
    * Add `alpine_ver` build argument (192e888)
    * Update build docs for default `php_ver` bumped in dafa795 (192e888)
    * Add kludge to work around required Grav dependency HTTP build errors by pre-cloning (3ca5d65)

# v0.2.10
## 2025-11-29

1. [](#bugfix)
    * fix file permission issues moving buffered Grav source files ([#26](https://github.com/hughbris/cadaver/issues/26); a2de66a)
    * `PUID` and `PGID` work as intended as ARGs not ENVs (a9e2ef8)

2. [](#improved)
    * simplify `$FILE_SIZE_LIMIT` code (f89abd3)
    * log messages and cleanup (6ada9f9)
    * default build PHP minor version is now 8.5 (dafa795)

# v0.2.9
## 2025-08-05

1. [](#bugfix)
    * run `grav install` as www-user (160ce71)

2. [](#improved)
    * update `robots.ai-bots.txt` (1f8bbce, 341dee0)

# v0.2.8
## 2025-06-07

1. [](#bugfix)
    * correct file ownership in `user` for clean installs (04ce321)
    * tweak file permissions for developer tools (e9c5c80)

# v0.2.7
## 2025-01-02

1. [](#new)
    * `FILE_SIZE_LIMIT` (ulimit) runtime environment var defaulting to 8192 for production servers (4509f81)
    * `extra_php_extensions` build argument (4895cb2), allowing additional PHP extensions like _xdebug_ ([#4](https://github.com/hughbris/cadaver/issues/4))
    * document development builds and setup (92a1b25)

2. [](#improved)
    * more [opencontainers annotations](https://github.com/opencontainers/image-spec/blob/main/annotations.md) ([#20](https://github.com/hughbris/cadaver/issues/20); a59f348)
    * `-o` is no longer a hardcoded composer flag, added to `composer_args` default (792ef7a)
    * tidied up, updated docs and corrected links
    * Dockerfile command ordering

3. [](#bugfix)
    * compose was not installing correctly when executed before grav/install, switched command order in Dockerfile (309b8fe)

# v0.2.6
## 2024-12-09

1. [](#new)
    * add init script log levels variable and new debug log entries (9564980)
    * fancy colourful splash banner in log

2. [](#improved)
    * default PHP minor version is PHP 8.4
    * better, configurable permission setting commands
    * move Grav setup steps to separate shell file and source from init script
    * test and document `GRAV_SCHEDULER` and outline better solutions using dedicated scheduler service containers in the README
    * add mount points synopsis to README

3. [](#bugfix)
    * detecting `logs` and `backup` directories for existing installs no longer throws an error (~ce5490e nope~ → d859101)

# v0.2.5.1
## 2024-11-21

1. [](#new)
    * add shorthand build argument `php_ver` (a2ad3c5)

2. [](#improved)
    * rename init script and path (a90556f)
    * logging

3. [](#bugfix)
    * admit mistake incorporating development commits accidentally released into 0.2.5

# v0.2.5
## 2024-11-21

1. [](#new)
    * add support for Google AI bot disallowing robots directive (bfe5f55)
    * add maintainer LABEL to dockerfile (3fa6d0a)
    * add `Grav_tag` to select custom Grav branches or tags (47f2548)
    * add `composer_args` to allow setting composer flags (f0002c7)
    * add `php_ini` to change active preset PHP profile ini file (eca52c1)

2. [](#improved)
    * change default base image PHP from 8.2 to 8.3; potentially process-breaking (65d6266)
    * don't allow Grav to serve Grav's README.md file at /README.md (99d57b1)
    * docs improvements (4d140e4 + 4ce96d7)
    * clone Grav repo rather than pulling and unzipping (47f2548 / e3e2d1d)

# v0.2.4.1
## 2023-09-03

1. [](#improved)
    * default `$base_image` value is `php:8.2-fpm-alpine` to align with [changes to default published images](https://github.com/hughbris/cadaver/discussions/8)

# v0.2.4
## 2023-08-28

1. [](#new)
    * add and document `$base_image` build parameter, makes managing multiple base images and swapping in custom ones much simpler (4833540)
    * support new $ROBOTS_DISALLOW value to ward off only AI bots via published `robots.txt` ([#11](https://github.com/hughbris/cadaver/issues/11))

2. [](#improved)
    * rename and redirect project ([#5](https://github.com/hughbris/cadaver/issues/5))

3. [](#bugfix)
    * handle filenames with spaces when setting Grav file permissions ([#10](https://github.com/hughbris/cadaver/issues/10))
    * ~runtime~ build environment variables PUID and GUID should now work as expected (fb4a235) _\[edited description]_

# v0.2.3
## 2023-02-26

1. [](#bugfix)
    * leave .git directory alone when setting Grav file permissions

# v0.2.2
## 2022-08-05

# v0.2.1
## 2022-05-06

1. [](#improved)
    * add exif library PHP extension, needed for some Grav image manipulation functions

# v0.2.0
## 2022-04-02

1. [](#new)
    * Initial image release on Github Container Registry (ghcr.io)
