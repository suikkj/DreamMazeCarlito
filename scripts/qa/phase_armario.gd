extends RefCounted
## Fase de QA "armario" (a15): o móvel "ARMÁRIO" do Escritório é um armário de
## verdade (2 portas com dobradiça que abrem ao interagir), não a cristaleira.
## Rode:   bash C:/dm-work/agents/tools/qa_slot.sh <tag> armario
##
## Poses fixas (antes/depois):
##  - "armario_fechado"/"armario_aberto": mesma pose 3/4 de jogador (POSE);
##  - "armario_devlight": luz de inspeção, câmera livre 45° — só evidência.

## Pose "de jogador" para o antes/depois: de frente para o armário, na mesma
## pose usada nas capturas do "antes" (baseline) — a 70° as duas folhas abrem
## em V simétrico para a frente, o interior aparece no vão central e a placa
## fica legível. (Poses 3/4 à direita põem a folha direita na frente do vão e
## escondem metade do interior; as 3/4 de inspeção ficam nas _inspection_shots.)
const POSE := Vector3(-3.45, 0.05, -0.10)
const POSE_YAW := 0.0
const POSE_PITCH := -0.08
## Faces internas das paredes do Escritório (w 8.6, d 7.4, parede 0.18).
const WEST_INNER_X := -4.21
const NORTH_INNER_Z := -3.61
## Tampo da mesa central (1.90 × 0.90 em (0, -0.30)).
const DESK_X0 := -0.98
const DESK_X1 := 0.98
const DESK_Z0 := -0.80
const DESK_Z1 := 0.20

static var _inspect_state: Dictionary = {}


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	q.main._load_location("escritorio", "", false)
	await q._w(1.4)
	q._connect_player()

	var cab: Node = _cabinet_node(q)
	var hit: Area3D = q._area("cabinet")
	var box := _aabb_of(cab)
	print("[ARMARIO] no=%s aabb=%s" % [str(cab != null), str(box)])
	q._check("Escritório tem o nó OfficeCabinet (armário novo)", cab != null and str(cab.name) == "OfficeCabinet")

	# ---- fechado, pose fixa
	_pose(q, POSE, POSE_YAW, POSE_PITCH)
	await q._w(0.6)
	await q._shot("armario_fechado")
	if cab != null and box.size != Vector3.ZERO:
		_check_shape(q, cab, box)
		# evidência de geometria com luz de inspeção, ainda fechado
		_set_inspect(q, true)
		await _free_shot(q, _body_center(cab) + Vector3(1.05, 0.42, 2.05), _body_center(cab), "armario_devlight_fechado")
		_set_inspect(q, false)
		await q._w(0.4)
		_pose(q, POSE, POSE_YAW, POSE_PITCH)
		await q._w(0.3)

	# ---- interação real: chave → E
	if hit != null:
		var pts: Array = q._stand_points(hit)
		q._check("há ponto de apoio para alcançar o armário", not pts.is_empty())
		if not pts.is_empty():
			q.main.player.teleport(pts[0], 0.0)
			await q._w(0.3)
			await q._aim_at(q._area_center(hit))
			await q._frames(4)
			q._check("sem a chave o prompt não oferece encaixar", not str(q.main.player.current_prompt).to_upper().contains("ENCAIXAR"), str(q.main.player.current_prompt))
			Game.add_item("armario_key")
			await q._w(0.25)
			await q._aim_at(q._area_center(hit))
			await q._frames(4)
			var pr := str(q.main.player.current_prompt)
			q._check("com a chave: prompt contém ARMÁRIO e ENCAIXAR", pr.to_upper().contains("ARMÁRIO") and pr.to_upper().contains("ENCAIXAR"), pr)
			if cab != null:
				var a0 := _angles(cab)
				q._check("portas fechadas antes de interagir", maxf(a0[0], a0[1]) < 0.02, "ang=%.3f/%.3f" % [a0[0], a0[1]])
			await q._shot("armario_com_chave")
			await q._tap(KEY_E)
			var samples: Array = []
			var t := 0.0
			while t < 1.35:
				await q._w(0.06)
				t += 0.06
				if cab != null:
					samples.append(_angles(cab))
			if cab != null:
				var a1 := _angles(cab)
				print("[ARMARIO] amostras=%s" % str(samples))
				q._check("as duas portas abrem ao interagir (≥ 1,15 rad ≈ 66°)", a1[0] > 1.15 and a1[1] > 1.15, "ang=%.3f/%.3f" % [a1[0], a1[1]])
				var inter := 0
				var back := 0
				var prev := -1.0
				for s in samples:
					var v: float = minf(float(s[0]), float(s[1]))
					if v > 0.08 and v < a1[0] - 0.15:
						inter += 1
					var tot: float = float(s[0]) + float(s[1])
					if prev >= 0.0 and tot < prev - 0.03:
						back += 1
					prev = tot
				q._check("abertura é animada (passa por ângulos intermediários)", inter >= 2, "intermediários=%d de %d" % [inter, samples.size()])
				q._check("abertura é suave (sem voltar atrás)", back == 0, "reversões=%d" % back)
				var last: Array = samples[samples.size() - 1] if not samples.is_empty() else a1
				q._check("a animação termina parada (assentou)", absf(float(last[0]) - a1[0]) < 0.03 and absf(float(last[1]) - a1[1]) < 0.03, "última=%.3f/%.3f final=%.3f/%.3f" % [float(last[0]), float(last[1]), a1[0], a1[1]])
			await q._w(0.2)
			await q._close_modals()
			await q._w(0.4)
			q._check("flag cabinet_open e itens entregues (sem fusível)", bool(Game.get_flag("cabinet_open", false)) and Game.has_item("foto_polaroid") and Game.has_item("cartao_hino") and Game.has_item("fita_vhs_sem_etiqueta") and not Game.has_item("fusivel_1") and not Game.has_item("armario_key"), "flag=%s" % str(bool(Game.get_flag("cabinet_open", false))))
			var stc: Dictionary = WorldState.get_state("escritorio/cabinet_lock")
			q._check("WorldState guarda a chave encaixada na fechadura", str(stc.get("item", "")) == "armario_key", str(stc))
			# ---- aberto, mesma pose
			_pose(q, POSE, POSE_YAW, POSE_PITCH)
			await q._w(0.6)
			await q._shot("armario_aberto")

	# ---- recarrega o Escritório: o armário tem de nascer aberto (flag salva)
	if bool(Game.get_flag("cabinet_open", false)):
		q.main._load_location("escritorio", "", false)
		await q._w(1.2)
		q._connect_player()
		var cab2: Node = _cabinet_node(q)
		if cab2 != null:
			var a2 := _angles(cab2)
			q._check("ao voltar ao Escritório o armário continua aberto", a2[0] > 1.15 and a2[1] > 1.15, "ang=%.3f/%.3f" % [a2[0], a2[1]])
		else:
			q._check("ao voltar ao Escritório o armário continua aberto", false, "sem nó")

	# ---- evidência de geometria com luz de inspeção (câmera livre)
	await _inspection_shots(q, cab if cab != null else _cabinet_node(q))


