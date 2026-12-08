#!/bin/sh
set -eu

: "${MYSQL_DATABASE:?MYSQL_DATABASE is required}"
: "${MYSQL_USER:?MYSQL_USER is required}"
: "${MYSQL_PASSWORD:?MYSQL_PASSWORD is required}"
: "${MYSQL_ROOT_PASSWORD:?MYSQL_ROOT_PASSWORD is required}"

case "${MYSQL_DATABASE}${MYSQL_USER}" in
    *[!A-Za-z0-9_]*)
        echo "MYSQL_DATABASE and MYSQL_USER may contain only letters, digits, and underscores." >&2
        exit 1
        ;;
esac

for secret in "$MYSQL_PASSWORD" "$MYSQL_ROOT_PASSWORD"; do
    case "$secret" in
        *[!A-Fa-f0-9]*|"")
            echo "Database passwords must be non-empty hexadecimal strings." >&2
            exit 1
            ;;
    esac
done

DATADIR=/var/lib/mysql
SOCKET=/run/mysqld/mysqld.sock
fresh_install=0
mkdir -p /run/mysqld "$DATADIR"
chown -R mysql:mysql /run/mysqld "$DATADIR"

if [ ! -d "$DATADIR/mysql" ]; then
    mariadb-install-db --user=mysql --datadir="$DATADIR" --skip-test-db
    fresh_install=1
fi

mariadbd --user=mysql --skip-networking --socket="$SOCKET" \
    --pid-file=/run/mysqld/bootstrap.pid &
bootstrap_pid=$!

attempt=0
until mariadb-admin --socket="$SOCKET" ping --silent >/dev/null 2>&1; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 30 ]; then
        echo "MariaDB bootstrap server did not become ready." >&2
        kill "$bootstrap_pid" 2>/dev/null || true
        exit 1
    fi
    sleep 1
done

if [ "$fresh_install" -eq 1 ]; then
    mariadb --protocol=socket --socket="$SOCKET" -uroot <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
SQL
else
    mariadb --protocol=socket --socket="$SOCKET" -uroot \
        --password="$MYSQL_ROOT_PASSWORD" <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
SQL
fi

mariadb-admin --protocol=socket --socket="$SOCKET" -uroot \
    --password="$MYSQL_ROOT_PASSWORD" shutdown
wait "$bootstrap_pid"

exec mariadbd --user=mysql --console
