-------------------------------------------------------
-- MARKDOWN PREVIEW COLOURS (built from your nvim themes)
-------------------------------------------------------
-- Writes the browser preview's stylesheet from a colourscheme's highlight
-- groups, so the preview looks like your editor.
--
--   :PreviewTheme              -> pick from your <leader>cs list (also <leader>mt)
--   :PreviewTheme follow       -> preview matches whatever nvim theme is active (default)
--   :PreviewTheme lamplight    -> preview always uses lamplight; nvim stays as it is
--
-- The choice is remembered between sessions (stdpath("state")/preview-theme).
-- Safari reloads itself when the colours change. In Zen, Cmd+R gives a 404
-- (a markdown-preview quirk, see reload_browser); press <leader>mp again instead.
--
-- How a pinned theme is read without you seeing it: the theme is loaded,
-- its colours are copied, and your real theme is loaded straight back, all
-- before nvim redraws the screen.
-------------------------------------------------------
local M = {}
local blend = require("ui.util").blend

local dir = vim.fn.stdpath("cache") .. "/markdown-preview"
M.css_path = dir .. "/markdown.css"
M.hl_css_path = dir .. "/highlight.css"
local choice_file = vim.fn.stdpath("state") .. "/preview-theme"

-------------------------------------------------------
-- Remembered choice: "follow" or a theme name
-------------------------------------------------------
function M.choice()
    local f = io.open(choice_file, "r")
    if not f then return "follow" end
    local name = vim.trim(f:read("*a") or "")
    f:close()
    return name ~= "" and name or "follow"
end

local function save_choice(name)
    vim.fn.mkdir(vim.fn.fnamemodify(choice_file, ":h"), "p")
    local f = assert(io.open(choice_file, "w"))
    f:write(name)
    f:close()
end

-------------------------------------------------------
-- Reading colours out of the loaded theme
-------------------------------------------------------
local function get(group, attr)
    local h = vim.api.nvim_get_hl(0, { name = group, link = false })
    return h[attr] and ("#%06x"):format(h[attr]) or nil
end

-- first group in the list that has this colour set
local function first(attr, groups, fallback)
    for _, g in ipairs(groups) do
        local v = get(g, attr)
        if v then return v end
    end
    return fallback
end

-- WCAG contrast between two #rrggbb colours (1 = none, 21 = black on white)
local function contrast(a, b)
    local function lum(hex)
        local function ch(i)
            local v = tonumber(hex:sub(i, i + 1), 16) / 255
            return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
        end
        return 0.2126 * ch(2) + 0.7152 * ch(4) + 0.0722 * ch(6)
    end
    local la, lb = lum(a), lum(b)
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05)
end

