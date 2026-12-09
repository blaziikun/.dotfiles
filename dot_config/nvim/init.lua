-----------------------------------------------------------
-- Leader Key: <space> (must be set first)
-----------------------------------------------------------
vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

-----------------------------------------------------------
-- Environment Setup
-----------------------------------------------------------
-- Homebrew on PATH (macOS only, so this file also works on Linux)
if vim.fn.has("mac") == 1 then
    vim.env.PATH = "/opt/homebrew/bin:" .. vim.env.PATH
end

-----------------------------------------------------------
-- Core Configuration (options, keymaps, autocmds, plugins, commands)
-----------------------------------------------------------
require("core")

-----------------------------------------------------------
-- Theme
-----------------------------------------------------------
require("ui.fork").setup()      -- saving a theme file re-applies it
require("ui.terminal").setup()  -- terminal bg follows the theme (Ghostty / kitty / WezTerm)
vim.cmd.colorscheme("sayel-night")
