# syntax=docker/dockerfile:1
FROM alpine:3.22
RUN apk add --no-cache php \
	php-mysqli \
	php-session \
	wget
WORKDIR /var/www/html
RUN wget https://www.adminer.org/latest.php -O index.php
CMD [ "php83", "-S", "0.0.0.0:8080", "-t", "/var/www/html"]
