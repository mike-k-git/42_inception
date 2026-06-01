#!/bin/sh

set -e

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld
chown -R mysql:mysql /var/lib/mysql

if [ ! -d "/var/lib/mysql/mysql" ]; then

  mariadb-install-db --user=mysql --datadir=/var/lib/mysql

  mariadbd --user=mysql --datadir=/var/lib/mysql --skip-networking &
  pid="$!"

  until mariadb-admin ping --silent; do
    sleep 1
  done

  MARIADB_ROOT_PASSWORD="$(cat "${MARIADB_ROOT_PASSWORD_FILE:?Missing MARIADB_ROOT_PASSWORD_FILE}")"
  MARIADB_USER_PASSWORD="$(cat "${MARIADB_USER_PASSWORD_FILE:?Missing MARIADB_USER_PASSWORD_FILE}")"
  MARIADB_USER_NAME="$(cat "${MARIADB_USER_NAME_FILE:?Missing MARIADB_USER_NAME_FILE}")"
  ADMINER_USER_PASSWORD="$(cat "${ADMINER_USER_PASSWORD_FILE:?Missing ADMINER_USER_PASSWORD_FILE}")"
  ADMINER_USER_NAME="$(cat "${ADMINER_USER_NAME_FILE:?Missing ADMINER_USER_NAME_FILE}")"

  mariadb -u root <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MARIADB_ROOT_PASSWORD}';
DELETE FROM mysql.user WHERE User='';
DROP DATABASE test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';
CREATE DATABASE IF NOT EXISTS \`${DATABASE:?Missing DATABASE}\`;
CREATE USER IF NOT EXISTS '${MARIADB_USER_NAME:?Missing MARIADB_USER_NAME}'@'${WORDPRESS_IP:?Missing WORDPRESS_IP}' IDENTIFIED BY '${MARIADB_USER_PASSWORD:?Missing MARIADB_USER_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DATABASE:?Missing DATABASE}\`.* TO '${MARIADB_USER_NAME:?Missing MARIADB_USER_NAME}'@'${WORDPRESS_IP:?Missing WORDPRESS_IP}';
FLUSH PRIVILEGES;
EOF

  mariadb -u root -p"${MARIADB_ROOT_PASSWORD}" <<EOF
CREATE USER IF NOT EXISTS '${ADMINER_USER_NAME:?Missing ADMINER_USER_NAME}'@'${ADMINER_IP:?Missing ADMINER_IP}' IDENTIFIED BY '${ADMINER_USER_PASSWORD:?Missing ADMINER_USER_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DATABASE:?Missing DATABASE}\`.* TO '${ADMINER_USER_NAME:?Missing ADMINER_USER_NAME}'@'${ADMINER_IP:?Missing ADMINER_IP}';
FLUSH PRIVILEGES;
EOF

  kill $pid
  wait $pid || true
fi

exec mariadbd --user=mysql --datadir=/var/lib/mysql --bind-address="${MARIADB_IP}" --console --port="${MARIADB_PORT}"
