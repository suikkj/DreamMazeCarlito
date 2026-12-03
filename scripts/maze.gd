class_name MazeBuilder
extends Node3D
## Labirinto procedural do Arquivo.
##
## Gera um labirinto "trançado" (braided) em grade 21x21, com corredores de
## 4,2 m, paredes de 3,1 m e oito portas que teleportam para salas separadas.
## A malha é construída em três superfícies (piso/parede/teto) e a colisão é
## um único trimesh — barato o bastante para reconstruir a cada volta de sala.

signal door_requested(door_id: String, room_id: int, title: String)

const W := 21
const H := 21
const CELL := 4.2
const HEIGHT := 3.1
const WALL_INSET := 0.04

const ROOM_DEFS := [
	{"title": "Arquivo Morto", "kind": "arquivo"},
	{"title": "Enfermaria", "kind": "enfermaria"},
	{"title": "Livraria", "kind": "livraria"},
	{"title": "Capela", "kind": "capela"},
	{"title": "Caldeira", "kind": "caldeira"},
	{"title": "Quarto de Carlito", "kind": "quarto"},
	{"title": "Manutenção", "kind": "manutencao"},
	{"title": "Depósito", "kind": "deposito"},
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


func build() -> void:
	_rng.seed = maze_seed
	_generate_grid()
	_place_doors()
	_pick_spawns()
	_build_mesh()
	_build_collision()
	_build_lights()
	_build_props()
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
			if absi(other.x - c.x) + absi(other.y - c.y) < 5:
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

func _mat(path: String, rough: float, tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = 0.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	m.uv1_scale = Vector3(1, 1, 1)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _build_mesh() -> void:
	_wall_mat = _mat("res://assets/textures/wall_concrete.png", 0.94, Color(0.62, 0.64, 0.58))
	_floor_mat = _mat("res://assets/textures/floor_concrete.png", 0.97, Color(0.55, 0.56, 0.50))
	_ceil_mat = _mat("res://assets/textures/ceiling.png", 0.99, Color(0.48, 0.50, 0.45))
	_trim_mat = _mat("res://assets/textures/metal.png", 0.55, Color(0.30, 0.32, 0.30))
	_door_mat = _mat("res://assets/textures/door_wood.png", 0.85, Color(0.45, 0.36, 0.26))
	_trim_mat.metallic = 0.55

	var floor_st := SurfaceTool.new()
	var wall_st := SurfaceTool.new()
	var ceil_st := SurfaceTool.new()
	for st: SurfaceTool in [floor_st, wall_st, ceil_st]:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for z in range(1, H - 1):
		for x in range(1, W - 1):
			if walk[z][x] != 1:
				continue
			var x0 := x * CELL
			var x1 := x0 + CELL
			var z0 := z * CELL
			var z1 := z0 + CELL
			# piso
			_quad(floor_st, Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3(x0, 0, z1), Vector3.UP, 0.0)
			# teto
			_quad(ceil_st, Vector3(x0, HEIGHT, z1), Vector3(x1, HEIGHT, z1), Vector3(x1, HEIGHT, z0), Vector3(x0, HEIGHT, z0), Vector3.DOWN, 0.0)
			# paredes
			if walk[z][x - 1] == 0:
				_quad(wall_st, Vector3(x0 + WALL_INSET, 0, z1), Vector3(x0 + WALL_INSET, 0, z0), Vector3(x0 + WALL_INSET, HEIGHT, z0), Vector3(x0 + WALL_INSET, HEIGHT, z1), Vector3.RIGHT, 0.0)
			if walk[z][x + 1] == 0:
				_quad(wall_st, Vector3(x1 - WALL_INSET, 0, z0), Vector3(x1 - WALL_INSET, 0, z1), Vector3(x1 - WALL_INSET, HEIGHT, z1), Vector3(x1 - WALL_INSET, HEIGHT, z0), Vector3.LEFT, 0.0)
			if walk[z - 1][x] == 0:
				_quad(wall_st, Vector3(x0, 0, z0 + WALL_INSET), Vector3(x1, 0, z0 + WALL_INSET), Vector3(x1, HEIGHT, z0 + WALL_INSET), Vector3(x0, HEIGHT, z0 + WALL_INSET), Vector3.BACK, 0.0)
			if walk[z + 1][x] == 0:
				_quad(wall_st, Vector3(x1, 0, z1 - WALL_INSET), Vector3(x0, 0, z1 - WALL_INSET), Vector3(x0, HEIGHT, z1 - WALL_INSET), Vector3(x1, HEIGHT, z1 - WALL_INSET), Vector3.FORWARD, 0.0)

	var fmesh := floor_st.commit()
	var wmesh := wall_st.commit()
	var cmesh := ceil_st.commit()
	var f := MeshInstance3D.new()
	f.name = "Floor"
	f.mesh = fmesh
	f.material_override = _floor_mat
	add_child(f)
	var w := MeshInstance3D.new()
	w.name = "Walls"
	w.mesh = wmesh
	w.material_override = _wall_mat
	add_child(w)
	var c := MeshInstance3D.new()
	c.name = "Ceiling"
	c.mesh = cmesh
	c.material_override = _ceil_mat
	add_child(c)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3, uv_offset: float) -> void:
	# dois triângulos, UV em metros/2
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
			if walk[z][x - 1] == 0:
				faces.append_array(_wall_faces(Vector3(x0, 0, z0), Vector3(x0, 0, z1)))
			if walk[z][x + 1] == 0:
				faces.append_array(_wall_faces(Vector3(x1, 0, z1), Vector3(x1, 0, z0)))
			if walk[z - 1][x] == 0:
				faces.append_array(_wall_faces(Vector3(x1, 0, z0), Vector3(x0, 0, z0)))
			if walk[z + 1][x] == 0:
				faces.append_array(_wall_faces(Vector3(x0, 0, z1), Vector3(x1, 0, z1)))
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


func _wall_faces(a: Vector3, b: Vector3) -> PackedVector3Array:
	var a_top := a + Vector3(0, HEIGHT, 0)
	var b_top := b + Vector3(0, HEIGHT, 0)
	return PackedVector3Array([a, b, b_top, a, b_top, a_top])


func _build_lights() -> void:
	var cells: Array[Vector2i] = []
	for z in range(1, H - 1):
		for x in range(1, W - 1):
			if walk[z][x] == 1:
				cells.append(Vector2i(x, z))
	_shuffle(cells)
	var used := 0
	for c: Vector2i in cells:
		if used >= 14:
			break
		var p := cell_to_world(c) + Vector3(0, HEIGHT - 0.18, 0)
		if _near_door(p, 3.0):
			continue
		var light := OmniLight3D.new()
		light.position = p
		light.light_color = Color(0.76, 0.82, 0.62) if used % 3 != 0 else Color(0.85, 0.62, 0.36)
		light.light_energy = 2.8
		light.omni_range = 9.5
		light.omni_attenuation = 1.8
		light.shadow_enabled = used < 2
		light.set_meta("flicker", _rng.randf_range(0.0, 6.28))
		add_child(light)
		var fixture := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.55, 0.08, 0.16)
		fixture.mesh = box
		var fm := StandardMaterial3D.new()
		fm.albedo_color = Color(0.9, 0.92, 0.75)
		fm.emission_enabled = true
		fm.emission = Color(0.85, 0.9, 0.65)
		fm.emission_energy_multiplier = 1.6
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
	mi.material_override = _trim_mat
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
	mi.material_override = _trim_mat
	mi.position = pos + Vector3(0, 0.55, 0)
	add_child(mi)


