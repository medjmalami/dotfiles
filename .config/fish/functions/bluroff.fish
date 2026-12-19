function bluroff --description 'Disable Hyprland blur'
    hyprctl eval 'hl.config({ decoration = { blur = { enabled = false } } })'
end
