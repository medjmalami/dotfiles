#!/usr/bin/env fish
set -l monitors (hyprctl -j monitors | string collect)
if printf '%s\n' "$monitors" | jq -e 'length == 2 and any(.[]; .name == "HDMI-A-2" and .x != -1920)' >/dev/null
    hyprctl eval 'hl.monitor({ output = "HDMI-A-2", mode = "1920x1080@60", position = "-1920x0", scale = 1 })'
    and hyprctl notify -1 3000 "rgb(7aa2f7)" "External Monitor Detected"
end
