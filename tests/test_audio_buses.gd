extends SceneTree
## Verifica o grafo de buses do update "Fita 04".

const EXPECTED := ["Master", "Music", "SFX", "Creature", "Ambience", "UI", "Voice", "MusicDuck"]


func _initialize() -> void:
	var failures := 0
	var names: Array[String] = []
	for i in AudioServer.get_bus_count():
		names.append(AudioServer.get_bus_name(i))
	print("[AUDIO] buses=", names)
	for expected in EXPECTED:
		if not names.has(expected):
			failures += 1
			push_error("Missing bus: %s" % expected)
	var music_idx := AudioServer.get_bus_index("Music")
	if music_idx >= 0:
		var send := AudioServer.get_bus_send(music_idx)
		print("[AUDIO] Music -> ", send)
		if send != &"MusicDuck":
			failures += 1
			push_error("Music must send to MusicDuck, got %s" % send)
	print("[AUDIO] failures=%d" % failures)
	quit(1 if failures > 0 else 0)
