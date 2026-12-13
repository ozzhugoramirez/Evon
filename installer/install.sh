#!/usr/bin/env bash
set -euo pipefail

EVON_HOME="${EVON_HOME:-$HOME/.evon}"
REPO_URL="https://github.com/ozzhugoramirez/Evon/releases/latest/download"

OS_RAW="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH_RAW="$(uname -m)"
[ "$ARCH_RAW" = "x86_64" ] && ARCH="amd64" || ARCH="$ARCH_RAW"
[ "$OS_RAW" = "darwin" ] && OS="macos" || OS="$OS_RAW"

echo "=== Instalador Oficial de Evon ($OS-$ARCH) ==="

VERSION="$(curl -fsSL "$REPO_URL/latest.txt" | tr -d '[:space:]')"
PKG_NAME="evon-${VERSION}-${OS}-${ARCH}"
TMP_DIR="$(mktemp -d)"

echo "[1/4] Descargando Evon v${VERSION}..."
curl -fsSL "$REPO_URL/${PKG_NAME}.tar.gz" -o "$TMP_DIR/evon.tar.gz"

echo "[2/4] Extrayendo en $EVON_HOME..."
chmod -R u+w "$EVON_HOME/lib/std" "$EVON_HOME/lib/.std_backup" "$EVON_HOME/lib/std.lock" 2>/dev/null || true
rm -rf "$EVON_HOME/lib/std" "$EVON_HOME/lib/.std_backup"
mkdir -p "$EVON_HOME/bin" "$EVON_HOME/lib/std" "$EVON_HOME/lib/.std_backup" "$EVON_HOME/lib/pkg"

tar -xzf "$TMP_DIR/evon.tar.gz" -C "$TMP_DIR"
cp "$TMP_DIR/$PKG_NAME/bin/evon" "$EVON_HOME/bin/evon"
chmod 755 "$EVON_HOME/bin/evon"
cp -r "$TMP_DIR/$PKG_NAME/lib/std/"* "$EVON_HOME/lib/std/"
cp -r "$TMP_DIR/$PKG_NAME/lib/std/"* "$EVON_HOME/lib/.std_backup/"
cp "$TMP_DIR/$PKG_NAME/lib/std.lock" "$EVON_HOME/lib/std.lock"
echo "$VERSION" > "$EVON_HOME/VERSION"

echo "[3/4] Sellando libreria estandar en solo lectura..."
"$EVON_HOME/bin/evon" std lock
chmod -R a-w "$EVON_HOME/lib/std" "$EVON_HOME/lib/.std_backup" "$EVON_HOME/lib/std.lock"

echo "[4/4] Configurando PATH..."
SHELL_RC="$HOME/.zshrc"
[ -n "${BASH_VERSION:-}" ] && SHELL_RC="$HOME/.bashrc"
if ! grep -q '\.evon/bin' "$SHELL_RC" 2>/dev/null; then
    echo 'export PATH="$HOME/.evon/bin:$PATH"' >> "$SHELL_RC"
fi

rm -rf "$TMP_DIR"
echo "[OK] Evon v${VERSION} instalado. Reinicia tu terminal o ejecuta: export PATH=\"\$HOME/.evon/bin:\$PATH\""