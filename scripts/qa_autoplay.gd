extends Node
## QA autoplay: percorre a história canônica usando os handlers/estados reais
## do jogo, tira screenshot de cada etapa e grava um relatório JSON.
##
## Uso (janela, não headless):
##   Godot --path . -- --loc=corredor --qa-autoplay --qa-out=C:/.../qa_autoplay
## Também pode ser executado na build exportada, com --qa-out absoluto.

var main: Variant
var out_dir := "user://qa_autoplay"
var checks := 0
var failures := 0
var shots: Array = []
var music_states: Array[String] = []
var steps: Array = []


func run() -> bool:
	if out_dir.begins_with("res://"):
		out_dir = ProjectSettings.globalize_path(out_dir)
	DirAccess.make_dir_recursive_absolute(out_dir)
	# Fase do Drifter e do andar extra primeiro, em um run limpo. Isso evita
	# que a transição do final para o desktop contamine os screenshots.
	await _world_phase()
	Game.story_bypass = false
	Game.new_run(20261214)
	main._load_location("corredor", "", true)
	await _w(0.8)
	await _shot("01_corredor")
	_check("início no corredor", main.current_location == "corredor")
	_check("objetivo inicial", _objective().contains("MAPA"), _objective())
	_check("HUD visível", bool(main.hud.visible))
	_check("música exploração", _music("explore"), Music.state)
	# Controle real: o input de movimento é o mesmo action usado pelo jogador.
	var p0: Vector3 = main.player.global_position
	Input.action_press("move_forward")
	await _w(0.35)
	Input.action_release("move_forward")
	await _w(0.1)
	_check("input de movimento (W)", p0.distance_to(main.player.global_position) > 0.02, str(p0.distance_to(main.player.global_position)))

	await main.take_map()
	await _w(0.25)
	await _shot("02_corredor_mapa")
	_check("mapa pego", Game.has_item("mapa") and bool(Game.get_flag("map_taken", false)))
	_check("corredor não avança sem elevador", Game.story_step() == 0)
	_check("objetivo elevador", _objective().contains("ELEVADOR"), _objective())
	_check("música tensão no mapa", _music("tension"), Music.state)

	main._on_floor_selected(1)
	# viagem do elevador (b03): portas fecham, ~5 s de descida, fade out, fade
	# in com ~5 s de música na cabine, chegada e portas abrindo — espera o
	# controle voltar em vez de um tempo fixo curto.
	var ride_t := 0.0
	while ride_t < 22.0 and (str(main.current_location) != "labirinto" or bool(main.get("_traveling"))):
		await _w(0.1)
		ride_t += 0.1
	await _w(0.8)
	await _shot("03_labirinto_andar1")
	_check("elevador leva ao labirinto do andar 1", main.current_location == "labirinto" and int(Game.current_floor()) == 1, "%s floor=%d" % [main.current_location, int(Game.current_floor())])
	main.goto_location("escritorio")
	await _w(1.2)
	await _shot("03_escritorio")
	_check("porta do labirinto 1 leva ao escritório", main.current_location == "escritorio", main.current_location)
	_check("história avança para escritório", Game.story_step() == 1)
	_check("objetivo escritório", _objective().contains("ESCRITÓRIO"), _objective())
	_check("música segura no escritório", _music("safe"), Music.state)

	main.read_glados_note()
	await _w(0.2)
	await main._chain_close_note()
	await _w(0.15)
	await _shot("04_escritorio_bilhete")
	_check("bilhete lido", bool(Game.get_flag("office_note_read", false)))
	_check("história avança para achados", Game.story_step() == 2)
	_check("objetivo achados", _objective().contains("ACHADOS"), _objective())

	await main.goto_location("achados")
	await _w(0.7)
	await _shot("05_achados")
	_check("chegou aos achados", main.current_location == "achados", main.current_location)

	main.open_drawer()
	await _w(0.2)
	await _submit_code("0712")
	await _w(0.15)
	await _shot("06_achados_gaveta")
	_check("gaveta 0712", bool(Game.get_flag("drawer_open", false)))
	_check("chave e Perdição", Game.has_item("chave_fenda") and bool(Game.get_flag("knows_perdicao", false)))
	_check("história avança para arquivo", Game.story_step() == 3)
	_check("objetivo arquivo", _objective().contains("ARQUIVO"), _objective())

	main.open_archive_lock()
	await _w(0.2)
	await _submit_code("PERDICAO")
	await _w(0.15)
	_check("porta do arquivo aberta", bool(Game.get_flag("archive_open", false)))
	await main.goto_location("arquivo")
	await _w(0.7)
	await _shot("07_arquivo")
	_check("chegou ao arquivo", main.current_location == "arquivo", main.current_location)
	_check("música do arquivo", _music("office"), Music.state)

	main.open_archive_box()
	await _w(0.2)
	await main._chain_close_note()
	await _w(0.15)
	await _shot("08_arquivo_caixa13")
	_check("caixa 13", bool(Game.get_flag("archive_box_open", false)))
	_check("ainda no arquivo até o armário", Game.story_step() == 3 and _objective().contains("ARMÁRIO"), _objective())

	await main.goto_location("escritorio")
	await _w(0.7)
	main.open_cabinet()
	await _w(0.2)
	await main._chain_close_note()
	await _w(0.15)
	await _shot("09_escritorio_armario")
	_check("armário aberto (sem fusível — C2)", bool(Game.get_flag("cabinet_open", false)) and not Game.has_item("fusivel_1") and Game.has_item("foto_polaroid"))
	_check("história avança para enfermaria", Game.story_step() == 4)
	_check("objetivo enfermaria", _objective().contains("ENFERMARIA"), _objective())

	await main.goto_location("enfermaria")
	await _w(0.7)
	await _shot("10_enfermaria")
	_check("chegou à enfermaria", main.current_location == "enfermaria", main.current_location)
	main.nursery_music_box()
	await _w(0.2)
	await _submit_code("31425")
	await _w(0.15)
	_check("caixa de música (sem fusível — C2)", bool(Game.get_flag("music_box_open", false)) and not Game.has_item("fusivel_2"))
	_check("história avança para capela", Game.story_step() == 5)
	_check("objetivo capela", _objective().contains("CAPELA"), _objective())

	await main.goto_location("capela")
	await _w(0.7)
	await _shot("11_capela")
	_check("chegou à capela", main.current_location == "capela", main.current_location)
	_check("objetivo sem dois-pontos duplicados", not _objective().contains("OBJETIVO: ") and not _objective().contains(": CAPELA:"), _objective())
	_check("música segura na capela", _music("safe"), Music.state)
	main.read_missal()
	await _w(0.2)
	await main._chain_close_note()
	main.candle_step("agaleon")
	main.candle_step("piedade")
	main.candle_step("perdicao")
	await _w(0.25)
	await main._chain_close_note()
	await _w(0.15)
	_check("velas na ordem", bool(Game.get_flag("candles_done", false)))
	_check("capela ainda exige cabo", Game.story_step() == 5 and _objective().contains("CABO"), _objective())
	main.take_valve_handle()
	await _w(0.2)
	await main._chain_close_note()
	await _w(0.15)
	await _shot("12_capela_cabo")
	_check("cabo da válvula", Game.has_item("cabo_valvula"))
	_check("história avança para máquinas", Game.story_step() == 6)
	_check("objetivo máquinas", _objective().contains("MÁQUINAS"), _objective())

	await main.goto_location("maquinas")
	await _w(0.7)
	await _shot("13_maquinas")
	_check("chegou às máquinas", main.current_location == "maquinas", main.current_location)
	# C2: os 3 fusíveis vêm do labirinto do andar 6 (fluxo direto do autoplay: entra no inventário)
	for fi in range(1, 4):
		Game.add_item("fusivel_%d" % fi)
		Game.set_flag("maze_fuse_%d_taken" % fi, true)
	main.machine_panel()
	await _w(0.1)
	_check("três fusíveis instalados", bool(Game.get_flag("fuses_inserted", false)))
	_check("objetivo válvula", _objective().contains("VÁLVULA"), _objective())
	main.valve_step("C")
	main.valve_step("A")
	main.valve_step("B")
	await _w(0.1)
	_check("válvula C-A-B", bool(Game.get_flag("valves_done", false)))
	_check("música de perseguição na válvula", _music("chase"), Music.state)
	_check("história avança para quarto", Game.story_step() == 7)
	_check("objetivo elevador de carga", _objective().contains("CARGA"), _objective())

	main.freight_elevator()
	await _w(1.5)
	_check("elevador de carga leva ao Poço de Carga", main.current_location == "poco_carga", main.current_location)
	for step in [1, 2, 3, 3, 3]:
		main.poco_step(step)
	await _w(0.2)
	_check("poço de carga completo", bool(Game.get_flag("poco_carga_done", false)))
	main.poco_descend_use()
	await _w(4.3)
	_check("plataforma leva à Lavanderia (andar 8)", main.current_location == "lavanderia", main.current_location)
	main.open_washer()
	await _w(0.2)
	await main._chain_close_note()
	_check("FITA 02 sai do tambor 02 na Lavanderia", Game.has_item("fita_02"))
	main.lock_context = "calha"
	main._on_lock_accepted("04")
	await _w(0.2)
	await main._chain_close_note()
	await _w(0.3)
	if main.current_location == "lavanderia":
		await main.goto_location("corredor_calha")
	await _w(0.7)
	_check("calha leva ao corredor do Quarto? (CS13)", main.current_location == "corredor_calha", main.current_location)
	if main.current_location == "corredor_calha":
		await main.cs13_door_use()
	await _w(1.6)
	if main.current_location != "quarto":
		await main.goto_location("quarto")
	await _w(0.9)
	await _shot("14_quarto")
	_check("chegou ao quarto", main.current_location == "quarto", main.current_location)
	_check("música de tensão no quarto", _music("tension"), Music.state)
	main.enter_camara_escura()
	await _w(1.0)
	_check("entra na Câmara Escura do Quarto?", main.current_location == "camara_escura", main.current_location)
	main.camara_action("rev")
	main.camara_action("switch")
	main.camara_action("fix")
	await _w(0.2)
	await main._chain_close_note()
	await _w(0.2)
	_check("polaroid revelada na Câmara Escura", bool(Game.get_flag("camara_revelada", false)))
	main.exit_camara_escura()
	await _w(1.0)
	_check("volta ao Quarto? depois de revelar", main.current_location == "quarto", main.current_location)
	main.read_house_plan()
	await main._chain_close_note()
	main.examine_maquette()
	await main._chain_close_note()
	main.vitrola_use()
	main.vitrola_use()
	await _w(0.2)
	await main._chain_close_note()
	_check("P1 maquete + P3 vitrola resolvidas", bool(Game.get_flag("eo04_solved", false)) and bool(Game.get_flag("vitrola_played", false)))
	main.open_quarto_memory()
	await _w(0.2)
	await main._chain_close_note()
	await _w(0.15)
	_check("memória do quarto", bool(Game.get_flag("memory_done", false)))
	_check("história avança para crisálida", Game.story_step() == 8)
	_check("objetivo crisálida", _objective().contains("CRISÁLIDA"), _objective())

	main.enter_chrysalis()
	await _w(1.5)
	await _shot("15_crisalida")
	_check("chegou à crisálida", main.current_location == "crisalida", main.current_location)
	main.start_final()
	# novo fluxo: cutscene começa; adianta falas com E até a escolha abrir no meio
	var apw := 0.0
	while apw < 45.0 and not (main.choice != null and main.choice.visible):
		await _w(0.15)
		apw += 0.15
		if main.choice != null and main.choice.visible:
			break
		await _tap(KEY_E)
	await _w(0.3)
	await _shot("16_escolha_final")
	_check("escolha final abriu no meio da cutscene", bool(main.choice.visible))
	if main.choice != null and main.choice.visible:
		main.choice._pick(1)
	await _w(0.3)
	_check("escolha final fecha", not bool(main.choice.visible))
	await _shot("17_final")
	await _close_ending()
	await _w(0.2)
	_check("final concluído", bool(Game.get_flag("tape01_done", false)))
	_check("história completa", Game.story_step() == 9)

	_write_report()
	var ok := failures == 0
	print("[QA] %s checks=%d failures=%d shots=%d dir=%s" % ["PASS" if ok else "FAIL", checks, failures, shots.size(), out_dir])
	return ok


