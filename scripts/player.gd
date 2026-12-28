class_name PlayerCharacter
extends CharacterBody3D
## Carlito: primeira pessoa, câmera na mão.
##
## - Olhar com mouse (yaw no corpo, pitch na cabeça).
## - Andar/correr/agachar com aceleração e atrito.
## - Câmera de vídeo com visão noturna, bateria e tremor de mão.
## - Interação por raycast em Area3D (camada 4) com prompt no HUD.

signal battery_empty
signal caught
signal night_vision_changed(on: bool)
signal hide_changed(hidden: bool)
signal mic_changed(on: bool)
signal scared(strength: float)
signal focus_changed(on: bool)

const WALK_SPEED := 2.15
const RUN_SPEED := 4.05
const CROUCH_SPEED := 1.05
const ACCEL := 13.0
const FRICTION := 15.0
const GRAVITY := 19.0
const MOUSE_SENS := 0.0022

const CAM_HEIGHT := 1.58
const CAM_CROUCH_HEIGHT := 1.05

var current_prompt := ""
var _focus_area: Area3D
var foco_exato := false          # Fita 02: parede tapa a interação, e a área que envolve a lente continua valendo
var _focus_cb: Callable
var _focus_it: Interactable3D
var _drag_it: Interactable3D
var _drag_moved := false
var battery := 100.0
var night_vision := false
var nv_blend := 0.0
var noise_level := 0.0
var alive := true
var mouse_sens := 0.0022
## Opções de câmera (apply_camera_settings, chamado no _ready e a cada
## settings_changed): campo de visão, eixo Y, balanço, tremor de mão e
## "reduzir movimento". Os padrões reproduzem exatamente o comportamento original.
var _fov_base := 74.0
var _invert_y := false
## Zoom da filmadora na roda do mouse. Só a Fita 02 liga (zoom_max > 1); com 1.0 nada muda.
var zoom := 1.0
var zoom_max := 1.0
var _zoom_em := Vector3.ZERO
var _bob_scale := 1.0
var _shake_scale := 1.0
var _reduce_motion := false
var cinematic := false
## Viagem do elevador (b03): trava só o andar/mão; o olhar com mouse continua livre.
var travel_lock := false
var travel_shake := 0.0
var _travel_clock := 0.0
var footstep_surface := "concrete"
var hidden := false
var holding_breath := false
var hearing_multiplier := 1.0
var mic_on := false
var focusing := false
var _hide_exit_pos := Vector3.ZERO
var _hide_exit_yaw := 0.0

var _pitch := 0.0
var _target_yaw := 0.0
var _target_pitch := 0.0
var _bob := 0.0
var _sway := Vector3.ZERO
var _step_timer := 0.0
var _hurt_cooldown := 0.0
var _scare_time := 0.0
var _scare_strength := 0.0
var _scare_duration := 1.2
var _transitioning := false
var _hide_tween: Tween
var _saved_near := 0.04
var _saved_collision_layer := 2
var _saved_collision_mask := 1

var head: Node3D
var camera: Camera3D
var ray: RayCast3D
var camcorder: Node3D
var _arms: Node3D
var _show_viewmodel := false
var _show_arms := false
var _battery_label: Label

var _step_sounds: Array[AudioStream] = []
var _step_wood: Array[AudioStream] = []
var _step_metal: Array[AudioStream] = []
var _step_tile: Array[AudioStream] = []
var _step_carpet: Array[AudioStream] = []
var step_extra := {}                 # chão -> Array[AudioStream]; a Fita 02 traz areia, mato, brita, borracha e água rasa
var _breath: AudioStreamPlayer
var _step_player: AudioStreamPlayer3D
var _nv_player: AudioStreamPlayer
var _nv_on_sound: AudioStream = null
var _nv_off_sound: AudioStream = null


## Fita 02: agachar encolhe também o corpo (passa por porta baixa), e ela só levanta onde cabe em pé.
var agacha_corpo := false
var cam_agachada := CAM_CROUCH_HEIGHT
var _corpo_forma: CollisionShape3D
var _corpo_baixo := false


func _encolher(baixo: bool) -> void:
	_corpo_baixo = baixo
	(_corpo_forma.shape as CapsuleShape3D).height = 1.02 if baixo else 1.72
	_corpo_forma.position.y = 0.51 if baixo else 0.86


