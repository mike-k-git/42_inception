# syntax=docker/dockerfile:1
FROM alpine:3.22
ARG DOMAIN
ARG WORDPRESS_IP
ARG WORDPRESS_PORT
ARG NGINX_CONTAINER_PORT
RUN apk add --no-cache nginx openssl
COPY <<EOF /etc/nginx/http.d/default.conf
server {
	listen ${NGINX_CONTAINER_PORT} ssl;
	server_name www.${DOMAIN} ${DOMAIN};

	ssl_certificate /etc/nginx/ssl/${DOMAIN}.crt;
	ssl_certificate_key /etc/nginx/ssl/${DOMAIN}.key;

	ssl_protocols TLSv1.2 TLSv1.3;
	ssl_ciphers HIGH:!aNULL:!MD5;

	root /var/www/html/wordpress;
	index index.php index.html;

	location / {
		try_files \$uri \$uri/ /index.php?\$args;
	}

	location ~ \.php {
		include fastcgi_params;

		fastcgi_pass ${WORDPRESS_IP}:${WORDPRESS_PORT};
		fastcgi_index index.php;

		fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
	}
}
EOF
RUN mkdir -p /etc/nginx/ssl \
	&& openssl req -x509 -nodes -days 365 \
	-newkey rsa:2048 \
	-keyout /etc/nginx/ssl/${DOMAIN}.key \
	-out /etc/nginx/ssl/${DOMAIN}.crt \
	-subj "/C=DE/ST=Berlin/L=Berlin/O=42/OU=student/CN=${DOMAIN}"
CMD [ "nginx", "-g", "daemon off;"]
