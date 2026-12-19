class_name AsFitasWorld
extends Node3D
const MazeGenScript := preload("res://scripts/asfitas/maze_gen.gd")
## Construtor das salas do Capítulo 1.
##
## Cada local é uma cena pequena e fechada, com portas em moldura de verdade,
## props pousados no chão e interações em Area3D. O Main troca a sala; esta
## classe não guarda progresso — só geometria, luz e pontos de interação.

var main: Node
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
var _elevator_sealed := false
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
	set_process(true)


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


func _desk_paper(x: float, y: float, z: float, yaw := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(0.24, 0.32)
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


func _lamp(pos: Vector3, color: Color, energy: float, range_m: float, shadow := true, flicker := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = range_m
	l.omni_attenuation = 1.35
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
	box(Vector3(1.65, 0.78, 0.68), Vector3(2.7, 0.39, -1.5), _mat_metal, true)
	box(Vector3(1.70, 0.06, 0.74), Vector3(2.7, 0.80, -1.5), _mat_wood, false)
	prop("cardboard_box_01", -3.3, 1.3, 0.3, 0.72, 0.0, true)
	prop("wooden_crate", 3.0, 2.8, -0.2, 0.55, 0.0, true)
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
	# folha da porta, recuada 7 cm na moldura
	box(Vector3(1.16, 2.22, 0.065), Vector3(0, 1.11, -0.075), door_mat, true, panel)
	# almofadas e chapa de pé: a folha deixa de ser um retângulo liso
	box(Vector3(0.42, 0.62, 0.012), Vector3(-0.25, 1.55, -0.112), _mat_dark_metal, false, panel)
	box(Vector3(0.42, 0.62, 0.012), Vector3(0.25, 1.55, -0.112), _mat_dark_metal, false, panel)
	box(Vector3(0.92, 0.22, 0.014), Vector3(0, 0.18, -0.114), _mat_dark_metal, false, panel)
	# dobradiças aparentes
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
	# puxador tipo alavanca, não um cilindro solto
	box(Vector3(0.24, 0.035, 0.035), Vector3(0.37, 1.02, -0.145), _mat_metal, false, panel)
	box(Vector3(0.035, 0.10, 0.035), Vector3(0.48, 1.02, -0.125), _mat_metal, false, panel)
	# arco/guarnição na face da sala
	box(Vector3(0.10, 2.48, 0.10), Vector3(-0.82, 1.24, 0.06), frame, false, panel)
	box(Vector3(0.10, 2.48, 0.10), Vector3(0.82, 1.24, 0.06), frame, false, panel)
	box(Vector3(1.74, 0.10, 0.10), Vector3(0, 2.48, 0.06), frame, false, panel)
	var handle := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.top_radius = 0.035
	hm.bottom_radius = 0.035
	hm.height = 0.12
	handle.mesh = hm
	handle.material_override = _mat_metal
	handle.rotation.x = PI / 2.0
	handle.position = Vector3(0.42, 1.02, -0.12)
	panel.add_child(handle)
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
	interact("door_" + target + "_" + label, area_pos, Vector3(1.32, 2.1, 0.5), use_prompt, cb)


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


func _door_use(target: String, label: String, locked: bool, key_item: String) -> void:
	var gate := Game.room_gate_reason(target)
	if gate != "":
		main.notify(gate)
		Audio.play_sfx("door_locked", -10.0)
		return
	# A porta do Arquivo abre com a palavra (o caderno da gaveta diz isso). A
	# antiga porta pelos Achados saiu; agora o cadeado fica na porta do
	# labirinto — antes ela abria direto e o enigma PERDICAO era pulado.
	if target == "arquivo" and location != "arquivo" and not bool(Game.get_flag("archive_open", false)):
		main.open_archive_lock()
		return
	if target == "maquinas" and location == "enfermaria" and not bool(Game.get_flag("music_box_open", false)):
		main.notify("A porta está emperrada. A caixa de música ainda não foi aberta.")
		return
	if target == "quarto" and location == "maquinas" and not bool(Game.get_flag("valves_done", false)):
		main.notify("O elevador de carga não responde. Feche a válvula principal primeiro.")
		return
	if target == "crisalida" and location == "quarto" and not bool(Game.get_flag("memory_done", false)):
		main.notify("A parede está fechada.")
		return
	if locked:
		if key_item != "" and main.has_item(key_item):
			main.notify("A fechadura cede. " + label.to_upper() + ".")
			main.goto_location(target)
			return
		main.notify("Trancada. " + ("A chave não está aqui." if key_item != "" else "Não cede."))
		Audio.play_sfx("door_locked", -10.0)
		return
	Audio.play_sfx("door_creak", -12.0)
	main.goto_location(target)


func _sign(text: String, pos: Vector3, size: Vector2, yaw := PI, color := ArchiveTokens.BONE, kind := &"") -> void:
	# Placa física: chapa, moldura em relevo, parafusos e etiqueta. Não é
	# mais um retângulo chapado com Label3D solto em cima.
	if kind == &"":
		kind = _plaque_kind(text)
	_plaque(text, pos, size, yaw, color, kind)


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


func _plaque(text: String, pos: Vector3, size: Vector2, yaw: float, color: Color, kind: StringName, parent: Node3D = null) -> void:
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
	_fixture(at + Vector3(0, 2.38, cab_z - 0.18).rotated(Vector3.UP, yaw), Vector3(0.56, 0.03, 0.10), Color(0.92, 0.84, 0.62), null, 0.65)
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
	interact("elevator_pad", pad_area_pos, Vector3(0.62, 0.94, 0.42), "USAR O PAINEL INTERNO", func() -> void: main.elevator_pad_use(), Game.has_item("mapa"), yaw)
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
	_lamp(lamp_pos, Color(0.62, 0.76, 0.64), 0.0, 2.4, false)
	_fixture(fixture_pos, Vector3(0.72, 0.035, 0.06), Color(0.62, 0.82, 0.66), null, 0.06)
	# O vão central já é fechado pela fenda do GLB. As antigas caixas de
	# "sombra de contato" ficavam 25 cm à frente das portas e apareciam como
	# retângulos soltos no corredor; foram removidas.
	_sign("ELEVADOR", sign_pos, Vector2(1.10, 0.19), yaw, ArchiveTokens.COLD, &"corridor")
	# área larga das portas + área pequena do painel (o painel do GLB fica em x≈0.87)
	var here_floor := int(Game.run.get("floor", 0))
	var default_lift := -2 if here_floor == 0 else here_floor
	var lift_floor := int(Game.run.get("elevator_floor", default_lift))
	var at_here := lift_floor == here_floor
	var call_label := "ABRIR ELEVADOR" if at_here else "CHAMAR ELEVADOR"
	var door_area := func() -> void: main.elevator_use()
	var lift_enabled := Game.has_item("mapa")
	interact("elevator", door_area_pos, Vector3(2.12, 2.25, 0.62), call_label, door_area, lift_enabled, yaw)
	interact("elevator_panel", panel_area_pos, Vector3(0.30, 0.48, 0.28), "APERTAR O PAINEL", door_area, lift_enabled, yaw)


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
		ev.queue_free()
	if _elev_at != Vector3.ZERO:
		box(Vector3(3.15, 3.6, 0.22), Vector3(_elev_at.x, 1.8, _elev_at.z), _mat_concrete, true)
		box(Vector3(3.15, 0.16, 0.28), Vector3(_elev_at.x, 0.08, _elev_at.z), _mat_dark_metal, false)
	_off_area("elevator")
	_off_area("elevator_pad")


func _metal_cabinet(x: float, z: float, yaw := 0.0, label := "ARMÁRIO") -> void:
	# Arquivo de aço alto (1,86 m), não a caixa baixa de quatro tábuas.
	var root := Node3D.new()
	root.position = Vector3(x, 0, z)
	root.rotation.y = yaw
	add_child(root)
	# Aço com a textura real: sem isso o armário virava um bloco chapado e
	# quase preto no canto sem luz.
	var steel := _pbr("res://assets/textures/2k/metal_color.jpg", "res://assets/textures/2k/metal_normal.jpg", Color(0.44, 0.45, 0.41), 0.55, 0.18, 0.85, "res://assets/textures/2k/metal_rough.jpg", "res://assets/textures/2k/metal_metal.jpg")
	var door_mat := _pbr("res://assets/textures/2k/metal_color.jpg", "res://assets/textures/2k/metal_normal.jpg", Color(0.50, 0.51, 0.46), 0.60, 0.14, 0.95, "res://assets/textures/2k/metal_rough.jpg", "res://assets/textures/2k/metal_metal.jpg")
	var inset_mat := StandardMaterial3D.new()
	inset_mat.albedo_color = Color(0.26, 0.27, 0.24)
	inset_mat.metallic = 0.22
	inset_mat.roughness = 0.64
	var trim := _mat_dark_metal
	var chrome := _mat_metal
	# rodapé recuado: lê como sombra de contato sem um retângulo preto no chão
	box(Vector3(0.96, 0.10, 0.44), Vector3(0, 0.06, 0), _mat_dark_metal, false, root)
	for sx in [-0.43, 0.43]:
		for sz in [-0.19, 0.19]:
			box(Vector3(0.075, 0.07, 0.075), Vector3(sx, 0.035, sz), trim, false, root)
	# corpo e topo com borda
	box(Vector3(1.02, 1.76, 0.50), Vector3(0, 0.98, 0), steel, true, root)
	box(Vector3(1.06, 0.05, 0.56), Vector3(0, 1.885, 0), trim, false, root)
	box(Vector3(1.03, 0.018, 0.52), Vector3(0, 1.855, 0), chrome, false, root)
	for sx in [-0.50, 0.50]:
		box(Vector3(0.04, 1.76, 0.04), Vector3(sx, 0.98, 0.25), trim, false, root)
	# duas portas com folga central, painel rebaixado e venezianas
	for sx: float in [-1.0, 1.0]:
		var cx: float = sx * 0.25
		box(Vector3(0.47, 1.66, 0.035), Vector3(cx, 0.98, 0.27), door_mat, false, root)
		# moldura em relevo: quatro tiras finas em volta do painel rebaixado
		box(Vector3(0.42, 1.55, 0.010), Vector3(cx, 0.98, 0.286), inset_mat, false, root)
		box(Vector3(0.40, 1.50, 0.014), Vector3(cx, 0.98, 0.290), door_mat, false, root)
		box(Vector3(0.39, 1.51, 0.012), Vector3(cx, 0.98, 0.295), inset_mat, false, root)
		box(Vector3(0.47, 0.028, 0.045), Vector3(cx, 0.17, 0.292), trim, false, root)
		box(Vector3(0.47, 0.028, 0.045), Vector3(cx, 1.79, 0.292), trim, false, root)
		for vy in [0.30, 0.34, 0.38, 1.62, 1.66, 1.70]:
			box(Vector3(0.28, 0.012, 0.009), Vector3(cx, vy, 0.302), trim, false, root)
		# dobradiças na borda externa
		for hy in [0.32, 0.98, 1.64]:
			var hinge := MeshInstance3D.new()
			var hm := CylinderMesh.new()
			hm.top_radius = 0.020
			hm.bottom_radius = 0.020
			hm.height = 0.13
			hinge.mesh = hm
			hinge.material_override = chrome
			hinge.position = Vector3(sx * 0.475, hy, 0.300)
			root.add_child(hinge)
		# puxador em barra, afastado da folha como numa peça real
		box(Vector3(0.030, 0.22, 0.030), Vector3(sx * 0.075, 1.02, 0.322), chrome, false, root)
		for hy in [0.94, 1.10]:
			box(Vector3(0.055, 0.026, 0.055), Vector3(sx * 0.075, hy, 0.300), chrome, false, root)
	# fresta central e fechadura
	box(Vector3(0.020, 1.66, 0.038), Vector3(0, 0.98, 0.292), trim, false, root)
	box(Vector3(0.13, 0.17, 0.018), Vector3(0, 1.02, 0.306), chrome, false, root)
	box(Vector3(0.026, 0.060, 0.014), Vector3(0, 1.02, 0.318), trim, false, root)
	# suporte de etiqueta na altura dos olhos, na porta esquerda
	box(Vector3(0.60, 0.20, 0.012), Vector3(-0.24, 1.52, 0.302), trim, false, root)
	_plaque(label, Vector3(-0.24, 1.52, 0.316), Vector2(0.54, 0.15), 0.0, ArchiveTokens.AMBER, &"label_holder", root)
	interact("cabinet", Vector3(x, 1.10, z), Vector3(1.25, 2.0, 0.95), "EXAMINAR — " + label, func() -> void: main.open_cabinet())


func _papers_on_floor(x: float, z: float, count := 3) -> void:
	for i in range(count):
		var ox := randf_range(-0.45, 0.45)
		var oz := randf_range(-0.35, 0.35)
		floor_paper(x + ox, z + oz, randf_range(-PI, PI))


func _process(delta: float) -> void:
	_tick += delta
	for i in range(_flickers.size()):
		if i >= _flicker_base.size():
			continue
		var base := _flicker_base[i]
		var n := sin(_tick * 13.0 + i * 7.0) * 0.5 + sin(_tick * 2.3 + i) * 0.5
		_flickers[i].light_energy = maxf(0.05, base * (0.68 + 0.32 * (0.5 + 0.5 * n)))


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
func doc_wall(id: String, pos: Vector3, yaw: float, area_pos: Vector3, area_size: Vector3, prompt: String, enabled := true, size := Vector2(0.30, 0.40)) -> MeshInstance3D:
	if Game.has_item("doc_" + id):
		return null
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = size
	mi.mesh = qm
	mi.material_override = _doc_paper_mat()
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

	room_size = Vector3(w, h, d)
	room_center = Vector3.ZERO
	box(Vector3(w, 0.24, d), Vector3(0, -0.12, 0), _mat_stone_floor)
	box(Vector3(w, 0.20, d), Vector3(0, h + 0.10, 0), _mat_stone)
	box(Vector3(0.24, h, d), Vector3(-w * 0.5, h * 0.5, 0), _mat_stone)
	box(Vector3(0.24, h, d), Vector3(w * 0.5, h * 0.5, 0), _mat_stone)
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
			box(Vector3(0.018, 0.022, d - 0.4), Vector3(side * (w * 0.5 - 0.135), y, 0), _mat_dark_metal, false)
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
	# lâmpada industrial pendurada no fim, balançando devagar (F1: GLB
	# mrf_an_swinging_lamp, 2,97 m de altura nativa, topo no teto h=3,2; o
	# balanço é um tween no holder — rotation.z ±2° em 3,6 s — sem anim do GLB).
	var lamp_v := AssetLibrary.place(self, "mrf_an_swinging_lamp", Vector3(0, h - 2.97, -7.8), 0.0, {"collide": false})
	if lamp_v != null:
		lamp_v.name = "corredor_swinging_lamp"
		var tw_sw := lamp_v.create_tween().set_loops()
		tw_sw.tween_property(lamp_v, "rotation:z", 0.035, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw_sw.tween_property(lamp_v, "rotation:z", -0.035, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_lamp(Vector3(0, h - 1.05, -7.8), Color(1.0, 0.66, 0.34), 2.4, 12.0, true)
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

	# porta de manutenção: chapa metálica sólida e interactiva, não uma
	# moldura sem colisão atravessável.
	var maint_z := -5.8
	var maint_x := w * 0.5 - 0.18
	box(Vector3(0.08, 2.12, 1.02), Vector3(maint_x, 1.06, maint_z), _mat_metal, true)
	box(Vector3(0.02, 0.72, 0.72), Vector3(maint_x - 0.055, 1.42, maint_z), _mat_dark_metal, false)
	box(Vector3(0.02, 0.48, 0.72), Vector3(maint_x - 0.055, 0.48, maint_z), _mat_dark_metal, false)
	for frame_side in [-1, 1]:
		box(Vector3(0.12, 2.24, 0.08), Vector3(maint_x - 0.02, 1.12, maint_z + frame_side * 0.55), _mat_metal, true)
	box(Vector3(0.12, 0.08, 1.18), Vector3(maint_x - 0.02, 2.18, maint_z), _mat_metal, true)
	box(Vector3(0.18, 0.06, 1.18), Vector3(maint_x - 0.02, 0.04, maint_z), _mat_dark_metal, false)
	box(Vector3(0.05, 0.06, 0.13), Vector3(maint_x - 0.08, 1.02, maint_z - 0.40), _mat_metal, false)
	var maint_cb := func() -> void:
		main.notify("A porta parece soldada por dentro.")
		Audio.play_sfx("door_locked", -10.0)
	interact("maintenance_door", Vector3(maint_x - 0.18, 1.06, maint_z), Vector3(0.38, 2.18, 1.16), "PORTA DA MANUTENÇÃO — TRANCADA", maint_cb, true, -PI / 2.0)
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

	# extintor de incêndio: parede direita, longe do corrimão e do mapa.
	var ext_x := w * 0.5 - 0.22
	var ext_z := 4.3
	var ext_mat := StandardMaterial3D.new()
	ext_mat.albedo_color = Color(0.56, 0.06, 0.04)
	ext_mat.roughness = 0.42
	ext_mat.metallic = 0.18
	var ext_mesh := CylinderMesh.new()
	ext_mesh.top_radius = 0.085
	ext_mesh.bottom_radius = 0.10
	ext_mesh.height = 0.52
	ext_mesh.radial_segments = 12
	var ext := MeshInstance3D.new()
	ext.mesh = ext_mesh
	ext.material_override = ext_mat
	ext.position = Vector3(ext_x, 0.62, ext_z)
	add_child(ext)
	box(Vector3(0.03, 0.55, 0.30), Vector3(w * 0.5 - 0.14, 0.62, ext_z), _mat_dark_metal, false)
	box(Vector3(0.16, 0.04, 0.24), Vector3(w * 0.5 - 0.18, 0.91, ext_z), _mat_metal, false)
	box(Vector3(0.16, 0.04, 0.24), Vector3(w * 0.5 - 0.18, 0.43, ext_z), _mat_metal, false)
	box(Vector3(0.05, 0.05, 0.05), Vector3(ext_x + 0.02, 0.98, ext_z), _mat_metal, false)
	box(Vector3(0.025, 0.36, 0.025), Vector3(ext_x + 0.09, 0.58, ext_z), _mat_dark_metal, false)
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

	# banco quebrado perto do elevador: uma perna a menos e marcas de uso.
	var bench_x := -1.45
	var bench_z := -9.1
	box(Vector3(1.20, 0.08, 0.38), Vector3(bench_x, 0.48, bench_z), _mat_wood, true)
	box(Vector3(1.20, 0.48, 0.06), Vector3(bench_x, 0.74, bench_z - 0.20), _mat_wood, true)
	for leg in [Vector3(bench_x - 0.48, 0.24, bench_z + 0.12), Vector3(bench_x + 0.48, 0.24, bench_z + 0.12), Vector3(bench_x - 0.48, 0.24, bench_z - 0.12)]:
		box(Vector3(0.07, 0.48, 0.07), leg, _mat_dark_metal, true)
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
		# luzes acesas por célula (sem shadows) para o labirinto gerado não ser breu
		for lr in range(1, rows, 3):
			for lc in range(1, cols, 3):
				_lamp(Vector3(x0 + (lc + 0.5) * cell, 2.7, z0 + (lr + 0.5) * cell),
					Color(0.56, 0.62, 0.53), 0.5, 5.4, false)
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
		doc_wall("lacre", sp0["pos"], float(sp0["yaw"]), sp0["area"], sp0["size"], "LER O AVISO DE LACRE", true, Vector2(0.32, 0.42))
	if spots.size() >= 2:
		var sp1: Dictionary = spots[1]
		doc_wall("aviso_func", sp1["pos"], float(sp1["yaw"]), sp1["area"], sp1["size"], "LER O AVISO AOS FUNCIONÁRIOS", true, Vector2(0.32, 0.42))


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
	# --- mochila da Oribela (etiqueta 5874) no topo da estante da prateleira 4
	var pack_mat := StandardMaterial3D.new()
	pack_mat.albedo_color = Color(0.19, 0.21, 0.15)
	pack_mat.roughness = 0.94
	var pack := Node3D.new()
	pack.position = Vector3(5.22, 2.205, -1.15)
	pack.rotation.y = -0.12
	add_child(pack)
	box(Vector3(0.36, 0.36, 0.26), Vector3(0, 0.18, 0), pack_mat, false, pack)
	box(Vector3(0.38, 0.08, 0.28), Vector3(0, 0.38, 0), pack_mat, false, pack)
	box(Vector3(0.26, 0.16, 0.08), Vector3(0, 0.14, 0.16), pack_mat, false, pack)
	# alça de mão no topo, tiras dos ombros penduradas e zíper dourado
	box(Vector3(0.12, 0.045, 0.035), Vector3(0, 0.445, -0.02), pack_mat, false, pack)
	for sx: float in [-0.11, 0.11]:
		box(Vector3(0.045, 0.34, 0.022), Vector3(sx, 0.21, 0.135), _mat_dark_metal, false, pack)
	box(Vector3(0.30, 0.014, 0.012), Vector3(0, 0.345, 0.135), _gold_material(), false, pack)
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
	# balcão de atendimento e sino
	box(Vector3(4.2, 0.95, 0.72), Vector3(0.0, 0.475, 4.4), _mat_wood, true)
	box(Vector3(4.3, 0.08, 0.86), Vector3(0.0, 0.99, 4.4), _mat_dark_metal, false)
	var bell := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 0.09
	bm.height = 0.14
	bell.mesh = bm
	bell.material_override = _mat_metal
	bell.position = Vector3(1.35, 1.04, 4.4)
	add_child(bell)
	interact("bell", Vector3(1.35, 1.0, 4.4), Vector3(0.3, 0.3, 0.3), "TOCAR O SINO", func() -> void:
		main.notify("O sino toca sozinho. A luz pisca. Alguma coisa parou na porta.")
		Audio.play_sfx("stinger_low", -10.0)
		Game.set_flag("bell_rang", true))
	# caderno de registro no balcão
	_desk_paper(-0.6, 1.032, 4.3, 0.2)
	interact("ledger", Vector3(-0.6, 1.05, 4.3), Vector3(0.45, 0.18, 0.4), "LER O CADERNO", func() -> void: main.read_ledger())
	# AVISO DAS PRATELEIRAS no balcão, à esquerda do caderno
	doc_flat("prateleiras", Vector3(-1.55, 1.0325, 4.4), 0.2, Vector3(-1.55, 1.07, 4.4), Vector3(0.34, 0.16, 0.34), "LER O AVISO DAS PRATELEIRAS", true, Vector2(0.26, 0.34))
	# lanterna de mesa: o verso do tíquete só aparece contra a luz
	box(Vector3(0.24, 0.05, 0.24), Vector3(0.55, 1.12, 4.3), _mat_dark_metal, false)
	box(Vector3(0.035, 0.38, 0.035), Vector3(0.55, 1.33, 4.3), _mat_metal, false)
	_lamp(Vector3(0.55, 1.55, 4.3), Color(1.0, 0.78, 0.44), 0.65, 3.0, false)
	interact("ticket_lamp", Vector3(0.55, 1.16, 4.3), Vector3(0.36, 0.35, 0.36), "ACENDER A LANTERNA", func() -> void: main.use_ticket_lamp())
	# gaveta com cadeado 0712
	box(Vector3(0.9, 0.22, 0.62), Vector3(2.1, 1.12, 4.1), _mat_metal, false)
	box(Vector3(0.12, 0.04, 0.02), Vector3(2.1, 1.15, 3.77), _mat_dark_metal, false)
	interact("drawer", Vector3(2.1, 1.05, 3.98), Vector3(0.9, 0.5, 0.4), "ABRIR A GAVETA", func() -> void: main.open_drawer())
	# portas: voltar ao labirinto; a antiga porta do Arquivo Morto foi removida
	# da Achados e Perdidos (o Arquivo continua acessível pelo labirinto).
	_door("labirinto", "LABIRINTO", "VOLTAR AO LABIRINTO", false, "", Vector3(-4.4, 0, d * 0.5), PI)
	box(Vector3(1.32, 2.32, 0.18), Vector3(4.4, 1.16, d * 0.5), _mat_concrete, true)
	# roupas penduradas, caixas, urso e objetos perdidos: cena, não loot
	for i in range(4):
		box(Vector3(1.3, 0.04, 0.04), Vector3(-7.2 + i * 0.62, 1.9, -4.8), _mat_dark_metal, false)
		box(Vector3(0.45, 0.8, 0.04), Vector3(-7.2 + i * 0.62, 1.45, -4.8), _mat_wood, false)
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
	box(Vector3(0.75, 1.7, 0.55), Vector3(0, 0.85, 0), _mat_stone, false, st)
	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.22
	sph.height = 0.44
	head.mesh = sph
	head.material_override = _mat_stone
	head.position = Vector3(0, 1.92, 0)
	st.add_child(head)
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
		interact("candle_" + candle_name, Vector3(x, 1.10, -3.02), Vector3(0.42, 0.50, 0.42), "ACENDER " + candle_name.to_upper(), func() -> void:
			flame.visible = true
			main.candle_step(candle_name))
	# sino na parede: suporte de madeira, corrente e sino de bronze (antes só
	# existia a área "TOCAR O SINO" — não havia sino nenhum para ver)
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.44, 0.31, 0.12)
	bronze.metallic = 0.82
	bronze.roughness = 0.42
	box(Vector3(1.30, 0.08, 0.12), Vector3(5.32, 2.60, 3.70), _mat_wood, false)
	box(Vector3(0.10, 0.34, 0.10), Vector3(5.94, 2.44, 3.70), _mat_wood, false)
	var bell_chain := MeshInstance3D.new()
	var bcm := CylinderMesh.new()
	bcm.top_radius = 0.020
	bcm.bottom_radius = 0.020
	bcm.height = 0.26
	bell_chain.mesh = bcm
	bell_chain.material_override = _mat_dark_metal
	bell_chain.position = Vector3(4.70, 2.42, 3.70)
	add_child(bell_chain)
	var bell := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.075
	bm.bottom_radius = 0.175
	bm.height = 0.30
	bell.mesh = bm
	bell.material_override = bronze
	bell.position = Vector3(4.70, 2.10, 3.70)
	add_child(bell)
	var bell_lip := MeshInstance3D.new()
	var blm := CylinderMesh.new()
	blm.top_radius = 0.19
	blm.bottom_radius = 0.19
	blm.height = 0.035
	bell_lip.mesh = blm
	bell_lip.material_override = bronze
	bell_lip.position = Vector3(4.70, 1.94, 3.70)
	add_child(bell_lip)
	var clapper := MeshInstance3D.new()
	var clm := SphereMesh.new()
	clm.radius = 0.045
	clm.height = 0.09
	clapper.mesh = clm
	clapper.material_override = _mat_dark_metal
	clapper.position = Vector3(4.70, 1.86, 3.70)
	add_child(clapper)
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
	for z in [0.2, 1.2, 2.0]:
		for sx in [-2.35, 2.35]:
			box(Vector3(2.5, 0.10, 0.42), Vector3(sx, 0.55, z), _mat_wood, true)
			box(Vector3(2.5, 0.55, 0.10), Vector3(sx, 0.28, z - 0.24), _mat_wood, true)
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
	# laptop cenográfico + interação
	box(Vector3(0.52, 0.035, 0.36), Vector3(-0.15, 0.80, -0.32), _mat_dark_metal, false)
	# teclado e moldura da tampa: sem isso a tela parecia um retângulo solto
	box(Vector3(0.44, 0.014, 0.20), Vector3(-0.15, 0.818, -0.29), _mat_metal, false)
	box(Vector3(0.54, 0.36, 0.022), Vector3(-0.15, 0.98, -0.49), _mat_dark_metal, false)
	var screen := box(Vector3(0.52, 0.34, 0.025), Vector3(-0.15, 0.98, -0.48), _mat_dark_metal, false)
	var scr := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.46, 0.28)
	scr.mesh = qm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.07, 0.12, 0.14)
	sm.emission_enabled = true
	sm.emission = Color(0.18, 0.42, 0.40)
	sm.emission_energy_multiplier = 0.7
	scr.material_override = sm
	scr.position = Vector3(-0.15, 0.98, -0.466)
	scr.rotation.y = 0.0
	add_child(scr)
	interact("laptop", Vector3(-0.15, 1.02, -0.35), Vector3(0.65, 0.5, 0.5), "USAR O LAPTOP", func() -> void: main.open_laptop())
	# almofada de couro escura na mesa: reduz o tampo branco e dá escala aos papéis
	var desk_pad_mat := StandardMaterial3D.new()
	desk_pad_mat.albedo_color = Color(0.09, 0.11, 0.08)
	desk_pad_mat.roughness = 0.92
	box(Vector3(1.18, 0.008, 0.62), Vector3(-0.18, 0.792, -0.18), desk_pad_mat, false)
	prop("binder_notebook", -0.78, -0.10, 0.3, 0.012, 0.792)
	prop("clipboard", 0.60, 0.01, -0.5, 0.021, 0.792)
	prop("stationery", 0.40, -0.02, 0.4, 0.042, 0.792)
	prop("notepads", -0.62, 0.00, -0.2, 0.0055, 0.792)
	_desk_paper(-0.70, 0.790, -0.56, -0.4)
	_desk_paper(-0.58, 0.7905, -0.50, -0.1)
	# nota amarela da senha: POEOERR + “tabela do Arquivo”
	var yellow := MeshInstance3D.new()
	var ym := PlaneMesh.new()
	ym.size = Vector2(0.18, 0.12)
	yellow.mesh = ym
	yellow.rotation.y = -0.35
	yellow.position = Vector3(0.52, 0.789, -0.22)
	var ymat := StandardMaterial3D.new()
	ymat.albedo_color = Color(0.78, 0.64, 0.24)
	ymat.roughness = 0.95
	yellow.material_override = ymat
	add_child(yellow)
	interact("note_poeoerr", Vector3(0.52, 0.86, -0.22), Vector3(0.27, 0.16, 0.22), "LER A NOTA AMARELA", func() -> void: main.read_poeoerr())
	# nota da Glados em cima da mesa: papel amassado VISÍVEL (antes só existia a
	# área de interação — dava para "ler o bilhete" sem ver papel nenhum)
	var bilhete := MeshInstance3D.new()
	var bmq := QuadMesh.new()
	bmq.size = Vector2(0.17, 0.13)
	bilhete.mesh = bmq
	var bmat := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/paper_document.png"):
		bmat.albedo_texture = load("res://assets/textures/paper_document.png")
	bmat.albedo_color = Color(0.93, 0.90, 0.80)
	bmat.roughness = 0.95
	bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bilhete.material_override = bmat
	bilhete.position = Vector3(0.78, 0.7895, -0.55)
	bilhete.rotation = Vector3(0.0, 0.35, deg_to_rad(-12.0))
	add_child(bilhete)
	interact("glados_note", Vector3(0.78, 0.85, -0.55), Vector3(0.26, 0.14, 0.26), "LER O BILHETE", func() -> void: main.read_glados_note())
	# REQUISIÇÃO DE MATERIAL (mesa do Lynnus) — nova, ao lado do teclado
	doc_flat("requisicao", Vector3(0.30, 0.7990, 0.02), 0.12, Vector3(0.30, 0.85, 0.02), Vector3(0.28, 0.14, 0.22), "LER A REQUISIÇÃO")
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
	interact("crypto_drawer", Vector3(7.2, 0.58, 0.62), Vector3(1.2, 0.5, 0.4), "ABRIR A GAVETA 03", func() -> void: main.open_crypto_drawer())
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
	interact("vhs_player", Vector3(6.6, 1.41, -4.3), Vector3(0.72, 0.46, 0.56), "COLOCAR UMA FITA", func() -> void: main.play_archive_tape())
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
	box(Vector3(0.8, 0.05, 0.55), Vector3(1.35, 1.45, -4.8), _mat_dark_metal, false)
	doc_flat("ficha_c11", Vector3(1.35, 1.4765, -4.8), 0.06, Vector3(1.35, 1.5, -4.84), Vector3(0.84, 0.4, 0.48), "LER A FICHA C-11")
	box(Vector3(0.8, 0.05, 0.55), Vector3(-3.6, 1.45, -4.8), _mat_dark_metal, false)
	doc_flat("ficha_c01", Vector3(-3.6, 1.4765, -4.8), -0.05, Vector3(-3.6, 1.5, -4.84), Vector3(0.84, 0.4, 0.48), "LER A FICHA C-01")
	# LOG DO LYNNUS e ANÁLISE DO EXTERIOR — JERICÓ na mesa de leitura
	doc_flat("log_lynnus", Vector3(6.35, 0.8925, -0.30), 0.10, Vector3(6.35, 0.95, -0.28), Vector3(0.42, 0.16, 0.40), "LER O LOG DO LYNNUS")
	doc_flat("analise_jerico", Vector3(6.35, 0.8925, 0.30), -0.08, Vector3(6.35, 0.95, 0.30), Vector3(0.42, 0.16, 0.40), "LER A ANÁLISE DO EXTERIOR")
	# caixa de efeitos pessoais (DIÁRIO DO CARLITO — ÚLTIMA PÁGINA) no chão, entre as estantes
	box(Vector3(0.45, 0.32, 0.35), Vector3(-5.15, 0.16, -5.3), _mat_metal, true)
	box(Vector3(0.47, 0.03, 0.37), Vector3(-5.15, 0.335, -5.3), _mat_dark_metal, false)
	box(Vector3(0.06, 0.10, 0.02), Vector3(-5.15, 0.26, -5.115), _gold_material(), false)
	doc_flat("diario_carlito", Vector3(-5.15, 0.353, -5.3), 0.12, Vector3(-5.15, 0.40, -5.22), Vector3(0.52, 0.40, 0.46), "LER A CAIXA DE EFEITOS PESSOAIS", true, Vector2(0.22, 0.30))
	_lamp(Vector3(-5.15, 1.25, -4.85), Color(0.74, 0.86, 0.74), 0.65, 2.8, false)
	# ficha C-13 e C-12 em suportes separados
	box(Vector3(0.8, 0.05, 0.55), Vector3(5.8, 1.45, -4.8), _mat_dark_metal, false)
	interact("ficha_c13", Vector3(5.78, 1.5, -4.84), Vector3(0.84, 0.4, 0.48), "LER A FICHA C-13", func() -> void: main.read_subject_file("C-13"))
	box(Vector3(0.8, 0.05, 0.55), Vector3(3.5, 1.45, -4.8), _mat_dark_metal, false)
	interact("ficha_c12", Vector3(3.5, 1.5, -4.8), Vector3(0.9, 0.4, 0.6), "LER A FICHA C-12", func() -> void: main.read_subject_file("C-12"))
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
		prop("old_bed_frame", x, -3.2, 0.0, 1.15, 0.0, false)
		box(Vector3(0.06, 1.35, 1.7), Vector3(x + 1.2, 0.68, -3.2), _mat_glass, false)
	# berçário ao fundo, 13 berços
	for i in range(13):
		var x := -7.2 + (i % 7) * 2.4
		var z := -0.2 if i < 7 else 1.6
		# berço de grade: a antiga "travessa" era uma chapa 0,86 × 0,62 que
		# tampava o colchão e deixava cada berço com cara de caixa preta
		box(Vector3(0.86, 0.40, 0.62), Vector3(x, 0.20, z), _mat_metal, true)
		box(Vector3(0.80, 0.07, 0.56), Vector3(x, 0.435, z), _mat_fabric, false)
		box(Vector3(0.035, 0.62, 0.62), Vector3(x - 0.43, 0.53, z), _mat_metal, false)
		box(Vector3(0.035, 0.62, 0.62), Vector3(x + 0.43, 0.53, z), _mat_metal, false)
		for side in [-1.0, 1.0]:
			box(Vector3(0.86, 0.03, 0.03), Vector3(x, 0.84, z + side * 0.295), _mat_metal, false)
			for k in range(5):
				box(Vector3(0.018, 0.37, 0.018), Vector3(x - 0.30 + k * 0.15, 0.655, z + side * 0.295), _mat_metal, false)
	# cortina de observação e vidro escuro
	box(Vector3(5.4, 2.4, 0.10), Vector3(5.4, 1.2, -d * 0.5 + 0.12), _mat_glass, false)
	box(Vector3(5.5, 0.12, 0.35), Vector3(5.4, 2.42, -d * 0.5 + 0.20), _mat_dark_metal, false)
	# caixa de música em uma mesa
	box(Vector3(1.6, 0.75, 0.8), Vector3(6.8, 0.38, 1.4), _mat_wood, true)
	box(Vector3(0.56, 0.20, 0.40), Vector3(6.8, 0.85, 1.4), _mat_wood, false)
	for i in range(5):
		var kb := box(Vector3(0.055, 0.025, 0.09), Vector3(6.58 + i * 0.11, 0.96, 1.4), _mat_metal, false)
	interact("music_box", Vector3(6.8, 0.95, 1.4), Vector3(0.7, 0.5, 0.5), "TOCAR A CAIXA DE MÚSICA", func() -> void: main.nursery_music_box())
	# ETIQUETA DE BERÇO amarrada na grade do último berço (x 4,8 · z 1,6)
	doc_wall("etiqueta_berco", Vector3(4.72, 0.74, 1.912), 0.0, Vector3(4.72, 0.74, 2.04), Vector3(0.34, 0.36, 0.26), "LER A ETIQUETA DE BERÇO", true, Vector2(0.17, 0.13))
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
	box(Vector3(13.0, 0.12, 1.6), Vector3(-1.0, 2.45, 1.6), _mat_metal, true)
	for x in [-7.0, -3.5, 0.0, 3.5, 6.5]:
		# postes, não paredes de 1,6 m: os antigos blocos ocultavam as válvulas
		box(Vector3(0.12, 2.45, 0.12), Vector3(x, 1.22, 1.6), _mat_dark_metal, true)
	# painel de fusíveis: armário com porta, bornes, cabos e indicadores
	_machine_fuse_panel()
	interact("fuse_panel", Vector3(7.58, 1.5, -2.28), Vector3(1.70, 1.7, 0.50), "INSERIR OS FUSÍVEIS", func() -> void: main.machine_panel())
	# ORDEM DE SERVIÇO — TURNO DA NOITE: placa ao lado do painel de fusíveis
	box(Vector3(0.40, 0.52, 0.025), Vector3(6.28, 1.50, -2.185), _mat_dark_metal, false)
	doc_wall("ordem_servico", Vector3(6.28, 1.50, -2.168), 0.0, Vector3(6.28, 1.50, -2.02), Vector3(0.38, 0.56, 0.34), "LER A ORDEM DE SERVIÇO", true, Vector2(0.32, 0.44))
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
		interact("valve_" + nm, Vector3(x, 1.2, z + 0.38), Vector3(0.7, 0.9, 0.45), "GIRAR VÁLVULA " + nm, func() -> void: main.valve_step(nm))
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
	box(Vector3(2.4, 2.8, 0.10), Vector3(0, 1.4, ez), _mat_dark_metal, false)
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
	# chão/fosso e vapor
	for i in range(4):
		var p := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(randf_range(0.4, 1.3), randf_range(0.4, 1.0))
		p.mesh = pm
		p.position = Vector3(randf_range(-6, 6), 0.012, randf_range(-4, 5))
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
	var steel := StandardMaterial3D.new()
	steel.albedo_color = tint
	steel.metallic = 0.42
	steel.roughness = 0.58
	var band := StandardMaterial3D.new()
	band.albedo_color = Color(0.10, 0.11, 0.10)
	band.metallic = 0.55
	band.roughness = 0.46
	var gauge := StandardMaterial3D.new()
	gauge.albedo_color = Color(0.035, 0.045, 0.040)
	gauge.metallic = 0.30
	gauge.roughness = 0.32
	gauge.emission_enabled = true
	gauge.emission = Color(0.54, 0.34, 0.08)
	gauge.emission_energy_multiplier = 0.35
	# colisão invisível com a mesma pegada da caldeira antiga
	var col := StaticBody3D.new()
	col.name = "BoilerCollision_" + label
	col.position = Vector3(x, 1.30, z)
	add_child(col)
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 2.6, 2.0)
	var hit := CollisionShape3D.new()
	hit.shape = shape
	col.add_child(hit)
	# base, corpo e cintas
	box(Vector3(2.35, 0.16, 2.35), Vector3(x, 0.08, z), _mat_concrete, true)
	_machine_cyl(0.95, 2.60, Vector3(x, 1.55, z), steel, null, Vector3.ZERO, 28)
	for ry in [0.30, 0.80, 1.45, 2.10, 2.75]:
		_machine_cyl(1.01, 0.065, Vector3(x, ry, z), band, null, Vector3.ZERO, 28)
	_machine_cyl(1.04, 0.12, Vector3(x, 0.25, z), _mat_metal, null, Vector3.ZERO, 28)
	_machine_cyl(0.78, 0.10, Vector3(x, 2.91, z), _mat_metal, null, Vector3.ZERO, 24)
	# ombro cônico e tampo abaulado: evita a leitura de barril
	var shoulder := CylinderMesh.new()
	shoulder.top_radius = 0.26
	shoulder.bottom_radius = 0.78
	shoulder.height = 0.34
	shoulder.radial_segments = 28
	var shoulder_mi := MeshInstance3D.new()
	shoulder_mi.mesh = shoulder
	shoulder_mi.material_override = steel
	shoulder_mi.position = Vector3(x, 3.02, z)
	add_child(shoulder_mi)
	var dome := SphereMesh.new()
	dome.radius = 0.78
	dome.height = 0.42
	var dome_mi := MeshInstance3D.new()
	dome_mi.mesh = dome
	dome_mi.material_override = steel
	dome_mi.position = Vector3(x, 3.13, z)
	dome_mi.scale = Vector3(1.0, 0.45, 1.0)
	add_child(dome_mi)
	# chaminé: topo em 3,83 m; tubos em z=-6,5, viga em z=-4,7, caldeira em z=-3,8.
	# A vista frontal sugere contato; não há captura lateral conclusiva da folga.
	_machine_cyl(0.19, 0.82, Vector3(x + 0.50, 3.42, z), _mat_metal)
	_machine_cyl(0.28, 0.08, Vector3(x + 0.50, 3.85, z), band)
	# porta de inspeção e fecho
	box(Vector3(0.48, 0.62, 0.06), Vector3(x, 0.90, z + 0.94), _mat_dark_metal, false)
	box(Vector3(0.58, 0.06, 0.05), Vector3(x, 1.22, z + 0.95), _mat_metal, false)
	box(Vector3(0.08, 0.08, 0.05), Vector3(x + 0.22, 0.94, z + 0.97), _mat_metal, false)
	# manômetro frontal, maior para leitura a 4 m
	_machine_cyl(0.26, 0.06, Vector3(x + 0.42, 1.90, z + 0.94), _mat_metal, null, Vector3(PI / 2.0, 0, 0), 24)
	_machine_cyl(0.215, 0.015, Vector3(x + 0.42, 1.90, z + 0.975), gauge, null, Vector3(PI / 2.0, 0, 0), 24)
	box(Vector3(0.028, 0.18, 0.012), Vector3(x + 0.42, 1.96, z + 0.990), _mat_dark_metal, false)
	# placa física com o nome da caldeira
	_sign(label, Vector3(x, 2.47, z + 1.02), Vector2(0.64, 0.16), 0.0, ArchiveTokens.BONE)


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
	var wheel_root := Node3D.new()
	wheel_root.position = Vector3(x, 1.45, z + 0.38)
	wheel_root.rotation.x = PI / 2.0
	add_child(wheel_root)
	var wm := TorusMesh.new()
	wm.inner_radius = 0.22
	wm.outer_radius = 0.36
	wm.rings = 24
	var wheel := MeshInstance3D.new()
	wheel.mesh = wm
	wheel.material_override = wmat
	wheel_root.add_child(wheel)
	for i in range(3):
		var spoke := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.56, 0.035, 0.035)
		spoke.mesh = sm
		spoke.material_override = wmat
		spoke.rotation.z = i * PI / 3.0
		wheel_root.add_child(spoke)
	_machine_cyl(0.105, 0.10, Vector3(x, 1.45, z + 0.40), metal, null, Vector3(PI / 2.0, 0, 0))
	# tubo de derivação atrás do pedestal
	_machine_cyl(0.09, 0.80, Vector3(x, 1.10, z - 0.68), metal, null, Vector3(PI / 2.0, 0, 0))
	# etiqueta física A/B/C
	_sign(nm, Vector3(x, 1.95, z + 0.38), Vector2(0.34, 0.17), 0.0, ArchiveTokens.BONE)


