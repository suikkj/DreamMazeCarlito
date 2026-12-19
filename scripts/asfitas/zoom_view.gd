class_name AsFitasZoom
extends CanvasLayer
## Zoom de documento ilustrado (designs de papel, partitura): só a imagem,
## grande e nítida, sem caixa de texto por cima. U5: ganhou a moldura OSD de
## "papel filmado" (doc v3 §4.5) — `❚❚ PAUSA 0:mm:ss`, `FITA 01`, data âmbar e
## 4 colchetes de foco nos cantos da folha — em faixas finas nas bordas da
## tela, nunca sobre o papel. Fecha com E / ESC / Enter / clique.

signal closed

var _active := false
var _root: Control
var _margin: MarginContainer
var _image: TextureRect
var _title: Label
var _meta: Label
var _hint: Label
var _osd: Dictionary = {}
var _tex_cache := {}


func _ready() -> void:
	layer = 132
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_apply_margins)
	if not Game.settings_changed.is_connected(_apply_margins):
		Game.settings_changed.connect(_apply_margins)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.90)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_margin)
	_apply_margins()
	var margin := _margin

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(col)

	_title = FoundFootageUI.osd_label("", 20, FoundFootageUI.OSD_WHITE)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_title)

	_meta = Label.new()
	_meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_meta.add_theme_font_override("font", FoundFootageUI.font_osd())
	_meta.add_theme_font_size_override("font_size", 16)
	_meta.add_theme_color_override("font_color", FoundFootageUI.DATE_AMBER)
	_meta.add_theme_color_override("font_shadow_color", FoundFootageUI.OSD_SHADOW)
	_meta.add_theme_constant_override("shadow_offset_x", 1)
	_meta.add_theme_constant_override("shadow_offset_y", 1)
	col.add_child(_meta)

	var img_holder := Control.new()
	img_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	img_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	img_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(img_holder)

	_image = TextureRect.new()
	_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img_holder.add_child(_image)

	# Moldura OSD "papel filmado" por cima (bordas da tela + colchetes na folha).
	_osd = FoundFootageUI.doc_frame(_root, {
		"fit_tex": _image,
		"trecho": "FITA 01",
		"hint": "[E] / [ESC] FECHAR",
	})
	_hint = _osd["hint"]

	_root.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			close())



func _apply_margins() -> void:
	if _margin == null:
		return
	var os := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	_margin.add_theme_constant_override("margin_left", int(110.0 * os))
	_margin.add_theme_constant_override("margin_right", int(110.0 * os))
	_margin.add_theme_constant_override("margin_top", int(30.0 * os))
	_margin.add_theme_constant_override("margin_bottom", int(26.0 * os))


func open(texture_path: String, title := "", meta := "") -> void:
	if not _tex_cache.has(texture_path) and ResourceLoader.exists(texture_path):
		_tex_cache[texture_path] = load(texture_path)
	_image.texture = _tex_cache.get(texture_path, null)
	_title.text = title.to_upper()
	_meta.text = meta
	if _osd.has("pause"):
		var t := Game.playtime_text()
		(_osd["pause"] as Label).text = "❚❚ PAUSA  " + (("0:" + t) if t.length() <= 5 else t)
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