-- Some theme colours are made for short code tokens and are too faint for
-- running text (ayu-light's orange). Nudge them toward the text colour until
-- they read, keeping their hue.
local function readable(color, c, min)
    local out = color
    for step = 1, 10 do
        if contrast(out, c.bg) >= min then break end
        out = blend(c.fg, color, step / 10)
    end
    return out
end

local HEADING_FALLBACK = { "Title", "Function", "Keyword", "Type", "String", "Constant" }

local function collect()
    local c = { light = vim.o.background == "light" }
    -- transparent themes have no Normal bg; palette themes leave theme_bg instead
    c.bg = get("Normal", "bg") or vim.g.theme_bg or (c.light and "#ffffff" or "#1c1c1c")
    c.fg = get("Normal", "fg") or (c.light and "#1f1f1f" or "#e0e0e0")

    -- structure: tints of the text colour over the background, so they suit every theme
    c.surface   = blend(c.fg, c.bg, 0.045) -- code blocks, quotes, table stripes
    c.surface2  = blend(c.fg, c.bg, 0.09)  -- inline code, table header
    c.border    = blend(c.fg, c.bg, 0.16)
    c.selection = get("Visual", "bg") or blend(c.fg, c.bg, 0.2)

    -- text roles
    c.dim    = first("fg", { "Comment" }, blend(c.fg, c.bg, 0.6))
    c.accent = first("fg", { "Function", "Title" }, c.fg)
    c.link   = first("fg", { "@markup.link.url", "@markup.link", "Underlined" }, c.accent)
    c.code   = first("fg", { "@markup.raw.markdown_inline", "@markup.raw", "String" }, c.fg)
    c.quotebar = first("fg", { "@markup.quote" }, c.accent)
    c.quote  = blend(c.fg, c.bg, 0.82) -- quote text stays easy to read; the bar carries the colour
    c.list   = first("fg", { "@markup.list", "Special", "Delimiter" }, c.accent)
    c.strong = first("fg", { "@markup.strong" }, c.fg)
    c.em     = first("fg", { "@markup.italic" }, c.fg)
    for i = 1, 6 do
        c["h" .. i] = first("fg", {
            ("@markup.heading.%d.markdown"):format(i),
            ("@markup.heading.%d"):format(i),
            HEADING_FALLBACK[i],
            "Title",
        }, c.fg)
    end
    c.warn = first("fg", { "DiagnosticWarn", "WarningMsg" }, c.accent)

    -- minimum contrast for things you read in full sentences
    for _, key in ipairs({ "h1", "h2", "h3", "h4", "h5", "h6" }) do c[key] = readable(c[key], c, 2) end -- big text
    for _, key in ipairs({ "list", "quotebar" }) do c[key] = readable(c[key], c, 3) end
    for _, key in ipairs({ "link", "code", "strong", "em", "dim" }) do c[key] = readable(c[key], c, 4.5) end

    -- code blocks (highlight.js classes)
    c.keyword  = first("fg", { "@keyword", "Keyword", "Statement" }, c.fg)
    c.string   = first("fg", { "@string", "String" }, c.fg)
    c.number   = first("fg", { "@number", "Number", "Constant" }, c.fg)
    c.constant = first("fg", { "@constant", "Constant" }, c.fg)
    c.func     = first("fg", { "@function", "Function" }, c.fg)
    c.type     = first("fg", { "@type", "Type" }, c.fg)
    c.builtin  = first("fg", { "@function.builtin", "@type.builtin", "Special" }, c.func)
    c.property = first("fg", { "@property", "@variable.member", "Identifier" }, c.fg)
    c.variable = first("fg", { "@variable", "Identifier" }, c.fg)
    c.meta     = first("fg", { "PreProc", "@keyword.directive" }, c.keyword)
    c.tag      = first("fg", { "@tag", "Tag", "Statement" }, c.keyword)
    c.regex    = first("fg", { "@string.regexp", "@string.special" }, c.string)
    c.added    = first("fg", { "Added", "@diff.plus", "DiagnosticOk" }, c.string)
    c.removed  = first("fg", { "Removed", "@diff.minus", "DiagnosticError" }, c.keyword)
    return c
end

-- Load `name` for a moment, run fn, put your theme back
local function with_theme(name, fn)
    local current = vim.g.colors_name or "default"
    if not name or name == current then return fn() end

    local background = vim.o.background
    vim.g.preview_capturing = true -- ui.terminal and the follow autocmd ignore this swap
    local ok, err = pcall(vim.cmd.colorscheme, name)
    local result = ok and fn() or nil
    vim.o.background = background
    pcall(vim.cmd.colorscheme, current)
    vim.g.preview_capturing = nil

    if not ok then
        vim.notify("Preview theme '" .. name .. "' failed to load: " .. tostring(err), vim.log.levels.WARN)
    end
    return result
end

-------------------------------------------------------
-- The stylesheets ({{name}} is filled from the colours above)
-------------------------------------------------------
local PAGE_CSS = [[
/* Generated by lua/ui/preview_css.lua from {{theme}}. Edit that file, not this one. */
@import url("https://fonts.googleapis.com/css2?family=IBM+Plex+Mono:ital,wght@0,400;0,500;1,400&family=IBM+Plex+Sans:ital,wght@0,400;0,500;0,600;1,400&display=swap");

:root {
  --bg: {{bg}};  --fg: {{fg}};  --dim: {{dim}};
  --surface: {{surface}};  --surface2: {{surface2}};  --border: {{border}};
  --accent: {{accent}};  --link: {{link}};  --code: {{code}};  --quote: {{quote}};
  --quote-bar: {{quotebar}};  --list: {{list}};  --strong: {{strong}};  --em: {{em}};  --warn: {{warn}};
  --h1: {{h1}};  --h2: {{h2}};  --h3: {{h3}};  --h4: {{h4}};  --h5: {{h5}};  --h6: {{h6}};
  --sans: "IBM Plex Sans", -apple-system, BlinkMacSystemFont, "Segoe UI", system-ui, sans-serif;
  --mono: "IBM Plex Mono", "SF Mono", Menlo, Consolas, monospace;
  color-scheme: {{scheme}};
}

/* ---- page ---- */
html, body, main, main[data-theme="dark"], main[data-theme="light"] {
  background: var(--bg) !important;
  color: var(--fg);
}
::selection { background: {{selection}}; }
#page-ctn { max-width: 760px; margin: 0 auto; padding: 56px 32px 120px; color: var(--fg); }
#page-header {
  background: transparent; border: 0; border-bottom: 1px solid var(--border);
  border-radius: 0; padding: 0 0 14px; margin-bottom: 40px;
  color: var(--dim); font-family: var(--sans);
}
#page-header h3 { font-size: 13px; font-weight: 500; letter-spacing: .02em; }
#toggle-theme { display: none; } /* the plugin's own light/dark switch does nothing here */
::-webkit-scrollbar { width: 10px; height: 10px; }
::-webkit-scrollbar-thumb { background: var(--border); border-radius: 5px; border: 2px solid var(--bg); }
::-webkit-scrollbar-track { background: transparent; }

/* ---- text ---- */
.markdown-body {
  font-family: var(--sans); font-size: 16px; line-height: 1.72; color: var(--fg);
  word-wrap: break-word; -webkit-font-smoothing: antialiased;
}
.markdown-body > :first-child { margin-top: 0 !important; }
.markdown-body > :last-child { margin-bottom: 0 !important; }
.markdown-body p, .markdown-body blockquote, .markdown-body ul, .markdown-body ol,
.markdown-body dl, .markdown-body table, .markdown-body pre, .markdown-body details {
  margin: 0 0 1.15em;
}
.markdown-body a { color: var(--link); text-decoration: underline; text-decoration-color: var(--border);
  text-decoration-thickness: 1px; text-underline-offset: 3px; transition: text-decoration-color .15s; }
.markdown-body a:hover { text-decoration-color: var(--link); }
.markdown-body strong { color: var(--strong); font-weight: 600; }
.markdown-body em { color: var(--em); }
.markdown-body del { color: var(--dim); }
.markdown-body mark { background: color-mix(in srgb, var(--warn) 28%, transparent); color: inherit; padding: 0 .15em; border-radius: 3px; }
.markdown-body hr { border: 0; height: 1px; background: var(--border); margin: 2.6em 0; }
.markdown-body img { max-width: 100%; border-radius: 8px; }
.markdown-body kbd {
  font: .82em var(--mono); padding: .1em .45em; border: 1px solid var(--border);
  border-bottom-width: 2px; border-radius: 5px; background: var(--surface);
}

/* ---- headings ---- */
.markdown-body h1, .markdown-body h2, .markdown-body h3,
.markdown-body h4, .markdown-body h5, .markdown-body h6 {
  position: relative; font-weight: 600; line-height: 1.3; margin: 2em 0 .7em; letter-spacing: -.01em;
}
.markdown-body h1 { font-size: 2.1em; color: var(--h1); padding-bottom: .35em; border-bottom: 1px solid var(--border); margin-top: 0; }
.markdown-body h2 { font-size: 1.55em; color: var(--h2); padding-bottom: .3em; border-bottom: 1px solid var(--border); }
.markdown-body h3 { font-size: 1.25em; color: var(--h3); }
.markdown-body h4 { font-size: 1.07em; color: var(--h4); }
.markdown-body h5 { font-size: .95em; color: var(--h5); }
.markdown-body h6 { font-size: .85em; color: var(--h6); text-transform: uppercase; letter-spacing: .08em; }
.markdown-body .anchor { position: absolute; left: -26px; top: 50%; transform: translateY(-50%);
  opacity: 0; color: var(--dim); transition: opacity .15s; }
.markdown-body .anchor svg { fill: currentColor; vertical-align: middle; }
.markdown-body h1:hover .anchor, .markdown-body h2:hover .anchor, .markdown-body h3:hover .anchor,
.markdown-body h4:hover .anchor, .markdown-body h5:hover .anchor, .markdown-body h6:hover .anchor { opacity: .7; }

/* ---- lists + checkboxes ---- */
.markdown-body ul, .markdown-body ol { padding-left: 1.6em; }
.markdown-body ul ul, .markdown-body ol ol, .markdown-body ul ol, .markdown-body ol ul { margin: .25em 0 0; }
.markdown-body li + li { margin-top: .3em; }
.markdown-body li::marker { color: var(--list); }
.markdown-body .task-list-item { list-style: none; }
.markdown-body .task-list-item-checkbox, .markdown-body .task-list-item input[type="checkbox"] {
  accent-color: var(--accent); width: 1em; height: 1em; margin: 0 .55em 0 -1.5em; vertical-align: -.12em;
}
.markdown-body .task-list-item:has(> input:checked) { color: var(--dim); }

/* ---- quotes (your ⚠️ / ← notes) ---- */
.markdown-body blockquote {
  margin-left: 0; padding: .75em 1.15em; color: var(--quote);
  background: var(--surface); border-left: 3px solid var(--quote-bar); border-radius: 0 10px 10px 0;
}
.markdown-body blockquote > :last-child { margin-bottom: 0; }
.markdown-body blockquote blockquote { background: transparent; border-left-color: var(--border); }

/* ---- code ---- */
.markdown-body code, .markdown-body tt {
  font-family: var(--mono); font-size: .86em; color: var(--code);
  background: var(--surface2); padding: .15em .42em; border-radius: 5px;
}
.markdown-body pre {
  font-family: var(--mono); font-size: .86em; line-height: 1.62;
  background: var(--surface); border: 1px solid var(--border); border-radius: 12px;
  padding: 16px 20px; overflow: auto;
}
.markdown-body pre code { font-size: 1em; background: none; padding: 0; color: var(--fg); border-radius: 0; }

/* ---- tables ---- */
.markdown-body table {
  border-collapse: separate; border-spacing: 0; display: block; width: max-content; max-width: 100%;
  overflow: auto; border: 1px solid var(--border); border-radius: 10px; font-size: .95em;
}
.markdown-body th, .markdown-body td { padding: .55em .95em; border-bottom: 1px solid var(--border); text-align: left; }
.markdown-body th + th, .markdown-body td + td { border-left: 1px solid var(--border); }
.markdown-body th { background: var(--surface2); font-weight: 600; }
.markdown-body tr:last-child td { border-bottom: 0; }
.markdown-body tbody tr:nth-child(even) { background: var(--surface); }

/* ---- extras ---- */
.markdown-body details { background: var(--surface); border: 1px solid var(--border); border-radius: 10px; padding: .6em 1em; }
.markdown-body summary { cursor: pointer; font-weight: 500; }
.markdown-body .footnotes { font-size: .88em; color: var(--dim); border-top: 1px solid var(--border); margin-top: 3em; padding-top: 1em; }
.markdown-body .footnotes-sep { display: none; }
.markdown-body .katex { color: var(--fg); }
.markdown-body .mermaid, .markdown-body .mermaid svg { display: block; margin: 0 auto; max-width: 100%; }
]]

