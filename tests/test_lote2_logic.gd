extends SceneTree
## Testes de lógica pura do Lote 2, sem cena e sem tocar no save real:
## - migração de save sintético -3/-2 (idempotente);
## - progressão linear e gates por sala;
## - portas móveis determinísticas, persistidas e com rotas válidas (BFS);
## - fonte única de andar (Game.set_location/rooms_for).
##
## Rodar:
##   Godot --headless --path . --script res://tests/test_lote2_logic.gd

const GAME_SCRIPT := preload("res://scripts/game.gd")

var _fails := 0


func _init() -> void:
	var game = GAME_SCRIPT.new()
	game.in_game = false
	game.save_disabled = true
	game.story_bypass = false
	game.run = game._fresh_run(777)
	_test_floor_source(game)
	_test_migration(game)
	_test_load_run(game)
	_test_story(game)
	_test_doors(game)
	_test_maze_slots(game)
	game.free()
	print("LOTE2_LOGIC_RESULT fails=%d" % _fails)
	quit(0 if _fails == 0 else 1)


func _check(ok: bool, msg: String) -> void:
	print(("PASS " if ok else "FAIL ") + msg)
	if not ok:
		_fails += 1


# ---------------------------------------------------------------- andares

func _test_floor_source(game) -> void:
	game.run = game._fresh_run(1)
	game.set_location("capela")
	_check(int(game.run.get("floor", -99)) == 5, "set_location capela -> 5")
	_check(game.floor_for_location("arquivo") == 3, "arquivo floor 3")
	_check(game.floor_for_location("enfermaria") == 4, "enfermaria floor 4")
	_check(game.floor_for_location("capela") == 5, "capela floor 5")
	_check(game.rooms_for(5).has("CAPELA"), "rooms_for(5) contem CAPELA")
	_check(game.rooms_for(3).has("ARQUIVO MORTO"), "rooms_for(3) contem ARQUIVO MORTO")
	_check(game.rooms_for(4).has("ENFERMARIA"), "rooms_for(4) contem ENFERMARIA")
	_check(game.rooms_for(8).is_empty(), "rooms_for(8) vazio")
	game.set_location("labirinto")
	_check(int(game.run.get("floor", 0)) == -2, "labirinto continua -2")


# ---------------------------------------------------------------- migração

func _test_migration(game) -> void:
	var cases := [
		[{"version": 2, "seed": 10, "floor": -3, "flags": {"location": "corredor"}}, 0, "v2 -3 corredor"],
		[{"version": 2, "seed": 10, "floor": -3, "flags": {"location": "escritorio"}}, 1, "v2 -3 escritorio"],
		[{"version": 2, "seed": 10, "floor": -3, "flags": {}}, 0, "v2 -3 sem location"],
		[{"version": 2, "seed": 10, "floor": -2, "flags": {"location": "labirinto"}}, -2, "v2 -2 labirinto"],
		[{"version": 2, "seed": 10, "floor": -2, "flags": {"location": "capela"}}, 5, "v2 -2 capela"],
		[{"version": 2, "seed": 10, "floor": -2, "flags": {"location": "enfermaria"}}, 4, "v2 -2 enfermaria"],
	]
	for item in cases:
		var migrated: Dictionary = game.migrate_run(item[0])
		_check(int(migrated.get("floor", -999)) == int(item[1]), "migrate %s" % item[2])
		_check(int(migrated.get("version", 0)) == 3, "migrate version 3 %s" % item[2])
	var lift: Dictionary = game.migrate_run({"version": 2, "floor": -3, "elevator_floor": -3, "flags": {"location": "corredor"}})
	_check(int(lift.get("floor", 9)) == 0 and int(lift.get("elevator_floor", 9)) == 0, "migrate elevator_floor -3 -> 0")
	var unknown: Dictionary = game.migrate_run({"version": 2, "seed": 10, "floor": 0, "flags": {}, "custom_key": "preservar"})
	_check(str(unknown.get("custom_key", "")) == "preservar", "migrate preserva chave desconhecida")
	_check(unknown.has("door_seed") and int(unknown["door_seed"]) == 10, "migrate door_seed = seed")
	_check(unknown.get("door_state", null) is Dictionary, "migrate cria door_state")
	var b722: Dictionary = game.migrate_run({"version": 2, "seed": 1796656694, "floor": -2, "elevator_floor": -2, "flags": {"location": "labirinto", "map_taken": true}})
	_check(int(b722.get("floor", 9)) == -2 and int(b722.get("elevator_floor", 9)) == -2, "save b722 labirinto -2 preservado")
	var again: Dictionary = game.migrate_run((unknown as Dictionary).duplicate(true))
	_check(again == unknown, "migrate idempotente")


