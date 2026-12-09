-----------------------------------------------------------
--  Treesitter: real syntax understanding -> better colours
-----------------------------------------------------------
-- This is the `main` branch (a rewrite). setup() does NOT take
-- ensure_installed / highlight anymore:
--   1. .install({...}) downloads + builds the parsers
--   2. vim.treesitter.start() switches highlighting on per file
-- Needs: Neovim 0.12+, tree-sitter-cli, a C compiler.
local parsers = {
    "markdown", "markdown_inline", "latex", "lua", "vim", "vimdoc",
    "bash", "json", "python", "cpp", "c",
}

return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false, -- the plugin doesn't support lazy-loading
    build = ":TSUpdate",
    config = function()
        local ts = require("nvim-treesitter")
        if ts.install and vim.fn.executable("tree-sitter") == 1 then
            ts.install(parsers) -- only installs what's missing
        end

        vim.api.nvim_create_autocmd("FileType", {
            callback = function(ev)
                -- LaTeX: leave highlighting to vimtex (it turns itself off under treesitter)
                if ev.match == "tex" then return end
                -- pcall: quietly skip filetypes with no parser
                pcall(vim.treesitter.start, ev.buf)
            end,
        })
    end,
}
