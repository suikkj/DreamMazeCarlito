class_name ArchiveTheme
extends RefCounted
## Tema único do jogo: OSD de camcorder + arquivo institucional.
## Aplicado no root de cada Control; sem overrides espalhados.

static var _cached: Theme


static func theme() -> Theme:
	if _cached == null:
		_cached = build()
	return _cached


static func build() -> Theme:
	var t := Theme.new()
	var mono := _font(ArchiveTokens.FONT_MONO)
	var mono_medium := _font(ArchiveTokens.FONT_MONO_MEDIUM)
	var display := _font(ArchiveTokens.FONT_DISPLAY)
	var doc := _font(ArchiveTokens.FONT_DOC)
	var ui := _font(ArchiveTokens.FONT_UI)
	if mono != null:
		t.default_font = mono
	t.default_font_size = ArchiveTokens.SIZE_HUD

	_label(t, "Label", mono, ArchiveTokens.SIZE_HUD, ArchiveTokens.BONE)
	_label(t, "HudLabel", mono, ArchiveTokens.SIZE_HUD, ArchiveTokens.BONE)
	_label(t, "HudValue", mono_medium, ArchiveTokens.SIZE_HUD_LARGE, ArchiveTokens.BONE)
	_label(t, "HudDim", mono, ArchiveTokens.SIZE_HUD_SMALL, ArchiveTokens.MUTED)
	_label(t, "HudAlert", mono_medium, ArchiveTokens.SIZE_HUD_LARGE, ArchiveTokens.RECORD)
	_label(t, "Keycap", mono_medium, ArchiveTokens.SIZE_HUD, ArchiveTokens.AMBER)
	_label(t, "RoomTitle", display, ArchiveTokens.SIZE_ROOM, ArchiveTokens.BONE)
	_label(t, "TitleLabel", display, ArchiveTokens.SIZE_TITLE, ArchiveTokens.BONE)
	_label(t, "SubtitleLabel", doc, ArchiveTokens.SIZE_SUBTITLE, ArchiveTokens.BONE)
	_label(t, "DocLabel", doc, ArchiveTokens.SIZE_SUBTITLE, ArchiveTokens.BONE)
	_label(t, "TerminalLabel", mono, ArchiveTokens.SIZE_HUD, ArchiveTokens.PHOSPHOR)
	_label(t, "MenuAction", doc, ArchiveTokens.SIZE_MENU, ArchiveTokens.BONE)
	_label(t, "UiLabel", ui, 14, ArchiveTokens.MUTED)

	t.set_constant("outline_size", "SubtitleLabel", 4)
	t.set_color("font_outline_color", "SubtitleLabel", Color(0, 0, 0, 0.9))
	t.set_constant("shadow_offset_x", "SubtitleLabel", 1)
	t.set_constant("shadow_offset_y", "SubtitleLabel", 2)
	t.set_color("font_shadow_color", "SubtitleLabel", Color(0, 0, 0, 0.8))

	_button(t, mono, doc)
	_line_edit(t, mono)
	_slider(t)
	_panel(t)

	return t


static func _font(path: String) -> Font:
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	return res as Font


static func _label(t: Theme, type: StringName, font: Font, size: int, color: Color) -> void:
	if font != null:
		t.set_font("font", type, font)
	t.set_font_size("font_size", type, size)
	t.set_color("font_color", type, color)


static func _box(bg: Color, border: Color, border_width: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_width)
	s.set_content_margin_all(0)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


