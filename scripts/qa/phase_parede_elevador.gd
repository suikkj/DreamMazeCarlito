extends RefCounted
## Fase "parede_elevador" — "a parede piscante do elevador" (c01).
##
## Reproduz a captura do autor (21/12 00:53): no corredor, chama o elevador,
## entra na cabine e olha para fora pelo vão aberto — painéis verde-oliva nas
## laterais, batentes estourados, corredor ao fundo. Tira quadros em sequência
## nessa pose (e nas de regressão) SEM HUD/VHS e mede a mudança temporal pixel
## a pixel em SUPERFÍCIE PLANA (pixels uniformes: deslocamento de câmera muda
## aresta, não plano; plano que muda = flicker de verdade, ex.: z-fighting).
##
## Causa (provada em 21/12): os painéis/retornos internos da parede da frente
## da cabine (lambri, pintura, rodapé, travessa, cantoneiras) ficavam com a
## face de dentro EXATAMENTE no plano z = -0,16 da parede de aço da estrutura
## (host.box 0,58 × 2,46 × 0,14 em z = -0,09 → face interna em -0,16). Face
## contra face no mesmo plano = z-fighting; a cada quadro um dos dois vencia,
## então a parede alternava verde-claro (pintura) × quase preto (aço escuro).
## Correção: os retornos são MONTADOS sobre a face da parede (2 cm à frente).
##
## Modos por pose:
##  - idle:   sway/respiração normais do jogador;
##  - still:  câmera congelada (isola flicker de iluminação/pós-processo);
##  - jitter: câmera congelada alternando ±3 mm (força faces coplanares a
##            trocar de ordem de profundidade).
## Rode com: bash C:/dm-work/agents/tools/qa_slot.sh <tag> parede_elevador

const POSE_AUTOR := {"pos": Vector3(0.0, 0.05, -12.82), "look": Vector3(0.0, 1.22, -10.0)}
const POSE_EXT := {"pos": Vector3(0.0, 0.05, -7.0), "look": Vector3(0.0, 1.30, -12.0)}
const POSE_EXT_PERTO := {"pos": Vector3(0.35, 0.05, -9.55), "look": Vector3(0.0, 1.25, -12.0)}
const POSE_EXT_3Q := {"pos": Vector3(-0.95, 0.05, -9.75), "look": Vector3(0.0, 1.25, -12.0)}
const POSE_VAO := {"pos": Vector3(0.0, 0.05, -10.55), "look": Vector3(0.0, 1.25, -13.3)}
const POSE_INT_FUNDO := {"pos": Vector3(-0.30, 0.05, -12.45), "look": Vector3(0.35, 1.35, -13.55)}
const POSE_INT_PORTA := {"pos": Vector3(-0.30, 0.05, -13.35), "look": Vector3(0.05, 1.15, -12.0)}

const WANT_LIFT := ["Door_L", "Door_R", "LiftDoorBlocker", "FloorDisplayLabel", "LeakLight", "CabinFloor", "CabinWainscotBack", "CabinWallBack", "CabinMirror", "CabinCeilingDiffuser", "CabinCornerFrontL", "CabinCornerFrontR", "CabinWainscotFrontL", "CabinWainscotFrontR", "CabinWallFrontL", "CabinWallFrontR", "CabinWallFrontTop"]
const FRONT_LINING := ["CabinWainscotFrontL", "CabinWainscotFrontR", "CabinWallFrontL", "CabinWallFrontR", "CabinWallFrontTop"]
const WALL_FACE_Z := -0.160     # face interna das paredes da frente da estrutura (local do Lift)

const GW := 320
const GH := 180
const COLS := 16
const ROWS := 9
const STRONG := 26      # 0..255 no canal mais diferente (~10 %)
const FLAT_GRAD := 8    # gradiente espacial máximo (0..255) para "pixel plano"


static func _setup_run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261251)
	Game.add_item("mapa")
	Game.set_flag("map_taken", true)
	Game.run["elevator_unlocked"] = true
	Game.run["floor"] = 0
	Game.run["elevator_floor"] = -2


static func _quiet(q) -> void:
	if q.main.hud != null:
		q.main.hud.visible = false
	if q.main.vhs != null:
		q.main.vhs.visible = false


static func _lift(q) -> Node3D:
	return q.main.world.find_child("Lift", true, false) as Node3D


static func _small(img: Image) -> PackedByteArray:
	var im: Image = img.duplicate()
	im.convert(Image.FORMAT_RGB8)
	im.resize(GW, GH, Image.INTERPOLATE_BILINEAR)
	return im.get_data()


