extends Node3D
## Corredor de teste — PSX Soviet Bunker (CC0) + decals PSX Surfaces 05.
##
## Cena isolada, fora do fluxo do Capítulo 1: serve para julgar escala, luz e
## clima do kit antes de encostar no `world_builder.gd`. Nada aqui é canon.
##
## Rodar com janela:   godot --path . scenes/test/corridor_bunker_test.tscn
## Gerar captura:      godot --path . scenes/test/corridor_bunker_test.tscn -- --shot=C:/tmp/x.png

const GLB_DIR := "res://assets_sourced/psx_bunker/GLB/"
const DECAL_DIR := "res://assets_sourced/psx_decals/decal_256/"

const MODULES := 6
const TILE := 4.0
const HEIGHT := 2.6
const CORRIDOR_W := 3.2
const WALL_T := 0.12
const LEN := MODULES * TILE

var _shot_path := ""
var _shot_dir := ""
var _pose_idx := 0
var _frames := 0
var _frames_target := 16
var _poses: Array[Transform3D] = []
var _flicker: Array[OmniLight3D] = []
var _t := 0.0
var _player: CharacterBody3D
var _cam: Camera3D
var _yaw := 0.0
var _pitch := 0.0

# ---------------------------------------------------------------- boot

func _ready() -> void:
	_parse_args()
	_build_environment()
	_build_shell()
	_build_props()
	_build_lights()
	_build_decals()
	_build_collision()
	if _shot_path != "" or _shot_dir != "":
		_setup_shot_camera()
		_poses = _shot_poses()
		_apply_pose(0)
	else:
		_spawn_player()

func _parse_args() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			_shot_path = a.substr(7)
		elif a.begins_with("--shots="):
			_shot_dir = a.substr(8)

# ---------------------------------------------------------------- env

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.012, 0.014)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.20, 0.22, 0.19)
	env.ambient_light_energy = 0.35
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.05, 0.055, 0.05)
	env.fog_light_energy = 0.4
	env.fog_density = 0.028
	env.fog_sky_affect = 0.0
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.010
	env.volumetric_fog_albedo = Color(0.55, 0.55, 0.5)
	env.glow_enabled = true
	env.glow_intensity = 0.35
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

# ---------------------------------------------------------------- shell

func _scene(name: String) -> PackedScene:
	var p := GLB_DIR + name + ".glb"
	if not ResourceLoader.exists(p):
		push_warning("asset ausente: " + p)
		return null
	return load(p) as PackedScene

func _place(name: String, xform: Transform3D, parent: Node3D = self) -> Node3D:
	var ps := _scene(name)
	if ps == null:
		return null
	var n := ps.instantiate() as Node3D
	if n == null:
		return null
	var host: Node = self if parent == null else parent
	host.add_child(n)
	n.transform = xform
	return n

func _build_shell() -> void:
	var sx := CORRIDOR_W / TILE
	for i in MODULES:
		var z := i * TILE + TILE * 0.5
		# piso/teto 15 cm mais largos de cada lado e 1 cm mais longos: mata a fresta
		var f := _place("SM_Env_FloorConcrete_01", Transform3D(Basis(), Vector3(0, 0, z)))
		if f != null:
			f.scale = Vector3(sx + 0.075, 1, 1.005)
		var c := _place("SM_Env_CeilingConcrete_01", Transform3D(Basis(), Vector3(0, HEIGHT, z)))
		if c != null:
			c.scale = Vector3(sx + 0.075, 1, 1.005)
		# a peça tem a face visível no plano z=0 local e o corpo para -z;
		# por isso a esquerda olha +x (yaw +90) e a direita olha -x (yaw -90)
		_place("SM_Env_WallConcrete_01", Transform3D(Basis(Vector3.UP, deg_to_rad(90)), Vector3(-CORRIDOR_W * 0.5, 0, z)))
		_place("SM_Env_WallConcrete_01", Transform3D(Basis(Vector3.UP, deg_to_rad(-90)), Vector3(CORRIDOR_W * 0.5, 0, z)))

	# parede atrás da câmera
	var back := _place("SM_Env_WallConcrete_01", Transform3D(Basis(), Vector3(0, 0, 0)))
	if back != null:
		back.scale = Vector3(sx, 1, 1)

	# canos e canaleta
	for z in [3.2, 11.2, 19.2]:
		_place("SM_Env_PipeRun_01", Transform3D(Basis(), Vector3(-CORRIDOR_W * 0.5 + 0.09, 0, z)))
		_place("SM_Env_PipeRun_01", Transform3D(Basis(), Vector3(CORRIDOR_W * 0.5 - 0.09, 0, z + 1.4)))
	for i in MODULES:
		var z := i * TILE + TILE * 0.5
		_place("SM_Env_CableRun_01", Transform3D(Basis(Vector3.UP, deg_to_rad(90)), Vector3(-0.9, HEIGHT - 0.07, z)))

	_build_back_room()

