FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

# Install build dependencies and tools
RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get -y install --no-install-recommends \
        curl git wget unzip zip build-essential \
        ninja-build gettext cmake pkg-config \
        autoconf automake libtool libtool-bin \
        python3 python3-pip nodejs npm \
        ripgrep fd-find fzf jq bat eza \
        apt-transport-https ca-certificates gnupg \
        lsb-release software-properties-common \
        redis-tools postgresql-client \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Build Neovim from source (stable branch)
RUN git clone https://github.com/neovim/neovim.git /tmp/neovim \
    && cd /tmp/neovim \
    && git checkout stable \
    && make CMAKE_BUILD_TYPE=Release CMAKE_INSTALL_PREFIX=/usr/local \
    && make install \
    && rm -rf /tmp/neovim

# Ensure directories exist
RUN mkdir -p /home/vscode/.config /home/vscode/.local/share /home/vscode/src \
    && chown -R vscode:vscode /home/vscode

# Add dotnet tools to PATH
ENV PATH="${PATH}:/home/vscode/.dotnet/tools:/usr/local/bin"

# Set working directory
WORKDIR /home/vscode
