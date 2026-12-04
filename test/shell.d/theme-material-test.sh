#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

require_command awk
require_command jq

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

# Verify all four guarantees across every bundled theme plus a light and dark
# material theme declaring all ten optional flat material tokens.
check_material_invariants() {
  local theme_json="$1"
  local label="$2"

  jq -e '
    .contract == 1
    and (.mode == "light" or .mode == "dark")
    and (.ansi | length == 16)
    and (.elevation.raised | test("inset|0 0 0"))
    and (.elevation.overlay | test("inset|0 0 0"))
  ' "$theme_json" >/dev/null || fail "theme.json matches v1 schema ($label)" "$(cat "$theme_json")"

  awk -v label="$label" '
    function hv(c) { return index("0123456789abcdef", tolower(c)) - 1 }
    function r(h) { return hv(substr(h, 2, 1)) * 16 + hv(substr(h, 3, 1)) }
    function g(h) { return hv(substr(h, 4, 1)) * 16 + hv(substr(h, 5, 1)) }
    function b(h) { return hv(substr(h, 6, 1)) * 16 + hv(substr(h, 7, 1)) }
    function abs(x) { return x < 0 ? -x : x }
    function md(a, c,    dr, dg, db, m) {
      dr = abs(r(a) - r(c)); dg = abs(g(a) - g(c)); db = abs(b(a) - b(c))
      m = dr > dg ? dr : dg
      return m > db ? m : db
    }
    function lin(v) { v /= 255.0; return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ^ 2.4 }
    function lum(h) { return 0.2126 * lin(r(h)) + 0.7152 * lin(g(h)) + 0.0722 * lin(b(h)) }
    function cr(a, c,    la, lb) {
      la = lum(a); lb = lum(c)
      return ((la > lb ? la : lb) + 0.05) / ((la < lb ? la : lb) + 0.05)
    }
    { v[$1] = $2 }
    END {
      glasses[1] = v["glass.base"]; glasses[2] = v["glass.raised"]
      glasses[3] = v["glass.sunken"]; glasses[4] = v["glass.deep"]
      planes[1] = glasses[1]; planes[2] = glasses[2]; planes[3] = glasses[3]; planes[4] = glasses[4]
      planes[5] = v["surface.base"]; planes[6] = v["surface.hover"]
      planes[7] = v["surface.selected"]; planes[8] = v["surface.muted"]; planes[9] = v["surface.overlay"]

      solids[1] = v["surface.base"]; solids[2] = v["surface.hover"]; solids[3] = v["surface.selected"]
      solids[4] = v["surface.muted"]; solids[5] = v["surface.overlay"]; solids[6] = v["accent.soft"]
      solids[7] = v["line.base"]; solids[8] = v["line.control"]; solids[9] = v["focus"]
      solids[10] = v["status.errorSurface"]; solids[11] = v["status.warningSurface"]; solids[12] = v["status.successSurface"]

      for (i = 1; i <= 12; i++) {
        for (j = 1; j <= 4; j++) {
          if (md(solids[i], glasses[j]) < 10) {
            printf "glass gap failed for %s: solid %s vs glass %s\n", label, solids[i], glasses[j] > "/dev/stderr"
            exit 1
          }
        }
      }
      for (j = 1; j <= 9; j++) {
        if (cr(v["text.base"], planes[j]) < 4.5 || cr(v["text.muted"], planes[j]) < 4.5) {
          printf "text contrast failed for %s on plane %s\n", label, planes[j] > "/dev/stderr"
          exit 1
        }
      }
      if (cr(v["text.onAccent"], v["accent.fill"]) < 4.5) {
        printf "onAccent contrast failed for %s\n", label > "/dev/stderr"
        exit 1
      }
      if (cr(v["line.control"], v["glass.base"]) < 3.0 || cr(v["line.control"], v["surface.base"]) < 3.0) {
        printf "line.control contrast failed for %s\n", label > "/dev/stderr"
        exit 1
      }
      if (cr(v["focus"], v["glass.base"]) < 3.0 || cr(v["focus"], v["surface.base"]) < 3.0) {
        printf "focus contrast failed for %s\n", label > "/dev/stderr"
        exit 1
      }
    }
  ' < <(jq -r '
    "glass.base\t\(.glass.base)",
    "glass.raised\t\(.glass.raised)",
    "glass.sunken\t\(.glass.sunken)",
    "glass.deep\t\(.glass.deep)",
    "surface.base\t\(.surface.base)",
    "surface.hover\t\(.surface.hover)",
    "surface.selected\t\(.surface.selected)",
    "surface.muted\t\(.surface.muted)",
    "surface.overlay\t\(.surface.overlay)",
    "text.base\t\(.text.base)",
    "text.muted\t\(.text.muted)",
    "text.accent\t\(.text.accent)",
    "text.onAccent\t\(.text.onAccent)",
    "accent.fill\t\(.accent.fill)",
    "accent.soft\t\(.accent.soft)",
    "focus\t\(.focus)",
    "line.base\t\(.line.base)",
    "line.control\t\(.line.control)",
    "status.errorSurface\t\(.status.errorSurface)",
    "status.warningSurface\t\(.status.warningSurface)",
    "status.successSurface\t\(.status.successSurface)"
  ' "$theme_json") || fail "material guarantees hold ($label)"
}

