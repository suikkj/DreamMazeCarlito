class_name Entity
extends CharacterBody3D
## "Ele": a criatura do Arquivo.
##
## FSM enxuta: DORMANT -> PATROL -> LISTEN -> HUNT. Percepção (distância,
## cone de visão e um raycast) e escuta (passos do jogador) alimentam a decisão;
## o caminho vem do AStarGrid2D do Maze. Não entra em salas: elas são cenas
## separadas e a criatura não é instanciada nelas.

enum State { DORMANT, PATROL, LISTEN, HUNT, STUNNED }

const PATROL_SPEED := 1.05
const HUNT_SPEED := 2.62
const SIGHT_RANGE := 22.0
const SIGHT_HALF_ANGLE := 0.72
const CATCH_DIST := 0.95
const HEAR_RANGE := 17.0

var maze: MazeBuilder
var activate_after := 20.0
var state: State = State.DORMANT
var last_known := Vector3.ZERO
var player: PlayerCharacter

var _path: Array[Vector2i] = []
var _path_i := 0
var _repath := 0.0
var _state_time := 0.0
var _lost_time := 0.0
var _heard_pos := Vector3.ZERO
var _heard_time := 0.0
var _activation := 0.0
var _growl_cd := 0.0

var _head: Node3D
var _eye_l: MeshInstance3D
var _eye_r: MeshInstance3D
var _heart: AudioStreamPlayer
var _chase: AudioStreamPlayer
var _breath: AudioStreamPlayer3D

var _ray_exclude: Array[RID] = []


func _ready() -> void:
	add_to_group("entity")
	collision_layer = 8
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 2.4
	shape.shape = cap
	shape.position.y = 1.2
	add_child(shape)
	_build_body()
	_build_audio()
	player = get_tree().get_first_node_in_group("player") as PlayerCharacter
	_ray_exclude = [get_rid()]


func _build_body() -> void:
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.028, 0.030, 0.026)
	dark.roughness = 0.92
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.045, 0.047, 0.040)
	cloth.roughness = 1.0
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.52, 0.50, 0.42)
	skin.roughness = 0.85

	var legs := MeshInstance3D.new()
	var leg_mesh := CylinderMesh.new()
	leg_mesh.top_radius = 0.30
	leg_mesh.bottom_radius = 0.34
	leg_mesh.height = 1.15
	leg_mesh.radial_segments = 8
	legs.mesh = leg_mesh
	legs.material_override = dark
	legs.position.y = 0.58
	add_child(legs)

	var coat := MeshInstance3D.new()
	var coat_mesh := CylinderMesh.new()
	coat_mesh.top_radius = 0.26
	coat_mesh.bottom_radius = 0.46
	coat_mesh.height = 1.55
	coat_mesh.radial_segments = 9
	coat.mesh = coat_mesh
	coat.material_override = cloth
	coat.position.y = 1.42
	add_child(coat)

	var shoulders := MeshInstance3D.new()
	var sh_mesh := BoxMesh.new()
	sh_mesh.size = Vector3(0.72, 0.22, 0.32)
	shoulders.mesh = sh_mesh
	shoulders.material_override = cloth
	shoulders.position.y = 2.12
	add_child(shoulders)

	_head = Node3D.new()
	_head.position.y = 2.38
	add_child(_head)
	var skull := MeshInstance3D.new()
	var sk := SphereMesh.new()
	sk.radius = 0.19
	sk.height = 0.42
	skull.mesh = sk
	skull.material_override = skin
	_head.add_child(skull)
	var jaw := MeshInstance3D.new()
	var jm := BoxMesh.new()
	jm.size = Vector3(0.22, 0.16, 0.18)
	jaw.mesh = jm
	jaw.material_override = skin
	jaw.position = Vector3(0, -0.13, -0.04)
	_head.add_child(jaw)

	var brim := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.42
	bm.bottom_radius = 0.42
	bm.height = 0.035
	bm.radial_segments = 16
	brim.mesh = bm
	brim.material_override = dark
	brim.position.y = 0.17
	_head.add_child(brim)
	var crown := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.22
	cm.bottom_radius = 0.24
	cm.height = 0.30
	cm.radial_segments = 12
	crown.mesh = cm
	crown.material_override = dark
	crown.position.y = 0.33
	_head.add_child(crown)

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.6, 0.02, 0.02)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(0.9, 0.03, 0.02)
	eye_mat.emission_energy_multiplier = 3.2
	for sx: float in [-0.075, 0.075]:
		var eye := MeshInstance3D.new()
		var em := SphereMesh.new()
		em.radius = 0.026
		em.height = 0.05
		eye.mesh = em
		eye.material_override = eye_mat
		eye.position = Vector3(sx, 0.02, -0.175)
		_head.add_child(eye)
		if sx < 0:
			_eye_l = eye
		else:
			_eye_r = eye

	var glow := OmniLight3D.new()
	glow.light_color = Color(0.55, 0.02, 0.02)
	glow.light_energy = 0.55
	glow.omni_range = 2.2
	glow.position = Vector3(0, 2.38, -0.12)
	add_child(glow)


