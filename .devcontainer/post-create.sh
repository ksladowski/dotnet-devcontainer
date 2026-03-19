#!/bin/bash
set -e

echo "Cloning neovim config"

NVIM_REPO="${NVIM_CONFIG_REPO:-}"
NVIM_BRANCH="${NVIM_CONFIG_BRANCH:-main}"

if [ -z "$NVIM_REPO" ]; then
    echo "NVIM_CONFIG_REPO not set. Skipping repo clone"
    mkdir -p /home/vscode/.config/nvim
else
    git clone --depth 1 --branch "$NVIM_BRANCH" "$NVIM_REPO" /home/vscode/.config/nvim || {
        echo "Failed to clone nvim config"
        exit 1
    }

    echo "Neovim config cloned successfully"
fi

echo "Installing .NET global tools..."
dotnet tool install --global dotnet-ef
dotnet tool install --global EasyDotnet
dotnet tool install --global csharpier
dotnet tool install --global dotnet-outdated-tool
dotnet tool install --global dotnet-reportgenerator-globaltool
dotnet tool install --global Aspire.Hosting

# Not sure if I need to do this again. Does the script run as root or as 1000?
chown -R vscode:vscode /home/vscode/.config
chown -R vscode:vscode /home/vscode/.local
chown -R vscode:vscode /home/vscode/.dotnet 2>/dev/null || true

mkdir -p /home/vscode/src
chown -R vscode:vscode /home/vscode/src
