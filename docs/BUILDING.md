# Cadaver

* [Usage](../README.md#usage)
  * [Building the docker image](../README.md#building-the-docker-image)

If you need to **build the image locally**, maybe for your own special flavour, first clone this repo.

## Basic build-it-yourself

In the repo directory, use this command to build your image. Use whatever target image name you prefer.

```sh
$ docker build -t local/my-organic-cadaver .
```

If you don't want cached copies of the layers in the target image you are building, you can override `docker build`'s default image layer caching behaviour with this intuitive incantation:

```sh
$ docker build --no-cache --pull -t local/my-organic-cadaver .
```
(invaluable guidance surfaced by and sourced from [user @m-dk on stackoverflow.com](https://stackoverflow.com/a/58115741))

> This will use more bandwidth and may *not* be what you want this time.

## Adding in custom build options

> If you are building a custom image for a development environment, be sure to check out the [recommended development environment settings](DEVELOPMENT.md).

| Option                     | Default       | Function
:--------------------------- | :------------ | :---------
| `php_ver`                  | _8.5_         | [PHP version](#php-version)
| `alpine_ver`               | (empty)       | [Alpine version](#alpine-version)
| `base_image`               | _php:`php_ver`-fpm-alpine_ | [PHP base image](#php-base-image)
| `Grav_tag`                 | _main_        | [Grav release or branch](#grav-release-or-branch)
| `composer_args` **(DEPRECATED)** | (empty) | [Composer arguments](#composer-arguments-deprecated)
| `composer_install_options` | (empty)       | [Composer install options](#composer-install-options)
| `grav_install_options`     | (empty)       | [Grav install options](#grav-install-options)
| `php_ini`                  | _production_  | [php.ini preset profile](#phpini-preset-profile)
| `extra_php_extensions`     | _yaml_        | [additional PHP modules to install](#additional-php-modules)
| `network_clone_hack`       | _42_  ("on")  | [apply a git clone network workaround](#toggle-git-clone-network-build-error-kludge)
| `PUID`                     | _1000_        | non-root [user account (www-user) id](#unprivileged-user-and-group-ids) (`uid`)
| `PGID`                     | _1000_        | non-root [user group (www-user) id](#unprivileged-user-and-group-ids) (`gid`)

### PHP version

This is a simple shorthand to change the PHP image. Setting this will assume you are simply using the official PHP-FPM Alpine Linux base docker image.

```sh
$ docker build --build-arg php_ver=7.4 -t local/my-old-cadaver:php7.4 .
```

> [!NOTE]
> This setting is ignored if you also pass the build argument `base_image`. Use that instead if you want to use a community image.

### Alpine version

This allows you to set the base Alpine docker image version. If you don't set this, the latest Alpine base image is used.

```sh
$ docker build --build-arg alpine_ver=3.22 -t local/my-maverick-cadaver:php8.5.1 .
```

> [!NOTE]
> This setting is ignored if you also pass the build argument `base_image`. Use that instead if you want to use a community image.

### PHP base image

You can change the *PHP base image* using the build-time argument `base_image`, e.g.

```sh
$ docker build --build-arg base_image=php:7.4-fpm-bullseye -t local/my-special-cadaver:php7.4 .
```

> [!IMPORTANT]
> Setting `base_image` overrides any `php_ver` or `alpine_ver` value you pass into your build.

> [!NOTE]
> The default `base_image` value is derived from the value of `php_ver`, which has a default value of _8.5_, and `alpine_ver` which is blank (providing the latest version). The default _8.5_ will effectively set `base_image` to _php:8.5-fpm-alpine_.

### Grav release or branch

Let's say you want to try out a new beta or revert to a specific Grav version. Pass in the `Grav_tag` argument when you build the image, e.g.:

```sh
$ docker build --build-arg Grav_tag=2.2.45 -t local/my-niche-cadaver:grav2.2.45 .
```

The default is _main_, which (since December 2026) is the branch of the latest official Grav release.

> [!WARNING]
> From December 2026, you **can't build legacy Grav version images before and including Grav `1.7.53.12`_(\*)_ and Grav `2.2.40` using `Grav_tag`**. That's because Grav's plugin and theme dependencies switched their default branches from `master` to `main` after those releases. In older releases, Grav's dependencies file references deleted `master` branches and is not pinned to release versions.

> _(\* As of 2026-12-16, there is no official `1.7x` release after `1.7.53.12`, so you won't actually be able to build any `1.7x` release-based images. Set `Grav_tag` to `1.7` (a branch) if you need to do that in the interim.)_

### Composer arguments (DEPRECATED)

> [!IMPORTANT]
> This was found to be unreliable (parsing) and will soon be replaced by `composer_install_options` and `grav_install_options`, which you can use now. For the time being, Cadaver custom builds will use continue to support this option in parallel with the newer, better, safer methods.

A major stage of Grav's installation runs PHP composer. You can pass custom composer flags (arguments) using the `composer_args` docker build parameter.

> [!IMPORTANT]
> Since 2a73170, `composer_args` defaults to an empty string, but the replacement build options will result in the same options being passed to `composer` if you don't set them.

~~By default `composer_args` is _--no-dev --optimize-autoloader_, which is suited for productions systems. Therefore the default composer command run by the build script is:~~

~~`composer install --no-dev --optimize-autoloader`~~

~~(_--optimize-autoloader_ has the shorthand form _-o_)~~

~~If you just want the _require-dev_ packages (which the default _--no-dev_ flag disables) because you are making an image for a development server, and don't need _--optimize-autoloader_, you'll either need to set the `composer_args` flag blank:~~

~~`$ docker build --build-arg composer_args= -t local/my-custom-cadaver:dev .`~~

~~… or pass the redundant _--dev_ value if you're not into the whole brevity thing:~~

~~`$ docker build --build-arg composer_args=--dev -t local/my-custom-cadaver:dev .~~

### Composer install options

> [!INFO]
> This replaces the deprecated [`composer_args`](#composer-arguments-deprecated). **It uses a new delimited syntax** and its default value has the same effect on the image you build. See also the new [`grav_install_options`](#grav-install-options).

By default, Grav's installer invokes Composer to build its `vendor` directory with the options `--no-dev -o`. Using this build argument, you can pass custom composer options to your Grav build. They will only run after Grav's installer and won't run at all if you don't set `composer_install_options`, whose default is empty. In most cases for production and staging builds, this is all you want.

> [!NOTE]
> If you only want to add development composer dependencies, Grav's installer now has a shorthand option which will do this for you without needing to invoke `composer` a second time using `composer_install_options` ([since 2.2.34](https://github.com/getgrav/grav/blob/develop/CHANGELOG.md#v2234)). See [`grav_install_options`](#grav-install-options).

Specify this build argument as a string of (short or long) [composer options](https://getcomposer.org/doc/03-cli.md#install--i) _separated by commas_.

Here's a long example:

```sh
$ docker build --build-arg composer_install_options="strict-psr-autoloader,o,profile,audit,audit-format=summary" local/my-custom-cadaver:dev .
```

Note that this will implicitly install development libraries, as `--dev` is a default composer. You'd need to add `no-dev` to that delimited list if you don't want them.

### Grav install options

Grav's installer comes with a few options you might want to pass, and you can do so with this build argument. In most cases for production and staging builds, the default Grav installer options will be all you need. This argument is empty by default.

> [!TIP]
> The option you're most likely to find useful is `dev`, which is available for [Grav versions 2.2.34 and higher](https://github.com/getgrav/grav/blob/develop/CHANGELOG.md#v2234). This is a new `grav install` shorthand which removes `--no-dev` from Grav's `composer install` step. Use it to include development libraries so that you can **build standard development image versions**.

Specify this build argument as a string of (short or long) [Grav install options](https://learn.getgrav.org/2/basics/installation#:~:text=bin%2Fgrav%20install) _separated by commas_.

```sh
$ docker build --build-arg grav_install_options="dev,q" local/my-slick-cadaver:dev .
```

### `php.ini` preset profile

PHP often comes bundled with a couple of bogstandard `php.ini` files to get you started that serve pretty well. There should be at least one for _development_ (`php.ini-development`) and one for _production_ (`php.ini-production`) (the default).

If you want to use the _development_ ini file, build with the `php_ini` argument:

```sh
$ docker build --build-arg php_ini=development -t local/my-playground-cadaver:dev .
```

> Alternatively, if you want your own custom `php.ini`, you can either:
> * bind mount `/usr/local/etc/php/php.ini` to your handcrafted ini file on your docker host, _or_
> * create a [`.user.ini` file](https://www.php.net/manual/en/configuration.file.per-user.php) on your host and bind mount it to `/usr/local/etc/php/.user.ini`.

### Additional PHP modules

Using `extra_php_extensions`, you can provide a _space- or comma-separated_ list of PHP modules you want to install in your containers.

> [!NOTE]
> Grav's recommended and required PHP modules will already be installed. So **with this option** you only need to list any _extra modules_ you want.

To find out which extensions are available and how to specify them:

* [supported extensions](https://github.com/mlocati/install-php-extensions#supported-php-extensions)
* [specifying versions](https://github.com/mlocati/install-php-extensions#specifying-the-versions)
<!--
FIXME: these were in PEI but don't seem to be in the new IPE docs @2026-12-22:
* [supported versions](https://github.com/mlocati/docker-php-extension-installer/blob/master/data/supported-extensions)
* [grabbing from source code](https://github.com/mlocati/docker-php-extension-installer#installing-an-extension-from-its-source-code)
* [search for extensions](https://mlocati.github.io/pecl-info/)
-->

> [!IMPORTANT]
> Since [Grav 2.2](https://getgrav.org/blog/grav-2-2-released#:~:text=New%20Settings&text=pages.frontmatter.native_yaml), Grav recommends the YAML PHP extension for better performance in combination with the new (opt-in) `system.pages.frontmatter.native_yaml` setting. This is now Cadaver's first and only _default extra_ PHP extension. This means that you should include `yaml` if you use this option to add more PHP extensions, or omit it if you want to explicitly exclude it.

Example adding an extension (_using comma-separated syntax_):

```sh
$ docker build --build-arg extra_php_extensions="yaml,xsl" -t local/my-bloody-cadaver:throwaway .
```

Example using only required extensions (no YAML extension):

```sh
$ docker build --build-arg extra_php_extensions= -t local/my-trad-cadaver:yesteryear .
```

### Toggle `git clone` network build error kludge

Disable `network_clone_hack` by setting it to zero (_0_).

> [!NOTE]
> This option was added to work around an annoying, elusive bug. It will be unnecessary if/when a proper fix is implemented or the problem goes away. No action will be required when that happens, just rainbows and happiness for all.

The hack is necessary for now and is on by default. It works around an error cloning the _first of Grav's dependencies_ in its install script within the build environment. After the first unsuccessful `git clone` attempt, the remaining dependencies pull just fine (go figure). This is the case both running Grav's install script (PHP) and in this workaround (shell script).

When enabled, the hack works as follows:

* reads the dependencies file and clones them _before_ Grav's install script, so that Grav's installer will skip over its clone operations;
* adds a second attempt to clone each dependency if the first clone fails, which will almost certainly be the _first dependency only_ and _should succeed the second time_.

The bug and its workaround are explained in more detail in [its issue](https://github.com/hughbris/cadaver/issues/36).

> [!IMPORTANT]
> The bug adds significantly to build time because the initial failing `git clone` operation needs to time out.
> An [earlier kludge](https://github.com/hughbris/cadaver/commit/3ca5d65a42c168fa8fccb6d4d34a475854685435) used a hardcoded set of `Dockerfile` `ADD` commands to perform the cloning. It was faster and error free (again, 🤷) but would not adapt to changes in Grav's core dependencies file, which happen occasionally, including for Grav 2.x. You could restore that hack in your own fork if you want to reclaim some doomscrolling time.

Example:

```sh
$ docker build --build-arg network_clone_hack=0 -t local/my-funky-cadaver:yeetsweet .
```

### Unprivileged user and group IDs

Grav's files under its web root need to be owned by a non-root user and group.

If you want to mount some of these directories on your host with working read-write permissions (so that you can edit them or whatever), it's easiest to give them the same permissions as your host user login and group. That saves a lot of futzing around.

On many Linux systems, the primary non-root user account and group IDs (`uid` and `guid`) are the default of _1000_. In that case, you're sweet.

If you want to test yours, simply enter `id` from a command prompt when you are logged in normally.

```sh
$ id
uid=1000(hubris) gid=1000(hubris) …
```

Some systems like Debian use `uid` and `gid` of _83_. In that case, you would need to build the image with those IDs as build arguments:

```sh
$ docker build --build-arg PUID=83 PGID=83 -t local/my-usable-cadaver:noyolo .
```
