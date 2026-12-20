extends RefCounted
## Fase de QA "tutorial": cartaz "OPERAÇÃO DA CÂMERA" no corredor inicial e
## dicas de teclas no HUD (tutorial_hud.gd).
##
## Rode de dentro do slot:
##   bash C:/dm-work/agents/tools/qa_slot.sh tut tutorial
##
## Prova: o cartaz existe e as letras das teclas vêm do InputMap; o tutorial
## começa (forçado, pois o QA é silenciado) no primeiro passo, avança com as
## TECLAS REAIS de cada ação (evento de tecla, não chamada interna), some
## sozinho depois do tempo, dispensa com ENTER sem gravar save, não volta
## depois de concluído e acompanha remapeamento (mapa=M, inventário=TAB).

const TutorialKeys := preload("res://scripts/asfitas/tutorial_keys.gd")

const POSTER_POS := Vector3(-2.040, 1.82, 8.2)


static func run(q) -> void:
	Game.story_bypass = false
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261227)
	q.main._load_location("corredor", "", false)
	await q._w(1.6)
	q._connect_player()
	var main = q.main
	var tut = main.tutorial
	var player = main.player

	_check_poster(q, main)

	# poses do cartaz (jogador sem a dica ativa): de longe (spawn) e de perto
	player.teleport(Vector3(0, 0.05, 10.6), 0.0)
	player.set_pitch(-0.02)
	await q._w(0.7)
	await q._shot("tutorial_cartaz_spawn")
	var eye := Vector3(0.62, 0.05, 11.30)
	var to_poster := Vector3(POSTER_POS.x + 0.06, POSTER_POS.y, POSTER_POS.z) - Vector3(eye.x, 1.58, eye.z)
	player.teleport(eye, atan2(-to_poster.x, -to_poster.z))
	player.set_pitch(atan2(to_poster.y, Vector2(to_poster.x, to_poster.z).length()))
	await q._w(0.7)
	await q._shot("tutorial_cartaz_longe")
	var near := Vector3(-0.70, 0.05, 8.2)
	player.teleport(near, PI / 2.0)
	player.set_pitch(atan2(POSTER_POS.y - 1.58, 1.34))
	await q._w(0.7)
	await q._shot("tutorial_cartaz_perto")

	# ---------------------------------------------------------------- HUD: 10 passos
	q._check("tutorial existe e está dormente no QA (o QA silencia a dica)", tut != null and not tut.is_active(), "")
	if tut == null:
		return
	q._check("total de passos do tutorial = 10 (mover→…→pausar)", tut.step_count() == 10, str(tut.step_count()))

	player.teleport(Vector3(0, 0.05, 10.6), 0.0)
	player.set_pitch(-0.02)
	await q._w(0.4)
	tut.start(true)
	await q._w(0.5)
	q._check("passo 1: dica 'andar' aparece com W A S D do InputMap", tut.is_active() and tut.step_id() == "move" and tut.hint_visible() and str(tut.current_keys()) == str(["W", "A", "S", "D"]), "id=%s keys=%s vis=%s" % [tut.step_id(), str(tut.current_keys()), str(tut.hint_visible())])
	await q._shot("tutorial_passo1_andar")

	# 1) mover: tecla W de verdade (evento de tecla → InputMap → player)
	var p0: Vector3 = player.global_position
	_key(KEY_W, true)
	await q._w(0.7)
	_key(KEY_W, false)
	await q._w(0.35)
	q._check("W (tecla real) anda e o passo 1 some → passo 2 'olhar'", player.global_position.distance_to(p0) > 0.4 and tut.step_id() == "look", "andou=%.2f id=%s" % [player.global_position.distance_to(p0), tut.step_id()])
	q._check("passo 2 mostra a tampa MOUSE + texto 'olhar em volta'", str(tut.current_keys()) == str(["MOUSE"]) and tut.current_text() == "olhar em volta", "keys=%s texto='%s'" % [str(tut.current_keys()), tut.current_text()])
	await q._w(0.35)
	await q._shot("tutorial_passo2_olhar")

	# 2) olhar: movimento de mouse (relative)
	_mouse_move(Vector2(60.0, 0.0))
	await q._w(0.25)
	q._check("mouse (movimento real) avança 'olhar' → passo 3 'correr'", tut.step_id() == "sprint", tut.step_id())
	q._check("passo 3 mostra a tecla de correr lida do InputMap (SHIFT)", str(tut.current_keys()) == str([TutorialKeys.key_label("sprint")]), str(tut.current_keys()))
	await q._w(0.3)
	await q._shot("tutorial_passo3_correr")

	# 3) correr: SHIFT + W (velocidade real > andar)
	_key(KEY_W, true)
	_key(KEY_SHIFT, true)
	await q._w(0.9)
	_key(KEY_SHIFT, false)
	_key(KEY_W, false)
	await q._w(0.35)
	q._check("SHIFT+W correndo avança 'correr' → passo 4 'agachar'", tut.step_id() == "crouch", tut.step_id())

	# 4) agachar: CTRL (tecla real)
	_key(KEY_CTRL, true)
	await q._w(0.3)
	_key(KEY_CTRL, false)
	await q._w(0.3)
	q._check("CTRL (tecla real) avança 'agachar' → passo 5 'interagir'", tut.step_id() == "interact", tut.step_id())
	q._check("passo 5 mostra a tecla de interagir do InputMap (E)", str(tut.current_keys()) == str([TutorialKeys.key_label("interact")]), str(tut.current_keys()))
	await q._w(0.3)
	await q._shot("tutorial_passo5_interagir")

	# 5) interagir: E (tecla real; olhando para o corredor, sem alvo)
	await q._tap(KEY_E)
	await q._w(0.35)
	q._check("E (tecla real) avança 'interagir' → passo 6 'visão noturna'", tut.step_id() == "night_vision", tut.step_id())
	q._check("passo 6 mostra a tecla de visão noturna do InputMap (F)", str(tut.current_keys()) == str([TutorialKeys.key_label("night_vision")]), str(tut.current_keys()))
	await q._w(0.35)
	await q._shot("tutorial_passo6_visao_noturna")

	# 6) visão noturna: F (tecla real liga o NV do player)
	await q._tap(KEY_F)
	await q._w(0.9)
	q._check("F (tecla real) liga a visão noturna e avança → passo 7 'mapa'", bool(player.night_vision) and tut.step_id() == "map", "nv=%s id=%s" % [str(player.night_vision), tut.step_id()])
	await q._w(0.25)
	await q._shot("tutorial_passo7_mapa_nv")
	await q._tap(KEY_F)
	await q._w(0.9)

	# 7) mapa: a tecla que ESTIVER no InputMap (TAB no padrão; M depois da troca)
	var map_code := TutorialKeys.primary_keycode("map")
	var inv_code := TutorialKeys.primary_keycode("inventory")
	q._check("passo 7 usa a tecla de 'map' do InputMap (%s), não uma letra fixa" % TutorialKeys.key_label("map"), str(tut.current_keys()) == str([TutorialKeys.key_label("map")]) and map_code != 0, "keys=%s code=%d" % [str(tut.current_keys()), map_code])
	Game.add_item("mapa")
	await q._w(0.3)
	await q._shot("tutorial_passo7_mapa")
	await q._tap(map_code)
	await q._w(0.6)
	q._check("tecla do mapa (evento real) abre o mapa e avança → passo 8 'inventário'", main.map.is_active() and tut.step_id() == "inventory", "mapa=%s id=%s" % [str(main.map.is_active()), tut.step_id()])
	q._check("com o mapa aberto a dica some (sem dica por cima do modal)", not tut.hint_visible(), "")
	main.map.close()
	await q._w(0.7)

	# 8) inventário
	q._check("passo 8 usa a tecla de 'inventory' do InputMap (%s)" % TutorialKeys.key_label("inventory"), str(tut.current_keys()) == str([TutorialKeys.key_label("inventory")]) and inv_code != 0, "keys=%s code=%d" % [str(tut.current_keys()), inv_code])
	await q._w(0.4)
	await q._shot("tutorial_passo8_inventario")
	await q._tap(inv_code)
	await q._w(0.6)
	q._check("tecla do inventário (evento real) abre o inventário e avança → passo 9 'diário'", main.inventory.visible and tut.step_id() == "journal", "inv=%s id=%s" % [str(main.inventory.visible), tut.step_id()])
	main.inventory.close()
	await q._w(0.7)

	# 9) diário
	await q._w(0.4)
	await q._shot("tutorial_passo9_diario")
	var journal_code := TutorialKeys.primary_keycode("journal")
	await q._tap(journal_code)
	await q._w(0.7)
	q._check("J (evento real) abre o diário e avança → passo 10 'pausa'", main.journal.visible and tut.step_id() == "pause", "diario=%s id=%s" % [str(main.journal.visible), tut.step_id()])
	main.journal.close()
	await q._w(0.8)
	q._check("passo 10 mostra a tecla de pausa do InputMap (ESC)", str(tut.current_keys()) == str([TutorialKeys.key_label("pause")]), str(tut.current_keys()))
	await q._w(0.35)
	await q._shot("tutorial_passo10_pausa")

	# 10) pausar: ESC (tecla real) encerra o tutorial e conclui o passo final
	await q._tap(KEY_ESCAPE)
	await q._w(0.6)
	q._check("ESC (tecla real) conclui o tutorial (motivo 'done') e a pausa abre", not tut.is_active() and tut.last_reason() == "done" and main.pause.visible, "ativo=%s motivo=%s pausa=%s" % [str(tut.is_active()), tut.last_reason(), str(main.pause.visible)])
	q._check("flag tutorial_keys_done gravada na run", bool(Game.get_flag("tutorial_keys_done", false)), "")
	await q._tap(KEY_ESCAPE)
	await q._w(0.6)
	await q._shot("tutorial_concluido")

	# não reaparece depois de concluído
	tut.start()
	await q._w(0.3)
	q._check("depois de concluído, start() não reabre o tutorial", not tut.is_active(), "")
	main._tutorial_maybe_start()
	await q._w(0.3)
	q._check("_tutorial_maybe_start() não reabre com a flag marcada (e o QA está silenciado)", not tut.is_active(), "")

	# regra de início: só corredor + jogo novo não silenciado + sem a flag
	q._check("regra: corredor, jogo novo, não silenciado, sem flag → começa", TutorialKeys.should_start("corredor", false, false), "")
	q._check("regra: flag marcada → não começa", not TutorialKeys.should_start("corredor", false, true), "")
	q._check("regra: CONTINUAR depois do corredor (outra sala) → não começa", not TutorialKeys.should_start("escritorio", false, false), "")
	q._check("regra: QA/roteiro silenciado → não começa", not TutorialKeys.should_start("corredor", true, false), "")

	# ---------------------------------------------------------------- pular com ENTER (sem gravar save)
	Game.save_disabled = true
	Game.new_run(20261228)
	main._load_location("corredor", "", false)
	await q._w(1.3)
	tut.start(true)
	await q._w(0.4)
	q._check("novo jogo: tutorial volta a aparecer (flag zerada no new_run)", tut.is_active() and tut.step_id() == "move", tut.step_id())
	var save_path := ProjectSettings.globalize_path(Game.SAVE_PATH)
	var before := _file_bytes(save_path)
	Game.save_disabled = false
	await q._tap(KEY_ENTER)
	await q._w(0.5)
	Game.save_disabled = true
	var after := _file_bytes(save_path)
	q._check("ENTER (tecla real) dispensa o tutorial (motivo 'skip')", not tut.is_active() and tut.last_reason() == "skip", "ativo=%s motivo=%s" % [str(tut.is_active()), tut.last_reason()])
	q._check("concluir/dispensar o tutorial NÃO grava save (arquivo intacto)", before == after and before.size() > 0, "antes=%d depois=%d" % [before.size(), after.size()])
	q._check("a flag tutorial_keys_done entra na run (vai junto no save do próximo objetivo)", bool(Game.get_flag("tutorial_keys_done", false)), "")

	# ---------------------------------------------------------------- aviso automático (auto)
	Game.new_run(20261229)
	main._load_location("corredor", "", false)
	await q._w(1.3)
	tut.start(true)
	await q._w(0.4)
	var auto_s := float(TutorialKeys.STEPS[0].get("auto", 11.0))
	await q._w(auto_s + 0.9)
	q._check("sem tocar em nada, o passo 1 anda sozinho depois de %.0f s → passo 2 'olhar'" % auto_s, tut.is_active() and tut.step_id() == "look", tut.step_id())
	tut.abort()
	await q._w(0.2)

	# ---------------------------------------------------------------- remapeamento (mapa=M, inventário=TAB)
	var orig_map := TutorialKeys.primary_keycode("map")
	var orig_inv := TutorialKeys.primary_keycode("inventory")
	_rebind("map", KEY_M)
	_rebind("inventory", KEY_TAB)
	q._check("remapeado: legenda de 'map' vira M", TutorialKeys.key_label("map") == "M", TutorialKeys.key_label("map"))
	q._check("remapeado: legenda de 'inventory' vira TAB", TutorialKeys.key_label("inventory") == "TAB", TutorialKeys.key_label("inventory"))
	Game.new_run(20261230)
	main._load_location("corredor", "", false)
	await q._w(1.4)
	var poster2: Node3D = main.world.find_child("TutorialPoster", true, false) as Node3D
	var key_texts2: Variant = poster2.get_meta("key_texts", {}) if poster2 != null else {}
	var map_lbl: Label3D = poster2.find_child("Key_map_0", true, false) as Label3D if poster2 != null else null
	var inv_lbl: Label3D = poster2.find_child("Key_inventory_0", true, false) as Label3D if poster2 != null else null
	q._check("remapeado: o cartaz no mundo mostra M em MAPA e TAB em INVENTÁRIO (Label3D)", poster2 != null and map_lbl != null and inv_lbl != null and map_lbl.text == "M" and inv_lbl.text == "TAB", "mapa='%s' inv='%s' meta=%s" % [str(map_lbl.text if map_lbl != null else ""), str(inv_lbl.text if inv_lbl != null else ""), str(key_texts2)])
	tut.start(true, 6)
	await q._w(0.5)
	q._check("remapeado: passo 7 (mapa) mostra M", tut.step_id() == "map" and str(tut.current_keys()) == str(["M"]), "id=%s keys=%s" % [tut.step_id(), str(tut.current_keys())])
	await q._w(0.35)
	await q._shot("tutorial_remapeado_mapa_M")
	await q._tap(KEY_M)
	await q._w(0.6)
	if main.map.is_active():
		main.map.close()
		await q._w(0.5)
	q._check("remapeado: tecla M (evento real) avança → passo 8 (inventário) mostra TAB", tut.step_id() == "inventory" and str(tut.current_keys()) == str(["TAB"]), "id=%s keys=%s" % [tut.step_id(), str(tut.current_keys())])
	await q._w(0.35)
	await q._shot("tutorial_remapeado_inventario_TAB")
	await q._tap(KEY_TAB)
	await q._w(0.6)
	q._check("remapeado: tecla TAB (evento real) avança → passo 9 'diário'", tut.step_id() == "journal", tut.step_id())
	# devolve o mapeamento original (o resto do QA na mesma sessão não é afetado)
	_rebind("map", orig_map)
	_rebind("inventory", orig_inv)
	q._check("mapeamento original restaurado (%s / %s)" % [TutorialKeys.key_label("map"), TutorialKeys.key_label("inventory")], TutorialKeys.primary_keycode("map") == orig_map and TutorialKeys.primary_keycode("inventory") == orig_inv, "")
	tut.abort()


