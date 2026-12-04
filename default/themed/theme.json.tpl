{
  "mode": "{{ mode }}",
  "background": "{{ background }}",
  "foreground": "{{ foreground }}",
  "accent": "{{ accent }}",
  "surface": {
    "base": "{{ material_surface }}",
    "hover": "{{ material_surface_hover }}",
    "selected": "{{ material_surface_selected }}"
  },
  "line": {
    "base": "{{ material_line }}",
    "control": "{{ material_line_control }}"
  },
  "text": {
    "base": "{{ material_text }}",
    "muted": "{{ material_text_muted }}",
    "accent": "{{ material_text_accent }}",
    "onAccent": "{{ material_on_accent }}"
  },
  "focus": "{{ material_focus }}",
  "status": {
    "error": "{{ material_error }}",
    "warning": "{{ material_warning }}",
    "success": "{{ material_success }}"
  },
  "ansi": [
    "{{ color0 }}", "{{ color1 }}", "{{ color2 }}", "{{ color3 }}",
    "{{ color4 }}", "{{ color5 }}", "{{ color6 }}", "{{ color7 }}",
    "{{ color8 }}", "{{ color9 }}", "{{ color10 }}", "{{ color11 }}",
    "{{ color12 }}", "{{ color13 }}", "{{ color14 }}", "{{ color15 }}"
  ],
  "motion": {
    "fast": {{ material_motion_fast }},
    "normal": {{ material_motion_normal }},
    "slow": {{ material_motion_slow }},
    "ease": "{{ material_motion_ease }}"
  }
}
