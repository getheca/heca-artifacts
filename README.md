# heca-artifacts

Public download mirror for [heca](https://heca.sh) release artifacts. Builds run
in the private `getheca/heca` repository; release CI uploads the resulting
assets here so they can be downloaded without authentication.

## Getting started

To use heca, first install it on the machine where your work lives. Most
users should install the [desktop app](#desktop-app); advanced users who
want to run heca on a server or without a GUI can use the
[Docker backend](#docker-backend) or the [headless CLI](#headless-cli).

Once a machine is running heca, it becomes a host you can control from the
[web app](#web-app).

## Desktop app

The recommended way to run heca on your own machine. Download the latest
desktop app:

macOS (Apple Silicon):

```text
https://releases.heca.sh/heca-latest-macos-aarch64.dmg
```

Linux (x86_64):

```text
https://releases.heca.sh/heca-latest-linux-x86_64.AppImage
```

## Headless CLI

For advanced users: run heca without a GUI, for example on a remote server.
Note that a headless host has no interface of its own — you still control it
from a GUI, either the [web app](#web-app) or a [desktop app](#desktop-app)
on another machine.

Each release ships the headless CLI bundle for Linux (x86_64, aarch64) and
macOS (arm64, x86_64): the `heca` command-line client plus its sibling
`heca-daemon` and `heca-mcp-server` binaries, with a sha256 checksum manifest.

Install the latest release:

```sh
curl -fsSL https://github.com/getheca/heca-artifacts/releases/latest/download/install-cli.sh | sh
```

The installer verifies checksums and installs into `~/.local/bin` by default.
Set `HECA_INSTALL_DIR` to change the destination, or `HECA_CLI_VERSION` to pin
a release tag. Stable per-platform URLs:

```text
https://github.com/getheca/heca-artifacts/releases/latest/download/heca-cli-linux-x86_64.tar.gz
https://github.com/getheca/heca-artifacts/releases/latest/download/heca-cli-linux-aarch64.tar.gz
https://github.com/getheca/heca-artifacts/releases/latest/download/heca-cli-macos-arm64.tar.gz
https://github.com/getheca/heca-artifacts/releases/latest/download/heca-cli-macos-x86_64.tar.gz
```

Versioned archives stay available under `releases/download/<tag>/`.

After installing, sign in to NyxID and start the daemon:

```sh
heca login
heca daemon start
```

## Docker backend

With Docker running and the Compose v2 plugin installed, run this on the host
where you want to keep your work. The installer starts the official
`ghcr.io/getheca/heca-daemon:nightly` image and waits for it to become healthy.

```sh
curl -fsSLo install-heca-docker.sh https://raw.githubusercontent.com/getheca/heca-artifacts/main/docker/install.sh && sh install-heca-docker.sh
```

For NVIDIA GPU passthrough on Linux, use the GPU install command. The Docker
host needs the NVIDIA Container Toolkit and Docker must list
`nvidia.com/gpu=all` under CDI devices in `docker info`.

```sh
curl -fsSLo install-heca-docker.sh https://raw.githubusercontent.com/getheca/heca-artifacts/main/docker/install.sh && sh install-heca-docker.sh --gpu
```

Sign in with NyxID to discover this host from the desktop or web app. The
backend enables Relay and listens locally on `127.0.0.1:7878`.

```sh
docker exec -it heca-backend-daemon-1 heca login
docker exec heca-backend-daemon-1 heca --json daemon status
```

Repeat the same install command to start a stopped backend or reuse the running
one. Adding or removing `--gpu` recreates the container and keeps its home
directory, projects and login in the `heca-backend_home` Docker volume. Docker
restarts the installed backend at boot when the Docker service starts.

Set `HECA_PORT` if port 7878 is in use, `HECA_HOST_LABEL` to name the host
in your account, or `HECA_DAEMON_IMAGE_TAG` to select a published tag.
Pass the same settings on subsequent runs, for example
`HECA_PORT=7881 HECA_HOST_LABEL=my-server sh install-heca-docker.sh --gpu`.

## Web app

[app.heca.sh](https://app.heca.sh) lets you remotely control your heca hosts
from the browser, signed in with NyxID. It is not a standalone way to run
heca: you need at least one machine already running the desktop app or the
headless CLI before the web app can do anything.

## Repository contents

This repository hosts public release assets, download links and the Docker
backend installer. The application source lives in the main heca repositories.

## Reporting issues

Found a bug or have a feature request? File it at
[getheca/heca-issues](https://github.com/getheca/heca-issues).
