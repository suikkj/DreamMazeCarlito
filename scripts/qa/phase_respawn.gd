extends RefCounted
## Fase de QA "respawn" (a22): ao morrer para o Drifter o jogador renasce na SALA
## do último save (não no elevador), sem a tela preta que só sumia ao pausar, e
## "voltar ao último ponto" na pausa leva ao mesmo lugar. Sem story_bypass.
## Rode com: bash C:/dm-work/agents/tools/qa_slot.sh <tag> respawn


## Luma média (0..255) e fração de pixels "acesos" (>20) de um PNG de captura.
## Referência do bug (08_tela_preta_apos_morte.png): luma 1,1 / brilho 0,037.
static func _luma(img_path: String) -> Array:
	var img := Image.load_from_file(img_path)
	if img == null:
		return [-1.0, 0.0]
	img.resize(64, 36, Image.INTERPOLATE_BILINEAR)
	var total := 0.0
	var bright := 0
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var v := (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) * 255.0
			total += v
			if v > 20.0:
				bright += 1
			n += 1
	return [total / maxf(1.0, float(n)), float(bright) / maxf(1.0, float(n))]


static func _death_alpha(q) -> float:
	var r: Variant = q.main.hud.get("_death")
	return (r as ColorRect).color.a if r is ColorRect else -1.0


