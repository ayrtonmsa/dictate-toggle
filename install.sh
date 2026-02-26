#!/usr/bin/env bash
set -euo pipefail

APP_NAME="dictate-toggle"

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

INSTALL_DIR="$HOME/.local/share/$APP_NAME"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="$HOME/.local/share/applications"
CONFIG_DIR="$HOME/.config/$APP_NAME"
CONFIG_FILE="$CONFIG_DIR/config.env"

SHORTCUT_DEFAULT="<Ctrl><Alt>space"
SHORTCUT_PT_TO_EN_DEFAULT="<Ctrl><Alt>e"
SHORTCUT_EN_TO_PT_DEFAULT="<Ctrl><Alt>p"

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
  "$VENV/bin/pip" install faster-whisper argostranslate
fi

echo "Copying files..."

cp -r "$SRC_DIR/bin" "$INSTALL_DIR/"
cp "$SRC_DIR/setup-shortcut.sh" "$INSTALL_DIR/"
cp -r "$SRC_DIR/config" "$INSTALL_DIR/" 2>/dev/null || true
cp -r "$SRC_DIR/app" "$INSTALL_DIR/" 2>/dev/null || true

chmod +x "$INSTALL_DIR/bin/dictate-toggle"
chmod +x "$INSTALL_DIR/bin/dictate-toggle-set-shortcut"
chmod +x "$INSTALL_DIR/bin/dictate-toggle-set-language-model"
chmod +x "$INSTALL_DIR/bin/dictate-toggle-install-translation"
chmod +x "$INSTALL_DIR/setup-shortcut.sh"

echo "Creating launchers..."

ln -sf "$INSTALL_DIR/bin/dictate-toggle" "$BIN_DIR/dictate-toggle"
ln -sf "$INSTALL_DIR/bin/dictate-toggle-set-shortcut" "$BIN_DIR/dictate-toggle-set-shortcut"
ln -sf "$INSTALL_DIR/bin/dictate-toggle-set-language-model" "$BIN_DIR/dictate-toggle-set-language-model"
ln -sf "$INSTALL_DIR/bin/dictate-toggle-install-translation" "$BIN_DIR/dictate-toggle-install-translation"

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

SHORTCUT="$SHORTCUT_DEFAULT"
SHORTCUT_PT_TO_EN="$SHORTCUT_PT_TO_EN_DEFAULT"
SHORTCUT_EN_TO_PT="$SHORTCUT_EN_TO_PT_DEFAULT"
if [[ -f "$CONFIG_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$CONFIG_FILE"
fi

echo ""
echo "Install complete."
echo "Shortcuts set:"
echo "  dictate:  ${SHORTCUT:-$SHORTCUT_DEFAULT}"
echo "  pt->en:   ${SHORTCUT_PT_TO_EN:-$SHORTCUT_PT_TO_EN_DEFAULT}"
echo "  en->pt:   ${SHORTCUT_EN_TO_PT:-$SHORTCUT_EN_TO_PT_DEFAULT}"
echo ""
echo "Now you can:"
echo ""
echo "1) Press the shortcut to dictate"
echo ""
echo "or"
echo ""
echo "2) Change shortcut:"
echo '   dictate-toggle-set-shortcut --dictate "<Ctrl><Alt>d"'
echo '   dictate-toggle-set-shortcut --pt-to-en "<Ctrl><Alt>e"'
echo '   dictate-toggle-set-shortcut --en-to-pt "<Ctrl><Alt>p"'
echo ""
echo "3) Set language/model:"
echo '   dictate-toggle-set-language-model "pt-BR" "small"'
echo ""
echo "4) Install offline translation package (for en->pt):"
echo '   dictate-toggle-install-translation en pt'
echo ""
