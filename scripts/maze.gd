class_name MazeBuilder
extends Node3D
## Labirinto procedural do Arquivo.
##
## Gera um labirinto "trançado" (braided) em grade 21x21, com corredores de
## 4,2 m, paredes de 3,1 m e oito portas que teleportam para salas separadas.
## A malha é construída em três superfícies (piso/parede/teto) e a colisão é
## um único trimesh — barato o bastante para reconstruir a cada volta de sala.

signal door_requested(door_id: String, room_id: int, title: String)
signal door_locked(title: String, key_id: String)

const W := 51
const H := 51
const CELL := 4.0
const HEIGHT := 3.1
const WALL_INSET := 0.04
const WALL_T := 0.22

const ROOM_DEFS := [
	{"title": "Escritório", "kind": "escritorio", "locked": false, "key": ""},
	{"title": "Enfermaria", "kind": "enfermaria", "locked": false, "key": ""},
	{"title": "Livraria", "kind": "livraria", "locked": false, "key": ""},
	{"title": "Capela", "kind": "capela", "locked": false, "key": ""},
	{"title": "Caldeira", "kind": "caldeira", "locked": false, "key": ""},
	{"title": "Quarto de Carlito", "kind": "quarto", "locked": false, "key": ""},
	{"title": "Manutenção", "kind": "manutencao", "locked": false, "key": ""},
	{"title": "Depósito", "kind": "deposito", "locked": false, "key": ""},
	{"title": "Sala dos Arquivos", "kind": "arquivos", "locked": true, "key": "chave_arquivo"},
	{"title": "Saída", "kind": "saida", "locked": true, "key": "chave_saida"},
]

var maze_seed: int = 19740612
var walk: Array = []
var doors: Array[Dictionary] = []
var spawn_position := Vector3.ZERO
var spawn_yaw := 0.0
var entity_spawn_position := Vector3.ZERO

var _rng := RandomNumberGenerator.new()
var _astar := AStarGrid2D.new()
var _wall_mat: StandardMaterial3D
var _floor_mat: StandardMaterial3D
var _ceil_mat: StandardMaterial3D
var _trim_mat: StandardMaterial3D
var _door_mat: StandardMaterial3D
var _prop_wood: StandardMaterial3D
var _prop_metal: StandardMaterial3D
var _prop_paper: StandardMaterial3D


func build() -> void:
	_rng.seed = maze_seed
	_generate_grid()
	_place_doors()
	_pick_spawns()
	_build_mesh()
	_build_collision()
	_build_lights()
	_build_props()
	_build_decals()
	_build_dust()
	_build_doors()
	_build_nav()


# ---------------------------------------------------------------- geração

func _generate_grid() -> void:
	walk.clear()
	for z in H:
		var row: Array[int] = []
		row.resize(W)
		row.fill(0)
		walk.append(row)
	# DFS em células ímpares
	var stack: Array[Vector2i] = [Vector2i(1, 1)]
	walk[1][1] = 1
	var dirs := [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]
	while not stack.is_empty():
		var c: Vector2i = stack.back()
		var options: Array[Vector2i] = []
		for d: Vector2i in dirs:
			var n: Vector2i = c + d
			if n.x > 0 and n.x < W - 1 and n.y > 0 and n.y < H - 1 and walk[n.y][n.x] == 0:
				options.append(n)
		if options.is_empty():
			stack.pop_back()
			continue
		var chosen: Vector2i = options[_rng.randi_range(0, options.size() - 1)]
		var mid: Vector2i = c + (chosen - c) / 2
		walk[mid.y][mid.x] = 1
		walk[chosen.y][chosen.x] = 1
		stack.append(chosen)
	# trançar: abre becos sem saída para criar rotas circulares
	for _i in range(240):
		var deads := _dead_ends()
		if deads.is_empty():
			break
		var c: Vector2i = deads[_rng.randi_range(0, deads.size() - 1)]
		var opened := false
		var shuffled := dirs.duplicate()
		_shuffle(shuffled)
		for d: Vector2i in shuffled:
			var n: Vector2i = c + d
			if n.x > 0 and n.x < W - 1 and n.y > 0 and n.y < H - 1 and walk[n.y][n.x] == 0:
				var beyond: Vector2i = n + d
				if beyond.x > 0 and beyond.x < W - 1 and beyond.y > 0 and beyond.y < H - 1 and walk[beyond.y][beyond.x] == 1:
					walk[n.y][n.x] = 1
					opened = true
					break
		if not opened:
			# vira corredor cego em passagem para o vizinho mais próximo
			for d: Vector2i in shuffled:
				var n: Vector2i = c + d
				if n.x > 0 and n.x < W - 1 and n.y > 0 and n.y < H - 1 and walk[n.y][n.x] == 0:
					walk[n.y][n.x] = 1
					break


