FROM alpine:3.20

# Install openssh + wstunnel (SSH over WebSocket for port-restricted networks)
RUN apk add --no-cache openssh-server bash curl \
 && ssh-keygen -A \
 && mkdir -p /run/sshd \
 && adduser -D -s /bin/bash relay \
 && passwd -d relay \
 && echo "relay:!" | chpasswd

# Install wstunnel
RUN ARCH=$(uname -m) && \
    case "$ARCH" in \
      x86_64) WS_ARCH="x86_64-unknown-linux-musl" ;; \
      aarch64) WS_ARCH="aarch64-unknown-linux-musl" ;; \
    esac && \
    curl -fsSL "https://github.com/erebe/wstunnel/releases/latest/download/wstunnel_${WS_ARCH}" -o /usr/local/bin/wstunnel && \
    chmod +x /usr/local/bin/wstunnel

COPY sshd_config /etc/ssh/sshd_config

RUN mkdir -p /home/relay/.ssh && chmod 700 /home/relay/.ssh \
 && chown -R relay:relay /home/relay/.ssh

# Port 8080: wstunnel WebSocket server (exposed via Railway HTTP proxy on 443)
EXPOSE 8080

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]
