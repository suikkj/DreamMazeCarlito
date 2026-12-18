class_name AsFitasChoice
extends CanvasLayer
## Escolha diegética — usada na crisálida e na tela de morte ("SINAL PERDIDO").
## Não é um menu de jogo: é uma decisão sem HUD, sobre a imagem congelada.
## Em black=true (morte) o fundo é preto com tracking/ruído/chroma leve de fim
## de fita; nas escolhas normais o mesmo idioma visual sóbrio, sem caixa web.

signal chosen(index: int)

const ICE := Color(0.62, 0.86, 0.90)
const OFF_WHITE := Color(0.88, 0.86, 0.80)
const BODY_COLOR := Color(0.84, 0.85, 0.80)
const MUTED_TEXT := Color(0.64, 0.69, 0.68)
const TITLE_SIZE := 88
const ENTRY_SECONDS := 0.32
const BLOCK_WIDTH := 1160.0

var _active := false
var _danger := false
var _age := 0.0
var _root: Control
var _title: Label
var _title_ghost_a: Label
var _title_ghost_b: Label
var _title_stack: Control
var _body: Label
var _buttons: Array[Button] = []
var _rows: Array[HBoxContainer] = []
var _content: MarginContainer
var _dim: ColorRect
var _fx: TapeFx
var _guard_until := 0
var _font_display: Font
var _font_serif: Font
var _font_mono: Font


