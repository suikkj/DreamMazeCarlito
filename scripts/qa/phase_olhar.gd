extends RefCounted
## Fase de QA `olhar` — o Drifter tem de ENCARAR o jogador de verdade.
##
## O QA `facing` mede o −Z do NÓ raiz (que o _face_player gira para o jogador) e
## passava com o modelo 90° de lado: o clipe do Deadlock trazia o root_motion no
## frame do esqueleto de origem e o corpo inteiro saía girado em relação ao nó;
## e ninguém olhava a CABEÇA. Esta fase mede o que o jogador vê, com skinning:
##   face_err  ângulo (horizontal) entre a frente VISUAL do rosto (centroide das
##             malhas dos olhos menos o da cabeça) e a direção até a câmera;
##   head_err  o mesmo para o eixo do rosto do osso head (+Y do osso aponta
##             para onde o rosto olha);
##   body_err  o −Z do nó raiz (o que o `facing` mede) — só para comparar.
## Estados sem forçar nada: perseguição (CHASE andando, clipe), recuo (RETREAT
## andando de costas), espreitando o esconderijo (jogador oculto) e o susto
## (CATCH). O estado "parado" usa a MESMA pose que o _tick_walk aplica quando
## _walk_speed < 0,15 (repouso + look da cabeça), com a física congelada só para
## ele não sair andando na amostra; o _process continua girando o corpo.
##   bash C:/dm-work/agents/tools/qa_slot.sh olhar olhar

const CORRIDOR_Z := 57.0     # corredor reto de 20 m da linha sul do B2 (x 38..56)
const PLAYER_X := 44.5
const DRIFTER_X := 52.5      # 8 m do jogador
const HZ := 12.5             # 1 amostra a cada 80 ms (o skinning é pesado)
const SUBSAMPLE := 2         # 1 a cada N vértices no centroide (erro < 0,1°)

static var _mesh_cache := {}
static var _measure_ms := 0.0
static var _measure_n := 0


