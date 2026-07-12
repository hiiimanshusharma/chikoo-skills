#!/usr/bin/env bash
set -euo pipefail

APP_NAME="chikoo-skills"
REPO_SLUG="${REPO_SLUG:-chikoo-skills/chikoo-skills}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
VERSION="${VERSION:-latest}"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"
case "$ARCH" in
  x86_64) ARCH="amd64" ;;
  arm64|aarch64) ARCH="arm64" ;;
  *) echo "Unsupported architecture: $ARCH"; exit 1 ;;
esac

if [ "$OS" != "linux" ] && [ "$OS" != "darwin" ]; then
  echo "Unsupported OS: $OS"
  exit 1
fi

if [ "$VERSION" = "latest" ]; then
  VERSION="$(curl -fsSL "https://api.github.com/repos/${REPO_SLUG}/releases/latest" | grep '"tag_name"' | head -n1 | sed -E 's/.*"([^"]+)".*/\1/')"
fi

if [ -z "$VERSION" ]; then
  echo "Could not resolve version."
  exit 1
fi

VER_NO_V="${VERSION#v}"
ASSET="${APP_NAME}_${VER_NO_V}_${OS}_${ARCH}.tar.gz"
BASE_URL="https://github.com/${REPO_SLUG}/releases/download/${VERSION}"
TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

curl -fsSL "$BASE_URL/$ASSET" -o "$TMP_DIR/$ASSET"
curl -fsSL "$BASE_URL/checksums.txt" -o "$TMP_DIR/checksums.txt"

EXPECTED_SHA="$(awk "/$ASSET/ {print \$1}" "$TMP_DIR/checksums.txt")"
if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL_SHA="$(sha256sum "$TMP_DIR/$ASSET" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
  ACTUAL_SHA="$(shasum -a 256 "$TMP_DIR/$ASSET" | awk '{print $1}')"
else
  echo "No checksum tool found (sha256sum/shasum)."
  exit 1
fi

if [ "$EXPECTED_SHA" != "$ACTUAL_SHA" ]; then
  echo "Checksum mismatch for $ASSET"
  exit 1
fi

mkdir -p "$INSTALL_DIR"
tar -C "$TMP_DIR" -xzf "$TMP_DIR/$ASSET"
install -m 0755 "$TMP_DIR/$APP_NAME" "$INSTALL_DIR/$APP_NAME"

echo "Installed $APP_NAME $VERSION to $INSTALL_DIR/$APP_NAME"
if ! command -v "$APP_NAME" >/dev/null 2>&1; then
  echo "Add $INSTALL_DIR to PATH if needed."
fi
