class_name AsFitasPause
extends CanvasLayer
## Pausa da fita: barra de player de mídia ancorada embaixo, não um modal central.

signal resumed
signal quit_to_desktop

var _active := false
var _bar: Panel
var _time: Label
var _root: Control
var _settings: Panel
var _hint: Label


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
	_bar.offset_top = -190
	_bar.offset_bottom = -28
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.014, 0.018, 0.016, 0.96)
	style.border_color = Color(0.30, 0.36, 0.28, 0.72)
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.8)
	style.shadow_size = 14
	_bar.add_theme_stylebox_override("panel", style)
	_root.add_child(_bar)

	var rec := Label.new()
	rec.text = "||  PAUSA"
	rec.position = Vector2(22, 15)
	rec.add_theme_font_override("font", UiFonts.mono())
	rec.add_theme_font_size_override("font_size", 21)
	rec.add_theme_color_override("font_color", ArchiveTokens.RECORD)
	_bar.add_child(rec)

	var name := Label.new()
	name.text = "FITA_01  //  C. PASCOAL  //  ARQUIVO 03/12/2026"
	name.position = Vector2(160, 18)
	name.add_theme_font_override("font", UiFonts.mono())
	name.add_theme_font_size_override("font_size", 15)
	name.add_theme_color_override("font_color", ArchiveTokens.BONE)
	_bar.add_child(name)

	_time = Label.new()
	_time.text = "SP 00:00"
	_time.position = Vector2(612, 18)
	_time.add_theme_font_override("font", UiFonts.mono())
	_time.add_theme_font_size_override("font_size", 16)
	_time.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	_bar.add_child(_time)

	var line := ColorRect.new()
	line.position = Vector2(22, 58)
	line.size = Vector2(1060, 1)
	line.color = Color(0.36, 0.48, 0.36, 0.7)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_child(line)

	var ret := _button("RETOMAR", Vector2(22, 74), func() -> void: resume())
	ret.add_theme_color_override("font_color", ArchiveTokens.BONE)
	var settings := _button("CONFIGURAÇÕES", Vector2(258, 74), func() -> void: _toggle_settings())
	var quit := _button("FECHAR A FITA", Vector2(494, 74), func() -> void: quit_to_desktop.emit())
	quit.add_theme_color_override("font_color", ArchiveTokens.MUTED)

	_hint = Label.new()
	_hint.text = "ESC RETOMA  ·  O MUNDO ESTÁ CONGELADO  ·  A CÂMERA CONTINUA GRAVANDO"
	_hint.position = Vector2(22, 132)
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 10)
	_hint.add_theme_color_override("font_color", Color(0.70, 0.74, 0.62))
	_bar.add_child(_hint)

	_build_settings()


func _build_settings() -> void:
	_settings = Panel.new()
	_settings.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_settings.offset_left = -360
	_settings.offset_right = -48
	_settings.offset_top = 160
	_settings.offset_bottom = -180
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012, 0.020, 0.017, 0.98)
	style.border_color = Color(0.30, 0.36, 0.28, 0.8)
	style.set_border_width_all(1)
	_settings.add_theme_stylebox_override("panel", style)
	_settings.visible = false
	_root.add_child(_settings)

	var t := Label.new()
	t.text = "CONFIGURAÇÕES DA FITA"
	t.position = Vector2(18, 18)
	t.add_theme_font_override("font", UiFonts.mono())
	t.add_theme_font_size_override("font_size", 12)
	t.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	_settings.add_child(t)
	var y := 62.0
	for row in [["VOLUME", "master"], ["MÚSICA", "music"], ["SFX", "sfx"]]:
		var l := Label.new()
		l.text = str(row[0])
		l.position = Vector2(18, y)
		l.add_theme_font_override("font", UiFonts.mono())
		l.add_theme_font_size_override("font_size", 10)
		l.add_theme_color_override("font_color", ArchiveTokens.MUTED)
		_settings.add_child(l)
		var s := HSlider.new()
		s.position = Vector2(100, y - 2)
		s.size = Vector2(200, 18)
		s.min_value = 0
		s.max_value = 100
		s.value = float(Game.settings.get(str(row[1]), 0.8)) * 100.0
		s.value_changed.connect(func(v: float) -> void:
			Game.settings[str(row[1])] = v / 100.0
			Game.apply_settings()
			Game.save_settings())
		_settings.add_child(s)
		y += 46
	var hint := Label.new()
	hint.text = "A gravação não para.\nA bateria não volta."
	hint.position = Vector2(18, y + 16)
	hint.add_theme_font_override("font", UiFonts.mono())
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	_settings.add_child(hint)


func _button(text: String, pos: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(224, 38)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", ArchiveTokens.BONE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.025, 0.035, 0.028, 0.48)
	normal.border_color = Color(0.24, 0.30, 0.23, 0.7)
	normal.border_width_bottom = 1
	b.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color(0.10, 0.08, 0.04, 0.85)
	hover.border_color = ArchiveTokens.AMBER
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("focus", hover)
	b.pressed.connect(cb)
	_bar.add_child(b)
	return b


func open() -> void:
	visible = true
	_active = true
	_settings.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func resume() -> void:
	if not _active:
		return
	_active = false
	visible = false
	resumed.emit()


func set_time(text: String) -> void:
	if _time != null:
		_time.text = "SP " + text


func _toggle_settings() -> void:
	_settings.visible = not _settings.visible


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			resume()
			get_viewport().set_input_as_handled()
