#!/bin/sh

set -e

REDIS_PASSWORD="$(cat "${REDIS_PASSWORD_FILE:?Missing MARIADB_ROOT_PASSWORD_FILE}")"

sed -i "s~^# requirepass foobared~requirepass ${REDIS_PASSWORD}~" /home/nobody/redis/redis.conf
sed -i "s~^bind 127.0.0.1~bind 0.0.0.0~" /home/nobody/redis/redis.conf
sed -i "s~^logfile .*~logfile \"\"~" /home/nobody/redis/redis.conf
sed -i "s~^unixsocket .*~unixsocket \"\"~" /home/nobody/redis/redis.conf

exec redis-server /home/nobody/redis/redis.conf