func _dead_ends() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for z in range(1, H - 1):
		for x in range(1, W - 1):
			if walk[z][x] != 1:
				continue
			var n := 0
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p: Vector2i = Vector2i(x, z) + d
				if p.x >= 0 and p.x < W and p.y >= 0 and p.y < H and walk[p.y][p.x] == 1:
					n += 1
			if n <= 1:
				out.append(Vector2i(x, z))
	return out


func _shuffle(arr: Array) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


func _place_doors() -> void:
	doors.clear()
	var candidates: Array[Dictionary] = []
	for z in range(1, H - 1):
		for x in range(1, W - 1):
			if walk[z][x] != 1:
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n: Vector2i = Vector2i(x, z) + d
				if walk[n.y][n.x] == 0:
					candidates.append({"cell": Vector2i(x, z), "dir": d})
	_shuffle(candidates)
	var chosen: Array[Vector2i] = []
	for cand: Dictionary in candidates:
		if doors.size() >= ROOM_DEFS.size():
			break
		var c: Vector2i = cand["cell"]
		var ok := true
		for other: Vector2i in chosen:
			if absi(other.x - c.x) + absi(other.y - c.y) < 10:
				ok = false
				break
		if not ok:
			continue
		chosen.append(c)
		var d: Vector2i = cand["dir"]
		var def: Dictionary = ROOM_DEFS[doors.size()]
		var boundary := _door_transform(c, d)
		doors.append({
			"id": "D%02d" % (doors.size() + 1),
			"room_id": doors.size(),
			"title": str(def["title"]),
			"kind": str(def["kind"]),
			"locked": bool(def.get("locked", false)),
			"key": str(def.get("key", "")),
			"cell": c,
			"dir": d,
			"position": boundary["position"],
			"yaw": boundary["yaw"],
			"normal": boundary["normal"],
		})


func _door_transform(cell: Vector2i, dir: Vector2i) -> Dictionary:
	var cx := (cell.x + 0.5) * CELL
	var cz := (cell.y + 0.5) * CELL
	# parede entre a célula e o vizinho
	var px := cx + dir.x * CELL * 0.5
	var pz := cz + dir.y * CELL * 0.5
	var yaw := 0.0
	if dir.x == 1:
		yaw = -PI / 2.0
	elif dir.x == -1:
		yaw = PI / 2.0
	elif dir.y == 1:
		yaw = PI
	else:
		yaw = 0.0
	return {"position": Vector3(px, 0.0, pz), "yaw": yaw, "normal": Vector3(dir.x, 0, dir.y)}


func _pick_spawns() -> void:
	var cells: Array[Vector2i] = []
	for z in range(1, H - 1):
		for x in range(1, W - 1):
			if walk[z][x] == 1:
				cells.append(Vector2i(x, z))
	_shuffle(cells)
	var best: Vector2i = cells[0]
	var best_d := -1
	for c: Vector2i in cells:
		var d := 999
		for door: Dictionary in doors:
			var dc: Vector2i = door["cell"]
			d = mini(d, absi(dc.x - c.x) + absi(dc.y - c.y))
		if d > best_d:
			best_d = d
			best = c
	spawn_position = cell_to_world(best) + Vector3(0, 0.05, 0)
	# olha para o corredor mais longo a partir do spawn
	var best_dir := Vector2i(1, 0)
	var best_len := -1
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var steps := 0
		var p: Vector2i = best
		for _s in range(1, 9):
			p += d
			if is_walkable_cell(p):
				steps += 1
			else:
				break
		if steps > best_len:
			best_len = steps
			best_dir = d
	spawn_yaw = atan2(-float(best_dir.x), -float(best_dir.y))
	# criatura começa longe
	var far := best
	var far_d := -1
	for c: Vector2i in cells:
		var d := absi(c.x - best.x) + absi(c.y - best.y)
		if d > far_d:
			far_d = d
			far = c
	entity_spawn_position = cell_to_world(far)


