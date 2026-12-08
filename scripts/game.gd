extends Node
## Estado persistente do DreamMaze: Carlito.
##
## Guarda a run (seed do labirinto, portas abertas, respostas, inventário),
## configura o InputMap em runtime e grava/carrega `user://dreammaze_save.json`.
## Nada de lógica de cena aqui: Main, Maze e Room cuidam disso.

signal state_changed
signal progress_changed
signal died

const SAVE_PATH := "user://dreammaze_save.json"
const SETTINGS_PATH := "user://dreammaze_settings.json"
const SAVE_VERSION := 2
const START_SEED := 19740612

## Ações criadas em runtime para o protótipo não depender de editar o InputMap
## no editor. Teclas físicas (padrão ABNT/ISO continua funcionando).
const ACTIONS := {
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"sprint": [KEY_SHIFT],
	"crouch": [KEY_CTRL],
	"interact": [KEY_E],
	"night_vision": [KEY_F],
	"hold_breath": [KEY_C],
	"mic": [KEY_Q],
	"rewind": [KEY_R],
	"focus": [KEY_Z],
	"inventory": [KEY_I],
	"journal": [KEY_J],
	"map": [KEY_TAB],
	"pause": [KEY_ESCAPE],
	"ui_cancel_alt": [KEY_BACKSPACE],
}

var run: Dictionary = {}
var settings: Dictionary = {
	"master": 0.85,
	"sfx": 0.95,
	"music": 0.65,
	"ambience": 0.75,
	"creature": 0.9,
	"sensitivity": 1.0,
	"fullscreen": false,
	"ui_scale": 1.0,
	"subtitles": true,
	"captions": true,
	"vhs_intensity": 1.0,
	"photosensitivity": false,
	"boot_seen": false,
	"safe_area": 0.05,
	"glyphs": "auto",
}
var has_save := false
var in_game := false
var current_room := ""
var current_door := ""

var _last_save_msec := 0
var _ducked := false


func _init() -> void:
	_setup_input()


func _ready() -> void:
	has_save = FileAccess.file_exists(SAVE_PATH)
	run = _fresh_run(START_SEED)
	load_settings()
	apply_settings()


func _setup_input() -> void:
	for action: String in ACTIONS.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)
		for key: int in ACTIONS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)


const FLOOR_ORDER := [-3, -2, -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
const FLOOR_LOCATIONS := {
	-2: "labirinto",
	0: "corredor",
	1: "escritorio",
	2: "achados",
	3: "arquivo",
	4: "enfermaria",
	5: "capela",
	6: "maquinas",
	7: "floor_7",
	9: "quarto",
	10: "crisalida",
}
const ROOM_FLOORS := {
	-3: [],
	-2: [],  # o mapa do labirinto usa a planta, não uma lista de sala
	-1: [],
	0: ["CORREDOR"],
	1: ["ESCRITÓRIO"],
	2: ["ACHADOS E PERDIDOS"],
	3: ["ARQUIVO MORTO"],
	4: ["ENFERMARIA"],
	5: ["CAPELA"],
	6: ["SALA DE MÁQUINAS"],
	7: ["ANDAR 7"],
	8: [],
	9: ["QUARTO?"],
	10: ["CRISÁLIDA"],
	11: [],
}


func location_for_floor(floor_num: int) -> String:
	return str(FLOOR_LOCATIONS.get(floor_num, ""))


static func rooms_for(floor_num: int) -> Array:
	return ROOM_FLOORS.get(floor_num, [])


func floor_for_location(loc: String) -> int:
	match loc:
		"corredor": return 0
		"labirinto": return -2
		"escritorio": return 1
		"achados": return 2
		"arquivo": return 3
		"enfermaria": return 4
		"capela": return 5
		"maquinas": return 6
		"floor_7": return 7
		"quarto": return 9
		"crisalida": return 10
		"manutencao": return 0
	match loc:
		"floor_0": return 0
		"floor_1": return 1
		"floor_2": return 2
		"floor_3": return 3
		"floor_4": return 4
		"floor_5": return 5
		"floor_6": return 6
		"floor_8": return 8
		"floor_9": return 9
		"floor_10": return 10
		"floor_11": return 11
	return -99


## Fonte única do andar: o local manda. `run.floor` é cache de save, não
## autoridade de exibição; se o local não mapeia, cai no cache.
func current_floor() -> int:
	var loc := str(get_flag("location", ""))
	var derived := floor_for_location(loc)
	if derived != -99:
		return derived
	return int(run.get("floor", 0))


## Grava o cache a partir do local. Usado só por _load_location/load_run.
func sync_floor(loc: String) -> int:
	var mapped := floor_for_location(loc)
	if mapped != -99:
		run["floor"] = mapped
	return int(run.get("floor", 0))


## Rótulo curto e igual em HUD, mapa e painel: B2, 01, 04.
static func floor_label(n: int) -> String:
	if n < 0:
		return "B%d" % abs(n)
	return "%02d" % n


func _fresh_run(seed_value: int) -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"seed": seed_value,
		"started_at": Time.get_unix_time_from_system(),
		"playtime": 0.0,
		"doors": {},          # door_id -> true quando a sala já foi visitada
		"answers": {},        # question_id -> resposta correta dada
		"notes": [],          # ids de notas encontradas
		"inventory": [],      # ids de itens
		"flags": {},          # flags narrativas
		"checkpoint": {},      # {door: id} ou {spawn: true}
		"deaths": 0,
		"floor": 0,
		"elevator_unlocked": false,
		"floor7_visited": false,
	}


