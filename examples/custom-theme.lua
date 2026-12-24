-- A minimal custom theme. Try it with:
--   nix run github:b0o/lavi.nvim#generate -- examples/custom-theme.lua --variant deep

---@param lavi lavi.Context
---@return lavi.Theme
return function(lavi)
  local r, c = lavi.roles, lavi.color
  return {
    file = "lavi.conf",
    colors = {
      name = lavi.opts.name or lavi.variant.label,
      background = r.surfaces[3],
      sidebar = r.surfaces[1],
      popup = r.surfaces[4],
      border = r.edge,
      text = r.text[1],
      text_muted = r.text[4],
      accent = r.accent,
      accent_text = r.on_fill,
      hover = c.alpha(r.accent, 0.12),
      error = r.status.error,
      keyword = lavi.groups.Keyword.fg,
    },
    -- Lush colors arrive here as hex strings. Without a transform, the theme
    -- is written as JSON.
    transform = function(colors)
      local lines = {}
      for _, key in ipairs(vim.fn.sort(vim.tbl_keys(colors))) do
        table.insert(lines, string.format("%s = %s", key, colors[key]))
      end
      return lines
    end,
  }
end
