# Mango Lite keybindings

`Super` is the Windows/Meta key. Arrow keys apply in all four directions individually as shown. Scripts are installed below `~/.config/mango/scripts/`.

| Shortcut | Action and command |
|---|---|
| Super+R | Open the default browser at a blank page: `xdg-open about:blank`. |
| Super+Shift+R | Reload the Mango config and its sourced modules: Mango `reload_config` dispatcher. |
| Super+Q | Start Kitty. |
| Super+E | Start Luciole through `scripts/utilities/open-files`. |
| Super+Space | Open Rofi's application launcher: `rofi -show drun`. |
| Super+W | Open the wallpaper list: `scripts/wallpaper/wallpaper select`. |
| Super+V | Open clipboard history: `scripts/clipboard/clipboard`. Enter copies a selection; Clear wipes the history. |
| Super+Escape | Open wlogout: lock, logout, suspend, reboot or shut down. |
| Super+L | Lock using `scripts/power/lock` and the selected wallpaper. |
| Super+S | Select an area with Slurp, save it under `~/Pictures/Screenshots`, and copy the image. `scripts/screenshots/screenshot area-clipboard`. |
| Super+Shift+S | Select and save a screenshot area. `scripts/screenshots/screenshot area`. |
| Print | Save a full-screen screenshot. `scripts/screenshots/screenshot full`. |
| Super+C | Close the focused window (`killclient`). |
| Super+F | Toggle fullscreen. |
| Super+Shift+F | Toggle floating mode. |
| Super+Tab | Focus the next window (`focusstack,next`). |
| Super+Minus | Toggle scratchpad visibility. |
| Super+Shift+Minus | Minimize the focused window into the scratchpad. |
| Super+Left | Move the focused window left. |
| Super+Down | Move the focused window down. |
| Super+Up | Move the focused window up. |
| Super+Right | Move the focused window right. |
| Alt+Left | Focus the window to the left. |
| Alt+Down | Focus the window below. |
| Alt+Up | Focus the window above. |
| Alt+Right | Focus the window to the right. |
| Super+1 | Switch to workspace/tag 1. |
| Super+2 | Switch to workspace/tag 2. |
| Super+3 | Switch to workspace/tag 3. |
| Super+4 | Switch to workspace/tag 4. |
| Super+5 | Switch to workspace/tag 5. |
| Super+Shift+1 | Move the focused window to workspace/tag 1. |
| Super+Shift+2 | Move the focused window to workspace/tag 2. |
| Super+Shift+3 | Move the focused window to workspace/tag 3. |
| Super+Shift+4 | Move the focused window to workspace/tag 4. |
| Super+Shift+5 | Move the focused window to workspace/tag 5. |
| Brightness Up key | Increase brightness by 5% with `brightnessctl`. |
| Brightness Down key | Decrease brightness by 5% with `brightnessctl`. |
| Audio Raise key | Increase default PipeWire output by 5%, capped at 150%, with `wpctl`. |
| Audio Lower key | Decrease default PipeWire output by 5% with `wpctl`. |
| Audio Mute key | Toggle default output mute with `wpctl`. |
| Audio Play key | Toggle playback with `playerctl play-pause`. |
| Audio Next key | Skip to the next item with `playerctl next`. |
| Audio Previous key | Return to the previous item with `playerctl previous`. |
| Super+Shift+Space | Toggle media playback with `playerctl play-pause`; preserves the i3 media shortcut. |
| Super+Alt+Space | Cycle configured keyboard layouts (US/German) with Mango's `switch_keyboard_layout`. |
| Super+Shift+X | Toggle window gaps. |

There is no Super+Shift+E quit binding; use wlogout's logout action. Super+X calculator is not bound because the configured Rofi modes are `drun,run,window` and the required calculator mode is not installed.
