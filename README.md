# Cadaver

Run Grav CMS under Caddy webserver in a docker container.

## Usage

### Sourcing the docker image

This image is currently [available from Github's container repository](https://github.com/hughbris/cadaver/pkgs/container/cadaver) only. It's not hosted on Dockerhub, because I dislike it and also because someone squatted on my username :/

Pull or use the image from its canonical URL:

```sh
$ docker pull ghcr.io/hughbris/cadaver
```

### Building the docker image

You can use one of the [packaged images already built](https://github.com/hughbris/cadaver/pkgs/container/cadaver) or [build your own](docs/BUILDING.md) if you want to deploy some custom options.

If you want to build a custom image for local development (PHP warnings, XDebug etc), there are some [extra steps to follow and a suggested setup](docs/DEVELOPMENT.md).

### Running containers

#### Mount points

Container path             | Mount usage
-------------------------- | ---------------
`/var/www/grav/backup`     | Mount this if you want to keep Grav backups. Bear in mind that Grav's scheduler may not run if cron is not running in your container. Also bear in mind that a collection of Grav backups, especially created on a schedule, can get very large.
`/var/www/grav/logs`       | Mount this to persist Grav's logs. You may not care about this on a development or temporary installment.
`/var/www/grav/user`       | Be sure to bind mount this to your host if you want your website to persist between reboots. You almost always want to mount this.
`/etc/timezone`            | Standard best practice for many container images to inherit the host's timezone, _bind mount read-only_.
`/etc/localtime`           | Standard best practice for many container images, _mount read-only_.
`/var/www/grav/robots.txt` | You can bind mount this read-only to a fully custom `robots.txt` file on your host. If your requirements are standard, you can also use the[`ROBOTS_DISALLOW`](docs/ENVIRONMENT.md#robots_disallow) environment variable for common preset options. You can also set up a custom _/robots.txt_ within Grav's user directory using the [recipe on Grav Learn](https://learn.getgrav.org/17/cookbook/general-recipes#display-different-robots-txt-contents-for-different-environments).

If you are running a development build, there are some [other development-specific mount points](docs/DEVELOPMENT.md#additional-mount-points) you'll want to make.

#### Named volumes for Caddy2

Caddy2 docs strongly (but vaguely) [recommend using named volumes](https://caddyserver.com/docs/running#setup) to "persist important information". OK!

The [example docker-compose](#example-docker-compose) file below and the Caddy2 source docs show how to comply with that strong suggestion.

#### Runtime environment variables

There is a selection of [environment variables](https://docs.docker.com/get-started/docker-concepts/running-containers/overriding-container-defaults/#setting-environment-variables) you can pass to a Cadaver container when you start it which affect its behaviour:

Variable           | Default    | Description
-----------------: | :--------------- | :---------------
[`LOG_LEVEL`](docs/ENVIRONMENT.md#log_level)             | 8       | Set how verbosely the startup script outputs log messages
[`LOG_VERSIONS`](docs/ENVIRONMENT.md#log_versions)       | core    | Specify which versions in the stack to show in startup logs
[`ROBOTS_DISALLOW`](docs/ENVIRONMENT.md#robots_disallow) | _false_ | Control which indexing bots your container's website encourages
[`GRAV_SCHEDULER`](docs/ENVIRONMENT.md#grav_scheduler)   | _false_ | Toggle your container's built-in scheduling process
[`FILE_SIZE_LIMIT`](docs/ENVIRONMENT.md#file_size_limit) | 8192    | Change the container's file descriptor limit (`ulimit`)

If you run a container using the [`:developer` image tag](https://github.com/hughbris/cadaver/pkgs/container/cadaver/330205655?tag=developer) or your own custom development image, it's worth looking at the [suggested development setup](docs/DEVELOPMENT.md).

#### Example docker-compose

My compose file looks something like this, tweak as needed:

```yaml
name: cadaver_dev

services:

   grav:
        image: ghcr.io/hughbris/cadaver
        container_name: cadaver
        domainname: localhost
        hostname: cadavertest
        restart: unless-stopped
        ports:
            - target: 2015
              host_ip: 127.0.0.1
              published: 666
            # - 127.0.0.1:666:2015 if you prefer stupid shorthands
        volumes:
            # there's a traditional short, confusing shorthand for volumes too
            - type: bind
              source: /var/data/containers/cadavertest/backup
              target: /var/www/grav/backup
            - type: bind
              source: /var/data/containers/cadavertest/logs
              target: /var/www/grav/logs
            - type: bind
              source: /var/data/containers/cadavertest/user
              target: /var/www/grav/user
            - type: bind
              source: /etc/timezone
              target: /etc/timezone
              read_only: true
            - type: bind
              source: /etc/localtime
              target: /etc/localtime
              read_only: true

            # Remove or comment these out (and the top level volumes declarations below) if you're NOT USING using Caddy2
            - type: volume
              source: caddy_data
              target: /data
            - type: volume
              source: caddy_config
              target: /config

        environment:
            - ACME_AGREE=true
            # - GRAV_SCHEDULER=true # defaults to false currently
            # - ROBOTS_DISALLOW=true
            # - LOG_LEVEL=10
            # - LOG_VERSIONS=all
            # - FILE_SIZE_LIMIT=8192

            # ** PERMISSIONS_* variables all default to empty string **
            # - PERMISSIONS_GLOBAL=-xdev # global find arguments for permission setting
            # - PERMISSIONS_FILES='! -path "*/.git/*"' # find arguments for files permission setting
            # - PERMISSIONS_DIRS='! -path "*/.git" ! -path "*/.git/*"' # find arguments for directories permission setting
            # ** the last example value produces a find command like:
            # **  find . -type d -xdev ! -path "*/.git" ! -path "*/.git/*" -print0

            # - GRAV_MULTISITE=dir # yet to be implemented

# Remove or comment these out (and the grav service volume items above) if you're NOT USING Caddy2
volumes:
    caddy_data:
    caddy_config:
```

This serves the site at http://127.0.0.1:666. The first test I usually perform is `curl -I 127.0.0.1:666` and look for `200 OK`.

## Caveats

Cron and Grav's scheduler are enabled using the `GRAV_SCHEDULER` environment setting. Support for running `cron` in the service container using this variable [may be removed in future](docs/ENVIRONMENT.md#grav_scheduler).

## AI Statement

> [!NOTE]
> For better or worse, I hope that you can tell that this was hand coded. It would be fair to ask _"so what?"_ though.

I don't use, and have no plans to use Artificial Intelligence – or Super Duper Manbaby Intelligence – to create this. I just like figuring shit out on my own, especially when it works :\] _Stubborn, stupid, or both, your private judgement is outside my control._

I've never received contributions, but won't reject AI contribs out of hand if they're disclosed. Please use your own words to correspond with me about this project, unless you struggle with expressing yourself in English. In those cases, it would be cool if you paste your original words in your native language too, so I can verify your intent with tools I trust.

And I'm not writing a formatted markdown policy or directives file so the apparently clever models can follow along.

Thank you for understanding.

## Credits

I started this project trying to marry concepts and techniques found in [dsavell/docker-grav](https://github.com/dsavell/docker-grav) and [seffyroff/caddy-grav-alpine](https://github.com/seffyroff/caddy-grav-alpine).

Fancy ASCII log splash created using [FIGlet](http://www.figlet.org).
