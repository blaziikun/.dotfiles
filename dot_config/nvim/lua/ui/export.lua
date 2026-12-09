-------------------------------------------------------
-- EXPORT: snapshot the current colours into a theme you own
-------------------------------------------------------
-- :ExportColors my-name
--   Writes ~/.config/nvim/colors/my-name.lua from whatever theme is loaded
--   right now (built-in, plugin, or one of yours). The file has no
--   dependencies, so it keeps working if you uninstall the plugin.
--
--   All the colours are pulled into a palette table `c` at the top of the
--   file. To make a variant, export (or copy) it under a new name and edit
--   the hex values there. Everything that uses that colour changes with it.
-------------------------------------------------------
local M = {}

-- Groups to name palette entries after (first match wins for each colour).
local NAMED = {
    { "Normal", "bg", "bg" }, { "Normal", "fg", "fg" },
    { "Comment", "fg", "comment" }, { "String", "fg", "string" },
    { "Function", "fg", "func" }, { "Keyword", "fg", "keyword" },
    { "Statement", "fg", "statement" }, { "Type", "fg", "type" },
    { "Constant", "fg", "constant" }, { "Number", "fg", "number" },
    { "Identifier", "fg", "identifier" }, { "Special", "fg", "special" },
    { "PreProc", "fg", "preproc" }, { "Operator", "fg", "operator" },
    { "Delimiter", "fg", "delimiter" }, { "Title", "fg", "title" },
    { "CursorLine", "bg", "cursorline" }, { "Visual", "bg", "visual" },
    { "NormalFloat", "bg", "float" }, { "Pmenu", "bg", "popup" },
    { "PmenuSel", "bg", "popup_sel" }, { "LineNr", "fg", "linenr" },
    { "CursorLineNr", "fg", "cursorlinenr" }, { "WinSeparator", "fg", "border" },
    { "Search", "bg", "search" }, { "IncSearch", "bg", "incsearch" },
    { "StatusLine", "bg", "statusline" }, { "Directory", "fg", "directory" },
    { "DiagnosticError", "fg", "error" }, { "DiagnosticWarn", "fg", "warn" },
    { "DiagnosticInfo", "fg", "info" }, { "DiagnosticHint", "fg", "hint" },
    { "DiffAdd", "bg", "diff_add" }, { "DiffChange", "bg", "diff_change" },
    { "DiffDelete", "bg", "diff_delete" }, { "DiffText", "bg", "diff_text" },
}
local COLOR_KEYS = { "fg", "bg", "sp" }
local SKIP_KEYS = { cterm = true, ctermfg = true, ctermbg = true }

local function hex(n) return ("#%06x"):format(n) end

local function ident(s)
    s = s:gsub("^@", ""):gsub("%u", function(ch) return "_" .. ch:lower() end)
    s = s:gsub("[^%w]+", "_"):gsub("_+", "_"):gsub("^_", ""):gsub("_$", "")
    return s
end

function M.export(name)
    local source = vim.g.colors_name or "unknown"
    local hls = vim.api.nvim_get_hl(0, {})
    local groups = vim.tbl_keys(hls)
    table.sort(groups)

    -- 1. Build the palette: one entry per unique colour.
    local by_hex, palette, used = {}, {}, {}
    local function add(h, label)
        if by_hex[h] then return end
        local key, i = label, 2
        while used[key] do key, i = label .. "_" .. i, i + 1 end
        used[key] = true
        by_hex[h] = key
        table.insert(palette, { key = key, hex = h, from = label })
    end
    for _, spec in ipairs(NAMED) do
        local ok, def = pcall(vim.api.nvim_get_hl, 0, { name = spec[1], link = false })
        if ok and def[spec[2]] then add(hex(def[spec[2]]), spec[3]) end
    end
    for _, g in ipairs(groups) do
        for _, k in ipairs(COLOR_KEYS) do
            local v = hls[g][k]
            if v then add(hex(v), ident(g) .. "_" .. k) end
        end
    end
    local term = {}
    for i = 0, 15 do
        local tc = vim.g["terminal_color_" .. i]
        if type(tc) == "string" and tc:match("^#%x%x%x%x%x%x$") then
            tc = tc:lower()
            add(tc, "term" .. i)
            term[i] = tc
        end
    end

    -- 2. Write the file.
    local L = {}
    local function w(s) table.insert(L, s) end
    w(("-- %s: exported from %q on %s with :ExportColors"):format(name, source, os.date("%Y-%m-%d")))
    w("-- Edit the palette below to tweak it, or export under a new name to make a variant.")
    w("")
    w("local c = {")
    for _, p in ipairs(palette) do
        w(("    %s = %q,"):format(p.key, p.hex))
    end
    w("}")
    w("")
    w('vim.cmd("hi clear")')
    w('if vim.fn.exists("syntax_on") == 1 then vim.cmd("syntax reset") end')
    w("vim.o.termguicolors = true")
    w(("vim.o.background = %q"):format(vim.o.background))
    w(("vim.g.colors_name = %q"):format(name))
    w("")
    w("local hl = function(group, opts) vim.api.nvim_set_hl(0, group, opts) end")
    w("")
    for _, g in ipairs(groups) do
        local def, parts = hls[g], {}
        for _, k in ipairs(COLOR_KEYS) do
            if def[k] then table.insert(parts, ("%s = c.%s"):format(k, by_hex[hex(def[k])])) end
        end
        local rest = {}
        for k in pairs(def) do
            if not SKIP_KEYS[k] and not vim.tbl_contains(COLOR_KEYS, k) then table.insert(rest, k) end
        end
        table.sort(rest)
        for _, k in ipairs(rest) do
            local v = def[k]
            if type(v) == "string" then
                table.insert(parts, ("%s = %q"):format(k, v))
            else
                table.insert(parts, ("%s = %s"):format(k, tostring(v)))
            end
        end
        w(("hl(%q, { %s })"):format(g, table.concat(parts, ", ")))
    end
    if next(term) then
        w("")
        for i = 0, 15 do
            if term[i] then w(("vim.g.terminal_color_%d = c.%s"):format(i, by_hex[term[i]])) end
        end
    end

    local path = vim.fn.stdpath("config") .. "/colors/" .. name .. ".lua"
    vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
    vim.fn.writefile(L, path)
    return path, #palette
end

return M
