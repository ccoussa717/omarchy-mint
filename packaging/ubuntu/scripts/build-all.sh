#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${OMARCHY_BUILDER_IMAGE:-omarchy-ubuntu-builder:26.04}"
JOBS="${JOBS:-$(nproc)}"

mkdir -p "$ROOT/cache" "$ROOT/out"

echo "==> Building Docker builder image ($IMAGE)..."
docker build -t "$IMAGE" -f "$ROOT/docker/Dockerfile.builder" "$ROOT/docker"

run_stage() {
  local script="$1"
  echo "==> Running $script (JOBS=$JOBS)..."
  docker run --rm -e JOBS="$JOBS" \
    -v "$ROOT/scripts:/scripts:ro" \
    -v "$ROOT/patches:/patches:ro" \
    -v "$ROOT/cache:/cache" \
    -v "$ROOT/out:/out" \
    "$IMAGE" "/scripts/$script"
}

run_stage build-hyprland-stack.sh
run_stage build-quickshell.sh
run_stage build-omarchy-apps.sh

# install.sh uses these packages only when they are the version it is pinned to.
sed -E 's/.*-debs-v(.*)-amd64.*/\1/' "$ROOT/release.sha256" >"$ROOT/out/.version"

echo "==> All Omarchy Quattro Ubuntu 26.04 .deb packages built in $ROOT/out:"
ls -lh "$ROOT/out"
