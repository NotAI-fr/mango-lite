# Mango Lite

A portable Arch Linux + MangoWC adaptation of the i3 setup in `~/dotfiles`. It keeps the black/grey/white palette, familiar FiraMono and JetBrains Mono typography, 8/4px gaps, 3px borders, compact bottom bar, centered translucent Rofi and Kitty's terminal setup. It is intentionally tailored to the existing desktop rather than a general-purpose rice.

The repository is being developed on a different machine from the target Lenovo. The supplied Pentium N4200 / Intel HD 505 and 1366×768 display details are recorded as unverified; RAM, storage, Wi-Fi, battery and Bluetooth have not been assumed. See [the design audit](docs/design-audit.md) and [target hardware notes](docs/target-hardware.md).

## Quick start

This config installer is for an **already-installed Arch Linux system**. It does not install Arch, partition or format disks, edit bootloaders, or modify fstab. Create a normal user with sudo access and working internet first. A fresh Arch installation may not include Git, so install it before cloning. Replace `https://github.com/NotAI-fr/mango-lite.git` with the repository URL:

```sh
sudo pacman -Syu --needed git
git clone https://github.com/NotAI-fr/mango-lite.git
cd mango-lite
./install.sh
```

Run `install.sh` as the normal user, not root. After one initial confirmation, it handles the remaining official and required AUR packages, including bootstrapping Paru if needed and installing wlogout and Luciole. The Paru PKGBUILD is shown for review and `makepkg -si` runs as the normal user. Sudo is used for package-manager operations; normal package transaction and AUR review prompts remain interactive. The installer then backs up and deploys user configuration. Ly, NetworkManager and Bluetooth service changes remain separate and explicitly prompted; see [installation notes](docs/installation.md).

The AUR is community maintained and its packages are not officially vetted by Arch Linux. Review the PKGBUILDs and package transaction proposals before accepting them. Mango Lite asks Paru to retain its review process and never uses `--noconfirm` or `--skipreview`.

For a no-change preview, run `./install.sh --dry-run`. Use `--skip-packages`, `--skip-config`, `--optional`, or `--hardware` when needed.

## Components

- Compositor: MangoWC (`mangowm` package, `mango` executable)
- Graphics baseline: Mesa/OpenGL; Intel HD 505 uses the kernel `i915` driver. Intel media acceleration is optional; Vulkan and the Xorg-only `xf86-video-intel` are not included.
- Terminal/launcher/bar/notifications: Kitty, Rofi, Waybar, Mako
- Wallpaper/selector: Swaybg + a small Rofi list selector
- File manager/power/lock/idle: Luciole and wlogout (required AUR packages), swaylock, swayidle
- Capture/clipboard: Grim + Slurp; adapted Rofi + cliphist + wl-clipboard
- Portals: GTK file chooser and WLR ScreenCast/Screenshot backend; Rofi output chooser for portal screen sharing
- Audio/network/brightness: PipeWire + WirePlumber, NetworkManager + Rofi/nmcli, brightnessctl
- Login manager: Ly (service changes are separate and prompted)

## Layout

```text
config/{mango,waybar,rofi,kitty,mako,wlogout,swaylock,xdg-desktop-portal,xdg-desktop-portal-wlr}/
packages/{essential,optional,hardware,aur}.txt  # aur.txt lists required AUR applications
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

Local release checks cover Bash syntax, Waybar and wlogout JSON, CSS structure, Rofi theme parsing, installer dry-run, and isolated simulations of Paru bootstrap, existing-Paru detection, package failure, retry, repeat deployment, and backup behavior. Package operations used mocks; no real Paru build, official package transaction, or AUR package installation was performed. ShellCheck and Mango are unavailable here, so Mango's `mango -c ~/.config/mango/config.conf -p` parser check remains for the target Arch system. Nothing has been run on the target Lenovo. The real package install, Ly session discovery, Waybar's Mango modules, DPMS, Wi-Fi, battery, brightness, audio, suspend/resume and performance need target testing.

See [installation notes](docs/installation.md), [keybindings](docs/keybindings.md), [troubleshooting](docs/troubleshooting.md), and the design audit for the precise mapping from i3.