static func _button(t: Theme, mono: Font, display: Font) -> void:
	var normal := _box(Color(0, 0, 0, 0), ArchiveTokens.LINE, 0)
	normal.border_width_bottom = 1
	normal.content_margin_left = 8
	normal.content_margin_top = 6
	normal.content_margin_bottom = 6
	var hover := _box(Color(0.10, 0.09, 0.06, 0.72), ArchiveTokens.AMBER, 0)
	hover.border_width_bottom = 1
	hover.content_margin_left = 8
	hover.content_margin_top = 6
	hover.content_margin_bottom = 6
	var pressed := _box(Color(0.20, 0.06, 0.04, 0.9), ArchiveTokens.RECORD, 0)
	pressed.border_width_bottom = 2
	pressed.content_margin_left = 8
	pressed.content_margin_top = 6
	pressed.content_margin_bottom = 6
	var focus := _box(Color(0.08, 0.07, 0.05, 0.55), ArchiveTokens.RECORD, 2)
	focus.content_margin_left = 8
	focus.content_margin_top = 5
	focus.content_margin_bottom = 5

	t.set_stylebox("normal", "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("focus", "Button", focus)
	t.set_stylebox("disabled", "Button", _box(Color(0, 0, 0, 0), ArchiveTokens.LINE, 0))
	t.set_color("font_color", "Button", ArchiveTokens.BONE)
	t.set_color("font_hover_color", "Button", ArchiveTokens.AMBER)
	t.set_color("font_pressed_color", "Button", ArchiveTokens.BONE)
	t.set_color("font_focus_color", "Button", ArchiveTokens.BONE)
	t.set_color("font_disabled_color", "Button", ArchiveTokens.MUTED)
	t.set_font_size("font_size", "Button", ArchiveTokens.SIZE_MENU)
	if display != null:
		t.set_font("font", "Button", display)

	# Botões de menu são uma variação mais contida do Button.
	t.set_type_variation("MenuAction", "Button")
	if display != null:
		t.set_font("font", "MenuAction", display)
	t.set_font_size("font_size", "MenuAction", ArchiveTokens.SIZE_MENU)
	t.set_color("font_color", "MenuAction", ArchiveTokens.BONE)
	t.set_color("font_hover_color", "MenuAction", ArchiveTokens.AMBER)
	t.set_color("font_focus_color", "MenuAction", ArchiveTokens.BONE)


static func _line_edit(t: Theme, mono: Font) -> void:
	var normal := _box(Color(0.02, 0.026, 0.02, 0.8), ArchiveTokens.LINE, 0)
	normal.border_width_bottom = 1
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	normal.content_margin_top = 6
	normal.content_margin_bottom = 6
	var focus := _box(Color(0.04, 0.05, 0.035, 0.92), ArchiveTokens.PHOSPHOR, 0)
	focus.border_width_bottom = 2
	focus.content_margin_left = 10
	focus.content_margin_right = 10
	focus.content_margin_top = 6
	focus.content_margin_bottom = 6
	t.set_stylebox("normal", "LineEdit", normal)
	t.set_stylebox("focus", "LineEdit", focus)
	t.set_color("font_color", "LineEdit", ArchiveTokens.BONE)
	t.set_color("font_placeholder_color", "LineEdit", ArchiveTokens.MUTED)
	t.set_color("caret_color", "LineEdit", ArchiveTokens.PHOSPHOR)
	t.set_color("selection_color", "LineEdit", Color(0.30, 0.45, 0.28, 0.45))
	t.set_font_size("font_size", "LineEdit", ArchiveTokens.SIZE_HUD)
	if mono != null:
		t.set_font("font", "LineEdit", mono)


static func _slider(t: Theme) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.08, 0.09, 0.07, 0.9)
	track.border_color = ArchiveTokens.LINE
	track.border_width_bottom = 1
	track.content_margin_top = 6
	track.content_margin_bottom = 6
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.39, 0.50, 0.35, 0.9)
	fill.border_width_bottom = 1
	fill.border_color = ArchiveTokens.PHOSPHOR
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	t.set_constant("center_grabber", "HSlider", 0)


static func _panel(t: Theme) -> void:
	t.set_stylebox("panel", "PanelContainer", _box(Color(0.012, 0.016, 0.012, 0.94), ArchiveTokens.LINE, 1))
	t.set_stylebox("panel", "Panel", _box(Color(0.012, 0.016, 0.012, 0.94), ArchiveTokens.LINE, 1))
