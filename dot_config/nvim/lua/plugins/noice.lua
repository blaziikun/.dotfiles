-----------------------------------------------------------
--  Noice + Notify: nicer messages, cmdline and popups
-----------------------------------------------------------
return {
    {
        "rcarriga/nvim-notify",
        lazy = false,
        config = function()
            require("notify").setup({
                -- colour the fade animation blends from: follows the theme
                -- (needs a real colour even when the theme is transparent)
                background_colour = function() return require("ui.terminal").bg_hex() end,
            })
            vim.notify = require("notify")
        end,
    },
    {
        "folke/noice.nvim",
        event = "VeryLazy",
        dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
        opts = {},
    },
}
