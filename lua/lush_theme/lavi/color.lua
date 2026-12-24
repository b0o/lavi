-- Color helpers for what lush lacks: OKLab mixing, alpha and WCAG contrast.
--
-- Arguments are lush colors or "#RRGGBB" strings. Results are hex strings, not
-- lush colors: lush rounds to whole-number HSL, which would shift them. Use
-- lush's own methods (lighten, desaturate, ...) before these.

local M = {}

---@alias lavi.Color table|string A lush color or "#RRGGBB"

---@param color lavi.Color
---@return integer r, integer g, integer b
local function rgb(color)
  local r, g, b = tostring(color):match("^#(%x%x)(%x%x)(%x%x)$")
  assert(r, "expected a lush color or #RRGGBB, got " .. tostring(color))
  return tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
end

local function to_linear(c)
  c = c / 255
  return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
end

local function to_oklab(color)
  local r, g, b = rgb(color)
  r, g, b = to_linear(r), to_linear(g), to_linear(b)
  local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
  local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
  local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
  return {
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  }
end

local function from_oklab(lab)
  local l = (lab[1] + 0.3963377774 * lab[2] + 0.2158037573 * lab[3]) ^ 3
  local m = (lab[1] - 0.1055613458 * lab[2] - 0.0638541728 * lab[3]) ^ 3
  local s = (lab[1] - 0.0894841775 * lab[2] - 1.2914855480 * lab[3]) ^ 3
  local function encode(c)
    c = c <= 0.0031308 and 12.92 * c or 1.055 * c ^ (1 / 2.4) - 0.055
    return math.floor(math.max(0, math.min(1, c)) * 255 + 0.5)
  end
  return string.format(
    "#%02X%02X%02X",
    encode(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
    encode(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
    encode(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)
  )
end

--- `from` moved `amount` (0..1) of the way to `to`, in OKLab. Lush's mix works
--- in HSL, which saturates the midpoint between light text and a dark page.
---@param from lavi.Color
---@param to lavi.Color
---@param amount number
---@return string
function M.mix(from, to, amount)
  local a, b = to_oklab(from), to_oklab(to)
  return from_oklab({
    a[1] + (b[1] - a[1]) * amount,
    a[2] + (b[2] - a[2]) * amount,
    a[3] + (b[3] - a[3]) * amount,
  })
end

--- `color` with an alpha channel (0..1), as #RRGGBBAA.
---@param color lavi.Color
---@param alpha number
---@return string
function M.alpha(color, alpha)
  return string.format("%s%02X", tostring(color), math.floor(alpha * 255 + 0.5))
end

--- What `M.alpha(fill, alpha)` looks like on an opaque `ground`: blended in
--- sRGB, as apps draw it.
---@param fill lavi.Color
---@param alpha number
---@param ground lavi.Color
---@return string
function M.blend(fill, alpha, ground)
  alpha = math.floor(alpha * 255 + 0.5) / 255
  local fr, fg, fb = rgb(fill)
  local gr, gg, gb = rgb(ground)
  local function mix(a, b)
    return math.floor(a * alpha + b * (1 - alpha) + 0.5)
  end
  return string.format("#%02X%02X%02X", mix(fr, gr), mix(fg, gg), mix(fb, gb))
end

--- WCAG contrast ratio, 1..21.
---@param a lavi.Color
---@param b lavi.Color
---@return number
function M.contrast(a, b)
  local function luminance(color)
    local r, g, bl = rgb(color)
    return 0.2126 * to_linear(r) + 0.7152 * to_linear(g) + 0.0722 * to_linear(bl)
  end
  local la, lb = luminance(a), luminance(b)
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05)
end

--- `color` lightened or darkened in small steps until it reaches `ratio` on
--- every ground; unchanged when it already does. Takes and returns a lush
--- color. Errors when no step reaches the ratio.
---@param color table A lush color
---@param grounds lavi.Color[]
---@param ratio number
---@param direction "lighten"|"darken"
---@return table
function M.ensure_contrast(color, grounds, ratio, direction)
  assert(direction == "lighten" or direction == "darken", 'direction must be "lighten" or "darken"')
  local function holds(candidate)
    for _, ground in ipairs(grounds) do
      if M.contrast(candidate, ground) < ratio then
        return false
      end
    end
    return true
  end
  local candidate = color
  for _ = 1, 100 do
    if holds(candidate) then
      return candidate
    end
    -- Lush rounds to whole-number HSL, which can swallow a small step.
    local step, moved = 2, candidate[direction](2)
    while tostring(moved) == tostring(candidate) and step < 100 do
      step = step + 2
      moved = candidate[direction](step)
    end
    candidate = moved
  end
  error(string.format("%s cannot reach %.1f:1 by %sing it", tostring(color), ratio, direction))
end

return M
