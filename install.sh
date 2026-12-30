#!/bin/bash
set -e

# Runs before start.sh, in the start command. The panel shows the app as building
# while it does, which depends on this file's name: don't rename it.
#
# Umami, pinned. Building it needs far more RAM than this app gets, so this installs
# the layers of the official Docker image umamisoftware/umami:<version>, which has it
# already built, and runs them on the Node runtime image.
#
# To update, change the version and the digests below. They are in the image's
# manifest (linux/amd64); the comments say which Dockerfile step makes each one.
UMAMI_VERSION=3.5.1
LAYER_ALPINE=881fc932939efef04ca120ad44bbd2c0917851eb247aa4995428afb1e80ede17 # ADD alpine-minirootfs
LAYER_NODE=87aaee1f6667374a3b8e33a252954e01b1fac9749bb0c570022533b9120d13a1   # the node image's Node
APP_LAYERS="
e94b53ce5ca25d30df274c3ae1a9b5b7951cb090a6312dd15037ea5ad77d9dc2
1a4716e89a656650b900dfe5152d5a8f520c732b1a79be2bd5fda706c53f2881
e5bad5dcb2c90df9d82fa313039b2c3723abff04eaced801bf07d4d6a15df178
3fecea33c26db0a7626ad38011df1c9799bc2cae1aae2a0d531e179275629a1f
b2cf49ad9ee1819828e6edc920697f9b6a3f727474dd8b8642d735e0c631dc45
99ece74d345ab2af63c59c936b192e14b58c06b5f93fefb2189f02638a903a9f
4c8ccec9d4c53a20e217c25647ad71a3795e2d2135e8daef2230e6738fc0c96b
ae05a1ae8d834c29c3c38ef5ec78b0e4b2c8b527cfaa61ae8f7bc5f9b290903d" # from "RUN pnpm add" to the last COPY

ROOT=/app/umami # replaced on an update

# Checked here to stop before the download.
if [ -z "$DATABASE" ]; then
  echo "DATABASE is not set: it is the connection URL of the app's PostgreSQL database." >&2
  exit 1
fi
if [ "${#ADMIN_PASSWORD}" -lt 8 ]; then
  echo "ADMIN_PASSWORD must have at least 8 characters: it is the password of the admin user." >&2
  exit 1
fi

# install_layer <digest> <tar arguments>
install_layer() {
  local digest=$1
  shift
  curl -fsSL --retry 5 -H "Authorization: Bearer $token" -o /tmp/layer.tar.gz \
    "https://registry-1.docker.io/v2/umamisoftware/umami/blobs/sha256:$digest"
  echo "$digest  /tmp/layer.tar.gz" | sha256sum -c --quiet
  # The app runs as root without CAP_DAC_OVERRIDE, so files must be its own.
  tar --no-same-owner -xzf /tmp/layer.tar.gz -C "$ROOT" "$@"
  rm -f /tmp/layer.tar.gz
}

# The marker is written last, so an interrupted install starts over.
if [ "$(cat "$ROOT/.template-version" 2>/dev/null)" != "$UMAMI_VERSION" ]; then
  echo "Installing Umami $UMAMI_VERSION (about 280 MB, first start only)..."
  rm -rf "$ROOT"
  mkdir -p "$ROOT"
  token=$(curl -fsSL --retry 5 \
    "https://auth.docker.io/token?service=registry.docker.io&scope=repository:umamisoftware/umami:pull" \
    | sed 's/.*"token":"\([^"]*\)".*/\1/')
  install_layer "$LAYER_ALPINE" lib usr/lib
  install_layer "$LAYER_NODE" --wildcards 'usr/lib/*.so*' usr/local/bin/node
  for digest in $APP_LAYERS; do
    install_layer "$digest"
  done
  echo "$UMAMI_VERSION" > "$ROOT/.template-version"
fi