func _ready() -> void:
	layer = 145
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

	# _dim é a base (o QA lê color.a): preto cheio na morte, cena visível nas
	# escolhas normais. O visual vem das camadas seguintes, nunca de preto puro.
	_dim = ColorRect.new()
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.color = Color(0.004, 0.006, 0.006, 0.82)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_dim)

	var wash := TextureRect.new()
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash.stretch_mode = TextureRect.STRETCH_SCALE
	wash.texture = _wash_texture(
		PackedColorArray([
			Color(0.012, 0.020, 0.021, 0.88),
			Color(0.008, 0.013, 0.014, 0.56),
			Color(0.006, 0.009, 0.009, 0.0),
		]),
		PackedFloat32Array([0.0, 0.44, 0.88]))
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(wash)

	_content = MarginContainer.new()
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_content)
	_apply_safe_area()

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	_content.add_child(col)

	var top_gap := Control.new()
	top_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	top_gap.custom_minimum_size.y = 18
	top_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top_gap)

	# Bloco editorial alinhado à esquerda (sem painel/cartão).
	var outer := HBoxContainer.new()
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(outer)

	var block := VBoxContainer.new()
	block.custom_minimum_size.x = BLOCK_WIDTH
	block.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	block.add_theme_constant_override("separation", 0)
	outer.add_child(block)

	var outer_spacer := Control.new()
	outer_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(outer_spacer)

	# Filete curto de abertura (marca de decisão) + título em display serif.
	var mark := ColorRect.new()
	mark.custom_minimum_size = Vector2(72, 2)
	mark.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	mark.color = Color(ICE, 0.9)
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(mark)

	var gap_mark := Control.new()
	gap_mark.custom_minimum_size.y = 14
	gap_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(gap_mark)

	_title_stack = Control.new()
	_title_stack.custom_minimum_size = Vector2(0, 128)
	_title_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(_title_stack)

	_title_ghost_a = _title_label(Color(0.30, 0.82, 0.94, 0.55), 0.0)
	_title_ghost_a.offset_left = -3.0
	_title_ghost_a.offset_right = -3.0
	_title_ghost_a.visible = false
	_title_stack.add_child(_title_ghost_a)
	_title_ghost_b = _title_label(Color(0.95, 0.28, 0.22, 0.50), 0.0)
	_title_ghost_b.offset_left = 3.0
	_title_ghost_b.offset_right = 3.0
	_title_ghost_b.visible = false
	_title_stack.add_child(_title_ghost_b)
	_title = _title_label(OFF_WHITE, 0.6)
	_title_stack.add_child(_title)

	var gap_title := Control.new()
	gap_title.custom_minimum_size.y = 14
	gap_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(gap_title)

	_body = Label.new()
	_body.custom_minimum_size = Vector2(BLOCK_WIDTH, 0)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.size_flags_vertical = Control.SIZE_FILL
	_body.add_theme_font_override("font", _font_serif)
	_body.add_theme_font_size_override("font_size", 24)
	_body.add_theme_color_override("font_color", BODY_COLOR)
	_body.add_theme_constant_override("line_spacing", 2)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(_body)

	var gap_body := Control.new()
	gap_body.custom_minimum_size.y = 18
	gap_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(gap_body)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(BLOCK_WIDTH, 1)
	rule.color = Color(ICE, 0.16)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(rule)

	var gap_rule := Control.new()
	gap_rule.custom_minimum_size.y = 12
	gap_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(gap_rule)

	var options_col := VBoxContainer.new()
	options_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	options_col.add_theme_constant_override("separation", 4)
	block.add_child(options_col)

	for i in range(2):
		# Opção como linha: barra + caret + keycap [1]/[2] + texto (sem caixa).
		var opt_row := HBoxContainer.new()
		opt_row.custom_minimum_size = Vector2(BLOCK_WIDTH, 58)
		opt_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		opt_row.add_theme_constant_override("separation", 0)
		opt_row.visible = false
		options_col.add_child(opt_row)

		var bar := ColorRect.new()
		bar.custom_minimum_size = Vector2(3, 30)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.color = Color(ICE, 0.0)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		opt_row.add_child(bar)

		var caret := _label(">", ICE, 27)
		caret.custom_minimum_size.x = 32
		caret.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		caret.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caret.modulate.a = 0.0
		opt_row.add_child(caret)

		var key := _keycap(str(i + 1))
		key.custom_minimum_size.x = 34
		key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		opt_row.add_child(key)

		var key_gap := Control.new()
		key_gap.custom_minimum_size.x = 16
		key_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		opt_row.add_child(key_gap)

		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 54)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_override("font", _font_serif)
		b.add_theme_font_size_override("font_size", 34)
		b.add_theme_color_override("font_color", Color(0.82, 0.83, 0.79))
		b.add_theme_color_override("font_hover_color", ICE)
		b.add_theme_color_override("font_focus_color", ICE)
		b.add_theme_color_override("font_pressed_color", ICE)
		b.add_theme_stylebox_override("normal", _row_style(Color(0.0, 0.0, 0.0, 0.0), 6.0))
		b.add_theme_stylebox_override("hover", _row_style(Color(ICE, 0.06), 10.0))
		b.add_theme_stylebox_override("focus", _row_style(Color(ICE, 0.07), 12.0))
		b.add_theme_stylebox_override("pressed", _row_style(Color(ICE, 0.12), 12.0))
		b.visible = false
		b.pressed.connect(_pick.bind(i))
		b.focus_entered.connect(_on_row_focus.bind(bar, caret, true))
		b.focus_exited.connect(_on_row_focus.bind(bar, caret, false))
		b.mouse_entered.connect(_on_row_hover.bind(b))
		opt_row.add_child(b)
		_buttons.append(b)
		_rows.append(opt_row)

	var bottom_gap := Control.new()
	bottom_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_gap.custom_minimum_size.y = 18
	bottom_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bottom_gap)

	var hints := HBoxContainer.new()
	hints.add_theme_constant_override("separation", 10)
	col.add_child(hints)
	hints.add_child(_keycap("↑↓"))
	hints.add_child(_label("NAVEGAR", MUTED_TEXT, 18))
	hints.add_child(_label("·", Color(0.42, 0.47, 0.46), 18))
	hints.add_child(_keycap("ENTER"))
	hints.add_child(_label("CONFIRMAR", MUTED_TEXT, 18))
	hints.add_child(_label("·", Color(0.42, 0.47, 0.46), 18))
	hints.add_child(_label("1 / 2  ESCOLHER", MUTED_TEXT, 18))

	# Grão/scanlines/tracking/vinheta sobre o texto (não captura mouse).
	_fx = TapeFx.new()
	_fx.strength = 0.85
	_root.add_child(_fx)
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _title_label(color: Color, shadow_alpha: float) -> Label:
	var l := Label.new()
	l.anchor_left = 0.0
	l.anchor_top = 0.0
	l.anchor_right = 1.0
	l.anchor_bottom = 1.0
	l.offset_left = 0.0
	l.offset_top = 0.0
	l.offset_right = 0.0
	l.offset_bottom = 0.0
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", _font_display)
	l.add_theme_font_size_override("font_size", TITLE_SIZE)
	l.add_theme_color_override("font_color", color)
	if shadow_alpha > 0.001:
		l.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, shadow_alpha))
		l.add_theme_constant_override("shadow_offset_x", 0)
		l.add_theme_constant_override("shadow_offset_y", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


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
	if not _active or not b.visible or b.focus_mode == Control.FOCUS_NONE:
		return
	if b.has_focus():
		return
	b.grab_focus()


func _wire_focus(count: int) -> void:
	var list: Array[Button] = []
	for i in range(mini(count, _buttons.size())):
		var b: Button = _buttons[i]
		if b != null:
			list.append(b)
	var n: int = list.size()
	for j in range(n):
		var b: Button = list[j]
		var prev: Button = list[(j - 1 + n) % n]
		var next: Button = list[(j + 1) % n]
		b.focus_neighbor_top = b.get_path_to(prev)
		b.focus_neighbor_bottom = b.get_path_to(next)
		b.focus_next = b.get_path_to(next)
		b.focus_previous = b.get_path_to(prev)
	for j in range(n, _buttons.size()):
		var hidden: Button = _buttons[j]
		if hidden != null:
			hidden.focus_neighbor_top = NodePath()
			hidden.focus_neighbor_bottom = NodePath()
			hidden.focus_next = NodePath()
			hidden.focus_previous = NodePath()


func _grab_first_visible() -> void:
	if not _active or not visible:
		return
	for i in range(_buttons.size()):
		var b: Button = _buttons[i]
		if b != null and b.visible and b.focus_mode != Control.FOCUS_NONE:
			b.grab_focus()
			return


## black = fundo totalmente preto (tela de morte, "fim de fita corrompido");
## guard_ms = ignora cliques/teclas por esse tempo (mashing do susto não pode
## pular a escolha). A API e o padrão de guarda são os mesmos de antes.
func open(title_text: String, body_text: String, options: Array[String], black := false, guard_ms := 0) -> void:
	_danger = black
	_title.text = title_text
	_title_ghost_a.text = title_text
	_title_ghost_b.text = title_text
	_title_ghost_a.visible = black
	_title_ghost_b.visible = black
	_body.text = body_text
	_body.add_theme_font_size_override("font_size", 30 if black else 24)
	_body.add_theme_constant_override("line_spacing", 5 if black else 2)
	_dim.color = Color(0.004, 0.006, 0.006, 1.0) if black else Color(0.004, 0.006, 0.006, 0.82)
	_fx.danger = black
	_fx.strength = 1.0 if black else 0.85
	_fx.kick(1.0 if black else 0.35)
	_age = 0.0
	_content.modulate.a = 0.0
	_guard_until = Time.get_ticks_msec() + guard_ms
	var visible_count := 0
	for i in range(_buttons.size()):
		var b: Button = _buttons[i]
		var row: HBoxContainer = _rows[i]
		var on: bool = i < options.size()
		row.visible = on
		b.visible = on
		if on:
			b.text = options[i]
			visible_count += 1
	_wire_focus(visible_count)
	visible = true
	_active = true
	_grab_first_visible()
	call_deferred("_grab_first_visible")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _pick(index: int) -> void:
	if not _active:
		return
	if Time.get_ticks_msec() < _guard_until:
		return
	if index < 0 or index >= _buttons.size() or not _buttons[index].visible:
		return
	_active = false
	visible = false
	chosen.emit(index)


func is_active() -> bool:
	return _active


func close() -> void:
	_active = false
	visible = false


func _apply_safe_area() -> void:
	if _content == null:
		return
	var sz := get_viewport().get_visible_rect().size
	var mx := int(sz.x * 0.05)
	var my := int(sz.y * 0.05)
	_content.add_theme_constant_override("margin_left", mx)
	_content.add_theme_constant_override("margin_right", mx)
	_content.add_theme_constant_override("margin_top", my)
	_content.add_theme_constant_override("margin_bottom", my)


func _process(delta: float) -> void:
	if not visible:
		return
	_age += delta
	var k: float = clampf(_age / ENTRY_SECONDS, 0.0, 1.0)
	_content.modulate.a = k
	if _danger and _title_ghost_a != null and _title_ghost_b != null:
		var jit: float = sin(_age * 47.0) * 1.6 + sin(_age * 13.0) * 1.4
		var pulse: float = maxf(0.0, sin(_age * 3.1)) * 1.2
		var dx_a: float = -3.0 - pulse + jit
		var dx_b: float = 3.0 + pulse - jit
		_title_ghost_a.offset_left = dx_a
		_title_ghost_a.offset_right = dx_a
		_title_ghost_b.offset_left = dx_b
		_title_ghost_b.offset_right = dx_b
		_title_ghost_a.modulate.a = 0.72 + 0.28 * sin(_age * 5.0)
		_title_ghost_b.modulate.a = 0.72 + 0.28 * cos(_age * 4.3)


func _input(event: InputEvent) -> void:
	if not visible or not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = (event as InputEventKey).keycode
		var idx: int = -1
		if k == KEY_1:
			idx = 0
		elif k == KEY_2:
			idx = 1
		if idx >= 0:
			get_viewport().set_input_as_handled()
			_pick(idx)


class TapeFx extends Control:
	## Grão, scanlines, tracking (só quando danger) e vinheta.
	## Texturas geradas uma única vez em _ready(); nada é criado por frame.

	var danger := false
	var strength := 0.85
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
