extends RefCounted
## Fase de QA `bateria` — ícone de bateria da câmera (scripts/asfitas/battery_widget.gd).
## Rode:  bash C:/dm-work/agents/tools/qa_slot.sh a04 bateria
## Capturas (mesma pose de câmera em 100/75/50/25/10/0 %): bateria_corredor_*, bateria_porta_* (porta branca,
## cena clara), bateria_nv (visão noturna ligada). As capturas rodam também no HUD antigo (só usam
## `hud.set_battery`), então a mesma fase serve de "antes" x "depois".

const LEVELS := [["100", 1.0], ["75", 0.75], ["50", 0.5], ["25", 0.25], ["10", 0.10], ["0", 0.0]]
const DOOR_LEVELS := [["100", 1.0], ["50", 0.5], ["10", 0.10]]


static func _pose(q, pos: Vector3, yaw: float, pitch: float) -> void:
	q.main.player.teleport(pos, yaw)
	q.main.player.set_pitch(pitch)
	await q._pframes(6)
	await q._frames(3)


## Espera o instante bom do pulso/pisca para a captura sair determinística (só existe no widget novo).
static func _wait_alpha(q, b, prop: String, want_high: bool, timeout: float = 2.5) -> void:
	var g = b.get("glyph") if b != null else null
	if g == null or g.get(prop) == null:
		await q._w(0.2)
		return
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(timeout * 1000.0):
		var a := float(g.get(prop))
		if (want_high and a >= 0.93) or (not want_high and a <= 0.35):
			return
		await q._frames(1)


