-------------------------------------------------------
-- THEME PICKERS
-------------------------------------------------------
--   <leader>cs  -> My themes, in the order from colors/approved.json
--   <leader>cS  -> All themes: everything installed (● = in My themes)
--
-- Inside either picker (insert or normal mode):
--   Enter   apply
--   Ctrl+e  edit (makes my-<name> first if it isn't mine)
--   Ctrl+o  view the original file, read-only
--   Ctrl+a  approve/unapprove a default · hide/unhide one of mine
--
-- Typing "built-in", "plugin", "copy", "custom" or "approved" filters by tag.
--
-- How: Telescope's own colorscheme picker already does live preview and
-- puts my theme back if I cancel. I only swap in my own list (`finder`).
-------------------------------------------------------
local themes = require("ui.themes")
local fork = require("ui.fork")
local M = {}

-- Colour of the tag column, by kind
local TAG_COLOUR = {
    custom = "Title",
    copy = "String",
    ["built-in"] = "Comment",
    plugin = "Special",
}

local function tag(item, view)
    if view == "mine" then
        return item.approved and ("approved " .. item.kind) or item.kind
    end
    local text = item.kind
    if item.approved then text = text .. " · approved" end
    if item.hidden then text = text .. " · hidden" end
    return text
end

-------------------------------------------------------
-- The list (one row per theme: marker, name, tag)
-------------------------------------------------------
local function make_finder(view)
    local items = (view == "all") and themes.all() or themes.mine()

    local displayer = require("telescope.pickers.entry_display").create({
        separator = " ",
        items = { { width = 2 }, { width = 26 }, { remaining = true } },
    })

    return require("telescope.finders").new_table({
        results = items,
        entry_maker = function(item)
            local text = tag(item, view)
            local marker = (view == "all" and item.mine) and "●" or " "
            return {
                value = item.name,                -- what gets applied
                ordinal = item.name .. " " .. text, -- what typing searches
                display = function()
                    return displayer({
                        { marker, "Title" },
                        item.name,
                        { text, TAG_COLOUR[item.kind] },
                    })
                end,
            }
        end,
    })
end

-------------------------------------------------------
-- Keys inside the picker
-------------------------------------------------------
local function picker_keys(view)
    return function(prompt_bufnr, map)
        local actions = require("telescope.actions")
        local state = require("telescope.actions.state")

        local function selected()
            local entry = state.get_selected_entry()
            return entry and entry.value
        end

        -- close the picker first (that puts my previous theme back), then act
        local function close_then(fn)
            return function()
                local name = selected()
                if not name then return end
                actions.close(prompt_bufnr)
                vim.schedule(function() fn(name) end)
            end
        end

        local function toggle()
            local name = selected()
            if not name then return end
            vim.notify(themes.toggle(name))
            state.get_current_picker(prompt_bufnr):refresh(make_finder(view), { reset_prompt = false })
        end

        for _, mode in ipairs({ "i", "n" }) do
            map(mode, "<C-e>", close_then(fork.edit))
            map(mode, "<C-o>", close_then(fork.view))
            map(mode, "<C-a>", toggle)
        end
        return true
    end
end

-------------------------------------------------------
-- Open
-------------------------------------------------------
local function open(view)
    require("telescope.builtin").colorscheme({
        enable_preview = true,
        prompt_title = (view == "all") and "All themes  (● = in My themes)" or "My themes",
        results_title = "Ctrl+e edit · Ctrl+o view source · Ctrl+a " .. ((view == "all") and "approve/hide" or "hide"),
        finder = make_finder(view),
        attach_mappings = picker_keys(view),
    })
end

function M.open() open("mine") end

function M.open_all() open("all") end

return M
