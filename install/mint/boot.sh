#!/usr/bin/env bash
# One-line bootstrap installer for Omarchy Quattro on Linux Mint 27 (amd64)
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/ccoussa717/omarchy-mint/mint/install/mint/boot.sh | bash
set -euo pipefail

REPO_URL="${OMARCHY_MINT_GIT_URL:-https://github.com/ccoussa717/omarchy-mint.git}"
REPO_BRANCH="${OMARCHY_MINT_BRANCH:-mint}"
INSTALL_DIR="${OMARCHY_MINT_DIR:-$HOME/.local/share/omarchy-mint}"

echo "============================================================"
echo "  Omarchy Quattro for Linux Mint 27"
echo "============================================================"

# Ensure git and curl are present
if ! command -v git >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1; then
  echo "==> Installing git and curl..."
  sudo apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends git curl ca-certificates
fi

# Clone or update repository
if [[ -d "$INSTALL_DIR/.git" ]]; then
  echo "==> Updating existing checkout at $INSTALL_DIR..."
  git -C "$INSTALL_DIR" fetch origin "$REPO_BRANCH" --depth=1
  git -C "$INSTALL_DIR" checkout --quiet --force -B "$REPO_BRANCH" FETCH_HEAD
else
  echo "==> Cloning $REPO_URL (branch $REPO_BRANCH) into $INSTALL_DIR..."
  mkdir -p "$(dirname "$INSTALL_DIR")"
  git clone --depth=1 --branch "$REPO_BRANCH" "$REPO_URL" "$INSTALL_DIR"
fi

cd "$INSTALL_DIR"

if [[ "${OMARCHY_MINT_BUILD_FROM_SOURCE:-0}" == "1" ]]; then
  echo "==> Building the .deb packages from source via Docker..."
  ./packaging/ubuntu/scripts/build-all.sh
fi

# install.sh checks that this is Mint 27 before it changes anything.
echo "==> Running the Omarchy Mint installer..."
exec ./install/ubuntu/install.sh