## Diferença temporal entre dois quadros: fração de pixels "planos" (gradiente
## espacial ≤ FLAT_GRAD) que mudaram ≥ STRONG no canal mais diferente.
static func _compare(a: PackedByteArray, b: PackedByteArray) -> Dictionary:
	var flat_n := 0
	var flat_strong := 0
	var strong := 0
	var maxd := 0
	var cells := PackedInt32Array()
	cells.resize(COLS * ROWS)
	var heat := PackedByteArray()
	heat.resize(GW * GH * 3)
	for y in GH:
		var row := int(float(y) * float(ROWS) / float(GH))
		for x in GW:
			var i := (y * GW + x) * 3
			var d := maxi(absi(a[i] - b[i]), maxi(absi(a[i + 1] - b[i + 1]), absi(a[i + 2] - b[i + 2])))
			if d > maxd:
				maxd = d
			var g := 0
			for off in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				var nx: int = clampi(x + off.x, 0, GW - 1)
				var ny: int = clampi(y + off.y, 0, GH - 1)
				var j := (ny * GW + nx) * 3
				g = maxi(g, maxi(absi(a[i] - a[j]), maxi(absi(a[i + 1] - a[j + 1]), absi(a[i + 2] - a[j + 2]))))
			var is_flat := g <= FLAT_GRAD
			if d >= STRONG:
				strong += 1
			if is_flat:
				flat_n += 1
				if d >= STRONG:
					flat_strong += 1
					var col := int(float(x) * float(COLS) / float(GW))
					cells[row * COLS + col] = cells[row * COLS + col] + 1
			var v := clampi(d * 8, 0, 255) if is_flat else 0
			heat[i] = v
			heat[i + 1] = int(v * 0.55)
			heat[i + 2] = 0
	var im := Image.create_from_data(GW, GH, false, Image.FORMAT_RGB8, heat)
	return {"strong": float(strong) / float(GW * GH), "max": maxd, "cells": cells, "heat": im, "flat_n": flat_n, "flat_strong": flat_strong}


static func _top_cells(cells: PackedInt32Array, k: int) -> Array:
	var rows: Array = []
	for i in COLS * ROWS:
		if cells[i] > 0:
			rows.append([cells[i], i % COLS, i / COLS])
	rows.sort_custom(func(x, y): return int(x[0]) > int(y[0]))
	return rows.slice(0, k)


static func _pose(q, pose: Dictionary) -> void:
	q.main.player.teleport(pose["pos"], 0.0)
	await q._w(0.25)
	q._aim_at(pose["look"])
	await q._w(0.55)


## Captura `n` quadros (sem HUD/VHS) e mede a mudança temporal em área plana.
static func _sequence(q, tag: String, n: int, gap: float, mode: String, save := false) -> Dictionary:
	var prev: PackedByteArray = PackedByteArray()
	var agg := {"cells": PackedInt32Array(), "flat_n": 0, "flat_strong": 0, "strong": 0.0, "max": 0}
	agg["cells"].resize(COLS * ROWS)
	var worst_heat: Image = null
	var worst := -1.0
	var cam: Camera3D = q.main.player.camera
	var jitter := mode == "jitter"
	var freeze := mode != "idle"
	if freeze:
		q.main.player.set("_shake_scale", 0.0)
		q.main.player.set("_bob_scale", 0.0)
		await q._w(0.45)
	for k in n:
		if jitter:
			cam.position = (Vector3(-0.003, 0.0, -0.003) if (k % 2) == 0 else Vector3(0.003, 0.0, 0.003))
		elif freeze:
			cam.position = Vector3.ZERO
		await q._frames(2)
		var img: Image = await q._grab_scene()
		if save and k == 0:
			img.save_png(q.out_dir.path_join("parede_%s_%s_f0.png" % [tag, mode]))
		if save and k == n - 1:
			img.save_png(q.out_dir.path_join("parede_%s_%s_flast.png" % [tag, mode]))
		var cur := _small(img)
		if k > 0:
			var st := _compare(prev, cur)
			agg["flat_n"] = int(agg["flat_n"]) + int(st["flat_n"])
			agg["flat_strong"] = int(agg["flat_strong"]) + int(st["flat_strong"])
			agg["strong"] = float(agg["strong"]) + float(st["strong"])
			agg["max"] = maxi(int(agg["max"]), int(st["max"]))
			if float(st["strong"]) > worst:
				worst = float(st["strong"])
				worst_heat = st["heat"]
			var c: PackedInt32Array = st["cells"]
			for i in COLS * ROWS:
				agg["cells"][i] = int(agg["cells"][i]) + c[i]
		prev = cur
		if gap > 0.0:
			await q._w(gap)
	var pairs := maxi(1, n - 1)
	agg["strong"] = float(agg["strong"]) / float(pairs)
	agg["flat_frac"] = float(agg["flat_strong"]) / float(maxi(1, int(agg["flat_n"])))
	if save and worst_heat != null:
		worst_heat.save_png(q.out_dir.path_join("parede_%s_%s_heat.png" % [tag, mode]))
	return agg


