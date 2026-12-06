/* Omarchy Material Protocol v1 for Obsidian ({{ material_mode }}). */

.theme-dark, .theme-light {
  /* Layered surfaces (glass + solid interactive planes) */
  --background-primary: {{ glass_base }};
  --background-primary-alt: {{ glass_raised }};
  --background-secondary: {{ glass_sunken }};
  --background-secondary-alt: {{ glass_deep }};
  --background-modifier-hover: {{ surface_hover }};
  --background-modifier-active-hover: {{ surface_selected }};
  --background-modifier-border: {{ line_base }};
  --background-modifier-border-hover: {{ line_control }};
  --background-modifier-border-focus: {{ focus }};

  /* Typography & selection */
  --text-normal: {{ text_base }};
  --text-muted: {{ text_muted }};
  --text-faint: {{ text_muted }};
  --text-on-accent: {{ text_on_accent }};
  --text-selection: {{ selection_safe }};

  /* Shape */
  --radius-s: {{ card_radius }}px;
  --radius-m: {{ radius }}px;
  --radius-l: {{ radius }}px;

  /* Semantic heading colors */
  --text-title-h1: {{ syntax_red }};
  --text-title-h2: {{ syntax_green }};
  --text-title-h3: {{ syntax_yellow }};
  --text-title-h4: {{ syntax_blue }};
  --text-title-h5: {{ syntax_magenta }};
  --text-title-h6: {{ syntax_magenta }};

  /* Links and accents */
  --text-link: {{ text_accent }};
  --text-accent: {{ text_accent }};
  --text-accent-hover: {{ text_accent }};
  --interactive-accent: {{ accent_fill }};
  --interactive-accent-hover: {{ accent_hover }};

  /* Code & status */
  --code-normal: {{ syntax_cyan }};
  --code-background: {{ surface_base }};
  --text-error: {{ status_error }};
  --text-error-hover: {{ status_error }};
  --text-success: {{ status_success }};

  /* Tags */
  --tag-color: {{ text_accent }};
  --tag-background: {{ accent_soft }};

  /* Graph */
  --graph-line: {{ line_control }};
  --graph-node: {{ accent_fill }};
  --graph-node-focused: {{ focus }};
  --graph-node-tag: {{ syntax_cyan }};
  --graph-node-attachment: {{ syntax_green }};
}

.cm-header-1, .markdown-rendered h1 { color: var(--text-title-h1); }
.cm-header-2, .markdown-rendered h2 { color: var(--text-title-h2); }
.cm-header-3, .markdown-rendered h3 { color: var(--text-title-h3); }
.cm-header-4, .markdown-rendered h4 { color: var(--text-title-h4); }
.cm-header-5, .markdown-rendered h5 { color: var(--text-title-h5); }
.cm-header-6, .markdown-rendered h6 { color: var(--text-title-h6); }

.markdown-rendered code { color: {{ syntax_cyan }}; }

.cm-s-obsidian span.cm-keyword { color: {{ syntax_red }}; }
.cm-s-obsidian span.cm-string { color: {{ syntax_green }}; }
.cm-s-obsidian span.cm-number { color: {{ syntax_yellow }}; }
.cm-s-obsidian span.cm-comment { color: {{ text_muted }}; }
.cm-s-obsidian span.cm-operator { color: {{ syntax_blue }}; }
.cm-s-obsidian span.cm-def { color: {{ syntax_blue }}; }

.markdown-rendered a { color: var(--text-link); }
.markdown-rendered blockquote { border-left-color: {{ accent_fill }}; }
.workspace-leaf.mod-active .workspace-leaf-header-title { color: var(--interactive-accent); }
.nav-file-title.is-active { color: var(--interactive-accent); }
.search-result-file-title { color: var(--interactive-accent); }
