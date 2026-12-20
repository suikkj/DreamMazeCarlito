class_name AsFitasMap
extends CanvasLayer
## Planta de papel do arquivo. Sem minimapa, sem ícone do inimigo.
## F3 (20/12/2026): pinos vetoriais — losango âmbar = destino da missão ativa (só o
## ANDAR, nunca o caminho: decisão D7) e anel azul = onde você está — e texto maior.

const Missions := preload("res://scripts/missions.gd")

signal closed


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
var _osd: Dictionary = {}
var _title_lbl: Label
var _sub_lbl: Label
var _floors_box: VBoxContainer
var _floor_buttons := {}
var _rec: Label
var _hint_keys: HBoxContainer
var _t := 0.0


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
	dim.color = Color(0.012, 0.011, 0.010, 0.92)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	var vig := HorrorUI.vignette(Vector2(0.60, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)
	var side := HorrorUI.side_gradient()
	side.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(side)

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
	# v5: papel à direita, inclinado 1,6° e escurecido (brightness .38 sepia .3)
	_drawing.modulate = Color(0.62, 0.54, 0.42, 1.0)
	_root.add_child(_drawing)

	var hint_margin := MarginContainer.new()
	hint_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hint_margin.add_theme_constant_override("margin_left", 24)
	hint_margin.add_theme_constant_override("margin_right", 24)
	hint_margin.add_theme_constant_override("margin_bottom", 60)
	hint_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(hint_margin)

	_hint = Label.new()
	_hint.text = " "
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_hint.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 16)
	_hint.add_theme_color_override("font_color", Color(0.95, 0.88, 0.66))
	hint_margin.add_child(_hint)

	_hint.visible = false
	_osd = {}

	# coluna esquerda: título do andar (Cinzel 42), sala (mono 15) e a lista de
	# andares em Cormorant 32 (atual em tinta + `—  `, resto 36 %) — mockup 07.
	var lm := MarginContainer.new()
	lm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lm.add_theme_constant_override("margin_left", 96)
	lm.add_theme_constant_override("margin_right", 1400)
	lm.add_theme_constant_override("margin_top", 96)
	lm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(lm)
	var lcol := VBoxContainer.new()
	lcol.add_theme_constant_override("separation", 0)
	lcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lm.add_child(lcol)
	_title_lbl = HorrorUI.title("andar 0", 42)
	_title_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lcol.add_child(_title_lbl)
	var lg1 := Control.new()
	lg1.custom_minimum_size.y = 8
	lg1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lcol.add_child(lg1)
	_sub_lbl = HorrorUI.mono("", 15, HorrorUI.DIM)
	_sub_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lcol.add_child(_sub_lbl)
	var lg2 := Control.new()
	lg2.custom_minimum_size.y = 50
	lg2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lcol.add_child(lg2)
	_floors_box = VBoxContainer.new()
	_floors_box.add_theme_constant_override("separation", 4)
	_floors_box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_floors_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lcol.add_child(_floors_box)
	var fl_rev: Array = floors_list()
	fl_rev.reverse()
	for f in fl_rev:
		var b := Button.new()
		b.text = Game.floor_label(int(f))
		b.focus_mode = Control.FOCUS_NONE
		HorrorUI.style_button(b, 32, false)
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.custom_minimum_size = Vector2(0, 44)
		b.add_theme_color_override("font_color", HorrorUI.DIM)
		b.add_theme_color_override("font_hover_color", HorrorUI.INK)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(_select_floor.bind(int(f)))
		_floors_box.add_child(b)
		_floor_buttons[int(f)] = b

	# dicas no rodapé esquerdo (tecla do mapa fechar · W/S andar)
	var hm := MarginContainer.new()
	hm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hm.add_theme_constant_override("margin_left", 96)
	hm.add_theme_constant_override("margin_bottom", 78)
	hm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(hm)
	var hwrap := HBoxContainer.new()
	hwrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hm.add_child(hwrap)
	_hint_keys = HorrorUI.key_hints([Game.key_label("map", "M"), "fechar", "W / S", "andar"])
	_hint_keys.size_flags_vertical = Control.SIZE_SHRINK_END
	hwrap.add_child(_hint_keys)

	# ● REC no topo direito (62 / 96)
	var tm := MarginContainer.new()
	tm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tm.add_theme_constant_override("margin_right", 96)
	tm.add_theme_constant_override("margin_top", 62)
	tm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tm)
	var tro := HBoxContainer.new()
	tro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tm.add_child(tro)
	var tsp := Control.new()
	tsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tsp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tro.add_child(tsp)
	_rec = HorrorUI.rec("● REC")
	_rec.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tro.add_child(_rec)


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
	objective_floor = Missions.active_floor()
	_update_layer_label()
	_set_drawing_pose()
	call_deferred("_apply_paper_pose")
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
	_refresh_left()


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
		# M (ação "map", lida do InputMap) fecha o mapa aqui também. O evento
		# consumido não chega ao AsFitasMain (dono do toggle), então não reabre.
		if event.is_action_pressed("map"):
			close()
			get_viewport().set_input_as_handled()
			return
		if k == KEY_W or k == KEY_UP:
			cycle_layer(-1)
			get_viewport().set_input_as_handled()
			return
		if k == KEY_S or k == KEY_DOWN:
			cycle_layer(1)
			get_viewport().set_input_as_handled()
			return
		if k == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()