func _build_audio() -> void:
	_heart = AudioStreamPlayer.new()
	_heart.bus = &"Creature"
	_heart.volume_db = -60.0
	add_child(_heart)
	_chase = AudioStreamPlayer.new()
	_chase.bus = &"Creature"
	_chase.volume_db = -60.0
	add_child(_chase)
	_breath = AudioStreamPlayer3D.new()
	_breath.bus = &"Creature"
	_breath.unit_size = 6.0
	_breath.volume_db = -14.0
	add_child(_breath)
	_heart.stream = _loop("res://assets/audio/heartbeat.wav")
	_chase.stream = _loop("res://assets/audio/chase.wav")
	_breath.stream = _load("res://assets/audio/creature_breath.wav")
	if _breath.stream != null:
		_breath.play()


func _load(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		return load(path)
	return null


func _loop(path: String) -> AudioStream:
	var s := _load(path)
	if s is AudioStreamWAV:
		var w := s as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)
	return s


func teleport_to(pos: Vector3) -> void:
	global_position = pos
	last_known = pos
	_path.clear()


func threat_level() -> float:
	if state == State.HUNT:
		return 1.0
	if state == State.LISTEN:
		return 0.55
	if state == State.PATROL:
		return 0.25
	return 0.0


func hear_noise(pos: Vector3, intensity: float) -> void:
	if state == State.DORMANT or state == State.STUNNED:
		return
	if intensity < 0.18:
		return
	var d := global_position.distance_to(pos)
	if d < HEAR_RANGE * clampf(intensity, 0.2, 1.4):
		_heard_pos = pos
		_heard_time = 2.8
		if state == State.PATROL:
			_enter(State.LISTEN)


func _enter(s: State) -> void:
	state = s
	_state_time = 0.0
	_path.clear()


func _physics_process(delta: float) -> void:
	_state_time += delta
	_growl_cd = maxf(0.0, _growl_cd - delta)
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as PlayerCharacter
	if maze == null or player == null:
		return

	if state == State.DORMANT:
		_activation += delta
		if _activation >= activate_after:
			_enter(State.PATROL)
			_play_stinger()
		return

	var to_player := player.global_position - global_position
	var dist := to_player.length()
	var sees := _can_see_player()
	if sees:
		last_known = player.global_position
		_lost_time = 0.0
		if state != State.HUNT:
			_enter(State.HUNT)
			_play_stinger()
	elif state == State.HUNT:
		_lost_time += delta
		if _lost_time > 7.0:
			_enter(State.PATROL)

	if _heard_time > 0.0:
		_heard_time -= delta
		if dist < 12.0 and state == State.PATROL:
			last_known = _heard_pos
			_enter(State.HUNT)
		elif state == State.LISTEN and _state_time > 1.6:
			last_known = _heard_pos
			_enter(State.HUNT)

	match state:
		State.PATROL:
			_update_patrol(delta)
		State.LISTEN:
			velocity = Vector3.ZERO
			var target_yaw := atan2(to_player.x, to_player.z)
			rotation.y = lerp_angle(rotation.y, target_yaw, 2.5 * delta)
			_head.rotation.z = lerpf(_head.rotation.z, 0.22, 1.5 * delta)
			if _state_time > 2.4:
				_enter(State.PATROL)
		State.HUNT:
			_head.rotation.z = lerpf(_head.rotation.z, 0.0, 4.0 * delta)
			_move_along_path(delta, HUNT_SPEED, last_known)
			if dist < CATCH_DIST:
				_catch()
		State.STUNNED:
			velocity = Vector3.ZERO

	move_and_slide()
	_update_audio(dist)


