extends RefCounted
## Fase "bilhete_mesa": o bilhete da Glados e os papéis da mesa do escritório têm
## de ficar DEITADOS no tampo, apoiados na superfície certa (tampo 0,786 m ou
## almofada 0,796 m) com vão de ~1 mm, numa superfície só (sem atravessar a borda
## da almofada), dentro do tampo, e com o interato em cima do papel.
##   bash C:/dm-work/agents/tools/qa_slot.sh t1 bilhete_mesa
## (o mesmo script serve de "antes" e "depois": no estado antigo ele FALHA)

const BILHETE_XZ := Vector2(0.78, -0.55)             # onde o bilhete fica (checagem office_walls)
const DESK_RECT := Rect2(-0.95, -0.75, 1.90, 0.90)   # tampo de madeira: x, z, largura, profundidade
const LIFT_MIN := 0.0003                             # vão do papel até o tampo (m)
const LIFT_MAX := 0.003
const AREA_LIFT_MIN := 0.02                          # centro do interato acima do papel (m)
const AREA_LIFT_MAX := 0.10
const AREA_MAX_EXTRA := 0.12                         # quanto a caixa do interato pode passar do papel (m)


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	q.main._load_location("escritorio", "", false)
	await q._w(1.2)
	q._connect_player()
	var world: Node3D = q.main.world
	var meshes: Array = q._mesh_table()

	# ---------- 1) medições de todos os papéis deitados na mesa
	var papers: Array = []
	for m in world.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi == null or mi.mesh == null or not (mi.mesh is PlaneMesh) or mi.mesh is QuadMesh:
			continue
		var gp := mi.global_position
		if absf(gp.x) > 1.05 or gp.z < -0.85 or gp.z > 0.25 or gp.y < 0.75 or gp.y > 0.85:
			continue
		papers.append(mi)
		var r := _probe(q, mi, meshes)
		var nrm: Vector3 = r["normal"]
		var sz: Vector2 = r["size"]
		print("[BILHETE] %s: %s %.3f x %.3f pos=(%.3f, %.4f, %.3f) rot_deg=(%.1f, %.1f, %.1f) normal=(%.3f, %.3f, %.3f) superficie=%.4f vao=%.2f mm uma_superficie=%s" % [
			str(mi.name), str(r["what"]), sz.x, sz.y, gp.x, gp.y, gp.z,
			rad_to_deg(mi.rotation.x), rad_to_deg(mi.rotation.y), rad_to_deg(mi.rotation.z),
			nrm.x, nrm.y, nrm.z, float(r["surface"]), float(r["gap"]) * 1000.0, str(r["one_surface"])])

	# ---------- 2) o bilhete da Glados
	var b: MeshInstance3D = _bilhete(world)
	var a: Area3D = q._area("glados_note")
	q._check("bilhete de Glados: papel visível na mesa", b != null, "")
	if b != null:
		var pr := _probe(q, b, meshes)
		var bn: Vector3 = pr["normal"]
		var bs: Vector2 = pr["size"]
		q._check("bilhete: deitado no tampo (PlaneMesh, normal para cima)", bool(pr["flat"]) and bn.y > 0.999, "%s normal=(%.3f, %.3f, %.3f)" % [str(pr["what"]), bn.x, bn.y, bn.z])
		q._check("bilhete: só giro em yaw (rotação x e z = 0)", absf(b.rotation.x) < 0.005 and absf(b.rotation.z) < 0.005, "x=%.2f° z=%.2f°" % [rad_to_deg(b.rotation.x), rad_to_deg(b.rotation.z)])
		var prop_retrato := bs.y / maxf(bs.x, 0.001)
		q._check("bilhete: tamanho de folha em retrato (7–25 cm, proporção ~1:1,4)", bs.x >= 0.07 and bs.x <= 0.25 and prop_retrato > 1.3 and prop_retrato < 1.5, "size=%.3f x %.3f" % [bs.x, bs.y])
		q._check("bilhete: colado no tampo (vão de 0,3 a 3 mm)", float(pr["gap"]) >= LIFT_MIN and float(pr["gap"]) <= LIFT_MAX, "vão=%.2f mm" % (float(pr["gap"]) * 1000.0))
		q._check("bilhete: numa superfície só e dentro do tampo", bool(pr["one_surface"]) and bool(pr["inside"]), "superfícies=%s dentro=%s" % [str(pr["surfs"]), str(pr["inside"])])
		q._check("bilhete: fica no lugar que a checagem office_walls procura", Vector2(b.global_position.x - BILHETE_XZ.x, b.global_position.z - BILHETE_XZ.y).length() < 0.03, "pos=%.3f, %.3f" % [b.global_position.x, b.global_position.z])
		q._check("bilhete: hit_glados_note coincide com o papel", _area_ok(q, a, b), _area_detail(q, a, b))

	# ---------- 3) os outros papéis e os interatos da mesa
	for row in [["papel_mesa_a", "papel solto na almofada, ao lado do laptop"], ["papel_mesa_b", "papel solto no tampo, atrás da almofada"], ["nota_amarela", "nota amarela da senha"], ["bilhete_glados", "bilhete da Glados"]]:
		var nm := str(row[0])
		q._check("%s: existe na mesa (%s)" % [nm, str(row[1])], world.find_child(nm, true, false) is MeshInstance3D, "")
	var ay: Area3D = q._area("note_poeoerr")
	var ar: Area3D = q._area("doc_requisicao")
	var py: MeshInstance3D = _paper_under(papers, ay)
	var prq: MeshInstance3D = _paper_under(papers, ar)
	q._check("nota amarela: hit_note_poeoerr coincide com o papel", _area_ok(q, ay, py), _area_detail(q, ay, py))
	q._check("requisição: hit_doc_requisicao coincide com o papel", _area_ok(q, ar, prq), _area_detail(q, ar, prq))

	# todos os papéis deitados na mesa
	var bad: Array[String] = []
	for m2 in papers:
		var mi2 := m2 as MeshInstance3D
		var r2 := _probe(q, mi2, meshes)
		var why := ""
		if not bool(r2["flat"]):
			why = "não é PlaneMesh"
		elif (r2["normal"] as Vector3).y <= 0.999:
			why = "normal não é para cima"
		elif absf(mi2.rotation.x) > 0.005 or absf(mi2.rotation.z) > 0.005:
			why = "torto (x=%.1f° z=%.1f°)" % [rad_to_deg(mi2.rotation.x), rad_to_deg(mi2.rotation.z)]
		elif float(r2["gap"]) < LIFT_MIN or float(r2["gap"]) > LIFT_MAX:
			why = "vão de %.1f mm" % (float(r2["gap"]) * 1000.0)
		elif not bool(r2["one_surface"]):
			why = "atravessa duas alturas %s" % str(r2["surfs"])
		elif not bool(r2["inside"]):
			why = "sai do tampo"
		if why != "":
			bad.append("%s: %s" % [str(mi2.name), why])
	q._check("papéis da mesa: todos deitados, colados (0,3–3 mm), numa superfície só, dentro do tampo", bad.is_empty(), " | ".join(bad))

	# dois papéis não podem ficar coplanares por cima um do outro (cintilação)
	var zf: Array[String] = []
	for i in papers.size():
		for j in range(i + 1, papers.size()):
			var a1 := _paper_aabb(papers[i] as MeshInstance3D)
			var a2 := _paper_aabb(papers[j] as MeshInstance3D)
			if a1.grow(-0.005).intersects(a2.grow(-0.005)) and absf(a1.position.y - a2.position.y) < 0.0006:
				zf.append("%s x %s" % [str((papers[i] as Node).name), str((papers[j] as Node).name)])
	q._check("papéis da mesa: nenhum coplanar sobre outro (sem z-fighting)", zf.is_empty(), " | ".join(zf))

	# interatos da mesa não se sobrepõem (retângulos girados de verdade)
	var aov: Array[String] = []
	var trio: Array = [["hit_glados_note", a], ["hit_note_poeoerr", ay], ["hit_doc_requisicao", ar]]
	for i in trio.size():
		for j in range(i + 1, trio.size()):
			var g := _poly_gap(_area_poly(trio[i][1]), _area_poly(trio[j][1]))
			if g <= 0.01:
				aov.append("%s x %s: %.1f cm" % [str(trio[i][0]), str(trio[j][0]), g * 100.0])
	q._check("interatos da mesa não se sobrepõem (folga > 1 cm)", aov.is_empty(), " | ".join(aov))

	# ---------- 4) capturas: de cima, de detalhe, lateral rente ao tampo
	await _cam_shot(q, "bilhete_mesa_topo", Vector3(0.0, 2.05, -0.28), Vector3(0.0, 0.786, -0.30), 60.0)
	await _cam_shot(q, "bilhete_mesa_topo_detalhe", Vector3(0.64, 1.30, -0.475), Vector3(0.64, 0.786, -0.50), 50.0)
	await _cam_shot(q, "bilhete_mesa_lateral", Vector3(0.12, 0.836, -0.50), Vector3(0.80, 0.790, -0.55), 40.0)

	# ---------- 5) do lugar do jogador: o bilhete na mira e o prompt na tela
	q.main.player.teleport(Vector3(0.72, 0.05, 0.68), 0.0)
	await q._w(0.4)
	await q._aim_at(Vector3(0.78, 0.80, -0.55))
	await q._w(0.3)
	var prompt := str(q.main.player.current_prompt).to_upper()
	q._check("de pé na frente da mesa, mirando o bilhete: prompt LER O BILHETE", prompt.contains("BILHETE"), "prompt='%s'" % prompt)
	await q._shot("bilhete_mesa_jogador")


