#!/bin/bash

set -euo pipefail

echo "Updating Ubuntu packages..."
sudo apt update

echo "Installing Docker..."
sudo apt install -y docker.io

echo "Enabling and starting Docker..."
sudo systemctl enable --now docker

user_name="$(id -un)"
sudo usermod -aG docker "$user_name"

echo "Verifying Docker..."
docker --version
sg docker -c 'docker ps'

echo "Docker installation completed."
echo "Log out and back in for docker group access in new sessions."
