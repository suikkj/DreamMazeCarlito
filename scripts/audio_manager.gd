extends Node
## Autoload de áudio: mapeamento de sliders, pool de UI e duck de música.
## O layout de buses vive em audio_bus_layout.tres; este nó só opera sobre ele.

const UI_POOL_SIZE := 4

var _ui_pool: Array[AudioStreamPlayer] = []


func _ready() -> void:
	for i in UI_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = &"UI"
		p.volume_db = -6.0
		# a UI precisa soar também com a árvore pausada (menu de pausa)
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_ui_pool.append(p)
	# SFX de UI global: todo botão/campo/slider que entra na árvore ganha som
	get_tree().node_added.connect(_on_node_added)


func set_bus_linear(bus_name: StringName, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var gain := clampf(value, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, gain <= 0.0)
	AudioServer.set_bus_volume_linear(idx, gain * gain)


func play_ui(stream: AudioStream, volume_db: float = -6.0) -> void:
	if stream == null:
		return
	for p in _ui_pool:
		if not p.playing:
			p.stream = stream
			p.volume_db = volume_db
			p.play()
			return
	var first := _ui_pool[0]
	first.stream = stream
	first.volume_db = volume_db
	first.play()


func duck_music(on: bool, duration: float = 0.25) -> void:
	var idx := AudioServer.get_bus_index(&"MusicDuck")
	if idx < 0:
		return
	var target := -12.0 if on else 0.0
	var from := AudioServer.get_bus_volume_db(idx)
	var tw := create_tween()
	tw.tween_method(
		func(db: float) -> void: AudioServer.set_bus_volume_db(idx, db),
		from,
		target,
		duration
	)


## ---- porta trancada (pedido a09): três variações sintetizadas no SoundCraft ----
## `play_sfx("door_locked")` sorteia uma das três (sem repetir a mesma duas vezes seguidas) e varia
## levemente o tom (±2,5 %); qualquer outro `file` toca o arquivo pedido, como antes.
const DOOR_LOCKED_VARIANTS := ["door_locked", "door_locked_b", "door_locked_c"]
## O som novo é grave e curto: no mesmo pico (−3 dBFS) mede ~15 LU menos que o antigo (EBU R128,
## que pesa o agudo). +8 dB mantém o baque pesado no mix sem estourar (pico em −5 dBFS com o
## volume −10 dos chamadores; −10+8 = −2 dB).
const DOOR_LOCKED_GAIN_DB := 8.0
var _door_locked_last := ""
## QA (fase `som_porta`): último arquivo resolvido em play_sfx e quantas vezes cada um tocou.
var sfx_last := ""
var sfx_counts: Dictionary = {}


func sfx_reset() -> void:
	sfx_last = ""
	sfx_counts.clear()


## variações de porta trancada que existem de fato (para o sorteio e para o QA).
func door_locked_variants() -> Array:
	var out: Array = []
	for v in DOOR_LOCKED_VARIANTS:
		if ResourceLoader.exists("res://assets/audio/%s.ogg" % v):
			out.append(v)
	return out


func _pick_door_locked() -> String:
	var avail: Array = []
	for v in DOOR_LOCKED_VARIANTS:
		if v != _door_locked_last and ResourceLoader.exists("res://assets/audio/%s.ogg" % v):
			avail.append(v)
	if avail.is_empty():
		return DOOR_LOCKED_VARIANTS[0]
	var pick: String = avail[randi() % avail.size()]
	_door_locked_last = pick
	return pick


func play_sfx(file: String, volume_db := -8.0, pitch := 1.0) -> void:
	var path := file
	if not path.begins_with("res://"):
		if file == "door_locked":
			file = _pick_door_locked()
			pitch *= randf_range(0.975, 1.025)
			volume_db += DOOR_LOCKED_GAIN_DB
		path = "res://assets/audio/%s.ogg" % file
		if not ResourceLoader.exists(path):
			path = "res://assets/audio/%s.wav" % file
	if not ResourceLoader.exists(path):
		return
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.stream = load(path)
	p.volume_db = volume_db
	p.pitch_scale = clampf(pitch, 0.5, 2.0)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	sfx_last = path.get_file().get_basename()
	sfx_counts[sfx_last] = int(sfx_counts.get(sfx_last, 0)) + 1

## ---- SFX de UI global (reforma 20/12/2026, pedido 1 do autor) ----
## `Audio.ui(kind)`: hover | click | back | error | tick (+ KALI-OS, reforma F5: win_open |
## win_close | notify | hdd | chime — refeitos no SoundCraft; receitas em `tools/sfx_specs/*.json`).
## Botões, LineEdit e
## Slider recebem o gancho sozinhos (`node_added`); opt-out com meta `no_ui_sfx`;
## `set_meta("ui_sfx", "back")` troca o som do clique de um botão.
## Volumes relativos (dB no player, bus UI = -6 dB). Os OGGs novos (a01_menu_audio,
## 20/12/2026) são masterizados a −3,5 dBFS de pico: estes valores devolvem a mesma
## hierarquia de antes (hover macio < click firme < error; tick discreto; os_* de fundo).
const UI_SOUNDS := {
	"hover": ["ui_hover", -11.0],
	"click": ["ui_click", -6.0],
	"back": ["ui_clunk", -9.0],
	"error": ["ui_error", -3.0],
	"tick": ["ui_tick", -10.5],
	"win_open": ["os_window_open", -12.0],
	"win_close": ["os_window_close", -11.0],
	"notify": ["os_notify", -8.0],
	"hdd": ["os_hdd", -20.0],
	"chime": ["os_boot_chime", -14.0],
}
const UI_GAP_MS := {"hover": 55, "click": 40, "back": 80, "error": 120, "tick": 28, "win_open": 60, "win_close": 60, "notify": 500, "hdd": 700, "chime": 1500}
const UI_NAV_ACTIONS := ["ui_up", "ui_down", "ui_left", "ui_right", "ui_focus_next", "ui_focus_prev", "ui_page_up", "ui_page_down"]

## Contadores para QA (fase `ui_sfx`): quantas vezes cada tipo realmente tocou.
var ui_counts: Dictionary = {}
var ui_last_kind := ""
var _ui_streams: Dictionary = {}
var _ui_last_ms: Dictionary = {}


func ui(kind: String) -> void:
	if not UI_SOUNDS.has(kind):
		return
	var now := Time.get_ticks_msec()
	if now - int(_ui_last_ms.get(kind, -1000)) < int(UI_GAP_MS.get(kind, 40)):
		return
	_ui_last_ms[kind] = now
	ui_counts[kind] = int(ui_counts.get(kind, 0)) + 1
	ui_last_kind = kind
	var spec: Array = UI_SOUNDS[kind]
	var s := _ui_stream(str(spec[0]))
	if s != null:
		play_ui(s, float(spec[1]))


func ui_reset() -> void:
	ui_counts.clear()
	ui_last_kind = ""
	_ui_last_ms.clear()


## true se o arquivo de som do tipo existe e carrega (QA).
func ui_stream_ok(kind: String) -> bool:
	return UI_SOUNDS.has(kind) and _ui_stream(str((UI_SOUNDS[kind] as Array)[0])) != null


func _ui_stream(file: String) -> AudioStream:
	if _ui_streams.has(file):
		return _ui_streams[file]
	var path := "res://assets/audio/%s.ogg" % file
	var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
	_ui_streams[file] = s
	return s


func _on_node_added(n: Node) -> void:
	if n.has_meta("_ui_sfx_hooked"):
		return
	if n is BaseButton:
		n.set_meta("_ui_sfx_hooked", true)
		var b := n as BaseButton
		b.mouse_entered.connect(_on_ui_hover.bind(b))
		b.focus_entered.connect(_on_ui_focus.bind(b))
		b.pressed.connect(_on_ui_pressed.bind(b))
	elif n is LineEdit:
		n.set_meta("_ui_sfx_hooked", true)
		(n as LineEdit).text_changed.connect(_on_ui_text.bind(n as LineEdit))
	elif n is Slider:
		n.set_meta("_ui_sfx_hooked", true)
		(n as Slider).value_changed.connect(_on_ui_slider.bind(n as Slider))


func _ui_muted(c: Control) -> bool:
	return c.has_meta("no_ui_sfx") or not c.is_visible_in_tree()


func _on_ui_hover(b: BaseButton) -> void:
	if b.disabled or _ui_muted(b):
		return
	ui("hover")


func _on_ui_focus(b: BaseButton) -> void:
	if b.disabled or _ui_muted(b):
		return
	# só foco por teclado/controle: o foco programático ao abrir uma tela fica mudo
	# e o foco por mouse já tocou no `mouse_entered`
	for a in UI_NAV_ACTIONS:
		if Input.is_action_pressed(a):
			ui("hover")
			return


func _on_ui_pressed(b: BaseButton) -> void:
	if _ui_muted(b):
		return
	ui(str(b.get_meta("ui_sfx", "click")))


func _on_ui_text(_new_text: String, le: LineEdit) -> void:
	if le.has_focus() and not _ui_muted(le):
		ui("tick")


func _on_ui_slider(_value: float, s: Slider) -> void:
	if not _ui_muted(s) and (s.has_focus() or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		ui("tick")


## R8 — reverb por sala: efeito em SFX/Creature/Ambience, parâmetros trocados
## em `set_room_reverb(loc)` (chamado por main._load_location).
var _room_reverb_fx: Array = []
var _room_reverb_ready := false
var current_reverb_room := ""

const ROOM_REVERB := {
	"capela": [0.78, 0.35, 0.30, 0.70],
	"crisalida": [0.66, 0.42, 0.26, 0.80],
	"corredor": [0.48, 0.45, 0.20, 0.70],
	"maquinas": [0.42, 0.30, 0.18, 0.90],
	"enfermaria": [0.38, 0.55, 0.14, 0.60],
	"labirinto": [0.30, 0.60, 0.10, 0.50],
	"quarto": [0.26, 0.60, 0.10, 0.50],
	"escritorio": [0.22, 0.65, 0.08, 0.50],
	"arquivo": [0.16, 0.75, 0.05, 0.40],
}


func _ensure_room_reverb() -> void:
	if _room_reverb_ready:
		return
	_room_reverb_ready = true
	for bus_name in [&"SFX", &"Creature", &"Ambience"]:
		var idx := AudioServer.get_bus_index(bus_name)
		if idx < 0:
			continue
		var fx := AudioEffectReverb.new()
		fx.room_size = 0.25
		fx.damping = 0.55
		fx.wet = 0.08
		fx.dry = 1.0
		fx.spread = 0.6
		fx.predelay_msec = 20.0
		AudioServer.add_bus_effect(idx, fx)
		_room_reverb_fx.append(fx)


func set_room_reverb(room: String) -> void:
	_ensure_room_reverb()
	var vals: Array = ROOM_REVERB.get(room, ROOM_REVERB["labirinto"])
	for f: Variant in _room_reverb_fx:
		if f is AudioEffectReverb:
			var rv := f as AudioEffectReverb
			rv.room_size = float(vals[0])
			rv.damping = float(vals[1])
			rv.wet = float(vals[2])
			rv.spread = float(vals[3])
			rv.dry = 1.0
	current_reverb_room = room

## R8 — oclusão simples do Drifter: filtro passa-baixa no bus Creature quando
## uma parede (layer 1) fica entre o jogador e o Ele; cutoff 850 Hz vs 20 kHz.
var _occlusion_fx: AudioEffectLowPassFilter
var occlusion_blocked := false

func set_occlusion(blocked: bool) -> void:
	_ensure_room_reverb()
	if _occlusion_fx == null:
		var idx := AudioServer.get_bus_index(&"Creature")
		if idx >= 0:
			_occlusion_fx = AudioEffectLowPassFilter.new()
			_occlusion_fx.cutoff_hz = 20000.0
			AudioServer.add_bus_effect(idx, _occlusion_fx)
	if _occlusion_fx != null:
		_occlusion_fx.cutoff_hz = 850.0 if blocked else 20000.0
	occlusion_blocked = blocked

## R8/Audio v2 — ambiência por sala no bus Ambience (loops de ~60 s do pacote v2),
## com crossfade simples na troca de sala.
var _amb_player: AudioStreamPlayer
var _amb_tween: Tween
var current_ambience := ""

const ROOM_AMBIENCE := {
	"capela": "amb_chapel",
	"crisalida": "amb_chrysalis",
	"maquinas": "amb_machine_room",
	"enfermaria": "amb_nursery",
	"labirinto": "amb_maze",
	"corredor": "amb_maze",
	"escritorio": "amb_fluorescent",
	"arquivo": "amb_fluorescent",
	"quarto": "amb_fluorescent",
	"achados": "amb_fluorescent",
}


func set_room_ambience(room: String) -> void:
	var nm: String = "amb_maze" if room.begins_with("floor_") else str(ROOM_AMBIENCE.get(room, "amb_fluorescent"))
	if nm == current_ambience and _amb_player != null and _amb_player.playing:
		return
	var path := "res://assets/audio/%s.ogg" % nm
	if not ResourceLoader.exists(path):
		current_ambience = nm
		return
	if _amb_player == null:
		_amb_player = AudioStreamPlayer.new()
		_amb_player.bus = &"Ambience"
		_amb_player.volume_db = -80.0
		add_child(_amb_player)
	var st: AudioStream = load(path)
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	_amb_player.stream = st
	_amb_player.volume_db = -22.0
	_amb_player.play()
	if _amb_tween != null and _amb_tween.is_valid():
		_amb_tween.kill()
	_amb_tween = create_tween()
	_amb_tween.tween_property(_amb_player, "volume_db", -16.0, 1.0)
	current_ambience = nm


func ambience_playing() -> bool:
	return _amb_player != null and _amb_player.playing and _amb_player.stream != null


## ---- música do elevador (pedido b04_sons_elevador, 20/12/2026) ----
## `elevator_music.ogg` é muzak original (10,909 s = 4 compassos a 88 bpm, loop exato; receita em
## tools/sfx_specs/elevator_music.json). O player é próprio porque a música toca em loop durante a
## viagem e precisa parar no fim; o arquivo continua com loop=false no .import (como music_menu.ogg)
## e o loop é ligado aqui, na carga — mesmo padrão de `Music` e da ambiência por sala.
var _elev_music_player: AudioStreamPlayer
var _elev_music_tween: Tween


func play_elevator_music(volume_db := -15.0) -> AudioStreamPlayer:
	var path := "res://assets/audio/elevator_music.ogg"
	if not ResourceLoader.exists(path):
		return null
	if _elev_music_player == null:
		_elev_music_player = AudioStreamPlayer.new()
		_elev_music_player.bus = &"SFX"
		add_child(_elev_music_player)
	if _elev_music_tween != null and _elev_music_tween.is_valid():
		_elev_music_tween.kill()
	var st: AudioStream = load(path)
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	_elev_music_player.stream = st
	_elev_music_player.volume_db = volume_db
	_elev_music_player.play()
	return _elev_music_player


func stop_elevator_music(fade_s := 0.35) -> void:
	if _elev_music_player == null or not _elev_music_player.playing:
		return
	if _elev_music_tween != null and _elev_music_tween.is_valid():
		_elev_music_tween.kill()
	if fade_s <= 0.0:
		_elev_music_player.stop()
		return
	_elev_music_tween = create_tween()
	_elev_music_tween.tween_property(_elev_music_player, "volume_db", -60.0, fade_s)
	_elev_music_tween.tween_callback(_elev_music_player.stop)


func elevator_music_playing() -> bool:
	return _elev_music_player != null and _elev_music_player.playing
