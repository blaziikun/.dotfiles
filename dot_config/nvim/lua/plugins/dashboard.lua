-----------------------------------------------------------
--  Dashboard: start screen (Kirby!)
-----------------------------------------------------------
local config_file = vim.fn.stdpath("config") .. "/init.lua" -- works on every OS

return {
    "nvimdev/dashboard-nvim",
    event = "VimEnter",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
        require("dashboard").setup({
            theme = "doom",
            shortcut_type = "letter",
            change_to_vcs_root = true,
            hide = {
                statusline = false,
                tabline = false,
                winbar = false,
            },
            config = {
                week_header = { enable = false },
                header = {
                    '',
                    '⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣀⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀',
                    '⠀⠀⠀⠀⢀⡤⠖⠋⠉⠉⠉⠉⠙⠲⣦⣀⠀⠀⠀⠀⠀',
                    '⠀⠀⠀⡴⠋⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠻⣦⡀⠀⠀⠀',
                    '⠀⠀⡼⢁⡠⢼⠁⠀⢱⢄⣀⠀⠀⠀⠀⠀⠎⢿⡄⠀⠀',
                    '⠀⣸⠁⠀⣧⣼⠀⠀⣧⣼⠉⠀⠀⠀⠀⠀⠐⢬⣷⠀⠀',
                    '⡼⣿⢀⠀⣿⡟⠀⠀⣿⣿⠀⠀⠀⠀⠀⠀⠀⠀⢹⣧⠀',
                    '⣇⢹⠀⠁⠈⠀⠉⠃⠈⠃⠀⠀⠀⠀⠀⠀⠀⠀⡰⢸⡇',
                    '⠙⢿⣧⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⣏⣈⣉⣤⠿⠁',
                    '⠀⣠⣾⣿⠤⡀⠀⠀⠀⠀⠀⢀⣤⣶⣿⣿⣿⣿⣅⠀⠀',
                    '⢰⣧⣿⣿⣿⣦⣉⡐⠒⠒⢲⣿⣿⣿⣿⣿⣿⣶⣿⣧⠀',
                    '⠘⠿⢿⣿⣿⣿⡿⠿⠛⠿⠿⠿⣿⣿⣿⣿⣿⣿⡿⠟⠀',
                    '⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠉⠁⠀⠀⠀⠀',
                    '',
                    "oh Sayel, you're back!",
                    '',
                },
                center = {
                    { icon = "  ", desc = "Recent files        ", key = "r", key_format = "%s", action = "Telescope oldfiles" },
                    { icon = "  ", desc = "New file            ", key = "n", key_format = "%s", action = "ene | startinsert" },
                    { icon = "  ", desc = "Find file           ", key = "f", key_format = "%s", action = "Telescope find_files" },
                    { icon = "  ", desc = "File browser        ", key = "b", key_format = "%s", action = "Oil" },
                    { icon = "  ", desc = "Config              ", key = "c", key_format = "%s", action = "edit " .. config_file },
                    { icon = "  ", desc = "Quit                ", key = "q", key_format = "%s", action = "qa" },
                },
                footer = {
                    "",
                    "stay swaggy :)",
                    "",
                },
            },
        })

        -- === COLOURS ===
        -- Every theme change wipes all highlights, so re-apply these each time.
        local function colors()
            vim.api.nvim_set_hl(0, "DashboardHeader", { fg = "#ff7eb6", bold = true }) -- Kirby pink (incl. "oh Sayel" line)
            vim.api.nvim_set_hl(0, "DashboardFooter", { fg = "#7fdbff", italic = true })
        end
        colors()
        vim.api.nvim_create_autocmd("ColorScheme", { callback = colors })
    end,
}
