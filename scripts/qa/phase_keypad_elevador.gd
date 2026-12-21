extends RefCounted
## Fase de QA "keypad_elevador" (b01_keypad): modelo 3D novo do painel interno do
## elevador (carcaça em aço escovado, visor de 7 segmentos, teclas com relevo e
## número, LED, parafusos, sombra de contato) — no mesmo ponto do bloco antigo.
## Rode:  bash C:/dm-work/agents/tools/qa_slot.sh kp keypad_elevador
##
## Cobre: nós do painel existem; geometria/footprint iguais ao bloco antigo;
## visor mostra o andar (e muda com Game.current_floor); interação hit_elevator_pad
## continua com o mesmo retângulo/prompt e abre o floor_panel pelo E real;
## capturas em poses fixas (frente 1,2 m, 3/4, detalhes, jogador) no corredor e
## no labirinto (escuro).

const ANCHOR := Vector3(0.64, 1.28, -1.49)        # ponto do painel dentro de Elevator (igual ao bloco antigo)
const AREA_LOCAL := Vector3(0.0, 0.0, 0.20)       # centro da área em relação ao ANCHOR
const AREA_SIZE := Vector3(0.62, 0.94, 0.42)      # retângulo da área de interação (inalterado)
const POSE_FRONT := Vector3(0.0, 0.03, 1.20)      # câmera 1,2 m de frente
const POSE_34 := Vector3(-0.58, 0.15, 0.78)       # 3/4 pela esquerda (dentro da cabine)
const POSE_KEYS := Vector3(-0.14, -0.06, 0.44)    # close nas teclas
const POSE_SCREEN := Vector3(0.05, 0.26, 0.36)    # close no visor

const KEY_IDS := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "back", "0", "hash"]
const KEY_TEXTS := {"back": "<", "hash": "#"}


static func _elev(q) -> Node3D:
	if q.main == null or q.main.world == null:
		return null
	return q.main.world.find_child("Elevator", true, false) as Node3D


static func _kp(q) -> Node3D:
	var ev := _elev(q)
	if ev == null:
		return null
	return ev.find_child("ElevatorKeypad", true, false) as Node3D


static func _cam_pose(q, from_local: Vector3, to_local: Vector3, fov: float) -> Camera3D:
	var ev := _elev(q)
	var t: Transform3D = ev.global_transform
	var cam := q.main.world.get_node_or_null("KeypadQACam") as Camera3D
	if cam == null or not is_instance_valid(cam):
		cam = Camera3D.new()
		cam.name = "KeypadQACam"
		q.main.world.add_child(cam)
	cam.fov = fov
	cam.near = 0.03
	cam.global_position = t * (ANCHOR + from_local)
	cam.look_at(t * (ANCHOR + to_local), Vector3.UP)
	cam.current = true
	return cam


static func _drop_cam(q) -> void:
	var cam := q.main.world.get_node_or_null("KeypadQACam") as Node3D if q.main.world != null else null
	if cam != null and is_instance_valid(cam):
		cam.queue_free()
	if q.main.player != null and is_instance_valid(q.main.player):
		q.main.player.camera.current = true


## Captura só a cena 3D (sem HUD/VHS) numa pose fixa relativa ao painel.
static func _pose_shot(q, name: String, from_local: Vector3, to_local: Vector3, fov: float) -> void:
	q._quiet_screen()
	_cam_pose(q, from_local, to_local, fov)
	await q._frames(4)
	await q._w(0.12)
	var img: Image = await q._grab_scene()
	var path: String = q.out_dir.path_join(name + ".png")
	img.save_png(path)
	q.shots.append({"name": name, "path": path, "loc": q._loc(), "ok": true})


static func _pose_pack(q, prefix: String) -> void:
	await _pose_shot(q, prefix + "_frente", POSE_FRONT, Vector3(0, 0.0, 0), 55.0)
	await _pose_shot(q, prefix + "_tres_quartos", POSE_34, Vector3(0, 0.01, 0), 55.0)
	await _pose_shot(q, prefix + "_teclas", POSE_KEYS, Vector3(0.0, -0.03, 0.04), 50.0)
	await _pose_shot(q, prefix + "_visor", POSE_SCREEN, Vector3(0.0, 0.24, 0.05), 45.0)
	_drop_cam(q)
	await q._frames(2)


## Coloca o jogador dentro da cabine, de frente para o painel, e mira no visor.
static func _stand_at_panel(q) -> Vector3:
	var ev := _elev(q)
	var pad_w: Vector3 = ev.global_transform * ANCHOR
	var n_w: Vector3 = ev.global_transform.basis.z.normalized()
	var stand: Vector3 = pad_w + n_w * 0.74
	stand.y = 0.05
	q.main.player.teleport(stand, 0.0)
	await q._w(0.25)
	await q._aim_at(pad_w + Vector3(0, 0.03, 0))
	await q._w(0.30)
	return pad_w


