# Staged installation and system setup

Mango Lite configures an **already-installed Arch Linux system**. It does not install Arch, partition or format disks, edit bootloaders, or modify fstab.

## Deployment sequence

1. **Install Arch Linux independently.** Use the normal Arch installation process or archinstall. Do not run `install.sh` from the live installation environment.
2. **Create a normal user** with a working home directory and sudo access. Do not use root for Mango Lite.
3. **Establish networking** and confirm the target system can reach the official Arch repositories.
4. **Ensure Git is installed**, then clone Mango Lite into the normal user's home directory. On a minimal install without Git, run `sudo pacman -Syu --needed git` first; the repository must be cloned before its installer can run.
5. **Run the hardware audit** from the clone: `scripts/hardware-audit.sh`. Review `docs/target-hardware-report.txt`; verify the observed i915 driver, memory, storage, display, Wi-Fi, battery, Bluetooth and touchpad details.
6. **Optionally preview** the plan with `./install.sh --dry-run`. Choose whether to include `--optional` or `--hardware`; do not include Bluetooth packages unless the hardware audit confirms the controller and Bluetooth is wanted.
7. **Install packages and deploy configuration** with `./install.sh`. After one initial confirmation, it bootstraps Paru if absent, installs the required official and AUR package sets, and deploys the user configs. Package-manager transaction and AUR review prompts still require your review and approval. Use `--skip-packages` or `--skip-config` where needed. It honors `XDG_CONFIG_HOME`, `XDG_STATE_HOME`, and `XDG_CACHE_HOME` when set.
8. **Launch Mango from a TTY** by logging in as the normal user and running `mango`. First validate the installed config with `mango -c "$HOME/.config/mango/config.conf" -p` (or the matching `$XDG_CONFIG_HOME` path), then check the session.
9. **Test core desktop functions** before changing the login manager: Kitty, Rofi application launcher, Waybar workspaces, wallpaper, clipboard, screenshots, Mako, audio, Wi-Fi, brightness keys, screen lock, idle display power, logout and power menu.
10. **Configure Ly only after Mango works.** Run `scripts/configure-services.sh` separately and review every prompt. It can create a Mango Wayland session descriptor, enable Ly on tty2 while disabling `getty@tty2`, enable NetworkManager, and offer Bluetooth only when a controller is detected. Each system change requires its own confirmation. The service script warns if another common network service is active and never disables it.
11. **Test suspend and resume**, battery reporting, brightness controls, Wi-Fi reconnection and lock behavior on the Lenovo after Ly setup. Keep another TTY available for recovery.

## Installer safety and backups

The installer refuses root, non-Arch systems, a home directory not owned by the current user, and relative XDG config/state/cache paths. It prints official packages, required AUR packages, Paru bootstrap, configuration deployment and deferred service changes before asking once whether to begin the selected changes. This confirmation also applies to configuration-only runs with `--skip-packages`. `--dry-run` prints the plan and exits before creating cache/log directories or changing the system. `--skip-packages` skips Paru and every package operation.

If Paru is absent, the installer checks DNS for `aur.archlinux.org`, then runs `sudo pacman -Syu --needed git base-devel` as a full upgrade. It clones the official Paru AUR repository under the user's XDG cache directory, prints its PKGBUILD, and asks the user to confirm review. `makepkg -si` runs as the normal user; it is never invoked through sudo. On success, the temporary Paru build directory is removed and the bootstrap log is retained under `${XDG_STATE_HOME:-$HOME/.local/state}/mango-lite/logs/`. On failure, the log and build directory are retained for inspection and a later rerun.

Once available, Paru handles the official and required AUR package set together using `paru -Syu --needed --review --nouseask --failfast`. This performs a full system upgrade and lets Paru resolve package dependencies. Paru's PKGBUILD review and the normal pacman transaction confirmation remain enabled; `--nouseask` keeps package conflicts on the manual confirmation path, and `--failfast` stops on the first AUR build failure. Inspect any removals, replacements or downgrades and decline unexpected changes. The AUR is community maintained; Arch does not officially vet its packages. Do not approve a PKGBUILD or transaction unless you have reviewed it.

Existing user files replaced by the deployment are backed up under `${XDG_STATE_HOME:-$HOME/.local/state}/mango-lite/install/backups/`. Managed-file inventory and content hashes let the uninstaller restore backups and remove only unmodified project files. Files changed after deployment are preserved. The uninstaller never removes official packages, AUR packages, Paru, or changes services; backups remain in the state directory for manual review. Empty directories are left behind.

