#!/usr/bin/env bash
# Build an Ubuntu test image and run the playbook inside it. With no arguments
# this runs everything a container can satisfy; the tags it cannot are listed in
# CONTAINER_SKIP_TAGS in the Containerfile.
#
#   ./container-build.sh                                 # 24.04, everything
#   ./container-build.sh --tags rust,node                # 24.04, scoped
#   UBUNTU_VERSION=26.04 ./container-build.sh            # 26.04, everything
#   UBUNTU_VERSION=26.04 ./container-build.sh --tags gh
set -euo pipefail

UBUNTU_VERSION="${UBUNTU_VERSION:-24.04}"

case "$UBUNTU_VERSION" in
    24.04 | 26.04) ;;
    *)
        echo "Unsupported UBUNTU_VERSION '$UBUNTU_VERSION' (expected 24.04 or 26.04)." >&2
        exit 1
        ;;
esac

image="new-computer-ubuntu-$UBUNTU_VERSION"

podman build -f Containerfile --build-arg UBUNTU_VERSION="$UBUNTU_VERSION" -t "$image" .

if [ "$#" -eq 0 ]; then
    exec podman run --rm -it "$image"
fi

exec podman run --rm -it "$image" sh -c \
    'ansible-playbook local.yml --skip-tags "$CONTAINER_SKIP_TAGS" "$@"' _ "$@"
