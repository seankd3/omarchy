/* Omarchy material chrome for T3 Code. omarchy-theme-set-t3code prepends
   --omarchy-radius from Hyprland's decoration:rounding, so corners follow the
   theme and `omarchy hyprland corners`. Surface, text, and border tokens come
   from omarchy-theme-material-palette, guaranteeing WCAG 4.5:1 text contrast
   and >= 10/255 separation from compositor glass shades in both light and dark
   themes. */

:root, .dark {
  /* The fontconfig alias `omarchy font set` writes. Naming `monospace` twice
     keeps Chromium from shrinking a lone `monospace` to its 13px default. */
  --font-sans: {{ material_label_font_css }};
  --font-mono: monospace, monospace;
  --default-font-family: var(--font-sans);
  --radius: var(--omarchy-radius);
  --omarchy-motion-fast: {{ material_motion_fast }}ms;
  --omarchy-motion-normal: {{ material_motion_normal }}ms;
  --omarchy-motion-slow: {{ material_motion_slow }}ms;
  --omarchy-ease-standard: {{ material_ease_standard }};
  --omarchy-ease-enter: {{ material_ease_enter }};
  --omarchy-ease-exit: {{ material_ease_exit }};
  --surface-grain: none;
  --glass-opacity: 100% !important;
  --message-surface: {{ material_accent_soft }} !important;
  --sidebar-row-active: {{ material_surface_selected }} !important;
  --sidebar-row-selected: {{ material_surface_selected }} !important;
}
html, body { font-family: var(--font-sans) !important; }

/* Compositor owns blur and outer shadows; CSS blur over glass causes halos. */
*, ::before, ::after {
  -webkit-backdrop-filter: none !important;
  backdrop-filter: none !important;
}

/* Framed surfaces follow Hyprland's live corner radius. */
[data-slot="composer-host"],
[data-slot="menu-popup"],
[data-slot="popover-popup"],
[data-slot="dialog-popup"],
[data-slot="tooltip-popup"],
[data-thread-item],
[data-thread-details-card],
[data-user-message-bubble],
.chat-markdown-codeblock {
  border-radius: var(--omarchy-radius) !important;
}

/* Interactive controls follow control_shape; compact single-line inputs cap
   corner radius and keep inline clearance so rounded corners never crowd text. */
[data-slot="button"] {
  border-radius: {{ material_control_radius_css }} !important;
}
[data-slot="input"],
[data-slot="input-control"],
[data-slot="select-trigger"] {
  border-radius: min(var(--omarchy-radius), 10px) !important;
}

[data-slot="button"],
[data-slot="input"],
[data-slot="select-trigger"],
[data-slot="composer-host"],
[data-thread-item],
[data-slot="toggle-group"][data-variant="segmented"] [data-slot="toggle"] {
  transition:
    background-color var(--omarchy-motion-fast) var(--omarchy-ease-standard),
    border-color var(--omarchy-motion-fast) var(--omarchy-ease-standard),
    color var(--omarchy-motion-fast) var(--omarchy-ease-standard),
    box-shadow var(--omarchy-motion-fast) var(--omarchy-ease-standard),
    transform var(--omarchy-motion-fast) var(--omarchy-ease-standard);
}

[data-slot="button"]:active:not(:disabled) {
  transform: scale(0.98);
}

/* Menus, popovers, dialogs, and tooltips: solid overlay surface and readable text. */
[data-slot="menu-popup"],
[data-slot="popover-popup"],
[data-slot="dialog-popup"],
[data-slot="tooltip-popup"] {
  --background: {{ material_surface_overlay }};
  --popup-edge: {{ material_line_control }};
  background: {{ material_surface_overlay }} !important;
  color: {{ material_text_base }} !important;
  border: {{ material_line_width }}px solid {{ material_line_control }} !important;
  box-shadow: {{ material_elev_overlay }} !important;
}
[data-slot="select-popup"] > * {
  border-color: {{ material_line_base }} !important;
}
[data-slot$="dialog-footer"],
[data-slot="command-footer"] {
  background: none !important;
  border-color: {{ material_line_base }} !important;
}
[data-slot$="-backdrop"] {
  background: none !important;
}
[class*="backdrop-blur"][class*="bg-popover/"] {
  background-color: {{ material_surface_overlay }} !important;
}
[class*="backdrop-blur"][class*="bg-muted/"] {
  background-color: {{ material_surface_muted }} !important;
}

