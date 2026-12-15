class_name DrifterNavGrid
extends RefCounted
## Grade A* em XZ para os quartos procedurais do DreamMaze.
##
## Os quartos são montados por código e não têm NavigationRegion3D/navmesh.
## Em vez de assar navmesh em runtime, amostramos uma grade com formas de
## colisão (camada 1 = paredes/piso) e deixamos o AStarGrid2D achar o caminho.
## Se a grade não puder ser construída, o ElePresence cai no movimento direto.

var astar := AStarGrid2D.new()
var origin := Vector2.ZERO          # canto x/z da célula (0,0)
var cell_size := 0.45
var width := 0
var height := 0
var built := false
var solid_count := 0


## radius <= 0 mantém o raio antigo (0,45 × célula, até 0,30 m).
## require_floor: célula sem piso embaixo é sólida (o vazio fora do labirinto
## não vira atalho). half_extent_z <= 0 usa uma grade quadrada.
func build_from_space(space: PhysicsDirectSpaceState3D, center: Vector3, half_extent: float, cell: float, mask: int = 1, radius := -1.0, require_floor := false, half_extent_z := -1.0) -> bool:
	if space == null:
		return false
	cell_size = clampf(cell, 0.2, 1.5)
	width = maxi(1, int(ceil((half_extent * 2.0) / cell_size)))
	var hz := half_extent if half_extent_z <= 0.0 else half_extent_z
	height = maxi(1, int(ceil((hz * 2.0) / cell_size)))
	origin = Vector2(center.x - width * cell_size * 0.5, center.z - height * cell_size * 0.5)
	_reset_astar()
	var shape := SphereShape3D.new()
	shape.radius = radius if radius > 0.0 else minf(0.30, cell_size * 0.45)
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = shape
	params.collision_mask = mask
	params.collide_with_bodies = true
	params.collide_with_areas = false
	solid_count = 0
	for y in height:
		for x in width:
			var point := Vector3(origin.x + (x + 0.5) * cell_size, center.y + 0.9, origin.y + (y + 0.5) * cell_size)
			params.transform = Transform3D(Basis.IDENTITY, point)
			var hits := space.intersect_shape(params, 1)
			var blocked := not hits.is_empty()
			if not blocked and require_floor:
				var down := PhysicsRayQueryParameters3D.create(Vector3(point.x, center.y + 0.5, point.z), Vector3(point.x, center.y - 0.6, point.z), mask)
				blocked = space.intersect_ray(down).is_empty()
			astar.set_point_solid(Vector2i(x, y), blocked)
			if blocked:
				solid_count += 1
	built = true
	return true


## Variante pura para testes: linhas com '#' (sólido) e '.' (livre).
func build_from_rows(rows: Array, cell: float = 1.0, world_origin := Vector2.ZERO) -> bool:
	if rows.is_empty():
		return false
	cell_size = maxf(cell, 0.05)
	height = rows.size()
	width = 0
	for row in rows:
		width = maxi(width, str(row).length())
	origin = world_origin
	_reset_astar()
	solid_count = 0
	for y in height:
		var line := str(rows[y])
		for x in width:
			var blocked := x >= line.length() or line[x] == "#"
			astar.set_point_solid(Vector2i(x, y), blocked)
			if blocked:
				solid_count += 1
	built = true
	return true


func _reset_astar() -> void:
	astar = AStarGrid2D.new()
	astar.region = Rect2i(0, 0, width, height)
	astar.cell_size = Vector2(cell_size, cell_size)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()


func world_to_cell(point: Vector3) -> Vector2i:
	return Vector2i(
		int(floor((point.x - origin.x) / cell_size)),
		int(floor((point.z - origin.y) / cell_size))
	)


func cell_to_world(id: Vector2i, world_y: float) -> Vector3:
	return Vector3(
		origin.x + (id.x + 0.5) * cell_size,
		world_y,
		origin.y + (id.y + 0.5) * cell_size
	)


func in_bounds(id: Vector2i) -> bool:
	return id.x >= 0 and id.y >= 0 and id.x < width and id.y < height


func is_walkable(point: Vector3) -> bool:
	if not built:
		return false
	var id := world_to_cell(point)
	return in_bounds(id) and not astar.is_point_solid(id)


func walkable_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not built:
		return out
	for y in height:
		for x in width:
			var id := Vector2i(x, y)
			if not astar.is_point_solid(id):
				out.append(id)
	return out


func find_path(from: Vector3, to: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	if not built:
		return out
	var start := _nearest_free(world_to_cell(from))
	var goal := _nearest_free(world_to_cell(to))
	if start.x < 0 or goal.x < 0:
		return out
	var ids := astar.get_id_path(start, goal)
	if ids.is_empty():
		return out
	for id in ids:
		out.append(cell_to_world(id, from.y))
	return out


func _nearest_free(id: Vector2i) -> Vector2i:
	if in_bounds(id) and not astar.is_point_solid(id):
		return id
	for radius in range(1, 7):
		for dy in range(-radius, radius + 1):
			for dx in range(-radius, radius + 1):
				if absi(dx) != radius and absi(dy) != radius:
					continue
				var candidate := id + Vector2i(dx, dy)
				if in_bounds(candidate) and not astar.is_point_solid(candidate):
					return candidate
	return Vector2i(-1, -1)


## Distância de caminho (m) da célula de `from` até cada célula alcançável
## (BFS em 4 vizinhos). Usada para o drifter nascer longe do jogador.
func path_distances(from: Vector3) -> Dictionary:
	var out := {}
	if not built:
		return out
	var start := _nearest_free(world_to_cell(from))
	if start.x < 0:
		return out
	var queue: Array[Vector2i] = [start]
	out[start] = 0.0
	var head := 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		var d: float = out[c]
		for dir: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + dir
			if out.has(n) or not in_bounds(n) or astar.is_point_solid(n):
				continue
			out[n] = d + cell_size
			queue.append(n)
	return out
