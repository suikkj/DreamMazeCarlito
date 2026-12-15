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
var _layer_label: Label
var _layer_floor := -2
var objective_floor := -99
var _player_floor := 0
var _player_pos := Vector3.ZERO
var _player_yaw := 0.0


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

	_layer_label = Label.new()
	_layer_label.z_index = 10
	_layer_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_layer_label.position = Vector2(-360, 18)
	_layer_label.size = Vector2(720, 30)
	_layer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_layer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer_label.add_theme_font_override("font", UiFonts.mono())
	_layer_label.add_theme_font_size_override("font_size", 15)
	_layer_label.add_theme_color_override("font_color", Color(0.96, 0.84, 0.52))
	_layer_label.visible = false
	_root.add_child(_layer_label)

	_drawing = MapPaper.new()
	_drawing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_drawing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drawing.set("map_view", self)
	_root.add_child(_drawing)

	var hint_margin := MarginContainer.new()
	hint_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hint_margin.add_theme_constant_override("margin_left", 24)
	hint_margin.add_theme_constant_override("margin_right", 24)
	hint_margin.add_theme_constant_override("margin_bottom", 60)
	hint_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(hint_margin)

	_hint = Label.new()
	_hint.text = "[TAB] FECHAR   ·   ← → ANDAR"
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_hint.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 16)
	_hint.add_theme_color_override("font_color", Color(0.95, 0.88, 0.66))
	hint_margin.add_child(_hint)


func open(location: String, visited: Array[String], objective := "") -> void:
	_current = location
	_visited = visited.duplicate()
	_objective = objective
	var p := get_tree().get_first_node_in_group("player") as Node3D
	var mapped := Game.floor_for_location(location)
	_player_floor = Game.current_floor()   # no labirinto do andar N vale N
	_player_pos = p.global_position if p != null and location == "labirinto" else Vector3.ZERO
	_player_yaw = p.rotation.y if p != null and location == "labirinto" else 0.0
	_layer_floor = _player_floor
	var obj_room := Game.current_story_room()
	objective_floor = Game.floor_for_location(obj_room) if obj_room != "" else -99
	_update_layer_label()
	_set_drawing_pose()
	visible = true
	_active = true
	_drawing.queue_redraw()
	Audio.play_sfx("map_paper", -12.0)


func rooms_for(floor_num: int) -> Array:
	return Game.rooms_for(floor_num)


## Andares que têm sala (camadas do mapa), do topo para a base.
func floors_list() -> Array:
	var out: Array = []
	for i in range(Game.FLOOR_ORDER.size() - 1, -1, -1):
		var f := int(Game.FLOOR_ORDER[i])
		if Game.location_for_floor(f) != "":
			out.append(f)
	return out


func _set_drawing_pose() -> void:
	_drawing.set("layer_floor", _layer_floor)
	_drawing.set("player_floor", _player_floor)
	_drawing.set("player_pos", _player_pos)
	_drawing.set("player_yaw", _player_yaw)
	_drawing.queue_redraw()


func _update_layer_label() -> void:
	var rooms: Array = rooms_for(_layer_floor)
	var room_text := "LABIRINTO" if _layer_floor == -2 else ("SEM SALAS MAPEADAS" if rooms.is_empty() else ", ".join(rooms))
	_layer_label.text = "ANDAR %s  ·  %s" % [Game.floor_label(_layer_floor), room_text]


func cycle_layer(step: int) -> void:
	var idx: int = Game.FLOOR_ORDER.find(_layer_floor)
	if idx < 0:
		idx = Game.FLOOR_ORDER.find(_player_floor)
	idx = (idx + step + Game.FLOOR_ORDER.size()) % Game.FLOOR_ORDER.size()
	_layer_floor = Game.FLOOR_ORDER[idx]
	_update_layer_label()
	_set_drawing_pose()


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	closed.emit()


func is_active() -> bool:
	return _active


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_LEFT or k == KEY_RIGHT or k == KEY_BRACKETLEFT or k == KEY_BRACKETRIGHT:
			cycle_layer(1 if (k == KEY_RIGHT or k == KEY_BRACKETRIGHT) else -1)
			get_viewport().set_input_as_handled()
			return
		# TAB é do AsFitasMain (dono do toggle); fechar aqui também
		# consumia o mesmo evento e podia reabrir no frame seguinte.
		if k == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()


