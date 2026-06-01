# syntax=docker/dockerfile:1
FROM alpine:3.22

ARG FTP_USER
ARG FTP_PASS
ARG GROUP_NAME
ARG GROUP_ID

RUN apk add --no-cache vsftpd

RUN addgroup -g ${GROUP_ID} ${GROUP_NAME} \
	&& adduser -D -G ${GROUP_NAME} ${FTP_USER} \
	&& echo "${FTP_USER}:${FTP_PASS}" | chpasswd \
	&& mkdir -p /home/ftp /var/run/vsftpd/empty \
	&& chown -R ${FTP_USER}:${GROUP_NAME} /home/ftp \
	&& chmod -R 775 /home/ftp \
	&& cat <<EOF >>/etc/vsftpd/vsftpd.conf
listen=YES
anonymous_enable=NO
local_enable=YES
write_enable=YES
chroot_local_user=YES
allow_writeable_chroot=YES
local_root=/home/ftp
pasv_enable=YES
pasv_min_port=21000
pasv_max_port=21010
pasv_address=0.0.0.0
check_shell=NO
log_ftp_protocol=YES
local_umask=002
seccomp_sandbox=no
EOF

CMD ["vsftpd", "/etc/vsftpd/vsftpd.conf"]