static func _check_poster(q, main) -> void:
	var poster: Node3D = main.world.find_child("TutorialPoster", true, false) as Node3D
	q._check("cartaz do tutorial existe no corredor, na parede esquerda ao lado do spawn", poster != null and poster.position.distance_to(POSTER_POS) < 0.005, str(poster.position if poster != null else Vector3.ZERO))
	if poster == null:
		return
	var keys: Array = poster.find_children("Key_*", "Label3D", true, false)
	q._check("cartaz tem as 17 teclas desenhadas como Label3D (4 + 13)", keys.size() == 17, str(keys.size()))
	var meta: Dictionary = poster.get_meta("key_texts", {})
	var expected_map := TutorialKeys.key_label("map")
	var expected_inv := TutorialKeys.key_label("inventory")
	var map_arr: Array = meta.get("map", [])
	var inv_arr: Array = meta.get("inventory", [])
	q._check("cartaz: MAPA usa a tecla do InputMap (%s)" % expected_map, map_arr.size() == 1 and str(map_arr[0]) == expected_map and expected_map != "?", str(map_arr))
	q._check("cartaz: INVENTÁRIO usa a tecla do InputMap (%s)" % expected_inv, inv_arr.size() == 1 and str(inv_arr[0]) == expected_inv and expected_inv != "?", str(inv_arr))
	q._check("cartaz: andar = W A S D, olhar = MOUSE, pausar = ESC", str(meta.get("move", [])) == str(["W", "A", "S", "D"]) and str(meta.get("look", [])) == str(["MOUSE"]) and str(meta.get("pause", [])) == str(["ESC"]), "%s / %s / %s" % [str(meta.get("move", [])), str(meta.get("look", [])), str(meta.get("pause", []))])
	var missing := 0
	for rid in meta.keys():
		for t in (meta[rid] as Array):
			if str(t) == "" or str(t) == "?":
				missing += 1
	q._check("cartaz: nenhuma tecla vazia/interrogação (todas resolvidas no InputMap)", missing == 0, "faltando=%d" % missing)
	var paper := poster.get_node_or_null("Paper") as MeshInstance3D
	var mat: StandardMaterial3D = paper.material_override as StandardMaterial3D if paper != null else null
	var tex: Texture2D = mat.albedo_texture if mat != null else null
	q._check("cartaz: papel usa assets/textures/tutorial_poster.png (1600×1200) com mipmaps e emissão", tex != null and tex.get_size() == Vector2(1600, 1200) and mat.emission_enabled and mat.emission_texture != null, "%s" % (str(tex.get_size()) if tex != null else "sem textura"))
	var lamp := poster.find_child("PosterLamp", true, false) as OmniLight3D
	q._check("cartaz: luminária própria acesa (legível a ~2 m) e sem sombra", lamp != null and lamp.light_energy > 0.2 and lamp.light_energy < 1.2 and lamp.omni_range <= 3.6 and not lamp.shadow_enabled, "energia=%.2f alcance=%.1f" % [lamp.light_energy if lamp != null else 0.0, lamp.omni_range if lamp != null else 0.0])


static func _rebind(action: String, code: int) -> void:
	InputMap.action_erase_events(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	InputMap.action_add_event(action, ev)


static func _key(code: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.set("keycode", code)
	ev.set("physical_keycode", code)
	ev.pressed = pressed
	Input.parse_input_event(ev)


static func _mouse_move(rel: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.relative = rel
	ev.position = Vector2(640, 360)
	Input.parse_input_event(ev)


static func _file_bytes(path: String) -> PackedByteArray:
	if not FileAccess.file_exists(path):
		return PackedByteArray()
	return FileAccess.get_file_as_bytes(path)
