#!/bin/bash

set -euo pipefail

if [[ "$EUID" -eq 0 ]]; then
    echo "Run this script as a regular user with sudo privileges." >&2
    exit 1
fi

architecture="$(dpkg --print-architecture)"
case "$architecture" in
    amd64) binary_architecture="amd64" ;;
    arm64) binary_architecture="arm64" ;;
    *)
        echo "Unsupported architecture: $architecture" >&2
        exit 1
        ;;
esac

echo "Updating Ubuntu packages and installing Docker..."
sudo apt update
sudo apt install -y ca-certificates curl docker.io
sudo systemctl enable --now docker
sudo usermod -aG docker "$(id -un)"

temporary_directory="$(mktemp -d)"
trap 'rm -rf "$temporary_directory"' EXIT

echo "Installing kubectl..."
kubectl_version="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
curl -fsSLo "$temporary_directory/kubectl" \
    "https://dl.k8s.io/release/${kubectl_version}/bin/linux/${binary_architecture}/kubectl"
sudo install -m 0755 "$temporary_directory/kubectl" /usr/local/bin/kubectl

echo "Installing Minikube..."
curl -fsSLo "$temporary_directory/minikube" \
    "https://storage.googleapis.com/minikube/releases/latest/minikube-linux-${binary_architecture}"
sudo install -m 0755 "$temporary_directory/minikube" /usr/local/bin/minikube

echo "Starting a three-node Minikube cluster..."
sg docker -c 'minikube start --driver=docker --nodes=3'

echo "Verifying the cluster..."
kubectl get nodes

echo "Minikube cluster setup completed."