func new_run(seed_value: int = -1) -> void:
	var s := seed_value
	if s < 0:
		s = int(Time.get_unix_time_from_system()) & 0x7fffffff
	run = _fresh_run(s)
	in_game = true
	current_room = ""
	current_door = ""
	has_save = false
	save_game(true)
	state_changed.emit()
	progress_changed.emit()


func load_run() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		has_save = false
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = parsed
	if int(d.get("version", 0)) != SAVE_VERSION:
		# saves antigos são incompatíveis; começa limpo em vez de quebrar
		has_save = false
		return false
	run = _fresh_run(int(d.get("seed", START_SEED)))
	for k: String in run.keys():
		if d.has(k):
			run[k] = d[k]
	# Migração dos andares antigos: o corredor era -3; o labirinto continua
	# em -2, mas as salas agora têm andares próprios.
	var loc := str(run.get("flags", {}).get("location", ""))
	var old_floor := int(run.get("floor", 0))
	if old_floor == -3:
		run["floor"] = 0 if loc == "" or loc == "corredor" else floor_for_location(loc)
	elif old_floor == -2 and loc != "" and loc != "labirinto":
		var mapped := floor_for_location(loc)
		if mapped != -99:
			run["floor"] = mapped
	in_game = true
	has_save = true
	state_changed.emit()
	progress_changed.emit()
	return true


func save_game(force: bool = false) -> void:
	if not in_game:
		return
	var now := Time.get_ticks_msec()
	if not force and now - _last_save_msec < 1200:
		return
	_last_save_msec = now
	run["saved_at"] = Time.get_unix_time_from_system()
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("Não consegui abrir o save: %s" % SAVE_PATH)
		return
	f.store_string(JSON.stringify(run, "\t"))
	f.close()
	has_save = true


func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	has_save = false
	in_game = false
	run = _fresh_run(START_SEED)


func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var d: Dictionary = parsed
	for k: String in settings.keys():
		if d.has(k):
			settings[k] = d[k]


func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(settings, "	"))
	f.close()


func apply_settings() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(clampf(float(settings.get("master", 0.85)), 0.0, 1.0)) - (14.0 if _ducked else 0.0))
	AudioServer.set_bus_volume_db(1, linear_to_db(clampf(float(settings.get("music", 0.65)), 0.0, 1.0)))
	AudioServer.set_bus_volume_db(2, linear_to_db(clampf(float(settings.get("sfx", 0.95)), 0.0, 1.0)))
	AudioServer.set_bus_volume_db(3, linear_to_db(clampf(float(settings.get("creature", 0.9)), 0.0, 1.0)))
	AudioServer.set_bus_volume_db(4, linear_to_db(clampf(float(settings.get("ambience", 0.75)), 0.0, 1.0)))
	if DisplayServer.get_name() != "headless":
		var scale := clampf(float(settings.get("ui_scale", 1.0)), 0.75, 2.0)
		get_tree().root.content_scale_factor = scale
	var fs := bool(settings.get("fullscreen", false))
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fs else DisplayServer.WINDOW_MODE_WINDOWED)


func duck_audio(on: bool) -> void:
	_ducked = on
	apply_settings()


func add_playtime(delta: float) -> void:
	if in_game:
		run["playtime"] = float(run.get("playtime", 0.0)) + delta


func mark_door(door_id: String) -> void:
	var doors: Dictionary = run.get("doors", {})
	doors[door_id] = true
	run["doors"] = doors


func door_seen(door_id: String) -> bool:
	return bool(run.get("doors", {}).get(door_id, false))


func register_answer(question_id: String, answer: String) -> void:
	var answers: Dictionary = run.get("answers", {})
	answers[question_id] = answer
	run["answers"] = answers
	save_game(true)
	progress_changed.emit()


func answered(question_id: String) -> bool:
	return run.get("answers", {}).has(question_id)


func add_note(note_id: String) -> bool:
	var notes: Array = run.get("notes", [])
	if note_id in notes:
		return false
	notes.append(note_id)
	run["notes"] = notes
	save_game(true)
	progress_changed.emit()
	return true


func add_item(item_id: String) -> bool:
	var inv: Array = run.get("inventory", [])
	if item_id in inv:
		return false
	inv.append(item_id)
	run["inventory"] = inv
	save_game(true)
	progress_changed.emit()
	return true


func has_item(item_id: String) -> bool:
	return item_id in run.get("inventory", [])


func set_flag(key: String, value: Variant = true) -> void:
	var flags: Dictionary = run.get("flags", {})
	flags[key] = value
	run["flags"] = flags
	save_game(true)


func get_flag(key: String, default: Variant = false) -> Variant:
	return run.get("flags", {}).get(key, default)


func set_checkpoint(data: Dictionary) -> void:
	run["checkpoint"] = data
	save_game(true)


func get_checkpoint() -> Dictionary:
	return run.get("checkpoint", {})


func die() -> void:
	run["deaths"] = int(run.get("deaths", 0)) + 1
	save_game(true)
	died.emit()


func playtime_text() -> String:
	var t := float(run.get("playtime", 0.0))
	var m := int(t / 60.0)
	var s := int(t) % 60
	return "%02d:%02d" % [m, s]
