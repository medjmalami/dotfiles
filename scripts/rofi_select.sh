#!/usr/bin/env bash

options=(" Theme " " Waybar " " Tmux " " Ags " " rofi ")
icons="$HOME/Documents/nerdfont.txt"
if [[ -r "$icons" ]]; then
  options+=(" icons ")
fi
selected=$(printf '%s\n' "${options[@]}" | rofi -dmenu -i -no-custom -p "Select Option") || exit "$?"

case $selected in
" Theme ")
  # check if $HOME/.config/hypr/scripts/set_theme.sh exists
  if [ -f "$HOME/.config/hypr/scripts/set_theme.sh" ]; then
    "$HOME/.config/hypr/scripts/set_theme.sh" rofi
  else
    echo "set_theme.sh not found in $HOME/.config/hypr/scripts/"
  fi
  ;;
" Waybar ")
  cd "$HOME/.config/waybar" || exit
  "$HOME/.config/waybar/pick_variant.sh"
  ;;
" Ags ")
  notify-send "WIP"
  ;;
" rofi ")
  rofi -show drun
  ;;
" Tmux ")
  "$HOME/scripts/rofi_tmux.sh"
  ;;
" icons ")
  icon=$(rofi -dmenu -i -no-custom <"$icons") || exit "$?"
  printf '%s\n' "$icon" | awk '{print $1}' | wl-copy
  ;;
esac
