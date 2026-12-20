FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive

# Upstream VS Code version, e.g. 1.100.0; empty installs the latest from the apt repo
ARG VSCODE_VERSION=

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl gnupg \
        git vim htop tmux sudo less openssh-client unzip zip jq build-essential locales \
    && install -d -m 0755 /etc/apt/keyrings \
    # Microsoft key + VS Code apt source
    && curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor -o /etc/apt/keyrings/packages.microsoft.gpg \
    && printf 'Types: deb\nURIs: https://packages.microsoft.com/repos/code\nSuites: stable\nComponents: main\nArchitectures: amd64,arm64,armhf\nSigned-By: /etc/apt/keyrings/packages.microsoft.gpg\n' > /etc/apt/sources.list.d/vscode.sources \
    # mise apt source
    && curl -fsSL https://mise.jdx.dev/gpg-key.pub | gpg --dearmor -o /etc/apt/keyrings/mise-archive-keyring.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/mise-archive-keyring.gpg arch=$(dpkg --print-architecture)] https://mise.jdx.dev/deb stable main" > /etc/apt/sources.list.d/mise.list \
    && apt-get update && apt-get install -y --no-install-recommends "code${VSCODE_VERSION:+=${VSCODE_VERSION}-*}" mise \
    && rm -rf /var/lib/apt/lists/* \
    && locale-gen en_US.UTF-8

ENV LANG=en_US.UTF-8 \
    MISE_DATA_DIR=/home/ubuntu/.local/share/mise \
    MISE_CONFIG_DIR=/home/ubuntu/.config/mise \
    MISE_CACHE_DIR=/home/ubuntu/.cache/mise \
    PATH=/home/ubuntu/.local/share/mise/shims:$PATH \
    VSCODE_HOST=0.0.0.0 \
    VSCODE_PORT=8000

# The ubuntu:26.04 image ships a non-root "ubuntu" user (uid 1000)
RUN echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ubuntu \
    && chmod 0440 /etc/sudoers.d/ubuntu \
    && echo 'eval "$(mise activate bash)"' >> /home/ubuntu/.bashrc \
    && mkdir -p /home/ubuntu/.local/share/mise /home/ubuntu/.config/mise /home/ubuntu/workspace \
    && chown -R ubuntu:ubuntu /home/ubuntu

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

USER ubuntu
WORKDIR /home/ubuntu/workspace
EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["serve"]
