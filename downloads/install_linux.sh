#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$HOME/.local/share/live-studio"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="$HOME/.local/share/applications"
ICON_DIR="$HOME/.local/share/icons/hicolor/scalable/apps"
ICON_PNG_DIR="$HOME/.local/share/icons/hicolor/256x256/apps"
APP_ID="com.copperchain.LiveStudio"
TAR_URL="https://github.com/copperchain-labs/Live-Studio/releases/latest/download/Live-Studio-Linux-x86_64.tar.gz"

echo "=========================================="
echo "   Live Studio · Instalador para Linux"
echo "=========================================="

if [[ "${1:-}" == "--uninstall" ]]; then
  echo "→ Desinstalando Live Studio..."
  rm -rf "$APP_DIR"
  rm -f "$BIN_DIR/live-studio" "$DESKTOP_DIR/$APP_ID.desktop" "$DESKTOP_DIR/live-studio.desktop" "$DESKTOP_DIR/gp200-mod-studio.desktop" "$ICON_DIR/live-studio.svg" "$ICON_PNG_DIR/live-studio.png"
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$DESKTOP_DIR" >/dev/null 2>&1 || true
  echo "✓ Live Studio desinstalado."
  exit 0
fi

ARCH="$(uname -m)"
if [[ "$ARCH" != "x86_64" && "$ARCH" != "amd64" ]]; then
  echo "Error: el paquete binario de Linux requiere arquitectura x86_64 (detectada: $ARCH)."
  exit 1
fi

mkdir -p "$BIN_DIR" "$DESKTOP_DIR" "$ICON_DIR" "$ICON_PNG_DIR"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "→ Descargando Live Studio para Linux ($ARCH)..."
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$TAR_URL" -o "$TMP_DIR/live-studio.tar.gz"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$TMP_DIR/live-studio.tar.gz" "$TAR_URL"
else
  echo "Error: necesitás curl o wget para descargar Live Studio."
  exit 1
fi

echo "→ Instalando en $APP_DIR..."
tar -xzf "$TMP_DIR/live-studio.tar.gz" -C "$TMP_DIR"
EXTRACTED="$(find "$TMP_DIR" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
rm -rf "$APP_DIR"
mv "$EXTRACTED" "$APP_DIR"

chmod +x "$APP_DIR/launch.sh"
[ -f "$APP_DIR/live-studio-server/live-studio-server" ] && chmod +x "$APP_DIR/live-studio-server/live-studio-server"

if [ -f "$APP_DIR/web/icon.svg" ]; then
  cp -f "$APP_DIR/web/icon.svg" "$ICON_DIR/live-studio.svg"
fi
if [ -f "$APP_DIR/installers/live_studio_1024.png" ]; then
  cp -f "$APP_DIR/installers/live_studio_1024.png" "$ICON_PNG_DIR/live-studio.png"
fi

cat > "$BIN_DIR/live-studio" <<'EOF'
#!/usr/bin/env bash
exec "$HOME/.local/share/live-studio/launch.sh" "$@"
EOF
chmod +x "$BIN_DIR/live-studio"

rm -f "$DESKTOP_DIR/live-studio.desktop" "$DESKTOP_DIR/gp200-mod-studio.desktop"
cat > "$DESKTOP_DIR/$APP_ID.desktop" <<EOF
[Desktop Entry]
Version=1.0
Name=Live Studio
GenericName=Valeton GP-200 Editor
Comment=Editor profesional para Valeton GP-200 (Stock y Mods)
Exec=$BIN_DIR/live-studio
Icon=live-studio
StartupWMClass=$APP_ID
StartupNotify=true
Terminal=false
Type=Application
Categories=AudioVideo;Audio;Music;
Keywords=Live Studio;Valeton;GP-200;Guitar;MIDI;Pedal;Effects;
EOF

command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$DESKTOP_DIR" >/dev/null 2>&1 || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true

echo ""
echo "✓ Live Studio instalado correctamente."
echo "  • Menú de aplicaciones: buscá «Live Studio»"
echo "  • Terminal:             live-studio"
if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
  echo ""
  echo "Nota: $BIN_DIR no está en tu PATH actual. Podés ejecutarlo con:"
  echo "  $BIN_DIR/live-studio"
  echo "O agregar esta línea a ~/.bashrc / ~/.zshrc:"
  echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
fi
