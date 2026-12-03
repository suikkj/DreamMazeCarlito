extends Node
## Orquestrador do jogo: menu -> labirinto -> sala -> labirinto.
##
## O labirinto e as salas nunca coexistem: ao atravessar uma porta, o Maze é
## liberado e a Room é instanciada no lugar (e vice-versa). É o "teleporte para
## o interior" pedido no design, e mantém o custo de renderização baixo.

const MAZE_SCENE := preload("res://scripts/maze.gd")
const ROOM_SCENE := preload("res://scripts/room.gd")
const PLAYER_SCENE := preload("res://scripts/player.gd")
const ENTITY_SCENE := preload("res://scripts/entity.gd")
const MENU_BACKDROP := preload("res://scripts/menu_backdrop.gd")

var world: Node3D
var player: PlayerCharacter
var maze: MazeBuilder
var room: RoomBuilder
var entity: Entity
var hud: Hud
var menu: Menu
var fade: ColorRect
var pause_layer: CanvasLayer
var vhs_layer: CanvasLayer

var mode := "menu"  # menu | maze | room | dead | paused
var _respawn_token := 0
var _amb: AudioStreamPlayer
var _hiss: AudioStreamPlayer
var vhs_mat: ShaderMaterial
var menu_backdrop: Node3D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_root()
	_build_environment()
	_build_ui()
	Game.died.connect(_on_player_died)
	_build_audio_bed()
	_show_menu()
	var args := OS.get_cmdline_user_args()
	if "--auto" in args or "--flow" in args:
		Game.new_run(19740612)
		call_deferred("_start_run")
	elif "--room" in args:
		Game.new_run(19740612)
		var idx := args.find("--room")
		var rid := 0
		if idx + 1 < args.size():
			rid = int(args[idx + 1])
		call_deferred("_dev_room", rid)
	if "--devlight" in args:
		call_deferred("_dev_light")
	if "--novhs" in args:
		call_deferred("_dev_novhs")
	if "--flow" in args:
		call_deferred("_dev_flow")
	if "--nv" in args:
		call_deferred("_dev_nv")
	if "--ele" in args:
		call_deferred("_dev_ele")
	if "--menubg" in args:
		call_deferred("_dev_menubg")
	if "--pausetest" in args:
		call_deferred("_dev_pausetest")


func _dev_pausetest() -> void:
	await get_tree().create_timer(1.0).timeout
	var before := AudioServer.get_bus_volume_db(0)
	_toggle_pause()
	await get_tree().create_timer(0.2).timeout
	var ducked := AudioServer.get_bus_volume_db(0)
	_toggle_pause()
	await get_tree().create_timer(0.2).timeout
	var after := AudioServer.get_bus_volume_db(0)
	print("[DEV] master before=", snappedf(before, 0.1), " paused=", snappedf(ducked, 0.1), " after=", snappedf(after, 0.1))


func _dev_menubg() -> void:
	await get_tree().create_timer(0.8).timeout
	if menu != null:
		menu.visible = false
	print("[DEV] menu hidden")


func _dev_ele() -> void:
	await get_tree().create_timer(1.0).timeout
	if player == null or entity == null:
		print("[DEV] ele missing player=", player, " entity=", entity)
		return
	if maze != null:
		maze.visible = false
	entity.global_position = Vector3.ZERO
	entity.rotation.y = PI
	entity._enter(Entity.State.DORMANT)
	player.teleport(Vector3(0.0, 0.05, 4.2), 0.0)
	player.velocity = Vector3.ZERO
	player.set_physics_process(false)
	var floor_mesh := MeshInstance3D.new()
	var fb := BoxMesh.new()
	fb.size = Vector3(24, 0.2, 24)
	floor_mesh.mesh = fb
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.10, 0.11, 0.10)
	fm.roughness = 0.95
	floor_mesh.material_override = fm
	floor_mesh.position = Vector3(0, -0.1, 0)
	world.add_child(floor_mesh)
	var key := OmniLight3D.new()
	key.position = Vector3(1.6, 2.4, 3.6)
	key.light_color = Color(0.9, 0.86, 0.72)
	key.light_energy = 2.2
	key.omni_range = 9.0
	world.add_child(key)
	var rim := OmniLight3D.new()
	rim.position = Vector3(-1.8, 2.0, 1.0)
	rim.light_color = Color(0.45, 0.6, 0.75)
	rim.light_energy = 2.0
	rim.omni_range = 7.0
	world.add_child(rim)
	print("[DEV] ele at ", entity.global_position, " visible=", entity.visible)