static func run(q) -> void:
	Game.story_bypass = false
	Game.save_disabled = true
	q.main.debug_noai = false
	Game.new_run(20261320)
	Game.set_flag("office_note_read", true)
	q.main._load_location("labirinto", "", false)
	await q._w(1.2)
	q._connect_player()
	var main = q.main
	var tw := 0.0
	while tw < 12.0 and (main.ele == null or not is_instance_valid(main.ele) or bool(main.ele.get("_placing"))):
		await q._w(0.25)
		tw += 0.25
	var e: Node3D = main.ele
	q._check("Drifter nasceu no labirinto (depois do Escritório)", e != null and is_instance_valid(e), "t=%.1f" % tw)
	if e == null or not is_instance_valid(e):
		return
	var pl = main.player
	var tab := {"parado": [], "perseguicao": [], "recuo": [], "patrulha": [], "espreitando": [], "susto": []}

	# --- os dois no corredor reto, ALINHADOS: jogador sempre a oeste do Drifter
	# (trocar de lado o obrigaria a girar 180° no meio da amostra).
	pl.teleport(Vector3(DRIFTER_X - 8.0, 0.05, CORRIDOR_Z), -PI / 2.0)
	_aim_east(q, DRIFTER_X)
	e.set_physics_process(false)       # parado: não sai andando durante a foto
	await q._w(0.05)
	e.teleport(Vector3(DRIFTER_X, 0.0, CORRIDOR_Z), 0.0)
	await q._w(0.15)
	e = main.ele
	if e == null or not is_instance_valid(e):
		q._check("Drifter continua válido depois do teleport", false)
		return

	# ============================================================== 1) PARADO
	# pose de repouso + _apply_walk_pose(0,0) + look da cabeça — exatamente o que
	# o _tick_walk faz com _walk_speed < 0,15; o _process continua girando o corpo.
	_idle_pose(e)
	await _nv(q, true)                 # visão noturna: é o que o jogador usa no escuro
	await q._w(1.1)                    # corpo termina de girar (face_turn_speed 8/s)
	_idle_pose(e)                      # e a cabeça re-mira no corpo já parado
	await q._w(0.2)
	for i in 10:
		await q._w(1.0 / HZ)
		_push(tab["parado"], e, pl)
	_aim(q, e)
	await q._shot("olhar_parado_8m")
	await _nv(q, false)
	pl.teleport(Vector3(DRIFTER_X - 3.0, 0.05, CORRIDOR_Z), -PI / 2.0)
	await q._w(0.5)
	_idle_pose(e)
	await q._w(0.2)
	for i in 10:
		await q._w(1.0 / HZ)
		_push(tab["parado"], e, pl)
	_aim(q, e)
	await q._shot("olhar_parado_3m")    # luz normal (a lâmpada da entrada alcança 3 m)
	await _nv(q, true)                 # física ainda congelada: NV entra sem pressa

	# ======================================================= 2) PERSEGUIÇÃO
	e.set_physics_process(true)
	pl.teleport(Vector3(DRIFTER_X - 8.0, 0.05, CORRIDOR_Z), -PI / 2.0)
	e.set("last_seen", pl.global_position)
	e.set("last_noise", pl.global_position)
	e.set("_catch_cooldown", 40.0)     # impede a morte durante a amostra
	e.set("_hunt_wait", 0.0)
	e.set("_hunt_clock", 0.0)
	e.call("_set_state", ElePresence.State.CHASE)
	await q._frames(3)
	_aim(q, e)
	await q._shot("olhar_perseguicao_8m")      # ~8 m, já correndo (pose do clipe)
	var shot := {"p3": false, "r3": false, "r8": false}
	var pulled := false
	var t := 0.0
	while t < 12.0:
		t += 1.0 / HZ
		await q._w(1.0 / HZ)
		e = main.ele
		if e == null or not is_instance_valid(e):
			break
		_aim(q, e)
		var d := _dist(e, pl)
		var ws := float(e.get("_walk_speed"))
		var st := int(e.state)
		var m := _measure(e, pl.camera.global_position)
		if bool(m.get("ok", false)):
			m["state"] = st
			m["walk"] = ws
			if ws >= 0.15:
				if st == ElePresence.State.CHASE:
					tab["perseguicao"].append(m)
				elif st == ElePresence.State.RETREAT:
					tab["recuo"].append(m)
				elif st == ElePresence.State.PATROL:
					tab["patrulha"].append(m)
			else:
				tab["parado"].append(m)
		# recuando: o jogador também recua 3 m para o recuo dele chegar a ~8 m
		if st == ElePresence.State.RETREAT and not pulled and d >= 4.6 and d <= 6.4:
			pulled = true
			pl.teleport(Vector3(pl.global_position.x - 3.0, 0.05, CORRIDOR_Z), -PI / 2.0)
			await q._w(0.02)
			_aim(q, e)
			continue
		if st == ElePresence.State.CHASE and not bool(shot["p3"]) and d <= 3.2 and d >= 2.4:
			shot["p3"] = true
			await q._shot("olhar_perseguicao_3m")
		elif st == ElePresence.State.RETREAT and not bool(shot["r3"]) and d >= 2.4 and d <= 3.8:
			shot["r3"] = true
			await q._shot("olhar_recuo_3m")
		elif st == ElePresence.State.RETREAT and bool(shot["r3"]) and not bool(shot["r8"]) and d >= 7.4 and d <= 8.8:
			shot["r8"] = true
			await q._shot("olhar_recuo_8m")
		if bool(shot["p3"]) and bool(shot["r3"]) and bool(shot["r8"]):
			break

	# ======================================================= 3) ESPREITANDO
	# Jogador no esconderijo (armário no corredor); o Drifter vem investigar e
	# fica encarando o armário. Com o jogador oculto o _scan não dispara, então
	# INVESTIGATE segura ele parado ali (4 s) — e é a pose parada de verdade.
	if main.hide_spot != null and is_instance_valid(main.hide_spot):
		var locker: Vector3 = main.hide_spot.global_position
		e = main.ele
		if e != null and is_instance_valid(e):
			e.set("last_seen", pl.global_position)
			e.set("last_noise", pl.global_position)
			e.call("_set_state", ElePresence.State.INVESTIGATE)   # antes do teleport: não anda
			e.teleport(Vector3(locker.x, 0.0, locker.z - 2.5), 0.0)
			await q._w(0.2)
			e.call("_set_state", ElePresence.State.INVESTIGATE)
			main.hide_spot.call("_animate_door", true)   # porta aberta (o _use() abriria; enter_hide direto não)
			pl.enter_hide(locker, 0.0, main.hide_spot.exit_pos, 0.0)
			await q._w(0.64)           # câmera já dentro do armário, porta aberta
			await q._shot("olhar_espreitando")
			for i in 12:
				await q._w(1.0 / HZ)
				if not is_instance_valid(e):
					break
				_push(tab["espreitando"], e, pl)
			# e vindo até o armário (STALK: anda e para a 1,4 m encarando)
			e.set("last_noise", pl.global_position)
			e.call("_set_state", ElePresence.State.STALK)
			for i in 20:
				await q._w(1.0 / HZ)
				if not is_instance_valid(e):
					break
				_push(tab["espreitando"], e, pl)
		pl.exit_hide()
		main.hide_spot.call("_animate_door", false)
		await q._w(0.8)

	# ============================================================ 4) SUSTO
	e = main.ele
	if e != null and is_instance_valid(e):
		var fwd: Vector3 = -pl.global_transform.basis.z
		fwd.y = 0.0
		var sp: Vector3 = pl.global_position + fwd.normalized() * 1.7   # deixa a cabeça mirar antes do bote
		var sd: Vector3 = pl.global_position - sp
		e.teleport(sp, atan2(-sd.x, -sd.z))     # já encarando o jogador
		e.set("_catch_cooldown", 0.0)
		e.set("last_seen", pl.global_position)
		e.call("_set_state", ElePresence.State.CHASE)
		await q._w(0.12)                        # anda até ~1,2 m (mira a cabeça)
		_aim(q, e)
		await q._shot("olhar_susto")            # na cara, um instante ANTES do bote
		var tc := 0.0
		while tc < 2.5 and int(e.state) != ElePresence.State.CATCH:
			await q._w(0.05)
			tc += 0.05
		q._check("Drifter alcançou e deu o susto (CATCH)", int(e.state) == ElePresence.State.CATCH, "estado=%d t=%.2f" % [int(e.state), tc])
		for i in 6:
			await q._w(0.045)
			_push(tab["susto"], e, pl)
		# volta da morte (Rebobinar) para deixar o mundo limpo
		await q._w(2.4)
		await q._wait_respawn()
	await _nv(q, false)

	# ============================================================ tabela
	var st := {}
	var raw := {}
	print("[OLHAR] medida: %.1f ms/amostra em %d amostras" % [_measure_ms / float(maxi(_measure_n, 1)), _measure_n])
	for k in tab.keys():
		st[k] = _summary(tab[k])
		raw[k] = []
		for s in tab[k]:
			raw[k].append({"face": snappedf(float(s.get("face_err", 180.0)), 0.1), "head": snappedf(float(s.get("head_err", 180.0)), 0.1), "body": snappedf(float(s.get("body_err", 180.0)), 0.1), "node": snappedf(float(s.get("node_err", 180.0)), 0.1), "dist": snappedf(float(s.get("dist", 0.0)), 0.01), "state": int(s.get("state", -1)), "walk": snappedf(float(s.get("walk", 0.0)), 0.01)})
		print("[OLHAR] %-12s n=%2d  rosto medio=%5.1f pico=%5.1f  osso head medio=%5.1f pico=%5.1f  corpo(no) medio=%5.1f pico=%5.1f" % [
			str(k), int(st[k]["n"]), float(st[k]["face_mean"]), float(st[k]["face_max"]),
			float(st[k]["head_mean"]), float(st[k]["head_max"]), float(st[k]["body_mean"]), float(st[k]["body_max"])])
	var labels := {
		"parado": "parado (pose de repouso + look)",
		"perseguicao": "perseguição andando (clipe)",
		"recuo": "recuo andando de costas (clipe ao contrário)",
		"patrulha": "patrulha andando",
		"espreitando": "espreitando do esconderijo",
		"susto": "susto (CATCH)",
	}
	for k in ["parado", "perseguicao", "recuo", "espreitando", "susto"]:
		var s: Dictionary = st[k]
		q._check("%s: rosto aponta para a câmera (média < 5°, pico < 12°)" % str(labels[k]),
			int(s["n"]) >= 6 and float(s["face_mean"]) < 5.0 and float(s["face_max"]) < 12.0,
			"n=%d médio=%.1f° pico=%.1f°" % [int(s["n"]), float(s["face_mean"]), float(s["face_max"])])
	# o corpo (nó raiz) sempre encarou o jogador — é o que o `facing` mede
	var worst_body := 0.0
	for k in tab.keys():
		if int(st[k]["n"]) > 0:
			worst_body = maxf(worst_body, float(st[k]["body_max"]))
	q._check("corpo (nó raiz) encara o jogador em todos os estados (o que o `facing` mede)", worst_body < 8.0, "pior=%.1f°" % worst_body)
	q._check("cabeça (osso) acompanha sem estourar o limite anatômico (pico < 14°)",
		float(st["perseguicao"]["head_max"]) < 14.0 and float(st["parado"]["head_max"]) < 14.0,
		"perseguição pico=%.1f° parado pico=%.1f°" % [float(st["perseguicao"]["head_max"]), float(st["parado"]["head_max"])])
	# grava a tabela para o relatório
	var f := FileAccess.open(q.out_dir.path_join("olhar_medidas.json"), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"resumo": st, "amostras": raw, "corredor_z": CORRIDOR_Z, "player_x": PLAYER_X, "drifter_x": DRIFTER_X, "hz": HZ, "medida_ms": _measure_ms / float(maxi(_measure_n, 1))}, "  "))
		f.close()


