extends RefCounted
## Fase "elevador_softblock" (a11_elevador) — regra do autor (20/12):
## o elevador do labirinto só desaparece atrás do jogador quando o labirinto em
## que ele está é o andar da missão ativa; em qualquer outro andar (ou sem
## missão ativa, ou missão daquele andar já cumprida) o elevador permanece — e,
## se já tinha sumido quando a missão muda de andar, ele volta ao vão. Assim o
## jogador nunca fica sem a saída do andar (soft block).
## Rode com: bash C:/dm-work/agents/tools/qa_slot.sh t11 elevador_softblock

const Missions := preload("res://scripts/missions.gd")
const ELEV_X := 43.0
const ELEV_Z := 58.0


## Longe (7 m) e de costas para o elevador: é a condição do sumiço.
static func _pose_away(q, ev: Node3D) -> void:
	q.main.player.teleport(ev.global_position + Vector3(0.0, 0.05, -7.0), 0.0)
	q.main.player.set_pitch(0.0)


## Interato existe, está ligado e tem prompt (o E aparece mirando).
static func _area_enabled(q, id: String) -> bool:
	var a: Area3D = q._area(id)
	if a == null or not a.has_meta("interaction"):
		return false
	var d: Dictionary = a.get_meta("interaction")
	return bool(d.get("enabled", false)) and str(d.get("prompt", "")) != ""


