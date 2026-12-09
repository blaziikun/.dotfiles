-------------------------------------------------------
-- THEME CATALOGUE
-------------------------------------------------------
-- Answers three questions for the pickers:
--   1. which themes are installed?
--   2. what kind is each one?
--   3. which ones go in "My themes" (<leader>cs)?
--
-- Kinds:
--   custom   -> my palette themes  (lua/ui/palettes/<name>.lua + colors/<name>.lua)
--   copy     -> theme files I own   (colors/my-<name>.lua / .vim)
--   built-in -> ships with Neovim
--   plugin   -> from a theme plugin (nightfox, ayu)
--
-- colors/approved.json:
--   order    -> top-to-bottom order of "My themes" (move lines to reorder;
--               anything not listed goes at the bottom)
--   approved -> built-in / plugin themes I want in "My themes"
--   hidden   -> my own themes I DON'T want there (work in progress)
-------------------------------------------------------
local M = {}

local config_dir = vim.fn.stdpath("config")
M.colors_dir     = config_dir .. "/colors"
M.palettes_dir   = config_dir .. "/lua/ui/palettes"
local lists_file = M.colors_dir .. "/approved.json"

local function exists(path)
    return vim.uv.fs_stat(path) ~= nil
end

-------------------------------------------------------
-- 1. Installed themes
-------------------------------------------------------
-- Same list you get from `:colorscheme <Tab>`
function M.installed()
    return vim.fn.getcompletion("", "color")
end

function M.exists(name)
    return vim.tbl_contains(M.installed(), name)
end

-------------------------------------------------------
-- 2. Where a theme lives + what kind it is
-------------------------------------------------------
-- The file `:colorscheme name` loads (mine first, then Neovim + plugins)
function M.source(name)
    for _, ext in ipairs({ "vim", "lua" }) do
        local mine = M.colors_dir .. "/" .. name .. "." .. ext
        if exists(mine) then return mine end
    end
    for _, ext in ipairs({ "vim", "lua" }) do
        local found = vim.api.nvim_get_runtime_file("colors/" .. name .. "." .. ext, false)[1]
        if found then return found end
    end
end

-- My palette file for a custom theme (nil if it isn't one)
function M.palette(name)
    local path = M.palettes_dir .. "/" .. name .. ".lua"
    if exists(path) then return path end
end

function M.kind(name)
    -- normalize = forward slashes everywhere, so Windows' C:\...\ paths compare too
    local norm = vim.fs.normalize
    local src = norm(M.source(name) or "")
    local in_my_colors = vim.startswith(src, norm(M.colors_dir))

    if in_my_colors and M.palette(name) then return "custom" end
    if in_my_colors then return "copy" end
    if vim.startswith(src, norm(vim.env.VIMRUNTIME)) then return "built-in" end
    return "plugin"
end

local function is_mine(kind)
    return kind == "custom" or kind == "copy"
end

-------------------------------------------------------
-- 3. approved.json (approve defaults / hide my own)
-------------------------------------------------------
function M.read_lists()
    local lists = { order = {}, approved = {}, hidden = {} }
    if exists(lists_file) then
        local text = table.concat(vim.fn.readfile(lists_file), "\n")
        local ok, data = pcall(vim.json.decode, text)
        if ok and type(data) == "table" then
            lists.order = data.order or {}
            lists.approved = data.approved or {}
            lists.hidden = data.hidden or {}
        else
            vim.notify("colors/approved.json has a typo (missing comma or quote?)", vim.log.levels.WARN)
        end
    end
    return lists
end

local function write_lists(lists)
    -- `order` keeps MY order; the other two are just sorted A-Z
    table.sort(lists.approved)
    table.sort(lists.hidden)

    local function quoted(names)
        local out = {}
        for _, n in ipairs(names) do table.insert(out, '"' .. n .. '"') end
        return out
    end

    local lines = { "{", '  "order": [' }
    local order = quoted(lists.order)
    for i, name in ipairs(order) do
        table.insert(lines, "    " .. name .. (i < #order and "," or ""))
    end
    table.insert(lines, "  ],")
    table.insert(lines, '  "approved": [' .. table.concat(quoted(lists.approved), ", ") .. "],")
    table.insert(lines, '  "hidden": [' .. table.concat(quoted(lists.hidden), ", ") .. "]")
    table.insert(lines, "}")
    vim.fn.writefile(lines, lists_file)
end

-- Remove `name` if it's in the list, add it if not. Returns true if added.
local function flip(list, name)
    for i, n in ipairs(list) do
        if n == name then
            table.remove(list, i)
            return false
        end
    end
    table.insert(list, name)
    return true
end

-- Ctrl+a in the pickers: approve/unapprove a default, hide/unhide one of mine
function M.toggle(name)
    local lists = M.read_lists()
    local message

    if is_mine(M.kind(name)) then
        message = flip(lists.hidden, name) and ("Hid " .. name) or ("Unhid " .. name)
    else
        message = flip(lists.approved, name) and ("Approved " .. name) or ("Unapproved " .. name)
    end

    write_lists(lists)
    return message
end

-------------------------------------------------------
-- The two lists the pickers show
-------------------------------------------------------
-- Every installed theme, alphabetical
function M.all()
    local lists = M.read_lists()
    local items = {}

    for _, name in ipairs(M.installed()) do
        local kind = M.kind(name)
        local approved = vim.tbl_contains(lists.approved, name)
        local hidden = vim.tbl_contains(lists.hidden, name)

        table.insert(items, {
            name = name,
            kind = kind,
            approved = approved,
            hidden = hidden,
            -- in "My themes"? mine unless hidden, or a default I approved
            mine = (is_mine(kind) and not hidden) or approved,
        })
    end

    table.sort(items, function(a, b) return a.name < b.name end)
    return items
end

-- "My themes": in my `order` first, then anything unlisted
-- (unlisted ones: custom, then copies, then approved defaults, A-Z)
local KIND_ORDER = { custom = 1, copy = 2, ["built-in"] = 3, plugin = 4 }

function M.mine()
    local items = vim.tbl_filter(function(item) return item.mine end, M.all())

    -- position of each theme in my order list (1 = top)
    local position = {}
    for i, name in ipairs(M.read_lists().order) do position[name] = i end

    table.sort(items, function(a, b)
        local pa, pb = position[a.name], position[b.name]
        if pa and pb then return pa < pb end  -- both listed: follow my order
        if pa or pb then return pa ~= nil end -- listed ones go above unlisted
        if KIND_ORDER[a.kind] ~= KIND_ORDER[b.kind] then
            return KIND_ORDER[a.kind] < KIND_ORDER[b.kind]
        end
        return a.name < b.name
    end)
    return items
end

return M