# ---------------------------------------------------------------- malha

func _mat(path: String, rough: float, tint: Color, triplanar := false, uv_scale := 0.30) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = 0.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	m.uv1_scale = Vector3(1, 1, 1)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var normal_path := path.replace(".png", "_normal.png")
	if ResourceLoader.exists(normal_path):
		m.normal_enabled = true
		m.normal_texture = load(normal_path)
		m.normal_scale = 0.6
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_triplanar_sharpness = 3.0
		m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	return m


func _build_mesh() -> void:
	_wall_mat = _mat("res://assets/textures/wall_wallpaper.png", 0.96, Color(0.86, 0.84, 0.74), true, 0.26)
	_floor_mat = _mat("res://assets/textures/floor_concrete.png", 0.98, Color(0.42, 0.43, 0.38), true, 0.40)
	_ceil_mat = _mat("res://assets/textures/ceiling.png", 1.0, Color(0.34, 0.35, 0.31), true, 0.45)
	_trim_mat = _mat("res://assets/textures/metal_detail.png", 0.5, Color(0.42, 0.45, 0.42))
	_trim_mat.metallic = 0.55
	_prop_wood = _mat("res://assets/textures/wood_detail.png", 0.85, Color(0.64, 0.50, 0.34))
	_prop_metal = _mat("res://assets/textures/metal_detail.png", 0.6, Color(0.36, 0.38, 0.36))
	_prop_metal.metallic = 0.45
	_prop_paper = _mat("res://assets/textures/paper_detail.png", 1.0, Color(0.82, 0.77, 0.62))
	_door_mat = _mat("res://assets/textures/door_metal.png", 0.62, Color(0.90, 0.92, 0.84))
	_door_mat.metallic = 0.42
	_door_mat.normal_enabled = true
	_door_mat.normal_texture = load("res://assets/textures/door_metal_normal.png")
	_door_mat.normal_scale = 0.9
	_trim_mat.metallic = 0.55

	var floor_st := SurfaceTool.new()
	var ceil_st := SurfaceTool.new()
	var wall_st := SurfaceTool.new()
	floor_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	ceil_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	wall_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for z in range(1, H - 1):
		for x in range(1, W - 1):
			if walk[z][x] != 1:
				continue
			var x0 := x * CELL
			var x1 := x0 + CELL
			var z0 := z * CELL
			var z1 := z0 + CELL
			_quad(floor_st, Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3(x0, 0, z1), Vector3.UP, 0.0)
			_quad(ceil_st, Vector3(x0, HEIGHT, z1), Vector3(x1, HEIGHT, z1), Vector3(x1, HEIGHT, z0), Vector3(x0, HEIGHT, z0), Vector3.DOWN, 0.0)
			# paredes como caixas: fecham os cantos e evitam vazamento de luz
			if walk[z][x - 1] == 0:
				_add_box(wall_st, Vector3(x0, HEIGHT * 0.5, (z0 + z1) * 0.5), Vector3(WALL_T, HEIGHT, CELL + WALL_T))
			if walk[z][x + 1] == 0:
				_add_box(wall_st, Vector3(x1, HEIGHT * 0.5, (z0 + z1) * 0.5), Vector3(WALL_T, HEIGHT, CELL + WALL_T))
			if walk[z - 1][x] == 0:
				_add_box(wall_st, Vector3((x0 + x1) * 0.5, HEIGHT * 0.5, z0), Vector3(CELL + WALL_T, HEIGHT, WALL_T))
			if walk[z + 1][x] == 0:
				_add_box(wall_st, Vector3((x0 + x1) * 0.5, HEIGHT * 0.5, z1), Vector3(CELL + WALL_T, HEIGHT, WALL_T))

	_add_surface("Floor", floor_st.commit(), _floor_mat)
	_add_surface("Ceiling", ceil_st.commit(), _ceil_mat)
	_add_surface("Walls", wall_st.commit(), _wall_mat)


