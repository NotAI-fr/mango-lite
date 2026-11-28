# Staged installation and system setup

Mango Lite configures an **already-installed Arch Linux system**. It does not install Arch, partition or format disks, edit bootloaders, or modify fstab.

## Deployment sequence

1. **Install Arch Linux independently.** Use the normal Arch installation process or archinstall. Do not run `install.sh` from the live installation environment.
2. **Create a normal user** with a working home directory and sudo access. Do not use root for Mango Lite.
3. **Establish networking** and confirm the target system can reach the official Arch repositories.
4. **Clone Mango Lite** into the normal user's home directory.
5. **Run the hardware audit** from the clone: `scripts/hardware-audit.sh`. Review `docs/target-hardware-report.txt`; verify the observed i915 driver, memory, storage, display, Wi-Fi, battery, Bluetooth and touchpad details.
6. **Review the installer plan** with `./install.sh --dry-run`. Choose whether to include `--optional` or `--hardware`; do not include Bluetooth packages unless the hardware audit confirms the controller and Bluetooth is wanted.
7. **Install packages and deploy configuration** with `./install.sh`. It asks before the official package transaction and then installs the user configs. Use `--skip-packages` or `--skip-config` where needed. It honors `XDG_CONFIG_HOME` and `XDG_STATE_HOME` when set.
8. **Launch Mango from a TTY** by logging in as the normal user and running `mango`. First validate the installed config with `mango -c "$HOME/.config/mango/config.conf" -p` (or the matching `$XDG_CONFIG_HOME` path), then check the session.
9. **Test core desktop functions** before changing the login manager: Kitty, Rofi application launcher, Waybar workspaces, wallpaper, clipboard, screenshots, Mako, audio, Wi-Fi, brightness keys, screen lock, idle display power, logout and power menu.
10. **Configure Ly only after Mango works.** Run `scripts/configure-services.sh` separately and review every prompt. It can create a Mango Wayland session descriptor, enable Ly on tty2 while disabling `getty@tty2`, enable NetworkManager, and offer Bluetooth only when a controller is detected. Each system change requires its own confirmation. The service script warns if another common network service is active and never disables it.
11. **Test suspend and resume**, battery reporting, brightness controls, Wi-Fi reconnection and lock behavior on the Lenovo after Ly setup. Keep another TTY available for recovery.

## Installer safety and backups

The installer refuses root, non-Arch systems, a home directory not owned by the current user, and relative XDG config/state paths. It checks pacman/sudo and package metadata, checks selected package conflict/replacement fields against installed packages, and uses a full `pacman -Syu --needed` transaction. If a selected package conflicts with or replaces an installed package, it stops before the transaction for manual review. Pacman still presents its own transaction review; do not approve any proposed removal.

Existing user files replaced by the deployment are backed up under `${XDG_STATE_HOME:-$HOME/.local/state}/mango-lite/install/backups/`. Managed-file inventory and content hashes let the uninstaller restore backups and remove only unmodified project files. Files changed after deployment are preserved. The uninstaller never removes packages or changes services; backups remain in the state directory for manual review. Empty directories are left behind.

The standard installer enables no services and changes no login-manager state. Ly's packaged unit is `ly@tty2.service`; the [Arch Ly package file listing](https://archlinux.org/packages/extra/x86_64/ly/files/) confirms the template unit. The separate setup writes `mango.desktop` with `Exec=mango` under `/usr/share/wayland-sessions` when confirmed. To recover from a failed Ly session, switch to another console with Ctrl+Alt+F3 and restore `getty@tty2.service` as described in [troubleshooting](troubleshooting.md).

The `polkit-gnome` package provides `/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1`; Mango starts it once with `exec_once`. The project does not also run an XDG autostart manager, so it does not launch a second copy from a desktop entry. See the [Arch package file list](https://archlinux.org/packages/extra/x86_64/polkit-gnome/files/).

## Desktop portals and screen sharing

The official `xdg-desktop-portal`, `xdg-desktop-portal-wlr`, and `xdg-desktop-portal-gtk` packages, plus `dbus` for its activation-environment utility, are in the essential manifest. The deployed `portals.conf` prefers GTK for general and file chooser requests and WLR for ScreenCast and Screenshot. Mango's `XDG_CURRENT_DESKTOP=Mango`, session type, and session desktop values are imported into the D-Bus/systemd activation environment once at startup. The WLR portal uses Rofi's dmenu interface to select a screen-sharing output; Slurp remains the selector for direct Grim area screenshots. This config does not establish that portal screen sharing works: test it from an application inside the actual Mango session.

## Optional Luciole file manager

Luciole is not in the essential official package set. `luciole-git` is an AUR package and is never installed automatically. Install an AUR helper yourself, inspect its build recipe, then run `./install.sh --aur-luciole`; the script asks again before invoking an already-installed `yay` or `paru`.

## Rofi on Wayland

The official Arch `rofi` 2.x package includes the Wayland backend, which selects automatically inside a Wayland session; no separate `rofi-wayland` package or forced `-x11` option is used. The existing theme keeps its centered layout, alpha transparency (`transparency: "real"`), typography and palette. Fake transparency and some X11 monitor/window-placement controls are unavailable or limited on Wayland; none are used here. The app launcher uses `rofi -show drun`; wallpaper selection and clipboard history use Rofi's stdin/stdout dmenu interface, with `wl-copy` for clipboard output. The Rofi Wayland backend requires the compositor to implement layer-shell support; Mango is a wlroots compositor. The local Rofi theme parser check passed, but interactive behavior still requires a Mango session on the target.

## Wallpaper

Place images in `~/Pictures/Wallpapers` (PNG, JPG/JPEG, WebP, BMP or TIFF), or set `MANGO_LITE_WALLPAPER_DIR` in the Mango session environment. Super+W opens the filename selector. The selected path is stored under `${XDG_STATE_HOME:-$HOME/.local/state}/mango-lite/wallpaper` and restored at startup. Missing directories and unsupported images are reported without replacing the current wallpaper. Swaybg's non-PNG support depends on installed GdkPixbuf image loaders.

## Compatibility references

- Mango `source`/`exec_once` syntax: [configuration basics](https://github.com/mangowm/mango/wiki/basics)
- Mango input, [rules](https://github.com/mangowm/mango/wiki/rules), [theming](https://github.com/mangowm/mango/wiki/theming), [effects](https://github.com/mangowm/mango/wiki/effects), and [key dispatchers](https://github.com/mangowm/mango/blob/main/docs/bindings/keys.md)
- Arch [Mango package](https://archlinux.org/packages/extra/x86_64/mangowm/) and [Mesa package](https://archlinux.org/packages/extra/x86_64/mesa/)
- Arch [Rofi package](https://archlinux.org/packages/extra/x86_64/rofi/) and upstream [Rofi Wayland notes](https://github.com/davatorium/rofi#wayland-support)
- Current Arch Waybar [`mango/workspaces`](https://man.archlinux.org/man/extra/waybar/waybar-mango-workspaces.5.en) and [`mango/window`](https://man.archlinux.org/man/extra/waybar/waybar-mango-window.5.en) module references
- Arch Ly [package files](https://archlinux.org/packages/extra/x86_64/ly/files/) and [`wlopm` manual](https://man.archlinux.org/man/wlopm.1.en)
- [Portal backend selection format](https://github.com/flatpak/xdg-desktop-portal/blob/main/doc/portals.conf.rst.in) and [WLR portal chooser configuration](https://man.archlinux.org/man/xdg-desktop-portal-wlr.5.en)