func _test_load_run(game) -> void:
	# Exercita o load_run real (disco) com um save sintético v2, sem tocar no
	# dreammaze_save.json real nem no b722: usa um arquivo user:// temporário.
	var path := "user://lote2_migrate_test.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	_check(f != null, "save sintetico abre para escrita")
	if f == null:
		return
	f.store_string(JSON.stringify({"version": 2, "seed": 99, "floor": -3, "flags": {"location": "escritorio"}}))
	f.close()
	game.in_game = false
	var ok: bool = game.load_run(path)
	_check(ok, "load_run aceita save v2 sintetico")
	_check(int(game.run.get("floor", -99)) == 1, "load_run migra -3/escritorio -> 1")
	_check(str(game.run.get("flags", {}).get("location", "")) == "escritorio", "load_run preserva location")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	# v2 -2 em sala -> andar da sala; v2 -2 no labirinto continua -2.
	var f2 := FileAccess.open(path, FileAccess.WRITE)
	f2.store_string(JSON.stringify({"version": 2, "seed": 100, "floor": -2, "flags": {"location": "capela"}}))
	f2.close()
	game.in_game = false
	_check(game.load_run(path), "load_run aceita v2 -2 capela")
	_check(int(game.run.get("floor", -99)) == 5, "load_run migra -2/capela -> 5")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	game.in_game = false


# ---------------------------------------------------------------- história

func _test_story(game) -> void:
	game.story_bypass = false
	game.run = game._fresh_run(2)
	game.run["flags"] = {}
	var expected := ["corredor", "escritorio", "achados", "arquivo", "enfermaria", "capela", "maquinas", "quarto", "crisalida"]
	_check(game.story_order() == expected, "story_order default = proposta")
	_check(game.story_step() == 0, "passo inicial corredor")
	_check(game.room_gate_reason("labirinto") == "", "labirinto sempre liberado")
	_check(game.room_gate_reason("escritorio") != "", "escritorio bloqueado no inicio")
	game.set_flag("map_taken", true)
	_check(game.story_step() == 0, "mapa ainda não avança sem elevador")
	_check(game.room_gate_reason("escritorio") != "", "escritorio ainda bloqueado sem elevador")
	game.set_flag("elevator_used", true)
	_check(game.story_step() == 1 and game.current_story_room() == "escritorio", "mapa + elevador avanca para escritorio")
	_check(game.room_gate_reason("escritorio") == "" and game.room_gate_reason("achados") != "", "gate escritorio abre, achados fecha")
	game.set_flag("office_note_read", true)
	_check(game.story_step() == 2 and game.room_gate_reason("achados") == "", "bilhete avanca para achados")
	game.set_flag("drawer_open", true)
	game.add_item("chave_fenda")
	game.set_flag("knows_perdicao", true)
	_check(game.story_step() == 3 and game.room_gate_reason("arquivo") == "", "gaveta avanca para arquivo")
	_check(game.has_item("chave_fenda"), "gaveta entrega chave_fenda (caixa 13 na ordem proposta)")
	game.set_flag("archive_box_open", true)
	game.add_item("armario_key")
	game.add_item("fusivel_3")
	_check(game.story_step() == 3 and game.room_gate_reason("enfermaria") != "", "caixa 13 ainda não avança sem armário")
	game.set_flag("cabinet_open", true)
	game.add_item("fusivel_1")
	_check(game.story_step() == 4 and game.room_gate_reason("enfermaria") == "", "caixa 13 + armário avança para enfermaria")
	_check(game.room_gate_reason("capela") != "", "capela ainda bloqueada na enfermaria")
	game.set_flag("music_box_open", true)
	game.add_item("fusivel_2")
	_check(game.story_step() == 5 and game.room_gate_reason("capela") == "", "caixa de musica avanca para capela")
	game.set_flag("candles_done", true)
	game.add_item("cabo_valvula")
	_check(game.story_step() == 5 and game.room_gate_reason("maquinas") != "", "velas ainda não avançam sem cabo")
	game.set_flag("cabo_taken", true)
	_check(game.story_step() == 6 and game.room_gate_reason("maquinas") == "", "velas + cabo avançam para maquinas")
	_check(game.has_item("fusivel_1") and game.has_item("fusivel_2") and game.has_item("fusivel_3") and game.has_item("cabo_valvula"), "maquinas tem 3 fusíveis e cabo")
	game.set_flag("valves_done", true)
	_check(game.story_step() == 7 and game.room_gate_reason("quarto") == "", "valvula avanca para quarto")
	game.set_flag("memory_done", true)
	_check(game.story_step() == 8 and game.room_gate_reason("crisalida") == "", "memoria avanca para crisalida")
	game.set_flag("tape01_done", true)
	_check(game.story_step() == 9, "fim da historia")
	_check(game.story_progress_text().contains("9/9"), "texto de progresso 9/9")
	game.story_bypass = true
	_check(game.room_gate_reason("escritorio") == "", "bypass de QA libera tudo")
	game.story_bypass = false


