*This project has been created as part of the 42 curriculum by haiqbal.*

# Inception

## Description
This project runs a WordPress site behind NGINX with TLS, with MariaDB as its
database. Each service is built from its own Debian 12-based image and runs in
its own container. Docker Compose connects the services on a private bridge
network; only NGINX publishes a host port.

## Architecture

```text
Browser -- HTTPS :443 --> NGINX -- FastCGI --> WordPress/PHP-FPM
                                             |
                                             +-- MariaDB :3306
```

The database and WordPress files persist in named Docker volumes backed by
`$HOME/data/mariadb` and `$HOME/data/wordpress`. NGINX mounts the WordPress
files read-only.

## Requirements

- Docker Engine and Docker Compose v1 (`docker-compose`)
- `make`
- A local hosts-file entry mapping the configured domain to the VM's local IP

The `make up` target creates the two host data directories automatically.
Use the account that will run the project so `$HOME/data` resolves to
`/home/<login>/data`, as required by the subject.

If GNU Make is not installed, install it with `sudo apt update` followed by
`sudo apt install make`.

## Instructions

1. Copy `.env.example` to `.env`. Set `DOMAIN_NAME` to
   `<login>.42.fr` and replace every `CHANGE_ME` value with a unique, strong
   password. Set `WP_ADMIN_USER` to a name that does not contain `admin`.
   Keep `.env` private; it is ignored by Git.
2. Map the configured domain to the VM's local IP in the VM's hosts file. For
   a browser running inside the VM, `127.0.0.1` is suitable.
3. Start the stack from the repository root:

   ```sh
   make
   ```

   Run `make help` to see the available targets. Your account needs access to
   the Docker socket; membership in the `docker` group provides that access
   but effectively grants root-level control of the VM.

4. Open `https://<login>.42.fr` in a browser. The generated self-signed
   certificate causes a browser warning; verify the domain and continue only
   when testing this local VM.

Useful commands:

```sh
make status
make logs
make down
make up
make re
make clean
make fclean
```

`make down` and `make clean` stop and remove the containers and network but
preserve the named volumes and their data. `make fclean` asks for confirmation
before permanently deleting the project images and `$HOME/data/mariadb` and
`$HOME/data/wordpress`. It uses a temporary root-owned Debian helper container
to clean files created by the MariaDB and WordPress service accounts, then
returns the empty directories to the invoking user.

## Resources

- [Docker Engine documentation](https://docs.docker.com/engine/)
- [Docker Compose documentation](https://docs.docker.com/compose/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [WordPress documentation](https://wordpress.org/documentation/)
- [MariaDB Server documentation](https://mariadb.com/kb/en/documentation/)

## Optional Windows browser with VirtualBox NAT

Forward a free Windows host port such as `8443` to the VM's guest port `443`.
Add `127.0.0.1 <login>.42.fr` to the Windows hosts file. Set the WordPress
canonical URLs to include the forwarded port:

```sh
sudo docker exec srcs_wordpress_1 wp option update home \
  'https://<login>.42.fr:8443' --allow-root
sudo docker exec srcs_wordpress_1 wp option update siteurl \
  'https://<login>.42.fr:8443' --allow-root
```

Then browse to `https://<login>.42.fr:8443`. Before standard evaluation on
port 443, restore both URLs to `https://<login>.42.fr` (without `:8443`).
These settings are stored in the WordPress database and survive container
recreation.

## Project comparisons

### Containers and virtual machines

A virtual machine runs a complete guest operating system with its own kernel,
which provides strong isolation but uses more memory and startup time.
Containers share the host kernel and package only the application environment,
so they are generally lighter and faster to start. Containers still need
careful configuration and should not be treated as a security boundary
equivalent to a separate machine.

### Debian and Alpine

Debian provides a broad package ecosystem and familiar GNU tooling, which makes
service setup and troubleshooting straightforward. Alpine images are smaller
and use musl and BusyBox, but differences in libc and utilities can require
extra care. This project uses Debian 12 consistently for its service images.

### Bridge networking and host networking

The user-defined bridge network gives the services private DNS names and
container-to-container connectivity. Host networking would remove that
network isolation and can introduce port conflicts. Only the NGINX container
publishes port 443 to the host.

### Environment variables and Docker secrets

Environment variables are convenient for local Compose configuration, but
they may be visible to users who can inspect container metadata. This project
uses an ignored `.env` file for the required local setup; it must not be
committed or shared. Docker secrets are preferable for production deployments
because they are mounted as files and can be managed separately from the
application configuration.

## AI use

AI assistance was used to draft parts of this project. The project owner must
review and understand the Dockerfiles, scripts, Compose configuration, and
security implications, test the system, and take responsibility for the final
implementation.
