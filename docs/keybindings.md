# Keybindings

`Super` is the Windows/Meta key. Runtime scripts are under `~/.config/mango/scripts/`.

| Shortcut | Action |
|---|---|
| Super+R | Open the default browser at a blank page through `scripts/utilities/browser`. Firefox is installed by default and becomes the HTTP/HTTPS default only if no browser preference exists. |
| Super+Shift+R | Reload Mango configuration. |
| Super+Q | Open Kitty. |
| Super+E | Open Luciole using `scripts/utilities/open-files`. |
| Super+Space | Open the Rofi application launcher. |
| Super+W | Open the wallpaper selector using `scripts/wallpaper/wallpaper select`. |
| Super+V | Open clipboard history using `scripts/clipboard/clipboard`. |
| Super+Escape | Open wlogout with lock, logout, suspend, reboot and shutdown actions. |
| Super+L | Lock using `scripts/power/lock` with the selected wallpaper. |
| Super+S | Select a region once with Slurp, capture it once with Grim, save it in `~/Pictures/Screenshots`, then copy that same PNG to the clipboard using `scripts/screenshots/screenshot area-clipboard`. |
| Super+C | Close the focused window. |
| Super+F | Toggle fullscreen. |
| Super+Shift+F | Toggle floating mode. |
| Super+Tab | Focus the next window. |
| Super+Minus | Toggle scratchpad visibility. |
| Super+Shift+Minus | Minimize the focused window into the scratchpad. |
| Super+Left | Focus the window to the left. |
| Super+Down | Focus the window below. |
| Super+Up | Focus the window above. |
| Super+Right | Focus the window to the right. |
| Super+Shift+Left | Move the focused window left. |
| Super+Shift+Down | Move the focused window down. |
| Super+Shift+Up | Move the focused window up. |
| Super+Shift+Right | Move the focused window right. |
| Super+1 | Switch to workspace 1. |
| Super+2 | Switch to workspace 2. |
| Super+3 | Switch to workspace 3. |
| Super+4 | Switch to workspace 4. |
| Super+5 | Switch to workspace 5. |
| Super+Shift+1 | Move the focused window to workspace 1. |
| Super+Shift+2 | Move the focused window to workspace 2. |
| Super+Shift+3 | Move the focused window to workspace 3. |
| Super+Shift+4 | Move the focused window to workspace 4. |
| Super+Shift+5 | Move the focused window to workspace 5. |
| Brightness Up key | Increase brightness by 5% with `brightnessctl`. |
| Brightness Down key | Decrease brightness by 5% with `brightnessctl`. |
| Audio Raise key | Increase the default PipeWire output by 5%, capped at 150%. |
| Audio Lower key | Decrease the default PipeWire output by 5%. |
| Audio Mute key | Toggle mute on the default output. |
| Audio Play key | Toggle playback with `playerctl`. |
| Audio Next key | Skip to the next media item with `playerctl`. |
| Audio Previous key | Return to the previous media item with `playerctl`. |
| Super+Shift+Space | Toggle media playback with `playerctl`. |

There is exactly one screenshot shortcut. It performs a single capture, saves that file and copies the same image. There are no Alt+Arrow, keyboard-layout, calculator, gap-toggle or immediate-quit bindings; use wlogout's logout action to leave Mango.
