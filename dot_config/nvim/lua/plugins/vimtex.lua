-----------------------------------------------------------
--  VimTeX: LaTeX (compile with latexmk, view the PDF)
-----------------------------------------------------------
return {
    "lervag/vimtex",
    ft = { "tex" },
    init = function()
        -- PDF viewer per OS (Skim on Mac, SumatraPDF on Windows, Zathura on Arch)
        if vim.fn.has("mac") == 1 then
            vim.g.vimtex_view_method = "skim"
        elseif vim.fn.has("win32") == 1 then
            vim.g.vimtex_view_method = "sumatrapdf"
        else
            vim.g.vimtex_view_method = "zathura"
        end
        vim.g.vimtex_compiler_method = "latexmk"
        vim.g.vimtex_quickfix_mode = 0
    end,
}
