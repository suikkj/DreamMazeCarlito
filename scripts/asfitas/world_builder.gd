class_name AsFitasWorld
extends Node3D

## C2 — nós visuais dos 3 fusíveis do labirinto do andar 6 (escondidos ao pegar)
var _fuse_vis: Dictionary = {}
var _maze_dark := false
var _poco_lights: Array = []
var _poco_breaker_arm: Variant = null
var _poco_gate_node: Variant = null
var _poco_crank_node: Variant = null
var _poco_platform: Variant = null
var _cs11_hand: Node3D = null
var _cam_white_light: OmniLight3D = null
var _cam_red_light: OmniLight3D = null
var _cam_photo: Node3D = null
var _cam_rev_mat: StandardMaterial3D = null
var _maq_ruler: Node3D = null
var _cs15_light: OmniLight3D = null
var _cs15_dust: Array = []
var _cam_fix_mat: StandardMaterial3D = null
var _poco_chaser: Node3D = null
var _poco_chase_active := false
var _poco_chase_t := 0.0
var _poco_chase_warned := false
var _lav_fold: Node3D = null
var _lav_fold_head: Node3D = null
var _lav_fold_arm_l: Node3D = null
var _lav_fold_arm_r: Node3D = null
var _lav_fold_cloth: MeshInstance3D = null
var _lav_lamps: Array = []
var _lav_fold_tick := 0.0
var _lav_fold_stare := 0.0
var _lav_fold_done := false
var _cs13_knob: Node3D = null
var _cs13_knob_stopped := false
var _cs13_door_pos := Vector3.ZERO
const MazeGenScript := preload("res://scripts/asfitas/maze_gen.gd")
const CorridorLamp := preload("res://scripts/asfitas/corridor_lamp.gd")
const TutorialPoster := preload("res://scripts/asfitas/tutorial_poster.gd")
## Construtor das salas do Capítulo 1.
##
## Cada local é uma cena pequena e fechada, com portas em moldura de verdade,
## props pousados no chão e interações em Area3D. O Main troca a sala; esta
## classe não guarda progresso — só geometria, luz e pontos de interação.

var main: Node
var _door_leaves: Dictionary = {}
var _secret_wall_opening := false
var location := ""
var spawn_position := Vector3(0, 0.05, 3.0)
var spawn_yaw := 0.0
var title := ""
var objective := ""

var _mat_stone: StandardMaterial3D
var _mat_stone_floor: StandardMaterial3D
var _mat_concrete: StandardMaterial3D
var _mat_concrete_floor: StandardMaterial3D
var _mat_tile: StandardMaterial3D
var _mat_green_tile: StandardMaterial3D
var _mat_wood: StandardMaterial3D
var _mat_wood_floor: StandardMaterial3D
var _mat_metal: StandardMaterial3D
var _mat_dark_metal: StandardMaterial3D
var _mat_paper: StandardMaterial3D
var _mat_fabric: StandardMaterial3D
var _mat_glass: StandardMaterial3D
var _flickers: Array[OmniLight3D] = []
var _flicker_base: Array[float] = []
var _tick := 0.0
var _lift_left: Node3D
var _lift_right: Node3D
var _lift_blocker_shape: CollisionShape3D
var _elev_at := Vector3.ZERO
var _elev_yaw := 0.0
var _elevator_sealed := false
var _elevator_extra_nodes: Array[Node] = []   # placa, luz e interatos do elevador
var _elevator_seal_nodes: Array[Node] = []    # parede/rodapé que cobrem o vão
var _doc_nodes := {}
var _chrysalis_lid: Node3D
var _chrysalis_door_pivot: Node3D
var _map_board_nodes: Array[Node] = []
var _elevator_open := false

# Planta baixa para o mapa multilayer: retângulos de parede e o elevador.
var _plan_walls: Array = []
## Caixa da sala atual (para diagnóstico): tamanho (x=largura, y=altura, z=profundidade) e centro.
var room_size := Vector3.ZERO
var room_center := Vector3.ZERO
var _gen_room_id := ""
var _gen_door_entry := Vector3.ZERO
var _plan_elev: Array = []


func build(loc: String, ctx: Node) -> void:
	main = ctx
	location = loc
	_clear()
	_plan_walls = []
	_plan_elev = []
	room_size = Vector3.ZERO
	room_center = Vector3.ZERO
	_gen_room_id = ""
	_gen_door_entry = Vector3.ZERO
	_maze_dark = false
	_make_materials()
	match loc:
		"corredor":
			_build_corridor()
		"labirinto":
			_build_maze()
		"escritorio":
			_build_office()
		"achados":
			_build_lost_found()
		"capela":
			_build_chapel()
		"arquivo":
			_build_archive()
		"enfermaria":
			_build_nursery()
		"maquinas":
			_build_machine_room()
		"poco_carga":
			_build_poco_carga()
		"lavanderia":
			_build_lavanderia()
		"corredor_calha":
			_build_corredor_calha()
		"camara_escura":
			_build_camara_escura()
		"quarto":
			_build_quarto()
		"crisalida":
			_build_chrysalis()
		_:
			if loc.begins_with("floor_"):
				_build_floor(int(loc.trim_prefix("floor_")))
			else:
				_build_office()
	if loc != "labirinto" and (not _plan_walls.is_empty() or not _plan_elev.is_empty()):
		Game.room_plans[loc] = {"walls": _plan_walls.duplicate(), "elevator": _plan_elev.duplicate()}
	_add_room_visuals(loc)
	set_process(true)


## R7 — visual por sala: ReflectionProbe interior (box projection, UPDATE_ONCE) e
## decals reais de sujeira/óleo projetados no piso (Decal nodes, texturas RGBA
## geradas em assets/textures/decal_grime_1.png e decal_oil_1.png).
func _add_room_visuals(loc: String) -> void:
	if loc == "labirinto" or loc.begins_with("floor_"):
		return
	if room_size != Vector3.ZERO and loc != "corredor":
		var rp := ReflectionProbe.new()
		rp.name = "RoomReflectionProbe"
		rp.position = Vector3(room_center.x, room_size.y * 0.5, room_center.z)
		rp.size = Vector3(maxf(room_size.x - 0.4, 1.0), maxf(room_size.y - 0.2, 1.0), maxf(room_size.z - 0.4, 1.0))
		rp.interior = true
		rp.box_projection = true
		rp.enable_shadows = false
		rp.update_mode = ReflectionProbe.UPDATE_ONCE
		rp.intensity = 0.8
		add_child(rp)
	if room_size == Vector3.ZERO:
		return
	var is_oil := loc == "maquinas" or loc == "crisalida"
	var tex_path := "res://assets/textures/decal_oil_1.png" if is_oil else "res://assets/textures/decal_grime_1.png"
	if not ResourceLoader.exists(tex_path):
		return
	var gtex: Texture2D = load(tex_path)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(loc)
	var n := 5 if loc in ["capela", "maquinas", "enfermaria", "arquivo"] else 3
	var tint := Color(0.30, 0.28, 0.24, 0.62) if not is_oil else Color(0.10, 0.09, 0.08, 0.78)
	for i in range(n):
		var dc := Decal.new()
		dc.name = "DirtDecal%d" % i
		dc.texture_albedo = gtex
		dc.size = Vector3(rng.randf_range(0.9, 1.8), 0.55, rng.randf_range(0.9, 1.8))
		dc.position = Vector3(room_center.x + rng.randf_range(-0.38, 0.38) * room_size.x, 0.30, room_center.z + rng.randf_range(-0.36, 0.32) * room_size.z)
		dc.rotation.y = rng.randf_range(0.0, TAU)
		dc.modulate = tint
		dc.albedo_mix = 0.65
		dc.upper_fade = 0.25
		dc.lower_fade = 0.4
		dc.normal_fade = 0.3
		dc.cull_mask = 1
		add_child(dc)


func _clear() -> void:
	for c in get_children():
		c.queue_free()
	_flickers.clear()
	_flicker_base.clear()
	_lift_left = null
	_lift_right = null
	_elevator_open = false
	spawn_position = Vector3(0, 0.05, 3.0)
	spawn_yaw = 0.0


# ---------------------------------------------------------------- materiais

func _make_materials() -> void:
	_mat_stone = _pbr("res://assets/textures/2k/concrete_color.jpg", "res://assets/textures/2k/concrete_normal.jpg", Color(0.38, 0.40, 0.36), 0.94, 0.02, 0.34, "res://assets/textures/2k/concrete_rough.jpg")
	_mat_stone_floor = _pbr("res://assets/textures/2k/concrete_color.jpg", "res://assets/textures/2k/concrete_normal.jpg", Color(0.32, 0.34, 0.31), 0.88, 0.02, 0.40, "res://assets/textures/2k/concrete_rough.jpg")
	_mat_concrete = _pbr("res://assets/textures/2k/concrete_color.jpg", "res://assets/textures/2k/concrete_normal.jpg", Color(0.44, 0.45, 0.40), 0.92, 0.03, 0.30, "res://assets/textures/2k/concrete_rough.jpg")
	_mat_concrete_floor = _pbr("res://assets/textures/2k/concrete_color.jpg", "res://assets/textures/2k/concrete_normal.jpg", Color(0.31, 0.33, 0.29), 0.88, 0.02, 0.38, "res://assets/textures/2k/concrete_rough.jpg")
	_mat_tile = _pbr("res://assets/textures/2k/hospital_tile_color.jpg", "res://assets/textures/2k/tile_normal.jpg", Color(0.62, 0.67, 0.62), 0.76, 0.02, 0.42, "res://assets/textures/2k/tile_rough.jpg")
	_mat_green_tile = _pbr("res://assets/textures/2k/hospital_tile_color.jpg", "res://assets/textures/2k/tile_normal.jpg", Color(0.50, 0.62, 0.54), 0.74, 0.02, 0.46, "res://assets/textures/2k/tile_rough.jpg")
	_mat_wood = _pbr("res://assets/textures/2k/wood_color.jpg", "res://assets/textures/2k/wood_normal.jpg", Color(0.48, 0.37, 0.24), 0.68, 0.02, 0.28, "res://assets/textures/2k/wood_rough.jpg")
	_mat_wood_floor = _pbr("res://assets/textures/2k/wood_color.jpg", "res://assets/textures/2k/wood_normal.jpg", Color(0.44, 0.34, 0.23), 0.74, 0.02, 0.32, "res://assets/textures/2k/wood_rough.jpg")
	_mat_metal = _pbr("res://assets/textures/2k/metal_color.jpg", "res://assets/textures/2k/metal_normal.jpg", Color(0.42, 0.44, 0.41), 0.42, 0.72, 0.24, "res://assets/textures/2k/metal_rough.jpg", "res://assets/textures/2k/metal_metal.jpg")
	_mat_dark_metal = _pbr("res://assets/textures/2k/metal_color.jpg", "res://assets/textures/2k/metal_normal.jpg", Color(0.22, 0.24, 0.22), 0.50, 0.58, 0.30, "res://assets/textures/2k/metal_rough.jpg", "res://assets/textures/2k/metal_metal.jpg")
	_mat_paper = StandardMaterial3D.new()
	_mat_paper.albedo_color = Color(0.78, 0.72, 0.58)
	_mat_paper.roughness = 0.92
	_mat_fabric = StandardMaterial3D.new()
	_mat_fabric.albedo_color = Color(0.40, 0.35, 0.28)
	_mat_fabric.roughness = 0.96
	_mat_glass = StandardMaterial3D.new()
	_mat_glass.albedo_color = Color(0.23, 0.33, 0.32, 0.35)
	_mat_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_glass.metallic = 0.18
	_mat_glass.roughness = 0.10


func _pbr(tex_path: String, normal_path: String, tint: Color, rough: float, metal: float, scale: float, rough_path := "", metal_path := "") -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metal
	if ResourceLoader.exists(tex_path):
		m.albedo_texture = load(tex_path)
	if ResourceLoader.exists(normal_path):
		m.normal_enabled = true
		m.normal_texture = load(normal_path)
		m.normal_scale = 0.65
	if rough_path != "" and ResourceLoader.exists(rough_path):
		m.roughness_texture = load(rough_path)
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	if metal_path != "" and ResourceLoader.exists(metal_path):
		m.metallic_texture = load(metal_path)
		m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(scale, scale, scale)
	m.uv1_triplanar_sharpness = 2.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


# ---------------------------------------------------------------- geometria

func box(size: Vector3, pos: Vector3, mat: Material, collide := true, parent: Node3D = self, rot_y := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = rot_y
	parent.add_child(mi)
	if collide:
		_collision_box(size, pos, parent, rot_y)
		# parede alta e fina entra na planta do mapa (chão/teto não: size.y < 1.8)
		if location != "labirinto" and size.y >= 1.8 and minf(size.x, size.z) <= 0.6:
			var sx := size.x
			var sz := size.z
			if absf(sin(rot_y)) > 0.5:
				sx = size.z
				sz = size.x
			_plan_walls.append([pos.x, pos.z, sx, sz])
	return mi


func _collision_box(size: Vector3, pos: Vector3, parent: Node3D = null, rot_y := 0.0) -> void:
	var host: Node3D = parent if parent != null else self
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	body.position = pos
	body.rotation.y = rot_y
	host.add_child(body)


func prop(key: String, x: float, z: float, yaw := 0.0, height := 0.9, y := 0.0, collide := false) -> Node3D:
	if main != null and bool(main.get("debug_noprops")):
		return null
	var holder := AssetLibrary.place_fit(self, key, Vector3(x, y, z), yaw, height, collide)
	return holder


## Encosta um prop sem deixá-lo atravessar as paredes laterais: mede a AABB
## real (escala e giro aleatórios mudam a largura) e desloca em X.
func _keep_inside_x(holder: Node3D, min_x: float, max_x: float) -> void:
	if holder == null:
		return
	var b := AssetLibrary._aabb(holder)
	if b.size == Vector3.ZERO:
		return
	if b.end.x > max_x:
		holder.position.x -= b.end.x - max_x
	elif b.position.x < min_x:
		holder.position.x += min_x - b.position.x


func _style_prop(node: Node, mat: Material) -> void:
	if node == null:
		return
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for child in node.get_children():
		_style_prop(child, mat)


func prop_raw(key: String, pos: Vector3, yaw := 0.0, scale := 1.0) -> Node3D:
	return AssetLibrary.place_raw(self, key, pos, yaw, scale)


func floor_paper(x: float, z: float, yaw := 0.0, tint := Color(0.72, 0.68, 0.55)) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(0.21, 0.297)
	mi.mesh = pm
	# PlaneMesh já nasce deitada (FACE_Y); girar em X deixava o papel em pé,
	# meio enterrado no piso.
	mi.rotation.y = yaw
	mi.position = Vector3(x, 0.006, z)
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/paper_document.png"):
		m.albedo_texture = load("res://assets/textures/paper_document.png")
	elif ResourceLoader.exists("res://assets/textures/paper_detail.png"):
		m.albedo_texture = load("res://assets/textures/paper_detail.png")
	m.albedo_color = tint
	m.roughness = 0.94
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	add_child(mi)
	return mi


func _desk_paper(x: float, y: float, z: float, yaw := 0.0, size := Vector2(0.24, 0.32)) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size
	mi.mesh = pm
	mi.rotation.y = yaw
	mi.position = Vector3(x, y, z)
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/paper_document.png"):
		m.albedo_texture = load("res://assets/textures/paper_document.png")
	elif ResourceLoader.exists("res://assets/textures/paper_detail.png"):
		m.albedo_texture = load("res://assets/textures/paper_detail.png")
	m.albedo_color = Color(0.83, 0.78, 0.65)
	m.roughness = 0.95
	mi.material_override = m
	add_child(mi)
	return mi


## `specular` < 1 tira o "ponto" duro que uma luz pontual flutuante desenha em paredes/pisos
## lustrosos (a causa das "bolhas" do Quarto?, achada na auditoria de luz F4).
func _lamp(pos: Vector3, color: Color, energy: float, range_m: float, shadow := true, flicker := false, specular := 1.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = range_m
	l.omni_attenuation = 1.35
	l.light_specular = specular
	l.shadow_enabled = shadow
	add_child(l)
	if flicker:
		_flickers.append(l)
		_flicker_base.append(energy)
	return l


func _fixture(pos: Vector3, size: Vector3, color: Color, mat: Material = null, energy := 2.2) -> MeshInstance3D:
	var m := mat
	if m == null:
		var e := StandardMaterial3D.new()
		e.albedo_color = color * 0.20
		e.emission_enabled = true
		e.emission = color * 0.75
		e.emission_energy_multiplier = energy
		e.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m = e
	return box(size, pos, m, false)


func _wall_with_openings(length: float, height: float, thickness: float, along_z: bool, fixed: float, mat: Material, openings: Array[float]) -> void:
	# Abre vãos de porta de verdade: parede em segmentos + lintel em cada vão.
	var half := length * 0.5
	var door_w := 1.32
	var door_h := 2.32
	var xs := openings.duplicate()
	xs.sort()
	var cursor := -half
	for cx: float in xs:
		var left := cx - door_w * 0.5
		if left > cursor + 0.01:
			var seg_w := left - cursor
			var mid := cursor + seg_w * 0.5
			var size := Vector3(seg_w, height, thickness) if not along_z else Vector3(thickness, height, seg_w)
			var pos := Vector3(mid, height * 0.5, fixed) if not along_z else Vector3(fixed, height * 0.5, mid)
			box(size, pos, mat)
		# lintel
		var lsize := Vector3(door_w, height - door_h, thickness) if not along_z else Vector3(thickness, height - door_h, door_w)
		var lpos := Vector3(cx, door_h + (height - door_h) * 0.5, fixed) if not along_z else Vector3(fixed, door_h + (height - door_h) * 0.5, cx)
		box(lsize, lpos, mat)
		cursor = cx + door_w * 0.5
	if cursor < half - 0.01:
		var seg_w := half - cursor
		var mid := cursor + seg_w * 0.5
		var size := Vector3(seg_w, height, thickness) if not along_z else Vector3(thickness, height, seg_w)
		var pos := Vector3(mid, height * 0.5, fixed) if not along_z else Vector3(fixed, height * 0.5, mid)
		box(size, pos, mat)


func _shell(w: float, d: float, h: float, floor_mat: Material, wall_mat: Material, ceil_mat: Material, door_w := 1.28, door_h := 2.30) -> void:
	room_size = Vector3(w, h, d)
	room_center = Vector3.ZERO
	box(Vector3(w, 0.20, d), Vector3(0, -0.10, 0), floor_mat)
	box(Vector3(w, 0.18, d), Vector3(0, h + 0.09, 0), ceil_mat)
	var t := 0.18
	# paredes norte, oeste e leste
	box(Vector3(w, h, t), Vector3(0, h * 0.5, -d * 0.5), wall_mat)
	box(Vector3(t, h, d), Vector3(-w * 0.5, h * 0.5, 0), wall_mat)
	box(Vector3(t, h, d), Vector3(w * 0.5, h * 0.5, 0), wall_mat)
	# parede sul com vão de porta central
	var side := maxf(0.0, (w - door_w) * 0.5)
	if side > 0.01:
		box(Vector3(side, h, t), Vector3(-(door_w * 0.5 + side * 0.5), h * 0.5, d * 0.5), wall_mat)
		box(Vector3(side, h, t), Vector3(door_w * 0.5 + side * 0.5, h * 0.5, d * 0.5), wall_mat)
	if h > door_h:
		box(Vector3(door_w, h - door_h, t), Vector3(0, door_h + (h - door_h) * 0.5, d * 0.5), wall_mat)
	# rodapé discreto
	box(Vector3(w, 0.10, 0.045), Vector3(0, 0.05, -d * 0.5 + t * 0.52), _mat_dark_metal, false)
	box(Vector3(w, 0.10, 0.045), Vector3(0, 0.05, d * 0.5 - t * 0.52), _mat_dark_metal, false)
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.35)
	spawn_yaw = 0.0


func _service_shell(w: float, d: float, h: float) -> void:
	# Saguão de andar: paredes em volta e um vão real para o elevador no norte.
	room_size = Vector3(w, h, d)
	room_center = Vector3.ZERO
	box(Vector3(w, 0.20, d), Vector3(0, -0.10, 0), _mat_concrete_floor)
	box(Vector3(w, 0.18, d), Vector3(0, h + 0.09, 0), _mat_concrete)
	box(Vector3(0.18, h, d), Vector3(-w * 0.5, h * 0.5, 0), _mat_concrete)
	box(Vector3(0.18, h, d), Vector3(w * 0.5, h * 0.5, 0), _mat_concrete)
	box(Vector3(w, h, 0.18), Vector3(0, h * 0.5, d * 0.5), _mat_concrete)
	var lift_w := 1.36
	var side := maxf(0.0, (w - lift_w) * 0.5)
	if side > 0.01:
		box(Vector3(side, h, 0.18), Vector3(-(lift_w * 0.5 + side * 0.5), h * 0.5, -d * 0.5), _mat_concrete)
		box(Vector3(side, h, 0.18), Vector3(lift_w * 0.5 + side * 0.5, h * 0.5, -d * 0.5), _mat_concrete)
	box(Vector3(lift_w, h - 2.62, 0.18), Vector3(0, 2.62 + (h - 2.62) * 0.5, -d * 0.5), _mat_concrete)
	box(Vector3(w, 0.10, 0.045), Vector3(0, 0.05, -d * 0.5 + 0.10), _mat_dark_metal, false)
	box(Vector3(w, 0.10, 0.045), Vector3(0, 0.05, d * 0.5 - 0.10), _mat_dark_metal, false)
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.45)
	spawn_yaw = 0.0


func _build_floor(n: int) -> void:
	if n == 7:
		_build_floor7()
		return
	title = "ANDAR %d" % n
	objective = "ENTRE NO ELEVADOR"
	var w := 12.0
	var d := 12.0
	var h := 3.2
	_service_shell(w, d, h)
	_door("labirinto", "ANDAR %d" % n, "VOLTAR AO LABIRINTO", false, "", Vector3(0, 0, -d * 0.5), 0.0)
	_sign("ANDAR %d" % n, Vector3(0, h - 0.28, -d * 0.5 + 0.12), Vector2(2.0, 0.28), 0.0, ArchiveTokens.COLD)
	# Marcos de passagem: cada andar tem uma leitura de lugar, não uma sala nova.
	prop("wooden_crate", -3.2, -1.8, 0.2, 0.62, 0.0, true)
	prop("wooden_crate", 3.1, 2.0, -0.4, 0.52, 0.0, true)
	prop("cardboard_box_01", 2.3, -2.7, 0.6, 0.62, 0.0, true)
	_lamp(Vector3(0, h - 0.22, 1.0), Color(0.70, 0.74, 0.58), 1.15, 6.0, true)
	_lamp(Vector3(-3.0, 2.0, -3.2), Color(0.58, 0.66, 0.52), 0.45, 4.0, false)
	_sign("SAÍDA PELO ELEVADOR", Vector3(0, 1.75, 4.1), Vector2(1.6, 0.20), PI, ArchiveTokens.AMBER)


func _build_floor7() -> void:
	title = "DEPÓSITO"
	objective = "ABRIR A CAIXA 034"
	var w := 10.0
	var d := 10.0
	var h := 3.2
	_service_shell(w, d, h)
	_door("labirinto", "DEPÓSITO", "VOLTAR AO LABIRINTO", false, "", Vector3(0, 0, -d * 0.5), 0.0)
	_sign("ANDAR 7  ·  DEPÓSITO", Vector3(0, h - 0.30, -d * 0.5 + 0.12), Vector2(2.2, 0.28), 0.0, ArchiveTokens.COLD)
	# Caixa metálica fora do eixo do elevador: alça, tampa, fecho de três dígitos.
	var cx := -2.4
	var crate := box(Vector3(1.15, 0.78, 0.86), Vector3(cx, 0.39, -1.8), _mat_dark_metal, true)
	box(Vector3(1.22, 0.06, 0.93), Vector3(cx, 0.81, -1.8), _mat_metal, true)
	box(Vector3(0.18, 0.16, 0.06), Vector3(cx, 0.58, -1.35), _mat_metal, true)
	for dx in [-0.11, 0.0, 0.11]:
		var dial := MeshInstance3D.new()
		var dm := CylinderMesh.new()
		dm.top_radius = 0.045
		dm.bottom_radius = 0.045
		dm.height = 0.035
		dial.mesh = dm
		dial.material_override = _gold_material()
		dial.rotation.x = PI / 2.0
		dial.position = Vector3(cx + dx, 0.54, -1.28)
		add_child(dial)
	box(Vector3(0.04, 0.12, 0.04), Vector3(cx - 0.10, 0.70, -1.29), _mat_metal, false)
	box(Vector3(0.04, 0.12, 0.04), Vector3(cx + 0.10, 0.70, -1.29), _mat_metal, false)
	box(Vector3(0.24, 0.04, 0.04), Vector3(cx, 0.76, -1.29), _mat_metal, false)
	# corpo e haste do cadeado, abaixo dos discos e separados do letreiro
	box(Vector3(0.30, 0.22, 0.09), Vector3(cx, 0.30, -1.24), _mat_dark_metal, false)
	var shackle := MeshInstance3D.new()
	var shm := TorusMesh.new()
	shm.inner_radius = 0.070
	shm.outer_radius = 0.095
	shm.rings = 24
	shackle.mesh = shm
	shackle.material_override = _gold_material()
	shackle.rotation.x = PI / 2.0
	shackle.position = Vector3(cx, 0.42, -1.24)
	add_child(shackle)
	# a placa fica À FRENTE da alça (z −1,27): atrás dela, as duas hastes
	# cortavam o "0" e o "4"
	_sign("034", Vector3(cx, 0.68, -1.255), Vector2(0.58, 0.19), 0.0, ArchiveTokens.AMBER)
	interact("parcel_034", Vector3(cx, 0.72, -1.30), Vector3(1.45, 1.15, 1.10), "ABRIR A CAIXA 034", func() -> void: main.open_box_034())
	# Mesa de apoio e caixas de arquivo, para o lugar não ser um cubo vazio.
	# F8: mesa em GLB — mrf_lab_bench_2m nativo 2,02×1,364×0,77 → fit width
	# 1,65: 1,65×1,114×0,629 m (a WoodenTable_01/cold_steel_table do plano não
	# existe no AssetLibrary; esta bancada de laboratório é a mesa real do pack),
	# com colisão, no mesmo ponto da mesa antiga; tampo metálico+madera saíram.
	AssetLibrary.place(self, "mrf_lab_bench_2m", Vector3(2.7, 0.0, -1.5), 0.0, {"fit": "width", "size": 1.65, "collide": true})
	prop("cardboard_box_01", -3.3, 1.3, 0.3, 0.72, 0.0, true)
	prop("wooden_crate", 3.0, 2.8, -0.2, 0.55, 0.0, true)
	# F8: mais dois volumes de depósito nos cantos livres (os nomes SM_Prop_*,
	# mrf_mil_ration_crates e WoodenTable_01 do plano não existem no AssetLibrary;
	# usa-se o que há de verdade: wooden_crate e cardboard_box_01).
	prop("wooden_crate", 3.85, 0.95, 0.32, 0.42, 0.0, true)
	prop("cardboard_box_01", 4.05, 2.00, -0.25, 0.58, 0.0, true)
	prop("cardboard_box_01", -3.85, -0.95, 0.18, 0.60, 0.0, true)
	_lamp(Vector3(0.0, h - 0.25, -0.5), Color(0.96, 0.76, 0.42), 0.95, 6.5, true)
	_lamp(Vector3(2.7, 1.55, -2.4), Color(1.0, 0.62, 0.28), 0.55, 3.4, false)
	_lamp(Vector3(-2.2, 2.15, 0.4), Color(0.92, 0.76, 0.48), 0.75, 5.0, false)
	_lamp(Vector3(0.4, 1.8, 2.4), Color(0.72, 0.74, 0.60), 0.40, 4.0, false)
	_lamp(Vector3(-2.4, 1.55, -1.0), Color(1.0, 0.78, 0.50), 1.35, 4.6, true)
	_lamp(Vector3(-2.4, 1.10, -0.9), Color(1.0, 0.70, 0.32), 0.55, 2.6, false)
	_lamp(Vector3(2.7, 1.70, -1.5), Color(0.80, 0.80, 0.65), 0.85, 4.0, false)
	_sign("SAÍDA PELO ELEVADOR", Vector3(0, 1.75, 3.6), Vector2(1.6, 0.20), PI, ArchiveTokens.AMBER)


func _door(target: String, label: String, prompt := "", locked := false, key_item := "", at := Vector3.ZERO, yaw := PI) -> void:
	if at == Vector3.ZERO:
		at = Vector3(0, 0, 0)
	var frame := _mat_wood if location in ["escritorio", "capela", "quarto"] else _mat_dark_metal
	if location in ["labirinto", "maquinas", "arquivo", "achados", "enfermaria"]:
		frame = _mat_dark_metal
	var door_mat := _mat_wood if location in ["escritorio", "capela", "quarto"] else _mat_metal
	var panel := Node3D.new()
	panel.position = at
	panel.rotation.y = yaw
	add_child(panel)
	# moldura recuada, não um painel flutuando na frente da parede
	box(Vector3(0.12, 2.36, 0.20), Vector3(-0.70, 1.18, 0.0), frame, true, panel)
	box(Vector3(0.12, 2.36, 0.20), Vector3(0.70, 1.18, 0.0), frame, true, panel)
	box(Vector3(1.52, 0.14, 0.20), Vector3(0, 2.36, 0.0), frame, true, panel)
	box(Vector3(1.52, 0.045, 0.22), Vector3(0, 0.025, 0.0), frame, false, panel)
	# R3: folha numa dobradiça real (pivô em x -0,58) e vestíbulo escuro atrás.
	# A folha gira até ~35° (arrasto com E+mouse ou toque curto) e revela um
	# retângulo preto recuado antes do fade curto de main.goto_location().
	var vest_mat := StandardMaterial3D.new()
	vest_mat.albedo_color = Color(0.012, 0.011, 0.010)
	vest_mat.roughness = 1.0
	box(Vector3(1.30, 2.26, 0.04), Vector3(0, 1.14, -0.135), vest_mat, false, panel)
	box(Vector3(0.06, 2.28, 0.26), Vector3(-0.64, 1.14, -0.22), vest_mat, false, panel)
	box(Vector3(0.06, 2.28, 0.26), Vector3(0.64, 1.14, -0.22), vest_mat, false, panel)
	box(Vector3(1.34, 0.06, 0.26), Vector3(0, 2.27, -0.22), vest_mat, false, panel)
	var leaf := Node3D.new()
	leaf.name = "DoorLeaf"
	leaf.position = Vector3(-0.58, 0.0, -0.075)
	panel.add_child(leaf)
	# folha 1,16×2,22×0,065 (filha do pivô; x local 0,58 = centro da folha)
	box(Vector3(1.16, 2.22, 0.065), Vector3(0.58, 1.11, 0.0), door_mat, true, leaf)
	# almofadas e chapa de pé (antes em z -0,112/-0,114 no painel → +0,075)
	box(Vector3(0.42, 0.62, 0.012), Vector3(0.33, 1.55, -0.037), _mat_dark_metal, false, leaf)
	box(Vector3(0.42, 0.62, 0.012), Vector3(0.83, 1.55, -0.037), _mat_dark_metal, false, leaf)
	box(Vector3(0.92, 0.22, 0.014), Vector3(0.58, 0.18, -0.039), _mat_dark_metal, false, leaf)
	# dobradiças aparentes (no batente fixo)
	for hy in [0.48, 1.14, 1.80]:
		var hinge := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.026
		hm.bottom_radius = 0.026
		hm.height = 0.15
		hinge.mesh = hm
		hinge.material_override = _mat_dark_metal
		hinge.position = Vector3(-0.585, hy, -0.115)
		panel.add_child(hinge)
	# puxador tipo alavanca (na folha)
	box(Vector3(0.24, 0.035, 0.035), Vector3(0.95, 1.02, -0.070), _mat_metal, false, leaf)
	box(Vector3(0.035, 0.10, 0.035), Vector3(1.06, 1.02, -0.050), _mat_metal, false, leaf)
	# arco/guarnição na face da sala (no batente fixo)
	box(Vector3(0.10, 2.48, 0.10), Vector3(-0.82, 1.24, 0.06), frame, false, panel)
	box(Vector3(0.10, 2.48, 0.10), Vector3(0.82, 1.24, 0.06), frame, false, panel)
	box(Vector3(1.74, 0.10, 0.10), Vector3(0, 2.48, 0.06), frame, false, panel)
	var handle := MeshInstance3D.new()
	var hm2 := CylinderMesh.new()
	hm2.top_radius = 0.035
	hm2.bottom_radius = 0.035
	hm2.height = 0.12
	handle.mesh = hm2
	handle.material_override = _mat_metal
	handle.rotation.x = PI / 2.0
	handle.position = Vector3(1.0, 1.02, -0.045)
	leaf.add_child(handle)
	# placa/label acima da porta, no plano da parede, deslocada para dentro
	if label != "":
		var inward := Vector3(0, 0, 0.12).rotated(Vector3.UP, yaw)
		_sign(label, at + Vector3(0, 2.56, 0) + inward, Vector2(1.46, 0.25), yaw)
	# A luz rasante de cada porta foi removida: a soma de todas as portas
	# fazia parecer que uma luz seguia o jogador. Ficam os lamps fixos de
	# batente, que não se movem nem acendem ao passar.
	# área de interação ligeiramente à frente da folha
	var use_prompt := prompt
	if use_prompt == "":
		use_prompt = "ABRIR — " + label.to_upper()
	var cb := func() -> void: _door_use(target, label, locked, key_item)
	var inward_area := Vector3(0, 0, 0.24).rotated(Vector3.UP, yaw)
	var area_pos := at + Vector3(0, 1.12, 0) + inward_area
	_door_leaves[target + "|" + label] = leaf
	var dh_script: Script = load("res://scripts/interact/door_hinge.gd")
	var dh: Variant = dh_script.new()
	dh.name = "DoorHinge_" + target + "_" + label
	dh.set("interact_id", "door_" + target + "_" + label)
	dh.set("display_name", label)
	dh.set("custom_prompt", use_prompt)
	dh.set("leaf", leaf)
	dh.set("locked", locked)
	dh.set("max_angle", deg_to_rad(35.0))
	dh.set("on_activate", cb)
	dh.set("on_drag_open", func() -> void: _door_use(target, label, locked, key_item, true))
	add_child(dh)
	dh.set("position", area_pos)
	var dh_area: Area3D = dh.call("add_hit_area", Vector3(1.32, 2.1, 0.5), Vector3.ZERO)
	dh_area.name = "hit_door_" + target + "_" + label


## ---- Helpers de assets v2 (F0) -------------------------------------------
## Folha de porta em GLB (panel_door/steel_door/vinish_steel_door). A moldura
## continua sendo box() em _door(); o interato (door_<target>_<label>) fica onde
## está. Ainda NÃO é chamado por _door(): entra na F1, sala por sala.
func _door_leaf(kind: String, at: Vector3, yaw: float, height := 2.12) -> Node3D:
	var key := "panel_door"
	if kind == "steel":
		key = "steel_door"
	elif kind == "steel_vinish":
		key = "vinish_steel_door"
	return AssetLibrary.place(self, key, at, yaw, {"fit": "height", "size": height, "label": "door_leaf"})


## Decal/quad de imagem na parede (4 mm à frente, alpha scissor opcional).
func _wall_decal(tex_path: String, pos: Vector3, size: Vector2, yaw := 0.0, alpha_scissor := true) -> MeshInstance3D:
	var qm := QuadMesh.new()
	qm.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = qm
	mi.name = "WallDecal"
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(tex_path):
		m.albedo_texture = load(tex_path)
	m.albedo_color = Color(1, 1, 1, 1)
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if alpha_scissor:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mi.material_override = m
	mi.position = pos + Vector3(0, 0, 0.004).rotated(Vector3.UP, yaw)
	mi.rotation.y = yaw
	add_child(mi)
	return mi


## Encosta um prop na parede (inclina `lean` radianos a partir do piso).
func _lean_prop(key: String, pos: Vector3, yaw: float, height: float, lean := 0.0) -> Node3D:
	return AssetLibrary.place(self, key, pos, yaw, {"fit": "height", "size": height, "pitch": lean})


## Etiqueta de papel (Special Elite) como Label3D (texto vivo, não PNG).
func _label_tag(text: String, pos: Vector3, yaw: float, pixel := 0.0016, color := Color(0.11, 0.10, 0.08)) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = 48
	l.pixel_size = pixel
	l.modulate = color
	l.outline_size = 0
	l.shaded = false
	l.double_sided = true
	if ResourceLoader.exists("res://assets/fonts/SpecialElite-Regular.ttf"):
		l.font = load("res://assets/fonts/SpecialElite-Regular.ttf")
	l.position = pos
	l.rotation.y = yaw
	add_child(l)
	return l


func _door_leaf_for(target: String, label: String) -> Node3D:
	var n: Variant = _door_leaves.get(target + "|" + label, null)
	if n != null and is_instance_valid(n):
		return n as Node3D
	return null


func _door_shake(target: String, label: String) -> void:
	# porta trancada/barrada: a folha balança no batente e volta ao lugar
	var leaf := _door_leaf_for(target, label)
	if leaf == null or leaf.has_meta("shaking"):
		return
	leaf.set_meta("shaking", true)
	var tw := leaf.create_tween()
	tw.tween_property(leaf, "rotation:y", 0.075, 0.055)
	tw.tween_property(leaf, "rotation:y", -0.062, 0.075)
	tw.tween_property(leaf, "rotation:y", 0.048, 0.065)
	tw.tween_property(leaf, "rotation:y", -0.030, 0.065)
	tw.tween_property(leaf, "rotation:y", 0.0, 0.06)
	tw.tween_callback(func() -> void: leaf.remove_meta("shaking"))