static func _check_geometry(q, kp: Node3D, tag: String) -> void:
	q._check("%s: painel é o nó 'ElevatorKeypad' (script próprio) dentro de Elevator" % tag, kp != null and kp.get_script() != null)
	if kp == null:
		return
	q._check("%s: painel no mesmo ponto do bloco antigo (0.64, 1.28, -1.49, ±1 cm)" % tag, kp.position.distance_to(ANCHOR) < 0.012, str(kp.position))
	var meshes: Array = kp.find_children("*", "MeshInstance3D", true, false)
	q._check("%s: geometria detalhada (≥ 40 peças 3D; antes eram 15 caixas)" % tag, meshes.size() >= 40, "n=%d" % meshes.size())
	var housing := kp.get_node_or_null("Housing") as MeshInstance3D
	var face := kp.get_node_or_null("Face") as MeshInstance3D
	q._check("%s: carcaça e chapa frontal existem e têm malha própria (chanfro)" % tag, housing != null and face != null and housing.mesh != null and face.mesh != null and housing.mesh != face.mesh)
	if housing != null and housing.mesh != null:
		var hb: AABB = housing.mesh.get_aabb()
		q._check("%s: carcaça mantém o retângulo antigo (0,56 × 0,82 m)" % tag, absf(hb.size.x - 0.56) < 0.012 and absf(hb.size.y - 0.82) < 0.012, "%.3f x %.3f" % [hb.size.x, hb.size.y])
	# teclas: 12 poços + 12 teclas + 12 números
	var caps_ok := true
	var relief_ok := true
	var legend_ok := true
	var missing: Array = []
	var face_z := 0.038
	if face != null and face.mesh != null:
		face_z = face.position.z + face.mesh.get_aabb().end.z
	for id in KEY_IDS:
		var well := kp.find_child("KeyWell_" + str(id), true, false) as MeshInstance3D
		var cap := kp.find_child("KeyCap_" + str(id), true, false) as MeshInstance3D
		var leg := kp.find_child("KeyLegend_" + str(id), true, false) as Label3D
		if well == null or cap == null or leg == null:
			caps_ok = false
			missing.append(id)
			continue
		var want := str(KEY_TEXTS.get(id, id))
		if str(leg.text) != want:
			legend_ok = false
		if cap.position.z < face_z + 0.004 or leg.position.z <= cap.position.z + 0.001:
			relief_ok = false
	q._check("%s: 12 teclas (poço + tecla + número) na grade 1–9, 0, <, #" % tag, caps_ok, "faltando=%s" % str(missing))
	q._check("%s: números das teclas corretos (1–9, 0, <, #)" % tag, legend_ok)
	q._check("%s: teclas em relevo (capa ≥ 4 mm acima da chapa; número acima da capa)" % tag, relief_ok)
	var legend_lbl := kp.find_child("KeyLegend_5", true, false) as Label3D
	q._check("%s: número da tecla é Label3D legível (fonte própria, contorno escuro, ≥ 1,8 cm de altura)" % tag, legend_lbl != null and legend_lbl.font != null and legend_lbl.font.resource_path.contains("Barlow") and legend_lbl.outline_size >= 4 and float(legend_lbl.font_size) * legend_lbl.pixel_size >= 0.026, "em=%.3f" % (float(legend_lbl.font_size) * legend_lbl.pixel_size if legend_lbl != null else -1.0))
	# visor: moldura de uma peça só com janela (chanfros) + tela emissiva + vidro
	var bz := kp.find_child("ScreenBezel", true, false) as MeshInstance3D
	var bz_ok: bool = bz != null and bz.mesh != null and bz.mesh.get_aabb().size.distance_to(Vector3(0.286, 0.112, 0.013)) < 0.02
	q._check("%s: moldura do visor é uma janela de verdade (peça única com chanfro + tela + vidro)" % tag, bz_ok and kp.find_child("Screen", true, false) is MeshInstance3D and kp.find_child("ScreenGlass", true, false) is MeshInstance3D, str(bz.mesh.get_aabb().size) if bz != null and bz.mesh != null else "sem moldura")
	var scr := kp.find_child("Screen", true, false) as MeshInstance3D
	var scr_mat: StandardMaterial3D = null
	if scr != null and scr.mesh != null:
		scr_mat = scr.get_active_material(0) as StandardMaterial3D
	q._check("%s: visor é tela emissiva com textura gerada (7 segmentos) e brilho contido" % tag, scr_mat != null and scr_mat.emission_enabled and scr_mat.emission_texture != null and scr_mat.emission_energy_multiplier > 0.2 and scr_mat.emission_energy_multiplier <= 1.0 and scr_mat.roughness >= 0.30, "energia=%.2f rug=%.2f" % [scr_mat.emission_energy_multiplier if scr_mat != null else -1.0, scr_mat.roughness if scr_mat != null else -1.0])
	# LED + parafusos + sombra + botões + acessórios
	var led := kp.find_child("Led", true, false) as MeshInstance3D
	var led_mat: StandardMaterial3D = led.get_active_material(0) as StandardMaterial3D if led != null and led.mesh != null else null
	q._check("%s: LED de estado emissivo no painel" % tag, led_mat != null and led_mat.emission_enabled and led_mat.emission_energy_multiplier <= 1.6)
	var screws := kp.find_children("ScrewHead_*", "MeshInstance3D", true, false)
	q._check("%s: 6 parafusos (4 cantos + 2 meio) com anel e encaixe" % tag, screws.size() == 6, "n=%d" % screws.size())
	var sh := kp.find_child("ContactShadow", true, false) as MeshInstance3D
	var sh_mat: StandardMaterial3D = sh.get_active_material(0) as StandardMaterial3D if sh != null and sh.mesh != null else null
	q._check("%s: sombra de contato no fundo da carcaça (quase preta, alpha)" % tag, sh_mat != null and sh_mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and sh_mat.albedo_color.r < 0.05 and sh_mat.albedo_color.g < 0.05)
	q._check("%s: botões decorativos ALARME e PORTA com rótulo" % tag, (kp.find_child("ButtonCap_alarme", true, false) is MeshInstance3D) and (kp.find_child("ButtonCap_porta", true, false) is MeshInstance3D) and str((kp.find_child("ButtonLegend_alarme", true, false) as Label3D).text) == "ALARME" and str((kp.find_child("ButtonLegend_porta", true, false) as Label3D).text) == "PORTA")
	var hdr := kp.find_child("Header", true, false) as Label3D
	q._check("%s: título 'ANDARES' mora no painel (não flutua mais acima da placa)" % tag, hdr != null and str(hdr.text) == "ANDARES" and absf(hdr.position.y) < 0.36)
	var floating := 0
	for l in kp.find_children("*", "Label3D", true, false):
		if absf((l as Node3D).position.y) > 0.37:
			floating += 1
	q._check("%s: nenhum texto solto acima da carcaça (todos dentro do painel)" % tag, floating == 0, "soltos=%d" % floating)
	# materiais PBR: aço escovado com textura; teclas sem emissivo
	var h_mat: StandardMaterial3D = housing.get_active_material(0) as StandardMaterial3D if housing != null and housing.mesh != null else null
	q._check("%s: carcaça em aço escovado PBR (metallic ≥ 0,35, rugosidade 0,30–0,75, textura de risco)" % tag, h_mat != null and h_mat.metallic >= 0.35 and h_mat.roughness >= 0.30 and h_mat.roughness <= 0.75 and h_mat.albedo_texture != null, "m=%.2f r=%.2f" % [h_mat.metallic if h_mat != null else -1.0, h_mat.roughness if h_mat != null else -1.0])
	var cap1 := kp.find_child("KeyCap_1", true, false) as MeshInstance3D
	var k_mat: StandardMaterial3D = cap1.get_active_material(0) as StandardMaterial3D if cap1 != null and cap1.mesh != null else null
	q._check("%s: teclas são plástico técnico sem emissivo (emissivo só em visor/LED)" % tag, k_mat != null and not k_mat.emission_enabled and k_mat.roughness >= 0.30 and k_mat.metallic <= 0.35, "m=%.2f r=%.2f" % [k_mat.metallic if k_mat != null else -1.0, k_mat.roughness if k_mat != null else -1.0])
	# luz curta do painel continua existindo, no mesmo lugar
	var light := kp.find_child("KeypadLight", true, false) as OmniLight3D
	q._check("%s: luz curta de leitura do teclado no mesmo ponto (0, 0.22, 0.26), sem sombra" % tag, light != null and light.position.distance_to(Vector3(0, 0.22, 0.26)) < 0.02 and not light.shadow_enabled and light.light_energy <= 0.6, str(light.position) if light != null else "sem luz")


