-----------------------------------------------------------
--  Markdown preview: pick the browser per run
-----------------------------------------------------------
--   :Preview            -> default browser (Zen), nothing moves
--   :MarkdownPreview    -> whichever browser :Preview last used (Zen until you pick another)
--   :Preview safari     -> Safari full screen on the right; click the terminal to fill the left
--   :Preview <Tab>      -> completes the names in `browsers` below
--   :PreviewTheme       -> which nvim theme the page is coloured with (lua/ui/preview_css.lua)
--
-- How it works: markdown-preview.nvim calls whatever function is named in
-- g:mkdp_browserfunc with the preview URL, instead of choosing a browser
-- itself. That function (M.open below) looks at which browser :Preview asked for.

local M = {}

-- app   = the name in /Applications (without .app); none = system default
-- split = "fullscreen" -> real macOS Split View: browser full screen on the right,
--                         then you click the terminal once to fill the left
--         "tile"       -> terminal left half / browser right half, menu bar + Dock stay
local browsers = {
    default = {},
    safari  = { app = "Safari", split = "fullscreen" },
    zen     = { app = "Zen" },
    chrome  = { app = "Google Chrome" },
    firefox = { app = "Firefox" },
    arc     = { app = "Arc" },
}

-- Which terminal nvim is running in, so the right window gets moved
local function terminal_bundle()
    local t = vim.env.TERM_PROGRAM or ""
    if vim.env.KITTY_WINDOW_ID then return "net.kovidgoyal.kitty" end
    if t == "WezTerm" then return "com.github.wez.wezterm" end
    if t == "iTerm.app" then return "com.googlecode.iterm2" end
    if t == "Apple_Terminal" then return "com.apple.Terminal" end
    return "com.mitchellh.ghostty"
end

-- JavaScript for Automation (macOS's built-in scripting)
-- argv = { browser app, terminal bundle id, "fullscreen" | "tile" }
-- Prints what it did: "split", "already" or "tiled" (read by tile() below).
local TILE_JXA = [[
function run(argv) {
    ObjC.import('AppKit');
    const se = Application('System Events');
    const proc = (bundle) => se.applicationProcesses.whose({ bundleIdentifier: bundle })[0];
    const isFull = (wd) => { try { return wd.attributes.byName('AXFullScreen').value(); } catch (e) { return false; } };
    const unFull = (wd) => { if (isFull(wd)) { wd.attributes.byName('AXFullScreen').value = false; delay(1); } };

    const browser = proc(Application(argv[0]).id());
    const term = proc(argv[1]);
    const bw = browser.windows[0]; // throws until the window exists -> Lua retries
    const tw = term.windows[0];

    if (argv[2] === 'fullscreen') {
        if (isFull(bw)) return 'already'; // preview already in the split, the new tab just lands there
        unFull(tw);                        // the terminal must be on the desktop to be offered on the left
        browser.frontmost = true; delay(0.4);
        // Window > Full Screen Tile > Right of Screen (same as hovering the green button).
        // UK English macOS spells it "Full-Screen Tile", hence the [- ]?
        // The submenu is only built when it opens, so open it like a person would.
        const find = (menu, re) => menu.menuItems().find((it) => { const n = it.name(); return n && re.test(n); });
        const winMenu = browser.menuBars[0].menuBarItems.byName('Window');
        winMenu.click(); delay(0.3);
        const tileItem = find(winMenu.menus[0], /full[- ]?screen tile|tile window/i);
        if (tileItem) {
            tileItem.click(); delay(0.3);
            const right = find(tileItem.menus[0], /right/i);
            if (right) { right.click(); return 'split'; }
        }
        se.keyCode(53); // Esc: close the menu again
        const names = winMenu.menus[0].menuItems.name().filter((n) => n).join(' | ');
        return 'nomenu:' + names; // tell Lua what the menu actually says
    }

    const v = $.NSScreen.mainScreen.visibleFrame;   // screen minus menu bar + Dock
    const top = $.NSScreen.screens.objectAtIndex(0).frame.size.height; // macOS counts y from the bottom
    const x = v.origin.x, w = v.size.width, h = v.size.height;
    const y = top - (v.origin.y + h);               // ...System Events from the top
    function place(wd, px) {
        unFull(wd); // a full-screen window can't be moved
        wd.position = [px, y];
        wd.size = [w / 2, h];
    }
    place(tw, x);         // terminal -> left
    place(bw, x + w / 2); // browser  -> right
    term.frontmost = true; // back to nvim
    return 'tiled';
}
]]

-- The browser window may not exist for a moment, so retry for ~6 seconds
local function tile(app, mode, attempt)
    attempt = attempt or 1
    local cmd = { "osascript", "-l", "JavaScript", "-e", TILE_JXA, app, terminal_bundle(), mode }
    vim.system(cmd, { text = true }, vim.schedule_wrap(function(res)
        if res.code == 0 then
            local out = vim.trim(res.stdout or "")
            if out == "split" then
                vim.notify("Click your terminal on the left to finish the split", vim.log.levels.INFO)
            elseif out:find("^nomenu:") then
                vim.notify("Couldn't find Full Screen Tile in " .. app .. "'s Window menu. It has:\n"
                    .. out:sub(8), vim.log.levels.WARN)
            end
            return
        end
        if attempt < 12 then
            return vim.defer_fn(function() tile(app, mode, attempt + 1) end, 500)
        end
        vim.notify(
            "Couldn't move windows (does your terminal have Accessibility permission?)\n" .. (res.stderr or ""),
            vim.log.levels.WARN
        )
    end))
end

-- Set by :Preview and kept for the session, so if the preview has to reopen
-- (you closed the tab, then switched file) it comes back in the same browser.
-- `:Preview` on its own (Space m p) sets it back to the default browser.
M.target = nil

-- Called by markdown-preview.nvim with the URL (see g:mkdp_browserfunc)
function M.open(url)
    local b = browsers[M.target or "default"] or browsers.default
    require("ui.preview_css").write() -- page colours from your nvim theme (see :PreviewTheme)

    if vim.fn.has("mac") ~= 1 or not b.app then
        vim.ui.open(url) -- default browser (and the fallback on Linux / Windows)
        return           -- return nothing: Vimscript can't take the process object back
    end

    vim.system({ "open", "-a", b.app, url })
    if b.split then
        vim.defer_fn(function() tile(b.app, b.split) end, 600)
    end
end

-- g:mkdp_browserfunc wants the name of a Vimscript function; this one just forwards to M.open
vim.cmd([[
function! MkdpOpenBrowser(url) abort
    call v:lua.require('core.preview').open(a:url)
endfunction
]])
vim.g.mkdp_browserfunc = "MkdpOpenBrowser"

vim.api.nvim_create_user_command("Preview", function(opts)
    local name = opts.args ~= "" and opts.args or "default"
    if not browsers[name] then
        return vim.notify("Unknown browser '" .. name .. "'. Add it to `browsers` in core/preview.lua", vim.log.levels.ERROR)
    end
    if vim.bo.filetype ~= "markdown" then
        return vim.notify(":Preview only works in a markdown file", vim.log.levels.WARN)
    end
    M.target = name
    local ok, err = pcall(vim.cmd, "MarkdownPreview")
    if not ok then vim.notify(err, vim.log.levels.ERROR) end
end, {
    nargs = "?",
    complete = function()
        local names = vim.tbl_keys(browsers)
        table.sort(names)
        return names
    end,
    desc = "Markdown preview in a chosen browser",
})

-- :PreviewTheme (colours of the preview page) lives in lua/ui/preview_css.lua
require("ui.preview_css").setup()

return M
