extends RefCounted
## Fase "bilhete_mesa": o bilhete da Glados e os papéis da mesa do escritório têm
## de ficar DEITADOS no tampo, apoiados na superfície certa (tampo 0,786 m ou
## almofada 0,796 m) com vão de ~1 mm, numa superfície só (sem atravessar a borda
## da almofada), dentro do tampo, com o interato em cima do papel; o bilhete
## mostra o próprio design (o mesmo que o E abre); e nenhum papel é tocado pelo
## laptop (a14, fechado e abrindo até 105°) nem pela luminária.
##   bash C:/dm-work/agents/tools/qa_slot.sh t1 bilhete_mesa
## (o mesmo script serve de "antes" e "depois": no estado antigo ele FALHA)

const BILHETE_XZ := Vector2(0.78, -0.55)             # onde o bilhete fica (checagem office_walls)
const DESK_RECT := Rect2(-0.95, -0.75, 1.90, 0.90)   # tampo de madeira: x, z, largura, profundidade
const LIFT_MIN := 0.0003                             # vão do papel até o tampo (m)
const LIFT_MAX := 0.003
const AREA_LIFT_MIN := 0.02                          # centro do interato acima do papel (m)
const AREA_LIFT_MAX := 0.10
const AREA_MAX_EXTRA := 0.12                         # quanto a caixa do interato pode passar do papel (m)
const LAPTOP_MIN_GAP := 0.02                         # folga mínima papel x laptop (m)
const LAMP_MIN_GAP := 0.01                           # folga mínima papel x base da luminária (m)
const LAMP_CLEAR_Y := 0.10                           # altura mínima de haste/cúpula sobre um papel (m)
const GLADOS_TITLE := "BILHETE — G. VOLTORN"         # título/design que o E abre (read_glados_note)
const GLADOS_RATIO := 0.707                          # 1000 x 1414 px (A4/retrato)
const LAPTOP_POSES := [0.0, 0.25, 0.5, 0.75, 1.0]    # 0 % fechado .. 100 % aberto (105°)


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
	var polys: Array = []
	for p in papers:
		polys.append(_paper_poly(p as MeshInstance3D))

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
		q._check("bilhete: proporção do papel = do design (%.3f)" % GLADOS_RATIO, absf(bs.x / maxf(bs.y, 0.001) - GLADOS_RATIO) < 0.01, "x/y=%.4f" % (bs.x / maxf(bs.y, 0.001)))
		q._check("bilhete: colado no tampo (vão de 0,3 a 3 mm)", float(pr["gap"]) >= LIFT_MIN and float(pr["gap"]) <= LIFT_MAX, "vão=%.2f mm" % (float(pr["gap"]) * 1000.0))
		q._check("bilhete: numa superfície só e dentro do tampo", bool(pr["one_surface"]) and bool(pr["inside"]), "superfícies=%s dentro=%s" % [str(pr["surfs"]), str(pr["inside"])])
		q._check("bilhete: fica no lugar que a checagem office_walls procura", Vector2(b.global_position.x - BILHETE_XZ.x, b.global_position.z - BILHETE_XZ.y).length() < 0.03, "pos=%.3f, %.3f" % [b.global_position.x, b.global_position.z])
		q._check("bilhete: hit_glados_note coincide com o papel", _area_ok(q, a, b), _area_detail(q, a, b))
		# o papel na mesa é o PRÓPRIO bilhete (mesma imagem que o zoom do E abre)
		var bmat: Variant = b.material_override
		var btex: Texture2D = (bmat as StandardMaterial3D).albedo_texture if bmat is StandardMaterial3D else null
		var dpath := AsFitasDocs.design_for_title(GLADOS_TITLE)
		var tex_res := _same_image_tex(btex, dpath)
		q._check("bilhete: papel na mesa mostra o design do bilhete (%s), o mesmo do E" % GLADOS_TITLE, tex_res.begins_with("ok"), "%s | design=%s" % [tex_res, dpath])
		q._check("bilhete: material fosco, não emissivo e com filtro anisotrópico", bmat is StandardMaterial3D and absf((bmat as StandardMaterial3D).roughness - 0.95) < 0.001 and not (bmat as StandardMaterial3D).emission_enabled and (bmat as StandardMaterial3D).texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC, "rough=%.2f emission=%s filter=%d" % [(bmat as StandardMaterial3D).roughness if bmat is StandardMaterial3D else -1.0, str((bmat as StandardMaterial3D).emission_enabled) if bmat is StandardMaterial3D else "?", (bmat as StandardMaterial3D).texture_filter if bmat is StandardMaterial3D else -1])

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
			var g2 := _poly_gap(polys[i], polys[j])
			var y1: float = (papers[i] as Node3D).global_position.y
			var y2: float = (papers[j] as Node3D).global_position.y
			if g2 < -0.002 and absf(y1 - y2) < 0.0006:
				zf.append("%s x %s (sobrepõe %.1f cm)" % [str((papers[i] as Node).name), str((papers[j] as Node).name), -g2 * 100.0])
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

	# ---------- 4) convivência com o laptop (a14) e com a luminária
	# 4a) laptop fechado e abrindo (0..105°): a base e a tampa não tocam nenhum papel
	var lid: Node = world.find_child("LaptopLid", true, false)
	q._check("laptop do a14 presente na mesa (LaptopLid)", lid != null, "")
	var lap_worst := 1e9
	var lap_who := ""
	var lap_when := ""
	var lab_open := AABB()
	if lid != null:
		for pz in LAPTOP_POSES:
			lid.call("qa_set_progress", float(pz))
			await q._frames(2)
			var lab := _laptop_aabb(world)
			if lab.size == Vector3.ZERO:
				continue
			if float(pz) >= 1.0:
				lab_open = lab
			var lrect := _rect_poly(lab)
			for k in papers.size():
				var gg := _poly_gap(polys[k], lrect)
				if gg < lap_worst:
					lap_worst = gg
					lap_who = str((papers[k] as Node).name)
					lap_when = "%.0f%% (%.0f°)" % [float(pz) * 100.0, rad_to_deg(float(lid.get("angle")))]
		lid.call("qa_set_progress", 0.0)
		await q._frames(2)
		var lab0 := _laptop_aabb(world)
		print("[BILHETE] laptop fechado: AABB x [%.3f..%.3f] y [%.3f..%.3f] z [%.3f..%.3f] | aberto (105°): x [%.3f..%.3f] y [%.3f..%.3f] z [%.3f..%.3f]" % [lab0.position.x, lab0.end.x, lab0.position.y, lab0.end.y, lab0.position.z, lab0.end.z, lab_open.position.x, lab_open.end.x, lab_open.position.y, lab_open.end.y, lab_open.position.z, lab_open.end.z])
		q._check("laptop (a14): nenhum papel é tocado pela base nem pela tampa, fechado e abrindo até 105° (folga > %.0f cm)" % (LAPTOP_MIN_GAP * 100.0), lap_worst >= LAPTOP_MIN_GAP, "folga mínima %.1f cm: %s em %s" % [lap_worst * 100.0, lap_who, lap_when])

	# 4b) luminária: base (até 0,82 m) em planta e haste/cúpula acima dos papéis
	var lp := _lamp_probe(world, papers, polys)
	q._check("luminária da mesa presente (desk_lamp_arm_01)", bool(lp["found"]), "")
	if bool(lp["found"]):
		var brect: PackedVector2Array = lp["base_poly"]
		var lamp_worst := 1e9
		var lamp_who := ""
		var lamp_low := 1e9
		var lamp_low_who := ""
		var miny: Array = lp["min_y"]
		for k in papers.size():
			var g3 := _poly_gap(polys[k], brect) if brect.size() >= 3 else 1.0
			if g3 < lamp_worst:
				lamp_worst = g3
				lamp_who = str((papers[k] as Node).name)
			if float(miny[k]) < lamp_low:
				lamp_low = float(miny[k])
				lamp_low_who = str((papers[k] as Node).name)
		var base_ab: AABB = lp["base_aabb"]
		print("[BILHETE] luminária: base (y<0.82) xz [%.3f..%.3f] z [%.3f..%.3f]; menor altura de geometria da luminária sobre um papel = %.3f m (%s)" % [base_ab.position.x, base_ab.end.x, base_ab.position.z, base_ab.end.z, lamp_low if lamp_low < 1e8 else -1.0, lamp_low_who])
		q._check("luminária: nenhum papel embaixo/atravessando a base (folga > %.0f cm)" % (LAMP_MIN_GAP * 100.0), lamp_worst >= LAMP_MIN_GAP, "folga mínima %.1f cm: %s" % [lamp_worst * 100.0, lamp_who])
		q._check("luminária: haste/cúpula passam ≥ %.0f cm acima dos papéis (não atravessam)" % (LAMP_CLEAR_Y * 100.0), lamp_low >= LAMP_CLEAR_Y or lamp_low > 1e8, "mais baixa = %.1f cm sobre %s" % [lamp_low * 100.0 if lamp_low < 1e8 else 999.0, lamp_low_who])

	# ---------- 5) capturas: de cima, detalhe, lateral rente ao tampo
	await _cam_shot(q, "bilhete_mesa_topo", Vector3(0.0, 2.05, -0.28), Vector3(0.0, 0.786, -0.30), 60.0)
	await _cam_shot(q, "bilhete_mesa_topo_detalhe", Vector3(0.80, 1.25, -0.35), Vector3(0.80, 0.786, -0.52), 45.0)
	await _cam_shot(q, "bilhete_mesa_close", Vector3(0.78, 1.02, -0.30), Vector3(0.78, 0.787, -0.55), 35.0)
	await _cam_shot(q, "bilhete_mesa_lateral", Vector3(0.12, 0.836, -0.50), Vector3(0.80, 0.790, -0.55), 40.0)

	# ---------- 6) do ponto onde o jogador chega (pose "desk" do _debug_look) e mirando o bilhete
	q.main.player.teleport(Vector3(0.0, 0.05, 1.55), 0.0)
	q.main.player.set_pitch(-0.12)
	await q._w(0.5)
	await q._shot("bilhete_mesa_chegada")
	q.main.player.teleport(Vector3(0.72, 0.05, 0.68), 0.0)
	await q._w(0.4)
	await q._aim_at(Vector3(0.78, 0.80, -0.55))
	await q._w(0.3)
	var prompt := str(q.main.player.current_prompt).to_upper()
	q._check("de pé na frente da mesa, mirando o bilhete: prompt LER O BILHETE", prompt.contains("BILHETE"), "prompt='%s'" % prompt)
	await q._shot("bilhete_mesa_jogador")

	# ---------- 7) com o laptop aberto (a14): de cima e do jogador, sem colisão
	# (tira o jogador da mira do bilhete: o prompt do HUD não deve ficar sobre a foto)
	q.main.player.teleport(Vector3(0.0, 0.05, 1.55), 0.0)
	q.main.player.set_pitch(0.0)
	await q._w(0.4)
	if lid != null:
		lid.call("qa_set_progress", 1.0)
		await q._frames(2)
		await _cam_shot(q, "bilhete_mesa_topo_laptop_aberto", Vector3(0.0, 2.05, -0.28), Vector3(0.0, 0.786, -0.30), 60.0)
		q.main.player.teleport(Vector3(0.62, 0.05, 0.62), 0.0)
		await q._w(0.4)
		await q._aim_at(Vector3(0.45, 0.86, -0.40))
		await q._w(0.3)
		await q._shot("bilhete_mesa_laptop_aberto")
		lid.call("qa_set_progress", 0.0)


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
		if tex == null or not (tex.resource_path.ends_with("paper_document.png") or tex.resource_path.ends_with("bilhete_glados.png")):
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


