#!/usr/bin/env bash
set -euo pipefail

APP="$HOME/.local/bin"
mkdir -p "$APP"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/bin/3arab-tts-small-read-selection"
DEST="$APP/3arab-tts-small-read-selection"

if [[ ! -f "$SRC" ]]; then
  echo "Missing helper: $SRC" >&2
  exit 1
fi

for cmd in curl; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Required command not found: $cmd"
    echo "Install it with your distribution package manager, then rerun this installer."
    exit 1
  }
done

if ! command -v mpv >/dev/null 2>&1 && ! command -v aplay >/dev/null 2>&1; then
  echo "Missing audio player: install either mpv or aplay (ALSA utilities)."
  exit 1
fi

if [[ -n "${WAYLAND_DISPLAY:-}" ]] && ! command -v wl-paste >/dev/null 2>&1; then
  echo "Note: install wl-clipboard for Wayland primary-selection support."
fi
if [[ -n "${DISPLAY:-}" ]] && ! command -v xclip >/dev/null 2>&1; then
  echo "Note: install xclip for X11 primary-selection support."
fi

if [[ -e "$DEST" ]]; then
  cp -a "$DEST" "$DEST.backup.$(date +%Y%m%d-%H%M%S)"
fi
install -m 0755 "$SRC" "$DEST"

bind_mate() {
  gsettings set org.mate.Marco.keybinding-commands command-1 "$DEST"
  gsettings set org.mate.Marco.keybinding-commands command-2 "$DEST stop"
  # Use keysyms, not translated characters, to avoid the Arabic/English layout issue.
  gsettings set org.mate.Marco.global-keybindings run-command-1 '<Control><Alt>r'
  gsettings set org.mate.Marco.global-keybindings run-command-2 '<Control><Alt>s'
}

bind_cinnamon() {
  local schema="org.cinnamon.desktop.keybindings"
  if gsettings list-schemas | grep -qx "$schema"; then
    local custom="org.cinnamon.desktop.keybindings.custom-keybinding"
    local path="/org/cinnamon/desktop/keybindings/custom-keybindings/3arab-tts-small-read/"
    gsettings set "$schema" custom-list "['$path']"
    gsettings set "$custom:$path" name "'3arab TTS Small - Read selection'"
    gsettings set "$custom:$path" command "'$DEST'"
    gsettings set "$custom:$path" binding "['<Control><Alt>r']"
    # second binding path
    local path2="/org/cinnamon/desktop/keybindings/custom-keybindings/3arab-tts-small-stop/"
    gsettings set "$schema" custom-list "['$path','$path2']"
    gsettings set "$custom:$path2" name "'3arab TTS Small - Stop reading'"
    gsettings set "$custom:$path2" command "'$DEST stop'"
    gsettings set "$custom:$path2" binding "['<Control><Alt>s']"
  else
    echo "Cinnamon schema not found; skipping automatic Cinnamon binding."
  fi
}

bind_xfce() {
  if command -v xfconf-query >/dev/null 2>&1; then
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>r" --create -t string -s "$DEST" 2>/dev/null || \
      xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>r" -s "$DEST"
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>s" --create -t string -s "$DEST stop" 2>/dev/null || \
      xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>s" -s "$DEST stop"
  else
    echo "xfconf-query not found; skipping XFCE automatic binding."
  fi
}

bind_gnome() {
  # GNOME custom keybindings (works on GNOME versions exposing this schema).
  local schema="org.gnome.settings-daemon.plugins.media-keys"
  if ! gsettings list-schemas | grep -qx "$schema"; then
    echo "GNOME media-keys schema not found; skipping GNOME automatic binding."
    return
  fi
  local base="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"
  local p1="$base/3arab-tts-small-read/"
  local p2="$base/3arab-tts-small-stop/"
  gsettings set "$schema" custom-keybindings "['$p1','$p2']"
  local custom="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding"
  gsettings set "$custom:$p1" name "'3arab TTS Small - Read selection'"
  gsettings set "$custom:$p1" command "'$DEST'"
  gsettings set "$custom:$p1" binding "'<Control><Alt>r'"
  gsettings set "$custom:$p2" name "'3arab TTS Small - Stop reading'"
  gsettings set "$custom:$p2" command "'$DEST stop'"
  gsettings set "$custom:$p2" binding "'<Control><Alt>s'"
}

DE="${XDG_CURRENT_DESKTOP:-}:${DESKTOP_SESSION:-}"
case "$DE" in
  *MATE*|*mate*) bind_mate ;;
  *Cinnamon*|*cinnamon*) bind_cinnamon ;;
  *XFCE*|*xfce*) bind_xfce ;;
  *GNOME*|*gnome*) bind_gnome ;;
  *)
    echo
    echo "Helper installed, but automatic shortcut registration is not configured for: $DE"
    echo "Add these two custom keyboard shortcuts in your desktop settings:"
    echo "  Ctrl+Alt+R  -> $DEST"
    echo "  Ctrl+Alt+S  -> $DEST stop"
    ;;
esac

echo
echo "Installed: $DEST"
echo "Server: ${POCKET_TTS_SERVER:-http://127.0.0.1:8000/tts}"
echo "Audio player: $(command -v mpv || command -v aplay)"
echo "Test selection: select text, then press Ctrl+Alt+R."
echo "Stop: Ctrl+Alt+S."
echo
echo "Wayland note: global-shortcut registration is desktop/compositor-specific."
echo "This installer configures supported desktop settings where available; it does not bypass Wayland security."
