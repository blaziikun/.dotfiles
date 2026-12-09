-----------------------------------------------------------
--  Code Runner: <leader>r runs the current file
-----------------------------------------------------------
-- Windows: programs end in .exe and Python is `python`, not `python3`
local windows = vim.fn.has("win32") == 1
local exe = windows and ".exe" or ""
local run = windows and "" or "./"

return {
    "CRAG666/code_runner.nvim",
    keys = {
        { "<leader>r", "<cmd>RunCode<CR>", desc = "Run code" },
    },
    opts = {
        filetype = {
            python = windows and "python -u" or "python3 -u",
            -- compile to a file named after the source, then run it
            cpp = "cd $dir && g++ $fileName -o $fileNameWithoutExt" .. exe
                .. " && " .. run .. "$fileNameWithoutExt" .. exe,
            -- MATLAB in batch mode (no GUI popups)
            matlab = "matlab -batch \"run('$fileName')\"",
        },
    },
}
