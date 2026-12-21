extends RefCounted
## Fase "chegada_elevador" (c02_drifter_elevador) — pedido do autor (21/12):
## "Quando o Drifter começa a caçar e o jogador pega o elevador, o Drifter
## nasce no elevador com o jogador e começa a caça quando não devia."
## Regra do jogo: chegando pelo elevador num andar com sala ele nasce LONG E
## DORMANT; ruído/visão não o acordam; só o evento da sala (voltar da sala
## para o labirinto) o acorda. O B2 (-2) continua caçando na chegada.
##   bash C:/dm-work/agents/tools/qa_slot.sh e2 chegada_elevador
## Cobre: (a) chegada real de elevador (corredor → andar 1, jogador na cabine,
## portas abertas): existe, DORMANT, longe (linha reta, caminho e fora de
## spawn_exclude/cabine); (b) ruído forte + sinal de visão + andar para fora da
## cabine: continua DORMANT; (c) _load_location("labirinto", "escritorio")
## acorda (state != DORMANT); (d) caçando, pega o elevador e viaja para o andar
## 2: no destino DORMANT, longe, ruído não acorda e a trilha não vira "chase".

const State := ElePresence.State


static func _dist_flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func _in_rect(p: Vector3, rects: Array) -> bool:
	for r in rects:
		if r is Array and (r as Array).size() == 4:
			if p.x >= float(r[0]) and p.x <= float(r[2]) and p.z >= float(r[1]) and p.z <= float(r[3]):
				return true
	return false


## Distância de caminho (BFS da grade do Drifter) do jogador até a célula dele.
## -1 = grade ainda não construída; -2 = célula dele inalcançável.
static func _path_dist(ele, player_pos: Vector3) -> float:
	var nav: Variant = ele.get("_nav")
	if nav == null or not bool(nav.built):
		return -1.0
	var dist: Dictionary = nav.path_distances(player_pos)
	var cell: Vector2i = nav.world_to_cell(ele.global_position)
	if dist.has(cell):
		return float(dist[cell])
	return -2.0


static func _far_checks(q, ele, tag: String) -> void:
	var main = q.main
	var ppos: Vector3 = main.player.global_position
	var epos: Vector3 = ele.global_position
	var euclid := _dist_flat(ppos, epos)
	var excl: Array = ele.config.get("spawn_exclude", [])
	var emin := float(ele.config.get("spawn_min_euclid", 12.0))
	var dmin := float(ele.config.get("spawn_min_path", 0.0))
	var pd := _path_dist(ele, ppos)
	var center: Vector3 = main.world.elevator_center_point()
	var d_elev := _dist_flat(epos, center) if center != Vector3.ZERO else -1.0
	q._check("%s Drifter está longe do jogador em linha reta (>= spawn_min_euclid %.1f m)" % [tag, emin], euclid >= emin, "linha reta=%.2f m (ele em %.1f, %.1f)" % [euclid, epos.x, epos.z])
	q._check("%s Drifter está fora do retângulo do elevador (spawn_exclude)" % tag, not _in_rect(epos, excl), "ele=(%.1f, %.1f) excl=%s" % [epos.x, epos.z, str(excl)])
	q._check("%s Drifter não está na cabine nem colado no elevador (>= 6 m do centro)" % tag, d_elev < 0.0 or d_elev >= 6.0, "dist_elevador=%.2f m" % d_elev)
	q._check("%s distância de caminho na grade até o jogador >= spawn_min_path (%.1f m)" % [tag, dmin], pd >= dmin - 0.01, "path=%.2f m" % pd)


static func _dormant_checks(q, ele, tag: String, expect_activated := false) -> void:
	q._check("%s Drifter está DORMANT" % tag, int(ele.state) == State.DORMANT, "state=%d" % int(ele.state))
	q._check("%s Drifter não está ativado (activated=false)" % tag, bool(ele.activated) == expect_activated, "activated=%s" % str(bool(ele.activated)))
	q._check("%s Drifter adormecido está invisível" % tag, not bool(ele.visible), "visible=%s" % str(bool(ele.visible)))


