#!/usr/bin/env bash
set -euo pipefail

APP_NAME="dictate-toggle"

INSTALL_DIR="$HOME/.local/share/$APP_NAME"
BIN_DIR="$HOME/.local/bin"
DESKTOP_FILE="$HOME/.local/share/applications/$APP_NAME.desktop"
CONFIG_DIR="$HOME/.config/$APP_NAME"

remove_files() {
  echo "Removing files..."
  rm -rf "$INSTALL_DIR"
  rm -f "$BIN_DIR/dictate-toggle"
  rm -f "$BIN_DIR/dictate-toggle-set-shortcut"
  rm -f "$BIN_DIR/dictate-toggle-set-language-model"
  rm -f "$BIN_DIR/dictate-toggle-install-translation"
  rm -f "$DESKTOP_FILE"
  rm -rf "$CONFIG_DIR"
}

remove_gnome_shortcut() {
  if ! command -v gsettings >/dev/null 2>&1; then
    return 0
  fi

  # Only attempt if GNOME-ish
  if [[ "${XDG_CURRENT_DESKTOP:-}" != *GNOME* ]] && [[ "${XDG_CURRENT_DESKTOP:-}" != *Ubuntu* ]]; then
    return 0
  fi

  echo "Removing GNOME shortcut..."

  SCHEMA="org.gnome.settings-daemon.plugins.media-keys"
  BASE="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"
  KEY_DICTATE="$BASE/dictate-toggle/"
  KEY_PT_TO_EN="$BASE/dictate-toggle-pt-en/"
  KEY_EN_TO_PT="$BASE/dictate-toggle-en-pt/"

  EXISTING="$(gsettings get "$SCHEMA" custom-keybindings 2>/dev/null || true)"
  [[ -n "${EXISTING:-}" ]] || return 0

  NEW="$(python3 - <<EOF
import ast
existing = """$EXISTING""".strip()
if existing.startswith("@as "):
    existing = existing[4:]
try:
    lst = ast.literal_eval(existing)
except Exception:
    lst = []
keys = {
    "$KEY_DICTATE",
    "$KEY_PT_TO_EN",
    "$KEY_EN_TO_PT",
}
lst = [x for x in lst if x not in keys]
print(str(lst).replace('"', "'"))
EOF
)"

  gsettings set "$SCHEMA" custom-keybindings "$NEW" || true

  # Clean the individual custom-keybinding keys too (harmless if missing)
  gsettings reset-recursively "$SCHEMA.custom-keybinding:$KEY_DICTATE" 2>/dev/null || true
  gsettings reset-recursively "$SCHEMA.custom-keybinding:$KEY_PT_TO_EN" 2>/dev/null || true
  gsettings reset-recursively "$SCHEMA.custom-keybinding:$KEY_EN_TO_PT" 2>/dev/null || true
}

remove_kde_shortcut() {
  # KDE cleanup is best-effort; Plasma may require logout/login to fully reflect changes.
  if [[ "${XDG_CURRENT_DESKTOP:-}" != *KDE* ]]; then
    return 0
  fi

  echo "Removing KDE shortcut (best-effort)..."

  # If kwriteconfig5 exists we can remove the group entries we created.
  if command -v kwriteconfig5 >/dev/null 2>&1; then
    CONFIG="$HOME/.config/kglobalshortcutsrc"
    # There isn't a perfect "remove group" command; we can blank relevant keys.
    kwriteconfig5 --file "$CONFIG" --group "$APP_NAME" --key "_k_friendly_name" ""
    kwriteconfig5 --file "$CONFIG" --group "$APP_NAME" --key "$APP_NAME" ""
    kwriteconfig5 --file "$CONFIG" --group "${APP_NAME}-pt-en" --key "_k_friendly_name" ""
    kwriteconfig5 --file "$CONFIG" --group "${APP_NAME}-pt-en" --key "${APP_NAME}-pt-en" ""
    kwriteconfig5 --file "$CONFIG" --group "${APP_NAME}-en-pt" --key "_k_friendly_name" ""
    kwriteconfig5 --file "$CONFIG" --group "${APP_NAME}-en-pt" --key "${APP_NAME}-en-pt" ""
  fi

  echo "Note: KDE may require logout/login to fully refresh shortcuts."
}

main() {
  remove_gnome_shortcut
  remove_kde_shortcut
  remove_files

  echo "Uninstalled ✅"
}

main
