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
	_player_floor = mapped if mapped != -99 else Game.current_floor()
	_player_pos = p.global_position if p != null and location == "labirinto" else Vector3.ZERO
	_player_yaw = p.rotation.y if p != null and location == "labirinto" else 0.0
	_layer_floor = _player_floor
	_update_layer_label()
	_set_drawing_pose()
	visible = true
	_active = true
	_drawing.queue_redraw()
	Audio.play_sfx("map_paper", -12.0)


func rooms_for(floor_num: int) -> Array:
	return Game.rooms_for(floor_num)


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
		if _texture == null:
			draw_string(font, page.position + Vector2(24, 40),
				"PLANTA INDISPONÍVEL", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ink)
			return
		var rooms: Array = map_view.rooms_for(layer_floor) if map_view != null else []
		if layer_floor != -2:
			var room_name: String = str(rooms[0]) if not rooms.is_empty() else "SEM SALA MAPEADA"
			draw_string(font, page.position + Vector2(24, 42),
				"ANDAR %d  ·  %s" % [layer_floor, room_name], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, ink)
			draw_line(page.position + Vector2(24, 56), page.position + Vector2(page.size.x - 24, 56), ink, 1.0)
			if rooms.is_empty():
				draw_string(font, page.position + Vector2(24, 92),
					"SEM PLANTA MAPEADA NESTE ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ink)
				return
			var plan := Rect2(page.position + Vector2(80, 110), page.size - Vector2(160, 210))
			draw_rect(plan, Color(0.66, 0.60, 0.45, 0.55), true)
			draw_rect(plan, ink, false, 3.0)
			var door_w := 64.0
			var door_rect := Rect2(
				Vector2(plan.position.x + plan.size.x * 0.5 - door_w * 0.5,
					plan.position.y + plan.size.y - 4.0),
				Vector2(door_w, 8.0))
			draw_rect(door_rect, Color(0.73, 0.67, 0.51), true)
			draw_string(font, page.position + Vector2(24, page.size.y - 20),
				"PLANTA ESQUEMÁTICA · SEM ESCALA", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ink)
			draw_string(font, Vector2(plan.position.x + plan.size.x * 0.5 - 26, plan.position.y + plan.size.y - 16),
				"PORTA", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)
			draw_string(font, Vector2(plan.position.x + plan.size.x * 0.5 - 34, plan.position.y + plan.size.y + 26),
				"ENTRADA", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.45, 0.12, 0.06))
			if player_floor == layer_floor:
				draw_string(font, page.position + Vector2(24, page.size.y - 42),
					"VOCÊ ESTÁ NESTE ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.45, 0.12, 0.06))
			return
		var area := Rect2(page.position + Vector2(16, 16), page.size - Vector2(32, 32))
		var scl := minf(area.size.x / _texture.get_width(), area.size.y / _texture.get_height())
		var size := Vector2(_texture.get_width(), _texture.get_height()) * scl
		var pos := area.position + (area.size - size) * 0.5
		draw_rect(Rect2(pos - Vector2(5, 5), size + Vector2(10, 10)), Color(0.16, 0.12, 0.07, 0.45))
		draw_texture_rect(_texture, Rect2(pos, size), false)
		# A numeração é derivada de Game.floor_for_location — a mesma fonte do
		# elevador e do HUD — em vez de repetir 3/4/5 no desenho.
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
		# Portas móveis: desenha o slot ativo de cada sala por cima da planta.
		# A calibração é a mesma do marcador do jogador (24 px/m).
		if map_view != null:
			for room_item in Game.layout_data().get("rooms", []):
				if not room_item is Dictionary:
					continue
				var room_spec: Dictionary = room_item
				var rid := str(room_spec.get("id", ""))
				var slot := Game.door_slot(rid)
				if slot == Vector2.ZERO:
					continue
				var dpx := Vector2(392.0 + (slot.x - 8.0) * 24.0, 492.0 + (slot.y - 13.0) * 24.0)
				var dmp := pos + (dpx / Vector2(2048.0, 1256.0)) * size
				var dot := maxf(4.0, 6.0 * scl)
				# Se a porta saiu do slot pintado no PNG, cobre o desenho antigo
				# com a cor do papel antes de marcar o slot ativo.
				var slots_room: Array = Game.door_slots(rid)
				var def_idx: int = Game.door_default_index(rid)
				if def_idx >= 0 and def_idx < slots_room.size() and (slots_room[def_idx] as Vector2) != slot:
					var old_slot: Vector2 = slots_room[def_idx]
					var opx := Vector2(392.0 + (old_slot.x - 8.0) * 24.0, 492.0 + (old_slot.y - 13.0) * 24.0)
					var omp := pos + (opx / Vector2(2048.0, 1256.0)) * size
					draw_circle(omp, dot * 1.9, Color(0.73, 0.67, 0.51))
				draw_circle(dmp, dot, Color(0.62, 0.08, 0.05))
				draw_arc(dmp, dot + 2.0, 0.0, TAU, 18, Color(0.30, 0.04, 0.03), maxf(1.0, 1.5 * scl))
				var tag := str(room_spec.get("name", rid)).substr(0, 3)
				draw_string(font, dmp + Vector2(dot + 3.0, 4.0), tag,
					HORIZONTAL_ALIGNMENT_LEFT, -1, int(max(9.0, 11.0 * scl)), Color(0.32, 0.05, 0.03))
		# O PNG tem "NÍVEL -3" queimado; substituir o cabeçalho pela
		# camada realmente selecionada, sem editar o asset original.
		var header := Rect2(pos, Vector2(size.x, size.y * 0.075))
		draw_rect(header, Color(0.73, 0.67, 0.51))
		draw_string(font, pos + Vector2(24, size.y * 0.052),
			"PLANTA DO LABIRINTO  ·  NÍVEL %d" % layer_floor,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 22, ink)
		if player_floor == layer_floor and player_pos != Vector3.ZERO:
			# Calibração pelas portas vermelhas da textura 2048×1256:
			# (8,13)→(392,492); escala 24 px/m em x e z.
			var px := Vector2(392.0 + (player_pos.x - 8.0) * 24.0,
				492.0 + (player_pos.z - 13.0) * 24.0)
			var mp := pos + (px / Vector2(2048.0, 1256.0)) * size
			var dir := Vector2(-sin(player_yaw), -cos(player_yaw))
			draw_circle(mp, 8.0, Color(0.10, 0.72, 0.82))
			draw_arc(mp, 12.0, 0.0, TAU, 24, Color(0.92, 0.98, 1.0), 2.0)
			draw_line(mp, mp + dir * 20.0, Color(0.92, 0.98, 1.0), 2.0)
			draw_string(font, mp + Vector2(15, -10), "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.92, 0.98, 1.0))
