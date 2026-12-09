-- lua/ui/palettes/sayu-light.lua
-- The daytime twin of sayel-night: same colour family, darker shades so they
-- stay readable on light glass. (night value -> light value in the comments)
return {
    -- Meta Settings
    meta             = {
        background = "light",
        transparent = true, -- Light glass: Ghostty's blur shows through, tinted by `bg`
    },

    -- Core Palette (Base UI)
    bg               = "#f4f3ef", -- Glass tint: warm off-white       (night #161616)
    bg_popup         = "#eae9e4", -- Pmenu, floating windows           (night #1f1f1f)
    bg_highlight     = "#dedcd6", -- CursorLine, visual selection bg   (night #262626)

    fg               = "#1c1c1c", -- Standard text                     (night #f2f4f8)
    fg_dim           = "#3f4f4f", -- Dimmed text, selection fg         (night #b7cbcb)
    fg_subtle        = "#6e6e6e", -- Comments, line numbers, non-text  (night #5E5E5E)

    border           = "#a9a9a4", -- Window separators, borders        (night #5E5E5E)

    -- Syntax Semantics
    keyword          = "#6b3fa8", -- Purple                            (night #815bb5)
    func             = "#b01fb0", -- Magenta                           (night #ff7eff)
    string           = "#38781a", -- Green                             (night #90d762)
    type             = "#8a4a22", -- Rust/Brown                        (night #97522c)
    constant         = "#2e7a2c", -- Deep Green                        (night #41a83e)
    variable         = "#262626", -- Near-black/Identifier             (night #ececec)

    -- UI Accents & Interaction
    accent_primary   = "#9a5808", -- Active LineNr, Pmenu Selection    (night #eaa549)
    accent_secondary = "#2a6f78", -- Search Matches, Operators         (night #3b8992)

    cursor           = "#c49a00", --                                   (night #e3bf21)
    selection_bg     = "#c8d5da", --                                   (night #4d5e65)
    selection_fg     = "#1c1c1c", --                                   (night #b7cbcb)

    -- Diagnostics (LSP)
    error            = "#c41a1a", --                                   (night #ff1010)
    warn             = "#9a5808", --                                   (night #eaa549)
    info             = "#0c7385", --                                   (night #1dd3ee)
    hint             = "#14795b", --                                   (night #7ff1cb)

    -- Markdown Headings (Gradient)
    h1               = "#2a6f78", -- Teal                              (night #3b8992)
    h2               = "#38781a", -- Green                             (night #90d762)
    h3               = "#14795b", -- Sea Green                         (night #7ff1cb)
    h4               = "#2e7a2c", -- Deep Green                        (night #41a83e)
    h5               = "#9b291c", -- Red                               (night #9b291c)
    h6               = "#1c2a4a", -- Navy                              (night #010921)

    -- Git Status
    git_add          = "#38781a",
    git_change       = "#0c7385",
    git_delete       = "#c41a1a",
}
