class_name ElePresence
extends Node3D
## Presença mínima do "Ele" para o M0. Sem navmesh nos quartos procedurais:
## a perseguição usa movimento direto como fallback declarado no BUILD_LOG.
## Sem combate e sem game over.

enum State { DORMANT, STALK, CHASE, RETREAT }

var player: PlayerCharacter
var director: ThreatDirector
var state := State.DORMANT
var state_time := 0.0
var last_noise := Vector3.ZERO
var speed_stalk := 1.65
var speed_chase := 2.75
var _visual: Node3D
var _eyes: MeshInstance3D


func _ready() -> void:
	_build_visual()


func setup(p: PlayerCharacter, d: ThreatDirector) -> void:
	player = p
	director = d
	if director != null:
		director.heard_noise.connect(_on_heard_noise)
		director.saw_player.connect(_on_saw_player)


func _build_visual() -> void:
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.31
	cap.height = 1.85
	body.mesh = cap
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.012, 0.014, 0.012)
	mat.roughness = 0.98
	body.material_override = mat
	body.position.y = 0.92
	add_child(body)
	_eyes = MeshInstance3D.new()
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.032
	eye_mesh.height = 0.064
	_eyes.mesh = eye_mesh
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.65, 0.03, 0.02)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(0.9, 0.02, 0.01)
	eye_mat.emission_energy_multiplier = 2.2
	_eyes.material_override = eye_mat
	_eyes.position = Vector3(0.10, 1.66, -0.24)
	add_child(_eyes)


func _physics_process(delta: float) -> void:
	if player == null or not is_inside_tree():
		return
	state_time += delta
	if state == State.DORMANT:
		_scan()
		return
	if state == State.STALK:
		_move_toward(last_noise, speed_stalk, delta)
		if state_time > 5.0:
			_set_state(State.RETREAT)
		_scan()
		return
	if state == State.CHASE:
		_move_toward(player.global_position, speed_chase, delta)
		if state_time > 6.5 or player.hidden:
			_set_state(State.RETREAT)
		return
	if state == State.RETREAT:
		var away := global_position + (global_position - player.global_position).normalized() * 4.0
		_move_toward(away, speed_chase, delta)
		if state_time > 3.0:
			_set_state(State.DORMANT)


func _scan() -> void:
	if player == null or player.hidden:
		return
	var to := player.global_position - global_position
	if to.length() > 22.0:
		return
	var forward := -global_transform.basis.z
	if forward.dot(to.normalized()) < cos(deg_to_rad(30.0)):
		return
	if director != null:
		director.report_sight()
	_set_state(State.CHASE)


func _on_heard_noise(pos: Vector3, loudness: float) -> void:
	if player == null:
		return
	var range_m := 16.0 * player.hearing_multiplier
	var d := global_position.distance_to(pos)
	if loudness < 0.15 or d > range_m:
		return
	last_noise = pos
	_set_state(State.STALK)


func _on_saw_player() -> void:
	if player != null and not player.hidden:
		_set_state(State.CHASE)


func _set_state(next: State) -> void:
	state = next
	state_time = 0.0
	visible = next != State.DORMANT
	if _eyes != null:
		_eyes.visible = next != State.DORMANT


func _move_toward(target: Vector3, speed: float, delta: float) -> void:
	var flat_target := Vector3(target.x, global_position.y, target.z)
	var direction := flat_target - global_position
	if direction.length() < 0.05:
		return
	global_position += direction.normalized() * speed * delta
	var look := Vector3(direction.x, 0.0, direction.z)
	if look.length() > 0.01:
		rotation.y = atan2(-look.x, -look.z)