static func run(q) -> void:
	Game.story_bypass = false
	Game.save_disabled = false
	q.main.debug_noai = false
	Game.delete_save()
	Game.new_run(20261299)
	q.main._load_location("corredor", "", false)
	await q._w(1.2)
	q._connect_player()

	# 1) Corredor: pega o mapa (primeiro objetivo) → save no corredor.
	await q._use_id("map_board", "MAPA")
	await q._close_modals()
	await q._w(0.9)
	q._check("objetivo concluído no corredor grava o 1º save", Game.run_saves.size() >= 1 and bool(Game.has_save), "saves=%d has_save=%s" % [Game.run_saves.size(), str(bool(Game.has_save))])

	# 2) Elevador até o labirinto do andar 1 → porta do Escritório.
	await q._ride_elevator(1, "labirinto")
	await q._wait_control(3.0)
	var door: Area3D = q._area_prefix("door_escritorio_")
	q._check("labirinto do andar 1 tem a porta do Escritório", door != null)
	if door == null:
		return
	await q._use_area(door, "ENTRAR", true, "porta escritorio")
	await q._wait_location("escritorio", 5.0)
	await q._wait_control(3.0)
	q._check("entrou no Escritório andando pela porta", q._loc() == "escritorio", q._loc())
	if q._loc() != "escritorio":
		return

	# 3) Escritório: lê o bilhete de Glados (missão do Escritório) → save no escritório.
	await q._use_id("glados_note", "BILHETE")
	await q._close_modals()
	await q._w(1.0)
	var last: Dictionary = {}
	if not Game.run_saves.is_empty() and Game.run_saves[Game.run_saves.size() - 1] is Dictionary:
		last = Game.run_saves[Game.run_saves.size() - 1]
	q._check("concluir a missão do Escritório grava save com a sala (escritorio, andar 1)", str(last.get("room", "")) == "escritorio" and int(last.get("floor", -99)) == 1, "room=%s floor=%s saves=%d" % [str(last.get("room", "?")), str(last.get("floor", "?")), Game.run_saves.size()])
	var api_room := str(Game.call("last_save_room")) if Game.has_method("last_save_room") else "<sem API>"
	q._check("último save aponta a sala do Escritório (last_save_room)", api_room == "escritorio", api_room)
	q._check("objetivo/itens do save: mapa no inventário, bilhete lido, missão dos Achados", Game.has_item("mapa") and bool(Game.get_flag("office_note_read", false)) and Game.current_objective().contains("GAVETA"), Game.current_objective())
	var saves_before := Game.run_saves.size()
	var step_before := Game.story_step()

	# 4) Volta ao labirinto do andar 1 pela porta e morre para o Drifter.
	await q._exit_to_maze()
	await q._wait_control(3.0)
	# item pego DEPOIS do save: tem de sumir ao renascer (estado volta ao do save)
	Game.add_item("chave_fenda")
	await q._force_death()
	var guard := 0.0
	while not (q.main.choice != null and q.main.choice.visible) and guard < 15.0:
		await q._w(0.2)
		guard += 0.2
	q._check("morte no labirinto abre a tela SINAL PERDIDO", q.main.choice != null and q.main.choice.visible, "t=%.1f" % guard)
	if q.main.choice == null or not q.main.choice.visible:
		return
	await q._shot("respawn_01_morte")
	await q._w(0.5)
	await q._choose_rebobinar()
	await q._w(2.0)
	var shot_after: String = await q._shot("respawn_02_depois")
	var lum: Array = _luma(shot_after)
	var spawn_pos: Vector3 = q.main.player.global_position
	q._check("morreu no labirinto e renasceu na sala do último save (escritório)", q._loc() == "escritorio", q._loc())
	q._check("renasce vivo, no controle, fora de pausa e no modo jogo", bool(q.main.player.alive) and not bool(q.main.player.cinematic) and not (Engine.get_main_loop() as SceneTree).paused and str(q.main.mode) == "game", "alive=%s cine=%s paused=%s mode=%s" % [str(bool(q.main.player.alive)), str(bool(q.main.player.cinematic)), str((Engine.get_main_loop() as SceneTree).paused), str(q.main.mode)])
	q._check("o preto da morte saiu do HUD (death_flash limpo)", _death_alpha(q) < 0.01, "a=%.2f" % _death_alpha(q))
	q._check("fade-in concluído em 2 s (fade alpha < 0,05)", q.main.fade != null and q.main.fade.color.a < 0.05, "a=%.2f" % (q.main.fade.color.a if q.main.fade != null else -1.0))
	q._check("captura 2 s após renascer NÃO é preta (luma > 6; bug = 1,1)", float(lum[0]) > 6.0 and float(lum[1]) > 0.08, "luma=%.2f brilho=%.3f" % [float(lum[0]), float(lum[1])])
	q._check("HUD visível com o objetivo da missão corrente (Achados)", bool(q.main.hud.visible) and q._objective().contains("GAVETA"), q._objective())
	q._check("estado volta ao do save: item pego depois do save some; objetivos e pontos de rebobinar iguais", not Game.has_item("chave_fenda") and Game.story_step() == step_before and Game.run_saves.size() == saves_before and bool(Game.get_flag("office_note_read", false)), "chave_fenda=%s step=%d saves=%d" % [str(Game.has_item("chave_fenda")), Game.story_step(), Game.run_saves.size()])
	q._check("Drifter não existe na sala (só no labirinto)", q.main.ele == null or not is_instance_valid(q.main.ele), "ele=%s" % str(q.main.ele != null and is_instance_valid(q.main.ele)))
	# O jogador se mexe (W; se tiver parede à frente, S).
	var moved := 0.0
	for act in ["move_forward", "move_back"]:
		var p0: Vector3 = q.main.player.global_position
		Input.action_press(act)
		await q._w(0.7)
		Input.action_release(act)
		await q._w(0.2)
		moved = maxf(moved, p0.distance_to(q.main.player.global_position))
		if moved > 0.3:
			break
	q._check("jogador se mexe depois do respawn (anda com W/S)", moved > 0.3, "andou=%.2f m" % moved)
	await q._shot("respawn_03_andando")

	if q._loc() != "escritorio":
		return

	# 5) "voltar ao último ponto" na pausa leva ao mesmo lugar (e sem preto).
	await q._tap(KEY_ESCAPE)
	await q._w(0.6)
	var pause_ok: bool = (Engine.get_main_loop() as SceneTree).paused and q.main.pause != null and q.main.pause.visible
	q._check("ESC abre a pausa", pause_ok, "paused=%s" % str((Engine.get_main_loop() as SceneTree).paused))
	await q._shot("respawn_04_pausa")
	if pause_ok:
		await q._click(q.main.pause._rewind_button)
	await q._w(2.2)
	var shot_rew: String = await q._shot("respawn_05_ultimo_ponto")
	var lum2: Array = _luma(shot_rew)
	q._check("'voltar ao último ponto' renasce na mesma sala (escritório), vivo e fora de pausa", q._loc() == "escritorio" and bool(q.main.player.alive) and not (Engine.get_main_loop() as SceneTree).paused and bool(q.main.hud.visible), "loc=%s alive=%s paused=%s" % [q._loc(), str(bool(q.main.player.alive)), str((Engine.get_main_loop() as SceneTree).paused)])
	q._check("'voltar ao último ponto' devolve ao ponto de nascimento da sala", Vector2(q.main.player.global_position.x - spawn_pos.x, q.main.player.global_position.z - spawn_pos.z).length() < 1.2, "d=%.2f" % Vector2(q.main.player.global_position.x - spawn_pos.x, q.main.player.global_position.z - spawn_pos.z).length())
	q._check("'voltar ao último ponto' também sem tela preta", float(lum2[0]) > 6.0 and float(lum2[1]) > 0.08 and _death_alpha(q) < 0.01, "luma=%.2f brilho=%.3f death_a=%.2f" % [float(lum2[0]), float(lum2[1]), _death_alpha(q)])

	# 6) Elevador/labirinto consistentes depois de renascer (sem soft block):
	#    escritório → porta → labirinto do andar 1 (Drifter acorda) → elevador → andar 2.
	await q._wait_control(3.0)
	await q._exit_to_maze()
	await q._w(1.6)
	var st_ret := -1
	if q.main.ele != null and is_instance_valid(q.main.ele):
		st_ret = int(q.main.ele.get("state"))
	q._check("depois do respawn a porta do Escritório volta ao labirinto do andar 1 com o Drifter acordado", q._loc() == "labirinto" and int(Game.current_floor()) == 1 and q.main.ele != null and is_instance_valid(q.main.ele) and st_ret != 0, "loc=%s floor=%d ele=%s state=%d" % [q._loc(), int(Game.current_floor()), str(q.main.ele != null and is_instance_valid(q.main.ele)), st_ret])
	if q._loc() == "labirinto":
		# o Drifter ja acordou (checado acima); tira ele da frente para a viagem
		# de elevador nao depender do sorteio da cacada
		q.main._clear_ai()
		await q._w(0.6)
		await q._ride_elevator(2, "labirinto")
		q._check("depois do respawn o elevador leva ao labirinto do andar 2 (porta dos Achados)", q._loc() == "labirinto" and int(Game.current_floor()) == 2 and q._area_prefix("door_achados_") != null, "loc=%s floor=%d" % [q._loc(), int(Game.current_floor())])

	# 7) Sem nenhum save: morrer no labirinto volta ao início (corredor).
	Game.story_bypass = true
	q.main.debug_noai = false
	Game.new_run(20261300)
	q.main._load_location("labirinto", "", false)
	await q._w(1.2)
	q._connect_player()
	var gw := 0.0
	while (q.main.ele == null or not is_instance_valid(q.main.ele)) and gw < 8.0:
		await q._w(0.2)
		gw += 0.2
	q._check("sem save: Drifter existe no labirinto", q.main.ele != null and is_instance_valid(q.main.ele), "t=%.1f" % gw)
	if q.main.ele == null or not is_instance_valid(q.main.ele):
		return
	await q._force_death()
	guard = 0.0
	while not (q.main.choice != null and q.main.choice.visible) and guard < 15.0:
		await q._w(0.2)
		guard += 0.2
	if q.main.choice != null and q.main.choice.visible:
		await q._w(0.5)
		await q._choose_rebobinar()
	await q._w(2.0)
	var shot_ns: String = await q._shot("respawn_06_sem_save")
	var lum3: Array = _luma(shot_ns)
	q._check("sem save: morrer no labirinto volta ao início (corredor)", q._loc() == "corredor" and bool(q.main.player.alive) and not (Engine.get_main_loop() as SceneTree).paused, "loc=%s alive=%s paused=%s" % [q._loc(), str(bool(q.main.player.alive)), str((Engine.get_main_loop() as SceneTree).paused)])
	q._check("sem save: também sem tela preta", float(lum3[0]) > 6.0 and _death_alpha(q) < 0.01, "luma=%.2f death_a=%.2f" % [float(lum3[0]), _death_alpha(q)])
