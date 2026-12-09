-- lua/ui/groups/base.lua
local M = {}
local blend = require("ui.util").blend

M.get = function(p, is_transparent)
    -- LOGIC: If transparent=true (from theme meta), use "NONE".
    -- Otherwise, use the theme's background color.
    local bg_main = is_transparent and "NONE" or p.bg

    return {
        -- 1. EDITOR CANVAS
        Normal       = { fg = p.fg, bg = bg_main },
        NormalNC     = { bg = bg_main }, -- Inactive windows
        SignColumn   = { bg = bg_main }, -- Gutter where git signs/errors appear
        EndOfBuffer  = { bg = bg_main }, -- The ~ at end of file

        -- 2. SPLITS & BORDERS
        -- We keep these transparent ("NONE") to avoid ugly blocky lines
        VertSplit    = { fg = p.border, bg = "NONE" },
        WinSeparator = { fg = p.border, bg = "NONE" },

        -- 3. CURSOR & LINES
        Cursor       = { bg = p.cursor, fg = p.bg },
        CursorLine   = { bg = p.bg_highlight },                -- Highlights the line you are on

        LineNr       = { fg = p.fg_subtle },                   -- Standard line numbers
        CursorLineNr = { fg = p.accent_primary, bold = true }, -- Current line number (Gold/Yellow)

        -- 4. STATUSLINE
        -- We clear the background ("NONE") so Lualine can control it fully
        StatusLine   = { bg = "NONE", fg = p.fg_dim },
        StatusLineNC = { bg = "NONE", fg = p.fg_dim },

        -- 5. POPUPS & FLOATING WINDOWS
        -- These usually stay Opaque (Colored) so they don't blend into text behind them
        NormalFloat  = { fg = p.fg, bg = p.bg_popup },
        FloatBorder  = { fg = p.border, bg = p.bg_popup },

        Pmenu        = { bg = p.bg_popup, fg = p.fg_dim },                          -- Autocomplete Menu
        PmenuSel     = { bg = p.bg_highlight, fg = p.accent_primary, bold = true }, -- Selected Item
        PmenuSbar    = { bg = p.bg_popup },                                         -- Scrollbar background
        PmenuThumb   = { bg = p.fg_dim },                                           -- Scrollbar thumb

        -- 6. SEARCH & SELECTION
        Visual       = { bg = p.selection_bg, fg = p.selection_fg },
        Search       = { bg = p.accent_secondary, fg = p.bg, bold = true },
        IncSearch    = { bg = p.accent_primary, fg = p.bg },
        MatchParen   = { fg = p.accent_primary, bold = true, underline = true }, -- Matching brackets ()

        -- 7. MESSAGES & ERROR TEXT
        ErrorMsg     = { fg = p.error, bold = true },
        WarningMsg   = { fg = p.warn, bold = true },
        MoreMsg      = { fg = p.accent_secondary, bold = true },

        -----------------------------------------------------------------
        -- Everything below was previously left to Neovim's built-in
        -- default colours, which ignore your palette (and kept the wrong
        -- light/dark version when switching themes).
        -----------------------------------------------------------------

        -- 8. MORE SEARCH / CURSOR
        CurSearch      = { bg = p.accent_primary, fg = p.bg, bold = true }, -- the match under the cursor
        Substitute     = { bg = p.accent_primary, fg = p.bg },
        CursorColumn   = { bg = p.bg_highlight },
        ColorColumn    = { bg = p.bg_highlight }, -- your C++ 100-col line
        TermCursor     = { bg = p.cursor, fg = p.bg },
        lCursor        = { link = "Cursor" },
        QuickFixLine   = { bg = p.bg_highlight, bold = true },

        -- 9. INVISIBLES & FOLDS (you have `list` on, so these show)
        NonText        = { fg = p.fg_subtle },
        Whitespace     = { fg = p.fg_subtle },
        SpecialKey     = { fg = p.fg_subtle },
        Conceal        = { fg = p.fg_subtle },
        Folded         = { fg = p.fg_dim, bg = p.bg_highlight, italic = true },
        FoldColumn     = { fg = p.fg_subtle, bg = bg_main },

        -- 10. TEXT UI
        Directory      = { fg = p.accent_secondary, bold = true }, -- Oil / Neo-tree folders
        Title          = { fg = p.accent_primary, bold = true },
        Question       = { fg = p.accent_secondary },
        ModeMsg        = { fg = p.fg_dim, bold = true },
        WinBar         = { fg = p.fg_dim, bg = "NONE", bold = true },
        WinBarNC       = { fg = p.fg_subtle, bg = "NONE" },
        TabLine        = { fg = p.fg_dim, bg = p.bg_popup },
        TabLineFill    = { bg = is_transparent and "NONE" or p.bg_popup },
        TabLineSel     = { fg = p.fg, bg = p.bg_highlight, bold = true },
        FloatTitle     = { fg = p.accent_primary, bg = p.bg_popup, bold = true },
        FloatFooter    = { fg = p.fg_dim, bg = p.bg_popup },
        PmenuKind      = { fg = p.keyword, bg = p.bg_popup },
        PmenuExtra     = { fg = p.fg_subtle, bg = p.bg_popup },
        PmenuMatch     = { fg = p.accent_primary, bg = p.bg_popup, bold = true },
        PmenuMatchSel  = { fg = p.accent_primary, bg = p.bg_highlight, bold = true },

        -- 11. SPELLING
        SpellBad       = { sp = p.error, undercurl = true },
        SpellCap       = { sp = p.warn, undercurl = true },
        SpellLocal     = { sp = p.info, undercurl = true },
        SpellRare      = { sp = p.hint, undercurl = true },

        -- 12. DIAGNOSTICS (LSP errors etc.). Signs, floats and virtual
        -- lines link to these automatically.
        DiagnosticError            = { fg = p.error },
        DiagnosticWarn             = { fg = p.warn },
        DiagnosticInfo             = { fg = p.info },
        DiagnosticHint             = { fg = p.hint },
        DiagnosticOk               = { fg = p.git_add },
        DiagnosticUnderlineError   = { sp = p.error, undercurl = true },
        DiagnosticUnderlineWarn    = { sp = p.warn, undercurl = true },
        DiagnosticUnderlineInfo    = { sp = p.info, undercurl = true },
        DiagnosticUnderlineHint    = { sp = p.hint, undercurl = true },
        DiagnosticUnderlineOk      = { sp = p.git_add, undercurl = true },
        -- tinted pill behind inline messages (skipped on transparent themes)
        DiagnosticVirtualTextError = { fg = p.error, bg = not is_transparent and blend(p.error, p.bg, 0.12) or nil },
        DiagnosticVirtualTextWarn  = { fg = p.warn, bg = not is_transparent and blend(p.warn, p.bg, 0.12) or nil },
        DiagnosticVirtualTextInfo  = { fg = p.info, bg = not is_transparent and blend(p.info, p.bg, 0.12) or nil },
        DiagnosticVirtualTextHint  = { fg = p.hint, bg = not is_transparent and blend(p.hint, p.bg, 0.12) or nil },
        DiagnosticVirtualTextOk    = { fg = p.git_add },
        DiagnosticDeprecated       = { sp = p.fg_subtle, strikethrough = true },
        DiagnosticUnnecessary      = { fg = p.fg_subtle },
        LspInlayHint               = { fg = p.fg_subtle, italic = true },
        LspCodeLens                = { fg = p.fg_subtle },
        LspCodeLensSeparator       = { fg = p.border },
        LspReferenceText           = { bg = p.bg_highlight },
        LspReferenceRead           = { bg = p.bg_highlight },
        LspReferenceWrite          = { bg = p.bg_highlight, underline = true },

        -- 13. DIFF & GIT (tinted backgrounds mixed from your git colours)
        DiffAdd        = { bg = blend(p.git_add, p.bg, 0.20) },
        DiffChange     = { bg = blend(p.git_change, p.bg, 0.15) },
        DiffDelete     = { fg = p.git_delete, bg = blend(p.git_delete, p.bg, 0.20) },
        DiffText       = { bg = blend(p.git_change, p.bg, 0.35) },
        Added          = { fg = p.git_add },
        Changed        = { fg = p.git_change },
        Removed        = { fg = p.git_delete },
    }
end

return M