## Pose "parado" exatamente como o _tick_walk aplica (_reset_anim_bones +
## _apply_walk_pose(0,0)) + o look da cabeça. No código antigo (sem _apply_look)
## fica só a pose de repouso.
static func _idle_pose(e: Node3D) -> void:
	e.call("_reset_anim_bones")
	e.call("_apply_walk_pose", 0.0, 0.0)
	if e.has_method("_apply_look"):
		e.set("_look_yaw", 0.0)
		e.set("_look_pitch", 0.0)
		e.call("_apply_look", 0.6)


## Mira a câmera na cabeça/peito do Drifter (yaw pelo jogador + pitch pela cabeça).
static func _aim(q, e: Node3D) -> void:
	if e == null or not is_instance_valid(e):
		return
	var pl = q.main.player
	var cam: Camera3D = pl.camera
	if cam == null:
		return
	var eye: Vector3 = cam.global_position
	var tgt: Vector3 = e.global_position + Vector3(0.0, 2.3, 0.0)
	var dx := tgt.x - eye.x
	var dz := tgt.z - eye.z
	var flat := sqrt(dx * dx + dz * dz)
	var yaw := atan2(-dx, -dz)
	var pitch := atan2(tgt.y - eye.y, maxf(flat, 0.3))
	pl.teleport(pl.global_position, yaw)
	pl.set_pitch(clampf(pitch, -0.6, 0.6))