## Retângulo (x/z) girado do papel deitado (PlaneMesh) em coordenadas de mundo.
static func _paper_poly(mi: MeshInstance3D) -> PackedVector2Array:
	var out := PackedVector2Array()
	if mi == null or not (mi.mesh is PlaneMesh) or mi.mesh is QuadMesh:
		return out
	var half: Vector2 = (mi.mesh as PlaneMesh).size * 0.5
	var yaw: float = mi.global_rotation.y
	var g := mi.global_position
	for sg in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var lx: float = half.x * sg.x
		var lz: float = half.y * sg.y
		out.append(Vector2(g.x + lx * cos(yaw) + lz * sin(yaw), g.z + lz * cos(yaw) - lx * sin(yaw)))
	return out


static func _rect_poly(ab: AABB) -> PackedVector2Array:
	return PackedVector2Array([Vector2(ab.position.x, ab.position.z), Vector2(ab.end.x, ab.position.z), Vector2(ab.end.x, ab.end.z), Vector2(ab.position.x, ab.end.z)])


static func _in_poly(p: Vector2, poly: PackedVector2Array) -> bool:
	var inside := false
	var j := poly.size() - 1
	for i in poly.size():
		var a := poly[i]
		var b := poly[j]
		if ((a.y > p.y) != (b.y > p.y)) and (p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x):
			inside = not inside
		j = i
	return inside


