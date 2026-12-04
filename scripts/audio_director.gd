extends Node
## Direção musical por estado: menu, exploração, sala segura, tensão e caçada.
## Autoload `Music`; as faixas são trocadas com crossfade para não cortar o clima.

const TRACKS := {
	"menu": "res://assets/audio/music_menu.wav",
	"explore": "res://assets/audio/music_explore.wav",
	"safe": "res://assets/audio/music_safe.wav",
	"office": "res://assets/audio/music_office.wav",
	"tension": "res://assets/audio/music_tension.wav",
	"chase": "res://assets/audio/music_chase.wav",
}

var state := ""
var _player: AudioStreamPlayer
var _fade: Tween
var _target_db := -15.0
var _streams: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = AudioStreamPlayer.new()
	_player.bus = "MusicDuck"
	_player.volume_db = -80.0
	add_child(_player)
	for key: String in TRACKS:
		var path: String = TRACKS[key]
		if ResourceLoader.exists(path):
			var s: AudioStream = load(path)
			if s is AudioStreamWAV:
				var w := s as AudioStreamWAV
				w.loop_mode = AudioStreamWAV.LOOP_FORWARD
				w.loop_begin = 0
				w.loop_end = int(w.get_length() * w.mix_rate)
			_streams[key] = s


func play(next: String, fade := 1.6) -> void:
	if next == state:
		return
	if not _streams.has(next):
		return
	if _fade != null and _fade.is_valid():
		_fade.kill()
	state = next
	_player.stream = _streams[next]
	_player.volume_db = -80.0
	_player.play()
	_fade = create_tween().set_parallel(true)
	_fade.tween_property(_player, "volume_db", _target_db, fade)


func stop(fade := 0.8) -> void:
	if _fade != null and _fade.is_valid():
		_fade.kill()
	state = ""
	_fade = create_tween()
	_fade.tween_property(_player, "volume_db", -80.0, fade)
	_fade.tween_callback(_player.stop)


func set_volume(db: float) -> void:
	_target_db = clampf(db, -40.0, 0.0)
	if _player != null and state != "":
		_player.volume_db = _target_db