func _add_surface(name: String, mesh: ArrayMesh, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.material_override = mat
	add_child(mi)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3, uv_offset: float) -> void:
	var ua := Vector2(0, 0)
	var ub := Vector2(a.distance_to(b) / 2.0, 0)
	var uc := Vector2(a.distance_to(b) / 2.0, a.distance_to(d) / 2.0)
	var ud := Vector2(0, a.distance_to(d) / 2.0)
	for item: Array in [[a, ua], [b, ub], [c, uc], [a, ua], [c, uc], [d, ud]]:
		var p: Vector3 = item[0]
		var uv: Vector2 = item[1]
		st.set_normal(normal)
		st.set_uv(uv + Vector2(uv_offset, uv_offset))
		st.add_vertex(p)


func _add_box(st: SurfaceTool, center: Vector3, size: Vector3) -> void:
	var h := size * 0.5
	var p := [
		center + Vector3(-h.x, -h.y, -h.z),
		center + Vector3(h.x, -h.y, -h.z),
		center + Vector3(h.x, -h.y, h.z),
		center + Vector3(-h.x, -h.y, h.z),
		center + Vector3(-h.x, h.y, -h.z),
		center + Vector3(h.x, h.y, -h.z),
		center + Vector3(h.x, h.y, h.z),
		center + Vector3(-h.x, h.y, h.z),
	]
	# +Y, -Y, +X, -X, +Z, -Z
	_quad(st, p[4], p[5], p[6], p[7], Vector3.UP, 0.0)
	_quad(st, p[3], p[2], p[1], p[0], Vector3.DOWN, 0.0)
	_quad(st, p[1], p[2], p[6], p[5], Vector3.RIGHT, 0.0)
	_quad(st, p[0], p[4], p[7], p[3], Vector3.LEFT, 0.0)
	_quad(st, p[2], p[3], p[7], p[6], Vector3.BACK, 0.0)
	_quad(st, p[0], p[1], p[5], p[4], Vector3.FORWARD, 0.0)


func _build_collision() -> void:
	var faces := PackedVector3Array()
	for z in range(1, H - 1):
		for x in range(1, W - 1):
			if walk[z][x] != 1:
				continue
			var x0 := x * CELL
			var x1 := x0 + CELL
			var z0 := z * CELL
			var z1 := z0 + CELL
			faces.append_array(PackedVector3Array([Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(x1, 0, z1)]))
			faces.append_array(PackedVector3Array([Vector3(x0, 0, z0), Vector3(x1, 0, z1), Vector3(x0, 0, z1)]))
			faces.append_array(PackedVector3Array([Vector3(x0, HEIGHT, z1), Vector3(x1, HEIGHT, z1), Vector3(x1, HEIGHT, z0)]))
			faces.append_array(PackedVector3Array([Vector3(x0, HEIGHT, z1), Vector3(x1, HEIGHT, z0), Vector3(x0, HEIGHT, z0)]))
			if walk[z][x - 1] == 0:
				faces.append_array(_box_faces(Vector3(x0, HEIGHT * 0.5, (z0 + z1) * 0.5), Vector3(WALL_T, HEIGHT, CELL + WALL_T)))
			if walk[z][x + 1] == 0:
				faces.append_array(_box_faces(Vector3(x1, HEIGHT * 0.5, (z0 + z1) * 0.5), Vector3(WALL_T, HEIGHT, CELL + WALL_T)))
			if walk[z - 1][x] == 0:
				faces.append_array(_box_faces(Vector3((x0 + x1) * 0.5, HEIGHT * 0.5, z0), Vector3(CELL + WALL_T, HEIGHT, WALL_T)))
			if walk[z + 1][x] == 0:
				faces.append_array(_box_faces(Vector3((x0 + x1) * 0.5, HEIGHT * 0.5, z1), Vector3(CELL + WALL_T, HEIGHT, WALL_T)))
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	var body := StaticBody3D.new()
	body.name = "Collision"
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	add_child(body)


