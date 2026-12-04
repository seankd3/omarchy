#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

require_command jq

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

# Renders a colors.toml the way a theme switch does and prints where.
render() {
  local home="$test_tmp/$1"
  local next="$home/.local/state/omarchy/current/next-theme"

  mkdir -p "$next"
  cp "$2" "$next/colors.toml"
  HOME="$home" OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-set-templates"
  echo "$next"
}

# Prints each role that falls short of WCAG on the background, the selected fill
# or, for text on the accent, the accent.
unreadable() {
  jq -r '
    def channel(i): .[i:i+2] | ascii_downcase | explode | map(if . >= 97 then . - 87 else . - 48 end) | .[0] * 16 + .[1];
    def linear: . / 255 | if . <= 0.04045 then . / 12.92 else pow((. + 0.055) / 1.055; 2.4) end;
    def luminance: [channel(1), channel(3), channel(5)] | map(linear) | 0.2126 * .[0] + 0.7152 * .[1] + 0.0722 * .[2];
    def contrast(a; b): [(a | luminance), (b | luminance)] | (max + 0.05) / (min + 0.05);
    . as $t
    | ([["text", .text.base, 4.5], ["muted", .text.muted, 4.5], ["accent", .text.accent, 4.5],
        ["error", .status.error, 4.5], ["warning", .status.warning, 4.5], ["success", .status.success, 4.5],
        ["focus", .focus, 3], ["line.control", .line.control, 3]][]
       | select(contrast(.[1]; $t.background) < .[2] or contrast(.[1]; $t.surface.selected) < .[2])
       | "\(.[0]) \(.[1])"),
      (select(contrast(.text.onAccent; .accent) < 4.5) | "onAccent \(.text.onAccent) on \(.accent)")
  ' "$1"
}

checked=0
for colors in "$ROOT"/themes/*/colors.toml; do
  slug=$(basename "$(dirname "$colors")")
  next=$(render "$slug" "$colors")
  jq empty "$next/theme.json" 2>/dev/null || fail "$slug renders theme.json as JSON" "$(cat "$next/theme.json")"
  ! grep -q '{{' "$next/theme.css" "$next/theme.json" || fail "$slug resolves every role" "$(grep -h '{{' "$next/theme.css" "$next/theme.json")"
  short=$(unreadable "$next/theme.json")
  [[ -z $short ]] || fail "$slug roles read on its background, selected fill and accent" "$short"
  (( ++checked ))
done
(( checked >= 20 )) || fail "the bundled themes were checked" "only $checked"
pass "all $checked bundled themes render readable roles in theme.json and theme.css"

printf 'background = "#1a1b26"\nforeground = "#a9b1d6"\naccent = "#7aa2f7"\nmotion = "spring"\n' >"$test_tmp/spring.toml"
spring=$(render spring "$test_tmp/spring.toml")
[[ $(jq -c '.motion' "$spring/theme.json") == '{"fast":160,"normal":280,"slow":480,"ease":"cubic-bezier(0.34, 1.36, 0.64, 1)"}' ]] ||
  fail "a theme's motion preset reaches theme.json" "$(jq -c '.motion' "$spring/theme.json")"
grep -q -- '--omarchy-motion-normal: 280ms;' "$spring/theme.css" || fail "a theme's motion preset reaches theme.css"

printf 'background = "#1a1b26"\nforeground = "#a9b1d6"\naccent = "#7aa2f7"\nmotion = "wobble"\n' >"$test_tmp/wobble.toml"
wobble=$(render wobble "$test_tmp/wobble.toml")
[[ $(jq -c '.motion' "$wobble/theme.json") == '{"fast":120,"normal":200,"slow":400,"ease":"cubic-bezier(0.23, 1, 0.32, 1)"}' ]] ||
  fail "an unknown motion falls back to the shell's glide" "$(jq -c '.motion' "$wobble/theme.json")"
pass "a theme picks its motion, and an unknown one glides"
