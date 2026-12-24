-- Command line for standalone theme generators, run as `nvim -l` with lush and
-- lavi on the runtime path (see nix/generate.nix).

local usage = [[
Usage: lavi-generate <generator.lua> [options]

Prints the theme, or writes it with --out.

  --variant <name>  lavi, deep or deep-ember; repeatable (default: lavi)
  --all             Every variant (needs --out)
  --opts <json>     Options, passed to the generator as lavi.opts
  --out <dir>       Write files into this directory
  --watch           Regenerate when the generator changes (needs --out)
  --help            Show this help
]]

local function fail(message)
  io.stderr:write("lavi-generate: " .. message .. "\n")
  os.exit(1)
end

local generate = require("lush_theme.lavi.generate")

local path, out, watch
local opts, variants = {}, {}

local args = _G.arg
local i = 1
local function value()
  i = i + 1
  return args[i] or fail(args[i - 1] .. " needs a value")
end
while args[i] do
  local a = args[i]
  if a == "--help" or a == "-h" then
    io.stdout:write(usage)
    os.exit(0)
  elseif a == "--variant" then
    local ok, variant = pcall(generate.variant, value())
    if not ok then
      fail(variant)
    end
    table.insert(variants, variant)
  elseif a == "--all" then
    variants = vim.deepcopy(require("lush_theme.lavi.variants"))
  elseif a == "--opts" then
    local ok, decoded = pcall(vim.json.decode, value())
    if not ok or type(decoded) ~= "table" then
      fail("--opts must be a JSON object")
    end
    opts = decoded
  elseif a == "--out" then
    out = value()
  elseif a == "--watch" then
    watch = true
  elseif a:sub(1, 1) == "-" or path then
    fail("unexpected argument " .. a .. "\n\n" .. usage)
  else
    path = a
  end
  i = i + 1
end

if not path then
  fail("no generator given\n\n" .. usage)
end
if #variants == 0 then
  variants = { generate.variant("lavi") }
end
if not out and (watch or #variants > 1) then
  fail((watch and "--watch" or "more than one variant") .. " needs --out")
end

local function run()
  for _, variant in ipairs(variants) do
    local theme = generate.run(path, variant, opts)
    local content = table.concat(theme.lines, "\n") .. "\n"
    if out then
      vim.fn.mkdir(out, "p")
      local file = vim.fs.joinpath(out, theme.file)
      local fd = assert(io.open(file, "w"))
      fd:write(content)
      fd:close()
      -- Nix finds each variant's file here without knowing its extension.
      if vim.env.LAVI_VARIANT_LINKS then
        local links = vim.fs.joinpath(out, "variants")
        vim.fn.mkdir(links, "p")
        assert(vim.uv.fs_symlink("../" .. theme.file, vim.fs.joinpath(links, variant.name)))
      else
        io.stderr:write("wrote " .. file .. "\n")
      end
    else
      io.stdout:write(content)
    end
  end
end

local function modified()
  local stat = vim.uv.fs_stat(path)
  return stat and (stat.mtime.sec .. "." .. stat.mtime.nsec)
end

local last = modified()
local ok, err = pcall(run)
if not watch then
  if not ok then
    fail(tostring(err))
  end
  os.exit(0)
end

while true do
  if not ok then
    io.stderr:write("lavi-generate: " .. tostring(err) .. "\n")
  end
  vim.wait(2 ^ 30, function()
    local now = modified()
    return now ~= nil and now ~= last
  end, 200)
  last = modified()
  ok, err = pcall(run)
end
