-- Live reactive backdrops for themes that ship a sandboxed GLSL ES 3.00
-- backdrop.frag alongside colors.toml. Loaded automatically when the optional
-- omarchy-live-themes Hyprland plugin is installed; completely idle otherwise.

local paths = require("default.hypr.paths")

local PLUGIN_PATHS = {
  "/usr/lib/omarchy-live-themes/backdrop.so",
  "/usr/lib/omarchy-cinema/backdrop.so",
  paths.home .. "/.local/lib/omarchy-cinema/backdrop.so",
}

local function find_plugin()
  for _, path in ipairs(PLUGIN_PATHS) do
    local file = io.open(path, "r")
    if file then
      file:close()
      return path
    end
  end
  return nil
end

local function toggle_on(name)
  local file = io.open(paths.state_home .. "/omarchy/toggles/hypr/" .. name .. ".lua", "r")
  if file then
    file:close()
    return true
  end
  return false
end

local plugin = find_plugin()
if not plugin then
  return
end

-- Native code loads only while Hyprland starts (before monitors exist) and
-- stays loaded on reloads after, avoiding mid-session plugin load hangs.
-- Keeping it loaded across theme switches lets the plugin stay idle (0 draws)
-- on themes without backdrop.frag.
local loaded = false
if hl.get_loaded_plugins then
  for _, p in ipairs(hl.get_loaded_plugins()) do
    loaded = loaded or p.name == "backdrop"
  end
end
if loaded or (hl.get_monitors and #hl.get_monitors() == 0) then
  if hl.plugin and hl.plugin.load then
    hl.plugin.load(plugin)
  end
end

if o.software_rendering_defaults and o.software_rendering_defaults() then
  return
end

local theme_dir = paths.state_home .. "/omarchy/current/theme"
local shader = io.open(theme_dir .. "/backdrop.frag", "r")
if not shader then
  return
end
shader:close()

local colors = {}
local file = io.open(theme_dir .. "/colors.toml", "r")
if file then
  for line in file:lines() do
    local key, value = line:match('^%s*([%w_]+)%s*=%s*"(.-)"')
    if key then
      colors[key] = value
    end
  end
  file:close()
end

local opaque = toggle_on("window-opaque")
local no_anim = toggle_on("no-animations")

if not opaque and not no_anim then
  require("default.hypr.glass")()
  o.transparent_window(".*", "0.999 0.999")
  o.transparent_window({ tag = "terminal" }, "0.999 0.999")
  o.window({ tag = "chromium-based-browser" }, { opacity = "1 1" })
  o.window({ tag = "firefox-based-browser" }, { opacity = "1 1" })
end

-- Proportional breathing room around windows for the backdrop to show through
-- (64 px per 1440 px of the smallest monitor's shorter side), yielding to any
-- gaps set later by user config or toggles.
local function room()
  local short
  if hl.get_monitors then
    for _, m in ipairs(hl.get_monitors()) do
      local side = math.min(m.width, m.height) / m.scale
      short = math.min(short or side, side)
    end
  end
  return math.floor((short or 1440) * 64 / 1440 + 0.5)
end

local gaps = room()
local ours = { gaps_out = true, gaps_in = true }
local function apply_gaps(config)
  config({
    general = {
      gaps_out = ours.gaps_out and gaps or nil,
      gaps_in = ours.gaps_in and (gaps // 2) or nil,
    },
  })
end
apply_gaps(hl.config)

local base_config = hl.config
function hl.config(values)
  local general = type(values) == "table" and values.general
  if type(general) == "table" then
    ours.gaps_out = ours.gaps_out and general.gaps_out == nil
    ours.gaps_in = ours.gaps_in and general.gaps_in == nil
  end
  return base_config(values)
end

if hl.on then
  hl.on("monitor.layout_changed", function()
    if room() ~= gaps then
      gaps = room()
      apply_gaps(base_config)
    end
  end)
end

hl.config({
  render = { use_shader_blur_blend = not opaque and not no_anim },
})

local frost = {
  size = tonumber(colors.frost) or 3,
  passes = 2,
  brightness = colors.mode == "light" and 1 or nil,
}

if hl.on then
  hl.on("config.reloaded", function()
    if not no_anim then
      hl.config({ decoration = { blur = frost } })
    end
    if not opaque and not no_anim then
      o.window("org\\.gnome\\.Nautilus", { opacity = "0.999 0.999" })
    end
    hl.layer_rule({ match = { namespace = ".*" }, xray = true, ignore_alpha = 0.8 })
    hl.layer_rule({ match = { namespace = "^omarchy-.*" }, blur = true, xray = false })
    hl.layer_rule({ match = { namespace = "^omarchy-(bar|dock|notifications)$" }, xray = true })
    hl.layer_rule({ match = { namespace = "^omarchy-background$" }, blur = false })
  end)
end
