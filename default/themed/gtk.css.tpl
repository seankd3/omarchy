/* Omarchy Material Protocol v1 for GTK4 / libadwaita ({{ material_mode }}). */
:root {
  --accent-bg-color: {{ accent_fill }};
  --accent-fg-color: {{ text_on_accent }};
  --accent-color: {{ text_accent }};
  --destructive-bg-color: {{ status_error }};
  --destructive-color: {{ status_error }};
  --success-color: {{ status_success }};
  --warning-color: {{ status_warning }};
  --error-color: {{ status_error }};

  --window-bg-color: {{ glass_base }};
  --window-fg-color: {{ text_base }};
  --view-bg-color: {{ glass_base }};
  --view-fg-color: {{ text_base }};
  --headerbar-bg-color: {{ glass_raised }};
  --headerbar-fg-color: {{ text_base }};
  --headerbar-border-color: {{ line_base }};
  --sidebar-bg-color: {{ glass_sunken }};
  --sidebar-fg-color: {{ text_base }};
  --sidebar-border-color: {{ line_base }};
  --card-bg-color: {{ surface_base }};
  --card-fg-color: {{ text_base }};
  --popover-bg-color: {{ surface_overlay }};
  --popover-fg-color: {{ text_base }};
  --dialog-bg-color: {{ surface_overlay }};
  --dialog-fg-color: {{ text_base }};
  --border-color: {{ line_base }};
  --window-radius: {{ radius }}px;
}

headerbar {
  box-shadow: inset 0 -{{ line_width }}px 0 {{ line_base }};
}

placessidebar row,
.navigation-sidebar row {
  border-radius: {{ card_radius }}px;
  margin: 1px 8px;
}

placessidebar row:hover,
.navigation-sidebar row:hover {
  background: {{ surface_hover }};
  box-shadow: inset 0 0 0 {{ line_width }}px {{ line_base }};
}

placessidebar row:selected,
.navigation-sidebar row:selected {
  background: {{ surface_selected }};
  box-shadow: inset 3px 0 0 {{ focus }}, inset 0 0 0 {{ line_width }}px {{ line_selected }};
  color: {{ text_base }};
}
