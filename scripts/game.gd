extends Node
## Estado persistente do DreamMaze: Carlito.
##
## Guarda a run (seed do labirinto, portas abertas, respostas, inventário),
## configura o InputMap em runtime e grava/carrega `user://dreammaze_save.json`.
## Nada de lógica de cena aqui: Main, Maze e Room cuidam disso.

signal state_changed
signal progress_changed
signal died
## Disparado quando um objetivo é concluído e o jogo grava o save + o ponto
## de rebobinar da run (a HUD mostra "SALVO").
signal objective_saved(label: String, objective: String, save_index: int)
## Disparado por set_setting() — a UI (overlay VHS, HUD, menus) reaplica os valores.
signal settings_changed

const SAVE_PATH := "user://dreammaze_save.json"
const SETTINGS_PATH := "user://dreammaze_settings.json"
const SAVE_VERSION := 3
const MIN_SAVE_VERSION := 2
const Missions := preload("res://scripts/missions.gd")
const START_SEED := 19740612

## Progressão linear de Lote 2. A ordem canônica é uma [PROPOSTA] e pode ser
## sobrescrita por `story_order` em data/labyrinth_layout.json. Cada passo é
## concluído por uma flag que já existia no capítulo; nada aqui inventa estado
## paralelo ao save.
const STORY_FALLBACK := [
	"corredor", "escritorio", "achados", "arquivo", "enfermaria",
	"capela", "maquinas", "quarto", "crisalida",
]
const STORY_DONE_FLAGS := {
	"corredor": "map_taken",
	"escritorio": "office_note_read",
	"achados": "drawer_open",
	"arquivo": "archive_box_open",
	"enfermaria": "music_box_open",
	"capela": "candles_done",
	"maquinas": "valves_done",
	"quarto": "memory_done",
	"crisalida": "tape01_done",
}
const STORY_OBJECTIVES := {
	"corredor": "RETIRE O MAPA DA PAREDE E ENTRE NO ELEVADOR",
	"escritorio": "ESCRITÓRIO: LEIA O BILHETE DE GLADOS",
	"achados": "ACHADOS E PERDIDOS: ABRA A GAVETA",
	"arquivo": "ARQUIVO MORTO: ABRA A CAIXA 13",
	"enfermaria": "ENFERMARIA: ABRA A CAIXA DE MÚSICA",
	"capela": "CAPELA: ACENDA AS VELAS E PEGUE O CABO DA VÁLVULA",
	"maquinas": "SALA DE MÁQUINAS: REÚNA OS TRÊS FUSÍVEIS E FECHE A VÁLVULA",
	"quarto": "QUARTO?: REVELE A MEMÓRIA NA BANCADA",
	"crisalida": "CRISÁLIDA: ENCARE O QUE RESTA",
}

## Testes (--travel-test, --smoke, --chain) precisam visitar todas as salas
## sem cumprir a história. O bypass é ligado só pelo AsFitasMain nesses modos.
var story_bypass := false
var _layout_cache: Dictionary = {}
var _story_cache: Array = []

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
	"inventory": [KEY_TAB],
	"journal": [KEY_J],
	"map": [KEY_M],
	"pause": [KEY_ESCAPE],
	"ui_cancel_alt": [KEY_BACKSPACE],
}

var run: Dictionary = {}
## Valores de fábrica das opções ("Restaurar padrões" volta para cá; arquivos de
## config antigos ganham sozinhos o padrão de qualquer chave nova).
const DEFAULTS := {
	"master": 0.78,
	"sfx": 0.86,
	"music": 0.55,
	"ambience": 0.66,
	"creature": 0.74,
	"ui": 0.9,
	"voice": 0.86,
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
	# UI found-footage v3 (doc DIRECAO-ARTE-UI-FOUND-FOOTAGE §3.3/§7)
	"reduzir_vhs": false,
	"osd_legivel": false,
	"fotossensibilidade": false,
	"osd_scale": 1.0,
	"legendas": true,
	"moldura_43": false,
	# F3: rastreador de objetivo no HUD — 0 sempre · 1 ao mudar · 2 nunca
	"objetivo_hud": 0.0,
	# Discord Rich Presence (Opções > "presença no discord"; padrão ligado)
	"discord_presence": true,
	# Tela (SettingsApply.apply_window): 0 janela · 1 tela cheia · 2 sem borda
	"window_mode": 0,
	"resolution": "1280x720",
	"monitor": 0,
	"vsync": 1,
	"max_fps": 0,
	"brightness": 1.0,
	# Renderização (SettingsApply.apply_graphics): ALTO = padrão do project.godot
	"quality_preset": 2,
	"render_scale": 0.62,
	"render_scale_mode": 0,
	"msaa_3d": 0,
	"anti_aliasing": 0,
	"shadow_quality": 1,
	"ssao": true,
	"ssr": false,
	"glow": true,
	"volumetric_fog": 2,
	"anisotropic": 2,
	"mesh_lod": 1.0,
	# Som: silenciar sem foco e dispositivo de saída (índice em get_output_device_list)
	"mute_unfocused": true,
	"audio_device_index": 0,
	# Controles e câmera (player.gd lê estas chaves)
	"invert_y": false,
	"fov": 74.0,
	"head_bob": 1.0,
	"hand_shake": 1.0,
	# Acessibilidade
	"reduce_motion": false,
	"subtitle_size": 1.0,
	# Remapeamento de teclas: ação do InputMap → keycode físico (só o que mudou)
	"keys": {},
}
var settings: Dictionary = DEFAULTS.duplicate(true)

## Chaves espelhadas (UI v3 ↔ UI v2) para não quebrar opções antigas.
const SETTING_ALIASES := {
	"photosensitivity": "fotossensibilidade",
	"fotossensibilidade": "photosensitivity",
	"subtitles": "legendas",
	"legendas": "subtitles",
}
var has_save := false
var in_game := false
var current_room := ""
var current_door := ""

## Somente testes de lógica pura: impede gravar em user:// ao exercitar
## set_flag/rotate/add_item fora de uma run real.
var save_disabled := false

var _last_save_msec := 0
var _ducked := false

## QA em segundo plano (--qa-offscreen): nunca captura o mouse do usuário.
var qa_no_capture := false
## QA em segundo plano: também proíbe qualquer mudança de janela/monitor/resolução
## (SettingsApply.apply_window ignora tudo enquanto isto estiver ligado).
var qa_lock_window := false

## Saves da run atual: um snapshot por objetivo concluído, usado pelo menu de
## rebobinar das fitas (desktop) para o jogador voltar a um objetivo anterior.
## Cada entrada: {index, step, label, objective, saved_at, playtime, snapshot}
var run_saves: Array = []
var _last_objective_key := ""


