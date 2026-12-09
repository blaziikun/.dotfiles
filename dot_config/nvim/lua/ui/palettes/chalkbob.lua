-- lua/ui/palettes/chalkbob.lua
-- DoodleBob's night twin: white chalk on a blackboard instead of pencil on paper.
-- Same monochrome sketch idea, every grey flipped. (doodelbob value in the comments)
return {
    -- Meta Settings
    meta             = {
        background = "dark",
        transparent = false, -- ChalkBob lives on a blackboard (Opaque)
    },

    -- Core Palette (Blackboard)
    bg               = "#111111", -- Soft black board                    (#ffffff)
    bg_popup         = "#1c1c1c", -- Chalk-dusted board                  (#f2f2f2)
    bg_highlight     = "#262626", -- Faint chalk smudge (CursorLine)     (#e8e8e8)

    fg               = "#f2f2f2", -- White chalk                         (#000000)
    fg_dim           = "#aaaaaa", -- Worn chalk                          (#555555)
    fg_subtle        = "#777777", -- Half-erased lines (Comments)        (#888888)

    border           = "#f2f2f2", -- Bold chalk borders                  (#000000)

    -- Syntax Semantics (The Sketch)
    -- Like DoodleBob: Bold/Italic does the work, not rainbow colours
    keyword          = "#f2f2f2", -- Bold chalk (The Outline)            (#000000)
    func             = "#f2f2f2", -- Chalk                               (#000000)
    string           = "#bbbbbb", -- Lighter chalk pressure              (#444444)
    type             = "#f2f2f2", -- Bold chalk                          (#000000)
    constant         = "#f2f2f2", -- Chalk                               (#000000)
    variable         = "#dddddd", -- Soft chalk                          (#222222)

    -- UI Accents & Interaction
    accent_primary   = "#f2f2f2", -- Everything is chalk                 (#000000)
    accent_secondary = "#666666", -- Grey                                (#999999)

    cursor           = "#f2f2f2", -- The chalk tip                       (#000000)
    selection_bg     = "#3a3a3a", -- Eraser smear                        (#d4d4d4)
    selection_fg     = "#f2f2f2",

    -- Diagnostics (Coloured chalk)
    error            = "#e68a8a", -- Pink chalk                          (#d75f5f)
    warn             = "#e5b25c", -- Yellow chalk                        (#d78700)
    info             = "#7fb3d5", -- Blue chalk                          (#005f87)
    hint             = "#777777", -- Grey                                (#888888)

    -- Markdown Headings (Chalk Pressure Gradient)
    h1               = "#f2f2f2", -- Full pressure                       (#000000)
    h2               = "#dddddd", --                                     (#222222)
    h3               = "#bbbbbb", --                                     (#444444)
    h4               = "#999999", --                                     (#666666)
    h5               = "#777777", --                                     (#888888)
    h6               = "#555555", -- Barely there                        (#aaaaaa)

    -- Git Status (Chalk marks)
    git_add          = "#8fbf8f", -- Grass chalk                         (#5f875f)
    git_change       = "#8fb5d9", -- Sky chalk                           (#5f87af)
    git_delete       = "#e68a8a", -- Pink chalk                          (#d75f5f)
}
