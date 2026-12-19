function bluron --description 'Enable Hyprland blur'
    hyprctl eval 'hl.config({ decoration = { blur = { enabled = true } } })'
end