static func _red(c: Color) -> bool:
	return c.r > 0.75 and c.g < 0.35 and c.b < 0.30


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	q.main._load_location("corredor", "", false)
	await q._w(1.0)
	q._connect_player()
	var h: Hud = q.main.hud
	var player = q.main.player
	q._check("HUD e jogador existem no corredor", h != null and player != null and q.main.current_location == "corredor", "loc=%s" % str(q.main.current_location))
	if h == null or player == null:
		return
	var orig: Dictionary = Game.settings.duplicate(true)
	var b = h._battery

	# ------------------------------------------------ 1) capturas: pose do corredor (quadro à esquerda, porta branca à direita)
	await q._w(4.9)   # cartão da sala sai e o rastreador assenta
	await _pose(q, Vector3(0.15, 0.05, -1.2), 0.0, -0.04)
	q.main.call("set_process", false)   # o nível exibido passa a ser o que a fase manda (o player continua processando)
	player.set_night_vision(false)
	h.set_night_vision(false)
	for kv in LEVELS:
		var lv: float = kv[1]
		h.set_battery(lv)
		await q._frames(3)
		if lv <= 0.0:
			await _wait_alpha(q, b, "shell_alpha", true)
		elif lv <= 0.2:
			await _wait_alpha(q, b, "last_alpha", true)
		await q._shot("bateria_corredor_%s" % str(kv[0]))

	# pose da porta branca (cena clara): de frente para a porta de manutenção, a chapa branca atrás do canto
	await _pose(q, Vector3(1.40, 0.05, -5.8), -1.5708, -0.08)
	for kv in DOOR_LEVELS:
		var lv: float = kv[1]
		h.set_battery(lv)
		await q._frames(3)
		if lv <= 0.2:
			await _wait_alpha(q, b, "last_alpha", true)
		await q._shot("bateria_porta_%s" % str(kv[0]))

	# visão noturna ligada (pose do corredor de novo), com o player dirigindo o HUD de verdade
	await _pose(q, Vector3(0.15, 0.05, -1.2), 0.0, -0.04)
	player.battery = 47.0
	q.main.call("set_process", true)
	await q._frames(3)
	player.set_night_vision(true)
	await q._w(0.8)
	await q._shot("bateria_nv")
	player.set_night_vision(false)
	await q._frames(3)
	q.main.call("set_process", false)   # daqui em diante quem manda no nível exibido é a fase

	# ------------------------------------------------ 2) checagens do widget novo
	var new_api: bool = b != null and b.has_method("full_cells") and b.has_method("cell_fill") and b.get("glyph") != null
	q._check("bateria: widget novo (ícone com 5 células) substitui o rótulo + linha fina antigos", new_api and h.get("_battery_label") == null, "battery=%s" % str(b))
	if not new_api:
		for k in orig.keys():
			Game.settings[k] = orig[k]
		Game.settings_changed.emit()
		return

	# 2.1 geometria: 96×40 lógicos = 64 px de largura a 720p (faixa pedida 56–72), na margem inferior direita
	var vp: Rect2 = q.get_viewport().get_visible_rect()
	Game.set_setting("osd_scale", 1.0, false)
	Game.settings_changed.emit()
	await q._frames(4)
	var g: Control = b.glyph
	var gr: Rect2 = b.get_global_rect()
	var w720: float = g.size.x * 720.0 / vp.size.y
	q._check("bateria: ícone 96×40 lógicos (%.0f px de largura a 720p, faixa 56–72) e bloco na margem inferior direita" % w720,
		w720 >= 56.0 and w720 <= 72.0 and gr.size.x >= g.size.x and gr.end.x <= vp.end.x + 0.5 and gr.end.y <= vp.end.y + 0.5 and absf((vp.end.x - gr.end.x) - 96.0) <= 2.0 and absf((vp.end.y - gr.end.y) - 92.0) <= 2.0 and b.mouse_filter == Control.MOUSE_FILTER_IGNORE,
		"icon=%s w720=%.1f rect=%s vp=%s" % [str(g.size), w720, str(gr), str(vp)])
	q._check("bateria: legenda em IBM Plex Mono 15 com contorno escuro (legível em cena clara)", b.caption.text == "bateria" and b.caption.get_theme_font("font").resource_path.ends_with("IBMPlexMono-Regular.ttf") and b.caption.get_theme_font_size("font_size") == 15 and int(b.caption.get_theme_constant("outline_size")) >= 3, "texto='%s' fonte=%d" % [b.caption.text, b.caption.get_theme_font_size("font_size")])

	# 2.2 células: nº de células cheias (e fração da última) acompanha o nível
	var ok_cells := true
	var det := ""
	for kv in [["100", 1.0, 5, 5, 1.0], ["75", 0.75, 3, 4, 0.75], ["50", 0.5, 2, 3, 0.5], ["25", 0.25, 1, 2, 0.25], ["10", 0.10, 0, 1, 0.5], ["0", 0.0, 0, 0, 0.0]]:
		h.set_battery(float(kv[1]))
		await q._frames(2)
		var full: int = b.full_cells()
		var lit: int = b.lit_cells()
		var last_fill: float = float(b.cell_fill(lit - 1)) if lit > 0 else 0.0
		var soma := 0.0
		for i in b.cell_count():
			soma += float(b.cell_fill(i))
		var ok: bool = full == int(kv[2]) and lit == int(kv[3]) and absf(soma - float(kv[1]) * 5.0) < 0.001 and absf(last_fill - float(kv[4])) < 0.001 and absf(b.ratio - float(kv[1])) < 0.001
		if not ok:
			det += "%s%%: cheias=%d acesas=%d soma=%.2f última=%.2f ratio=%.3f | " % [str(kv[0]), full, lit, soma, last_fill, b.ratio]
		ok_cells = ok_cells and ok
	q._check("bateria: células descem com o nível (100→5, 75→3+¾, 50→2+½, 25→1+¼, 10→½, 0→vazia)", ok_cells and b.cell_count() == 5, det)

	# 2.3 cores e estados (cada leitura logo depois do set_battery correspondente)
	h.set_battery(1.0)
	await q._frames(2)
	var c_full: Color = b.level_color()
	h.set_battery(0.30)
	await q._frames(2)
	var c_amber: Color = b.level_color()
	var st_amber: String = b.state
	var low_amber: bool = b.low
	h.set_battery(0.15)
	await q._frames(2)
	var c_low: Color = b.level_color()
	var st_low: String = b.state
	var low_15: bool = b.low
	var crit_15: bool = b.critical
	h.set_battery(0.05)
	await q._frames(2)
	var c_crit: Color = b.level_color()
	var st_crit: String = b.state
	var crit_05: bool = b.critical
	h.set_battery(0.0)
	await q._frames(2)
	var c_empty: Color = b.level_color()
	var st_empty: String = b.state
	var empty_0: bool = b.empty
	var crit_0: bool = b.critical
	q._check("bateria: cheia = branco-quente; 30% = âmbar; <20% = vermelho (baixo, crítico e vazio)",
		c_full.r > 0.9 and c_full.g > 0.85 and c_full.b > 0.75 and c_full.r - c_full.b < 0.25 and c_amber.r > 0.8 and c_amber.g > 0.55 and c_amber.b < 0.45 and c_amber.r - c_amber.b > 0.4 and _red(c_low) and _red(c_crit) and _red(c_empty),
		"cheia=%s âmbar=%s baixa=%s crítica=%s vazia=%s" % [str(c_full), str(c_amber), str(c_low), str(c_crit), str(c_empty)])
	q._check("bateria: estados — 30% normal, 15% baixo, 5% crítico, 0% vazio",
		st_amber == "ok" and not low_amber and st_low == "low" and low_15 and not crit_15 and st_crit == "critical" and crit_05 and st_empty == "empty" and empty_0 and not crit_0,
		"30%%=%s 15%%=%s 5%%=%s 0%%=%s" % [st_amber, st_low, st_crit, st_empty])
	# rótulos de texto por estado
	h.set_battery(0.12)
	await q._frames(2)
	var cap_low: String = b.caption.text
	var cap_low_col: Color = b.caption.get_theme_color("font_color")
	h.set_battery(0.0)
	await q._frames(2)
	var cap_empty: String = b.caption.text
	var cap_empty_col: Color = b.caption.get_theme_color("font_color")
	q._check("bateria: texto curto acompanha o estado ('bateria fraca' em 12% e 'sem bateria' em 0%, em vermelho)",
		cap_low == "bateria fraca" and cap_empty == "sem bateria" and _red(cap_low_col) and _red(cap_empty_col),
		"12%%='%s' 0%%='%s'" % [cap_low, cap_empty])

	# 2.4 pisca + glitch em ≤8% (sem fotossensibilidade / sem reduzir_vhs)
	Game.set_setting("fotossensibilidade", false, false)
	Game.set_setting("reduzir_vhs", false, false)
	Game.settings_changed.emit()
	h.set_battery(0.05)
	await q._frames(2)
	var lo := 9.0
	var hi := -1.0
	var glitch_seen := false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 3600:
		lo = minf(lo, float(b.last_cell_alpha()))
		hi = maxf(hi, float(b.last_cell_alpha()))
		if float(b.glitch_strength()) > 0.0:
			glitch_seen = true
		await q._frames(1)
	q._check("bateria ≤8%: a última célula pisca (acende/apaga) e solta um glitch VHS curto", lo < 0.30 and hi > 0.90 and glitch_seen, "last_alpha %.2f..%.2f glitch=%s" % [lo, hi, str(glitch_seen)])

	# 2.5 pulso lento em 15% (baixo, mas acima do crítico)
	h.set_battery(0.15)
	await q._frames(2)
	lo = 9.0
	hi = -1.0
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1700:
		lo = minf(lo, float(b.last_cell_alpha()))
		hi = maxf(hi, float(b.last_cell_alpha()))
		await q._frames(1)
	var glitch_low := float(b.glitch_strength()) > 0.0
	q._check("bateria 15%: pulso lento (a última célula respira entre ~0,25 e 1,0; sem glitch)", lo > 0.15 and lo < 0.45 and hi > 0.9 and not glitch_low, "last_alpha %.2f..%.2f" % [lo, hi])

	# 2.6 fotossensibilidade: sem piscar rápido (pulso suave que nunca apaga de todo)
	Game.set_setting("fotossensibilidade", true, false)
	Game.settings_changed.emit()
	h.set_battery(0.05)
	await q._frames(2)
	var p_lo := 9.0
	var p_hi := -1.0
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1600:
		p_lo = minf(p_lo, float(b.last_cell_alpha()))
		p_hi = maxf(p_hi, float(b.last_cell_alpha()))
		await q._frames(1)
	h.set_battery(0.0)
	await q._frames(2)
	lo = 9.0
	hi = -1.0
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1800:
		lo = minf(lo, float(b.shell_alpha()))
		hi = maxf(hi, float(b.shell_alpha()))
		await q._frames(1)
	q._check("fotossensibilidade: ≤8% e 0% viram pulso suave (nunca apagam de todo, sem piscar rápido)", p_lo >= 0.32 and p_hi > 0.9 and lo >= 0.32 and hi > 0.9, "crítico %.2f..%.2f vazio %.2f..%.2f" % [p_lo, p_hi, lo, hi])
	Game.set_setting("fotossensibilidade", false, false)
	Game.settings_changed.emit()

	# 2.7 0% pisca sem fotossensibilidade (e a legenda pisca junto)
	h.set_battery(0.0)
	await q._frames(2)
	lo = 9.0
	hi = -1.0
	var cap_follow := true
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1300:
		lo = minf(lo, float(b.shell_alpha()))
		hi = maxf(hi, float(b.shell_alpha()))
		if absf(b.caption.modulate.a - float(b.shell_alpha())) > 0.02:
			cap_follow = false
		await q._frames(1)
	q._check("bateria 0%: vermelho vazio pisca (1 Hz) e a legenda pisca junto", lo < 0.30 and hi > 0.90 and cap_follow, "shell %.2f..%.2f legenda_junto=%s" % [lo, hi, str(cap_follow)])

	# 2.8 reduzir_vhs: sem glitch
	Game.set_setting("reduzir_vhs", true, false)
	Game.settings_changed.emit()
	h.set_battery(0.05)
	await q._frames(2)
	glitch_seen = false
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 2000:
		if float(b.glitch_strength()) > 0.0:
			glitch_seen = true
		await q._frames(1)
	q._check("reduzir_vhs: o glitch VHS do nível crítico não aparece", not glitch_seen, "")
	Game.set_setting("reduzir_vhs", false, false)
	Game.settings_changed.emit()

	# 2.9 osd_scale
	Game.set_setting("osd_scale", 1.5, false)
	Game.settings_changed.emit()
	await q._frames(4)
	var g150: Vector2 = g.size
	var f150: int = b.caption.get_theme_font_size("font_size")
	var r150: Rect2 = b.get_global_rect()
	q._check("osd_scale 150%: ícone 144×60, legenda 23 px, bloco dentro da tela", absf(g150.x - 144.0) <= 1.0 and absf(g150.y - 60.0) <= 1.0 and f150 == 23 and vp.encloses(r150) and absf((vp.end.x - r150.end.x) - 144.0) <= 2.0, "icon=%s fonte=%d rect=%s" % [str(g150), f150, str(r150)])
	Game.set_setting("osd_scale", 1.0, false)
	Game.settings_changed.emit()
	await q._frames(4)

	# 2.10 "● NV" mora no widget, ao lado da bateria (verde, só com a visão noturna ligada)
	h.set_night_vision(false)
	await q._frames(1)
	var nv_hidden_off: bool = not h._nv.visible
	var nv_in_widget: bool = b.is_ancestor_of(h._nv)
	h.set_night_vision(true)
	await q._frames(2)
	var nv_col: Color = h._nv.get_theme_color("font_color")
	q._check("indicador '● NV' integrado ao widget (acima da bateria), mono 15, verde, só aparece com a NV ligada",
		nv_hidden_off and nv_in_widget and h._nv.visible and str(h._nv.text) == "● NV" and h._nv.get_theme_font_size("font_size") == 15 and nv_col.g > 0.9 and nv_col.g > nv_col.r + 0.2 and nv_col.b < nv_col.g,
		"no_widget=%s col=%s" % [str(nv_in_widget), str(nv_col)])
	h.set_night_vision(false)

	# 2.11 acompanha o player em tempo real: 20 s de visão noturna (0,62 %/s ≈ 12 pontos)
	q.main.call("set_process", true)   # o main volta a alimentar hud.set_battery(player.battery_ratio())
	player.set_night_vision(false)
	await q._frames(2)
	player.battery = 60.0
	player.set_night_vision(true)
	await q._frames(4)
	var b_start: float = b.ratio
	var p_start: float = player.battery_ratio()
	var ok_follow: bool = absf(b_start - p_start) < 0.01
	var max_gap := 0.0
	var t1 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t1 < 20000:
		await q._frames(6)
		var gap: float = absf(b.ratio - player.battery_ratio())
		max_gap = maxf(max_gap, gap)
		if gap > 0.002:
			ok_follow = false
	await q._frames(2)
	var drop_p: float = p_start - player.battery_ratio()
	var drop_b: float = b_start - b.ratio
	var want_full: int = int(floor(b.ratio * 5.0 + 0.000001))
	q._check("bateria acompanha o player em tempo real: 20 s de NV drenam ~12 pontos no ícone e nas células",
		ok_follow and max_gap < 0.002 and absf(b.ratio - player.battery_ratio()) < 0.002 and drop_p > 0.10 and drop_p < 0.15 and absf(drop_b - drop_p) < 0.005 and b.full_cells() == want_full,
		"player %.3f→%.3f widget %.3f→%.3f (Δ%.3f/Δ%.3f) maior_lag=%.4f cheias=%d/%d" % [p_start, player.battery_ratio(), b_start, b.ratio, drop_p, drop_b, max_gap, b.full_cells(), want_full])
	player.set_night_vision(false)
	await q._frames(2)
	await q._shot("bateria_apos_drenagem")
	q.main.call("set_process", false)

	# 2.12 set_battery limita o valor (0..1)
	h.set_battery(2.5)
	await q._frames(1)
	var hi_ok: bool = absf(b.ratio - 1.0) < 0.001
	h.set_battery(-0.4)
	await q._frames(1)
	var lo_ok: bool = absf(b.ratio - 0.0) < 0.001
	q._check("set_battery limita o valor a 0..1", hi_ok and lo_ok, "")

	# restaura ajustes
	for k in orig.keys():
		Game.settings[k] = orig[k]
	Game.settings_changed.emit()
	await q._frames(2)