class MapPaper extends Control:
	var map_view: AsFitasMap
	var _texture: Texture2D
	var layer_floor := -2
	var player_floor := 0
	var player_pos := Vector3.ZERO
	var player_yaw := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if ResourceLoader.exists("res://assets/textures/map_board.png"):
			_texture = load("res://assets/textures/map_board.png") as Texture2D

	func _process(_delta: float) -> void:
		if map_view != null and map_view.visible:
			queue_redraw()

	func _draw() -> void:
		var r := get_rect()
		var page := Rect2(Vector2(48, 26), r.size - Vector2(96, 82))
		draw_rect(page, Color(0.73, 0.67, 0.51))
		draw_rect(page, Color(0.28, 0.22, 0.13), false, 2.0)
		var font := UiFonts.mono()
		var ink := Color(0.14, 0.12, 0.08)
		var red := Color(0.45, 0.12, 0.06)
		# ---- índice de andares (uma camada por andar: a sala daquele andar)
		var list_w := 250.0
		draw_line(page.position + Vector2(list_w, 14), page.position + Vector2(list_w, page.size.y - 14), ink, 1.0)
		draw_string(font, page.position + Vector2(16, 32), "ANDARES", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink)
		var floors: Array = map_view.floors_list() if map_view != null else []
		var obj_floor: int = int(map_view.objective_floor) if map_view != null else -99
		var fy := 58.0
		for f in floors:
			var fl := int(f)
			var locf := Game.location_for_floor(fl)
			var nmf := str(Game.ROOM_NAMES.get(locf, locf.to_upper()))
			if fl == layer_floor:
				draw_rect(Rect2(page.position + Vector2(8, fy - 15), Vector2(list_w - 16, 22)), Color(0.55, 0.47, 0.30, 0.6))
			var is_obj := fl == obj_floor
			var txt := "%s  %s%s" % [Game.floor_label(fl), nmf, "  ◆" if is_obj else ""]
			draw_string(font, page.position + Vector2(16, fy), txt, HORIZONTAL_ALIGNMENT_LEFT, list_w - 26, 13, red if is_obj else ink)
			fy += 23.0
		draw_string(font, page.position + Vector2(16, page.size.y - 18), "◆ OBJETIVO · ← → TROCAR ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, red)
		# ---- área do desenho da camada escolhida
		var area := Rect2(page.position + Vector2(list_w + 18, 14), page.size - Vector2(list_w + 34, 30))
		if layer_floor == -2:
			_draw_labyrinth(font, area, ink)
			return
		_draw_room(font, area, ink, red)

	func _draw_labyrinth(font: Font, area: Rect2, ink: Color) -> void:
		if _texture == null:
			draw_string(font, area.position + Vector2(24, 40), "PLANTA INDISPONÍVEL", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ink)
			return
		var scl := minf(area.size.x / _texture.get_width(), area.size.y / _texture.get_height())
		var size := Vector2(_texture.get_width(), _texture.get_height()) * scl
		var pos := area.position + (area.size - size) * 0.5
		draw_rect(Rect2(pos - Vector2(5, 5), size + Vector2(10, 10)), Color(0.16, 12.0 / 100.0, 7.0 / 100.0, 0.45))
		draw_texture_rect(_texture, Rect2(pos, size), false)
		# A numeração vem de Game.floor_for_location — mesma fonte do elevador/HUD.
		var renumber := [
			[Vector2(467, 927), Game.floor_for_location("capela")],
			[Vector2(1187, 591), Game.floor_for_location("arquivo")],
			[Vector2(1187, 351), Game.floor_for_location("enfermaria")],
		]
		for item in renumber:
			var p: Vector2 = item[0]
			var center: Vector2 = pos + (p / Vector2(2048.0, 1256.0)) * size
			var rr: float = 19.0 * scl
			var fs: int = int(max(10.0, 28.0 * scl))
			draw_circle(center, rr, Color(0.73, 0.67, 0.51))
			draw_arc(center, rr, 0.0, TAU, 32, Color(0.45, 0.12, 0.06), maxf(1.5, 2.0 * scl))
			draw_string(font, center + Vector2(-rr, fs * 0.36), str(item[1]),
				HORIZONTAL_ALIGNMENT_CENTER, rr * 2.0, fs, Color(0.45, 0.12, 0.06))
		# O PNG tem "NÍVEL -3" queimado; substituir o cabeçalho pelo andar real.
		var header := Rect2(pos, Vector2(size.x, size.y * 0.075))
		draw_rect(header, Color(0.73, 0.67, 0.51))
		draw_string(font, pos + Vector2(24, size.y * 0.052),
			"PLANTA DO LABIRINTO  ·  NÍVEL %d" % layer_floor,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 22, ink)
		if player_floor == layer_floor and player_pos != Vector3.ZERO:
			var px := Vector2(392.0 + (player_pos.x - 8.0) * 24.0,
				492.0 + (player_pos.z - 13.0) * 24.0)
			var mp := pos + (px / Vector2(2048.0, 1256.0)) * size
			var dir := Vector2(-sin(player_yaw), -cos(player_yaw))
			draw_circle(mp, 8.0, Color(0.10, 0.72, 0.82))
			draw_arc(mp, 12.0, 0.0, TAU, 24, Color(0.92, 0.98, 1.0), 2.0)
			draw_line(mp, mp + dir * 20.0, Color(0.92, 0.98, 1.0), 2.0)
			draw_string(font, mp + Vector2(15, -10), "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.92, 0.98, 1.0))

	## Planta do labirinto procedural do andar (camada N): paredes, elevador,
	## porta da sala e a posição do jogador quando ele está nesse labirinto.
	func _draw_maze_plan(font: Font, area: Rect2, ink: Color, red: Color, spec: Dictionary) -> void:
		# o título "ANDAR N · SALA" já foi desenhado por _draw_room
		var roomd := str(spec.get("room", ""))
		var roomn := str(Game.ROOM_NAMES.get(roomd, roomd.to_upper()))
		var walls: Array = spec.get("walls", [])
		var elev: Array = spec.get("elevator", [])
		var door: Array = spec.get("door", [])
		var minx := INF
		var maxx := -INF
		var minz := INF
		var maxz := -INF
		for wl in walls:
			var a: Array = wl
			var wx := float(a[0])
			var wz := float(a[1])
			minx = minf(minx, wx - float(a[2]) * 0.5)
			maxx = maxf(maxx, wx + float(a[2]) * 0.5)
			minz = minf(minz, wz - float(a[3]) * 0.5)
			maxz = maxf(maxz, wz + float(a[3]) * 0.5)
		if not is_finite(minx) or not is_finite(maxx):
			draw_string(font, area.position + Vector2(4, 80), "PLANTA VAZIA", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink)
			return
		var box_area := Rect2(area.position + Vector2(26, 52), area.size - Vector2(52, 52 + 26))
		var span := Vector2(maxf(maxx - minx, 0.1), maxf(maxz - minz, 0.1))
		var scl := minf(box_area.size.x / span.x, box_area.size.y / span.y)
		var size := span * scl
		var origin := box_area.position + (box_area.size - size) * 0.5
		draw_rect(Rect2(origin, size), Color(0.66, 0.60, 0.45, 0.8), true)
		draw_rect(Rect2(origin, size), ink, false, 2.0)
		for wl in walls:
			var a: Array = wl
			var wx := float(a[0])
			var wz := float(a[1])
			var sw := maxf(float(a[2]) * scl, 2.0)
			var sd := maxf(float(a[3]) * scl, 2.0)
			var p0 := origin + Vector2((wx - minx) * scl - sw * 0.5, (wz - minz) * scl - sd * 0.5)
			draw_rect(Rect2(p0, Vector2(sw, sd)), ink, true)
		if elev.size() >= 2:
			var ep := origin + Vector2((float(elev[0]) - minx) * scl, (float(elev[1]) - minz) * scl)
			var er := Rect2(ep - Vector2(0.9 * scl, 0.45 * scl), Vector2(1.8 * scl, 0.9 * scl))
			draw_rect(er, Color(0.82, 0.77, 0.60), true)
			draw_rect(er, red, false, 2.0)
			draw_string(font, er.position + Vector2(4, er.size.y - 3), "ELEVADOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, red)
		if door.size() >= 2:
			var dp := origin + Vector2((float(door[0]) - minx) * scl, (float(door[1]) - minz) * scl)
			draw_circle(dp, 6.0, red)
			draw_string(font, dp + Vector2(10, -8), "PORTA · " + roomn, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, red)
		if player_floor == layer_floor and player_pos != Vector3.ZERO:
			var pp := origin + Vector2((player_pos.x - minx) * scl, (player_pos.z - minz) * scl)
			draw_circle(pp, 7.0, Color(0.92, 0.98, 1.0))
			draw_circle(pp, 3.0, ink)
			draw_string(font, pp + Vector2(11, -10), "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.92, 0.98, 1.0))
		draw_string(font, Vector2(area.position.x + 4, area.position.y + area.size.y - 8),
			"PLANTA DO LABIRINTO · SEM ESCALA", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)
		if player_floor == layer_floor:
			draw_string(font, Vector2(area.position.x + area.size.x - 215, area.position.y + area.size.y - 8),
				"VOCÊ ESTÁ NESTE ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, red)


	func _draw_room(font: Font, area: Rect2, ink: Color, red: Color) -> void:
		var loc := Game.location_for_floor(layer_floor)
		var rooms: Array = map_view.rooms_for(layer_floor) if map_view != null else []
		var nm: String = str(rooms[0]) if not rooms.is_empty() else "SEM SALA MAPEADA"
		draw_string(font, area.position + Vector2(4, 26),
			"ANDAR %s  ·  %s" % [Game.floor_label(layer_floor), nm], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, ink)
		draw_line(area.position + Vector2(4, 38), area.position + Vector2(area.size.x - 4, 38), ink, 1.0)
		var mdata: Variant = Game.room_plans.get("labirinto_%d" % layer_floor, null)
		if mdata is Dictionary:
			_draw_maze_plan(font, area, ink, red, mdata)
			return
		var data: Variant = Game.room_plans.get(loc, null)
		if not data is Dictionary:
			draw_string(font, area.position + Vector2(4, 80),
				"PLANTA NÃO MAPEADA — VISITE ESTE ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink)
			if player_floor == layer_floor:
				draw_string(font, area.position + Vector2(4, area.size.y - 12), "VOCÊ ESTÁ NESTE ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, red)
			return
		var spec: Dictionary = data
		var walls: Array = spec.get("walls", [])
		var elev: Array = spec.get("elevator", [])
		var minx := INF
		var maxx := -INF
		var minz := INF
		var maxz := -INF
		for wl in walls:
			var a: Array = wl
			var wx := float(a[0])
			var wz := float(a[1])
			minx = minf(minx, wx - float(a[2]) * 0.5)
			maxx = maxf(maxx, wx + float(a[2]) * 0.5)
			minz = minf(minz, wz - float(a[3]) * 0.5)
			maxz = maxf(maxz, wz + float(a[3]) * 0.5)
		if elev.size() >= 2:
			minx = minf(minx, float(elev[0]) - 1.1)
			maxx = maxf(maxx, float(elev[0]) + 1.1)
			minz = minf(minz, float(elev[1]) - 0.6)
			maxz = maxf(maxz, float(elev[1]) + 1.1)
		if not is_finite(minx) or not is_finite(maxx):
			draw_string(font, area.position + Vector2(4, 80), "PLANTA VAZIA", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink)
			return
		var box_area := Rect2(area.position + Vector2(26, 52), area.size - Vector2(52, 52 + 26))
		var span := Vector2(maxf(maxx - minx, 0.1), maxf(maxz - minz, 0.1))
		var scl := minf(box_area.size.x / span.x, box_area.size.y / span.y)
		var size := span * scl
		var origin := box_area.position + (box_area.size - size) * 0.5
		draw_rect(Rect2(origin, size), Color(0.66, 0.60, 0.45, 0.8), true)
		draw_rect(Rect2(origin, size), ink, false, 2.0)
		for wl in walls:
			var a: Array = wl
			var wx := float(a[0])
			var wz := float(a[1])
			var sw := maxf(float(a[2]) * scl, 3.0)
			var sd := maxf(float(a[3]) * scl, 3.0)
			var p0 := origin + Vector2((wx - minx) * scl - sw * 0.5, (wz - minz) * scl - sd * 0.5)
			draw_rect(Rect2(p0, Vector2(sw, sd)), ink, true)
		if elev.size() >= 2:
			var ep := origin + Vector2((float(elev[0]) - minx) * scl, (float(elev[1]) - minz) * scl)
			var er := Rect2(ep - Vector2(0.9 * scl, 0.45 * scl), Vector2(1.8 * scl, 0.9 * scl))
			draw_rect(er, Color(0.82, 0.77, 0.60), true)
			draw_rect(er, red, false, 2.0)
			draw_string(font, er.position + Vector2(4, er.size.y - 3), "ELEVADOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, red)
		draw_string(font, area.position + Vector2(4, area.position.y + area.size.y - 8),
			"PLANTA DO ANDAR · SEM ESCALA", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)
		if player_floor == layer_floor:
			draw_string(font, Vector2(area.position.x + area.size.x - 215, area.position.y + area.size.y - 8),
				"VOCÊ ESTÁ NESTE ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, red)
