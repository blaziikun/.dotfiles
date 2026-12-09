-----------------------------------------------------------
--  LSP: language servers (errors, go-to-definition, hover...)
-----------------------------------------------------------
-- :Mason to install more servers. Add them to ensure_installed so a
-- fresh machine gets them automatically.
return {
    "williamboman/mason.nvim",
    dependencies = {
        "williamboman/mason-lspconfig.nvim",
        "neovim/nvim-lspconfig",
        "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
        require("mason").setup()

        -- Tell every server that nvim-cmp can do completion (snippets etc.)
        vim.lsp.config("*", {
            capabilities = require("cmp_nvim_lsp").default_capabilities(),
        })

        -- Installed servers are switched on automatically (mason-lspconfig v2)
        require("mason-lspconfig").setup({
            ensure_installed = { "clangd", "pyright", "matlab_ls" },
        })
    end,
}