func _box_faces(center: Vector3, size: Vector3) -> PackedVector3Array:
	var h := size * 0.5
	var p := [
		center + Vector3(-h.x, -h.y, -h.z),
		center + Vector3(h.x, -h.y, -h.z),
		center + Vector3(h.x, -h.y, h.z),
		center + Vector3(-h.x, -h.y, h.z),
		center + Vector3(-h.x, h.y, -h.z),
		center + Vector3(h.x, h.y, -h.z),
		center + Vector3(h.x, h.y, h.z),
		center + Vector3(-h.x, h.y, h.z),
	]
	var f := PackedVector3Array()
	for quad: Array in [[p[4], p[5], p[6], p[7]], [p[3], p[2], p[1], p[0]], [p[1], p[2], p[6], p[5]], [p[0], p[4], p[7], p[3]], [p[2], p[3], p[7], p[6]], [p[0], p[1], p[5], p[4]]]:
		var a: Vector3 = quad[0]
		var b: Vector3 = quad[1]
		var c: Vector3 = quad[2]
		var d: Vector3 = quad[3]
		f.append_array(PackedVector3Array([a, b, c, a, c, d]))
	return f


func _build_lights() -> void:
	var cells: Array[Vector2i] = []
	for z in range(1, H - 1):
		for x in range(1, W - 1):
			if walk[z][x] == 1:
				cells.append(Vector2i(x, z))
	_shuffle(cells)
	var used := 0
	for c: Vector2i in cells:
		if used >= 26:
			break
		var p := cell_to_world(c) + Vector3(0, HEIGHT - 0.18, 0)
		if _near_door(p, 3.0):
			continue
		var zone := 0 if c.x < W / 3 else (1 if c.x < (2 * W) / 3 else 2)
		var col := Color(0.55, 0.85, 0.58) if zone == 0 else (Color(0.95, 0.62, 0.30) if zone == 1 else Color(0.42, 0.66, 0.95))
		if used % 4 == 1:
			col = Color(0.55, 0.82, 0.62)
		elif used % 4 == 3:
			col = Color(0.95, 0.56, 0.28)
		var light := OmniLight3D.new()
		light.position = p
		light.light_color = col
		light.light_energy = 1.75
		light.omni_range = 7.4
		light.omni_attenuation = 2.0
		light.shadow_enabled = used < 2
		light.set_meta("flicker", _rng.randf_range(0.0, 6.28))
		light.set_meta("base_energy", light.light_energy)
		add_child(light)
		var fixture := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.55, 0.08, 0.16)
		fixture.mesh = box
		var fm := StandardMaterial3D.new()
		fm.albedo_color = col.lightened(0.25)
		fm.emission_enabled = true
		fm.emission = col
		fm.emission_energy_multiplier = 1.8
		fixture.material_override = fm
		fixture.position = p + Vector3(0, 0.06, 0)
		add_child(fixture)
		used += 1


func _near_door(p: Vector3, radius: float) -> bool:
	for d: Dictionary in doors:
		if p.distance_to(d["position"]) < radius:
			return true
	return false


func _build_props() -> void:
	var cells: Array[Vector2i] = []
	var spawn_cell := world_to_cell(spawn_position)
	for z in range(1, H - 1):
		for x in range(1, W - 1):
			if walk[z][x] != 1 and not _cell_near_door(Vector2i(x, z), 2):
				continue
			if walk[z][x] != 1:
				continue
			var c := Vector2i(x, z)
			if absi(c.x - spawn_cell.x) + absi(c.y - spawn_cell.y) <= 2:
				continue
			if _cell_near_door(c, 2):
				continue
			cells.append(c)
	_shuffle(cells)
	var count := mini(46, cells.size())
	for i in count:
		var c: Vector2i = cells[i]
		# encosta na parede em vez de ficar no centro do corredor
		var base := cell_to_world(c) + Vector3(_rng.randf_range(-1.45, 1.45), 0, _rng.randf_range(-1.45, 1.45))
		match i % 6:
			0:
				_crate(base, Vector3(1.1, 1.1, 1.1))
			1:
				_crate(base, Vector3(0.7, 1.6, 0.7))
			2:
				_barrel(base)
			3:
				_papers(base)
			4:
				_pipe(base)
			5:
				_puddle(base)


