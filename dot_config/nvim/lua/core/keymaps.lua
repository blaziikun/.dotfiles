-----------------------------------------------------------
--  Keymaps
-----------------------------------------------------------
-- (plugin-only keys live with their plugin: <leader>b neo-tree,
--  <leader>lg lazygit, <leader>r code runner)

-- Exit terminal mode with <Esc>
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

-- Window navigation with Alt+hjkl (works from terminal + insert mode too)
vim.keymap.set({ "t", "i" }, "<A-h>", [[<C-\><C-n><C-w>h]])
vim.keymap.set({ "t", "i" }, "<A-j>", [[<C-\><C-n><C-w>j]])
vim.keymap.set({ "t", "i" }, "<A-k>", [[<C-\><C-n><C-w>k]])
vim.keymap.set({ "t", "i" }, "<A-l>", [[<C-\><C-n><C-w>l]])

vim.keymap.set("n", "<A-h>", "<C-w>h")
vim.keymap.set("n", "<A-j>", "<C-w>j")
vim.keymap.set("n", "<A-k>", "<C-w>k")
vim.keymap.set("n", "<A-l>", "<C-w>l")

-- Theme pickers (live preview). Which themes show: lua/ui/picker.lua
vim.keymap.set("n", "<leader>cs", function() require("ui.picker").open() end,
    { desc = "Pick theme (mine)" })
vim.keymap.set("n", "<leader>cS", function() require("ui.picker").open_all() end,
    { desc = "Pick theme (all installed)" })

-- Telescope
vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Buffers" })
vim.keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "Help" })

-- Oil as a sidebar: full-height split on the far LEFT, 30 wide
vim.keymap.set("n", "-", "<cmd>topleft vsplit | vertical resize 30 | Oil<CR>", { desc = "Oil sidebar" })

-- Terminal along the BOTTOM, 10 lines tall
vim.keymap.set("n", "<leader>t", "<cmd>botright split | resize 10 | terminal<CR>", { desc = "Terminal" })

-- Markdown preview: default browser / Safari tiled beside nvim (lua/core/preview.lua)
vim.keymap.set("n", "<leader>mp", "<cmd>Preview<CR>", { desc = "Preview markdown (default browser)" })
vim.keymap.set("n", "<leader>ms", "<cmd>Preview safari<CR>", { desc = "Preview markdown (Safari, split)" })
vim.keymap.set("n", "<leader>mt", "<cmd>PreviewTheme<CR>", { desc = "Preview colours (pick theme)" })
