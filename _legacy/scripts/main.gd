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
const PROLOGUE_SCENE := preload("res://scripts/prologue_corridor.gd")
const CHAPTER_INTRO_SCENE := preload("res://scripts/chapter_intro.gd")
const PROLOGUE_MAP_SCENE := preload("res://ui/map/prologue_map.gd")

var world: Node3D
var player: PlayerCharacter
var maze: MazeBuilder
var room: RoomBuilder
var entity: Entity
var prologue: PrologueCorridor
var hud: Hud
var menu: Menu
var map_view: MapView
var prologue_map: PrologueMapView
var intro: ChapterIntro
var fade: ColorRect
var pause_layer: CanvasLayer
var _pause_first: Button
var _pause_tape: Label
var vhs_layer: CanvasLayer

var mode := "menu"  # menu | prologue | maze | room | dead | paused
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
	elif "--chapter" in args or "--prologue" in args:
		Game.new_run(19740612)
		call_deferred("_start_chapter1")
	if "--flow-chapter" in args:
		Game.new_run(19740612)
		call_deferred("_start_chapter1")
		call_deferred("_dev_flow_chapter")
	if "--devlight" in args:
		call_deferred("_dev_light")
	if "--novhs" in args:
		call_deferred("_dev_novhs")
	if "--flow" in args:
		call_deferred("_dev_flow")
	if "--flow-keys" in args:
		Game.new_run(19740612)
		call_deferred("_start_run")
		call_deferred("_dev_flow_keys")
	if "--flow-safe" in args:
		Game.new_run(19740612)
		call_deferred("_start_run")
		call_deferred("_dev_flow_safe")
	if "--nv" in args:
		call_deferred("_dev_nv")
	if "--ele" in args:
		call_deferred("_dev_ele")
	if "--menubg" in args:
		call_deferred("_dev_menubg")
	if "--pausetest" in args:
		call_deferred("_dev_pausetest")
	if "--esctest" in args:
		call_deferred("_dev_esctest")
	if "--terminal" in args:
		call_deferred("_dev_terminal")
	if "--map" in args:
		call_deferred("_dev_map")
	if "--prologue-map" in args:
		call_deferred("_dev_prologue_map")
	if "--lookmap" in args:
		call_deferred("_dev_lookmap")
	if "--lookoffice" in args:
		call_deferred("_dev_lookoffice")
	if "--maptest" in args:
		call_deferred("_dev_maptest")
	if "--walktest" in args:
		call_deferred("_dev_walktest")
	if "--dump" in args:
		call_deferred("_dev_dump")
	if "--hidegroups" in args:
		call_deferred("_dev_hidegroups")
	if "--minimal" in args:
		call_deferred("_dev_minimal")
	if "--door" in args:
		call_deferred("_dev_door")
	if "--pause" in args:
		call_deferred("_dev_pause")


func _dev_pause() -> void:
	await get_tree().create_timer(1.0).timeout
	_toggle_pause()
	print("[DEV] paused")


func _dev_terminal() -> void:
	await get_tree().create_timer(1.0).timeout
	if room != null:
		room._open_terminal()
		print("[DEV] terminal open")


func _dev_map() -> void:
	await get_tree().create_timer(1.0).timeout
	_open_map()
	print("[DEV] map open")


func _dev_prologue_map() -> void:
	await get_tree().create_timer(4.0).timeout
	if prologue != null:
		prologue._take_map()
		_open_prologue_map()
		print("[DEV] prologue map open")


func _dev_lookmap() -> void:
	await get_tree().create_timer(4.0).timeout
	if player != null:
		player.teleport(Vector3(1.15, 0.05, -15.8), 0.0)
		player.set_wake_pose(player.CAM_HEIGHT, 0.0)
		print("[DEV] look at map")


func _dev_lookoffice() -> void:
	await get_tree().create_timer(4.0).timeout
	if player != null:
		player.teleport(Vector3(-0.2, 0.05, 3.0), PI * 0.5)
		player.set_wake_pose(player.CAM_HEIGHT, 0.0)
		print("[DEV] look at office")


