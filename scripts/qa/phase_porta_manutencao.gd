extends RefCounted
## Fase "porta_manutencao" — a porta da manutenção do corredor tem de estar
## EMBUTIDA na parede leste (plano x=2,08), não saltando para dentro do corredor.
## Mede: avanço da folha/quadro além da parede (cm), quadro dentro da espessura
## da parede, vão real na parede (nenhum pano atravessa a porta), conduíte da
## parede que não pode cruzar a folha, placa MANUTENÇÃO, luz rasante, colisão
## na face da parede, largura livre do corredor (cápsula do jogador), bloqueio
## físico ao caminhar contra a porta, volume de interação (sem avançar no
## corredor), prompt ao mirar (inclusive da pose da captura do autor) e o
## aviso de E. Capturas antes/depois sempre nas mesmas poses fixas.
## Rode: bash C:/dm-work/agents/tools/qa_slot.sh <tag> porta_manutencao

const WALL_IN := 2.08          # face interna da parede leste (w=4,4; parede de 0,24 em x=2,2)
const WALL_OUT := 2.32         # face externa
const ADV_MAX := 0.05          # a folha pode avançar no máximo 5 cm além da parede
const PILASTER_Z := -5.2       # pilastra do corredor: z −5,35..−5,05; a porta não pode cortá-la
const BLOCK_A_END_Z := -6.625  # bloco de pedra saliente ao lado esquerdo (termina aqui)
const BLOCK_B_START_Z := -5.425  # bloco de pedra saliente ao lado direito (começa aqui)
const POSE_Z := -6.025         # centro da porta depois do conserto: poses de captura fixas (antes/depois iguais)
# pose que reproduz a captura do autor ("03_porta_manutencao_prompt.png"):
const AUTORA_POS := Vector3(1.66, 0.05, -7.00)
const AUTORA_YAW := 186.0
const AUTORA_PITCH := -2.0


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	q.main._load_location("corredor", "", false)
	await q._w(1.6)
	q._connect_player()
	var player = q.main.player
	var world: Node3D = q.main.world
	var guard := 0.0
	while guard < 8.0 and (bool(player.cinematic) or bool(player.hidden)):
		await q._w(0.2)
		guard += 0.2

	# ---------------------------------------------------------- medida da porta
	var holder: Node3D = null
	for c in world.get_children():
		if c is Node3D and str(c.name).begins_with("door_leaf"):
			holder = c
			break
	if not q._check("corredor tem o holder door_leaf (GLB steel_door)", holder != null):
		return
	var leaf_box := AABB()
	var frame_box := AABB()
	var have_leaf := false
	var have_frame := false
	for m in holder.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		var a: AABB = mi.global_transform * mi.get_aabb()
		match str(mi.name):
			"door_mesh":
				leaf_box = a if not have_leaf else leaf_box.merge(a)
				have_leaf = true
			"steel_security_door":
				frame_box = a if not have_frame else frame_box.merge(a)
				have_frame = true
	q._check("malhas da folha (door_mesh) e do quadro (steel_security_door) encontradas", have_leaf and have_frame, "folha=%s quadro=%s" % [str(have_leaf), str(have_frame)])
	if not (have_leaf and have_frame):
		return
	var door_box: AABB = leaf_box.merge(frame_box)
	var door_cz := (door_box.position.z + door_box.end.z) * 0.5
	var leaf_adv := WALL_IN - leaf_box.position.x      # m que a folha entra no corredor
	var frame_adv := WALL_IN - frame_box.position.x    # m que o quadro entra no corredor
	var part_adv := WALL_IN - door_box.position.x
	print("[PM] parede leste: face %.3f..%.3f | folha x=%.4f..%.4f | quadro x=%.4f..%.4f" % [WALL_IN, WALL_OUT, leaf_box.position.x, leaf_box.end.x, frame_box.position.x, frame_box.end.x])
	print("[PM] avanço além da parede: peça=%.1f cm | folha=%.1f cm | quadro=%.1f cm | porta z=%.3f..%.3f (centro %.3f)" % [part_adv * 100.0, leaf_adv * 100.0, frame_adv * 100.0, door_box.position.z, door_box.end.z, door_cz])
	q._check("folha avança ≤ 5 cm além do plano da parede (medido %.1f cm; antes 28,5 cm)" % (leaf_adv * 100.0), leaf_adv <= ADV_MAX + 0.0005 and leaf_adv >= -0.05, "%.1f cm" % (leaf_adv * 100.0))
	q._check("conjunto (folha+quadro) não avança mais que 5 cm no corredor (medido %.1f cm)" % (part_adv * 100.0), part_adv <= ADV_MAX + 0.0005, "%.1f cm" % (part_adv * 100.0))
	q._check("quadro embutido na espessura da parede (face de trás dentro, frente recuada)", frame_box.end.x <= WALL_OUT + 0.001 and frame_box.position.x >= WALL_IN - 0.0005, "quadro x=%.4f..%.4f" % [frame_box.position.x, frame_box.end.x])
	q._check("folha não é coplanar com a parede (folga ≥ 2 cm, sem z-fighting)", absf(leaf_box.position.x - WALL_IN) > 0.02 and absf(frame_box.end.x - WALL_OUT) > 0.002 and absf(frame_box.position.x - WALL_IN) > 0.002, "folha/parede=%.3f m" % absf(leaf_box.position.x - WALL_IN))
	q._check("porta não corta a pilastra de z=%.2f" % PILASTER_Z, door_box.end.z <= PILASTER_Z - 0.15 + 0.002, "porta z_max=%.3f pilastra z_min=%.2f" % [door_box.end.z, PILASTER_Z - 0.15])
	q._check("porta cabe no trecho livre entre os blocos salientes (z %.3f..%.3f)" % [BLOCK_A_END_Z, BLOCK_B_START_Z], door_box.position.z >= BLOCK_A_END_Z - 0.002 and door_box.end.z <= BLOCK_B_START_Z + 0.002, "porta z=%.3f..%.3f" % [door_box.position.z, door_box.end.z])
	q._check("centro da porta na pose fixa de captura (z=%.3f)" % POSE_Z, absf(door_cz - POSE_Z) <= 0.02, "centro=%.3f" % door_cz)

	# ------------------------------------------------------- parede e conduíte
	var wall_in_gap := 0
	var pipe_cross := 0
	for m in world.find_children("*", "MeshInstance3D", false, false):
		var mi := m as MeshInstance3D
		if mi.mesh is BoxMesh:
			var bs: Vector3 = (mi.mesh as BoxMesh).size
			var p: Vector3 = mi.position
			# pano de parede leste (0,24 de espessura, alto) não pode atravessar o vão
			if bs.y >= 1.8 and absf(bs.x - 0.24) < 0.01 and absf(p.x - WALL_IN - 0.12) < 0.02:
				var wz0 := p.z - bs.z * 0.5
				var wz1 := p.z + bs.z * 0.5
				if wz0 < door_cz - 0.50 + 0.002 and wz1 > door_cz + 0.50 - 0.002:
					wall_in_gap += 1
			# conduíte comprido (0,018×0,022) colado na parede leste não pode cruzar a porta
			if bs.z > 3.0 and bs.x < 0.05 and p.x > 1.9 and p.y > 0.2 and p.y < 2.05:
				var pz0 := p.z - bs.z * 0.5
				var pz1 := p.z + bs.z * 0.5
				if pz0 < door_box.end.z - 0.002 and pz1 > door_box.position.z + 0.002:
					pipe_cross += 1
	q._check("parede leste tem vão real (nenhum pano de parede atravessa a porta)", wall_in_gap == 0, "panos no vão=%d" % wall_in_gap)
	q._check("conduíte da parede leste para nas bordas do quadro (não cruza a folha)", pipe_cross == 0, "cruzando=%d" % pipe_cross)

	# ------------------------------------------------------------- placa e luz
	var plaque_z := 999.0
	var plaque_y := 0.0
	var plaque_nodes := 0
	for l in world.find_children("*", "Label3D", true, false):
		var lb := l as Label3D
		if str(lb.text) == "MANUTENÇÃO":
			plaque_z = lb.global_position.z
			plaque_y = lb.global_position.y
			plaque_nodes += 1
	q._check("placa MANUTENÇÃO existe acima da porta", plaque_nodes >= 1 and plaque_y > door_box.end.y + 0.05, "y=%.2f topo_da_porta=%.2f" % [plaque_y, door_box.end.y])
	q._check("placa MANUTENÇÃO centrada com a porta", absf(plaque_z - door_cz) <= 0.05, "placa_z=%.3f porta_z=%.3f" % [plaque_z, door_cz])
	var maint_lights := 0
	for l in world.find_children("*", "OmniLight3D", true, false):
		var ol := l as OmniLight3D
		if ol.position.distance_to(Vector3(WALL_IN - 0.95, 1.45, door_cz)) < 0.6 and ol.light_energy > 0.3:
			maint_lights += 1
	q._check("luz rasante da porta continua acesa e perto da folha", maint_lights >= 1, "n=%d" % maint_lights)

	# --------------------------------------------------------- parede e colisão
	var space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var hit_door := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(1.0, 1.5, door_cz), Vector3(2.6, 1.5, door_cz), 1))
	q._check("colisão do vão na face da parede (x=2,08; jogador para onde parava)", not hit_door.is_empty() and absf(float(hit_door["position"].x) - WALL_IN) <= 0.01, str(hit_door.get("position", "sem hit")))
	var hit_lintel := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(1.0, 2.65, door_cz), Vector3(2.6, 2.65, door_cz), 1))
	q._check("lintel fecha a parede acima do vão", not hit_lintel.is_empty() and absf(float(hit_lintel["position"].x) - WALL_IN) <= 0.01, str(hit_lintel.get("position", "sem hit")))
	# +0,55 cai entre a borda do quadro (z=−5,50) e a pilastra (z=−5,35); offsets
	# maiores à direita dariam na pilastra (x=1,96), que é parede de verdade.
	for dz in [-1.7, -0.8, 0.55, 1.7]:
		var hit_side := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(1.0, 1.5, door_cz + dz), Vector3(2.6, 1.5, door_cz + dz), 1))
		q._check("parede leste fechada ao lado do vão (z=%.2f)" % (door_cz + dz), not hit_side.is_empty() and absf(float(hit_side["position"].x) - WALL_IN) <= 0.01, str(hit_side.get("position", "sem hit")))

	# ------------------------------------------- largura livre (cápsula do jogador)
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.72
	var qs := PhysicsShapeQueryParameters3D.new()
	qs.shape = cap
	qs.collision_mask = 1
	var free_min := 9.0
	var free_max := -9.0
	var x := -2.1
	while x <= 2.1:
		qs.transform = Transform3D(Basis(), Vector3(x, 0.92, door_cz))
		if space.intersect_shape(qs, 1).is_empty():
			free_min = minf(free_min, x)
			free_max = maxf(free_max, x)
		x += 0.005
	var free_w := (free_max - free_min) + 0.64
	print("[PM] largura livre em z=%.3f: %.3f m (centro da cápsula livre x=%.3f..%.3f, r=0,32)" % [door_cz, free_w, free_min, free_max])
	q._check("largura livre do corredor na porta ≥ 4,10 m (paredes dão 4,16 m; antes 4,155 m)", free_w >= 4.10, "%.3f m" % free_w)
	q._check("cápsula do jogador chega até x ≥ 1,74 (porta não comeu largura)", free_max >= 1.74, "x_max=%.3f" % free_max)

	# --------------------------------------------- caminhar contra a porta (física)
	player.teleport(Vector3(0.80, 0.05, door_cz), -PI / 2.0)
	await q._w(0.3)
	Input.action_press("move_forward")
	await q._w(1.6)
	Input.action_release("move_forward")
	await q._w(0.2)
	var px: float = player.global_position.x
	print("[PM] andando contra a porta: x=%.3f z=%.3f" % [px, player.global_position.z])
	q._check("porta barra o jogador na face da parede (x≈1,76; não atravessa o vão)", px >= 1.65 and px <= 1.80, "x=%.3f" % px)

	# ------------------------------------------------------ prompt e interação
	player.teleport(Vector3(1.25, 0.05, door_cz), -PI / 2.0)
	await q._w(0.25)
	await q._aim_at(Vector3(2.06, 1.30, door_cz))
	await q._frames(6)
	var prompt := str(player.current_prompt)
	print("[PM] prompt de frente para a porta: '%s'" % prompt)
	q._check("prompt aparece ao mirar a porta (PORTA DA MANUTENÇÃO — TRANCADA)", prompt.to_upper().contains("MANUTENÇÃO") and prompt.to_upper().contains("TRANCADA"), prompt)
	# encostado na porta (x≈1,73, o máximo que a cápsula chega é 1,76): o volume
	# de interação não pode envolver a câmera, senão o raio começa dentro dele.
	player.teleport(Vector3(1.72, 0.05, door_cz), -PI / 2.0)
	await q._w(0.25)
	await q._aim_at(Vector3(2.06, 1.45, door_cz))
	await q._frames(6)
	var prompt_near := str(player.current_prompt)
	print("[PM] prompt encostado na porta (x=1,72): '%s'" % prompt_near)
	q._check("prompt continua aparecendo com o jogador encostado na porta", prompt_near.to_upper().contains("MANUTENÇÃO"), prompt_near)

	# ------------------------------------------- volume de interação na folha
	var area_a: Area3D = q._area("maintenance_door")
	q._check("corredor tem hit_maintenance_door", area_a != null)
	if area_a != null:
		var abox := _area_box(area_a)
		print("[PM] área de interação: x=%.3f..%.3f y=%.2f..%.2f z=%.3f..%.3f" % [abox.position.x, abox.end.x, abox.position.y, abox.end.y, abox.position.z, abox.end.z])
		q._check("volume de interação colado à folha (frente não avança no corredor: x ≥ 2,00)", abox.position.x >= 2.00 - 0.001 and abox.end.x <= WALL_OUT, "x=%.3f..%.3f" % [abox.position.x, abox.end.x])
		q._check("volume cobre o quadro inteiro (z da porta dentro do volume)", abox.position.z <= frame_box.position.z + 0.005 and abox.end.z >= frame_box.end.z - 0.005, "area z=%.3f..%.3f quadro z=%.3f..%.3f" % [abox.position.z, abox.end.z, frame_box.position.z, frame_box.end.z])

	# ---------------------------------------------- pose da captura do autor
	player.teleport(AUTORA_POS, deg_to_rad(AUTORA_YAW))
	player.set_pitch(deg_to_rad(AUTORA_PITCH))
	await q._w(0.6)
	var prompt_a := str(player.current_prompt)
	var ray_a: RayCast3D = player.ray
	print("[PM] pose autora: cam=%s yaw=%.2f ray_hit=%s prompt='%s'" % [str(player.camera.global_position), rad_to_deg(player.rotation.y), str(ray_a.is_colliding()), prompt_a])
	q._check("na pose da captura do autor a folha embutida não oferece prompt de raspão (nada avança no corredor)", not prompt_a.to_upper().contains("MANUTENÇÃO"), prompt_a)
	await q._shot("autora")
	# da mesma posição, mirando a porta de verdade, o prompt tem de aparecer
	await q._aim_at(Vector3(2.06, 1.35, door_cz))
	await q._frames(6)
	var prompt_b := str(player.current_prompt)
	print("[PM] pose autora mirando a porta: '%s'" % prompt_b)
	q._check("da posição da captura do autor, mirando a porta, o prompt aparece", prompt_b.to_upper().contains("MANUTENÇÃO"), prompt_b)
	await q._shot("autora_mirando")

	# ---------------------------------------------- E na porta (trancada)
	player.teleport(Vector3(1.25, 0.05, door_cz), -PI / 2.0)
	await q._w(0.25)
	await q._aim_at(Vector3(2.06, 1.30, door_cz))
	await q._frames(6)
	var before_notify: int = q.notify_log.size()
	await q._tap(KEY_E)
	await q._w(0.45)
	var said := false
	for i in range(before_notify, q.notify_log.size()):
		if str((q.notify_log[i] as Dictionary).get("text", "")).contains("soldada por dentro"):
			said = true
	q._check("E na porta avisa 'A porta parece soldada por dentro.' e não muda de sala", said and q._loc() == "corredor", "said=%s loc=%s" % [str(said), q._loc()])

	# ---------------------------------------------- capturas (mesma pose antes/depois)
	# 1) de frente, do meio do corredor (mostra o plano da parede e a folha)
	player.teleport(Vector3(0.45, 0.05, POSE_Z), -PI / 2.0)
	player.set_pitch(deg_to_rad(-1.5))
	await q._w(0.5)
	await q._shot("frente")
	# 2) diagonal de 3/4 (vê o canto da parede e o quanto a folha sai)
	player.teleport(Vector3(0.10, 0.05, POSE_Z - 1.55), 0.0)
	await q._aim_at(Vector3(2.05, 1.15, POSE_Z + 0.05))
	await q._w(0.5)
	await q._shot("diagonal")
	# 3) de lado, rasante à parede, do outro lado do corredor (o perfil da folha)
	await _free_shot(q, Vector3(1.35, 1.50, POSE_Z + 1.80), Vector3(2.08, 1.15, POSE_Z - 0.10), "lado")
	# 4) de cima (câmera alta, logo abaixo do teto, olhando a base da porta)
	await _free_shot(q, Vector3(0.75, 2.96, POSE_Z + 1.25), Vector3(2.06, 0.95, POSE_Z - 0.15), "cima")
	# 5) topo da porta e lintel (câmera alta à frente do vão)
	await _free_shot(q, Vector3(1.10, 3.04, POSE_Z + 0.02), Vector3(2.10, 1.80, POSE_Z), "topo")
	# 6) close do batente junto ao bloco de pedra (sem fresta/vazio)
	player.teleport(Vector3(1.35, 0.05, POSE_Z - 0.30), 0.0)
	await q._aim_at(Vector3(2.10, 1.45, POSE_Z + 0.45))
	await q._w(0.5)
	await q._shot("batente")
	# 7) close do canto de baixo (soleira + rodapé + folha)
	await _free_shot(q, Vector3(1.25, 0.55, POSE_Z + 1.05), Vector3(2.12, 0.55, POSE_Z), "soleira")


static func _area_box(a: Area3D) -> AABB:
	for c in a.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
			var sz: Vector3 = ((c as CollisionShape3D).shape as BoxShape3D).size
			return (a.global_transform as Transform3D) * AABB(-sz * 0.5, sz)
	return AABB(a.global_position, Vector3.ZERO)


static func _free_shot(q, cam_pos: Vector3, target: Vector3, name: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 62.0
	q.main.world.add_child(cam)
	cam.global_position = cam_pos
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await q._w(0.35)
	await q._shot(name)
	cam.current = false
	cam.queue_free()
	if q.main.player != null and is_instance_valid(q.main.player):
		q.main.player.camera.current = true
	await q._frames(2)