func _build_back_room() -> void:
	# sala escura atrás da porta: a passagem deixa de ser um vazio preto
	var root := Node3D.new()
	add_child(root)
	var w := 3.0
	var d := 3.0
	var sx := w / TILE
	var f := _place("SM_Env_FloorConcrete_01", Transform3D(Basis(), Vector3(0, 0, LEN + d * 0.5)), root)
	if f != null:
		f.scale = Vector3(sx, 1, d / TILE)
	var c := _place("SM_Env_CeilingConcrete_01", Transform3D(Basis(), Vector3(0, HEIGHT, LEN + d * 0.5)), root)
	if c != null:
		c.scale = Vector3(sx, 1, d / TILE)
	_place("SM_Env_WallConcrete_01", Transform3D(Basis(Vector3.UP, deg_to_rad(90)), Vector3(-w * 0.5, 0, LEN + d * 0.5)), root)
	_place("SM_Env_WallConcrete_01", Transform3D(Basis(Vector3.UP, deg_to_rad(-90)), Vector3(w * 0.5, 0, LEN + d * 0.5)), root)
	var far := _place("SM_Env_WallConcrete_01", Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, LEN + d)), root)
	if far != null:
		far.scale = Vector3(sx, 1, 1)

	# batente + folha aberta
	_place("SM_Env_DoorFrame_01", Transform3D(Basis(), Vector3(0, 0, LEN - 0.10)), root)
	_place("SM_Env_DoorMetal_01", Transform3D(Basis(Vector3.UP, deg_to_rad(62)), Vector3(-0.44, 0, LEN - 0.06)), root)

	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 2.25, LEN + 1.5)
	lamp.light_color = Color(1.0, 0.34, 0.24)
	lamp.light_energy = 0.85
	lamp.omni_range = 4.5
	root.add_child(lamp)

func _wall_prop(name: String, side: int, z: float, y: float = 0.0, yaw: float = 0.0) -> void:
	# side -1 = parede esquerda, +1 = direita
	_place(name, Transform3D(Basis(Vector3.UP, yaw), Vector3(side * (CORRIDOR_W * 0.5 - 0.03), y, z)))

func _build_props() -> void:
	# caixa de fusíveis e ventilação
	_wall_prop("SM_Env_FuseBox_01", -1, 6.4, 1.35, deg_to_rad(-90))
	_wall_prop("SM_Env_WallVent_01", 1, 9.0, 1.9, deg_to_rad(90))
	_wall_prop("SM_Env_Poster_01", 1, 14.2, 1.55, deg_to_rad(90))

	# mobiliário encostado nas paredes
	_place("SM_Prop_Cot_01", Transform3D(Basis(Vector3.UP, deg_to_rad(90)), Vector3(-0.95, 0, 5.0)))
	_place("SM_Prop_LockerMetal_01", Transform3D(Basis(), Vector3(CORRIDOR_W * 0.5 - 0.33, 0, 6.2)))
	_place("SM_Prop_FileCabinet_01", Transform3D(Basis(), Vector3(CORRIDOR_W * 0.5 - 0.30, 0, 7.6)))
	_place("SM_Prop_ShelfMetal_01", Transform3D(Basis(Vector3.UP, deg_to_rad(90)), Vector3(-1.05, 0, 12.4)))
	_place("SM_Prop_TableWood_01", Transform3D(Basis(), Vector3(-0.80, 0, 16.4)))
	_place("SM_Prop_Chair_01", Transform3D(Basis(Vector3.UP, deg_to_rad(-35)), Vector3(-0.35, 0, 16.0)))
	_place("SM_Prop_BarrelRust_01", Transform3D(Basis(Vector3.UP, deg_to_rad(12)), Vector3(1.00, 0, 13.2)))
	_place("SM_Prop_BarrelBlue_01", Transform3D(Basis(Vector3.UP, deg_to_rad(-30)), Vector3(1.06, 0, 14.05)))
	_place("SM_Prop_CrateWood_01", Transform3D(Basis(Vector3.UP, deg_to_rad(8)), Vector3(0.98, 0, 18.4)))
	_place("SM_Prop_CartonBox_01", Transform3D(Basis(Vector3.UP, deg_to_rad(-18)), Vector3(0.86, 0, 19.3)))
	_place("SM_Prop_BucketMetal_01", Transform3D(Basis(), Vector3(-1.15, 0, 9.6)))
	_place("SM_Prop_GasMask_01", Transform3D(Basis(Vector3.UP, deg_to_rad(140)), Vector3(-1.00, 0.92, 16.4)))
	_place("SM_Prop_Papers_01", Transform3D(Basis(), Vector3(-0.80, 0.78, 16.1)))
	_place("SM_Prop_Radio_01", Transform3D(Basis(Vector3.UP, deg_to_rad(-20)), Vector3(-0.76, 0.78, 16.7)))
	_place("SM_Prop_SandbagStack_01", Transform3D(Basis(Vector3.UP, deg_to_rad(90)), Vector3(1.00, 0, 3.2)))

