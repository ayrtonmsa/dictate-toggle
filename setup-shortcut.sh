#!/usr/bin/env bash
set -e

CONFIG="$HOME/.config/dictate-toggle/config.env"
SHORTCUT_DEFAULT="<Ctrl><Alt>space"
SHORTCUT_PT_TO_EN_DEFAULT="<Ctrl><Alt>e"
SHORTCUT_EN_TO_PT_DEFAULT="<Ctrl><Alt>p"

SHORTCUT="$SHORTCUT_DEFAULT"
SHORTCUT_PT_TO_EN="$SHORTCUT_PT_TO_EN_DEFAULT"
SHORTCUT_EN_TO_PT="$SHORTCUT_EN_TO_PT_DEFAULT"

if [[ -f "$CONFIG" ]]; then
  # shellcheck disable=SC1090
  source "$CONFIG"
fi

COMMAND="$HOME/.local/bin/dictate-toggle"

echo "Setting up keyboard shortcuts..."

if [[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]] || [[ "${XDG_CURRENT_DESKTOP:-}" == *Ubuntu* ]]; then
  echo "Detected GNOME"

  SCHEMA="org.gnome.settings-daemon.plugins.media-keys"
  BASE="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"
  KEY_DICTATE="$BASE/dictate-toggle/"
  KEY_PT_TO_EN="$BASE/dictate-toggle-pt-en/"
  KEY_EN_TO_PT="$BASE/dictate-toggle-en-pt/"

  EXISTING="$(gsettings get "$SCHEMA" custom-keybindings)"

  NEW="$(python3 - <<EOF
import ast

existing = """$EXISTING""".strip()
if existing.startswith("@as "):
    existing = existing[4:]
try:
    lst = ast.literal_eval(existing)
except Exception:
    lst = []

for key in (
    "$KEY_DICTATE",
    "$KEY_PT_TO_EN",
    "$KEY_EN_TO_PT",
):
    if key not in lst:
        lst.append(key)

print(str(lst).replace('"', "'"))
EOF
)"

  gsettings set "$SCHEMA" custom-keybindings "$NEW"

  gsettings set "$SCHEMA.custom-keybinding:$KEY_DICTATE" name "Dictate Toggle"
  gsettings set "$SCHEMA.custom-keybinding:$KEY_DICTATE" command "$COMMAND --action dictate"
  gsettings set "$SCHEMA.custom-keybinding:$KEY_DICTATE" binding "${SHORTCUT:-$SHORTCUT_DEFAULT}"

  gsettings set "$SCHEMA.custom-keybinding:$KEY_PT_TO_EN" name "Dictate PT->EN"
  gsettings set "$SCHEMA.custom-keybinding:$KEY_PT_TO_EN" command "$COMMAND --action pt-to-en"
  gsettings set "$SCHEMA.custom-keybinding:$KEY_PT_TO_EN" binding "${SHORTCUT_PT_TO_EN:-$SHORTCUT_PT_TO_EN_DEFAULT}"

  gsettings set "$SCHEMA.custom-keybinding:$KEY_EN_TO_PT" name "Dictate EN->PT"
  gsettings set "$SCHEMA.custom-keybinding:$KEY_EN_TO_PT" command "$COMMAND --action en-to-pt"
  gsettings set "$SCHEMA.custom-keybinding:$KEY_EN_TO_PT" binding "${SHORTCUT_EN_TO_PT:-$SHORTCUT_EN_TO_PT_DEFAULT}"

  echo "Shortcuts configured."
elif [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* ]]; then
  echo "Detected KDE Plasma"

  KDE_CONFIG="$HOME/.config/kglobalshortcutsrc"

  kwriteconfig5 --file "$KDE_CONFIG" --group "dictate-toggle" --key "_k_friendly_name" "Dictate Toggle"
  kwriteconfig5 --file "$KDE_CONFIG" --group "dictate-toggle" --key "dictate-toggle" "${SHORTCUT:-$SHORTCUT_DEFAULT},${SHORTCUT:-$SHORTCUT_DEFAULT},Dictate Toggle"

  kwriteconfig5 --file "$KDE_CONFIG" --group "dictate-toggle-pt-en" --key "_k_friendly_name" "Dictate PT->EN"
  kwriteconfig5 --file "$KDE_CONFIG" --group "dictate-toggle-pt-en" --key "dictate-toggle-pt-en" "${SHORTCUT_PT_TO_EN:-$SHORTCUT_PT_TO_EN_DEFAULT},${SHORTCUT_PT_TO_EN:-$SHORTCUT_PT_TO_EN_DEFAULT},Dictate PT->EN"

  kwriteconfig5 --file "$KDE_CONFIG" --group "dictate-toggle-en-pt" --key "_k_friendly_name" "Dictate EN->PT"
  kwriteconfig5 --file "$KDE_CONFIG" --group "dictate-toggle-en-pt" --key "dictate-toggle-en-pt" "${SHORTCUT_EN_TO_PT:-$SHORTCUT_EN_TO_PT_DEFAULT},${SHORTCUT_EN_TO_PT:-$SHORTCUT_EN_TO_PT_DEFAULT},Dictate EN->PT"

  echo "Shortcut configured. Logout/login may be required."
else
  echo "Unknown desktop environment."
  echo "Please manually bind commands:"
  echo "  $COMMAND --action dictate"
  echo "  $COMMAND --action pt-to-en"
  echo "  $COMMAND --action en-to-pt"
fi
