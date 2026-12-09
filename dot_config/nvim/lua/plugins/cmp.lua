-----------------------------------------------------------
--  nvim-cmp: the autocomplete dropdown
-----------------------------------------------------------
--   Ctrl+Space open · Tab / Shift+Tab move · Enter confirm
return {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
        "hrsh7th/cmp-nvim-lsp",     -- suggestions from the language server
        "hrsh7th/cmp-buffer",       -- words already in the file
        "hrsh7th/cmp-path",         -- file paths
        "L3MON4D3/LuaSnip",         -- snippet engine (cmp needs one)
        "saadparwaiz1/cmp_luasnip", -- connects LuaSnip to cmp
    },
    config = function()
        local cmp = require("cmp")
        cmp.setup({
            snippet = {
                expand = function(args)
                    require("luasnip").lsp_expand(args.body)
                end,
            },
            mapping = cmp.mapping.preset.insert({
                ["<C-Space>"] = cmp.mapping.complete(),
                ["<CR>"]      = cmp.mapping.confirm({ select = true }),
                ["<Tab>"]     = cmp.mapping.select_next_item(),
                ["<S-Tab>"]   = cmp.mapping.select_prev_item(),
            }),
            sources = cmp.config.sources({
                { name = "nvim_lsp" }, -- LSP first
                { name = "luasnip" },
                { name = "buffer" },
                { name = "path" },
            }),
        })
    end,
}
