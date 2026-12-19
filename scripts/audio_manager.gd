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
		add_child(p)
		_ui_pool.append(p)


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


func play_sfx(file: String, volume_db := -8.0, pitch := 1.0) -> void:
	var path := file
	if not path.begins_with("res://"):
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
