#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

require_command jq

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

home="$test_tmp/home"
next="$home/.local/state/omarchy/current/next-theme"
mkdir -p "$next"

# 1. Stock 16-color theme renders valid Material Protocol v1 JSON & CSS.
cp "$ROOT/themes/tokyo-night/colors.toml" "$next/colors.toml"
HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"

[[ -f $next/theme.json && -f $next/theme.css ]] || fail "theme.json and theme.css are generated from stock colors.toml"
jq -e '.contract == 1 and .mode == "dark" and (.glass.base | startswith("#")) and (.surface.hover | startswith("#")) and (.text.onAccent | startswith("#")) and .motion.style == "glide"' "$next/theme.json" >/dev/null ||
  fail "theme.json contains valid Material Protocol v1 schema"
! grep -q '{{' "$next/theme.json" && ! grep -q '{{' "$next/theme.css" ||
  fail "theme.json and theme.css have no unresolved template tokens"
grep -q -- '--omarchy-surface-hover:' "$next/theme.css" ||
  fail "theme.css exposes semantic --omarchy-* custom properties"
pass "stock theme emits valid theme.json and theme.css"

# 2. Optional material keys in colors.toml propagate cleanly to theme.json & theme.css.
rm -f "$next/theme.json" "$next/theme.css"
cat >"$next/colors.toml" <<'EOF'
mode = "light"
accent = "#0071e3"
background = "#edf3f9"
foreground = "#11161f"
muted = "#3a4456"
glass = "0.35"
radius = "18"
control_shape = "pill"
line = "accent"
line_width = "2"
elevation = "bevel"
label_font = "sans"
label_case = "upper"
label_tracking = "0.12"
label_weight = "600"
motion = "spring"
EOF
HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"

jq -e '.mode == "light" and .glass.amount == 0.35 and .shape.radius == 18 and .shape.control == 9999 and .line.width == 2 and .elevation.style == "bevel" and .label.font == "sans" and .label.case == "upper" and .label.weight == 600 and .motion.style == "spring" and .motion.fast == 140' "$next/theme.json" >/dev/null ||
  fail "optional material keys propagate accurately to theme.json"
grep -q -- '--omarchy-radius-control: 9999px;' "$next/theme.css" ||
  fail "pill control_shape propagates to theme.css"
pass "optional material tokens propagate cleanly to theme.json and theme.css"

# 3. Reduced-motion toggle zeroes motion timings.
rm -f "$next/theme.json" "$next/theme.css"
mkdir -p "$home/.local/state/omarchy/toggles/hypr"
: >"$home/.local/state/omarchy/toggles/hypr/no-animations.lua"
HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"

jq -e '.motion.reduced == true and .motion.fast == 0 and .motion.normal == 0 and .motion.slow == 0' "$next/theme.json" >/dev/null ||
  fail "no-animations toggle zeroes motion durations in theme.json"
pass "reduced-motion toggle zeroes motion timings"

# 4. Degenerate same-color accents still guarantee >= 10/255 glass-gap on dark & light palettes.
rm -f "$home/.local/state/omarchy/toggles/hypr/no-animations.lua"
for case_spec in "dark:#101010:#e6e6e6:#101010" "light:#f0f0f0:#111111:#efefef"; do
  IFS=: read -r cmode cbg cfg cacc <<<"$case_spec"
  cat >"$next/colors.toml" <<EOF
mode = "$cmode"
background = "$cbg"
foreground = "$cfg"
accent = "$cacc"
EOF
  HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"
  jq -e '
    def ch(c; i): (c[i:i+2] | explode | ((.[0] | if . >= 97 then . - 87 else . - 48 end) * 16 + (.[1] | if . >= 97 then . - 87 else . - 48 end)));
    def md(a; b): [((ch(a;1)-ch(b;1))|fabs), ((ch(a;3)-ch(b;3))|fabs), ((ch(a;5)-ch(b;5))|fabs)] | max;
    [.glass.base, .glass.raised, .glass.sunken, .glass.deep] as $g |
    [.surface.base, .surface.hover, .surface.selected] as $s |
    all($s[]; . as $sv | all($g[]; md($sv; .) >= 10))
  ' "$next/theme.json" >/dev/null || fail "$cmode degenerate accent keeps >= 10/255 glass gap"
