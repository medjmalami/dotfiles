local theme = "tokyonight"

require("conf.env_vars")
require("conf.env_vars_nvidia")
require("conf.startup")
require("conf.monitors")
require("conf.binds")
require("conf.input")
require("conf.layouts")
require("conf.rules")
require("conf.decoration")
-- require("conf.plugin")

hl.config({
    general = {
        col = {
            inactive_border = "rgba(00000000)",
        },
    },
    input = {
        kb_layout = "fr",
    },
})

require("conf.theme").apply(theme)
