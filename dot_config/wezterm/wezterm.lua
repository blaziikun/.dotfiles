-- ~/.config/wezterm/wezterm.lua
-- WezTerm on Windows, made to look like my Ghostty on the Mac (it reads the OS, so
-- it works on a Mac too). It lives in ~/.config like everything else; WezTerm looks
-- here on every OS, and this wins over an old ~/.wezterm.lua if one's still around.

local wezterm = require 'wezterm'
local config  = wezterm.config_builder()
local is_mac  = wezterm.target_triple:find("apple") ~= nil
local is_win  = wezterm.target_triple:find("windows") ~= nil

-------------------------------------------------------
-- SHELL
-------------------------------------------------------
if is_win then
    config.default_prog = { 'pwsh.exe', '-NoLogo' }
end

-------------------------------------------------------
-- FONT
-------------------------------------------------------
config.font      = wezterm.font('JetBrains Mono') -- change to your font
config.font_size = 13.0

-------------------------------------------------------
-- COLOURS — Sayel theme (translated from Ghostty)
-------------------------------------------------------
config.colors = {
    foreground    = '#ffffff',
    background    = '#303030',
    cursor_bg     = '#e3bf21',
    cursor_fg     = '#577d8d',
    cursor_border = '#e3bf21',
    selection_bg  = '#4d5e65',
    selection_fg  = '#b7cbcb',
    split         = '#577d8d',

    ansi = {
        '#010921', -- black      (haxor blue)
        '#9b291c', -- red        (mona lisa)
        '#41a83e', -- green      (djangorebornagain)
        '#97522c', -- yellow     (belafante day)
        '#00599d', -- blue       (underthesea)
        '#815bb5', -- purple     (purple rain)
        '#3b8992', -- teal       (neobones-light)
        '#ececec', -- white      (ryuuko)
    },

    brights = {
        '#101010', -- br black   (sayel charcoal)
        '#ff1010', -- br red     (haxor red)
        '#90d762', -- br green   (matrix)
        '#eaa549', -- br yellow  (belafante night)
        '#1dd3ee', -- br blue    (spring)
        '#ff7eff', -- br purple  (pro light)
        '#7ff1cb', -- br teal    (ayu-light)
        '#fcf4dc', -- br white   (solarised-dark patched)
    },

    tab_bar = {
        background = '#303030',
        active_tab = {
            bg_color  = '#303030',
            fg_color  = '#ececec',
            intensity = 'Normal',
        },
        inactive_tab = {
            bg_color = '#1a1a1a',
            fg_color = '#777777',
        },
        inactive_tab_hover = {
            bg_color = '#252525',
            fg_color = '#aaaaaa',
        },
        new_tab = {
            bg_color = '#303030',
            fg_color = '#777777',
        },
    },
}

-------------------------------------------------------
-- BACKGROUND — opacity + blur matching Ghostty
-- background = 303030, background-opacity = 0.7
-------------------------------------------------------
config.window_background_opacity = 0.7

if is_mac then
    config.macos_window_background_blur = 20
elseif is_win then
    config.win32_system_backdrop = 'Acrylic'
end

-------------------------------------------------------
-- WINDOW DECORATIONS
-- Matches Ghostty: native macOS traffic lights, no title bar clutter
-------------------------------------------------------
if is_mac then
    config.window_decorations = 'RESIZE'
    config.window_frame = {
        font                 = wezterm.font('JetBrains Mono'),
        font_size            = 11.0,
        active_titlebar_bg   = '#303030',
        inactive_titlebar_bg = '#252525',
    }
elseif is_win then
    config.window_decorations = 'RESIZE'
end

-------------------------------------------------------
-- TAB BAR
-- Hide when single tab = clean like Ghostty
-------------------------------------------------------
config.enable_tab_bar               = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar            = false
config.tab_bar_at_bottom            = false

-------------------------------------------------------
-- PADDING — matching Ghostty window-padding-x = 2
-------------------------------------------------------
config.window_padding = {
    left   = 2,
    right  = 2,
    top    = 0,
    bottom = 0,
}

-------------------------------------------------------
-- MISC
-------------------------------------------------------
config.audible_bell     = 'Disabled'
config.scrollback_lines = 10000
config.enable_scroll_bar = false

return config