func _door_use(target: String, label: String, locked: bool, key_item: String, from_drag := false) -> void:
	var gate := Game.room_gate_reason(target)
	if gate != "":
		main.notify(gate)
		Audio.play_sfx("door_locked", -10.0)
		_door_shake(target, label)
		return
	# A porta do Arquivo abre com a palavra (o caderno da gaveta diz isso). A
	# antiga porta pelos Achados saiu; agora o cadeado fica na porta do
	# labirinto — antes ela abria direto e o enigma PERDICAO era pulado.
	if target == "arquivo" and location != "arquivo" and not bool(Game.get_flag("archive_open", false)):
		_door_shake(target, label)
		main.open_archive_lock()
		return
	if target == "maquinas" and location == "enfermaria" and not bool(Game.get_flag("music_box_open", false)):
		main.notify("A porta está emperrada. A caixa de música ainda não foi aberta.")
		_door_shake(target, label)
		return
	if target == "quarto" and location == "maquinas" and not bool(Game.get_flag("valves_done", false)):
		main.notify("O elevador de carga não responde. Feche a válvula principal primeiro.")
		_door_shake(target, label)
		return
	if target == "crisalida" and location == "quarto" and not bool(Game.get_flag("memory_done", false)):
		main.notify("A parede está fechada.")
		_door_shake(target, label)
		return
	if locked:
		if key_item != "" and main.has_item(key_item):
			main.notify("A fechadura cede. " + label.to_upper() + ".")
			main.goto_location(target)
			return
		main.notify("Trancada. " + ("A chave não está aqui." if key_item != "" else "Não cede."))
		Audio.play_sfx("door_locked", -10.0)
		_door_shake(target, label)
		return
	Audio.play_sfx("door_creak", -12.0)
	# opção A (R3): a folha abre ~35° e só então o fade curto carrega o mundo
	var leaf := _door_leaf_for(target, label)
	if leaf != null and not from_drag:
		var tw := leaf.create_tween()
		tw.tween_property(leaf, "rotation:y", -0.61, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await get_tree().create_timer(0.18).timeout
	elif leaf != null and from_drag:
		await get_tree().create_timer(0.10).timeout
	main.goto_location(target)


func _sign(text: String, pos: Vector3, size: Vector2, yaw := PI, color := ArchiveTokens.BONE, kind := &"") -> Node3D:
	# Placa física: chapa, moldura em relevo, parafusos e etiqueta. Não é
	# mais um retângulo chapado com Label3D solto em cima.
	if kind == &"":
		kind = _plaque_kind(text)
	return _plaque(text, pos, size, yaw, color, kind)


func _plaque_kind(text: String) -> StringName:
	if text == "EXTINTOR":
		return &"hazard_red"
	if text.begins_with("MANUTEN"):
		return &"hazard_yellow"
	if text.begins_with("SAÍDA"):
		return &"exit"
	if text == "ARMÁRIO":
		return &"label_holder"
	if text.begins_with("GAVETA") or text == "034" or text == "13":
		return &"brass"
	if text == "MAPA DO LABIRINTO":
		return &"enamel_blue"
	if text.begins_with("ANDAR") or text == "ELEVADOR":
		return &"enamel_blue"
	return &"enamel"


func _plaque_face(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	m.emission_enabled = true
	m.emission = color * 0.12
	m.emission_energy_multiplier = 0.25
	return m


func _plaque_frame_material() -> StandardMaterial3D:
	# alumínio escovado: a moldura tem de ler contra paredes escuras a 1,5–3 m
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.58, 0.60, 0.56)
	m.metallic = 0.55
	m.roughness = 0.34
	return m


func _plaque(text: String, pos: Vector3, size: Vector2, yaw: float, color: Color, kind: StringName, parent: Node3D = null) -> Node3D:
	var host: Node3D = parent if parent != null else self
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	host.add_child(root)
	var w := maxf(size.x, 0.12)
	var h := maxf(size.y, 0.08)
	var back_mat: Material = _mat_dark_metal
	var frame_mat: Material = _plaque_frame_material()
	var face_mat: Material
	var text_color := color
	var seams := false
	match kind:
		&"hazard_red":
			face_mat = _plaque_face(Color(0.36, 0.035, 0.02), 0.18, 0.52)
			text_color = Color(0.96, 0.93, 0.84)
		&"hazard_yellow":
			face_mat = _plaque_face(Color(0.62, 0.47, 0.045), 0.10, 0.62)
			frame_mat = _mat_dark_metal
			text_color = Color(0.05, 0.04, 0.025)
		&"exit":
			face_mat = _plaque_face(Color(0.025, 0.16, 0.075), 0.18, 0.50)
			text_color = Color(0.88, 0.96, 0.84)
		&"enamel_blue":
			face_mat = _plaque_face(Color(0.035, 0.075, 0.13), 0.25, 0.48)
			text_color = color
		&"brass":
			face_mat = _gold_material()
			frame_mat = _mat_dark_metal
			text_color = Color(0.07, 0.05, 0.025)
		&"corridor":
			frame_mat = _mat_metal
		&"label_holder":
			var lm := _plaque_face(Color(0.70, 0.64, 0.48), 0.0, 0.92)
			lm.emission_enabled = false
			face_mat = lm
			frame_mat = _mat_metal
			text_color = Color(0.07, 0.055, 0.035)
			seams = true
		_:
			face_mat = _plaque_face(Color(0.065, 0.095, 0.085), 0.20, 0.55)
			text_color = color
	# A face da placa tem uma emissão muito baixa: continua a ler-se como
	# tinta/metal, mas o nome não desaparece no corredor escuro.
	if kind != &"label_holder" and kind != &"corridor" and location == "labirinto" and face_mat is StandardMaterial3D:
		var fm := face_mat as StandardMaterial3D
		fm.emission_enabled = true
		fm.emission = color * 0.10
		fm.emission_energy_multiplier = 0.18
	# chapa de fundo e face rebaixada
	var back_depth := 0.014
	box(Vector3(w, h, back_depth), Vector3.ZERO, back_mat, false, root)
	var face_front := back_depth * 0.5 + 0.006
	box(Vector3(w - 0.024, h - 0.024, 0.006), Vector3(0, 0, face_front), face_mat, false, root)
	# moldura em relevo: quatro barras, sem z-fighting com a face
	var rail := maxf(0.014, minf(0.022, h * 0.075))
	var frame_z := face_front + 0.002
	box(Vector3(w, rail, 0.008), Vector3(0, h * 0.5 - rail * 0.5, frame_z), frame_mat, false, root)
	box(Vector3(w, rail, 0.008), Vector3(0, -h * 0.5 + rail * 0.5, frame_z), frame_mat, false, root)
	box(Vector3(rail, h - rail * 2.0, 0.008), Vector3(-w * 0.5 + rail * 0.5, 0, frame_z), frame_mat, false, root)
	box(Vector3(rail, h - rail * 2.0, 0.008), Vector3(w * 0.5 - rail * 0.5, 0, frame_z), frame_mat, false, root)
	# suporte de etiqueta: moldura interna e duas travessas
	if seams:
		box(Vector3(w - 0.05, 0.006, 0.004), Vector3(0, h * 0.20, frame_z + 0.006), _mat_metal, false, root)
		box(Vector3(w - 0.05, 0.006, 0.004), Vector3(0, -h * 0.20, frame_z + 0.006), _mat_metal, false, root)
	# parafusos/rebites nos cantos; em etiquetas muito pequenas, não cobrir o texto
	if w >= 0.40:
		var screw_mesh := CylinderMesh.new()
		screw_mesh.top_radius = 0.0065
		screw_mesh.bottom_radius = 0.0065
		screw_mesh.height = 0.008
		screw_mesh.radial_segments = 8
		for sx in [-1.0, 1.0]:
			for sy in [-1.0, 1.0]:
				var screw := MeshInstance3D.new()
				screw.mesh = screw_mesh
				screw.material_override = _mat_metal
				screw.rotation.x = PI / 2.0
				screw.position = Vector3(sx * (w * 0.5 - 0.022), sy * (h * 0.5 - 0.022), frame_z + 0.004)
				root.add_child(screw)
	# texto: fica na face rebaixada, 1 cm à frente da moldura
	var lbl := Label3D.new()
	lbl.text = text
	lbl.font = UiFonts.mono()
	var fs := clampi(64 - text.length() * 2, 20, 62)
	if kind == &"label_holder":
		fs = clampi(74 - text.length() * 2, 30, 68)
	lbl.font_size = fs
	lbl.pixel_size = h / 100.0
	lbl.width = int(maxf((w - 0.06) / lbl.pixel_size, 32.0))
	lbl.modulate = text_color
	var lum := (text_color.r + text_color.g + text_color.b) / 3.0
	lbl.outline_size = 5
	lbl.outline_modulate = Color(0.90, 0.86, 0.72, 0.55) if lum < 0.42 else Color(0.01, 0.012, 0.010, 0.92)
	lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	lbl.double_sided = false
	lbl.no_depth_test = false
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	lbl.position = Vector3(0, 0, frame_z + 0.012)
	root.add_child(lbl)
	return root


func _map_board(pos: Vector3, yaw := PI) -> void:
	# A prancha é um objeto plano contra a parede. O bug anterior era rotacionar
	# só a imagem: a caixa de 1,24 m continuava enfiada 1,24 m dentro da sala.
	var nodes: Array[Node] = []
	var inward := Vector3(0, 0, 1).rotated(Vector3.UP, yaw)
	var board := box(Vector3(1.90, 1.24, 0.045), pos, _mat_dark_metal, false, self, yaw)
	nodes.append(board)
	var paper := box(Vector3(1.76, 1.10, 0.012), pos + inward * 0.028, _mat_paper, false, self, yaw)
	nodes.append(paper)
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.70, 1.04)
	mi.mesh = qm
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/map_board.png"):
		m.albedo_texture = load("res://assets/textures/map_board.png")
	m.albedo_color = Color(0.92, 0.88, 0.70)
	m.roughness = 0.78
	m.emission_enabled = true
	m.emission = Color(0.20, 0.18, 0.11)
	m.emission_energy_multiplier = 0.22
	mi.material_override = m
	mi.position = pos + inward * 0.037
	mi.rotation.y = yaw
	add_child(mi)
	nodes.append(mi)
	# acrílico sujo, uma lâmina fina à frente do papel
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.42, 0.48, 0.44, 0.10)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.42
	glass.metallic = 0.0
	var pane := box(Vector3(1.82, 1.14, 0.008), pos + inward * 0.050, glass, false, self, yaw)
	nodes.append(pane)
	if location == "corredor":
		var lamp := _lamp(pos + inward * 0.7 + Vector3(0, 0.22, 0), Color(0.86, 0.78, 0.52), 0.55, 2.6, false)
		nodes.append(lamp)
	var area := interact("map_board", pos + inward * 0.30, Vector3(1.78, 1.20, 0.42), "RETIRAR MAPA", func() -> void: main.take_map(), true, yaw)
	nodes.append(area)
	_map_board_nodes = nodes


func hide_map_board() -> void:
	if _map_board_nodes.is_empty():
		return
	var nodes := _map_board_nodes.duplicate()
	_map_board_nodes.clear()
	for node in nodes:
		if node is Area3D:
			# corta o prompt no mesmo instante em que o mapa começa a sair
			(node as Area3D).collision_layer = 0
			(node as Area3D).set_deferred("monitoring", false)
			(node as Area3D).set_deferred("monitorable", false)
	var tw := create_tween()
	var has_motion := false
	for node in nodes:
		if node is Node3D:
			tw.parallel().tween_property(node, "position", node.position + Vector3(0.0, -0.30, 0.10), 0.30)
			has_motion = true
	if has_motion:
		await tw.finished
	for node in nodes:
		if is_instance_valid(node):
			node.queue_free()


func interact(id: String, pos: Vector3, size: Vector3, prompt: String, cb: Callable, enabled := true, rot_y := 0.0) -> Area3D:
	var area := Area3D.new()
	area.name = "hit_" + id
	area.position = pos
	area.rotation.y = rot_y
	area.collision_layer = 4
	area.collision_mask = 0
	area.monitoring = false
	area.monitorable = true
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(maxf(size.x, 0.05), maxf(size.y, 0.05), maxf(size.z, 0.05))
	cs.shape = sh
	area.add_child(cs)
	area.set_meta("interaction", {"prompt": prompt, "on_use": cb, "enabled": enabled})
	add_child(area)
	return area


## C2 — esconde o visual do fusível pego e desliga o prompt do interato.
func mark_fuse_taken(index: int) -> void:
	var vis: Variant = _fuse_vis.get(index)
	if vis != null and is_instance_valid(vis):
		(vis as Node3D).visible = false
	set_prompt("fuse_maze_%d" % index, "FUSÍVEL JÁ PEGO", false)


func set_prompt(id: String, prompt: String, enabled := true) -> void:
	var a := find_child("hit_" + id, true, false) as Area3D
	if a == null:
		return
	var d: Dictionary = a.get_meta("interaction")
	d["prompt"] = prompt
	d["enabled"] = enabled
	a.set_meta("interaction", d)


## Carrega um GLB de forma que funciona TAMBÉM na build exportada: primeiro o
## PackedScene importado (está no PCK); o .glb cru só existe no projeto.
func _load_model(path: String) -> Node3D:
	if ResourceLoader.exists(path):
		var packed := load(path) as PackedScene
		if packed != null:
			var node := packed.instantiate()
			if node is Node3D:
				return node as Node3D
			if node != null:
				node.free()
	return _load_gltf(path)


func _load_gltf(path: String) -> Node3D:
	if not FileAccess.file_exists(path):
		return null
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(path, state)
	if err != OK:
		push_warning("[ASFITAS] GLTF falhou: %s (%s)" % [path, err])
		return null
	var scene := doc.generate_scene(state)
	return scene as Node3D


func _grade_elevator(scene: Node3D) -> void:
	# O GLB da Vinish usa aço e mármore claros (0.8). Sob a luz fria do
	# corredor isso estoura para branco; escurece o albedo e sobe a rugosidade
	# sem apagar o LED do painel.
	for node in scene.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(i)
			if mat is StandardMaterial3D and str((mat as StandardMaterial3D).resource_name) == "Floor_Display":
				_relabel_floor_display(mi, i)
				continue
			if mat is StandardMaterial3D:
				var m := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				if not m.resource_name.to_lower().contains("led"):
					m.albedo_color = m.albedo_color * Color(0.58, 0.58, 0.56, 1.0)
					m.roughness = clampf(m.roughness + 0.16, 0.18, 0.86)
					m.metallic = clampf(m.metallic, 0.0, 0.72)
				# As folhas de aço polido criavam um risco especular vertical
				# estourado com a luz do corredor. Uma rugosidade maior espalha
				# o brilho e deixa a porta legível.
				if mi.name.begins_with("Door_"):
					m.roughness = maxf(m.roughness, 0.62)
					m.metallic = minf(m.metallic, 0.58)
				mi.set_surface_override_material(i, m)


## O visor do GLB vem com "▲3" pintado na textura: todo andar mostrava 3
## (inclusive o B2 do labirinto). A superfície Floor_Display tem DOIS quads —
## o visor acima da porta (0,38 × 0,084 m) e o mini-visor acima dos botões de
## chamada (0,05 × 0,034 m). Apaga a textura e escreve o andar real em cada
## quad, no tamanho dele (medir a superfície inteira juntava os dois numa
## caixa de 1 m e o número saía gigante no meio da porta).
func _relabel_floor_display(mi: MeshInstance3D, surface: int) -> void:
	var arrays := mi.mesh.surface_get_arrays(surface)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if verts.is_empty():
		return
	var idx := PackedInt32Array()
	if arrays[Mesh.ARRAY_INDEX] != null:
		idx = arrays[Mesh.ARRAY_INDEX]
	if idx.is_empty():
		for i in verts.size():
			idx.append(i)
	var parent := PackedInt32Array()
	parent.resize(verts.size())
	for i in verts.size():
		parent[i] = i
	for t in range(0, idx.size() - 2, 3):
		var a := _uf_root(parent, idx[t])
		for k in [1, 2]:
			var b := _uf_root(parent, idx[t + k])
			if a != b:
				parent[b] = a
	var groups := {}
	for i in verts.size():
		var r := _uf_root(parent, i)
		if groups.has(r):
			var cur: AABB = groups[r]
			groups[r] = cur.expand(verts[i])
		else:
			groups[r] = AABB(verts[i], Vector3.ZERO)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.045, 0.012, 0.01)
	dark.emission_enabled = true
	dark.emission = Color(0.16, 0.02, 0.012)
	dark.emission_energy_multiplier = 0.35
	dark.roughness = 0.35
	mi.set_surface_override_material(surface, dark)
	var txt := Game.floor_label(Game.floor_for_location(location))
	var n := 0
	for r in groups:
		var g: AABB = groups[r]
		var w := maxf(g.size.x, 0.005)
		var h := maxf(g.size.y, 0.005)
		var lbl := Label3D.new()
		lbl.name = "FloorDisplayLabel%d" % n
		n += 1
		lbl.text = txt
		lbl.font_size = 48
		lbl.outline_size = 0
		lbl.double_sided = false
		lbl.modulate = Color(1.0, 0.24, 0.12)
		# cabe na altura (78%) e na largura (≈0,62 em por caractere)
		lbl.pixel_size = minf(h * 0.78 / 48.0, w * 0.85 / (48.0 * 0.62 * maxf(1.0, float(txt.length()))))
		var c := g.get_center()
		lbl.position = Vector3(c.x, c.y, g.end.z + 0.002)
		mi.add_child(lbl)


static func _uf_root(parent: PackedInt32Array, i: int) -> int:
	while parent[i] != i:
		i = parent[i]
	return i


func _elevator(at: Vector3, yaw := 0.0) -> void:
	_plan_elev = [at.x, at.z, yaw]
	_elev_at = at
	_elev_yaw = yaw
	_elevator_sealed = false
	_elevator_extra_nodes = []
	# O modelo da Vinish traz a moldura de mármore, as portas de aço e o
	# painel; a parede atrás tem um vão de 2,50 m, então o elevador tem
	# profundidade em vez de ser uma chapa colada na parede.
	var root := Node3D.new()
	root.name = "Elevator"
	root.position = at
	root.rotation.y = yaw
	add_child(root)
	# A porta fechada é um corpo sólido até o mapa/painel abrir as folhas.
	# A máscara do raio de interação é outro layer; isto só bloqueia o corpo.
	var blocker := StaticBody3D.new()
	blocker.name = "LiftDoorBlocker"
	blocker.collision_layer = 1
	blocker.collision_mask = 0
	var blocker_shape := CollisionShape3D.new()
	var blocker_box := BoxShape3D.new()
	blocker_box.size = Vector3(2.24, 2.36, 0.12)
	blocker_shape.shape = blocker_box
	blocker_shape.position = Vector3(0, 1.18, 0.13)
	blocker.add_child(blocker_shape)
	root.add_child(blocker)
	_lift_blocker_shape = blocker_shape
	# Cabine atrás das portas: 1,60 m de profundidade, com piso, fundo,
	# laterais e teto sólidos. O piso fica na altura do corredor.
	var cab_z := -0.80
	var cab_depth := 1.60
	var cab_wall := StandardMaterial3D.new()
	cab_wall.albedo_color = Color(0.34, 0.35, 0.32)
	cab_wall.metallic = 0.38
	cab_wall.roughness = 0.58
	box(Vector3(2.28, 2.46, 0.12), Vector3(0, 1.23, -1.58), cab_wall, true, root)
	box(Vector3(0.10, 2.46, cab_depth), Vector3(-1.10, 1.23, cab_z), cab_wall, true, root)
	box(Vector3(0.10, 2.46, cab_depth), Vector3(1.10, 1.23, cab_z), cab_wall, true, root)
	box(Vector3(2.28, 0.10, cab_depth), Vector3(0, 2.48, cab_z), _mat_dark_metal, true, root)
	box(Vector3(2.24, 0.04, cab_depth), Vector3(0, -0.02, cab_z), _mat_metal, true, root)
	# corrimão interno
	box(Vector3(0.035, 0.035, 1.30), Vector3(-0.98, 1.02, cab_z), _mat_metal, false, root)
	box(Vector3(0.035, 0.035, 1.30), Vector3(0.98, 1.02, cab_z), _mat_metal, false, root)
	box(Vector3(0.02, 0.98, 0.02), Vector3(-0.98, 1.02, cab_z), _mat_metal, false, root)
	box(Vector3(0.02, 0.98, 0.02), Vector3(0.98, 1.02, cab_z), _mat_metal, false, root)
	# luz da cabine: spot para baixo, não um omni que vaza pela fresta das portas
	var cab := SpotLight3D.new()
	cab.position = Vector3(0, 2.36, cab_z)
	cab.rotation_degrees = Vector3(-90, 0, 0)
	cab.light_color = Color(0.86, 0.78, 0.58)
	cab.light_energy = 1.25
	cab.spot_range = 2.8
	cab.spot_angle = 58.0
	cab.shadow_enabled = false
	root.add_child(cab)
	# posição local da cabine rotacionada p/ mundo (antes nascia na origem do mundo)
	_elevator_extra_nodes.append(_fixture(at + Vector3(0, 2.38, cab_z - 0.18).rotated(Vector3.UP, yaw), Vector3(0.56, 0.03, 0.10), Color(0.92, 0.84, 0.62), null, 0.65))
	# preenchimento de leitura do fundo: fica dentro da cabine e com alcance
	# curto para não vazar pela fresta e criar o hotspot no cabeçalho.
	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 1.78, -1.20)
	fill.light_color = Color(0.82, 0.72, 0.54)
	fill.light_energy = 0.75
	fill.omni_range = 1.10
	fill.omni_attenuation = 1.55
	fill.shadow_enabled = false
	root.add_child(fill)
	# touchpad interno: placa física com teclado de andares, dentro da cabine
	var pad_x := 0.64
	var pad_z := -1.49
	var pad_area_pos: Vector3 = at + Vector3(pad_x, 1.28, pad_z + 0.20).rotated(Vector3.UP, yaw)
	var pad_mat := StandardMaterial3D.new()
	pad_mat.albedo_color = Color(0.12, 0.15, 0.13)
	pad_mat.metallic = 0.12
	pad_mat.roughness = 0.54
	box(Vector3(0.56, 0.82, 0.045), Vector3(pad_x, 1.28, pad_z), pad_mat, false, root)
	# Face do painel: chapa escovada com relevo próprio. A textura da Vinish
	# (CC BY 4.0) fica só como acabamento; as teclas são geometria com número,
	# não caixas metálicas soltas que liam como blocos pretos no escuro.
	var keypad_mat := StandardMaterial3D.new()
	keypad_mat.albedo_color = Color(0.62, 0.66, 0.58)
	keypad_mat.roughness = 0.52
	keypad_mat.metallic = 0.10
	keypad_mat.emission_enabled = true
	keypad_mat.emission = Color(0.16, 0.22, 0.16)
	keypad_mat.emission_energy_multiplier = 0.22
	box(Vector3(0.42, 0.66, 0.012), Vector3(pad_x, 1.34, pad_z + 0.028), keypad_mat, false, root)
	# Moldura rebaixada do visor e visor verde legível.
	var bezel_mat := StandardMaterial3D.new()
	bezel_mat.albedo_color = Color(0.055, 0.065, 0.055)
	bezel_mat.roughness = 0.62
	bezel_mat.metallic = 0.05
	box(Vector3(0.25, 0.10, 0.016), Vector3(pad_x, 1.575, pad_z + 0.040), bezel_mat, false, root)
	var screen_mat := StandardMaterial3D.new()
	screen_mat.albedo_color = Color(0.04, 0.16, 0.08)
	screen_mat.emission_enabled = true
	screen_mat.emission = Color(0.24, 0.86, 0.40)
	screen_mat.emission_energy_multiplier = 0.9
	box(Vector3(0.215, 0.068, 0.006), Vector3(pad_x, 1.575, pad_z + 0.050), screen_mat, false, root)
	var screen_num := Label3D.new()
	# visor mostra o andar onde a cabine está (era um "3" fixo em todo andar)
	screen_num.text = Game.floor_label(Game.floor_for_location(location))
	screen_num.font_size = 30
	screen_num.pixel_size = 0.0015
	screen_num.modulate = Color(0.72, 1.0, 0.74)
	screen_num.position = Vector3(pad_x, 1.575, pad_z + 0.055)
	root.add_child(screen_num)
	# Teclado 3x4: teclas plásticas com número impresso, coladas na chapa.
	var key_mat := StandardMaterial3D.new()
	key_mat.albedo_color = Color(0.20, 0.23, 0.20)
	key_mat.roughness = 0.58
	key_mat.metallic = 0.02
	key_mat.emission_enabled = true
	key_mat.emission = Color(0.05, 0.08, 0.055)
	key_mat.emission_energy_multiplier = 0.30
	var digits := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "*", "0", "#"]
	var idx := 0
	for row in range(4):
		for col in range(3):
			var bx := pad_x + (col - 1) * 0.082
			var by := 1.435 - row * 0.064
			box(Vector3(0.058, 0.048, 0.012), Vector3(bx, by, pad_z + 0.041), key_mat, false, root)
			var cap := Label3D.new()
			cap.text = digits[idx]
			cap.font_size = 22
			cap.pixel_size = 0.0012
			cap.modulate = Color(0.78, 0.86, 0.74)
			cap.position = Vector3(bx, by, pad_z + 0.049)
			root.add_child(cap)
			idx += 1
	# Luz curta de leitura do teclado: revela as teclas sem lavar a cabine.
	var pad_light := OmniLight3D.new()
	pad_light.position = Vector3(pad_x, 1.50, pad_z + 0.26)
	pad_light.light_color = Color(0.62, 0.78, 0.62)
	pad_light.light_energy = 0.38
	pad_light.omni_range = 0.95
	pad_light.omni_attenuation = 1.6
	pad_light.shadow_enabled = false
	root.add_child(pad_light)
	var pad_label := Label3D.new()
	pad_label.text = "ANDARES"
	pad_label.font_size = 24
	pad_label.pixel_size = 0.0035
	pad_label.modulate = ArchiveTokens.COLD
	pad_label.position = Vector3(pad_x, 1.73, pad_z + 0.05)
	root.add_child(pad_label)
	_elevator_extra_nodes.append(interact("elevator_pad", pad_area_pos, Vector3(0.62, 0.94, 0.42), "USAR O PAINEL INTERNO", func() -> void: main.elevator_pad_use(), Game.has_item("mapa"), yaw))
	box(Vector3(0.14, 2.68, 0.38), Vector3(-1.22, 1.34, 0.02), _mat_metal, true, root)
	box(Vector3(0.14, 2.68, 0.38), Vector3(1.22, 1.34, 0.02), _mat_metal, true, root)
	box(Vector3(2.58, 0.18, 0.38), Vector3(0, 2.62, 0.02), _mat_metal, true, root)
	box(Vector3(2.52, 0.045, 0.46), Vector3(0, 0.022, 0.18), _mat_dark_metal, false, root)
	# Antes usava _load_gltf (arquivo cru): na build exportada o .glb cru não
	# vai no PCK, o elevador caía no fallback de caixas e a porta "bugava".
	var scene := _load_model("res://assets_sourced/vinish/elevator_doors.glb")
	if scene != null:
		scene.name = "VinishElevator"
		scene.position = Vector3(0, 0.015, 0.13)
		_grade_elevator(scene)
		root.add_child(scene)
		_lift_left = scene.find_child("Door_L", true, false) as Node3D
		_lift_right = scene.find_child("Door_R", true, false) as Node3D
	else:
		# fallback sem asset: mesmas portas, mas sem textura importada
		box(Vector3(2.24, 2.38, 0.10), Vector3(0, 1.20, 0.08), _mat_dark_metal, false, root)
		_lift_left = box(Vector3(1.02, 2.16, 0.07), Vector3(-0.55, 1.10, 0.15), _mat_metal, false, root)
		_lift_right = box(Vector3(1.02, 2.16, 0.07), Vector3(0.55, 1.10, 0.15), _mat_metal, false, root)
	# luz interna fria, visível pela fresta central
	var inner := OmniLight3D.new()
	inner.position = Vector3(0, 2.15, 0.36)
	inner.light_color = Color(0.64, 0.78, 0.68)
	inner.light_energy = 0.0
	inner.omni_range = 0.8
	inner.shadow_enabled = false
	root.add_child(inner)
	# A raiz do elevador é rotacionada por yaw; tudo que é criado fora dela
	# (luzes, placa e áreas de interação) também precisa girar o offset.
	var sign_pos: Vector3 = at + Vector3(0, 2.82, 0.23).rotated(Vector3.UP, yaw)
	var lamp_pos: Vector3 = at + Vector3(0, 2.43, 0.95).rotated(Vector3.UP, yaw)
	var fixture_pos: Vector3 = at + Vector3(0, 2.57, 0.20).rotated(Vector3.UP, yaw)
	var door_area_pos: Vector3 = at + Vector3(0, 1.15, 0.68).rotated(Vector3.UP, yaw)
	var panel_area_pos: Vector3 = at + Vector3(0.87, 1.15, 0.22).rotated(Vector3.UP, yaw)
	_elevator_extra_nodes.append(_lamp(lamp_pos, Color(0.62, 0.76, 0.64), 0.0, 2.4, false))
	_elevator_extra_nodes.append(_fixture(fixture_pos, Vector3(0.72, 0.035, 0.06), Color(0.62, 0.82, 0.66), null, 0.06))
	# O vão central já é fechado pela fenda do GLB. As antigas caixas de
	# "sombra de contato" ficavam 25 cm à frente das portas e apareciam como
	# retângulos soltos no corredor; foram removidas.
	_elevator_extra_nodes.append(_sign("ELEVADOR", sign_pos, Vector2(1.10, 0.19), yaw, ArchiveTokens.COLD, &"corridor"))
	# área larga das portas + área pequena do painel (o painel do GLB fica em x≈0.87)
	var here_floor := int(Game.run.get("floor", 0))
	var default_lift := -2 if here_floor == 0 else here_floor
	var lift_floor := int(Game.run.get("elevator_floor", default_lift))
	var at_here := lift_floor == here_floor
	var call_label := "ABRIR ELEVADOR" if at_here else "CHAMAR ELEVADOR"
	var door_area := func() -> void: main.elevator_use()
	var lift_enabled := Game.has_item("mapa")
	_elevator_extra_nodes.append(interact("elevator", door_area_pos, Vector3(2.12, 2.25, 0.62), call_label, door_area, lift_enabled, yaw))
	_elevator_extra_nodes.append(interact("elevator_panel", panel_area_pos, Vector3(0.30, 0.48, 0.28), "APERTAR O PAINEL", door_area, lift_enabled, yaw))


func elevator_probe_point() -> Vector3:
	var elevator := find_child("Elevator", true, false) as Node3D
	if elevator == null:
		return Vector3.ZERO
	return elevator.global_transform * Vector3(0, 1.18, 0.13)


func elevator_back_point() -> Vector3:
	var elevator := find_child("Elevator", true, false) as Node3D
	if elevator == null:
		return Vector3.ZERO
	return elevator.global_transform * Vector3(0, 1.18, -1.45)


func elevator_side_point() -> Vector3:
	var elevator := find_child("Elevator", true, false) as Node3D
	if elevator == null:
		return Vector3.ZERO
	return elevator.global_transform * Vector3(1.05, 1.18, -0.80)


func elevator_center_point() -> Vector3:
	var elevator := find_child("Elevator", true, false) as Node3D
	if elevator == null:
		return Vector3.ZERO
	return elevator.global_transform * Vector3(0, 1.18, -0.80)


func elevator_wall_points() -> Array[Vector3]:
	var elevator := find_child("Elevator", true, false) as Node3D
	if elevator == null:
		return []
	return [
		elevator.global_transform * Vector3(-1.45, 1.18, 0.13),
		elevator.global_transform * Vector3(1.45, 1.18, 0.13),
		elevator.global_transform * Vector3(0, 2.48, 0.13),
	]


func elevator_threshold_point() -> Vector3:
	var elevator := find_child("Elevator", true, false) as Node3D
	if elevator == null:
		return Vector3.ZERO
	return elevator.global_transform * Vector3(0, 1.18, 0.20)


func open_elevator() -> void:
	if _elevator_open or _lift_left == null or _lift_right == null:
		print("[LIFT] open ignored left=%s right=%s" % [_lift_left, _lift_right])
		return
	_elevator_open = true
	if _lift_blocker_shape != null and is_instance_valid(_lift_blocker_shape):
		_lift_blocker_shape.set_deferred("disabled", true)
	print("[LIFT] opening ", _lift_left.name, " ", _lift_right.name)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_lift_left, "position:x", _lift_left.position.x - 0.54, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_lift_right, "position:x", _lift_right.position.x + 0.54, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Audio.play_sfx("door_creak", -10.0)


func close_elevator() -> void:
	if not _elevator_open or _lift_left == null or _lift_right == null:
		return
	_elevator_open = false
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_lift_left, "position:x", _lift_left.position.x + 0.54, 1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_lift_right, "position:x", _lift_right.position.x - 0.54, 1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	if _lift_blocker_shape != null and is_instance_valid(_lift_blocker_shape):
		_lift_blocker_shape.set_deferred("disabled", false)


## A porta do elevador SOME de verdade (regra "A porta atrás de você não está
## mais lá"): com o jogador já longe e sem olhar para ela, o elevador inteiro
## (portas, cabine, luzes, painel) é escondido e o vão vira parede de concreto.
## Sem som, sem efeito — como se nunca tivesse existido.
func seal_elevator() -> void:
	if _elevator_sealed:
		return
	_elevator_sealed = true
	var ev := find_child("Elevator", true, false) as Node3D
	if _lift_blocker_shape != null and is_instance_valid(_lift_blocker_shape):
		_lift_blocker_shape.set_deferred("disabled", true)
	if ev != null:
		ev.visible = false
		for col in ev.find_children("*", "CollisionObject3D", true, false):
			(col as CollisionObject3D).collision_layer = 0
			(col as CollisionObject3D).collision_mask = 0
		ev.name = "ElevatorSealed"
		ev.queue_free()
	# placa, luz e interatos também saem: o vão não pode guardar rastro do
	# elevador (nem um prompt "APERTAR O PAINEL" numa parede).
	for n in _elevator_extra_nodes:
		if n != null and is_instance_valid(n):
			if str((n as Node).name).begins_with("hit_"):
				(n as Node).name = str((n as Node).name) + "Sealed"
			(n as Node).queue_free()
	_elevator_extra_nodes = []
	if _elev_at != Vector3.ZERO:
		# nó próprio: some inteiro (malha + colisão) quando o elevador volta
		var seal := Node3D.new()
		seal.name = "ElevatorSeal"
		seal.position = _elev_at
		add_child(seal)
		box(Vector3(3.15, 3.6, 0.22), Vector3(0, 1.8, 0), _mat_concrete, true, seal)
		box(Vector3(3.15, 0.16, 0.28), Vector3(0, 0.08, 0), _mat_dark_metal, false, seal)
		_elevator_seal_nodes = [seal]
	_off_area("elevator")
	_off_area("elevator_pad")
	_off_area("elevator_panel")


## O elevador sumiu atrás do jogador?
func is_elevator_sealed() -> bool:
	return _elevator_sealed


## Caminho de volta (regra do a11_elevador): se o elevador sumiu e a missão
## ativa deixou de ser deste andar (mudou de andar ou foi cumprida), ele volta
## ao mesmo lugar — sem som e sem efeito, como sumiu. Remove a parede que
## cobria o vão e remonta o elevador inteiro (portas, cabine, luz, placa e
## interatos), para o jogador nunca ficar sem a saída do andar.
func unseal_elevator() -> void:
	if not _elevator_sealed:
		return
	_elevator_sealed = false
	for n in _elevator_seal_nodes:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_elevator_seal_nodes = []
	_lift_left = null
	_lift_right = null
	_lift_blocker_shape = null
	_elevator_open = false
	_elevator(_elev_at, _elev_yaw)


func _metal_cabinet(x: float, z: float, yaw := 0.0, label := "ARMÁRIO") -> void:
	# a15: armário de aço de escritório (office_cabinet.gd: duas portas de
	# dobradiça que abrem de verdade ao destrancar, prateleiras e caixas/
	# fichários visíveis), no lugar da cristaleira `vintage_cabinet` do Poly
	# Haven — que não era um armário. O interato `cabinet` (hit_cabinet) e a
	# plaqueta do rótulo continuam nos mesmos lugares; a fechadura agora é
	# filha de DoorHingeR e gira com a porta.
	var cab_script: Script = load("res://scripts/asfitas/office_cabinet.gd")
	var root: Node3D = cab_script.new()
	root.name = "OfficeCabinet"
	root.position = Vector3(x, 0, z)
	root.rotation.y = yaw
	add_child(root)
	root.call("build")
	_plaque(label, Vector3(0, 1.838, 0.269), Vector2(0.54, 0.15), 0.0, ArchiveTokens.AMBER, &"label_holder", root)
	# R4: fechadura física com socket de chave (armario_key) na porta do armário;
	# hit_cabinet mantido para o QA/legado. Sem a chave o prompt é "examinar";
	# com ela, "armário do Dr. Linus · E encaixar" → consome a chave, abre.
	var ck_script: Script = load("res://scripts/interact/socket.gd")
	var ck: Variant = ck_script.new()
	ck.name = "CabinetLock"
	ck.set("interact_id", "cabinet")
	ck.set("state_key", "escritorio/cabinet_lock")
	ck.set("display_name", "armário do Dr. Linus")
	ck.set("verb", "examinar")
	ck.set("requires_item", "armario_key")
	# placa de fechadura menor que a padrão (0,16): 12,5 × 13,75 × 4 cm na porta
	ck.set("slot_size", Vector3(0.10, 0.11, 0.04))
	var ck_pos := Vector3(0.185, 0.88, 0.282)
	var door_r := root.find_child("DoorHingeR", true, false) as Node3D
	if door_r != null:
		door_r.add_child(ck)
		if root.has_method("lock_mount"):
			ck_pos = root.call("lock_mount")
	else:
		root.add_child(ck)
	ck.set("position", ck_pos)
	var ck_area: Area3D = ck.call("add_hit_area", Vector3(0.38, 0.42, 0.32), Vector3.ZERO)
	ck_area.name = "hit_cabinet"
	ck.connect("filled", func(_id: String) -> void: main.open_cabinet_unlocked())


## a15: abre as portas do armário do Escritório. Chamado por
## `main.open_cabinet_unlocked()` — o móvel novo (office_cabinet.gd) anima as
## duas portas; quem já está aberto (flag cabinet_open) nem chega aqui.
func open_cabinet_doors() -> void:
	var cab := find_child("OfficeCabinet", true, false)
	if cab != null and cab.has_method("open_doors"):
		cab.call("open_doors")

func _papers_on_floor(x: float, z: float, count := 3) -> void:
	for i in range(count):
		var ox := randf_range(-0.45, 0.45)
		var oz := randf_range(-0.35, 0.35)
		floor_paper(x + ox, z + oz, randf_range(-PI, PI))


## C5/CS12 — as luzes piscam quando o jogador encara o Drifter dobrando roupa.
func flicker_lav_lamps() -> void:
	for i in range(_lav_lamps.size()):
		var l: OmniLight3D = _lav_lamps[i] as OmniLight3D
		if l == null or not is_instance_valid(l):
			continue
		var base := 1.9 if i == 0 else 1.0
		var tw := create_tween()
		tw.tween_property(l, "light_energy", 0.12, 0.06)
		tw.tween_property(l, "light_energy", base * 0.35, 0.09)
		tw.tween_property(l, "light_energy", base, 0.30)


