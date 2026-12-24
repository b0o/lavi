-- Runs theme generators written as `function(lavi) ... end`: built-in ones
-- (vencord.lua) and standalone Lua files outside this repository. See "Custom
-- Themes" in the README.

local M = {}

---@class lavi.Context Passed to generators
---@field variant lavi.Variant
---@field palette table Lush colors, see palette/build.lua
---@field groups table Neovim highlight groups, e.g. groups.Normal.bg
---@field roles lavi.Roles What the colors are for in a UI
---@field color table Color helpers: mix, alpha, blend, contrast, ensure_contrast
---@field transforms table Output formats: to_json, to_toml, to_kdl, ...
---@field opts table Options given by the caller

---@class lavi.Theme Returned by generators
---@field file string Output name, starting with "lavi." ("lavi.json"); variants add their suffix
---@field colors table Lush colors and plain values
---@field transform? fun(colors: table): string[] Lines from `colors`, with lush colors compiled to hex. Defaults to JSON.

---@param name string
---@return lavi.Variant
function M.variant(name)
  local names = {}
  for _, variant in ipairs(require("lush_theme.lavi.variants")) do
    if variant.name == name then
      return variant
    end
    table.insert(names, variant.name)
  end
  error(string.format("unknown variant %q (expected %s)", name, table.concat(names, ", ")), 0)
end

--- Select a variant, so that lush_theme.lavi.* modules load with its colors.
---@param variant lavi.Variant
function M.select(variant)
  vim.g.lavi_build_variant = variant.name
  for mod in pairs(package.loaded) do
    if mod:match("^lush_theme%.lavi") and mod ~= "lush_theme.lavi.generate" then
      package.loaded[mod] = nil
    end
  end
end

--- Call a generator for the selected variant and check what it returns.
---@param generator fun(lavi: lavi.Context): lavi.Theme
---@param variant lavi.Variant The variant passed to `select`
---@param opts? table
---@return lavi.Theme
function M.theme(generator, variant, opts)
  local transforms = require("lush_theme.lavi.transforms")
  assert(type(generator) == "function", "a generator must be a function")
  local theme = generator({
    variant = variant,
    palette = require("lush_theme.lavi.palette"),
    groups = require("lush_theme.lavi"),
    roles = require("lush_theme.lavi.roles"),
    color = require("lush_theme.lavi.color"),
    transforms = transforms,
    opts = opts or {},
  })
  assert(type(theme) == "table", "the generator must return a table")
  assert(type(theme.colors) == "table", "`colors` must be a table")
  assert(
    type(theme.file) == "string" and theme.file:match("^lavi%.[^/]+$"),
    '`file` must be a file name starting with "lavi.", like "lavi.json"'
  )
  theme.transform = theme.transform or transforms.to_json
  return theme
end

--- Run the generator at `path` for one variant.
---@param path string
---@param variant lavi.Variant
---@param opts? table
---@return { file: string, lines: string[] }
function M.run(path, variant, opts)
  M.select(variant)
  local theme = M.theme(dofile(path), variant, opts)
  local lines = theme.transform(require("lush_theme.lavi.transforms").compile_palette(theme.colors))
  assert(type(lines) == "table", "`transform` must return a list of lines")
  return {
    file = "lavi" .. variant.suffix .. theme.file:sub(#"lavi" + 1),
    lines = lines,
  }
end

return M
