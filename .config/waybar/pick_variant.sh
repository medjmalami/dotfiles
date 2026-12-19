#!/bin/bash

waybar_path="$HOME/.config/waybar"
variants=()
for variant in "$waybar_path"/variants/*; do
  if [[ -f "$variant/config.jsonc" && -f "$variant/style.css" ]]; then
    variants+=("${variant##*/}")
  fi
done

if (( ${#variants[@]} == 0 )); then
  printf 'No complete Waybar layouts found\n' >&2
  exit 1
fi

selected=$(printf '%s\n' "${variants[@]}" |
  rofi -dmenu -i -no-custom -format i -p "Waybar layout" -config "$HOME/.config/rofi/config.rasi") || exit "$?"
if [[ ! "$selected" =~ ^[0-9]+$ ]] || (( selected >= ${#variants[@]} )); then
  exit 1
fi

variant="${variants[selected]}"
variant_path="$waybar_path/variants/$variant"
ln -sfnT "$variant_path/config.jsonc" "$waybar_path/config.jsonc" &&
  ln -sfnT "$variant_path/style.css" "$waybar_path/style.css" &&
  "$waybar_path/launch_preferred_output.sh" --once &&
  notify-send "Waybar" "Current variant: $variant"