func _build_decals() -> void:
	var defs := [
		{"path": "res://assets/textures/decal_poster.png", "size": Vector2(1.1, 1.35)},
		{"path": "res://assets/textures/decal_arrow.png", "size": Vector2(0.9, 0.9)},
		{"path": "res://assets/textures/decal_number.png", "size": Vector2(0.8, 0.8)},
		{"path": "res://assets/textures/decal_stain.png", "size": Vector2(1.6, 1.6)},
		{"path": "res://assets/textures/decal_hand.png", "size": Vector2(0.8, 0.9)},
	]
	var cands: Array[Dictionary] = []
	var spawn_cell := world_to_cell(spawn_position)
	for z in range(1, H - 1):
		for x in range(1, W - 1):
			if walk[z][x] != 1:
				continue
			var c := Vector2i(x, z)
			if c == spawn_cell or _cell_near_door(c, 2):
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n: Vector2i = Vector2i(x, z) + d
				if walk[n.y][n.x] == 0:
					cands.append({"cell": c, "dir": d})
	_shuffle(cands)
	var count := mini(30, cands.size())
	for i in count:
		var cand: Dictionary = cands[i]
		var c: Vector2i = cand["cell"]
		var dir: Vector2i = cand["dir"]
		var inward := Vector3(-dir.x, 0, -dir.y)
		var pos := cell_to_world(c) + inward * (CELL * 0.5 - 0.04)
		pos.y = _rng.randf_range(1.05, 2.05)
		var def: Dictionary = defs[i % defs.size()]
		var mi := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = def["size"]
		mi.mesh = quad
		mi.position = pos
		mi.rotation.y = atan2(inward.x, inward.z)
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(str(def["path"]))
		m.albedo_color = Color(0.92, 0.92, 0.86, 0.95)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 1.0
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
		mi.material_override = m
		add_child(mi)


func _cell_near_door(c: Vector2i, d: int) -> bool:
	for door: Dictionary in doors:
		var dc: Vector2i = door["cell"]
		if absi(dc.x - c.x) + absi(dc.y - c.y) <= d:
			return true
	return false


