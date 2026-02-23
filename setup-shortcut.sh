#!/usr/bin/env bash
set -e

CONFIG="$HOME/.config/dictate-toggle/config.env"
SHORTCUT_DEFAULT="<Ctrl><Alt>space"
SHORTCUT="$SHORTCUT_DEFAULT"

if [[ -f "$CONFIG" ]]; then
  # shellcheck disable=SC1090
  source "$CONFIG"
fi

COMMAND="$HOME/.local/bin/dictate-toggle"

echo "Setting up keyboard shortcut..."

# Detect desktop environment
if [[ "$XDG_CURRENT_DESKTOP" == *GNOME* ]]; then

    echo "Detected GNOME"

    SCHEMA="org.gnome.settings-daemon.plugins.media-keys"
BASE="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"
KEY="$BASE/dictate-toggle/"

EXISTING=$(gsettings get $SCHEMA custom-keybindings)

NEW=$(python3 - <<EOF
import ast
existing = """$EXISTING""".strip()
if existing.startswith("@as "):
    existing = existing[4:]
try:
    lst = ast.literal_eval(existing)
except:
    lst = []
key = "$KEY"
if key not in lst:
    lst.append(key)
print(str(lst).replace('"', "'"))
EOF
)

gsettings set $SCHEMA custom-keybindings "$NEW"

gsettings set $SCHEMA.custom-keybinding:$KEY name "Dictate Toggle"
gsettings set $SCHEMA.custom-keybinding:$KEY command "$HOME/.local/bin/dictate-toggle"
gsettings set $SCHEMA.custom-keybinding:$KEY binding "$SHORTCUT"

    echo "Shortcut set: Ctrl + Alt + Space"

elif [[ "$XDG_CURRENT_DESKTOP" == *KDE* ]]; then

    echo "Detected KDE Plasma"

    CONFIG="$HOME/.config/kglobalshortcutsrc"

    kwriteconfig5 --file "$CONFIG" \
        --group "dictate-toggle" \
        --key "_k_friendly_name" "Dictate Toggle"

    kwriteconfig5 --file "$CONFIG" \
        --group "dictate-toggle" \
        --key "dictate-toggle" \
        "$SHORTCUT,$SHORTCUT,Dictate Toggle"

    echo "Shortcut configured. Logout/login required."

else

    echo "Unknown desktop environment."
    echo "Please manually bind shortcut to:"
    echo "$COMMAND"

fi
