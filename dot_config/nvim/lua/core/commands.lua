-----------------------------------------------------------
--  Commands
-----------------------------------------------------------

-- :GitBlameLine -> print the git blame for the current line
vim.api.nvim_create_user_command("GitBlameLine", function()
    local line_number = vim.fn.line(".") -- Get the current line number. See `:h line()`
    local filename = vim.api.nvim_buf_get_name(0)
    print(vim.fn.system({ "git", "blame", "-L", line_number .. ",+1", filename }))
end, { desc = "Print the git blame for the current line" })

-----------------------------------------------------------
--  Theme commands (code in lua/ui/fork.lua + lua/ui/export.lua)
-----------------------------------------------------------

-- :EditColors [name] -> open a theme for editing (default: the current one)
--   mine     -> opens it (custom themes open their palette)
--   not mine -> makes my-<name> first and opens that
--   Run it inside a read-only theme file (from Ctrl+o) to copy THAT theme.
vim.api.nvim_create_user_command("EditColors", function(opts)
    local name = opts.args
    if name == "" then
        name = vim.g.colors_name
        local file = vim.fs.normalize(vim.api.nvim_buf_get_name(0)) -- \ -> / on Windows
        if vim.bo.readonly and file:match("/colors/[^/]+%.%a+$") then
            name = vim.fn.fnamemodify(file, ":t:r")
        end
    end
    require("ui.fork").edit(name)
end, { nargs = "?", complete = "color", desc = "Edit a theme (makes my own copy if needed)" })

-- :ForkColors new-name [source] -> copy a theme under a new name to make a variant
--   (source defaults to the current theme)
vim.api.nvim_create_user_command("ForkColors", function(opts)
    local new = opts.fargs[1]
    local source = opts.fargs[2] or vim.g.colors_name
    local ok, path = pcall(require("ui.fork").fork, source, new)
    if not ok then
        return vim.notify(path, vim.log.levels.ERROR) -- `path` holds the error message
    end
    vim.cmd.colorscheme(new)
    vim.cmd.edit(vim.fn.fnameescape(path))
    vim.notify("Forked " .. source .. " -> " .. new)
end, { nargs = "+", complete = "color", desc = "Copy a theme under a new name" })

-- :ExportColors name -> snapshot whatever is loaded right now into colors/<name>.lua
vim.api.nvim_create_user_command("ExportColors", function(opts)
    local name = opts.args
    local path = vim.fn.stdpath("config") .. "/colors/" .. name .. ".lua"
    local already_mine = vim.uv.fs_stat(path) ~= nil

    if already_mine and not opts.bang then
        return vim.notify(name .. " already exists. Use :ExportColors! to overwrite.", vim.log.levels.WARN)
    end
    if not already_mine and require("ui.themes").exists(name) then
        return vim.notify("'" .. name .. "' is already a theme name. Try my-" .. name, vim.log.levels.WARN)
    end

    local saved, count = require("ui.export").export(name)
    vim.notify("Saved " .. saved .. " (" .. count .. " colours in palette)")
end, { nargs = 1, bang = true, desc = "Export the current theme to colors/<name>.lua" })