func _process(delta: float) -> void:
	_tick += delta
	for i in range(_flickers.size()):
		if i >= _flicker_base.size():
			continue
		var base := _flicker_base[i]
		var n := sin(_tick * 13.0 + i * 7.0) * 0.5 + sin(_tick * 2.3 + i) * 0.5
		_flickers[i].light_energy = maxf(0.05, base * (0.68 + 0.32 * (0.5 + 0.5 * n)))
	_lav_fold_tick += delta
	if _lav_fold != null and is_instance_valid(_lav_fold):
		if not _lav_fold_done:
			var s := sin(_lav_fold_tick * 1.25)
			if _lav_fold_arm_l != null and is_instance_valid(_lav_fold_arm_l):
				_lav_fold_arm_l.rotation.x = -0.22 + s * 0.17
			if _lav_fold_arm_r != null and is_instance_valid(_lav_fold_arm_r):
				_lav_fold_arm_r.rotation.x = -0.22 - s * 0.17
			if _lav_fold_cloth != null and is_instance_valid(_lav_fold_cloth):
				_lav_fold_cloth.position.y = 1.02 + absf(s) * 0.03
				_lav_fold_cloth.rotation.x = s * 0.05
		if main != null and main.current_location == "lavanderia" and not _lav_fold_done and not bool(Game.get_flag("drifter_fold_seen", false)):
			var cam := get_viewport().get_camera_3d()
			if cam != null:
				var eye := cam.global_position
				var to := (_lav_fold.global_position + Vector3(0.0, 1.35, 0.0)) - eye
				var dist := to.length()
				if dist > 0.4 and dist < 10.0 and (-cam.global_transform.basis.z).dot(to.normalized()) > 0.965:
					_lav_fold_stare += delta
					if _lav_fold_stare >= 2.4:
						_lav_fold_done = true
						flicker_lav_lamps()
						if _lav_fold_head != null and is_instance_valid(_lav_fold_head):
							var tw := create_tween()
							tw.tween_property(_lav_fold_head, "rotation:y", 0.85, 0.55)
						if main.has_method("drifter_fold_look"):
							main.drifter_fold_look()
				else:
					_lav_fold_stare = maxf(0.0, _lav_fold_stare - delta * 0.7)
	if _poco_chaser != null and is_instance_valid(_poco_chaser) and _poco_chase_active:
		_poco_chase_t += delta
		var pace := clampf(_poco_chase_t / 60.0, 0.0, 1.0)
		_poco_chaser.position.z = lerpf(3.85, 1.55, pace)
		_poco_chaser.position.y = absf(sin(_poco_chase_t * 5.2)) * 0.035
		if pace >= 1.0 and not _poco_chase_warned and not bool(Game.get_flag("poco_carga_done", false)):
			_poco_chase_warned = true
			if main.has_method("poco_chase_close"):
				main.poco_chase_close()
	if _cs13_knob != null and is_instance_valid(_cs13_knob):
		if not _cs13_knob_stopped:
			_cs13_knob.rotation.z += delta * 2.1
			if main != null and main.player != null and is_instance_valid(main.player) and main.current_location == "corredor_calha":
				if main.player.global_position.distance_to(_cs13_door_pos) < 2.45:
					_cs13_knob_stopped = true
					if main.has_method("cs13_knob_stop"):
						main.cs13_knob_stop()


# ---------------------------------------------------------------- locais

## Quadro de papel/foto pregado na parede (textura própria, dois lados).
func _wall_paper(tex_path: String, pos: Vector3, size: Vector2, yaw := 0.0, roll := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = size
	mi.mesh = qm
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(tex_path):
		m.albedo_texture = load(tex_path)
		m.albedo_color = Color(0.96, 0.94, 0.88)
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.position = pos
	mi.rotation = Vector3(0.0, yaw, roll)
	add_child(mi)
	return mi


## Material dos documentos novos: papel de documento (ou cor de papel).
func _doc_paper_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/paper_document.png"):
		m.albedo_texture = load("res://assets/textures/paper_document.png")
	m.albedo_color = Color(0.64, 0.60, 0.50)
	m.roughness = 0.96
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Material da folha que mostra o PRÓPRIO documento na parede: a mesma imagem de
## design que o zoom abre ao interagir (AsFitasDocs.texture_for), fosca e não
## emissiva (reage à luz do labirinto), com mipmaps e filtro anisotrópico
## para continuar legível de perto (~1 m) sem cintilar de longe.
func _doc_design_mat(tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = Color(1.0, 0.98, 0.94)
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


## Textura, com mipmaps, do design de um documento pelo TÍTULO (AsFitasDocs.DESIGNS):
## a mesma imagem que o zoom abre. Usada onde a folha não passa por doc_wall/doc_flat
## (o bilhete da Glados). Cache por caminho; se a imagem não vier (headless), cai na
## textura original do PNG.
static var _title_tex_cache: Dictionary = {}

func _design_tex_for_title(title: String) -> Texture2D:
	var path := AsFitasDocs.design_for_title(title)
	if path == "" or not ResourceLoader.exists(path):
		return null
	if _title_tex_cache.has(path):
		return _title_tex_cache[path]
	var src: Texture2D = load(path)
	if src == null:
		return null
	var out: Texture2D = src
	var img: Image = src.get_image()
	if img != null and not img.is_empty():
		if img.is_compressed():
			img.decompress()
		if not img.has_mipmaps():
			img.generate_mipmaps()
		out = ImageTexture.create_from_image(img)
	_title_tex_cache[path] = out
	return out


## Folha deitada sobre uma superfície + interato que abre o documento `id`
## (texto em AsFitasDocs.DOCS; ver docs/TEXTOS-PAPEIS-E-DOCUMENTOS-NOVOS.md).
func doc_flat(id: String, pos: Vector3, yaw: float, area_pos: Vector3, area_size: Vector3, prompt: String, enabled := true, size := Vector2(0.24, 0.32)) -> MeshInstance3D:
	if Game.has_item("doc_" + id):
		return null
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size
	mi.mesh = pm
	mi.material_override = _doc_paper_mat()
	mi.position = pos
	mi.rotation.y = yaw
	add_child(mi)
	_doc_nodes[id] = mi
	interact("doc_" + id, area_pos, area_size, prompt, func() -> void: main.read_doc(id), enabled)
	return mi


## Papel recolhido: some da mesa/parede e o interato desliga (vai pro inventário).
func take_doc(id: String) -> void:
	var n: Variant = _doc_nodes.get(id, null)
	if n != null and is_instance_valid(n):
		(n as Node3D).queue_free()
	_doc_nodes.erase(id)
	_off_area("doc_" + id)


func _off_area(id: String) -> void:
	var a := find_child("hit_" + id, true, false) as Area3D
	if a == null or not a.has_meta("interaction"):
		return
	var d: Dictionary = a.get_meta("interaction")
	d["enabled"] = false
	d["prompt"] = ""
	a.set_meta("interaction", d)


## Folha em pé numa parede: `pos` é o centro da folha e o yaw põe a normal
## virada para dentro da sala (0 = +z, PI = -z, PI/2 = +x, -PI/2 = -x).
## Se o documento tem design (AsFitasDocs.texture_for), a folha na parede é a
## MESMA imagem que o zoom abre ao interagir (fonte única), na proporção do
## design: `size.y` é a altura e a largura sai do aspecto da imagem. Sem
## design, cai no papel genérico de antes.
func doc_wall(id: String, pos: Vector3, yaw: float, area_pos: Vector3, area_size: Vector3, prompt: String, enabled := true, size := Vector2(0.30, 0.40)) -> MeshInstance3D:
	if Game.has_item("doc_" + id):
		return null
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	var tex := AsFitasDocs.texture_for(id)
	if tex != null:
		qm.size = Vector2(size.y * float(tex.get_width()) / float(tex.get_height()), size.y)
		mi.material_override = _doc_design_mat(tex)
	else:
		qm.size = size
		mi.material_override = _doc_paper_mat()
	mi.mesh = qm
	mi.position = pos
	mi.rotation.y = yaw
	add_child(mi)
	_doc_nodes[id] = mi
	interact("doc_" + id, area_pos, area_size, prompt, func() -> void: main.read_doc(id), enabled)
	return mi


## Suporte/placa escura atrás de uma folha de parede (para ler como quadro).
func doc_board(pos: Vector3, yaw: float, size: Vector2) -> void:
	var b := box(Vector3(size.x, size.y, 0.016), pos, _mat_dark_metal, false)
	b.rotation.y = yaw


func _build_corridor() -> void:
	title = "CORREDOR DE PEDRA"
	objective = "PROCURAR UMA SAÍDA"
	var w := 4.4
	var d := 24.0
	var h := 3.2
	# centro da porta da manutenção na parede leste: no trecho livre entre os
	# blocos de pedra salientes (z=-6,625 e z=-5,425) e longe da pilastra de z=-5,2.
	var maint_z := -6.025

	room_size = Vector3(w, h, d)
	room_center = Vector3.ZERO
	box(Vector3(w, 0.24, d), Vector3(0, -0.12, 0), _mat_stone_floor)
	box(Vector3(w, 0.20, d), Vector3(0, h + 0.10, 0), _mat_stone)
	box(Vector3(0.24, h, d), Vector3(-w * 0.5, h * 0.5, 0), _mat_stone)
	# (a parede leste é montada com o vão real da porta de manutenção, no bloco dela)
	box(Vector3(w, h, 0.24), Vector3(0, h * 0.5, d * 0.5), _mat_stone)
	# parede do fundo com vão real para o elevador
	var lift_w := 2.50
	var lift_h := 2.62
	var lift_side := (w - lift_w) * 0.5
	box(Vector3(lift_side, h, 0.24), Vector3(-(lift_w * 0.5 + lift_side * 0.5), h * 0.5, -d * 0.5), _mat_stone)
	box(Vector3(lift_side, h, 0.24), Vector3(lift_w * 0.5 + lift_side * 0.5, h * 0.5, -d * 0.5), _mat_stone)
	box(Vector3(lift_w, h - lift_h, 0.24), Vector3(0, lift_h + (h - lift_h) * 0.5, -d * 0.5), _mat_stone)
	# Reforço de colisão independente do visual: o vão do asset (2,58 m)
	# é ligeiramente maior que o da parede. Sem estes batentes o jogador
	# atravessa a parede ao lado da moldura.
	_collision_box(Vector3(0.12, h, 0.26), Vector3(-(lift_w * 0.5 + 0.06), h * 0.5, -d * 0.5))
	_collision_box(Vector3(0.12, h, 0.26), Vector3(lift_w * 0.5 + 0.06, h * 0.5, -d * 0.5))
	_collision_box(Vector3(lift_w + 0.24, 0.14, 0.26), Vector3(0, lift_h + 0.07, -d * 0.5))
	# blocos de pedra salientes: dão escala e irregularidade sem asset solto
	for side in [-1, 1]:
		for i in range(9):
			var z := -d * 0.5 + 2.0 + i * 2.65
			var y := 0.55 + (i % 3) * 0.42
			box(Vector3(0.07, 0.24, 1.45), Vector3(side * (w * 0.5 - 0.15), y, z), _mat_stone, false)
	# estrutura: pilastras, vigas de teto e juntas de concretagem
	for z in [-9.0, -5.2, -1.0, 3.0, 7.0]:
		for side in [-1, 1]:
			box(Vector3(0.16, h, 0.30), Vector3(side * (w * 0.5 - 0.16), h * 0.5, z), _mat_concrete)
		box(Vector3(w, 0.22, 0.28), Vector3(0, h - 0.11, z), _mat_concrete)
	for side in [-1, 1]:
		for y in [0.92, 2.18]:
			var cx: float = side * (w * 0.5 - 0.135)
			if side == 1 and y < 1.5:
				# a parede leste tem o vão da porta da manutenção: o conduíte para nas
				# bordas do quadro em vez de cruzar a folha recuada.
				var cl := (maint_z - 0.535) - (-d * 0.5 + 0.2)
				var cr := (d * 0.5 - 0.2) - (maint_z + 0.535)
				box(Vector3(0.018, 0.022, cl), Vector3(cx, y, -d * 0.5 + 0.2 + cl * 0.5), _mat_dark_metal, false)
				box(Vector3(0.018, 0.022, cr), Vector3(cx, y, maint_z + 0.535 + cr * 0.5), _mat_dark_metal, false)
			else:
				box(Vector3(0.018, 0.022, d - 0.4), Vector3(cx, y, 0), _mat_dark_metal, false)
	# tubulação aparente no teto, com abraçadeiras
	for side in [-1, 1]:
		var pipe := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.055
		cyl.bottom_radius = 0.055
		cyl.height = d - 1.2
		cyl.radial_segments = 10
		pipe.mesh = cyl
		pipe.material_override = _mat_dark_metal
		pipe.rotation.x = PI / 2.0
		pipe.position = Vector3(side * 1.62, h - 0.34, 0)
		add_child(pipe)
		for z in [-8.5, -3.0, 2.5, 8.0]:
			box(Vector3(0.16, 0.08, 0.10), Vector3(side * 1.62, h - 0.34, z), _mat_metal, false)
	# ralos de piso
	for z in [-4.0, 5.0]:
		box(Vector3(0.34, 0.014, 0.52), Vector3(0.92, 0.018, z), _mat_dark_metal, false)
		for i in range(5):
			box(Vector3(0.28, 0.008, 0.016), Vector3(0.92, 0.028, z - 0.20 + i * 0.10), _mat_metal, false)
	# chão molhado: poças finas, sem colisão
	for i in range(7):
		var z := -9.0 + i * 2.8
		var p := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(randf_range(0.45, 1.2), randf_range(0.3, 0.8))
		p.mesh = pm
		p.position = Vector3(randf_range(-1.4, 1.4), 0.012, z)
		var wm := StandardMaterial3D.new()
		wm.albedo_color = Color(0.08, 0.11, 0.11, 0.55)
		wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wm.roughness = 0.08
		wm.metallic = 0.2
		p.material_override = wm
		add_child(p)
	# lâmpada industrial pendurada no fim (F1: GLB mrf_an_swinging_lamp, 2,97 m de altura
	# nativa, topo no teto h=3,2). O balanço antigo (tween no holder, pivô no chão do cone,
	# ±2° em 3,6 s) varria o corredor junto com o feixe fx_*; agora só o corpo oscila
	# ≤ 0,45° com pivô no teto e o feixe fica fixo — ver scripts/asfitas/corridor_lamp.gd.
	var lamp_v := AssetLibrary.place(self, "mrf_an_swinging_lamp", Vector3(0, h - 2.97, -7.8), 0.0, {"collide": false})
	if lamp_v != null:
		lamp_v.name = "corredor_swinging_lamp"
	var lamp_l := _lamp(Vector3(0, h - 1.05, -7.8), Color(1.0, 0.66, 0.34), 2.4, 12.0, true)
	lamp_l.name = "corredor_lamp_light"
	if lamp_v != null:
		CorridorLamp.setup(self, lamp_v, lamp_l)
	# luz de porta: separa o elevador da parede sem virar lanterna
	_lamp(Vector3(0, 2.2, -10.8), Color(0.62, 0.70, 0.56), 0.38, 3.0, false)
	# duas práticas no meio do corredor: escuridão legível, não breu absoluto
	for z in [-4.2, 0.8, 3.8, 7.0]:
		box(Vector3(0.42, 0.06, 0.28), Vector3(0, h - 0.10, z), _mat_dark_metal, false)
		_fixture(Vector3(0, h - 0.14, z), Vector3(0.30, 0.04, 0.19), Color(0.94, 0.82, 0.58), null, 1.35)
		_lamp(Vector3(0, h - 0.22, z), Color(0.94, 0.78, 0.54), 0.78, 5.2, false)
	# praticáveis de apoio: frio, escasso
	_lamp(Vector3(0, 2.0, 5.8), Color(0.35, 0.45, 0.55), 0.55, 7.0, false)
	spawn_position = Vector3(0, 0.05, 10.6)
	spawn_yaw = 0.0
	# tutorial de teclas: cartaz "OPERAÇÃO DA CÂMERA" na parede esquerda, ao lado
	# do ponto de partida. As letras das teclas são Label3D lidas do InputMap
	# (tutorial_poster.gd / tutorial_keys.gd); o papel vem de
	# tools/gen_tutorial_poster.py.
	TutorialPoster.build(self, Vector3(-2.040, 1.82, 8.2), PI / 2.0)
	# elevador de aço no fim: asset real (Vinish, CC BY 4.0), com portas
	# deslizantes, botão de chamada e soleira. O vão na parede é real.
	_elevator(Vector3(0, 0, -d * 0.5), 0.0)
	# mapa na parede ao lado, com acrílico sujo. Depois de retirado, não
	# ressuscita ao recarregar o corredor.
	if not Game.has_item("mapa"):
		_map_board(Vector3(-1.99, 1.82, -7.0), PI / 2.0)
		var sign_before := get_child_count()
		_sign("MAPA DO LABIRINTO", Vector3(-1.975, 2.62, -7.0), Vector2(1.20, 0.20), PI / 2.0, ArchiveTokens.AMBER, &"corridor")
		for i in range(sign_before, get_child_count()):
			_map_board_nodes.append(get_child(i))
	# caixas encostadas e papéis rasgados: nada de props de escritório no corredor
	# As caixas têm colisão e ficam fora do eixo; a passagem central continua
	# com mais de 1,6 m mesmo quando o asset é escalado no limite superior.
	# entre as pilastras (z = -9, -5,2, -1, 3, 7) e fora dos ralos (z = -4 e 5)
	for p in [Vector3(1.52, 0.0, 6.0), Vector3(-1.52, 0.0, 1.0), Vector3(1.50, 0.0, -2.2)]:
		var crate := prop("wooden_crate", p.x, p.z, randf_range(-0.3, 0.3), randf_range(0.45, 0.65), 0.0, true)
		_keep_inside_x(crate, -w * 0.5 + 0.14, w * 0.5 - 0.14)
	_papers_on_floor(-0.7, 6.2, 2)
	_papers_on_floor(0.8, -2.0, 2)
	# fios no teto
	for i in range(3):
		box(Vector3(0.025, 0.025, 9.0), Vector3(-0.9 + i * 0.9, h - 0.18, -2.0), _mat_dark_metal, false)

	# porta de manutenção: chapa metálica EMBUTIDA num vão real da parede leste.
	# Antes o GLB `steel_door` ficava inteiro à frente da parede (a folha entrava
	# 28,5 cm no corredor). Agora a parede é cortada do tamanho do quadro e o
	# steel_door mora dentro dela: quadro em x=2,087..2,315 (parede 2,08..2,32),
	# face da folha em x=2,114 (3,4 cm para dentro do plano da parede) e só a
	# lingueta da fechadura passa 3,5 cm do plano. O vão (1,00×2,10) fica no
	# trecho livre entre os blocos salientes (z=-6,625 e z=-5,425).
	# F1: a chapa, os painéis, o batente, o piso e a maçaneta procedurais viraram
	# a folha GLB `steel_door` (1,116×2,26×0,289 → altura 2,12, largura ~1,05),
	# girada -PI/2 para encarar o corredor; a colisão do vão fica na face.
	var maint_x := w * 0.5 - 0.02   # holder: folha 2,114; quadro 2,0866..2,3153
	var maint_ow := 1.00            # vão: a borda de corte (z ±0,50) cai dentro das barras do quadro (0,456..0,524)
	var maint_oh := 2.10            # vão: o corte de cima (y=2,10) cai dentro da travessa do quadro (2,067..2,12)
	# parede leste em volta do vão: dois panos + lintel. As faces de corte ficam
	# enterradas nas barras do quadro: sem fresta para o vazio e sem z-fighting.
	var maint_seg_a := (maint_z - maint_ow * 0.5) + d * 0.5
	var maint_seg_b := d * 0.5 - (maint_z + maint_ow * 0.5)
	box(Vector3(0.24, h, maint_seg_a), Vector3(w * 0.5, h * 0.5, -d * 0.5 + maint_seg_a * 0.5), _mat_stone)
	box(Vector3(0.24, h, maint_seg_b), Vector3(w * 0.5, h * 0.5, d * 0.5 - maint_seg_b * 0.5), _mat_stone)
	box(Vector3(0.24, h - maint_oh, maint_ow), Vector3(w * 0.5, maint_oh + (h - maint_oh) * 0.5, maint_z), _mat_stone)
	# colisão do vão na própria face da parede (x=2,08..2,14): o jogador para em
	# x≈1,76, onde parava na parede; o mapa segue com a linha da parede inteira.
	_collision_box(Vector3(0.06, maint_oh, maint_ow), Vector3(w * 0.5 - 0.09, maint_oh * 0.5, maint_z))
	_plan_walls.append([w * 0.5, maint_z, 0.24, maint_ow])
	# Sem `_collision_box` próprio para o prop: o QA `props` acusaria a folha
	# "atravessando parede" (o prop colidiria com a caixa do próprio vão).
	_door_leaf("steel", Vector3(maint_x, 0, maint_z), -PI / 2.0, 2.12)
	var maint_cb := func() -> void:
		main.notify("A porta parece soldada por dentro.")
		Audio.play_sfx("door_locked", -10.0)
	# área de interação colada à folha: frente em x=2,02 (2,5 cm à frente da
	# lingueta), 0,16 m de fundura (x 2,02..2,18) — não envolve a câmera do
	# jogador (x≤1,77) nem avança no corredor; cobre o quadro (1,08 m) inteiro.
	interact("maintenance_door", Vector3(maint_x - 0.08, 1.07, maint_z), Vector3(1.08, 2.14, 0.16), "PORTA DA MANUTENÇÃO — TRANCADA", maint_cb, true, -PI / 2.0)
	_sign("MANUTENÇÃO", Vector3(w * 0.5 - 0.145, 2.40, maint_z), Vector2(0.92, 0.16), -PI / 2.0, ArchiveTokens.AMBER, &"corridor")
	# pequena luz de serviço acima da porta: revela soleira e puxador sem
	# transformar a parede lateral em foco do corredor.
	_fixture(Vector3(w * 0.5 - 0.18, 2.55, maint_z), Vector3(0.16, 0.05, 0.28), Color(0.90, 0.74, 0.46), null, 0.12)
	_lamp(Vector3(w * 0.5 - 0.28, 2.48, maint_z), Color(0.86, 0.68, 0.42), 0.20, 3.6, false)
	# luz rasante na chapa da manutenção; a placa fica fora do cone quente.
	var maint_face := OmniLight3D.new()
	maint_face.position = Vector3(maint_x - 1.05, 1.45, maint_z)
	maint_face.light_color = Color(0.86, 0.70, 0.44)
	maint_face.light_energy = 0.95
	maint_face.omni_range = 2.1
	maint_face.omni_attenuation = 1.65
	maint_face.shadow_enabled = false
	add_child(maint_face)

	# extintor de incêndio (F1: GLB `pb_fire_extinguisher` 0,14×0,615×0,14, de pé
	# junto à parede direita — x 1,93–2,07 contra a face 2,08 —, longe do corrimão e
	# do mapa; a placa fica acima na parede).
	var ext_x := w * 0.5 - 0.20
	var ext_z := 4.3
	AssetLibrary.place(self, "pb_fire_extinguisher", Vector3(ext_x, 0, ext_z), 0.0, {"collide": true})
	_sign("EXTINTOR", Vector3(w * 0.5 - 0.145, 1.55, ext_z), Vector2(0.78, 0.16), -PI / 2.0, Color(1.0, 0.58, 0.46), &"corridor")

	# corrimão contínuo na parede esquerda; o mapa foi elevado para não cruzar.
	var rail := MeshInstance3D.new()
	var rail_mesh := CylinderMesh.new()
	rail_mesh.top_radius = 0.035
	rail_mesh.bottom_radius = 0.035
	rail_mesh.height = d - 1.2
	rail_mesh.radial_segments = 10
	rail.mesh = rail_mesh
	rail.material_override = _mat_dark_metal
	rail.rotation.x = PI / 2.0
	rail.position = Vector3(-w * 0.5 + 0.27, 0.96, 0)
	add_child(rail)
	for z in [-9.5, -6.5, -3.5, -0.5, 2.5, 5.5, 8.5]:
		box(Vector3(0.16, 0.04, 0.04), Vector3(-w * 0.5 + 0.20, 0.96, z), _mat_dark_metal, false)

	# eletroduto na parede direita, oposto ao corrimão
	box(Vector3(0.035, 0.035, d - 1.2), Vector3(w * 0.5 - 0.20, 2.65, 0), _mat_dark_metal, false)

	# banco perto do elevador (F1: GLB `ash_bench`, 1,80×0,87×0,63 nativo;
	# escala por largura 1,2 m (0,67×) → 0,58 de altura, encostado na parede
	# oeste; colisão do próprio asset). A "perna a menos" era detalhe inventado.
	var bench_x := -1.45
	var bench_z := -9.1
	AssetLibrary.place(self, "ash_bench", Vector3(bench_x, 0, bench_z), 0.05, {"fit": "width", "size": 1.2, "collide": true})
	_papers_on_floor(-0.95, -8.65, 2)


func _maze_cell_for_door(side: String, pos: Vector2, x0: float, z0: float, cell: float, cols: int, rows: int) -> Array:
	# Converte o ponto do slot na célula de corredor adjacente e no bit da
	# parede que a porta ocupa. Convenção do layout: 1=N, 2=E, 4=S, 8=W.
	var col := 0
	var row := 0
	var bit := 0
	match side:
		"W":
			col = 0
			row = int(floor((pos.y - z0) / cell))
			bit = 8
		"E":
			col = cols - 1
			row = int(floor((pos.y - z0) / cell))
			bit = 2
		"S":
			col = int(floor((pos.x - x0) / cell))
			row = rows - 1
			bit = 4
		"N":
			col = int(floor((pos.x - x0) / cell))
			row = 0
			bit = 1
		_:
			return []
	if col < 0 or col >= cols or row < 0 or row >= rows:
		return []
	return [col, row, bit]


func _build_maze() -> void:
	title = "LABIRINTO"
	objective = "VÁ PARA O ESCRITÓRIO"
	var layout := _load_maze_layout()
	if layout.is_empty():
		push_error("[ASFITAS] data/labyrinth_layout.json ausente ou inválido")
		return
	var grid: Dictionary = layout["grid"]
	var origin: Array = grid["origin"]
	var cell := float(grid["cell"])
	var cols := int(grid["cols"])
	var rows := int(grid["rows"])
	var x0 := float(origin[0])
	var z0 := float(origin[1])
	var w := cols * cell
	var d := rows * cell
	var h := 3.3
	var cx := x0 + w * 0.5
	var cz := z0 + d * 0.5
	room_size = Vector3(w, h, d)
	room_center = Vector3(cx, 0.0, cz)
	# Andar do labirinto: -2 = B2 (layout fixo do JSON); 1..10 = labirinto
	# procedural daquele andar (MazeGen), com UMA porta para a sala do andar.
	var maze_floor := int(Game.run.get("maze_floor", -2))
	var generated := maze_floor != -2
	var gen_ecol := int(cols / 2)   # coluna do elevador = centro da borda sul (35x26: 17)
	var gen_dcol := -1
	var gen_spawn_yaw := PI / 2.0
	var gen_seed := int(Game.run.get("seed", 1)) * 131 + maze_floor * 17
	var gen_rng := RandomNumberGenerator.new()
	gen_rng.seed = gen_seed
	# Piso/teto únicos do hub radial. As paredes vêm da grade do layout (35x26).
	box(Vector3(w, 0.22, d), Vector3(cx, -0.11, cz), _mat_concrete_floor)
	if not (main != null and bool(main.get("_topdown"))):
		box(Vector3(w, 0.20, d), Vector3(cx, h + 0.10, cz), _mat_concrete)
	var walls: Array
	if generated:
		walls = MazeGenScript.generate(cols, rows, gen_seed).get("walls", [])
		# entrada (elevador) no centro da borda sul, como no B2; a porta da
		# sala fica no topo (norte), em coluna sorteada pelo seed do andar
		gen_dcol = 2 + int(gen_rng.randi() % maxi(1, cols - 4))
		walls[rows - 1][gen_ecol] = int(walls[rows - 1][gen_ecol]) & ~4
		walls[0][gen_dcol] = int(walls[0][gen_dcol]) & ~1
		# renascimento na entrada: olha para o primeiro corredor aberto da célula
		var eb := int(walls[rows - 1][gen_ecol])
		if (eb & 1) == 0:
			gen_spawn_yaw = 0.0
		elif (eb & 8) == 0:
			gen_spawn_yaw = PI / 2.0
		elif (eb & 2) == 0:
			gen_spawn_yaw = -PI / 2.0
		# planta do labirinto do andar para o mapa multilayer (camada N)
		var plan_w: Array = []
		for pr in rows:
			for pc in cols:
				var pb := int(walls[pr][pc])
				var px0 := x0 + pc * cell
				var pz0 := z0 + pr * cell
				if (pb & 1) != 0:
					plan_w.append([px0 + cell * 0.5, pz0, cell, 0.14])
				if (pb & 8) != 0:
					plan_w.append([px0, pz0 + cell * 0.5, 0.14, cell])
				if pr == rows - 1 and (pb & 4) != 0:
					plan_w.append([px0 + cell * 0.5, pz0 + cell, cell, 0.14])
				if pc == cols - 1 and (pb & 2) != 0:
					plan_w.append([px0 + cell, pz0 + cell * 0.5, 0.14, cell])
		Game.room_plans["labirinto_%d" % maze_floor] = {
			"walls": plan_w,
			"elevator": [x0 + (gen_ecol + 0.5) * cell, z0 + d],
			"door": [x0 + (gen_dcol + 0.5) * cell, z0],
			"room": Game.location_for_floor(maze_floor),
		}
	else:
		walls = (layout["walls"] as Array).duplicate(true)
		# Portas móveis do Lote 2: sela todos os slots candidatos ANTES de
		# gerar as paredes (o B2 não tem porta de sala: só o elevador).
		for item in layout.get("rooms", []):
			if not item is Dictionary:
				continue
			var room_spec: Dictionary = item
			var room_id := str(room_spec.get("id", ""))
			if room_id == "" or Game.door_slots(room_id).is_empty():
				continue
			var room_side := str(room_spec.get("side", "S"))
			for slot in Game.door_slots(room_id):
				var seal := _maze_cell_for_door(room_side, slot, x0, z0, cell, cols, rows)
				if seal.size() == 3:
					walls[int(seal[1])][int(seal[0])] = int(walls[int(seal[1])][int(seal[0])]) | int(seal[2])
		# Salas só por elevador (cada sala é um andar): todos os slots ficam
		# selados — nada de vão aberto para sala no labirinto.
		pass
	for row in range(rows):
		for col in range(cols):
			var bits := int(walls[row][col])
			var x := x0 + col * cell
			var z := z0 + row * cell
			if bits & 1:
				box(Vector3(cell, h, 0.14), Vector3(x + cell * 0.5, h * 0.5, z), _mat_concrete, true)
			if bits & 8:
				box(Vector3(0.14, h, cell), Vector3(x, h * 0.5, z + cell * 0.5), _mat_concrete, true)
			if row == rows - 1 and bits & 4:
				box(Vector3(cell, h, 0.14), Vector3(x + cell * 0.5, h * 0.5, z + cell), _mat_concrete, true)
			if col == cols - 1 and bits & 2:
				box(Vector3(0.14, h, cell), Vector3(x + cell, h * 0.5, z + cell * 0.5), _mat_concrete, true)
	# Labirinto procedural do andar: elevador na entrada sul + porta da sala N.
	if generated:
		_elevator(Vector3(x0 + (gen_ecol + 0.5) * cell, 0.0, z0 + d), PI)
		var room_of_floor := Game.location_for_floor(maze_floor)
		if room_of_floor != "":
			var rlabel := str(Game.ROOM_NAMES.get(room_of_floor, room_of_floor.to_upper()))
			_door(room_of_floor, rlabel, "ENTRAR — " + rlabel, false, "",
				Vector3(x0 + (gen_dcol + 0.5) * cell, 0.0, z0), 0.0)
			_gen_room_id = room_of_floor
			_gen_door_entry = Vector3(x0 + (gen_dcol + 0.5) * cell, 0.05, z0 + 1.5)
			# C2 (Capítulo 1): a palavra PERDICAO está riscada na parede do
			# labirinto do andar 3 — o jogador a vê antes do cadeado de 8 discos
			# do Arquivo. Slab + Label3D billboard perto do elevador (célula da
			# entrada), com interato próprio; fica atrás/à esquerda do spawn.
			if maze_floor == 3:
				# Encostada na parede sul (ao lado do elevador), virada para norte:
				# o jogador vê ao se virar no spawn. Texto plano (sem billboard)
				# para não atravessar a laje; cabe inteiro na placa.
				var pw_x := x0 + (gen_ecol + 0.5) * cell - cell * 0.32
				var pw_z := z0 + (rows - 0.5) * cell - cell * 0.10
				box(Vector3(1.55, 1.05, 0.07), Vector3(pw_x, 0.70, pw_z), _mat_concrete, false)
				var pw_lbl := Label3D.new()
				pw_lbl.text = "AGALEON · PIEDADE\nPERDICAO"
				pw_lbl.font_size = 64
				pw_lbl.pixel_size = 0.0019
				pw_lbl.modulate = Color(0.72, 0.12, 0.08)
				pw_lbl.outline_modulate = Color(0.06, 0.015, 0.015, 0.9)
				pw_lbl.outline_size = 12
				pw_lbl.position = Vector3(pw_x, 0.98, pw_z + 0.045)
				add_child(pw_lbl)
				interact("perdicao_wall", Vector3(pw_x, 0.95, pw_z + 0.12), Vector3(1.40, 1.05, 0.36),
					"LER A PAREDE RISCADA", func() -> void: main.read_maze_perdicao())
			# C2 — os 3 fusíveis ficam no labirinto do andar 6, em células sorteadas
			# pela seed e salvas em Game.run.fuse_cells (F1 caixa parafusada, F2
			# cano escuro só com NV, F3 nicho da rota do Drifter). São a ÚNICA
			# fonte nova; armário/caixa 13/caixa de música não dão mais fusíveis.
			if maze_floor == 6:
				var fc_cells: Variant = Game.run.get("fuse_cells", [])
				var cells: Array = fc_cells if fc_cells is Array else []
				if cells.size() != 3:
					cells = []
					var used := {"%d,%d" % [rows - 1, gen_ecol]: true, "%d,%d" % [0, gen_dcol]: true}
					var guard := 0
					while cells.size() < 3 and guard < 200:
						guard += 1
						var fr := gen_rng.randi_range(3, maxi(3, rows - 4))
						var fc := gen_rng.randi_range(2, maxi(2, cols - 3))
						var key := "%d,%d" % [fr, fc]
						if used.has(key) or int(walls[fr][fc]) == 15:
							continue
						used[key] = true
						cells.append([fr, fc])
					Game.run["fuse_cells"] = cells
				_fuse_vis = {}
				var fuse_prompts := ["PEGAR O FUSÍVEL — CAIXA DE PASSAGEM", "PEGAR O FUSÍVEL NO CANO", "PEGAR O FUSÍVEL NO NICHO"]
				for fi in range(3):
					if fi >= cells.size():
						break
					var cell_def: Variant = cells[fi]
					if not (cell_def is Array) or (cell_def as Array).size() < 2:
						continue
					var fr2 := int((cell_def as Array)[0])
					var fc2 := int((cell_def as Array)[1])
					var fx := x0 + (fc2 + 0.5) * cell
					var fz := z0 + (fr2 + 0.5) * cell
					var fidx := fi + 1
					var vis := Node3D.new()
					vis.name = "FuseMazeVis%d" % fidx
					vis.position = Vector3(fx, 0.0, fz)
					add_child(vis)
					if fi == 0:
						box(Vector3(0.64, 0.44, 0.28), Vector3(0, 0.50, 0), _mat_concrete, false, vis)
						var fb_lbl := Label3D.new()
						fb_lbl.text = "F1\n4 PARAFUSOS"
						fb_lbl.font_size = 48
						fb_lbl.pixel_size = 0.0020
						fb_lbl.modulate = Color(0.80, 0.68, 0.38)
						fb_lbl.position = Vector3(0, 0.86, 0.15)
						vis.add_child(fb_lbl)
					elif fi == 1:
						var cyl := MeshInstance3D.new()
						var cmesh := CylinderMesh.new()
						cmesh.top_radius = 0.13
						cmesh.bottom_radius = 0.13
						cmesh.height = 1.30
						cyl.mesh = cmesh
						cyl.material_override = _mat_concrete
						cyl.rotation_degrees = Vector3(90, 0, 0)
						cyl.position = Vector3(0, 0.22, -0.20)
						vis.add_child(cyl)
					else:
						box(Vector3(0.72, 0.95, 0.20), Vector3(0, 0.55, -0.36), _mat_concrete, false, vis)
						var f3_lbl := Label3D.new()
						f3_lbl.text = "NICHO"
						f3_lbl.font_size = 48
						f3_lbl.pixel_size = 0.0019
						f3_lbl.modulate = Color(0.72, 0.62, 0.50)
						f3_lbl.position = Vector3(0, 1.16, -0.24)
						vis.add_child(f3_lbl)
					if bool(Game.get_flag("maze_fuse_%d_taken" % fidx, false)):
						vis.visible = false
					_fuse_vis[fidx] = vis
					interact("fuse_maze_%d" % fidx, Vector3(fx, 0.62, fz), Vector3(0.80, 0.90, 0.60),
						fuse_prompts[fi], func() -> void: main.take_maze_fuse(fidx), not bool(Game.get_flag("maze_fuse_%d_taken" % fidx, false)), 0.0)
		# C2/E1: no andar 6, enquanto o painel está morto (sem os 3 fusíveis), o
		# labirinto fica SEM LUZ — só uma emergência vermelha perto do elevador.
		_maze_dark = maze_floor == 6 and not bool(Game.get_flag("fuses_inserted", false))
		if _maze_dark:
			_lamp(Vector3(x0 + (gen_ecol + 0.5) * cell, 2.6, z0 + d - cell * 1.15),
				Color(0.55, 0.18, 0.10), 0.35, 4.5, false)
		else:
			# luzes acesas por célula (sem shadows) para o labirinto gerado não ser breu
			for lr in range(1, rows, 3):
				for lc in range(1, cols, 3):
					_lamp(Vector3(x0 + (lc + 0.5) * cell, 2.7, z0 + (lr + 0.5) * cell),
						Color(0.56, 0.62, 0.53), 0.5, 5.4, false)
		# F8: dressing determinístico por seed — caixinhas encostadas no canto de
		# células SEM SAÍDA (grau 1) em anéis internos (nunca na borda do
		# elevador/porta nem em corredor). São props legados via prop_raw, SEM
		# colisão: não alteram nav/walk/mazegrid. Nada de mrf_an_* (regra §6).
		for dr in range(1, rows - 1):
			for dc in range(1, cols - 1):
				var db := int(walls[dr][dc])
				var opens := 0
				if (db & 1) == 0:
					opens += 1
				if (db & 4) == 0:
					opens += 1
				if (db & 8) == 0:
					opens += 1
				if (db & 2) == 0:
					opens += 1
				if opens != 1:
					continue
				var dh := absi((dc * 73856093) ^ (dr * 19349663) ^ ((gen_seed + 17) * 83492791))
				if dh % 3 != 0:
					continue
				# canto formado por duas paredes fechadas (oposto à abertura)
				var sx := 1.0 if (db & 2) != 0 else -1.0
				if (db & 2) != 0 and (db & 8) != 0:
					sx = 1.0 if (dh & 2) != 0 else -1.0
				var sz := 1.0 if (db & 4) != 0 else -1.0
				if (db & 4) != 0 and (db & 1) != 0:
					sz = 1.0 if (dh & 4) != 0 else -1.0
				var px := x0 + (dc + 0.5) * cell + sx * (cell * 0.5 - 0.46)
				var pz := z0 + (dr + 0.5) * cell + sz * (cell * 0.5 - 0.46)
				var pyaw := float(dh % 31) * 0.2
				if dh % 2 == 0:
					prop_raw("cardboard_box_01", Vector3(px, 0.0, pz), pyaw, 0.34 + float(dh % 3) * 0.04)
				else:
					prop_raw("wooden_crate", Vector3(px, 0.0, pz), pyaw, 0.24 + float(dh % 2) * 0.04)
	# Portas de sala no ponto exato do JSON. O vão já foi aberto no bit da borda.
	# No labirinto gerado a entrada já foi montada acima (nada de 2º elevador).
	var door_defs: Array = []
	if not generated:
		door_defs = [layout["entry"]]
		door_defs.append_array(layout.get("rooms", []))
	for item in door_defs:
		if not item is Dictionary:
			continue
		var spec: Dictionary = item
		var target := str(spec.get("id", ""))
		var label := str(spec.get("name", target.to_upper()))
		var door_pos: Array = spec.get("door", [])
		if target == "" or door_pos.size() < 2:
			continue
		var side := str(spec.get("side", "S"))
		var at := Vector3(float(door_pos[0]), 0.0, float(door_pos[1]))
		if target != "entrada":
			var door_slot_pos := Game.door_slot(target)
			if door_slot_pos != Vector2.ZERO:
				at = Vector3(door_slot_pos.x, 0.0, door_slot_pos.y)
		var yaw := 0.0
		match side:
			"W":
				yaw = PI / 2.0
			"E":
				yaw = -PI / 2.0
			"N":
				yaw = 0.0
			_:
				yaw = PI
		if target == "entrada":
			_elevator(at, yaw)
			continue
		if target != "corredor":
			continue   # salas = andares: sem porta no labirinto
		var prompt := "VOLTAR AO CORREDOR" if target == "corredor" else "ENTRAR — " + label
		_door(target, label, prompt, false, "", at, yaw)
		# A face da porta leva luz rasante em _door; não repetir um omni
		# por cima do lintel (era o hotspot do letreiro).
	# O B2 tem o cenário/luzes do layout fixo; o labirinto procedural do
	# andar não usa props nem lâmpadas do JSON (ficariam dentro das paredes).
	if not generated:
		# Iluminação prática: quatro pontos no hub, alternando os lados.
		for i in range(6):
			var lx := x0 + (3.0 + i * float(cols - 7) / 5.0) * cell
			var lz := z0 + (2.5 + i * float(rows - 6) / 5.0) * cell
			_fixture(Vector3(lx, h - 0.06, lz), Vector3(1.8, 0.06, 0.22), Color(0.76, 0.86, 0.72), null, 0.80)
			_lamp(Vector3(lx, h - 0.16, lz), Color(0.62, 0.77, 0.66), 0.80, 7.0, true, i != 2)
		# Cenário de arquivo, sem loot e sem o mapa antigo.
		prop("wooden_chair", 23.0, 15.0, 1.2, 0.92, 0.0, true)
		prop("radio", 65.0, 15.0, -0.4, 0.32, 0.0, true)
		prop("cardboard_box_01", 57.0, 47.0, 0.2, 0.7, 0.0, true)
		prop("cardboard_box_01", 53.0, 47.0, -0.5, 0.52, 0.0, true)
		_papers_on_floor(45.0, 27.0, 3)
		_papers_on_floor(69.0, 45.0, 2)
		interact("radio_scene", Vector3(65.0, 0.35, 15.0), Vector3(0.7, 0.6, 0.5), "ESCUTAR O RÁDIO", func() -> void:
			main.notify("O rádio chia. Uma voz muito baixa: “...não olhe...”"))
		var shadow := Node3D.new()
		shadow.name = "ScriptedShadow"
		shadow.position = Vector3(67.0, 0.0, 41.0)
		add_child(shadow)
		_figure_silhouette(shadow, _dark_silhouette())
		# Rim curto: dá contorno de ombros/cabeça ao vulto sem clarear a sala.
		_lamp(Vector3(67.0, 1.35, 40.15), Color(0.52, 0.62, 0.54), 0.42, 2.4, false)
		interact("shadow_scene", Vector3(67.0, 1.0, 41.0), Vector3(0.8, 2.0, 0.6), "OLHAR", func() -> void:
			main.notify("A silhueta não se move enquanto você filma."))
		# luz baixa nas bocas das salas e no eixo do labirinto, para ler a rota sem devlight
		for raw_room in layout.get("rooms", []):
			if not raw_room is Dictionary:
				continue
			var room_spec_lux: Dictionary = raw_room
			var door_lux: Variant = room_spec_lux.get("door", [])
			if door_lux is Array and (door_lux as Array).size() >= 2:
				var lx := float((door_lux as Array)[0])
				var lz := float((door_lux as Array)[1])
				var side_lux := str(room_spec_lux.get("side", "S"))
				var in_x := 0.0
				var in_z := 0.0
				if side_lux == "W":
					in_x = 1.4
				elif side_lux == "E":
					in_x = -1.4
				elif side_lux == "N":
					in_z = 1.4
				else:
					in_z = -1.4
				_lamp(Vector3(lx + in_x, 2.35, lz + in_z), Color(0.56, 0.66, 0.56), 0.95, 5.5, false)
		var route_lux: Variant = layout.get("route_to_office", [])
		if route_lux is Array:
			var rr: Array = route_lux
			for ri in range(2, rr.size(), 7):
				var cell_lux: Variant = rr[ri]
				if cell_lux is Array and (cell_lux as Array).size() >= 2:
					var cc := float((cell_lux as Array)[0])
					var cr := float((cell_lux as Array)[1])
					_lamp(Vector3(x0 + (cc + 0.5) * cell, 2.5, z0 + (cr + 0.5) * cell), Color(0.46, 0.56, 0.50), 0.42, 5.4, false)
	# Luz fixa de leitura do elevador de entrada, no saguão, não presa ao
	# jogador; substitui as luzes rasantes por porta que pareciam seguir a câmera.
	_lamp(Vector3(x0 + (gen_ecol + 0.5) * cell, 2.45, z0 + d - 1.45), Color(0.84, 0.70, 0.48), 1.05, 6.5, true)
	# AVISO DE LACRE — SETOR LESTE e AVISO AOS FUNCIONÁRIOS: nas paredes da
	# entrada do labirinto (procura paredes desenhadas perto da entrada, então
	# funciona no B2 e nos labirintos gerados; se não achar parede, não põe).
	_place_maze_docs(walls, x0, z0, cell, cols, rows, gen_ecol)
	spawn_position = Vector3(x0 + (gen_ecol + 0.5) * cell, 0.05, z0 + d - 1.6)
	spawn_yaw = gen_spawn_yaw if generated else PI / 2.0


## Paredes desenhadas perto da entrada do labirinto, com face livre para uma
## célula alcançável a pé a partir da entrada. Devolve até `count` dicts com
## pos (centro da folha), normal, yaw, area (centro da caixa do E) e size.
func _maze_doc_spots(walls: Array, x0: float, z0: float, cell: float, cols: int, rows: int, ecol: int, count: int) -> Array:
	var erow := rows - 1
	var start := Vector2i(ecol, erow)
	var dist := {start: 0}
	var queue: Array[Vector2i] = [start]
	var order: Array[Vector2i] = []
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		order.append(cur)
		var c := cur.x
		var r := cur.y
		if c > 0 and (int(walls[r][c]) & 8) == 0 and not dist.has(Vector2i(c - 1, r)):
			dist[Vector2i(c - 1, r)] = int(dist[cur]) + 1
			queue.append(Vector2i(c - 1, r))
		if c + 1 < cols and (int(walls[r][c + 1]) & 8) == 0 and not dist.has(Vector2i(c + 1, r)):
			dist[Vector2i(c + 1, r)] = int(dist[cur]) + 1
			queue.append(Vector2i(c + 1, r))
		if r > 0 and (int(walls[r][c]) & 1) == 0 and not dist.has(Vector2i(c, r - 1)):
			dist[Vector2i(c, r - 1)] = int(dist[cur]) + 1
			queue.append(Vector2i(c, r - 1))
		if r + 1 < rows and (int(walls[r + 1][c]) & 1) == 0 and not dist.has(Vector2i(c, r + 1)):
			dist[Vector2i(c, r + 1)] = int(dist[cur]) + 1
			queue.append(Vector2i(c, r + 1))
	order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return int(dist[a]) < int(dist[b]))
	var spots: Array = []
	var lift_c := Vector3(x0 + (ecol + 0.5) * cell, 0.0, z0 + rows * cell - 0.68)
	for cp in order:
		if spots.size() >= count:
			break
		var c2: int = cp.x
		var r2: int = cp.y
		var bits := int(walls[r2][c2])
		var xw := x0 + c2 * cell
		var zw := z0 + r2 * cell
		var cand: Array = []
		if (bits & 1) != 0:   # parede N olha para +z (para dentro da célula)
			cand.append([Vector3(xw + cell * 0.5, 1.55, zw + 0.085), Vector3(0, 0, 1), 0.0, Vector3(xw + cell * 0.5, 1.55, zw + 0.30), Vector3(0.72, 0.56, 0.36)])
		if (bits & 8) != 0:   # parede W olha para +x
			cand.append([Vector3(xw + 0.085, 1.55, zw + cell * 0.5), Vector3(1, 0, 0), PI / 2.0, Vector3(xw + 0.30, 1.55, zw + cell * 0.5), Vector3(0.36, 0.56, 0.72)])
		if c2 == cols - 1 and (bits & 2) != 0:   # borda E olha para -x
			cand.append([Vector3(xw + cell - 0.085, 1.55, zw + cell * 0.5), Vector3(-1, 0, 0), -PI / 2.0, Vector3(xw + cell - 0.30, 1.55, zw + cell * 0.5), Vector3(0.36, 0.56, 0.72)])
		for it in cand:
			if spots.size() >= count:
				break
			var ap: Vector3 = it[3]
			# não encostar na caixa do elevador da entrada (portas/painel)
			if absf(ap.x - lift_c.x) < 1.35 and absf(ap.z - lift_c.z) < 0.85:
				continue
			spots.append({"pos": it[0], "normal": it[1], "yaw": it[2], "area": ap, "size": it[4]})
	return spots


## Coloca os dois avisos do labirinto (AVISO DE LACRE — SETOR LESTE e AVISO AOS
## FUNCIONÁRIOS) nas paredes mais próximas da entrada. Se a parede não existir
## naquele andar, simplesmente não põe (sem interato no vazio).
func _place_maze_docs(walls: Array, x0: float, z0: float, cell: float, cols: int, rows: int, ecol: int) -> void:
	var spots := _maze_doc_spots(walls, x0, z0, cell, cols, rows, ecol, 2)
	if spots.size() >= 1:
		var sp0: Dictionary = spots[0]
		doc_wall("lacre", sp0["pos"], float(sp0["yaw"]), sp0["area"], sp0["size"], "LER O AVISO DE LACRE", true, Vector2(0.42, 0.594))
	if spots.size() >= 2:
		var sp1: Dictionary = spots[1]
		doc_wall("aviso_func", sp1["pos"], float(sp1["yaw"]), sp1["area"], sp1["size"], "LER O AVISO AOS FUNCIONÁRIOS", true, Vector2(0.42, 0.594))


func _load_maze_layout() -> Dictionary:
	var text := FileAccess.get_file_as_string("res://data/labyrinth_layout.json")
	if text == "":
		return {}
	var parsed: Variant = JSON.parse_string(text)
	return parsed if parsed is Dictionary else {}


func maze_entry_pose(from_loc: String) -> Dictionary:
	if int(Game.run.get("maze_floor", -2)) != -2:
		# labirinto procedural do andar: a sala fica na porta do norte
		if from_loc == _gen_room_id and _gen_door_entry != Vector3.ZERO:
			return {"pos": _gen_door_entry, "yaw": PI}
		return {"pos": spawn_position, "yaw": spawn_yaw}
	var layout := _load_maze_layout()
	if layout.is_empty():
		return {"pos": spawn_position, "yaw": spawn_yaw}
	var grid: Dictionary = layout.get("grid", {})
	var x0 := float(grid.get("origin", [8.0, 6.0])[0])
	var z0 := float(grid.get("origin", [8.0, 6.0])[1])
	var cell := float(grid.get("cell", 2.0))
	var cols := int(grid.get("cols", 16))
	var rows := int(grid.get("rows", 12))
	var defs: Array = [layout.get("entry", {})]
	defs.append_array(layout.get("rooms", []))
	var wanted := "entrada" if from_loc == "corredor" else from_loc
	# Saindo do elevador: a célula da entrada tem parede ao norte a 0,75 m; a
	# pose padrão (oeste, rumo à rota do Escritório) é a que abre o corredor.
	if wanted == "entrada":
		return {"pos": spawn_position, "yaw": spawn_yaw}
	for item in defs:
		if not item is Dictionary:
			continue
		var spec: Dictionary = item
		if str(spec.get("id", "")) != wanted:
			continue
		var door_pos: Array = spec.get("door", [])
		if door_pos.size() < 2:
			break
		var x := float(door_pos[0])
		var z := float(door_pos[1])
		var slot := Game.door_slot(wanted)
		if slot != Vector2.ZERO:
			x = slot.x
			z = slot.y
		var pos := Vector3(x, 0.05, z - 1.25)
		var yaw := 0.0
		match str(spec.get("side", "S")):
			"W":
				pos = Vector3(x + 1.25, 0.05, z)
				yaw = -PI / 2.0
			"E":
				pos = Vector3(x - 1.25, 0.05, z)
				yaw = PI / 2.0
			"N":
				pos = Vector3(x, 0.05, z + 1.25)
				yaw = PI
		# O slot ativo da porta pode cair num ponto da grade em que a parede
		# leste/oeste está fechada. Em vez de fixar o yaw pelo lado da sala,
		# avance uma célula pela rota até a entrada e mire no passo seguinte.
		var route := _maze_entry_route(layout, x0, z0, cell, cols, rows, pos, yaw)
		pos = route.get("pos", pos)
		yaw = float(route.get("yaw", yaw))
		return {"pos": pos, "yaw": yaw}
	return {"pos": spawn_position, "yaw": spawn_yaw}


func _maze_entry_route(layout: Dictionary, x0: float, z0: float, cell: float, cols: int, rows: int, pos: Vector3, fallback: float) -> Dictionary:
	var walls: Array = layout.get("walls", [])
	if walls.is_empty():
		return {"pos": pos, "yaw": fallback}
	var start := Vector2i(clampi(int(floor((pos.x - x0) / cell)), 0, cols - 1), clampi(int(floor((pos.z - z0) / cell)), 0, rows - 1))
	var target := Vector2i(int(cols / 2), rows - 1)
	if start == target:
		return {"pos": pos, "yaw": fallback}
	var dirs := [[Vector2i(0, -1), 1], [Vector2i(1, 0), 2], [Vector2i(0, 1), 4], [Vector2i(-1, 0), 8]]
	var queue: Array[Vector2i] = [start]
	var prev: Dictionary = {start: null}
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		if cur == target:
			break
		var row: int = cur.y
		var col: int = cur.x
		var bits := int(walls[row][col])
		for d in dirs:
			var step: Vector2i = d[0]
			var nxt: Vector2i = cur + step
			if nxt.x < 0 or nxt.y < 0 or nxt.x >= cols or nxt.y >= rows:
				continue
			# Norte/oeste são paredes da célula atual; leste/sul são a
			# parede oeste/norte da célula vizinha (interior não usa 2/4).
			if step.y == -1 and bits & 1:
				continue
			if step.x == -1 and bits & 8:
				continue
			var nb := int(walls[nxt.y][nxt.x])
			if step.x == 1 and nb & 8:
				continue
			if step.y == 1 and nb & 1:
				continue
			if prev.has(nxt):
				continue
			prev[nxt] = cur
			queue.append(nxt)
	if not prev.has(target):
		return {"pos": pos, "yaw": fallback}
	var path: Array[Vector2i] = []
	var cur: Vector2i = target
	while cur != start:
		path.append(cur)
		var parent: Variant = prev[cur]
		if parent == null:
			return {"pos": pos, "yaw": fallback}
		cur = parent
	path.reverse()
	var spawn_idx := 0
	for i in range(0, max(0, path.size() - 2)):
		if i + 2 < path.size() and path[i + 1] - path[i] == path[i + 2] - path[i + 1]:
			spawn_idx = i
			break
	var first: Vector2i = path[spawn_idx]
	var aim: Vector2i = first
	if spawn_idx + 1 < path.size():
		aim = path[spawn_idx + 1]
	var spawn_pos := Vector3(x0 + (float(first.x) + 0.5) * cell, 0.05, z0 + (float(first.y) + 0.5) * cell)
	var delta: Vector2i = aim - first
	var yaw := fallback
	if delta.x > 0:
		yaw = -PI / 2.0
	elif delta.x < 0:
		yaw = PI / 2.0
	elif delta.y > 0:
		yaw = PI
	elif delta.y < 0:
		yaw = 0.0
	return {"pos": spawn_pos, "yaw": yaw}


func _dark_silhouette() -> StandardMaterial3D:
	# Sombreado, não unshaded: um albedo quase preto sem shading lê como
	# retângulo chapado colado na cena. Com roughness alta e um rim de luz
	# o vulto ganha volume sem virar um buraco.
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.045, 0.050, 0.045)
	m.roughness = 0.92
	m.metallic = 0.0
	return m


