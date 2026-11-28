#!/usr/bin/env bash
set -Eeuo pipefail
((EUID != 0)) || { echo 'service setup: run as your normal user; sudo is requested only for confirmed changes.' >&2; exit 1; }
command -v systemctl >/dev/null 2>&1 || { echo 'service setup requires systemd and systemctl.' >&2; exit 1; }
command -v sudo >/dev/null 2>&1 || { echo 'service setup requires sudo.' >&2; exit 1; }
confirm() { printf '%s [y/N] ' "$1"; read -r reply; [[ $reply == [yY] ]]; }
if confirm 'Create a MangoWC Wayland session descriptor in /usr/share/wayland-sessions?'; then
  session_dir=/usr/share/wayland-sessions; session_file="$session_dir/mango.desktop"
  if [[ -e $session_file ]]; then echo "Existing session descriptor found; leaving $session_file unchanged."
  else
    sudo install -d "$session_dir"
    printf '[Desktop Entry]\nName=MangoWC\nComment=Mango Wayland Compositor\nExec=mango\nType=Application\nDesktopNames=Mango\n' | sudo sh -c 'set -C; cat > /usr/share/wayland-sessions/mango.desktop'
    echo 'Installed MangoWC session descriptor.'
  fi
fi
if confirm 'Enable Ly on tty2 and disable getty@tty2 to avoid a TTY conflict?'; then
  sudo systemctl enable ly@tty2.service
  sudo systemctl disable getty@tty2.service
  echo 'Ly is configured for tty2. Other TTYs remain available for recovery.'
fi
if systemctl is-active --quiet systemd-networkd.service || systemctl is-active --quiet dhcpcd.service || systemctl is-active --quiet iwd.service; then
  echo 'Another common network service is active. Review its role before starting NetworkManager; this script will not disable it.'
fi
if confirm 'Enable and start NetworkManager.service?'; then sudo systemctl enable --now NetworkManager.service; fi
if [[ -d /sys/class/bluetooth ]] && compgen -G '/sys/class/bluetooth/hci*' >/dev/null; then
  if confirm 'Bluetooth controller detected. Enable and start bluetooth.service?'; then sudo systemctl enable --now bluetooth.service; fi
else echo 'No Bluetooth controller detected; Bluetooth service was not offered.'; fi
echo 'No other services were changed. Recovery: Ctrl+Alt+F3; then disable ly@tty2 and re-enable getty@tty2 if necessary.'