func _init() -> void:
	_setup_input()


## Modo de captura do mouse: normal = CAPTURED (jogo); QA offscreen = VISIBLE.
func capture_mode() -> int:
	return Input.MOUSE_MODE_VISIBLE if qa_no_capture else Input.MOUSE_MODE_CAPTURED


func _ready() -> void:
	has_save = FileAccess.file_exists(SAVE_PATH)
	run = _fresh_run(START_SEED)
	load_settings()
	# QA em segundo plano (--qa-*): trava a janela JÁ, antes de aplicar — este autoload
	# roda antes do _apply_offscreen_qa() do main; sem isto o apply_window redimensionaria
	# a janela de teste (ignorando o --resolution) e a moveria para o centro da tela.
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--qa"):
			qa_lock_window = true
		if String(a) == "--qa-fora":                    # testes com janela da Fita 02: o mouse de quem usa o PC passava por cima e mudava o resultado
			qa_no_capture = true
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
			DisplayServer.window_set_position(DisplayServer.screen_get_size() + Vector2i(3200, 2000))
	# toda mudança de opção reaplica no motor (SettingsApply), venha de onde vier
	if not settings_changed.is_connected(_on_settings_changed):
		settings_changed.connect(_on_settings_changed)
	apply_settings()


func _on_settings_changed() -> void:
	apply_settings()


## Foco da janela: "silenciar ao perder o foco" (SettingsApply ignora em QA).
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		SettingsApply.apply_focus_mute(self, false)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		SettingsApply.apply_focus_mute(self, true)


func _setup_input() -> void:
	for action: String in ACTIONS.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)
		for key: int in ACTIONS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)


## Rótulo curto da tecla ligada a uma ação do InputMap, para dicas e textos
## (ex.: "map" → "M", "inventory" → "TAB", "journal" → "J"). Lê o InputMap
## em tempo de execução: se a ação for remapeada em Opções, a dica acompanha
## sozinha. Use sempre isto em texto de UI em vez de letra fixa. `fallback`
## é devolvido quando a ação não existe ou não tem tecla (ex.: alvo de controle).
func key_label(action: String, fallback: String = "") -> String:
	if not InputMap.has_action(action):
		return fallback
	var controle := get_node_or_null("/root/Controle")      # quem está no controle vê o nome do botão
	if controle != null and str(controle.call("rotulo", action)) != "":
		return str(controle.call("rotulo", action))
	return tecla_de(action, fallback)


## ESC sempre volta (é reservada: ninguém consegue dar outro uso a ela); a tecla que a pessoa pôs em "pausa" também.
func quer_sair(ev: InputEvent) -> bool:
	if ev is InputEventKey and ev.pressed and not ev.echo and (ev.physical_keycode == KEY_ESCAPE or ev.keycode == KEY_ESCAPE):
		return true
	return ev.is_action_pressed("pause")


## As teclas de andar como a pessoa as deixou: "WASD", ou o que ela escolheu nas Opções.
func teclas_andar() -> String:
	var t: Array[String] = [tecla_de("move_forward", "W"), tecla_de("move_left", "A"), tecla_de("move_back", "S"), tecla_de("move_right", "D")]
	return ("" if t.all(func(x: String) -> bool: return x.length() == 1) else " ").join(t)


func teclas_lado() -> String:
	return "%s/%s" % [tecla_de("move_left", "A"), tecla_de("move_right", "D")]


## O nome da tecla de verdade, mesmo com a pessoa no controle.
func tecla_de(action: String, fallback: String = "") -> String:
	if not InputMap.has_action(action):
		return fallback
	for ev: InputEvent in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var k := ev as InputEventKey
			var code: int = k.physical_keycode if k.physical_keycode != 0 else k.keycode
			if code != 0:
				return str(NOMES_DE_TECLA.get(code, OS.get_keycode_string(code).to_upper()))
	return fallback


const NOMES_DE_TECLA := {KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→", KEY_SPACE: "ESPAÇO", KEY_PAGEUP: "PG UP", KEY_PAGEDOWN: "PG DN",
	KEY_KP_0: "NUM 0", KEY_KP_1: "NUM 1", KEY_KP_2: "NUM 2", KEY_KP_3: "NUM 3", KEY_KP_4: "NUM 4", KEY_KP_5: "NUM 5", KEY_KP_6: "NUM 6",
	KEY_KP_7: "NUM 7", KEY_KP_8: "NUM 8", KEY_KP_9: "NUM 9", KEY_KP_ENTER: "NUM ENTER"}


## Plantas baixas das salas (mapa multilayer). loc -> {walls: [[x,z,w,d]...], elevator: [x,z,yaw]}
var room_plans := {}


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
	8: "lavanderia",
	9: "quarto",
	10: "crisalida",
}
const ROOM_NAMES := {
	"labirinto": "LABIRINTO",
	"corredor": "CORREDOR",
	"escritorio": "ESCRITÓRIO",
	"achados": "ACHADOS E PERDIDOS",
	"arquivo": "ARQUIVO MORTO",
	"enfermaria": "ENFERMARIA",
	"capela": "CAPELA",
	"maquinas": "SALA DE MÁQUINAS",
	"poco_carga": "POÇO DE CARGA",
	"floor_7": "ANDAR 7",
	"lavanderia": "LAVANDERIA",
	"corredor_calha": "CORREDOR",
	"camara_escura": "CÂMARA ESCURA",
	"quarto": "QUARTO?",
	"crisalida": "CRISÁLIDA",
}


func location_for_floor(floor_num: int) -> String:
	return str(FLOOR_LOCATIONS.get(floor_num, ""))


## Fonte única: FLOOR_LOCATIONS diz qual sala mora em cada andar; o nome de
## exibição vem de ROOM_NAMES. Antes havia uma segunda tabela ROOM_FLOORS que
## podia divergir desta.
func rooms_for(floor_num: int) -> Array:
	var loc := location_for_floor(floor_num)
	if loc == "":
		return []
	return [str(ROOM_NAMES.get(loc, loc.to_upper()))]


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
		"poco_carga": return 6
		"floor_7": return 7
		"lavanderia": return 8
		"corredor_calha": return 9
		"camara_escura": return 9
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
	if loc == "labirinto":
		# Cada andar tem o seu labirinto: o andar vem do run (maze_floor).
		return int(run.get("maze_floor", -2))
	var derived := floor_for_location(loc)
	if derived != -99:
		return derived
	return int(run.get("floor", 0))


## Grava o cache a partir do local. Usado só por _load_location/load_run.
func sync_floor(loc: String) -> int:
	var mapped := floor_for_location(loc)
	if loc == "labirinto":
		mapped = int(run.get("maze_floor", -2))
	if mapped != -99:
		run["floor"] = mapped
	return int(run.get("floor", 0))


