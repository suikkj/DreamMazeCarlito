class_name AsFitasPause
extends CanvasLayer
## Pausa da fita: barra de player de mídia ancorada embaixo, não um modal central.

signal resumed
signal quit_to_desktop

var _active := false
var _bar: Panel
var _time: Label
var _root: Control
var _settings: PanelContainer
var _hint: Label
var _resume_button: Button
var _quit_button: Button
var _quit_armed := false
var _quit_token := 0


func _ready() -> void:
	layer = 140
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
	dim.color = Color(0, 0, 0, 0.58)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	_bar = Panel.new()
	_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_bar.offset_left = 52
	_bar.offset_right = -52
	_bar.offset_top = -220
	_bar.offset_bottom = 0
	_bar.custom_minimum_size.y = 220
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.014, 0.018, 0.016, 0.96)
	style.border_color = Color(0.30, 0.36, 0.28, 0.72)
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.8)
	style.shadow_size = 14
	_bar.add_theme_stylebox_override("panel", style)
	_root.add_child(_bar)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 16)
	_bar.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	margin.add_child(col)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	col.add_child(top)

	var rec := Label.new()
	rec.text = "||  PAUSA"
	rec.add_theme_font_override("font", UiFonts.mono())
	rec.add_theme_font_size_override("font_size", 18)
	rec.add_theme_color_override("font_color", ArchiveTokens.RECORD)
	top.add_child(rec)

	var tape_name := Label.new()
	tape_name.text = "FITA_01  //  C. PASCOAL  //  ARQUIVO 03/12/2026"
	tape_name.add_theme_font_override("font", UiFonts.mono())
	tape_name.add_theme_font_size_override("font_size", 18)
	tape_name.add_theme_color_override("font_color", ArchiveTokens.BONE)
	tape_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(tape_name)

	_time = Label.new()
	_time.text = "SP 00:00"
	_time.add_theme_font_override("font", UiFonts.mono())
	_time.add_theme_font_size_override("font_size", 18)
	_time.add_theme_color_override("font_color", ArchiveTokens.BONE)
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(_time)

	var line := ColorRect.new()
	line.custom_minimum_size.y = 1
	line.color = Color(0.36, 0.48, 0.36, 0.7)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(line)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 16)
	col.add_child(buttons)
	_resume_button = _button("RETOMAR", func() -> void: resume())
	_resume_button.add_theme_color_override("font_color", ArchiveTokens.BONE)
	buttons.add_child(_resume_button)
	buttons.add_child(_button("CONFIGURAÇÕES", func() -> void: _toggle_settings()))
	var quit := _button("FECHAR A FITA", _request_close)
	quit.add_theme_color_override("font_color", ArchiveTokens.BONE)
	_quit_button = quit
	buttons.add_child(quit)

	# Empurra a dica para o rodapé real da barra; sem isso sobrava preto
	# abaixo do texto quando o VBox era menor que os 220 px do contrato.
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(spacer)

	_hint = Label.new()
	_hint.text = "ESC RETOMA  ·  O MUNDO ESTÁ CONGELADO  ·  A CÂMERA CONTINUA GRAVANDO"
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 15)
	_hint.add_theme_color_override("font_color", Color(0.92, 0.90, 0.82))
	col.add_child(_hint)

	_build_settings()


func _build_settings() -> void:
	_settings = PanelContainer.new()
	_settings.custom_minimum_size.y = 300
	# Ancorado no canto inferior direito: bottom = topo da barra (220) + 12 px
	# de folga. Se a altura da barra mudar, estes offsets mudam juntos.
	_settings.anchor_left = 1.0
	_settings.anchor_right = 1.0
	_settings.anchor_top = 1.0
	_settings.anchor_bottom = 1.0
	_settings.offset_left = -360
	_settings.offset_right = -48
	_settings.offset_top = -532
	_settings.offset_bottom = -232
	_settings.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012, 0.020, 0.017, 0.98)
	style.border_color = Color(0.30, 0.36, 0.28, 0.8)
	style.set_border_width_all(1)
	_settings.add_theme_stylebox_override("panel", style)
	_settings.visible = false
	_root.add_child(_settings)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 24)
	_settings.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	margin.add_child(col)

	var t := Label.new()
	t.text = "CONFIGURAÇÕES DA FITA"
	t.add_theme_font_override("font", UiFonts.mono())
	t.add_theme_font_size_override("font_size", 18)
	t.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	col.add_child(t)

	for row in [["VOLUME", "master"], ["MÚSICA", "music"], ["SFX", "sfx"]]:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		col.add_child(line)
		var l := Label.new()
		l.text = str(row[0])
		l.custom_minimum_size.x = 84
		l.add_theme_font_override("font", UiFonts.mono())
		l.add_theme_font_size_override("font_size", 14)
		l.add_theme_color_override("font_color", ArchiveTokens.MUTED)
		line.add_child(l)
		var s := HSlider.new()
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.custom_minimum_size.y = 18
		s.min_value = 0
		s.max_value = 100
		s.value = float(Game.settings.get(str(row[1]), 0.8)) * 100.0
		s.value_changed.connect(func(v: float) -> void:
			Game.settings[str(row[1])] = v / 100.0
			Game.apply_settings()
			Game.save_settings())
		line.add_child(s)

	var hint := Label.new()
	hint.text = "A gravação não para.\nA bateria não volta."
	hint.custom_minimum_size.y = 42
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_override("font", UiFonts.mono())
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	col.add_child(hint)


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(224, 44)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_color", ArchiveTokens.BONE)
	b.add_theme_color_override("font_hover_color", ArchiveTokens.BONE)
	b.add_theme_color_override("font_pressed_color", ArchiveTokens.BONE)
	b.add_theme_color_override("font_focus_color", ArchiveTokens.BONE)
	b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	b.add_theme_constant_override("outline_size", 2)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.025, 0.035, 0.028, 0.48)
	normal.border_color = Color(0.24, 0.30, 0.23, 0.7)
	normal.border_width_bottom = 1
	b.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color(0.10, 0.08, 0.04, 0.85)
	hover.border_color = ArchiveTokens.AMBER
	var focus := normal.duplicate()
	focus.bg_color = Color(0.12, 0.10, 0.05, 0.92)
	focus.border_color = ArchiveTokens.AMBER
	focus.set_border_width_all(2)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("focus", focus)
	b.pressed.connect(cb)
	return b


func open() -> void:
	visible = true
	_active = true
	_settings.visible = false
	_quit_armed = false
	_quit_token += 1
	if _quit_button != null:
		_quit_button.text = "FECHAR A FITA"
	if _resume_button != null:
		_resume_button.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _request_close() -> void:
	if _quit_armed:
		quit_to_desktop.emit()
		return
	_quit_armed = true
	_quit_token += 1
	var token := _quit_token
	if _quit_button != null:
		_quit_button.text = "CONFIRMAR?"
	await get_tree().create_timer(3.0).timeout
	if token == _quit_token and _quit_button != null:
		_quit_armed = false
		_quit_button.text = "FECHAR A FITA"


func resume() -> void:
	if not _active:
		return
	_active = false
	visible = false
	_quit_token += 1
	_quit_armed = false
	if _quit_button != null:
		_quit_button.text = "FECHAR A FITA"
	resumed.emit()


func set_time(text: String) -> void:
	if _time != null:
		_time.text = "SP " + text


func open_settings() -> void:
	if not _active:
		open()
	_settings.visible = true


func _toggle_settings() -> void:
	_settings.visible = not _settings.visible


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			resume()
			get_viewport().set_input_as_handled()
