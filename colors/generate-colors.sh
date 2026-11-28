#!/usr/bin/env bash
set -Eeuo pipefail

COLOR_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
PALETTE=${MANGO_LITE_PALETTE:-$COLOR_DIR/palette.conf}
TEMPLATES="$COLOR_DIR/apps"
if [[ $COLOR_DIR == */mango/colors ]]; then
  default_output=${COLOR_DIR%/mango/colors}
else
  default_output=${XDG_CONFIG_HOME:-$HOME/.config}
fi
OUTPUT_ROOT=${1:-$default_output}
[[ $OUTPUT_ROOT == /* ]] || { echo 'colors: output root must be an absolute path.' >&2; exit 2; }
[[ -r $PALETTE ]] || { echo "colors: palette is not readable: $PALETTE" >&2; exit 1; }

declare -A values=()
section=''
while IFS= read -r line || [[ -n $line ]]; do
  [[ $line =~ ^[[:space:]]*# ]] && continue
  line=${line//[[:space:]]/}
  [[ -z $line ]] && continue
  if [[ $line =~ ^\[([a-z]+)\]$ ]]; then section=${BASH_REMATCH[1]}; continue; fi
  [[ $line == *=* && -n $section ]] || { echo "colors: malformed palette line: $line" >&2; exit 1; }
  key=${line%%=*}; value=${line#*=}
  [[ $key =~ ^[a-z][a-z0-9_]*$ && $value =~ ^(#[[:xdigit:]]{6}([[:xdigit:]]{2})?|[[:xdigit:]]{6}([[:xdigit:]]{2})?|[[:xdigit:]]{2}|rgba\([0-9, .]+\)|(0|1)(\.[0-9]+)?|0x[[:xdigit:]]{8})$ ]] || {
    echo "colors: invalid palette key/value: $line" >&2; exit 1;
  }
  qualified="$section.$key"
  [[ -z ${values[$qualified]+x} ]] || { echo "colors: duplicate palette key: $qualified" >&2; exit 1; }
  values[$qualified]=$value
done <"$PALETTE"

plain_hex() { local value=${1#\#}; printf '%s' "${value,,}"; }
to_argb() { local value; value=$(plain_hex "$1"); [[ ${#value} == 6 ]] && value+="ff"; printf '0x%s' "$value"; }
to_rgba() {
  local value alpha red green blue
  value=$(plain_hex "$1"); alpha=$2
  [[ ${#value} == 6 ]] || { echo 'colors: rgba source must be #RRGGBB.' >&2; return 1; }
  red=$((16#${value:0:2})); green=$((16#${value:2:2})); blue=$((16#${value:4:2}))
  printf 'rgba(%d, %d, %d, %s)' "$red" "$green" "$blue" "$alpha"
}
values[mango.background_argb]=$(to_argb "${values[base.background]}")
values[mango.border_argb]=$(to_argb "${values[base.border]}")
values[mango.accent_argb]=$(to_argb "${values[base.accent]}")
values[mango.urgent_argb]=$(to_argb "${values[base.urgent]}")
values[waybar.background_rgba]=$(to_rgba "${values[base.background]}" "${values[waybar.bar_opacity]}")
values[waybar.tooltip_rgba]=$(to_rgba "${values[base.background]}" "${values[waybar.tooltip_opacity]}")
values[wlogout.background_rgba]=$(to_rgba "${values[base.background]}" "${values[wlogout.window_opacity]}")
values[wlogout.button_rgba]=$(to_rgba "${values[base.background]}" "${values[wlogout.button_opacity]}")
values[mako.background]="#$(plain_hex "${values[base.background]}")${values[mako.background_opacity]}"
values[swaylock.background]=$(plain_hex "${values[base.background]}")
values[swaylock.inside]="$(plain_hex "${values[base.background]}")${values[swaylock.inside_alpha]}"
values[swaylock.inside_ver]="$(plain_hex "${values[base.background]}")${values[swaylock.inside_ver_alpha]}"
values[swaylock.inside_wrong]="$(plain_hex "${values[base.background]}")${values[swaylock.inside_wrong_alpha]}"
values[swaylock.ring]=$(plain_hex "${values[base.border]}")
values[swaylock.key_highlight]=$(plain_hex "${values[base.accent]}")
values[swaylock.text]=$(plain_hex "${values[base.foreground]}")
values[swaylock.ring_ver]=$(plain_hex "${values[base.accent]}")
values[swaylock.text_ver]=$(plain_hex "${values[base.foreground]}")
values[swaylock.ring_wrong]=$(plain_hex "${values[base.urgent]}")
values[swaylock.text_wrong]=$(plain_hex "${values[base.urgent]}")

render() {
  local template=$1 target=$2 content key value
  content=$(<"$template")
  for key in "${!values[@]}"; do
    value=${values[$key]}
    content=${content//"@$key@"/$value}
  done
  if [[ $content =~ @[a-z_]+\.[a-z0-9_]+@ ]]; then
    echo "colors: unresolved palette token in $template: ${BASH_REMATCH[0]}" >&2
    return 1
  fi
  mkdir -p -- "$(dirname -- "$target")"
  printf '%s\n' "$content" >"$target"
  printf 'generated %s\n' "$target"
}

render "$TEMPLATES/mango.conf.in" "$OUTPUT_ROOT/mango/colors.conf"
render "$TEMPLATES/kitty.conf.in" "$OUTPUT_ROOT/kitty/colors.conf"
render "$TEMPLATES/rofi.rasi.in" "$OUTPUT_ROOT/rofi/mango-colors.rasi"
render "$TEMPLATES/waybar.css.in" "$OUTPUT_ROOT/waybar/mango-colors.css"
render "$TEMPLATES/mako.conf.in" "$OUTPUT_ROOT/mako/colors.conf"
render "$TEMPLATES/wlogout.css.in" "$OUTPUT_ROOT/wlogout/mango-colors.css"
render "$TEMPLATES/swaylock.conf.in" "$OUTPUT_ROOT/swaylock/config"