## Rótulo curto e igual em HUD, mapa e painel: B2, 01, 04.
static func floor_label(n: int) -> String:
	if n < 0:
		return "B%d" % abs(n)
	return "%02d" % n


## Fonte única do andar: grava a location e deriva Game.run.floor dela. Quem
## troca de sala deve chamar isto em vez de mexer em run["floor"] por conta.
func set_location(loc: String) -> int:
	var flags: Dictionary = run.get("flags", {})
	flags["location"] = loc
	if loc in Missions.SEEN_LOCATIONS:
		flags["seen_" + loc] = true   # monotônico: as missões de "chegar a…" não piscam
	run["flags"] = flags
	var mapped := floor_for_location(loc)
	if loc == "labirinto":
		mapped = int(run.get("maze_floor", -2))
	if mapped != -99:
		run["floor"] = mapped
	return int(run.get("floor", 0))


# ---------------------------------------------------------------- história

func layout_data() -> Dictionary:
	if not _layout_cache.is_empty():
		return _layout_cache
	var text := FileAccess.get_file_as_string("res://data/labyrinth_layout.json")
	if text != "":
		var parsed: Variant = JSON.parse_string(text)
		if parsed is Dictionary:
			_layout_cache = parsed
	return _layout_cache


## Ordem canônica configurável. Default: a [PROPOSTA] do Lote 2. Salas fora
## de STORY_DONE_FLAGS são ignoradas para não criar passo sem critério.
func story_order() -> Array:
	if not _story_cache.is_empty():
		return _story_cache
	var arr: Array = STORY_FALLBACK.duplicate()
	var configured: Variant = layout_data().get("story_order", [])
	if configured is Array and not (configured as Array).is_empty():
		var parsed: Array = []
		for value in configured:
			var room := str(value)
			if STORY_DONE_FLAGS.has(room) and not parsed.has(room):
				parsed.append(room)
		if not parsed.is_empty():
			arr = parsed
	_story_cache = arr
	return _story_cache


func story_index(room_id: String) -> int:
	return story_order().find(room_id)


func _any_flag(keys: Array) -> bool:
	for key in keys:
		if bool(get_flag(str(key), false)):
			return true
	return false


func room_completed(room_id: String) -> bool:
	# Alguns passos têm sub-requisitos que a flag única não expressa. A
	# história só avança quando o passo inteiro fechou. O fallback por
	# flags/local posterior preserva saves antigos feitos antes de
	# elevator_used/cabinet_open/cabo_taken existirem.
	match room_id:
		"corredor":
			if not bool(get_flag("map_taken", false)):
				return false
			var later := _any_flag(["office_note_read", "drawer_open", "archive_box_open", "music_box_open", "candles_done", "valves_done", "memory_done", "tape01_done"])
			var loc := str(get_flag("location", ""))
			var left := loc in ["escritorio", "achados", "arquivo", "enfermaria", "capela", "maquinas", "quarto", "crisalida"]
			return bool(get_flag("elevator_used", false)) or later or left
		"arquivo":
			if not bool(get_flag("archive_box_open", false)):
				return false
			var later := _any_flag(["music_box_open", "candles_done", "valves_done", "memory_done", "tape01_done"])
			var loc := str(get_flag("location", ""))
			var left := loc in ["enfermaria", "capela", "maquinas", "quarto", "crisalida"]
			return bool(get_flag("cabinet_open", false)) or later or left
		"capela":
			if not bool(get_flag("candles_done", false)):
				return false
			var later := _any_flag(["valves_done", "memory_done", "tape01_done"])
			var loc := str(get_flag("location", ""))
			var left := loc in ["maquinas", "quarto", "crisalida"]
			return bool(get_flag("cabo_taken", false)) or later or left
	var flag := str(STORY_DONE_FLAGS.get(room_id, ""))
	return flag != "" and bool(get_flag(flag, false))


## Índice do primeiro passo não cumprido. A progressão é monotônica: salas
## concluídas fora de ordem continuam destravadas, mas a história só avança
## quando o passo corrente fecha.
func story_step() -> int:
	var order := story_order()
	for i in range(order.size()):
		if not room_completed(str(order[i])):
			return i
	return order.size()


func current_story_room() -> String:
	var order := story_order()
	if order.is_empty():
		return ""
	return str(order[clampi(story_step(), 0, order.size() - 1)])


func story_objective(room_id := "") -> String:
	if room_id == "" or room_id == current_story_room():
		return current_objective()
	return str(STORY_OBJECTIVES.get(room_id, ""))


## Objetivo persistente da etapa atual. Não depende da sala em que o jogador
## está: sala concluída não pode sobrescrever a missão corrente. A fonte é a
## tabela única de scripts/missions.gd (cobre do Corredor à Crisálida).
func current_objective() -> String:
	if str(get_flag("location", "")) == "floor_7":
		return ""
	return Missions.current_title()


func story_progress_text() -> String:
	var order := story_order()
	if order.is_empty():
		return ""
	var step := mini(story_step() + 1, order.size())
	return "ETAPA %d/%d — %s" % [step, order.size(), story_objective()]


## Motivo de bloqueio para uma sala futura; vazio = liberada. O labirinto e o
## corredor são sempre o hub. Testes de QA ligam story_bypass.
func room_gate_reason(room_id: String) -> String:
	if story_bypass:
		return ""
	if room_id == "" or room_id == "labirinto" or room_id == "corredor":
		return ""
	if not STORY_DONE_FLAGS.has(room_id):
		return ""
	if room_completed(room_id):
		return ""
	var idx := story_index(room_id)
	if idx < 0 or idx <= story_step():
		return ""
	return "Ainda não. O próximo passo é: %s" % story_objective()


# ---------------------------------------------------------------- portas

## Slots candidatos vêm de data/labyrinth_layout.json (door_slots). Todos os
## slots são células de corredor alcançáveis (verificado por BFS no layout).
func door_slots(room_id: String) -> Array:
	for item in layout_data().get("rooms", []):
		if not item is Dictionary:
			continue
		var spec: Dictionary = item
		if str(spec.get("id", "")) != room_id:
			continue
		var out: Array = []
		var slots: Variant = spec.get("door_slots", [])
		if slots is Array:
			for raw in slots:
				if raw is Array and raw.size() >= 2:
					out.append(Vector2(float(raw[0]), float(raw[1])))
		if out.is_empty():
			var door: Variant = spec.get("door", [])
			if door is Array and door.size() >= 2:
				out.append(Vector2(float(door[0]), float(door[1])))
		return out
	return []


