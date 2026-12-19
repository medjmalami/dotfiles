#!/usr/bin/env bash

wallpaper_dirs=("$HOME/.config/hypr/wallpapers")
if [[ -d "$HOME/Pictures/wallpapers" ]]; then
  wallpaper_dirs+=("$HOME/Pictures/wallpapers")
fi

mapfile -d '' -t wallpapers < <(
  find "${wallpaper_dirs[@]}" -type f \( -iname '*.gif' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) -print0 |
    sort -z
)
if (( ${#wallpapers[@]} == 0 )); then
  printf 'No wallpapers found\n' >&2
  exit 1
fi

selected=$(
  for wallpaper in "${wallpapers[@]}"; do
    printf '%s\0icon\x1f%s\n' "${wallpaper##*/}" "$wallpaper"
  done | rofi -dmenu -i -show-icons -no-custom -format i -p Wallpaper -config "$HOME/.config/rofi/config.rasi"
) || exit "$?"

if [[ "$selected" =~ ^[0-9]+$ ]] && (( selected < ${#wallpapers[@]} )); then
  "$(dirname -- "${BASH_SOURCE[0]}")/set_wallpaper.sh" "${wallpapers[selected]}"
fi