func _papers(pos: Vector3) -> void:
	for i in _rng.randi_range(2, 5):
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.28, 0.006, 0.36)
		mi.mesh = box
		var m := StandardMaterial3D.new()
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


func _build_doors() -> void:
	for door: Dictionary in doors:
		var root := Node3D.new()
		root.name = "Door_%s" % door["id"]
		root.position = door["position"]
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
		var handle := MeshInstance3D.new()
		var hb := BoxMesh.new()
		hb.size = Vector3(0.09, 0.09, 0.22)
		handle.mesh = hb
		handle.material_override = _trim_mat
		handle.position = Vector3(0.62, 1.12, 0.14)
		root.add_child(handle)
		# placa com nome
		var label := Label3D.new()
		label.text = str(door["title"]).to_upper()
		label.font = UiFonts.mono()
		label.font_size = 44
		label.pixel_size = 0.0042
		label.modulate = Color(0.72, 0.74, 0.64)
		label.outline_size = 0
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
		area.set_meta("interaction", {
			"prompt": "ENTRAR — %s" % title.to_upper(),
			"on_use": func() -> void: door_requested.emit(door_id, room_id, title),
		})
		root.add_child(area)

		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0, 2.95, 0.5)
		lamp.light_color = Color(0.9, 0.55, 0.30)
		lamp.light_energy = 1.4
		lamp.omni_range = 4.5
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
			var t := Time.get_ticks_msec() / 1000.0
			var f := 0.86 + 0.14 * sin(t * 1.7 + ph) * sin(t * 0.37 + ph * 2.0)
			(child as OmniLight3D).light_energy = 1.15 * f
