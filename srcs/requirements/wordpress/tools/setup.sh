#!/bin/bash
set -euo pipefail

: "${MYSQL_DATABASE:?MYSQL_DATABASE must be set}"
: "${MYSQL_USER:?MYSQL_USER must be set}"
: "${DOMAIN_NAME:?DOMAIN_NAME must be set}"
: "${WP_ADMIN_USER:?WP_ADMIN_USER must be set}"
: "${WP_ADMIN_EMAIL:?WP_ADMIN_EMAIL must be set}"
: "${WP_USER:?WP_USER must be set}"
: "${WP_USER_EMAIL:?WP_USER_EMAIL must be set}"

if [[ "${WP_ADMIN_USER,,}" == *admin* ]]; then
    echo "WP_ADMIN_USER must not contain 'admin' or 'administrator'" >&2
    exit 1
fi

if [[ "$WP_ADMIN_USER" == "$WP_USER" ]]; then
    echo "WP_ADMIN_USER and WP_USER must be different accounts" >&2
    exit 1
fi

DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(cat /run/secrets/credentials)

cd /var/www/html

if [ ! -f /var/www/html/wp-config.php ]; then
    wp core download --allow-root
    wp config create --allow-root \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$DB_PASSWORD" \
        --dbhost=mariadb:3306
fi

for attempt in {1..30}; do
    if wp db check --allow-root; then
        break
    fi
    if [ "$attempt" -eq 30 ]; then
        echo "MariaDB did not become ready after 60 seconds" >&2
        exit 1
    fi
    sleep 2
done

if ! wp core is-installed --allow-root; then
    wp core install --allow-root \
        --url=https://${DOMAIN_NAME} \
        --title="Inception" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email
fi

if ! wp user get "$WP_USER" --field=ID --allow-root >/dev/null 2>&1; then
    wp user create --allow-root \
        "$WP_USER" "$WP_USER_EMAIL" \
        --user_pass="$WP_USER_PASSWORD" \
        --role=author
fi

chown -R www-data:www-data /var/www/html
exec php-fpm8.2 -F