local CODE_CSS = [[
/* Generated by lua/ui/preview_css.lua from {{theme}}. Code block colours. */
.hljs { display: block; color: {{fg}}; background: transparent; }
.hljs-comment, .hljs-quote { color: {{dim}}; font-style: italic; }
.hljs-keyword, .hljs-selector-tag, .hljs-doctag { color: {{keyword}}; }
.hljs-string, .hljs-template-variable { color: {{string}}; }
.hljs-number, .hljs-literal { color: {{number}}; }
.hljs-symbol, .hljs-bullet, .hljs-link { color: {{constant}}; }
.hljs-title, .hljs-section, .hljs-name { color: {{func}}; }
.hljs-type, .hljs-class { color: {{type}}; }
.hljs-built_in, .hljs-builtin-name { color: {{builtin}}; }
.hljs-attr, .hljs-attribute, .hljs-selector-id { color: {{property}}; }
.hljs-variable, .hljs-subst { color: {{variable}}; }
.hljs-meta { color: {{meta}}; }
.hljs-tag { color: {{tag}}; }
.hljs-regexp { color: {{regex}}; }
.hljs-addition { color: {{added}}; }
.hljs-deletion { color: {{removed}}; }
.hljs-emphasis { font-style: italic; }
.hljs-strong { font-weight: 600; }
]]

