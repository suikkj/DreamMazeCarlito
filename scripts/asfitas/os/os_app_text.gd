extends VBoxContainer
## Editor de texto somente leitura (abre o leia-me.txt), com números de linha.

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")

var shell: Node
var editor: CodeEdit
var fonte := "leia_me_text"      # método do desktop que devolve o texto


func setup(sh: Node) -> void:
	shell = sh
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 0)
	editor = CodeEdit.new()
	editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	editor.editable = false
	editor.text = str(shell.call(fonte))
	editor.line_folding = false
	editor.indent_automatic = false
	editor.code_completion_enabled = false
	editor.auto_brace_completion_enabled = false
	editor.symbol_lookup_on_click = false
	editor.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	editor.gutters_draw_line_numbers = true
	editor.gutters_draw_fold_gutter = false
	editor.gutters_draw_breakpoints_gutter = false
	editor.gutters_draw_bookmarks = false
	editor.gutters_draw_executing_lines = false
	editor.gutters_zero_pad_line_numbers = false
	editor.highlight_current_line = false
	editor.scroll_smooth = true
	editor.context_menu_enabled = false
	editor.add_theme_font_override("font", OsTheme.mono())
	editor.add_theme_font_size_override("font_size", 17)
	editor.add_theme_color_override("font_color", Color(0.82, 0.84, 0.88))
	editor.add_theme_color_override("font_readonly_color", Color(0.82, 0.84, 0.88))
	editor.add_theme_color_override("line_number_color", Color(0.86, 0.84, 0.78, 0.30))
	editor.add_theme_color_override("selection_color", Color(OsTheme.TV.r, OsTheme.TV.g, OsTheme.TV.b, 0.35))
	editor.add_theme_color_override("caret_color", OsTheme.INK)
	editor.add_theme_color_override("current_line_color", OsTheme.CLEAR)
	var sb := OsTheme.box(OsTheme.WIN_BG2)
	sb.content_margin_left = 8.0
	sb.content_margin_top = 12.0
	sb.content_margin_right = 14.0
	for n in ["normal", "read_only", "focus"]:
		editor.add_theme_stylebox_override(n, sb)
	add_child(editor)
	var bar := PanelContainer.new()
	bar.custom_minimum_size.y = 28.0
	var bs := OsTheme.box_sides(OsTheme.SIDE_BG, OsTheme.FAINT, 0, 1, 0, 0)
	bs.content_margin_left = 14.0
	bar.add_theme_stylebox_override("panel", bs)
	bar.add_child(OsTheme.label("texto simples   ·   UTF-8   ·   somente leitura", 12, OsTheme.DIM))
	add_child(bar)


func text_length() -> int:
	return editor.text.length() if editor != null else 0