static func _check_interaction(q, tag: String) -> void:
	var ev := _elev(q)
	var area: Area3D = q._area("elevator_pad")
	q._check("%s: área hit_elevator_pad existe no mundo, junto do elevador" % tag, area != null and ev != null and area.get_parent() == q.main.world)
	if area == null or ev == null:
		return
	var expect_pos: Vector3 = ev.global_transform * (ANCHOR + AREA_LOCAL)
	q._check("%s: área no mesmo lugar do bloco antigo (0,62 × 0,94 × 0,42)" % tag, area.global_position.distance_to(expect_pos) < 0.02, "%.3f m" % area.global_position.distance_to(expect_pos))
	var shp := area.get_child(0) as CollisionShape3D
	var bs := shp.shape as BoxShape3D if shp != null else null
	q._check("%s: retângulo da área inalterado (0,62 × 0,94 × 0,42)" % tag, bs != null and bs.size.distance_to(AREA_SIZE) < 0.005, str(bs.size) if bs != null else "sem shape")
	var meta: Dictionary = area.get_meta("interaction", {})
	q._check("%s: prompt 'USAR O PAINEL INTERNO' preservado" % tag, str(meta.get("prompt", "")) == "USAR O PAINEL INTERNO" and bool(meta.get("enabled", false)), str(meta.get("prompt", "")))


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	Game.add_item("mapa")
	q.main._load_location("corredor", "", false)
	await q._w(1.4)
	q._connect_player()

	# ---------------------------------------------------------- corredor (luz)
	q._check("corredor carrega com o elevador", _elev(q) != null)
	var kp := _kp(q)
	_check_geometry(q, kp, "corredor")
	_check_interaction(q, "corredor")
	if kp != null:
		var want := Game.floor_label(Game.floor_for_location("corredor"))
		q._check("corredor: visor mostra o andar do lugar ('%s')" % want, str(kp.call("visor_text")) == want, str(kp.call("visor_text")))
		# visor acompanha Game.current_floor (labirinto usa maze_floor)
		var prev_loc := str(Game.get_flag("location", ""))
		var prev_maze := int(Game.run.get("maze_floor", -2))
		Game.set_flag("location", "labirinto")
		Game.run["maze_floor"] = 6
		await q._w(0.7)
		var txt6 := str(kp.call("visor_text"))
		Game.run["maze_floor"] = -1
		await q._w(0.7)
		var txtb1 := str(kp.call("visor_text"))
		Game.set_flag("location", prev_loc)
		Game.run["maze_floor"] = prev_maze
		await q._w(0.7)
		q._check("visor segue Game.current_floor (labirinto: 06 e B1; volta ao corredor: %s)" % want, txt6 == "06" and txtb1 == "B1" and str(kp.call("visor_text")) == want, "%s / %s / %s" % [txt6, txtb1, str(kp.call("visor_text"))])
	else:
		q._check("corredor: visor mostra o andar do lugar", false, "sem painel novo")

	# capturas de cena (poses fixas) — servem de "antes" no estado sem o modelo novo
	await _pose_pack(q, "kp_corredor")
	q.main.hud.visible = true
	q.main.vhs.visible = true

	# interação real: abre a porta, entra na cabine, mira o painel e aperta E
	q.main.world.open_elevator()
	await q._w(1.5)
	await _stand_at_panel(q)
	var prompt := str(q.main.player.current_prompt)
	q._check("mirando o painel aparece o prompt de interação", prompt.to_upper().contains("PAINEL"), prompt)
	await q._shot("kp_jogador_corredor")
	await q._tap(KEY_E)
	await q._w(1.0)
	var opened: bool = q.main.floor_panel != null and q.main.floor_panel.is_active()
	q._check("E no painel abre o seletor de andares (floor_panel)", opened)
	await q._shot("kp_seletor_aberto")
	if opened:
		q.main.floor_panel.close()
	await q._w(0.5)
	q._check("seletor fecha e o jogo volta ao normal", q.main.floor_panel == null or not q.main.floor_panel.is_active())
	q.main.player.teleport(q.main.world.elevator_center_point() + Vector3(0, 0.05, 0), PI)
	await q._w(0.3)

	# ---------------------------------------------------------- labirinto (escuro)
	Game.new_run(20261220)
	Game.add_item("mapa")
	q.main._load_location("labirinto", "", false)
	await q._w(1.8)
	q._connect_player()
	q._check("labirinto carrega com o elevador", _elev(q) != null)
	var kpl := _kp(q)
	_check_geometry(q, kpl, "labirinto")
	_check_interaction(q, "labirinto")
	if kpl != null:
		var want_l := Game.floor_label(Game.current_floor())
		q._check("labirinto: visor mostra o andar da cabine ('%s')" % want_l, str(kpl.call("visor_text")) == want_l, str(kpl.call("visor_text")))
	else:
		q._check("labirinto: visor mostra o andar da cabine", false, "sem painel novo")
	await _pose_pack(q, "kp_labirinto")
	q.main.hud.visible = true
	q.main.vhs.visible = true
	q.main.world.open_elevator()
	await q._w(1.5)
	await _stand_at_panel(q)
	var prompt_l := str(q.main.player.current_prompt)
	q._check("labirinto: prompt do painel aparece no escuro", prompt_l.to_upper().contains("PAINEL"), prompt_l)
	await q._shot("kp_jogador_labirinto")
	q.main.player.teleport(q.main.world.elevator_center_point() + Vector3(0, 0.05, 0), PI)
	await q._w(0.3)
