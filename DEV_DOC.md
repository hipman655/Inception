# Developer Documentation

## Prerequisites

- A Debian VM with Docker Engine and the Docker Compose plugin installed
- Git, OpenSSL, and permission to edit the VM's data directory
- The domain `haiqbal.42.fr` mapped to the VM's IP address on the machine used to access the site

## Initial setup

Clone the repository and enter its root directory:

```bash
git clone git@github.com:hipman655/Inception.git inception
cd inception
```

Create four local secret files. The generated hexadecimal values avoid characters
that need SQL escaping:

```bash
mkdir -p secrets
openssl rand -hex 32 > secrets/db_password.txt
openssl rand -hex 32 > secrets/db_root_password.txt
openssl rand -hex 32 > secrets/wp_admin_password.txt
openssl rand -hex 32 > secrets/credentials.txt
chmod 600 secrets/*.txt
```

Create the Compose environment file and update the public email addresses if
needed. Do not put passwords in this file:

```bash
cp srcs/.env.example srcs/.env
```

The NGINX certificate and private key are local build inputs and are not
committed. Generate a self-signed certificate for the configured domain:

```bash
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout srcs/requirements/nginx/conf/haiqbal.42.fr.key \
    -out srcs/requirements/nginx/conf/haiqbal.42.fr.crt \
    -subj "/CN=haiqbal.42.fr"
chmod 600 srcs/requirements/nginx/conf/haiqbal.42.fr.key
```

Map `haiqbal.42.fr` to the VM's IP address in the hosts file of the machine
from which the browser will connect. For example, add
`<VM_IP> haiqbal.42.fr` to `/etc/hosts`, replacing `<VM_IP>` with the VM's
reachable address.

## Build and launch

From the repository root:

```bash
make
```

The Makefile creates `/home/haiqbal/data/mariadb` and
`/home/haiqbal/data/wordpress`, then builds and starts the Compose services.
Only NGINX publishes a host port, `443`.

## Managing the stack

| Command | Description |
|---------|-------------|
| `make` | Build and start all services |
| `make down` | Stop and remove the service containers and network |
| `make re` | Stop, rebuild, and start the services |
| `make clean` | Remove the service containers, local images, network, and named volumes |
| `make fclean` | Run `make clean` and remove the persistent data directories |

`make fclean` permanently deletes the WordPress and MariaDB data. Back up
`/home/haiqbal/data` before running it if the data must be retained.

Useful commands:

```bash
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs -f
docker exec -it wordpress /bin/bash
docker exec -it mariadb /bin/bash
docker volume ls
docker network ls
```

## Persistence and secrets

The `mariadb` and `wordpress` named volumes use the local driver and store
persistent data under `/home/haiqbal/data`. The secret files in `secrets/`,
the `srcs/.env` file, and the generated TLS private key are local-only inputs;
`.gitignore` excludes them. Compose mounts the password files as Docker secrets
at `/run/secrets/` in only the services that need them.

## Project layout

```text
inception/
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
├── secrets/                         # local secret files; not committed
└── srcs/
    ├── .env                          # local configuration; not committed
    ├── .env.example
    ├── docker-compose.yml
    └── requirements/
        ├── nginx/
        ├── wordpress/
        └── mariadb/
```
