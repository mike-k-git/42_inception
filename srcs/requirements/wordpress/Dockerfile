# syntax=docker/dockerfile:1
FROM alpine:3.22

ARG WORDPRESS_PORT
ARG WP_USER
ARG WP_PASS
ARG GROUP_NAME
ARG GROUP_ID

RUN apk add --no-cache \
    curl               \
    php                \
    php-fpm            \
	  php-gd             \
	  php-iconv          \
    php-phar           \
	  php-openssl        \
	  php-mbstring       \
	  php-mysqli         \
	  php-tokenizer

RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

RUN sed -i "s/^listen = 127.0.0.1:9000/listen = 0.0.0.0:${WORDPRESS_PORT}/" /etc/php83/php-fpm.d/www.conf

WORKDIR /var/www/html/wordpress

RUN addgroup -g ${GROUP_ID} ${GROUP_NAME}                      \
	&& adduser -D -G ${GROUP_NAME} ${WP_USER}                    \
	&& echo "${WP_USER}:${WP_PASS}" | chpasswd                   \
	&& mkdir -p /var/log/php83                                   \
	&& chown -R ${WP_USER}:${GROUP_NAME} /var/log/php83          \
	&& chown -R ${WP_USER}:${GROUP_NAME} /var/www/html/wordpress \
	&& chmod -R 775 /var/www/html/wordpress

COPY --chown=${WP_USER}:${GROUP_NAME} --chmod=755 entrypoint.sh /

USER ${WP_USER}
ENV HOME=/var/www/html/wordpress

ENTRYPOINT [ "/entrypoint.sh" ]
