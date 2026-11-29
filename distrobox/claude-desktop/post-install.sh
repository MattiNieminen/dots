#!/usr/bin/env bash
set -euo pipefail

echo "Apt repositories need updating before anything else"
sudo apt update

echo "Running installation commands for Git..."
sudo apt install -y git

echo "Running installation commands for Claude Desktop..."
sudo apt install -y curl
sudo curl -fsSLo /usr/share/keyrings/claude-desktop-archive-keyring.asc https://downloads.claude.ai/claude-desktop/key.asc
echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] https://downloads.claude.ai/claude-desktop/apt/stable stable main" | sudo tee /etc/apt/sources.list.d/claude-desktop.list
sudo apt update
sudo apt install -y claude-desktop

echo "Exporting Claude Desktop from container to host..."
desktop_file="$(dpkg-query -L claude-desktop | awk '/^\/usr\/share\/applications\/[^/]+\.desktop$/ { print; exit }')"
if [[ ! -f "$desktop_file" ]]; then
    echo "Claude Desktop launcher was not found in the installed package." >&2
    exit 1
fi
distrobox-export --app "$desktop_file"
