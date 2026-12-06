#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

require_command jq

OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-check" "$ROOT/themes/tokyo-night" "$ROOT/themes/rose-pine" >/dev/null ||
  fail "omarchy-theme-check validates dark and light stock themes"
pass "omarchy-theme-check validates stock themes"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT
mkdir -p "$test_tmp/empty-theme"
if OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-check" "$test_tmp/empty-theme" >/dev/null 2>&1; then
  fail "omarchy-theme-check rejects a theme missing colors.toml"
fi
pass "omarchy-theme-check rejects a theme missing colors.toml"

mkdir -p "$test_tmp/blank-colors"
: >"$test_tmp/blank-colors/colors.toml"
if OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-check" "$test_tmp/blank-colors" >/dev/null 2>&1; then
  fail "omarchy-theme-check rejects empty colors.toml"
fi
pass "omarchy-theme-check rejects empty colors.toml"

mkdir -p "$test_tmp/bad-hex"
cat >"$test_tmp/bad-hex/colors.toml" <<'EOF'
background = "not-a-color"
foreground = "#ffffff"
accent = "#0071e3"
EOF
if OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-check" "$test_tmp/bad-hex" >/dev/null 2>&1; then
  fail "omarchy-theme-check rejects malformed hex colors"
fi
pass "omarchy-theme-check rejects malformed hex colors"

mkdir -p "$test_tmp/legacy-light"
cat >"$test_tmp/legacy-light/colors.toml" <<'EOF'
background = "#eef2f6"
foreground = "#18202c"
accent = "#0060c0"
EOF
: >"$test_tmp/legacy-light/light.mode"
OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-check" "$test_tmp/legacy-light" >/dev/null ||
  fail "omarchy-theme-check supports legacy light.mode marker"
pass "omarchy-theme-check preserves legacy light.mode marker"

mkdir -p "$test_tmp/empty-accent"
cat >"$test_tmp/empty-accent/colors.toml" <<'EOF'
background = "#101010"
foreground = "#e6e6e6"
accent = ""
color4 = "#4da3ff"
EOF
if OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-check" "$test_tmp/empty-accent" >/dev/null 2>&1; then
  fail "omarchy-theme-check rejects empty accent string even when color4 exists"
fi
pass "omarchy-theme-check rejects empty accent string"

mkdir -p "$test_tmp/ACME {{Night}}"
cp "$ROOT/themes/tokyo-night/colors.toml" "$test_tmp/ACME {{Night}}/colors.toml"
OMARCHY_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/omarchy-theme-check" "$test_tmp/ACME {{Night}}" >/dev/null ||
  fail "omarchy-theme-check accepts valid theme names containing double braces"
pass "omarchy-theme-check accepts valid theme names containing double braces"
