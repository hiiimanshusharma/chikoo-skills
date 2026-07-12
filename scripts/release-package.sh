#!/usr/bin/env bash
set -euo pipefail

if [ "${1:-}" = "" ]; then
  echo "usage: scripts/release-package.sh <tag>"
  exit 1
fi

TAG="$1"
VERSION="${TAG#v}"
APP_NAME="chikoo-skills"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT/dist"
BUILD_DIR="$ROOT/.release-build"

rm -rf "$BUILD_DIR"
mkdir -p "$DIST_DIR" "$BUILD_DIR"

if [ ! -f "$ROOT/bin/$APP_NAME" ]; then
  echo "Missing executable: $ROOT/bin/$APP_NAME"
  echo "Create the CLI entrypoint before running release packaging."
  exit 1
fi

cp "$ROOT/bin/$APP_NAME" "$BUILD_DIR/$APP_NAME"
chmod +x "$BUILD_DIR/$APP_NAME"

make_tarball() {
  local os="$1"
  local arch="$2"
  local out="$DIST_DIR/${APP_NAME}_${VERSION}_${os}_${arch}.tar.gz"
  tar -C "$BUILD_DIR" -czf "$out" "$APP_NAME"
}

make_tarball "linux" "amd64"
make_tarball "darwin" "amd64"
make_tarball "darwin" "arm64"

PKG_DIR="$BUILD_DIR/deb"
mkdir -p "$PKG_DIR/DEBIAN" "$PKG_DIR/usr/local/bin"
cp "$BUILD_DIR/$APP_NAME" "$PKG_DIR/usr/local/bin/$APP_NAME"
chmod +x "$PKG_DIR/usr/local/bin/$APP_NAME"

cat > "$PKG_DIR/DEBIAN/control" <<EOF
Package: $APP_NAME
Version: $VERSION
Section: utils
Priority: optional
Architecture: all
Maintainer: chikoo-skills maintainers
Description: Agentic setup CLI for multi-assistant workflows
EOF

dpkg-deb --build "$PKG_DIR" "$DIST_DIR/${APP_NAME}_${VERSION}_all.deb"

(
  cd "$DIST_DIR"
  sha256sum * > checksums.txt
)

echo "Release artifacts created in $DIST_DIR"