func _dev_nv() -> void:
	await get_tree().create_timer(1.0).timeout
	if player != null and is_instance_valid(player):
		player.set_night_vision(true)
		print("[DEV] night vision on")


func _dev_flow() -> void:
	await get_tree().create_timer(0.8).timeout
	print("[FLOW] start mode=", mode, " doors=", maze.doors.size() if maze != null else -1)
	if maze == null or maze.doors.is_empty():
		print("[FLOW] FAIL: sem labirinto/portas")
		return
	var d: Dictionary = maze.doors[0]
	_on_door_requested(str(d["id"]), int(d["room_id"]), str(d["title"]))
	await get_tree().create_timer(0.8).timeout
	print("[FLOW] room mode=", mode, " room=", room != null, " q=", room._question.get("id") if room != null else "?")
	if room == null:
		return
	room._open_terminal()
	var fields: Array = room._question.get("fields", [])
	for i in mini(fields.size(), room._fields.size()):
		var fd: Dictionary = fields[i]
		var accepted: Array = fd.get("answers", [])
		room._fields[i].text = str(accepted[0]) if not accepted.is_empty() else ""
	room._submit()
	var qid := str(room._question.get("id", "?"))
	await get_tree().create_timer(0.2).timeout
	print("[FLOW] answered=", Game.answered(qid), " item=", Game.has_item("registro:%s" % qid))
	room._close_terminal()
	_on_room_exit()
	await get_tree().create_timer(0.8).timeout
	print("[FLOW] back mode=", mode, " maze=", maze != null, " player=", player.global_position, " in_wall=", player.test_move(player.global_transform, Vector3.ZERO))
	# criatura: ativa e persegue por 2 s
	if entity != null:
		entity.activate_after = 0.0
		entity.last_known = player.global_position
		entity._enter(Entity.State.HUNT)
		var start := entity.global_position.distance_to(player.global_position)
		await get_tree().create_timer(2.0).timeout
		var end := entity.global_position.distance_to(player.global_position)
		print("[FLOW] entity state=", entity.state, " start=", snappedf(start, 0.1), " end=", snappedf(end, 0.1), " path=", entity._path.size())
	Game.save_game(true)
	print("[FLOW] save=", FileAccess.file_exists(Game.SAVE_PATH), " playtime=", Game.playtime_text())


func _dev_novhs() -> void:
	await get_tree().create_timer(0.6).timeout
	vhs_layer.visible = false
	print("[DEV] vhs off")


func _dev_room(rid: int) -> void:
	menu.close()
	hud.visible = true
	_spawn_player(Vector3.ZERO, 0.0)
	mode = "maze"
	_enter_room("D%02d" % (rid + 1), rid, str(MazeBuilder.ROOM_DEFS[rid]["title"]))


func _dev_light() -> void:
	await get_tree().create_timer(0.6).timeout
	vhs_layer.visible = false
	var dl := DirectionalLight3D.new()
	dl.rotation_degrees = Vector3(-55, -35, 0)
	dl.light_energy = 3.5
	dl.shadow_enabled = false
	world.add_child(dl)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.2, 1.2, 1.2)
	mi.mesh = bm
	mi.position = player.global_position - player.camera.global_transform.basis.z * 3.0
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1, 0.1, 0.1)
	m.emission_enabled = true
	m.emission = Color(1, 0.1, 0.1)
	m.emission_energy_multiplier = 3.0
	mi.material_override = m
	world.add_child(mi)
	print("[DEV] devlight on at ", mi.position)