func _machine_fuse_panel() -> void:
	var px := 7.5
	var pz := -2.6
	# armário e moldura, na posição antiga
	box(Vector3(2.0, 1.6, 0.22), Vector3(px, 1.55, pz), _mat_dark_metal, true)
	box(Vector3(2.16, 0.08, 0.30), Vector3(px, 2.38, pz), _mat_metal, false)
	box(Vector3(2.16, 0.08, 0.30), Vector3(px, 0.72, pz), _mat_metal, false)
	for sx in [-1.0, 1.0]:
		box(Vector3(0.08, 1.72, 0.30), Vector3(px + sx * 0.96, 1.55, pz), _mat_metal, false)
	# porta aberta rente à lateral esquerda, sem cobrir os bornes
	var door_root := Node3D.new()
	door_root.position = Vector3(px - 1.02, 1.55, pz + 0.16)
	door_root.rotation.y = -PI / 2.0
	add_child(door_root)
	box(Vector3(0.90, 1.40, 0.04), Vector3(0.45, 0, 0), _mat_metal, false, door_root)
	box(Vector3(0.08, 0.08, 0.05), Vector3(0.80, -0.05, 0.05), _mat_dark_metal, false, door_root)
	# fundo rebaixado do armário
	box(Vector3(1.80, 1.40, 0.06), Vector3(px, 1.55, pz + 0.08), _mat_dark_metal, false)
	# barramentos de cobre e fusíveis cerâmicos, legíveis de frente
	for row in range(3):
		box(Vector3(1.52, 0.035, 0.02), Vector3(px, 1.92 - row * 0.36, pz + 0.215), _gold_material(), false)
	var fuse_mat := StandardMaterial3D.new()
	fuse_mat.albedo_color = Color(0.62, 0.55, 0.40)
	fuse_mat.metallic = 0.10
	fuse_mat.roughness = 0.72
	# três colunas de fusíveis, visíveis de frente
	for ci in range(3):
		var fx := px - 0.56 + ci * 0.56
		for row in range(3):
			var fy := 1.92 - row * 0.36
			box(Vector3(0.30, 0.24, 0.05), Vector3(fx, fy, pz + 0.17), _mat_dark_metal, false)
			_machine_cyl(0.072, 0.16, Vector3(fx, fy, pz + 0.24), fuse_mat, null, Vector3(PI / 2.0, 0, 0), 12)
	# LEDs de estado e cabos para o teto
	for i in range(3):
		var led_mat := StandardMaterial3D.new()
		led_mat.albedo_color = Color(0.08, 0.35, 0.12) if i != 1 else Color(0.42, 0.22, 0.05)
		led_mat.emission_enabled = true
		led_mat.emission = led_mat.albedo_color
		led_mat.emission_energy_multiplier = 1.2
		var led := MeshInstance3D.new()
		var lm := SphereMesh.new()
		lm.radius = 0.035
		lm.height = 0.07
		led.mesh = lm
		led.material_override = led_mat
		led.position = Vector3(px - 0.50 + i * 0.50, 2.22, pz + 0.18)
		add_child(led)
		_machine_cyl(0.025, 0.75, Vector3(px - 0.45 + i * 0.45, 2.82, pz + 0.06), _mat_dark_metal)
	# placa física do painel
	_sign("FUSÍVEIS", Vector3(px, 2.58, pz + 0.16), Vector2(0.90, 0.18), 0.0, ArchiveTokens.AMBER)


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
	interact("memory_bench", Vector3(-0.25, 1.0, -2.0), Vector3(2.8, 0.6, 0.9), "EXAMINAR A BANCADA", func() -> void: main.open_quarto_memory())
	# RECIBO DE CONSERTO — JERICÓ na ponta direita da bancada
	doc_flat("recibo_jerico", Vector3(1.42, 0.9625, -2.35), -0.12, Vector3(1.42, 1.00, -2.30), Vector3(0.38, 0.18, 0.38), "LER O RECIBO DE CONSERTO", true, Vector2(0.20, 0.28))
	_lamp(Vector3(1.25, 1.70, -2.20), Color(0.94, 0.40, 0.18), 0.55, 2.4, false)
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
	_lamp(Vector3(2.0, 1.28, 0.65), Color(1.0, 0.86, 0.58), 0.55, 2.8, false)
	# cama e armário: o “Quarto?” precisa ler como quarto, não só como bancada
	box(Vector3(1.35, 0.35, 2.0), Vector3(-2.8, 0.175, 0.7), _mat_wood, true)
	box(Vector3(1.25, 0.16, 1.9), Vector3(-2.8, 0.43, 0.7), _mat_fabric, false)
	box(Vector3(0.82, 0.10, 0.42), Vector3(-2.8, 0.56, 1.35), _mat_fabric, false)
	box(Vector3(1.36, 0.78, 0.10), Vector3(-2.8, 0.60, 1.76), _mat_wood, true)
	_lamp(Vector3(-2.8, 1.25, 1.25), Color(0.86, 0.66, 0.42), 0.90, 3.6, false)
	box(Vector3(1.4, 2.2, 0.6), Vector3(3.0, 1.1, -2.7), _mat_wood, true)
	box(Vector3(0.035, 0.62, 0.50), Vector3(3.0, 1.10, -2.39), _mat_dark_metal, false)
	# parede de câmeras antigas
	for i in range(5):
		box(Vector3(0.45, 0.30, 0.25), Vector3(-3.4 + i * 0.48, 1.85 + (i % 2) * 0.22, -3.8), _mat_dark_metal, false)
	# luz vermelha de darkroom
	_lamp(Vector3(0.0, 2.7, 0.0), Color(0.80, 0.12, 0.08), 1.9, 7.0, true)
	_lamp(Vector3(0.0, 1.9, -2.6), Color(0.92, 0.30, 0.12), 1.0, 3.5, false)
	# parede secreta atrás da bancada: painel, não porta de sala
	var secret := box(Vector3(2.4, 2.2, 0.12), Vector3(0, 1.1, -d * 0.5 + 0.12), _mat_wood, false)
	secret.set_meta("secret_wall", true)
	box(Vector3(0.035, 1.75, 0.02), Vector3(-1.06, 1.1, -3.81), _mat_dark_metal, false)
	box(Vector3(0.035, 1.75, 0.02), Vector3(1.06, 1.1, -3.81), _mat_dark_metal, false)
	box(Vector3(2.1, 0.035, 0.02), Vector3(0, 1.92, -3.81), _mat_dark_metal, false)
	interact("secret_wall", Vector3(0, 1.1, -3.5), Vector3(2.6, 2.2, 0.5), "ATRAVESSAR A PAREDE", func() -> void: main.enter_chrysalis())
	# fotos na parede
	for i in range(4):
		box(Vector3(0.38, 0.28, 0.012), Vector3(-1.4 + i * 0.46, 1.75, -4.0), _mat_paper, false)
	_papers_on_floor(1.8, 1.1, 2)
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
	# crisálida central
	box(Vector3(1.2, 2.5, 1.2), Vector3(0, 1.25, 0), _mat_dark_metal, false)
	# interior escuro + tampa frontal que abre na cutscene (opção 1: ele entra)
	var cavity_mat := StandardMaterial3D.new()
	cavity_mat.albedo_color = Color(0.015, 0.012, 0.010)
	cavity_mat.roughness = 0.92
	box(Vector3(1.0, 2.16, 0.02), Vector3(0, 1.25, 0.614), cavity_mat, false)
	_chrysalis_lid = Node3D.new()
	_chrysalis_lid.name = "ChrysalisLid"
	_chrysalis_lid.position = Vector3(-0.52, 1.25, 0.665)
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
		box(Vector3(0.8, 1.8, 0.8), Vector3(px, 0.9, pz), _mat_stone, true, pods)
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
	Audio.play_sfx("door_creak", -12.0)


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
