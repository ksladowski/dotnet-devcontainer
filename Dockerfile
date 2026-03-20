FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DEBIAN_FRONTEND=noninteractive
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1
ENV ASPIRE_ALLOW_UNSECURED_TRANSPORT=true
ENV DOTNET_ASPIRE_CONTAINER_RUNTIME=podman
ENV PATH="${PATH}:/opt/nvim-linux-x86_64/bin:/home/${USERNAME}/.dotnet/tools"

USER root

# Dependencies
RUN apt-get update && apt-get install -y \
    curl git wget unzip build-essential \
    ninja-build gettext cmake pkg-config \
    python3 python3-pip nodejs npm \
    ripgrep fd-find fzf jq bat eza \
    software-properties-common sudo \
    redis-tools postgresql-client \
    tree-sitter-cli inotify-tools \
    podman \
    && rm -rf /var/lib/apt/lists/*

# Install neovim binaries (more up to date than what's in repo)
RUN curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz \
    && rm -rf /opt/nvim-linux-x86_64 \
    && tar -C /opt -xzf nvim-linux-x86_64.tar.gz \
    && rm nvim-linux-x86_64.tar.gz \
    && ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim

# Verify installation
RUN nvim --version | head -n1

# Install .NET
RUN wget https://packages.microsoft.com/config/ubuntu/24.04/packages-microsoft-prod.deb -O packages-microsoft-prod.deb \
    && dpkg -i packages-microsoft-prod.deb \
    && rm packages-microsoft-prod.deb \
    && apt-get update \
    && apt-get install -y dotnet-sdk-10.0 \
    && rm -rf /var/lib/apt/lists/*

RUN echo "ubuntu ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/ubuntu \
    && chmod 0440 /etc/sudoers.d/ubuntu \
    && mkdir -p /home/ubuntu/.dotnet/tools \
    && chown -R ubuntu:ubuntu /home/ubuntu

RUN mkdir -p /home/ubuntu/.config /home/ubuntu/src \
    && mkdir -p /home/ubuntu/.local/share/nvim \
    && mkdir -p /home/ubuntu/.local/share/containers \
    && mkdir -p /run/user/1000/podman \
    && chown -R ubuntu:ubuntu /home/ubuntu \
    && chown -R ubuntu:ubuntu /run/user/1000

# Switch to non-root user
USER ubuntu

ENV HOME=/home/ubuntu
ENV PATH="${PATH}:${HOME}/.dotnet/tools:/usr/local/bin"

# Set working directory
WORKDIR "${HOME}/src"

COPY --chown=1000:1000 entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["/bin/bash"]
