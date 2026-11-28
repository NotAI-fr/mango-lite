# Installation and maintenance

## Prerequisites

Install Arch Linux independently, create a normal user with sudo access, and establish networking. Mango Lite does not install Arch, partition or format disks, modify bootloaders or fstab, remove packages, or change the login manager automatically.

A fresh Arch system may not include Git. From the normal user session:

```sh
sudo pacman -Syu --needed git
git clone https://github.com/NotAI-fr/mango-lite.git
cd mango-lite
./install.sh
```

Run `./install.sh` as the normal user, never as root. The installer summarizes official packages, required AUR packages, Paru bootstrap, configuration deployment and service changes, then asks for one confirmation. Paru displays its PKGBUILD for review and runs `makepkg -si` without sudo. Paru/pacman keep their interactive package and transaction prompts; inspect proposed removals or replacements and decline unexpected changes. The AUR is community maintained and not officially vetted by Arch.

The installer deploys configs and scripts under XDG config locations, generates native color files from the central palette, and records backups and hashes under `$XDG_STATE_HOME/dotfiles/install` (default `~/.local/state/dotfiles/install`). Paru bootstrap logs and build files use `~/.local/state/paru/logs` and `~/.cache/paru/builds`. These neutral XDG locations contain only installer bookkeeping, package logs or temporary build files. If an existing unrelated config occupies a target, its timestamped backup is retained. On repeat installs, user-modified managed files are preserved and reported.

Firefox is included so Super+R has a browser available. When the shortcut first runs, its helper sets Firefox as the HTTP/HTTPS handler only if neither scheme already has a user default; existing browser preferences are left untouched. `xdg-open` then opens the existing or newly established default browser.

Supported flags:

- `--dry-run`: print the intended plan without system or user-file changes.
- `--skip-packages`: skip Paru and package installation.
- `--skip-config`: skip config and script deployment.
- `--optional`: include optional official packages.
- `--hardware`: include hardware-dependent official packages.

## Upgrade from the older layout

Earlier releases installed runtime scripts in `~/.local/bin/mango-lite/`. The installer migrates only paths listed in the old managed-file inventory. It removes the old active path and keeps any user-modified contents, plus recorded pre-install originals, under the neutral XDG state directory so they can be recovered without leaving the branded runtime directory. Unchanged project copies are removed. New runtime scripts are deployed to `~/.config/mango/scripts/`.

If the legacy runtime path is a symlink, the installer stops before changing the system or user files; inspect the symlink and resolve it manually before retrying.

## First boot

1. Start Mango from a TTY using the Mango session entry, or launch `mango` directly if no session entry is present.
2. Test Kitty, Rofi and Waybar.
3. Check networking, audio, brightness and battery display.
4. Choose a wallpaper; test screenshots and clipboard history.
5. Test lock, logout menu, suspend and resume.
6. Only after Mango works, review `scripts/configure-services.sh` and run its prompted service setup if desired. Ly setup is separate, reversible, and never performed by the main installer.

Return to a TTY with Ctrl+Alt+F2 (the function key can vary by system). Log in there to stop Mango or repair the configuration.

## Palette and scripts

See [configuration maintenance](configuration.md) for editing the palette, regenerating app colors and script locations.

## Uninstall

Run `./uninstall.sh` as the normal user. It uses the recorded inventory and file hashes to restore available backups, remove unchanged project files and preserve modified files. It never removes packages, Paru or services. Empty directories may remain for manual review.

## Validation limits

Static checks and mocked installer simulations are development-environment checks. Mango config parsing, desktop app imports, display effects, and laptop-specific networking, graphics, battery, brightness and suspend behavior must be tested on the target Arch laptop.
