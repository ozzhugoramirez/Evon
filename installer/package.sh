#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:-0.7.0}"
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"

OS_RAW="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH_RAW="$(uname -m)"
[ "$ARCH_RAW" = "x86_64" ] && ARCH="amd64" || ARCH="$ARCH_RAW"
[ "$OS_RAW" = "darwin" ] && OS="macos" || OS="$OS_RAW"

PKG_NAME="evon-${VERSION}-${OS}-${ARCH}"
STAGE_DIR="$DIST_DIR/$PKG_NAME"

echo "[PACKAGE] Empaquetando Evon $VERSION ($OS-$ARCH)..."
rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR/bin" "$STAGE_DIR/lib/std" "$STAGE_DIR/lib/pkg"

cp "$ROOT_DIR/evon" "$STAGE_DIR/bin/evon"
chmod 755 "$STAGE_DIR/bin/evon"
cp -r "$ROOT_DIR/std/"* "$STAGE_DIR/lib/std/"
cp "$HOME/.evon/lib/std.lock" "$STAGE_DIR/lib/std.lock"
echo "$VERSION" > "$STAGE_DIR/VERSION"

cd "$DIST_DIR"
tar -czf "${PKG_NAME}.tar.gz" "$PKG_NAME"
echo "$VERSION" > "$DIST_DIR/latest.txt"
cp "$ROOT_DIR/installer/install.sh" "$DIST_DIR/install.sh"
cp "$ROOT_DIR/installer/install.ps1" "$DIST_DIR/install.ps1"

echo "[OK] Artefactos generados en $DIST_DIR:"
ls -lh "$DIST_DIR"