#!/usr/bin/env bash

source "$HOME/.config/hypr/scripts/apply_theme.sh" || exit

themes=$(echo -e " Tokyonight \n Rosepine \n Nero \n IDX ")
selected_theme=$(echo -e "$themes" | rofi -dmenu -i -config ~/.config/rofi/config.rasi)
fish=~/.config/fish/current_theme.fish
wezterm=~/.config/wezterm/ui.lua
chezmoi=~/.config/chezmoi/chezmoi.toml
nvim=~/.config/nvim/lua/custom/ui.lua

alacritty_theme() {
  local alacritty="$HOME/.config/alacritty"
  local palette="$alacritty/themes/$1.toml"
  if [[ ! -f "$palette" ]]; then
    palette="$HOME/.config/hypr/themes/$1/alacritty.toml"
  fi
  if [[ -d "$alacritty" && -f "$palette" ]]; then
    ln -sfnT "$palette" "$alacritty/current_theme.toml"
  fi
}

rofi_theme() {
  local rofi="$HOME/.config/rofi"
  ln -sfnT "$rofi/themes/$1.rasi" "$rofi/theme.rasi"
}

mako_theme() {
  theme_path=${HOME}/.config/mako/${1}
  default_path=${HOME}/.config/mako/default
  config_path=${HOME}/.config/mako/config
  cp "$default_path" "$config_path"
  cat "$theme_path" >>"$config_path"
  makoctl reload
}

set_ags_theme() {
  if pgrep -x "ags" >/dev/null; then
    ags -r "(await import('file://$HOME/.config/ags/js/settings/theme.js')).setTheme('$1')"
  fi
}

set_theme() {
  local theme="$1"
  local ags_theme="$theme"
  apply_hypr_theme "$1" || return
  apply_desktop_palette "$HOME/.config/waybar/themes/$1.css" || return
  alacritty_theme "$theme" || return
  rofi_theme "$theme" || return
  if [[ -f "$HOME/.config/mako/$1" ]]; then
    mako_theme "$1"
  fi
  case $theme in
  "tokyonight")
    ags_theme=Tokyo
    ;;
  "rosepine")
    ags_theme=RosePine
    ;;
  esac
  set_ags_theme "$ags_theme"

  if [[ -f "$fish" ]]; then
    sed -i "s/set -x theme .*$/set -x theme $theme/" "$fish" || return
  fi
  if [[ -f "$wezterm" ]]; then
    sed -i "s/M.color_scheme = \".*\"/M.color_scheme = \"$theme\"/" "$wezterm" || return
  fi
  if [[ -f "$chezmoi" ]]; then
    sed -i "s/theme = \".*\"/theme = \"$theme\"/" "$chezmoi" || return
  fi
  if [[ -f "$nvim" ]]; then
    sed -i "s/theme = \".*\", -- sed mark/theme = \"$theme\", -- sed mark/" "$nvim"
  fi
}

case $selected_theme in
" Tokyonight ")
  set_theme tokyonight || exit "$?"
  notify-send theme tokyo
  ;;
" Rosepine ")
  set_theme rosepine || exit "$?"
  notify-send theme pine
  ;;
" Nero ")
  set_theme nero || exit "$?"
  notify-send theme nero
  ;;
" IDX ")
  set_theme idx || exit "$?"
  notify-send theme idx
  ;;
esac
