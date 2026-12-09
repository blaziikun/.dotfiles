-------------------------------------------------------
-- TERMINAL BACKGROUND SYNC (Ghostty, kitty, WezTerm)
-------------------------------------------------------
-- Sets the terminal's own background to the theme's background whenever the
-- colourscheme changes, and resets it when you quit.
--
-- Transparent themes leave Normal's bg empty so Ghostty's
-- background-opacity / blur shows through. Previously that meant nothing was
-- sent, and the terminal kept the *previous* theme's background, e.g.
-- icy-winter (light) over a dark terminal. Now transparent palette themes
-- send their palette bg, so the blur is tinted correctly, and anything else
-- with no bg resets the terminal to its default.
-------------------------------------------------------
local M = {}

local function osc(seq) io.write(seq) end

function M.sync()
    if vim.g.preview_capturing then return end -- preview_css is only borrowing a theme's colours
    local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
    local hex = normal.bg and ("#%06x"):format(normal.bg) or vim.g.theme_bg
    if hex then
        osc(("\27]11;%s\7"):format(hex))
    else
        osc("\27]111\7")
    end
end

function M.setup()
    local group = vim.api.nvim_create_augroup("TerminalBgSync", { clear = true })
    -- palette themes set vim.g.theme_bg; clear it so other themes don't inherit it
    vim.api.nvim_create_autocmd("ColorSchemePre", {
        group = group,
        callback = function() vim.g.theme_bg = nil end,
    })
    vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = M.sync })
    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = group,
        callback = function() osc("\27]111\7") end,
    })
    M.sync()
end

-- For nvim-notify's fade animation (needs a real colour even when transparent)
function M.bg_hex()
    local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
    if normal.bg then return ("#%06x"):format(normal.bg) end
    return vim.g.theme_bg or (vim.o.background == "light" and "#ffffff" or "#000000")
end

return M