func _build_root() -> void:
	world = Node3D.new()
	world.name = "World"
	add_child(world)


func _build_audio_bed() -> void:
	_amb = AudioStreamPlayer.new()
	_amb.bus = &"Ambience"
	_amb.volume_db = -15.0
	_amb.stream = _loop_stream("res://assets/audio/ambience.wav")
	add_child(_amb)
	_hiss = AudioStreamPlayer.new()
	_hiss.bus = &"Ambience"
	_hiss.volume_db = -42.0
	_hiss.stream = _loop_stream("res://assets/audio/vhs_hiss.wav")
	add_child(_hiss)


func _loop_stream(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path)
	if s is AudioStreamWAV:
		var w := s as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)
	return s


func _build_environment() -> void:
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.005, 0.004)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.40, 0.44, 0.40)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.80
	env.glow_enabled = true
	env.glow_intensity = 0.30
	env.glow_strength = 0.75
	env.glow_bloom = 0.08
	env.fog_enabled = true
	env.fog_light_color = Color(0.045, 0.058, 0.052)
	env.fog_light_energy = 0.45
	env.fog_density = 0.012
	env.fog_sky_affect = 1.0
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.010
	env.volumetric_fog_albedo = Color(0.55, 0.58, 0.52)
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 0.72
	env.adjustment_brightness = 1.0
	we.environment = env
	world.add_child(we)


func _build_ui() -> void:
	vhs_layer = CanvasLayer.new()
	vhs_layer.name = "VHS"
	vhs_layer.layer = 8
	add_child(vhs_layer)
	var vhs_rect := ColorRect.new()
	vhs_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	vhs_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/vhs.gdshader")
	vhs_mat = mat
	vhs_rect.material = mat
	vhs_layer.add_child(vhs_rect)

	hud = Hud.new()
	hud.name = "HUD"
	add_child(hud)

	menu = Menu.new()
	menu.name = "Menu"
	menu.new_game_requested.connect(_on_new_game)
	menu.continue_requested.connect(_on_continue)
	menu.quit_requested.connect(_on_quit)
	add_child(menu)

	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 90
	add_child(fade_layer)
	fade = ColorRect.new()
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.color = Color(0, 0, 0, 1)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade)

	pause_layer = CanvasLayer.new()
	pause_layer.layer = 95
	pause_layer.visible = false
	add_child(pause_layer)
	_build_pause()


func _build_pause() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0, 0, 0, 0.72)
	pause_layer.add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 18)
	pause_layer.add_child(box)
	var title := Label.new()
	title.text = "PAUSA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.85, 0.10, 0.10))
	box.add_child(title)

	var vol_row := HBoxContainer.new()
	vol_row.add_theme_constant_override("separation", 12)
	box.add_child(vol_row)
	var vol_lab := Label.new()
	vol_lab.text = "VOLUME"
	vol_lab.custom_minimum_size.x = 120
	vol_lab.add_theme_font_override("font", UiFonts.mono())
	vol_lab.add_theme_font_size_override("font_size", 13)
	vol_row.add_child(vol_lab)
	var vol := HSlider.new()
	vol.min_value = 0
	vol.max_value = 100
	vol.step = 1
	vol.value = float(Game.settings.get("master", 0.85)) * 100.0
	vol.custom_minimum_size = Vector2(220, 22)
	vol.value_changed.connect(func(v: float) -> void:
		Game.settings["master"] = v / 100.0
		Game.apply_settings()
		Game.save_settings())
	vol_row.add_child(vol)

	var sens_row := HBoxContainer.new()
	sens_row.add_theme_constant_override("separation", 12)
	box.add_child(sens_row)
	var sens_lab := Label.new()
	sens_lab.text = "SENSIB."
	sens_lab.custom_minimum_size.x = 120
	sens_lab.add_theme_font_override("font", UiFonts.mono())
	sens_lab.add_theme_font_size_override("font_size", 13)
	sens_row.add_child(sens_lab)
	var sens := HSlider.new()
	sens.min_value = 20
	sens.max_value = 250
	sens.step = 5
	sens.value = float(Game.settings.get("sensitivity", 1.0)) * 100.0
	sens.custom_minimum_size = Vector2(220, 22)
	sens.value_changed.connect(func(v: float) -> void:
		Game.settings["sensitivity"] = v / 100.0
		if player != null and is_instance_valid(player):
			player.mouse_sens = 0.0022 * float(Game.settings["sensitivity"])
		Game.save_settings())
	sens_row.add_child(sens)

	var cont := Button.new()
	cont.text = "CONTINUAR"
	cont.pressed.connect(_toggle_pause)
	box.add_child(cont)
	var save_btn := Button.new()
	save_btn.text = "SALVAR"
	save_btn.pressed.connect(func() -> void: Game.save_game(true))
	box.add_child(save_btn)
	var quit_btn := Button.new()
	quit_btn.text = "SAIR PARA O MENU"
	quit_btn.pressed.connect(_to_menu)
	box.add_child(quit_btn)


