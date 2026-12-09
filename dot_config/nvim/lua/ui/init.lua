-------------------------------------------------------
-- PALETTE THEME LOADER
-------------------------------------------------------
-- colors/<name>.lua calls require("ui").load("<name>"), which builds the
-- theme from lua/ui/palettes/<name>.lua + the shared lua/ui/groups/*.lua.
-------------------------------------------------------
local M = {}

-- require() caches modules; drop the cache so edits to palettes/groups
-- show up the next time a theme loads (no restart needed).
local function fresh(mod)
    package.loaded[mod] = nil
    return require(mod)
end

function M.load(theme_name)
    -- 1. Find the palette
    local ok, palette = pcall(fresh, "ui.palettes." .. theme_name)
    if not ok then
        return vim.notify("Theme " .. theme_name .. " not found!\n" .. tostring(palette), vim.log.levels.ERROR)
    end
    local meta = palette.meta or {}
    local is_transparent = meta.transparent == true

    -- 2. Reset, in this order:
    --    clear -> switch light/dark -> clear again -> set the name.
    --    Clearing again after the switch is what makes Neovim's own default
    --    groups (anything a theme doesn't set) use the right light/dark
    --    version. Previously they kept the old mode's colours when you went
    --    from a dark theme to a light one or vice versa.
    vim.cmd("hi clear")
    vim.o.background = meta.background or "dark"
    vim.cmd("hi clear")
    if vim.fn.exists("syntax_on") == 1 then vim.cmd("syntax reset") end
    vim.o.termguicolors = true
    vim.g.colors_name = theme_name

    -- Real background colour, even for transparent themes. The terminal
    -- background sync (lua/ui/terminal.lua) and nvim-notify use it.
    vim.g.theme_bg = palette.bg

    -- 3. Build the groups
    local groups = {}
    local function merge(t) for k, v in pairs(t) do groups[k] = v end end
    merge(fresh("ui.groups.base").get(palette, is_transparent))
    merge(fresh("ui.groups.syntax").get(palette, is_transparent))
    merge(fresh("ui.groups.plugins").get(palette, is_transparent))

    -- 4. Apply
    for group, settings in pairs(groups) do
        vim.api.nvim_set_hl(0, group, settings)
    end

    -- 5. Terminal colours for :terminal (Python/C++ output etc.)
    M.set_terminal(palette)
end

function M.set_terminal(p)
    vim.g.terminal_color_0  = p.bg_highlight or p.bg
    vim.g.terminal_color_1  = p.error
    vim.g.terminal_color_2  = p.git_add or p.string
    vim.g.terminal_color_3  = p.warn
    vim.g.terminal_color_4  = p.accent_secondary or p.func
    vim.g.terminal_color_5  = p.keyword
    vim.g.terminal_color_6  = p.hint or p.accent_primary
    vim.g.terminal_color_7  = p.fg

    vim.g.terminal_color_8  = p.fg_subtle
    vim.g.terminal_color_9  = p.error
    vim.g.terminal_color_10 = p.git_add or p.string
    vim.g.terminal_color_11 = p.warn
    vim.g.terminal_color_12 = p.accent_secondary or p.func
    vim.g.terminal_color_13 = p.keyword
    vim.g.terminal_color_14 = p.hint or p.accent_primary
    vim.g.terminal_color_15 = p.fg
end

return M
