# User Documentation

## What services are provided?

This stack provides a fully functional WordPress website accessible via HTTPS.

| Service | Role |
|---------|------|
| NGINX | Web server, entry point on port 443 (HTTPS only) |
| WordPress | Content management system |
| MariaDB | Database storing all WordPress content |

## Starting the project

```bash
cd /home/haiqbal/inception
make
```

This builds and starts all containers. Wait about 30 seconds for WordPress to fully initialize on first run.

## Stopping the project

```bash
make down
```

## Accessing the website

- **Website:** https://haiqbal.42.fr
- **Admin panel:** https://haiqbal.42.fr/wp-admin

> Note: Accept the SSL certificate warning in your browser — the certificate is self-signed.

## Credentials

| Account | Username | Password location |
|---------|----------|-------------------|
| WordPress Admin | haiqbal_admin | secrets/db_password.txt |
| WordPress User | haiqbal | secrets/credentials.txt |
| MariaDB root | root | secrets/db_root_password.txt |
| MariaDB user | wpuser | secrets/db_password.txt |

> Credentials are stored locally in the `secrets/` folder and are never committed to Git.

## Checking services are running

```bash
docker ps
```

You should see 3 containers with status `Up`:
- nginx
- wordpress
- mariadb

To check logs of a specific service:
```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```