func _dev_maptest() -> void:
	await get_tree().create_timer(1.0).timeout
	var ev := InputEventKey.new()
	ev.keycode = KEY_M
	ev.physical_keycode = KEY_M
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().create_timer(0.2).timeout
	print("[MAPTEST] has_action=", InputMap.has_action("map"), " open=", map_view.is_open, " paused=", get_tree().paused)
	var up := InputEventKey.new()
	up.keycode = KEY_M
	up.physical_keycode = KEY_M
	up.pressed = false
	Input.parse_input_event(up)
	Input.parse_input_event(ev)
	await get_tree().create_timer(0.2).timeout
	print("[MAPTEST] closed=", not map_view.is_open, " paused=", get_tree().paused)
	get_tree().quit()


func _dev_walktest() -> void:
	await get_tree().create_timer(1.0).timeout
	if player == null:
		print("[WALK] no player")
		return
	var p0 := player.global_position
	Input.action_press("move_forward")
	await get_tree().create_timer(2.0).timeout
	Input.action_release("move_forward")
	var p1 := player.global_position
	print("[WALK] from=", p0, " to=", p1, " dist=", snappedf(p0.distance_to(p1), 0.01), " on_floor=", player.is_on_floor(), " paused=", get_tree().paused)
	get_tree().quit()


func _dev_dump() -> void:
	await get_tree().create_timer(1.0).timeout
	for child: Node in world.get_children():
		print("[WORLD] ", child.name, " class=", child.get_class())
	var scope: Node = room if room != null else maze
	if scope == null:
		print("[DUMP] no world")
		return
	for mi: MeshInstance3D in scope.find_children("*", "MeshInstance3D", true, false):
		var mat := mi.material_override as StandardMaterial3D
		var info := ""
		if mat != null:
			info = " albedo=%s em=%s/%s" % [mat.albedo_color, mat.emission_enabled, mat.emission]
		print("[MESH] ", mi.get_path(), " pos=", mi.global_position, " size=", mi.get_aabb().size, info)
	get_tree().quit()


func _dev_hidegroups() -> void:
	await get_tree().create_timer(1.0).timeout
	if room == null:
		return
	for child: Node in room.get_children():
		print("[CHILD] ", child.name, " class=", child.get_class(), " visible=", (child as Node3D).visible if child is Node3D else "?")
		if child is Node3D and not child is MeshInstance3D:
			(child as Node3D).visible = false
		elif child is MeshInstance3D:
			var mi := child as MeshInstance3D
			if mi.global_position.y < 2.0 and absf(mi.global_position.x) > 2.0:
				mi.visible = false
	print("[DEV] groups hidden")


func _dev_minimal() -> void:
	await get_tree().create_timer(1.0).timeout
	if room == null:
		return
	for child: Node in room.get_children():
		if child is Node3D and not child is MeshInstance3D:
			(child as Node3D).visible = false
		elif child is MeshInstance3D:
			var mi := child as MeshInstance3D
			var s := mi.get_aabb().size
			if s.x < 5.0 or s.z < 2.0:
				mi.visible = false
	for mi2: MeshInstance3D in room.find_children("*", "MeshInstance3D", true, false):
		if mi2.is_visible_in_tree():
			print("[VISIBLE] ", mi2.get_path(), " pos=", mi2.global_position, " size=", mi2.get_aabb().size)
	print("[DEV] minimal room")


func _dev_door() -> void:
	await get_tree().create_timer(1.0).timeout
	if maze == null or maze.doors.is_empty() or player == null:
		return
	var d: Dictionary = maze.doors[0]
	var n: Vector3 = d["normal"]
	var p: Vector3 = d["position"] - n * 2.8 + Vector3(0, 0.05, 0)
	player.teleport(p, atan2(-n.x, -n.z))
	print("[DEV] door at ", d["position"], " player ", p, " title=", d["title"])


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