render_fixture() {
  local name="$1"
  local colors_file="$2"
  local home="$test_tmp/home-$name"
  local next="$home/.local/state/omarchy/current/next-theme"

  mkdir -p "$next"
  cp "$colors_file" "$next/colors.toml"
  HOME="$home" OMARCHY_PATH="$ROOT" OMARCHY_THEME_NAME="$name" PATH="$ROOT/bin:$PATH" \
    "$ROOT/bin/omarchy-theme-set-templates"
  echo "$next"
}

# Every bundled theme renders valid theme.json, theme.css, t3code.json, and
# holds all four material guarantees.
checked=0
for colors in "$ROOT"/themes/*/colors.toml; do
  theme_dir=$(dirname "$colors")
  slug=$(basename "$theme_dir")
  next=$(render_fixture "$slug" "$colors")
  [[ -f $next/theme.json && -f $next/theme.css ]] || fail "theme.json and theme.css render for $slug"
  jq empty "$next/t3code.json" || fail "t3code.json is valid JSON for $slug"
  check_material_invariants "$next/theme.json" "$slug"
  (( ++checked ))
done
(( checked > 0 )) || fail "bundled themes were checked"
pass "all $checked bundled themes hold the four material guarantees"

# Stock themes without material tokens preserve stock Hyprland defaults (no
# rounding override, no shadow override) and stock alert red.
tokyo_next="$test_tmp/home-tokyo-night/.local/state/omarchy/current/next-theme"
! grep -q 'decoration =' "$tokyo_next/hyprland.lua" || fail "stock theme omits Hyprland decoration overrides"
pass "stock themes without material tokens preserve stock Hyprland defaults"

# A light material theme with all ten flat tokens emits matching contract,
# pill controls, bevel elevation, sans labels, and Hyprland rounding/shadow.
light_colors="$test_tmp/wii-colors.toml"
cat >"$light_colors" <<'TOML'
mode = "light"
accent = "#009ac7"
background = "#e4e6e9"
lighter_background = "#eceef0"
dark_background = "#d7dade"
darker_background = "#c8ccd2"
foreground = "#1e2228"
muted = "#5e6570"
red = "#c23b3b"
yellow = "#9c6d00"
green = "#1f8a5b"
orange = "#c95b12"
radius = "14"
control_shape = "pill"
line = "foreground"
line_width = "1"
elevation = "bevel"
label_font = "sans"
label_case = "none"
label_tracking = "0.02"
label_weight = "600"
alert = "red"
TOML

wii_next=$(render_fixture "wii" "$light_colors")
check_material_invariants "$wii_next/theme.json" "wii"
[[ $(jq -r '.shape.radius' "$wii_next/theme.json") == "14" ]] || fail "radius token reaches theme.json"
[[ $(jq -r '.shape.control' "$wii_next/theme.json") == "9999" ]] || fail "pill control_shape reaches theme.json"
[[ $(jq -r '.elevation.style' "$wii_next/theme.json") == "bevel" ]] || fail "bevel elevation reaches theme.json"
[[ $(jq -r '.label.font' "$wii_next/theme.json") == "sans" ]] || fail "sans label_font reaches theme.json"
grep -q 'rounding = 14' "$wii_next/hyprland.lua" || fail "radius token sets Hyprland rounding"
grep -q 'shadow = {' "$wii_next/hyprland.lua" || fail "bevel elevation enables Hyprland shadow"
grep -q 'min(calc(var(--omarchy-radius) \* 1000), 9999px)' "$wii_next/t3code.css" || fail "pill control_shape uses corners-aware pill radius in T3 Code CSS"
pass "light material theme compiles contract, T3 Code chrome, and Hyprland rounding"

# A dark neon theme (Tron Legacy style) uses accent glow, uppercase tracking,
# and custom orange alert in shell.toml.
tron_colors="$test_tmp/tron-colors.toml"
cat >"$tron_colors" <<'TOML'
mode = "dark"
accent = "#39c8ff"
background = "#090f18"
lighter_background = "#101a29"
dark_background = "#060b12"
darker_background = "#04070c"
foreground = "#d7ecff"
muted = "#6e8da8"
red = "#ff4e6a"
orange = "#ff8c2e"
yellow = "#ffd15c"
green = "#3cffb4"
radius = "0"
control_shape = "match"
line = "accent"
line_width = "1"
elevation = "glow"
label_font = "mono"
label_case = "upper"
label_tracking = "0.12"
label_weight = "400"
alert = "orange"
TOML

tron_next=$(render_fixture "tron-legacy" "$tron_colors")
check_material_invariants "$tron_next/theme.json" "tron-legacy"
[[ $(jq -r '.elevation.style' "$tron_next/theme.json") == "glow" ]] || fail "glow elevation reaches theme.json"
[[ $(jq -r '.label.case' "$tron_next/theme.json") == "upper" ]] || fail "upper label_case reaches theme.json"
grep -q 'color = "rgba(39c8ff40)"' "$tron_next/hyprland.lua" || fail "glow elevation tints Hyprland shadow with accent"
grep -q 'active           = "#ff8c2e"' "$tron_next/shell.toml" || fail "alert token drives shell.toml bar active color"
pass "dark glow material theme compiles accent shadow, uppercase labels, and custom alert"

# Generated hyprland.lua stays valid Lua across stock, light bevel, and dark glow.
if command -v luac >/dev/null; then
  for lua_file in "$tokyo_next/hyprland.lua" "$wii_next/hyprland.lua" "$tron_next/hyprland.lua" "$ROOT/default/hypr/live-backdrop.lua"; do
    luac -p "$lua_file" || fail "valid Lua syntax ($lua_file)"
  done
  pass "generated hyprland.lua and default/hypr/live-backdrop.lua parse cleanly"
fi

# Motion presets emit timed curves and collapse to 0ms when No animations is on.
printf '%s\nmotion = "spring"\n' "$(cat "$light_colors")" >"$test_tmp/spring.toml"
spring_next=$(render_fixture "spring" "$test_tmp/spring.toml")
[[ $(jq -r '.motion.style' "$spring_next/theme.json") == "spring" ]] || fail "spring motion preset reaches theme.json"
(( $(jq -r '.motion.fast' "$spring_next/theme.json") == 140 )) || fail "spring fast duration is 140ms"

no_anim_home="$test_tmp/home-no-anim"
mkdir -p "$no_anim_home/.local/state/omarchy/toggles/hypr" "$no_anim_home/.local/state/omarchy/current/next-theme"
touch "$no_anim_home/.local/state/omarchy/toggles/hypr/no-animations.lua"
cp "$test_tmp/spring.toml" "$no_anim_home/.local/state/omarchy/current/next-theme/colors.toml"
HOME="$no_anim_home" XDG_STATE_HOME="$no_anim_home/.local/state" OMARCHY_PATH="$ROOT" OMARCHY_THEME_NAME="spring" PATH="$ROOT/bin:$PATH" \
  "$ROOT/bin/omarchy-theme-set-templates"
[[ $(jq -r '.motion.reduced' "$no_anim_home/.local/state/omarchy/current/next-theme/theme.json") == "true" ]] || fail "no-animations marks motion.reduced true"
(( $(jq -r '.motion.fast' "$no_anim_home/.local/state/omarchy/current/next-theme/theme.json") == 0 )) || fail "no-animations zeroes motion durations"
pass "motion presets compile and obey Omarchy's No animations toggle"