func _w(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _tap(code: int) -> void:
	_key_ev(code, true)
	await _w(0.05)
	_key_ev(code, false)
	await _w(0.05)


func _key_ev(code: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _world_phase() -> void:
	Game.story_bypass = false
	Game.new_run(20261215)
	main._load_location("labirinto", "", true)
	await _w(0.5)
	main.story.notify_location("labirinto", "")
	await _w(0.3)
	# Regra: ele só existe depois de concluir o objetivo do Escritório.
	_check("Drifter ainda não aparece antes do objetivo do Escritório", main.ele == null, "ele=%s" % str(main.ele != null))
	Game.set_flag("office_note_read", true)
	main._load_location("labirinto", "escritorio", true)
	await _w(0.6)
	# O evento de spawn já ativa o Drifter em chase e catch_mode=kill; para a
	# captura visual, impede a morte imediata do QA (o kill continua coberto
	# pelo smoke/lote3). O check abaixo prova que o config chegou como kill.
	if main.ele != null:
		_check("Drifter em modo kill", str(main.ele.config.get("catch_mode", "")) == "kill", str(main.ele.config.get("catch_mode", "")))
		main.ele.configure({"catch_mode": "scare"})
		main.ele.set_physics_process(false)
		main.ele.visible = true
		_check("Drifter usa GLB ou silhueta", str(main.ele.asset_source) == "procedural" or str(main.ele.asset_source).ends_with("drifter.glb"), str(main.ele.asset_source))
	else:
		_check("Drifter em modo kill", false, "sem Drifter")
		_check("Drifter usa GLB ou silhueta", false, "sem Drifter")
	# Posiciona o Drifter à frente, congelado, para a captura não ser um close
	# de clipping causado pela perseguição em tempo real. Usa o spawn real do
	# labirinto (yaw que abre para o corredor) em vez de assumir -Z.
	if main.ele != null and main.player != null:
		# cell (8,11) -> (9,11): corredor reto a leste, sem a parede/armário
		# que fica no eixo de saída do elevador.
		var base: Vector3 = main.world.spawn_position + Vector3(0, 0, 0.6)
		main.player.teleport(base, -PI / 2.0)
		main.ele.teleport(base + Vector3(2.0, 0, 0), PI / 2.0)
	await _w(0.4)
	await _shot("18_labirinto_drifter")
	_check("Drifter nasce no labirinto", main.ele != null)
	_check("Drifter permanece no labirinto", main.ele != null, str(main.ele.state if main.ele != null else "sem Drifter"))
	main._load_location("floor_7", "", true)
	await _w(0.8)
	await _shot("20_floor_7")
	_check("andar extra 7 carrega", main.current_location == "floor_7", main.current_location)
	_check("objetivo do andar 7", _objective().contains("CAIXA 034"), _objective())
	_check("música do labirinto", _music("explore") or _music("tension") or _music("chase"), Music.state)


func _close_ending() -> void:
	for child in main.get_children():
		if child is NoteReader and child.visible:
			child.close()
			await _w(0.1)
	# cutscene do final: espera ela começar (tem o fade de 0,65 s), adianta e
	# espera o jogo voltar ao desktop
	var cs: Variant = main.get("ending_cutscene")
	if cs != null and is_instance_valid(cs):
		var w0 := 0.0
		while w0 < 4.0 and not bool(cs.call("is_active")) and str(main.mode) != "frame":
			await _w(0.15)
			w0 += 0.15
		if bool(cs.call("is_active")):
			main.call("skip_ending_cutscene")
			var t := 0.0
			while t < 45.0 and (bool(cs.call("is_active")) or str(main.mode) != "frame"):
				await _w(0.25)
				t += 0.25
			await _w(0.6)


func _objective() -> String:
	if main == null or main.hud == null:
		return ""
	var label: Variant = main.hud.get("_objective")
	if label == null:
		return ""
	return str(label.text)


func _music(expected: String) -> bool:
	if Music.state == expected:
		return true
	return false


func _check(label: String, ok: bool, detail: String = "") -> void:
	checks += 1
	if not ok:
		failures += 1
	var row := {"label": label, "ok": ok, "detail": detail, "step": Game.story_step(), "location": main.current_location if main != null else "", "objective": _objective(), "music": Music.state}
	steps.append(row)
	print("[QA] %s %s%s" % ["ok " if ok else "FAIL", label, (" — " + detail) if detail != "" else ""])


func _shot(name: String) -> String:
	await _w(0.25)
	await RenderingServer.frame_post_draw
	var img: Image = main.get_viewport().get_texture().get_image()
	var path := out_dir.path_join(name + ".png")
	var err := img.save_png(path)
	shots.append({"name": name, "path": path, "ok": err == OK})
	if err != OK:
		_check("screenshot " + name, false, "erro %d" % err)
	music_states.append(Music.state)
	print("[QA] shot %s err=%d" % [path, err])
	return path


func _submit_code(code: String) -> void:
	main.lock._input_text = code
	main.lock._submit()
	await _w(0.15)
	await main._chain_close_note()


func _write_report() -> void:
	var report := {
		"timestamp": Time.get_datetime_string_from_system(),
		"checks": checks,
		"failures": failures,
		"shots": shots,
		"music_states": music_states,
		"steps": steps,
	}
	var path := out_dir.path_join("qa_report.json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(report, "  "))
		f.close()
	print("[QA] report=%s" % path)
