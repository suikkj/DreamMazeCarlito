class_name AsFitasPause
extends CanvasLayer
## Pausa da fita: deck/VCR ancorado à esquerda (sem cartão central), com
## "|| PAUSA" em display serif, timecode em mono, ações em linhas com caret
## ciano e painel de configurações inline. A cena pausada fica visível à direita.

signal resumed
signal quit_to_desktop

const ICE := Color(0.62, 0.86, 0.90)
const OFF_WHITE := Color(0.88, 0.86, 0.80)
const SOFT_TEXT := Color(0.82, 0.84, 0.80)
const MUTED_TEXT := Color(0.66, 0.71, 0.70)
const DIM_TEXT := Color(0.50, 0.55, 0.54)
const BLOCK_WIDTH := 680.0

var _active := false
var _root: Control
var _margin: MarginContainer
var _bar: VBoxContainer
var _time: Label
var _settings: VBoxContainer
var _hint: Label
var _resume_button: Button
var _settings_button: Button
var _quit_button: Button
var _settings_close: Button
var _sliders: Array[HSlider] = []
var _settings_open := false
var _quit_armed := false
var _quit_token := 0
var _fx: TapeFx
var _font_display: Font
var _font_serif: Font
var _font_mono: Font


func _ready() -> void:
	layer = 140
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font_display = UiFonts.display()
	_font_serif = UiFonts.serif()
	_font_mono = UiFonts.mono()
	_build()
	visible = false
	get_viewport().size_changed.connect(_apply_safe_area)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	# Escurece sem apagar: o mundo pausado continua visível do lado direito.
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.005, 0.009, 0.008, 0.30)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var wash := TextureRect.new()
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash.stretch_mode = TextureRect.STRETCH_SCALE
	wash.texture = _wash_texture(
		PackedColorArray([
			Color(0.005, 0.009, 0.008, 0.93),
			Color(0.005, 0.009, 0.008, 0.74),
			Color(0.005, 0.009, 0.008, 0.0),
		]),
		PackedFloat32Array([0.0, 0.36, 0.66]))
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(wash)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_margin)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	_margin.add_child(col)

	var top_gap := Control.new()
	top_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	top_gap.custom_minimum_size.y = 28
	top_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top_gap)

	var outer := HBoxContainer.new()
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(outer)

	var block := VBoxContainer.new()
	block.custom_minimum_size.x = BLOCK_WIDTH
	block.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	block.add_theme_constant_override("separation", 0)
	outer.add_child(block)
	_bar = block

	var outer_spacer := Control.new()
	outer_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(outer_spacer)

	# Cabeçalho do deck: "|| PAUSA" em display serif + timecode mono à direita.
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	block.add_child(head)

	var rec := Label.new()
	rec.text = "||  PAUSA"
	rec.add_theme_font_override("font", _font_display)
	rec.add_theme_font_size_override("font_size", 62)
	rec.add_theme_color_override("font_color", OFF_WHITE)
	rec.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	rec.add_theme_constant_override("shadow_offset_x", 0)
	rec.add_theme_constant_override("shadow_offset_y", 4)
	rec.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(rec)

	var head_space := Control.new()
	head_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(head_space)

	_time = Label.new()
	_time.text = "SP 00:00"
	_time.add_theme_font_override("font", _font_mono)
	_time.add_theme_font_size_override("font_size", 22)
	_time.add_theme_color_override("font_color", SOFT_TEXT)
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_time.size_flags_vertical = Control.SIZE_SHRINK_END
	_time.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(_time)

	var gap_head := Control.new()
	gap_head.custom_minimum_size.y = 6
	gap_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(gap_head)

	block.add_child(_label("FITA_01  //  C. PASCOAL  //  ARQUIVO 03/12/2026", MUTED_TEXT, 17))

	var gap_meta := Control.new()
	gap_meta.custom_minimum_size.y = 16
	gap_meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(gap_meta)

	var rule_row := HBoxContainer.new()
	rule_row.add_theme_constant_override("separation", 0)
	rule_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(rule_row)
	var rule_short := ColorRect.new()
	rule_short.custom_minimum_size = Vector2(72, 2)
	rule_short.color = Color(ICE, 0.9)
	rule_short.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_row.add_child(rule_short)
	var rule_long := ColorRect.new()
	rule_long.custom_minimum_size = Vector2(608, 1)
	rule_long.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rule_long.color = Color(ICE, 0.2)
	rule_long.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_row.add_child(rule_long)

	var gap_rule := Control.new()
	gap_rule.custom_minimum_size.y = 14
	gap_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(gap_rule)

	block.add_child(_label("A FITA ESTÁ PAUSADA", Color(0.84, 0.85, 0.80), 30, _font_serif))

	var gap_prose := Control.new()
	gap_prose.custom_minimum_size.y = 16
	gap_prose.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(gap_prose)

	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 4)
	actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	block.add_child(actions)

	_resume_button = _add_action_row(actions, "RETOMAR", func() -> void: resume())
	_settings_button = _add_action_row(actions, "CONFIGURAÇÕES", func() -> void: _toggle_settings())
	_quit_button = _add_action_row(actions, "FECHAR A FITA", _request_close)

	var gap_settings := Control.new()
	gap_settings.custom_minimum_size.y = 16
	gap_settings.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(gap_settings)

	_build_settings()
	block.add_child(_settings)

	var gap_foot := Control.new()
	gap_foot.custom_minimum_size.y = 22
	gap_foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(gap_foot)

	var bottom_gap := Control.new()
	bottom_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_gap.custom_minimum_size.y = 28
	bottom_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bottom_gap)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	col.add_child(foot)
	foot.add_child(_keycap("ESC"))
	foot.add_child(_label("FECHAR", SOFT_TEXT, 18))
	var foot_gap := Control.new()
	foot_gap.custom_minimum_size.x = 14
	foot_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(foot_gap)
	_hint = _label("↑ ↓ NAVEGA  ·  ENTER CONFIRMA", MUTED_TEXT, 18)
	foot.add_child(_hint)

	_apply_safe_area()
	_wire_main_focus()
	_wire_settings_focus()

	# Grão/scanlines/vinheta sutis sobre a pausa (sem capturar mouse).
	_fx = TapeFx.new()
	_fx.strength = 0.55
	_root.add_child(_fx)
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _build_settings() -> void:
	# Painel inline (não é cartão): filete, três sliders e "VOLTAR".
	_settings = VBoxContainer.new()
	_settings.custom_minimum_size.x = BLOCK_WIDTH
	_settings.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_settings.add_theme_constant_override("separation", 0)
	_settings.visible = false

	var top_rule := ColorRect.new()
	top_rule.custom_minimum_size.y = 1
	top_rule.color = Color(ICE, 0.16)
	top_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_settings.add_child(top_rule)

	var gap_a := Control.new()
	gap_a.custom_minimum_size.y = 14
	gap_a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_settings.add_child(gap_a)

	_settings.add_child(_label("CONFIGURAÇÕES DA FITA", Color(0.82, 0.70, 0.36), 18))

	var gap_b := Control.new()
	gap_b.custom_minimum_size.y = 8
	gap_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_settings.add_child(gap_b)

	_add_slider_row("master", "VOLUME")
	_add_slider_row("music", "MÚSICA")
	_add_slider_row("sfx", "SFX")

	var gap_c := Control.new()
	gap_c.custom_minimum_size.y = 8
	gap_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_settings.add_child(gap_c)

	var note := _label("A gravação não para.\nA bateria não volta.", MUTED_TEXT, 16)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_settings.add_child(note)

	var gap_d := Control.new()
	gap_d.custom_minimum_size.y = 6
	gap_d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_settings.add_child(gap_d)

	_settings_close = _action_button("VOLTAR", 30, 320.0, true)
	_settings_close.pressed.connect(_close_settings)
	_wrap_row(_settings, _settings_close, BLOCK_WIDTH)