## Vulto humanoide com volume (cabeça, ombros, torso, braços e pernas).
## Substitui as caixas 0,48x1,88 que apareciam como monolito preto.
func _figure_silhouette(parent: Node3D, mat: Material, height := 1.88) -> void:
	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.112
	sph.height = 0.23
	head.mesh = sph
	head.material_override = mat
	head.position = Vector3(0, height - 0.11, 0)
	parent.add_child(head)
	box(Vector3(0.40, 0.16, 0.24), Vector3(0, height - 0.29, 0), mat, false, parent)
	box(Vector3(0.34, 0.62, 0.22), Vector3(0, height - 0.68, 0), mat, false, parent)
	box(Vector3(0.30, 0.10, 0.20), Vector3(0, height - 1.02, 0), mat, false, parent)
	for sx: float in [-1.0, 1.0]:
		box(Vector3(0.13, 0.44, 0.15), Vector3(sx * 0.225, height - 0.64, 0), mat, false, parent)
		box(Vector3(0.135, 0.90, 0.16), Vector3(sx * 0.095, 0.45, 0), mat, false, parent)


func _dark_silhouette_apply(_n: Node) -> void:
	pass


func _build_lost_found() -> void:
	title = "ACHADOS E PERDIDOS"
	objective = "ENCONTRAR A CHAVE DO ARMÁRIO"
	var w := 18.0
	var d := 12.0
	var h := 3.4

	room_size = Vector3(w, h, d)
	room_center = Vector3.ZERO
	box(Vector3(w, 0.22, d), Vector3(0, -0.11, 0), _mat_tile)
	box(Vector3(w, 0.18, d), Vector3(0, h + 0.09, 0), _mat_concrete)
	box(Vector3(0.18, h, d), Vector3(-w * 0.5, h * 0.5, 0), _mat_concrete)
	box(Vector3(0.18, h, d), Vector3(w * 0.5, h * 0.5, 0), _mat_concrete)
	box(Vector3(w, h, 0.18), Vector3(0, h * 0.5, -d * 0.5), _mat_concrete)
	_wall_with_openings(w, h, 0.18, false, d * 0.5, _mat_concrete, [-4.4, 4.4])
	# corredores de prateleiras: três ilhas, com corredores de 1,7 m
	for x in [-5.2, 0.0, 5.2]:
		prop("steel_shelves", x, -1.2, 0.0, 2.2, 0.0, true)
		prop("steel_shelves", x, -4.6, 0.0, 2.2, 0.0, true)
	# objetos perdidos: caixas etiquetadas, fichários e livros nas prateleiras
	# (tampos das estantes de 2,2 m: 0,138 / 0,657 / 1,178 / 1,698 m; tudo
	# dentro da largura de ±0,56 m da estante)
	for x in [-5.0, 0.2, 5.4]:
		prop("cardboard_box_01", x, -1.15, 0.12, 0.32, 0.66, false)
		prop("cardboard_box_01", x - 0.18, -4.55, -0.10, 0.30, 1.181, false)
		prop("binder_notebook", x + 0.02, -4.55, 0.35, 0.014, 0.659, false)
		prop("binder_notebook", x + 0.05, -4.57, 0.10, 0.014, 0.674, false)
		prop("books", x + 0.02, -1.15, 0.10, 0.18, 1.181, false)
	prop("cardboard_box_01", -6.7, 2.8, 0.25, 0.72, 0.0, false)
	prop("cardboard_box_01", 6.6, 2.2, -0.30, 0.58, 0.0, false)
	prop("binder_notebook", -6.55, 3.55, 0.55, 0.014, 0.0, false)
	prop("wooden_chair", 2.9, 4.2, PI, 0.88, 0.0, true)
	# C3 — placa/porta da ESCADA DE EMERGÊNCIA na parede leste dos Achados:
	# o elevador não para no 3 antes do Arquivo; esta escada desce ao labirinto
	# do andar 3 (lá a porta do Arquivo pede PERDICAO nos 8 discos).
	box(Vector3(0.10, 2.15, 1.25), Vector3(w * 0.5 - 0.12, 1.08, 3.8), _mat_dark_metal, false)
	box(Vector3(0.03, 0.10, 1.10), Vector3(w * 0.5 - 0.18, 1.55, 3.8), _mat_metal, false)
	var st_lbl := Label3D.new()
	st_lbl.text = "ESCADA DE EMERGÊNCIA\n→ LABIRINTO · ANDAR 3"
	st_lbl.font_size = 52
	st_lbl.pixel_size = 0.0021
	st_lbl.modulate = Color(0.86, 0.72, 0.30)
	st_lbl.rotation.y = -PI / 2.0
	st_lbl.position = Vector3(w * 0.5 - 0.20, 2.38, 3.8)
	add_child(st_lbl)
	interact("emergency_stairs", Vector3(w * 0.5 - 0.42, 1.12, 3.8), Vector3(0.55, 1.95, 1.35),
		"ESCADA DE EMERGÊNCIA — DESCER AO LABIRINTO", func() -> void: main.emergency_stairs_use())
	# --- mochila da Oribela (etiqueta 5874) no topo da estante da prateleira 4
	var pack := Node3D.new()
	pack.position = Vector3(5.22, 2.205, -1.15)
	pack.rotation.y = -0.12
	add_child(pack)
	# Modelos Blender: mochila da Oribela (mochila.glb — corpo com bolso, tiras,
	# alça e zíper dourado; origem no chão, frente +Z)
	var pack_model := _load_model("res://assets/models/blender/mochila.glb")
	if pack_model != null:
		pack.add_child(pack_model)
	else:
		box(Vector3(0.36, 0.36, 0.26), Vector3(0, 0.18, 0), _mat_fabric, false, pack)
		box(Vector3(0.26, 0.16, 0.08), Vector3(0, 0.14, 0.16), _mat_fabric, false, pack)
	# etiqueta de papel pendurada por um barbante na frente da mochila
	box(Vector3(0.010, 0.09, 0.010), Vector3(-0.13, 0.32, 0.14), _mat_fabric, false, pack)
	var tag_sheet := MeshInstance3D.new()
	var tag_qm := QuadMesh.new()
	tag_qm.size = Vector2(0.14, 0.18)
	tag_sheet.mesh = tag_qm
	tag_sheet.material_override = _doc_paper_mat()
	tag_sheet.position = Vector3(-0.13, 0.235, 0.142)
	pack.add_child(tag_sheet)
	var tag_read := bool(Game.get_flag("mochila_tag_read", false))
	# 1) ficha de objeto (etiqueta) — some depois de lida; 2) diário (abre a mochila)
	if not Game.has_item("doc_mochila_tag"):
		_doc_nodes["mochila_tag"] = tag_sheet
		interact("doc_mochila_tag", Vector3(5.22, 2.44, -0.90), Vector3(0.40, 0.34, 0.36), "LER A FICHA DA MOCHILA", func() -> void: main.read_mochila_tag(), not tag_read)
	if not Game.has_item("doc_mochila_diario"):
		interact("doc_mochila_diario", Vector3(5.22, 2.38, -0.84), Vector3(0.44, 0.46, 0.42), "ABRIR A MOCHILA — LER O DIÁRIO", func() -> void: main.read_doc("mochila_diario"), tag_read)
	_lamp(Vector3(5.05, 2.95, -0.50), Color(0.86, 0.78, 0.58), 0.60, 3.4, false)
	# balcão de atendimento em GLB (F1): lab_reception_desk nativo 4,1×1,2×1,88 →
	# 4,2 m de largura (escala 1,024): topo ≈ y 1,229, frente z 3,44 / fundo 5,36.
	# Tudo que ficava no balcão antigo (topo 1,03) subiu +0,20 m.
	AssetLibrary.place(self, "lab_reception_desk", Vector3(0.0, 0.0, 4.4), 0.0, {"fit": "width", "size": 4.2, "collide": true})
	var bell := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 0.09
	bm.height = 0.14
	bell.mesh = bm
	bell.material_override = _mat_metal
	bell.position = Vector3(1.35, 1.30, 4.4)
	add_child(bell)
	interact("bell", Vector3(1.35, 1.26, 4.4), Vector3(0.3, 0.3, 0.3), "TOCAR O SINO", func() -> void:
		main.notify("O sino toca sozinho. A luz pisca. Alguma coisa parou na porta.")
		Audio.play_sfx("stinger_low", -10.0)
		Game.set_flag("bell_rang", true))
	# caderno de registro no balcão
	_desk_paper(-0.6, 1.232, 4.3, 0.2)
	interact("ledger", Vector3(-0.6, 1.25, 4.3), Vector3(0.45, 0.18, 0.4), "LER O CADERNO", func() -> void: main.read_ledger())
	# AVISO DAS PRATELEIRAS no balcão, à esquerda do caderno
	doc_flat("prateleiras", Vector3(-1.55, 1.2325, 4.4), 0.2, Vector3(-1.55, 1.27, 4.4), Vector3(0.34, 0.16, 0.34), "LER O AVISO DAS PRATELEIRAS", true, Vector2(0.26, 0.34))
	# lanterna de mesa: o verso do tíquete só aparece contra a luz
	box(Vector3(0.24, 0.05, 0.24), Vector3(0.55, 1.32, 4.3), _mat_dark_metal, false)
	box(Vector3(0.035, 0.38, 0.035), Vector3(0.55, 1.53, 4.3), _mat_metal, false)
	_lamp(Vector3(0.55, 1.75, 4.3), Color(1.0, 0.78, 0.44), 0.65, 3.0, false)
	interact("ticket_lamp", Vector3(0.55, 1.36, 4.3), Vector3(0.36, 0.35, 0.36), "ACENDER A LANTERNA", func() -> void: main.use_ticket_lamp())
	# gaveta com cadeado 0712
	box(Vector3(0.9, 0.22, 0.62), Vector3(2.1, 1.32, 4.1), _mat_metal, false)
	box(Vector3(0.12, 0.04, 0.02), Vector3(2.1, 1.35, 3.77), _mat_dark_metal, false)
	# R4: cadeado físico de 4 rodas (0-7-1-2) na frente da gaveta, de frente
	# para o jogador (yaw PI). O teclado legado continua para o story; a mira
	# do hit_drawer passa pelo vão central entre as rodas 2 e 3.
	var wl_script: Script = load("res://scripts/interact/wheel_lock.gd")
	var wl: Node3D = wl_script.new()
	wl.name = "DrawerWheelLock"
	add_child(wl)
	wl.position = Vector3(2.1, 1.32, 3.78)
	wl.rotation.y = PI
	wl.connect("unlocked", func() -> void: main.drawer_wheels_unlocked())
	interact("drawer", Vector3(2.1, 1.25, 3.98), Vector3(0.9, 0.5, 0.4), "ABRIR A GAVETA", func() -> void: main.open_drawer())
	# portas: voltar ao labirinto; a antiga porta do Arquivo Morto foi removida
	# da Achados e Perdidos (o Arquivo continua acessível pelo labirinto).
	_door("labirinto", "LABIRINTO", "VOLTAR AO LABIRINTO", false, "", Vector3(-4.4, 0, d * 0.5), PI)
	box(Vector3(1.32, 2.32, 0.18), Vector3(4.4, 1.16, d * 0.5), _mat_concrete, true)
	# roupas penduradas, caixas, urso e objetos perdidos: cena, não loot
	# arara com roupas em GLB (F1): asy_gown_rail nativo 1,29×1,677×0,625 →
	# 1,46 m de largura (altura ≈1,90 m), encostada na parede do fundo.
	# x = -6,8: livre da estante de aço em x=-5,2 (que ia até ≈-5,75) e da parede
	# esquerda (w/2=9); profundidade 0,625 → z -4,91..-4,29, na frente da parede.
	AssetLibrary.place(self, "asy_gown_rail", Vector3(-6.8, 0.0, -4.60), 0.0, {"fit": "width", "size": 1.46, "collide": true})
	prop("cardboard_box_01", 7.0, 3.8, 0.3, 0.7)
	prop("cardboard_box_01", 6.4, 3.6, -0.2, 0.5)
	interact("teddy", Vector3(4.2, 0.35, -4.8), Vector3(0.55, 0.6, 0.45), "EXAMINAR O URSO", func() -> void:
		main.notify("Um urso de pelúcia com etiqueta C-09."))
	# luz industrial, metade dos reatores mortos
	_fixture(Vector3(0, h - 0.08, 1.8), Vector3(2.6, 0.06, 0.22), Color(0.88, 0.83, 0.63))
	_lamp(Vector3(0, h - 0.2, 1.8), Color(0.86, 0.75, 0.54), 2.8, 12.0, true)
	_lamp(Vector3(-5.8, 2.1, 2.2), Color(0.62, 0.70, 0.52), 1.1, 6.0, false)
	_lamp(Vector3(-6.0, 2.5, -3.8), Color(0.34, 0.55, 0.42), 0.55, 5.0, false)
	# vulto scriptado na porta: só aparece depois da gaveta
	var s := Node3D.new()
	s.name = "LostShadow"
	s.position = Vector3(-8.2, 0, 5.2)
	add_child(s)
	_figure_silhouette(s, _dark_silhouette())
	s.visible = bool(Game.get_flag("drawer_open", false))
	interact("lost_shadow", Vector3(-8.2, 1.0, 5.2), Vector3(0.8, 2.0, 0.6), "OLHAR", func() -> void:
		main.notify("Ele não atravessa o selo da capela."))
	spawn_position = Vector3(0, 0.05, 2.8)


func _build_chapel() -> void:
	title = "CAPELA DE AGALEON"
	objective = "LEIA O MISSAL"
	var w := 12.0
	var d := 10.0
	var h := 4.2

	room_size = Vector3(w, h, d)
	room_center = Vector3.ZERO
	box(Vector3(w, 0.22, d), Vector3(0, -0.11, 0), _mat_stone_floor)
	box(Vector3(w, 0.20, d), Vector3(0, h + 0.10, 0), _mat_stone)
	box(Vector3(0.22, h, d), Vector3(-w * 0.5, h * 0.5, 0), _mat_stone)
	box(Vector3(0.22, h, d), Vector3(w * 0.5, h * 0.5, 0), _mat_stone)
	box(Vector3(w, h, 0.22), Vector3(0, h * 0.5, -d * 0.5), _mat_stone)
	var door_w := 1.3
	var side := (w - door_w) * 0.5
	box(Vector3(side, h, 0.22), Vector3(-(door_w * 0.5 + side * 0.5), h * 0.5, d * 0.5), _mat_stone)
	box(Vector3(side, h, 0.22), Vector3(door_w * 0.5 + side * 0.5, h * 0.5, d * 0.5), _mat_stone)
	box(Vector3(door_w, h - 2.3, 0.22), Vector3(0, 2.3 + (h - 2.3) * 0.5, d * 0.5), _mat_stone)
	_door("labirinto", "CAPELA", "VOLTAR AO LABIRINTO", false, "", Vector3(0, 0, d * 0.5), PI)
	# altar, estátua e mural: blocos com proporção, sem asset genérico
	box(Vector3(3.0, 0.92, 1.0), Vector3(0, 0.46, -3.55), _mat_stone, true)
	box(Vector3(3.2, 0.10, 1.15), Vector3(0, 0.97, -3.55), _mat_wood, false)
	prop("wooden_chair", -3.9, 1.5, PI / 2, 0.92)
	prop("wooden_chair", 3.9, 1.5, -PI / 2, 0.92)
	for x in [-2.8, 2.8]:
		prop("wooden_chair", x, 3.2, PI, 0.92)
	# estátua de Agaleon: homem de olhos fechados com triângulo
	var st := Node3D.new()
	st.position = Vector3(0, 0, -3.5)
	add_child(st)
	# Modelos Blender: estátua de Agaleon (estatua_agaleon.glb — pedestal, manto
	# com dobras, capuz, olhos fechados, orbe e triângulo dourado; altura ~2,2 m)
	var st_model := _load_model("res://assets/models/blender/estatua_agaleon.glb")
	if st_model != null:
		st_model.scale = Vector3(0.95, 0.95, 0.95)
		st.add_child(st_model)
	else:
		box(Vector3(0.75, 1.7, 0.55), Vector3(0, 0.85, 0), _mat_stone, false, st)
		var tri := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.size = Vector3(0.42, 0.54, 0.06)
		tri.mesh = pm
		tri.material_override = _gold_material()
		tri.position = Vector3(0, 1.12, 0.32)
		st.add_child(tri)
	# volume só no tronco/cabeça da estátua, atrás das velas: o volume antigo
	# (1,2 × 2 × 0,7 m na frente do altar) engolia a vela do meio e o missal
	interact("agaleon", Vector3(0, 1.78, -3.5), Vector3(0.8, 0.85, 0.6), "EXAMINAR AGALEON", func() -> void:
		main.notify("Um olho fechado dentro de um triângulo."))
	# Modelos Blender: estátua da Piedade (piedade.glb — figura ajoelhada velada
	# sobre a rocha, mãos no rosto e lágrimas douradas; ~1,5 m) à direita do altar
	var pied_model := _load_model("res://assets/models/blender/piedade.glb")
	if pied_model != null:
		pied_model.position = Vector3(2.45, 0.0, -3.70)
		pied_model.rotation.y = -0.28
		pied_model.scale = Vector3(0.95, 0.95, 0.95)
		add_child(pied_model)
	# missal no altar, ao lado da estátua (no centro ele ficava DENTRO dela):
	# capa de couro escuro, miolo de papel e o triângulo dourado — antes era
	# um bloco de _mat_wood igual ao tampo e sumia no altar
	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.17, 0.045, 0.035)
	leather.roughness = 0.72
	box(Vector3(0.50, 0.012, 0.36), Vector3(-0.66, 1.026, -3.48), leather, false)
	box(Vector3(0.47, 0.045, 0.34), Vector3(-0.66, 1.0545, -3.48), _mat_paper, false)
	box(Vector3(0.50, 0.012, 0.36), Vector3(-0.66, 1.083, -3.48), leather, false)
	box(Vector3(0.09, 0.004, 0.09), Vector3(-0.66, 1.091, -3.48), _gold_material(), false)
	interact("missal", Vector3(-0.66, 1.12, -3.48), Vector3(0.56, 0.3, 0.42), "LER O MISSAL", func() -> void: main.read_missal())
	# cartão de hino com a legenda dos símbolos no verso
	box(Vector3(0.48, 0.025, 0.30), Vector3(1.25, 1.08, -3.55), _mat_paper, false)
	interact("hymn_card", Vector3(1.25, 1.15, -3.55), Vector3(0.55, 0.25, 0.4), "LER O CARTÃO DE HINO", func() -> void: main.read_hymn_card())
	# O PEDIDO DE PIEDADE, folha no altar (sarcófago), atrás da vela esquerda
	doc_flat("pedido_piedade", Vector3(-1.35, 1.0225, -3.88), 0.15, Vector3(-1.35, 1.10, -3.88), Vector3(0.44, 0.16, 0.34), "LER O PEDIDO DE PIEDADE", true, Vector2(0.24, 0.32))
	# A QUARTA PALAVRA: mural na parede norte, à esquerda da estátua
	box(Vector3(0.50, 0.62, 0.02), Vector3(-3.1, 1.72, -4.88), _mat_dark_metal, false)
	doc_wall("quarta_palavra", Vector3(-3.1, 1.72, -4.866), 0.0, Vector3(-3.1, 1.72, -4.70), Vector3(0.50, 0.62, 0.32), "LER A QUARTA PALAVRA", true, Vector2(0.42, 0.54))
	# confessionário e cabo de válvula
	# Modelos Blender: confessionário (confessionario.glb — estrado, pilares,
	# grade de ripas, cortina escura e telhado; escala 0,82 → ~1,19×0,82×2,35 m),
	# frente voltada para o lado do interato (yaw PI). A colisão antiga (1,5×2,25×0,9)
	# fica num blocker invisível para o jogador não atravessar a cabine.
	_collision_box(Vector3(1.5, 2.25, 0.9), Vector3(-4.6, 1.12, -1.8))
	var conf_model := _load_model("res://assets/models/blender/confessionario.glb")
	if conf_model != null:
		conf_model.position = Vector3(-4.6, 0.0, -1.8)
		conf_model.rotation.y = PI
		conf_model.scale = Vector3(0.82, 0.82, 0.82)
		add_child(conf_model)
	else:
		box(Vector3(1.5, 2.25, 0.9), Vector3(-4.6, 1.12, -1.8), _mat_wood, true)
		box(Vector3(0.62, 1.5, 0.05), Vector3(-4.6, 1.15, -2.28), _mat_dark_metal, false)
	interact("confessional", Vector3(-4.6, 1.0, -2.3), Vector3(1.0, 1.9, 0.5), "ENTRAR NO CONFESSIONÁRIO", func() -> void: main.take_valve_handle())
	# velas: três interações, ordem Agaleon → Piedade → Perdição
	for i in range(3):
		var candle_name: String = str(["agaleon", "piedade", "perdicao"][i])
		var x := -1.15 + i * 1.15
		box(Vector3(0.28, 0.06, 0.28), Vector3(x, 1.05, -3.10), _mat_metal, false)
		var candle := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.045
		cm.bottom_radius = 0.055
		cm.height = 0.28
		candle.mesh = cm
		candle.material_override = _wax_material()
		candle.position = Vector3(x, 1.22, -3.10)
		add_child(candle)
		var flame := _fixture(Vector3(x, 1.39, -3.10), Vector3(0.035, 0.08, 0.035), Color(1.0, 0.58, 0.20))
		flame.visible = false
		# R5: chama + luz reais controladas por main.candle_step (acende a certa,
		# apaga todas na ordem errada, restaura as 3 quando candles_done).
		var clight := OmniLight3D.new()
		clight.position = Vector3(x, 1.46, -3.04)
		clight.light_color = Color(1.0, 0.62, 0.28)
		clight.light_energy = 0.0
		clight.omni_range = 2.2
		add_child(clight)
		if main != null:
			main.chapel_candle_flames[candle_name] = flame
			main.chapel_candle_lights[candle_name] = clight
		if bool(Game.get_flag("candles_done", false)):
			flame.visible = true
			clight.light_energy = 1.3
		interact("candle_" + candle_name, Vector3(x, 1.10, -3.02), Vector3(0.42, 0.50, 0.42), "ACENDER " + candle_name.to_upper(), func() -> void: main.candle_step(candle_name))
	# sino na parede: suporte de madeira, corrente e sino de bronze (antes só
	# existia a área "TOCAR O SINO" — não havia sino nenhum para ver)
	box(Vector3(1.30, 0.08, 0.12), Vector3(5.32, 2.60, 3.70), _mat_wood, false)
	box(Vector3(0.10, 0.34, 0.10), Vector3(5.94, 2.44, 3.70), _mat_wood, false)
	var bell_chain := MeshInstance3D.new()
	var bcm := CylinderMesh.new()
	bcm.top_radius = 0.020
	bcm.bottom_radius = 0.020
	bcm.height = 0.34
	bell_chain.mesh = bcm
	bell_chain.material_override = _mat_dark_metal
	bell_chain.position = Vector3(4.70, 2.38, 3.70)
	add_child(bell_chain)
	# Modelos Blender: sino de bronze (sino.glb — corpo cônico, ombro, coroa,
	# badalo e frisos; escala 0,72 → ~0,43 m de altura)
	var bell_model := _load_model("res://assets/models/blender/sino.glb")
	if bell_model != null:
		bell_model.position = Vector3(4.70, 1.99, 3.70)
		bell_model.scale = Vector3(0.72, 0.72, 0.72)
		add_child(bell_model)
	else:
		var bronze := StandardMaterial3D.new()
		bronze.albedo_color = Color(0.44, 0.31, 0.12)
		bronze.metallic = 0.82
		bronze.roughness = 0.42
		var bell := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.075
		bm.bottom_radius = 0.175
		bm.height = 0.30
		bell.mesh = bm
		bell.material_override = bronze
		bell.position = Vector3(4.70, 2.10, 3.70)
		add_child(bell)
	box(Vector3(0.018, 0.78, 0.018), Vector3(4.86, 1.52, 3.74), _mat_fabric, false)
	interact("chapel_bell", Vector3(4.72, 2.0, 3.7), Vector3(0.5, 0.8, 0.4), "TOCAR O SINO", func() -> void:
		main.notify("O sino ecoa por toda a estação."))
	# janela falsa e luz de claraboia
	box(Vector3(1.9, 1.3, 0.04), Vector3(2.8, 2.8, -4.75), _mat_glass, false)
	_fixture(Vector3(0, h - 0.08, 0.0), Vector3(1.2, 0.06, 3.0), Color(0.72, 0.74, 0.58))
	_lamp(Vector3(0, h - 0.5, 0.0), Color(0.72, 0.64, 0.44), 2.4, 8.0, true)
	# luz prática baixa no altar, para o missal não sumir na nave escura
	_lamp(Vector3(0, 1.55, -2.8), Color(1.0, 0.58, 0.24), 1.0, 3.8, false)
	for i in range(6):
		var x := -4.6 + i * 1.8
		_lamp(Vector3(x, 1.35, -2.9), Color(1.0, 0.52, 0.18), 0.45, 2.4, false)
	# preenchimento suave à esquerda e na nave; a metade esquerda não pode sumir
	_lamp(Vector3(-2.8, 2.5, 2.6), Color(0.62, 0.58, 0.44), 0.65, 5.5, false)
	_lamp(Vector3(0, 2.2, 1.0), Color(0.55, 0.48, 0.34), 0.45, 5.0, false)
	# bancos em duas alas, com nave central livre até o altar
	var carpet := StandardMaterial3D.new()
	carpet.albedo_color = Color(0.20, 0.055, 0.045)
	carpet.roughness = 0.96
	carpet.cull_mode = BaseMaterial3D.CULL_DISABLED
	box(Vector3(1.55, 0.012, 5.4), Vector3(0, 0.008, 0.9), carpet, false)
	# F2: bancos em GLB (asy_pew nativo 2,004×1,02×0,65 → 2,2 m de largura:
	# 1,12 m de altura × 0,71 m de profundidade), de frente para o altar
	# (yaw PI), mantendo a nave central (|x|<1,1) e a passagem entre fileiras.
	for z in [0.2, 1.2, 2.0]:
		for sx in [-2.35, 2.35]:
			AssetLibrary.place(self, "asy_pew", Vector3(sx, 0.0, z), PI, {"fit": "width", "size": 2.2, "collide": true})
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.1)


