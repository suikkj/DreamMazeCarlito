extends SceneTree

const MG := preload("res://scripts/asfitas/maze_gen.gd")
## Teste do gerador procedural (MazeGen): conectividade, becos, borda, seeds.

func _init() -> void:
	var cols := 16
	var rows := 12
	var total := cols * rows
	var bad := 0
	for seed_v in range(1, 21):
		var g := MG.generate(cols, rows, seed_v)
		var w: Array = g["walls"]
		var conn := MG.flood_count(w, cols, rows, Vector2i(0, 0))
		var de := MG.dead_ends(w, cols, rows)
		var leaks := 0
		for r in rows:
			for c in cols:
				var bits: int = int(w[r][c])
				if r == 0 and (bits & MG.N) == 0:
					leaks += 1
				if r == rows - 1 and (bits & MG.S) == 0:
					leaks += 1
				if c == 0 and (bits & MG.W) == 0:
					leaks += 1
				if c == cols - 1 and (bits & MG.E) == 0:
					leaks += 1
		var ok := conn == total and de <= 14 and leaks == 0
		if not ok:
			bad += 1
		print("[MG] seed=%d conn=%d/%d dead_ends=%d leaks=%d %s" % [seed_v, conn, total, de, leaks, "ok" if ok else "FALHA"])
	var a: Dictionary = MG.generate(cols, rows, 7)
	var b: Dictionary = MG.generate(cols, rows, 7)
	var c: Dictionary = MG.generate(cols, rows, 8)
	print("[MG] deterministico=%s diferente_entre_seeds=%s" % [str(a["walls"]) == str(b["walls"]), str(a["walls"]) != str(c["walls"])])
	print("[MG] %s (bad=%d)" % ["PASS" if bad == 0 else "FAIL", bad])
	quit(0 if bad == 0 else 1)
