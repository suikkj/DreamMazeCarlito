extends RefCounted
## Fase de QA "visor3d" (a18_visor_docs): visor de documentos 3D.
## - o papel é um objeto 3D com espessura (frente = design, verso = bleed da
##   frente + dobras/manchas + carimbo/anotação de `AsFitasDocs.BACKS`);
## - SEM botão o mouse gira em volta do eixo vertical (360°) e inclina um
##   pouco; botão esquerdo ARRASTA o papel para subir/descer (inércia leve e
##   limites nas bordas do palco); roda aproxima por lente até 3×;
## - girar 180° mostra o verso (normal da malha voltada à câmera).
## Rode:  bash C:/dm-work/agents/tools/qa_slot.sh v3 visor3d


const PAPER_H := 0.297   # A4 retrato (m); local para a fase rodar também no visor 2D antigo


static func _wheel(q, idx: int, n := 1) -> void:
	for i in n:
		var ev := InputEventMouseButton.new()
		ev.button_index = idx
		ev.pressed = true
		ev.position = q.get_viewport().get_visible_rect().size * 0.5
		Input.parse_input_event(ev)
		await q._frames(2)


static func _btn(q, button: int, pressed: bool, pos: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = pressed
	ev.position = pos
	ev.global_position = pos
	Input.parse_input_event(ev)
	await q._frames(2)


static func _move(q, pos: Vector2, rel: Vector2, mask := 0) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = pos
	ev.global_position = pos
	ev.relative = rel
	ev.button_mask = mask
	Input.parse_input_event(ev)
	await q._frames(2)


static func _hint_texts(z: AsFitasZoom) -> Array:
	var out: Array = []
	for c in z._hint.find_children("*", "Label", true, false):      # a tecla mora dentro da moldura (HorrorUI.keycap)
		out.append(str((c as Label).text))
	return out


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	q.main._load_location("escritorio", "", false)
	await q._w(1.0)
	q._connect_player()
	var z: AsFitasZoom = q.main.zoom
	var vp: Vector2 = q.get_viewport().get_visible_rect().size
	var c: Vector2 = vp * 0.5
	q.main.read_doc("aviso_func")
	await q._w(0.7)
	q._check("visor3d: papel abre no zoom", z != null and z.visible and z.is_active(), "")
	var zimg: Variant = z.get("_image")
	q._check("visor3d: design do papel carregado (aviso_func.png)", zimg is TextureRect and (zimg as TextureRect).texture != null and (zimg as TextureRect).texture.resource_path.ends_with("aviso_func.png"), "")
	await q._shot("visor3d_frente")

	var rig: Node3D = z.get("_rig") as Node3D
	var vp3: SubViewport = z.get("_stage_vp") as SubViewport
	var cam: Camera3D = z.get("_cam") as Camera3D
	var front: MeshInstance3D = z.get("_front") as MeshInstance3D
	var back: MeshInstance3D = z.get("_back") as MeshInstance3D
	var body: MeshInstance3D = z.get("_body") as MeshInstance3D
	var ok3: bool = rig != null and vp3 != null and cam != null and front != null and back != null and body != null
	q._check("visor3d: palco 3D (SubViewport + câmera + rig + malhas frente/verso/corpo)", ok3, "rig=%s vp=%s cam=%s" % [str(rig != null), str(vp3 != null), str(cam != null)])
	if not ok3:
		await q._tap(KEY_ESCAPE)
		await q._w(0.4)
		q._check("visor3d: ESC fecha o visor", not z.visible, "")
		return

	var bm: BoxMesh = body.mesh as BoxMesh
	var fm: QuadMesh = front.mesh as QuadMesh
	var km: QuadMesh = back.mesh as QuadMesh
	q._check("papel 3D tem espessura real (1,0–2,5 mm)", bm != null and bm.size.z >= 0.001 and bm.size.z <= 0.0025, "T=%.4f m" % (bm.size.z if bm != null else -1.0))
	q._check("folha A4 (210×297 mm) na malha", bm != null and absf(bm.size.x / bm.size.y - 210.0 / 297.0) < 0.02, "%.3f x %.3f m" % [bm.size.x if bm != null else -1.0, bm.size.y if bm != null else -1.0])
	q._check("frente e verso são faces separadas do corpo (sem z-fight)", fm != null and km != null and bm != null and front.position.z > bm.size.z * 0.5 and back.position.z < -bm.size.z * 0.5, "fz=%.4f bz=%.4f" % [front.position.z, back.position.z])
	q._check("verso é o QuadMesh invertido (normal aponta para trás)", km != null and fm != null and km.flip_faces and not fm.flip_faces, "")
	var fmat: StandardMaterial3D = z.get("_front_mat") as StandardMaterial3D
	q._check("frente usa o design como textura, com mipmaps (gira sem serrilhar)", fmat != null and fmat.albedo_texture != null and fmat.texture_filter >= BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS, "")
	var bmat: ShaderMaterial = z.get("_back_mat") as ShaderMaterial
	q._check("verso tem shader próprio com a frente ligada (bleed + dobras + manchas)", bmat != null and bmat.shader != null and bmat.get_shader_parameter("front_tex") != null, "")
	q._check("câmera vê a frente no zoom 1 (visible_face = front)", z.visible_face() == "front", z.visible_face())
	q._check("SubViewport do palco com mundo próprio renderiza nas dimensões do palco", vp3.own_world_3d and vp3.transparent_bg and vp3.get_size().x > 100 and vp3.get_size().y > 100, "%s" % str(vp3.get_size()))
	var ht: Array = _hint_texts(z)
	q._check("dicas do rodapé: MOUSE girar · RODA aproximar · ARRASTAR mover · ESC soltar", ht.has("ARRASTAR") and ht.has("mover") and ht.has("MOUSE") and ht.has("girar") and ht.has("ESC") and ht.has("soltar"), str(ht))

	# ---- 0) inclinado: perspectiva e sombreamento do objeto 3D
	z._rot = 0.62
	z._pitch = -0.15
	z._apply_pose()
	await q._frames(4)
	q._check("inclinado (yaw 36°, pitch -9°): o rig aplica os dois eixos e a câmera segue vendo a frente", is_equal_approx(rig.rotation.y, 0.62) and is_equal_approx(rig.rotation.x, -0.15) and z.visible_face() == "front", "rig=(%.2f, %.2f)" % [rig.rotation.x, rig.rotation.y])
	await q._shot("visor3d_angulo")
	z._rot = 0.0
	z._pitch = 0.0
	z._apply_pose()
	await q._frames(2)

	# ---- 1) roda aproxima: papel maior que o palco
	var h0: float = z._holder.size.y
	await _wheel(q, MOUSE_BUTTON_WHEEL_UP, 8)
	q._check("roda aproxima (8 passos → ≥1,8×)", z._zoom >= 1.8, "zoom=%.2f" % z._zoom)
	q._check("com zoom o papel ocupa mais que o palco (dá para subir/descer)", z._paper_screen_size().y > h0 and z._pan_limits().y > 20.0, "papel=%.0f palco=%.0f lim=%.1f" % [z._paper_screen_size().y, h0, z._pan_limits().y])

	# ---- 2) botão esquerdo + arrastar: sobe/desce (pan), não gira
	var rot0: float = z._rot
	var pan0: Vector2 = z._pan
	await _btn(q, MOUSE_BUTTON_LEFT, true, c)
	await _move(q, c + Vector2(0, -70), Vector2(0, -70), MOUSE_BUTTON_MASK_LEFT)
	await q._frames(1)
	var dy: float = z._pan.y - pan0.y
	q._check("botão esquerdo + arrastar para cima sobe o papel (pan.y negativo)", dy < -30.0, "Δpan.y=%.1f" % dy)
	q._check("arrastando NÃO gira (yaw intacto)", is_equal_approx(z._rot, rot0), "yaw %.3f→%.3f" % [rot0, z._rot])
	q._check("o pan chega à câmera (v_offset)", absf(cam.v_offset) > 0.0004, "v_offset=%.4f" % cam.v_offset)
	await _btn(q, MOUSE_BUTTON_LEFT, false, c + Vector2(0, -70))
	var p_rel: float = z._pan.y
	var vel_rel: float = z._pan_vel.length()
	await q._w(0.12)
	var glide: float = z._pan.y - p_rel
	await q._w(1.0)
	q._check("inércia leve depois de soltar: continua subindo e para", vel_rel > 50.0 and glide < -0.5 and vel_rel <= 1500.5 and z._pan_vel.length() < 1.0, "v=%.0f deslizou=%.1f px" % [vel_rel, glide])

	# ---- 3) limites: arrastar muito para baixo para na borda do palco
	await _btn(q, MOUSE_BUTTON_LEFT, true, c)
	await _move(q, c + Vector2(0, 1200), Vector2(0, 1200), MOUSE_BUTTON_MASK_LEFT)
	await q._frames(1)
	var lim: Vector2 = z._pan_limits()
	q._check("limite do pan: arrastar além da borda para no limite (o papel não sai do palco)", lim.y > 20.0 and absf(z._pan.y - lim.y) < 0.6, "pan.y=%.1f lim.y=%.1f" % [z._pan.y, lim.y])
	await _btn(q, MOUSE_BUTTON_LEFT, false, c + Vector2(0, 1200))
	await q._w(0.25)
	q._check("depois de soltar no limite o papel continua dentro do palco", absf(z._pan.y) <= lim.y + 0.01, "pan.y=%.1f lim=%.1f" % [z._pan.y, lim.y])
	await _btn(q, MOUSE_BUTTON_LEFT, true, c)
	await _move(q, c + Vector2(-900, 0), Vector2(-900, 0), MOUSE_BUTTON_MASK_LEFT)
	await q._frames(1)
	var limx: Vector2 = z._pan_limits()
	q._check("pan lateral é pequeno e limitado (não desliza o papel fora do palco)", limx.x > 0.0 and absf(z._pan.x) <= limx.x + 0.01 and limx.x < z._holder.size.x * 0.5, "pan.x=%.1f lim.x=%.1f" % [z._pan.x, limx.x])
	await _btn(q, MOUSE_BUTTON_LEFT, false, c + Vector2(-900, 0))
	await q._w(1.0)

	# ---- 4) sem botão: gira (yaw) e não mexe no pan
	var pan_hold: Vector2 = z._pan
	var rot_a: float = z._rot
	await _move(q, c + Vector2(170, 0), Vector2(170, 0))
	await _move(q, c + Vector2(170, 60), Vector2(0, 60))
	await q._w(0.3)
	q._check("mouse SEM botão gira o papel (yaw muda) e não altera o pan", absf(z._rot - rot_a) > 0.4 and z._pan.is_equal_approx(pan_hold), "yaw %.2f→%.2f pan=%s" % [rot_a, z._rot, str(z._pan)])
	q._check("o rig 3D aplica o giro (rig.rotation.y == _rot)", is_equal_approx(rig.rotation.y, z._rot) and absf(rig.rotation.y) > 0.4, "rig.y=%.2f" % rig.rotation.y)
	await _move(q, c + Vector2(170, 500), Vector2(0, 500))
	await q._w(0.2)
	q._check("inclinação limitada (±20°): não vira cambalhota", absf(z._pitch) <= 0.345 and absf(z._pitch) > 0.25, "pitch=%.3f rad" % z._pitch)

	# ---- 5) zoom máximo: pan para o topo e para a base do mesmo documento
	z._rot = 0.0
	z._pitch = 0.0
	z._pan = Vector2.ZERO
	z._pan_vel = Vector2.ZERO
	await _wheel(q, MOUSE_BUTTON_WHEEL_UP, 12)
	q._check("roda para no zoom máximo 3×", absf(z._zoom - 3.0) < 0.001, "zoom=%.2f" % z._zoom)
	q._check("zoom máximo: o papel cobre o palco inteiro (mais que a tela)", z._paper_screen_size().y > h0 * 2.5 and z._paper_screen_size().x > z._holder.size.x * 0.9, "papel=%.0f×%.0f palco=%.0f×%.0f" % [z._paper_screen_size().x, z._paper_screen_size().y, z._holder.size.x, h0])
	var lim3: Vector2 = z._pan_limits()
	q._check("zoom máximo: o pan vertical cobre do topo à base (limite ≥ 80 % do palco)", lim3.y >= h0 * 0.8, "lim.y=%.0f palco=%.0f" % [lim3.y, h0])
	z._pan = Vector2(0.0, -lim3.y)
	z._apply_pose()
	await q._frames(4)
	await q._shot("visor3d_zoom_base")
	z._pan = Vector2(0.0, lim3.y)
	z._apply_pose()
	await q._frames(4)
	await q._shot("visor3d_zoom_topo")

	# ---- 6) de lado: espessura visível (yaw ~77°)
	z._zoom = 1.8
	z._pan = Vector2.ZERO
	z._pan_vel = Vector2.ZERO
	z._rot = 1.35
	z._pitch = 0.06
	z._apply_pose()
	await q._frames(4)
	q._check("de perfil (yaw 77°) a face visível é a espessura (visible_face = edge)", z.visible_face() == "edge", z.visible_face())
	await q._shot("visor3d_lado")

	# ---- 7) verso: girar com o mouse até 180° mostra a face de trás
	z._zoom = 1.0
	z._pitch = 0.0
	z._pan = Vector2.ZERO
	z._rot = 0.0
	z._apply_pose()
	await q._frames(2)
	# o evento injetado por Input.parse_input_event anda em px de JANELA e o
	# viewport expande para a resolução lógica: mede o passo real de 100 px
	await _move(q, c + Vector2(-100, 0), Vector2(-100, 0))
	var rpp: float = absf(z._rot) / 100.0
	var sgn: float = signf(z._rot)
	await _move(q, c + Vector2(sgn * (PI - absf(z._rot) - 0.004) / rpp, 0), Vector2(sgn * (PI - absf(z._rot) - 0.004) / rpp, 0))
	await q._w(0.25)
	q._check("girar ~180° com o mouse mostra o verso (visible_face = back)", absf(absf(z._rot) - PI) < 0.03 and z.visible_face() == "back", "yaw=%.3f face=%s" % [z._rot, z.visible_face()])
	var nb: Vector3 = -back.global_transform.basis.z.normalized()
	var tc: Vector3 = (cam.global_position - back.global_position).normalized()
	q._check("normal da malha do verso voltada à câmera (dot > 0,95)", nb.dot(tc) > 0.95, "dot=%.3f" % nb.dot(tc))
	var bn: Array = z.get("_back_nodes")
	var bk_ok: bool = bn.size() == 2
	for n in bn:
		var l3: Label3D = n as Label3D
		if l3 == null or l3.text == "" or absf(absf(l3.rotation.y) - PI) > 0.01 or l3.position.z >= -0.0008:
			bk_ok = false
	q._check("AVISO AOS FUNCIONÁRIOS tem verso próprio: carimbo + anotação atrás da folha (Label3D virados para o verso)", bk_ok, "n=%d" % bn.size())
	var inside_ok: bool = bn.size() > 0
	for n in bn:
		var l3b: Label3D = n as Label3D
		if l3b == null:
			continue
		var abb := l3b.get_aabb()
		for ci in 8:
			var pt: Vector3 = l3b.transform * abb.get_endpoint(ci)
			if absf(pt.x) > z._paper_w * 0.5 - 0.001 or absf(pt.y) > PAPER_H * 0.5 - 0.001:
				inside_ok = false
	q._check("carimbo e anotação cabem dentro da folha (o AABB não vaza para o fundo)", inside_ok, "n=%d" % bn.size())
	await q._shot("visor3d_verso")
	await _move(q, c + Vector2(-sgn * absf(z._rot) / rpp, 0), Vector2(-sgn * absf(z._rot) / rpp, 0))
	await q._w(0.25)
	q._check("girar de volta mostra a frente outra vez", z.visible_face() == "front", "yaw=%.3f face=%s" % [z._rot, z.visible_face()])

	# ---- 8) outro papel sem verso próprio: verso procedural (sem rótulos)
	q.main.zoom.close()
	await q._w(0.4)
	q.main.read_doc("ficha_c01")
	await q._w(0.7)
	q._check("outro papel (FICHA C-01) abre no mesmo visor 3D com o design dele", z.visible and zimg is TextureRect and (zimg as TextureRect).texture != null and (zimg as TextureRect).texture.resource_path.ends_with("ficha_c01.png"), "")
	q._check("papel sem entrada em BACKS: verso procedural sem rótulos", (z.get("_back_nodes") as Array).is_empty(), "")
	z._rot = PI
	z._apply_pose()
	await q._frames(4)
	q._check("FICHA C-01 de verso: face = back", z.visible_face() == "back", z.visible_face())
	await q._shot("visor3d_verso_simples")

	# ---- 9) papel deitado (nota adesiva 820×600): malha segue a proporção do design
	q.main.zoom.close()
	await q._w(0.4)
	z.open("res://assets/docs/nota_amarela.png", "NOTA AMARELA", "teste de proporção")
	await q._w(0.5)
	var bm2: BoxMesh = body.mesh as BoxMesh
	q._check("papel deitado (nota 820×600) mantém a proporção do design na malha", bm2 != null and absf(bm2.size.x / bm2.size.y - 820.0 / 600.0) < 0.03 and bm2.size.x > bm2.size.y, "%.3f × %.3f m" % [bm2.size.x, bm2.size.y])
	q._check("no zoom 1 o papel segue inteiro dentro do palco", z._paper_screen_size().x <= z._holder.size.x + 1.0 and z._paper_screen_size().y <= z._holder.size.y + 1.0, "%.0f×%.0f no palco %.0f×%.0f" % [z._paper_screen_size().x, z._paper_screen_size().y, z._holder.size.x, z._holder.size.y])
	await q._shot("visor3d_nota")
	z.close()
	await q._w(0.3)

	# ---- 10) custo: papel 3D aberto no zoom máximo não derruba o jogo
	q.main.read_doc("aviso_func")
	await q._w(0.6)
	q._check("papel reabre para o teste de custo e do ESC", z.visible, "")
	z._zoom = 3.0
	z._apply_pose()
	await q._frames(4)
	var acc := 0.0
	var n := 0
	for i in range(30):
		await q._frames(1)
		acc += Engine.get_frames_per_second()
		n += 1
	var fps := acc / float(maxi(n, 1))
	print("[PERF] visor3d zoom 3x fps=%.1f" % fps)
	q._check("visor 3D aberto no zoom máximo mantém >= 30 fps (alvo 60)", fps >= 30.0, "%.1f fps" % fps)

	# ---- 11) ESC fecha (e o modal do jogo destrava)
	await q._tap(KEY_ESCAPE)
	await q._w(0.5)
	q._check("ESC fecha o visor", not z.visible and not z.is_active(), "")
	q._check("fechar o visor devolve o controle (modal destravado)", not bool(q.main.get("_modal")), "")
