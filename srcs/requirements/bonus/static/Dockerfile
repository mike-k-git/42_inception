# syntax=docker/dockerfile:1
FROM alpine:3.22
RUN apk add --no-cache busybox-extras
WORKDIR /var/www/html
COPY ./index.html /var/www/html/index.html
CMD [ "httpd", "-f", "-p", "8081" ]