/* Controls: guaranteed 3:1 border, accent focus ring. */
[data-slot="input"],
[data-slot="select-trigger"] {
  background: {{ material_surface_base }} !important;
  color: {{ material_text_base }} !important;
  border: {{ material_line_width }}px solid {{ material_line_control }} !important;
  box-shadow: none !important;
}
[data-slot="input"] {
  padding-inline: max(10px, min(var(--omarchy-radius), 12px)) !important;
}
[data-slot="input"]:focus-within,
[data-slot="select-trigger"]:focus-visible {
  border-color: {{ material_focus }} !important;
}

[data-slot="composer-host"] {
  --chat-composer-glass-surface: {{ material_surface_base }};
  background: {{ material_surface_base }} !important;
  border: {{ material_line_width }}px solid {{ material_line_control }} !important;
  box-shadow: {{ material_elev_raised }} !important;
}
[data-slot="composer-host"]:focus-within {
  border-color: {{ material_focus }} !important;
  box-shadow: inset 0 0 0 1px {{ material_focus }} !important;
}

/* Segmented groups: separate framed buttons matching the theme's control shape. */
[data-slot="toggle-group"][data-variant="segmented"] {
  background: transparent !important;
  border: 0 !important;
  box-shadow: none !important;
  padding: 0 !important;
  gap: 6px !important;
}
[data-slot="toggle-group"][data-variant="segmented"] [data-slot="separator"] {
  display: none !important;
}
[data-slot="toggle-group"][data-variant="segmented"] [data-slot="toggle"] {
  background: {{ material_surface_base }} !important;
  color: {{ material_text_base }} !important;
  border: {{ material_line_width }}px solid {{ material_line_control }} !important;
  border-radius: {{ material_control_radius_css }} !important;
  box-shadow: none !important;
}
[data-slot="toggle-group"][data-variant="segmented"] [data-slot="toggle"]::before {
  box-shadow: none !important;
}
[data-slot="toggle-group"][data-variant="segmented"] [data-slot="toggle"]:hover:not([data-pressed]) {
  background: {{ material_surface_hover }} !important;
  border-color: {{ material_focus }} !important;
}
[data-slot="toggle-group"][data-variant="segmented"] [data-slot="toggle"][data-pressed] {
  background: {{ material_accent_fill }} !important;
  border-color: {{ material_accent_fill }} !important;
  color: {{ material_text_on_accent }} !important;
  font-weight: 700;
}

[data-user-message-bubble] {
  background: {{ material_accent_soft }} !important;
  color: {{ material_text_base }} !important;
  border: {{ material_line_width }}px solid {{ material_line_control }} !important;
}
.bg-sidebar-row-active,
.bg-sidebar-row-selected {
  background: {{ material_surface_selected }} !important;
  color: {{ material_text_base }} !important;
  box-shadow: inset 3px 0 0 {{ material_focus }} !important;
}
.chat-markdown-codeblock,
[data-thread-details-card] {
  background: {{ material_surface_base }} !important;
  border: {{ material_line_width }}px solid {{ material_line_base }} !important;
  box-shadow: none !important;
}

::-webkit-scrollbar { width: 8px; height: 8px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: {{ material_line_control }}; border-radius: var(--omarchy-radius); }
::-webkit-scrollbar-thumb:hover { background: {{ material_text_muted }}; }
[data-slot="scroll-area-thumb"] { background: {{ material_line_control }} !important; }

::selection { background: {{ material_selection }}; color: {{ material_text_bright }}; }
