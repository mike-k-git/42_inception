# syntax=docker/dockerfile:1
FROM alpine:3.22
RUN apk add --no-cache mariadb mariadb-client
RUN sed -i '/^skip-networking/d' /etc/my.cnf.d/mariadb-server.cnf
COPY --chmod=755 entrypoint.sh /
ENTRYPOINT [ "/entrypoint.sh" ]
