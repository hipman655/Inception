# Developer documentation

## Layout

- `srcs/docker-compose.yml` defines the three services, their bridge network,
  health checks, and persistent named volumes.
- `srcs/requirements/mariadb` builds MariaDB and initializes the database and
  application account on first startup.
- `srcs/requirements/wordpress` builds PHP-FPM and installs/configures
  WordPress on first startup.
- `srcs/requirements/nginx` builds the HTTPS reverse proxy and creates a
  self-signed certificate when the container starts.
- `.env.example` is the safe configuration template. Copy it to the ignored
  `.env` and replace all placeholders locally.

## Build and validate

Run commands from the repository root:

```sh
docker-compose --env-file .env -f srcs/docker-compose.yml config --services
make build
make up
make status
make logs
make re
```

The invoking user needs Docker socket access. Membership in the `docker`
group provides it but effectively grants root-level control of the VM.

`make clean` preserves persistent site data. `make fclean` removes project
images and volumes and deletes the MariaDB and WordPress data directories
after an interactive confirmation. A temporary Debian helper container runs
as root only to delete service-owned files from those two host data folders;
the recreated folders are owned by the invoking user.

Build contexts are relative to the Compose file. Service-to-service traffic
uses the `inception` bridge network; NGINX resolves `wordpress` over that
network, and WordPress resolves `mariadb`.

## VirtualBox forwarded-port behavior

When VirtualBox forwards a Windows host port such as `8443` to guest port
`443`, NGINX receives the connection on `443`, while the HTTP `Host` header
contains the external port. Its custom FastCGI parameter file preserves that
port for WordPress only when the host matches `DOMAIN_NAME`; otherwise it
falls back to NGINX's normalized host and port. Set the WordPress `home` and
`siteurl` database options to the forwarded URL for Windows testing, then
restore the portless HTTPS URL before standard evaluation.

## Persistence

The named volumes `mariadb_data` and `wordpress_data` use Docker's local driver
with bind-backed storage at `$HOME/data/mariadb` and `$HOME/data/wordpress`
(`/home/<login>/data/...`). The `make up` target creates these directories
before Compose starts. The WordPress volume is writable in the
WordPress container and read-only in NGINX. `make down` preserves both volumes.

## Configuration and security notes

- Keep `.env` private and out of version control. Never put passwords in a
  Dockerfile or commit them in a Compose file.
- The database entrypoint accepts hexadecimal passwords and conservative
  database/user names to keep its SQL initialization safe.
- The WordPress admin username is rejected if it contains `admin`, matching
  the assignment constraint.
- TLS is restricted to TLS 1.2 and TLS 1.3. The certificate is self-signed
  and generated at container startup, which is suitable only for local
  evaluation.
- The services use Debian 12-based custom images; no prebuilt service image
  is used.
