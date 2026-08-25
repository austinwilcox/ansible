#!/usr/bin/env bash
# Build a test image and run the playbook inside it. With no arguments this runs
# everything a container can satisfy; the tags it cannot are listed in
# CONTAINER_SKIP_TAGS in the Containerfile for that distro.
#
#   ./container-build.sh                        # Ubuntu, everything
#   ./container-build.sh --tags rust,node       # Ubuntu, scoped
#   DISTRO=arch ./container-build.sh            # Arch, everything
#   DISTRO=arch ./container-build.sh --tags packages
set -euo pipefail

DISTRO="${DISTRO:-ubuntu}"

case "$DISTRO" in
    ubuntu) containerfile=Containerfile ;;
    arch) containerfile=Containerfile.arch ;;
    *)
        echo "Unknown DISTRO '$DISTRO' (expected ubuntu or arch)." >&2
        exit 1
        ;;
esac

image="new-computer-$DISTRO"

podman build -f "$containerfile" -t "$image" .

if [ "$#" -eq 0 ]; then
    exec podman run --rm -it "$image"
fi

exec podman run --rm -it "$image" sh -c \
    'ansible-playbook local.yml --skip-tags "$CONTAINER_SKIP_TAGS" "$@"' _ "$@"
