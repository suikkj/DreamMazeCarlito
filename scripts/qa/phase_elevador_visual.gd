extends RefCounted
## Fase "elevador_visual" (b02_elevador) — remodelação do elevador.
## Rode com:  bash C:/dm-work/agents/tools/qa_slot.sh <tag> elevador_visual
##
## Cobre a geometria nova (cabine com piso/lambri/forro/luz de teto/corrimão/
## espelho/cantoneira, portas com batente e guia, indicador de andar com setas,
## botão de chamar decorativo, luz fria da fresta) E os contratos de que o
## resto do jogo depende: medidas do vão, LiftDoorBlocker, animação das folhas
## (∓0,54 m em x, sem atravessar o batente), interatores do keypad intacto e a
## política de luz (sem estouro/mancha na captura). As capturas usam sempre as
## mesmas poses, para comparar antes/depois.

const ELEV_AT := Vector3(0.0, 0.0, -12.0)
const POSE_EXT := Vector3(0.0, 0.05, -7.0)
const POSE_EXT_YAW := 0.0
const POSE_EXT_PITCH := 0.05
const LEAF_HALF := 0.285
const LEAF_TRAVEL := 0.54
const FRAME_HALF := 1.30
const FRAME_FRONT_Z := 0.25
const COLUMN_BACK_Z := 0.03

const WANT_NODES := [
	"CabinFloor", "CabinWainscotBack", "CabinWallBack", "CabinMirror", "CabinMirrorFrame",
	"CabinHandrailL", "CabinHandrailR", "CabinCeilingPanel", "CabinLightBezel", "CabinCeilingDiffuser",
	"CabinCornerBackL", "CabinCornerBackR", "CabinCornerFrontL", "CabinCornerFrontR",
	"CabinCeilingLight", "CabinFillLight", "LeakLight", "FrameColumnL", "FrameColumnR", "FrameHeader",
	"DoorTopTrack", "FloorDisplay", "FloorDisplayGlass", "FloorDisplayLabel", "FloorDisplayArrowUp",
	"FloorDisplayArrowDown", "CallPanel", "CallButtonUp", "CallButtonDown", "Door_L", "Door_R",
	"LiftDoorBlocker",
]


static func _pose(q, pos: Vector3, yaw: float, pitch: float = 0.0, wait: float = 0.55) -> void:
	q.main.player.teleport(pos, yaw)
	q.main.player.set_pitch(pitch)
	await q._w(wait)


static func _aim_from(q, pos: Vector3, target: Vector3, wait: float = 0.55) -> void:
	q.main.player.teleport(pos, 0.0)
	await q._pframes(2)
	q._aim_at(target)
	await q._w(wait)


static func _elev(q) -> Node3D:
	return q.main.world.find_child("Elevator", true, false) as Node3D


static func _lift(q) -> Node3D:
	return q.main.world.find_child("Lift", true, false) as Node3D


static func _find(q, nm: String) -> Node:
	var l := _lift(q)
	return l.find_child(nm, true, false) if l != null else null


static func _setup_run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261250)
	Game.add_item("mapa")
	Game.set_flag("map_taken", true)
	Game.run["elevator_unlocked"] = true
	Game.run["floor"] = 0
	Game.run["elevator_floor"] = 0


## Mede o que interessa das folhas em coordenadas locais do `Lift`:
## [x do nó, borda interna (x), borda externa (|x|), frente (z máx.)]
static func _leaf_metrics(leaf: Node3D) -> Dictionary:
	var lx: float = leaf.position.x
	var sgn := 1.0 if lx >= 0.0 else -1.0
	return {
		"x": lx,
		"inner": absf(lx) - LEAF_HALF,
		"outer": absf(lx) + LEAF_HALF,
		"front_z": leaf.position.z + 0.02,
		"back_z": leaf.position.z - 0.02,
		"sgn": sgn,
	}