func _gold_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.58, 0.43, 0.13)
	m.metallic = 0.80
	m.roughness = 0.34
	m.emission_enabled = true
	m.emission = Color(0.28, 0.18, 0.04)
	m.emission_energy_multiplier = 0.3
	return m


func _wax_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.78, 0.72, 0.55)
	m.roughness = 0.85
	return m


func _dress_office_shell(w: float, d: float, h: float) -> void:
	# A casca do corredor aprovado tem escala e camadas: rodapé, pilastra,
	# viga, junta, eletroduto e uma janela falsa. O escritório precisa do
	# mesmo vocabulário, não só de props soltos no centro.
	var base_y := 0.06
	# rodapé norte e laterais
	box(Vector3(w - 0.24, 0.12, 0.04), Vector3(0, base_y, -d * 0.5 + 0.10), _mat_wood, false)
	box(Vector3(0.04, 0.12, d - 0.24), Vector3(-w * 0.5 + 0.10, base_y, 0), _mat_wood, false)
	box(Vector3(0.04, 0.12, d - 0.24), Vector3(w * 0.5 - 0.10, base_y, 0), _mat_wood, false)
	# rodapé sul, interrompido no vão da porta
	var base_side := (w - 1.34) * 0.5
	for side in [-1.0, 1.0]:
		box(Vector3(base_side, 0.12, 0.04), Vector3(side * (0.67 + base_side * 0.5), base_y, d * 0.5 - 0.10), _mat_wood, false)
	# lambril de madeira na parede de fundo: volume real, não linha pintada
	var panel_z := -d * 0.5 + 0.13
	box(Vector3(w - 0.30, 0.88, 0.035), Vector3(0, 0.56, panel_z), _mat_wood, false)
	for px in [-3.35, -1.65, 0.05, 1.75, 3.45]:
		box(Vector3(0.035, 0.92, 0.055), Vector3(px, 0.58, panel_z + 0.012), _mat_wood, false)
	box(Vector3(w - 0.22, 0.06, 0.065), Vector3(0, 1.02, panel_z + 0.018), _mat_wood, false)
	# pilastras de canto e viga transversal
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			box(Vector3(0.14, h, 0.14), Vector3(sx * (w * 0.5 - 0.17), h * 0.5, sz * (d * 0.5 - 0.17)), _mat_concrete, true)
	box(Vector3(w, 0.22, 0.24), Vector3(0, h - 0.14, 0), _mat_concrete, false)
	# vigas de madeira no teto: quebram a laje lisa sem inventar asset
	for bz in [-2.25, 2.25]:
		box(Vector3(w, 0.16, 0.14), Vector3(0, h - 0.12, bz), _mat_wood, false)
	# tubo de maior diâmetro atravessando o teto, como no corredor
	var bigpipe := MeshInstance3D.new()
	var bigcyl := CylinderMesh.new()
	bigcyl.top_radius = 0.09
	bigcyl.bottom_radius = 0.09
	bigcyl.height = w - 0.40
	bigcyl.radial_segments = 12
	bigpipe.mesh = bigcyl
	bigpipe.rotation.z = PI / 2.0
	bigpipe.material_override = _mat_dark_metal
	bigpipe.position = Vector3(0, h - 0.38, -d * 0.5 + 0.36)
	add_child(bigpipe)
	for bx in [-3.2, 0.0, 3.2]:
		box(Vector3(0.06, 0.18, 0.18), Vector3(bx, h - 0.38, -d * 0.5 + 0.36), _mat_metal, false)
	# grelha de ventilação na parede de fundo
	for vy in range(6):
		box(Vector3(0.58, 0.035, 0.025), Vector3(-2.7, 2.55 + vy * 0.055, -d * 0.5 + 0.12), _mat_dark_metal, false)
	# juntas de concretagem, finas, para a parede deixar de ser um plano
	for y in [0.92, 2.18]:
		box(Vector3(w - 0.34, 0.018, 0.025), Vector3(0, y, -d * 0.5 + 0.12), _mat_metal, false)
		for sx in [-1.0, 1.0]:
			box(Vector3(0.025, 0.018, d - 0.34), Vector3(sx * (w * 0.5 - 0.12), y, 0), _mat_metal, false)
	# eletroduto aparente na parede direita, com abraçadeiras
	var conduit_x := w * 0.5 - 0.18
	box(Vector3(0.035, 0.035, d - 0.5), Vector3(conduit_x, 2.66, 0), _mat_dark_metal, false)
	for z in [-2.4, 0.0, 2.4]:
		box(Vector3(0.08, 0.08, 0.04), Vector3(conduit_x, 2.66, z), _mat_metal, false)
	# tomada e interruptor: leitura de lugar, não decoração
	box(Vector3(0.16, 0.13, 0.025), Vector3(-w * 0.5 + 0.12, 0.42, 0.75), _mat_metal, false)
	box(Vector3(0.05, 0.025, 0.008), Vector3(-w * 0.5 + 0.12, 0.45, 0.765), _mat_dark_metal, false)
	box(Vector3(0.16, 0.13, 0.025), Vector3(-w * 0.5 + 0.12, 1.32, 0.75), _mat_metal, false)
	# tubo vertical e suportes no canto frontal, longe da estante e do armário
	var pipe := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.065
	cyl.bottom_radius = 0.065
	cyl.height = h - 0.30
	cyl.radial_segments = 12
	pipe.mesh = cyl
	pipe.material_override = _mat_dark_metal
	pipe.position = Vector3(-w * 0.5 + 0.27, (h - 0.30) * 0.5, d * 0.5 - 0.35)
	add_child(pipe)
	for y in [0.55, 1.8, 2.75]:
		box(Vector3(0.18, 0.04, 0.18), Vector3(-w * 0.5 + 0.27, y, d * 0.5 - 0.35), _mat_metal, false)
	# janela falsa de observação: vidro frio com brilho baixo
	var win_z := -d * 0.5 + 0.10
	var win_mat := StandardMaterial3D.new()
	win_mat.albedo_color = Color(0.10, 0.15, 0.14)
	win_mat.metallic = 0.35
	win_mat.roughness = 0.42
	win_mat.emission_enabled = true
	win_mat.emission = Color(0.10, 0.18, 0.16)
	win_mat.emission_energy_multiplier = 0.40
	box(Vector3(1.48, 1.18, 0.08), Vector3(2.25, 1.72, win_z), _mat_dark_metal, false)
	box(Vector3(1.28, 0.98, 0.05), Vector3(2.25, 1.72, win_z + 0.055), win_mat, false)
	for wx in [1.58, 2.25, 2.92]:
		box(Vector3(0.035, 1.02, 0.025), Vector3(wx, 1.72, win_z + 0.085), _mat_metal, false)
	box(Vector3(1.34, 0.04, 0.06), Vector3(2.25, 1.22, win_z + 0.09), _mat_metal, false)
	_lamp(Vector3(2.25, 1.72, win_z + 0.28), Color(0.55, 0.72, 0.75), 0.55, 2.6, false)
	# tapete gasto sob a mesa: caixa fina, sem z-fighting de plano
	var rug_mat := StandardMaterial3D.new()
	rug_mat.albedo_color = Color(0.20, 0.11, 0.075)
	rug_mat.roughness = 0.98
	box(Vector3(3.2, 0.012, 2.2), Vector3(0, 0.020, 0.10), rug_mat, false)
	# borda do tapete
	for sx in [-1.0, 1.0]:
		box(Vector3(3.25, 0.012, 0.035), Vector3(0, 0.026, 0.10 + sx * 1.10), _mat_wood, false)
	for sz in [-1.0, 1.0]:
		box(Vector3(0.035, 0.012, 2.25), Vector3(sz * 1.60, 0.026, 0.10), _mat_wood, false)
	# lixeira e caixas de arquivo na borda
	var bin := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.22
	bm.bottom_radius = 0.18
	bm.height = 0.58
	bm.radial_segments = 12
	bin.mesh = bm
	bin.material_override = _mat_dark_metal
	bin.position = Vector3(3.75, 0.29, 2.85)
	add_child(bin)
	prop("box", -2.65, -3.05, 0.15, 0.35, 0.0, true)
	prop("box", -2.10, -3.12, -0.20, 0.28, 0.0, true)
	# livros nas prateleiras: fileiras apoiadas no tampo de cada prateleira,
	# ao longo da largura da estante e com a lombada para a sala (+X).
	# Tampos lidos dos triângulos do modelo (2,05 m): 0,389 / 0,954 / 1,268 / 1,653.
	for row in [[0.389, -0.34], [0.389, 0.24], [0.954, -0.08], [1.268, -0.38], [1.268, 0.30], [1.653, 0.06]]:
		var by: float = row[0]
		var bz: float = row[1]
		prop("books", -3.706, bz, PI / 2.0 + bz * 0.06, 0.17, by + 0.003, false)


## Mesa do escritório: topo do tampo de madeira (o painel escuro) e da almofada.
const DESK_TOP_Y := 0.786
const DESK_PAD_Y := 0.796
const DESK_PAD_RECT := Rect2(-0.77, -0.49, 1.18, 0.62)   # x, z, largura, profundidade da almofada
const PAPER_LIFT := 0.0012                               # vão colado no tampo (a fase `planes` aceita 0,8–20 mm)


## Altura da superfície que fica embaixo de um papel deitado em (x, z) com o
## tamanho/giro de `half`/`yaw`: a almofada (0,796) quando o papel cabe nela,
## senão o tampo (0,786). Devolve a mais alta das superfícies que o papel toca.
func _desk_surface_y(x: float, z: float, half: Vector2, yaw := 0.0) -> float:
	var y := DESK_TOP_Y
	for i in 5:
		var p := Vector2(x, z)
		if i > 0:
			var lx := 0.9 * half.x * (1.0 if i == 1 or i == 3 else -1.0)
			var lz := 0.9 * half.y * (1.0 if i == 2 or i == 3 else -1.0)
			p += Vector2(lx * cos(yaw) + lz * sin(yaw), lz * cos(yaw) - lx * sin(yaw))
		if DESK_PAD_RECT.has_point(p):
			y = maxf(y, DESK_PAD_Y)
	return y


## Deita um papel (PlaneMesh) sobre a mesa do escritório: a altura é a da
## superfície que está embaixo + ε (nunca fica enterrado na almofada nem boiando)
## e a rotação é só em yaw. `mi` já vem posicionado em x/z e com o giro em y.
func _put_on_surface(mi: MeshInstance3D, lift := PAPER_LIFT) -> MeshInstance3D:
	if mi == null:
		return null
	var half := Vector2.ZERO
	if mi.mesh is PlaneMesh and not (mi.mesh is QuadMesh):
		half = (mi.mesh as PlaneMesh).size * 0.5
	var yaw: float = mi.rotation.y
	mi.rotation = Vector3(0.0, yaw, 0.0)
	mi.position.y = _desk_surface_y(mi.position.x, mi.position.z, half, yaw) + lift
	return mi


func _build_office() -> void:
	title = "ESCRITÓRIO DO DR. LINUS"
	objective = "PROCURAR A CHAVE DO ARMÁRIO"
	var w := 8.6
	var d := 7.4
	var h := 3.2

	room_size = Vector3(w, h, d)
	room_center = Vector3.ZERO
	box(Vector3(w, 0.22, d), Vector3(0, -0.11, 0), _mat_wood_floor)
	box(Vector3(w, 0.18, d), Vector3(0, h + 0.09, 0), _mat_concrete)
	box(Vector3(0.18, h, d), Vector3(-w * 0.5, h * 0.5, 0), _mat_concrete)
	box(Vector3(0.18, h, d), Vector3(w * 0.5, h * 0.5, 0), _mat_concrete)
	box(Vector3(w, h, 0.18), Vector3(0, h * 0.5, -d * 0.5), _mat_concrete)
	var door_w := 1.3
	var side := (w - door_w) * 0.5
	box(Vector3(side, h, 0.18), Vector3(-(door_w * 0.5 + side * 0.5), h * 0.5, d * 0.5), _mat_concrete)
	box(Vector3(side, h, 0.18), Vector3(door_w * 0.5 + side * 0.5, h * 0.5, d * 0.5), _mat_concrete)
	box(Vector3(door_w, h - 2.3, 0.18), Vector3(0, 2.3 + (h - 2.3) * 0.5, d * 0.5), _mat_concrete)
	# porta de madeira com vidro fosco; selo de Agaleon discreto
	_door("labirinto", "ESCRITÓRIO", "VOLTAR AO LABIRINTO", false, "", Vector3(0, 0, d * 0.5), PI)
	_dress_office_shell(w, d, h)
	# mesa central, laptop, telefone, luminária
	prop("metal_office_desk", 0.0, -0.3, 0.0, 0.78, 0.0, true)
	# tampo de madeira escura: o tampo branco do GLB estourava sob a lâmpada
	var top_mat := StandardMaterial3D.new()
	top_mat.albedo_color = Color(0.14, 0.09, 0.055)
	top_mat.roughness = 0.68
	top_mat.metallic = 0.05
	box(Vector3(1.90, 0.006, 0.90), Vector3(0, 0.783, -0.30), top_mat, false)
	prop("armchair", 0.0, -1.18, PI, 0.90, 0.0, true)
	# Não sobrescrever os materiais PBR do asset com uma cor chapada.
	prop("desk_lamp_arm_01", 0.65, -0.55, -0.7, 0.62, 0.792)
	prop_raw("wall_clock", Vector3(-4.18, 2.02, -1.40), -PI / 2.0, 1.35)
	# a14: laptop físico (laptop_lid.gd): base + teclado + tampa com dobradiça real.
	# Fechado em repouso; o E abre a tampa em animação (0,78 s), a tela acende e
	# só então main.open_laptop abre a interface. Arrasto vertical (E + mouse)
	# continua abrindo à mão. HitArea hit_laptop, posição e volume preservados.
	var lid_script: Script = load("res://scripts/interact/laptop_lid.gd")
	var lid: Variant = lid_script.new()
	lid.name = "LaptopLid"
	lid.set("interact_id", "laptop")
	lid.set("state_key", "escritorio/laptop_lid")
	lid.set("display_name", "LAPTOP")
	lid.set("verb", "abrir")
	lid.set("max_angle", deg_to_rad(105.0))
	lid.set("on_activate", func() -> void: main.open_laptop())
	add_child(lid)
	lid.set("position", Vector3(-0.15, 0.786, -0.30))
	var lid_area: Area3D = lid.call("add_hit_area", Vector3(0.55, 0.70, 0.55), Vector3(0.0, 0.30, 0.02))
	lid_area.name = "hit_laptop"
	# almofada de couro escura na mesa: reduz o tampo branco e dá escala aos papéis
	var desk_pad_mat := StandardMaterial3D.new()
	desk_pad_mat.albedo_color = Color(0.09, 0.11, 0.08)
	desk_pad_mat.roughness = 0.92
	box(Vector3(1.18, 0.008, 0.62), Vector3(-0.18, 0.792, -0.18), desk_pad_mat, false)
	prop("binder_notebook", -0.78, -0.10, 0.3, 0.012, 0.792)
	prop("clipboard", 0.60, 0.01, -0.5, 0.021, 0.792)
	prop("stationery", 0.40, -0.02, 0.4, 0.042, 0.792)
	prop("notepads", -0.62, 0.00, -0.2, 0.0055, 0.792)
	# papéis soltos da mesa: um deitado na almofada, à esquerda do laptop, e outro
	# no tampo atrás da almofada (em paisagem). Antes os dois atravessavam a borda
	# da almofada (metade enterrada nela) e o de trás pendurava na beirada do tampo.
	# `y` = 0 porque _put_on_surface() calcula a altura da superfície de baixo.
	var folha_a := _desk_paper(-0.515, 0.0, -0.30, 0.04, Vector2(0.21, 0.297))
	folha_a.name = "papel_mesa_a"
	_put_on_surface(folha_a)
	var folha_b := _desk_paper(-0.62, 0.0, -0.622, PI / 2.0 + 0.04, Vector2(0.21, 0.297))
	folha_b.name = "papel_mesa_b"
	_put_on_surface(folha_b)
	# nota amarela da senha: POEOERR + “tabela do Arquivo” — deitada no tampo
	var yellow := MeshInstance3D.new()
	yellow.name = "nota_amarela"
	var ym := PlaneMesh.new()
	ym.size = Vector2(0.18, 0.12)
	yellow.mesh = ym
	yellow.rotation.y = -0.35
	yellow.position = Vector3(0.52, 0.0, -0.22)
	var ymat := StandardMaterial3D.new()
	ymat.albedo_color = Color(0.78, 0.64, 0.24)
	ymat.roughness = 0.95
	yellow.material_override = ymat
	add_child(yellow)
	_put_on_surface(yellow)
	interact("note_poeoerr", yellow.position + Vector3(0.0, 0.05, 0.0), Vector3(0.22, 0.12, 0.16), "LER A NOTA AMARELA", func() -> void: main.read_poeoerr(), true, -0.35)
	# nota da Glados em cima da mesa: papel amassado VISÍVEL (antes só existia a
	# área de interação — dava para "ler o bilhete" sem ver papel nenhum). Fica
	# DEITADO no tampo, em retrato na proporção do design (0,1485 x 0,21 = 1000 x 1414 px;
	# era um QuadMesh em pé, meio enterrado na mesa e torto 12°), e o interato
	# acompanha o papel.
	var bilhete := MeshInstance3D.new()
	bilhete.name = "bilhete_glados"
	var bmq := PlaneMesh.new()
	bmq.size = Vector2(0.1485, 0.21)
	bilhete.mesh = bmq
	# O papel deitado na mesa é o PRÓPRIO bilhete (design "BILHETE — G. VOLTORN",
	# a mesma imagem que o E abre), não o relatório genérico paper_document.png.
	var bmat := StandardMaterial3D.new()
	var btex := _design_tex_for_title("BILHETE — G. VOLTORN")
	if btex != null:
		bmat = _doc_design_mat(btex)
	else:
		if ResourceLoader.exists("res://assets/textures/paper_document.png"):
			bmat.albedo_texture = load("res://assets/textures/paper_document.png")
		bmat.albedo_color = Color(0.93, 0.90, 0.80)
		bmat.roughness = 0.95
		bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bilhete.material_override = bmat
	bilhete.rotation.y = 0.35
	bilhete.position = Vector3(0.78, 0.0, -0.55)
	add_child(bilhete)
	_put_on_surface(bilhete)
	interact("glados_note", bilhete.position + Vector3(0.0, 0.05, 0.0), Vector3(0.23, 0.12, 0.29), "LER O BILHETE", func() -> void: main.read_glados_note(), true, 0.35)
	# REQUISIÇÃO DE MATERIAL (mesa do Linus) — deitada na almofada, à direita do
	# laptop (antes ficava sobre a borda da almofada e pendurada na frente da mesa)
	doc_flat("requisicao", Vector3(0.235, DESK_PAD_Y + PAPER_LIFT, -0.27), 0.10, Vector3(0.235, DESK_PAD_Y + PAPER_LIFT + 0.05, -0.27), Vector3(0.28, 0.12, 0.35), "LER A REQUISIÇÃO")
	# armário alto de aço no canto (não é cofre)
	_metal_cabinet(-3.45, -2.55, 0.0, "ARMÁRIO")
	# luminária de arquivo acima da frente do armário, para a etiqueta não sumir
	_fixture(Vector3(-3.2, h - 0.10, -2.2), Vector3(0.75, 0.06, 0.20), Color(0.88, 0.78, 0.58))
	_lamp(Vector3(-3.2, h - 0.25, -2.2), Color(1.0, 0.80, 0.58), 1.20, 4.0, true)
	# preenchimento frontal de baixa intensidade: separa o aço da parede sem
	# transformar o canto em um palco (a fonte é o reflexo da luminária)
	_lamp(Vector3(-3.9, 1.62, -1.75), Color(0.78, 0.70, 0.56), 0.85, 2.8, false)
	_lamp(Vector3(-2.55, 1.35, -1.95), Color(0.86, 0.78, 0.62), 0.55, 2.2, false)
	# estante, sofá, cortiça, janela falsa
	prop("wooden_bookshelf_worn", -3.9, 0.0, PI / 2, 2.05, 0.0, true)
	prop("armchair", 3.1, -2.45, -PI / 2, 0.82, 0.0, true)
	prop("bookshelf", 3.95, -1.15, -PI / 2, 2.06, 0.0, true)
	# a estante direita não fica vazia: fileiras na face aberta (-X), apoiadas
	# nos tampos do modelo a 2,06 m: 0,391 / 0,670 / 0,959 / 1,274 / 1,661.
	for row in [[0.391, -0.30], [0.670, 0.26], [0.959, -0.36], [0.959, 0.22], [1.274, 0.02], [1.661, -0.24]]:
		var by: float = row[0]
		var bz: float = -1.15 + float(row[1])
		prop("books", 3.755, bz, -PI / 2.0 + float(row[1]) * 0.06, 0.17, by + 0.003, false)
	# A partitura: folha em retrato (A4) em pé na prateleira de 1,274 m, à
	# direita dos livros (sem sobrepor), encostada no fundo da estante com
	# ~12° de inclinação. Frente e verso como dois quads colados (papel fino).
	var part_tex := "res://assets/props/partitura.png"
	var part_mat := StandardMaterial3D.new()
	part_mat.roughness = 0.96
	if ResourceLoader.exists(part_tex):
		part_mat.albedo_texture = load(part_tex)
	else:
		part_mat.albedo_color = Color(0.84, 0.79, 0.66)
	var back_mat := StandardMaterial3D.new()
	back_mat.albedo_color = Color(0.74, 0.69, 0.56)
	back_mat.roughness = 0.98
	var tilt := deg_to_rad(12.0)
	var part_size := Vector2(0.21, 0.297)
	var part_basis := Basis(Vector3.UP, -PI / 2.0) * Basis(Vector3.RIGHT, -tilt)
	var part_center := Vector3(3.80 + sin(tilt) * part_size.y * 0.5, 1.274 + 0.004 + cos(tilt) * part_size.y * 0.5, -0.78)
	for face in [0, 1]:
		var part_sheet := MeshInstance3D.new()
		var part_quad := QuadMesh.new()
		part_quad.size = part_size
		part_sheet.mesh = part_quad
		part_sheet.material_override = part_mat if face == 0 else back_mat
		var fb := part_basis if face == 0 else part_basis * Basis(Vector3.UP, PI)
		part_sheet.transform = Transform3D(fb, part_center + part_basis.z * (0.0008 if face == 0 else -0.0008))
		add_child(part_sheet)
	interact("partitura", part_center, Vector3(0.45, 0.45, 0.45), "INSPECIONAR A PARTITURA", func() -> void: main.read_partitura())
	prop("vintage_cabinet", 3.55, 1.55, -PI / 2, 1.02, 0.0, true)
	prop("plant", -3.85, 2.55, 0.0, 1.34, 0.0, true)
	prop("security_camera", 4.02, 3.25, -PI / 2, 0.30, 2.25, false)
	# calendário e foto do peixe: papel fosco com moldura, sem painel branco estourado
	var doc_mat := StandardMaterial3D.new()
	doc_mat.albedo_color = Color(0.38, 0.36, 0.29)
	doc_mat.roughness = 0.96
	box(Vector3(0.46, 0.58, 0.020), Vector3(2.5, 1.55, 3.565), _mat_dark_metal, false)
	box(Vector3(0.38, 0.50, 0.022), Vector3(2.5, 1.55, 3.55), doc_mat, false)
	_wall_paper("res://assets/props/calendar.png", Vector3(2.5, 1.55, 3.5385), Vector2(0.366, 0.466), PI, 0.02)
	box(Vector3(0.40, 0.46, 0.020), Vector3(1.85, 1.55, 3.565), _mat_dark_metal, false)
	box(Vector3(0.32, 0.38, 0.022), Vector3(1.85, 1.55, 3.55), doc_mat, false)
	_wall_paper("res://assets/props/fish_photo.png", Vector3(1.85, 1.55, 3.5385), Vector2(0.305, 0.372), PI, -0.02)
	box(Vector3(2.4, 1.65, 0.06), Vector3(-1.1, 1.68, -3.62), _mat_dark_metal, false)
	# quadro de cortiça: painel + fotos pregadas (equipe, mapa riscado, jornal
	# e a foto do peixe no canto)
	box(Vector3(1.9, 1.15, 0.025), Vector3(-1.1, 1.72, -3.56), _mat_wood, false)
	_wall_paper("res://assets/props/cork_team.png", Vector3(-1.62, 2.00, -3.545), Vector2(0.44, 0.33), 0.0, 0.05)
	_wall_paper("res://assets/props/cork_map.png", Vector3(-0.82, 2.03, -3.545), Vector2(0.44, 0.34), 0.0, -0.04)
	_wall_paper("res://assets/props/cork_news.png", Vector3(-1.72, 1.50, -3.545), Vector2(0.30, 0.36), 0.0, -0.03)
	_wall_paper("res://assets/props/fish_photo.png", Vector3(-0.55, 1.47, -3.545), Vector2(0.32, 0.39), 0.0, 0.06)
	var pin_mat := StandardMaterial3D.new()
	pin_mat.albedo_color = Color(0.55, 0.12, 0.09)
	pin_mat.roughness = 0.5
	for pn in [Vector3(-1.62, 2.15, -3.535), Vector3(-0.82, 2.18, -3.535), Vector3(-1.72, 1.665, -3.535), Vector3(-0.55, 1.65, -3.535)]:
		box(Vector3(0.022, 0.022, 0.014), pn, pin_mat, false)
	interact("corkboard", Vector3(-1.25, 1.86, -3.4), Vector3(1.6, 0.84, 0.4), "EXAMINAR O QUADRO", func() -> void: main.read_corkboard())
	# ANOTAÇÃO DO CARLITO: bilhete preso na parte de baixo do quadro
	doc_wall("anotacao_carlito", Vector3(-1.15, 1.28, -3.548), 0.0, Vector3(-1.15, 1.30, -3.34), Vector3(0.34, 0.24, 0.40), "LER A ANOTAÇÃO", true, Vector2(0.30, 0.20))
	# calendário e foto do peixe
	interact("calendar", Vector3(2.5, 1.55, 3.58), Vector3(0.5, 0.55, 0.35), "EXAMINAR O CALENDÁRIO", func() -> void: main.read_calendar())
	interact("fish_photo", Vector3(1.85, 1.55, 3.58), Vector3(0.45, 0.45, 0.35), "EXAMINAR A FOTO", func() -> void: main.read_fish_photo())
	# telefone de discar em uma mesa de apoio pequena, com quatro pernas
	box(Vector3(0.95, 0.06, 0.62), Vector3(1.75, 0.74, 1.30), _mat_wood, true)
	for lx in [-0.38, 0.38]:
		for lz in [-0.24, 0.24]:
			box(Vector3(0.07, 0.72, 0.07), Vector3(1.75 + lx, 0.36, 1.30 + lz), _mat_dark_metal, true)
	box(Vector3(0.84, 0.035, 0.52), Vector3(1.75, 0.43, 1.30), _mat_wood, false)
	# telefone de mesa de bakelite, modelado no lugar do rádio transceptor
	# (F5: o GLB oxygen_Telephone não foi usado — a extração do nó do pack
	# Backrooms devolve AABB deslocada e o mesh caía fora da sala em
	# (-0.27, 0.85, 8.38), acusado pelo diag; o custom fica no lugar).
	var phone_mat := StandardMaterial3D.new()
	phone_mat.albedo_color = Color(0.055, 0.045, 0.035)
	phone_mat.roughness = 0.38
	phone_mat.metallic = 0.08
	box(Vector3(0.28, 0.08, 0.20), Vector3(1.75, 0.81, 1.30), phone_mat, false)
	for cx in [-0.10, 0.10]:
		box(Vector3(0.035, 0.025, 0.14), Vector3(1.75 + cx, 0.858, 1.30), _mat_metal, false)
	var handset := MeshInstance3D.new()
	var handset_mesh := CapsuleMesh.new()
	handset_mesh.radius = 0.038
	handset_mesh.height = 0.36
	handset.mesh = handset_mesh
	handset.material_override = phone_mat
	handset.rotation.z = PI / 2.0
	handset.position = Vector3(1.75, 0.895, 1.30)
	add_child(handset)
	var dial := MeshInstance3D.new()
	var dial_mesh := CylinderMesh.new()
	dial_mesh.top_radius = 0.068
	dial_mesh.bottom_radius = 0.068
	dial_mesh.height = 0.012
	dial_mesh.radial_segments = 16
	dial.mesh = dial_mesh
	dial.material_override = _mat_metal
	dial.position = Vector3(1.75, 0.856, 1.345)
	add_child(dial)
	# R4b: disco giratório físico do telefone (roda de furo; arrastar com E+mouse)
	var pd_script: Script = load("res://scripts/interact/grab_rotary.gd")
	var pd: Variant = pd_script.new()
	pd.name = "PhoneDial"
	pd.set("interact_id", "phone_dial")
	pd.set("state_key", "escritorio/phone_dial")
	pd.set("display_name", "disco do telefone")
	pd.set("verb", "girar")
	pd.set("flat", true)
	pd.set("wheel_radius", 0.062)
	pd.set("wheel_thickness", 0.014)
	pd.set("wheel_color", Color(0.10, 0.08, 0.06))
	pd.set("drag_gain", 0.012)
	add_child(pd)
	pd.set("position", Vector3(1.75, 0.865, 1.345))
	# hit area alongada para a frente: passa na frente da área legada do telefone
	# (hit_phone) só na altura do disco; o prompt "ATENDER / DISCAR" segue acima.
	var pd_area: Area3D = pd.call("add_hit_area", Vector3(0.16, 0.14, 0.50), Vector3(0.0, 0.0, -0.28))
	pd_area.name = "hit_phone_dial"
	interact("phone", Vector3(1.75, 0.96, 1.30), Vector3(0.45, 0.4, 0.42), "ATENDER / DISCAR", func() -> void: main.use_phone())
	# LISTA DE RAMAIS na mesa do telefone, à esquerda do aparelho
	doc_flat("ramais", Vector3(1.375, 0.7725, 1.30), PI / 2.0, Vector3(1.39, 0.82, 1.30), Vector3(0.20, 0.14, 0.32), "LER A LISTA DE RAMAIS", true, Vector2(0.20, 0.28))
	# luz de mesa quente e teto frio
	_lamp(Vector3(1.25, 1.52, -0.55), Color(1.0, 0.68, 0.36), 0.95, 4.2, true)
	_fixture(Vector3(0.0, h - 0.10, 0.0), Vector3(2.2, 0.06, 0.28), Color(0.90, 0.82, 0.64))
	_lamp(Vector3(0, h - 0.25, 0), Color(0.82, 0.78, 0.64), 1.35, 7.5, true)
	_lamp(Vector3(-2.4, 2.0, 2.2), Color(0.58, 0.54, 0.42), 0.70, 4.5, false)
	# luz baixa de leitura sobre o telefone, para o objeto não sumir no escuro
	_lamp(Vector3(1.75, 1.35, 1.30), Color(1.0, 0.82, 0.58), 0.35, 1.6, false)
	# papéis no chão: planos, não cadernos
	_papers_on_floor(1.9, -1.0, 2)
	_papers_on_floor(-1.1, 1.3, 1)
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.35)
	spawn_yaw = 0.0


