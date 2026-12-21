#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:-1.0.0}"
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"

OS_RAW="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH_RAW="$(uname -m)"
[ "$ARCH_RAW" = "x86_64" ] && ARCH="amd64" || ARCH="$ARCH_RAW"
[ "$OS_RAW" = "darwin" ] && OS="macos" || OS="$OS_RAW"

PKG_NAME="evon-${VERSION}-${OS}-${ARCH}"
STAGE_DIR="$DIST_DIR/$PKG_NAME"
STD_LOCK_SRC="$HOME/.evon/lib/std.lock"

echo "[PACKAGE] Empaquetando Evon $VERSION ($OS-$ARCH)..."
rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR/bin" "$STAGE_DIR/lib/std" "$STAGE_DIR/lib/pkg" "$DIST_DIR"

if [ ! -x "$ROOT_DIR/evon" ]; then
    echo "[ERROR] No se encontro el binario ejecutable en $ROOT_DIR/evon (corre 'make build' primero)."
    exit 1
fi

cp "$ROOT_DIR/evon" "$STAGE_DIR/bin/evon"
chmod 755 "$STAGE_DIR/bin/evon"

cp -r "$ROOT_DIR/std/"* "$STAGE_DIR/lib/std/"

if [ -x "$HOME/.evon/bin/evon" ]; then
    "$HOME/.evon/bin/evon" std lock >/dev/null 2>&1 || true
fi

if [ -f "$STD_LOCK_SRC" ]; then
    cp "$STD_LOCK_SRC" "$STAGE_DIR/lib/std.lock"
else
    echo "[ERROR] No se encontro $STD_LOCK_SRC (corre 'make install-std' primero)."
    exit 1
fi

printf "%s\n" "$VERSION" > "$STAGE_DIR/VERSION"

tar -czf "$DIST_DIR/${PKG_NAME}.tar.gz" -C "$DIST_DIR" "$PKG_NAME"
rm -rf "$STAGE_DIR"

printf "%s\n" "$VERSION" > "$DIST_DIR/latest.txt"
cp "$ROOT_DIR/installer/install.sh" "$DIST_DIR/install.sh"
cp "$ROOT_DIR/installer/install.ps1" "$DIST_DIR/install.ps1"

if command -v shasum >/dev/null 2>&1; then
    (cd "$DIST_DIR" && shasum -a 256 "${PKG_NAME}.tar.gz" > "${PKG_NAME}.tar.gz.sha256")
elif command -v sha256sum >/dev/null 2>&1; then
    (cd "$DIST_DIR" && sha256sum "${PKG_NAME}.tar.gz" > "${PKG_NAME}.tar.gz.sha256")
fi

echo "[OK] Artefactos generados en $DIST_DIR:"
ls -lh "$DIST_DIR"