func _show_menu() -> void:
	mode = "menu"
	if _amb != null and _amb.playing:
		_amb.stop()
	if _hiss != null and _hiss.playing:
		_hiss.stop()
	_clear_world()
	if player != null and is_instance_valid(player):
		player.queue_free()
	player = null
	menu_backdrop = MENU_BACKDROP.new()
	menu_backdrop.name = "MenuBackdrop"
	world.add_child(menu_backdrop)
	if vhs_mat != null:
		vhs_mat.set_shader_parameter("nv", 0.0)
	menu.open(Game.has_save)
	hud.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_fade_in()


func _on_new_game() -> void:
	Game.new_run()
	_start_run()


func _on_continue() -> void:
	if not Game.load_run():
		Game.new_run()
	_start_run()


func _on_quit() -> void:
	get_tree().quit()


func _start_run() -> void:
	menu.close()
	hud.visible = true
	if _amb.stream != null and not _amb.playing:
		_amb.play()
	if _hiss.stream != null and not _hiss.playing:
		_hiss.play()
	_spawn_player(Vector3.ZERO, 0.0)
	_load_maze()
	_fade_in()


func _spawn_player(pos: Vector3, yaw: float) -> void:
	if player != null and is_instance_valid(player):
		player.queue_free()
	player = PLAYER_SCENE.new()
	player.name = "Player"
	player.position = pos
	player.rotation.y = yaw
	player.mouse_sens = 0.0022 * float(Game.settings.get("sensitivity", 1.0))
	player.battery_empty.connect(_on_battery_empty)
	world.add_child(player)
	player.teleport(pos, yaw)


func _load_maze() -> void:
	mode = "maze"
	_clear_world()
	hud.visible = true
	var seed_value := int(Game.run.get("seed", Game.START_SEED))
	maze = MAZE_SCENE.new()
	maze.name = "Maze"
	maze.maze_seed = seed_value
	maze.door_requested.connect(_on_door_requested)
	world.add_child(maze)
	maze.build()

	var spawn := maze.spawn_position
	var yaw := maze.spawn_yaw
	var cp: Dictionary = Game.get_checkpoint()
	if cp.has("door") and cp.has("position"):
		spawn = _to_vec3(cp.get("position", spawn))
		yaw = float(cp.get("yaw", yaw))
	if player == null or not is_instance_valid(player):
		_spawn_player(spawn, yaw)
	else:
		player.teleport(spawn, yaw)

	entity = ENTITY_SCENE.new()
	entity.name = "Ele"
	entity.maze = maze
	entity.activate_after = 8.0 if Game.get_flag("entity_awake", false) else 22.0
	world.add_child(entity)
	entity.teleport_to(maze.entity_spawn_position)

	hud.set_room("")
	hud.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_fade_in()


func _on_door_requested(door_id: String, room_id: int, title: String) -> void:
	if mode == "room":
		return
	Game.mark_door(door_id)
	Game.set_checkpoint({"door": door_id, "position": player.global_position, "yaw": player.rotation.y})
	Game.current_door = door_id
	Game.current_room = title
	_enter_room(door_id, room_id, title)


