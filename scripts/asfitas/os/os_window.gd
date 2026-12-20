extends PanelContainer
## Janela do KALI-OS: barra de título (ícone, título, –, □, ×), arrastar,
## maximizar por duplo clique, foco visível e sombra. O conteúdo do aplicativo
## entra em `content`.

signal focus_requested(win: Control)
signal close_requested(win: Control)
signal minimize_requested(win: Control)

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")
const OsIcon := preload("res://scripts/asfitas/os/os_icon.gd")

var app_id := ""
var content: VBoxContainer
var active := false
var maximized := false
var top_limit := 36.0

var _tb: PanelContainer
var btn_min: Button
var btn_max: Button
var btn_close: Button
var _title: Label
var _max_icon: Control
var _dragging := false
var _drag_off := Vector2.ZERO
var _restore := Rect2()


func setup(id: String, title_text: String, win_size: Vector2, icon_kind: String) -> void:
	app_id = id
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(420, 240)
	size = win_size
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	add_child(vb)
	_tb = PanelContainer.new()
	_tb.custom_minimum_size.y = 38.0
	_tb.mouse_filter = Control.MOUSE_FILTER_STOP
	vb.add_child(_tb)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tb.add_child(hb)
	var ic := OsIcon.new()
	ic.call("setup", icon_kind, 20.0)
	hb.add_child(ic)
	_title = OsTheme.label(title_text, 14, OsTheme.INK)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hb.add_child(_title)
	for k in ["min", "max", "close"]:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(34, 26)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var hover := Color(1, 1, 1, 0.10) if k != "close" else Color(OsTheme.BLOOD.r, OsTheme.BLOOD.g, OsTheme.BLOOD.b, 0.9)
		b.add_theme_stylebox_override("normal", OsTheme.box(OsTheme.CLEAR, OsTheme.CLEAR, 0, 3))
		b.add_theme_stylebox_override("hover", OsTheme.box(hover, OsTheme.CLEAR, 0, 3))
		b.add_theme_stylebox_override("pressed", OsTheme.box(hover, OsTheme.CLEAR, 0, 3))
		var g := OsIcon.new()
		g.call("setup", k, 22.0)
		g.position = Vector2(6, 2)
		g.tint = Color(0.86, 0.84, 0.78, 0.85)
		b.add_child(g)
		hb.add_child(b)
		match k:
			"min":
				btn_min = b
				b.pressed.connect(func() -> void: minimize_requested.emit(self))
			"max":
				btn_max = b
				_max_icon = g
				b.pressed.connect(toggle_maximize)
			_:
				btn_close = b
				b.pressed.connect(func() -> void: close_requested.emit(self))
	content = VBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 0)
	vb.add_child(content)
	_tb.gui_input.connect(_on_tb_input)
	set_process_input(false)
	set_active(false)


func title_bar() -> Control:
	return _tb


func set_title(text: String) -> void:
	if _title != null:
		_title.text = text


func get_title() -> String:
	return _title.text if _title != null else ""


func set_active(on: bool) -> void:
	active = on
	var tbs := OsTheme.box(OsTheme.TB_ON if on else OsTheme.TB_OFF, Color(0, 0, 0, 0.6), 0, 5)
	tbs.border_width_bottom = 1
	tbs.corner_radius_bottom_left = 0
	tbs.corner_radius_bottom_right = 0
	tbs.content_margin_left = 12.0
	tbs.content_margin_right = 8.0
	tbs.content_margin_top = 4.0
	tbs.content_margin_bottom = 4.0
	_tb.add_theme_stylebox_override("panel", tbs)
	_title.add_theme_color_override("font_color", OsTheme.INK if on else OsTheme.DIM)
	var line := Color(OsTheme.INK.r, OsTheme.INK.g, OsTheme.INK.b, 0.26 if on else 0.12)
	add_theme_stylebox_override("panel", OsTheme.box(OsTheme.WIN_BG, line, 1, 6, 34 if on else 16))


func toggle_maximize() -> void:
	if maximized:
		position = _restore.position
		size = _restore.size
		maximized = false
	else:
		_restore = Rect2(position, size)
		var vp := get_viewport_rect().size
		position = Vector2(0.0, top_limit)
		size = Vector2(vp.x, vp.y - top_limit)
		maximized = true
	if _max_icon != null:
		_max_icon.call("set_kind", "restore_win" if maximized else "max")


func _on_tb_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT or not mb.pressed:
			return
		focus_requested.emit(self)
		if mb.double_click:
			toggle_maximize()
			return
		if not maximized:
			_dragging = true
			_drag_off = mb.global_position - global_position
			set_process_input(true)


## Arrastar por eventos (e não por polling): funciona igual com mouse real e com
## eventos sintéticos do QA.
func _input(ev: InputEvent) -> void:
	if not _dragging:
		return
	if ev is InputEventMouseMotion:
		_move_to((ev as InputEventMouseMotion).global_position)
	elif ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			_dragging = false
			set_process_input(false)


func _move_to(mouse: Vector2) -> void:
	var vp := get_viewport_rect().size
	var p := mouse - _drag_off
	p.x = clampf(p.x, -size.x + 140.0, vp.x - 140.0)
	p.y = clampf(p.y, top_limit, vp.y - 40.0)
	position = p