func door_side(room_id: String) -> String:
	for item in layout_data().get("rooms", []):
		if item is Dictionary and str(item.get("id", "")) == room_id:
			return str(item.get("side", "S"))
	return "S"


func door_default_index(room_id: String) -> int:
	var slots := door_slots(room_id)
	if slots.is_empty():
		return -1
	for item in layout_data().get("rooms", []):
		if not item is Dictionary or str(item.get("id", "")) != room_id:
			continue
		var door: Variant = item.get("door", [])
		if door is Array and door.size() >= 2:
			var want := Vector2(float(door[0]), float(door[1]))
			for i in range(slots.size()):
				if (slots[i] as Vector2).distance_to(want) <= 0.01:
					return i
	return 0


func door_slot_index(room_id: String) -> int:
	var slots := door_slots(room_id)
	if slots.is_empty():
		return -1
	var state: Dictionary = run.get("door_state", {})
	var entry: Variant = state.get(room_id, {})
	if entry is Dictionary:
		var idx := int((entry as Dictionary).get("index", -1))
		if idx >= 0 and idx < slots.size():
			return idx
	return door_default_index(room_id)


func door_slot(room_id: String) -> Vector2:
	var slots := door_slots(room_id)
	var idx := door_slot_index(room_id)
	if idx < 0 or idx >= slots.size():
		return Vector2.ZERO
	return slots[idx]


func door_exit_count(room_id: String) -> int:
	var state: Dictionary = run.get("door_state", {})
	var entry: Variant = state.get(room_id, {})
	if entry is Dictionary:
		return int((entry as Dictionary).get("exits", 0))
	return 0


func door_hash(seed_v: int, room_id: String, exits: int) -> int:
	# Hash aritmético próprio (LCG) em vez de hash(): determinístico entre
	# versões do engine e independente da implementação interna de Variant.
	var h := seed_v & 0x7fffffff
	for i in range(room_id.length()):
		h = (h * 1103515245 + room_id.unicode_at(i) + 12345) & 0x7fffffff
	h = (h * 1103515245 + exits * 97 + 12345) & 0x7fffffff
	return h


func next_door_index(seed_v: int, room_id: String, exits: int, current: int, count: int) -> int:
	if count <= 1:
		return 0
	var idx := posmod(door_hash(seed_v, room_id, exits), count - 1)
	if idx >= current:
		idx += 1
	return clampi(idx, 0, count - 1)


## Muda a porta da sala ao SAIR dela. Determinístico por (door_seed, sala,
## número de saídas); nunca devolve o slot atual. Persiste no save.
func rotate_room_door(room_id: String) -> int:
	var slots := door_slots(room_id)
	if slots.size() < 2:
		return door_slot_index(room_id)
	var state: Dictionary = run.get("door_state", {})
	var entry: Dictionary = {}
	if state.get(room_id) is Dictionary:
		entry = (state[room_id] as Dictionary).duplicate()
	var current := door_slot_index(room_id)
	var exits := int(entry.get("exits", 0)) + 1
	var seed_v := int(run.get("door_seed", run.get("seed", START_SEED)))
	var idx := next_door_index(seed_v, room_id, exits, current, slots.size())
	entry["index"] = idx
	entry["exits"] = exits
	state[room_id] = entry
	run["door_state"] = state
	save_game(true)
	return idx


func _fresh_run(seed_value: int) -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"seed": seed_value,
		"started_at": Time.get_unix_time_from_system(),
		"playtime": 0.0,
		"doors": {},          # door_id -> true quando a sala já foi visitada
		"answers": {},        # question_id -> resposta correta dada
		"notes": [],          # ids de notas encontradas
		"clues": [],          # C1: pistas/suspeitas descobertas {id,layer,text,source,target}
		"fuse_cells": [],     # C2: células sorteadas dos 3 fusíveis no labirinto do 6 [[r,c]...]
		"objective_log": [],  # C1: histórico do objetivo corrente por passo
		"inventory": [],      # ids de itens
		"flags": {},          # flags narrativas
		"checkpoint": {},      # {door: id} ou {spawn: true}
		"deaths": 0,
		"floor": 0,
		"elevator_unlocked": false,
		"floor7_visited": false,
		# Portas móveis do Lote 2: room_id -> {index, exits}. door_seed é a
		# seed persistida que escolhe o próximo slot de forma determinística.
		"door_seed": seed_value,
		"door_state": {},
		"story_step": 0,
		"room_plans": {},      # plantas baixas vistas (mapa multilayer)
		"maze_floor": -2,      # andar do labirinto atual (-2 = B2 fixo; N = gerado)
		"run_saves": [],       # pontos de rebobinar da run (um por objetivo)
		"mission_hints": {},   # F3: nível de dica revelado por missão {id: 0..3}
	}


func new_run(seed_value: int = -1) -> void:
	var s := seed_value
	if s < 0:
		s = int(Time.get_unix_time_from_system()) & 0x7fffffff
	run = _fresh_run(s)
	room_plans = {}
	run_saves = []
	in_game = true
	current_room = ""
	current_door = ""
	has_save = false
	_last_objective_key = _objective_key()
	# O jogo só grava save quando o jogador conclui um objetivo.
	state_changed.emit()
	progress_changed.emit()


