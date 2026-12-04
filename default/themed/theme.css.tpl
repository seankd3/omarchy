/* The current Omarchy theme as UI roles, from omarchy-theme-material-palette.
   See "Theme for any app" in docs/theming.md. */

:root {
  color-scheme: {{ mode }};

  --omarchy-background: {{ background }};
  --omarchy-foreground: {{ foreground }};
  --omarchy-accent: {{ accent }};

  --omarchy-surface: {{ material_surface }};
  --omarchy-surface-hover: {{ material_surface_hover }};
  --omarchy-surface-selected: {{ material_surface_selected }};
  --omarchy-line: {{ material_line }};
  --omarchy-line-control: {{ material_line_control }};

  --omarchy-text: {{ material_text }};
  --omarchy-text-muted: {{ material_text_muted }};
  --omarchy-text-accent: {{ material_text_accent }};
  --omarchy-on-accent: {{ material_on_accent }};
  --omarchy-focus: {{ material_focus }};

  --omarchy-error: {{ material_error }};
  --omarchy-warning: {{ material_warning }};
  --omarchy-success: {{ material_success }};

  --omarchy-motion-fast: {{ material_motion_fast }}ms;
  --omarchy-motion-normal: {{ material_motion_normal }}ms;
  --omarchy-motion-slow: {{ material_motion_slow }}ms;
  --omarchy-ease: {{ material_motion_ease }};
}

@media (prefers-reduced-motion: reduce) {
  :root {
    --omarchy-motion-fast: 0ms;
    --omarchy-motion-normal: 0ms;
    --omarchy-motion-slow: 0ms;
  }
}