## Liga/desliga a visão noturna (F) e espera o blend.
static func _nv(q, on: bool) -> void:
	q.main.player.call("set_night_vision", on)
	await q._w(1.05)


## Mira a câmera ao longo do corredor (para +X, onde está o Drifter).
static func _aim_east(q, drifter_x: float) -> void:
	var pl = q.main.player
	var dx: float = drifter_x - float(pl.global_position.x)
	pl.teleport(pl.global_position, atan2(-dx, 0.0))
	pl.set_pitch(0.08)


static func _dist(e: Node3D, pl) -> float:
	return Vector2(e.global_position.x - pl.global_position.x, e.global_position.z - pl.global_position.z).length()


static func _push(samples: Array, e: Node3D, pl) -> void:
	var m := _measure(e, pl.camera.global_position)
	if not bool(m.get("ok", false)):
		return
	m["state"] = int(e.state)
	m["walk"] = float(e.get("_walk_speed"))
	samples.append(m)


static func _summary(samples: Array) -> Dictionary:
	var n := samples.size()
	if n == 0:
		return {"n": 0, "face_mean": 180.0, "face_max": 180.0, "head_mean": 180.0, "head_max": 180.0, "body_mean": 180.0, "body_max": 180.0}
	var sf := 0.0
	var sh := 0.0
	var sb := 0.0
	var mf := 0.0
	var mh := 0.0
	var mb := 0.0
	for s in samples:
		var fe := float(s.get("face_err", 180.0))
		var he := float(s.get("head_err", 180.0))
		var be := float(s.get("body_err", 180.0))
		sf += fe
		sh += he
		sb += be
		mf = maxf(mf, fe)
		mh = maxf(mh, he)
		mb = maxf(mb, be)
	return {"n": n, "face_mean": sf / float(n), "face_max": mf, "head_mean": sh / float(n), "head_max": mh, "body_mean": sb / float(n), "body_max": mb}


static func _skel(e: Node3D) -> Skeleton3D:
	for n in e.find_children("*", "Skeleton3D", true, false):
		return n as Skeleton3D
	return null


static func _bind_xf(skel: Skeleton3D, skin: Skin, b: int) -> Transform3D:
	var bi: int = skin.get_bind_bone(b)
	if bi < 0:
		bi = skel.find_bone(str(skin.get_bind_name(b)))
	if bi < 0:
		return skin.get_bind_pose(b)
	return skel.get_bone_global_pose(bi) * skin.get_bind_pose(b)