func _teto_baixo() -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.28
	c.height = 1.60
	q.shape = c
	q.transform = Transform3D(Basis.IDENTITY, global_position + Vector3(0, 0.92, 0))
	q.collision_mask = collision_mask
	q.exclude = [get_rid()]
	return not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1
	wall_min_slide_angle = 0.0            # com os 15° do motor, dar de frente na quina de um batente parava o corpo (scenes/test/quina.tscn)
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.72
	shape.shape = cap
	shape.position.y = 0.86
	add_child(shape)
	_corpo_forma = shape

	head = Node3D.new()
	head.name = "Head"
	head.position.y = CAM_HEIGHT
	add_child(head)

	camera = Camera3D.new()
	camera.name = "Camera"
	camera.current = true
	camera.fov = 74.0
	camera.near = 0.04
	camera.far = 90.0
	head.add_child(camera)

	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -2.6)
	ray.collision_mask = 4
	ray.collide_with_areas = true
	ray.collide_with_bodies = false
	camera.add_child(ray)

	# câmera física segurada nas mãos: só aparece na abertura, antes do viewfinder
	camcorder = Node3D.new()
	camcorder.name = "CamcorderProp"
	camcorder.visible = false
	camera.add_child(camcorder)
	var body := MeshInstance3D.new()
	body.name = "CameraBody"
	var bb := BoxMesh.new()
	bb.size = Vector3(0.17, 0.115, 0.21)
	body.mesh = bb
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0.035, 0.038, 0.033)
	black.roughness = 0.55
	black.metallic = 0.25
	body.material_override = black
	body.position = Vector3(0.21, -0.17, -0.43)
	camcorder.add_child(body)
	var lens := MeshInstance3D.new()
	lens.name = "CameraLens"
	var lc := CylinderMesh.new()
	lc.top_radius = 0.06
	lc.bottom_radius = 0.07
	lc.height = 0.08
	lc.radial_segments = 16
	lens.mesh = lc
	lens.material_override = black
	lens.rotation.x = PI / 2.0
	lens.position = Vector3(0.21, -0.16, -0.54)
	camcorder.add_child(lens)
	var rec := MeshInstance3D.new()
	rec.name = "CameraRec"
	var rs := SphereMesh.new()
	rs.radius = 0.014
	rs.height = 0.028
	rec.mesh = rs
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.65, 0.04, 0.03)
	red.emission_enabled = true
	red.emission = Color(0.9, 0.03, 0.02)
	red.emission_energy_multiplier = 1.6
	rec.material_override = red
	rec.position = Vector3(0.28, -0.11, -0.44)
	camcorder.add_child(rec)
	# antebraço/mão segurando o corpo, para não parecer uma caixa flutuando
	var arm := MeshInstance3D.new()
	arm.name = "CameraArm"
	var ab := BoxMesh.new()
	ab.size = Vector3(0.10, 0.10, 0.42)
	arm.mesh = ab
	var sleeve := StandardMaterial3D.new()
	sleeve.albedo_color = Color(0.12, 0.13, 0.12)
	sleeve.roughness = 0.94
	arm.material_override = sleeve
	arm.position = Vector3(0.30, -0.43, -0.18)
	arm.rotation = Vector3(-0.42, 0.10, 0.0)
	camcorder.add_child(arm)
	var grip := MeshInstance3D.new()
	grip.name = "CameraGrip"
	var gb := BoxMesh.new()
	gb.size = Vector3(0.08, 0.17, 0.10)
	grip.mesh = gb
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.34, 0.25, 0.19)
	skin.roughness = 0.86
	grip.material_override = skin
	grip.position = Vector3(0.26, -0.22, -0.32)
	grip.rotation.z = -0.18
	camcorder.add_child(grip)

	# Modelo de camcorder CC0 da Mint: substitui a caixa procedural quando disponível.
	var cam_model := AssetLibrary.instantiate("camcorder")
	if cam_model != null:
		cam_model.name = "HeldCamcorder"
		cam_model.scale = Vector3.ONE * 0.115
		cam_model.position = Vector3(0.08, -0.07, -0.36)
		var cam_yaw := 315.0
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--camrot="):
				cam_yaw = float(a.split("=")[1])
		cam_model.rotation_degrees = Vector3(0, cam_yaw, 0)
		camcorder.add_child(cam_model)
		_style_camcorder(cam_model)
		for child in camcorder.get_children():
			if child != cam_model and child is MeshInstance3D:
				child.visible = false

		# Braços em primeira pessoa (OpenGameArt CC0, pose estática):
		# antebraços e mãos reais, com a filmadora apoiada entre eles.
		var arms := _load_gltf("res://assets_sourced/oga/fps_arms_viewmodel.glb")
		if arms != null:
			arms.name = "FpsArms"
			arms.scale = Vector3.ONE * 0.78
			arms.position = Vector3(0.05, -0.37, -1.0)
			arms.rotation_degrees = Vector3(-4, 0, 0)
			_apply_arm_material(arms)
			camera.add_child(arms)
			# A câmera é o ponto de vista: em found footage não há um segundo
			# corpo flutuando na frente da lente. O viewmodel fica desligado por
			# padrão e só aparece com --showhands, para inspeção do asset.
			_arms = arms
			# Sem mãos/viewmodel por padrão: os braços low-poly ficavam
			# ocupando o centro da tela e cobrindo o HUD. --showhands é
			# apenas inspeção de QA; --noarms continua aceito.
			_show_arms = OS.get_cmdline_user_args().has("--showhands")
			if OS.get_cmdline_user_args().has("--noarms"):
				_show_arms = false
			arms.visible = _show_arms
			_show_viewmodel = _show_arms
		# o conjunto fica entre as mãos, na altura do peito; não no canto solto.
		camcorder.scale = Vector3(0.46, 0.46, 0.46)
		camcorder.position = Vector3(0.10, -0.22, -0.24)
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--campos="):
				var cp := a.split("=", true, 1)[1].split(",")
				if cp.size() == 3:
					camcorder.position = Vector3(float(cp[0]), float(cp[1]), float(cp[2]))
			if a.begins_with("--camscale="):
				var cs := float(a.split("=", true, 1)[1])
				camcorder.scale = Vector3.ONE * cs
			if a.begins_with("--armspos="):
				var ap := a.split("=", true, 1)[1].split(",")
				if ap.size() == 3 and arms != null:
					arms.position = Vector3(float(ap[0]), float(ap[1]), float(ap[2]))

	# preenchimento de exposição da câmera removido: a luz acompanhava o
	# jogador e clareava o cenário. A exposição agora é só do ambiente.
	_step_player = AudioStreamPlayer3D.new()
	_step_player.bus = &"SFX"
	_step_player.unit_size = 4.0
	add_child(_step_player)
	_breath = AudioStreamPlayer.new()
	_breath.bus = &"SFX"
	_breath.volume_db = -20.0
	add_child(_breath)
	_nv_player = AudioStreamPlayer.new()
	_nv_player.bus = &"UI"
	_nv_player.volume_db = -12.0
	add_child(_nv_player)

	_load_audio()
	randomize()
	_target_yaw = rotation.y
	_target_pitch = _pitch
	Input.mouse_mode = Game.capture_mode()
	apply_camera_settings()
	if not Game.settings_changed.is_connected(apply_camera_settings):
		Game.settings_changed.connect(apply_camera_settings)


