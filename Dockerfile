FROM alpine:3.20

RUN apk add --no-cache openssh-server bash curl tar \
 && ssh-keygen -A \
 && mkdir -p /run/sshd \
 && adduser -D -s /bin/bash relay \
 && passwd -d relay \
 && echo "relay:!" | chpasswd

# Install wstunnel (SSH over WebSocket for port-restricted networks)
RUN ARCH=$(uname -m) && \
    case "$ARCH" in \
      x86_64) WS_ARCH="amd64" ;; \
      aarch64) WS_ARCH="arm64" ;; \
    esac && \
    curl -fsSL "https://github.com/erebe/wstunnel/releases/download/v11.1.0/wstunnel_11.1.0_linux_${WS_ARCH}.tar.gz" | \
    tar -xz -C /usr/local/bin wstunnel && \
    chmod +x /usr/local/bin/wstunnel

COPY sshd_config /etc/ssh/sshd_config

RUN mkdir -p /home/relay/.ssh && chmod 700 /home/relay/.ssh \
 && chown -R relay:relay /home/relay/.ssh

EXPOSE 8080

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]