# As salas abaixo serão preenchidas na segunda passada do capítulo.
func _build_archive() -> void:
	title = "ARQUIVO MORTO"
	objective = "ENCONTRE A CAIXA 13"
	var w := 20.0
	var d := 14.0
	var h := 3.8
	_shell(w, d, h, _mat_concrete_floor, _mat_concrete, _mat_concrete)
	# estantes compactas: quatro corredores, sem asset de porta no meio
	for z in [-4.8, -1.6, 1.6, 4.0]:
		for x in [-6.4, -1.0, 4.4]:
			prop("steel_shelves", x, z, 0.0, 2.6, 0.0, true)
	# caixas e fichários entre as estantes, sem encher os corredores
	# (tampos das estantes de 2,6 m: 0,163 / 0,776 / 1,392 / 2,007 m)
	for z in [-4.75, -1.55, 1.65]:
		for x in [-6.3, -0.9, 4.5]:
			prop("cardboard_box_01", x + 0.25, z, 0.10, 0.34, 0.78, false)
			prop("cardboard_box_01", x + 0.20, z, -0.10, 0.30, 1.395, false)
			prop("binder_notebook", x - 0.28, z + 0.04, 0.25, 0.014, 0.778, false)
	prop("cardboard_box_01", -8.2, 5.2, 0.35, 0.78, 0.0, false)
	prop("cardboard_box_01", -7.4, 5.7, -0.2, 0.58, 0.0, false)
	# mesa de leitura
	box(Vector3(2.8, 0.82, 1.0), Vector3(7.2, 0.41, 0.0), _mat_wood, true)
	box(Vector3(2.9, 0.06, 1.12), Vector3(7.2, 0.86, 0.0), _mat_dark_metal, false)
	prop("binder_notebook", 7.0, -0.1, 0.25, 0.014, 0.891)
	_desk_paper(7.5, 0.892, 0.2, 0.15)
	interact("crypto_table", Vector3(7.9, 0.95, 0.1), Vector3(0.7, 0.35, 0.55), "LER O MANUAL DE CRIPTOGRAFIA", func() -> void: main.read_crypto_table())
	# gaveta do arquivista sob a mesa
	box(Vector3(1.3, 0.26, 0.08), Vector3(7.2, 0.55, 0.53), _mat_dark_metal, false)
	box(Vector3(0.30, 0.045, 0.045), Vector3(7.2, 0.55, 0.59), _gold_material(), false)
	_sign("GAVETA 03", Vector3(7.2, 0.79, 0.575), Vector2(0.90, 0.16), 0.0, ArchiveTokens.BONE)
	# R5: cadeado físico de 7 discos de letras (MINERVA) na frente da gaveta 03;
	# cada disco gira com E+mouse (A–Z) e um Label3D mostra a letra. Substitui o
	# interato que abria o teclado de texto (open_crypto_drawer segue p/ QA/bypass).
	var dwl_script: Script = load("res://scripts/interact/dial_word_lock.gd")
	var dwl: Node3D = dwl_script.new()
	dwl.name = "CryptoDialLock"
	dwl.set("word", "MINERVA")
	dwl.set("id_prefix", "crypto")
	add_child(dwl)
	dwl.position = Vector3(7.2, 0.55, 0.60)
	dwl.connect("unlocked", func() -> void: main.crypto_wheels_unlocked())
	# luminária de mesa: a gaveta precisa de luz própria, não só do teto
	box(Vector3(0.16, 0.035, 0.16), Vector3(6.55, 0.91, 0.35), _mat_metal, false)
	var desk_stem := MeshInstance3D.new()
	var dsm := CylinderMesh.new()
	dsm.top_radius = 0.012
	dsm.bottom_radius = 0.012
	dsm.height = 0.38
	desk_stem.mesh = dsm
	desk_stem.material_override = _mat_metal
	desk_stem.position = Vector3(6.55, 1.12, 0.35)
	add_child(desk_stem)
	var desk_shade := MeshInstance3D.new()
	var dshm := CylinderMesh.new()
	dshm.top_radius = 0.07
	dshm.bottom_radius = 0.19
	dshm.height = 0.17
	desk_shade.mesh = dshm
	desk_shade.material_override = _mat_metal
	desk_shade.position = Vector3(6.55, 1.34, 0.35)
	add_child(desk_shade)
	_lamp(Vector3(6.55, 1.41, 0.35), Color(1.0, 0.84, 0.55), 0.75, 3.8, false)
	# projetor de microfilme e TV/VHS
	# o móvel cobre a TV e o videocassete: nada fica pendurado no ar
	box(Vector3(2.3, 1.3, 0.9), Vector3(7.25, 0.65, -4.4), _mat_dark_metal, true)
	prop("television_02", 7.7, -4.4, 0.0, 0.85, 1.30, false)
	box(Vector3(0.75, 0.22, 0.50), Vector3(6.6, 1.41, -4.4), _mat_dark_metal, false)
	# R5: socket de fita no VCR — aceita qualquer fita com tag fita_vhs; o item
	# fica no inventário (consume_item=false) para play_archive_tape() escolher a nota.
	# HitArea e prompt legados ("COLOCAR UMA FITA") preservados para o QA tape_save.
	var vs_script: Script = load("res://scripts/interact/socket.gd")
	var vs: Variant = vs_script.new()
	vs.name = "VhsSocket"
	vs.set("interact_id", "vhs_player")
	vs.set("state_key", "arquivo/vcr")
	vs.set("display_name", "tocador de fitas")
	vs.set("verb", "examinar")
	vs.set("custom_prompt", "COLOCAR UMA FITA")
	vs.set("accept_tag", "fita_vhs")
	vs.set("consume_item", false)
	add_child(vs)
	vs.set("position", Vector3(6.6, 1.41, -4.3))
	var vs_area: Area3D = vs.call("add_hit_area", Vector3(0.72, 0.46, 0.56), Vector3.ZERO)
	vs_area.name = "hit_vhs_player"
	vs.connect("filled", func(_id: String) -> void: main.play_archive_tape())
	# C7 — FITA 01 picotada: replay dos 7 trechos no VCR/TV do Arquivo.
	interact("fita01_vcr", Vector3(7.55, 1.15, -4.02), Vector3(0.88, 0.74, 0.38),
		"FITA 01 — REPRODUZIR NO VCR (7 TRECHOS)", func() -> void: main.open_fita01_player())
	# caixa 13 no fundo, com selo de cera
	var box13 := Node3D.new()
	# afastada 0,6 m para a esquerda: a estante de (-6,4, -4,8) atravessava a mesa
	box13.position = Vector3(-8.2, 0, -5.4)
	add_child(box13)
	box(Vector3(1.5, 0.95, 1.1), Vector3(0, 0.475, 0), _mat_dark_metal, true, box13)
	box(Vector3(1.52, 0.05, 1.12), Vector3(0, 0.98, 0), _mat_metal, false, box13)
	box(Vector3(0.20, 0.16, 0.03), Vector3(0, 0.60, 0.565), _gold_material(), false, box13)
	_sign("13", Vector3(-8.2, 0.82, -4.835), Vector2(0.42, 0.18), 0.0, ArchiveTokens.AMBER)
	interact("box13", Vector3(-8.2, 0.65, -5.0), Vector3(1.7, 1.2, 1.4), "ABRIR A CAIXA 13", func() -> void: main.open_archive_box())
	# documentos de lore: fichas, logs e memorando
	box(Vector3(2.2, 2.1, 0.06), Vector3(2.0, 1.65, -d * 0.5 + 0.12), _mat_dark_metal, false)
	for i in range(5):
		box(Vector3(0.36, 0.52, 0.012), Vector3(1.2 + i * 0.38, 1.62, -d * 0.5 + 0.16), _mat_paper, false)
	interact("archive_docs", Vector3(2.0, 1.55, -6.64), Vector3(2.2, 1.4, 0.44), "LER OS DOCUMENTOS", func() -> void: main.read_archive_docs())
	# fichas C-11 (Jericó) e C-01 (o primeiro guia) em suportes próprios
	# F6: suporte de ficha em GLB (asy_card_index nativo 0,82×1,277×0,554, no piso)
	AssetLibrary.place(self, "asy_card_index", Vector3(1.35, 0.0, -4.8), 0.0, {"collide": true})
	doc_flat("ficha_c11", Vector3(1.35, 1.2785, -4.8), 0.06, Vector3(1.35, 1.30, -4.84), Vector3(0.84, 0.4, 0.48), "LER A FICHA C-11")
	AssetLibrary.place(self, "asy_card_index", Vector3(-3.6, 0.0, -4.8), 0.0, {"collide": true})
	doc_flat("ficha_c01", Vector3(-3.6, 1.2785, -4.8), -0.05, Vector3(-3.6, 1.30, -4.84), Vector3(0.84, 0.4, 0.48), "LER A FICHA C-01")
	# LOG DO LINUS e ANÁLISE DO EXTERIOR — JERICÓ na mesa de leitura
	doc_flat("log_lynnus", Vector3(6.35, 0.8925, -0.30), 0.10, Vector3(6.35, 0.95, -0.28), Vector3(0.42, 0.16, 0.40), "LER O LOG DO LINUS")
	doc_flat("analise_jerico", Vector3(6.35, 0.8925, 0.30), -0.08, Vector3(6.35, 0.95, 0.30), Vector3(0.42, 0.16, 0.40), "LER A ANÁLISE DO EXTERIOR")
	# caixa de efeitos pessoais (DIÁRIO DO CARLITO — ÚLTIMA PÁGINA) no chão, entre as estantes
	box(Vector3(0.45, 0.32, 0.35), Vector3(-5.15, 0.16, -5.3), _mat_metal, true)
	box(Vector3(0.47, 0.03, 0.37), Vector3(-5.15, 0.335, -5.3), _mat_dark_metal, false)
	box(Vector3(0.06, 0.10, 0.02), Vector3(-5.15, 0.26, -5.115), _gold_material(), false)
	doc_flat("diario_carlito", Vector3(-5.15, 0.353, -5.3), 0.12, Vector3(-5.15, 0.40, -5.22), Vector3(0.52, 0.40, 0.46), "LER A CAIXA DE EFEITOS PESSOAIS", true, Vector2(0.22, 0.30))
	_lamp(Vector3(-5.15, 1.25, -4.85), Color(0.74, 0.86, 0.74), 0.65, 2.8, false)
	# ficha C-13 e C-12 em suportes separados
	AssetLibrary.place(self, "asy_card_index", Vector3(5.8, 0.0, -4.8), 0.0, {"collide": true})
	interact("ficha_c13", Vector3(5.78, 1.30, -4.84), Vector3(0.84, 0.4, 0.48), "LER A FICHA C-13", func() -> void: main.read_subject_file("C-13"))
	# x 2,95 (era 3,5): livre da estante de aço em x=4,4 (que vai até ≈3,75)
	AssetLibrary.place(self, "asy_card_index", Vector3(2.95, 0.0, -4.8), 0.0, {"collide": true})
	interact("ficha_c12", Vector3(2.95, 1.30, -4.8), Vector3(0.9, 0.4, 0.6), "LER A FICHA C-12", func() -> void: main.read_subject_file("C-12"))
	# porta de saída: mesmas molduras do resto da estação
	_door("labirinto", "ARQUIVO MORTO", "VOLTAR AO LABIRINTO", false, "", Vector3(0, 0, d * 0.5), PI)
	# iluminação fluorescente com uma fileira queimada
	for z in [-4.5, 0.0, 4.5]:
		_fixture(Vector3(0, h - 0.06, z), Vector3(2.4, 0.05, 0.18), Color(0.68, 0.86, 0.70) if z != 0.0 else Color(0.30, 0.34, 0.29))
		if z != 0.0:
			_lamp(Vector3(0, h - 0.16, z), Color(0.62, 0.80, 0.66), 1.35, 9.0, true, z == 4.5)
	_lamp(Vector3(7.0, 2.2, 0.0), Color(0.82, 0.70, 0.48), 0.85, 4.5, false)
	# vulto no fundo: uma presença, não um jumpscare
	var s := Node3D.new()
	s.position = Vector3(-2.0, 0, -6.2)
	add_child(s)
	_figure_silhouette(s, _dark_silhouette())
	_lamp(Vector3(-2.0, 1.45, -5.55), Color(0.50, 0.60, 0.52), 0.30, 1.9, false)
	s.visible = bool(Game.get_flag("archive_open", false))
	interact("archive_shadow", Vector3(-2.0, 1.0, -6.2), Vector3(0.8, 2.0, 0.6), "OLHAR", func() -> void:
		main.notify("O vulto está entre as estantes."))
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.35)


## Móbile de berço realista: haste presa na grade, braço, cruzeta, fios e
## cartões com notas (dois numerados: 2 e 5). Gira devagar.
func _nursery_mobile(crib: Vector3) -> void:
	var rail_y := 0.84
	var post_x := crib.x + 0.40
	var post_z := crib.z + 0.27
	var top_y := 1.62
	# grampo na grade + haste vertical
	box(Vector3(0.05, 0.06, 0.05), Vector3(post_x, rail_y + 0.01, post_z), _mat_dark_metal, false)
	box(Vector3(0.016, top_y - rail_y, 0.016), Vector3(post_x, (rail_y + top_y) * 0.5, post_z), _mat_metal, false)
	# braço em L até o centro do berço
	var arm_len := Vector2(post_x - crib.x, post_z - crib.z).length()
	var arm_yaw := atan2(post_x - crib.x, post_z - crib.z)
	box(Vector3(0.014, 0.014, arm_len), Vector3((post_x + crib.x) * 0.5, top_y, (post_z + crib.z) * 0.5), _mat_metal, false, self, arm_yaw)
	# pivô giratório
	var pivot := Node3D.new()
	pivot.name = "NurseryMobile"
	pivot.position = Vector3(crib.x, top_y - 0.03, crib.z)
	add_child(pivot)
	box(Vector3(0.03, 0.05, 0.03), Vector3(0, 0.0, 0), _mat_dark_metal, false, pivot)
	# cruzeta de madeira (dois palitos cruzados)
	box(Vector3(0.56, 0.012, 0.012), Vector3(0, -0.04, 0), _mat_wood, false, pivot)
	box(Vector3(0.012, 0.012, 0.56), Vector3(0, -0.04, 0), _mat_wood, false, pivot)
	var card_mat := StandardMaterial3D.new()
	card_mat.albedo_color = Color(0.78, 0.72, 0.58)
	card_mat.roughness = 0.95
	card_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var thread_mat := StandardMaterial3D.new()
	thread_mat.albedo_color = Color(0.70, 0.68, 0.60)
	thread_mat.roughness = 1.0
	# (posição na cruzeta, comprimento do fio, texto do cartão)
	var hangs := [
		[Vector3(0.26, 0, 0), 0.20, "♪"],
		[Vector3(-0.26, 0, 0), 0.26, "2"],
		[Vector3(0, 0, 0.26), 0.17, "♩"],
		[Vector3(0, 0, -0.26), 0.23, "5"],
		[Vector3(0, 0, 0), 0.32, "♫"],
	]
	for hg in hangs:
		var at: Vector3 = hg[0]
		var ln: float = hg[1]
		box(Vector3(0.003, ln, 0.003), Vector3(at.x, -0.04 - ln * 0.5, at.z), thread_mat, false, pivot)
		var cy := -0.04 - ln - 0.055
		var card := box(Vector3(0.085, 0.11, 0.004), Vector3(at.x, cy, at.z), card_mat, false, pivot)
		card.rotation.y = atan2(at.x, at.z) if at.length() > 0.01 else 0.0
		for face in [1.0, -1.0]:
			var lbl := Label3D.new()
			lbl.text = str(hg[2])
			lbl.font = UiFonts.mono()
			lbl.font_size = 64
			lbl.pixel_size = 0.0011
			lbl.modulate = Color(0.16, 0.10, 0.06) if str(hg[2]) in ["2", "5"] else Color(0.30, 0.22, 0.14)
			lbl.outline_size = 0
			lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
			lbl.double_sided = false
			lbl.position = Vector3(0, 0, 0.0035 * face)
			lbl.rotation.y = 0.0 if face > 0.0 else PI
			card.add_child(lbl)
	var tw := pivot.create_tween().set_loops()
	tw.tween_property(pivot, "rotation:y", TAU, 24.0).from(0.0)


func _build_nursery() -> void:
	title = "ENFERMARIA"
	objective = "RESTAURE A ENERGIA"
	var w := 20.0
	var d := 10.0
	var h := 3.4

	room_size = Vector3(w, h, d)
	room_center = Vector3.ZERO
	# Casca com dois vãos reais: saída sul para o labirinto e leste para as
	# máquinas. A versão anterior usava _shell (só vão sul) e pregava a porta
	# de Máquinas na única saída, deixando a Enfermaria sem volta ao labirinto.
	var t := 0.18
	var door_w := 1.28
	var door_h := 2.30
	var mz := -1.80
	box(Vector3(w, 0.20, d), Vector3(0, -0.10, 0), _mat_tile)
	box(Vector3(w, 0.18, d), Vector3(0, h + 0.09, 0), _mat_concrete)
	box(Vector3(w, h, t), Vector3(0, h * 0.5, -d * 0.5), _mat_green_tile)
	box(Vector3(t, h, d), Vector3(-w * 0.5, h * 0.5, 0), _mat_green_tile)
	# parede leste inteira: sem vão para as Máquinas (cada sala é um andar e a
	# viagem é de elevador; dois elevadores na mesma sala quebravam o painel)
	box(Vector3(t, h, d), Vector3(w * 0.5, h * 0.5, 0), _mat_green_tile)
	# parede sul com vão central para o labirinto
	var south := (w - door_w) * 0.5
	box(Vector3(south, h, t), Vector3(-(door_w * 0.5 + south * 0.5), h * 0.5, d * 0.5), _mat_green_tile)
	box(Vector3(south, h, t), Vector3(door_w * 0.5 + south * 0.5, h * 0.5, d * 0.5), _mat_green_tile)
	box(Vector3(door_w, h - door_h, t), Vector3(0, door_h + (h - door_h) * 0.5, d * 0.5), _mat_green_tile)
	box(Vector3(w, 0.10, 0.045), Vector3(0, 0.05, -d * 0.5 + t * 0.52), _mat_dark_metal, false)
	box(Vector3(w, 0.10, 0.045), Vector3(0, 0.05, d * 0.5 - t * 0.52), _mat_dark_metal, false)
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.35)
	spawn_yaw = 0.0
	# camas de ferro e biombos
	for x in [-7.0, -3.6, 0.0, 3.6]:
		prop("old_bed_frame", x, -3.2, 0.0, 1.15, 0.0, true)
		# biombo em GLB (F3): asy_screen_folding nativo 1,461×1,776×0,341 →
		# 1,5 m de largura × 1,82 m de altura, girado (yaw PI/2) entre os leitos.
		AssetLibrary.place(self, "asy_screen_folding", Vector3(x + 1.2, 0.0, -3.2), PI / 2.0, {"fit": "width", "size": 1.5, "collide": false})
	# berçário ao fundo, 13 berços (F3): GLB asy_bed_crib nativo 1,085×1,05×2,071
	# → fit width 0,98 (largura) = 0,98×0,95×1,87 m ao longo de Z (yaw 0).
	# A 2ª fileira vai de z=1,6 para z=1,78 para as fileiras não se tocarem
	# (1,98 m entre centros > 1,87 m de comprimento).
	for i in range(13):
		var x := -7.2 + (i % 7) * 2.4
		var z := -0.2 if i < 7 else 1.78
		AssetLibrary.place(self, "asy_bed_crib", Vector3(x, 0.0, z), 0.0, {"fit": "width", "size": 0.98, "collide": true})
	# cortina de observação e vidro escuro
	box(Vector3(5.4, 2.4, 0.10), Vector3(5.4, 1.2, -d * 0.5 + 0.12), _mat_glass, false)
	box(Vector3(5.5, 0.12, 0.35), Vector3(5.4, 2.42, -d * 0.5 + 0.20), _mat_dark_metal, false)
	# caixa de música em uma mesa
	box(Vector3(1.6, 0.75, 0.8), Vector3(6.8, 0.38, 1.4), _mat_wood, true)
	box(Vector3(0.56, 0.20, 0.40), Vector3(6.8, 0.85, 1.4), _mat_wood, false)
	for i in range(5):
		var kb := box(Vector3(0.055, 0.025, 0.09), Vector3(6.58 + i * 0.11, 0.96, 1.4), _mat_metal, false)
	interact("music_box", Vector3(6.8, 0.95, 1.4), Vector3(0.7, 0.5, 0.5), "TOCAR A CAIXA DE MÚSICA", func() -> void: main.nursery_music_box())
	# C3 — porta acorrentada do POÇO DE SERVIÇO na parede oeste da Enfermaria:
	# só cede com o cabo de válvula usado como alavanca (leva à escada do andar 6).
	var sh_x := -w * 0.5 + 0.11
	var sh_z := 2.6
	box(Vector3(0.09, 2.10, 1.20), Vector3(sh_x, 1.05, sh_z), _mat_dark_metal, false)
	box(Vector3(0.04, 0.09, 1.25), Vector3(sh_x + 0.07, 1.28, sh_z), _mat_metal, false, self, 0.18)
	box(Vector3(0.04, 0.09, 1.25), Vector3(sh_x + 0.07, 0.86, sh_z), _mat_metal, false, self, -0.14)
	var sh_lbl := Label3D.new()
	sh_lbl.text = "POÇO DE SERVIÇO\nACORRENTADO"
	sh_lbl.font_size = 48
	sh_lbl.pixel_size = 0.0022
	sh_lbl.modulate = Color(0.78, 0.70, 0.48)
	sh_lbl.rotation.y = PI / 2.0
	sh_lbl.position = Vector3(sh_x + 0.12, 2.35, sh_z)
	add_child(sh_lbl)
	var sh_prompt := "FORÇAR A CORRENTE COM O CABO" if Game.has_item("cabo_valvula") else "PORTA ACORRENTADA — EXAMINAR"
	interact("service_shaft", Vector3(sh_x + 0.30, 1.10, sh_z), Vector3(0.55, 1.95, 1.35),
		sh_prompt, func() -> void: main.service_shaft_use())
	# R6: 5 teclas físicas de pressão da caixa de música no frontal da mesa
	# (y 0,68 / z 1,80, abaixo da hit_music_box; o teclado de texto legado continua
	# para o story). Sequência 3-1-4-2-5 → unlocked; tecla errada zera.
	var mbk_script: Script = load("res://scripts/interact/music_box_keys.gd")
	var mbk: Node3D = mbk_script.new()
	mbk.name = "MusicBoxKeys"
	add_child(mbk)
	mbk.position = Vector3(6.8, 0.68, 1.80)
	mbk.connect("unlocked", func() -> void: main.music_box_keys_unlocked())
	mbk.connect("reset", func() -> void: main.notify("A caixa range e para. As teclas voltam."))
	# ETIQUETA DE BERÇO amarrada na grade do último berço (x 4,8 · z 1,6)
	doc_wall("etiqueta_berco", Vector3(4.72, 0.74, 2.72), 0.0, Vector3(4.72, 0.74, 2.84), Vector3(0.34, 0.36, 0.26), "LER A ETIQUETA DE BERÇO", true, Vector2(0.17, 0.13))
	_lamp(Vector3(4.72, 1.35, 2.30), Color(0.92, 0.86, 0.68), 0.55, 2.6, false)
	# móbile de berço preso ao berço do canto (x 4,8 · z -0,2): haste de metal
	# na grade, braço até o centro, cruzeta de madeira, fios e cartões de papel
	# pequenos com notas — os cartões "2" e "5" são as duas últimas notas.
	_nursery_mobile(Vector3(4.8, 0.0, -0.2))
	interact("nursery_mobile", Vector3(4.8, 1.30, -0.2), Vector3(0.9, 0.7, 0.9), "INSPECIONAR O MÓBILE", func() -> void: main.inspect_mobile())
	# posto de enfermagem
	box(Vector3(3.0, 0.95, 0.7), Vector3(-6.2, 0.47, 3.4), _mat_wood, true)
	box(Vector3(3.1, 0.08, 0.8), Vector3(-6.2, 0.99, 3.4), _mat_dark_metal, false)
	interact("med_chart", Vector3(-6.2, 1.05, 3.4), Vector3(3.0, 0.4, 0.6), "LER O QUADRO DE MEDICAÇÃO", func() -> void: main.read_med_chart())
	# quadro de medicação físico no balcão do posto (prancheta + folha)
	box(Vector3(0.38, 0.015, 0.50), Vector3(-6.2, 1.038, 3.42), _mat_dark_metal, false)
	var med_sheet := MeshInstance3D.new()
	var med_qm := QuadMesh.new()
	med_qm.size = Vector2(0.24, 0.33)
	med_sheet.mesh = med_qm
	med_sheet.material_override = _doc_paper_mat()
	med_sheet.rotation.x = -PI / 2.0
	med_sheet.rotation.z = 0.04
	med_sheet.position = Vector3(-6.2, 1.0475, 3.42)
	add_child(med_sheet)
	_doc_nodes["medicacao"] = med_sheet
	# luz prática do posto: sem ela o balcão ficava preto e a prancheta estourava
	_lamp(Vector3(-6.2, 1.85, 3.15), Color(0.95, 0.82, 0.60), 0.85, 3.4, false)
	# urso com etiqueta C-09
	interact("nursery_bear", Vector3(-1.6, 0.35, -3.2), Vector3(0.55, 0.6, 0.45), "EXAMINAR O URSO", func() -> void:
		main.notify("Urso de pelúcia com etiqueta C-09. O pelo está úmido."))
	# Saída de volta ao labirinto (sul) e passagem leste para a Sala de Máquinas.
	_door("labirinto", "LABIRINTO", "VOLTAR AO LABIRINTO", false, "", Vector3(0, 0, d * 0.5), PI)
	# luz fluorescente piscando
	_fixture(Vector3(0, h - 0.06, 0.0), Vector3(2.0, 0.05, 0.20), Color(0.66, 0.88, 0.68))
	_lamp(Vector3(0, h - 0.16, 0.0), Color(0.64, 0.85, 0.66), 1.9, 11.0, true, true)
	_lamp(Vector3(-7.0, 2.3, -3.4), Color(0.46, 0.60, 0.52), 0.6, 5.0, false)
	_lamp(Vector3(8.2, 2.35, -1.8), Color(0.92, 0.82, 0.60), 1.25, 4.2, false)
	_lamp(Vector3(6.8, 1.8, 1.4), Color(0.86, 0.74, 0.48), 0.55, 2.6, false)
	# vulto atrás do vidro
	var s := Node3D.new()
	s.position = Vector3(5.4, 0, -d * 0.5 + 0.45)
	add_child(s)
	_figure_silhouette(s, _dark_silhouette())
	interact("nursery_shadow", Vector3(5.4, 1.0, -4.4), Vector3(3.0, 2.0, 0.6), "OLHAR PELO VIDRO", func() -> void:
		main.notify("O vulto está atrás do vidro."))
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.35)


## C5/CS13 — corredor estreito de madeira (8→9) que termina na porta "QUARTO?":
## paredes com papel de parede infantil (estrelas), maçaneta girando por dentro
## (para quando o jogador chega perto — `_cs13_knob_stopped`), luz quente baixa.
func _build_corredor_calha() -> void:
	title = "CORREDOR"
	objective = "SEGUIR ATÉ A PORTA — QUARTO?"
	var w := 1.9
	var d := 6.2
	var h := 2.35
	_shell(w, d, h, _mat_wood_floor, _mat_wood, _mat_wood, 1.20, 2.05)
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.3)
	spawn_yaw = 0.0
	_cs13_knob_stopped = false
	_cs13_door_pos = Vector3(0, 1.05, -d * 0.5 + 0.16)
	# luz quente de corredor de casa (duas lâmpadas + luminária de teto)
	_lav_lamps = []
	_lav_lamps.append(_lamp(Vector3(0, h - 0.22, 1.35), Color(0.99, 0.84, 0.58), 1.35, 7.5, false, false, 0.35))
	_lav_lamps.append(_lamp(Vector3(0, h - 0.38, -1.75), Color(1.0, 0.82, 0.54), 0.85, 4.8, false, false, 0.35))
	_fixture(Vector3(0, h - 0.10, 1.35), Vector3(0.78, 0.04, 0.15), Color(1.0, 0.88, 0.64), null, 2.4)
	var paper_mat := StandardMaterial3D.new()
	paper_mat.albedo_color = Color(0.60, 0.57, 0.44)   # papel envelhecido (era 0,84: estourava a 0,85 m da lâmpada)
	paper_mat.roughness = 0.96
	# papel de parede infantil nas duas paredes (faixas claras + estrelas)
	for side in [-1.0, 1.0]:
		box(Vector3(0.025, 1.55, 3.6), Vector3(side * (w * 0.5 - 0.105), 1.35, 0.55), paper_mat, false)
		for si in range(4):
			var star := Label3D.new()
			star.text = "★"
			star.font_size = 46
			star.pixel_size = 0.0016
			star.modulate = Color(0.80, 0.62, 0.32)
			star.rotation.y = -PI / 2.0 * side
			star.position = Vector3(side * (w * 0.5 - 0.18), 1.75 - (si % 2) * 0.42, -1.0 + si * 0.85)
			add_child(star)
	# porta no fim do corredor com "QUARTO?" a giz
	box(Vector3(1.06, 2.02, 0.08), Vector3(0, 1.01, -d * 0.5 + 0.14), _mat_wood, true)
	var chalk := Label3D.new()
	chalk.name = "PlacaQuarto"
	chalk.text = "QUARTO?"
	chalk.font_size = 72
	chalk.pixel_size = 0.0024
	chalk.modulate = Color(0.93, 0.91, 0.82)
	chalk.position = Vector3(0, 1.88, -d * 0.5 + 0.21)
	add_child(chalk)
	# maçaneta: pivô que gira por dentro (visível de frente)
	_cs13_knob = Node3D.new()
	_cs13_knob.name = "Cs13Knob"
	_cs13_knob.position = Vector3(0.38, 1.02, -d * 0.5 + 0.22)
	add_child(_cs13_knob)
	var knob_ball := MeshInstance3D.new()
	var ksm := SphereMesh.new()
	ksm.radius = 0.070
	ksm.height = 0.14
	knob_ball.mesh = ksm
	knob_ball.material_override = _mat_metal
	_cs13_knob.add_child(knob_ball)
	var knob_bar := box(Vector3(0.23, 0.035, 0.035), Vector3(0.0, 0.0, 0.02), _mat_metal, false, _cs13_knob)
	knob_bar.name = "Barra"
	interact("cs13_door", Vector3(0, 1.08, -d * 0.5 + 0.62), Vector3(1.15, 1.95, 0.70),
		"ABRIR A PORTA — QUARTO?", func() -> void: main.cs13_door_use())


## C5 — LAVANDERIA (andar 8): sala nova depois da energia. Lençóis pendurados
## numerados 01–05 (falta o 04), máquinas de lavar na parede norte, macacões
## com "JERICÓ" e a máquina com a FITA 02 (interato hit_washer).
func _build_lavanderia() -> void:
	title = "LAVANDERIA"
	objective = "PROCURAR O QUE FALTA NO VARAL"
	var w := 16.0
	var d := 11.0
	var h := 3.4
	_shell(w, d, h, _mat_tile, _mat_concrete, _mat_concrete)
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.4)
	spawn_yaw = 0.0
	# luz fria de lavanderia + uma quente no varal
	_lav_lamps = []
	_lav_lamps.append(_lamp(Vector3(0, h - 0.35, 0.8), Color(0.74, 0.80, 0.78), 1.9, 10.5, true))
	_lav_lamps.append(_lamp(Vector3(-4.5, 2.4, -3.6), Color(0.96, 0.80, 0.50), 1.0, 5.5, false))
	_fixture(Vector3(0, h - 0.12, 0.8), Vector3(1.10, 0.04, 0.16), Color(0.80, 0.86, 0.82), null, 1.6)
	var cloth_mat := StandardMaterial3D.new()
	cloth_mat.albedo_color = Color(0.76, 0.76, 0.70)
	cloth_mat.roughness = 0.95
	var machine_mat := StandardMaterial3D.new()
	machine_mat.albedo_color = Color(0.42, 0.45, 0.44)
	machine_mat.roughness = 0.55
	# varal central: 5 lugares, o 04 está vazio (lençol que falta)
	box(Vector3(w - 2.4, 0.03, 0.03), Vector3(0, 2.65, 0.0), _mat_metal, false)
	var sheet_names := ["01", "02", "03", "", "05"]
	for si in range(5):
		var sx := -4.4 + si * 2.2
		if si == 3:
			var gap_lbl := Label3D.new()
			gap_lbl.text = "04 — FALTA"
			gap_lbl.font_size = 44
			gap_lbl.pixel_size = 0.0018
			gap_lbl.modulate = Color(0.72, 0.30, 0.20)
			gap_lbl.position = Vector3(sx, 2.0, 0.08)
			add_child(gap_lbl)
			continue
		box(Vector3(1.35, 1.55, 0.035), Vector3(sx, 1.86, 0.0), cloth_mat, false)
		var nl := Label3D.new()
		nl.text = sheet_names[si]
		nl.font_size = 56
		nl.pixel_size = 0.0022
		nl.modulate = Color(0.18, 0.16, 0.14)
		nl.position = Vector3(sx, 2.35, 0.05)
		add_child(nl)
	# C5/CS12 — o Drifter de costas, dobrando um lençol atrás do vão vazio do 04
	var dark_cloth := StandardMaterial3D.new()
	dark_cloth.albedo_color = Color(0.032, 0.032, 0.036)
	dark_cloth.roughness = 1.0
	var fold := Node3D.new()
	fold.name = "Dobrador"
	fold.position = Vector3(2.2, 0.0, -2.4)
	add_child(fold)
	_lav_fold = fold
	box(Vector3(0.22, 0.90, 0.26), Vector3(-0.17, 0.45, 0.0), dark_cloth, false, fold)
	box(Vector3(0.22, 0.90, 0.26), Vector3(0.17, 0.45, 0.0), dark_cloth, false, fold)
	box(Vector3(0.62, 1.10, 0.34), Vector3(0.0, 1.05, 0.0), dark_cloth, false, fold)
	_lav_fold_head = Node3D.new()
	_lav_fold_head.position = Vector3(0.0, 1.72, 0.0)
	fold.add_child(_lav_fold_head)
	var head_mi := MeshInstance3D.new()
	var head_sm := SphereMesh.new()
	head_sm.radius = 0.16
	head_sm.height = 0.32
	head_mi.mesh = head_sm
	head_mi.material_override = dark_cloth
	_lav_fold_head.add_child(head_mi)
	_lav_fold_arm_l = Node3D.new()
	_lav_fold_arm_l.position = Vector3(-0.38, 1.52, 0.0)
	fold.add_child(_lav_fold_arm_l)
	box(Vector3(0.14, 0.62, 0.15), Vector3(0.0, -0.29, 0.0), dark_cloth, false, _lav_fold_arm_l)
	_lav_fold_arm_r = Node3D.new()
	_lav_fold_arm_r.position = Vector3(0.38, 1.52, 0.0)
	fold.add_child(_lav_fold_arm_r)
	box(Vector3(0.14, 0.62, 0.15), Vector3(0.0, -0.29, 0.0), dark_cloth, false, _lav_fold_arm_r)
	_lav_fold_cloth = box(Vector3(0.64, 0.025, 0.44), Vector3(0.0, 1.02, -0.30), cloth_mat, false, fold) as MeshInstance3D
	# máquinas de lavar na parede norte
	for mi in range(3):
		var mx := -5.2 + mi * 1.55
		box(Vector3(1.15, 1.25, 0.85), Vector3(mx, 0.63, -d * 0.5 + 0.55), machine_mat, true)
		var door := MeshInstance3D.new()
		var dm := CylinderMesh.new()
		dm.top_radius = 0.28
		dm.bottom_radius = 0.28
		dm.height = 0.06
		door.mesh = dm
		door.material_override = _mat_metal
		door.rotation_degrees = Vector3(90, 0, 0)
		door.position = Vector3(mx, 0.72, -d * 0.5 + 1.00)
		add_child(door)
	var wlbl := Label3D.new()
	wlbl.text = "LAVAR — TAMBOR 02"
	wlbl.font_size = 42
	wlbl.pixel_size = 0.0018
	wlbl.modulate = Color(0.80, 0.72, 0.52)
	wlbl.position = Vector3(-5.2, 1.48, -d * 0.5 + 0.98)
	add_child(wlbl)
	interact("washer", Vector3(-5.2, 0.85, -d * 0.5 + 1.22), Vector3(1.10, 1.20, 0.46),
		"ABRIR A MÁQUINA DE LAVAR", func() -> void: main.open_washer())
	# macacões pendurados com JERICÓ (paredes leste)
	for ji in range(2):
		var jz := -2.2 + ji * 2.6
		box(Vector3(0.05, 1.45, 0.85), Vector3(w * 0.5 - 0.35, 1.75, jz), _mat_fabric, false)
		var jl := Label3D.new()
		jl.text = "JERICÓ"
		jl.font_size = 44
		jl.pixel_size = 0.0017
		jl.modulate = Color(0.55, 0.12, 0.10)
		jl.rotation.y = -PI / 2.0
		jl.position = Vector3(w * 0.5 - 0.44, 2.02, jz)
		add_child(jl)
	var glbl := Label3D.new()
	glbl.text = "LAVANDERIA\nANDAR 8"
	glbl.font_size = 54
	glbl.pixel_size = 0.0020
	glbl.modulate = Color(0.80, 0.74, 0.58)
	glbl.position = Vector3(0, 2.9, -d * 0.5 + 0.12)
	add_child(glbl)
	# C5 — CALHA DE ROUPA na parede oeste: grade com cadeado de 2 dígitos (04,
## o número do lençol que falta no varal); aberta, desce ao corredor do 9.
	var cal_x := -w * 0.5 + 0.14
	var cal_z := -1.4
	box(Vector3(0.10, 1.70, 1.15), Vector3(cal_x, 1.02, cal_z), _mat_dark_metal, false)
	box(Vector3(0.04, 0.08, 1.18), Vector3(cal_x + 0.07, 1.35, cal_z), _mat_metal, false, self, 0.12)
	box(Vector3(0.04, 0.08, 1.18), Vector3(cal_x + 0.07, 0.78, cal_z), _mat_metal, false, self, -0.10)
	var cal_lbl := Label3D.new()
	cal_lbl.text = "CALHA DE ROUPA\n2 DÍGITOS"
	cal_lbl.font_size = 46
	cal_lbl.pixel_size = 0.0020
	cal_lbl.modulate = Color(0.82, 0.72, 0.44)
	cal_lbl.rotation.y = PI / 2.0
	cal_lbl.position = Vector3(cal_x + 0.12, 2.08, cal_z)
	add_child(cal_lbl)
	interact("calha", Vector3(cal_x + 0.34, 1.02, cal_z), Vector3(0.55, 1.70, 1.30),
		"ABRIR A CALHA DE ROUPA", func() -> void: main.open_calha_lock())
	_door("labirinto", "LABIRINTO", "VOLTAR AO LABIRINTO", false, "", Vector3(0, 0, d * 0.5), PI)


