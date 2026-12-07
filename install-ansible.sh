#!/usr/bin/env bash
# Installs ansible from the official PPA. Ubuntu only.
set -euo pipefail

if ! grep -qx 'ID=ubuntu' /etc/os-release 2>/dev/null; then
    echo "This script only supports Ubuntu." >&2
    exit 1
fi

sudo apt install software-properties-common -y
sudo apt-add-repository --yes --update ppa:ansible/ansible
sudo apt install ansible -y
