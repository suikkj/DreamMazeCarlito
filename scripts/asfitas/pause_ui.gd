class_name AsFitasPause
extends CanvasLayer
## Pausa da fita: cartão central com hierarquia (título, ações, meta) e
## fundo em vinheta, não uma barra chapada colada no rodapé.

signal resumed
signal quit_to_desktop

var _active := false
var _bar: PanelContainer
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

	# Fundo: vinheta radial em vez de um preto uniforme.
	var dim := TextureRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dim.stretch_mode = TextureRect.STRETCH_SCALE
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([
		Color(0.015, 0.02, 0.016, 0.50),
		Color(0.008, 0.012, 0.010, 0.72),
		Color(0.0, 0.0, 0.0, 0.90),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.44)
	tex.fill_to = Vector2(1.05, 0.5)
	tex.width = 512
	tex.height = 512
	dim.texture = tex
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_top = -12
	_root.add_child(center)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(row)

	# Slot esquerdo do mesmo tamanho do painel de configurações: o cartão
	# fica no centro óptico nos dois estados (antes ele pulava para a esquerda).
	var left_slot := Control.new()
	left_slot.custom_minimum_size = Vector2(250, 0)
	left_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(left_slot)

	_bar = PanelContainer.new()
	_bar.custom_minimum_size = Vector2(520, 392)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.014, 0.020, 0.017, 0.97)
	style.border_color = Color(0.34, 0.42, 0.32, 0.85)
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.85)
	style.shadow_size = 30
	style.corner_radius_top_left = 2
	style.corner_radius_top_right = 2
	style.corner_radius_bottom_left = 2
	style.corner_radius_bottom_right = 2
	_bar.add_theme_stylebox_override("panel", style)
	row.add_child(_bar)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 22)
	_bar.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	margin.add_child(col)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	col.add_child(top)

	var rec := Label.new()
	rec.text = "||  PAUSA"
	rec.add_theme_font_override("font", UiFonts.mono())
	rec.add_theme_font_size_override("font_size", 17)
	rec.add_theme_color_override("font_color", ArchiveTokens.RECORD)
	top.add_child(rec)

	var spacer_top := Control.new()
	spacer_top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer_top)

	_time = Label.new()
	_time.text = "SP 00:00"
	_time.add_theme_font_override("font", UiFonts.mono())
	_time.add_theme_font_size_override("font_size", 17)
	_time.add_theme_color_override("font_color", ArchiveTokens.BONE)
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(_time)

	var title := Label.new()
	title.text = "A FITA ESTÁ PAUSADA"
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", ArchiveTokens.BONE)
	col.add_child(title)

	var sub := Label.new()
	sub.text = "FITA_01  //  C. PASCOAL  //  ARQUIVO 03/12/2026"
	sub.add_theme_font_override("font", UiFonts.mono())
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	col.add_child(sub)

	var line := ColorRect.new()
	line.custom_minimum_size.y = 1
	line.color = Color(0.36, 0.48, 0.36, 0.75)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(line)

	var gap := Control.new()
	gap.custom_minimum_size.y = 6
	col.add_child(gap)

	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 6)
	col.add_child(buttons)
	_resume_button = _button("RETOMAR", func() -> void: resume())
	_resume_button.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	buttons.add_child(_resume_button)
	buttons.add_child(_button("CONFIGURAÇÕES", func() -> void: _toggle_settings()))
	var quit := _button("FECHAR A FITA", _request_close)
	_quit_button = quit
	buttons.add_child(quit)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(spacer)

	_hint = Label.new()
	_hint.text = "ESC RETOMA  ·  ↑ ↓ NAVEGA  ·  ENTER CONFIRMA"
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color(0.86, 0.85, 0.76))
	col.add_child(_hint)

	# Holder fixo: o painel de configurações abre dentro dele, sem mexer no row.
	var settings_holder := Control.new()
	settings_holder.custom_minimum_size = Vector2(250, 0)
	settings_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(settings_holder)
	_build_settings()
	settings_holder.add_child(_settings)
	_settings.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings.grow_vertical = Control.GROW_DIRECTION_BOTH


func _build_settings() -> void:
	# Segundo cartão, ao lado do principal: nada de painel flutuando por cima
	# da barra nem offsets que cortam em 1280x720.
	_settings = PanelContainer.new()
	_settings.custom_minimum_size = Vector2(250, 300)
	_settings.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012, 0.020, 0.017, 0.98)
	style.border_color = Color(0.30, 0.36, 0.28, 0.8)
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.7)
	style.shadow_size = 18
	_settings.add_theme_stylebox_override("panel", style)
	_settings.visible = false

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	_settings.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	margin.add_child(col)

	var t := Label.new()
	t.text = "CONFIGURAÇÕES DA FITA"
	t.add_theme_font_override("font", UiFonts.mono())
	t.add_theme_font_size_override("font_size", 17)
	t.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	col.add_child(t)

	for row in [["VOLUME", "master"], ["MÚSICA", "music"], ["SFX", "sfx"]]:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		col.add_child(line)
		var l := Label.new()
		l.text = str(row[0])
		l.custom_minimum_size.x = 76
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
	hint.custom_minimum_size.y = 44
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_override("font", UiFonts.mono())
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	col.add_child(hint)


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = "   " + text
	b.custom_minimum_size = Vector2(0, 50)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 19)
	b.add_theme_color_override("font_color", ArchiveTokens.BONE)
	b.add_theme_color_override("font_hover_color", ArchiveTokens.BONE)
	b.add_theme_color_override("font_pressed_color", ArchiveTokens.BONE)
	b.add_theme_color_override("font_focus_color", ArchiveTokens.AMBER)
	b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	b.add_theme_constant_override("outline_size", 2)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.030, 0.040, 0.032, 0.55)
	normal.border_color = Color(0.22, 0.28, 0.21, 0.65)
	normal.border_width_left = 2
	normal.border_width_bottom = 1
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	b.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color(0.10, 0.085, 0.045, 0.9)
	hover.border_color = ArchiveTokens.AMBER
	b.add_theme_stylebox_override("hover", hover)
	var focus := normal.duplicate()
	focus.bg_color = Color(0.135, 0.110, 0.055, 0.96)
	focus.border_color = ArchiveTokens.AMBER
	focus.set_border_width_all(2)
	focus.border_width_left = 4
	b.add_theme_stylebox_override("focus", focus)
	var pressed := focus.duplicate()
	pressed.bg_color = Color(0.18, 0.15, 0.07, 1.0)
	b.add_theme_stylebox_override("pressed", pressed)
	b.pressed.connect(cb)
	return b


func open() -> void:
	visible = true
	_active = true
	_settings.visible = false
	_quit_armed = false
	_quit_token += 1
	if _quit_button != null:
		_quit_button.text = "   FECHAR A FITA"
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
		_quit_button.text = "   CONFIRMAR?"
	await get_tree().create_timer(3.0).timeout
	if token == _quit_token and _quit_button != null:
		_quit_armed = false
		_quit_button.text = "   FECHAR A FITA"


func resume() -> void:
	if not _active:
		return
	_active = false
	visible = false
	_quit_token += 1
	_quit_armed = false
	if _quit_button != null:
		_quit_button.text = "   FECHAR A FITA"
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


func _input(_event: InputEvent) -> void:
	# ESC da pausa é tratado por AsFitasMain, dono único do toggle. Manter
	# outro handler aqui fazia o mesmo ESC fechar e reabrir o menu.
	pass
