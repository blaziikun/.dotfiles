-----------------------------------------------------------
--  Markdown: in-editor, in-browser and in-terminal previews
-----------------------------------------------------------
return {
    -- [[toc]] / table of contents generator
    { "mzlogin/vim-markdown-toc" },

    -- Renders headings, bold, quotes, code nicely inside nvim
    {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown", "mdx", "rmd" },
        dependencies = { "nvim-tree/nvim-web-devicons", "nvim-treesitter/nvim-treesitter" },
        opts = {
            heading = {
                enabled = true,
                sign = false,
                number = false,
                icons = {},
                backgrounds = { false, false, false, false, false, false },
                style = "inline",
            },
            code = { enabled = true },
            bullet = { icons = { "●", "○", "◆", "•" } },
            quote = { enabled = true, icons = "│" },
            link = { enabled = true, style = "italic" },
        },
    },

    -- :MarkdownPreview -> live preview in the browser
    {
        "iamcco/markdown-preview.nvim",
        -- Downloads the plugin's ready-made server (app/bin), so no node/yarn needed on
        -- Mac, Windows or Arch. The version comes from the plugin's own package.json.
        build = function(plugin)
            local pkg = vim.json.decode(table.concat(vim.fn.readfile(plugin.dir .. "/package.json"), ""))
            local version = "v" .. pkg.version
            local cmd = vim.fn.has("win32") == 1 and { "cmd", "/c", "install.cmd", version } or { "./install.sh", version }
            local res = vim.system(cmd, { cwd = plugin.dir .. "/app", text = true }):wait()
            if res.code ~= 0 then error("markdown-preview download failed:\n" .. (res.stdout or "") .. (res.stderr or "")) end
        end,
        cmd = { "MarkdownPreview", "MarkdownPreviewToggle", "MarkdownPreviewStop" },
        ft = { "markdown" },
        init = function()
            vim.g.mkdp_filetypes = { "markdown" }
            vim.g.mkdp_port = "8170"
            vim.g.mkdp_open_browser = 1
            -- one preview tab for every markdown file: switching files swaps the page
            -- in place instead of closing it (and Safari stays where it is)
            vim.g.mkdp_auto_close = 0
            vim.g.mkdp_combine_preview = 1
            vim.g.mkdp_combine_preview_auto_refresh = 1
            -- browser is chosen per run by :Preview (lua/core/preview.lua); no mkdp_browser here
            -- page colours, mkdp_theme and the css files come from :PreviewTheme (lua/ui/preview_css.lua)
        end,
    },

    -- :Glow -> rendered markdown in a terminal popup
    { "ellisonleao/glow.nvim", cmd = "Glow", opts = {} },
}