static func run(q) -> void:
	Game.story_bypass = false
	Game.save_disabled = true
	q.main.debug_noai = false
	Game.new_run(20261401)
	q.main._load_location("corredor", "", false)
	await q._w(1.2)
	q._connect_player()
	var main = q.main
	var player = main.player
	await q._use_id("map_board", "MAPA")
	await q._close_modals()
	# Drifter só existe depois do objetivo do Escritório (office_note_read).
	Game.set_flag("office_note_read", true)
	Game.set_flag("elevator_used", true)

	# ------------------------------------------------------------------ (a)
	# Chegada pelo caminho real do jogador: corredor → elevador → andar 1.
	await q._ride_elevator(1, "labirinto")
	await q._w(1.0)
	q._connect_player()
	player = main.player
	var doors_open := bool(main.world.get("_elevator_open"))
	var center: Vector3 = main.world.elevator_center_point()
	var d_cab := _dist_flat(main.player.global_position, center)
	q._check("(a) chegou ao labirinto do andar 1 pelo elevador, portas abertas e jogador na cabine",
		q._loc() == "labirinto" and int(Game.current_floor()) == 1 and int(Game.run.get("maze_floor", -2)) == 1 and doors_open and d_cab <= 2.2,
		"loc=%s floor=%d maze_floor=%d open=%s dist_cab=%.2f" % [q._loc(), int(Game.current_floor()), int(Game.run.get("maze_floor", -2)), str(doors_open), d_cab])
	var ele = main.ele
	if not q._check("(a) Drifter existe no labirinto ao chegar pelo elevador", ele != null and is_instance_valid(ele), "ele=%s" % str(ele != null)):
		return
	_dormant_checks(q, ele, "(a)")
	_far_checks(q, ele, "(a)")
	# captura: ainda na cabine, olhando para as portas abertas (sem Drifter)
	main.player.teleport(Vector3(center.x, 0.05, center.z), 0.0)
	main.player.set_pitch(0.0)
	await q._w(0.5)
	await q._shot("a_chegada_elevador_dormant_longe")

	# ------------------------------------------------------------------ (b)
	# Ruído forte, sinal de visão (o mesmo que o _scan emite) e o jogador
	# andando para fora da cabine: o Drifter adormecido não pode acordar.
	main.threat.emit_noise(main.player.global_position, 1.0)
	await q._w(0.15)
	q._check("(b) ruído forte no ouvido NÃO acorda o Drifter adormecido", int(ele.state) == State.DORMANT and not bool(ele.activated), "state=%d activated=%s" % [int(ele.state), str(bool(ele.activated))])
	main.threat.report_sight()
	await q._w(0.15)
	q._check("(b) sinal de visão (saw_player) NÃO acorda o Drifter adormecido", int(ele.state) == State.DORMANT and not bool(ele.activated), "state=%d activated=%s" % [int(ele.state), str(bool(ele.activated))])
	var out_pos: Vector3 = main.world.spawn_position
	var wres: String = await q._walk_to(Vector3(out_pos.x, 0.05, out_pos.z), true, 12.0)
	await q._w(1.0)
	q._connect_player()
	ele = main.ele
	var d_out := _dist_flat(main.player.global_position, main.world.elevator_center_point())
	q._check("(b) o jogador saiu da cabine andando (saiu do elevador)", wres == "ok" and d_out >= 1.8, "walk=%s dist_cab=%.2f m" % [wres, d_out])
	if ele != null and is_instance_valid(ele):
		q._check("(b) andar para fora da cabine (ruído de passo) NÃO acorda o Drifter", int(ele.state) == State.DORMANT and not bool(ele.activated), "state=%d activated=%s" % [int(ele.state), str(bool(ele.activated))])
		q._check("(b) a trilha de caça não toca com o Drifter adormecido", str(Music.state) != "chase" and int(ele.threat_level()) == 0, "music=%s threat=%d" % [str(Music.state), int(ele.threat_level())])
	main.threat.emit_noise(main.player.global_position, 1.0)
	await q._w(0.4)
	ele = main.ele
	if ele != null and is_instance_valid(ele):
		q._check("(b) ruído forte do lado de fora da cabine continua sem acordar", int(ele.state) == State.DORMANT and not bool(ele.activated), "state=%d activated=%s" % [int(ele.state), str(bool(ele.activated))])
	await q._shot("b_fora_da_cabine_continua_dormant")

	# ------------------------------------------------------------------ (c)
	# Voltar da sala para o labirinto é o que acorda (evento labirinto_ativar).
	main._load_location("labirinto", "escritorio", false)
	await q._w(1.2)
	q._connect_player()
	ele = main.ele
	var st_c := int(ele.state) if ele != null and is_instance_valid(ele) else -1
	q._check("(c) voltar da sala (escritorio) para o labirinto acorda o Drifter", ele != null and is_instance_valid(ele) and st_c != State.DORMANT and st_c != -1 and bool(ele.activated), "state=%d activated=%s" % [st_c, str(bool(ele.activated) if ele != null and is_instance_valid(ele) else false)])
	if ele == null or not is_instance_valid(ele):
		return

	# ------------------------------------------------------------------ (d)
	# Caso do relato: Drifter caçando, o jogador pega o elevador e viaja.
	# Fica perto do elevador (na frente das portas) para pegar o elevador sem
	# atravessar o labirinto caçado; depois ativa a caçada e viaja ao andar 2.
	main.player.teleport(Vector3(out_pos.x, 0.05, out_pos.z), 0.0)
	await q._w(0.3)
	ele.activate("chase")
	await q._w(0.4)
	var st_hunt := int(ele.state)
	q._check("(d) Drifter caçando antes de pegar o elevador (CHASE ou STALK)", st_hunt == State.CHASE or st_hunt == State.STALK, "state=%d" % st_hunt)
	await q._ride_elevator(2, "labirinto")
	await q._w(1.0)
	q._connect_player()
	q._check("(d) viajou caçando para o labirinto do andar 2", q._loc() == "labirinto" and int(Game.current_floor()) == 2 and int(Game.run.get("maze_floor", -2)) == 2, "loc=%s floor=%d maze_floor=%d" % [q._loc(), int(Game.current_floor()), int(Game.run.get("maze_floor", -2))])
	var ele_d = main.ele
	if not q._check("(d) no destino o Drifter existe", ele_d != null and is_instance_valid(ele_d), "ele=%s" % str(ele_d != null)):
		return
	_dormant_checks(q, ele_d, "(d)")
	_far_checks(q, ele_d, "(d)")
	# ruído do jogador na cabine do andar novo: continua adormecido
	main.threat.emit_noise(main.player.global_position, 1.0)
	await q._w(0.2)
	main.threat.report_sight()
	await q._w(0.2)
	ele_d = main.ele
	q._check("(d) ruído e visão no andar novo NÃO acordam o Drifter", ele_d != null and is_instance_valid(ele_d) and int(ele_d.state) == State.DORMANT and not bool(ele_d.activated), "state=%d" % (int(ele_d.state) if ele_d != null and is_instance_valid(ele_d) else -1))
	# trilha: 2,5 s sem nunca virar "chase" e com threat_level 0
	var chase_seen := false
	var tl_max := 0
	var t := 0.0
	while t < 2.5:
		await q._w(0.25)
		t += 0.25
		if str(Music.state) == "chase":
			chase_seen = true
		if ele_d != null and is_instance_valid(ele_d):
			tl_max = maxi(tl_max, int(ele_d.threat_level()))
	q._check("(d) a trilha de caça NÃO toca na chegada (Music.state != chase)", not chase_seen, "music=%s" % str(Music.state))
	q._check("(d) threat_level do Drifter adormecido no destino é 0", tl_max == 0, "max=%d" % tl_max)
	var center_d: Vector3 = main.world.elevator_center_point()
	main.player.teleport(Vector3(center_d.x, 0.05, center_d.z), 0.0)
	main.player.set_pitch(0.0)
	await q._w(0.5)
	await q._shot("d_andar_2_dormant_longe")

	# deixa o mundo em paz para as fases seguintes
	main._clear_ai()
