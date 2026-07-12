#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT/dist"
OUT_DIR="$ROOT/apt-repo"
APP_NAME="chikoo-skills"

if ! command -v dpkg-scanpackages >/dev/null 2>&1; then
  echo "dpkg-scanpackages is required (install dpkg-dev)."
  exit 1
fi

DEB_FILE="$(find "$DIST_DIR" -maxdepth 1 -type f -name "${APP_NAME}_*_all.deb" | head -n1)"
if [ -z "${DEB_FILE:-}" ]; then
  echo "No .deb artifact found in $DIST_DIR"
  exit 1
fi

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR/pool/main"
mkdir -p "$OUT_DIR/dists/stable/main/binary-all"
mkdir -p "$OUT_DIR/dists/stable/main/binary-amd64"

cp "$DEB_FILE" "$OUT_DIR/pool/main/"

(
  cd "$OUT_DIR"
  dpkg-scanpackages --multiversion pool > dists/stable/main/binary-all/Packages
)
gzip -9 -c "$OUT_DIR/dists/stable/main/binary-all/Packages" > "$OUT_DIR/dists/stable/main/binary-all/Packages.gz"

# Provide amd64 index too, while package architecture is "all".
cp "$OUT_DIR/dists/stable/main/binary-all/Packages" "$OUT_DIR/dists/stable/main/binary-amd64/Packages"
cp "$OUT_DIR/dists/stable/main/binary-all/Packages.gz" "$OUT_DIR/dists/stable/main/binary-amd64/Packages.gz"

cat > "$OUT_DIR/dists/stable/Release" <<EOF
Origin: chikoo-skills
Label: chikoo-skills
Suite: stable
Codename: stable
Architectures: amd64 all
Components: main
Description: chikoo-skills APT repository
EOF

{
  cd "$OUT_DIR/dists/stable"
  for f in Release main/binary-all/Packages main/binary-all/Packages.gz main/binary-amd64/Packages main/binary-amd64/Packages.gz; do
    size="$(wc -c < "$f" | tr -d ' ')"
    md5="$(md5sum "$f" | awk '{print $1}')"
    sha256="$(sha256sum "$f" | awk '{print $1}')"
    printf 'MD5Sum: %s %s %s\n' "$md5" "$size" "$f"
    printf 'SHA256: %s %s %s\n' "$sha256" "$size" "$f"
  done
} >> "$OUT_DIR/dists/stable/Release"

cat > "$OUT_DIR/index.html" <<'EOF'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>chikoo-skills APT repo</title>
</head>
<body>
  <h1>chikoo-skills APT repository</h1>
  <p>Use with apt source:</p>
  <pre>deb [trusted=yes] https://chikoo-skills.github.io/chikoo-skills stable main</pre>
</body>
</html>
EOF

echo "APT repo created at $OUT_DIR"
