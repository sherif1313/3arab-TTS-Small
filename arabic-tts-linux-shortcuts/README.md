# Pocket TTS Linux Selection Shortcuts

This package installs a command that sends the mouse-selected text to a local
Pocket TTS HTTP server and plays the returned WAV file.

## Shortcuts

- `Ctrl+Alt+R`: read the current mouse selection
- `Ctrl+Alt+S`: stop playback

## Requirements

- `curl` (required)
- One audio player: `mpv` (preferred) **or** `aplay` (from ALSA utilities)
- X11: `xclip`
- Wayland: `wl-clipboard` (`wl-paste`)
- A running Pocket TTS server, by default at `http://127.0.0.1:8000/tts`

The helper prefers `mpv`. If it is not installed, it uses `aplay`.

## Install

Extract the archive, open a terminal in the extracted directory, then run:

```bash
chmod +x install.sh
./install.sh
```

The installer copies the helper to `~/.local/bin/3arab-tts-small-read-selection`.
It checks that `curl` and at least one of `mpv` or `aplay` are installed.

## Server URL override

```bash
POCKET_TTS_SERVER="http://127.0.0.1:8000/tts" ./install.sh
```

## Selection support

- X11: install `xclip` to read the PRIMARY selection.
- Wayland: install `wl-clipboard` to use `wl-paste --primary`.
- The selection must be exposed as a PRIMARY selection by the application.

## Desktop shortcuts

Automatic shortcut registration is included for MATE, Cinnamon, XFCE and GNOME
when their relevant settings schemas/tools are available. For other desktops,
including KDE Plasma, the helper is still installed; create two global custom
shortcuts in the desktop's Keyboard Shortcuts settings:

- `Ctrl+Alt+R` -> `~/.local/bin/3arab-tts-small-read-selection`
- `Ctrl+Alt+S` -> `~/.local/bin/3arab-tts-small-read-selection stop`

Wayland intentionally restricts global keyboard shortcuts. Whether they can be
registered automatically depends on the desktop/compositor. This package does
not bypass Wayland security or grab keyboard input globally.