func load_run(path: String = SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		has_save = false
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = parsed
	var v := int(d.get("version", 0))
	if v < MIN_SAVE_VERSION or v > SAVE_VERSION:
		# saves anteriores ao formato 2 não têm como ser recuperados sem
		# inventar estado; começa limpo em vez de quebrar.
		has_save = false
		return false
	# Atualização do jogo: o save antigo é preservado em .v<N>.bak antes de migrar.
	if v < SAVE_VERSION and path == SAVE_PATH:
		var bak := SAVE_PATH + ".v%d.bak" % v
		if not FileAccess.file_exists(bak):
			var dd := DirAccess.open("user://")
			if dd != null:
				dd.copy(SAVE_PATH, bak)
	d = migrate_run(d)
	run = _fresh_run(int(d.get("seed", START_SEED)))
	for k: String in run.keys():
		if d.has(k):
			run[k] = d[k]
	room_plans = {}
	if typeof(run.get("room_plans")) == TYPE_DICTIONARY:
		for pk in (run["room_plans"] as Dictionary).keys():
			room_plans[str(pk)] = run["room_plans"][pk]
	run_saves = []
	var saved_list: Variant = run.get("run_saves", [])
	if saved_list is Array:
		for e in saved_list:
			if e is Dictionary:
				run_saves.append(e)
	# R0: estado físico persistente (WorldState) + migração das flags antigas
	var wso := get_node_or_null("/root/WorldState")
	if not (run.get("world_state") is Dictionary):
		run["world_state"] = {}
	if wso != null:
		wso.from_dict(run.get("world_state", {}))
		var mig_flags: Dictionary = run.get("flags", {}) if run.get("flags") is Dictionary else {}
		wso.migrate_legacy(mig_flags, v)
		run["world_state"] = wso.to_dict()
	_last_objective_key = _objective_key()
	in_game = true
	has_save = true
	state_changed.emit()
	progress_changed.emit()
	return true


## Chave do progresso de objetivos: muda quando um objetivo é concluído
## (o passo da história avança ou o texto do objetivo muda).
func _objective_key() -> String:
	return "%d|%s" % [story_step(), current_objective()]


## Verifica se o jogador acabou de concluir um objetivo. Se sim, grava o save
## e cria um ponto de rebobinar desta run. Retorna true quando salvou.
func check_objective_save() -> bool:
	if not in_game or save_disabled or story_bypass:
		return false
	var key := _objective_key()
	if _last_objective_key == "":
		_last_objective_key = key
		return false
	if key == _last_objective_key:
		return false
	_last_objective_key = key
	record_objective_save()
	return true


## Grava o save com um snapshot do estado atual e registra o ponto de rebobinar.
func record_objective_save(label := "OBJETIVO CONCLUÍDO") -> int:
	if save_disabled or not in_game:
		return -1
	var snap: Dictionary = run.duplicate(true)
	snap.erase("run_saves")
	snap["saved_at"] = Time.get_unix_time_from_system()
	# a22: a sala/andar onde o objetivo foi concluído — é para cá que o jogador
	# renasce ao morrer (saves antigos não têm estes campos; ver last_save_room).
	var snap_flags: Dictionary = run.get("flags", {}) if run.get("flags") is Dictionary else {}
	var entry := {
		"index": run_saves.size(),
		"step": story_step(),
		"label": label,
		"objective": current_objective(),
		"saved_at": float(snap.get("saved_at", Time.get_unix_time_from_system())),
		"playtime": float(run.get("playtime", 0.0)),
		"room": str(snap_flags.get("location", "")),
		"floor": current_floor(),
		"snapshot": snap,
	}
	run_saves.append(entry)
	run["run_saves"] = run_saves
	save_game(true)
	objective_saved.emit(label, str(entry["objective"]), int(entry["index"]))
	return int(entry["index"])


## Lista leve (sem os snapshots) dos saves desta run para o menu de rebobinar.
func get_run_saves() -> Array:
	var out: Array = []
	for i in range(run_saves.size()):
		var e: Variant = run_saves[i]
		if not (e is Dictionary):
			continue
		var d: Dictionary = e
		out.append({
			"index": i,
			"step": int(d.get("step", 0)),
			"label": str(d.get("label", "OBJETIVO CONCLUÍDO")),
			"objective": str(d.get("objective", "")),
			"saved_at": float(d.get("saved_at", 0.0)),
			"playtime": float(d.get("playtime", 0.0)),
		})
	return out


## Rebobinar a run para o save de um objetivo anterior (índice de get_run_saves).
func rewind_to_run_save(index: int) -> bool:
	if index < 0 or index >= run_saves.size():
		return false
	var e: Variant = run_saves[index]
	if not (e is Dictionary):
		return false
	var snap_v: Variant = (e as Dictionary).get("snapshot", null)
	if not (snap_v is Dictionary):
		return false
	var snap: Dictionary = snap_v
	var keep: Array = run_saves.slice(0, index)
	var restored: Dictionary = _fresh_run(int(snap.get("seed", START_SEED)))
	for k: String in restored.keys():
		if snap.has(k):
			restored[k] = snap[k]
	restored["version"] = SAVE_VERSION
	run = restored
	run_saves = keep
	run["run_saves"] = run_saves
	room_plans = {}
	if run.get("room_plans") is Dictionary:
		for pk in (run["room_plans"] as Dictionary).keys():
			room_plans[str(pk)] = run["room_plans"][pk]
	_last_objective_key = _objective_key()
	if in_game and not save_disabled:
		save_game(true)
	state_changed.emit()
	progress_changed.emit()
	return true


## a22 — sala do último save: onde o último objetivo foi concluído. É para
## essa sala que o jogador renasce ao morrer (e no "voltar ao último ponto").
## Retrocompatível com saves antigos: entradas de run_saves sem "room" caem na
## location gravada no snapshot e, quando o save foi feito dentro do labirinto,
## na sala do andar salvo (maze_floor/floor). Sem nenhum ponto de rebobinar,
## vale a última sala concluída da história (coerente com o progresso); "" se
## ainda não há progresso (o Main cai para o corredor, o início do jogo).
func last_save_room() -> String:
	if not run_saves.is_empty():
		var e: Variant = run_saves[run_saves.size() - 1]
		if e is Dictionary:
			var d: Dictionary = e
			var room := str(d.get("room", ""))
			if _is_save_room(room):
				return room
			var snap_v: Variant = d.get("snapshot", null)
			if snap_v is Dictionary:
				var snap: Dictionary = snap_v
				var sflags: Variant = snap.get("flags", {})
				if sflags is Dictionary:
					room = str((sflags as Dictionary).get("location", ""))
					if _is_save_room(room):
						return room
				var fl := int(snap.get("maze_floor", -2)) if room == "labirinto" else int(snap.get("floor", -1))
				var derived := location_for_floor(fl)
				if _is_save_room(derived):
					return derived
		return ""
	var order := story_order()
	var step := story_step()
	if step > 0 and not order.is_empty():
		var last := str(order[clampi(step - 1, 0, order.size() - 1)])
		if _is_save_room(last):
			return last
	return ""


## Sala de verdade: não vazia, não o labirinto e com andar próprio.
func _is_save_room(room: String) -> bool:
	return room != "" and room != "labirinto" and floor_for_location(room) != -99


## a22 — devolve a run ao estado do último save (objetivos, itens, flags,
## mundo) SEM descartar o ponto de rebobinar. É o que o renascer faz: volta
## para a sala do save com o estado daquele momento. Mortes e tempo jogado
## são cumulativos e não voltam atrás.
func restore_last_save() -> bool:
	if run_saves.is_empty():
		return false
	var e: Variant = run_saves[run_saves.size() - 1]
	if not (e is Dictionary):
		return false
	var snap_v: Variant = (e as Dictionary).get("snapshot", null)
	if not (snap_v is Dictionary):
		return false
	var snap: Dictionary = snap_v
	var keep: Array = run_saves.duplicate(true)
	var deaths_now := int(run.get("deaths", 0))
	var playtime_now := float(run.get("playtime", 0.0))
	var restored: Dictionary = _fresh_run(int(snap.get("seed", START_SEED)))
	for k: String in restored.keys():
		if snap.has(k):
			var v: Variant = snap[k]
			restored[k] = v.duplicate(true) if (v is Dictionary or v is Array) else v
	restored["version"] = SAVE_VERSION
	restored["deaths"] = maxi(deaths_now, int(restored.get("deaths", 0)))
	restored["playtime"] = maxf(playtime_now, float(restored.get("playtime", 0.0)))
	restored["run_saves"] = keep
	run = restored
	run_saves = keep
	room_plans = {}
	if run.get("room_plans") is Dictionary:
		for pk in (run["room_plans"] as Dictionary).keys():
			room_plans[str(pk)] = run["room_plans"][pk]
	var wso := get_node_or_null("/root/WorldState")
	if wso != null:
		wso.from_dict(run.get("world_state", {}) if run.get("world_state") is Dictionary else {})
	_last_objective_key = _objective_key()
	if in_game and not save_disabled:
		save_game(true)
	state_changed.emit()
	progress_changed.emit()
	return true


## Migração pura e testável (sem disco). Recebe o dicionário lido do save e
## devolve um save no formato atual:
## - andar -3 (corredor antigo) vira 0 ou o andar da location;
## - andar -2 com uma sala (não labirinto) vira o andar dessa sala;
## - elevator_floor -3 vira 0; -2 continua -2 quando o elevador está no
##   labirinto (que é uma camada legítima no formato novo);
## - door_seed/door_state/story_step/version são preenchidos;
## - chaves desconhecidas são preservadas e a função é idempotente.
func migrate_run(d: Dictionary) -> Dictionary:
	var out: Dictionary = d.duplicate(true)
	if not (out.get("flags") is Dictionary):
		out["flags"] = {}
	var flags: Dictionary = out["flags"]
	var loc := str(flags.get("location", ""))
	var old_floor := int(out.get("floor", 0))
	if old_floor == -3:
		var mapped_old := floor_for_location(loc)
		out["floor"] = mapped_old if mapped_old != -99 else 0
	elif old_floor == -2 and loc != "" and loc != "labirinto":
		var mapped := floor_for_location(loc)
		if mapped != -99:
			out["floor"] = mapped
	var old_lift := int(out.get("elevator_floor", -99))
	if old_lift == -3:
		out["elevator_floor"] = 0
	if not out.has("seed"):
		out["seed"] = START_SEED
	if not out.has("door_seed"):
		out["door_seed"] = int(out.get("seed", START_SEED))
	if not (out.get("door_state") is Dictionary):
		out["door_state"] = {}
	if not out.has("story_step"):
		out["story_step"] = 0
	if int(d.get("version", 0)) < SAVE_VERSION:
		_migrate_legacy_story(out, flags, loc)
	out["version"] = SAVE_VERSION
	return out


## Saves v2 podem estar em uma sala posterior com só `map_taken` (os flags de
## história nasceram depois). Reconstrói o progresso anterior à sala atual,
## sem marcar a sala atual como concluída e sem apagar itens existentes.
func _migrate_legacy_story(out: Dictionary, flags: Dictionary, loc: String) -> void:
	var rank := STORY_FALLBACK.find(loc)
	if rank <= 0:
		return
	if flags.has("office_note_read") or flags.has("drawer_open") or flags.has("archive_box_open") or flags.has("music_box_open") or flags.has("candles_done") or flags.has("valves_done") or flags.has("memory_done"):
		return
	var inv: Array = out.get("inventory", [])
	if not (inv is Array):
		inv = []
	var add_item := func(item: String) -> void:
		if not inv.has(item):
			inv.append(item)
	var prior := STORY_FALLBACK.slice(0, rank)
	for step in prior:
		match str(step):
			"corredor":
				flags["map_taken"] = true
				flags["elevator_used"] = true
			"escritorio":
				flags["office_note_read"] = true
			"achados":
				flags["drawer_open"] = true
				flags["knows_perdicao"] = true
				flags["archive_open"] = true
				flags["eo06_solved"] = true
				for item in ["chave_fenda", "grampo_oribela", "caderno", "fita_02"]:
					add_item.call(item)
			"arquivo":
				flags["archive_box_open"] = true
				flags["cabinet_open"] = true
				for item in ["armario_key", "fusivel_1", "fusivel_3", "recibo_jerico", "foto_polaroid"]:
					add_item.call(item)
			"enfermaria":
				flags["music_box_open"] = true
				add_item.call("fusivel_2")
			"capela":
				flags["candles_done"] = true
				flags["cabo_taken"] = true
				add_item.call("cabo_valvula")
			"maquinas":
				flags["fuses_inserted"] = true
				flags["valves_done"] = true
			"quarto":
				flags["memory_done"] = true
	if loc == "arquivo":
		flags["archive_open"] = true
	if loc == "escritorio":
		flags["elevator_used"] = true
	out["inventory"] = inv
	out["flags"] = flags


func save_game(force: bool = false) -> void:
	if save_disabled:
		return
	if not in_game:
		return
	var now := Time.get_ticks_msec()
	if not force and now - _last_save_msec < 1200:
		return
	_last_save_msec = now
	run["story_step"] = story_step()
	run["saved_at"] = Time.get_unix_time_from_system()
	run["room_plans"] = room_plans
	# R0: espelha o estado físico (WorldState) no save antes de serializar
	var wso := get_node_or_null("/root/WorldState")
	if wso != null:
		run["world_state"] = wso.to_dict()
	# Grava em .tmp e troca de uma vez: fechar o jogo no meio nunca corrompe o save.
	var tmp_path := SAVE_PATH + ".tmp"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_warning("Não consegui abrir o save: %s" % SAVE_PATH)
		return
	f.store_string(JSON.stringify(run, "\t"))
	f.close()
	var dir := DirAccess.open("user://")
	if dir == null:
		return
	if FileAccess.file_exists(SAVE_PATH):
		dir.copy(SAVE_PATH, SAVE_PATH + ".prev")
		dir.remove(SAVE_PATH)
	dir.rename(tmp_path, SAVE_PATH)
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
	# arquivos antigos só tinham as chaves v2: espelha uma na outra
	for k: String in SETTING_ALIASES.keys():
		if d.has(k) and not d.has(SETTING_ALIASES[k]):
			settings[SETTING_ALIASES[k]] = settings[k]
	# config antiga (fullscreen sem window_mode, sem "keys"...) ganha o que falta
	SettingsApply.migrate(settings)


func get_setting(key: String, fallback: Variant = null) -> Variant:
	if settings.has(key):
		return settings[key]
	return fallback


## Define, espelha aliases, salva em user://dreammaze_settings.json (nunca no save
## real), reaplica e avisa a UI. `persist=false` só em teste.
func set_setting(key: String, value: Variant, persist := true) -> void:
	settings[key] = value
	if SETTING_ALIASES.has(key):
		settings[SETTING_ALIASES[key]] = value
	# espelha fullscreen ↔ window_mode, expande a predefinição de qualidade e
	# marca "personalizado" quando um item de renderização muda à mão
	SettingsApply.after_set(self, key)
	if persist:
		save_settings()
	settings_changed.emit()


func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(settings, "	"))
	f.close()


