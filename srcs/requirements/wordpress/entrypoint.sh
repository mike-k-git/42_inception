#!/bin/sh

set -e

if ! wp core is-installed; then
  php -d memory_limit=512M "$(which wp)" core download

  MARIADB_USER_NAME="$(cat "${MARIADB_USER_NAME_FILE:?Missing MARIADB_USER_NAME_FILE}")"
  MARIADB_USER_PASSWORD="$(cat "${MARIADB_USER_PASSWORD_FILE:?Missing MARIADB_USER_PASSWORD_FILE}")"
  WORDPRESS_ADMIN_PASSWORD="$(cat "${WORDPRESS_ADMIN_PASSWORD_FILE:?Missing WORDPRESS_ADMIN_PASSWORD_FILE}")"
  WORDPRESS_ADMIN_NAME="$(cat "${WORDPRESS_ADMIN_NAME_FILE:?Missing WORDPRESS_ADMIN_NAME_FILE}")"
  WORDPRESS_ADMIN_EMAIL="$(cat "${WORDPRESS_ADMIN_EMAIL_FILE:?Missing WORDPRESS_ADMIN_EMAIL_FILE}")"
  WORDPRESS_USER_PASSWORD="$(cat "${WORDPRESS_USER_PASSWORD_FILE:?Missing WORDPRESS_USER_PASSWORD_FILE}")"
  WORDPRESS_USER_NAME="$(cat "${WORDPRESS_USER_NAME_FILE:?Missing WORDPRESS_USER_NAME_FILE}")"
  WORDPRESS_USER_EMAIL="$(cat "${WORDPRESS_USER_EMAIL_FILE:?Missing WORDPRESS_USER_EMAIL_FILE}")"
  REDIS_PASSWORD="$(cat "${REDIS_PASSWORD_FILE:?Missing REDIS_PASSWORD_FILE}")"

  wp config create --dbname="${DATABASE:?Missing DATABASE}" \
    --dbuser="${MARIADB_USER_NAME:?Missing MARIADB_USER_NAME}" \
    --dbpass="${MARIADB_USER_PASSWORD:?Missing MARIADB_USER_PASSWORD}" \
    --dbhost="mariadb:${MARIADB_PORT:?Missing MARIADB_PORT}"

  wp core install --url="${DOMAIN}" \
    --title="${PROJECT}" \
    --admin_user="${WORDPRESS_ADMIN_NAME}" \
    --admin_password="${WORDPRESS_ADMIN_PASSWORD}" \
    --admin_email="${WORDPRESS_ADMIN_EMAIL}" \
    --skip-email

  wp user create "${WORDPRESS_USER_NAME}" "${WORDPRESS_USER_EMAIL}" \
    --user_pass="${WORDPRESS_USER_PASSWORD}"

  wp option update home "https://${DOMAIN}"
  wp option update siteurl "https://${DOMAIN}"

  wp plugin install redis-cache --activate
  wp config set WP_REDIS_HOST "${REDIS_IP}"
  wp config set WP_REDIS_PORT "6379"
  wp config set WP_REDIS_PREFIX "mkugan-42-fr"
  wp config set WP_REDIS_DATABASE "0"
  wp config set WP_REDIS_TIMEOUT "1"
  wp config set WP_REDIS_READ_TIMEOUT "1"
  wp config set WP_REDIS_PASSWORD "${REDIS_PASSWORD}"
  wp redis enable

  mkdir -p /var/www/html/wordpress/wp-content/mu-plugins
  cat <<EOF >>/var/www/html/wordpress/wp-content/mu-plugins/smtp.php
<?php
add_action('phpmailer_init', function(\$phpmailer) {
\$phpmailer->isSMTP();
\$phpmailer->Host = 'mailhog';
\$phpmailer->Port = 1025;
\$phpmailer->SMTPAuth = false;
\$phpmailer->SMTPSecure = false;
});
EOF

fi

exec /usr/sbin/php-fpm83 -F