## C4 — POÇO DE CARGA: antessala da Sala de Máquinas (andar 6) com 3 luzes de
## etapa apagadas e as três etapas do elevador de carga: disjuntor (alavanca),
## grade pantográfica (fechar) e manivela de partida (3 voltas). Ao completar,
## a plataforma despenca 1 m e segura (flag poco_carga_done).
func _build_poco_carga() -> void:
	title = "POÇO DE CARGA"
	objective = "DESTRAVAR A PLATAFORMA DE CARGA"
	var w := 10.0
	var d := 8.0
	var h := 3.4
	_shell(w, d, h, _mat_concrete_floor, _mat_concrete, _mat_concrete)
	spawn_position = Vector3(0, 0.05, 2.6)
	spawn_yaw = 0.0
	# iluminação industrial fria do poço (duas lâmpadas sem shadow) para o
	# jogador ver a plataforma, a grade, o disjuntor e a manivela
	_lamp(Vector3(-1.8, 2.95, 1.2), Color(0.66, 0.74, 0.68), 2.6, 10.0, true)
	_lamp(Vector3(1.8, 2.95, -0.8), Color(0.72, 0.66, 0.54), 2.0, 9.0, false)
	_lamp(Vector3(0.8, 2.6, 2.4), Color(0.94, 0.80, 0.56), 0.8, 4.0, false)
	# plataforma (piso de metal) no centro-sul
	_poco_platform = Node3D.new()
	_poco_platform.name = "PocoPlatform"
	add_child(_poco_platform)
	box(Vector3(3.4, 0.12, 3.0), Vector3(0, 0.06, 0.6), _mat_dark_metal, false, _poco_platform)
	box(Vector3(0.90, 0.22, 2.90), Vector3(-1.35, 0.22, 0.6), _mat_metal, false, _poco_platform)
	box(Vector3(0.90, 0.22, 2.90), Vector3(1.35, 0.22, 0.6), _mat_metal, false, _poco_platform)
	# grade/guarda-corpo da frente da plataforma (onde a mão da CS11 agarra)
	box(Vector3(3.36, 0.06, 0.06), Vector3(0.0, 0.62, 2.02), _mat_metal, false, _poco_platform)
	box(Vector3(0.06, 0.62, 0.06), Vector3(-1.66, 0.32, 2.02), _mat_metal, false, _poco_platform)
	box(Vector3(0.06, 0.62, 0.06), Vector3(1.66, 0.32, 2.02), _mat_metal, false, _poco_platform)
	for gb in [-1.35, -0.55, 0.20, 1.30]:
		box(Vector3(0.070, 0.56, 0.070), Vector3(gb, 0.33, 2.02), _mat_metal, false, _poco_platform)
	# CS11 — mão do Drifter agarrando a grade (escondida até a descida): palma
	# sobre a barra, quatro dedos caídos na frente (visíveis de quem olha do sul),
	# polegar, punho e manga escura; tudo em caixas grandes para ler no VHS.
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.58, 0.52, 0.45)
	skin.roughness = 0.46
	skin.metallic = 0.04
	var sleeve := StandardMaterial3D.new()
	sleeve.albedo_color = Color(0.025, 0.025, 0.028)
	sleeve.roughness = 0.95
	_cs11_hand = Node3D.new()
	_cs11_hand.name = "Cs11Hand"
	_cs11_hand.visible = false
	add_child(_cs11_hand)
	var h_fore := box(Vector3(0.19, 0.19, 0.58), Vector3(0.85, 0.35, 2.56), sleeve, false, _cs11_hand)
	h_fore.rotation_degrees.x = -34.0
	var h_wrist := box(Vector3(0.15, 0.15, 0.38), Vector3(0.85, 0.53, 2.30), skin, false, _cs11_hand)
	h_wrist.rotation_degrees.x = -34.0
	box(Vector3(0.29, 0.075, 0.18), Vector3(0.85, 0.675, 2.06), skin, false, _cs11_hand)
	for fi in range(4):
		var fx := 0.762 + fi * 0.059
		box(Vector3(0.050, 0.180, 0.060), Vector3(fx, 0.575, 2.065), skin, false, _cs11_hand)
		box(Vector3(0.046, 0.075, 0.050), Vector3(fx, 0.455, 2.065), skin, false, _cs11_hand)
	var th1 := box(Vector3(0.060, 0.150, 0.060), Vector3(0.695, 0.600, 2.085), skin, false, _cs11_hand)
	th1.rotation_degrees.z = -26.0
	# luz extra frontal para a mão aparecer no escuro do poço
	_lamp(Vector3(0.85, 1.55, 3.05), Color(0.98, 0.88, 0.72), 1.25, 3.2, false)
	# parede norte: 3 luzes de etapa + caixa do disjuntor + grade + manivela
	box(Vector3(0.66, 0.86, 0.16), Vector3(-2.6, 1.25, -d * 0.5 + 0.18), _mat_dark_metal, false)
	_poco_breaker_arm = box(Vector3(0.10, 0.42, 0.10), Vector3(-2.6, 1.25, -d * 0.5 + 0.30), _mat_metal, false)
	interact("poco_breaker", Vector3(-2.6, 1.25, -d * 0.5 + 0.55), Vector3(0.62, 0.86, 0.42),
		"ABAIXAR O DISJUNTOR", func() -> void: main.poco_step(1))
	# grade pantográfica
	_poco_gate_node = Node3D.new()
	_poco_gate_node.name = "PocoGate"
	_poco_gate_node.position = Vector3(0.0, 1.05, -d * 0.5 + 0.22)
	add_child(_poco_gate_node)
	box(Vector3(1.30, 1.65, 0.10), Vector3(0, 0, 0), _mat_dark_metal, false, _poco_gate_node)
	for gx in [-0.42, 0.0, 0.42]:
		box(Vector3(0.06, 1.55, 0.05), Vector3(gx, 0, 0.08), _mat_metal, false, _poco_gate_node)
	interact("poco_gate", Vector3(0.0, 1.05, -d * 0.5 + 0.62), Vector3(1.30, 1.70, 0.45),
		"FECHAR A GRADE PANTOGRÁFICA", func() -> void: main.poco_step(2))
	# manivela de partida (3 voltas)
	_poco_crank_node = Node3D.new()
	_poco_crank_node.name = "PocoCrank"
	_poco_crank_node.position = Vector3(2.6, 1.20, -d * 0.5 + 0.24)
	add_child(_poco_crank_node)
	var crank_wheel := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.30
	cm.bottom_radius = 0.30
	cm.height = 0.10
	crank_wheel.mesh = cm
	crank_wheel.material_override = _mat_metal
	crank_wheel.rotation_degrees = Vector3(90, 0, 0)
	_poco_crank_node.add_child(crank_wheel)
	var crank_arm := box(Vector3(0.08, 0.54, 0.08), Vector3(0, 0.18, 0.12), _mat_dark_metal, false, _poco_crank_node)
	crank_arm.rotation.z = 0.0
	interact("poco_crank", Vector3(2.6, 1.20, -d * 0.5 + 0.62), Vector3(0.72, 0.90, 0.42),
		"GIRAR A MANIVELA (3 VOLTAS)", func() -> void: main.poco_step(3))
	# 3 luzes de etapa (apagadas até cada etapa)
	_poco_lights = []
	var lamp_names := ["ETAPA 1\nDISJUNTOR", "ETAPA 2\nGRADE", "ETAPA 3\nMANIVELA"]
	for li in range(3):
		var lx := -0.9 + li * 0.9
		var sph := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.09
		sm.height = 0.18
		sph.mesh = sm
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = Color(0.16, 0.06, 0.05)
		lmat.emission_enabled = true
		lmat.emission = Color(0, 0, 0)
		sph.material_override = lmat
		sph.position = Vector3(lx, 2.62, -d * 0.5 + 0.16)
		add_child(sph)
		_poco_lights.append(sph)
		var nl := Label3D.new()
		nl.text = lamp_names[li]
		nl.font_size = 34
		nl.pixel_size = 0.0017
		nl.modulate = Color(0.72, 0.66, 0.52)
		nl.position = Vector3(lx, 2.30, -d * 0.5 + 0.20)
		add_child(nl)
	interact("poco_platform_action", Vector3(0.0, 0.85, 0.6), Vector3(2.6, 1.0, 2.6),
		"DESCER NA PLATAFORMA", func() -> void: main.poco_descend_use())
	# saída de volta à Sala de Máquinas
	box(Vector3(1.20, 2.10, 0.10), Vector3(0.0, 1.05, d * 0.5 - 0.15), _mat_dark_metal, false)
	interact("poco_exit", Vector3(0.0, 1.10, d * 0.5 - 0.45), Vector3(1.30, 1.90, 0.50),
		"VOLTAR À SALA DE MÁQUINAS", func() -> void: main.exit_poco_carga())
	# C4/CS10 — perseguidor roteirizado (Drifter procedural) no fundo/sul do
	# poço: escondido até a primeira etapa (disjuntor); anda devagar até a
	# plataforma durante ~60 s; para quando a plataforma é destravada.
	var ch_dark := StandardMaterial3D.new()
	ch_dark.albedo_color = Color(0.022, 0.022, 0.026)
	ch_dark.roughness = 1.0
	_poco_chaser = Node3D.new()
	_poco_chaser.name = "Perseguidor"
	_poco_chaser.position = Vector3(0.0, 0.0, d * 0.5 - 0.15)
	_poco_chaser.visible = false
	add_child(_poco_chaser)
	box(Vector3(0.24, 0.95, 0.26), Vector3(-0.18, 0.48, 0.0), ch_dark, false, _poco_chaser)
	box(Vector3(0.24, 0.95, 0.26), Vector3(0.18, 0.48, 0.0), ch_dark, false, _poco_chaser)
	box(Vector3(0.68, 1.18, 0.36), Vector3(0.0, 1.12, 0.0), ch_dark, false, _poco_chaser)
	box(Vector3(0.18, 0.78, 0.20), Vector3(-0.46, 1.22, 0.0), ch_dark, false, _poco_chaser)
	box(Vector3(0.18, 0.78, 0.20), Vector3(0.46, 1.22, 0.0), ch_dark, false, _poco_chaser)
	var ch_head := MeshInstance3D.new()
	var ch_sm := SphereMesh.new()	
	ch_sm.radius = 0.17
	ch_sm.height = 0.34
	ch_head.mesh = ch_sm
	ch_head.material_override = ch_dark
	ch_head.position = Vector3(0.0, 1.86, 0.0)
	_poco_chaser.add_child(ch_head)
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.85, 0.78, 0.60)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(0.70, 0.62, 0.42)
	eye_mat.emission_energy_multiplier = 1.4
	for ex in [-0.065, 0.065]:
		var eye := MeshInstance3D.new()
		var esm := SphereMesh.new()
		esm.radius = 0.028
		esm.height = 0.056
		eye.mesh = esm
		eye.material_override = eye_mat
		eye.position = Vector3(ex, 1.88, -0.16)
		_poco_chaser.add_child(eye)
	poco_apply_state()


## C4/CS10 — inicia a perseguição roteirizada no poço (chamado ao 1º disjuntor).
func poco_start_chase() -> void:
	if _poco_chaser != null and is_instance_valid(_poco_chaser):
		_poco_chaser.visible = true
	_poco_chase_active = true
	_poco_chase_t = 0.0
	_poco_chase_warned = false


## C4/CS10 — a figura para quando a plataforma é destravada/descida começa.
func poco_stop_chase() -> void:
	_poco_chase_active = false
	if _poco_chaser != null and is_instance_valid(_poco_chaser):
		_poco_chaser.visible = false


## C4/CS11 — mostra/esconde a mão escura agarrando a grade da plataforma.
func cs11_show_hand() -> void:
	# repõe a plataforma no nível do piso para a grade e a mão ficarem visíveis
	# (o piso da sala esconde a plataforma se ela afundar abaixo de y=0)
	if _poco_platform != null and is_instance_valid(_poco_platform):
		(_poco_platform as Node3D).position.y = 0.0
	if _cs11_hand != null and is_instance_valid(_cs11_hand):
		_cs11_hand.visible = true


func cs11_hide_hand() -> void:
	if _cs11_hand != null and is_instance_valid(_cs11_hand):
		_cs11_hand.visible = false


## Atualiza as luzes/etapas (chamado ao montar e depois de cada etapa).
func poco_apply_state() -> void:
	var stages := [bool(Game.get_flag("poco_breaker_done", false)), bool(Game.get_flag("poco_gate_done", false)), int(Game.get_flag("poco_crank_steps", 0)) >= 3]
	for i in range(_poco_lights.size()):
		var sph: MeshInstance3D = _poco_lights[i]
		if sph == null or not is_instance_valid(sph):
			continue
		var mat := sph.material_override as StandardMaterial3D
		if mat != null:
			if stages[i]:
				mat.albedo_color = Color(0.45, 0.95, 0.55)
				mat.emission = Color(0.25, 0.80, 0.40)
			else:
				mat.albedo_color = Color(0.16, 0.06, 0.05)
				mat.emission = Color(0, 0, 0)
	if _poco_breaker_arm != null and is_instance_valid(_poco_breaker_arm) and stages[0]:
		(_poco_breaker_arm as Node3D).rotation.x = deg_to_rad(-55.0)
	if _poco_gate_node != null and is_instance_valid(_poco_gate_node) and stages[1]:
		(_poco_gate_node as Node3D).position.y = 2.05
	if _poco_crank_node != null and is_instance_valid(_poco_crank_node):
		var st := clampi(int(Game.get_flag("poco_crank_steps", 0)), 0, 3)
		(_poco_crank_node as Node3D).rotation.z = deg_to_rad(float(st) * 120.0)
	if _poco_platform != null and is_instance_valid(_poco_platform) and stages[0] and stages[1] and stages[2]:
		(_poco_platform as Node3D).position.y = -1.0


func _build_machine_room() -> void:
	title = "SALA DE MÁQUINAS"
	objective = "RESTAURE A ENERGIA"
	var w := 18.0
	var d := 14.0
	var h := 4.4
	_shell(w, d, h, _mat_concrete_floor, _mat_concrete, _mat_concrete)
	_dress_machine_shell(w, d, h)
	# caldeiras: corpo cilíndrico, cintas, flanges, manômetro e chaminé
	var boiler_tints: Array[Color] = [Color(0.18, 0.23, 0.21), Color(0.23, 0.19, 0.15), Color(0.16, 0.21, 0.25)]
	var boiler_names: Array[String] = ["CALDEIRA 1", "CALDEIRA 2", "CALDEIRA 3"]
	var boiler_x: Array[float] = [-6.0, -2.8, 5.4]
	for i in range(3):
		var bx: float = boiler_x[i]
		_machine_tank(bx, -3.8, boiler_tints[i], boiler_names[i])
	# passarela
	# F4: passarela em GLB (mrf_st_catwalk_4m nativo 4,0×1,322×1,306, deck +
	# guarda-corpo) em 3 módulos de 4 m; a caixa 13×0,12×1,6 continua invisível
	# como piso de colisão. mrf_st_railing_4m não é necessário (o catwalk já
	# traz o guarda-corpo na própria altura de 1,322 m).
	var cw_mesh := box(Vector3(13.0, 0.12, 1.6), Vector3(-1.0, 2.45, 1.6), _mat_metal, true)
	cw_mesh.visible = false
	for cx in [-5.0, -1.0, 3.0]:
		AssetLibrary.place(self, "mrf_st_catwalk_4m", Vector3(cx, 2.39, 1.6), 0.0, {"collide": false})
	for x in [-7.0, -3.5, 0.0, 3.5, 6.5]:
		# postes, não paredes de 1,6 m: os antigos blocos ocultavam as válvulas
		box(Vector3(0.12, 2.45, 0.12), Vector3(x, 1.22, 1.6), _mat_dark_metal, true)
	# painel de fusíveis: armário com porta, bornes, cabos e indicadores
	_machine_fuse_panel()
	# C2/E1 — PLANTA DO ANDAR 6 na parede ao lado do painel: placa + 3 marcas
	# a lápis nas células salvas em Game.run.fuse_cells. Lê pelo interato E.
	var bp_cells: Array = Game.run.get("fuse_cells", []) if Game.run.get("fuse_cells", []) is Array else []
	box(Vector3(1.05, 0.72, 0.025), Vector3(4.45, 1.55, -2.185), _mat_dark_metal, false)
	# QA diag — pernas de apoio da placa da planta até o piso (não flutuar)
	box(Vector3(0.05, 1.58, 0.05), Vector3(4.05, 0.79, -2.20), _mat_dark_metal, false)
	box(Vector3(0.05, 1.58, 0.05), Vector3(4.85, 0.79, -2.20), _mat_dark_metal, false)
	box(Vector3(0.86, 0.04, 0.06), Vector3(4.45, 0.78, -2.20), _mat_dark_metal, false)
	var bp_lbl := Label3D.new()
	bp_lbl.text = "PLANTA — ANDAR 6\nCANDELAÇÃO / CALDEIRA"
	bp_lbl.font_size = 40
	bp_lbl.pixel_size = 0.0017
	bp_lbl.modulate = Color(0.78, 0.72, 0.56)
	bp_lbl.position = Vector3(4.45, 1.82, -2.160)
	add_child(bp_lbl)
	var mark_mat := StandardMaterial3D.new()
	mark_mat.albedo_color = Color(0.62, 0.12, 0.08)
	mark_mat.emission_enabled = true
	mark_mat.emission = Color(0.45, 0.08, 0.05)
	if bp_cells.size() == 3:
		for bi in range(3):
			var bc: Variant = bp_cells[bi]
			if not (bc is Array) or (bc as Array).size() < 2:
				continue
			var br := int((bc as Array)[0])
			var bco := int((bc as Array)[1])
			var mx := 4.45 - 0.38 + (float(bco) / 34.0) * 0.76
			var my := 1.76 - (float(br) / 25.0) * 0.52
			var mk := box(Vector3(0.05, 0.05, 0.012), Vector3(mx, my, -2.165), mark_mat, false)
			mk.name = "BlueprintMark%d" % (bi + 1)
	interact("machine_blueprint", Vector3(4.45, 1.55, -2.12), Vector3(1.05, 0.74, 0.30),
		"LER A PLANTA DO ANDAR 6", func() -> void: main.read_machine_blueprint())
	# R2: três sockets físicos de fusível na frente do painel (WorldState
	# maquinas/fuse_slot_0..2 — mesmas chaves da migração das flags antigas).
	if main != null:
		main.machine_sockets = []
	for fi in range(3):
		var sk_script: Script = load("res://scripts/interact/socket.gd")
		var sk: Variant = sk_script.new()
		sk.name = "FuseSocket%d" % fi
		sk.set("interact_id", "fuse_slot_%d" % fi)
		sk.set("state_key", "maquinas/fuse_slot_%d" % fi)
		sk.set("display_name", "fusível %d" % (fi + 1))
		sk.set("verb", "encaixar")
		sk.set("requires_item", "fusivel_%d" % (fi + 1))
		sk.set("accept_tag", "fusivel")
		add_child(sk)
		# encostado na frente do disjuntor (face -2,508): base 0,10 de fundo → z -2,458
		sk.set("position", Vector3(6.88 + fi * 0.62, 1.55, -2.458))
		var sk_area: Area3D = sk.call("add_hit_area", Vector3(0.52, 0.72, 0.42), Vector3.ZERO)
		sk_area.name = "hit_fuse_slot_%d" % fi
		var fi_cap := fi
		sk.connect("filled", func(_id: String) -> void: main.machine_socket_filled(fi_cap))
		if main != null:
			main.machine_sockets.append(sk)
	# R2: alavanca geral ao lado do painel (estado próprio no WorldState)
	var lv_script: Script = load("res://scripts/interact/button_lever.gd")
	var lv: Variant = lv_script.new()
	lv.name = "MachineLever"
	lv.set("interact_id", "maq_lever")
	lv.set("state_key", "maquinas/lever")
	lv.set("display_name", "alavanca geral")
	lv.set("verb", "acionar")
	add_child(lv)
	lv.set("position", Vector3(8.55, 1.25, -2.42))
	var lv_area: Area3D = lv.call("add_hit_area", Vector3(0.48, 0.9, 0.45), Vector3.ZERO)
	lv_area.name = "hit_maq_lever"
	lv.connect("toggled", func(on: bool) -> void: main.machine_lever_toggled(on))
	# luz do gerador (apagada até a ordem certa das válvulas)
	var gen_light := OmniLight3D.new()
	gen_light.name = "GeneratorLight"
	gen_light.position = Vector3(7.4, 2.05, -1.95)
	gen_light.light_color = Color(0.45, 0.85, 0.55)
	gen_light.light_energy = 0.06
	gen_light.omni_range = 3.4
	add_child(gen_light)
	if main != null:
		main.machine_gen_light = gen_light
	# ORDEM DE SERVIÇO — TURNO DA NOITE: placa ao lado do painel de fusíveis
	box(Vector3(0.40, 0.52, 0.025), Vector3(5.62, 1.50, -2.185), _mat_dark_metal, false)
	# R2: recuado de x 6,28 para 5,62 — em 6,28 a área do papel cruzava a
	# mira de quem ia enfiar os fusíveis no socket 0 (QA via "LER A ORDEM...")
	doc_wall("ordem_servico", Vector3(5.62, 1.50, -2.168), 0.0, Vector3(5.62, 1.50, -2.02), Vector3(0.38, 0.56, 0.34), "LER A ORDEM DE SERVIÇO", true, Vector2(0.32, 0.44))
	# bancada do maquinista + CADERNO DO MAQUINISTA
	box(Vector3(1.5, 0.80, 0.70), Vector3(6.9, 0.40, 0.9), _mat_dark_metal, true)
	box(Vector3(1.56, 0.06, 0.76), Vector3(6.9, 0.83, 0.9), _mat_wood, true)
	box(Vector3(0.32, 0.03, 0.44), Vector3(6.90, 0.875, 0.9), _mat_dark_metal, false)
	doc_flat("caderno_maquinista", Vector3(6.90, 0.8925, 0.9), 0.15, Vector3(6.90, 0.98, 0.9), Vector3(0.42, 0.22, 0.50), "LER O CADERNO DO MAQUINISTA", true, Vector2(0.24, 0.32))
	_lamp(Vector3(6.90, 1.95, 0.9), Color(0.95, 0.82, 0.60), 0.60, 2.8, false)
	# três válvulas: C vermelha, A azul, B amarela; a ordem do enigma é C-A-B
	for spec in [[-6.5, -1.5, "C", Color(0.62, 0.12, 0.08)], [-3.8, -1.5, "A", Color(0.10, 0.26, 0.48)], [-1.1, -1.5, "B", Color(0.58, 0.45, 0.10)]]:
		var x: float = spec[0]
		var z: float = spec[1]
		var nm: String = spec[2]
		var col: Color = spec[3]
		_machine_valve(x, z, nm, col)
		# R2: volante físico (grab_rotary) no lugar do interato solto; o
		# clique curto de E completa uma volta e o arrasto gira com o mouse.
		var rv_script: Script = load("res://scripts/interact/grab_rotary.gd")
		var rv: Variant = rv_script.new()
		rv.name = "ValveReal" + nm
		rv.set("interact_id", "valve_" + nm)
		rv.set("state_key", "maquinas/valve_" + nm)
		rv.set("display_name", "válvula " + nm)
		rv.set("verb", "girar")
		rv.set("wheel_color", col)
		rv.set("wheel_radius", 0.36)
		add_child(rv)
		rv.set("position", Vector3(x, 1.45, z + 0.40))
		var rv_area: Area3D = rv.call("add_hit_area", Vector3(0.86, 0.96, 0.5), Vector3.ZERO)
		rv_area.name = "hit_valve_" + nm
		var vnm: String = nm
		var rv_ref: Variant = rv
		rv.connect("turned", func(_ang: float) -> void: main.valve_real_submit(vnm, rv_ref))
		if main != null:
			main.machine_valves[vnm] = rv
	# elevador de carga: aço galvanizado, moldura, grade e sinalização física
	var ez := -d * 0.5 + 0.18
	var gate_mat := StandardMaterial3D.new()
	gate_mat.albedo_color = Color(0.36, 0.39, 0.35)
	gate_mat.metallic = 0.42
	gate_mat.roughness = 0.48
	var gate_hazard := StandardMaterial3D.new()
	gate_hazard.albedo_color = Color(0.54, 0.36, 0.055)
	gate_hazard.metallic = 0.25
	gate_hazard.roughness = 0.60
	# R2: porta pantográfica — duas folhas que deslizam para os lados
	var leaf_l := Node3D.new()
	var leaf_r := Node3D.new()
	for li in range(2):
		var leaf: Node3D = leaf_l if li == 0 else leaf_r
		leaf.name = "FreightLeafL" if li == 0 else "FreightLeafR"
		add_child(leaf)
		var cx0 := -0.6 if li == 0 else 0.6
		leaf.position = Vector3(cx0, 0.0, 0.0)
		leaf.set_meta("closed_x", cx0)
		box(Vector3(1.19, 2.76, 0.07), Vector3(0.0, 1.40, ez), _mat_dark_metal, false, leaf)
		for rib in range(2):
			box(Vector3(1.10, 0.05, 0.09), Vector3(0.0, 0.80 + rib * 1.1, ez + 0.03), gate_mat, false, leaf)
		box(Vector3(0.05, 2.62, 0.10), Vector3((0.57 if li == 0 else -0.57), 1.40, ez + 0.02), gate_mat, false, leaf)
	if main != null:
		main.freight_doors = [leaf_l, leaf_r]
		main.freight_door_open = false
		if bool(Game.get_flag("valves_done", false)):
			main.call_deferred("open_freight_doors", true)
	for sx: float in [-1.0, 1.0]:
		box(Vector3(0.14, 2.8, 0.20), Vector3(sx * 1.18, 1.4, ez + 0.03), gate_mat, false)
	box(Vector3(2.55, 0.16, 0.20), Vector3(0, 2.84, ez + 0.03), gate_mat, false)
	box(Vector3(2.55, 0.08, 0.26), Vector3(0, 0.05, ez + 0.06), gate_mat, false)
	for i in range(6):
		box(Vector3(2.2, 0.035, 0.035), Vector3(0, 0.25 + i * 0.44, ez + 0.08), gate_mat, false)
	for gx: float in [-0.52, 0.0, 0.52]:
		box(Vector3(0.035, 2.45, 0.035), Vector3(gx, 1.4, ez + 0.08), gate_mat, false)
	box(Vector3(2.2, 0.10, 0.035), Vector3(0, 0.18, ez + 0.10), gate_hazard, false)
	_sign("CARGA", Vector3(0, 2.64, ez + 0.18), Vector2(0.82, 0.18), 0.0, ArchiveTokens.AMBER)
	interact("freight", Vector3(0, 1.2, ez + 0.4), Vector3(2.2, 2.2, 0.8), "ENTRAR NO ELEVADOR DE CARGA", func() -> void: main.freight_elevator())
	# C4 — porta do POÇO DE CARGA (antessala nova da Sala de Máquinas) na parede oeste
	box(Vector3(0.10, 2.15, 1.25), Vector3(-w * 0.5 + 0.12, 1.08, 3.6), _mat_dark_metal, false)
	var pc_lbl := Label3D.new()
	pc_lbl.text = "POÇO DE CARGA"
	pc_lbl.font_size = 52
	pc_lbl.pixel_size = 0.0022
	pc_lbl.modulate = Color(0.82, 0.72, 0.44)
	pc_lbl.rotation.y = PI / 2.0
	pc_lbl.position = Vector3(-w * 0.5 + 0.20, 2.35, 3.6)
	add_child(pc_lbl)
	interact("poco_carga_door", Vector3(-w * 0.5 + 0.42, 1.12, 3.6), Vector3(0.55, 1.95, 1.35),
		"ENTRAR NO POÇO DE CARGA", func() -> void: main.enter_poco_carga())
	# chão/fosso e vapor
	for i in range(4):
		var p := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(randf_range(0.4, 1.3), randf_range(0.4, 1.0))
		p.mesh = pm
		# não nascer sob a pegada das caldeiras (colisão 2,2×2,0 em z -3,8):
		# poça sob o corpo sólido faz o QA planes acusar altura inválida
		var px := randf_range(-6.0, 6.0)
		var pz := randf_range(-4.0, 5.0)
		var tries := 0
		while tries < 16:
			var near_bx := absf(px + 6.0) < 1.45 or absf(px + 2.8) < 1.45 or absf(px - 5.4) < 1.45
			if not (near_bx and absf(pz + 3.8) < 1.35):
				break
			px = randf_range(-6.0, 6.0)
			pz = randf_range(-4.0, 5.0)
			tries += 1
		p.position = Vector3(px, 0.012, pz)
		var steam := StandardMaterial3D.new()
		steam.albedo_color = Color(0.30, 0.37, 0.35, 0.25)
		steam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		steam.emission_enabled = true
		steam.emission = Color(0.22, 0.28, 0.26)
		steam.emission_energy_multiplier = 0.2
		p.material_override = steam
		add_child(p)
	# luz vermelha de emergência
	_lamp(Vector3(0, h - 0.7, 0), Color(0.82, 0.18, 0.10), 1.55, 10.0, true, true)
	_lamp(Vector3(5.4, 1.0, -3.8), Color(0.60, 0.20, 0.12), 0.65, 4.0, false)
	_lamp(Vector3(-4.0, 3.3, 1.6), Color(0.45, 0.58, 0.62), 0.75, 5.0, false)
	# fluorescente frio central: evita depender só da luz vermelha
	_fixture(Vector3(0, h - 0.12, 0), Vector3(2.8, 0.05, 0.20), Color(0.60, 0.70, 0.66), null, 1.15)
	_lamp(Vector3(0, h - 0.25, 0), Color(0.62, 0.73, 0.68), 0.95, 10.0, false)
	# luzes práticas: banco de válvulas, painel, passarela e caldeira central
	_fixture(Vector3(-3.8, h - 0.34, -1.15), Vector3(2.6, 0.06, 0.16), Color(0.88, 0.77, 0.55), null, 1.55)
	_lamp(Vector3(-3.8, h - 0.46, -1.15), Color(0.92, 0.80, 0.58), 2.05, 9.0, false)
	_fixture(Vector3(7.35, h - 0.28, -1.80), Vector3(0.95, 0.06, 0.16), Color(0.94, 0.80, 0.58), null, 1.35)
	_lamp(Vector3(7.35, h - 0.40, -1.65), Color(0.94, 0.80, 0.58), 1.45, 6.0, false)
	_fixture(Vector3(-1.0, h - 0.20, 2.7), Vector3(1.5, 0.05, 0.12), Color(0.64, 0.76, 0.68), null, 1.15)
	_lamp(Vector3(-1.0, h - 0.32, 2.7), Color(0.58, 0.72, 0.66), 1.00, 8.0, false)
	_fixture(Vector3(-2.8, h - 0.24, -2.8), Vector3(0.90, 0.05, 0.14), Color(0.88, 0.78, 0.56), null, 1.0)
	_lamp(Vector3(-2.8, h - 0.38, -2.8), Color(0.92, 0.78, 0.55), 0.90, 6.0, false)
	# luz de serviço do elevador de carga
	_fixture(Vector3(0, h - 0.30, -5.20), Vector3(1.20, 0.05, 0.14), Color(0.82, 0.74, 0.56), null, 1.05)
	_lamp(Vector3(0, h - 0.44, -5.20), Color(0.86, 0.72, 0.50), 0.90, 5.5, false)
	# preenchimento baixo dentro do vão: revela a grade sem lavar a sala
	_lamp(Vector3(0, 1.40, -6.15), Color(0.82, 0.66, 0.46), 1.60, 3.0, false)
	_fixture(Vector3(0, 0.14, -6.56), Vector3(1.55, 0.035, 0.06), Color(0.62, 0.52, 0.38), null, 0.80)
	# preenchimento local de leitura: painel aberto, banco de válvulas e etiqueta da caldeira
	_lamp(Vector3(7.45, 1.98, -1.70), Color(0.92, 0.82, 0.62), 1.15, 2.4, false)
	_lamp(Vector3(-3.8, 1.55, -0.10), Color(0.90, 0.72, 0.45), 0.55, 3.0, false)
	_lamp(Vector3(-2.8, 2.15, -1.55), Color(0.88, 0.74, 0.52), 0.55, 2.6, false)
	_door("labirinto", "LABIRINTO", "VOLTAR AO LABIRINTO", false, "", Vector3(0, 0, d * 0.5), PI)
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.35)


func _machine_cyl(radius: float, height: float, pos: Vector3, mat: Material, parent: Node3D = null, rot: Vector3 = Vector3.ZERO, segments := 20) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = segments
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	var host: Node3D = self
	if parent != null:
		host = parent
	host.add_child(mi)
	return mi


func _dress_machine_shell(w: float, d: float, h: float) -> void:
	# Casca industrial: pé-direito alto, pilastras, vigas e tubulação aparente.
	var pipe_finish := StandardMaterial3D.new()
	pipe_finish.albedo_color = Color(0.27, 0.29, 0.27)
	pipe_finish.metallic = 0.58
	pipe_finish.roughness = 0.40
	var rail_finish := StandardMaterial3D.new()
	rail_finish.albedo_color = Color(0.31, 0.33, 0.30)
	rail_finish.metallic = 0.50
	rail_finish.roughness = 0.48
	var grate_finish := StandardMaterial3D.new()
	grate_finish.albedo_color = Color(0.22, 0.23, 0.21)
	grate_finish.metallic = 0.62
	grate_finish.roughness = 0.45
	var hazard_finish := StandardMaterial3D.new()
	hazard_finish.albedo_color = Color(0.54, 0.36, 0.055)
	hazard_finish.metallic = 0.28
	hazard_finish.roughness = 0.58
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			box(Vector3(0.28, h, 0.28), Vector3(sx * (w * 0.5 - 0.17), h * 0.5, sz * (d * 0.5 - 0.17)), _mat_dark_metal, false)
	for z: float in [-4.7, 0.0, 4.7]:
		box(Vector3(w - 0.34, 0.18, 0.30), Vector3(0, h - 0.14, z), _mat_dark_metal, false)
	# rodapé metálico e juntas de concretagem
	box(Vector3(w - 0.40, 0.22, 0.12), Vector3(0, 0.11, -d * 0.5 + 0.19), _mat_dark_metal, false)
	box(Vector3(w - 0.40, 0.22, 0.12), Vector3(0, 0.11, d * 0.5 - 0.19), _mat_dark_metal, false)
	box(Vector3(0.12, 0.22, d - 0.40), Vector3(-w * 0.5 + 0.19, 0.11, 0), _mat_dark_metal, false)
	box(Vector3(0.12, 0.22, d - 0.40), Vector3(w * 0.5 - 0.19, 0.11, 0), _mat_dark_metal, false)
	for y: float in [1.25, 2.65]:
		box(Vector3(w - 0.44, 0.022, 0.018), Vector3(0, y, -d * 0.5 + 0.125), _mat_dark_metal, false)
	# tubulação de teto; ramais antigos removidos para não atravessar o domo
	_machine_cyl(0.17, w - 1.20, Vector3(0, h - 0.36, -d * 0.5 + 0.50), pipe_finish, null, Vector3(0, 0, PI / 2.0), 24)
	_machine_cyl(0.11, w - 1.20, Vector3(0, h - 0.62, -d * 0.5 + 0.50), pipe_finish, null, Vector3(0, 0, PI / 2.0), 24)
	for px: float in [-7.0, -3.5, 0.0, 3.5, 7.0]:
		_machine_cyl(0.045, 0.56, Vector3(px, h - 0.76, -d * 0.5 + 0.50), pipe_finish)
	# guarda-corpo e piso grelha da passarela
	for side: float in [-1.0, 1.0]:
		var zr: float = 1.6 + side * 0.74
		for px: float in [-7.0, -3.5, 0.0, 3.5, 5.0]:
			box(Vector3(0.06, 0.92, 0.06), Vector3(px, 2.96, zr), rail_finish, false)
		box(Vector3(13.0, 0.05, 0.05), Vector3(-1.0, 3.42, zr), hazard_finish, false)
		box(Vector3(13.0, 0.04, 0.04), Vector3(-1.0, 2.88, zr), rail_finish, false)
	for i in range(23):
		var gx := -7.0 + i * 0.55
		box(Vector3(0.045, 0.025, 1.50), Vector3(gx, 2.52, 1.6), grate_finish, false)
	# ralo central, grade e manchas de óleo
	var drain_mat := StandardMaterial3D.new()
	drain_mat.albedo_color = Color(0.035, 0.040, 0.038)
	drain_mat.metallic = 0.65
	drain_mat.roughness = 0.44
	_machine_cyl(0.42, 0.025, Vector3(0.6, 0.012, 3.6), drain_mat)
	for i in range(5):
		box(Vector3(0.62, 0.020, 0.030), Vector3(0.6, 0.030, 3.30 + i * 0.12), _mat_metal, false)
	for spec in [[-2.0, 2.4, 1.3, 0.65, -0.22], [3.4, 0.6, 0.9, 0.50, 0.36], [0.8, -1.0, 0.75, 0.45, -0.45]]:
		var ox: float = spec[0]
		var oz: float = spec[1]
		var ow: float = spec[2]
		var oh: float = spec[3]
		var orot: float = spec[4]
		var oil := MeshInstance3D.new()
		var om := PlaneMesh.new()
		om.size = Vector2(ow, oh)
		oil.mesh = om
		oil.rotation.y = orot
		oil.position = Vector3(ox, 0.018, oz)
		var omat := StandardMaterial3D.new()
		omat.albedo_color = Color(0.035, 0.030, 0.024, 0.42)
		omat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		omat.roughness = 0.26
		omat.metallic = 0.22
		oil.material_override = omat
		add_child(oil)
	# grade de ventilação na parede oeste
	box(Vector3(0.08, 1.20, 1.80), Vector3(-w * 0.5 + 0.14, 1.75, -4.8), _mat_dark_metal, false)
	for i in range(6):
		box(Vector3(0.05, 0.035, 1.50), Vector3(-w * 0.5 + 0.19, 1.28 + i * 0.16, -4.8), _mat_metal, false)
	# leito de cabos na parede leste
	box(Vector3(0.16, 0.10, 8.0), Vector3(w * 0.5 - 0.28, 3.35, 0.5), _mat_dark_metal, false)
	for cz: float in [-3.0, -1.0, 1.0, 3.0, 5.0]:
		box(Vector3(0.32, 0.06, 0.06), Vector3(w * 0.5 - 0.34, 3.28, cz), _mat_metal, false)


func _machine_tank(x: float, z: float, tint: Color, label: String) -> void:
	# F4: caldeira em GLB. Mantém o StaticBody3D invisível 2,2×2,6×2,0 da
	# caldeira antiga; mrf_lab_containment_tank nativo 1,595×2,847×1,987 →
	# fit height 2,6 (escala 0,913): 1,46×2,60×1,81 m, base no piso.
	var col := StaticBody3D.new()
	col.name = "BoilerCollision_" + label
	col.position = Vector3(x, 1.30, z)
	add_child(col)
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 2.6, 2.0)
	var hit := CollisionShape3D.new()
	hit.shape = shape
	col.add_child(hit)
	AssetLibrary.place(self, "mrf_lab_containment_tank", Vector3(x, 0.0, z), 0.0, {"fit": "height", "size": 2.6, "collide": false})
	# placa física com o nome da caldeira, rente à frente do tanque (z+1,02 → +0,93)
	_sign(label, Vector3(x, 2.12, z + 0.93), Vector2(0.64, 0.16), 0.0, ArchiveTokens.BONE)


func _machine_valve(x: float, z: float, nm: String, col: Color) -> void:
	var base_mat: Material = _mat_dark_metal
	var metal: Material = _mat_metal
	# base preserva a área de colisão antiga
	box(Vector3(0.90, 1.20, 0.70), Vector3(x, 0.60, z), base_mat, true)
	box(Vector3(1.02, 0.08, 0.82), Vector3(x, 1.22, z), metal, false)
	_machine_cyl(0.13, 1.35, Vector3(x, 1.62, z), metal)
	for fy in [1.16, 2.15]:
		_machine_cyl(0.22, 0.06, Vector3(x, fy, z), metal)
	_machine_cyl(0.26, 0.38, Vector3(x, 1.48, z), metal)
	# volante colorido: mantém C vermelho, A azul, B amarelo
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = col
	wmat.metallic = 0.60
	wmat.roughness = 0.38
	_machine_cyl(0.105, 0.10, Vector3(x, 1.45, z + 0.40), metal, null, Vector3(PI / 2.0, 0, 0))
	# tubo de derivação atrás do pedestal
	_machine_cyl(0.09, 0.80, Vector3(x, 1.10, z - 0.68), metal, null, Vector3(PI / 2.0, 0, 0))
	# etiqueta física A/B/C
	_sign(nm, Vector3(x, 1.95, z + 0.38), Vector2(0.34, 0.17), 0.0, ArchiveTokens.BONE)


func _machine_fuse_panel() -> void:
	# F4: três disjuntores GLB (mrf_gp_breaker_panel nativo 0,511×1,984×0,225)
	# substituem o armário procedural; o interato `fuse_panel` (área 1,70×1,70
	# em x 7,58 / z -2,28) e a placa FUSÍVEIS continuam nos mesmos lugares.
	for i in range(3):
		AssetLibrary.place(self, "mrf_gp_breaker_panel", Vector3(7.5 - 0.62 + i * 0.62, 0.74, -2.60), 0.0, {"fit": "height", "size": 1.62, "collide": false})
	# chapa de fundo e moldura metálica discretas, na posição do armário antigo
	box(Vector3(1.92, 1.86, 0.05), Vector3(7.5, 1.56, -2.72), _mat_dark_metal, false)
	box(Vector3(1.96, 0.07, 0.24), Vector3(7.5, 2.44, -2.60), _mat_metal, false)
	box(Vector3(1.96, 0.07, 0.24), Vector3(7.5, 0.68, -2.60), _mat_metal, false)
	_sign("FUSÍVEIS", Vector3(7.5, 2.60, -2.50), Vector2(0.90, 0.18), 0.0, ArchiveTokens.AMBER)