done
pass "degenerate dark and light accents still maintain >= 10/255 glass gap"

# 5. Theme names with quotes and backslashes produce valid JSON and overwrite stale theme.json.
printf '{}' >"$next/theme.json"
printf '/* {{ broken }} */\n' >"$next/theme.css"
cp "$ROOT/themes/tokyo-night/colors.toml" "$next/colors.toml"
HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" OMARCHY_THEME_NAME='Paper "Night" \ v1' PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"
jq -e '.name == "Paper \"Night\" \\ v1" and .contract == 1' "$next/theme.json" >/dev/null ||
  fail "quotes and backslashes in theme name serialize to valid JSON and overwrite stale theme.json"
! grep -q '{{' "$next/theme.css" || fail "stale theme.css is overwritten by contract template"
pass "special characters in theme names produce valid JSON and overwrite stale contracts"

# 6. Missing --name argument or option-like value fails cleanly without looping.
if "$ROOT/bin/omarchy-theme-material-palette" --name </dev/null >/dev/null 2>&1; then
  fail "omarchy-theme-material-palette rejects --name without a value"
fi
if "$ROOT/bin/omarchy-theme-material-palette" --name --bogus </dev/null >/dev/null 2>&1; then
  fail "omarchy-theme-material-palette rejects option-like --name value"
fi
pass "omarchy-theme-material-palette rejects missing or option-like values"

# 7. Renderer propagates palette failure instead of publishing unresolved templates.
rm -f "$next/theme.json" "$next/theme.css"
cat >"$next/colors.toml" <<'EOF'
background = "#101010"
foreground = "#e6e6e6"
accent = "not-hex"
EOF
if HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates" >/dev/null 2>&1; then
  fail "omarchy-theme-set-templates fails when core palette colors are invalid"
fi
[[ ! -f $next/theme.json && ! -f $next/theme.css ]] ||
  fail "failed template render does not publish broken theme.json or theme.css"
pass "omarchy-theme-set-templates propagates palette failure cleanly"

# 8. Supported non-hex color formats (rgb(), rgba(), 0xAARRGGBB) normalize and render cleanly.
rm -f "$next/theme.json" "$next/theme.css"
cat >"$next/colors.toml" <<'EOF'
background = "rgb(26, 27, 38)"
foreground = "0xffa9b1d6"
accent = "rgba(122,162,247,0.9)"
muted = "rgb(565f89)"
EOF
HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"
jq -e '.contract == 1 and .glass.base == "#1a1b26" and (.text.muted | startswith("#")) and (.accent.fill | startswith("#"))' "$next/theme.json" >/dev/null ||
  fail "rgb(), rgba(), and 0xAARRGGBB core colors render valid Material Protocol contract"
pass "rgb(), rgba(), and 0xAARRGGBB palette colors normalize cleanly"

