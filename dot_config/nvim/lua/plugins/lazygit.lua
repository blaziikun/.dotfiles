-----------------------------------------------------------
--  LazyGit: full git UI in a popup (needs the lazygit app)
-----------------------------------------------------------
return {
    "kdheepak/lazygit.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "LazyGit", "LazyGitConfig", "LazyGitCurrentFile", "LazyGitFilter", "LazyGitFilterCurrentFile" },
    keys = {
        { "<leader>lg", "<cmd>LazyGit<CR>", desc = "LazyGit" },
    },
}