## Aplica TODAS as opções ao motor (som, tela, renderização, câmera, teclas).
## A lógica mora em scripts/asfitas/settings_apply.gd; em QA offscreen a janela
## não é tocada (qa_lock_window).
func apply_settings() -> void:
	SettingsApply.apply(self)


## "Restaurar padrões": tudo volta ao de fábrica, menos o boot já visto.
func reset_settings() -> void:
	var seen := bool(settings.get("boot_seen", false))
	settings = DEFAULTS.duplicate(true)
	settings["boot_seen"] = seen
	save_settings()
	apply_settings()
	settings_changed.emit()


## Remapeia uma ação (tecla física). Recusa teclas reservadas (Esc) e teclas já
## usadas por outra ação — sem conflito duplicado. Persiste em settings["keys"].
func set_keybind(action: String, keycode: int) -> bool:
	if keycode <= 0 or keycode in SettingsApply.RESERVED_KEYS:
		return false
	if SettingsApply.key_conflict(action, keycode) != "":
		return false
	var keys: Dictionary = settings.get("keys", {})
	keys[action] = keycode
	settings["keys"] = keys
	save_settings()
	settings_changed.emit()
	return true


func reset_keybinds() -> void:
	settings["keys"] = {}
	save_settings()
	settings_changed.emit()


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
	sync_clues()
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