func _crate(pos: Vector3, size: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = _prop_wood
	mi.position = pos + Vector3(0, size.y / 2.0, 0)
	mi.rotation.y = _rng.randf_range(-0.4, 0.4)
	add_child(mi)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	body.position = mi.position
	body.rotation = mi.rotation
	add_child(body)


func _barrel(pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.38
	cyl.bottom_radius = 0.38
	cyl.height = 1.1
	cyl.radial_segments = 10
	mi.mesh = cyl
	mi.material_override = _prop_metal
	mi.position = pos + Vector3(0, 0.55, 0)
	add_child(mi)


func _papers(pos: Vector3) -> void:
	for i in _rng.randi_range(2, 5):
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.28, 0.006, 0.36)
		mi.mesh = box
		var m := StandardMaterial3D.new()
		m.albedo_texture = _prop_paper.albedo_texture
		m.albedo_color = Color(0.72, 0.68, 0.54)
		m.roughness = 1.0
		mi.material_override = m
		mi.position = pos + Vector3(_rng.randf_range(-0.6, 0.6), 0.01 + i * 0.008, _rng.randf_range(-0.6, 0.6))
		mi.rotation.y = _rng.randf_range(-PI, PI)
		add_child(mi)


func _pipe(pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.09
	cyl.bottom_radius = 0.09
	cyl.height = 3.4
	cyl.radial_segments = 8
	mi.mesh = cyl
	mi.material_override = _trim_mat
	mi.position = pos + Vector3(0, 1.7, 0)
	mi.rotation.z = PI / 2.0
	mi.rotation.y = _rng.randf_range(0, PI)
	add_child(mi)


func _puddle(pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(_rng.randf_range(0.8, 1.8), 0.01, _rng.randf_range(0.8, 1.8))
	mi.mesh = box
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.05, 0.06, 0.05)
	m.roughness = 0.08
	m.metallic = 0.7
	mi.material_override = m
	mi.position = pos + Vector3(0, 0.015, 0)
	add_child(mi)


func _build_dust() -> void:
	var p := GPUParticles3D.new()
	p.name = "Dust"
	p.amount = 140
	p.lifetime = 16.0
	p.preprocess = 12.0
	p.position = Vector3(W * CELL * 0.5, HEIGHT * 0.5, H * CELL * 0.5)
	p.visibility_aabb = AABB(Vector3(-W * CELL, -HEIGHT, -H * CELL), Vector3(W * CELL * 2.0, HEIGHT * 2.0, H * CELL * 2.0))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(W * CELL * 0.48, HEIGHT * 0.45, H * CELL * 0.48)
	pm.direction = Vector3(0, -1, 0)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.02
	pm.initial_velocity_max = 0.10
	pm.gravity = Vector3(0.0, -0.012, 0.0)
	pm.scale_min = 0.4
	pm.scale_max = 1.2
	pm.color = Color(0.72, 0.70, 0.58, 0.55)
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.022, 0.022)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.78, 0.76, 0.64, 0.55)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.disable_receive_shadows = true
	p.draw_pass_1 = q
	p.material_override = m
	add_child(p)


func _build_doors() -> void:
	for door: Dictionary in doors:
		var root := Node3D.new()
		root.name = "Door_%s" % door["id"]
		root.position = door["position"] - (door["normal"] as Vector3) * 0.16
		root.rotation.y = door["yaw"]
		add_child(root)

		var frame_mat := _trim_mat
		# batentes
		for sx: float in [-1.0, 1.0]:
			var post := MeshInstance3D.new()
			var pb := BoxMesh.new()
			pb.size = Vector3(0.16, 2.7, 0.22)
			post.mesh = pb
			post.material_override = frame_mat
			post.position = Vector3(sx * 0.95, 1.35, 0)
			root.add_child(post)
		var lintel := MeshInstance3D.new()
		var lb := BoxMesh.new()
		lb.size = Vector3(2.06, 0.18, 0.22)
		lintel.mesh = lb
		lintel.material_override = frame_mat
		lintel.position = Vector3(0, 2.72, 0)
		root.add_child(lintel)
		# folha
		var slab := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(1.75, 2.55, 0.12)
		slab.mesh = sb
		slab.material_override = _door_mat
		slab.position = Vector3(0, 1.28, 0.03)
		root.add_child(slab)
		# painéis horizontais, para a porta ler como metal e não como um buraco
		for py: float in [0.55, 1.9]:
			var rib := MeshInstance3D.new()
			var rb := BoxMesh.new()
			rb.size = Vector3(1.55, 0.045, 0.035)
			rib.mesh = rb
			rib.material_override = _trim_mat
			rib.position = Vector3(0, py, 0.11)
			root.add_child(rib)
			for rx: float in [-0.62, 0.62]:
				var rivet := MeshInstance3D.new()
				var vb := BoxMesh.new()
				vb.size = Vector3(0.045, 0.045, 0.045)
				rivet.mesh = vb
				rivet.material_override = _trim_mat
				rivet.position = Vector3(rx, py, 0.13)
				root.add_child(rivet)
		var handle := MeshInstance3D.new()
		var hb := BoxMesh.new()
		hb.size = Vector3(0.11, 0.045, 0.16)
		handle.mesh = hb
		handle.material_override = _trim_mat
		handle.position = Vector3(0.62, 1.12, 0.14)
		root.add_child(handle)
		var plate := MeshInstance3D.new()
		var pb2 := BoxMesh.new()
		pb2.size = Vector3(0.24, 0.38, 0.02)
		plate.mesh = pb2
		plate.material_override = _trim_mat
		plate.position = Vector3(0.62, 1.12, 0.095)
		root.add_child(plate)
		# placa com nome
		var label := Label3D.new()
		label.text = str(door["title"]).to_upper()
		label.font = UiFonts.mono()
		label.font_size = 44
		label.pixel_size = 0.0042
		label.modulate = Color(0.92, 0.86, 0.68)
		label.outline_size = 6
		label.outline_modulate = Color(0.02, 0.02, 0.02, 0.9)
		label.position = Vector3(0, 2.42, 0.16)
		label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		root.add_child(label)

		var area := Area3D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.monitoring = false
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(2.0, 2.8, 1.1)
		cs.shape = shape
		cs.position = Vector3(0, 1.4, 0)
		area.add_child(cs)
		var door_id: String = door["id"]
		var room_id: int = door["room_id"]
		var title: String = door["title"]
		var locked := bool(door.get("locked", false))
		var key_id := str(door.get("key", ""))
		area.set_meta("interaction", {
			"prompt": "ENTRAR — %s" % title.to_upper(),
			"on_use": func() -> void:
				if locked and not Game.has_item(key_id):
					door_locked.emit(title, key_id)
					return
				door_requested.emit(door_id, room_id, title),
		})
		root.add_child(area)
		door["area"] = area

		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0, 2.72, 0.65)
		lamp.light_color = Color(0.95, 0.68, 0.40)
		lamp.light_energy = 2.2
		lamp.omni_range = 4.8
		root.add_child(lamp)


