-----------------------------------------------------------
--  Telescope: fuzzy finder (files, text, buffers, themes)
-----------------------------------------------------------
-- Keymaps live in core/keymaps.lua (<leader>ff, fg, fb, fh, cs, cS).
-- Which themes the theme pickers show: lua/ui/picker.lua
return {
    "nvim-telescope/telescope.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        {
            -- Faster sorting. Needs `make` + a C compiler, so it skips itself if missing (Windows)
            "nvim-telescope/telescope-fzf-native.nvim",
            build = "make",
            cond = vim.fn.executable("make") == 1,
        },
    },
    config = function()
        local telescope = require("telescope")
        telescope.setup({
            pickers = {
                colorscheme = {
                    enable_preview = true,
                    sorting_strategy = "ascending",
                    sorter = require("telescope.sorters").get_generic_fuzzy_sorter(),
                },
            },
        })
        pcall(telescope.load_extension, "fzf")
    end,
}