## R6: parede secreta desliza para dentro e para o lado (0,9 s) antes de entrar
## na Crisálida; WorldState quarto/secret_wall {open: true}.
func _open_secret_wall(panel: Node3D) -> void:
	if _secret_wall_opening:
		return
	_secret_wall_opening = true
	WorldState.set_state("quarto/secret_wall", {"open": true})
	Game.set_flag("cs15_seen", true)
	if _cs15_light != null and is_instance_valid(_cs15_light):
		var tl := create_tween()
		tl.tween_property(_cs15_light, "light_energy", 2.4, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for di in range(_cs15_dust.size()):
		var db: MeshInstance3D = _cs15_dust[di] as MeshInstance3D
		if db == null or not is_instance_valid(db):
			continue
		db.visible = true
		var td := db.create_tween()
		td.set_parallel(true)
		td.tween_property(db, "position:y", db.position.y - (1.15 + (di % 3) * 0.35), 1.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		td.tween_property(db, "position:x", db.position.x + 0.10 * sin(float(di) * 1.7), 1.25)
	if main != null:
		main.notify("A parede desliza para dentro e para o lado. O corredor de metal e ouro se abre.")
		main.notify("Poeira cai do teto. Uma luz quente entra pelo vão.")
		if main.has_method("play_cs15_overlay"):
			main.play_cs15_overlay()
	if panel != null:
		var tw := panel.create_tween()
		tw.set_parallel(true)
		tw.tween_property(panel, "position:z", panel.position.z - 0.38, 0.50).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(panel, "position:x", panel.position.x + 1.9, 0.90).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# a entrada na Crisálida é agendada por timer (o callback encadeado do tween
	# em modo paralelo não disparava em jogo)
	get_tree().create_timer(0.95).timeout.connect(_finish_secret_wall)


func _finish_secret_wall() -> void:
	_secret_wall_opening = false
	if main != null:
		main.enter_chrysalis()


## C6/P2 — CÂMARA ESCURA (dentro do Quarto?, andar 9): luz vermelha de
## segurança, duas bandejas (revelador à esquerda, fixador à direita), um
## interruptor na parede e a polaroid "A ÚLTIMA — ANTES" que surge na bancada.
## Ordem correta: revelador → interruptor → fixador (camara_step 1→2→3).
func _build_camara_escura() -> void:
	title = "CÂMARA ESCURA"
	objective = "REVELAR A POLAROID — A ÚLTIMA"
	var w := 5.2
	var d := 4.8
	var h := 2.6
	_shell(w, d, h, _mat_concrete_floor, _mat_wood, _mat_wood, 1.10, 2.0)
	spawn_position = Vector3(0.0, 0.05, d * 0.5 - 1.2)
	spawn_yaw = 0.0
	# luz vermelha de segurança + luz branca do interruptor (apagada até o passo 2)
	_cam_red_light = _lamp(Vector3(0.0, h - 0.28, 0.4), Color(1.0, 0.20, 0.12), 2.3, 6.0, false)
	_cam_white_light = _lamp(Vector3(0.0, h - 0.30, -0.9), Color(0.96, 0.95, 0.88), 0.0, 3.5, false)
	# bancada com as duas bandejas e espaço para a foto no centro
	box(Vector3(2.9, 0.85, 0.62), Vector3(0.0, 0.425, -1.85), _mat_wood, true)
	box(Vector3(3.0, 0.05, 0.70), Vector3(0.0, 0.875, -1.85), _mat_dark_metal, false)
	_cam_rev_mat = StandardMaterial3D.new()
	_cam_rev_mat.albedo_color = Color(0.16, 0.20, 0.21)
	_cam_rev_mat.roughness = 0.25
	_cam_rev_mat.metallic = 0.2
	_cam_fix_mat = StandardMaterial3D.new()
	_cam_fix_mat.albedo_color = Color(0.18, 0.16, 0.15)
	_cam_fix_mat.roughness = 0.25
	_cam_fix_mat.metallic = 0.2
	box(Vector3(0.72, 0.13, 0.48), Vector3(-1.02, 0.97, -1.85), _cam_rev_mat, false)
	box(Vector3(0.72, 0.13, 0.48), Vector3(1.02, 0.97, -1.85), _cam_fix_mat, false)
	var lrev := Label3D.new()
	lrev.text = "REVELADOR"
	lrev.font_size = 40
	lrev.pixel_size = 0.0018
	lrev.modulate = Color(0.82, 0.76, 0.62)
	lrev.position = Vector3(-1.02, 1.16, -1.85)
	add_child(lrev)
	var lfix := Label3D.new()
	lfix.text = "FIXADOR"
	lfix.font_size = 40
	lfix.pixel_size = 0.0018
	lfix.modulate = Color(0.82, 0.76, 0.62)
	lfix.position = Vector3(1.02, 1.16, -1.85)
	add_child(lfix)
	interact("cam_tray_rev", Vector3(-1.02, 0.98, -1.55), Vector3(0.76, 0.26, 0.42),
		"BANDEJA DO REVELADOR — AGITAR", func() -> void: main.camara_action("rev"))
	interact("cam_tray_fix", Vector3(1.02, 0.98, -1.55), Vector3(0.76, 0.26, 0.42),
		"BANDEJA DO FIXADOR — AGITAR", func() -> void: main.camara_action("fix"))
	# interruptor na parede norte
	box(Vector3(0.34, 0.48, 0.08), Vector3(0.0, 1.48, -d * 0.5 + 0.14), _mat_metal, false)
	var lsw := Label3D.new()
	lsw.text = "INTERRUPTOR"
	lsw.font_size = 36
	lsw.pixel_size = 0.0016
	lsw.modulate = Color(0.80, 0.74, 0.60)
	lsw.position = Vector3(0.0, 1.86, -d * 0.5 + 0.18)
	add_child(lsw)
	interact("cam_switch", Vector3(0.0, 1.48, -d * 0.5 + 0.42), Vector3(0.42, 0.52, 0.36),
		"ACIONAR O INTERRUPTOR", func() -> void: main.camara_action("switch"))
	# polaroid revelada (escondida até completar a sequência)
	_cam_photo = Node3D.new()
	_cam_photo.name = "FotoRevelada"
	_cam_photo.position = Vector3(0.0, 0.925, -1.82)
	_cam_photo.visible = false
	add_child(_cam_photo)
	box(Vector3(0.66, 0.012, 0.55), Vector3.ZERO, _mat_paper, false, _cam_photo)
	var photo_mat := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/camara_revelada.png"):
		photo_mat.albedo_texture = load("res://assets/textures/camara_revelada.png")
	photo_mat.albedo_color = Color(0.92, 0.86, 0.78)
	photo_mat.roughness = 1.0
	photo_mat.emission_enabled = true
	photo_mat.emission = Color(0.20, 0.12, 0.08)
	photo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var pq := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.60, 0.49)
	pq.mesh = qm
	pq.material_override = photo_mat
	pq.position = Vector3(0.0, 0.012, 0.0)
	pq.rotation.x = -PI / 2.0
	_cam_photo.add_child(pq)
	# saída de volta ao Quarto?
	interact("cam_photo", Vector3(0.0, 1.02, -1.72), Vector3(0.74, 0.32, 0.40),
		"VER A FOTOGRAFIA REVELADA", func() -> void: main.play_photo_cutscene())
	interact("camara_exit", Vector3(0.0, 1.05, d * 0.5 - 0.45), Vector3(1.15, 1.85, 0.45),
		"VOLTAR AO QUARTO?", func() -> void: main.exit_camara_escura())
	camara_apply_state()


func camara_apply_state() -> void:
	var step := int(Game.get_flag("camara_step", 0))
	var done := bool(Game.get_flag("camara_revelada", false))
	if _cam_white_light != null and is_instance_valid(_cam_white_light):
		_cam_white_light.light_energy = 1.3 if (step == 2 and not done) else 0.0
	if _cam_photo != null and is_instance_valid(_cam_photo):
		_cam_photo.visible = done
	if _cam_rev_mat != null:
		if step >= 1:
			_cam_rev_mat.albedo_color = Color(0.30, 0.34, 0.30)
			_cam_rev_mat.emission_enabled = true
			_cam_rev_mat.emission = Color(0.12, 0.10, 0.06)
		else:
			_cam_rev_mat.albedo_color = Color(0.16, 0.20, 0.21)
			_cam_rev_mat.emission_enabled = false
	if _cam_fix_mat != null:
		if done:
			_cam_fix_mat.albedo_color = Color(0.30, 0.26, 0.22)
			_cam_fix_mat.emission_enabled = true
			_cam_fix_mat.emission = Color(0.12, 0.09, 0.06)
		else:
			_cam_fix_mat.albedo_color = Color(0.18, 0.16, 0.15)
			_cam_fix_mat.emission_enabled = false


## C6/P1 — mostra a régua 3D e as medidas sobre a maquete (chamado por examine_maquette).
func show_maquette_ruler() -> void:
	if _maq_ruler != null and is_instance_valid(_maq_ruler):
		_maq_ruler.visible = true
		var tw := create_tween()
		_maq_ruler.scale = Vector3(1.0, 1.0, 0.72)
		tw.tween_property(_maq_ruler, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _build_quarto() -> void:
	title = "QUARTO?"
	objective = "SEPARE O QUE É SEU"
	var w := 8.0
	var d := 8.0
	var h := 3.0

	room_size = Vector3(w, h, d)
	room_center = Vector3.ZERO
	box(Vector3(w, 0.22, d), Vector3(0, -0.11, 0), _mat_wood_floor)
	box(Vector3(w, 0.18, d), Vector3(0, h + 0.09, 0), _mat_concrete)
	box(Vector3(0.18, h, d), Vector3(-w * 0.5, h * 0.5, 0), _mat_wood)
	box(Vector3(0.18, h, d), Vector3(w * 0.5, h * 0.5, 0), _mat_wood)
	box(Vector3(w, h, 0.18), Vector3(0, h * 0.5, -d * 0.5), _mat_wood)
	var door_w := 1.3
	var side := (w - door_w) * 0.5
	box(Vector3(side, h, 0.18), Vector3(-(door_w * 0.5 + side * 0.5), h * 0.5, d * 0.5), _mat_wood)
	box(Vector3(side, h, 0.18), Vector3(door_w * 0.5 + side * 0.5, h * 0.5, d * 0.5), _mat_wood)
	box(Vector3(door_w, h - 2.3, 0.18), Vector3(0, 2.3 + (h - 2.3) * 0.5, d * 0.5), _mat_wood)
	_door("labirinto", "QUARTO?", "VOLTAR AO LABIRINTO", false, "", Vector3(0, 0, d * 0.5), PI)
	# casa sem escadas: degraus que terminam no teto
	# C6 — porta da CÂMARA ESCURA na parede leste do Quarto? (perto do canto sul)
	box(Vector3(0.10, 2.05, 1.15), Vector3(w * 0.5 - 0.14, 1.02, 3.0), _mat_dark_metal, false)
	var cd_lbl := Label3D.new()
	cd_lbl.text = "CÂMARA ESCURA"
	cd_lbl.font_size = 48
	cd_lbl.pixel_size = 0.0020
	cd_lbl.modulate = Color(0.80, 0.28, 0.22)
	cd_lbl.rotation.y = -PI / 2.0
	cd_lbl.position = Vector3(w * 0.5 - 0.22, 2.25, 3.0)
	add_child(cd_lbl)
	interact("camara_door", Vector3(w * 0.5 - 0.42, 1.08, 3.0), Vector3(0.55, 1.85, 1.25),
		"ENTRAR NA CÂMARA ESCURA", func() -> void: main.enter_camara_escura())
	for i in range(8):
		# deslocada 0,3 m p/ a esquerda: não morde mais o canto da bancada
		box(Vector3(1.1 - i * 0.08, 0.18, 0.72), Vector3(-3.3 + i * 0.36, 0.09 + i * 0.30, -2.1), _mat_wood, true)
	# longarinas de madeira VISÍVEIS nas duas faces laterais da escada (antes as
	# vigas ficavam escondidas dentro dos degraus e a escada parecia flutuar)
	var stair_ang := atan2(2.10, 2.52)
	for zz: float in [-1.725, -2.475]:
		var stringer := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(3.70, 0.11, 0.06)
		stringer.mesh = sb
		stringer.material_override = _mat_wood
		stringer.position = Vector3(-2.04, 1.06, zz)
		stringer.rotation.z = stair_ang
		add_child(stringer)
	# bancada de revelação
	box(Vector3(3.4, 0.9, 0.75), Vector3(0.0, 0.45, -2.5), _mat_wood, true)
	box(Vector3(3.5, 0.06, 0.85), Vector3(0.0, 0.93, -2.5), _mat_dark_metal, false)
	for i in range(3):
		box(Vector3(0.6, 0.15, 0.45), Vector3(-0.8 + i * 0.8, 1.00, -2.5), _mat_dark_metal, false)
	# R6: a hit area legada ("EXAMINAR A BANCADA", para story/bypass) desceu para
	# o frontal da bancada (y 0,62; z −2,10; 2,6×0,35×0,20) para não bloquear os
	# 3 sockets físicos no tampo (y 1,10; z −2,50), sobre as 3 bandejas.
	interact("memory_bench", Vector3(-0.25, 0.62, -2.10), Vector3(2.6, 0.35, 0.20), "EXAMINAR A BANCADA", func() -> void: main.open_quarto_memory())
	for si in range(3):
		var msk_script: Script = load("res://scripts/interact/socket.gd")
		var msk: Variant = msk_script.new()
		msk.name = "MemorySlot%d" % si
		msk.set("interact_id", "memory_slot_%d" % si)
		msk.set("state_key", "quarto/memory_slot_%d" % si)
		msk.set("display_name", "slot %d" % (si + 1))
		msk.set("verb", "examinar")
		msk.set("requires_item", ["foto_polaroid", "recibo_jerico", "grampo_oribela"][si])
		add_child(msk)
		msk.set("position", Vector3(-0.8 + si * 0.8, 1.10, -2.50))
		var msk_area: Area3D = msk.call("add_hit_area", Vector3(0.34, 0.30, 0.30), Vector3.ZERO)
		msk_area.name = "hit_memory_slot_%d" % si
		main.memory_sockets.append(msk)
		var s_idx := si
		msk.connect("filled", func(_id: String) -> void: main.memory_socket_filled(s_idx))
	# RECIBO DE CONSERTO — JERICÓ na ponta direita da bancada
	doc_flat("recibo_jerico", Vector3(1.42, 0.9625, -2.35), -0.12, Vector3(1.42, 1.00, -2.30), Vector3(0.38, 0.18, 0.38), "LER O RECIBO DE CONSERTO", true, Vector2(0.20, 0.28))
	_lamp(Vector3(1.25, 1.70, -2.20), Color(0.94, 0.40, 0.18), 0.55, 2.4, false, false, 0.10)
	var mesa_i := get_child_count()
	# mesa de apoio da maquete: planta, modelo e fita reversa
	box(Vector3(2.2, 0.78, 0.95), Vector3(2.4, 0.39, 1.0), _mat_wood, true)
	box(Vector3(2.25, 0.05, 1.0), Vector3(2.4, 0.81, 1.0), _mat_dark_metal, false)
	# planta legível: textura de papel, sem emissão e com leitura unshaded
	var plan_mat := StandardMaterial3D.new()
	plan_mat.albedo_texture = load("res://assets/textures/house_plan.png")
	plan_mat.albedo_color = Color(0.66, 0.64, 0.58)
	plan_mat.roughness = 1.0
	plan_mat.emission_enabled = false
	plan_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	plan_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	box(Vector3(0.98, 0.018, 0.72), Vector3(1.75, 0.845, 1.05), _mat_paper, false)
	var plan_mesh := MeshInstance3D.new()
	var plan_quad := QuadMesh.new()
	plan_quad.size = Vector2(0.96, 0.70)
	plan_mesh.mesh = plan_quad
	plan_mesh.material_override = plan_mat
	plan_mesh.position = Vector3(1.75, 0.858, 1.05)
	plan_mesh.rotation.x = -PI / 2.0
	add_child(plan_mesh)
	interact("house_plan", Vector3(1.75, 0.90, 1.05), Vector3(0.98, 0.20, 0.72), "LER A PLANTA DA CASA", func() -> void: main.read_house_plan())
	# maquete: casa com telhado, janelas e porta, não uma caixa lisa
	var maq := Node3D.new()
	maq.position = Vector3(2.75, 0.84, 0.85)
	add_child(maq)
	box(Vector3(0.82, 0.045, 0.52), Vector3(0, 0.025, 0), _mat_wood, false, maq)
	box(Vector3(0.82, 0.18, 0.03), Vector3(0, 0.10, -0.25), _mat_wood, false, maq)
	box(Vector3(0.03, 0.18, 0.52), Vector3(-0.40, 0.10, 0), _mat_wood, false, maq)
	box(Vector3(0.03, 0.18, 0.52), Vector3(0.40, 0.10, 0), _mat_wood, false, maq)
	box(Vector3(0.82, 0.03, 0.18), Vector3(0, 0.20, 0.15), _mat_wood, false, maq)
	var roof := MeshInstance3D.new()
	var prism := PrismMesh.new()
	prism.size = Vector3(0.94, 0.22, 0.58)
	roof.mesh = prism
	roof.material_override = _mat_wood
	roof.position = Vector3(0, 0.30, 0)
	maq.add_child(roof)
	for wx in [-0.26, 0.0, 0.26]:
		box(Vector3(0.10, 0.085, 0.012), Vector3(wx, 0.13, -0.266), _mat_glass, false, maq)
	box(Vector3(0.13, 0.16, 0.012), Vector3(0, 0.08, -0.266), _mat_dark_metal, false, maq)
	interact("maquete", Vector3(2.75, 1.02, 0.85), Vector3(1.0, 0.35, 0.7), "MEDIR A MAQUETE", func() -> void: main.examine_maquette())
	# C6/P1 — régua 3D sobre a maquete (aparece ao medir contra a planta):
	# 18,4 cm × 11,2 cm = 9,2 m × 5,6 m em 1:50; a parede sul tem a janela extra.
	_maq_ruler = Node3D.new()
	_maq_ruler.name = "ReguaMaquete"
	_maq_ruler.visible = false
	add_child(_maq_ruler)
	box(Vector3(0.86, 0.012, 0.045), Vector3(2.75, 1.04, 0.555), _mat_paper, false, _maq_ruler)
	box(Vector3(0.045, 0.012, 0.56), Vector3(2.31, 1.04, 0.85), _mat_paper, false, _maq_ruler)
	for ri in range(9):
		box(Vector3(0.008, 0.016, 0.060), Vector3(2.33 + ri * 0.105, 1.046, 0.555), _mat_dark_metal, false, _maq_ruler)
	var rl1 := Label3D.new()
	rl1.text = "18,4 cm × 11,2 cm  =  9,2 m × 5,6 m  (1:50)"
	rl1.font_size = 40
	rl1.pixel_size = 0.0016
	rl1.modulate = Color(0.92, 0.86, 0.68)
	rl1.position = Vector3(2.75, 1.20, 0.42)
	rl1.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_maq_ruler.add_child(rl1)
	var rl2 := Label3D.new()
	rl2.text = "PAREDE SUL — 4ª JANELA NÃO ESTÁ NA PLANTA"
	rl2.font_size = 30
	rl2.pixel_size = 0.0015
	rl2.modulate = Color(0.86, 0.30, 0.22)
	rl2.position = Vector3(2.75, 1.31, 0.42)
	rl2.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_maq_ruler.add_child(rl2)
	# fita reversa física: corpo, etiqueta e dois carretéis
	var tape := Node3D.new()
	tape.position = Vector3(2.85, 0.88, 1.05)
	add_child(tape)
	box(Vector3(0.52, 0.14, 0.36), Vector3.ZERO, _mat_dark_metal, false, tape)
	box(Vector3(0.42, 0.012, 0.24), Vector3(0, 0.076, 0), _mat_paper, false, tape)
	for dx in [-0.13, 0.13]:
		var reel := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.055
		rm.bottom_radius = 0.055
		rm.height = 0.016
		reel.mesh = rm
		reel.material_override = _mat_paper
		reel.position = Vector3(dx, 0.088, 0)
		tape.add_child(reel)
	box(Vector3(0.30, 0.012, 0.08), Vector3(0, 0.083, 0.14), _gold_material(), false, tape)
	interact("reverse_tape", Vector3(2.85, 0.99, 1.05), Vector3(0.58, 0.3, 0.44), "OUVIR A FITA REVERSA", func() -> void: main.play_reverse_tape(), bool(Game.get_flag("eo04_solved", false)))
	var mesa_kids := get_children().slice(mesa_i)
	var mesa_root := Node3D.new()
	mesa_root.name = "EstudioMesa"
	add_child(mesa_root)
	for ch in mesa_kids:
		ch.reparent(mesa_root, false)
	mesa_root.position = Vector3(0.35, 0.0, -3.05)
	# C6/P3 — VITROLA na parede oeste do Quarto? (sem agulha até desmontar o
	# cassete de Oribela na mochila; depois toca o disco ao contrário).
	box(Vector3(1.05, 0.72, 0.62), Vector3(-3.35, 0.36, 1.2), _mat_wood, true)
	box(Vector3(1.10, 0.05, 0.68), Vector3(-3.35, 0.745, 1.2), _mat_dark_metal, false)
	box(Vector3(0.86, 0.16, 0.56), Vector3(-3.35, 0.86, 1.2), _mat_dark_metal, false)
	var vt_platter := MeshInstance3D.new()
	var vt_cm := CylinderMesh.new()
	vt_cm.top_radius = 0.25
	vt_cm.bottom_radius = 0.25
	vt_cm.height = 0.025
	vt_platter.mesh = vt_cm
	vt_platter.material_override = _mat_metal
	vt_platter.position = Vector3(-3.5, 0.955, 1.2)
	add_child(vt_platter)
	var vt_disc := MeshInstance3D.new()
	var vt_dm := CylinderMesh.new()
	vt_dm.top_radius = 0.22
	vt_dm.bottom_radius = 0.22
	vt_dm.height = 0.012
	vt_disc.mesh = vt_dm
	vt_disc.material_override = _mat_dark_metal
	vt_disc.position = Vector3(-3.5, 0.975, 1.2)
	add_child(vt_disc)
	var vt_arm := box(Vector3(0.035, 0.03, 0.42), Vector3(-3.02, 1.02, 1.05), _mat_metal, false)
	vt_arm.rotation_degrees.y = 24.0
	# QA diag — pino de apoio do braço da vitrola sobre a caixa (não flutuar)
	box(Vector3(0.06, 0.10, 0.06), Vector3(-3.02, 0.99, 1.05), _mat_dark_metal, false)
	var vt_lbl := Label3D.new()
	vt_lbl.text = "VITROLA"
	vt_lbl.font_size = 34
	vt_lbl.pixel_size = 0.0016
	vt_lbl.modulate = Color(0.80, 0.74, 0.58)
	vt_lbl.rotation.y = PI / 2.0
	vt_lbl.position = Vector3(-3.28, 1.16, 1.2)
	add_child(vt_lbl)
	interact("vitrola", Vector3(-3.20, 1.02, 1.2), Vector3(0.80, 0.42, 0.72),
		"EXAMINAR A VITROLA", func() -> void: main.vitrola_use())
	var lamp_i := get_child_count()
	# luminária de mesa sobre a maquete
	box(Vector3(0.14, 0.03, 0.14), Vector3(2.0, 0.84, 0.65), _mat_metal, false)
	var stem := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.012
	sm.bottom_radius = 0.012
	sm.height = 0.34
	stem.mesh = sm
	stem.material_override = _mat_metal
	stem.position = Vector3(2.0, 1.02, 0.65)
	add_child(stem)
	var shade := MeshInstance3D.new()
	var shm := CylinderMesh.new()
	shm.top_radius = 0.06
	shm.bottom_radius = 0.17
	shm.height = 0.16
	shade.mesh = shm
	shade.material_override = _mat_metal
	shade.position = Vector3(2.0, 1.22, 0.65)
	add_child(shade)
	_lamp(Vector3(2.0, 1.28, 0.65), Color(1.0, 0.86, 0.58), 0.55, 2.8, false, false, 0.10)
	var lamp_kids := get_children().slice(lamp_i)
	var lamp_root := Node3D.new()
	lamp_root.name = "EstudioLamp"
	add_child(lamp_root)
	for ch in lamp_kids:
		ch.reparent(lamp_root, false)
	lamp_root.position = Vector3(0.35, 0.0, -3.05)
	# cama e armário: o “Quarto?” precisa ler como quarto, não só como bancada
	# F7: colchão no chão em GLB (asy_mattress_floor nativo 1,226×0,199×1,941 →
	# fit width 1,35: 1,35×0,22×2,14 m, centro z 0,70); caixote e cabeceira saíram.
	AssetLibrary.place(self, "asy_mattress_floor", Vector3(-2.8, 0.0, 0.70), 0.0, {"fit": "width", "size": 1.35, "collide": true})
	_lamp(Vector3(-2.8, 1.25, 1.25), Color(0.86, 0.66, 0.42), 0.90, 3.6, false, false, 0.10)
	# F7: armário em GLB (vintage_cabinet nativo 2,022×2,235×0,670 → fit height
	# 2,0: 1,81×2,0×0,60 m); o painel secreto (secret_wall) e a parede falsa
	# atrás da bancada ficam exatamente como estavam.
	AssetLibrary.place(self, "vintage_cabinet", Vector3(-2.6, 0.0, 3.58), PI, {"fit": "height", "size": 2.0, "collide": true})
	# parede de câmeras antigas
	# F7: 5 câmeras de fole em GLB (asy_camera_bellows nativo 0,765×1,872×0,727 →
	# fit height 0,55: 0,22×0,55×0,21 m), ancoradas pelo centro, alternando a altura.
	for i in range(5):
		AssetLibrary.place(self, "asy_camera_bellows", Vector3(-3.4 + i * 0.48, 1.85 + (i % 2) * 0.22, -3.72), 0.0, {"fit": "height", "size": 0.55, "anchor": "center", "collide": false})
	# luz vermelha de darkroom
	_lamp(Vector3(0.0, 2.7, 0.0), Color(0.80, 0.12, 0.08), 1.9, 7.0, true, false, 0.10)
	_lamp(Vector3(0.0, 1.9, -2.6), Color(0.92, 0.30, 0.12), 1.0, 3.5, false, false, 0.10)
	# parede secreta atrás da bancada: painel, não porta de sala
	var secret := box(Vector3(2.4, 2.2, 0.12), Vector3(0, 1.1, -d * 0.5 + 0.12), _mat_wood, false)
	secret.set_meta("secret_wall", true)
	box(Vector3(0.035, 1.75, 0.02), Vector3(-1.06, 1.1, -3.81), _mat_dark_metal, false)
	box(Vector3(0.035, 1.75, 0.02), Vector3(1.06, 1.1, -3.81), _mat_dark_metal, false)
	box(Vector3(2.1, 0.035, 0.02), Vector3(0, 1.92, -3.81), _mat_dark_metal, false)
	interact("secret_wall", Vector3(0, 1.1, -3.5), Vector3(2.6, 2.2, 0.5), "ATRAVESSAR A PAREDE", func() -> void: _open_secret_wall(secret))
	# C6/CS15 — luz quente do corredor + poeira que cai quando a parede desliza
	_cs15_light = _lamp(Vector3(0.0, 1.9, -3.25), Color(1.0, 0.72, 0.30), 0.0, 5.5, false)
	_cs15_dust = []
	var dust_mat := StandardMaterial3D.new()
	dust_mat.albedo_color = Color(0.78, 0.72, 0.60)
	dust_mat.roughness = 1.0
	for di in range(14):
		var db := MeshInstance3D.new()
		var dm := BoxMesh.new()
		dm.size = Vector3(0.020 + (di % 3) * 0.010, 0.020, 0.020)
		db.mesh = dm
		db.material_override = dust_mat
		db.position = Vector3(-1.05 + (di * 0.16), 2.62 - (di % 4) * 0.03, -3.15 + (di % 3) * 0.07)
		db.visible = false
		add_child(db)
		_cs15_dust.append(db)
	# fotos na parede
	for i in range(4):
		box(Vector3(0.38, 0.28, 0.012), Vector3(-1.4 + i * 0.46, 1.75, -4.0), _mat_paper, false)
	_papers_on_floor(1.8, 1.1, 2)
	# C6 — divisória do ESTÚDIO (norte) com o QUARTO? (sul) e a Câmara Escura
	# (leste): parede em z −1,20, vão largo (x −0,45..3,00) e pilar em x 3,00;
	# o armário vintage_cabinet saiu do NE para a parede sul (x −2,6, z 3,58).
	box(Vector3(3.55, h, 0.16), Vector3(-2.225, h * 0.5, -1.20), _mat_wood, true)
	box(Vector3(1.00, h, 0.16), Vector3(3.50, h * 0.5, -1.20), _mat_wood, true)
	box(Vector3(3.45, 0.72, 0.16), Vector3(1.275, 2.64, -1.20), _mat_wood, true)
	box(Vector3(0.16, h, 0.16), Vector3(3.00, h * 0.5, -1.20), _mat_wood, true)
	var est_lbl := Label3D.new()
	est_lbl.text = "ESTÚDIO"
	est_lbl.font_size = 54
	est_lbl.pixel_size = 0.0022
	est_lbl.modulate = Color(0.84, 0.73, 0.46)
	est_lbl.position = Vector3(-2.25, 1.95, -1.10)
	add_child(est_lbl)
	var qrt_lbl := Label3D.new()
	qrt_lbl.text = "QUARTO?"
	qrt_lbl.font_size = 54
	qrt_lbl.pixel_size = 0.0022
	qrt_lbl.modulate = Color(0.80, 0.70, 0.52)
	qrt_lbl.rotation.y = PI
	qrt_lbl.position = Vector3(-2.25, 1.95, -1.31)
	add_child(qrt_lbl)
	spawn_position = Vector3(0, 0.05, d * 0.5 - 1.35)


func _build_chrysalis() -> void:
	title = "CRISÁLIDA"
	objective = "ENCARE O QUE RESTA"
	var w := 12.0
	var d := 12.0
	var h := 5.0

	room_size = Vector3(w, h, d)
	room_center = Vector3.ZERO
	box(Vector3(w, 0.22, d), Vector3(0, -0.11, 0), _mat_concrete_floor)
	box(Vector3(w, 0.20, d), Vector3(0, h + 0.10, 0), _mat_stone)
	box(Vector3(0.22, h, d), Vector3(-w * 0.5, h * 0.5, 0), _mat_stone)
	box(Vector3(0.22, h, d), Vector3(w * 0.5, h * 0.5, 0), _mat_stone)
	box(Vector3(w, h, 0.22), Vector3(0, h * 0.5, -d * 0.5), _mat_stone)
	box(Vector3(w, h, 0.22), Vector3(0, h * 0.5, d * 0.5), _mat_stone)
	# Modelos Blender: crisálida central (crisalida.glb — cápsula orgânica com
	# anéis de quitina, veias douradas, fenda frontal escura, raízes e coroa;
	# escala 0,85 → ~1,06×0,98×2,5 m). A tampa frontal metálica `ChrysalisLid`
	# continua abrindo na cutscene (opção 1: ele entra) e o QA `ending` testa o giro.
	var chrys_model := _load_model("res://assets/models/blender/crisalida.glb")
	if chrys_model != null:
		chrys_model.scale = Vector3(0.85, 0.85, 0.85)
		add_child(chrys_model)
	else:
		box(Vector3(1.2, 2.5, 1.2), Vector3(0, 1.25, 0), _mat_dark_metal, false)
	_chrysalis_lid = Node3D.new()
	_chrysalis_lid.name = "ChrysalisLid"
	_chrysalis_lid.position = Vector3(-0.52, 1.25, 0.55)
	add_child(_chrysalis_lid)
	box(Vector3(1.06, 2.22, 0.07), Vector3(0.52, 0.0, 0.0), _mat_dark_metal, false, _chrysalis_lid)
	box(Vector3(0.05, 0.46, 0.05), Vector3(0.94, 0.0, 0.06), _mat_metal, false, _chrysalis_lid)
	# PORTA DA SALA (parede sul, atrás de quem entra): trancada durante o jogo.
	# Existe para a cutscene do final fazer sentido (a saída que ele nega/abandona).
	box(Vector3(0.14, 2.40, 0.20), Vector3(-0.70, 1.20, 5.88), _mat_wood, true)
	box(Vector3(0.14, 2.40, 0.20), Vector3(0.70, 1.20, 5.88), _mat_wood, true)
	box(Vector3(1.54, 0.16, 0.22), Vector3(0.0, 2.48, 5.88), _mat_wood, true)
	_chrysalis_door_pivot = Node3D.new()
	_chrysalis_door_pivot.name = "ChrysalisDoor"
	_chrysalis_door_pivot.position = Vector3(-0.62, 0.0, 5.86)
	add_child(_chrysalis_door_pivot)
	box(Vector3(1.24, 2.32, 0.08), Vector3(0.62, 1.18, 0.0), _mat_wood, true, _chrysalis_door_pivot)
	box(Vector3(0.05, 0.22, 0.08), Vector3(1.08, 1.10, 0.07), _mat_metal, false, _chrysalis_door_pivot)
	box(Vector3(0.10, 0.16, 0.03), Vector3(0.62, 2.02, 0.06), _mat_dark_metal, false, _chrysalis_door_pivot)
	interact("chrysalis_door", Vector3(0.0, 1.2, 5.62), Vector3(1.5, 2.2, 0.5), "ABRIR A PORTA", func() -> void: main.chrysalis_door_use())
	var pods := Node3D.new()
	pods.position = Vector3(0, 0, 0)
	add_child(pods)
	for i in range(12):
		if i in [2, 3, 4]:
			continue  # vão de entrada: o anel não pode fechar o caminho da Crisálida
		var ang := TAU * i / 12.0
		var px := cos(ang) * 4.2
		var pz := sin(ang) * 4.2
		# F7: cabine de estase em GLB (mrf_lab_stasis_tubes_row nativo 3,4×2,84×1,466
		# → fit height 1,80: 2,15×1,80×0,93 m), girada na tangente do anel.
		AssetLibrary.place(pods, "mrf_lab_stasis_tubes_row", Vector3(px, 0.0, pz), -(ang + PI / 2.0), {"fit": "height", "size": 1.80, "collide": true})
	# corredor de metal e ouro: chão de grade
	# (sem o "Ele" estático aqui: a regra é que ele só aparece no labirinto)
	var grate := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/metal_floor.png"):
		grate.albedo_texture = load("res://assets/textures/metal_floor.png")
	grate.albedo_color = Color(0.34, 0.30, 0.20)
	grate.metallic = 0.7
	grate.roughness = 0.45
	box(Vector3(5.0, 0.06, 8.0), Vector3(0, 0.02, 2.0), grate, false)
	# luz dourada doente, com preenchimento para a crisálida e o anel não sumirem
	_lamp(Vector3(0, 4.2, 0), Color(0.82, 0.60, 0.22), 4.2, 15.0, true)
	_lamp(Vector3(0, 1.8, 0), Color(0.56, 0.40, 0.14), 1.8, 7.0, false)
	_lamp(Vector3(0, 2.2, 1.8), Color(0.86, 0.64, 0.30), 1.3, 6.0, false)
	_lamp(Vector3(0, 2.8, 4.0), Color(0.72, 0.58, 0.34), 1.4, 7.0, false)
	_lamp(Vector3(-4.2, 2.4, 0), Color(0.62, 0.48, 0.24), 0.8, 5.0, false)
	_lamp(Vector3(4.2, 2.4, 0), Color(0.62, 0.48, 0.24), 0.8, 5.0, false)
	interact("chrysalis", Vector3(0, 1.3, 1.1), Vector3(1.6, 2.4, 1.2), "ENCARAR A CRISÁLIDA", func() -> void: main.start_final())
	# AVISO NA ENTRADA (antessala): placa na parede sul, à direita de quem entra
	box(Vector3(0.52, 0.44, 0.02), Vector3(1.6, 1.55, 5.88), _mat_dark_metal, false)
	doc_wall("aviso_crisalida", Vector3(1.6, 1.55, 5.866), PI, Vector3(1.6, 1.55, 5.70), Vector3(0.56, 0.50, 0.30), "LER O AVISO NA ENTRADA", true, Vector2(0.44, 0.32))
	spawn_position = Vector3(0, 0.05, 5.0)
	spawn_yaw = 0.0


## Cutscene (opção 1 — MACULADO): a tampa da crisálida abre e o interior escuro
## fica à mostra para a câmera mergulhar.
func open_chrysalis() -> void:
	if _chrysalis_lid == null or not is_instance_valid(_chrysalis_lid):
		return
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_chrysalis_lid, "rotation:y", deg_to_rad(108.0), 1.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_chrysalis_lid, "position:z", 0.78, 1.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Audio.play_sfx("chrysalis_open", -10.0)


## Cutscene (opção 2 — SOZINHO): a porta trancada atrás dele abre devagar.
func open_chrysalis_door() -> void:
	if _chrysalis_door_pivot == null or not is_instance_valid(_chrysalis_door_pivot):
		return
	_off_area("chrysalis_door")
	var tw := create_tween()
	tw.tween_property(_chrysalis_door_pivot, "rotation:y", deg_to_rad(-102.0), 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Audio.play_sfx("door_creak", -10.0)


func _skin_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.58, 0.43, 0.34)
	m.roughness = 0.78
	return m


func _aabb_distance(aabb: AABB, point: Vector3) -> float:
	var q := Vector3(
		clampf(point.x, aabb.position.x, aabb.end.x),
		clampf(point.y, aabb.position.y, aabb.end.y),
		clampf(point.z, aabb.position.z, aabb.end.z)
	)
	return q.distance_to(point)


func audit_report() -> void:
	print("[AUDIT-ROOM] %s spawn=%s yaw=%s" % [location, spawn_position, spawn_yaw])
	for child in get_children():
		if child is Area3D and str(child.name).begins_with("hit_"):
			print("[AUDIT-HIT] %s pos=%s" % [child.name, child.position])
			continue
		if not (child is Node3D):
			continue
		if child is StaticBody3D or child is MeshInstance3D or child is Label3D:
			continue
		if child.get_child_count() == 0:
			continue
		var meshes := child.find_children("*", "MeshInstance3D", true, false)
		if meshes.is_empty():
			continue
		var ab := AssetLibrary.aabb_of(child as Node3D)
		if ab.size == Vector3.ZERO:
			continue
		var bodies := child.find_children("*", "StaticBody3D", true, false)
		var dist := _aabb_distance(ab, spawn_position)
		print("[AUDIT-PROP] %s pos=%s aabb_min_y=%.3f size=%s bodies=%d dist_spawn=%.3f" % [
			child.name, child.position, ab.position.y, ab.size, bodies.size(), dist
		])
