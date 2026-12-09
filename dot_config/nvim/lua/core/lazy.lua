-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out,                            "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)

-- (leader keys are set at the top of init.lua, before this runs)

-- Setup lazy.nvim
require("lazy").setup({
    spec = {
        -- every file in lua/plugins/ is one plugin (or a small group)
        { import = "plugins" },
    },
    -- theme used for the install screen on a brand new machine
    install = { colorscheme = { "sayel-night", "habamax" } },
    -- check for plugin updates in the background (:Lazy update to apply)
    checker = { enabled = true },
})
