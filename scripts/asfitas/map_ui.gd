class_name AsFitasMap
extends CanvasLayer
## Planta de papel do arquivo. Sem minimapa, sem ícone do inimigo.

signal closed

const MAP_TEXTURE := "res://assets/textures/map_board.png"

var _active := false
var _current := ""
var _visited: Array[String] = []
var _objective := ""
var _root: Control
var _drawing: Control
var _hint: Label


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	_drawing = MapPaper.new()
	_drawing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_drawing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drawing.set("map_view", self)
	_root.add_child(_drawing)

	var hint_margin := MarginContainer.new()
	hint_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hint_margin.add_theme_constant_override("margin_left", 24)
	hint_margin.add_theme_constant_override("margin_right", 24)
	hint_margin.add_theme_constant_override("margin_bottom", 46)
	hint_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(hint_margin)

	_hint = Label.new()
	_hint.text = "[M]  FECHAR   ·   A PLANTA NÃO MOSTRA O QUE SE MOVE"
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_hint.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color(0.78, 0.72, 0.55))
	hint_margin.add_child(_hint)


func open(location: String, visited: Array[String], objective := "") -> void:
	_current = location
	_visited = visited.duplicate()
	_objective = objective
	visible = true
	_active = true
	_drawing.queue_redraw()
	Audio.play_sfx("map_paper", -12.0)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_ESCAPE or k == KEY_M:
			close()
			get_viewport().set_input_as_handled()


class MapPaper extends Control:
	var map_view: AsFitasMap
	var _texture: Texture2D

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if ResourceLoader.exists("res://assets/textures/map_board.png"):
			_texture = load("res://assets/textures/map_board.png") as Texture2D

	func _draw() -> void:
		var r := get_rect()
		var page := Rect2(Vector2(48, 26), r.size - Vector2(96, 82))
		draw_rect(page, Color(0.73, 0.67, 0.51))
		draw_rect(page, Color(0.28, 0.22, 0.13), false, 2.0)
		if _texture == null:
			draw_string(UiFonts.mono(), page.position + Vector2(24, 40),
				"PLANTA INDISPONÍVEL", HORIZONTAL_ALIGNMENT_LEFT, -1, 18,
				Color(0.14, 0.12, 0.08))
			return
		var area := Rect2(page.position + Vector2(16, 16), page.size - Vector2(32, 32))
		var scl := minf(area.size.x / _texture.get_width(), area.size.y / _texture.get_height())
		var size := Vector2(_texture.get_width(), _texture.get_height()) * scl
		var pos := area.position + (area.size - size) * 0.5
		draw_rect(Rect2(pos - Vector2(5, 5), size + Vector2(10, 10)), Color(0.16, 0.12, 0.07, 0.45))
		draw_texture_rect(_texture, Rect2(pos, size), false)
