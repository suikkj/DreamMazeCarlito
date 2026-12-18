class_name AsFitasZoom
extends CanvasLayer
## Zoom de um documento ilustrado (ex.: a partitura): só a imagem, grande e
## de perto, sem caixa de texto por cima. Fecha com E / ESC / Enter / clique.

signal closed

var _active := false
var _root: Control
var _image: TextureRect
var _title: Label
var _meta: Label
var _hint: Label
var _tex_cache := {}


func _ready() -> void:
	layer = 132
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
	dim.color = Color(0.0, 0.0, 0.0, 0.84)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 110)
	margin.add_theme_constant_override("margin_right", 110)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 26)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(col)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.add_theme_font_override("font", UiFonts.mono())
	_title.add_theme_font_size_override("font_size", 18)
	_title.add_theme_color_override("font_color", Color(0.92, 0.88, 0.72))
	col.add_child(_title)

	_meta = Label.new()
	_meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_meta.add_theme_font_override("font", UiFonts.mono())
	_meta.add_theme_font_size_override("font_size", 14)
	_meta.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	col.add_child(_meta)

	_image = TextureRect.new()
	_image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_image.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_image)

	_hint = Label.new()
	_hint.text = "[E]  /  [ESC]  FECHAR"
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color(0.86, 0.82, 0.69))
	col.add_child(_hint)

	_root.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			close())


func open(texture_path: String, title := "", meta := "") -> void:
	if not _tex_cache.has(texture_path) and ResourceLoader.exists(texture_path):
		_tex_cache[texture_path] = load(texture_path)
	_image.texture = _tex_cache.get(texture_path, null)
	_title.text = title.to_upper()
	_meta.text = meta
	visible = true
	_active = true
	Audio.play_sfx("paper", -10.0)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	closed.emit()
	Audio.play_sfx("paper", -14.0)


func is_active() -> bool:
	return _active


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_ESCAPE or k == KEY_E or k == KEY_ENTER or k == KEY_SPACE:
			close()
			get_viewport().set_input_as_handled()