# ---------------------------------------------------------------- portas

func _test_doors(game) -> void:
	game.story_bypass = false
	var rooms := ["escritorio", "achados", "capela", "arquivo", "enfermaria", "maquinas"]
	for rid in rooms:
		var slots: Array = game.door_slots(rid)
		_check(slots.size() >= 3, "%s tem >=3 slots" % rid)
		var idx: int = game.door_slot_index(rid)
		_check(idx >= 0 and idx < slots.size(), "%s indice inicial valido" % rid)
		_check(game.door_slot(rid) == slots[idx], "%s door_slot = slot do indice" % rid)
	# Mesma seed -> mesma sequência; nenhum passo repete o slot atual.
	game.run = game._fresh_run(424242)
	var seq_a := _door_sequence(game, "escritorio", 8)
	game.run = game._fresh_run(424242)
	var seq_b := _door_sequence(game, "escritorio", 8)
	_check(seq_a == seq_b, "rotacao deterministica com a mesma seed")
	game.run = game._fresh_run(424243)
	var seq_c := _door_sequence(game, "escritorio", 8)
	_check(seq_a != seq_c, "seed diferente muda a sequencia")
	for i in range(seq_a.size()):
		if i > 0:
			_check(int(seq_a[i]) != int(seq_a[i - 1]), "saida %d nao repete o slot anterior" % i)
	# Persistência: estado sobrevive a JSON.stringify/parse (save/load).
	game.run = game._fresh_run(5150)
	game.rotate_room_door("arquivo")
	var saved_index: int = game.door_slot_index("arquivo")
	var saved_slot: Vector2 = game.door_slot("arquivo")
	var parsed: Variant = JSON.parse_string(JSON.stringify(game.run))
	_check(parsed is Dictionary, "save de portas e JSON valido")
	if parsed is Dictionary:
		var parsed_run: Dictionary = parsed
		game.run = parsed_run
	_check(game.door_slot_index("arquivo") == saved_index, "indice de porta persiste no save")
	_check(game.door_slot("arquivo") == saved_slot, "slot de porta persiste no save")
	# A porta nunca cai dentro da parede da sala: slot no retângulo e célula
	# de corredor alcançável (BFS no layout).
	game.run = game._fresh_run(6161)
	for rid in rooms:
		var slots: Array = game.door_slots(rid)
		for i in range(slots.size()):
			_check(_slot_reachable(game, rid, slots[i]), "%s slot %d tem rota no labirinto" % [rid, i])


func _door_sequence(game, rid: String, count: int) -> Array:
	var out: Array = []
	for i in range(count):
		out.append(game.rotate_room_door(rid))
	return out