func remove_item(item_id: String) -> bool:
	var inv: Array = run.get("inventory", [])
	if not (item_id in inv):
		return false
	inv.erase(item_id)
	run["inventory"] = inv
	save_game(true)
	progress_changed.emit()
	return true


func set_flag(key: String, value: Variant = true) -> void:
	var flags: Dictionary = run.get("flags", {})
	flags[key] = value
	run["flags"] = flags
	sync_clues()
	save_game(true)
	progress_changed.emit()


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

## ---------------------------------------------------------------------------
## C1 (Capítulo 1 "A Noite de Carlito") — missões por descoberta.
## O objetivo legado (current_objective) continua igual para story/mission-test;
## em cima dele este sistema registra a PERGUNTA (gancho), as PISTAS achadas no
## mundo por flag e as SUSPEITAS derivadas. Tudo mora em run["clues"], então
## acompanha save, rebobinar e reset. Aberto pelo jogador em [J].
## ---------------------------------------------------------------------------
const MAIN_QUESTION := "O QUE ACONTECEU COM CARLITO NA NOITE DE 13 DE DEZEMBRO?"

const CLUE_DEFS := [
	{"id": "mapa", "flag": "map_taken", "text": "O mapa do prédio marca o Escritório de Linus no andar 1.", "source": "planta do corredor", "target": "Escritório (1)"},
	{"id": "bilhete_glados", "flag": "office_note_read", "text": "O bilhete de Glados diz que a chave do armário de Linus foi levada aos Achados e Perdidos — e avisa: não confie no que o guia da expedição lembra.", "source": "bilhete de Glados", "target": "Achados e Perdidos (2)"},
	{"id": "laptop", "flag": "laptop_open", "text": "Um e-mail de Linus: a caldeira do andar 6 vai matar alguém. O diagrama das válvulas está no laptop.", "source": "laptop do Escritório", "target": "Sala de Máquinas (6)"},
	{"id": "calendario", "flag": "saw_calendar", "text": "O calendário do Escritório está marcado em 12/07 — o mesmo par de dígitos da gaveta dos Achados.", "source": "calendário", "target": "Achados e Perdidos (2)"},
	{"id": "gaveta", "flag": "drawer_open", "text": "A gaveta 0712 guardava a chave de fenda e um caderno: a chave do armário está no Arquivo, caixa 13.", "source": "gaveta 0712", "target": "Arquivo Morto (3)"},
	{"id": "arquivo", "flag": "archive_box_open", "text": "A caixa 13 contém uma fita VHS sem etiqueta; as gavetas C-01 a C-13 estão quase todas vazias.", "source": "caixa 13", "target": "VCR do Arquivo"},
	{"id": "perdicao", "flag": "knows_perdicao", "text": "A oração AGALEON · PIEDADE · PERDICAO está riscada na parede do labirinto do andar 3 — PERDICAO abre o painel/porta do Arquivo e a gaveta 03.", "source": "parede do labirinto (andar 3)", "target": "Arquivo Morto"},
	{"id": "armario", "flag": "cabinet_open", "text": "O diário de Linus no armário: ele tirou os três fusíveis da caldeira e escondeu pelo andar 6, marcando na planta da Sala de Máquinas.", "source": "diário no armário do Escritório", "target": "Sala de Máquinas (6)"},
	{"id": "caixa_musica", "flag": "music_box_open", "text": "A caixa de música da Enfermaria toca cinco notas na ordem 3-1-4-2-5.", "source": "caixa de música", "target": "Capela (5)"},
	{"id": "foto", "flag": "saw_photo_year", "text": "A Polaroid é de cinco pessoas; Oribela está no canto, sorrindo, e o verso traz uma data.", "source": "foto Polaroid", "target": "bancada do Quarto?"},
	{"id": "velas", "flag": "candles_done", "text": "As velas da Capela obedecem à ordem AGALEON → PIEDADE → PERDIÇÃO.", "source": "altar da Capela", "target": "confessionário"},
	{"id": "cabo", "flag": "cabo_taken", "text": "O cabo de válvula estava atrás do altar da Capela.", "source": "Capela", "target": "Sala de Máquinas (6)"},
	{"id": "abrigo", "flag": "chapel_safe_room", "text": "A nota de Linus no confessionário: a Capela é o único lugar onde ele não entra — abrigo seguro.", "source": "confessionário da Capela", "target": "Capela (5)"},
	{"id": "fusivel", "flag": "fuses_inserted", "text": "Os três fusíveis foram achados no labirinto do andar 6 — F1 na caixa de passagem parafusada, F2 no cano escuro (só com visão noturna), F3 no nicho da rota do Drifter — e voltaram ao painel da Sala de Máquinas.", "source": "labirinto do andar 6", "target": "alavanca das máquinas"},
	{"id": "energia", "flag": "valves_done", "text": "As válvulas na ordem C → A → B religaram a energia do prédio.", "source": "Sala de Máquinas", "target": "elevador de carga"},
	{"id": "poco", "flag": "poco_carga_done", "text": "As três etapas do poço de carga destravaram a plataforma do elevador de carga.", "source": "Poço de carga", "target": "plataforma de descida"},
	{"id": "queda", "flag": "elevator_fallen", "text": "Quando o gerador ligou, o elevador principal rangeu e o cabo arrebentou: a cabine ficou presa. O caminho agora é o elevador de carga.", "source": "Sala de Máquinas", "target": "elevador de carga"},
	{"id": "fita02", "flag": "washer_done", "text": "A FITA 02 — O. NARCISO estava dentro da máquina de lavar: lençóis com sangue e macacões com o nome Jericó.", "source": "Lavanderia (8)", "target": "Quarto? (9)"},
	{"id": "memoria", "flag": "memory_done", "text": "Os três encaixes da bancada do Quarto? revelaram a memória — a parede deslizou para a Crisálida.", "source": "bancada do Quarto?", "target": "Crisálida (10)"},
	{"id": "crisalida", "flag": "tape01_done", "text": "A Crisálida se abriu: o que restou de Carlito estava lá dentro desde aquela noite.", "source": "Crisálida", "target": "final"},
]

