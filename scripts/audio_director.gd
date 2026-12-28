extends Node
## Direção musical por estado: menu, exploração, sala segura, tensão e caçada.
## Autoload `Music`; as faixas são trocadas com crossfade para não cortar o clima.
##
## Trilha v5 (20/12/2026): cada sala tem a própria música (ROOM_TRACKS). O
## `state` lógico continua "explore"/"safe"/"office"/"tension"/"chase"/"menu"
## (o QA checa esses nomes); o que toca de fato é a faixa da sala quando o
## estado é de base (explore/safe/office/tension). "chase" e "menu" mandam sempre.

const TRACKS := {
	"menu": "res://assets/audio/music_menu.ogg",
	"explore": "res://assets/audio/music_explore.ogg",
	"safe": "res://assets/audio/music_safe.ogg",
	"office": "res://assets/audio/music_office.ogg",
	"tension": "res://assets/audio/music_tension.ogg",
	"chase": "res://assets/audio/music_chase.ogg",
}

## Música própria de cada sala (v5). Salas sem faixa caem na do estado.
const ROOM_TRACKS := {
	"labirinto": "res://assets/audio/music_labirinto.ogg",
	"corredor": "res://assets/audio/music_corredor.ogg",
	"escritorio": "res://assets/audio/music_escritorio.ogg",
	"achados": "res://assets/audio/music_achados.ogg",
	"arquivo": "res://assets/audio/music_arquivo.ogg",
	"enfermaria": "res://assets/audio/music_enfermaria.ogg",
	"capela": "res://assets/audio/music_capela.ogg",
	"maquinas": "res://assets/audio/music_maquinas.ogg",
	"lavanderia": "res://assets/audio/music_lavanderia.ogg",
	"quarto": "res://assets/audio/music_quarto.ogg",
	"crisalida": "res://assets/audio/music_crisalida.ogg",
}

var state := ""
var room := ""
var _key := ""
var _players: Array[AudioStreamPlayer] = []
var _active := 0
var _fade: Tween
var _stop_tween: Tween
## O volume "música" das Opções mexe no canal Music, que no padrão de fábrica (0,55) já toca 8,2 dB abaixo: daí o -7,8.
## Tocando direto em MusicDuck, como antes, o controle não mudava nada.
var _target_db := -7.8
var _streams: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		p.volume_db = -80.0
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_players.append(p)
	var all_tracks := {}
	all_tracks.merge(TRACKS)
	all_tracks.merge(ROOM_TRACKS)
	for key: String in all_tracks:
		var path: String = all_tracks[key]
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


## Troca a sala atual. Se já há música de base tocando, passa para a faixa da sala.
func set_room(loc: String) -> void:
	if loc == room:
		return
	room = loc
	if state == "" or state == "chase" or state == "menu":
		return
	var key := _resolve(state)
	if key != _key and _streams.has(key):
		_swap(key, 1.2)


func _resolve(logical: String) -> String:
	if logical == "explore" or logical == "safe" or logical == "office" or logical == "tension":
		if ROOM_TRACKS.has(room) and _streams.has(room):
			return room
	return logical


func play(next: String, fade := 1.6) -> void:
	var key := _resolve(next)
	if next == state and key == _key:
		return
	if not _streams.has(key) or _players.is_empty():
		return
	state = next
	if key == _key:
		return
	_swap(key, fade)


## Recorte por faixa: a música de caçada (e a de tensão) entra mais baixa que a
## ambiente — o autor achou o começo da caçada alto demais (21/12).
func _key_db(key: String) -> float:
	if key == "chase":
		return _target_db - 5.0
	if key == "tension":
		return _target_db - 1.5
	return _target_db


func _swap(key: String, fade: float) -> void:
	if _fade != null and _fade.is_valid():
		_fade.kill()
	if _stop_tween != null and _stop_tween.is_valid():
		_stop_tween.kill()
	var old := _players[_active]
	var nxt := _players[1 - _active]
	_active = 1 - _active
	_key = key
	nxt.stream = _streams[key]
	nxt.volume_db = -80.0
	nxt.play()
	_fade = create_tween().set_parallel(true)
	_fade.tween_property(old, "volume_db", -80.0, maxf(0.12, fade * 0.9))
	_fade.tween_property(nxt, "volume_db", _key_db(key), fade)
	_stop_tween = create_tween()
	_stop_tween.tween_interval(fade + 0.06)
	_stop_tween.tween_callback(old.stop)


func stop(fade := 0.8) -> void:
	if _fade != null and _fade.is_valid():
		_fade.kill()
	if _stop_tween != null and _stop_tween.is_valid():
		_stop_tween.kill()
	state = ""
	_key = ""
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
		_players[_active].volume_db = _key_db(_key)
