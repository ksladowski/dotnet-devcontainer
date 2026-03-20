#!/bin/bash
set -e

echo "Cloning neovim config"

NVIM_REPO="${NVIM_CONFIG_REPO:-}"
NVIM_BRANCH="${NVIM_CONFIG_BRANCH:-main}"

if [ -z "$NVIM_REPO" ]; then
    echo "NVIM_CONFIG_REPO not set. Skipping repo clone"
    mkdir -p /home/ubuntu/.config/nvim
else
    if [ ! -d "/home/ubuntu/.config/nvim/.git" ]; then
        # Clone if not exists
        git clone "$NVIM_REPO" "/home/ubuntu/.config/nvim"
    else
        cd /home/ubuntu/.config/nvim || exit

    # git diff --quiet HEAD exits 1 if any uncommitted changes exist
    # (includes both unstaged and staged changes)
        if git diff --quiet HEAD; then
        # Working tree is clean, safe to pull
            git pull
        else
        # Unstaged or staged changes exist - do nothing
            echo "Local changes detected, skipping update"
        fi
    echo "Neovim config cloned successfully"
    fi
fi

echo "Installing .NET global tools..."

dotnet workload install wasm-tools

dotnet tool install --global dotnet-ef
dotnet tool install --global EasyDotnet
dotnet tool install --global csharpier
dotnet tool install --global dotnet-outdated-tool
dotnet tool install --global dotnet-reportgenerator-globaltool
dotnet tool install --global Microsoft.OpenApi.Kiota

# Not sure if I need to do this again. Does the script run as root or as 1000?
chown -R ubuntu:ubuntu /home/ubuntu/.config
chown -R ubuntu:ubuntu /home/ubuntu/.local
chown -R ubuntu:ubuntu /home/ubuntu/.dotnet 2>/dev/null || true

mkdir -p /home/ubuntu/src
chown -R ubuntu:ubuntu /home/ubuntu/src

export SSL_CERT_DIR="$HOME/.aspnet/dev-certs/trust:/usr/lib/ssl/certs"

dotnet dev-certs https --trust

exec "$@"
