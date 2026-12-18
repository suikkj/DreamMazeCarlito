class_name AsFitasChoice
extends CanvasLayer
## Escolha diegética — usada na crisálida e nos slots de memória.
## Não é um menu de jogo: é uma decisão sem HUD, sobre a imagem congelada.

signal chosen(index: int)

var _active := false
var _root: Control
var _title: Label
var _body: Label
var _buttons: Array[Button] = []
var _dim: ColorRect
var _guard_until := 0


func _ready() -> void:
	layer = 145
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.78)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	_dim = dim

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 480)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012, 0.020, 0.017, 0.98)
	style.border_color = Color(0.30, 0.38, 0.29, 0.8)
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.75)
	style.shadow_size = 22
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 30)
	panel.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	margin.add_child(col)

	_title = Label.new()
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.add_theme_font_override("font", UiFonts.display())
	_title.add_theme_font_size_override("font_size", 30)
	_title.add_theme_color_override("font_color", ArchiveTokens.BONE)
	col.add_child(_title)

	_body = Label.new()
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# sem EXPAND: o corpo não empurra os botões até a borda (cortava a borda do último)
	_body.size_flags_vertical = Control.SIZE_FILL
	_body.add_theme_font_override("font", UiFonts.serif())
	_body.add_theme_font_size_override("font_size", 22)
	_body.add_theme_color_override("font_color", Color(0.86, 0.82, 0.69))
	col.add_child(_body)

	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	col.add_child(buttons)

	for i in range(2):
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 44)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_override("font", UiFonts.mono())
		b.add_theme_font_size_override("font_size", 18)
		b.add_theme_color_override("font_color", Color(0.92, 0.88, 0.72))
		b.add_theme_stylebox_override("normal", _flat(Color(0.055, 0.075, 0.058, 0.95), Color(0.40, 0.46, 0.32, 0.9)))
		b.add_theme_stylebox_override("hover", _flat(Color(0.10, 0.08, 0.04, 0.9), ArchiveTokens.AMBER))
		b.add_theme_stylebox_override("focus", _flat(Color(0.10, 0.08, 0.04, 0.9), ArchiveTokens.RECORD, 2))
		b.visible = false
		b.pressed.connect(func() -> void: _pick(i))
		buttons.add_child(b)
		_buttons.append(b)


## black = fundo totalmente preto (tela de morte); guard_ms = ignora cliques/
## teclas por esse tempo (mashing do susto não pode pular a escolha).
func open(title_text: String, body_text: String, options: Array[String], black := false, guard_ms := 0) -> void:
	_title.text = title_text
	_body.text = body_text
	_dim.color = Color(0, 0, 0, 1.0) if black else Color(0, 0, 0, 0.78)
	_guard_until = Time.get_ticks_msec() + guard_ms
	for i in range(_buttons.size()):
		var b := _buttons[i]
		b.visible = i < options.size()
		if i < options.size():
			b.text = "  " + options[i]
	visible = true
	_active = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _pick(index: int) -> void:
	if not _active:
		return
	if Time.get_ticks_msec() < _guard_until:
		return
	_active = false
	visible = false
	chosen.emit(index)


func _flat(bg: Color, border: Color, width := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.content_margin_left = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s
