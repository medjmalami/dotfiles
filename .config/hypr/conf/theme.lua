local theme = {}
local active_accent

function theme.read_accent(path)
    local colors = {}
    for line in io.lines(path) do
        local name, value = line:gsub("#.*$", ""):match("^%s*%$([%w_%-]+)%s*=%s*(.-)%s*$")
        if name then
            colors[name] = value
        end
    end

    local name = "accent"
    while name do
        local value = colors[name]
        assert(value, "Missing or circular color $" .. name .. " in " .. path)
        colors[name] = nil
        name = value:match("^%$([%w_%-]+)$")
        if not name then
            local rgb = value:match("^rgb%((%x+)%)$")
            local rgba = value:match("^rgba%((%x+)%)$") or value:match("^0x(%x+)$")
            assert((rgb and #rgb == 6) or (rgba and #rgba == 8),
                "Invalid accent color in " .. path .. ": " .. value)
            return value
        end
    end
end

function theme.restore_border()
    hl.config({ general = { col = { active_border = active_accent } } })
end

function theme.apply(name)
    local config_dir = assert(package.searchpath("conf.theme", package.path)):match("^(.*)/conf/theme%.lua$")
    active_accent = theme.read_accent(config_dir .. "/themes/" .. name .. ".conf")
    theme.restore_border()
end

return theme
