#!/usr/bin/env bash
# Installs ansible plus the collections local.yml uses, on either an
# apt-based distro (Ubuntu) or a pacman-based one (Arch, Omarchy).
set -euo pipefail

if command -v pacman >/dev/null 2>&1; then
    # Arch's ansible package pulls in ansible-core plus the bundled collections,
    # so community.general and ansible.posix arrive with it.
    sudo pacman -Syu --needed --noconfirm ansible git base-devel
elif command -v apt-get >/dev/null 2>&1; then
    sudo apt install software-properties-common -y
    sudo apt-add-repository --yes --update ppa:ansible/ansible
    sudo apt install ansible -y
else
    echo "No supported package manager found (looked for pacman and apt-get)." >&2
    exit 1
fi