func _add_slider_row(key: String, label_text: String) -> HSlider:
	var line := HBoxContainer.new()
	line.custom_minimum_size = Vector2(BLOCK_WIDTH, 36)
	line.add_theme_constant_override("separation", 14)
	_settings.add_child(line)

	var l := _label(label_text, MUTED_TEXT, 17)
	l.custom_minimum_size.x = 110
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(l)

	var s := HSlider.new()
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.custom_minimum_size.y = 22
	s.focus_mode = Control.FOCUS_ALL
	s.min_value = 0.0
	s.max_value = 100.0
	s.step = 1.0
	s.value = float(Game.settings.get(key, 0.8)) * 100.0
	s.value_changed.connect(func(v: float) -> void:
		Game.settings[key] = v / 100.0
		Game.apply_settings()
		Game.save_settings())
	line.add_child(s)
	_sliders.append(s)
	return s


func _action_button(text: String, font_size: int, min_w: float, expand: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.theme_type_variation = &"MenuAction"
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(min_w, 52)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL if expand else Control.SIZE_SHRINK_BEGIN
	b.add_theme_font_override("font", _font_serif)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", SOFT_TEXT)
	b.add_theme_color_override("font_hover_color", ICE)
	b.add_theme_color_override("font_focus_color", ICE)
	b.add_theme_color_override("font_pressed_color", ICE)
	b.add_theme_color_override("font_disabled_color", Color(0.46, 0.51, 0.50, 0.66))
	b.add_theme_stylebox_override("normal", _row_style(Color(0.0, 0.0, 0.0, 0.0), 6.0))
	b.add_theme_stylebox_override("hover", _row_style(Color(ICE, 0.06), 10.0))
	b.add_theme_stylebox_override("focus", _row_style(Color(ICE, 0.07), 12.0))
	b.add_theme_stylebox_override("pressed", _row_style(Color(ICE, 0.12), 12.0))
	b.add_theme_stylebox_override("disabled", _row_style(Color(0.0, 0.0, 0.0, 0.0), 6.0))
	b.mouse_entered.connect(_on_row_hover.bind(b))
	return b


func _wrap_row(parent: VBoxContainer, b: Button, row_width: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(row_width, 56)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 0)
	parent.add_child(row)

	var bar := ColorRect.new()
	bar.custom_minimum_size = Vector2(3, 28)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.color = Color(ICE, 0.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bar)

	var caret := _label(">", ICE, 25)
	caret.custom_minimum_size.x = 32
	caret.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	caret.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caret.modulate.a = 0.0
	row.add_child(caret)

	row.add_child(b)
	b.focus_entered.connect(_on_row_focus.bind(bar, caret, true))
	b.focus_exited.connect(_on_row_focus.bind(bar, caret, false))
	return row


func _add_action_row(parent: VBoxContainer, text: String, action: Callable) -> Button:
	var b := _action_button(text, 34, 320.0, true)
	b.pressed.connect(action)
	_wrap_row(parent, b, BLOCK_WIDTH)
	return b


func _row_style(bg: Color, left_pad: float = 6.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = Color(0.0, 0.0, 0.0, 0.0)
	s.set_border_width_all(0)
	s.content_margin_left = left_pad
	s.content_margin_right = 12
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	return s


func _label(text: String, color: Color, size_px: int, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	var f: Font = _font_mono
	if font != null:
		f = font
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _keycap(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.84, 0.92, 0.93, 0.05)
	s.border_color = Color(0.72, 0.82, 0.84, 0.42)
	s.set_border_width_all(1)
	s.corner_radius_top_left = 2
	s.corner_radius_top_right = 2
	s.corner_radius_bottom_left = 2
	s.corner_radius_bottom_right = 2
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 1
	s.content_margin_bottom = 1
	p.add_theme_stylebox_override("panel", s)
	var l := _label(text, Color(0.84, 0.87, 0.84), 18)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


func _wash_texture(colors: PackedColorArray, offsets: PackedFloat32Array) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = offsets
	g.colors = colors
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 4
	t.fill = GradientTexture2D.FILL_LINEAR
	t.fill_from = Vector2(0.0, 0.0)
	t.fill_to = Vector2(1.0, 0.0)
	return t


func _on_row_focus(bar: ColorRect, caret: Label, active: bool) -> void:
	bar.color = Color(ICE, 0.92 if active else 0.0)
	caret.modulate.a = 1.0 if active else 0.0


func _on_row_hover(b: Button) -> void:
	if b == null or not is_instance_valid(b):
		return
	if b.disabled or b.focus_mode == Control.FOCUS_NONE or not visible or not _active:
		return
	if b.has_focus():
		return
	Audio.play_sfx("paper", -22.0)
	b.grab_focus()


func _wire_main_focus() -> void:
	var chain: Array[Button] = []
	if _resume_button != null:
		chain.append(_resume_button)
	if _settings_button != null:
		chain.append(_settings_button)
	if _quit_button != null:
		chain.append(_quit_button)
	var n: int = chain.size()
	if n == 0:
		return
	for i in range(n):
		var b: Button = chain[i]
		var prev: Button = chain[(i - 1 + n) % n]
		var next: Button = chain[(i + 1) % n]
		b.focus_neighbor_top = b.get_path_to(prev)
		b.focus_neighbor_bottom = b.get_path_to(next)
		b.focus_next = b.get_path_to(next)
		b.focus_previous = b.get_path_to(prev)


func _wire_settings_focus() -> void:
	var chain: Array[Control] = []
	for i in range(_sliders.size()):
		chain.append(_sliders[i])
	if _settings_close != null:
		chain.append(_settings_close)
	var n: int = chain.size()
	if n == 0:
		return
	for i in range(n):
		var c: Control = chain[i]
		var prev: Control = chain[(i - 1 + n) % n]
		var next: Control = chain[(i + 1) % n]
		c.focus_neighbor_top = c.get_path_to(prev)
		c.focus_neighbor_bottom = c.get_path_to(next)
		c.focus_next = c.get_path_to(next)
		c.focus_previous = c.get_path_to(prev)


func _reset_main_focus_modes() -> void:
	if _resume_button != null:
		_resume_button.focus_mode = Control.FOCUS_ALL
	if _settings_button != null:
		_settings_button.focus_mode = Control.FOCUS_ALL
	if _quit_button != null:
		_quit_button.focus_mode = Control.FOCUS_ALL


func _set_settings_open(shown: bool) -> void:
	if _settings == null:
		return
	_settings_open = shown
	_settings.visible = shown
	if _resume_button != null:
		_resume_button.focus_mode = Control.FOCUS_ALL if not shown else Control.FOCUS_NONE
	if _settings_button != null:
		_settings_button.focus_mode = Control.FOCUS_ALL if not shown else Control.FOCUS_NONE
	if _quit_button != null:
		_quit_button.focus_mode = Control.FOCUS_ALL if not shown else Control.FOCUS_NONE
	if shown:
		if _sliders.size() > 0:
			_sliders[0].grab_focus()
		elif _settings_close != null:
			_settings_close.grab_focus()
	else:
		if visible and _settings_button != null:
			_settings_button.grab_focus()


func _toggle_settings() -> void:
	_set_settings_open(not _settings_open)


func _close_settings() -> void:
	_set_settings_open(false)


func open() -> void:
	visible = true
	_active = true
	_quit_armed = false
	_quit_token += 1
	if _quit_button != null:
		_quit_button.text = "FECHAR A FITA"
	if _settings != null:
		_settings.visible = false
	_settings_open = false
	_reset_main_focus_modes()
	if _resume_button != null:
		_resume_button.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _request_close() -> void:
	if _quit_armed:
		quit_to_desktop.emit()
		return
	_quit_armed = true
	_quit_token += 1
	var token: int = _quit_token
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
	if _settings != null:
		_settings.visible = false
	_settings_open = false
	_reset_main_focus_modes()
	resumed.emit()


func set_time(text: String) -> void:
	if _time != null:
		_time.text = "SP " + text


func open_settings() -> void:
	if not _active:
		open()
	_set_settings_open(true)


func _apply_safe_area() -> void:
	if _margin == null:
		return
	var sz := get_viewport().get_visible_rect().size
	var mx := int(sz.x * 0.05)
	var my := int(sz.y * 0.05)
	_margin.add_theme_constant_override("margin_left", mx)
	_margin.add_theme_constant_override("margin_right", mx)
	_margin.add_theme_constant_override("margin_top", my)
	_margin.add_theme_constant_override("margin_bottom", my)


func _input(_event: InputEvent) -> void:
	# ESC da pausa é tratado por AsFitasMain, dono único do toggle. Manter
	# outro handler aqui fazia o mesmo ESC fechar e reabrir o menu.
	pass


class TapeFx extends Control:
	## Grão, scanlines, tracking (só quando danger) e vinheta.
	## Texturas geradas uma única vez em _ready(); nada é criado por frame.

	var danger := false
	var strength := 0.55
	var burst := 0.0

	var _t := 0.0
	var _grain: ImageTexture
	var _lines: ImageTexture
	var _vignette: GradientTexture2D

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_grain = _make_grain()
		_lines = _make_scanlines()
		_vignette = _make_vignette()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		if burst > 0.0:
			burst = maxf(0.0, burst - delta * 2.4)
		queue_redraw()

	func kick(amount: float) -> void:
		burst = maxf(burst, amount)
		_t = 0.0

	func _make_grain() -> ImageTexture:
		var rng := RandomNumberGenerator.new()
		rng.seed = 90210
		var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
		for y in range(128):
			for x in range(128):
				var v: float = rng.randf()
				img.set_pixel(x, y, Color(v, v, v, 1.0))
		return ImageTexture.create_from_image(img)

	func _make_scanlines() -> ImageTexture:
		var alphas: Array[float] = [0.14, 0.05, 0.0, 0.0, 0.06, 0.0]
		var img := Image.create(2, 6, false, Image.FORMAT_RGBA8)
		for y in range(6):
			var a: float = alphas[y]
			for x in range(2):
				img.set_pixel(x, y, Color(0.0, 0.0, 0.0, a))
		return ImageTexture.create_from_image(img)

	func _make_vignette() -> GradientTexture2D:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.56, 1.0])
		g.colors = PackedColorArray([
			Color(0.0, 0.0, 0.0, 0.0),
			Color(0.0, 0.0, 0.0, 0.10),
			Color(0.0, 0.0, 0.0, 0.92),
		])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 256
		t.height = 256
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		return t

	func _hash(n: int) -> float:
		var v: float = sin(float(n) * 12.9898) * 43758.5453
		return float(fposmod(v, 1.0))

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 0.0 or h <= 0.0 or _grain == null:
			return
		var s: float = clampf(strength, 0.0, 1.0)
		var w_step: int = int(_t * 14.0)
		var gx: float = -float((w_step * 53) % 128)
		var gy: float = -float((w_step * 97) % 128)
		var grain_alpha: float = ((0.075 if danger else 0.055) * s) + burst * 0.20
		if grain_alpha > 0.001:
			draw_texture_rect(_grain, Rect2(Vector2(gx, gy), Vector2(w + 128.0, h + 128.0)), true, Color(0.86, 0.94, 0.96, grain_alpha))
		if s > 0.001:
			draw_texture_rect(_lines, Rect2(Vector2.ZERO, Vector2(w, h)), true, Color(1.0, 1.0, 1.0, s))
		if danger:
			_draw_tracking(w, h)
		draw_texture_rect(_vignette, Rect2(Vector2.ZERO, Vector2(w, h)), false, Color(1.0, 1.0, 1.0, (0.86 if danger else 0.62) * s))

	func _draw_tracking(w: float, h: float) -> void:
		var t: float = _t
		var band_y: float = fposmod(t * 0.07 + 0.16, 1.0) * h
		var band_h: float = 22.0 + 8.0 * sin(t * 2.3)
		var flick: float = 0.6 + 0.4 * sin(t * 37.0)
		draw_rect(Rect2(0.0, band_y, w, band_h), Color(0.60, 0.82, 0.88, 0.035 + 0.05 * flick + burst * 0.06))
		draw_rect(Rect2(0.0, band_y, w, 1.5), Color(0.78, 0.90, 0.93, 0.16 + 0.18 * burst))
		draw_rect(Rect2(0.0, band_y + band_h - 1.0, w, 1.0), Color(0.0, 0.0, 0.0, 0.35))
		draw_rect(Rect2(0.0, band_y - 4.0, w, 1.0), Color(0.86, 0.22, 0.18, 0.12 + 0.15 * flick))
		draw_rect(Rect2(0.0, band_y + band_h + 3.0, w, 1.0), Color(0.28, 0.74, 0.86, 0.10 + 0.12 * flick))
		var step: int = int(t * 18.0)
		for i in range(6):
			var a: float = _hash(step * 13 + i * 7)
			if a < 0.42:
				continue
			var rw: float = 18.0 + 90.0 * _hash(step * 29 + i * 11)
			var rx: float = _hash(step * 17 + i * 3) * w
			var ry: float = band_y + _hash(step * 5 + i) * band_h
			draw_rect(Rect2(rx, ry, rw, 1.2), Color(0.84, 0.92, 0.94, 0.10 + 0.25 * a + burst * 0.2))
		var y2: float = h * (0.11 + 0.012 * sin(t * 0.9))
		draw_rect(Rect2(0.0, y2, w, 3.0), Color(0.70, 0.86, 0.90, 0.05 + 0.05 * flick))
		draw_rect(Rect2(0.0, y2, w, 1.0), Color(0.85, 0.93, 0.95, 0.10))