func _dev_esctest() -> void:
	# Teste seguro do ESC: injeta o evento dentro do Godot, sem mexer no teclado
	# real do Windows (keybd_event é bloqueado/arriscado em automação).
	await get_tree().create_timer(1.2).timeout
	var down := InputEventKey.new()
	down.keycode = KEY_ESCAPE
	down.physical_keycode = KEY_ESCAPE
	down.pressed = true
	Input.parse_input_event(down)
	await get_tree().create_timer(0.35).timeout
	print("[ESC] after_down mode=", mode, " paused=", get_tree().paused, " pause_visible=", pause_layer.visible)
	var up := InputEventKey.new()
	up.keycode = KEY_ESCAPE
	up.physical_keycode = KEY_ESCAPE
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().create_timer(0.2).timeout
	print("[ESC] after_up mode=", mode, " paused=", get_tree().paused, " pause_visible=", pause_layer.visible)
	# segundo toque: ESC também precisa retomar
	var down2 := InputEventKey.new()
	down2.keycode = KEY_ESCAPE
	down2.physical_keycode = KEY_ESCAPE
	down2.pressed = true
	Input.parse_input_event(down2)
	await get_tree().create_timer(0.25).timeout
	var up2 := InputEventKey.new()
	up2.keycode = KEY_ESCAPE
	up2.physical_keycode = KEY_ESCAPE
	up2.pressed = false
	Input.parse_input_event(up2)
	await get_tree().create_timer(0.2).timeout
	print("[ESC] resumed mode=", mode, " paused=", get_tree().paused, " pause_visible=", pause_layer.visible)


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
	get_tree().quit()


func _find_door(room_id: int) -> Dictionary:
	if maze == null:
		return {}
	for d: Dictionary in maze.doors:
		if int(d["room_id"]) == room_id:
			return d
	return {}


func _use_door(d: Dictionary) -> void:
	var area: Area3D = d.get("area")
	if area == null or not area.has_meta("interaction"):
		return
	var cb: Variant = area.get_meta("interaction").get("on_use")
	if cb is Callable and (cb as Callable).is_valid():
		(cb as Callable).call()


func _dev_flow_safe() -> void:
	await get_tree().create_timer(1.2).timeout
	_enter_room("D01", 0, "Escritório")
	await get_tree().create_timer(0.8).timeout
	if room == null:
		print("[SAFE] no room")
		get_tree().quit()
		return
	room._open_safe(room._safe_pivot, room._safe_key)
	await get_tree().create_timer(0.4).timeout
	print("[SAFE] key=", Game.has_item("chave_arquivo"), " kind=", room._kind)
	get_tree().quit()


