-- What lavi's colors are for in an app's UI, so themes agree on it instead of
-- each deriving its own. Generators read these as `lavi.roles`.
--
-- These follow the dank-material-shell generator: surfaces start below the
-- Neovim background, and the accent is the shell primary. Changing a value
-- here changes every theme that uses it, so only add roles that several
-- generators need; one-off tweaks belong in the generator.

local p = require("lush_theme.lavi.palette")
local groups = require("lush_theme.lavi")
local color = require("lush_theme.lavi.color")

local variant = vim.g.lavi_build_variant or "lavi"

local page = groups.NormalNC.bg
local text = groups.Normal.fg

-- Variants with a compressed bg ladder (deep*) climb it; the default's steps
-- are too bright for app surfaces, so it lightens Normal in smaller ones.
local raised = (variant ~= "lavi") and { p.bg2, p.bg3 } or { groups.Normal.bg.lighten(5), groups.Normal.bg.lighten(10) }

---@class lavi.Roles
return {
  -- Page (darkest) -> most raised. [3] is the Neovim background.
  surfaces = { page, p.bg0, groups.Normal.bg, raised[1], raised[2] },

  -- Main text, then dimmer levels in even OKLab steps toward the page.
  text = {
    text,
    color.mix(text, page, 0.12),
    color.mix(text, page, 0.24),
    color.mix(text, page, 0.36),
    color.mix(text, page, 0.47),
  },

  -- Borders and dividers, as in WinSeparator and FloatBorder.
  edge = p.med_black,

  accent = p.iris.desaturate(20),

  -- Text on a solid accent or status color, which are light in lavi.
  on_fill = page,

  selection = {
    bg = p.selection_bg,
    fg = p.selection_fg,
  },

  -- Softened like the terminal ANSI colors.
  status = {
    error = p.ansi.normal.red,
    warning = p.ansi.normal.yellow,
    success = p.ansi.normal.green,
    info = p.oceanblue,
  },
}
