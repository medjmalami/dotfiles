#!/usr/bin/env bash

case $1 in
"blur")
  hyprctl eval 'hl.config({ decoration = { blur = { enabled = not hl.get_config("decoration.blur.enabled") } } })'
  ;;
"animations")
  hyprctl eval 'hl.config({ animations = { enabled = not hl.get_config("animations.enabled") } })'
  ;;
esac
