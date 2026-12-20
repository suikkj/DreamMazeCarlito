extends RefCounted
## Fase de QA "mapa" (a06_mapa): leitura do mapa redesenhado.
## Rode com:  bash C:/dm-work/agents/tools/qa_slot.sh <tag> mapa
## Cobre: contraste tinta/papel, papel reto/grande/claro, UMA lista de andares
## (atual / destino / você), título grande, DESTINO com pulso, VOCÊ com direção,
## caminho sugerido, zoom pela roda, arraste, R recentra, tecla do mapa lida do
## InputMap, nada cortado em OSD 100/125/150 % e com a moldura 4:3.


static func _lum(c: Color) -> float:
	var f := func(v: float) -> float:
		return (v / 12.92) if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * float(f.call(c.r)) + 0.7152 * float(f.call(c.g)) + 0.0722 * float(f.call(c.b))


static func _contrast(a: Color, b: Color) -> float:
	var la := _lum(a)
	var lb := _lum(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


static func _pt_in(p: Vector2, r: Rect2) -> bool:
	return r.grow(1.0).has_point(p)


static func _ui_outside_rect(node: Node, lim: Rect2) -> Array:
	var bad: Array = []
	for n in node.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree():
			continue
		if not (c is Label or c is Button):
			continue
		var r := c.get_global_rect()
		if r.size.x < 1.0 or r.size.y < 1.0:
			continue
		if not lim.grow(2.0).encloses(r):
			bad.append("%s '%s'" % [c.get_class(), str(c.get("text")).substr(0, 18)])
	return bad


static func _key_ev(code: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


static func _hints_have_text(node: Node, txt: String) -> bool:
	# Label recursivo: a GUI v6 põe a tecla dentro de um keycap (PanelContainer)
	for ch in node.find_children("*", "Label", true, false):
		if str((ch as Label).text).to_upper().contains(txt):
			return true
	return false


static func _has_label(node: Node, txt: String) -> bool:
	for ch in node.find_children("*", "Label", true, false):
		if str((ch as Label).text) == txt:
			return true
	return false


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	q.main._load_location("corredor", "", false)
	await q._w(1.2)
	q._connect_player()
	Game.add_item("mapa")
	var vp: Vector2 = q.main.map.get_viewport().get_visible_rect().size

	# ---- 1) contraste tinta/papel (WCAG) >= 7:1
	var c_ink := _contrast(AsFitasMap.INK, AsFitasMap.PAPER)
	var c_red := _contrast(AsFitasMap.RED, AsFitasMap.PAPER)
	var c_blue := _contrast(AsFitasMap.BLUE, AsFitasMap.PAPER)
	q._check("contraste tinta/papel >= 7:1 (preto %.1f, vermelho %.1f, azul %.1f)" % [c_ink, c_red, c_blue], c_ink >= 7.0 and c_red >= 7.0 and c_blue >= 7.0, "%.2f %.2f %.2f" % [c_ink, c_red, c_blue])
	var c_ink2 := _contrast(AsFitasMap.INK, AsFitasMap.PLAN_BG)
	var c_red2 := _contrast(AsFitasMap.RED, AsFitasMap.PLAN_BG)
	var c_blue2 := _contrast(AsFitasMap.BLUE, AsFitasMap.PLAN_BG)
	q._check("contraste sobre o fundo do desenho >= 7:1 (preto %.1f, vermelho %.1f, azul %.1f)" % [c_ink2, c_red2, c_blue2], c_ink2 >= 7.0 and c_red2 >= 7.0 and c_blue2 >= 7.0, "%.2f %.2f %.2f" % [c_ink2, c_red2, c_blue2])

	# ---- 2) abre no corredor (andar 00) com a missão da Enfermaria (andar 04)
	q._flags_to("caixa_musica")
	Game.set_flag("elevator_fallen", false)
	q.main.toggle_map()
	await q._w(0.7)
	var mp: AsFitasMap = q.main.map
	var paper = mp.get("_drawing")
	var view = paper.view
	q._check("mapa abre no andar do jogador (00) e aponta o destino da missão (04)", mp.is_active() and int(mp.get("_layer_floor")) == 0 and int(mp.objective_floor) == 4, "layer=%d obj=%d" % [int(mp.get("_layer_floor")), int(mp.objective_floor)])
	q._check("papel reto (0°) e sem escurecer (modulate branco, escala 1)", absf(paper.rotation_degrees) <= 1.0 and paper.modulate.r > 0.99 and paper.modulate.g > 0.99 and paper.scale.is_equal_approx(Vector2.ONE), "rot=%.2f mod=%.2f" % [paper.rotation_degrees, paper.modulate.r])
	var pr: Rect2 = paper.get_global_rect()
	q._check("papel grande: >= 70%% da altura útil (%.0f%%)" % [pr.size.y / vp.y * 100.0], pr.size.y >= 0.70 * vp.y and pr.size.x >= 0.42 * vp.x, "w=%.0f h=%.0f vp=%s" % [pr.size.x, pr.size.y, str(vp)])

	# ---- 3) UMA lista de andares: atual em tinta, destino em âmbar, você com anel
	var fl: Array = mp.floors_list()
	var fb: Dictionary = mp.get("_floor_buttons")
	var list = mp.get("_floors_box")
	q._check("uma única lista de andares: %d botões = %d andares com sala" % [fb.size(), fl.size()], fb.size() == fl.size() and fl.size() >= 11 and fb.size() >= 11, "")
	q._check("seletor marca andar atual (00), destino (04) e você (00)", int(list.sel_floor) == 0 and int(list.obj_floor) == 4 and int(list.player_floor) == 0, "sel=%d obj=%d you=%d" % [int(list.sel_floor), int(list.obj_floor), int(list.player_floor)])
	var min_fs := 999
	var room_ok := true
	for f in fb.keys():
		var b: Button = fb[f]
		min_fs = mini(min_fs, b.get_theme_font_size("font_size"))
		var rooms: Array = Game.rooms_for(int(f))
		if rooms.is_empty() or not str(b.text).contains(str(rooms[0])):
			room_ok = false
	q._check("nomes de sala na lista com fonte >= 24 px lógicos (16 px a 720p): %d" % min_fs, min_fs >= 24 and room_ok, "min_fs=%d" % min_fs)
	q._check("linha do destino (04) em vermelho de tinta e a do andar atual (00) em tinta cheia", (fb[4] as Button).get_theme_color("font_color").is_equal_approx(AsFitasMap.RED_UI) and (fb[0] as Button).get_theme_color("font_color").is_equal_approx(HorrorUI.INK), "")
	q._check("título grande do andar (Cinzel 54): '%s' + linha de destino" % mp._title_lbl.text, mp._title_lbl.text == "ANDAR 00" and mp._title_lbl.get_theme_font_size("font_size") == 54 and mp._dest_lbl.text.contains("ANDAR 04") and mp._dest_lbl.text.contains("ENFERMARIA"), "%s | %s" % [mp._title_lbl.text, mp._dest_lbl.text])

	# ---- 4) planta do corredor: VOCÊ (com direção) e ELEVADOR dentro do desenho
	var vr: Rect2 = view.get_global_rect()
	var mk: Dictionary = view.markers()
	q._check("corredor: VOCÊ desenhado com direção, dentro do desenho", bool(mk["player_on"]) and _pt_in(vr.position + (mk["player_at"] as Vector2), vr), str(mk["player_at"]))
	q._check("corredor: ELEVADOR marcado, dentro do desenho", mk["elevator_at"] != Vector2.INF and _pt_in(vr.position + (mk["elevator_at"] as Vector2), vr), str(mk["elevator_at"]))
	var bad0: Array = q._ui_rects_outside(mp, vp)
	q._check("100%%: nenhum rótulo/botão cortado", bad0.is_empty(), str(bad0.slice(0, 2)))
	await q._shot("mapa_andar00_corredor")

	# ---- 5) andar do destino (04): labirinto + porta da sala como DESTINO pulsante
	mp._select_floor(4)
	await q._w(0.5)
	var mk4: Dictionary = view.markers()
	q._check("andar 04: título 'ANDAR 04' e planta 'LABIRINTO + ENFERMARIA'", mp._title_lbl.text == "ANDAR 04" and mp._sub_lbl.text.contains("LABIRINTO") and mp._sub_lbl.text.contains("ENFERMARIA"), "%s | %s" % [mp._title_lbl.text, mp._sub_lbl.text])
	q._check("andar do destino: DESTINO marcado na porta da sala", bool(mk4["dest_on"]) and mk4["door_at"] != Vector2.INF and _pt_in(vr.position + (mk4["door_at"] as Vector2), vr), str(mk4["door_at"]))
	q._check("cabeçalho escreve 'DESTINO DA MISSÃO · ESTE ANDAR'", mp._dest_lbl.text.contains("ESTE ANDAR"), mp._dest_lbl.text)
	q._check("jogador fora do labirinto 04: sem marcador VOCÊ falso nesta camada", not bool(mk4["player_on"]) and int(paper.player_floor) == 0, "you=%s" % str(mk4["player_on"]))
	var pl_min := 1.0
	var pl_max := 0.0
	for i in 8:
		await q._w(0.12)
		var pv: float = paper.dest_pulse()
		pl_min = minf(pl_min, pv)
		pl_max = maxf(pl_max, pv)
	q._check("DESTINO pulsa (%.2f..%.2f em ~1 s)" % [pl_min, pl_max], pl_max - pl_min > 0.3, "")
	await q._shot("mapa_andar04_enfermaria")

	# ---- 6) outros andares: B2 e 05 (sem DESTINO aqui, mas a lista continua marcando 04)
	mp._select_floor(-2)
	await q._w(0.4)
	var mk_b2: Dictionary = view.markers()
	q._check("B2: labirinto do layout fixo, sem porta de sala e sem DESTINO", mp._title_lbl.text == "ANDAR B2" and not bool(mk_b2["dest_on"]) and mk_b2["elevator_at"] != Vector2.INF and int(list.obj_floor) == 4, "dest=%s" % str(mk_b2["dest_on"]))
	await q._shot("mapa_b2")
	mp._select_floor(5)
	await q._w(0.4)
	var mk5: Dictionary = view.markers()
	q._check("andar 05 (Capela): labirinto + CAPELA, sem DESTINO nesta camada", mp._sub_lbl.text.contains("CAPELA") and not bool(mk5["dest_on"]) and mk5["door_at"] != Vector2.INF, mp._sub_lbl.text)
	await q._shot("mapa_andar05_capela")

	# ---- 7) dentro do labirinto 04: VOCÊ + DESTINO + caminho sugerido tracejado
	Game.run["maze_floor"] = 4
	q.main._load_location("labirinto", "", false)
	await q._w(1.2)
	q._connect_player()
	mp.close()
	await q._w(0.3)
	q.main.toggle_map()
	await q._w(0.7)
	view = paper.view
	vr = view.get_global_rect()
	var mk6: Dictionary = view.markers()
	q._check("labirinto 04, jogador dentro: VOCÊ + DESTINO na porta + caminho sugerido (%d células)" % int(mk6["path_len"]), int(mp.get("_layer_floor")) == 4 and bool(mk6["player_on"]) and bool(mk6["dest_on"]) and int(mk6["path_len"]) >= 5, "you=%s dest=%s path=%d" % [str(mk6["player_on"]), str(mk6["dest_on"]), int(mk6["path_len"])])
	q._check("VOCÊ no labirinto fica dentro do desenho", _pt_in(vr.position + (mk6["player_at"] as Vector2), vr), str(mk6["player_at"]))
	await q._shot("mapa_andar04_labirinto_voce")

	# ---- 8) zoom pela roda, arraste com o botão esquerdo, teclado e R recentra
	var t0: Dictionary = view._xform(view.base_layout())
	var vpv: Viewport = view.get_viewport()
	var c: Vector2 = vr.get_center()
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	wheel.position = c
	wheel.global_position = c
	vpv.push_input(wheel, true)
	await q._frames(3)
	var t1: Dictionary = view._xform(view.base_layout())
	q._check("roda do mouse aproxima (zoom %.2f; célula %.1f → %.1f px)" % [view.zoom, float(t0["cell"]), float(t1["cell"])], view.zoom > 1.05 and float(t1["cell"]) > float(t0["cell"]) * 1.05 and (t1["origin"] as Vector2).distance_to(t0["origin"]) > 1.0, "zoom=%.2f" % view.zoom)
	var pan0: Vector2 = view.pan
	var dn := InputEventMouseButton.new()
	dn.button_index = MOUSE_BUTTON_LEFT
	dn.pressed = true
	dn.position = c
	dn.global_position = c
	vpv.push_input(dn, true)
	await q._frames(2)
	var mv := InputEventMouseMotion.new()
	mv.position = c + Vector2(-90.0, -60.0)
	mv.global_position = c + Vector2(-90.0, -60.0)
	mv.relative = Vector2(-90.0, -60.0)
	mv.button_mask = MOUSE_BUTTON_MASK_LEFT
	vpv.push_input(mv, true)
	await q._frames(2)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = c + Vector2(-90.0, -60.0)
	up.global_position = c + Vector2(-90.0, -60.0)
	vpv.push_input(up, true)
	await q._frames(2)
	await q._shot("mapa_zoom_arrastado")
	q._check("arrastar com o botão esquerdo move a planta (pan %.0f,%.0f)" % [view.pan.x, view.pan.y], (view.pan - pan0).length() > 5.0, str(view.pan))
	_key_ev(KEY_E, true)
	await q._frames(3)
	_key_ev(KEY_E, false)
	await q._frames(3)
	q._check("tecla E aproxima mais (zoom %.2f)" % view.zoom, view.zoom > 1.4, "")
	await q._tap(KEY_R)
	await q._w(0.15)
	q._check("R recentra: zoom 1.00 e pan zero", absf(view.zoom - 1.0) < 0.001 and view.pan.length() < 0.01, "zoom=%.2f pan=%s" % [view.zoom, str(view.pan)])

	# ---- 9) tecla do mapa lida do InputMap: a dica mostra a tecla e ela fecha o mapa
	var mkey := AsFitasMap.map_key()
	var mname := AsFitasMap.map_key_name()
	var hint_ok := _has_label(mp._hint_keys, mname)
	q._check("dica do rodapé mostra a tecla do InputMap ('%s')" % mname, hint_ok, mname)
	_key_ev(mkey, true)
	await q._frames(3)
	_key_ev(mkey, false)
	await q._frames(3)
	q._check("a tecla do InputMap ('%s') fecha o mapa" % mname, not mp.is_active(), "")
	q._check("rodapé usa Game.key_label('map'): '%s' é a tecla viva (M) e nenhuma dica diz TAB" % mname, mname == Game.key_label("map", "M") and mname == "M" and not _hints_have_text(mp._hint_keys, "TAB") and _has_label(mp._hint_keys, "M"), "mname=%s key_label=%s" % [mname, Game.key_label("map", "M")])
	# remapear 'map' em memória (Opções) → a dica do rodapé acompanha, sem reiniciar
	var saved_ev: Array = InputMap.action_get_events("map")
	InputMap.action_erase_events("map")
	var ev_k := InputEventKey.new()
	ev_k.physical_keycode = KEY_K
	ev_k.keycode = KEY_K
	InputMap.action_add_event("map", ev_k)
	var k_lbl := AsFitasMap.map_key_name()
	mp._refresh_hint_texts()
	var k_shown := _has_label(mp._hint_keys, "K") and not _has_label(mp._hint_keys, "M")
	q._check("remapear 'map' para K troca a dica do rodapé ('%s') sem reiniciar" % k_lbl, k_lbl == "K" and k_shown and AsFitasMap.map_key() == KEY_K, "%s shown=%s" % [k_lbl, str(k_shown)])
	InputMap.action_erase_events("map")
	for ev in saved_ev:
		InputMap.action_add_event("map", ev)
	mp._refresh_hint_texts()
	q._check("InputMap restaurado: a dica volta a '%s'" % mname, AsFitasMap.map_key_name() == mname and _has_label(mp._hint_keys, "M") and not _has_label(mp._hint_keys, "K"), AsFitasMap.map_key_name())

	# ---- 10) OSD 125 % / 150 % e moldura 4:3: nada cortado, lista e legenda sem sobrepor
	q.main.toggle_map()
	await q._w(0.6)
	mp._select_floor(4)
	await q._w(0.4)
	for sc in [1.25, 1.5]:
		Game.set_setting("osd_scale", sc, false)
		Game.settings_changed.emit()
		await q._w(0.4)
		var bad: Array = q._ui_rects_outside(mp, vp)
		var lr: Rect2 = (mp.get("_floors_box") as Control).get_global_rect()
		var gr: Rect2 = (mp.get("_legend") as Control).get_global_rect()
		var leg_ok: bool = lr.end.y <= gr.position.y + 1.0 and gr.end.y <= vp.y + 1.0
		var prs: Rect2 = (mp.get("_drawing") as Control).get_global_rect()
		q._check("OSD %d%%: nada cortado, lista e legenda sem sobrepor, papel %.0f%% da altura" % [int(sc * 100.0), prs.size.y / vp.y * 100.0], bad.is_empty() and leg_ok and prs.size.y >= 0.70 * vp.y, "bad=%s list_end=%.0f leg_y=%.0f" % [str(bad.slice(0, 2)), lr.end.y, gr.position.y])
		if sc > 1.4:
			await q._shot("mapa_osd150")
	Game.set_setting("osd_scale", 1.0, false)
	Game.settings_changed.emit()
	await q._w(0.3)
	Game.set_setting("moldura_43", true, false)
	Game.settings_changed.emit()
	await q._w(0.4)
	var w43 := vp.y * 4.0 / 3.0
	var lim43 := Rect2(roundf((vp.x - w43) * 0.5), 0.0, w43, vp.y)
	var bad43: Array = _ui_outside_rect(mp, lim43)
	var pr43: Rect2 = (mp.get("_drawing") as Control).get_global_rect()
	q._check("moldura 4:3: tudo dentro do quadro 4:3 e papel com %.0f%% da altura" % [pr43.size.y / vp.y * 100.0], bad43.is_empty() and lim43.grow(2.0).encloses(pr43) and pr43.size.y >= 0.70 * vp.y, "bad=%s paper=%s" % [str(bad43.slice(0, 2)), str(pr43)])
	await q._shot("mapa_moldura43")
	Game.set_setting("osd_scale", 1.5, false)
	Game.settings_changed.emit()
	await q._w(0.4)
	var bad43b: Array = _ui_outside_rect(mp, lim43.grow(2.0))
	var pr43b: Rect2 = (mp.get("_drawing") as Control).get_global_rect()
	q._check("moldura 4:3 + OSD 150%%: tudo dentro do quadro e papel com %.0f%% da altura" % [pr43b.size.y / vp.y * 100.0], bad43b.is_empty() and lim43.grow(2.0).encloses(pr43b) and pr43b.size.y >= 0.70 * vp.y, "bad=%s paper=%s" % [str(bad43b.slice(0, 2)), str(pr43b)])
	await q._shot("mapa_moldura43_osd150")
	Game.set_setting("moldura_43", false, false)
	Game.set_setting("osd_scale", 1.0, false)
	Game.settings_changed.emit()
	await q._w(0.3)

	# ---- 11) resoluções reais da janela: 1280x720, 1920x1080 e 2560x1440
	# (o jogo usa canvas_items + expand: o quadro lógico é 1920x1080 e o layout é o
	#  mesmo; a janela só muda a densidade de pixels — mede o quadro lógico e o
	#  que está em px físicos nas capturas)
	var win0 := DisplayServer.window_get_size()
	var res_list: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1440)]
	for rs in res_list:
		DisplayServer.window_set_size(rs)
		await q._frames(6)
		await q._w(0.5)
		var got := DisplayServer.window_get_size()
		var vpr: Vector2 = q.main.map.get_viewport().get_visible_rect().size
		var badr: Array = q._ui_rects_outside(mp, vpr)
		var prr: Rect2 = (mp.get("_drawing") as Control).get_global_rect()
		var lr2: Rect2 = (mp.get("_floors_box") as Control).get_global_rect()
		var gr2: Rect2 = (mp.get("_legend") as Control).get_global_rect()
		var ok_r: bool = badr.is_empty() and lr2.end.y <= gr2.position.y + 1.0 and gr2.end.y <= vpr.y + 1.0 and prr.size.y >= 0.70 * vpr.y
		q._check("resolução %dx%d: janela %s, quadro lógico %s, nada cortado, papel %.0f%% da altura e lista/legenda sem sobrepor" % [rs.x, rs.y, str(got), str(vpr), prr.size.y / vpr.y * 100.0], got == rs and ok_r, "bad=%s list_end=%.0f leg_y=%.0f paper=%s" % [str(badr.slice(0, 2)), lr2.end.y, gr2.position.y, str(prr)])
		await q._shot("mapa_res_%dx%d" % [rs.x, rs.y])
	DisplayServer.window_set_size(win0)
	await q._frames(6)
	await q._w(0.3)
	mp.close()
	await q._w(0.3)
	q._check("fechar o mapa devolve o controle", not mp.is_active() and not bool(q.main.get("_modal")), "")
	Game.save_disabled = false
