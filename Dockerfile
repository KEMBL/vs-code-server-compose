FROM node:20.18.1-bullseye-slim

ENV DEBIAN_FRONTEND=noninteractive
ARG USERNAME=node

# Core packages
RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-server sudo tzdata curl ca-certificates mc \
    apt-transport-https ca-certificates curl gnupg lsb-release \
    && rm -rf /var/lib/apt/lists/*

# Install Docker
RUN curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/debian $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null \
    && apt-get update \
    && apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin \
    && rm -rf /var/lib/apt/lists/* \
    && systemctl disable docker  # Disable auto-start in container

RUN mkdir -p /var/run/sshd

# Ensure the existing "node" user is ready for SSH + sudo
RUN usermod -s /bin/bash ${USERNAME} \
    && usermod -aG sudo ${USERNAME} \
    && usermod -aG docker ${USERNAME} \
    && echo "%sudo ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/00-nopasswd

# sshd config: allow password auth for our user, disable root login
RUN sed -i 's/^#\?PasswordAuthentication .*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?PermitRootLogin .*/PermitRootLogin no/' /etc/ssh/sshd_config \
    && echo "AllowUsers ${USERNAME}" >> /etc/ssh/sshd_config \
    && cp -r /etc/ssh /etc/ssh.default

# VS Code CLI (for Remote Tunnels)
RUN curl -L 'https://code.visualstudio.com/sha/download?build=stable&os=cli-alpine-x64' -o /tmp/vscode_cli.tar.gz \
    && mkdir -p /opt/vscode-cli \
    && tar -xf /tmp/vscode_cli.tar.gz -C /opt/vscode-cli \
    && ln -sf /opt/vscode-cli/code /usr/local/bin/code \
    && rm -f /tmp/vscode_cli.tar.gz

# Helper scripts
COPY start.sh /usr/local/bin/start.sh
RUN chmod +x /usr/local/bin/*.sh

EXPOSE 22
CMD ["/usr/local/bin/start.sh"]