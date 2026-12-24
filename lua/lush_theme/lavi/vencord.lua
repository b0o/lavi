-- Discord theme for Vencord (https://vencord.dev) and other client mods.
-- Discord's semantic tokens (--text-*, --background-*, --control-*, ...) mostly
-- point at primitive scales: a neutral gray, one scale per hue, and
-- translucent grays for hovers and borders. This recolors the scales, so
-- tokens not named here still land on lavi, then sets the tokens whose role
-- lavi has a color for. Discord's class names are hashed per release; the few
-- rules that need one match its stable prefix.
--
-- Surfaces, text levels, accent and status colors are lavi's shared roles.

---@param lavi lavi.Context
---@return lavi.Theme
return function(lavi)
  local p, groups, roles, color = lavi.palette, lavi.groups, lavi.roles, lavi.color
  -- As in Neovim, the chat is the focused window (Normal, surfaces[3]) and the
  -- server and channel lists around it are unfocused ones (NormalNC, [1]).
  local surfaces, text = roles.surfaces, roles.text
  local alpha = color.alpha

  -- The bare "H S% L%" that Discord's --*-hsl primitives hold.
  local function hsl_components(value)
    local hex = tostring(value)
    local r = tonumber(hex:sub(2, 3), 16) / 255
    local g = tonumber(hex:sub(4, 5), 16) / 255
    local b = tonumber(hex:sub(6, 7), 16) / 255
    local max, min = math.max(r, g, b), math.min(r, g, b)
    local l, d = (max + min) / 2, max - min
    local h, s = 0, 0
    if d > 0 then
      s = d / (1 - math.abs(2 * l - 1))
      if max == r then
        h = ((g - b) / d) % 6
      elseif max == g then
        h = (b - r) / d + 2
      else
        h = (r - g) / d + 4
      end
    end
    return string.format("%.1f %.1f%% %.1f%%", h * 60, s * 100, l * 100)
  end

  local fg = text[1]
  local edge = roles.edge
  local accent = roles.accent
  local accent_text = accent.lighten(25)
  local on_fill = roles.on_fill

  local red = roles.status.error
  local green = roles.status.success
  local yellow = roles.status.warning
  local orange = p.orange
  local info = roles.status.info

  local vars = {}
  local function set(name, value)
    table.insert(vars, { "--" .. name, value })
  end
  -- One value for a control's default, hover and active tokens.
  local function set_states(name, value)
    for _, state in ipairs({ "default", "hover", "active" }) do
      set(name .. "-" .. state, value)
    end
  end

  -- Neutral scale, 1 (lightest) .. 100 (darkest). The stops are where Discord's
  -- dark themes put text (5), borders (64), popouts (79), the chat (86) and the
  -- frame (92).
  local neutral_stops = {
    { 1, p.white },
    { 5, fg },
    { 64, edge },
    { 79, surfaces[4] },
    { 86, surfaces[3] },
    { 92, surfaces[1] },
    { 100, surfaces[1].darken(40) },
  }
  for i = 1, #neutral_stops - 1 do
    local from, to = neutral_stops[i], neutral_stops[i + 1]
    for step = from[1] + (i > 1 and 1 or 0), to[1] do
      local value = color.mix(from[2], to[2], (step - from[1]) / (to[1] - from[1]))
      set("neutral-" .. step .. "-hsl", hsl_components(value))
    end
  end

  -- Hue scales: the lavi hue at 50, toward text above it and the page below.
  local hues = {
    blurple = accent,
    ["red-new"] = red,
    ["orange-new"] = orange,
    ["yellow-new"] = yellow,
    ["green-new"] = green,
    ["teal-new"] = p.skyblue,
    ["blue-new"] = info,
    pink = p.violet,
  }
  for name, hue in pairs(hues) do
    for step = 1, 100 do
      local value = step <= 50 and color.mix(hue, fg, (50 - step) / 49 * 0.9)
        or color.mix(hue, surfaces[1], (step - 50) / 50 * 0.95)
      set(name .. "-" .. step .. "-hsl", hsl_components(value))
    end
  end

  -- Translucent fills (hovers, selections, secondary buttons, tinted notices).
  -- Discord's alpha levels stay; its gray becomes lavi's.
  local fills = {
    ["opacity"] = p.bright_black,
    ["opacity-blurple"] = accent,
    ["opacity-red"] = red,
    ["opacity-orange"] = orange,
    ["opacity-yellow"] = yellow,
    ["opacity-green"] = green,
    ["opacity-teal"] = p.skyblue,
    ["opacity-blue"] = info,
    ["opacity-pink"] = p.violet,
  }
  for name, value in pairs(fills) do
    for step = 0, 96, 4 do
      set(string.format("%s-%d-hsl", name, math.max(step, 1)), hsl_components(value))
    end
  end

  set("white-hsl", hsl_components(fg))
  set("white-500-hsl", hsl_components(fg))

  -- Surfaces.
  set("app-frame-background", surfaces[1])
  set("background-base-lowest", surfaces[1])
  set("background-base-lower", surfaces[3])
  set("background-base-low", surfaces[4])
  set("chat-background-default", surfaces[4])
  set("background-surface-high", surfaces[4])
  set("background-surface-higher", surfaces[5])
  set("background-surface-highest", surfaces[5])
  set("card-background-default", surfaces[4])
  set("modal-background", surfaces[3])
  set("modal-footer-background", surfaces[3])
  set("input-background-default", surfaces[2])
  set("message-background-hover", surfaces[4])

  -- Borders, as in WinSeparator / FloatBorder.
  set("app-frame-border", alpha(edge, 0.7))
  set("border-muted", alpha(edge, 0.4))
  set("border-subtle", alpha(edge, 0.7))
  set("border-normal", edge)
  set("border-strong", alpha(p.bright_black, 0.6))
  set("border-focus", accent)
  set("input-border-default", edge)
  set("input-border-hover", alpha(p.bright_black, 0.6))
  set("input-border-active", accent)
  set("spine-default", edge)

  -- Text and icons.
  set("text-strong", text[1])
  set("text-default", text[1])
  set("text-subtle", text[3])
  set("text-muted", text[4])
  set("text-overlay-light", fg)
  set("text-overlay-dark", on_fill)
  set("input-text-default", text[1])
  set("input-placeholder-text-default", text[5])
  set("channel-text-area-placeholder", text[5])
  set("channels-default", text[4])
  set("channel-icon", text[5])
  set("interactive-text-default", text[3])
  set("interactive-text-hover", text[1])
  set("interactive-text-active", text[1])
  set("interactive-icon-default", text[3])
  set("interactive-icon-hover", text[1])
  set("interactive-icon-active", text[1])
  set("interactive-muted", color.mix(fg, surfaces[1], 0.6))
  set("icon-strong", text[1])
  set("icon-default", text[2])
  set("icon-subtle", text[3])
  set("icon-muted", text[4])
  set("textbox-markdown-syntax", groups.RenderMarkdownSign.fg)

  -- Scrollbars.
  for _, name in ipairs({ "thin", "auto" }) do
    set("scrollbar-" .. name .. "-thumb", color.mix(edge, p.bright_black, 0.3))
    set("scrollbar-" .. name .. "-track", "transparent")
  end
  set("scrollbar-auto-scrollbar-color-thumb", color.mix(edge, p.bright_black, 0.3))
  set("scrollbar-auto-scrollbar-color-track", "transparent")

  -- Accent.
  set("background-brand", accent)
  set("text-brand", accent_text)
  set("icon-brand", accent_text)
  set("text-link", groups.RenderMarkdownLink.fg)
  set("control-brand-foreground", accent_text)
  set("control-brand-foreground-new", accent_text)
  set("mention-foreground", accent_text)
  set("mention-background", alpha(accent, 0.18))
  set("control-primary-background-default", accent)
  set("control-primary-background-hover", accent.lighten(15))
  set("control-primary-background-active", accent.darken(10))
  set("checkbox-icon-active", on_fill)
  set("radio-thumb-background-active", on_fill)
  set("switch-thumb-background-selected-default", on_fill)
  for _, name in ipairs({ "checkbox", "radio", "switch" }) do
    set(name .. "-background-selected-default", accent)
    set(name .. "-background-selected-hover", accent.lighten(15))
  end

  -- Messages: a mention is Todo's yellow, a jumped-to message the accent. The
  -- pastel yellow turns gray over lavi's blue page, so its tint is a deeper one.
  local mention_tint = groups.Todo.fg.darken(40)
  set("message-mentioned-background-default", alpha(mention_tint, 0.13))
  set("message-mentioned-background-hover", alpha(mention_tint, 0.09))
  set("message-highlight-background-default", alpha(accent, 0.14))
  set("message-highlight-background-hover", alpha(accent, 0.1))

  -- Status.
  local feedback = {
    critical = groups.DiffDeleteBright.fg,
    positive = green,
    warning = yellow,
    info = info,
  }
  for name, value in pairs(feedback) do
    set("text-feedback-" .. name, value)
    set("icon-feedback-" .. name, value)
    set("border-feedback-" .. name, value)
  end
  set("status-danger", red)
  set("status-positive", green)
  set("status-online", green)
  set("status-speaking", green)
  set("status-warning", yellow)
  set("status-positive-background", green)
  set("status-positive-text", on_fill)
  set("status-warning-background", yellow)
  set("status-warning-text", on_fill)
  set("background-feedback-notification", red)
  set("icon-feedback-notification", red)
  set("icon-voice-muted", red)
  set("icon-voice-connected", green)
  set("control-critical-primary-background-default", red)
  set("control-critical-primary-background-hover", red.lighten(10))
  set("control-critical-primary-background-active", red.darken(10))
  set_states("control-critical-secondary-text", groups.DiffDeleteBright.fg)
  set("control-connected-background-default", green)
  set("control-connected-background-hover", green.lighten(15))
  set("control-connected-background-active", green.darken(10))
  for _, name in ipairs({ "primary", "critical-primary", "connected" }) do
    set_states("control-" .. name .. "-text", on_fill)
    set_states("control-" .. name .. "-icon", on_fill)
  end
  local badges = { primary = accent, critical = red, notification = red, success = green, warning = yellow }
  for name, value in pairs(badges) do
    set("badge-" .. name .. "-background", value)
    set("badge-" .. name .. "-border", value)
    set("badge-" .. name .. "-text", on_fill)
  end

  local presence = {
    online = green,
    idle = yellow,
    dnd = red,
    offline = p.bright_black,
  }
  for name, value in pairs(presence) do
    set("icon-status-" .. name, value)
    set("text-status-" .. name, name == "offline" and text[4] or value)
  end

  -- Code blocks: lavi's syntax groups, as in the OpenCode and TextMate themes.
  set("background-code", surfaces[2])
  set("background-code-addition", groups.NeogitDiffAdd.bg)
  set("background-code-deletion", groups.NeogitDiffDelete.bg)
  set("text-code", groups.Normal.fg)
  set("text-code-addition", groups.DiffAddBright.fg)
  set("text-code-deletion", groups.DiffDeleteBright.fg)
  set("text-code-error", groups.RenderMarkdownError.fg)
  set("text-code-comment", groups.Comment.fg)
  set("text-code-keyword", groups.Keyword.fg)
  set("text-code-operator", groups.Operator.fg)
  set("text-code-title", groups.Function.fg)
  set("text-code-variable", groups.Identifier.fg)
  set("text-code-string", groups.String.fg)
  set("text-code-number", groups.Number.fg)
  set("text-code-builtin", groups.Constant.fg)
  set("text-code-type", groups.Type.fg)
  set("text-code-namespace", groups.Type.fg)
  set("text-code-decorator", groups.PreProc.fg)
  set("text-code-escape", groups.SpecialChar.fg)
  set("text-code-regexp", groups.SpecialChar.fg)
  set("text-code-property", p.oceanblue.lighten(15))
  set("text-code-attribute", p.oceanblue)
  set("text-code-tag", p.skyblue)
  set("text-code-section", groups.RenderMarkdownH2.fg.saturate(20).darken(5))
  set("text-code-bullet", groups.RenderMarkdownBullet.fg)
  set("text-code-link", groups.RenderMarkdownLink.fg)

  -- ```ansi blocks match the terminals.
  for name, value in pairs(p.ansi.normal) do
    set("ansi-" .. name, name == "black" and edge or value)
  end
  for name, value in pairs(p.ansi.bright) do
    set("ansi-bright-" .. name, value)
  end

  local colors = {
    name = lavi.variant.label,
    vars = vars,
    on_fill = on_fill,
    accent = accent,
    accent_hover = accent.lighten(15),
    track = surfaces[5],
    thumb = text[3],
    selection_bg = roles.selection.bg,
    selection_fg = roles.selection.fg,
    presence = presence,
    streaming = p.lavender,
  }

  -- Presence colors Discord writes into SVG fills instead of using its tokens.
  local presence_fills = {
    { "online", "#45a366" },
    { "idle", "#ffc04e" },
    { "dnd", "#da3e44" },
    { "offline", "#84858d" },
  }

  local function transform(compiled)
    local css = {
      "/**",
      " * @name " .. compiled.name,
      " * @author Maddison Cohodas",
      " * @description Lavi, a soft and sweet colorscheme. For Discord's dark themes.",
      " * @source https://github.com/b0o/lavi.nvim",
      " */",
      "",
    }

    local function rule(selectors, declarations)
      table.insert(css, table.concat(selectors, ",\n") .. " {")
      for _, declaration in ipairs(declarations) do
        table.insert(css, string.format("  %s: %s !important;", declaration[1], declaration[2]))
      end
      vim.list_extend(css, { "}", "" })
    end

    local sorted = vim.deepcopy(compiled.vars)
    table.sort(sorted, function(a, b)
      return a[1] < b[1]
    end)
    -- Profiles with their own colors keep them.
    rule({ ":is(.theme-dark, .theme-darker, .theme-midnight):not(.custom-user-profile-theme)" }, sorted)

    -- Filled components that hard-code white text.
    local dark = ":is(.theme-dark, .theme-darker, .theme-midnight) "
    rule({
      dark .. '[class*="lookFilled_"]:is([class*="colorRed_"], [class*="colorGreen_"], [class*="colorLink_"])',
      dark .. '[class*="newMessagesBar_"]',
      dark .. '[class*="numberBadge_"]',
      dark .. '[class*="botTagRegular_"]',
      dark .. '[class*="botTagAI_"]',
      dark .. '[class*="tooltipBrand_"]',
      dark .. '[class*="tooltipGreen_"]',
      dark .. '[class*="isCurrentUserConnected_"]',
      dark .. '[class*="wrapper_"]:is([class*="selected_"], :hover) > [class*="childWrapper_"]',
    }, { { "--white", compiled.on_fill } })
    -- The buttons in the new messages bar sit on its accent.
    rule({ dark .. '[class*="newMessagesBar_"]' }, {
      { "--control-secondary-background-default", "transparent" },
      { "--control-secondary-text-default", compiled.on_fill },
      { "--control-secondary-text-hover", compiled.on_fill },
    })

    -- Switches animate inline colors.
    local switch = dark .. '[data-mana-component="switch"]'
    local checked = switch .. ":has(+ * > input:checked)"
    rule({ switch }, { { "background-color", compiled.track } })
    rule({ switch .. " > svg > rect" }, { { "fill", compiled.thumb } })
    rule({ checked }, { { "background-color", compiled.accent } })
    rule({ checked .. ":hover" }, { { "background-color", compiled.accent_hover } })
    rule({ checked .. " > svg > rect", dark .. ".vc-switch-checked .vc-switch-slider > rect" }, {
      { "fill", compiled.on_fill },
    })

    for _, fill in ipairs(presence_fills) do
      rule({ string.format('%ssvg [fill="%s"]', dark, fill[2]), string.format('%ssvg[fill="%s"]', dark, fill[2]) }, {
        { "fill", compiled.presence[fill[1]] },
      })
    end
    rule({ dark .. 'svg [fill="#9147ff"]' }, { { "fill", compiled.streaming } })

    rule({ dark .. "::selection" }, {
      { "background-color", compiled.selection_bg },
      { "color", compiled.selection_fg },
    })

    table.remove(css)
    return css
  end

  return {
    file = "lavi.theme.css",
    colors = colors,
    transform = transform,
  }
end