## Arrays de um MeshInstance3D (guardados por instância: surface_get_arrays
## copia tudo e seria o custo dominante em cada amostra).
static func _mesh_info(mi: MeshInstance3D) -> Array:
	var id := mi.get_instance_id()
	if _mesh_cache.has(id):
		return _mesh_cache[id]
	var out: Array = []
	for s in mi.mesh.get_surface_count():
		var arrays := mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if arrays[Mesh.ARRAY_BONES] == null:
			continue
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		out.append({"verts": verts, "bones": bones, "wts": arrays[Mesh.ARRAY_WEIGHTS], "per": int(bones.size() / maxi(1, verts.size()))})
	_mesh_cache[id] = out
	return out


## Centroide em mundo de todas as malhas com skin cujo nome contém `part`.
static func _mesh_centroid(skel: Skeleton3D, e: Node3D, part: String) -> Vector3:
	var found := false
	var acc := Vector3.ZERO
	var cnt := 0
	var used := {}
	for n in e.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var nm := str(mi.name).to_lower()
		if mi.mesh == null or mi.skin == null or not mi.is_visible_in_tree():
			continue
		if not nm.contains(part):
			continue
		for info in _mesh_info(mi):
			var verts: PackedVector3Array = info["verts"]
			var bones: PackedInt32Array = info["bones"]
			var wts: PackedFloat32Array = info["wts"]
			var per: int = int(info["per"])
			var xf := {}
			for vi in range(0, verts.size(), SUBSAMPLE):
				var p := Vector3.ZERO
				for k in per:
					var w: float = wts[vi * per + k]
					if w <= 0.0:
						continue
					var b: int = bones[vi * per + k]
					var x: Transform3D
					if xf.has(b):
						x = xf[b]
					else:
						x = _bind_xf(skel, mi.skin, b)
						xf[b] = x
						used[b] = true
					p += w * (x * verts[vi])
				acc += p
				cnt += 1
			found = true
	if not found or cnt == 0:
		return Vector3.INF
	return skel.global_transform * (acc / float(cnt))


## Mede, com o skinning real, o erro angular (graus) entre a frente do rosto e
## a câmera: `face_err` pelas malhas (olhos − cabeça), `head_err` pelo eixo do
## osso head e `body_err` pelo −Z do nó raiz (o que o `facing` mede).
static func _measure(e: Node3D, cam_pos: Vector3) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	if e == null or not is_instance_valid(e):
		return {"ok": false}
	var skel := _skel(e)
	if skel == null:
		return {"ok": false, "why": "sem Skeleton3D"}
	var ec := _mesh_centroid(skel, e, "eyes")
	var hc := _mesh_centroid(skel, e, "head")
	if ec == Vector3.INF or hc == Vector3.INF:
		return {"ok": false, "why": "sem malhas eyes/head com skin"}
	var face := ec - hc
	face.y = 0.0
	# direção dos OLHOS até a câmera (é o que se vê: o rosto apontando na câmera)
	var to_cam := cam_pos - ec
	to_cam.y = 0.0
	var to_node := cam_pos - e.global_position
	to_node.y = 0.0
	if face.length() < 0.001 or to_cam.length() < 0.05 or to_node.length() < 0.05:
		return {"ok": false, "why": "degenerado"}
	face = face.normalized()
	to_cam = to_cam.normalized()
	to_node = to_node.normalized()
	var fdot := face.dot(to_cam)
	var hi := skel.find_bone("head")
	var hdot := 0.0
	if hi >= 0:
		var hf: Vector3 = skel.global_transform.basis * skel.get_bone_global_pose(hi).basis.y
		hf.y = 0.0
		if hf.length() > 0.001:
			hdot = hf.normalized().dot(to_cam)
	var bf: Vector3 = -e.global_transform.basis.z
	bf.y = 0.0
	var bdot := bf.normalized().dot(to_node) if bf.length() > 0.001 else 0.0
	var ndot := face.dot(to_node)
	_measure_ms += float(Time.get_ticks_usec() - t0) / 1000.0
	_measure_n += 1
	return {
		"ok": true,
		"face_dot": fdot,
		"face_err": rad_to_deg(acos(clampf(fdot, -1.0, 1.0))),
		"head_dot": hdot,
		"head_err": rad_to_deg(acos(clampf(hdot, -1.0, 1.0))),
		"body_dot": bdot,
		"body_err": rad_to_deg(acos(clampf(bdot, -1.0, 1.0))),
		"node_dot": ndot,
		"node_err": rad_to_deg(acos(clampf(ndot, -1.0, 1.0))),
		"dist": Vector2(cam_pos.x - e.global_position.x, cam_pos.z - e.global_position.z).length(),
		"eye_y": ec.y,
		"cam_y": cam_pos.y,
	}