## Mede um papel: tipo, tamanho, normal em mundo, altura das superfícies embaixo
## (centro + 4 cantos) e os veredictos (deitado, uma superfície só, dentro do tampo).
static func _probe(q, mi: MeshInstance3D, meshes: Array) -> Dictionary:
	var out := {"flat": false, "what": "?", "size": Vector2.ZERO, "normal": Vector3.DOWN, "surface": -1.0, "gap": -1.0, "one_surface": false, "inside": false, "surfs": []}
	if mi == null or mi.mesh == null:
		return out
	var gp := mi.global_position
	var is_plane := mi.mesh is PlaneMesh and not (mi.mesh is QuadMesh)
	var size := Vector2.ZERO
	var normal := Vector3.DOWN
	if is_plane:
		var pm := mi.mesh as PlaneMesh
		var local_n := Vector3.UP
		if pm.orientation == PlaneMesh.FACE_Z:
			local_n = Vector3.BACK
		elif pm.orientation == PlaneMesh.FACE_X:
			local_n = Vector3.RIGHT
		size = pm.size
		normal = (mi.global_transform.basis * local_n).normalized()
	elif mi.mesh is QuadMesh:
		# em pé: local X/Y, normal em Z
		var qb: AABB = mi.mesh.get_aabb()
		size = Vector2(qb.size.x, qb.size.y)
		normal = (mi.global_transform.basis * Vector3.BACK).normalized()
	else:
		var ab: AABB = mi.mesh.get_aabb()
		size = Vector2(ab.size.x, ab.size.z)
		normal = (mi.global_transform.basis * Vector3.UP).normalized()
	# amostras: centro + 4 cantos a 92% do meio-tamanho (para não raspar na borda)
	var pts: Array = [Vector2(gp.x, gp.z)]
	if is_plane:
		var half := size * 0.5
		var yaw: float = mi.global_rotation.y
		for sg in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
			var lx: float = half.x * 0.92 * sg.x
			var lz: float = half.y * 0.92 * sg.y
			pts.append(Vector2(gp.x + lx * cos(yaw) + lz * sin(yaw), gp.z + lz * cos(yaw) - lx * sin(yaw)))
	var surfs: Array = []
	var smax := -INF
	var smin := INF
	for p in pts:
		var s: float = q._surface_below(Vector3(p.x, gp.y + 0.06, p.y), mi, meshes)
		surfs.append(s)
		smax = maxf(smax, s)
		smin = minf(smin, s)
	var inside := true
	for p in pts:
		if not DESK_RECT.grow(-0.005).has_point(p):
			inside = false
	out["flat"] = is_plane
	out["what"] = mi.mesh.get_class()
	out["size"] = size
	out["normal"] = normal
	out["surfs"] = surfs
	out["surface"] = smax
	out["gap"] = gp.y - smax if smax > -1.0 else -1.0
	out["one_surface"] = smax > 0.0 and (smax - smin) < 0.0015
	out["inside"] = inside
	return out


