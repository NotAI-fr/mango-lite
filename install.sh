#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
DRY_RUN=0 SKIP_PACKAGES=0 SKIP_CONFIG=0 OPTIONAL=0 HARDWARE=0
usage() { cat <<'EOF'
Usage: ./install.sh [--dry-run] [--skip-packages] [--skip-config] [--optional] [--hardware]
  --dry-run        Print the plan without installing packages or changing files.
  --skip-packages  Skip Paru bootstrap and all package installation.
  --skip-config    Skip user configuration deployment.
  --optional       Include optional official packages.
  --hardware       Include hardware-dependent official packages.
EOF
}
while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --skip-packages) SKIP_PACKAGES=1 ;;
    --skip-config) SKIP_CONFIG=1 ;;
    --optional) OPTIONAL=1 ;;
    --hardware) HARDWARE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "install: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done
((EUID != 0)) || { echo 'install: refuse to run as root; use your normal user with sudo.' >&2; exit 1; }
[[ -n ${HOME:-} && $HOME == /* && -d $HOME ]] || { echo 'install: HOME must be an absolute path to an existing directory.' >&2; exit 1; }
home_owner=$(stat -c '%u' -- "$HOME")
[[ $home_owner == "$EUID" ]] || { echo 'install: HOME is not owned by the current user; refusing to deploy files there.' >&2; exit 1; }
CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}
STATE_HOME=${XDG_STATE_HOME:-$HOME/.local/state}
CACHE_HOME=${XDG_CACHE_HOME:-$HOME/.cache}
[[ $CONFIG_HOME == /* && $STATE_HOME == /* && $CACHE_HOME == /* ]] || { echo 'install: XDG config, state and cache paths must be absolute.' >&2; exit 1; }
if ((!DRY_RUN)); then
  [[ -r /etc/arch-release ]] || { echo 'install: only supports an already-installed Arch Linux system.' >&2; exit 1; }
  command -v pacman >/dev/null 2>&1 || { echo 'install: pacman was not found.' >&2; exit 1; }
  command -v sudo >/dev/null 2>&1 || { echo 'install: sudo was not found.' >&2; exit 1; }
fi

official_packages=()
aur_packages=()
read_manifest() {
  local file=$1 destination=$2 line
  local -n result=$destination
  [[ -f $file ]] || { echo "install: missing package manifest: $file" >&2; exit 1; }
  while IFS= read -r line || [[ -n $line ]]; do
    line=${line%%#*}
    line=${line//[[:space:]]/}
    [[ -n $line ]] && result+=("$line")
  done <"$file"
}
read_manifest "$SCRIPT_DIR/packages/essential.txt" official_packages
((OPTIONAL)) && read_manifest "$SCRIPT_DIR/packages/optional.txt" official_packages
((HARDWARE)) && read_manifest "$SCRIPT_DIR/packages/hardware.txt" official_packages
read_manifest "$SCRIPT_DIR/packages/aur.txt" aur_packages

PARU_PRESENT=0
command -v paru >/dev/null 2>&1 && PARU_PRESENT=1
printf '%s\n' 'Mango Lite installation plan'
printf '  OS/user: %s / %s\n' "$(uname -s)" "$(id -un)"
if ((SKIP_PACKAGES)); then
  echo '  Package installation: skipped'
  echo '  Paru bootstrap: skipped (--skip-packages)'
else
  echo "  Official packages (${#official_packages[@]}):"
  printf '    - %s\n' "${official_packages[@]}"
  echo "  Required AUR packages (${#aur_packages[@]}):"
  printf '    - %s\n' "${aur_packages[@]}"
  if ((PARU_PRESENT)); then echo '  Paru bootstrap: skipped (Paru already installed)'; else echo '  Paru bootstrap: install git/base-devel, clone official Paru AUR repo, review PKGBUILD, build as normal user'; fi
fi
if ((SKIP_CONFIG)); then
  echo '  Configuration deployment: skipped'
else
  echo "  User configs: $CONFIG_HOME/{mango,waybar,rofi,kitty,mako,wlogout,swaylock,xdg-desktop-portal,xdg-desktop-portal-wlr}/"
  echo "  Desktop scripts: $CONFIG_HOME/mango/scripts/ (inside the Mango config tree)"
  echo "  Shared palette: $CONFIG_HOME/mango/colors/palette.conf; generated colors are deployed to native app configs"
  echo '  Existing destinations: timestamped backup; inventory in XDG state'
fi
echo '  Services: unchanged; Ly, NetworkManager and Bluetooth remain a separate prompted step'
echo '  Disks, bootloader, fstab and login-manager state: unchanged'
if ((DRY_RUN)); then echo 'Dry run only: no system or user files changed.'; exit 0; fi
if ((!SKIP_PACKAGES || !SKIP_CONFIG)); then
  printf '\nOne confirmation will begin the selected package and configuration changes. Paru/pacman will still ask for their normal transaction and PKGBUILD reviews. Inspect any proposed removals or replacements and decline unexpected changes. Continue? [y/N] '
  IFS= read -r answer || answer=''
  if [[ $answer != [yY] ]]; then echo 'Installation cancelled before system or user-file changes.'; exit 0; fi
fi

run_logged() {
  "$@" 2>&1 | tee -a "$bootstrap_log"
}
run_logged_in() {
  local workdir=$1
  shift
  (cd -- "$workdir" && "$@") 2>&1 | tee -a "$bootstrap_log"
}
bootstrap_paru() {
  ((PARU_PRESENT)) && return 0
  command -v git >/dev/null 2>&1 || { echo 'install: git is required to clone this repository; install git, then rerun.' >&2; return 1; }
  command -v getent >/dev/null 2>&1 || { echo 'install: getent is required for the AUR connectivity check.' >&2; return 1; }
  getent ahosts aur.archlinux.org >/dev/null 2>&1 || { echo 'install: cannot resolve aur.archlinux.org; restore networking and rerun.' >&2; return 1; }

  local cache_root log_root stamp build_dir clone_dir response
  cache_root="$CACHE_HOME/mango-lite"
  log_root="$STATE_HOME/mango-lite/logs"
  mkdir -p -- "$cache_root" "$log_root"
  [[ $(stat -c '%u' -- "$cache_root") == "$EUID" && $(stat -c '%u' -- "$log_root") == "$EUID" ]] || { echo 'install: cache/log directory is not owned by the current user.' >&2; return 1; }
  stamp=$(date +%Y%m%d-%H%M%S)-$$
  bootstrap_log="$log_root/paru-bootstrap-$stamp.log"
  umask 077
  : >"$bootstrap_log"
  echo "Paru bootstrap log: $bootstrap_log"

  printf '\nInstalling Git/build tools with a full system upgrade: sudo pacman -Syu --needed git base-devel\n'
  if ! run_logged sudo pacman -Syu --needed git base-devel; then
    echo 'install: Git/build-tool package transaction failed; review the log and rerun after resolving it.' >&2
    return 1
  fi
  command -v makepkg >/dev/null 2>&1 || { echo 'install: makepkg is still unavailable after installing base-devel.' >&2; return 1; }

  build_dir=$(mktemp -d "$cache_root/paru-build.XXXXXX")
  clone_dir="$build_dir/paru"
  echo "Cloning the official Paru AUR repository into $clone_dir"
  if ! run_logged git clone https://aur.archlinux.org/paru.git "$clone_dir"; then
    echo "install: Paru clone failed; build files and log retained at $build_dir and $bootstrap_log." >&2
    return 1
  fi
  [[ -f $clone_dir/PKGBUILD ]] || { echo "install: cloned Paru repository has no PKGBUILD; review files in $build_dir." >&2; return 1; }
  printf '\nReview the Paru PKGBUILD before building:\n'
  cat -- "$clone_dir/PKGBUILD" | tee -a "$bootstrap_log"
  printf '\nHave you reviewed this PKGBUILD? Build and install Paru with makepkg -si as this normal user? [y/N] '
  IFS= read -r response || response=''
  if [[ $response != [yY] ]]; then
    echo "install: Paru bootstrap stopped at PKGBUILD review; files and log retained at $build_dir and $bootstrap_log." >&2
    return 1
  fi
  printf '\nBuilding Paru as uid %s (makepkg is never run through sudo).\n' "$EUID"
  if ! run_logged_in "$clone_dir" makepkg -si; then
    echo "install: Paru build/install failed; build files and log retained at $build_dir and $bootstrap_log." >&2
    return 1
  fi
  command -v paru >/dev/null 2>&1 || { echo 'install: makepkg completed but paru is not available in PATH.' >&2; return 1; }

  case "$build_dir" in
    "$cache_root"/paru-build.*)
      [[ -d $build_dir && ! -L $build_dir ]] || { echo "install: temporary build directory is missing or unsafe: $build_dir" >&2; return 1; }
      rm -rf -- "$build_dir" || { echo "install: could not clean successful Paru build directory: $build_dir" >&2; return 1; }
      ;;
    *) echo "install: refusing unsafe cleanup path: $build_dir" >&2; return 1 ;;
  esac
  PARU_PRESENT=1
  echo "Paru installed; temporary build files removed. Log retained at $bootstrap_log"
}

if ((!SKIP_PACKAGES)); then
  if ! bootstrap_paru; then exit 1; fi
  printf '\nInstalling the selected official and required AUR packages through Paru.\n'
  printf 'Command: paru -Syu --needed --review --nouseask --failfast'
  printf ' %q' "${official_packages[@]}" "${aur_packages[@]}"
  printf '\n'
  if ! paru -Syu --needed --review --nouseask --failfast "${official_packages[@]}" "${aur_packages[@]}"; then
    echo 'install: Paru package transaction failed or was declined; no configuration deployment was started.' >&2
    exit 1
  fi
else
  echo 'Package installation skipped; Paru was not bootstrapped.'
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
  generated_root=''
  trap 'persist_inventory; rm -f -- "${temp_managed:-}" "${temp_backups:-}" "${temp_hashes:-}"; [[ -z ${generated_root:-} ]] || rm -rf -- "$generated_root"' EXIT
  stamp=$(date +%Y%m%d-%H%M%S)-$$
  is_managed() { grep -Fqx -- "$1" "$temp_managed" 2>/dev/null; }
  previous_hash() { awk -F '|' -v target="$1" '$1 == target { hash=$2 } END { print hash }' "$temp_hashes"; }
  deploy() {
    local source=$1 target=$2 backup backup_relative old_hash current_hash target_owner source_for_copy expanded escaped_config
    source_for_copy=$source
    if grep -Fq '@MANGO_CONFIG_DIR@' "$source"; then
      expanded=$(mktemp "$generated_root/expanded.XXXXXX")
      escaped_config=${CONFIG_HOME//\\/\\\\}
      escaped_config=${escaped_config//&/\\&}
      escaped_config=${escaped_config//|/\\|}
      sed "s|@MANGO_CONFIG_DIR@|$escaped_config/mango|g" "$source" >"$expanded"
      source_for_copy=$expanded
    fi
    mkdir -p "$(dirname -- "$target")"
    if [[ -e $target || -L $target ]]; then
      target_owner=$(stat -c '%u' -- "$target" 2>/dev/null || true)
      [[ $target_owner == "$EUID" ]] || { echo "install: refusing to replace a file not owned by this user: $target" >&2; return 1; }
      old_hash=$(previous_hash "$target")
      current_hash=$(sha256sum -- "$target" 2>/dev/null | awk '{print $1}' || true)
      if is_managed "$target" && [[ -n $old_hash && $current_hash != "$old_hash" ]]; then
        printf '  preserved user-modified managed file %s\n' "${target#"$HOME"/}"
        return 0
      fi
      if ! is_managed "$target" || [[ -n $old_hash && $current_hash != "$old_hash" ]]; then
        backup_relative=${target#/}
        backup="$STATE_DIR/backups/$stamp/$backup_relative"
        mkdir -p "$(dirname -- "$backup")"
        cp -a -- "$target" "$backup"
        printf '%s|%s\n' "$target" "$backup" >>"$temp_backups"
      fi
      [[ -L $target ]] && rm -- "$target"
    fi
    cp -a -- "$source_for_copy" "$target"
    chmod u+rwX,go+rX "$target"
    is_managed "$target" || printf '%s\n' "$target" >>"$temp_managed"
    printf '%s|%s\n' "$target" "$(sha256sum -- "$target" | awk '{print $1}')" >>"$temp_hashes"
    printf '  deployed %s\n' "${target#"$HOME"/}"
  }
  generated_root=$(mktemp -d "${TMPDIR:-/tmp}/mango-lite-colors.XXXXXX")
  effective_palette="$SCRIPT_DIR/colors/palette.conf"
  installed_palette="$CONFIG_HOME/mango/colors/palette.conf"
  if [[ -f $installed_palette ]] && is_managed "$installed_palette"; then
    installed_palette_hash=$(previous_hash "$installed_palette")
    installed_palette_current=$(sha256sum -- "$installed_palette" | awk '{print $1}')
    if [[ -n $installed_palette_hash && $installed_palette_current != "$installed_palette_hash" ]]; then
      effective_palette=$installed_palette
      echo 'Using the edited installed palette to generate application colors.'
    fi
  fi
  MANGO_LITE_PALETTE="$effective_palette" "$SCRIPT_DIR/colors/generate-colors.sh" "$generated_root"
  for app in mango waybar rofi kitty mako wlogout swaylock xdg-desktop-portal xdg-desktop-portal-wlr; do
    while IFS= read -r -d '' source; do
      relative=${source#"$SCRIPT_DIR/config/$app/"}
      case "$app/$relative" in
        mango/colors.conf|kitty/colors.conf|rofi/mango-colors.rasi|waybar/mango-colors.css|mako/colors.conf|mako/config|wlogout/mango-colors.css|swaylock/config) continue ;;
      esac
      deploy "$source" "$CONFIG_HOME/$app/$relative"
    done < <(find "$SCRIPT_DIR/config/$app" -type f -print0 | sort -z)
  done
  while IFS= read -r -d '' source; do
    relative=${source#"$generated_root/"}
    deploy "$source" "$CONFIG_HOME/$relative"
  done < <(find "$generated_root" -type f -print0 | sort -z)
  awk -v color_file="$CONFIG_HOME/mako/colors.conf" '/^include=/ { print "include=" color_file; next } { print }' "$SCRIPT_DIR/config/mako/config" >"$generated_root/mako-config"
  deploy "$generated_root/mako-config" "$CONFIG_HOME/mako/config"
  while IFS= read -r -d '' source; do
    relative=${source#"$SCRIPT_DIR/colors/"}
    deploy "$source" "$CONFIG_HOME/mango/colors/$relative"
  done < <(find "$SCRIPT_DIR/colors" -type f -print0 | sort -z)

  # Retire the old flat script deployment only when it is still the project copy.
  old_prefix="$HOME/.local/bin/mango-lite/"
  while IFS= read -r old_target; do
    [[ $old_target == "$old_prefix"* ]] || continue
    old_hash=$(previous_hash "$old_target")
    old_backup=$(tac "$temp_backups" | awk -F '|' -v target="$old_target" '$1 == target { print $2; exit }')
    if [[ -e $old_target || -L $old_target ]]; then
      current_hash=$(sha256sum -- "$old_target" 2>/dev/null | awk '{print $1}' || true)
      if [[ -n $old_hash && $current_hash == "$old_hash" ]]; then
        if [[ -n $old_backup && -e $old_backup ]]; then
          rm -f -- "$old_target"
          cp -a -- "$old_backup" "$old_target"
          printf '  restored pre-Mango Lite file %s\n' "${old_target#"$HOME"/}"
        else
          rm -f -- "$old_target"
          printf '  removed unchanged old script %s\n' "${old_target#"$HOME"/}"
        fi
      else
        printf '  preserved user-modified old script %s\n' "${old_target#"$HOME"/}"
      fi
    elif [[ -n $old_backup && -e $old_backup ]]; then
      mkdir -p -- "$(dirname -- "$old_target")"
      cp -a -- "$old_backup" "$old_target"
      printf '  restored missing pre-Mango Lite file %s\n' "${old_target#"$HOME"/}"
    fi
    grep -Fvx -- "$old_target" "$temp_managed" >"$temp_managed.new" || true
    mv -- "$temp_managed.new" "$temp_managed"
    awk -F '|' -v target="$old_target" '$1 != target' "$temp_hashes" >"$temp_hashes.new" || true
    mv -- "$temp_hashes.new" "$temp_hashes"
    awk -F '|' -v target="$old_target" '$1 != target' "$temp_backups" >"$temp_backups.new" || true
    mv -- "$temp_backups.new" "$temp_backups"
  done <"$temp_managed"
  rmdir "$HOME/.local/bin/mango-lite" 2>/dev/null || true
  persist_inventory
  rm -rf -- "$generated_root"
  rm -f -- "$temp_managed" "$temp_backups" "$temp_hashes"
  trap - EXIT
  echo "Managed file inventory: $managed"
fi
cat <<'EOF'

Run complete. No services or login-manager settings were changed.
Use scripts/configure-services.sh separately when ready to enable selected services.
Super+Space opens applications; Super+Escape opens the power menu in Mango.
EOF