func _dev_flow_chapter() -> void:
	await get_tree().create_timer(6.0).timeout
	if prologue == null:
		print("[CHAPTER] no prologue mode=", mode)
		get_tree().quit()
		return
	print("[CHAPTER] start mode=", mode, " map=", Game.get_flag("has_map", false), " hud=", hud.visible)
	player.teleport(Vector3(1.15, 0.05, -15.8), 0.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	player._update_interaction()
	print("[CHAPTER] board prompt=", player.current_prompt, " cinematic=", player.cinematic, " coll=", player.ray.get_collider())
	player._try_interact()
	await get_tree().create_timer(0.3).timeout
	print("[CHAPTER] map=", Game.get_flag("has_map", false), " item=", Game.has_item("mapa"))
	player.teleport(Vector3(-1.0, 0.05, 3.0), PI * 0.5)
	await get_tree().physics_frame
	await get_tree().physics_frame
	player._update_interaction()
	print("[CHAPTER] office prompt=", player.current_prompt)
	_on_prologue_office()
	await get_tree().create_timer(0.8).timeout
	print("[CHAPTER] office mode=", mode, " title=", room.title if room != null else "?", " reached=", Game.get_flag("reached_office", false))
	_on_room_exit()
	await get_tree().create_timer(0.8).timeout
	print("[CHAPTER] maze mode=", mode, " pos=", player.global_position, " in_wall=", player.test_move(player.global_transform, Vector3.ZERO), " map=", Game.get_flag("has_map", false))
	get_tree().quit()


func _dev_flow_keys() -> void:
	await get_tree().create_timer(1.2).timeout
	if maze == null:
		print("[KEYS] no maze")
		get_tree().quit()
		return
	var archive_door := _find_door(8)
	var exit_door := _find_door(9)
	print("[KEYS] archive_door=", archive_door.get("title", "?"), " locked=", archive_door.get("locked", false))
	_use_door(archive_door)
	await get_tree().create_timer(0.4).timeout
	print("[KEYS] sem chave mode=", mode, " room=", room != null)
	Game.add_item("chave_arquivo")
	_use_door(archive_door)
	await get_tree().create_timer(0.6).timeout
	print("[KEYS] com chave mode=", mode, " title=", room.title if room != null else "?", " kind=", room._kind if room != null else "?")
	if room != null:
		room._open_terminal()
		var fields: Array = room._question.get("fields", [])
		for i in mini(fields.size(), room._fields.size()):
			var accepted: Array = fields[i].get("answers", [])
			room._fields[i].text = str(accepted[0]) if not accepted.is_empty() else ""
		room._submit()
		await get_tree().create_timer(0.2).timeout
		print("[KEYS] chave_saida=", Game.has_item("chave_saida"))
		room._close_terminal()
		_on_room_exit()
		await get_tree().create_timer(0.6).timeout
		exit_door = _find_door(9)
		_use_door(exit_door)
		await get_tree().create_timer(0.6).timeout
		print("[KEYS] exit mode=", mode, " title=", room.title if room != null else "?", " kind=", room._kind if room != null else "?", " key=", Game.has_item("chave_saida"))
	get_tree().quit()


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
	# Main is ALWAYS so ESC/pause still work; the world itself must pause.
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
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


func _play_sfx(name: String, db := -8.0) -> void:
	var path := "res://assets/audio/%s.wav" % name
	if not ResourceLoader.exists(path):
		return
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.stream = load(path)
	p.volume_db = db
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func _build_environment() -> void:
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.005, 0.004)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.47, 0.44)
	env.ambient_light_energy = 0.44
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.22
	env.glow_enabled = true
	env.glow_intensity = 0.22
	env.glow_strength = 0.7
	env.glow_bloom = 0.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.035, 0.045, 0.040)
	env.fog_light_energy = 0.30
	env.fog_density = 0.012
	env.fog_sky_affect = 1.0
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.010
	env.volumetric_fog_albedo = Color(0.58, 0.60, 0.54)
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 0.82
	env.adjustment_brightness = 1.04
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
	var fx := clampf(float(Game.settings.get("vhs_intensity", 1.0)), 0.0, 1.0)
	if bool(Game.settings.get("photosensitivity", false)):
		fx = minf(fx, 0.22)
	mat.set_shader_parameter("fx_strength", fx)
	vhs_mat = mat
	vhs_rect.material = mat
	vhs_layer.add_child(vhs_rect)

	var grunge := TextureRect.new()
	grunge.texture = load("res://assets/textures/grunge_overlay.png")
	grunge.set_anchors_preset(Control.PRESET_FULL_RECT)
	grunge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grunge.stretch_mode = TextureRect.STRETCH_SCALE
	grunge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grunge.modulate = Color(1, 0.95, 0.85, 0.18)
	vhs_layer.add_child(grunge)

	hud = Hud.new()
	hud.name = "HUD"
	add_child(hud)

	var map_layer := CanvasLayer.new()
	map_layer.name = "MapLayer"
	map_layer.layer = 76
	add_child(map_layer)
	map_view = MapView.new()
	map_view.name = "MapView"
	map_layer.add_child(map_view)
	prologue_map = PROLOGUE_MAP_SCENE.new()
	prologue_map.name = "PrologueMap"
	map_layer.add_child(prologue_map)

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
	bg.color = Color(0, 0, 0, 0.78)
	pause_layer.add_child(bg)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_right = 0.0
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = 72.0
	panel.offset_right = 562.0
	panel.offset_top = -224.0
	panel.offset_bottom = 224.0
	panel.grow_horizontal = Control.GROW_DIRECTION_END
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size = Vector2(490, 0)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.014, 0.019, 0.014, 0.965)
	st.border_color = Color(0.34, 0.38, 0.30)
	st.set_border_width_all(1)
	st.border_width_left = 5
	st.border_width_top = 2
	st.set_content_margin_all(26)
	panel.add_theme_stylebox_override("panel", st)
	pause_layer.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	box.add_child(header)
	var pause_mark := Label.new()
	pause_mark.text = "||"
	pause_mark.add_theme_font_override("font", UiFonts.serif())
	pause_mark.add_theme_font_size_override("font_size", 38)
	pause_mark.add_theme_color_override("font_color", ArchiveTokens.RECORD)
	header.add_child(pause_mark)
	var header_col := VBoxContainer.new()
	header_col.add_theme_constant_override("separation", 0)
	header.add_child(header_col)
	var tag := Label.new()
	tag.text = "FITA 04  //  PAUSA"
	tag.add_theme_font_override("font", UiFonts.mono())
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	header_col.add_child(tag)
	var tape := Label.new()
	tape.text = "ARQUIVO  ·  03/12/2026  ·  SP"
	_pause_tape = tape
	tape.add_theme_font_override("font", UiFonts.mono())
	tape.add_theme_font_size_override("font_size", 10)
	tape.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	header_col.add_child(tape)

	var title := Label.new()
	title.text = "GRAVAÇÃO SUSPENSA"
	title.add_theme_font_override("font", UiFonts.display())
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", Color(0.90, 0.86, 0.73))
	box.add_child(title)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color(0.24, 0.28, 0.22)
	box.add_child(rule)

	_pause_slider(box, "VOLUME", 0, 100, float(Game.settings.get("master", 0.85)) * 100.0, func(v: float) -> void:
		Game.settings["master"] = v / 100.0
		Game.apply_settings()
		Game.save_settings())
	_pause_slider(box, "SENSIBILIDADE", 20, 250, float(Game.settings.get("sensitivity", 1.0)) * 100.0, func(v: float) -> void:
		Game.settings["sensitivity"] = v / 100.0
		if player != null and is_instance_valid(player):
			player.mouse_sens = 0.0022 * float(Game.settings["sensitivity"])
		Game.save_settings())

	var gap := Control.new()
	gap.custom_minimum_size.y = 4
	box.add_child(gap)
	var retomar := _pause_button(box, "RETOMAR", _toggle_pause)
	_pause_button(box, "GRAVAR FITA", func() -> void: Game.save_game(true))
	_pause_button(box, "SAIR PARA O MENU", _to_menu)
	_pause_first = retomar

	var foot := Label.new()
	foot.text = "ESC RETOMA  ·  ÁUDIO ABAIXADO"
	foot.add_theme_font_override("font", UiFonts.mono())
	foot.add_theme_font_size_override("font_size", 9)
	foot.add_theme_color_override("font_color", Color(0.34, 0.38, 0.31))
	box.add_child(foot)