## O bilhete da Glados: pelo nome novo ou, se não existir, pelo papel de
## paper_document.png perto de (0,78; -0,55) — assim a fase roda também no
## estado antigo (quando o bilhete era um QuadMesh em pé sem nome).
static func _bilhete(world: Node3D) -> MeshInstance3D:
	var n := world.find_child("bilhete_glados", true, false) as MeshInstance3D
	if n != null:
		return n
	for m in world.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		var mat: Variant = mi.material_override
		if not (mat is StandardMaterial3D):
			continue
		var tex: Texture2D = (mat as StandardMaterial3D).albedo_texture
		if tex == null or not tex.resource_path.ends_with("paper_document.png"):
			continue
		var gp := mi.global_position
		if gp.y < 0.75 or gp.y > 0.86 or Vector2(gp.x - BILHETE_XZ.x, gp.z - BILHETE_XZ.y).length() > 0.05:
			continue
		return mi
	return null


static func _paper_aabb(mi: MeshInstance3D) -> AABB:
	if mi == null or mi.mesh == null:
		return AABB()
	return mi.global_transform * mi.mesh.get_aabb()


## Papel cujo centro (x/z) está embaixo do interato.
static func _paper_under(papers: Array, area: Area3D) -> MeshInstance3D:
	if area == null:
		return null
	var ac: Vector3 = area.global_position
	var best: MeshInstance3D = null
	var bd := 1e9
	for p in papers:
		var mi := p as MeshInstance3D
		var d := Vector2(mi.global_position.x - ac.x, mi.global_position.z - ac.z).length()
		if d < bd:
			bd = d
			best = mi
	return best if bd < 0.02 else null


