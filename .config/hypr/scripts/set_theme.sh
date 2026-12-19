#!/bin/bash

use_mako=false

# config dirs
cf=$HOME/.config
hypr=$cf/hypr
source "$hypr/scripts/apply_theme.sh" || exit

themes_dir=$hypr/themes
modules=$hypr/modules

rofi=$cf/rofi
#alacritty=$modules/alacritty
#waybar=$modules/waybar

fish=$cf/fish
mako=$cf/mako

current_theme_path() {
	echo "$hypr/themes/$1"
}

set_alacritty() {
	ctp=$(current_theme_path "$1")
	file=$ctp/alacritty.toml
	target=$alacritty/current_theme.toml
	ln -sf "$file" "$target"
}
set_fish() {
	sed -i "s/set -x theme .*$/set -x theme $1/" "$fish/current_theme.fish"
}
set_mako() {
	ctp=$(current_theme_path "$1")
	file=$ctp/mako
	config=$mako/config
	default=$mako/default
	cp "$default" "$config"
	cat "$file" >>"$config"
}
set_rofi() {
	ctp=$(current_theme_path "$1")
	file=$ctp/rofi.rasi
	ln -sf "$file" "$rofi/theme.rasi"
	ln -sf "$file" "$HOME/.config/rofi/theme.rasi"
}
set_theme() {
	apply_hypr_theme "$1" || return
#	set_alacritty "$1"
	set_fish "$1"
	if $use_mako; then
		set_mako "$1"
	fi
	set_rofi "$1"
	apply_desktop_palette "$themes_dir/$1/waybar.css" || return
	if $use_mako; then
		makoctl reload
	fi
	notify-send -t 3000 "Theme" "Set to $1"
}

check_themes_exist() {
	if [ ! -d "$themes_dir" ]; then
		echo "Themes dir not found"
		exit 1
	fi

	if [[ ! "$1" =~ ^[a-zA-Z0-9_-]+$ ]] || [ ! -d "$themes_dir/$1" ] || [ ! -f "$themes_dir/$1.conf" ]; then
		echo
		echo "Theme not found"
		echo
		echo -e "current themes:"
		for dir in "$themes_dir"/*; do
			if [ -d "$dir" ]; then
				echo -e "  \033[35m$(basename "$dir")"
			fi
		done
		exit 1
	fi

	# checks the necessary files
	checks=("$themes_dir/$1/alacritty.toml" "$themes_dir/$1/fish.theme" "$themes_dir/$1/mako" "$themes_dir/$1/rofi.rasi" "$themes_dir/$1/waybar.css")
	for check in "${checks[@]}"; do
		if [ ! -f "$check" ]; then
			echo "Theme missing files"
			exit 1
		fi
	done

}

echo_help() {
	echo
	echo -e "\033[0;34mUsage: set_theme.sh < [theme] | rofi | tui >\033[0m"
	echo
	echo -e "current themes:"
	for dir in "$themes_dir"/*; do
		if [ -d "$dir" ]; then
			echo -e "  \033[35m$(basename "$dir")"
		fi
	done
}

# main

echo_dirs() {
	parent=$themes_dir
	for dir in "$parent"/*; do
		if [ -d "$dir" ]; then
			echo -e "$(basename "$dir")"
		fi
	done
}

if [ -z "$1" ]; then
	echo_help
	exit 0
fi

if [ "$1" == "rofi" ]; then
	themes=$(echo_dirs)
	theme=$(echo -e "$themes" | rofi -dmenu -i -config "$rofi"/config.rasi)
elif [ "$1" == "tui" ]; then
	themes=$(echo_dirs | cat | tr '\n' ' ')
	theme=$(gum filter $themes)
else
	theme=$1
fi

check_themes_exist "$theme"
set_theme "$theme"