static func _report(label: String, agg: Dictionary) -> void:
	var top := _top_cells(agg["cells"], 4)
	var tops: Array = []
	for c in top:
		tops.append("%d@c%d,r%d(px %d,%d)" % [int(c[0]), int(c[1]), int(c[2]), int((float(c[1]) + 0.5) * 1280.0 / float(COLS)), int((float(c[2]) + 0.5) * 720.0 / float(ROWS))])
	print("[PAREDE] %-18s strong=%.4f flat=%.5f max=%d top=%s" % [label, float(agg["strong"]), float(agg["flat_frac"]), int(agg["max"]), ", ".join(tops)])


static func _restore_cam(q) -> void:
	q.main.player.set("_shake_scale", 1.0)
	q.main.player.set("_bob_scale", 1.0)
	q.main.player.camera.position = Vector3.ZERO


static func run(q) -> void:
	_setup_run(q)
	q.main._load_location("corredor", "", false)
	await q._w(1.6)
	q._connect_player()
	var world = q.main.world
	var lift := _lift(q)
	q._check("corredor carregou com o elevador (Elevator + Lift)", q.main.current_location == "corredor" and lift != null and world.find_child("Elevator", true, false) != null, "loc=%s" % q.main.current_location)
	if lift == null:
		return
	var miss: Array = []
	for nm in WANT_LIFT:
		if lift.find_child(nm, true, false) == null:
			miss.append(nm)
	if world.find_child("ElevatorKeypad", true, false) == null:
		miss.append("ElevatorKeypad")
	q._check("peças e contratos do elevador presentes (portas, blocker, display, keypad b01, luz, cabine e forros)", miss.is_empty(), "faltando=%s" % str(miss))

	# --- a face interna dos painéis da frente fica À FRENTE da parede de aço (sem plano coincidente)
	var bad_plane: Array = []
	for nm in FRONT_LINING:
		var mi: MeshInstance3D = lift.find_child(nm, true, false) as MeshInstance3D
		if mi == null or not (mi.mesh is BoxMesh):
			bad_plane.append("%s ausente" % nm)
			continue
		var thick := (mi.mesh as BoxMesh).size.z
		var face_z: float = mi.position.z - thick * 0.5   # face voltada para dentro da cabine (yaw 0)
		if WALL_FACE_Z - face_z < 0.012:
			bad_plane.append("%s face_z=%.3f (parede %.3f)" % [nm, face_z, WALL_FACE_Z])
	q._check("painéis internos da frente montados 2 cm à frente da parede (face em z ≤ -0,172; sem face coplanar com a parede em -0,160)", bad_plane.is_empty(), "; ".join(bad_plane))

	# --- chama o elevador como o jogador (prompt "CHAMAR ELEVADOR" → portas abrem)
	var me: Dictionary = (q._area("elevator").get_meta("interaction") if q._area("elevator") != null else {})
	q._check("estado inicial: prompt 'CHAMAR ELEVADOR' ativo e portas fechadas", str(me.get("prompt", "")) == "CHAMAR ELEVADOR" and bool(me.get("enabled", false)) and not bool(world.get("_elevator_open")), "prompt='%s' open=%s" % [str(me.get("prompt", "")), str(world.get("_elevator_open"))])
	q.main.elevator_use()
	await q._w(3.1)
	var ml: Node3D = lift.find_child("Door_L", true, false) as Node3D
	var mr: Node3D = lift.find_child("Door_R", true, false) as Node3D
	q._check("chamar o elevador abre as portas (folhas em ∓0,825) e mantém os contratos", bool(world.get("_elevator_open")) and ml != null and mr != null and absf(ml.position.x + 0.825) < 0.02 and absf(mr.position.x - 0.825) < 0.02, "L=%.3f R=%.3f" % [ml.position.x if ml != null else 99.0, mr.position.x if mr != null else 99.0])
	var mp: Dictionary = (q._area("elevator_pad").get_meta("interaction") if q._area("elevator_pad") != null else {})
	q._check("painel interno habilitado depois da chamada (prompt 'USAR O PAINEL INTERNO', keypad b01 visível '00')", str(mp.get("prompt", "")) == "USAR O PAINEL INTERNO" and bool(mp.get("enabled", false)) and str(world.find_child("ElevatorKeypad", true, false).call("visor_text")) == "00", "prompt='%s' enabled=%s" % [str(mp.get("prompt", "")), str(mp.get("enabled", false))])

	# --- pose do autor: dentro da cabine olhando para fora pelo vão aberto
	await _pose(q, POSE_AUTOR)
	_quiet(q)
	await q._w(0.2)
	var idle: Dictionary = await _sequence(q, "autor", 10, 0.08, "idle", true)
	_report("autor_idle", idle)
	var still: Dictionary = await _sequence(q, "autor", 10, 0.0, "still", true)
	_report("autor_still", still)
	var jit: Dictionary = await _sequence(q, "autor", 10, 0.0, "jitter", true)
	_report("autor_jitter", jit)
	_restore_cam(q)
	await _pose(q, POSE_AUTOR)
	q.main.hud.visible = true
	if q.main.vhs != null:
		q.main.vhs.visible = true
	await q._shot("autor_saida_cabine")

	# --- regressão: corredor fechado, aberto e interior
	var worst := maxf(float(idle["flat_frac"]), maxf(float(still["flat_frac"]), float(jit["flat_frac"])))
	world.close_elevator()
	await q._w(1.5)
	for pose in [["ext_longe", POSE_EXT], ["ext_perto", POSE_EXT_PERTO], ["ext_3q", POSE_EXT_3Q]]:
		await _pose(q, pose[1])
		_quiet(q)
		var st2: Dictionary = await _sequence(q, str(pose[0]), 8, 0.08, "idle")
		_report(str(pose[0]) + "_idle", st2)
		worst = maxf(worst, float(st2["flat_frac"]))
	world.open_elevator()
	await q._w(1.5)
	for pose in [["open_perto", POSE_EXT_PERTO], ["open_3q", POSE_EXT_3Q], ["open_vao", POSE_VAO], ["int_fundo", POSE_INT_FUNDO], ["int_porta", POSE_INT_PORTA]]:
		await _pose(q, pose[1])
		_quiet(q)
		var st3: Dictionary = await _sequence(q, str(pose[0]), 8, 0.08, "idle")
		_report(str(pose[0]) + "_idle", st3)
		worst = maxf(worst, float(st3["flat_frac"]))
	_restore_cam(q)

	# --- checagens de flicker
	q._check("pose do autor (dentro da cabine olhando o vão aberto): sem parede piscando — pixels planos que mudam > 10 % entre quadros (sway normal)", float(idle["flat_frac"]) <= 0.008, "flat=%.5f strong=%.4f" % [float(idle["flat_frac"]), float(idle["strong"])])
	q._check("pose do autor com câmera congelada: sem ruído temporal em superfície plana", float(still["flat_frac"]) <= 0.008, "flat=%.5f" % float(still["flat_frac"]))
	q._check("pose do autor com jitter ±3 mm: sem z-fighting em superfície plana", float(jit["flat_frac"]) <= 0.008, "flat=%.5f" % float(jit["flat_frac"]))
	q._check("corredor fechado/aberto/perto/3q/vão/interior: nenhuma superfície plana pisca (pior pose)", worst <= 0.01, "pior=%.5f" % worst)

	# --- labirinto: elevador com yaw=π e contratos intactos
	Game.run["floor"] = 2
	Game.run["elevator_floor"] = 2
	Game.run["maze_floor"] = 2
	q.main._load_location("labirinto", "", false)
	await q._w(1.5)
	q._connect_player()
	var ev_lab := q.main.world.find_child("Elevator", true, false) as Node3D
	var lab_lbl := (ev_lab.find_child("FloorDisplayLabel", true, false) as Label3D) if ev_lab != null else null
	q._check("labirinto: elevador carrega com yaw=π e indicador 'B2'", ev_lab != null and lab_lbl != null and lab_lbl.text == "B2", ("texto='%s'" % lab_lbl.text) if lab_lbl != null else "sem elevador")
	var lab_lift: Node3D = null
	if ev_lab != null:
		lab_lift = ev_lab.find_child("Lift", true, false) as Node3D
	q._check("labirinto: contratos no Lift (Door_L/Door_R/LiftDoorBlocker/FloorDisplayLabel) e keypad b01", lab_lift != null and lab_lift.find_child("Door_L", true, false) != null and lab_lift.find_child("Door_R", true, false) != null and lab_lift.find_child("LiftDoorBlocker", true, false) != null and lab_lift.find_child("FloorDisplayLabel", true, false) != null and ev_lab.find_child("ElevatorKeypad", true, false) != null, "")