static func _area_ok(q, area: Area3D, paper: MeshInstance3D) -> bool:
	if area == null or paper == null:
		return false
	var ac: Vector3 = area.global_position
	var gp := paper.global_position
	if Vector2(ac.x - gp.x, ac.z - gp.z).length() > 0.02:
		return false
	var dy := ac.y - gp.y
	if dy < AREA_LIFT_MIN or dy > AREA_LIFT_MAX:
		return false
	var ab: AABB = q._area_aabb_real(area)
	var pa := _paper_aabb(paper)
	if not ab.grow(0.002).encloses(pa):
		return false
	if ab.size.x > pa.size.x + AREA_MAX_EXTRA or ab.size.z > pa.size.z + AREA_MAX_EXTRA:
		return false
	return true


static func _area_detail(q, area: Area3D, paper: MeshInstance3D) -> String:
	if area == null:
		return "interato ausente"
	if paper == null:
		return "nenhum papel embaixo do interato em %s" % str(area.global_position)
	var ac: Vector3 = area.global_position
	var gp := paper.global_position
	var ab: AABB = q._area_aabb_real(area)
	var pa := _paper_aabb(paper)
	return "área=(%.3f, %.3f, %.3f) caixa=%.2fx%.2fx%.2f | papel=%s (%.3f, %.4f, %.3f) caixa=%.2fx%.2fx%.2f | dxz=%.3f dy=%.3f" % [
		ac.x, ac.y, ac.z, ab.size.x, ab.size.y, ab.size.z, str(paper.name), gp.x, gp.y, gp.z, pa.size.x, pa.size.y, pa.size.z,
		Vector2(ac.x - gp.x, ac.z - gp.z).length(), ac.y - gp.y]


## Retângulo (x/z) girado da caixa de colisão do interato.
static func _area_poly(area: Area3D) -> PackedVector2Array:
	var out := PackedVector2Array()
	if area == null:
		return out
	for c in area.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
			var cs := c as CollisionShape3D
			var sz: Vector3 = (cs.shape as BoxShape3D).size
			for sg in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var w: Vector3 = cs.global_transform * Vector3(sz.x * 0.5 * sg.x, 0.0, sz.z * 0.5 * sg.y)
				out.append(Vector2(w.x, w.z))
	return out


## Folga entre dois retângulos convexos (x/z): > 0 separados, < 0 sobrepostos.
static func _poly_gap(a: PackedVector2Array, b: PackedVector2Array) -> float:
	if a.size() < 3 or b.size() < 3:
		return 1.0
	var best := -1e9
	for poly in [a, b]:
		var pp: PackedVector2Array = poly
		for i in pp.size():
			var p1: Vector2 = pp[i]
			var p2: Vector2 = pp[(i + 1) % pp.size()]
			var n := Vector2(p2.y - p1.y, -(p2.x - p1.x)).normalized()
			var amin := INF
			var amax := -INF
			var bmin := INF
			var bmax := -INF
			for p in a:
				var d := n.dot(p)
				amin = minf(amin, d)
				amax = maxf(amax, d)
			for p in b:
				var d := n.dot(p)
				bmin = minf(bmin, d)
				bmax = maxf(bmax, d)
			best = maxf(best, maxf(amin - bmax, bmin - amax))
	return best


## Captura de um ângulo fixo (câmera temporária; devolve a câmera do jogador).
static func _cam_shot(q, name: String, pos: Vector3, target: Vector3, fov: float) -> void:
	var cam := Camera3D.new()
	cam.fov = fov
	cam.near = 0.02
	q.main.world.add_child(cam)
	cam.global_position = pos
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await q._frames(6)
	await q._shot(name)
	cam.current = false
	cam.queue_free()
	if q.main.player != null and is_instance_valid(q.main.player):
		q.main.player.camera.current = true