func _style_camcorder(root: Node) -> void:
	var plastic := StandardMaterial3D.new()
	plastic.albedo_color = Color(0.055, 0.060, 0.052)
	plastic.roughness = 0.42
	plastic.metallic = 0.25
	plastic.cull_mode = BaseMaterial3D.CULL_DISABLED
	for child in root.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).material_override = plastic
			(child as MeshInstance3D).layers = 2
			(child as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_style_camcorder(child)


func _hide_plinth(root: Node) -> void:
	for child in root.get_children():
		if child.name.to_lower().contains("plinth"):
			child.visible = false
		_hide_plinth(child)


func _load_gltf(path: String) -> Node3D:
	if not ResourceLoader.exists(path) and not FileAccess.file_exists(path):
		return null
	# No build exportado o .glb cru não está no PCK; o importado está.
	if ResourceLoader.exists(path):
		var packed := load(path) as PackedScene
		if packed != null:
			return packed.instantiate() as Node3D
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(path, state)
	if err != OK:
		push_warning("GLTF load failed: %s (%s)" % [path, err])
		return null
	var root := doc.generate_scene(state)
	return root as Node3D


func _apply_arm_material(root: Node) -> void:
	if root is MeshInstance3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.58, 0.42, 0.32)
		m.roughness = 0.82
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.emission_enabled = true
		m.emission = Color(0.07, 0.045, 0.03)
		m.emission_energy_multiplier = 0.35
		(root as MeshInstance3D).material_override = m
		(root as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in root.get_children():
		if child is MeshInstance3D:
			var cm := StandardMaterial3D.new()
			cm.albedo_color = Color(0.58, 0.42, 0.32)
			cm.roughness = 0.82
			cm.cull_mode = BaseMaterial3D.CULL_DISABLED
			cm.emission_enabled = true
			cm.emission = Color(0.07, 0.045, 0.03)
			cm.emission_energy_multiplier = 0.35
			(child as MeshInstance3D).material_override = cm
			(child as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			(child as MeshInstance3D).layers = 2
			(child as MeshInstance3D).visible = true
		_apply_arm_material(child)

func _dump_node(root: Node, depth: int) -> void:
	if depth > 3:
		return
	for child in root.get_children():
		var vis := (child as CanvasItem).visible if child is CanvasItem else (child as Node3D).visible if child is Node3D else true
		print("  ".repeat(depth), child.name, " ", child.get_class(), " vis=", vis)
		_dump_node(child, depth + 1)


func _load_audio() -> void:
	for i in range(1, 9):
		var p := "res://assets/audio/step_concrete_%d.ogg" % i
		if ResourceLoader.exists(p):
			_step_sounds.append(load(p))
	for i in range(1, 7):
		var w := "res://assets/audio/step_wood_%d.ogg" % i
		if ResourceLoader.exists(w):
			_step_wood.append(load(w))
	for i in range(1, 7):
		var m := "res://assets/audio/step_metal_%d.ogg" % i
		if ResourceLoader.exists(m):
			_step_metal.append(load(m))
	for i in range(1, 7):
		var t := "res://assets/audio/step_tile_%d.ogg" % i
		if ResourceLoader.exists(t):
			_step_tile.append(load(t))
	for i in range(1, 7):
		var cp := "res://assets/audio/step_carpet_%d.ogg" % i
		if ResourceLoader.exists(cp):
			_step_carpet.append(load(cp))
	if _step_sounds.is_empty():
		for i in range(1, 5):
			var p := "res://assets/audio/step_%d.ogg" % i
			if ResourceLoader.exists(p):
				_step_sounds.append(load(p))
	var b := "res://assets/audio/breath.ogg"
	if ResourceLoader.exists(b):
		_breath.stream = load(b)
		_breath.play()
	if ResourceLoader.exists("res://assets/audio/nv_on.ogg"):
		_nv_on_sound = load("res://assets/audio/nv_on.ogg")
	if ResourceLoader.exists("res://assets/audio/nv_off.ogg"):
		_nv_off_sound = load("res://assets/audio/nv_off.ogg")


## Giro da câmera para um deslocamento do mouse (separado para o QA e para o
## "inverter eixo Y" das Opções).
func _apply_mouse_look(rel: Vector2) -> void:
	_target_yaw -= rel.x * mouse_sens / zoom
	var dy := rel.y * mouse_sens / zoom * (-1.0 if _invert_y else 1.0)
	_target_pitch = clampf(_target_pitch - dy, -1.35, 1.35)


## O movimento que chegou é olhar? Mouse preso na janela, ou o analógico direito (que Controle traduz em movimento de mouse).
func _olha() -> bool:
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Controle.ativo


## Um clique da roda do mouse: +1 aproxima, -1 afasta.
func mudar_zoom(passo: int) -> void:
	if zoom_max <= 1.0:
		return
	zoom = clampf(zoom * pow(1.25, passo), 1.0, zoom_max)
	if zoom < 1.04:
		zoom = 1.0
	_zoom_em = global_position


## Lê as opções de câmera/controles de Game.settings. Padrões = jogo original
## (sensibilidade 1.0 → 0.0022, fov 74, balanço 1.0, tremor 1.0).
func apply_camera_settings() -> void:
	var s: Dictionary = Game.settings
	mouse_sens = MOUSE_SENS * clampf(float(s.get("sensitivity", 1.0)), 0.2, 2.5)
	_invert_y = bool(s.get("invert_y", false))
	_fov_base = clampf(float(s.get("fov", 74.0)), 70.0, 100.0)
	_reduce_motion = bool(s.get("reduce_motion", false))
	_bob_scale = 0.0 if _reduce_motion else clampf(float(s.get("head_bob", 1.0)), 0.0, 1.5)
	_shake_scale = 0.0 if _reduce_motion else clampf(float(s.get("hand_shake", 1.0)), 0.0, 2.0)
	if camera != null:
		camera.fov = _fov_base


func _unhandled_input(event: InputEvent) -> void:
	if cinematic:
		return
	if travel_lock:
		# Na viagem do elevador só o olhar responde: o mouse gira a câmera, o
		# resto (interagir, visão noturna, microfone, esconder) fica suspenso.
		if event is InputEventMouseMotion and _olha():
			_apply_mouse_look((event as InputEventMouseMotion).relative)
		return
	if _transitioning:
		# Durante a entrada ainda dá para abortar com E; o mouse fica
		# bloqueado para o tween conduzir a câmera.
		if event.is_action_pressed("interact") and hidden:
			exit_hide()
		return
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _drag_it != null and is_instance_valid(_drag_it):
			# R1: arrastando com E segurado — o mouse gira/desliza o objeto
			_drag_moved = true
			_drag_it.drag(mm.relative, self)
		elif _olha():
			_apply_mouse_look(mm.relative)
	if event.is_action_pressed("night_vision"):
		set_night_vision(not night_vision)
	if event.is_action_pressed("mic"):
		mic_on = not mic_on
		if Audio != null:
			Audio.play_sfx("switch", -20.0)
		# Quem transforma o microfone em ruído é o MicMonitor; sem
		# dispositivo ele fica em silêncio, sem emitir ruído fantasma.
		mic_changed.emit(mic_on)
	if event.is_action_released("interact") and _drag_it != null:
		var dit := _drag_it
		_drag_it = null
		if not _drag_moved:
			# toque curto sem arrastar = atalho de acessibilidade (ação completa)
			dit.activate(self)
		else:
			dit.end_drag()
	if event.is_action_pressed("interact"):
		if hidden:
			exit_hide()
		else:
			_try_interact()


func _physics_process(delta: float) -> void:
	if not alive:
		velocity = Vector3.ZERO
		return
	if cinematic:
		velocity = Vector3.ZERO
		return
	if travel_lock:
		# Viagem de elevador: movimento bloqueado, câmera 100 % livre (mouse) e
		# a cabine balança de leve enquanto desce (travel_shake, set_travel_lock).
		holding_breath = false
		hearing_multiplier = 1.0
		noise_level = 0.0
		velocity = Vector3.ZERO
		var look_w := 1.0 - exp(-17.0 * delta)
		rotation.y = lerp_angle(rotation.y, _target_yaw, look_w)
		_pitch = lerpf(_pitch, _target_pitch, look_w)
		head.rotation.x = _pitch
		current_prompt = ""
		_focus_area = null
		_focus_cb = Callable()
		_focus_it = null
		_update_travel_rumble(delta)
		return
	_hurt_cooldown = maxf(0.0, _hurt_cooldown - delta)
	_update_battery(delta)
	_update_night_vision(delta)
	if hidden:
		holding_breath = Input.is_action_pressed("hold_breath")
		hearing_multiplier = 0.08 if holding_breath else 0.3
		noise_level = 0.0
		velocity = Vector3.ZERO
		if not _transitioning:
			rotation.y = lerp_angle(rotation.y, _target_yaw, 1.0 - exp(-17.0 * delta))
		_pitch = lerpf(_pitch, _target_pitch, 1.0 - exp(-17.0 * delta))
		head.rotation.x = _pitch
		_update_interaction()
		return
	if _transitioning:
		# A posição da câmera é conduzida pelo tween de entrada/saída do
		# armário; movimento e gravidade ficam suspensos por ~0,4 s.
		velocity = Vector3.ZERO
		return
	holding_breath = false
	hearing_multiplier = 1.0

	var wants_focus := Input.is_action_pressed("focus") and not cinematic
	if wants_focus != focusing:
		focusing = wants_focus
		focus_changed.emit(focusing)
	if focusing:
		battery = maxf(0.0, battery - delta * 0.12)

	# olhar com amortecimento: a mão não é um eixo de FPS travado
	var look_w := 1.0 - exp(-17.0 * delta)
	rotation.y = lerp_angle(rotation.y, _target_yaw, look_w)
	_pitch = lerpf(_pitch, _target_pitch, look_w)
	head.rotation.x = _pitch

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back", 0.0)
	var wish := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized() * minf(1.0, input_dir.length())      # analógico: inclinou pouco, anda devagar
	var running := Input.is_action_pressed("sprint") and Input.is_action_pressed("move_forward") and not Input.is_action_pressed("crouch")
	var crouching := Input.is_action_pressed("crouch")
	if agacha_corpo:
		crouching = crouching or (_corpo_baixo and _teto_baixo())
		running = running and not crouching
		if crouching != _corpo_baixo:
			_encolher(crouching)
	var target_speed := WALK_SPEED
	if crouching:
		target_speed = CROUCH_SPEED
	elif running:
		target_speed = RUN_SPEED

	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	if wish.length() > 0.01:
		horizontal = horizontal.move_toward(wish * target_speed, ACCEL * delta)
	else:
		horizontal = horizontal.move_toward(Vector3.ZERO, FRICTION * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.2

	var antes := global_position
	var queria := velocity
	move_and_slide()
	solta_da_quina(self, antes, queria, delta)

	var speed := Vector2(velocity.x, velocity.z).length()
	noise_level = clampf(speed / RUN_SPEED, 0.0, 1.0)
	if running and speed > 1.0:
		noise_level = 1.15
	# Agachado não emite ruído: o inimigo não escuta o passo. O som local
	# continua (mais baixo), só a propagação para IA/threat é zerada.
	if crouching:
		noise_level = 0.0
	# passo
	if is_on_floor() and speed > 0.35:
		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = clampf(0.92 / maxf(speed, 0.6), 0.34, 0.95) if crouching else clampf(0.62 / maxf(speed, 0.6), 0.26, 0.75)
			_play_step(speed, crouching)
			if noise_level > 0.0 and _step_sounds.size() > 0:
				get_tree().call_group("entity", "hear_noise", global_position, noise_level)
				get_tree().call_group("threat_director", "emit_noise", global_position, noise_level)
	# bob, respiração e inclinação de câmera na mão (escalas das Opções: balanço,
	# tremor de mão e "reduzir movimento"; 1.0 = comportamento original)
	_bob += delta * (6.0 + speed * 1.6)
	var bob_amp := (0.032 if speed > 0.3 else 0.008) * _bob_scale
	head.position.y = lerpf(head.position.y, (cam_agachada if crouching else CAM_HEIGHT) + sin(_bob) * bob_amp, 10.0 * delta)
	var hand := Vector3(sin(_bob * 0.51) * 0.014, cos(_bob * 0.63) * 0.010, 0.0) * _shake_scale
	_sway = _sway.lerp(hand, 6.0 * delta)
	var breathe := sin(Time.get_ticks_msec() / 1000.0 * 1.1) * 0.0018 * _shake_scale
	camera.position = _sway + Vector3(0, breathe, 0)
	camera.rotation.x = lerpf(camera.rotation.x, sin(_bob * 0.63) * 0.004 * _shake_scale, 4.0 * delta)
	var target_roll := (-input_dir.x * 0.018 + sin(_bob * 0.37) * 0.007) * _shake_scale
	camera.rotation.z = lerpf(camera.rotation.z, target_roll, 6.0 * delta)
	var fov_focus := _fov_base * (58.0 / 74.0)
	var fov_run := 4.0 if (running and speed > 1.0 and not focusing and not _reduce_motion) else 0.0
	var fov_alvo := (fov_focus if focusing else _fov_base) + fov_run
	if zoom_max > 1.0:
		if zoom > 1.0 and global_position.distance_to(_zoom_em) > 1.6:
			zoom = 1.0                       # andou: a lente abre de novo
		fov_alvo = rad_to_deg(2.0 * atan(tan(deg_to_rad(fov_alvo) * 0.5) / zoom))
	camera.fov = lerpf(camera.fov, fov_alvo, (5.0 if zoom_max <= 1.0 else 8.0) * delta)
	if _scare_time > 0.0:
		_scare_time = maxf(0.0, _scare_time - delta)
		var k := _scare_strength * (_scare_time / _scare_duration) * _shake_scale
		camera.position += Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * 0.022 * k
		camera.rotation.x += randf_range(-1.0, 1.0) * 0.016 * k
		camera.rotation.z += randf_range(-1.0, 1.0) * 0.022 * k
	if _breath != null and _breath.playing:
		_breath.volume_db = lerpf(_breath.volume_db, -25.0 + noise_level * 4.0, 2.0 * delta)

	_update_interaction()


## O motor às vezes segura o corpo numa quina com a tecla apertada (scenes/test/quina2.tscn e --robo=quina). De dois jeitos: só acusa
## o chão, e a velocidade segue inteira sem ninguém sair do lugar; ou toca duas vezes em parede no mesmo quadro e zera a velocidade,
## mesmo com espaço para deslizar. Acontece em toda esquina feita de duas paredes, que tem dois cantos vivos. Erguido 3 cm, o chão sai
## da conta e dá para contornar, um canto de cada vez. Se o motor já deslizou o que dava, ou se há um degrau
## no caminho, não mexe: senão a câmera treme.
static func solta_da_quina(c: CharacterBody3D, antes: Vector3, queria: Vector3, delta: float) -> void:
	queria.y = 0.0
	var foi := c.global_position - antes
	foi.y = 0.0
	if queria.length() < 0.2 or foi.length() > queria.length() * delta * 0.2:
		return
	var t := c.global_transform.translated(Vector3(0, 0.03, 0))
	var passo := queria * delta
	var k := KinematicCollision3D.new()
	var parede := Vector3.ZERO
	var toques := 0
	while c.test_move(t, passo, k):
		var n := k.get_normal()
		n.y = 0.0
		toques += 1
		if toques > 4 or n.length() < 0.2:
			return
		n = n.normalized()
		passo = passo + n * 0.002 if n.dot(parede) > 0.99 else passo.slide(n)
		parede = n
		if passo.length() < queria.length() * delta * 0.01 or passo.dot(queria) <= 0.0:      # de frente, ou num canto fechado: parar é o certo
			return
	if foi.length() > passo.length() * 0.5:
		return
	for i in c.get_slide_collision_count():                                 # erguido, o corpo não vê borda de degrau nem teto inclinado; o motor viu
		var n := c.get_slide_collision(i).get_normal()
		if n.y < 0.7 and passo.normalized().dot(Vector3(n.x, 0, n.z).normalized()) < -0.25:
			return
	c.global_position += passo
	c.velocity = Vector3(passo.x / delta, c.velocity.y, passo.z / delta)


func _update_interaction() -> void:
	current_prompt = ""
	_focus_area = null
	_focus_cb = Callable()
	_focus_it = null
	var col: Object = ray.get_collider() if ray.is_colliding() else null
	if foco_exato:
		if col != null and _tapado(ray.get_collision_point(), (col as Node3D).global_position):
			col = null
		if col == null:
			col = _area_em_volta()
	if col != null:
		# R0: Interactable3D (desenho físico novo) tem prioridade sobre o legado
		var itv: Variant = _find_interactable(col)
		if itv != null:
			var it := itv as Interactable3D
			if not it.enabled:
				return
			current_prompt = it.prompt_text()
			_focus_it = it
			return
		if col is Area3D and col.has_meta("interaction"):
			var data: Dictionary = col.get_meta("interaction")
			if not bool(data.get("enabled", true)):
				return
			current_prompt = str(data.get("prompt", "USAR"))
			_focus_area = col as Area3D
			var cbv: Variant = data.get("on_use", null)
			if cbv is Callable:
				_focus_cb = cbv


## Tem parede entre a lente e o ponto? (15 cm de folga: a área costuma sair um pouco do objeto)
## O móvel em que a coisa está não conta: estante aberta e caixote têm uma caixa de colisão só, e o olho vê o que tem dentro.
func _tapado(p: Vector3, meio: Vector3) -> bool:
	var esp := get_world_3d().direct_space_state
	var de := camera.global_position
	var h := esp.intersect_ray(PhysicsRayQueryParameters3D.create(de, p, 1, [get_rid()]))
	if h.is_empty() or de.distance_to(p) - de.distance_to(h["position"]) <= 0.15:
		return false
	var q := PhysicsPointQueryParameters3D.new()
	q.position = meio
	q.collision_mask = 1
	for r: Dictionary in esp.intersect_point(q, 8):
		if r["rid"] == h["rid"] and r["shape"] == h["shape"]:
			return false
	return true


## O raio não enxerga a área em que a câmera já está dentro, e o aviso sumia quando a pessoa chegava perto demais.
## Vale a área que envolve a lente, se ela olha para o meio dela ou para uma coisa encostada nela. A menor ganha.
func _area_em_volta() -> Area3D:
	var esp := get_world_3d().direct_space_state
	var de := camera.global_position
	var olhar := -camera.global_basis.z
	var q := PhysicsPointQueryParameters3D.new()
	q.position = de
	q.collision_mask = 4
	q.collide_with_areas = true
	q.collide_with_bodies = false
	var melhor: Area3D = null
	var menor := INF
	var frente := Vector3.INF
	for h: Dictionary in esp.intersect_point(q, 8):
		var a := h["collider"] as Area3D
		if a == null or not a.has_meta("interaction") or not bool((a.get_meta("interaction") as Dictionary).get("enabled", true)):
			continue
		var cs: CollisionShape3D = null
		for f: Node in a.get_children():
			if f is CollisionShape3D:
				cs = f
		if cs == null or not cs.shape is BoxShape3D:
			continue
		var tam := (cs.shape as BoxShape3D).size
		if tam.x * tam.y * tam.z >= menor:
			continue
		if olhar.dot((cs.global_position - de).normalized()) < 0.3:
			if frente == Vector3.INF:
				var b := esp.intersect_ray(PhysicsRayQueryParameters3D.create(de, de + olhar * 2.6, 1, [get_rid()]))
				frente = b["position"] if not b.is_empty() else Vector3(INF, 0, 0)
			if not frente.is_finite() or not AABB(-tam * 0.5, tam).grow(0.5).has_point(cs.global_transform.affine_inverse() * frente):
				continue
		menor = tam.x * tam.y * tam.z
		melhor = a
	return melhor


func _find_interactable(obj: Object) -> Interactable3D:
	var n: Node = obj as Node
	var hops := 0
	while n != null and hops < 6:
		if n.has_meta("interactable"):
			var v: Variant = n.get_meta("interactable")
			if v is Interactable3D:
				return v as Interactable3D
		if n is Interactable3D:
			return n as Interactable3D
		n = n.get_parent()
		hops += 1
	return null


func _try_interact() -> void:
	if _focus_it != null and is_instance_valid(_focus_it):
		if not _focus_it.enabled:
			return
		if _focus_it.has_method("begin_drag"):
			_drag_it = _focus_it
			_drag_moved = false
			_focus_it.begin_drag(self)
			return
		_focus_it.activate(self)
		return
	# Usa EXATAMENTE o interato que produziu o prompt na tela. Antes o raio era
	# relido no evento de E: com dois interatos perto (bilhete x nota amarela na
	# mesa), o HUD dizia "LER O BILHETE" e o E lia o outro objeto.
	if _focus_area == null or not is_instance_valid(_focus_area) or not _focus_cb.is_valid():
		return
	var data: Dictionary = _focus_area.get_meta("interaction", {})
	if data.is_empty() or not bool(data.get("enabled", true)):
		return
	_focus_cb.call()


func _play_step(speed: float, crouched := false) -> void:
	var bank := _step_sounds
	if footstep_surface == "wood" and not _step_wood.is_empty():
		bank = _step_wood
	elif footstep_surface == "metal" and not _step_metal.is_empty():
		bank = _step_metal
	elif footstep_surface == "tile" and not _step_tile.is_empty():
		bank = _step_tile
	elif footstep_surface == "carpet" and not _step_carpet.is_empty():
		bank = _step_carpet
	elif step_extra.has(footstep_surface):
		bank = step_extra[footstep_surface]
	if bank.is_empty():
		return
	_step_player.stream = bank[randi() % bank.size()]
	_step_player.pitch_scale = randf_range(0.93, 1.05) * (0.92 if crouched else 1.0)
	_step_player.volume_db = (-35.0 if crouched else -29.0) + 4.0 * clampf(speed / RUN_SPEED, 0.0, 1.0)
	_step_player.play()


func _update_battery(delta: float) -> void:
	if night_vision:
		battery = maxf(0.0, battery - delta * 0.62)
		if battery <= 0.0:
			set_night_vision(false)
			battery_empty.emit()
	else:
		battery = minf(100.0, battery + delta * 0.055)


func _update_night_vision(delta: float) -> void:
	var target := 1.0 if night_vision else 0.0
	nv_blend = move_toward(nv_blend, target, delta * 4.5)


func set_night_vision(on: bool) -> void:
	var wants := on and battery > 0.5
	if wants == night_vision:
		return
	night_vision = wants
	if _nv_player != null:
		_nv_player.stream = _nv_on_sound if night_vision else _nv_off_sound
		if _nv_player.stream != null:
			_nv_player.play()
	night_vision_changed.emit(night_vision)


func battery_ratio() -> float:
	return battery / 100.0


func teleport(pos: Vector3, yaw: float) -> void:
	if hidden or _transitioning:
		cancel_hide_transition()
	global_position = pos
	rotation.y = yaw
	_target_yaw = yaw
	velocity = Vector3.ZERO
	_pitch = 0.0
	_target_pitch = 0.0
	head.rotation.x = 0.0


func set_pitch(pitch: float) -> void:
	_pitch = clampf(pitch, -1.35, 1.35)
	_target_pitch = _pitch
	head.rotation.x = _pitch


func set_viewmodel_visible(on: bool) -> void:
	if camcorder != null:
		camcorder.visible = on and _show_viewmodel
	if _arms != null:
		_arms.visible = on and _show_arms


func enter_hide(hide_pos: Vector3, hide_yaw: float, exit_pos: Vector3, exit_yaw: float) -> void:
	if hidden or _transitioning:
		return
	_hide_exit_pos = exit_pos
	_hide_exit_yaw = exit_yaw
	_saved_near = camera.near if camera != null else 0.04
	_saved_collision_layer = collision_layer
	_saved_collision_mask = collision_mask
	if camera != null:
		camera.near = 0.014
	collision_layer = 0
	collision_mask = 0
	hidden = true
	_transitioning = true
	holding_breath = false
	_target_yaw = hide_yaw
	_target_pitch = 0.0
	_pitch = 0.0
	velocity = Vector3.ZERO
	_kill_hide_tween()
	_hide_tween = create_tween()
	_hide_tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	# A porta do armário abre antes de a câmera entrar (evita clipping).
	_hide_tween.tween_interval(0.16)
	_hide_tween.tween_property(self, "global_position", hide_pos, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_hide_tween.parallel().tween_method(Callable(self, "_set_hide_yaw"), rotation.y, hide_yaw, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_hide_tween.tween_callback(_finish_hide_enter)
	hide_changed.emit(true)


func _set_hide_yaw(value: float) -> void:
	rotation.y = value
	_target_yaw = value


func _finish_hide_enter() -> void:
	_transitioning = false
	rotation.y = _target_yaw
	_pitch = 0.0
	head.rotation.x = 0.0


func exit_hide() -> void:
	# Pode interromper a transição de entrada: o smoke e o jogador podem
	# apertar E de novo antes de a câmera terminar de entrar.
	if not hidden:
		return
	# O estado lógico sai na hora (a IA e o HUD não podem ficar presos no
	# armário); só a câmera desliza até a posição de saída.
	hidden = false
	_transitioning = true
	holding_breath = false
	hearing_multiplier = 1.0
	_target_yaw = _hide_exit_yaw
	velocity = Vector3.ZERO
	_kill_hide_tween()
	_hide_tween = create_tween()
	_hide_tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	_hide_tween.tween_interval(0.14)
	_hide_tween.tween_property(self, "global_position", _hide_exit_pos, 0.40).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_hide_tween.parallel().tween_method(Callable(self, "_set_hide_yaw"), rotation.y, _hide_exit_yaw, 0.40).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_hide_tween.tween_callback(_finish_hide_exit)
	hide_changed.emit(false)


func _finish_hide_exit() -> void:
	_transitioning = false
	rotation.y = _hide_exit_yaw
	_target_yaw = _hide_exit_yaw
	_restore_hide_camera()


func _kill_hide_tween() -> void:
	if _hide_tween != null and _hide_tween.is_valid():
		_hide_tween.kill()
	_hide_tween = null


func _restore_hide_camera() -> void:
	if camera != null:
		camera.near = _saved_near
	collision_layer = _saved_collision_layer
	collision_mask = _saved_collision_mask


## Cancela uma transição pendente (teleporte, morte, troca de sala).
func cancel_hide_transition() -> void:
	var was_hidden := hidden
	_kill_hide_tween()
	_transitioning = false
	hidden = false
	holding_breath = false
	hearing_multiplier = 1.0
	_restore_hide_camera()
	if was_hidden:
		hide_changed.emit(false)


## Trava de viagem do elevador (b03_sequencia): bloqueia andar/interagir mas
## mantém o olhar livre — nada de prender a visão do jogador na porta.
func set_travel_lock(on: bool) -> void:
	travel_lock = on
	velocity = Vector3.ZERO
	_travel_clock = 0.0
	if on:
		current_prompt = ""
		_focus_area = null
		_focus_cb = Callable()
		_focus_it = null
	else:
		travel_shake = 0.0


## Vibração leve da cabine descendo: bob vertical curto + tremor pequeno,
## proporcional a travel_shake (0 = parado) e às Opções de câmera.
func _update_travel_rumble(delta: float) -> void:
	_travel_clock += delta
	var amp := travel_shake * _shake_scale
	var w := 10.0 * delta
	if amp > 0.001:
		var t := _travel_clock
		head.position.y = CAM_HEIGHT + (sin(t * 9.5) * 0.012 + sin(t * 23.0) * 0.0035) * amp
		camera.position = Vector3(sin(t * 7.1) * 0.004, sin(t * 11.7) * 0.010, 0.0) * amp
		camera.rotation.x = sin(t * 8.3) * 0.004 * amp
		camera.rotation.z = sin(t * 6.1) * 0.006 * amp
	else:
		head.position.y = lerpf(head.position.y, CAM_HEIGHT, w)
		camera.position = camera.position.lerp(Vector3.ZERO, w)
		camera.rotation.x = lerpf(camera.rotation.x, 0.0, w)
		camera.rotation.z = lerpf(camera.rotation.z, 0.0, w)


func set_cinematic(on: bool) -> void:
	cinematic = on
	velocity = Vector3.ZERO
	if on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		_target_yaw = rotation.y
		_target_pitch = _pitch
		Input.mouse_mode = Game.capture_mode()


func set_wake_pose(eye_height: float, pitch: float) -> void:
	head.position.y = eye_height
	_pitch = pitch
	_target_pitch = pitch
	head.rotation.x = pitch


func set_surface(surface: String) -> void:
	footstep_surface = surface


func die() -> void:
	if not alive:
		return
	if hidden or _transitioning:
		cancel_hide_transition()
	alive = false
	caught.emit()
	Game.die()


## Susto do drifter: tremor de câmera e sting, sem game over.
func scare(strength := 1.0) -> void:
	if not alive:
		return
	_scare_strength = clampf(strength, 0.0, 2.0)
	_scare_time = _scare_duration
	scared.emit(_scare_strength)
	if Audio != null:
		Audio.play_sfx("chase", -8.0)
		Audio.play_sfx("creature_breath", -8.0)


func heal() -> void:
	alive = true