## v5: papel à direita, escalado 0,76 e girado 1,6° (mockup: left 520, top 90,
## height 900, rotate 1.6deg), escurecido por `modulate` em _build.
func _apply_paper_pose() -> void:
	if _drawing == null:
		return
	var vs := get_viewport().get_visible_rect().size
	_drawing.pivot_offset = vs * 0.5
	_drawing.scale = Vector2(0.76, 0.76)
	_drawing.rotation_degrees = 1.6
	_drawing.position = Vector2(220, 6)


func _refresh_left() -> void:
	if _title_lbl == null:
		return
	_title_lbl.text = "andar " + Game.floor_label(_layer_floor)
	if _sub_lbl != null:
		var rooms: Array = rooms_for(_layer_floor)
		_sub_lbl.text = ("labirinto" if _layer_floor == -2 else ("sem salas mapeadas" if rooms.is_empty() else ", ".join(rooms).to_lower()))
	for f in _floor_buttons.keys():
		var b: Button = _floor_buttons[f]
		var base := Game.floor_label(int(f))
		var sel: bool = int(f) == _layer_floor
		b.text = ("—  " + base) if sel else base
		b.add_theme_color_override("font_color", HorrorUI.INK if sel else HorrorUI.DIM)


func _select_floor(f: int) -> void:
	if f == _layer_floor:
		return
	_layer_floor = f
	_update_layer_label()
	_set_drawing_pose()
	Audio.play_sfx("paper", -24.0)


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _rec != null:
		_rec.modulate.a = 1.0 if fmod(_t, 1.0) < 0.5 else 0.35