func _build_lights() -> void:
	var spots := [4.0, 10.0, 16.0, 21.5]
	for i in spots.size():
		var z: float = spots[i]
		_place("SM_Prop_LampHanging_01", Transform3D(Basis(), Vector3(0, HEIGHT - 0.02, z)))
		var l := OmniLight3D.new()
		l.position = Vector3(0, HEIGHT - 0.30, z)
		l.light_color = Color(1.0, 0.92, 0.76)
		l.light_energy = 1.6 if i % 2 == 0 else 1.15
		l.omni_range = 7.5
		l.omni_attenuation = 1.6
		l.shadow_enabled = i % 2 == 0
		add_child(l)
		if i == 2:
			_flicker.append(l)

func _decal(path: String, side: int, z: float, y: float, w: float, h: float) -> void:
	var tex: Texture2D = load(DECAL_DIR + path) as Texture2D
	if tex == null:
		push_warning("decal ausente: " + path)
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = Color(1, 1, 1, 0.92)
	var quad := QuadMesh.new()
	quad.size = Vector2(w, h)
	var mi := MeshInstance3D.new()
	mi.mesh = quad
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var facing := deg_to_rad(90.0) if side < 0 else deg_to_rad(-90.0)
	mi.transform = Transform3D(Basis(Vector3.UP, facing),
		Vector3(side * (CORRIDOR_W * 0.5 - 0.018), y, z))

func _build_decals() -> void:
	_decal("Blood_Horror/blood_splatter.png", -1, 7.4, 1.05, 1.15, 1.15)
	_decal("Blood_Horror/blood_handprint.png", 1, LEN - 1.6, 1.35, 0.55, 0.55)
	_decal("Rust_Grime_Streaks/rust_streak.png", 1, 10.6, 1.5, 0.9, 1.7)
	_decal("Leaks_Water_Stains/leak_stain_large.png", -1, 15.2, 1.8, 1.6, 1.1)
	_decal("Cracks_Damage/crack_concrete.png", -1, LEN - 4.2, 1.2, 1.2, 1.4)
	_decal("Graffiti/graffiti_no_exit.png", 1, 12.4, 1.45, 1.3, 0.9)

func _build_collision() -> void:
	_box(Vector3(0, -0.25, LEN * 0.5), Vector3(CORRIDOR_W, 0.5, LEN))
	_box(Vector3(-CORRIDOR_W * 0.5 - WALL_T * 0.5, HEIGHT * 0.5, LEN * 0.5), Vector3(WALL_T, HEIGHT, LEN))
	_box(Vector3(CORRIDOR_W * 0.5 + WALL_T * 0.5, HEIGHT * 0.5, LEN * 0.5), Vector3(WALL_T, HEIGHT, LEN))
	_box(Vector3(0, HEIGHT * 0.5, -WALL_T * 0.5), Vector3(CORRIDOR_W, HEIGHT, WALL_T))
	_box(Vector3(0, HEIGHT * 0.5, LEN + WALL_T * 0.5), Vector3(CORRIDOR_W, HEIGHT, WALL_T))
	_box(Vector3(0, HEIGHT + 0.15, LEN * 0.5), Vector3(CORRIDOR_W, 0.3, LEN))

