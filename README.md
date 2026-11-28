# Mango Lite

A modular, i3-inspired Arch Linux desktop configuration for MangoWC that preserves the existing monochrome design.

## Requirements

- Arch Linux already installed, with a normal user that has sudo access and working internet.
- Git to clone this repository. The installer handles the remaining official packages, including Firefox and the audio mixer, Paru bootstrap and required AUR packages.

## Installation

```sh
sudo pacman -Syu --needed git
git clone https://github.com/NotAI-fr/mango-lite.git
cd mango-lite
./install.sh
```

Run the installer as the normal user, not root. It previews the package and configuration plan, asks once before changes, retains package manager and Paru review prompts, and backs up existing configuration. It does not install Arch or partition disks.

See [detailed installation and maintenance](docs/installation.md).
