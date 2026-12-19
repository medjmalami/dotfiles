#!/bin/bash
pkill mako
swaync &

# echo_color "Setting up wallpaper..." "cyan"
# swww init
# swww img --transition-type grow ~/.config/hypr/background.png
# echo_color "Wallpaper set!" "green"

ln -s "$XDG_RUNTIME_DIR/hypr" /tmp/hypr

hyprctl dispatch 'hl.dsp.exec_cmd("firefox", { workspace = "2 silent" })'