func _enter_room(door_id: String, room_id: int, title: String) -> void:
	mode = "room"
	Game.save_game(true)
	var return_pos := player.global_position
	var return_yaw := player.rotation.y
	_clear_world()

	room = ROOM_SCENE.new()
	room.name = "Room"
	room.room_id = room_id
	room.title = title
	room.door_id = door_id
	room.answered.connect(_on_room_answered)
	room.exit_requested.connect(_on_room_exit)
	world.add_child(room)
	room.build()

	player.teleport(room.player_spawn, room.player_yaw)
	hud.set_room(title)
	Game.set_flag("last_return_pos", [return_pos.x, return_pos.y, return_pos.z])
	Game.set_flag("last_return_yaw", return_yaw)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_fade_in()


func _on_room_answered(question_id: String, answer: String) -> void:
	Game.register_answer(question_id, answer)
	hud.subtitle("Registro recuperado: %s" % question_id, 4.0)
	room.show_reward(question_id)


func _on_room_exit() -> void:
	if mode != "room":
		return
	var ret: Array = Game.get_flag("last_return_pos", [0.0, 0.0, 0.0])
	var yaw := float(Game.get_flag("last_return_yaw", 0.0))
	room.queue_free()
	room = null
	mode = "maze"
	_load_maze()
	player.teleport(_to_vec3(ret), yaw)
	Game.save_game(true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if mode == "maze" or mode == "room":
			_toggle_pause()
		elif mode == "paused":
			_toggle_pause()


func _toggle_pause() -> void:
	if mode == "paused":
		mode = "maze" if room == null else "room"
		pause_layer.visible = false
		get_tree().paused = false
		Game.duck_audio(false)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		if mode != "maze" and mode != "room":
			return
		mode = "paused"
		pause_layer.visible = true
		get_tree().paused = true
		Game.duck_audio(true)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Game.save_game(true)


func _to_menu() -> void:
	get_tree().paused = false
	pause_layer.visible = false
	Game.duck_audio(false)
	Game.save_game(true)
	Game.in_game = false
	_show_menu()


func _on_player_died() -> void:
	if mode == "dead":
		return
	mode = "dead"
	_respawn_token += 1
	var token := _respawn_token
	hud.death_flash()
	await get_tree().create_timer(1.6).timeout
	if token != _respawn_token:
		return
	# volta ao checkpoint: porta da última sala ou início do labirinto
	if room != null:
		room.queue_free()
		room = null
	_load_maze()
	hud.subtitle("O Arquivo te devolveu. Ele ainda está aqui.", 4.0)
	_fade_in()


func _on_battery_empty() -> void:
	hud.subtitle("A bateria da câmera acabou. A luz se foi.", 3.0)


func _process(delta: float) -> void:
	if Game.in_game and (mode == "maze" or mode == "room"):
		Game.add_playtime(delta)
	if vhs_mat != null and player != null and is_instance_valid(player):
		vhs_mat.set_shader_parameter("nv", player.nv_blend)
	if hud != null and hud.visible:
		hud.set_time(Game.playtime_text())
		if player != null and is_instance_valid(player):
			hud.set_battery(player.battery_ratio())
			hud.set_prompt(player.current_prompt)
			hud.set_night_vision(player.night_vision)
		if entity != null and is_instance_valid(entity):
			hud.set_threat(entity.threat_level())


func _clear_world() -> void:
	for child: Node in world.get_children():
		if child is WorldEnvironment:
			continue
		if child is PlayerCharacter:
			continue
		child.queue_free()
	maze = null
	room = null
	entity = null
	menu_backdrop = null


func _fade_in() -> void:
	fade.color = Color(0, 0, 0, 1)
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 0.0, 0.55)


func _to_vec3(v: Variant) -> Vector3:
	if v is Vector3:
		return v
	if v is Array:
		var a: Array = v
		if a.size() < 3:
			return Vector3.ZERO
		return Vector3(float(a[0]), float(a[1]), float(a[2]))
	return Vector3.ZERO
