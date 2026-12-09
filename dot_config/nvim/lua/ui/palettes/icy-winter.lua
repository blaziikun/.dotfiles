-- lua/ui/palettes/icy-winter.lua
-- Base/UI colours from Zed's "Catppuccin Iced Latte (Blur)"; syntax = my Latte picks
return {
    -- Meta Settings
    meta             = {
        background = "light", -- Iced Latte is a LIGHT theme
        transparent = false,  -- SOLID icy white. (true = Ghostty glass, but Ghostty's opacity is
                              -- one setting for every theme, so it goes grey over a dark wallpaper)
    },

    -- Core Palette (Iced Latte Blur = icy blue-white glass)
    bg               = "#e8f4ff", -- Iced glass tint (Zed bg #e8f4ff @ 84%)       (was #eff1f5)
    bg_popup         = "#ddeeff", -- Zed elevated surface                          (was #e6e9ef)
    bg_highlight     = "#d6e7f8", -- CursorLine, a shade deeper than the glass     (was #ccd0da)

    fg               = "#1a3855", -- Deep navy text (Zed)                          (was #4c4f69)
    fg_dim           = "#3a5575", -- Muted navy (Zed)                              (was #6c6f85)
    fg_subtle        = "#5f7a96", -- Comments, line numbers: faded ice blue        (was #9ca0b0)

    border           = "#c2d4e8", -- Soft icy edge                                 (was #bcc0cc)

    -- Syntax Semantics (Frozen Pastels)
    keyword          = "#8839ef", -- Mauve (Deep Purple)
    func             = "#1e66f5", -- Blue (Deep Ice)
    string           = "#40a02b", -- Green (Mint)
    type             = "#179299", -- Teal (Glacier)
    constant         = "#7287fd", -- Lavender
    variable         = "#4c4f69", -- Text (Neutral)

    -- UI Accents & Interaction
    accent_primary   = "#0077ee", -- Zed active line number blue                   (was #04a5e5)
    accent_secondary = "#209fb5", -- Sapphire (Search, Icons)

    cursor           = "#dc8a78", -- Rosewater (Soft contrast cursor)
    selection_bg     = "#c7d1de", -- Zed selection (#7c7f93 @ 30% on the glass)   (was #acb0be)
    selection_fg     = "#1a3855",

    -- Diagnostics (Cooler Warning Tones)
    error            = "#d20f39", -- Red
    warn             = "#df8e1d", -- Yellow
    info             = "#1e66f5", -- Blue
    hint             = "#179299", -- Teal

    -- Markdown Headings (The "Glacier" Gradient)
    h1               = "#1e66f5", -- Deep Blue
    h2               = "#04a5e5", -- Sky
    h3               = "#209fb5", -- Sapphire
    h4               = "#179299", -- Teal
    h5               = "#40a02b", -- Green
    h6               = "#8839ef", -- Mauve

    -- Git Status
    git_add          = "#40a02b", -- Green
    git_change       = "#04a5e5", -- Sky
    git_delete       = "#d20f39", -- Red
}
