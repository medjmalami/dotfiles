#!/usr/bin/env bash
if [[ $# -ne 1 ]]; then
  printf 'Usage: %s IMAGE\n' "${0##*/}" >&2
  exit 1
fi

source "$HOME/.config/hypr/scripts/apply_theme.sh" || exit
set_desktop_wallpaper "$1"
