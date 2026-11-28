# Troubleshooting

- **Mango fails to parse config:** from a Wayland-capable Arch install run `mango -c ~/.config/mango/config.conf -p`. Check the installed Mango version against its shipped `/etc/mango/config.conf` and current Mango docs; do not blindly paste newer directives into an older release.
- **No Waybar workspaces/title:** the config uses Waybar's Mango modules (`mango/workspaces`, `mango/window`). Verify the installed Waybar build includes these modules and that it was started inside the Mango session.
- **Rofi fails to open:** the Arch `rofi` package includes the Wayland backend. Confirm `echo "$WAYLAND_DISPLAY"` is non-empty in the session, then run `rofi -show drun` in a terminal.
- **No clipboard history:** verify `wl-paste`, `wl-copy` and `cliphist` exist, and check that the two Wayland watchers were started once by Mango. Do not launch a second clipboard history daemon. Clear history from Super+V if desired.
- **No wallpaper appears:** choose a readable image under `~/Pictures/Wallpapers`, or set `MANGO_LITE_WALLPAPER_DIR`; use `~/.config/mango/scripts/wallpaper/wallpaper restore` for the saved path. `swaybg` can run without any separate wallpaper daemon.
- **Brightness unavailable:** inspect `/sys/class/backlight` and `brightnessctl -l`; some firmware exposes no usable backlight device. Do not hard-code a device before checking the target.
- **Display stays off after suspend:** check `swayidle` logs and confirm `wlopm --on '*'` works inside Mango. `wlopm` uses Wayland output power management; hardware/compositor support still needs testing on the laptop.
- **Network menu empty:** confirm NetworkManager is installed, `NetworkManager.service` was explicitly enabled, Wi-Fi is not blocked (`rfkill list`), and `nmcli device wifi list` sees access points.
- **Ly or Mango login fails:** switch to a different TTY with Ctrl+Alt+F3. Restore getty using the commands in `installation.md`; inspect `journalctl -b -u ly@tty2.service` and test the session descriptor before enabling Ly again.
- **Bluetooth menu not available:** Bluetooth tools are intentionally not part of the baseline; run the hardware audit first and only add BlueZ if a controller is detected and desired.
