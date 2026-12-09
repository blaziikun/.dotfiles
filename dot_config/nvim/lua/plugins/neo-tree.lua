-----------------------------------------------------------
--  Neo-tree: project sidebar (like Zed's Cmd+B)
-----------------------------------------------------------
return {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "MunifTanjim/nui.nvim",
    },
    keys = {
        { "<leader>b", "<cmd>Neotree toggle<CR>", desc = "Toggle Neo-tree" },
    },
    opts = {
        close_if_last_window = true, -- close Neo-tree if it's the last window left
        enable_git_status = true,
        enable_diagnostics = true,

        -- VISUALS: clean sidebar
        default_component_configs = {
            indent = {
                indent_size = 2,
                padding = 1,
                with_markers = true,
                indent_marker = "│",
                last_indent_marker = "└",
            },
            icon = {
                folder_closed = "",
                folder_open = "",
                folder_empty = "󰜌",
            },
            name = {
                use_git_status_colors = true,
            },
        },

        filesystem = {
            bind_to_cwd = false,
            follow_current_file = { enabled = true }, -- highlight the file I'm editing
            use_libuv_file_watcher = true,            -- update when files change outside nvim

            -- KEYMAPS INSIDE THE SIDEBAR
            window = {
                width = 20,
                mappings = {
                    ["<CR>"] = "open",        -- replace current
                    ["v"]    = "open_vsplit", -- side panel
                    ["s"]    = "open_split",  -- bottom panel
                    ["t"]    = "open_tabnew", -- new tab
                },
            },
        },
    },
}