func _build_nav() -> void:
	_astar.region = Rect2i(0, 0, W, H)
	_astar.cell_size = Vector2(CELL, CELL)
	_astar.offset = Vector2.ZERO
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_astar.update()
	for z in range(H):
		for x in range(W):
			if walk[z][x] != 1:
				_astar.set_point_solid(Vector2i(x, z), true)


# ---------------------------------------------------------------- utilidades

func cell_to_world(c: Vector2i) -> Vector3:
	return Vector3((c.x + 0.5) * CELL, 0.0, (c.y + 0.5) * CELL)


func world_to_cell(p: Vector3) -> Vector2i:
	return Vector2i(int(floor(p.x / CELL)), int(floor(p.z / CELL)))


func is_walkable_cell(c: Vector2i) -> bool:
	return c.x >= 0 and c.x < W and c.y >= 0 and c.y < H and walk[c.y][c.x] == 1


func path_cells(from: Vector3, to: Vector3) -> Array[Vector2i]:
	var a := world_to_cell(from)
	var b := world_to_cell(to)
	if not is_walkable_cell(a) or not is_walkable_cell(b):
		return []
	var ids: Array[Vector2i] = []
	for id: Vector2i in _astar.get_id_path(a, b):
		ids.append(id)
	return ids


func random_walkable_cell_far(from: Vector3, min_distance: float) -> Vector2i:
	var best := world_to_cell(from)
	var best_d := -1.0
	for _i in range(80):
		var c := Vector2i(_rng.randi_range(1, W - 2), _rng.randi_range(1, H - 2))
		if not is_walkable_cell(c):
			continue
		var d := cell_to_world(c).distance_to(from)
		if d > best_d:
			best_d = d
			best = c
	return best


func door_by_id(id: String) -> Dictionary:
	for d: Dictionary in doors:
		if d["id"] == id:
			return d
	return {}


func _process(_delta: float) -> void:
	# luzes piscando bem devagar
	for child: Node in get_children():
		if child is OmniLight3D and child.has_meta("flicker"):
			var ph := float(child.get_meta("flicker"))
			var base := float(child.get_meta("base_energy", 2.1))
			var t := Time.get_ticks_msec() / 1000.0
			var f := 0.86 + 0.14 * sin(t * 1.7 + ph) * sin(t * 0.37 + ph * 2.0)
			(child as OmniLight3D).light_energy = base * f