func _test_maze_slots(game) -> void:
	var layout: Dictionary = game.layout_data()
	for item in layout.get("rooms", []):
		if not item is Dictionary:
			continue
		var spec: Dictionary = item
		var rid := str(spec.get("id", ""))
		var rect: Array = spec.get("rect", [])
		var side := str(spec.get("side", "S"))
		if rect.size() < 4:
			_check(false, "%s tem rect" % rid)
			continue
		for slot in game.door_slots(rid):
			var on_boundary := false
			match side:
				"W":
					on_boundary = is_equal_approx(slot.x, float(rect[2]))
				"E":
					on_boundary = is_equal_approx(slot.x, float(rect[0]))
				"S":
					on_boundary = is_equal_approx(slot.y, float(rect[1]))
				"N":
					on_boundary = is_equal_approx(slot.y, float(rect[3]))
			var inside: bool = slot.x >= float(rect[0]) - 0.01 and slot.x <= float(rect[2]) + 0.01 and slot.y >= float(rect[1]) - 0.01 and slot.y <= float(rect[3]) + 0.01
			_check(on_boundary and inside, "%s slot %s fica na borda do retangulo" % [rid, str(slot)])
		# Invariante de construção: todos os slots candidatos viram parede,
		# exceto o slot ativo. É o que garante que a porta velha é selada.
		var grid: Dictionary = layout["grid"]
		var gcols := int(grid["cols"])
		var grows := int(grid["rows"])
		var cell := float(grid["cell"])
		var origin: Array = grid["origin"]
		var gx0 := float(origin[0])
		var gz0 := float(origin[1])
		var walls: Array = (layout["walls"] as Array).duplicate(true)
		for other in game.door_slots(rid):
			var seal := _cell_for_door(side, other, gx0, gz0, cell, gcols, grows)
			if seal.size() == 3:
				walls[int(seal[1])][int(seal[0])] = int(walls[int(seal[1])][int(seal[0])]) | int(seal[2])
		var active_idx: int = game.door_slot_index(rid)
		var active_ref := _cell_for_door(side, game.door_slot(rid), gx0, gz0, cell, gcols, grows)
		if active_ref.size() == 3:
			walls[int(active_ref[1])][int(active_ref[0])] = int(walls[int(active_ref[1])][int(active_ref[0])]) & ~int(active_ref[2])
		for i in range(game.door_slots(rid).size()):
			var ref := _cell_for_door(side, game.door_slots(rid)[i], gx0, gz0, cell, gcols, grows)
			if ref.size() != 3:
				continue
			var is_wall := (int(walls[int(ref[1])][int(ref[0])]) & int(ref[2])) != 0
			_check(is_wall == (i != active_idx), "%s slot %d %s" % [rid, i, "selado" if i != active_idx else "aberto"])


func _slot_reachable(game, rid: String, slot: Vector2) -> bool:
	var layout: Dictionary = game.layout_data()
	var grid: Dictionary = layout["grid"]
	var cols := int(grid["cols"])
	var rows := int(grid["rows"])
	var cell := float(grid["cell"])
	var origin: Array = grid["origin"]
	var x0 := float(origin[0])
	var z0 := float(origin[1])
	var walls: Array = (layout["walls"] as Array).duplicate(true)
	var side: String = game.door_side(rid)
	for other in game.door_slots(rid):
		var seal := _cell_for_door(side, other, x0, z0, cell, cols, rows)
		if seal.size() == 3:
			walls[int(seal[1])][int(seal[0])] = int(walls[int(seal[1])][int(seal[0])]) | int(seal[2])
	var ref := _cell_for_door(side, slot, x0, z0, cell, cols, rows)
	if ref.size() != 3:
		return false
	walls[int(ref[1])][int(ref[0])] = int(walls[int(ref[1])][int(ref[0])]) & ~int(ref[2])
	var entry: Dictionary = layout["entry"]
	var entry_cell: Array = entry["cell"]
	var seen := _bfs(walls, cols, rows, Vector2i(int(entry_cell[0]), int(entry_cell[1])))
	return seen.has(Vector2i(int(ref[0]), int(ref[1])))


func _cell_for_door(side: String, pos: Vector2, x0: float, z0: float, cell: float, cols: int, rows: int) -> Array:
	match side:
		"W":
			return [0, int(floor((pos.y - z0) / cell)), 8]
		"E":
			return [cols - 1, int(floor((pos.y - z0) / cell)), 2]
		"S":
			return [int(floor((pos.x - x0) / cell)), rows - 1, 4]
		"N":
			return [int(floor((pos.x - x0) / cell)), 0, 1]
	return []


func _bfs(walls: Array, cols: int, rows: int, start: Vector2i) -> Dictionary:
	var seen := {start: true}
	var queue: Array = [start]
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		var c := cur.x
		var r := cur.y
		if r > 0 and (int(walls[r][c]) & 1) == 0:
			_visit(Vector2i(c, r - 1), seen, queue)
		if r < rows - 1 and (int(walls[r + 1][c]) & 1) == 0:
			_visit(Vector2i(c, r + 1), seen, queue)
		if c > 0 and (int(walls[r][c]) & 8) == 0:
			_visit(Vector2i(c - 1, r), seen, queue)
		if c < cols - 1 and (int(walls[r][c + 1]) & 8) == 0:
			_visit(Vector2i(c + 1, r), seen, queue)
	return seen


func _visit(p: Vector2i, seen: Dictionary, queue: Array) -> void:
	if not seen.has(p):
		seen[p] = true
		queue.append(p)
