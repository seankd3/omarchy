/* Omarchy Theme Material Protocol (v1): {{ theme_name }} ({{ material_mode }}).
   Generated from colors.toml by omarchy-theme-set-templates. */
:root {
  color-scheme: {{ material_mode }};

  --omarchy-glass-base: {{ material_glass_base }};
  --omarchy-glass-raised: {{ material_glass_raised }};
  --omarchy-glass-sunken: {{ material_glass_sunken }};
  --omarchy-glass-deep: {{ material_glass_deep }};
  --omarchy-glass-amount: {{ material_glass_amount }};

  --omarchy-surface-base: {{ material_surface_base }};
  --omarchy-surface-hover: {{ material_surface_hover }};
  --omarchy-surface-selected: {{ material_surface_selected }};
  --omarchy-surface-muted: {{ material_surface_muted }};
  --omarchy-surface-overlay: {{ material_surface_overlay }};

  --omarchy-text-base: {{ material_text_base }};
  --omarchy-text-bright: {{ material_text_bright }};
  --omarchy-text-muted: {{ material_text_muted }};
  --omarchy-text-accent: {{ material_text_accent }};
  --omarchy-text-on-accent: {{ material_text_on_accent }};

  --omarchy-accent-fill: {{ material_accent_fill }};
  --omarchy-accent-soft: {{ material_accent_soft }};
  --omarchy-accent-hover: {{ material_accent_hover }};
  --omarchy-focus: {{ material_focus }};

  --omarchy-line-base: {{ material_line_base }};
  --omarchy-line-control: {{ material_line_control }};
  --omarchy-line-width: {{ material_line_width }}px;

  --omarchy-status-error: {{ material_status_error }};
  --omarchy-status-error-surface: {{ material_status_error_surface }};
  --omarchy-status-warning: {{ material_status_warning }};
  --omarchy-status-warning-surface: {{ material_status_warning_surface }};
  --omarchy-status-success: {{ material_status_success }};
  --omarchy-status-success-surface: {{ material_status_success_surface }};
  --omarchy-alert: {{ material_alert }};
  --omarchy-selection: {{ material_selection }};

  --omarchy-radius: {{ material_radius }}px;
  --omarchy-radius-control: {{ material_control_radius }}px;
  --omarchy-elev-raised: {{ material_elev_raised }};
  --omarchy-elev-overlay: {{ material_elev_overlay }};

  --omarchy-label-font: {{ material_label_font_css }};
  --omarchy-label-transform: {{ material_label_transform }};
  --omarchy-label-tracking: {{ material_label_tracking_css }};
  --omarchy-label-weight: {{ material_label_weight }};

  --omarchy-motion-style: {{ material_motion_style }};
  --omarchy-motion-fast: {{ material_motion_fast }}ms;
  --omarchy-motion-normal: {{ material_motion_normal }}ms;
  --omarchy-motion-slow: {{ material_motion_slow }}ms;
  --omarchy-ease-standard: {{ material_ease_standard }};
  --omarchy-ease-enter: {{ material_ease_enter }};
  --omarchy-ease-exit: {{ material_ease_exit }};
}

@keyframes omarchy-enter {
  from { opacity: 0; transform: scale(0.97); }
  to { opacity: 1; transform: scale(1); }
}

@keyframes omarchy-focus {
  0%, 100% { box-shadow: inset 0 0 0 1px {{ material_focus }}; }
  50% { box-shadow: inset 0 0 0 2px {{ material_focus }}; }
}

@keyframes omarchy-busy {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.55; }
}

[data-omarchy-enter] {
  animation: omarchy-enter var(--omarchy-motion-normal) var(--omarchy-ease-enter) both;
}

[data-omarchy-busy] {
  animation: omarchy-busy calc(var(--omarchy-motion-slow) * 4) var(--omarchy-ease-standard) infinite;
}

@media (prefers-reduced-motion: reduce) {
  :root {
    --omarchy-motion-fast: 0ms;
    --omarchy-motion-normal: 0ms;
    --omarchy-motion-slow: 0ms;
  }
  [data-omarchy-enter],
  [data-omarchy-busy] {
    animation: none !important;
  }
}
