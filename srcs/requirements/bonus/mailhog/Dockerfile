# syntax=docker/dockerfile:1
FROM alpine:3.22
RUN apk add --no-cache ca-certificates curl git

RUN curl -LO https://go.dev/dl/go1.26.1.linux-amd64.tar.gz \
	&& tar -C /usr/local -xzf go1.26.1.linux-amd64.tar.gz \
	&& rm go1.26.1.linux-amd64.tar.gz
ENV PATH="/usr/local/go/bin:${PATH}"
RUN mkdir -p /root/go/bin && export GOPATH=/root/go \
	&& go install github.com/mailhog/MailHog@latest
WORKDIR /home/mailhog
EXPOSE 1025 8025
ENTRYPOINT [ "/root/go/bin/MailHog" ]
