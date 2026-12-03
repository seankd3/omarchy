# Main background, empty for terminal default, need to be empty if you want transparent background
theme[main_bg]="{{ material_glass_base }}"

# Main text color
theme[main_fg]="{{ material_text_base }}"

# Title color for boxes
theme[title]="{{ material_text_base }}"

# Highlight color for keyboard shortcuts
theme[hi_fg]="{{ material_text_accent }}"

# Background color of selected item in processes box
theme[selected_bg]="{{ material_accent_fill }}"

# Foreground color of selected item in processes box
theme[selected_fg]="{{ material_text_on_accent }}"

# Color of inactive/disabled text
theme[inactive_fg]="{{ material_text_muted }}"

# Color of text appearing on top of graphs, i.e uptime and current network graph scaling
theme[graph_text]="{{ material_text_base }}"

# Background color of the percentage meters
theme[meter_bg]="{{ material_btop_meter_bg }}"

# Misc colors for processes box including mini cpu graphs, details memory graph and details status text
theme[proc_misc]="{{ material_text_accent }}"

# CPU, Memory, Network, Proc box outline colors
theme[cpu_box]="{{ material_line_control }}"
theme[mem_box]="{{ material_line_control }}"
theme[net_box]="{{ material_line_control }}"
theme[proc_box]="{{ material_line_control }}"

# Box divider line and small boxes line color
theme[div_line]="{{ material_line_base }}"

# Temperature graph color (Green -> Yellow -> Red)
theme[temp_start]="{{ material_status_success }}"
theme[temp_mid]="{{ material_status_warning }}"
theme[temp_end]="{{ material_status_error }}"

# CPU graph colors
theme[cpu_start]="{{ material_btop_cpu_start }}"
theme[cpu_mid]="{{ material_btop_cpu_mid }}"
theme[cpu_end]="{{ material_btop_cpu_end }}"

# Mem/Disk free meter
theme[free_start]="{{ material_btop_free_start }}"
theme[free_mid]="{{ material_btop_free_mid }}"
theme[free_end]="{{ material_btop_free_end }}"

# Mem/Disk cached meter
theme[cached_start]="{{ material_btop_cpu_start }}"
theme[cached_mid]="{{ material_btop_cpu_mid }}"
theme[cached_end]="{{ material_btop_cpu_end }}"

# Mem/Disk available meter
theme[available_start]="{{ material_status_success }}"
theme[available_mid]="{{ material_btop_cpu_start }}"
theme[available_end]="{{ material_btop_cpu_mid }}"

# Mem/Disk used meter
theme[used_start]="{{ material_btop_cpu_start }}"
theme[used_mid]="{{ material_btop_cpu_mid }}"
theme[used_end]="{{ material_btop_cpu_end }}"

# Download graph colors
theme[download_start]="{{ material_btop_cpu_start }}"
theme[download_mid]="{{ material_btop_cpu_mid }}"
theme[download_end]="{{ material_btop_cpu_end }}"

# Upload graph colors
theme[upload_start]="{{ material_btop_net_up_start }}"
theme[upload_mid]="{{ material_btop_net_up_end }}"
theme[upload_end]="{{ material_btop_cpu_mid }}"

# Process box color gradient for threads, mem and cpu usage
theme[process_start]="{{ material_btop_cpu_start }}"
theme[process_mid]="{{ material_btop_cpu_mid }}"
theme[process_end]="{{ material_btop_cpu_end }}"

# Graph gradient colors (glass-safe spectrum shades from surface to foreground)
theme[gradient_color_0]="{{ material_btop_g0 }}"
theme[gradient_color_1]="{{ material_btop_g1 }}"
theme[gradient_color_2]="{{ material_btop_g2 }}"
theme[gradient_color_3]="{{ material_btop_g3 }}"
theme[gradient_color_4]="{{ material_btop_g4 }}"
theme[gradient_color_5]="{{ material_btop_g5 }}"
theme[gradient_color_6]="{{ material_btop_g6 }}"
theme[gradient_color_7]="{{ material_btop_g7 }}"
