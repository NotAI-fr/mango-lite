#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
DRY_RUN=0 SKIP_PACKAGES=0 SKIP_CONFIG=0 OPTIONAL=0 HARDWARE=0 AUR_LUCIOLE=0
usage() { cat <<'EOF'
Usage: ./install.sh [--dry-run] [--skip-packages] [--skip-config] [--optional] [--hardware] [--aur-luciole]
  --optional     Include optional official packages after package-list review.
  --hardware     Include hardware-dependent official packages after review.
  --aur-luciole  Offer luciole-git via an already-installed yay/paru.
EOF
}
while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --skip-packages) SKIP_PACKAGES=1 ;;
    --skip-config) SKIP_CONFIG=1 ;;
    --optional) OPTIONAL=1 ;;
    --hardware) HARDWARE=1 ;;
    --aur-luciole) AUR_LUCIOLE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "install: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done
((EUID != 0)) || { echo 'install: refuse to run as root; use your normal user with sudo.' >&2; exit 1; }
if ((!DRY_RUN)); then
  [[ -r /etc/arch-release ]] || { echo 'install: only supports an already-installed Arch Linux system.' >&2; exit 1; }
  command -v pacman >/dev/null 2>&1 || { echo 'install: pacman was not found.' >&2; exit 1; }
  command -v sudo >/dev/null 2>&1 || { echo 'install: sudo was not found.' >&2; exit 1; }
fi
[[ -n ${HOME:-} && $HOME == /* && -d $HOME ]] || { echo 'install: HOME must be an absolute path to an existing directory.' >&2; exit 1; }
home_owner=$(stat -c '%u' -- "$HOME")
[[ $home_owner == "$EUID" ]] || { echo 'install: HOME is not owned by the current user; refusing to deploy files there.' >&2; exit 1; }
CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}
STATE_HOME=${XDG_STATE_HOME:-$HOME/.local/state}
[[ $CONFIG_HOME == /* && $STATE_HOME == /* ]] || { echo 'install: XDG_CONFIG_HOME and XDG_STATE_HOME must be absolute paths.' >&2; exit 1; }
packages=()
read_manifest() {
  local file=$1 line
  [[ -f $file ]] || { echo "install: missing package manifest: $file" >&2; exit 1; }
  while IFS= read -r line || [[ -n $line ]]; do
    line=${line%%#*}; line=${line//[[:space:]]/}
    [[ -n $line ]] && packages+=("$line")
  done <"$file"
}
read_manifest "$SCRIPT_DIR/packages/essential.txt"
((OPTIONAL)) && read_manifest "$SCRIPT_DIR/packages/optional.txt"
((HARDWARE)) && read_manifest "$SCRIPT_DIR/packages/hardware.txt"
echo 'Mango Lite installation plan'
printf '  OS/user: %s / %s\n' "$(uname -s)" "$(id -un)"
if ((SKIP_PACKAGES)); then echo '  Packages: skipped'; else
  echo '  Official packages for review:'
  for pkg in "${packages[@]}"; do printf '    - %s\n' "$pkg"; done
fi
if ((SKIP_CONFIG)); then echo '  Configuration: skipped'; else
  echo "  User configs: $CONFIG_HOME/{mango,waybar,rofi,kitty,mako,wlogout,swaylock,xdg-desktop-portal,xdg-desktop-portal-wlr}/"
  echo '  Utility scripts: ~/.local/bin/mango-lite/'
  echo '  Existing destinations: timestamped backup; inventory in XDG state'
fi
((AUR_LUCIOLE)) && echo '  AUR: optional luciole-git offer using an existing helper and separate confirmation'
echo '  Services: unchanged; use scripts/configure-services.sh separately'
echo '  Disks, bootloader, fstab, login-manager state: unchanged'
if ((DRY_RUN)); then echo 'Dry run only: no changes made.'; exit 0; fi
if ((!SKIP_PACKAGES)); then
  printf '\nReview the package list above. Continue with pacman -Syu --needed? [y/N] '
  read -r answer
  if [[ $answer == [yY] ]]; then
    missing=()
    for pkg in "${packages[@]}"; do pacman -Q "$pkg" >/dev/null 2>&1 || missing+=("$pkg"); done
    if ((${#missing[@]})); then
      for pkg in "${missing[@]}"; do
        info=$(LC_ALL=C pacman -Si "$pkg" 2>/dev/null) || { echo "install: unavailable from configured official repos: $pkg" >&2; exit 1; }
        conflicts=$(awk -F: '/^(Conflicts With|Replaces)[[:space:]]*:/ {sub(/^[[:space:]]*/, "", $2); if ($2 != "None") print $2}' <<<"$info")
        for conflict in $conflicts; do
          conflict=${conflict%%[<=>]*}
          if [[ -n $conflict ]] && pacman -Q "$conflict" >/dev/null 2>&1; then
            echo "install: $pkg conflicts with or replaces installed package $conflict; no package transaction was started." >&2
            echo 'Resolve the audio/package conflict manually or rerun with --skip-packages.' >&2
            exit 1
          fi
        done
      done
      sudo pacman -Syu --needed "${missing[@]}"
    else echo 'All selected official packages are installed.'; fi
  else echo 'Official package installation skipped.'; fi
