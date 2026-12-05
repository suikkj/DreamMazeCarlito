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


func play_sfx(file: String, volume_db := -8.0) -> void:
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
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