## AABB de mundo do laptop inteiro (base + teclado + tampa na pose atual).
static func _laptop_aabb(world: Node3D) -> AABB:
	var lid: Node = world.find_child("LaptopLid", true, false)
	if lid == null:
		return AABB()
	var out := AABB()
	var has := false
	for m in lid.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		var ab: AABB = mi.global_transform * mi.mesh.get_aabb()
		if not has:
			out = ab
			has = true
		else:
			out = out.merge(ab)
	return out if has else AABB()


## Luminária: (a) base em planta (triângulos até y=0,82 m) e (b) a altura da
## geometria mais baixa da luminária que cai dentro de cada papel.
static func _lamp_probe(world: Node3D, papers: Array, polys: Array) -> Dictionary:
	var out := {"found": false, "base_aabb": AABB(), "base_poly": PackedVector2Array(), "min_y": []}
	var lamp: Node = world.find_child("desk_lamp_arm_01", true, false)
	if lamp == null:
		return out
	out["found"] = true
	var bmin := Vector2(INF, INF)
	var bmax := Vector2(-INF, -INF)
	var miny: Array = []
	var pbb: Array = []
	for k in papers.size():
		var poly: PackedVector2Array = polys[k]
		var mn := Vector2(INF, INF)
		var mx := Vector2(-INF, -INF)
		for v in poly:
			mn = Vector2(minf(mn.x, v.x), minf(mn.y, v.y))
			mx = Vector2(maxf(mx.x, v.x), maxf(mx.y, v.y))
		pbb.append(Rect2(mn, mx - mn))
		miny.append(INF)
	var tris := 0
	for m in lamp.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		var faces: PackedVector3Array = mi.mesh.get_faces()
		var xf := mi.global_transform
		var i := 0
		while i + 2 < faces.size():
			var w0 := xf * faces[i]
			var w1 := xf * faces[i + 1]
			var w2 := xf * faces[i + 2]
			tris += 1
			if minf(w0.y, minf(w1.y, w2.y)) < 0.82:
				for w in [w0, w1, w2]:
					var v: Vector3 = w
					if v.y < 0.82:
						bmin = Vector2(minf(bmin.x, v.x), minf(bmin.y, v.z))
						bmax = Vector2(maxf(bmax.x, v.x), maxf(bmax.y, v.z))
			var tmnx := minf(w0.x, minf(w1.x, w2.x))
			var tmxx := maxf(w0.x, maxf(w1.x, w2.x))
			var tmnz := minf(w0.z, minf(w1.z, w2.z))
			var tmxz := maxf(w0.z, maxf(w1.z, w2.z))
			for k in papers.size():
				var r: Rect2 = pbb[k]
				if tmxx < r.position.x or tmnx > r.end.x or tmxz < r.position.y or tmnz > r.end.y:
					continue
				for w in [w0, w1, w2]:
					var v2: Vector3 = w
					if _in_poly(Vector2(v2.x, v2.z), polys[k]):
						miny[k] = minf(float(miny[k]), v2.y)
						break
			i += 3
	print("[BILHETE] luminária: %d triângulos varridos" % tris)
	if bmax.x > bmin.x:
		out["base_aabb"] = AABB(Vector3(bmin.x, 0.0, bmin.y), Vector3(bmax.x - bmin.x, 0.0, bmax.y - bmin.y))
		out["base_poly"] = PackedVector2Array([Vector2(bmin.x, bmin.y), Vector2(bmax.x, bmin.y), Vector2(bmax.x, bmax.y), Vector2(bmin.x, bmax.y)])
	out["min_y"] = miny
	return out