func _update_patrol(_delta: float) -> void:
	if _path.is_empty() or _path_i >= _path.size():
		var c := maze.random_walkable_cell_far(global_position, 8.0)
		_path = maze.path_cells(global_position, maze.cell_to_world(c))
		_path_i = 0
	_move_along_path(_delta, PATROL_SPEED, Vector3.ZERO)


func _move_along_path(delta: float, speed: float, target: Vector3) -> void:
	_repath -= delta
	if _repath <= 0.0:
		_repath = 0.45 if state == State.HUNT else 1.2
		var dest := target if target != Vector3.ZERO else _path_end()
		if dest != Vector3.ZERO:
			_path = maze.path_cells(global_position, dest)
			_path_i = 0
			if _path.size() > 1 and global_position.distance_to(maze.cell_to_world(_path[0])) < 1.6:
				_path_i = 1
	if _path.is_empty():
		velocity = Vector3.ZERO
		return
	var wp := maze.cell_to_world(_path[_path_i])
	var to := wp - global_position
	to.y = 0.0
	if to.length() < 0.55:
		_path_i += 1
		if _path_i >= _path.size():
			velocity = Vector3.ZERO
			return
		wp = maze.cell_to_world(_path[_path_i])
		to = wp - global_position
		to.y = 0.0
	var dir := to.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.2
	if dir.length() > 0.01:
		var target_yaw := atan2(dir.x, dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, 6.0 * delta)


func _path_end() -> Vector3:
	if _path.is_empty():
		return Vector3.ZERO
	return maze.cell_to_world(_path[_path.size() - 1])


func _can_see_player() -> bool:
	var eye := global_position + Vector3(0, 2.1, 0)
	var target := player.global_position + Vector3(0, 1.35, 0)
	var to := target - eye
	var d := to.length()
	if d > SIGHT_RANGE:
		return false
	var fwd := -global_transform.basis.z
	if fwd.dot(to.normalized()) < cos(SIGHT_HALF_ANGLE):
		return false
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(eye, target)
	q.collision_mask = 1 | 2
	q.exclude = _ray_exclude
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return false
	var col: Object = hit.get("collider")
	return col == player


func _catch() -> void:
	if player.alive:
		player.die()
		_enter(State.STUNNED)
		_play_stinger()


func _update_audio(dist: float) -> void:
	var prox := clampf(1.0 - dist / 26.0, 0.0, 1.0)
	var heart_db := lerpf(-42.0, -8.0, prox)
	if state == State.HUNT:
		heart_db = lerpf(-10.0, -4.0, prox)
	_heart.volume_db = lerpf(_heart.volume_db, heart_db, 0.08)
	if _heart.stream != null and not _heart.playing:
		_heart.play()
	var chase_db := -60.0
	if state == State.HUNT:
		chase_db = lerpf(-24.0, -9.0, prox)
	_chase.volume_db = lerpf(_chase.volume_db, chase_db, 0.05)
	if _chase.stream != null:
		if _chase.volume_db > -55.0 and not _chase.playing:
			_chase.play()
		elif _chase.volume_db <= -55.0 and _chase.playing:
			_chase.stop()
	if _breath != null:
		_breath.volume_db = lerpf(-30.0, -10.0, prox)


func _play_stinger() -> void:
	if _growl_cd > 0.0:
		return
	_growl_cd = 5.0
	var p := AudioStreamPlayer3D.new()
	p.bus = &"Creature"
	p.stream = _load("res://assets/audio/stinger.wav")
	p.unit_size = 18.0
	p.volume_db = -6.0
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


func _process(delta: float) -> void:
	if _head != null and state != State.LISTEN:
		_head.rotation.x = sin(Time.get_ticks_msec() / 900.0) * 0.03
	var pulse := 0.8 + 0.2 * sin(Time.get_ticks_msec() / 240.0)
	if _eye_l != null:
		_eye_l.scale = Vector3.ONE * pulse
	if _eye_r != null:
		_eye_r.scale = Vector3.ONE * pulse
