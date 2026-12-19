#!/bin/sh
swayidle -w \
  timeout 160 'temp=$(brightnessctl g); brightnessctl set $((temp / 2))' \
  resume 'temp=$(brightnessctl g); brightnessctl set $((temp * 2))' \
  timeout 300 'hyprlock & sleep 1 && hyprctl dispatch "hl.dsp.dpms({ action = \"disable\" })"' \
  resume 'hyprctl dispatch "hl.dsp.dpms({ action = \"enable\" })"' \
  timeout 600 'systemctl suspend'
