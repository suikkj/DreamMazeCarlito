extends Node
## Testes do Lote 3 com autoloads (Game/Audio/Music) carregados.
## Cena: tests/lote3_runtime_test.tscn
## Uso: godot --headless --path . res://tests/lote3_runtime_test.tscn
##
## Cobre: matemática de mic, emissão por flag, fallback sem dispositivo,
## grade A*, cone/LOS math, tabela de roteiro, Discord no-op, InputMap,
## transição do armário (player + HideSpot) e runtime do Ele.

var failures := 0
var checks := 0


func _ready() -> void:
	await get_tree().process_frame
	_test_mic_math()
	_test_nav_grid()
	_test_ai_math()
	await _test_mic_runtime()
	await _test_story_events()
	await _test_discord()
	_test_input_map()
	await _test_player_hide()
	await _test_hide_spot_interaction()
	await _test_ele_runtime()
	print("[LOTE3-RT] checks=%d failures=%d" % [checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _check(cond: bool, label: String) -> void:
	checks += 1
	if cond:
		print("[LOTE3-RT] ok  %s" % label)
	else:
		failures += 1
		push_error("[LOTE3-RT] FAIL %s" % label)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _test_mic_math() -> void:
	var silence := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	_check(MicMonitor.loudness_from_frames(silence) == 0.0, "mic silêncio = 0")
	var speech := PackedVector2Array()
	for i in 512:
		speech.append(Vector2(0.22, -0.22))
	var loud := MicMonitor.loudness_from_frames(speech)
	_check(loud > 0.8 and loud <= 1.5, "mic fala satura perto de 1.5 (%.2f)" % loud)
	_check(MicMonitor.db_to_loudness(-100.0) == 0.0, "dB abaixo do piso = 0")
	_check(is_equal_approx(MicMonitor.db_to_loudness(-5.0), 1.5), "dB alto = 1.5")
	var mid := MicMonitor.db_to_loudness(-36.0)
	_check(mid > 0.0 and mid < 1.5, "dB médio dentro da faixa (%.2f)" % mid)


func _test_nav_grid() -> void:
	var nav := DrifterNavGrid.new()
	var ok := nav.build_from_rows(["#####", "#...#", "#.#.#", "#...#", "#####"], 1.0, Vector2.ZERO)
	_check(ok and nav.built and nav.width == 5, "grade 5x5 construída")
	_check(not nav.is_walkable(Vector3(0.5, 0.0, 0.5)), "parede sólida")
	_check(nav.is_walkable(Vector3(1.5, 0.0, 1.5)), "célula livre")
	var path := nav.find_path(Vector3(1.5, 0.0, 1.5), Vector3(3.5, 0.0, 3.5))
	_check(path.size() > 0, "caminho A* encontrado (%d células)" % path.size())


func _test_ai_math() -> void:
	_check(ElePresence.is_in_cone(Vector3(0, 0, -1), Vector3(0, 0, -4), 60.0), "cone frontal")
	_check(not ElePresence.is_in_cone(Vector3(0, 0, -1), Vector3(0, 0, 4), 60.0), "cone traseiro")
	_check(not ElePresence.is_in_cone(Vector3(0, 0, -1), Vector3(4, 0, 0), 60.0), "cone lateral")
	_check(ElePresence.State.has("STALK") and ElePresence.State.has("CHASE"), "estados legados preservados")
	var ele := ElePresence.new()
	_check(str(ele.config.get("catch_mode", "")) == "scare", "default catch_mode=scare")
	_check(ele.asset_source == "procedural", "default sem asset externo")
	ele.configure({"catch_mode": "kill", "vision_range": 9.0})
	_check(str(ele.config.get("catch_mode")) == "kill" and is_equal_approx(float(ele.config.get("vision_range")), 9.0), "configurável em runtime")
	ele.free()


func _test_mic_runtime() -> void:
	var director := ThreatDirector.new()
	add_child(director)
	var mic := MicMonitor.new()
	add_child(mic)
	await get_tree().process_frame
	var heard: Array = []
	director.heard_noise.connect(func(_pos: Vector3, loudness: float) -> void:
		heard.append(loudness)
	)
	mic.debug_set_level(0.9)
	mic.emit_position = Vector3(1, 2, 3)
	_check(mic.set_enabled(true), "fake mic liga sem hardware")
	await get_tree().create_timer(0.32).timeout
	_check(heard.size() > 0, "fake mic emite heard_noise (%d)" % heard.size())
	mic.set_enabled(false)
	_check(not mic.enabled, "fake mic desliga")
	mic.queue_free()
	director.queue_free()
	await get_tree().process_frame

	var no_dev := MicMonitor.new()
	add_child(no_dev)
	await get_tree().process_frame
	no_dev.simulate_no_device(true)
	_check(not no_dev.set_enabled(true), "fallback sem dispositivo retorna false")
	_check(not no_dev.enabled and no_dev.reason == "no_device", "fallback silencioso documentado")
	no_dev.queue_free()
	await get_tree().process_frame


func _test_story_events() -> void:
	var story := StoryEvents.new()
	add_child(story)
	await get_tree().process_frame
	_check(story.events.size() >= 1, "tabela carregada (%d)" % story.events.size())
	_check(story.validate().is_empty(), "tabela válida")
	var hits: Array = []
	story.event_fired.connect(func(ev: Dictionary) -> void:
		hits.append(ev)
	)
	story.notify_location("corredor", "OBJETIVO")
	_check(hits.is_empty(), "local errado não dispara")
	story.notify_location("escritorio", "PROCURAR A CHAVE DO ARMÁRIO")
	_check(hits.is_empty(), "escritório não dispara spawn (Drifter só no labirinto)")
	story.notify_location("labirinto", "")
	var spawns := 0
	for ev in hits:
		if str(ev.get("action", "")) == "enemy_spawn":
			spawns += 1
	_check(spawns == 1, "labirinto dispara spawn")
	story.notify_location("labirinto", "")
	spawns = 0
	for ev in hits:
		if str(ev.get("action", "")) == "enemy_spawn":
			spawns += 1
	_check(spawns == 2, "spawn once=false respeita reentrada")
	story.set_table([
		{"id": "x", "location": "a", "action": "subtitle", "once": true, "payload": {"text": "oi"}},
	])
	hits.clear()
	story.notify_location("a", "")
	story.notify_location("a", "")
	_check(hits.size() == 1, "once=true dispara uma vez")
	story.set_table([{"id": "bad", "location": "a", "action": "explodir"}])
	_check(not story.validate().is_empty(), "validação rejeita ação desconhecida")
	story.queue_free()
	await get_tree().process_frame


func _test_discord() -> void:
	OS.set_environment("DREAMMAZE_DISCORD", "1")
	OS.set_environment("DISCORD_APP_ID", "")
	var dp := DiscordPresence.new()
	add_child(dp)
	await get_tree().process_frame
	_check(dp.status == "no_app_id", "Discord sem APP_ID = no-op (status=%s)" % dp.status)
	OS.set_environment("DISCORD_APP_ID", "test-app")
	dp.refresh()
	_check(dp.status == "no_transport", "Discord com ID e sem singleton = no_transport")
	_check(not dp.set_activity("x", "y"), "set_activity sem transporte retorna false")
	OS.set_environment("DISCORD_APP_ID", "")
	OS.set_environment("DREAMMAZE_DISCORD", "")
	dp.queue_free()
	await get_tree().process_frame


func _test_input_map() -> void:
	_check(InputMap.has_action("mic"), "ação mic existe")
	_check(InputMap.has_action("interact") and InputMap.has_action("hold_breath"), "ações de esconderijo existem")
	var has_q := false
	for ev in InputMap.action_get_events("mic"):
		if ev is InputEventKey and int((ev as InputEventKey).physical_keycode) == KEY_Q:
			has_q = true
	_check(has_q, "mic bound to Q")


func _test_player_hide() -> void:
	var player := PlayerCharacter.new()
	add_child(player)
	await get_tree().process_frame
	player.global_position = Vector3.ZERO
	var near_before: float = player.camera.near
	player.enter_hide(Vector3(0.9, 0, 0), 0.0, Vector3(1.8, 0, 0), 0.0)
	_check(player.hidden, "hidden imediato ao entrar")
	_check(player.camera.near <= 0.02, "near reduzido dentro do armário")
	_check(player.collision_layer == 0, "colisão desligada durante esconderijo")
	await get_tree().create_timer(0.7).timeout
	_check(_flat(player.global_position, Vector3(0.9, 0, 0)) < 0.25, "câmera chegou ao interior")
	player.exit_hide()
	_check(not player.hidden, "hidden=false imediato ao sair")
	await get_tree().create_timer(0.75).timeout
	_check(_flat(player.global_position, Vector3(1.8, 0, 0)) < 0.3, "câmera chegou à saída")
	_check(is_equal_approx(player.camera.near, near_before), "near restaurado")
	_check(player.collision_layer == 2, "collision_layer restaurado")
	player.queue_free()
	await get_tree().process_frame


func _test_hide_spot_interaction() -> void:
	var player := PlayerCharacter.new()
	add_child(player)
	await get_tree().process_frame
	player.global_position = Vector3.ZERO
	var hs := HideSpot.new()
	add_child(hs)
	await get_tree().process_frame
	hs.setup(player, Vector3(0.9, 0, 0), Vector3(1.8, 0, 0), 0.0)
	var snap: Dictionary = hs.debug_snapshot()
	_check(not bool(snap.get("door_open", true)), "porta começa fechada")
	hs.call("_use")
	await get_tree().create_timer(1.0).timeout
	_check(player.hidden, "interação E esconde")
	_check(_flat(player.global_position, Vector3(0.9, 0, 0)) < 0.3, "posição interna")
	_check(not hs.is_door_open(), "porta fecha depois de entrar")
	hs.call("_use")
	await get_tree().create_timer(1.0).timeout
	_check(not player.hidden, "segunda interação sai")
	_check(_flat(player.global_position, Vector3(1.8, 0, 0)) < 0.35, "posição de saída")
	hs.queue_free()
	player.queue_free()
	await get_tree().process_frame


func _test_ele_runtime() -> void:
	var player := PlayerCharacter.new()
	add_child(player)
	await get_tree().process_frame
	player.global_position = Vector3.ZERO
	var director := ThreatDirector.new()
	add_child(director)
	var ele := ElePresence.new()
	ele.position = Vector3(0, 0, -30)
	add_child(ele)
	ele.setup(player, director)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	var snap: Dictionary = ele.debug_snapshot()
	_check(int(snap.get("state", -1)) == ElePresence.State.DORMANT, "Ele começa DORMANT")
	_check(str(snap.get("asset_source", "")) == "procedural" or str(snap.get("asset_source", "")).ends_with("drifter.glb"), "silhueta procedural ou Drifter privado")
	_check(str(snap.get("catch_mode", "")) == "scare", "default scare")
	_check(bool(snap.get("nav_built", false)), "grade de navegação construída")
	_check(int(snap.get("patrol_points", 0)) > 0, "waypoints de patrulha gerados")
	ele.activate("patrol")
	_check(ele.visible and ele.state == ElePresence.State.PATROL, "activate -> PATROL")
	director.emit_noise(ele.global_position + Vector3(2, 0, 0), 1.0)
	_check(ele.state == ElePresence.State.STALK, "ruído -> STALK")
	ele.configure({"catch_mode": "kill"})
	_check(str(ele.config.get("catch_mode")) == "kill", "catch_mode configurável")
	ele.queue_free()
	director.queue_free()
	player.queue_free()
	await get_tree().process_frame
