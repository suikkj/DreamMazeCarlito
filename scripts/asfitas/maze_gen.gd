class_name MazeGen
extends RefCounted
## Gerador procedural de labirinto no MESMO formato do labyrinth_layout.json:
## grade cols×rows de máscaras de parede por célula.
##   bit 1 = parede N (faixa em z),  4 = parede S (z+cell)
##   bit 8 = parede W (faixa em x),  2 = parede E (x+cell)
## Backtracker (árvore) + braid: abre becos sem saída para o Drifter e o
## jogador poderem circular (labirinto "trançado", sem corredor sem saída).

const N := 1
const E := 2
const S := 4
const W := 8

const DIRS := [
	[Vector2i(1, 0), E, W],
	[Vector2i(-1, 0), W, E],
	[Vector2i(0, 1), S, N],
	[Vector2i(0, -1), N, S],
]


static func _in_bounds(c: Vector2i, cols: int, rows: int) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < cols and c.y < rows


## Gera o labirinto e devolve {"cols", "rows", "walls"} (walls[r][c] = bits).
## braid = fração de becos sem saída abertos (0 = nenhum, 1 = todos).
static func generate(cols: int, rows: int, seed_value: int, braid := 0.8) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var walls: Array = []
	for r in rows:
		var line: Array = []
		for c in cols:
			line.append(15)
		walls.append(line)
	# --- backtracker iterativo
	var visited := {}
	var stack: Array = [Vector2i(0, 0)]
	visited[Vector2i(0, 0)] = true
	while not stack.is_empty():
		var cur: Vector2i = stack[stack.size() - 1]
		var options: Array = []
		for d in DIRS:
			var nb: Vector2i = cur + (d[0] as Vector2i)
			if _in_bounds(nb, cols, rows) and not visited.has(nb):
				options.append(d)
		if options.is_empty():
			stack.pop_back()
			continue
		var pick: Array = options[rng.randi() % options.size()]
		var nb2: Vector2i = cur + (pick[0] as Vector2i)
		walls[cur.y][cur.x] = int(walls[cur.y][cur.x]) & ~int(pick[1])
		walls[nb2.y][nb2.x] = int(walls[nb2.y][nb2.x]) & ~int(pick[2])
		visited[nb2] = true
		stack.append(nb2)
	# --- braid: abre um beco sem saída extra (umas paredes por célula)
	for r in rows:
		for c in cols:
			var bits: int = int(walls[r][c])
			# beco sem saída = 3 paredes fechadas (1 parede aberta)
			var open_count := 0
			for b in [N, E, S, W]:
				if (bits & int(b)) == 0:
					open_count += 1
			if open_count != 1:
				continue
			if rng.randf() > braid:
				continue
			var cand: Array = []
			for d in DIRS:
				if (bits & int(d[1])) == 0:
					continue
				var nb: Vector2i = Vector2i(c, r) + (d[0] as Vector2i)
				if _in_bounds(nb, cols, rows):
					cand.append([nb, int(d[1]), int(d[2]), c, r])
			if cand.is_empty():
				continue
			var p: Array = cand[rng.randi() % cand.size()]
			var nb3: Vector2i = p[0]
			walls[r][c] = bits & ~int(p[1])
			walls[nb3.y][nb3.x] = int(walls[nb3.y][nb3.x]) & ~int(p[2])
	return {"cols": cols, "rows": rows, "walls": walls}


## Abre a parede entre duas células vizinhas (usado para ligar a entrada/sala).
static func carve(walls: Array, cols: int, rows: int, a: Vector2i, b: Vector2i) -> void:
	if not _in_bounds(a, cols, rows) or not _in_bounds(b, cols, rows):
		return
	var d: Vector2i = b - a
	for dir in DIRS:
		if (dir[0] as Vector2i) == d:
			walls[a.y][a.x] = int(walls[a.y][a.x]) & ~int(dir[1])
			walls[b.y][b.x] = int(walls[b.y][b.x]) & ~int(dir[2])
			return


## Conta células alcançáveis a partir de `start` (4 vizinhos por parede aberta).
static func flood_count(walls: Array, cols: int, rows: int, start: Vector2i) -> int:
	if not _in_bounds(start, cols, rows):
		return 0
	var seen := {start: true}
	var queue: Array = [start]
	var head := 0
	while head < queue.size():
		var cur: Vector2i = queue[head]
		head += 1
		var bits: int = int(walls[cur.y][cur.x])
		for d in DIRS:
			if (bits & int(d[1])) != 0:
				continue
			var nb: Vector2i = cur + (d[0] as Vector2i)
			if _in_bounds(nb, cols, rows) and not seen.has(nb):
				seen[nb] = true
				queue.append(nb)
	return seen.size()


## Quantos becos sem saída (células com 3 paredes fechadas).
static func dead_ends(walls: Array, cols: int, rows: int) -> int:
	var n := 0
	for r in rows:
		for c in cols:
			var bits: int = int(walls[r][c])
			var closed := 0
			for b in [N, E, S, W]:
				if (bits & int(b)) != 0:
					closed += 1
			if closed == 3:
				n += 1
	return n
