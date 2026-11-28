# Mango Lite keybindings

`Super` means the Windows/Meta key.

| Shortcut | Action |
|---|---|
| Super+Q | Kitty terminal |
| Super+E | Luciole file manager (required AUR install) |
| Super+Space | Rofi application launcher |
| Super+W | Wallpaper selector |
| Super+V | Clipboard history; Enter copies the selected entry, select Clear to wipe history |
| Super+Escape | wlogout menu: lock, suspend, logout, reboot, shutdown |
| Super+L | Lock with swaylock and selected wallpaper |
| Super+S | Select an area, save screenshot and copy the same image to clipboard |
| Super+Shift+S | Select an area and save screenshot |
| Print | Full-screen screenshot |
| Super+C | Close focused window |
| Super+Shift+E | Exit Mango |
| Super+F | Toggle fullscreen |
| Super+Shift+F | Toggle floating |
| Super+Tab | Focus next window |
| Super+1…5 | Select workspace/tag 1…5 |
| Super+Shift+1…5 | Move focused window to workspace/tag 1…5 |
| Super+Arrow | Move focused window in direction (matches i3) |
| Alt+Arrow | Focus window in direction |
| Super+Minus | Toggle scratchpad visibility |
| Super+Shift+Minus | Send focused window to scratchpad |
| Super+Shift+Space | Switch US/German keyboard layout |
| Super+Shift+X | Toggle gaps |
| XF86AudioRaiseVolume / LowerVolume / Mute | Adjust PipeWire output |
| XF86AudioPlay / Next / Previous | Player controls |
| XF86MonBrightnessUp / Down | Change brightness by 5% |

Mango dispatchers use Mango's own syntax; i3 commands are not copied into Mango configuration. The i3 `Super+D` tiled/floating focus mode has no exact equivalent, so Alt+Arrow provides directional focus.
