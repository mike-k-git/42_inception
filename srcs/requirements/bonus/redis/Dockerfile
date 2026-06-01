# syntax=docker/dockerfile:1
FROM alpine:3.22
RUN apk add --no-cache redis
RUN addgroup -g 1000 www-ftp \
    && addgroup nobody www-ftp
RUN mkdir -p /home/nobody/redis \
	&& chown -R nobody:www-ftp /home/nobody/redis \
	&& cp /etc/redis.conf /home/nobody/redis/redis.conf \
	&& chown -R nobody:www-ftp /var/lib/redis
COPY --chown=nobody:nobody --chmod=755 entrypoint.sh /
USER nobody
ENTRYPOINT [ "/entrypoint.sh" ]