fi
if ((AUR_LUCIOLE)); then
  helper=''
  if command -v yay >/dev/null 2>&1; then helper=yay; elif command -v paru >/dev/null 2>&1; then helper=paru; fi
  if [[ -z $helper ]]; then echo 'AUR skipped: no yay/paru is installed; no helper will be installed.'
  else
    printf 'Use existing %s to install luciole-git? Review its PKGBUILD first. [y/N] ' "$helper"
    read -r answer
    if [[ $answer == [yY] ]]; then "$helper" -S luciole-git; else echo 'AUR installation skipped.'; fi
  fi
fi
if ((!SKIP_CONFIG)); then
  STATE_DIR="$STATE_HOME/mango-lite/install"
  mkdir -p "$STATE_DIR"
  [[ $(stat -c '%u' -- "$STATE_DIR") == "$EUID" ]] || { echo 'install: state directory is not owned by the current user.' >&2; exit 1; }
  mkdir -p "$CONFIG_HOME"
  [[ $(stat -c '%u' -- "$CONFIG_HOME") == "$EUID" ]] || { echo 'install: config directory is not owned by the current user.' >&2; exit 1; }
  managed="$STATE_DIR/managed-files"; backup_map="$STATE_DIR/backup-map"; hash_map="$STATE_DIR/installed-hashes"
  temp_managed=$(mktemp); temp_backups=$(mktemp); temp_hashes=$(mktemp)
  [[ -f $managed ]] && cat "$managed" >"$temp_managed"
  [[ -f $backup_map ]] && cat "$backup_map" >"$temp_backups"
  [[ -f $hash_map ]] && cat "$hash_map" >"$temp_hashes"
  persist_inventory() {
    [[ -f ${temp_managed:-} ]] && awk '!seen[$0]++' "$temp_managed" >"$managed"
    [[ -f ${temp_backups:-} ]] && awk '!seen[$0]++' "$temp_backups" >"$backup_map"
    [[ -f ${temp_hashes:-} ]] && tac "$temp_hashes" | awk -F '|' '!seen[$1]++' | tac >"$hash_map"
  }
  trap 'persist_inventory; rm -f -- "${temp_managed:-}" "${temp_backups:-}" "${temp_hashes:-}"' EXIT
  stamp=$(date +%Y%m%d-%H%M%S)-$$
  is_managed() { grep -Fqx -- "$1" "$temp_managed" 2>/dev/null; }
  previous_hash() { awk -F '|' -v target="$1" '$1 == target { hash=$2 } END { print hash }' "$temp_hashes"; }
  deploy() {
    local source=$1 target=$2 backup
    mkdir -p "$(dirname -- "$target")"
    if [[ -e $target || -L $target ]]; then
      target_owner=$(stat -c '%u' -- "$target" 2>/dev/null || true)
      [[ $target_owner == "$EUID" ]] || { echo "install: refusing to replace a file not owned by this user: $target" >&2; return 1; }
      old_hash=$(previous_hash "$target")
      current_hash=$(sha256sum -- "$target" 2>/dev/null | awk '{print $1}' || true)
      if ! is_managed "$target" || [[ -n $old_hash && $current_hash != "$old_hash" ]]; then
        backup="$STATE_DIR/backups/$stamp/${target#"$HOME"/}"
        mkdir -p "$(dirname -- "$backup")"
        cp -a -- "$target" "$backup"
        printf '%s|%s\n' "$target" "$backup" >>"$temp_backups"
      fi
      [[ -L $target ]] && rm -- "$target"
    fi
    cp -- "$source" "$target"
    chmod u+rwX,go+rX "$target"
    is_managed "$target" || printf '%s\n' "$target" >>"$temp_managed"
    printf '%s|%s\n' "$target" "$(sha256sum -- "$target" | awk '{print $1}')" >>"$temp_hashes"
    printf '  deployed %s\n' "${target#"$HOME"/}"
  }
  for app in mango waybar rofi kitty mako wlogout swaylock xdg-desktop-portal xdg-desktop-portal-wlr; do
    while IFS= read -r -d '' source; do
      relative=${source#"$SCRIPT_DIR/config/$app/"}
      deploy "$source" "$CONFIG_HOME/$app/$relative"
    done < <(find "$SCRIPT_DIR/config/$app" -type f -print0 | sort -z)
  done
  while IFS= read -r -d '' source; do
    deploy "$source" "$HOME/.local/bin/mango-lite/$(basename -- "$source")"
  done < <(find "$SCRIPT_DIR/scripts" -maxdepth 1 -type f ! -name 'configure-services.sh' ! -name 'hardware-audit.sh' -print0 | sort -z)
  chmod u+x "$HOME"/.local/bin/mango-lite/*
  persist_inventory
  rm -f -- "$temp_managed" "$temp_backups" "$temp_hashes"
  trap - EXIT
  echo "Managed file inventory: $managed"
fi
cat <<'EOF'

Run complete. No services or login-manager settings were changed.
Use scripts/configure-services.sh separately when ready to enable selected services.
Super+Space opens applications; Super+Escape opens the power menu in Mango.
EOF