The standard installer enables no services and changes no login-manager state. Ly's packaged unit is `ly@tty2.service`; the [Arch Ly package file listing](https://archlinux.org/packages/extra/x86_64/ly/files/) confirms the template unit. The separate setup writes `mango.desktop` with `Exec=mango` under `/usr/share/wayland-sessions` when confirmed. To recover from a failed Ly session, switch to another console with Ctrl+Alt+F3 and restore `getty@tty2.service` as described in [troubleshooting](troubleshooting.md).

The `polkit-gnome` package provides `/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1`; Mango starts it once with `exec_once`. The project does not also run an XDG autostart manager, so it does not launch a second copy from a desktop entry. See the [Arch package file list](https://archlinux.org/packages/extra/x86_64/polkit-gnome/files/).

## Desktop portals and screen sharing

The official `xdg-desktop-portal`, `xdg-desktop-portal-wlr`, and `xdg-desktop-portal-gtk` packages, plus `dbus` for its activation-environment utility, are in the essential manifest. The deployed `portals.conf` prefers GTK for general and file chooser requests and WLR for ScreenCast and Screenshot. Mango's `XDG_CURRENT_DESKTOP=Mango`, session type, and session desktop values are imported into the D-Bus/systemd activation environment once at startup. The WLR portal uses Rofi's dmenu interface to select a screen-sharing output; Slurp remains the selector for direct Grim area screenshots. This config does not establish that portal screen sharing works: test it from an application inside the actual Mango session.

## Required AUR applications

`packages/aur.txt` lists `wlogout` and `luciole-git`. They are installed in the default run through Paru, which is bootstrapped automatically when needed. The installer displays the Paru PKGBUILD during bootstrap and retains Paru's own PKGBUILD review and pacman transaction prompts. Review the package recipes and proposed changes; the AUR is community maintained and is not officially vetted by Arch Linux. No AUR helper is installed as root, and `makepkg` always runs as the normal user.

## Rofi on Wayland

The official Arch `rofi` 2.x package includes the Wayland backend, which selects automatically inside a Wayland session; no separate `rofi-wayland` package or forced `-x11` option is used. The existing theme keeps its centered layout, alpha transparency (`transparency: "real"`), typography and palette. Fake transparency and some X11 monitor/window-placement controls are unavailable or limited on Wayland; none are used here. The app launcher uses `rofi -show drun`; wallpaper selection and clipboard history use Rofi's stdin/stdout dmenu interface, with `wl-copy` for clipboard output. The Rofi Wayland backend requires the compositor to implement layer-shell support; Mango is a wlroots compositor. The local Rofi theme parser check passed, but interactive behavior still requires a Mango session on the target.

## Wallpaper

Place images in `~/Pictures/Wallpapers` (PNG, JPG/JPEG, WebP, BMP or TIFF), or set `MANGO_LITE_WALLPAPER_DIR` in the Mango session environment. Super+W opens the filename selector. The selected path is stored under `${XDG_STATE_HOME:-$HOME/.local/state}/mango-lite/wallpaper` and restored at startup. Missing directories and unsupported images are reported without replacing the current wallpaper. Swaybg's non-PNG support depends on installed GdkPixbuf image loaders.

## Compatibility references

- Paru's [official installation instructions](https://github.com/Morganamilo/paru#installation) and [current man page](https://github.com/Morganamilo/paru/blob/master/man/paru.8)
- Arch Wiki guidance for [reviewing AUR files and building as a normal user](https://wiki.archlinux.org/title/Arch_User_Repository)
- Mango `source`/`exec_once` syntax: [configuration basics](https://github.com/mangowm/mango/wiki/basics)
- Mango input, [rules](https://github.com/mangowm/mango/wiki/rules), [theming](https://github.com/mangowm/mango/wiki/theming), [effects](https://github.com/mangowm/mango/wiki/effects), and [key dispatchers](https://github.com/mangowm/mango/blob/main/docs/bindings/keys.md)
- Arch [Mango package](https://archlinux.org/packages/extra/x86_64/mangowm/) and [Mesa package](https://archlinux.org/packages/extra/x86_64/mesa/)
- Arch [Rofi package](https://archlinux.org/packages/extra/x86_64/rofi/) and upstream [Rofi Wayland notes](https://github.com/davatorium/rofi#wayland-support)
- Current Arch Waybar [`mango/workspaces`](https://man.archlinux.org/man/extra/waybar/waybar-mango-workspaces.5.en) and [`mango/window`](https://man.archlinux.org/man/extra/waybar/waybar-mango-window.5.en) module references
- Arch Ly [package files](https://archlinux.org/packages/extra/x86_64/ly/files/) and [`wlopm` manual](https://man.archlinux.org/man/wlopm.1.en)
- [Portal backend selection format](https://github.com/flatpak/xdg-desktop-portal/blob/main/doc/portals.conf.rst.in) and [WLR portal chooser configuration](https://man.archlinux.org/man/xdg-desktop-portal-wlr.5.en)
