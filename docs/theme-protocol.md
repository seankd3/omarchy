# Omarchy Theme Material Protocol (v1)

Every Omarchy theme switch generates two universal contract files alongside the app-specific templates so any desktop, Electron, web, GTK, Qt, or TUI application can inherit a theme's full look (colors, glass-safe solid surfaces, corner radii, borders, elevation, and label typography) without per-theme code.

## Runtime files and reload trigger

`omarchy-theme-set-templates` writes both files into `~/.local/state/omarchy/current/theme/` on every switch:

- `~/.local/state/omarchy/current/theme/theme.css` (CSS custom properties and `color-scheme`)
- `~/.local/state/omarchy/current/theme/theme.json` (identical values as JSON)

Applications watch `~/.local/state/omarchy/current/theme.generation` (or the directory swap) and re-read when it changes. When the file is absent, an application keeps its built-in default theme.

## Optional material tokens in `colors.toml`

A theme may declare up to ten optional flat quoted keys in `colors.toml`. Every key defaults to Omarchy's stock look when omitted, and every key is pure data safe for `omarchy theme install` without shipping Lua code:

| Key | Allowed values | Default |
|---|---|---|
| `radius` | `0` to `24` (px) | omitted (keeps Hyprland's live rounding; *Corners* toggles always win) |
| `control_shape` | `match`, `pill` | `match` |
| `line` | `foreground`, `accent` | `foreground` |
| `line_width` | `1`, `2` (px) | `1` |
| `elevation` | `flat`, `bevel`, `shadow`, `glow` | `flat` |
| `label_font` | `mono`, `sans` | `mono` |
| `label_case` | `none`, `upper` | `none` |
| `label_tracking` | `0` to `0.2` (em) | `0` |
| `label_weight` | `300` to `800` | `400` |
| `alert` | any palette key or `#rrggbb` | `red` |
| `motion` | `glide`, `snap`, `spring`, `step` | `glide` |

## Schema

CSS custom property names mirror the JSON paths (`--omarchy-<section>-<key>`):

| JSON path | CSS property | Role |
|---|---|---|
| `mode` | `color-scheme` | `"light"` or `"dark"` |
| `glass.base` | `--omarchy-glass-base` | Main window background (turns to compositor glass) |
| `glass.raised` | `--omarchy-glass-raised` | Secondary glass plane |
| `glass.sunken` | `--omarchy-glass-sunken` | Sidebar / recessed glass plane |
| `glass.deep` | `--omarchy-glass-deep` | Deepest glass plane |
| `glass.amount` | `--omarchy-glass-amount` | Theme glass opacity (`0` clear to `1` solid) |
| `surface.base` | `--omarchy-surface-base` | Solid cards, inputs, code blocks, controls |
| `surface.hover` | `--omarchy-surface-hover` | Solid hover fill |
| `surface.selected` | `--omarchy-surface-selected` | Solid selected row fill |
| `surface.muted` | `--omarchy-surface-muted` | Solid secondary badge/chip fill |
| `surface.overlay` | `--omarchy-surface-overlay` | Solid popovers, menus, dialogs, tooltips |
| `text.base` | `--omarchy-text-base` | Primary body text |
| `text.muted` | `--omarchy-text-muted` | Secondary / caption text |
| `text.accent` | `--omarchy-text-accent` | Accent-colored text and links |
| `text.onAccent` | `--omarchy-text-on-accent` | Text placed on `accent.fill` |
| `accent.fill` | `--omarchy-accent-fill` | Primary action fill |
| `accent.soft` | `--omarchy-accent-soft` | Tinted callout / message bubble fill |
| `focus` | `--omarchy-focus` | Focus ring and active selection outline |
| `line.base` | `--omarchy-line-base` | Subtle hairline dividers |
| `line.control` | `--omarchy-line-control` | Interactive control and overlay borders |
| `line.width` | `--omarchy-line-width` | Border stroke width (`1px` or `2px`) |
| `status.{error,warning,success}` | `--omarchy-status-{error,warning,success}` | Semantic status text/icons (plus `*-surface`) |
| `ansi[0..15]` | — | 16 terminal colors |
| `shape.radius` | `--omarchy-radius` | Framed corner radius (`0px` to `24px`) |
| `shape.control` | `--omarchy-radius-control` | Control radius (`9999px` for pill, else matched) |
| `elevation.raised` | `--omarchy-elev-raised` | Inset/zero-blur card edge highlight |
| `elevation.overlay` | `--omarchy-elev-overlay` | Inset/zero-blur overlay ring |
| `label.{font,case,tracking,weight}` | `--omarchy-label-{font,transform,tracking,weight}` | Header and UI label style |
| `motion.{style,fast,normal,slow,reduced}` | `--omarchy-motion-{style,fast,normal,slow}` | Theme motion personality and durations (auto-zeroed when *No animations* is on) |
| `motion.{easeStandard,easeEnter,easeExit}` | `--omarchy-ease-{standard,enter,exit}` | Easing curves for transitions, entrances, and exits |

## Four guarantees

`omarchy-theme-material-palette` enforces four invariants on every theme, light or dark:

1. Glass safety: every `surface.*`, `line.*`, `accent.soft`, `status.*Surface`, and `btop` meter/gradient color stays at least `10/255` (max RGB channel) away from all four `glass.*` shades.
2. Text readability: `text.base`, `text.muted`, and `text.accent` meet WCAG 4.5:1 on every glass and surface plane; `text.onAccent` meets 4.5:1 on `accent.fill`.
3. Control visibility: `line.control` and `focus` meet WCAG 3:1 on `glass.base` and `surface.base`.
4. Clean elevation: every CSS `elevation.*` token is strictly inset or a zero-blur ring; outer window shadows belong to Hyprland.

## Live reactive backdrops

A theme may optionally ship a sandboxed GLSL ES 3.00 `backdrop.frag` alongside `colors.toml`. When the optional `omarchy-live-themes` Hyprland plugin is installed (`/usr/lib/omarchy-live-themes/backdrop.so`), `default/hypr/live-backdrop.lua` loads it automatically and renders the theme's live backdrop with color-keyed glass while honoring Omarchy's *Opaque windows*, *No animations*, *No gaps*, *Corners*, and software-rendering defaults. When no `backdrop.frag` or plugin is present, the hook returns immediately with zero cost.
