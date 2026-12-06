local active_border_color = {{ hypr_gradient hyprland_active_border accent }}
local inactive_border_color = {{ hypr_gradient hyprland_inactive_border rgba(595959aa) }}

hl.config({
  general = {
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },
})

if {{ hypr_has_radius }} then
  hl.config({
    decoration = {
      rounding = {{ radius }},
      rounding_power = 3,
    },
  })
end

if {{ hypr_has_border_width }} then
  hl.config({
    general = {
      border_size = {{ border_width }},
    },
  })
end

if {{ hypr_motion_enabled }} then
  hl.curve("omarchyTheme", {
    type = "bezier",
    points = { { {{ hypr_curve_x1 }}, {{ hypr_curve_y1 }} }, { {{ hypr_curve_x2 }}, {{ hypr_curve_y2 }} } },
  })
  hl.animation({ leaf = "border", enabled = true, speed = {{ hypr_speed_border }}, bezier = "omarchyTheme" })
  hl.animation({ leaf = "windows", enabled = true, speed = {{ hypr_speed_win }}, bezier = "omarchyTheme" })
  hl.animation({ leaf = "windowsIn", enabled = true, speed = {{ hypr_speed_in }}, bezier = "omarchyTheme", style = "{{ hypr_win_in_style }}" })
  hl.animation({ leaf = "windowsOut", enabled = true, speed = {{ hypr_speed_out }}, bezier = "linear", style = "{{ hypr_win_out_style }}" })
  hl.animation({ leaf = "layers", enabled = true, speed = {{ hypr_speed_layer }}, bezier = "omarchyTheme" })
  hl.animation({ leaf = "layersIn", enabled = true, speed = {{ hypr_speed_layer }}, bezier = "omarchyTheme", style = "fade" })
  hl.animation({ leaf = "layersOut", enabled = true, speed = {{ hypr_speed_out }}, bezier = "linear", style = "fade" })
  if {{ hypr_ws_enabled }} then
    hl.animation({ leaf = "workspaces", enabled = true, speed = {{ hypr_speed_win }}, bezier = "omarchyTheme", style = "{{ hypr_ws_style }}" })
  end
end
