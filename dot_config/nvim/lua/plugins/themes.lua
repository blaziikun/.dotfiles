-----------------------------------------------------------
--  Theme plugins (the non-custom themes I actually use)
-----------------------------------------------------------
-- nightfox.nvim -> nightfox, duskfox, terafox
-- neovim-ayu    -> ayu-light (my fav default, papermache is based on it)
-- Removing a plugin here removes its themes from the pickers.
-- To keep one forever: <leader>cS -> pick it -> Ctrl+e (makes my own copy).
return {
    { "EdenEast/nightfox.nvim", lazy = false, priority = 1000 },
    { "Shatur/neovim-ayu",      lazy = false, priority = 1000 },
}