local function fill(template, c)
    return (template:gsub("{{(%w+)}}", function(key) return tostring(c[key] or "") end))
end

local function write_file(path, text)
    local f = assert(io.open(path, "w"))
    f:write(text)
    f:close()
end

-------------------------------------------------------
-- Public
-------------------------------------------------------
-- Safari: reload any open preview tab so new colours show.
-- The preview page renames its own address from /page/7 to /7 once it loads,
-- and the plugin's server has nothing at /7, so a plain reload (or Cmd+R) is a
-- 404. Rebuild the /page/<n> address instead.
local function reload_browser()
    if vim.fn.has("mac") ~= 1 or vim.g.mkdp_clients_active ~= 1 then return end
    vim.system({ "osascript", "-e", ([[
if application "Safari" is running then
    tell application "Safari"
        repeat with w in windows
            repeat with t in tabs of w
                try
                    set u to URL of t
                    if u contains "localhost:%s/" then
                        set AppleScript's text item delimiters to "#"
                        set u to first text item of u
                        set AppleScript's text item delimiters to "/"
                        set n to last text item of u
                        set AppleScript's text item delimiters to ""
                        set URL of t to "http://localhost:%s/page/" & n
                    end if
                end try
            end repeat
        end repeat
    end tell
end if]]):format(vim.g.mkdp_port or "8170", vim.g.mkdp_port or "8170") })
end

