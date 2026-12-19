set_desktop_wallpaper() {
  local wallpaper
  if [[ ! -f "$1" ]]; then
    printf 'Wallpaper file not found: %s\n' "$1" >&2
    return 1
  fi
  wallpaper=$(realpath -e -- "$1") || return
  if ! awww img "$wallpaper" --transition-type grow; then
    printf 'Could not display wallpaper: %s\n' "$wallpaper" >&2
    return 1
  fi
  ln -sfnT "$wallpaper" "$HOME/.config/hypr/background.png"
}

apply_desktop_palette() {
  local config="$HOME/.config"
  ln -sfnT "$1" "$config/waybar/theme.css" || return
  pkill -USR2 -x waybar || true
  if command -v swaync-client >/dev/null && [[ -f "$config/swaync/style.css" ]]; then
    swaync-client --reload-css --skip-wait || true
  fi
}

apply_hypr_theme() {
  local theme="$1"
  local hypr="$HOME/.config/hypr"
  local wallpaper="$hypr/wallpapers/$theme.jpg"

  if [[ ! "$theme" =~ ^[a-zA-Z0-9_-]+$ ]]; then
    printf 'Invalid theme name: %s\n' "$theme" >&2
    return 1
  fi

  if [[ ! -f "$wallpaper" ]]; then
    wallpaper="$hypr/wallpapers/$theme.png"
  fi
  if [[ ! -f "$wallpaper" ]]; then
    printf 'Wallpaper missing for theme %s\n' "$theme" >&2
    return 1
  fi

  lua - "$hypr" "$theme" <<'LUA' || return
local config, name = ...
local theme = dofile(config .. "/conf/theme.lua")
theme.read_accent(config .. "/themes/" .. name .. ".conf")
LUA

  if ! grep -q '^local theme = "[^"]*"$' "$hypr/hyprland.lua" ||
     ! grep -q '^\$theme = ' "$hypr/hyprlock.conf"; then
    printf 'Theme setting missing from Hyprland or Hyprlock config\n' >&2
    return 1
  fi

  set_desktop_wallpaper "$wallpaper" &&
    sed -i "s/^local theme = \"[^\"]*\"$/local theme = \"$theme\"/" "$hypr/hyprland.lua" &&
    sed -i "s/^\$theme = .*/\$theme = $theme/" "$hypr/hyprlock.conf" &&
    hyprctl reload
}
