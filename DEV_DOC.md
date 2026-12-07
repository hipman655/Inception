# Developer Documentation

## Setting up from scratch

### Prerequisites
- Debian 12 VM with Docker and Docker Compose installed
- Git configured with your 42 credentials
- SSH access to the VM

### 1. Clone the repository
```bash
git clone git@vogsphere.42abudhabi.ae:vogsphere/intra-uuid-b082580d-ba1a-4364-b383-db990051e703-7842791-haiqbal inception
cd inception
```

### 2. Create the secrets files
```bash
mkdir -p secrets
echo "your_db_password" > secrets/db_password.txt
echo "your_db_root_password" > secrets/db_root_password.txt
echo "your_wp_user_password" > secrets/credentials.txt
```

### 3. Create the .env file
```bash
nano srcs/.env
```

Fill in:
```
DOMAIN_NAME=haiqbal.42.fr
MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
MYSQL_PASSWORD_FILE=/run/secrets/db_password
MYSQL_ROOT_PASSWORD_FILE=/run/secrets/db_root_password
WP_ADMIN_USER=haiqbal_admin
WP_ADMIN_PASSWORD_FILE=/run/secrets/db_password
WP_ADMIN_EMAIL=haiqbal@student.42abudhabi.ae
WP_USER=haiqbal
WP_USER_EMAIL=haiqbal2@student.42abudhabi.ae
WP_USER_PASSWORD_FILE=/run/secrets/credentials
```

### 4. Add domain to /etc/hosts
```bash
echo "192.168.56.10 haiqbal.42.fr" >> /etc/hosts
```

### 5. Generate SSL certificate
```bash
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout srcs/requirements/nginx/conf/haiqbal.42.fr.key \
    -out srcs/requirements/nginx/conf/haiqbal.42.fr.crt \
    -subj "/C=AE/ST=AbuDhabi/L=AbuDhabi/O=42/OU=42/CN=haiqbal.42.fr"
```

### 6. Build and launch
```bash
make
```

## Managing containers

| Command | Description |
|---------|-------------|
| `make` | Build and start all containers |
| `make down` | Stop all containers |
| `make re` | Restart all containers |
| `make clean` | Stop and remove containers and images |
| `make fclean` | Full cleanup including data volumes |

## Useful Docker commands

```bash
# View running containers
docker ps

# View logs
docker logs -f nginx
docker logs -f wordpress
docker logs -f mariadb

# Enter a container shell
docker exec -it nginx bash
docker exec -it wordpress bash
docker exec -it mariadb bash

# View volumes
docker volume ls

# View networks
docker network ls
```

## Data persistence

All persistent data is stored in:
- `/home/haiqbal/data/mariadb/` — MariaDB database files
- `/home/haiqbal/data/wordpress/` — WordPress site files

These are Docker named volumes configured with a local driver pointing to those paths. Data persists across container restarts but is wiped with `make fclean`.

## Project structure

```
inception/
├── Makefile
├── .gitignore
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
├── secrets/              ← not in Git
│   ├── db_password.txt
│   ├── db_root_password.txt
│   └── credentials.txt
└── srcs/
    ├── .env              ← not in Git
    ├── docker-compose.yml
    └── requirements/
        ├── nginx/
        │   ├── Dockerfile
        │   ├── conf/
        │   │   ├── nginx.conf
        │   │   ├── haiqbal.42.fr.crt   ← not in Git
        │   │   └── haiqbal.42.fr.key   ← not in Git
        │   └── tools/
        ├── wordpress/
        │   ├── Dockerfile
        │   ├── conf/www.conf
        │   └── tools/setup.sh
        └── mariadb/
            ├── Dockerfile
            ├── conf/50-server.cnf
            └── tools/init.sh
```