func _pause_button(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = "  " + text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(360, 36)
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", Color(0.72, 0.75, 0.66))
	b.add_theme_color_override("font_hover_color", Color(0.96, 0.90, 0.74))
	b.add_theme_color_override("font_pressed_color", Color(0.86, 0.24, 0.18))
	b.add_theme_stylebox_override("normal", _pause_style(Color(0, 0, 0, 0), ArchiveTokens.LINE))
	b.add_theme_stylebox_override("hover", _pause_style(Color(0.09, 0.075, 0.05, 0.76), ArchiveTokens.AMBER, 3))
	b.add_theme_stylebox_override("focus", _pause_style(Color(0.075, 0.065, 0.045, 0.82), ArchiveTokens.RECORD, 4))
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _pause_style(bg: Color, border: Color, left_width := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(0)
	s.border_width_bottom = 1
	if left_width > 1:
		s.border_width_left = left_width
	s.set_content_margin_all(7)
	s.content_margin_left = 14
	return s


func _pause_slider(parent: Node, label: String, lo: float, hi: float, value: float, cb: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var lab := Label.new()
	lab.text = label
	lab.custom_minimum_size.x = 118
	lab.add_theme_font_override("font", UiFonts.mono())
	lab.add_theme_font_size_override("font_size", 10)
	lab.add_theme_color_override("font_color", Color(0.52, 0.56, 0.47))
	row.add_child(lab)
	var sl := HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = 1
	sl.value = value
	sl.custom_minimum_size = Vector2(230, 18)
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.10, 0.11, 0.09, 0.9)
	track.border_color = Color(0.32, 0.36, 0.29)
	track.border_width_bottom = 1
	sl.add_theme_stylebox_override("slider", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.44, 0.58, 0.40, 0.9)
	sl.add_theme_stylebox_override("grabber_area", fill)
	sl.add_theme_stylebox_override("grabber_area_highlight", fill)
	sl.value_changed.connect(cb)
	row.add_child(sl)


func _show_menu() -> void:
	if _any_map_open():
		_close_map()
	if intro != null and is_instance_valid(intro):
		intro.queue_free()
		intro = null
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
	if vhs_layer != null:
		vhs_layer.visible = true
	menu.open(Game.has_save)
	hud.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_fade_in()


func _on_new_game() -> void:
	Game.new_run()
	_start_chapter1()


func _on_continue() -> void:
	if not Game.load_run():
		Game.new_run()
		_start_chapter1()
		return
	if not bool(Game.get_flag("reached_office", false)) and not bool(Game.get_flag("escaped", false)):
		_start_chapter1(true)
	else:
		_start_run()


func _on_quit() -> void:
	get_tree().quit()


func _start_chapter1(from_save := false) -> void:
	menu.close()
	menu.visible = false
	mode = "prologue"
	Game.in_game = true
	Game.set_flag("chapter", 1)
	if not from_save:
		Game.set_flag("intro_done", false)
	hud.visible = false
	vhs_layer.visible = false
	fade.color = Color(0, 0, 0, 0)
	_clear_world()
	if _amb != null and _amb.playing:
		_amb.stop()
	if _hiss != null and _hiss.playing:
		_hiss.stop()
	Music.stop(0.4)

	prologue = PROLOGUE_SCENE.new()
	prologue.name = "Prologue"
	prologue.map_taken.connect(_on_prologue_map_taken)
	prologue.office_requested.connect(_on_prologue_office)
	prologue.notice.connect(_on_room_notice)
	world.add_child(prologue)
	prologue.build()

	_spawn_player(prologue.player_spawn, prologue.player_yaw)
	player.set_cinematic(true)
	player.set_wake_pose(0.34, -0.72)
	player.camcorder.visible = false
	prologue_map.set_context(player)
	Game.save_game(true)

	if "--camtest" in OS.get_cmdline_user_args():
		player.set_wake_pose(player.CAM_HEIGHT, 0.0)
		player.camcorder.visible = true
		player.camcorder.position = Vector3(0.14, -0.08, 0.0)
		return

	var skip := "--skip-intro" in OS.get_cmdline_user_args()
	if not skip and not bool(Game.get_flag("intro_done", false)):
		intro = CHAPTER_INTRO_SCENE.new()
		intro.name = "ChapterIntro"
		add_child(intro)
		await intro.start()
		intro.queue_free()
		intro = null
	await _wake_into_camera(skip)


func _wake_into_camera(skip: bool) -> void:
	if player == null or not is_instance_valid(player):
		return
	fade.color = Color(0, 0, 0, 0)
	var delay := 0.15 if skip else 0.5
	await get_tree().create_timer(delay).timeout
	if skip:
		player.set_wake_pose(player.CAM_HEIGHT, 0.0)
	else:
		var rise := create_tween().set_parallel(true)
		rise.tween_property(player.head, "position:y", player.CAM_HEIGHT, 3.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		rise.tween_property(player.head, "rotation:x", 0.0, 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		player.set_wake_pose(0.34, -0.72)
		await rise.finished

	# levanta a câmera até o rosto, com o corpo do camcorder visível
	player.camcorder.visible = true
	player.camcorder.position = Vector3(0.42, -0.30, 0.0)
	_play_sfx("camera_on", -10.0)
	var lift := create_tween().set_parallel(true)
	lift.tween_property(player.camcorder, "position", Vector3(0.14, -0.08, 0.0), 1.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	lift.tween_property(player.camcorder, "rotation:z", -0.12, 1.35)
	await lift.finished
	await get_tree().create_timer(0.25).timeout

	# clique do viewfinder: pequeno blecaute e o VHS/HUD entram
	fade.color = Color(0, 0, 0, 0)
	var flash := create_tween()
	flash.tween_property(fade, "color:a", 1.0, 0.08)
	flash.tween_interval(0.08)
	flash.tween_property(fade, "color:a", 0.0, 0.25)
	await flash.finished
	player.camcorder.visible = false
	player.set_wake_pose(player.CAM_HEIGHT, 0.0)
	player.set_cinematic(false)
	hud.visible = true
	vhs_layer.visible = true
	Music.play("explore")
	if _amb != null and _amb.stream != null and not _amb.playing:
		_amb.play()
	if _hiss != null and _hiss.stream != null and not _hiss.playing:
		_hiss.play()
	Game.set_flag("intro_done", true)
	Game.save_game(true)
	hud.visible = true
	hud.subtitle("OBJETIVO: SIGA O CORREDOR. ENCONTRE O MAPA.", 7.0)
	_fade_in()


func _start_run() -> void:
	menu.close()
	hud.visible = true
	if _amb.stream != null and not _amb.playing:
		_amb.play()
	if _hiss.stream != null and not _hiss.playing:
		_hiss.play()
	_spawn_player(Vector3.ZERO, 0.0)
	_load_maze()
	if not bool(Game.get_flag("nv_hint_shown", false)):
		hud.subtitle("M — MAPA DE PORTAS.  F — VISÃO NOTURNA. A câmera enxerga no escuro.", 8.0)
		Game.set_flag("nv_hint_shown", true)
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
	Music.play("explore")
	_clear_world()
	hud.visible = true
	var seed_value := int(Game.run.get("seed", Game.START_SEED))
	maze = MAZE_SCENE.new()
	maze.name = "Maze"
	maze.maze_seed = seed_value
	maze.door_requested.connect(_on_door_requested)
	maze.door_locked.connect(_on_door_locked)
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
	player.set_surface("concrete")
	prologue_map.close()
	map_view.close()

	entity = ENTITY_SCENE.new()
	entity.name = "Ele"
	entity.maze = maze
	entity.activate_after = 8.0 if Game.get_flag("entity_awake", false) else 22.0
	world.add_child(entity)
	entity.teleport_to(maze.entity_spawn_position)

	hud.set_room("")
	hud.visible = true
	map_view.set_context(maze, player)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_fade_in()


func _on_door_requested(door_id: String, room_id: int, title: String) -> void:
	if mode == "room":
		return
	Game.mark_door(door_id)
	Game.set_checkpoint({
		"door": door_id,
		"position": [player.global_position.x, player.global_position.y, player.global_position.z],
		"yaw": player.rotation.y,
	})
	Game.current_door = door_id
	Game.current_room = title
	_enter_room(door_id, room_id, title)


func _on_door_locked(title: String, key_id: String) -> void:
	_play_sfx("door_locked", -8.0)
	var key_name := "CHAVE DO ARQUIVO" if key_id == "chave_arquivo" else "CHAVE DA SAÍDA"
	hud.subtitle("%s TRANCADA. Procure a %s." % [title.to_upper(), key_name], 4.0)


func _enter_room(door_id: String, room_id: int, title: String) -> void:
	mode = "room"
	_play_sfx("door_creak", -10.0)
	Music.play("office" if title == "Escritório" else "safe")
	if player != null:
		player.set_surface("wood")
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
	room.notice.connect(_on_room_notice)
	room.escaped.connect(_on_room_escaped)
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


func _on_room_notice(text: String) -> void:
	hud.subtitle(text, 5.0)


func _on_room_escaped() -> void:
	if mode == "dead":
		return
	mode = "dead"
	Game.set_flag("escaped", true)
	Game.save_game(true)
	hud.subtitle("SAÍDA. A fita termina aqui.", 8.0)
	await get_tree().create_timer(6.0).timeout
	_to_menu()


func _on_prologue_map_taken() -> void:
	Game.set_flag("map_taken", true)
	prologue_map.set_context(player)
	hud.subtitle("MAPA DO ARQUIVO. PRESSIONE M. SÓ O ESCRITÓRIO ESTÁ MARCADO.", 7.0)


func _on_prologue_office() -> void:
	Game.set_flag("reached_office", true)
	Game.set_flag("prologue_done", true)
	prologue_map.close()
	_enter_room("D01", 0, "Escritório")


func _on_room_exit() -> void:
	if mode != "room":
		return
	Music.play("explore")
	var ret: Array = Game.get_flag("last_return_pos", [0.0, 0.0, 0.0])
	var yaw := float(Game.get_flag("last_return_yaw", 0.0))
	var from_prologue := bool(Game.get_flag("prologue_done", false))
	room.queue_free()
	room = null
	_load_maze()
	_play_sfx("door_creak", -12.0)
	if from_prologue:
		# O prólogo inteiro ficou para trás. Ao sair do Escritório, o jogador
		# precisa reaparecer no corredor do Arquivo, em frente à porta D01.
		var d: Dictionary = maze.door_by_id("D01") if maze != null else {}
		if not d.is_empty():
			var n: Vector3 = d.get("normal", Vector3.ZERO)
			var p: Vector3 = d.get("position", maze.spawn_position) - n * 1.55
			p.y = 0.05
			var face_yaw := atan2(-n.x, -n.z)
			player.teleport(p, face_yaw)
		Game.set_flag("prologue_done", false)
	else:
		player.teleport(_to_vec3(ret), yaw)
	player.set_surface("concrete")
	Game.set_flag("reached_office", true)
	Game.save_game(true)
	hud.subtitle("A CÂMERA CONTINUA GRAVANDO. O ARQUIVO NÃO TERMINOU.", 5.0)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("map"):
		if _any_map_open():
			_close_map()
			get_viewport().set_input_as_handled()
			return
		if not bool(Game.get_flag("has_map", false)):
			if mode == "prologue" or mode == "maze" or mode == "room":
				hud.subtitle("VOCÊ AINDA NÃO TEM UM MAPA.", 3.0)
			get_viewport().set_input_as_handled()
			return
		if mode == "prologue":
			_open_prologue_map()
			get_viewport().set_input_as_handled()
			return
		if mode == "maze" or mode == "room":
			_open_map()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("pause"):
		if room != null and room._open:
			return
		if _any_map_open():
			_close_map()
			get_viewport().set_input_as_handled()
			return
		if player != null and player.cinematic:
			get_viewport().set_input_as_handled()
			return
		if mode == "maze" or mode == "room" or mode == "prologue":
			_toggle_pause()
			get_viewport().set_input_as_handled()
		elif mode == "paused":
			_toggle_pause()
			get_viewport().set_input_as_handled()


func _any_map_open() -> bool:
	return (map_view != null and map_view.is_open) or (prologue_map != null and prologue_map.is_open)


func _open_prologue_map() -> void:
	if player == null or prologue == null:
		return
	hud.visible = false
	prologue_map.open(player)
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _open_map() -> void:
	if maze == null or player == null:
		return
	hud.visible = false
	map_view.open(maze, player)
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _close_map() -> void:
	if map_view != null:
		map_view.close()
	if prologue_map != null:
		prologue_map.close()
	get_tree().paused = false
	if hud != null and mode != "menu":
		hud.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _toggle_pause() -> void:
	if mode == "paused":
		mode = "maze" if room == null and prologue == null else ("room" if room != null else "prologue")
		pause_layer.visible = false
		get_tree().paused = false
		Game.duck_audio(false)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		if mode != "maze" and mode != "room" and mode != "prologue":
			return
		mode = "paused"
		pause_layer.visible = true
		get_tree().paused = true
		Game.duck_audio(true)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Game.save_game(true)
		if _pause_first != null:
			_pause_first.grab_focus()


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
	Music.stop(0.8)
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
	if Game.in_game and (mode == "maze" or mode == "room" or mode == "prologue"):
		Game.add_playtime(delta)
	if vhs_mat != null and player != null and is_instance_valid(player):
		vhs_mat.set_shader_parameter("nv", player.nv_blend)
	if mode == "maze" and entity != null and is_instance_valid(entity) and player != null and is_instance_valid(player):
		var st: int = entity.state
		if st == Entity.State.HUNT:
			Music.play("chase")
		elif st == Entity.State.LISTEN or entity.global_position.distance_to(player.global_position) < 14.0:
			Music.play("tension")
		else:
			Music.play("explore")
	if hud != null and hud.visible:
		hud.set_time(Game.playtime_text())
		if player != null and is_instance_valid(player):
			hud.set_battery(player.battery_ratio())
			hud.set_prompt(player.current_prompt)
			hud.set_night_vision(player.night_vision)
		if entity != null and is_instance_valid(entity):
			hud.set_threat(entity.threat_level())
	if mode == "paused" and _pause_tape != null:
		_pause_tape.text = "ARQUIVO  ·  03/12/2026  ·  SP " + Game.playtime_text()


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
	prologue = null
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
	if v is String:
		# Saves antigos gravaram Vector3 como "(x, y, z)".
		var s := (v as String).replace("(", "").replace(")", "").strip_edges()
		var parts := s.split(",")
		if parts.size() >= 3:
			return Vector3(float(parts[0]), float(parts[1]), float(parts[2]))
	return Vector3.ZERO
