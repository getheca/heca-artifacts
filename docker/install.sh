#!/bin/sh
# Install the official Heca backend with Docker Compose.
set -eu

install_backend() {
    gpu_config=''
    if [ "$#" -gt 0 ]; then
        if [ "$#" -ne 1 ] || [ "$1" != "--gpu" ]; then
            echo "Usage: sh install.sh [--gpu]" >&2
            return 2
        fi
        gpu_config='    devices: ["nvidia.com/gpu=all"]'
    fi

    if ! docker compose version >/dev/null; then
        echo "Install Docker with the Compose v2 plugin, then run this command again." >&2
        return 1
    fi
    if [ -n "$gpu_config" ]; then
        if ! docker info --format '{{range .DiscoveredDevices}}{{println .ID}}{{end}}' | grep -Fxq 'nvidia.com/gpu=all'; then
            echo "Docker must list nvidia.com/gpu=all as a CDI device. Check the NVIDIA Container Toolkit on the Docker host." >&2
            return 1
        fi
    fi

    # Keep the same Compose project and home volume when run from another directory.
    docker compose --env-file /dev/null --project-name heca-backend -f - up -d --wait --wait-timeout 180 <<EOF
services:
  daemon:
    image: ghcr.io/getheca/heca-daemon:\${HECA_DAEMON_IMAGE_TAG:-nightly}
    pull_policy: missing
    restart: always
    environment:
      HECA_RELAY_ENABLED: "true"
      HECA_HOST_LABEL: "\${HECA_HOST_LABEL:-heca-backend}"
    ports:
      - target: 7878
        published: "\${HECA_PORT:-7878}"
        host_ip: 127.0.0.1
    volumes:
      - home:/home/heca
$gpu_config
volumes:
  home:
EOF
}

install_backend "$@"
