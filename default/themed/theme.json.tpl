{
  "contract": 1,
  "name": "{{ theme_name }}",
  "mode": "{{ material_mode }}",
  "glass": {
    "base": "{{ material_glass_base }}",
    "raised": "{{ material_glass_raised }}",
    "sunken": "{{ material_glass_sunken }}",
    "deep": "{{ material_glass_deep }}",
    "amount": {{ material_glass_amount }}
  },
  "surface": {
    "base": "{{ material_surface_base }}",
    "hover": "{{ material_surface_hover }}",
    "selected": "{{ material_surface_selected }}",
    "muted": "{{ material_surface_muted }}",
    "overlay": "{{ material_surface_overlay }}"
  },
  "text": {
    "base": "{{ material_text_base }}",
    "muted": "{{ material_text_muted }}",
    "accent": "{{ material_text_accent }}",
    "onAccent": "{{ material_text_on_accent }}"
  },
  "accent": {
    "fill": "{{ material_accent_fill }}",
    "soft": "{{ material_accent_soft }}"
  },
  "focus": "{{ material_focus }}",
  "line": {
    "base": "{{ material_line_base }}",
    "control": "{{ material_line_control }}",
    "width": {{ material_line_width }}
  },
  "status": {
    "error": "{{ material_status_error }}",
    "errorSurface": "{{ material_status_error_surface }}",
    "warning": "{{ material_status_warning }}",
    "warningSurface": "{{ material_status_warning_surface }}",
    "success": "{{ material_status_success }}",
    "successSurface": "{{ material_status_success_surface }}"
  },
  "ansi": [{{ material_ansi_json }}],
  "shape": {
    "radius": {{ material_radius }},
    "control": {{ material_control_radius }}
  },
  "elevation": {
    "style": "{{ material_elev_style }}",
    "raised": "{{ material_elev_raised }}",
    "overlay": "{{ material_elev_overlay }}"
  },
  "label": {
    "font": "{{ material_label_font }}",
    "case": "{{ material_label_case }}",
    "tracking": {{ material_label_tracking }},
    "weight": {{ material_label_weight }}
  },
  "motion": {
    "style": "{{ material_motion_style }}",
    "reduced": {{ material_motion_reduced }},
    "fast": {{ material_motion_fast }},
    "normal": {{ material_motion_normal }},
    "slow": {{ material_motion_slow }},
    "easeStandard": "{{ material_ease_standard }}",
    "easeEnter": "{{ material_ease_enter }}",
    "easeExit": "{{ material_ease_exit }}"
  }
}