## Compara (amostra 24x24) a textura do papel com o PNG do design.
static func _same_image_tex(tex: Texture2D, design_path: String) -> String:
	if tex == null:
		return "sem textura"
	if design_path == "" or not ResourceLoader.exists(design_path):
		return "design ausente (%s)" % design_path
	var a: Image = tex.get_image()
	# o PNG de origem, lido do disco (e não o cache de import): o papel tem de mostrar
	# a ARTE do design, não uma versão velha guardada no .ctex
	var b := Image.new()
	var raw := FileAccess.get_file_as_bytes(design_path)
	if raw.is_empty() or b.load_png_from_buffer(raw) != OK:
		return "PNG do design ilegível (%s)" % design_path
	if a == null or a.is_empty():
		return "textura sem imagem"
	if a.is_compressed():
		a.decompress()
	if a.get_size() != b.get_size():
		return "tamanho %s x %s" % [str(a.get_size()), str(b.get_size())]
	var bad := 0
	var n := 0
	for gy in 24:
		for gx in 24:
			var px := int((float(gx) + 0.5) / 24.0 * float(a.get_width()))
			var py := int((float(gy) + 0.5) / 24.0 * float(a.get_height()))
			n += 1
			var ca := a.get_pixel(px, py)
			var cb := b.get_pixel(px, py)
			if absf(ca.r - cb.r) > 0.01 or absf(ca.g - cb.g) > 0.01 or absf(ca.b - cb.b) > 0.01:
				bad += 1
	if bad > 0:
		return "%d de %d amostras diferentes" % [bad, n]
	return "ok 24x24 amostras iguais (%dx%d)" % [a.get_width(), a.get_height()]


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
	var ac := area.global_position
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
	var ac := area.global_position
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
