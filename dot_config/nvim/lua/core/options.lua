-----------------------------------------------------------
--  Core options
-----------------------------------------------------------
vim.o.number = true
vim.o.relativenumber = false
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.list = true
vim.o.confirm = true

--  Wrapping & line breaking (writing-friendly)
vim.opt.whichwrap:append {
    ["<"] = true, -- backspace
    [">"] = true, -- space
    h = true,     -- normal-mode left
    l = true,     -- normal-mode right
    ["["] = true, -- left arrow wrap
    ["]"] = true, -- right arrow wrap
}

vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true
vim.opt.formatoptions:append("n")
vim.opt.backspace = { "indent", "eol", "start" }

vim.opt.showmode = false
vim.opt.laststatus = 3
vim.opt.termguicolors = true

-- Auto-clear search highlight once you move away (was inside the theme loader)
vim.cmd('packadd! nohlsearch')

--  Indentation (default for every language; after/ftplugin/<lang>.lua can override)
vim.o.expandtab = true -- Tab key inserts spaces
vim.o.shiftwidth = 4   -- >> and auto-indent use 4
vim.o.tabstop = 4      -- a real tab character looks 4 wide
vim.o.softtabstop = 4  -- backspace removes 4 spaces at once

--  Quality of life
vim.o.signcolumn = "yes" -- always show the gutter, so text doesn't jump when errors appear
vim.o.undofile = true    -- undo history survives closing the file
vim.o.splitright = true  -- new vertical splits open on the right
vim.o.splitbelow = true  -- new horizontal splits open below
vim.o.updatetime = 250   -- faster hover/diagnostic updates (default 4000ms)
