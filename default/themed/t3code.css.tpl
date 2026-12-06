/* Omarchy chrome for T3 Code ({{ material_mode }}).
   Consumes Material Protocol v1 tokens so corners, borders, elevation,
   control shapes, label typography, and motion follow each theme. */

:root, .dark {
  --font-sans: {{ label_font }};
  --font-mono: monospace, monospace;
  --default-font-family: var(--font-sans);
  --radius: var(--omarchy-radius);
  --omarchy-control-radius: {{ control_radius_css }};
  --omarchy-elev-raised: {{ elev_raised }};
  --omarchy-elev-overlay: {{ elev_overlay }};
  --omarchy-motion-fast: {{ motion_fast }};
  --omarchy-ease-standard: {{ ease_standard }};
}
html, body { font-family: var(--font-sans) !important; }

/* Framed containers follow window radius; buttons/pills follow control_shape. */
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

[data-slot="button"],
[data-slot="input"],
[data-slot="select-trigger"] {
  border-radius: var(--omarchy-control-radius) !important;
  transition: background-color var(--omarchy-motion-fast) var(--omarchy-ease-standard),
              border-color var(--omarchy-motion-fast) var(--omarchy-ease-standard) !important;
}

/* Menus and dialogs use theme overlay surface, border width, and elevation. */
[data-slot="menu-popup"],
[data-slot="popover-popup"],
[data-slot="dialog-popup"] {
  background: {{ surface_overlay }} !important;
  color: {{ text_base }} !important;
  border: {{ line_width }}px solid {{ line_control }} !important;
  box-shadow: var(--omarchy-elev-overlay) !important;
}
[data-slot="tooltip-popup"] {
  background: {{ surface_base }} !important;
  color: {{ text_base }} !important;
  border: {{ line_width }}px solid {{ line_control }} !important;
  box-shadow: var(--omarchy-elev-raised) !important;
}

/* Controls: semantic line tokens, accent focus ring. */
[data-slot="input"],
[data-slot="select-trigger"] {
  background: {{ surface_base }} !important;
  border-color: {{ line_control }} !important;
  box-shadow: var(--omarchy-elev-raised) !important;
}
[data-slot="input"]:focus-within,
[data-slot="select-trigger"]:focus-visible {
  border-color: {{ focus }} !important;
}

[data-slot="composer-host"] {
  background: {{ surface_base }} !important;
  border: {{ line_width }}px solid {{ line_control }} !important;
  box-shadow: var(--omarchy-elev-raised) !important;
}
[data-slot="composer-host"]:focus-within {
  border-color: {{ focus }} !important;
  box-shadow: inset 0 0 0 {{ line_width }}px {{ focus }} !important;
}

/* Segmented groups: separate framed buttons. */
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
  background: {{ surface_base }} !important;
  color: {{ text_base }} !important;
  border: {{ line_width }}px solid {{ line_control }} !important;
  border-radius: var(--omarchy-control-radius) !important;
  box-shadow: var(--omarchy-elev-raised) !important;
}
[data-slot="toggle-group"][data-variant="segmented"] [data-slot="toggle"]::before {
  box-shadow: none !important;
}
[data-slot="toggle-group"][data-variant="segmented"] [data-slot="toggle"]:hover:not([data-pressed]) {
  background: {{ surface_hover }} !important;
  border-color: {{ line_control }} !important;
}
[data-slot="toggle-group"][data-variant="segmented"] [data-slot="toggle"][data-pressed] {
  background: {{ surface_selected }} !important;
  border-color: {{ line_selected }} !important;
  font-weight: 700;
}

[data-user-message-bubble] {
  background: {{ surface_selected }} !important;
  border: {{ line_width }}px solid {{ line_selected }} !important;
}
.chat-markdown-codeblock,
[data-thread-details-card] {
  background: {{ surface_base }} !important;
  border: {{ line_width }}px solid {{ line_base }} !important;
  box-shadow: var(--omarchy-elev-raised) !important;
}

::-webkit-scrollbar { width: 8px; height: 8px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: {{ text_muted }}; border-radius: var(--omarchy-control-radius); }
::-webkit-scrollbar-thumb:hover { background: {{ text_base }}; }
[data-slot="scroll-area-thumb"] { background: {{ text_muted }} !important; }

::selection { background: {{ selection_safe }}; color: {{ text_bright }}; }