const SUSPICION_DEFS := [
	{"id": "sus_lynnus", "needs": ["bilhete_glados", "laptop"], "text": "Linus sabia que a caldeira era um perigo — e sumiu antes de consertá-la."},
	{"id": "sus_carlito", "needs": ["mapa", "calendario"], "text": "Carlito passou pelo Escritório e pelos Achados pouco antes da meia-noite."},
	{"id": "sus_oribela", "needs": ["foto", "fita02"], "text": "Alguém escondeu a fita da Oribela dentro da Lavanderia: ela passou por este prédio."},
	{"id": "sus_arquivo", "needs": ["arquivo", "perdicao"], "text": "Alguém escondeu uma fita sem etiqueta na caixa 13 e ainda escreveu a senha nas paredes."},
	{"id": "sus_safe", "needs": ["velas", "cabo"], "text": "A Capela foi usada como esconderijo: velas apagadas em ordem e um cabo atrás do altar."},
	{"id": "sus_energia", "needs": ["fusivel", "energia"], "text": "A falta de energia não foi acidente: os fusíveis foram retirados do labirinto do 6."},
	{"id": "sus_quarto", "needs": ["fita02", "memoria"], "text": "O caminho até o Quarto? só aparece depois da Lavanderia e da fita 02."},
]


func main_question() -> String:
	return MAIN_QUESTION


func get_clues(layer := "") -> Array:
	var out: Array = []
	for c in run.get("clues", []):
		if typeof(c) != TYPE_DICTIONARY:
			continue
		if layer == "" or str(c.get("layer", "")) == layer:
			out.append(c)
	return out


func get_objectives() -> Array:
	return run.get("objective_log", []) if run.get("objective_log", []) is Array else []


## Atualiza pistas (flags) e suspeitas (combinações) sem duplicar. Idempotente;
## chamado por set_flag/add_note e ao abrir o diário. Não grava save sozinho.
func sync_clues() -> int:
	if run.is_empty():
		return 0
	var clues: Array = run.get("clues", [])
	if not (clues is Array):
		clues = []
	var have := {}
	for c in clues:
		if typeof(c) == TYPE_DICTIONARY:
			have[str(c.get("id", ""))] = true
	var added := 0
	for d in CLUE_DEFS:
		var id := str(d.get("id", ""))
		if id == "" or have.has(id):
			continue
		if not bool(get_flag(str(d.get("flag", "")), false)):
			continue
		clues.append({"id": id, "layer": "pista", "text": str(d.get("text", "")), "source": str(d.get("source", "")), "target": str(d.get("target", ""))})
		have[id] = true
		added += 1
	for d in SUSPICION_DEFS:
		var id2 := str(d.get("id", ""))
		if id2 == "" or have.has(id2):
			continue
		var ok := true
		for need in d.get("needs", []):
			if not have.has(str(need)):
				ok = false
				break
		if not ok:
			continue
		clues.append({"id": id2, "layer": "suspeita", "text": str(d.get("text", "")), "source": "dedução", "target": ""})
		have[id2] = true
		added += 1
	run["clues"] = clues
	if not story_bypass:
		var obj := current_objective()
		if obj != "":
			var log: Array = get_objectives()
			if log.is_empty() or str((log[log.size() - 1] as Dictionary).get("objective", "")) != obj:
				log.append({"step": story_step(), "objective": obj, "room": str(get_flag("location", ""))})
				while log.size() > 40:
					log.pop_front()
				run["objective_log"] = log
	return added

# ---------------------------------------------------------------- C7 — FITA 01
## Fita picotada em 7 trechos: cada trecho destravado por um marco da noite.
const FITA01_TRECHOS: Array = [
	{"n": 1, "text": "A filmadora liga sozinha no chão do labirinto B2. Alguém respira perto do microfone."},
	{"n": 2, "text": "O corredor de serviço e o primeiro elevador: o painel aceso, a porta fechando atrás."},
	{"n": 3, "text": "Os Achados e Perdidos: a gaveta 0712 se abre e o caderno de transferências aparece."},
	{"n": 4, "text": "O Arquivo Morto: a caixa 13 e o VCR mostram uma fita que não devia existir."},
	{"n": 5, "text": "A Enfermaria e a Capela: uma caixa de música e uma vela acesa por outra mão."},
	{"n": 6, "text": "A Sala de Máquinas: as três válvulas fecham, o gerador liga e o elevador principal cai."},
	{"n": 7, "text": "O Quarto?: a parede atrás da bancada se abre. A fita termina antes de mostrar quem entra."},
]

func fita01_trecho_open(i: int) -> bool:
	if i <= 0:
		return true
	match i:
		1: return bool(Game.run.get("elevator_unlocked", false)) or bool(Game.get_flag("mapa_taken", false)) or Game.has_item("mapa")
		2: return bool(Game.get_flag("drawer_open", false))
		3: return bool(Game.get_flag("archive_open", false)) or bool(Game.get_flag("archive_box_open", false))
		4: return bool(Game.get_flag("music_box_open", false)) or bool(Game.get_flag("chapel_safe_room", false))
		5: return bool(Game.get_flag("valves_done", false))
		6: return bool(Game.get_flag("memory_done", false)) or bool(Game.get_flag("calha_open", false)) or bool(Game.get_flag("cs13_seen", false))
	return false


func fita01_unlocked_count() -> int:
	var n := 0
	for i in range(FITA01_TRECHOS.size()):
		if fita01_trecho_open(i):
			n += 1
	return n