static func run(q) -> void:
	Game.story_bypass = false
	Game.save_disabled = true
	q.main.debug_noai = true
	var main = q.main

	# ---------------------------------------------------------------- (a)
	# Labirinto do andar 1 = andar da missão ativa ("bilhete", andar 1).
	Game.new_run(20261240)
	Game.add_item("mapa")
	Game.set_flag("map_taken", true)
	Game.set_flag("elevator_used", true)
	Game.run["floor"] = 1
	Game.run["elevator_floor"] = 1
	Game.run["maze_floor"] = 1
	main._load_location("labirinto", "", false)
	await q._w(1.2)
	q._connect_player()
	var ev_a := main.world.find_child("Elevator", true, false) as Node3D
	q._check("(a) labirinto do andar 1 tem elevador na chegada", ev_a != null and not bool(Game.get_flag("elevator_disappeared", false)), "elevator=%s" % str(ev_a != null))
	q._check("(a) a missão ativa é do andar do labirinto (1)", Missions.active_floor() == 1 and int(Game.run.get("maze_floor", -2)) == 1, "mission_floor=%d maze_floor=%d" % [Missions.active_floor(), int(Game.run.get("maze_floor", -2))])
	if ev_a != null:
		await _pose_away(q, ev_a)
		await q._w(1.0)
	var sumiu := bool(Game.get_flag("elevator_disappeared", false)) and main.world.find_child("Elevator", true, false) == null and bool(main.world.call("is_elevator_sealed"))
	q._check("(a) no andar da missão o elevador SOME atrás do jogador", sumiu, "flag=%s sealed=%s" % [str(Game.get_flag("elevator_disappeared", false)), str(main.world.call("is_elevator_sealed"))])
	q._check("(a) o vão virou parede e não sobrou interato do elevador", main.world.find_child("ElevatorSeal", true, false) != null and q._area("elevator") == null and q._area("elevator_pad") == null and q._area("elevator_panel") == null, "")
	# captura (a): dentro do saguão do elevador (célula da entrada, 0,7 m do
	# vão), de frente para a parede que fechou o vão, sob a luz da entrada —
	# sem elevador, sem placa e sem prompt de interação. A segunda captura é
	# a mesma pose com a visão noturna do jogo (F) para ler a parede.
	main.player.teleport(Vector3(ELEV_X, 0.05, 56.9), PI)
	main.player.set_pitch(0.0)
	await q._w(0.8)
	await q._shot("a_andar_da_missao_elevador_sumiu")
	main.player.set_night_vision(true)
	await q._w(0.6)
	await q._shot("a_andar_da_missao_elevador_sumiu_nv")
	main.player.set_night_vision(false)
	await q._w(0.2)

	# ---------------------------------------------------------------- (b)
	# Labirinto do andar 2 com a missão ativa ainda no andar 1.
	Game.new_run(20261241)
	Game.add_item("mapa")
	Game.set_flag("map_taken", true)
	Game.set_flag("elevator_used", true)
	Game.run["floor"] = 2
	Game.run["elevator_floor"] = 2
	Game.run["maze_floor"] = 2
	main._load_location("labirinto", "", false)
	await q._w(1.2)
	q._connect_player()
	var ev_b := main.world.find_child("Elevator", true, false) as Node3D
	q._check("(b) labirinto do andar 2 (missão ativa é do andar 1) tem elevador", ev_b != null and Missions.active_floor() == 1, "elevator=%s mission_floor=%d" % [str(ev_b != null), Missions.active_floor()])
	if ev_b != null:
		await _pose_away(q, ev_b)
		await q._w(1.2)
	q._check("(b) em outro andar o elevador PERMANECE (não some)", main.world.find_child("Elevator", true, false) != null and not bool(Game.get_flag("elevator_disappeared", false)) and not bool(main.world.call("is_elevator_sealed")) and main.world.find_child("ElevatorSeal", true, false) == null, "flag=%s" % str(Game.get_flag("elevator_disappeared", false)))
	if ev_b != null:
		main.player.teleport(ev_b.global_position + Vector3(0.0, 0.05, -5.2), PI)
		main.player.set_pitch(0.02)
		await q._w(0.6)
		await q._shot("b_outro_andar_elevador_permanece")
	# o painel funciona: E no elevador abre as portas; E no painel interno abre o seletor
	q._check("(b) interatos do elevador e do painel estão ligados", _area_enabled(q, "elevator") and _area_enabled(q, "elevator_pad") and _area_enabled(q, "elevator_panel"), "elevator=%s pad=%s panel=%s" % [str(_area_enabled(q, "elevator")), str(_area_enabled(q, "elevator_pad")), str(_area_enabled(q, "elevator_panel"))])
	await q._use_id("elevator", "ABRIR ELEVADOR")
	await q._w(1.3)
	q._check("(b) painel do elevador responde: portas abrem", bool(main.world.get("_elevator_open")), "open=%s" % str(main.world.get("_elevator_open")))
	q._grid_key = ""
	await q._use_id("elevator_pad", "PAINEL")
	await q._w(0.9)
	q._check("(b) painel interno abre o seletor de andares", main.floor_panel.is_active(), "panel=%s" % str(main.floor_panel.is_active()))
	await q._shot("b_painel_funciona")
	if main.floor_panel.is_active():
		main.floor_panel.close()
	await q._w(0.5)

	# ---------------------------------------------------------------- (c)
	# Elevador sumido no andar da missão e a missão muda de andar → ele volta.
	Game.new_run(20261242)
	Game.add_item("mapa")
	Game.set_flag("map_taken", true)
	Game.set_flag("elevator_used", true)
	Game.run["floor"] = 1
	Game.run["elevator_floor"] = 1
	Game.run["maze_floor"] = 1
	main._load_location("labirinto", "", false)
	await q._w(1.2)
	q._connect_player()
	var ev_c := main.world.find_child("Elevator", true, false) as Node3D
	if ev_c != null:
		await _pose_away(q, ev_c)
		await q._w(1.0)
	q._check("(c) ponto de partida: elevador sumiu no andar 1 (missão do andar 1)", bool(main.world.call("is_elevator_sealed")) and main.world.find_child("Elevator", true, false) == null, "")
	# completa a missão do andar (bilhete lido → próxima missão é do andar 2)
	Game.set_flag("office_note_read", true)
	await q._w(0.8)
	var ev_c2 := main.world.find_child("Elevator", true, false) as Node3D
	var voltou := ev_c2 != null and not bool(main.world.call("is_elevator_sealed")) and main.world.find_child("ElevatorSeal", true, false) == null
	q._check("(c) missão mudou de andar (1 → 2): o elevador VOLTA ao vão", Missions.active_floor() == 2 and voltou, "mission_floor=%d elevator=%s sealed=%s" % [Missions.active_floor(), str(ev_c2 != null), str(main.world.call("is_elevator_sealed"))])
	q._check("(c) a flag elevator_disappeared volta a false", not bool(Game.get_flag("elevator_disappeared", false)), "flag=%s" % str(Game.get_flag("elevator_disappeared", false)))
	q._check("(c) o elevador que voltou tem os interatos de novo (portas e painel)", _area_enabled(q, "elevator") and _area_enabled(q, "elevator_pad") and _area_enabled(q, "elevator_panel"), "")
	main.player.teleport(Vector3(ELEV_X, 0.05, 52.0), PI)
	main.player.set_pitch(0.02)
	await q._w(0.8)
	await q._shot("c_missao_mudou_elevador_voltou")

	# ---------------------------------------------------------------- (d)
	# Cumprida a missão daquele andar, o elevador não some mais ali e continua
	# servindo de saída: o painel leva ao outro andar.
	await _pose_away(q, ev_c2)
	await q._w(1.2)
	q._check("(d) missão do andar cumprida: o elevador permanece (não some de novo)", main.world.find_child("Elevator", true, false) != null and not bool(Game.get_flag("elevator_disappeared", false)) and not bool(main.world.call("is_elevator_sealed")), "flag=%s" % str(Game.get_flag("elevator_disappeared", false)))
	await q._ride_elevator(2, "labirinto")
	q._check("(d) pelo elevador devolvido dá para viajar (andar 1 → andar 2)", q._loc() == "labirinto" and Game.current_floor() == 2, "%s floor=%d" % [q._loc(), Game.current_floor()])
	await q._w(0.6)
	await q._shot("d_elevador_devolvido_leva_ao_andar_2")

	# ---------------------------------------------------------------- (e)
	# a22 (respawn) + regra do elevador: com o elevador sumido no andar da
	# missão, morrer devolve o jogador à sala do último save (Escritório) e a
	# flag do mundo antigo não sobrevive; saindo da sala para o labirinto o
	# elevador está de volta (nada de soft block), o painel viaja de novo e,
	# chegando pelo elevador no andar da missão, a regra volta a valer;
	# cumprida a missão daquele andar, o elevador volta outra vez.
	Game.story_bypass = false
	Game.save_disabled = false
	q.main.debug_noai = false
	Game.delete_save()
	Game.new_run(20261243)
	Game.add_item("mapa")
	Game.set_flag("map_taken", true)
	Game.set_flag("elevator_used", true)
	Game.set_flag("office_note_read", true)
	Game.set_flag("location", "escritorio")
	Game.run["floor"] = 1
	Game.run["elevator_floor"] = 1
	Game.run["maze_floor"] = 1
	Game.record_objective_save()
	q._check("(e) save no Escritório com a missão dos Achados (andar 2) ativa", Game.run_saves.size() >= 1 and Missions.active_floor() == 2 and str(Game.last_save_room()) == "escritorio", "saves=%d mission_floor=%d room=%s" % [Game.run_saves.size(), Missions.active_floor(), str(Game.last_save_room())])
	main._load_location("labirinto", "escritorio", false)
	await q._w(1.2)
	q._connect_player()
	main._clear_ai()
	await q._w(0.5)
	await q._ride_elevator(2, "labirinto")
	await q._wait_control(3.0)
	await q._w(0.8)
	var ev_e := main.world.find_child("Elevator", true, false) as Node3D
	if ev_e != null:
		await _pose_away(q, ev_e)
		await q._w(1.0)
	q._check("(e) chegando pelo elevador no andar da missão (2), o elevador SOME", Missions.active_floor() == 2 and int(Game.run.get("maze_floor", -2)) == 2 and bool(main.world.call("is_elevator_sealed")) and main.world.find_child("Elevator", true, false) == null, "mission_floor=%d maze_floor=%d sealed=%s" % [Missions.active_floor(), int(Game.run.get("maze_floor", -2)), str(bool(main.world.call("is_elevator_sealed")))])
	# volta ao ponto de nascimento do andar (célula aberta, perto do elevador) e morre
	main.player.teleport(main.world.spawn_position, 0.0)
	await q._w(0.6)
	await q._force_death()
	var gw_e := 0.0
	while not (main.choice != null and main.choice.visible) and gw_e < 15.0:
		await q._w(0.2)
		gw_e += 0.2
	q._check("(e) morrer no labirinto com o elevador sumido abre a tela SINAL PERDIDO", main.choice != null and main.choice.visible, "t=%.1f" % gw_e)
	if main.choice != null and main.choice.visible:
		await q._w(0.5)
		await q._choose_rebobinar()
	await q._w(2.2)
	q._connect_player()
	q._check("(e) respawn do a22: renasce na sala do último save (escritório), vivo e no controle", q._loc() == "escritorio" and bool(main.player.alive) and not bool(main.player.cinematic), "loc=%s alive=%s" % [q._loc(), str(bool(main.player.alive))])
	q._check("(e) o respawn não herda a flag elevator_disappeared do mundo antigo", not bool(Game.get_flag("elevator_disappeared", false)), "flag=%s" % str(Game.get_flag("elevator_disappeared", false)))
	await q._shot("e_respawn_escritorio")
	# sai da sala pela porta: labirinto do andar 1 (a missão é do andar 2), elevador lá
	await q._exit_to_maze()
	await q._w(1.0)
	var ev_e2 := main.world.find_child("Elevator", true, false) as Node3D
	q._check("(e) depois do respawn, saindo da sala o elevador está lá (sem soft block)", q._loc() == "labirinto" and ev_e2 != null and not bool(main.world.call("is_elevator_sealed")) and not bool(Game.get_flag("elevator_disappeared", false)), "loc=%s floor=%d elevator=%s flag=%s" % [q._loc(), int(Game.current_floor()), str(ev_e2 != null), str(Game.get_flag("elevator_disappeared", false))])
	main._clear_ai()
	await q._w(0.4)
	main.player.teleport(main.world.spawn_position, 0.0)
	await q._w(0.4)
	await q._ride_elevator(2, "labirinto")
	await q._wait_control(3.0)
	await q._w(0.8)
	main._clear_ai()
	await q._w(0.3)
	var ev_e3 := main.world.find_child("Elevator", true, false) as Node3D
	if ev_e3 != null:
		await _pose_away(q, ev_e3)
		await q._w(1.0)
	q._check("(e) depois do respawn a regra volta a valer: no andar da missão o elevador some de novo", Missions.active_floor() == 2 and int(Game.current_floor()) == 2 and bool(main.world.call("is_elevator_sealed")) and main.world.find_child("Elevator", true, false) == null, "mission_floor=%d floor=%d sealed=%s" % [Missions.active_floor(), int(Game.current_floor()), str(bool(main.world.call("is_elevator_sealed")))])
	main.player.teleport(Vector3(ELEV_X, 0.05, 56.9), PI)
	main.player.set_pitch(0.0)
	await q._w(0.7)
	await q._shot("e_apos_respawn_elevador_sumiu")
	Game.set_flag("drawer_open", true)
	await q._w(0.9)
	q._check("(e) cumprida a missão do andar (2), o elevador volta e os interatos funcionam", Missions.active_floor() == 3 and main.world.find_child("Elevator", true, false) != null and not bool(main.world.call("is_elevator_sealed")) and _area_enabled(q, "elevator") and _area_enabled(q, "elevator_pad") and _area_enabled(q, "elevator_panel"), "mission_floor=%d elevator=%s" % [Missions.active_floor(), str(main.world.find_child("Elevator", true, false) != null)])
	main.player.teleport(Vector3(ELEV_X, 0.05, 52.5), PI)
	main.player.set_pitch(0.02)
	await q._w(0.7)
	await q._shot("e_missao_do_andar_cumprida_elevador_volta")