# 9. Every stock theme holds >= 4.5:1 contrast for text.base and text.muted on all glass and solid surfaces (including selected and muted).
for theme_dir in "$ROOT"/themes/*/; do
  [[ -f $theme_dir/colors.toml ]] || continue
  rm -rf "$next" && mkdir -p "$next"
  cp "$theme_dir/colors.toml" "$next/colors.toml"
  [[ ! -f $theme_dir/light.mode ]] || cp "$theme_dir/light.mode" "$next/light.mode"
  HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" OMARCHY_THEME_NAME="$(basename "$theme_dir")" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"
  jq -e '
    def hexv(c): c | explode | ((.[0] | if . >= 97 then . - 87 else . - 48 end) * 16 + (.[1] | if . >= 97 then . - 87 else . - 48 end));
    def lin(v): (v / 255.0) as $x | if $x <= 0.04045 then $x / 12.92 else pow(($x + 0.055) / 1.055; 2.4) end;
    def lum(c): 0.2126 * lin(hexv(c[1:3])) + 0.7152 * lin(hexv(c[3:5])) + 0.0722 * lin(hexv(c[5:7]));
    def cr(a; b): [lum(a), lum(b)] | ((max + 0.05) / (min + 0.05));
    [.glass.base, .glass.raised, .glass.sunken, .glass.deep, .surface.base, .surface.hover, .surface.selected, .surface.muted] as $planes |
    all($planes[]; cr($root.text.base; .) >= 4.5 and cr($root.text.muted; .) >= 4.5)
  ' --argjson root "$(cat "$next/theme.json")" "$next/theme.json" >/dev/null ||
    fail "$(basename "$theme_dir") holds >= 4.5:1 text.base and text.muted contrast across all emitted surfaces"
done
pass "every stock theme holds >= 4.5:1 text contrast on all glass and solid surfaces"

# 10. omarchy-theme-set keeps the current theme intact when template rendering fails.
state_home="$test_tmp/switch-home"
mkdir -p "$state_home/.config/omarchy/themes/broken" "$state_home/.local/state/omarchy/current"
cat >"$state_home/.config/omarchy/themes/broken/colors.toml" <<'EOF'
background = "#101010"
foreground = "#e6e6e6"
accent = "not-a-color"
EOF
HOME="$state_home" XDG_STATE_HOME="$state_home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" \
  OMARCHY_THEME_HEADLESS=1 OMARCHY_THEME_SKIP_BACKGROUND=1 XDG_RUNTIME_DIR="$test_tmp" \
  bash "$ROOT/bin/omarchy-theme-set" tokyo-night >/dev/null 2>&1 ||
  fail "baseline omarchy-theme-set tokyo-night succeeds"
if HOME="$state_home" XDG_STATE_HOME="$state_home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" \
  OMARCHY_THEME_HEADLESS=1 OMARCHY_THEME_SKIP_BACKGROUND=1 XDG_RUNTIME_DIR="$test_tmp" \
  bash "$ROOT/bin/omarchy-theme-set" broken >/dev/null 2>&1; then
  fail "omarchy-theme-set rejects a theme whose templates fail to render"
fi
[[ $(cat "$state_home/.local/state/omarchy/current/theme.name") == "tokyo-night" ]] ||
  fail "failed template render preserves current theme.name"
[[ -f $state_home/.local/state/omarchy/current/theme/theme.json && -f $state_home/.local/state/omarchy/current/theme/hyprland.lua ]] ||
  fail "failed template render preserves working current theme files"
[[ ! -e $state_home/.local/state/omarchy/current/next-theme ]] ||
  fail "failed template render cleans up staging next-theme directory"
pass "omarchy-theme-set preserves the working theme when template rendering fails"

# 11. Stock theme t3code.css keeps live --omarchy-radius for control_shape=match.
rm -rf "$next" && mkdir -p "$next"
cp "$ROOT/themes/tokyo-night/colors.toml" "$next/colors.toml"
HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"
grep -q -- '--omarchy-control-radius: var(--omarchy-radius);' "$next/t3code.css" ||
  fail "stock theme t3code.css derives control radius from live --omarchy-radius"
pass "stock theme t3code.css preserves live rounded controls"

# 12. omarchy-theme-set-gnome wires current/theme/gtk.css into GTK4 while preserving user CSS, symlinks, and read-only files.
stub_bin="$test_tmp/bin"
mkdir -p "$stub_bin" "$home/.local/state/omarchy/current/theme" "$home/.config/gtk-4.0" "$test_tmp/dots"
printf '#!/bin/bash\nexit 0\n' >"$stub_bin/gsettings"
printf '#!/bin/bash\nexit 0\n' >"$stub_bin/dconf"
chmod +x "$stub_bin/gsettings" "$stub_bin/dconf"
cp "$ROOT/themes/tokyo-night/colors.toml" "$home/.local/state/omarchy/current/theme/colors.toml"
cp "$next/gtk.css" "$home/.local/state/omarchy/current/theme/gtk.css"
printf 'label { color: red; }\n' >"$test_tmp/dots/gtk.css"
chmod 0644 "$test_tmp/dots/gtk.css"
ln -sf "$test_tmp/dots/gtk.css" "$home/.config/gtk-4.0/gtk.css"

HOME="$home" XDG_CONFIG_HOME="$home/.config" DBUS_SESSION_BUS_ADDRESS="unix:path=/tmp/fake" PATH="$stub_bin:$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-gnome"
HOME="$home" XDG_CONFIG_HOME="$home/.config" DBUS_SESSION_BUS_ADDRESS="unix:path=/tmp/fake" PATH="$stub_bin:$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-gnome"
[[ -L $home/.config/gtk-4.0/gtk.css ]] || fail "omarchy-theme-set-gnome preserves symlinked gtk.css"
[[ $(stat -c '%a' "$test_tmp/dots/gtk.css") == 644 ]] || fail "omarchy-theme-set-gnome preserves gtk.css permissions"
grep -qx 'label { color: red; }' "$test_tmp/dots/gtk.css" || fail "omarchy-theme-set-gnome preserves user gtk.css rules"
(( $(grep -c 'omarchy-theme begin' "$test_tmp/dots/gtk.css") == 1 )) || fail "omarchy-theme-set-gnome imports gtk.css idempotently"
grep -qxF "@import url(\"file://$home/.local/state/omarchy/current/theme/gtk.css\");" "$test_tmp/dots/gtk.css" ||
  fail "omarchy-theme-set-gnome imports current theme gtk.css"

# Read-only gtk.css is left untouched with original mode.
rm -f "$home/.config/gtk-4.0/gtk.css"
printf 'label { color: blue; }\n' >"$home/.config/gtk-4.0/gtk.css"
chmod 0444 "$home/.config/gtk-4.0/gtk.css"
HOME="$home" XDG_CONFIG_HOME="$home/.config" DBUS_SESSION_BUS_ADDRESS="unix:path=/tmp/fake" PATH="$stub_bin:$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-gnome"
[[ $(stat -c '%a' "$home/.config/gtk-4.0/gtk.css") == 444 ]] || fail "omarchy-theme-set-gnome leaves read-only gtk.css permissions unchanged"
[[ $(<"$home/.config/gtk-4.0/gtk.css") == 'label { color: blue; }' ]] || fail "omarchy-theme-set-gnome leaves read-only gtk.css content untouched"
chmod 0644 "$home/.config/gtk-4.0/gtk.css"
pass "omarchy-theme-set-gnome wires GTK4 gtk.css idempotently while preserving user CSS, symlinks, and read-only files"

# 13. Declarative Hyprland animations & geometry: stock themes keep defaults; expressive themes compile valid Lua + shell [motion]/[material] + backdrop flag.
rm -rf "$next" && mkdir -p "$next"
cp "$ROOT/themes/tokyo-night/colors.toml" "$next/colors.toml"
HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"
jq -e '.world.backdrop == false and (.motion.curve | length == 4) and .motion.scale == 1' "$next/theme.json" >/dev/null ||
  fail "stock theme emits default motion scale/curve and world.backdrop=false"
if command -v lua >/dev/null; then
  out=$(lua - "$next/hyprland.lua" <<'LUA'
local rounding, border_size, curves, anims = nil, nil, 0, 0
hl = {
  config = function(c)
    if c.decoration and c.decoration.rounding ~= nil then rounding = c.decoration.rounding end
    if c.general and c.general.border_size ~= nil then border_size = c.general.border_size end
  end,
  curve = function() curves = curves + 1 end,
  animation = function() anims = anims + 1 end,
}
dofile(arg[1])
print(tostring(rounding), tostring(border_size), curves, anims)
LUA
)
  [[ $out == $'nil\tnil\t0\t0' ]] || fail "stock theme hyprland.lua leaves rounding, border_size, and animations untouched (got: $out)"
fi
pass "stock theme hyprland.lua preserves default compositor animations and geometry"

rm -rf "$next" && mkdir -p "$next"
cat >"$next/colors.toml" <<'EOF'
mode = "light"
background = "#eaf0f8"
foreground = "#0a0f18"
accent = "#0071e3"
radius = "18"
border_width = "1"
control_shape = "pill"
elevation = "bevel"
motion = "spring"
motion_speed = "1.2"
window_open = "slide"
workspace_motion = "slide"
EOF
printf '// omarchy-cinema contract 17\n' >"$next/backdrop.frag"
HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"
jq -e '.world.backdrop == true and .shape.radius == 18 and .shape.controlShape == "pill" and .motion.style == "spring" and .motion.windowOpen == "slide" and .motion.workspace == "slide" and .motion.curve[1] == 1.36' "$next/theme.json" >/dev/null ||
  fail "expressive theme emits synchronized world.backdrop, motion curve, and shape tokens in theme.json"
grep -q '^\[motion\]' "$next/shell.toml" && grep -q '^style  = "spring"' "$next/shell.toml" && grep -q '^backdrop       = true' "$next/shell.toml" ||
  fail "shell.toml emits synchronized [motion] and [material] sections"
if command -v lua >/dev/null; then
  out=$(lua - "$next/hyprland.lua" <<'LUA'
local rounding, border_size, curve_name, cy1, win_in_style, ws_style = nil, nil, nil, nil, nil, nil
hl = {
  config = function(c)
    if c.decoration and c.decoration.rounding ~= nil then rounding = c.decoration.rounding end
    if c.general and c.general.border_size ~= nil then border_size = c.general.border_size end
  end,
  curve = function(name, def) curve_name = name; cy1 = def.points[1][2] end,
  animation = function(a)
    if a.leaf == "windowsIn" then win_in_style = a.style end
    if a.leaf == "workspaces" then ws_style = a.style end
  end,
}
dofile(arg[1])
print(rounding, border_size, curve_name, cy1, win_in_style, ws_style)
LUA
)
  [[ $out == $'18\t1\tomarchyTheme\t1.36\tslide\tslide' ]] ||
    fail "expressive theme hyprland.lua compiles spring curve, rounding, border_size, and styles (got: $out)"
fi
pass "expressive theme compiles declarative Hyprland animations, Quickshell [motion]/[material], and world.backdrop"

# 14. Invalid optional motion/geometry tokens are ignored safely without overriding Hyprland defaults.
rm -rf "$next" && mkdir -p "$next"
cat >"$next/colors.toml" <<'EOF'
background = "#101010"
foreground = "#e6e6e6"
accent = "#4da3ff"
radius = "abc"
border_width = "bogus"
motion = "teleport"
motion_speed = "fast"
EOF
HOME="$home" XDG_STATE_HOME="$home/.local/state" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"
jq -e '.shape.radius == 0 and .motion.style == "glide" and .motion.scale == 1' "$next/theme.json" >/dev/null ||
  fail "malformed optional tokens fall back safely"
if command -v lua >/dev/null; then
  out=$(lua - "$next/hyprland.lua" <<'LUA'
local rounding, border_size, curves = nil, nil, 0
hl = {
  config = function(c)
    if c.decoration and c.decoration.rounding ~= nil then rounding = c.decoration.rounding end
    if c.general and c.general.border_size ~= nil then border_size = c.general.border_size end
  end,
  curve = function() curves = curves + 1 end,
  animation = function() end,
}
dofile(arg[1])
print(tostring(rounding), tostring(border_size), curves)
LUA
)
  [[ $out == $'nil\tnil\t0' ]] || fail "malformed optional tokens do not emit compositor overrides (got: $out)"
fi
pass "malformed optional tokens fall back cleanly without overriding Hyprland defaults"