## Checagens de forma/encaixe do móvel (estado fechado).
static func _check_shape(q, cab: Node, box: AABB) -> void:
	q._check("armário não invade a parede oeste (face interna x = −4,21)", box.position.x >= WEST_INNER_X - 0.002, "min.x=%.3f" % box.position.x)
	q._check("armário não invade a parede norte (face interna z = −3,61)", box.position.z >= NORTH_INNER_Z - 0.002, "min.z=%.3f" % box.position.z)
	var desk := AABB(Vector3(DESK_X0, 0.0, DESK_Z0), Vector3(DESK_X1 - DESK_X0, 1.0, DESK_Z1 - DESK_Z0))
	q._check("armário não sobrepõe a mesa central", not box.intersects(desk), "box=%s" % str(box))
	q._check("escala de armário: largura 0,9–1,4 m", box.size.x >= 0.9 and box.size.x <= 1.4, "w=%.3f" % box.size.x)
	q._check("escala de armário: altura 1,85–2,15 m", box.size.y >= 1.85 and box.size.y <= 2.15, "h=%.3f" % box.size.y)
	q._check("escala de armário: fundura 0,4–0,65 m", box.size.z >= 0.4 and box.size.z <= 0.65, "d=%.3f" % box.size.z)
	q._check("armário é opaco (nenhum material de vidro/transparente)", _glass_surfaces(cab) == 0, "vidro=%d" % _glass_surfaces(cab))
	q._check("armário tem 2 portas com dobradiça (DoorHingeL/DoorHingeR)", _hinge(cab, "DoorHingeL") != null and _hinge(cab, "DoorHingeR") != null)
	q._check("cada porta tem folha e puxador", _door_parts(cab, "DoorHingeL") and _door_parts(cab, "DoorHingeR"))
	var bodies := cab.find_children("*", "StaticBody3D", true, false)
	var col := false
	for b in bodies:
		for c in (b as Node).get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
				var bs: Vector3 = ((c as CollisionShape3D).shape as BoxShape3D).size
				if bs.x > 0.8 and bs.y > 1.6 and bs.z > 0.3:
					col = true
	q._check("armário tem colisão sólida (caixa do corpo)", col, "corpos=%d" % bodies.size())
	var lab := false
	for n in cab.find_children("*", "Label3D", true, false):
		if str((n as Label3D).text) == "ARMÁRIO":
			lab = true
	q._check("placa ARMÁRIO continua no móvel", lab)


static func _inspection_shots(q, cab: Node) -> void:
	if cab == null or q.main.world == null:
		return
	var c := _body_center(cab)
	if c == Vector3.ZERO:
		return
	_set_inspect(q, true)
	# 3/4 a ~30° da direita: a folha direita mostra a face externa + puxador, a
	# esquerda a face interna, e as duas aparecem como painéis (não de perfil)
	await _free_shot(q, c + Vector3(1.25, 0.45, 2.10), c + Vector3(0.0, 0.05, 0.0), "armario_devlight")
	# rente à boca do armário: prateleiras e o que está guardado
	await _free_shot(q, c + Vector3(0.08, 0.30, 1.35), c + Vector3(0.0, 0.0, -0.15), "armario_devlight_interior")
	# de longe: o armário em relação às paredes, estante, relógio e chão
	await _free_shot(q, c + Vector3(2.75, 0.72, 3.05), c, "armario_devlight_ambiente")
	_set_inspect(q, false)