class MapPaper extends Control:
	## Labirinto por andar: cada andar (B2 e 01..10) tem a sua própria planta.
	## B2 vem do layout fixo (data/labyrinth_layout.json, com os vãos de sala
	## selados igual ao 3D); os demais andares usam o MazeGen com a MESMA
	## semente de world_builder._build_maze — o mapa existe antes de o
	## jogador visitar o andar e bate com o labirinto de verdade.
	const MG := preload("res://scripts/asfitas/maze_gen.gd")
	const MAZE_COLS := 16
	const MAZE_ROWS := 12
	const MAZE_CELL := 2.0
	const MAZE_X0 := 8.0
	const MAZE_Z0 := 6.0
	const ELEV_COL := 8

	var map_view: AsFitasMap
	var layer_floor := -2
	var player_floor := 0
	var player_pos := Vector3.ZERO
	var player_yaw := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		if map_view != null and map_view.visible:
			queue_redraw()

	func _pin_diamond(c: Vector2, r: float, col: Color) -> void:
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)]), col)

	func _dest_tag(font: Font, area: Rect2, red: Color, floor_num: int) -> void:
		var obj_floor: int = int(map_view.objective_floor) if map_view != null else -99
		if floor_num != obj_floor:
			return
		var label := "DESTINO DA MISSÃO"
		var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		var x1 := area.position.x + area.size.x - 6.0
		_pin_diamond(Vector2(x1 - w - 18.0, area.position.y + 20.0), 7.0, red)
		draw_string(font, Vector2(x1 - w, area.position.y + 26.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, red)

	func _draw() -> void:
		var r := get_rect()
		var page := Rect2(Vector2(48, 26), r.size - Vector2(96, 82))
		draw_rect(page, Color(0.73, 0.67, 0.51))
		draw_rect(page, Color(0.28, 0.22, 0.13), false, 2.0)
		var font := UiFonts.mono()
		var ink := Color(0.14, 0.12, 0.08)
		var red := Color(0.45, 0.12, 0.06)
		# ---- índice de andares (um mapa por andar)
		var list_w := 300.0
		draw_line(page.position + Vector2(list_w, 14), page.position + Vector2(list_w, page.size.y - 14), ink, 1.0)
		draw_string(font, page.position + Vector2(16, 34), "ANDARES", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ink)
		var floors: Array = map_view.floors_list() if map_view != null else []
		var obj_floor: int = int(map_view.objective_floor) if map_view != null else -99
		var fy := 66.0
		for f in floors:
			var fl := int(f)
			var locf := Game.location_for_floor(fl)
			var nmf := str(Game.ROOM_NAMES.get(locf, locf.to_upper()))
			if fl == layer_floor:
				draw_rect(Rect2(page.position + Vector2(8, fy - 19), Vector2(list_w - 16, 27)), Color(0.55, 0.47, 0.30, 0.6))
			var is_obj := fl == obj_floor
			var txt := "%s  %s" % [Game.floor_label(fl), nmf]
			draw_string(font, page.position + Vector2(16, fy), txt, HORIZONTAL_ALIGNMENT_LEFT, list_w - 62, 17, red if is_obj else ink)
			if is_obj:
				_pin_diamond(page.position + Vector2(list_w - 40, fy - 6), 7.0, red)
			if fl == player_floor:
				draw_arc(page.position + Vector2(list_w - 20, fy - 6), 6.0, 0.0, TAU, 20, Color(0.10, 0.50, 0.60), 2.4, true)
				draw_circle(page.position + Vector2(list_w - 20, fy - 6), 2.6, Color(0.10, 0.50, 0.60))
			fy += 28.0
		# legenda (vetor: a fonte não tem ◆/●)
		var ly := page.size.y - 22.0
		_pin_diamond(page.position + Vector2(24, ly - 5), 7.0, red)
		draw_string(font, page.position + Vector2(38, ly), "DESTINO", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, red)
		draw_arc(page.position + Vector2(138, ly - 5), 6.0, 0.0, TAU, 20, Color(0.10, 0.50, 0.60), 2.4, true)
		draw_circle(page.position + Vector2(138, ly - 5), 2.6, Color(0.10, 0.50, 0.60))
		draw_string(font, page.position + Vector2(152, ly), "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.10, 0.36, 0.42))
		draw_string(font, page.position + Vector2(16, ly - 26), "← → TROCAR ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ink)
		# ---- área do desenho da camada escolhida
		var area := Rect2(page.position + Vector2(list_w + 18, 14), page.size - Vector2(list_w + 34, 30))
		if layer_floor == 0:
			_draw_room(font, area, ink, red)
			return
		_draw_maze(font, area, ink, red, layer_floor)

	## Semente do labirinto do andar — idêntica à de world_builder._build_maze.
	static func maze_seed_for(floor_num: int) -> int:
		return int(Game.run.get("seed", 1)) * 131 + floor_num * 17

	## Dimensões da grade do labirinto (vêm do layout: 35x26 no B2 e nos gerados).
	static func maze_grid() -> Dictionary:
		var layout: Dictionary = Game.layout_data()
		var grid: Dictionary = layout.get("grid", {}) if layout is Dictionary else {}
		var cols := int(grid.get("cols", MAZE_COLS))
		var rows := int(grid.get("rows", MAZE_ROWS))
		var ecol := int(cols / 2)
		var entry: Dictionary = layout.get("entry", {}) if layout is Dictionary else {}
		var ecell: Variant = entry.get("cell", [])
		if ecell is Array and (ecell as Array).size() >= 1:
			ecol = int((ecell as Array)[0])
		return {"cols": cols, "rows": rows, "ecol": ecol}

	## Coluna da porta da sala no labirinto gerado (1º randi da RNG do andar).
	static func maze_door_col(floor_num: int) -> int:
		var rng := RandomNumberGenerator.new()
		rng.seed = maze_seed_for(floor_num)
		return 2 + int(rng.randi() % maxi(1, int(maze_grid()["cols"]) - 4))

	## Mesma conversão de world_builder._maze_cell_for_door (slot → célula/bit).
	static func cell_for_door(side: String, pos: Vector2, x0: float, z0: float, cell: float, cols: int, rows: int) -> Array:
		var col := 0
		var row := 0
		var bit := 0
		match side:
			"W":
				col = 0
				row = int(floor((pos.y - z0) / cell))
				bit = 8
			"E":
				col = cols - 1
				row = int(floor((pos.y - z0) / cell))
				bit = 2
			"S":
				col = int(floor((pos.x - x0) / cell))
				row = rows - 1
				bit = 4
			"N":
				col = int(floor((pos.x - x0) / cell))
				row = 0
				bit = 1
			_:
				return []
		if col < 0 or col >= cols or row < 0 or row >= rows:
			return []
		return [col, row, bit]

	## Planta do labirinto do andar: {cols, rows, walls, ecol, dcol, has_room}.
	func _maze_plan(floor_num: int) -> Dictionary:
		if floor_num == -2:
			var layout: Dictionary = Game.layout_data()
			if layout.is_empty():
				return {}
			var grid: Dictionary = layout.get("grid", {})
			var origin: Array = grid.get("origin", [8.0, 6.0])
			var x0 := float(origin[0])
			var z0 := float(origin[1])
			var cell := float(grid.get("cell", MAZE_CELL))
			var cols := int(grid.get("cols", MAZE_COLS))
			var rows := int(grid.get("rows", MAZE_ROWS))
			var walls: Array = (layout.get("walls", []) as Array).duplicate(true)
			if walls.is_empty():
				return {}
			for item in layout.get("rooms", []):
				if not item is Dictionary:
					continue
				var rs: Dictionary = item
				var rid := str(rs.get("id", ""))
				if rid == "" or Game.door_slots(rid).is_empty():
					continue
				var side := str(rs.get("side", "S"))
				for slot in Game.door_slots(rid):
					var seal := cell_for_door(side, slot, x0, z0, cell, cols, rows)
					if seal.size() == 3:
						walls[int(seal[1])][int(seal[0])] = int(walls[int(seal[1])][int(seal[0])]) | int(seal[2])
			var entry_d: Dictionary = layout.get("entry", {})
			var entry_cell: Variant = entry_d.get("cell", [ELEV_COL, rows - 1])
			var ecol_b2 := ELEV_COL
			if entry_cell is Array and (entry_cell as Array).size() >= 1:
				ecol_b2 = int((entry_cell as Array)[0])
			return {"cols": cols, "rows": rows, "walls": walls, "ecol": ecol_b2, "dcol": -1, "has_room": false}
		var seed_v := maze_seed_for(floor_num)
		var mg := maze_grid()
		var gcols := int(mg["cols"])
		var grows := int(mg["rows"])
		var gecol := int(mg["ecol"])
		var gen: Dictionary = MG.generate(gcols, grows, seed_v)
		var w2: Array = gen.get("walls", [])
		if w2.is_empty():
			return {}
		var dcol := maze_door_col(floor_num)
		w2[grows - 1][gecol] = int(w2[grows - 1][gecol]) & ~4
		w2[0][dcol] = int(w2[0][dcol]) & ~1
		return {"cols": gcols, "rows": grows, "walls": w2, "ecol": gecol, "dcol": dcol, "has_room": true}

	## Planta do labirinto do andar: paredes, ELEVADOR (sul), PORTÃO da sala
	## (norte, com o nome da sala) e a posição do jogador se ele está aqui.
	func _draw_maze(font: Font, area: Rect2, ink: Color, red: Color, floor_num: int) -> void:
		var room_loc := Game.location_for_floor(floor_num)
		var room_nm := str(Game.ROOM_NAMES.get(room_loc, room_loc.to_upper())) if room_loc != "" else ""
		var has_room := floor_num != -2 and room_nm != ""
		var title := "ANDAR %s  ·  LABIRINTO" % Game.floor_label(floor_num)
		if has_room:
			title = "ANDAR %s  ·  LABIRINTO  +  %s" % [Game.floor_label(floor_num), room_nm]
		draw_string(font, area.position + Vector2(4, 26), title, HORIZONTAL_ALIGNMENT_LEFT, area.size.x - 8, 22, ink)
		draw_line(area.position + Vector2(4, 38), area.position + Vector2(area.size.x - 4, 38), ink, 1.0)
		_dest_tag(font, area, red, floor_num)
		var plan: Dictionary = _maze_plan(floor_num)
		if plan.is_empty():
			draw_string(font, area.position + Vector2(4, 80), "PLANTA INDISPONÍVEL", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ink)
			return
		var cols := int(plan.get("cols", MAZE_COLS))
		var rows := int(plan.get("rows", MAZE_ROWS))
		var walls: Array = plan.get("walls", [])
		var ecol := int(plan.get("ecol", ELEV_COL))
		var dcol := int(plan.get("dcol", -1))
		var top_pad := 100.0 if has_room else 44.0
		var box := Rect2(area.position + Vector2(30, top_pad), area.size - Vector2(60, top_pad + 40))
		var cs := minf(box.size.x / float(cols), box.size.y / float(rows))
		cs = minf(cs, 44.0)
		var msize := Vector2(cs * cols, cs * rows)
		var origin := box.position + (box.size - msize) * 0.5
		draw_rect(Rect2(origin, msize), Color(0.66, 0.60, 0.45, 0.9), true)
		draw_rect(Rect2(origin, msize), ink, false, 2.0)
		var lw := maxf(2.0, cs * 0.15)
		for r in range(rows):
			if r >= walls.size():
				break
			var row_arr: Array = walls[r]
			for c in range(cols):
				if c >= row_arr.size():
					break
				var bits := int(row_arr[c])
				var x := origin.x + c * cs
				var y := origin.y + r * cs
				if (bits & 1) != 0:
					draw_line(Vector2(x, y), Vector2(x + cs, y), ink, lw)
				if (bits & 8) != 0:
					draw_line(Vector2(x, y), Vector2(x, y + cs), ink, lw)
				if r == rows - 1 and (bits & 4) != 0:
					draw_line(Vector2(x, y + cs), Vector2(x + cs, y + cs), ink, lw)
				if c == cols - 1 and (bits & 2) != 0:
					draw_line(Vector2(x + cs, y), Vector2(x + cs, y + cs), ink, lw)
		var fs := int(clampf(cs * 0.5, 10.0, 15.0))
		# ELEVADOR (sul, coluna 8): plaquinha ABAIXO da borda de baixo, fora do
		# labirinto, para não ficar embaixo do marcador do jogador
		var ex := origin.x + (ecol + 0.5) * cs
		var ey := origin.y + rows * cs
		var eh := maxf(18.0, cs * 0.5)
		var er := Rect2(ex - cs * 1.15, ey + 4.0, cs * 2.3, eh)
		draw_line(Vector2(ex - cs * 0.6, ey + 1.0), Vector2(ex + cs * 0.6, ey + 1.0), red, 2.0)
		draw_rect(er, Color(0.82, 0.77, 0.60), true)
		draw_rect(er, red, false, 2.0)
		draw_string(font, er.position + Vector2(2, eh - 5.0), "ELEVADOR", HORIZONTAL_ALIGNMENT_CENTER, er.size.x - 4, fs, red)
		# PORTA da sala (norte): vão vermelho na parede com batentes + caixa da sala
		if has_room and dcol >= 0:
			var dx := origin.x + (dcol + 0.5) * cs
			var dy := origin.y
			var half := cs * 0.42
			draw_line(Vector2(dx - cs * 0.5, dy), Vector2(dx + cs * 0.5, dy), Color(0.66, 0.60, 0.45), maxf(lw + 1.0, cs * 0.22))
			draw_line(Vector2(dx - half, dy), Vector2(dx - half, dy - cs * 0.35), red, 3.0)
			draw_line(Vector2(dx + half, dy), Vector2(dx + half, dy - cs * 0.35), red, 3.0)
			var label := room_nm if room_nm.begins_with("SALA") else "SALA · " + room_nm
			var rw := maxf(170.0, font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 34.0)
			var rh := 30.0
			var rx := clampf(dx - rw * 0.5, box.position.x - 24.0, box.position.x + box.size.x + 24.0 - rw)
			var ry := origin.y - 48.0
			var rr := Rect2(rx, ry, rw, rh)
			draw_rect(rr, Color(0.82, 0.77, 0.60), true)
			draw_rect(rr, red, false, 2.0)
			draw_string(font, rr.position + Vector2(0, rh - 8), label, HORIZONTAL_ALIGNMENT_CENTER, rw, 15, red)
			draw_line(Vector2(clampf(dx, rx + 8.0, rx + rw - 8.0), ry + rh), Vector2(dx, dy - 10.0), red, 2.0)
		# posição do jogador (quando ele está neste labirinto)
		if player_floor == floor_num and player_pos != Vector3.ZERO:
			var px := origin.x + (player_pos.x - MAZE_X0) / MAZE_CELL * cs
			var py := origin.y + (player_pos.z - MAZE_Z0) / MAZE_CELL * cs
			# prende o marcador dentro do labirinto: na soleira do elevador ele
			# não pode cobrir a plaquinha ELEVADOR (que fica abaixo da borda)
			var pp := Vector2(
				clampf(px, origin.x + 11.0, origin.x + msize.x - 11.0),
				clampf(py, origin.y + 11.0, origin.y + msize.y - 13.0))
			var dir := Vector2(-sin(player_yaw), -cos(player_yaw))
			draw_line(pp, pp + dir * 18.0, Color(0.92, 0.98, 1.0), 2.5)
			draw_circle(pp, 8.0, Color(0.10, 0.72, 0.82))
			draw_arc(pp, 11.0, 0.0, TAU, 24, Color(0.92, 0.98, 1.0), 2.0)
			draw_string(font, pp + Vector2(14, -10), "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.10, 0.30, 0.36))
			draw_string(font, pp + Vector2(15, -9), "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.92, 0.98, 1.0))
		# rodapé
		draw_string(font, Vector2(area.position.x + 4, area.position.y + area.size.y - 8), "PLANTA DO LABIRINTO · SEM ESCALA", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ink)
		if player_floor == floor_num:
			draw_string(font, Vector2(area.position.x + area.size.x - 262, area.position.y + area.size.y - 8), "VOCÊ ESTÁ NESTE ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, red)

	func _draw_room(font: Font, area: Rect2, ink: Color, red: Color) -> void:
		var loc := Game.location_for_floor(layer_floor)
		var rooms: Array = map_view.rooms_for(layer_floor) if map_view != null else []
		var nm: String = str(rooms[0]) if not rooms.is_empty() else "SEM SALA MAPEADA"
		draw_string(font, area.position + Vector2(4, 26),
			"ANDAR %s  ·  %s" % [Game.floor_label(layer_floor), nm], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, ink)
		draw_line(area.position + Vector2(4, 38), area.position + Vector2(area.size.x - 4, 38), ink, 1.0)
		_dest_tag(font, area, red, layer_floor)
		var data: Variant = Game.room_plans.get(loc, null)
		if not data is Dictionary:
			draw_string(font, area.position + Vector2(4, 80),
				"PLANTA NÃO MAPEADA — VISITE ESTE ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink)
			if player_floor == layer_floor:
				draw_string(font, area.position + Vector2(4, area.size.y - 12), "VOCÊ ESTÁ NESTE ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, red)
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
			"PLANTA DO ANDAR · SEM ESCALA", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ink)
		if player_floor == layer_floor:
			draw_string(font, Vector2(area.position.x + area.size.x - 262, area.position.y + area.size.y - 8),
				"VOCÊ ESTÁ NESTE ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, red)