func _box(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	add_child(body)
	body.position = center

# ---------------------------------------------------------------- camera / player

func _setup_shot_camera() -> void:
	_cam = Camera3D.new()
	_cam.fov = 68.0
	_cam.current = true
	add_child(_cam)

func _shot_poses() -> Array[Transform3D]:
	var a := Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 1.62, 2.2))
	var b := Transform3D(Basis(Vector3.UP, PI + deg_to_rad(26)), Vector3(0.50, 1.60, 8.8))
	var c := Transform3D(Basis(Vector3.UP, PI - deg_to_rad(6)), Vector3(-0.10, 1.62, 20.4))
	# close na pichação (parede direita)
	var d := Transform3D(Basis(), Vector3(0.15, 1.55, 10.3)).looking_at(Vector3(CORRIDOR_W * 0.5, 1.42, 12.5), Vector3.UP)
	# vista de ré, do fundo em direção à entrada
	var e := Transform3D(Basis(), Vector3(0.0, 1.62, 19.6)).looking_at(Vector3(0.0, 1.35, 0.0), Vector3.UP)
	# close na mão de sangue (parede direita, perto da porta)
	var f := Transform3D(Basis(), Vector3(0.30, 1.42, 21.3)).looking_at(Vector3(CORRIDOR_W * 0.5, 1.35, 22.6), Vector3.UP)
	return [a, b, c, d, e, f] as Array[Transform3D]

func _apply_pose(i: int) -> void:
	if i < 0 or i >= _poses.size():
		return
	_cam.transform = _poses[i]

func _spawn_player() -> void:
	_player = CharacterBody3D.new()
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.75
	col.shape = shape
	col.position = Vector3(0, 0.875, 0)
	_player.add_child(col)
	_cam = Camera3D.new()
	_cam.position = Vector3(0, 0.72, 0)
	_cam.fov = 72.0
	_cam.current = true
	_player.add_child(_cam)
	add_child(_player)
	_player.position = Vector3(0, 0.05, 2.2)
	_player.rotation.y = PI
	_yaw = PI

func _unhandled_input(event: InputEvent) -> void:
	if _shot_path != "" or _shot_dir != "":
		return
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_yaw -= event.relative.x * 0.0022
		_pitch = clampf(_pitch - event.relative.y * 0.0022, -1.35, 1.35)
		_player.rotation.y = _yaw
		_cam.rotation = Vector3(_pitch, 0, 0)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	if _player == null:
		return
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): dir.z -= 1.0
	if Input.is_key_pressed(KEY_S): dir.z += 1.0
	if Input.is_key_pressed(KEY_A): dir.x -= 1.0
	if Input.is_key_pressed(KEY_D): dir.x += 1.0
	var move := (_player.transform.basis * Vector3(dir.x, 0, dir.z)).normalized()
	_player.velocity.x = move.x * 2.6
	_player.velocity.z = move.z * 2.6
	_player.velocity.y -= 9.8 * delta
	_player.move_and_slide()

# ---------------------------------------------------------------- capture

func _process(delta: float) -> void:
	_t += delta
	for l in _flicker:
		var n := sin(_t * 21.0) * 0.5 + sin(_t * 7.3) * 0.5
		l.light_energy = 0.85 + maxf(0.0, n) * 1.6
	if _shot_path == "" and _shot_dir == "":
		return
	_frames += 1
	if _frames < _frames_target:
		return
	_frames = 0
	var img := get_viewport().get_texture().get_image()
	if _shot_dir != "":
		var path := "%s/pose_%d.png" % [_shot_dir, _pose_idx + 1]
		var err := img.save_png(path)
		print("captura ", path, " err=", err, " size=", img.get_size())
		_pose_idx += 1
		if _pose_idx >= _poses.size():
			get_tree().quit(0)
			return
		_apply_pose(_pose_idx)
	else:
		var err2 := img.save_png(_shot_path)
		print("captura ", _shot_path, " err=", err2, " size=", img.get_size())
		get_tree().quit(0 if err2 == OK else 1)