## Mesma prova do `--elevator-test` (esfera de 0,16 m no layer 1).
static func _probe_all(q) -> Dictionary:
	var w = q.main.world
	var point: Vector3 = w.elevator_probe_point()
	var out := {}
	out["point"] = q.main._elevator_probe(point)
	out["back"] = q.main._elevator_probe(w.elevator_back_point())
	out["side"] = q.main._elevator_probe(w.elevator_side_point())
	out["center"] = q.main._elevator_probe(w.elevator_center_point())
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.70
	out["cap_center"] = q.main._elevator_probe_shape(w.elevator_center_point() + Vector3(0, -0.28, 0), cap)
	out["cap_threshold"] = q.main._elevator_probe_shape(w.elevator_threshold_point() + Vector3(0, -0.28, 0), cap)
	var wall_ok := true
	var walls: Array = w.elevator_wall_points()
	for wp in walls:
		if not q.main._elevator_probe(wp):
			wall_ok = false
	out["walls"] = walls.size() == 3 and wall_ok
	return out


static func _area_meta(q, id: String) -> Dictionary:
	var a: Area3D = q._area(id)
	if a == null or not a.has_meta("interaction"):
		return {}
	return a.get_meta("interaction")


static func run(q) -> void:
	_setup_run(q)
	q.main._load_location("corredor", "", false)
	await q._w(1.6)
	q._connect_player()
	var world = q.main.world
	var ev := _elev(q)
	var lift := _lift(q)
	q._check("corredor carregou com o elevador (Elevator + Lift)", q.main.current_location == "corredor" and ev != null and lift != null, "loc=%s" % q.main.current_location)
	if ev == null or lift == null:
		return

	# ================================================================ 1) peças novas
	var missing: Array[String] = []
	for nm in WANT_NODES:
		if lift == null or lift.find_child(nm, true, false) == null:
			missing.append(str(nm))
	q._check("elevador tem todas as peças novas (cabine, batente, portas, indicador, botões, luzes)", missing.is_empty(), "faltando=%s" % str(missing))

	# ================================================================ 2) contratos (fechado)
	var dl: Node3D = lift.find_child("Door_L", true, false) as Node3D
	var dr: Node3D = lift.find_child("Door_R", true, false) as Node3D
	q._check("Door_L/Door_R existem e são os nós animados por _lift_left/_lift_right", dl != null and dr != null and world.get("_lift_left") == dl and world.get("_lift_right") == dr, "")
	var ml := _leaf_metrics(dl)
	var mr := _leaf_metrics(dr)
	q._check("portas fechadas: folhas em x = ∓0,285 e sem fresta no centro", absf(float(ml["x"]) + LEAF_HALF) < 0.006 and absf(float(mr["x"]) - LEAF_HALF) < 0.006 and float(ml["inner"]) < 0.012 and float(mr["inner"]) < 0.012, "L=%.3f R=%.3f innerL=%.3f innerR=%.3f" % [ml["x"], mr["x"], ml["inner"], mr["inner"]])
	q._check("folhas recuadas atrás do batente (frente z ≤ 0,025 < 0,23)", float(ml["front_z"]) <= 0.026 and float(mr["front_z"]) <= 0.026 and float(ml["front_z"]) < COLUMN_BACK_Z and float(mr["front_z"]) < COLUMN_BACK_Z, "zL=%.3f zR=%.3f" % [ml["front_z"], mr["front_z"]])
	var closed := _probe_all(q)
	q._check("fechado: blocker segura a porta (probe central bate) e a cápsula na soleira não passa", bool(closed["point"]) and bool(closed["cap_threshold"]), "point=%s cap_thr=%s" % [str(closed["point"]), str(closed["cap_threshold"])])
	q._check("fechado: fundo e lateral da cabine colidem; centro livre; parede ao redor (3 pontos) colide", bool(closed["back"]) and bool(closed["side"]) and not bool(closed["center"]) and not bool(closed["cap_center"]) and bool(closed["walls"]), "back=%s side=%s center=%s cap=%s walls=%s" % [str(closed["back"]), str(closed["side"]), str(closed["center"]), str(closed["cap_center"]), str(closed["walls"])])
	var blocker := lift.find_child("LiftDoorBlocker", true, false) as StaticBody3D
	var bshape := world.get("_lift_blocker_shape") as CollisionShape3D
	q._check("LiftDoorBlocker existe (StaticBody3D, layer 1) e começa ativo", blocker != null and blocker.collision_layer == 1 and bshape != null and not bshape.disabled, "")

	# ================================================================ 3) interatores e keypad (b01)
	var me := _area_meta(q, "elevator")
	var mp := _area_meta(q, "elevator_panel")
	var md := _area_meta(q, "elevator_pad")
	q._check("interatores elevator / elevator_panel / elevator_pad com os mesmos prompts e ligados", str(me.get("prompt", "")) == "ABRIR ELEVADOR" and bool(me.get("enabled", false)) and str(mp.get("prompt", "")) == "APERTAR O PAINEL" and bool(mp.get("enabled", false)) and str(md.get("prompt", "")) == "USAR O PAINEL INTERNO" and bool(md.get("enabled", false)) and me.get("on_use") is Callable and mp.get("on_use") is Callable and md.get("on_use") is Callable, "e='%s' p='%s' pad='%s'" % [str(me.get("prompt", "")), str(mp.get("prompt", "")), str(md.get("prompt", ""))])
	var pad_area := q._area("elevator_pad") as Area3D
	var pad_ok := pad_area != null and pad_area.position.distance_to(ELEV_AT + Vector3(0.64, 1.28, -1.29)) < 0.01
	q._check("área do keypad intacta no lugar (0,64 · 1,28 · -1,29 local, 0,62×0,94×0,42)", pad_ok and pad_area.get_child(0) is CollisionShape3D and absf(((pad_area.get_child(0) as CollisionShape3D).shape as BoxShape3D).size.x - 0.62) < 0.001, "pos=%s" % (str(pad_area.position) if pad_area != null else "nulo"))
	var kpn := ev.find_child("ElevatorKeypad", true, false)
	var has_andares := false
	var key_caps := 0
	var keypad_display := false
	if kpn != null:
		keypad_display = str(kpn.call("visor_text")) == "00"
		for l in kpn.find_children("KeyLegend_*", "Label3D", true, false):
			key_caps += 1
		for l in kpn.find_children("*", "Label3D", true, false):
			if (l as Label3D).text == "ANDARES":
				has_andares = true
	q._check("keypad interno é o do b01 (nó ElevatorKeypad: chapa 'ANDARES', 12 teclas numeradas, visor '00' no corredor)", kpn != null and has_andares and key_caps == 12 and keypad_display, "node=%s andares=%s teclas=%d visor=%s" % [str(kpn != null), str(has_andares), key_caps, str(keypad_display)])

	# ================================================================ 4) indicador de andar e peças
	var fl := lift.find_child("FloorDisplayLabel", true, false) as Label3D
	q._check("indicador de andar acima da porta mostra o andar ('00' no corredor), grande e âmbar", fl != null and fl.text == "00" and fl.font_size >= 48 and fl.pixel_size >= 0.0020 and fl.position.y > 2.20 and fl.modulate.r > 0.8 and fl.modulate.g < 0.8, ("texto='%s' fonte=%d px=%.4f y=%.2f" % [fl.text, fl.font_size, fl.pixel_size, fl.position.y]) if fl != null else "nulo")
	var a_up := lift.find_child("FloorDisplayArrowUp", true, false) as MeshInstance3D
	var a_dn := lift.find_child("FloorDisplayArrowDown", true, false) as MeshInstance3D
	q._check("display tem as duas setas (PrismMesh ▲▼) e o visor de vidro", a_up != null and a_dn != null and a_up.mesh is PrismMesh and a_dn.mesh is PrismMesh and absf(a_dn.rotation.z - PI) < 0.01 and lift.find_child("FloorDisplayGlass", true, false) != null, "")
	var rail_l := lift.find_child("CabinHandrailL", true, false) as MeshInstance3D
	var rail_r := lift.find_child("CabinHandrailR", true, false) as MeshInstance3D
	q._check("corrimão cilíndrico cromado nas duas laterais (CylinderMesh, y≈0,93, 1,22 m)", rail_l != null and rail_r != null and rail_l.mesh is CylinderMesh and rail_r.mesh is CylinderMesh and absf(rail_l.position.y - 0.93) < 0.02 and absf((rail_l.mesh as CylinderMesh).height - 1.22) < 0.02 and rail_l.position.x < -0.9 and rail_r.position.x > 0.9, "")
	var mir := lift.find_child("CabinMirror", true, false) as MeshInstance3D
	var mm := (mir.get_active_material(0) as StandardMaterial3D) if mir != null else null
	q._check("espelho é material metálico escuro refletivo (metallic ≥ 0,7, roughness ≤ 0,15), sem SSR", mm != null and mm.metallic >= 0.7 and mm.roughness <= 0.15 and mm.albedo_color.r < 0.5, ("metallic=%.2f rough=%.2f" % [mm.metallic, mm.roughness]) if mm != null else "nulo")
	var floor_mi := lift.find_child("CabinFloor", true, false) as MeshInstance3D
	var fm := (floor_mi.get_active_material(0) as StandardMaterial3D) if floor_mi != null else null
	q._check("piso da cabine com textura de desgaste (ruído no albedo) e topo em y≈0,01", fm != null and fm.albedo_texture != null and absf(floor_mi.position.y - 0.006) < 0.002, "")
	var wains := lift.find_child("CabinWainscotBack", true, false) as MeshInstance3D
	var wm := (wains.get_active_material(0) as StandardMaterial3D) if wains != null else null
	q._check("lambri de madeira escura no fundo (textura de madeira, tom quente e escuro)", wm != null and wm.albedo_texture != null and wm.albedo_color.r > wm.albedo_color.b * 1.4 and wm.albedo_color.v < 0.75, ("tinta=%s" % str(wm.albedo_color)) if wm != null else "nulo")
	var diff := lift.find_child("CabinCeilingDiffuser", true, false) as MeshInstance3D
	var dm := (diff.get_active_material(0) as StandardMaterial3D) if diff != null else null
	q._check("luz de teto: difusor emissivo embutido no forro + SpotLight3D da cabine sem sombra", dm != null and dm.emission_enabled and lift.find_child("CabinCeilingLight", true, false) is SpotLight3D and not (lift.find_child("CabinCeilingLight", true, false) as SpotLight3D).shadow_enabled, "")
	var call_up := lift.find_child("CallButtonUp", true, false) as MeshInstance3D
	var call_dn := lift.find_child("CallButtonDown", true, false) as MeshInstance3D
	q._check("botão de chamar decorativo: painel com dois botões redondos (um aceso) na coluna direita", call_up != null and call_dn != null and call_up.mesh is CylinderMesh and call_dn.mesh is CylinderMesh and call_up.position.x > 0.8 and call_up.position.z > 0.25, "")
	var fcs := []
	for n in [lift.find_child("CabinCornerBackL", true, false), lift.find_child("CabinCornerBackR", true, false), lift.find_child("CabinCornerFrontL", true, false), lift.find_child("CabinCornerFrontR", true, false)]:
		fcs.append(n != null and n is MeshInstance3D)
	q._check("cantoneiras nos quatro cantos da cabine", not fcs.has(false), "")
	# política de luz: nada de fx_* (alpha-scissor) e nenhuma luz com sombra dentro do elevador
	var fx_bad := 0
	var shadowed := 0
	for n in lift.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var mt: Material = mi.get_active_material(s)
			if mt != null and mt.resource_name.begins_with("fx_"):
				fx_bad += 1
	for n in lift.find_children("*", "Light3D", true, false):
		if (n as Light3D).shadow_enabled:
			shadowed += 1
	q._check("política de luz: nenhum material fx_* e nenhuma luz com sombra no elevador (custo baixo)", fx_bad == 0 and shadowed == 0, "fx=%d sombras=%d" % [fx_bad, shadowed])

	# ================================================================ 5) capturas (antes/depois) — fechado
	await _pose(q, POSE_EXT, POSE_EXT_YAW, POSE_EXT_PITCH)
	await q._shot("ext_fechado")
	var img_closed: Image = await q._grab_scene()
	var st_closed: Dictionary = q._luma_stats(img_closed)
	q._check("exterior fechado: legível (média ≥ 0,02), sem estouro (>0,92 ≤ 5 %%) e sem mancha clara (>5 %%)", float(st_closed["mean"]) >= 0.02 and float(st_closed["hi"]) <= 0.05 and float(st_closed["blob"]) <= 0.05, "mean=%.3f hi=%.3f blob=%.3f dark=%.2f" % [st_closed["mean"], st_closed["hi"], st_closed["blob"], st_closed["dark"]])

	# ================================================================ 6) abrir
	world.open_elevator()
	await q._w(1.5)
	var ml_o := _leaf_metrics(dl)
	var mr_o := _leaf_metrics(dr)
	q._check("aberto: cada folha correu 0,54 m para fora (x = ∓0,825)", absf(float(ml_o["x"]) + LEAF_HALF + LEAF_TRAVEL) < 0.012 and absf(float(mr_o["x"]) - LEAF_HALF - LEAF_TRAVEL) < 0.012, "L=%.3f R=%.3f" % [ml_o["x"], mr_o["x"]])
	q._check("aberto: folhas NÃO atravessam o batente (borda externa ≤ 1,28 < 1,30; continua atrás do painel)", float(ml_o["outer"]) <= FRAME_HALF - 0.02 and float(mr_o["outer"]) <= FRAME_HALF - 0.02 and float(ml_o["front_z"]) < COLUMN_BACK_Z and float(mr_o["front_z"]) < COLUMN_BACK_Z, "outerL=%.3f outerR=%.3f z=%.3f" % [ml_o["outer"], mr_o["outer"], ml_o["front_z"]])
	var opened := _probe_all(q)
	q._check("aberto: vão livre (probe central e cápsula na soleira não batem; centro livre)", not bool(opened["point"]) and not bool(opened["cap_threshold"]) and not bool(opened["center"]) and not bool(opened["cap_center"]), "point=%s cap_thr=%s center=%s" % [str(opened["point"]), str(opened["cap_threshold"]), str(opened["center"])])
	q._check("aberto: fundo, lateral e parede ao redor continuam sólidos", bool(opened["back"]) and bool(opened["side"]) and bool(opened["walls"]), "")
	q._check("aberto: LiftDoorBlocker desativado", bool((world.get("_lift_blocker_shape") as CollisionShape3D).disabled), "")
	var leak := world.get("_lift_leak_light") as OmniLight3D
	q._check("luz fria da fresta (LeakLight) acende junto com a abertura (energia ≥ 0,6)", leak != null and is_instance_valid(leak) and leak.light_energy >= 0.6 and leak.light_color.g > leak.light_color.r, ("energia=%.2f" % leak.light_energy) if leak != null else "nula")
	await q._shot("ext_aberto")
	var img_open: Image = await q._grab_scene()
	var st_open: Dictionary = q._luma_stats(img_open)
	q._check("exterior aberto: cabine acesa sem estourar (hi ≤ 6 %%, mancha ≤ 5 %%)", float(st_open["hi"]) <= 0.06 and float(st_open["blob"]) <= 0.05 and float(st_open["mean"]) >= 0.02, "mean=%.3f hi=%.3f blob=%.3f" % [st_open["mean"], st_open["hi"], st_open["blob"]])

	# ================================================================ 7) interior da cabine
	await _aim_from(q, Vector3(-0.56, 0.05, -12.36), Vector3(0.42, 1.20, -13.42))
	await q._shot("int_cabine")
	var img_in: Image = await q._grab_scene()
	var st_in: Dictionary = q._luma_stats(img_in)
	q._check("interior da cabine legível (média ≥ 0,03; esmagado ≤ 92 %%)", float(st_in["mean"]) >= 0.03 and float(st_in["dark"]) <= 0.92, "mean=%.3f dark=%.2f hi=%.3f" % [st_in["mean"], st_in["dark"], st_in["hi"]])
	await _aim_from(q, Vector3(-0.25, 0.05, -13.20), Vector3(0.05, 1.15, -12.0))
	await q._shot("int_porta")

	# ================================================================ 8) fechar
	world.close_elevator()
	await q._w(1.5)
	var ml_c := _leaf_metrics(dl)
	var mr_c := _leaf_metrics(dr)
	q._check("fechado de novo: folhas voltam a x = ∓0,285", absf(float(ml_c["x"]) + LEAF_HALF) < 0.008 and absf(float(mr_c["x"]) - LEAF_HALF) < 0.008, "L=%.3f R=%.3f" % [ml_c["x"], mr_c["x"]])
	var reclosed := _probe_all(q)
	q._check("fechado de novo: blocker volta a segurar a porta e desliga a luz da fresta", bool(reclosed["point"]) and bool(reclosed["cap_threshold"]) and not bool((world.get("_lift_blocker_shape") as CollisionShape3D).disabled) and leak != null and leak.light_energy <= 0.05, "point=%s leak=%.2f" % [str(reclosed["point"]), leak.light_energy if leak != null else -1.0])

	# ================================================================ 9) noturno (visão noturna) — fechado
	await _pose(q, POSE_EXT, POSE_EXT_YAW, POSE_EXT_PITCH)
	q.main.player.set_night_vision(true)
	await q._w(0.7)
	await q._shot("ext_fechado_noturno")
	q.main.player.set_night_vision(false)
	await q._w(0.3)

	# ================================================================ 10) labirinto (yaw = PI, outra sala)
	Game.run["floor"] = 2
	Game.run["elevator_floor"] = 2
	Game.run["maze_floor"] = 2
	q.main._load_location("labirinto", "", false)
	await q._w(1.4)
	# spawn do labirinto é (43, 0,05, 56,4) na célula do elevador; 55,2 fica atrás da parede
	q.main.player.teleport(Vector3(43.0, 0.05, 56.3), PI)
	q.main.player.set_pitch(0.04)
	await q._w(0.7)
	var ev_lab := _elev(q)
	var lab_lbl := (ev_lab.find_child("FloorDisplayLabel", true, false) as Label3D) if ev_lab != null else null
	q._check("labirinto: elevador existe com yaw=PI e o indicador mostra o andar ('B2')", ev_lab != null and lab_lbl != null and lab_lbl.text == "B2", ("texto='%s'" % lab_lbl.text) if lab_lbl != null else "sem elevador")
	var lab_closed := _probe_all(q)
	q._check("labirinto: medidas do vão valem giradas (fechado: blocker bate; fundo/lateral/parede colidem; centro livre)", bool(lab_closed["point"]) and bool(lab_closed["back"]) and bool(lab_closed["side"]) and not bool(lab_closed["center"]) and bool(lab_closed["walls"]), "point=%s back=%s side=%s center=%s walls=%s" % [str(lab_closed["point"]), str(lab_closed["back"]), str(lab_closed["side"]), str(lab_closed["center"]), str(lab_closed["walls"])])
	await q._shot("lab_elevador_fechado")
	q.main.world.open_elevator()
	await q._w(1.4)
	var lab_open := _probe_all(q)
	q._check("labirinto: abrir libera o vão (probe e cápsula na soleira livres)", not bool(lab_open["point"]) and not bool(lab_open["cap_threshold"]) and not bool(lab_open["center"]), "point=%s cap_thr=%s" % [str(lab_open["point"]), str(lab_open["cap_threshold"])])
	await q._shot("lab_elevador_aberto")
	q.main.world.close_elevator()
	await q._w(1.3)
