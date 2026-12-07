# User Documentation

## Services

| Service | Purpose |
|---------|---------|
| NGINX | HTTPS entry point on port 443 |
| WordPress with PHP-FPM | Website and content management |
| MariaDB | Stores WordPress data |

## Start and stop

Run commands from the repository root:

```bash
make
make down
```

The first start builds the images and initializes the database and WordPress.
Initialization can take a minute. Check the service status and logs if the site
does not become available:

```bash
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs
```

## Access the website

- Website: <https://haiqbal.42.fr>
- WordPress dashboard: <https://haiqbal.42.fr/wp-admin>

The certificate is self-signed, so a browser warning is expected. The client
machine must resolve `haiqbal.42.fr` to the VM's reachable IP address.

## Accounts and credentials

| Account | Username | Password file |
|---------|----------|---------------|
| WordPress administrator | `haiqbal_wp` | `secrets/wp_admin_password.txt` |
| WordPress author | `haiqbal` | `secrets/credentials.txt` |
| MariaDB application user | `wpuser` | `secrets/db_password.txt` |
| MariaDB root user | `root` | `secrets/db_root_password.txt` |

These files are created locally during setup and are not committed to Git. Keep
them private and do not share their contents. The WordPress administrator
account is `haiqbal_wp`; it is separate from the MariaDB users.

## Persistent data

WordPress files and the MariaDB database persist in Docker named volumes backed
by `/home/haiqbal/data/wordpress` and `/home/haiqbal/data/mariadb`. Stopping the
services with `make down` does not remove this data.

`make fclean` removes the containers, named volumes, and persistent data. It is
destructive; back up the data directory before using it if you need to retain
the site or database.
