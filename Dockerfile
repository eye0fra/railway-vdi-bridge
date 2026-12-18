FROM alpine:3.20

RUN apk add --no-cache openssh-server bash \
 && ssh-keygen -A \
 && mkdir -p /run/sshd \
 && adduser -D -s /bin/bash relay \
 && passwd -d relay \
 && echo "relay:!" | chpasswd

COPY sshd_config /etc/ssh/sshd_config

# Authorized keys mounted or baked at build time
RUN mkdir -p /home/relay/.ssh && chmod 700 /home/relay/.ssh \
 && chown -R relay:relay /home/relay/.ssh

EXPOSE 2222

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]
