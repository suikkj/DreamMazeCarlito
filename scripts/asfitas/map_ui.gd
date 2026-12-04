class_name AsFitasMap
extends CanvasLayer
## Planta de papel do arquivo. Sem minimapa, sem ícone do inimigo.

signal closed

const ROOMS := {
	"corredor": {"name": "CORREDOR DE PEDRA", "rect": Rect2(28, 96, 152, 100)},
	"labirinto": {"name": "LABIRINTO", "rect": Rect2(230, 96, 290, 260)},
	"escritorio": {"name": "ESCRITÓRIO", "rect": Rect2(560, 96, 170, 118)},
	"achados": {"name": "ACHADOS E PERDIDOS", "rect": Rect2(560, 236, 170, 118)},
	"capela": {"name": "CAPELA", "rect": Rect2(560, 376, 170, 118)},
	"arquivo": {"name": "ARQUIVO MORTO", "rect": Rect2(760, 96, 172, 118)},
	"enfermaria": {"name": "ENFERMARIA", "rect": Rect2(760, 236, 172, 118)},
	"maquinas": {"name": "SALA DE MÁQUINAS", "rect": Rect2(760, 376, 172, 118)},
	"quarto": {"name": "QUARTO?", "rect": Rect2(560, 512, 170, 86)},
	"crisalida": {"name": "CRISÁLIDA", "rect": Rect2(760, 512, 172, 86)},
}
const VIRTUAL := Vector2(960, 620)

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

	_hint = Label.new()
	_hint.text = "[M]  FECHAR   ·   A PLANTA NÃO MOSTRA O QUE SE MOVE"
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -46
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 12)
	_hint.add_theme_color_override("font_color", Color(0.78, 0.72, 0.55))
	_root.add_child(_hint)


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

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := get_rect()
		var page := Rect2(Vector2(48, 26), r.size - Vector2(96, 82))
		draw_rect(page, Color(0.80, 0.74, 0.57))
		draw_rect(page, Color(0.34, 0.28, 0.17), false, 2.0)
		for x in [page.position.x + page.size.x * 0.34, page.position.x + page.size.x * 0.67]:
			draw_line(Vector2(x, page.position.y), Vector2(x, page.end.y), Color(0.30, 0.24, 0.14, 0.15), 1.0)
		draw_line(Vector2(page.position.x, page.position.y + page.size.y * 0.5), Vector2(page.end.x, page.position.y + page.size.y * 0.5), Color(0.30, 0.24, 0.14, 0.12), 1.0)
		draw_circle(Vector2(page.end.x - 100, page.position.y + 26), 22, Color(0.34, 0.22, 0.10, 0.09))
		draw_circle(Vector2(page.position.x + 40, page.end.y - 40), 14, Color(0.34, 0.22, 0.10, 0.07))
		draw_string(UiFonts.mono(), page.position + Vector2(24, 34), "PLANTA DO ARQUIVO  ·  SETOR 04  ·  NÍVEL -3", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.14, 0.12, 0.08))

		if map_view == null:
			return
		var margin := Vector2(34, 52)
		var area := page.size - Vector2(68, 100)
		var scl := minf(area.x / AsFitasMap.VIRTUAL.x, area.y / AsFitasMap.VIRTUAL.y)
		var origin := page.position + margin + (area - AsFitasMap.VIRTUAL * scl) * 0.5
		draw_set_transform(origin, 0.0, Vector2(scl, scl))

		var current: String = map_view._current
		var visited: Array = map_view._visited
		var hub: Rect2 = AsFitasMap.ROOMS["labirinto"]["rect"]
		var hub_center := hub.get_center()
		for key: String in ["escritorio", "achados", "capela", "arquivo", "enfermaria", "maquinas", "quarto", "crisalida"]:
			if visited.has(key) or key == current:
				var b: Rect2 = AsFitasMap.ROOMS[key]["rect"]
				var p := Vector2(b.position.x, b.get_center().y)
				draw_line(hub_center, p, Color(0.34, 0.26, 0.14, 0.55), 2.0)
				draw_circle(p, 3.0, Color(0.34, 0.26, 0.14, 0.7))

		for key: String in AsFitasMap.ROOMS.keys():
			var data: Dictionary = AsFitasMap.ROOMS[key]
			var box: Rect2 = data["rect"]
			var seen := visited.has(key) or key == current
			var ink := Color(0.19, 0.16, 0.10, 0.95 if seen else 0.34)
			draw_rect(box, Color(0.57, 0.48, 0.31, 0.22 if seen else 0.05))
			draw_rect(box, ink, false, 2.0 if seen else 1.0)
			var name: String = data["name"]
			draw_string(UiFonts.mono(), box.position + Vector2(10, 24), name, HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 16, 14, ink)
			if not seen:
				draw_string(UiFonts.mono(), box.position + Vector2(10, 44), "SEM REGISTRO", HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 16, 10, Color(0.28, 0.24, 0.16, 0.55))
			if key == current:
				var c := box.get_center()
				var tri := PackedVector2Array([c + Vector2(-11, 10), c + Vector2(11, 10), c + Vector2(0, -12)])
				draw_colored_polygon(tri, Color(0.60, 0.12, 0.08))
				draw_string(UiFonts.mono(), c + Vector2(16, 11), "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.60, 0.12, 0.08))

		var leg := Vector2(28, 590)
		draw_line(leg, leg + Vector2(30, 0), Color(0.30, 0.24, 0.14, 0.7), 2.0)
		draw_string(UiFonts.mono(), leg + Vector2(38, 5), "ROTA DO HUB", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.24, 0.20, 0.12))
		draw_colored_polygon(PackedVector2Array([leg + Vector2(190, 0), leg + Vector2(200, -10), leg + Vector2(210, 0)]), Color(0.60, 0.12, 0.08))
		draw_string(UiFonts.mono(), leg + Vector2(218, 5), "POSIÇÃO ATUAL", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.24, 0.20, 0.12))

		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var foot := page.position + Vector2(24, page.size.y - 20)
		draw_string(UiFonts.mono(), foot, "SETOR 04  ·  NÍVEL -3  ·  ESCALA 1:200", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.24, 0.20, 0.12, 0.8))
		if map_view._objective != "":
			draw_string(UiFonts.mono(), foot + Vector2(page.size.x - 620, 0), "OBJETIVO: " + str(map_view._objective).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, 590, 11, Color(0.24, 0.20, 0.12, 0.8))