## Luz de inspeção: `_devlight` do main (ambiente 2,5, sem névoa, sem VHS) +
## uma OmniLight de trabalho; guarda/restaura ambiente, névoa, HUD e VHS.
static func _set_inspect(q, on: bool) -> void:
	var main: Variant = q.main
	var env: Variant = main.env_node.environment if main.env_node != null else null
	if on:
		_inspect_state = {
			"ambient": env.ambient_light_energy if env != null else 1.0,
			"fog": env.volumetric_fog_enabled if env != null else false,
			"vhs": main.vhs != null and main.vhs.visible,
			"hud": main.hud != null and main.hud.visible,
		}
		main._devlight = true
		if main.hud != null:
			main.hud.visible = false
		var dl := OmniLight3D.new()
		dl.name = "ArmarioInspect"
		dl.light_color = Color(0.92, 0.90, 0.82)
		dl.light_energy = 2.4
		dl.omni_range = 14.0
		dl.omni_attenuation = 1.1
		dl.position = Vector3(0.0, 2.7, 1.2)
		main.world.add_child(dl)
	else:
		main._devlight = false
		var dl2: Node = main.world.find_child("ArmarioInspect", true, false) if main.world != null else null
		if dl2 != null:
			dl2.queue_free()
		if env != null:
			env.ambient_light_energy = float(_inspect_state.get("ambient", 1.0))
			env.volumetric_fog_enabled = bool(_inspect_state.get("fog", false))
		if main.vhs != null:
			main.vhs.visible = bool(_inspect_state.get("vhs", true))
		if main.hud != null:
			main.hud.visible = bool(_inspect_state.get("hud", true))


static func _free_shot(q, eye: Vector3, target: Vector3, name: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 58.0
	q.main.world.add_child(cam)
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await q._frames(5)
	await q._shot(name)
	cam.current = false
	cam.queue_free()
	await q._frames(2)
	if q.main.player != null and is_instance_valid(q.main.player) and q.main.player.camera != null:
		q.main.player.camera.current = true


static func _pose(q, pos: Vector3, yaw: float, pitch: float) -> void:
	q.main.player.teleport(pos, yaw)
	q.main.player.set_pitch(pitch)
	q.main.player.set("_target_yaw", yaw)


## Nó do armário: o novo (OfficeCabinet) ou, no baseline, o root da cristaleira
## (pai do socket da fechadura).
static func _cabinet_node(q) -> Node:
	if q.main == null or q.main.world == null:
		return null
	var n: Node = q.main.world.find_child("OfficeCabinet", true, false)
	if n != null:
		return n
	var hit: Node = q._area("cabinet")
	if hit != null:
		var ck: Node = hit.get_parent()
		if ck != null and ck.get_parent() is Node3D and ck.get_parent().get_parent() == q.main.world:
			return ck.get_parent()
	return null


static func _hinge(cab: Node, name: String) -> Node3D:
	if cab == null:
		return null
	return cab.find_child(name, true, false) as Node3D


static func _angles(cab: Node) -> Array:
	var out: Array = [0.0, 0.0]
	for i in 2:
		var h := _hinge(cab, "DoorHingeL" if i == 0 else "DoorHingeR")
		if h != null:
			out[i] = absf(h.rotation.y)
	return out


static func _door_parts(cab: Node, hinge_name: String) -> bool:
	var h := _hinge(cab, hinge_name)
	if h == null:
		return false
	var meshes := h.find_children("*", "MeshInstance3D", true, false)
	var panel := false
	var handle := false
	for m in meshes:
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		var ab: AABB = mi.get_aabb()
		if ab.size.y > 1.2 and ab.size.x > 0.3:
			panel = true
		if str(mi.name).to_lower().contains("handle") or str(mi.name).to_lower().contains("puxador"):
			handle = true
	return panel and handle


static func _aabb_of(cab: Node, include_doors := true) -> AABB:
	var have := false
	var box := AABB()
	if cab == null:
		return box
	for m in cab.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		if not include_doors and _under_any(mi, cab, ["DoorHingeL", "DoorHingeR"]):
			continue
		var a: AABB = mi.global_transform * mi.get_aabb()
		box = a if not have else box.merge(a)
		have = true
	return box


static func _body_center(cab: Node) -> Vector3:
	var body := _aabb_of(cab, false)
	if body.size == Vector3.ZERO:
		return Vector3.ZERO
	return body.get_center()


static func _under_any(n: Node, root_node: Node, names: Array) -> bool:
	var p: Node = n
	while p != null and p != root_node:
		if str(p.name) in names:
			return true
		p = p.get_parent()
	return false


static func _glass_surfaces(cab: Node) -> int:
	var n := 0
	if cab == null:
		return 0
	for m in cab.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat: Material = mi.get_active_material(i)
			if mat is BaseMaterial3D and (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				n += 1
	return n
