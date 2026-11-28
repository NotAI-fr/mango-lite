# Mango Lite

A portable Arch Linux + MangoWC adaptation of the i3 setup in `~/dotfiles`. It keeps the black/grey/white palette, familiar FiraMono and JetBrains Mono typography, 8/4px gaps, 3px borders, compact bottom bar, centered translucent Rofi and Kitty's terminal setup. It is intentionally tailored to the existing desktop rather than a general-purpose rice.

The repository is being developed on a different machine from the target Lenovo. The supplied Pentium N4200 / Intel HD 505 and 1366×768 display details are recorded as unverified; RAM, storage, Wi-Fi, battery and Bluetooth have not been assumed. See [the design audit](docs/design-audit.md) and [target hardware notes](docs/target-hardware.md).

## Quick start

This config installer is for an **already-installed Arch Linux system**. It does not install Arch, partition or format disks, edit bootloaders, or modify fstab. First create a normal user with sudo access and establish internet connectivity. Replace `REPOSITORY_URL` with the URL of your clone source once configured.

```sh
sudo pacman -Syu --needed git
git clone REPOSITORY_URL
cd mango-lite
./install.sh --dry-run
./install.sh
```

Run both installer commands as the normal user, not as root. The installer asks before installing official packages, deploys user configuration files, and backs up existing files it replaces. It does not change system services; see [installation notes](docs/installation.md) for the staged first-boot and optional Ly setup.

For an existing clone, the installation commands are:

```sh
./install.sh --dry-run
./install.sh
```

The installer refuses root, checks Arch/pacman/sudo, reviews official package names, uses `pacman -Syu --needed`, asks before package changes, backs up replaced user files, and records its managed files. Use `--skip-packages`, `--skip-config`, `--optional`, or `--hardware` as needed. See [installation notes](docs/installation.md) before enabling system services.

Luciole remains the chosen file manager and is an optional AUR package (`luciole-git`). It is never built automatically and no AUR helper is installed. An existing `yay` or `paru` can be used only with `--aur-luciole` and a second explicit confirmation.

## Components

- Compositor: MangoWC (`mangowm` package, `mango` executable)
- Graphics baseline: Mesa/OpenGL; Intel HD 505 uses the kernel `i915` driver. Intel media acceleration is optional; Vulkan and the Xorg-only `xf86-video-intel` are not included.
- Terminal/launcher/bar/notifications: Kitty, Rofi, Waybar, Mako
- Wallpaper/selector: Swaybg + a small Rofi list selector
- File manager/power/lock/idle: Luciole (optional), wlogout, swaylock, swayidle
- Capture/clipboard: Grim + Slurp; adapted Rofi + cliphist + wl-clipboard
- Portals: GTK file chooser and WLR ScreenCast/Screenshot backend; Rofi output chooser for portal screen sharing
- Audio/network/brightness: PipeWire + WirePlumber, NetworkManager + Rofi/nmcli, brightnessctl
- Login manager: Ly (service changes are separate and prompted)

## Layout

```text
config/{mango,waybar,rofi,kitty,mako,wlogout,swaylock,xdg-desktop-portal,xdg-desktop-portal-wlr}/
packages/{essential,optional,hardware,aur}.txt
scripts/{wallpaper,screenshot,clipboard,volume,brightness,network,...}
docs/{design-audit,installation,keybindings,troubleshooting,target-hardware}.md
install.sh  uninstall.sh
```

Mango's `config.conf` imports `environment.conf`, `appearance.conf`, `input.conf`, `rules.conf`, `binds.conf` and `autostart.conf` with native `source` directives. Five tags reproduce the familiar i3 workspaces. Window blur is off; cached blur is limited to shell layers, animations and shadows are disabled, and transparency stays in Waybar, Rofi, Kitty and Mako.

Waybar uses the current `mango/workspaces` and `mango/window` modules, plus tray, clock, battery, audio, brightness, network and power. Brightness uses a lightweight custom JSON module backed by brightnessctl (10-second refresh, scroll to adjust), not an unverified slider.

The portal backend preferences are installed with the user configs. Rofi provides the WLR screen-output chooser; Slurp remains the direct Grim region selector. Portal screen sharing is not validated until tested in a Mango session.

## Target hardware audit

After Arch is installed on the Lenovo, clone this repository there and run:

```sh
scripts/hardware-audit.sh
```

It writes `docs/target-hardware-report.txt`, omitting device serials, UUIDs, MAC addresses and product keys. Review its findings before choosing `--hardware`; Bluetooth packages are not in the baseline. ZRAM is not preconfigured. Wallpaper formats beyond PNG depend on the installed GdkPixbuf loaders.

## Validation status

Shell syntax validation, Waybar JSON parsing, CSS brace checks, installer dry-run, and an isolated deploy/repeat/uninstall simulation passed in the development workspace. ShellCheck and Mango are unavailable here, so Mango's `mango -c ~/.config/mango/config.conf -p` parser check remains for the target Arch system. Nothing has been run on the target Lenovo. The real package install, Ly session discovery, Waybar's Mango modules, DPMS, Wi-Fi, battery, brightness, audio, suspend/resume and performance need target testing.

See [installation notes](docs/installation.md), [keybindings](docs/keybindings.md), [troubleshooting](docs/troubleshooting.md), and the design audit for the precise mapping from i3.
