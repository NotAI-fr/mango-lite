#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
REPORT=${1:-"$SCRIPT_DIR/../docs/target-hardware-report.txt"}
mkdir -p "$(dirname -- "$REPORT")"
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
section() { printf '\n## %s\n' "$1" >>"$tmp"; }
safe_cmd() { command -v "$1" >/dev/null 2>&1 && "$@" 2>/dev/null || true; }
{
  echo '# Target Laptop Hardware Audit'
  echo "Collected: $(date --iso-8601=seconds)"
  echo 'Privacy: identifiers such as serial numbers, UUIDs, MAC addresses and product keys are intentionally omitted.'
} >"$tmp"
section 'CPU'
if command -v lscpu >/dev/null 2>&1; then lscpu | sed -n -E '/^(Architecture|CPU\(s\)|Model name|Thread\(s\) per core|Core\(s\) per socket|CPU max MHz|CPU min MHz):/p' >>"$tmp"; else echo 'Not detected (lscpu unavailable).' >>"$tmp"; fi
section 'Memory'
safe_cmd free -h | awk 'NR==1 || NR==2 {print}' >>"$tmp"
section 'Graphics and driver'
if command -v lspci >/dev/null 2>&1; then lspci -nn | grep -Ei 'VGA compatible controller|3D controller|Display controller' >>"$tmp" || echo 'No display controller listed.' >>"$tmp"; fi
for device in /sys/class/drm/card[0-9]; do
  [[ -e $device ]] || continue
  driver=$(readlink -f "$device/device/driver" 2>/dev/null || true)
  [[ -n $driver ]] && printf 'Kernel graphics driver: %s\n' "${driver##*/}" >>"$tmp"
done
section 'Storage (device names, capacity and rotational flag only)'
if command -v lsblk >/dev/null 2>&1; then lsblk -e7 -d -o NAME,SIZE,ROTA,TRAN,TYPE >>"$tmp" 2>/dev/null || echo 'Storage details unavailable.' >>"$tmp"; else echo 'Not detected (lsblk unavailable).' >>"$tmp"; fi
section 'Display'
if command -v wlr-randr >/dev/null 2>&1; then wlr-randr | sed -n -E '/^[^[:space:]]+ /p; /^[[:space:]]+[0-9]+x[0-9]+/p' >>"$tmp"
elif command -v xrandr >/dev/null 2>&1; then xrandr --current | sed -n -E '/ connected|^[[:space:]]+[0-9]+x[0-9]+/p' >>"$tmp"
else for modes in /sys/class/drm/card*-*/modes; do [[ -r $modes ]] && { printf '%s: ' "${modes%/modes}"; tr '\n' ' ' <"$modes"; echo; } >>"$tmp"; done; fi
section 'Battery'
found_battery=0
for battery in /sys/class/power_supply/BAT*; do
  [[ -d $battery ]] || continue
  found_battery=1
  printf '%s: ' "${battery##*/}" >>"$tmp"
  for key in status capacity energy_now energy_full power_now; do [[ -r $battery/$key ]] && printf '%s=%s ' "$key" "$(<"$battery/$key")" >>"$tmp"; done
  echo >>"$tmp"
done
((found_battery)) || echo 'No battery detected.' >>"$tmp"
section 'Wi-Fi chipset'
if command -v lspci >/dev/null 2>&1; then lspci -nn | grep -Ei 'Network controller|Wireless|Wi-Fi' >>"$tmp" || true; fi
if command -v lsusb >/dev/null 2>&1; then lsusb | grep -Ei 'wireless|wi-fi|802\.11' >>"$tmp" || true; fi
section 'Bluetooth'
if compgen -G '/sys/class/bluetooth/hci*' >/dev/null; then echo 'Bluetooth controller detected in /sys/class/bluetooth.' >>"$tmp"; else echo 'No Bluetooth controller detected.' >>"$tmp"; fi
section 'Touchpad'
if command -v libinput >/dev/null 2>&1; then
  libinput list-devices 2>/dev/null | awk 'BEGIN{RS="\n\n"} /Touchpad/ {print $0 "\n"}' | sed -E '/^[[:space:]]*Kernel:/d' >>"$tmp"
  grep -q 'Touchpad' "$tmp" || echo 'No touchpad reported by libinput (or libinput unavailable).' >>"$tmp"
else echo 'Not detected (libinput unavailable).' >>"$tmp"; fi
section 'Firmware boot mode and Secure Boot'
[[ -d /sys/firmware/efi ]] && echo 'UEFI boot detected.' >>"$tmp" || echo 'Legacy BIOS boot detected (EFI sysfs path absent).' >>"$tmp"
if command -v mokutil >/dev/null 2>&1; then safe_cmd mokutil --sb-state >>"$tmp"
elif command -v bootctl >/dev/null 2>&1; then safe_cmd bootctl status | grep -Ei 'Secure Boot|Setup Mode' >>"$tmp" || echo 'Secure Boot state unavailable.' >>"$tmp"
else echo 'Secure Boot state not detected (mokutil/bootctl unavailable).' >>"$tmp"; fi
section 'Recommendations from detected values'
ram_kib=$(awk '/^Mem:/ {print $2}' < <(free -k 2>/dev/null) || true)
if [[ $ram_kib =~ ^[0-9]+$ ]] && ((ram_kib < 8388608)); then echo 'RAM is below 8 GiB: consider zram after confirming workload and available storage.' >>"$tmp"; elif [[ $ram_kib =~ ^[0-9]+$ ]]; then echo 'RAM is at least 8 GiB: no zram recommendation from capacity alone.' >>"$tmp"; else echo 'RAM capacity unavailable; no zram recommendation made.' >>"$tmp"; fi
if grep -Eqi 'Intel.*\[8086:' "$tmp"; then
  if grep -q 'Kernel graphics driver: i915' "$tmp"; then
    echo 'Intel graphics is using the kernel i915 driver; no Xorg-only Intel DDX package is needed for this Wayland session.' >>"$tmp"
  else
    echo 'Intel graphics detected; verify the kernel i915 driver is bound. Do not install xf86-video-intel for this Wayland session.' >>"$tmp"
  fi
  echo 'For supported Intel generations, intel-media-driver is an optional VA-API package; verify actual codec support before installing.' >>"$tmp"
fi
if ! grep -q 'Network controller\|Wireless\|Wi-Fi' "$tmp"; then echo 'Wi-Fi chipset was not identified; inspect the laptop physically or collect driver diagnostics.' >>"$tmp"; fi
echo 'Bluetooth package recommendation: install bluez/bluez-utils only if a controller is detected and Bluetooth is wanted.' >>"$tmp"
cp -- "$tmp" "$REPORT"
echo "Hardware audit written to: $REPORT"