-- Build both stylesheets from the chosen theme and point markdown-preview at them
function M.write()
    local choice = M.choice()
    local c = with_theme(choice ~= "follow" and choice or nil, collect)
    if not c then return end
    c.theme = choice == "follow" and (vim.g.colors_name or "default") or choice
    c.scheme = c.light and "light" or "dark"

    vim.fn.mkdir(dir, "p")
    write_file(M.css_path, fill(PAGE_CSS, c))
    write_file(M.hl_css_path, fill(CODE_CSS, c))
    vim.g.mkdp_markdown_css = M.css_path
    vim.g.mkdp_highlight_css = M.hl_css_path
    vim.g.mkdp_theme = c.scheme -- mermaid diagrams pick light or dark from this
end

function M.set(name)
    if name ~= "follow" and not require("ui.themes").exists(name) then
        return vim.notify("No colourscheme called '" .. name .. "'", vim.log.levels.ERROR)
    end
    save_choice(name)
    M.write()
    reload_browser()
    local shown = name == "follow" and ("follow (" .. (vim.g.colors_name or "default") .. ")") or name
    vim.notify("Preview theme: " .. shown, vim.log.levels.INFO)
end

function M.pick()
    local choice = M.choice()
    local items = { "follow" }
    for _, item in ipairs(require("ui.themes").mine()) do table.insert(items, item.name) end
    vim.ui.select(items, {
        prompt = "Preview theme",
        format_item = function(name)
            local label = name == "follow" and ("follow nvim (" .. (vim.g.colors_name or "default") .. ")") or name
            return (name == choice and "● " or "  ") .. label
        end,
    }, function(name)
        if name then M.set(name) end
    end)
end

local follow_timer = vim.uv.new_timer()

function M.setup()
    -- follow mode: recolour an open preview whenever you change nvim's theme
    vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("PreviewCss", { clear = true }),
        callback = function()
            if vim.g.preview_capturing or vim.g.mkdp_clients_active ~= 1 then return end
            if M.choice() ~= "follow" then return end
            -- scrolling through <leader>cs changes theme on every line; only reload
            -- once you've stopped for a moment
            follow_timer:stop()
            follow_timer:start(400, 0, vim.schedule_wrap(function()
                M.write()
                reload_browser()
            end))
        end,
    })

    vim.api.nvim_create_user_command("PreviewTheme", function(opts)
        if opts.args == "" then return M.pick() end
        M.set(opts.args)
    end, {
        nargs = "?",
        complete = function()
            local names = { "follow" }
            for _, item in ipairs(require("ui.themes").mine()) do table.insert(names, item.name) end
            return names
        end,
        desc = "Colours for the markdown preview",
    })
end

return M
