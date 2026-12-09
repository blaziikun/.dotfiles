-------------------------------------------------------
-- FORK: editable copies of themes + live reload
-------------------------------------------------------
-- fork(name, new)  copy any theme under a new name, returns the file to edit
--   custom   -> new palette + 1-line colors stub (a brand new custom theme)
--   copy     -> copy the file
--   built-in -> copy the real file (keeps its comments)
--   plugin   -> snapshot of the loaded colours (ui/export.lua), because
--               plugin theme files are just loaders with no colours in them
--
-- edit(name)       what Ctrl+e and :EditColors do
--   mine     -> open it (custom themes open their palette)
--   not mine -> make my-<name> first, then open that
--
-- setup()          saving a theme file re-applies it straight away
-------------------------------------------------------
local themes = require("ui.themes")
local M = {}

local function read(path)
    return table.concat(vim.fn.readfile(path), "\n")
end

local function write(path, text)
    vim.fn.writefile(vim.split(text, "\n", { plain = true }), path)
end

-- Theme files set their own name inside (`let g:colors_name = 'slate'`).
-- A copy needs its NEW name there, or :colorscheme gets confused.
local function rename_inside(text, old, new)
    local pattern = "(colors_name%s*=%s*)(['\"])" .. vim.pesc(old) .. "%2"
    local renamed, count = text:gsub(pattern, "%1%2" .. new .. "%2")
    return renamed, count > 0
end

-------------------------------------------------------
-- Make a copy
-------------------------------------------------------
function M.fork(name, new)
    new = new or ("my-" .. name)
    if themes.exists(new) then
        error(new .. " already exists, pick another name", 0)
    end
    local kind = themes.kind(name)

    -- 1. Custom theme -> new palette + stub
    if kind == "custom" then
        local palette = read(themes.palette(name)):gsub("palettes/" .. vim.pesc(name), "palettes/" .. new)
        local palette_path = themes.palettes_dir .. "/" .. new .. ".lua"
        write(palette_path, palette)
        write(themes.colors_dir .. "/" .. new .. ".lua", 'require("ui").load("' .. new .. '")')
        return palette_path
    end

    -- 2. My copies + built-ins -> copy the actual file
    --    (not `default`: its colours live inside Neovim itself, the file is empty)
    local src = themes.source(name)
    if src and (kind == "copy" or (kind == "built-in" and name ~= "default")) then
        local text, ok = rename_inside(read(src), name, new)
        if ok then
            local ext = src:match("%.(%w+)$")
            if kind == "built-in" then
                local comment = ext == "vim" and '" ' or "-- "
                text = comment .. "Copied from built-in '" .. name .. "' on " .. os.date("%Y-%m-%d") .. "\n" .. text
            end
            local path = themes.colors_dir .. "/" .. new .. "." .. ext
            write(path, text)
            return path
        end
    end

    -- 3. Plugin themes (+ `default`) -> snapshot of the loaded colours
    local before = vim.g.colors_name
    vim.cmd.colorscheme(name)
    local path = require("ui.export").export(new)
    if before then pcall(vim.cmd.colorscheme, before) end
    return path
end

-------------------------------------------------------
-- Open a theme for editing
-------------------------------------------------------
-- Returns: file to open, theme name to apply
function M.editable(name)
    local kind = themes.kind(name)
    if kind == "custom" then return themes.palette(name), name end
    if kind == "copy" then return themes.source(name), name end

    -- not mine: reuse my-<name> if I already made one, otherwise make it
    local copy = "my-" .. name
    if themes.exists(copy) then return M.editable(copy) end
    return M.fork(name, copy), copy
end

function M.edit(name)
    local ok, path, applied = pcall(M.editable, name)
    if not ok then
        return vim.notify(path, vim.log.levels.ERROR) -- `path` holds the error message
    end

    vim.cmd.colorscheme(applied)
    vim.cmd.edit(vim.fn.fnameescape(path))
    if applied ~= name then
        vim.notify("Made my own copy: " .. applied .. " (from " .. name .. "). Save to re-apply.")
    end
end

-- Look at a theme's original file without being able to change it
function M.view(name)
    local kind = themes.kind(name)
    local path = (kind == "custom") and themes.palette(name) or themes.source(name)
    if not path then
        return vim.notify("No source file found for " .. name, vim.log.levels.WARN)
    end

    vim.cmd.edit(vim.fn.fnameescape(path))
    if kind == "built-in" or kind == "plugin" then
        vim.bo.readonly = true
        vim.bo.modifiable = false
        vim.notify(name .. " source (read-only). :EditColors makes an editable copy.")
    end
end

-------------------------------------------------------
-- Live reload
-------------------------------------------------------
function M.reload(name)
    -- palette themes are require()'d, and require() caches files,
    -- so forget the cached copies first
    for module in pairs(package.loaded) do
        if module:match("^ui%.palettes%.") or module:match("^ui%.groups%.") or module == "ui.util" then
            package.loaded[module] = nil
        end
    end

    local ok, err = pcall(vim.cmd.colorscheme, name)
    if not ok then vim.notify("Theme error: " .. err, vim.log.levels.ERROR) end
end

function M.setup()
    local config_dir = vim.fn.stdpath("config")

    vim.api.nvim_create_autocmd("BufWritePost", {
        group = vim.api.nvim_create_augroup("ThemeLiveReload", { clear = true }),
        pattern = {
            themes.colors_dir .. "/*.vim",
            themes.colors_dir .. "/*.lua",
            themes.palettes_dir .. "/*.lua",
            config_dir .. "/lua/ui/groups/*.lua",
        },
        callback = function(ev)
            local file = vim.fs.normalize(vim.fn.fnamemodify(ev.match, ":p")) -- \ -> / on Windows

            -- groups/ is shared by ALL custom themes -> re-apply whichever is on
            if file:find("/groups/", 1, true) then
                local current = vim.g.colors_name
                if current and themes.kind(current) == "custom" then M.reload(current) end
                return
            end

            -- a theme or palette file -> apply that theme (file name = theme name)
            M.reload(vim.fn.fnamemodify(file, ":t:r"))
        end,
    })
end

return M
