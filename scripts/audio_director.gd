extends Node
## Direção musical por estado: menu, exploração, sala segura, tensão e caçada.
## Autoload `Music`; as faixas são trocadas com crossfade para não cortar o clima.

const TRACKS := {
	"menu": "res://assets/audio/music_menu.ogg",
	"explore": "res://assets/audio/music_explore.ogg",
	"safe": "res://assets/audio/music_safe.ogg",
	"office": "res://assets/audio/music_office.ogg",
	"tension": "res://assets/audio/music_tension.ogg",
	"chase": "res://assets/audio/music_chase.ogg",
}

var state := ""
var _players: Array[AudioStreamPlayer] = []
var _active := 0
var _fade: Tween
var _stop_tween: Tween
var _target_db := -15.0
var _streams: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "MusicDuck"
		p.volume_db = -80.0
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_players.append(p)
	for key: String in TRACKS:
		var path: String = TRACKS[key]
		if ResourceLoader.exists(path):
			var s: AudioStream = load(path)
			if s is AudioStreamOggVorbis:
				(s as AudioStreamOggVorbis).loop = true
			elif s is AudioStreamWAV:
				var w := s as AudioStreamWAV
				w.loop_mode = AudioStreamWAV.LOOP_FORWARD
				w.loop_begin = 0
				w.loop_end = int(w.get_length() * w.mix_rate)
			_streams[key] = s


func play(next: String, fade := 1.6) -> void:
	if next == state:
		return
	if not _streams.has(next) or _players.is_empty():
		return
	if _fade != null and _fade.is_valid():
		_fade.kill()
	if _stop_tween != null and _stop_tween.is_valid():
		_stop_tween.kill()
	var old := _players[_active]
	var nxt := _players[1 - _active]
	_active = 1 - _active
	state = next
	nxt.stream = _streams[next]
	nxt.volume_db = -80.0
	nxt.play()
	_fade = create_tween().set_parallel(true)
	_fade.tween_property(old, "volume_db", -80.0, maxf(0.12, fade * 0.9))
	_fade.tween_property(nxt, "volume_db", _target_db, fade)
	_stop_tween = create_tween()
	_stop_tween.tween_interval(fade + 0.06)
	_stop_tween.tween_callback(old.stop)


func stop(fade := 0.8) -> void:
	if _fade != null and _fade.is_valid():
		_fade.kill()
	if _stop_tween != null and _stop_tween.is_valid():
		_stop_tween.kill()
	state = ""
	_fade = create_tween().set_parallel(true)
	for p in _players:
		_fade.tween_property(p, "volume_db", -80.0, fade)
	_stop_tween = create_tween()
	_stop_tween.tween_interval(fade + 0.06)
	_stop_tween.tween_callback(func() -> void:
		for p in _players:
			p.stop())


func set_volume(db: float) -> void:
	_target_db = clampf(db, -40.0, 0.0)
	if not _players.is_empty():
		_players[_active].volume_db = _target_db
