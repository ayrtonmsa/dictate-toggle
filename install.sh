#!/usr/bin/env bash
set -euo pipefail

APP_NAME="dictate-toggle"

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

INSTALL_DIR="$HOME/.local/share/$APP_NAME"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="$HOME/.local/share/applications"
CONFIG_DIR="$HOME/.config/$APP_NAME"

echo "Installing Dictate Toggle..."

mkdir -p "$INSTALL_DIR"
mkdir -p "$BIN_DIR"
mkdir -p "$DESKTOP_DIR"
mkdir -p "$CONFIG_DIR"

if command -v apt >/dev/null 2>&1; then
  echo "Installing system dependencies (Ubuntu/Debian)..."
  sudo apt update
  sudo apt install -y \
    ffmpeg \
    python3-venv \
    python3-full \
    pipewire \
    pipewire-audio \
    alsa-utils \
    libnotify-bin \
    xclip \
    wl-clipboard || true
fi

VENV="$INSTALL_DIR/venv"

if [ ! -d "$VENV" ]; then
  echo "Creating Python environment..."
  python3 -m venv "$VENV"
  "$VENV/bin/pip" install -U pip
  "$VENV/bin/pip" install faster-whisper
fi

echo "Copying files..."

cp -r "$SRC_DIR/bin" "$INSTALL_DIR/"
cp "$SRC_DIR/setup-shortcut.sh" "$INSTALL_DIR/"
cp -r "$SRC_DIR/config" "$INSTALL_DIR/" 2>/dev/null || true
cp -r "$SRC_DIR/app" "$INSTALL_DIR/" 2>/dev/null || true

chmod +x "$INSTALL_DIR/bin/dictate-toggle"
chmod +x "$INSTALL_DIR/bin/dictate-toggle-set-shortcut"
chmod +x "$INSTALL_DIR/bin/dictate-toggle-set-language-model"
chmod +x "$INSTALL_DIR/setup-shortcut.sh"

echo "Creating launchers..."

ln -sf "$INSTALL_DIR/bin/dictate-toggle" "$BIN_DIR/dictate-toggle"
ln -sf "$INSTALL_DIR/bin/dictate-toggle-set-shortcut" "$BIN_DIR/dictate-toggle-set-shortcut"
ln -sf "$INSTALL_DIR/bin/dictate-toggle-set-language-model" "$BIN_DIR/dictate-toggle-set-language-model"

echo "Creating desktop entry..."

cat > "$DESKTOP_DIR/dictate-toggle.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Dictate Toggle
Comment=Voice dictation using local Whisper
Exec=$BIN_DIR/dictate-toggle
Icon=audio-input-microphone
Terminal=false
Categories=Utility;Accessibility;
EOF

echo ""
echo "Setting up shortcut..."
"$INSTALL_DIR/setup-shortcut.sh" || true

echo ""
echo "Install complete."
echo ""
echo "Now you can:"
echo ""
echo "1) Press the shortcut to dictate"
echo ""
echo "or"
echo ""
echo "2) Change shortcut:"
echo '   dictate-toggle-set-shortcut "<Ctrl><Alt>d"'
echo ""
echo "3) Set language/model:"
echo '   dictate-toggle-set-language-model "pt-BR" "small"'
echo ""
