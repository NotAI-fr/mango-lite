#!/usr/bin/env bash
set -Eeuo pipefail
((EUID != 0)) || { echo 'uninstall: run as your normal user, not root.' >&2; exit 1; }
[[ -n ${HOME:-} && $HOME == /* && -d $HOME ]] || { echo 'uninstall: HOME must be an absolute path to an existing directory.' >&2; exit 1; }
[[ $(stat -c '%u' -- "$HOME") == "$EUID" ]] || { echo 'uninstall: HOME is not owned by the current user.' >&2; exit 1; }
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/mango-lite/install"
[[ $STATE_DIR == /* ]] || { echo 'uninstall: XDG_STATE_HOME must be an absolute path.' >&2; exit 1; }
if [[ -e $STATE_DIR ]]; then
  [[ $(stat -c '%u' -- "$STATE_DIR") == "$EUID" ]] || { echo 'uninstall: state directory is not owned by the current user.' >&2; exit 1; }
fi
managed="$STATE_DIR/managed-files"; backup_map="$STATE_DIR/backup-map"; hash_map="$STATE_DIR/installed-hashes"
[[ -f $managed ]] || { echo 'uninstall: no Mango Lite managed-file inventory found.'; exit 0; }
echo 'This removes only inventoried project files and restores recorded backups.'
echo 'Official packages, AUR packages, Paru, services and unrelated files will not be changed.'
printf 'Continue? [y/N] '; read -r answer
[[ $answer == [yY] ]] || { echo 'Uninstall cancelled.'; exit 0; }
declare -A restored=()
declare -A preserved=()
project_hash() { awk -F '|' -v target="$1" '$1 == target { hash=$2 } END { print hash }' "$hash_map" 2>/dev/null; }
if [[ -f $backup_map ]]; then
  while IFS='|' read -r target backup; do
    [[ -n $target && -e $backup ]] || continue
    [[ -n ${restored[$target]+x} ]] && continue
    expected=$(project_hash "$target")
    if [[ -e $target || -L $target ]]; then
      actual=$(sha256sum -- "$target" 2>/dev/null | awk '{print $1}' || true)
      if [[ -n $expected && $actual != "$expected" ]]; then
        preserved["$target"]=1
        printf '  preserved user-edited %s\n' "${target#"$HOME"/}"
        continue
      fi
    fi
    mkdir -p "$(dirname -- "$target")"
    [[ -e $target || -L $target ]] && rm -f -- "$target"
    cp -a -- "$backup" "$target"
    restored["$target"]=1
    printf '  restored %s\n' "${target#"$HOME"/}"
  done < <(tac "$backup_map")
fi
while IFS= read -r target; do
  [[ -n $target ]] || continue
  if [[ -z ${restored[$target]+x} && -z ${preserved[$target]+x} && ( -e $target || -L $target ) ]]; then
    expected=$(project_hash "$target")
    actual=$(sha256sum -- "$target" 2>/dev/null | awk '{print $1}' || true)
    if [[ -n $expected && $actual == "$expected" ]]; then
      rm -f -- "$target"
      printf '  removed %s\n' "${target#"$HOME"/}"
    else
      printf '  preserved modified %s\n' "${target#"$HOME"/}"
    fi
  fi
done <"$managed"
rm -f -- "$managed" "$backup_map" "$hash_map"
echo 'Files removed/restored. Empty directories, packages (including Paru) and services are left for manual review.'
