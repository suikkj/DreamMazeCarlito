extends RefCounted
## Fase de QA "opcoes" (a02_opcoes): cada opção da tela de Opções muda o estado
## REAL do motor (DisplayServer, Viewport, Environment, AudioServer, InputMap,
## player, HUD), persiste em user://dreammaze_settings.json e recarrega igual.
## Também garante que --qa-offscreen não mexe em janela/monitor/resolução.
##   bash C:/dm-work/agents/tools/qa_slot.sh t1 opcoes


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	q.main._load_location("corredor", "", false)
	await q._w(1.2)
	q._connect_player()
	var main = q.main
	var player = main.player
	var vp: Viewport = q.get_viewport()
	var env: Environment = main.env_node.environment
	var orig: Dictionary = Game.settings.duplicate(true)
	var lock0: bool = Game.qa_lock_window
	var w0 := {"mode": DisplayServer.window_get_mode(), "size": DisplayServer.window_get_size(), "pos": DisplayServer.window_get_position()}
	var vp_size: Vector2 = vp.get_visible_rect().size

	# ---------------------------------------------------------------- 0) QA não toca na janela
	q._check("QA offscreen: janela travada para as opções (qa_lock_window + qa_no_capture)", lock0 and Game.qa_no_capture and main._qa_offscreen, "lock=%s cap=%s off=%s" % [str(lock0), str(Game.qa_no_capture), str(main._qa_offscreen)])
	Game.set_setting("window_mode", 1, false)
	Game.set_setting("resolution", "1600x900", false)
	await q._frames(3)
	q._check("--qa-offscreen: mudar modo/tamanho de janela NÃO altera DisplayServer (modo, tamanho, posição)", DisplayServer.window_get_mode() == w0["mode"] and DisplayServer.window_get_size() == w0["size"] and DisplayServer.window_get_position() == w0["pos"], "mode=%d size=%s pos=%s" % [DisplayServer.window_get_mode(), str(DisplayServer.window_get_size()), str(DisplayServer.window_get_position())])
	Game.set_setting("window_mode", 0, false)
	Game.set_setting("resolution", str(orig["resolution"]), false)
	await q._frames(2)

	# ---------------------------------------------------------------- abre pelo caminho real (pausa → opções)
	await q._tap(KEY_ESCAPE)
	await q._w(0.5)
	var p = main.pause
	q._check("ESC abre a pausa", p != null and p.visible and q.get_tree().paused, "")
	p.open_settings()
	await q._w(0.4)
	var o: AsFitasOptions = p._options
	if not q._check("pausa → 'opções' abre a tela orientada a dados", o != null and o.visible, ""):
		return

	# ---------------------------------------------------------------- 1) estrutura da lista
	var kinds := {}
	var secs := 0
	var empty_txt: Array = []
	var keys_seen := {}
	var dup_keys: Array = []
	for i in o._descs.size():
		var d: Dictionary = o._descs[i]
		var knd := str(d["kind"])
		kinds[knd] = int(kinds.get(knd, 0)) + 1
		if knd == "section":
			secs += 1
			continue
		var kk := str(d.get("key", ""))
		if kk == "" or keys_seen.has(kk):
			dup_keys.append(kk)
		keys_seen[kk] = true
		if knd != "action" and o._value_text(i) == "":
			empty_txt.append(kk)
	q._check("lista orientada a dados: %d linhas + %d seções, tipos section/bar/range/choice/choice_str/toggle/keybind/action" % [o._rows.size(), secs], secs >= 7 and o._rows.size() >= 40 and o._rows.size() == o._values.size() and kinds.has("section") and kinds.has("keybind") and kinds.has("action") and kinds.has("choice_str") and kinds.has("toggle"), str(kinds))
	q._check("toda linha tem chave única e valor textual (nenhuma linha vazia)", dup_keys.is_empty() and empty_txt.is_empty(), "dup=%s vazias=%s" % [str(dup_keys), str(empty_txt)])
	var idx_mode := o.desc_index("window_mode")
	q._check("abre com o foco na 1ª linha ('modo de janela') e a ajuda do item selecionado visível", o._selected == idx_mode and o._rows[o.row_of(idx_mode)].has_focus() and o._help.text.length() > 10, "sel=%d help='%s'" % [o._selected, o._help.text])
	q._check("layout: lista rolável dentro do viewport e nada vaza (1280×720 lógicos)", q._ui_rects_outside_scroll(o, vp_size).is_empty() and o._scroll.get_global_rect().end.x <= vp_size.x + 1.0 and o._scroll.get_global_rect().end.y <= vp_size.y + 1.0 and o._list.size.y > o._scroll.size.y, str(q._ui_rects_outside_scroll(o, vp_size).slice(0, 2)))
	await q._shot("opcoes_tela")
	# rolando: cada seção alcançável; a última linha aparece inteira na lista
	o.focus_key("quality_preset")
	await q._frames(4)
	q._check("rolagem: 'qualidade gráfica' (renderização) entra na área visível da lista", o._scroll.get_global_rect().intersects(o._rows[o.row_of(o.desc_index("quality_preset"))].get_global_rect()), "")
	await q._shot("opcoes_renderizacao")
	o.focus_key("master")
	await q._frames(4)
	await q._shot("opcoes_som")
	o.focus_key("bind:interact")
	await q._frames(4)
	await q._shot("opcoes_teclas")
	o.focus_key("legendas")
	await q._frames(4)
	await q._shot("opcoes_acessibilidade")
	o.focus_key("act:reset")
	await q._frames(4)
	var last_row: Button = o._rows[o.row_of(o.desc_index("act:reset"))]
	q._check("última linha ('restaurar padrões') alcançável rolando e inteira dentro da área da lista", last_row.is_visible_in_tree() and o._scroll.get_global_rect().encloses(last_row.get_global_rect().grow(-2.0)), "row=%s scroll=%s" % [str(last_row.get_global_rect()), str(o._scroll.get_global_rect())])
	await q._shot("opcoes_fim")

	# ---------------------------------------------------------------- 2) SOM: 7 buses próprios
	for b in [["master", "Master"], ["music", "Music"], ["sfx", "SFX"], ["ambience", "Ambience"], ["creature", "Creature"], ["ui", "UI"], ["voice", "Voice"]]:
		var bidx := AudioServer.get_bus_index(StringName(b[1]))
		Game.set_setting(str(b[0]), 0.5, false)
		await q._frames(2)
		var want := SettingsApply.bus_db_for(str(b[0]), 0.5)
		q._check("bus %s responde a '%s': 50%% → %.1f dB" % [b[1], b[0], want], bidx >= 0 and absf(AudioServer.get_bus_volume_db(bidx) - want) < 0.05, "db=%.2f esperado=%.2f" % [AudioServer.get_bus_volume_db(bidx) if bidx >= 0 else 0.0, want])
	var sends_ok := true
	for b in [["Music", "MusicDuck"], ["SFX", "Master"], ["Ambience", "Master"], ["Creature", "Master"], ["UI", "Master"], ["Voice", "Master"]]:
		var si := AudioServer.get_bus_index(StringName(str(b[0])))
		if si < 0 or str(AudioServer.get_bus_send(si)) != str(b[1]):
			sends_ok = false
	q._check("roteamento dos buses preservado (Music → MusicDuck; SFX/Ambience/Creature/UI/Voice → Master)", sends_ok and str(o._value_text(o.desc_index("ui"))).contains("50%"), str(o._value_text(o.desc_index("ui"))))
	# mudo ao perder o foco
	Game.set_setting("mute_unfocused", true, false)
	var m_bus := AudioServer.get_bus_index(&"Master")
	SettingsApply.apply_focus_mute(Game, false, true)
	var muted_lost := AudioServer.is_bus_mute(m_bus)
	SettingsApply.apply_focus_mute(Game, true, true)
	var unmuted_back := not AudioServer.is_bus_mute(m_bus)
	# em QA (qa_no_capture) o aviso de foco do sistema é ignorado
	Game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var qa_kept := not AudioServer.is_bus_mute(m_bus)
	q._check("'silenciar ao perder o foco': Master mudo sem foco, volta com foco; em QA offscreen o evento de foco é ignorado", muted_lost and unmuted_back and qa_kept and bool(Game.settings["mute_unfocused"]), "lost=%s back=%s qa=%s" % [str(muted_lost), str(unmuted_back), str(qa_kept)])
	# saída de áudio (dispositivo) só se o Godot expõe mais de um
	var devs := AudioServer.get_output_device_list()
	if devs.size() > 1:
		Game.set_setting("audio_device_index", 0, false)
		await q._frames(2)
		q._check("saída de áudio: índice 0 → AudioServer.output_device = '%s' (linha presente)" % str(devs[0]), AudioServer.output_device == str(devs[0]) and o.desc_index("audio_device_index") >= 0 and devs.size() >= 2, "device='%s' lista=%d" % [AudioServer.output_device, devs.size()])
	else:
		q._check("saída de áudio: só '%s' exposto → linha escondida" % str(devs[0] if devs.size() > 0 else "—"), o.desc_index("audio_device_index") == -1, "lista=%d" % devs.size())
	Game.set_setting("master", float(orig["master"]), false)
	Game.set_setting("music", float(orig["music"]), false)
	Game.set_setting("sfx", float(orig["sfx"]), false)
	Game.set_setting("ambience", float(orig["ambience"]), false)
	Game.set_setting("creature", float(orig["creature"]), false)
	Game.set_setting("ui", float(orig["ui"]), false)
	Game.set_setting("voice", float(orig["voice"]), false)
	await q._frames(2)
	var vols_ok := true
	for b in [["master", "Master"], ["music", "Music"], ["sfx", "SFX"], ["ambience", "Ambience"], ["creature", "Creature"], ["ui", "UI"], ["voice", "Voice"]]:
		var vi := AudioServer.get_bus_index(StringName(b[1]))
		if absf(AudioServer.get_bus_volume_db(vi) - SettingsApply.bus_db_for(str(b[0]), float(orig[b[0]]))) > 0.05:
			vols_ok = false
	q._check("volumes originais restaurados nos 7 buses", vols_ok, "")

	# ---------------------------------------------------------------- 3) VSync / FPS / brilho
	Game.set_setting("vsync", 0, false)
	await q._frames(2)
	var v0 := DisplayServer.window_get_vsync_mode()
	Game.set_setting("vsync", 1, false)
	await q._frames(2)
	var v1 := DisplayServer.window_get_vsync_mode()
	Game.set_setting("vsync", 2, false)
	await q._frames(2)
	var v2 := DisplayServer.window_get_vsync_mode()
	Game.set_setting("vsync", int(orig["vsync"]), false)
	q._check("vsync: desligado/ligado/adaptativo chega no DisplayServer (%d/%d/%d)" % [v0, v1, v2], v0 == DisplayServer.VSYNC_DISABLED and v1 == DisplayServer.VSYNC_ENABLED and v2 == DisplayServer.VSYNC_ADAPTIVE, "got %d/%d/%d" % [v0, v1, v2])
	Game.set_setting("max_fps", 120, false)
	await q._frames(2)
	var fps120 := Engine.max_fps
	Game.set_setting("max_fps", 0, false)
	await q._frames(2)
	q._check("limite de fps: 120 → Engine.max_fps = 120; ilimitado → 0", fps120 == 120 and Engine.max_fps == 0, "%d/%d" % [fps120, Engine.max_fps])
	Game.set_setting("brightness", 1.2, false)
	await q._frames(2)
	var br := env.adjustment_brightness
	Game.set_setting("brightness", 1.0, false)
	await q._frames(2)
	q._check("brilho/gama: 120% → Environment.adjustment_brightness = 1.2; 100% → 1.0", absf(br - 1.2) < 0.001 and absf(env.adjustment_brightness - 1.0) < 0.001, "br=%.3f" % br)

	# ---------------------------------------------------------------- 4) TELA: modo de janela + tamanho (aplicar / manter / reverter)
	var avail: Array = SettingsApply.res_values()
	var scr_sz := DisplayServer.screen_get_size(SettingsApply.current_screen())
	var fits_ok := avail.has("auto")
	for r in SettingsApply.RESOLUTIONS:
		var px: Vector2i = SettingsApply.res_px(r)
		if (px.x <= scr_sz.x and px.y <= scr_sz.y) != avail.has(r):
			fits_ok = false
	q._check("presets de resolução: só habilita os que cabem no monitor %s (tela %s) + 'ajustar ao monitor'" % [str(avail), str(scr_sz)], fits_ok, str(avail))
	if DisplayServer.get_screen_count() > 1:
		q._check("monitor: mais de um monitor (%d) → linha 'monitor' presente" % DisplayServer.get_screen_count(), o.desc_index("monitor") >= 0, "")
	else:
		q._check("monitor: um monitor só → linha 'monitor' escondida", o.desc_index("monitor") == -1, "")
	var presets: Array = avail.filter(func(x): return str(x) != "auto")
	var big := str(presets[presets.size() - 1])

	Game.qa_lock_window = false
	var im := o.desc_index("window_mode")
	o.focus_key("window_mode")
	await q._frames(2)
	await q._tap(KEY_RIGHT)   # janela → tela cheia (fica pendente)
	await q._w(0.2)
	q._check("modo de janela: ←→ deixa 'TELA CHEIA · pendente' sem tocar no motor ainda", str(o._value_text(im)).begins_with("TELA CHEIA") and str(o._value_text(im)).contains("pendente") and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED and int(o._pending.get("window_mode", -1)) == 1, "txt='%s' mode=%d" % [o._value_text(im), DisplayServer.window_get_mode()])
	q._check("linha 'aplicar alterações de tela' mostra 'pendente (1)' e a linha do modo fica em foco", str(o._value_text(o.desc_index("act:apply_video"))).contains("pendente (1)"), str(o._value_text(o.desc_index("act:apply_video"))))
	o.apply_pending()
	await q._w(0.6)
	q._check("aplicar: TELA CHEIA chega no DisplayServer (WINDOW_MODE_FULLSCREEN)", DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN, "mode=%d" % DisplayServer.window_get_mode())
	q._check("'manter alterações?' aberto com contagem de 10 s", o._confirm_mode == "apply" and o._confirm.visible and o._confirm_left > 8.0 and o._confirm_title.text == "manter alterações?" and o._confirm_count.text.contains("revertendo em"), "mode=%s left=%.1f" % [o._confirm_mode, o._confirm_left])
	await q._shot("opcoes_confirmar")
	o.confirm_revert()
	await q._w(0.6)
	var res0: Vector2i = SettingsApply.res_px(str(orig["resolution"]))
	q._check("reverter: volta para janela 1280×720, descarta o pendente e fecha a confirmação", DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED and DisplayServer.window_get_size() == res0 and int(Game.settings["window_mode"]) == 0 and o._pending.is_empty() and o._confirm_mode == "" and not o._confirm.visible, "mode=%d size=%s esperado=%s wm=%s pend=%s cmode='%s' cvis=%s" % [DisplayServer.window_get_mode(), str(DisplayServer.window_get_size()), str(res0), str(Game.settings["window_mode"]), str(o._pending), o._confirm_mode, str(o._confirm.visible)])
	# sem borda
	o.set_pending("window_mode", 2)
	o.apply_pending()
	await q._w(0.6)
	var scr_now := SettingsApply.current_screen()
	# no Windows o backend do Godot reporta a janela sem borda do tamanho da tela
	# como WINDOW_MODE_EXCLUSIVE_FULLSCREEN (4) — o que vale é: sem moldura + tela cheia
	var bmode := DisplayServer.window_get_mode()
	q._check("sem borda: janela do tamanho do monitor, sem moldura (WINDOW_FLAG_BORDERLESS; backend reporta modo fullscreen borderless)", (bmode == DisplayServer.WINDOW_MODE_WINDOWED or bmode == DisplayServer.WINDOW_MODE_MAXIMIZED or bmode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN) and DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS) and DisplayServer.window_get_size() == DisplayServer.screen_get_size(scr_now), "mode=%d borderless=%s size=%s tela=%s wm=%s pend=%s" % [bmode, str(DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS)), str(DisplayServer.window_get_size()), str(DisplayServer.screen_get_size(scr_now)), str(Game.settings["window_mode"]), str(o._pending)])
	o.confirm_keep()
	await q._frames(2)
	q._check("sem borda confirmado: persiste window_mode=2, fullscreen=false, sem pendência", int(Game.settings["window_mode"]) == 2 and bool(Game.settings["fullscreen"]) == false and o._pending.is_empty() and o._confirm_mode == "", "wm=%s fs=%s" % [str(Game.settings["window_mode"]), str(Game.settings["fullscreen"])])
	# tamanho de janela: maior preset que cabe no monitor
	o.set_pending("window_mode", 0)
	o.set_pending("resolution", big)
	o.apply_pending()
	await q._w(0.7)
	q._check("tamanho da janela: preset '%s' → DisplayServer.window_get_size() = %s (janela com borda)" % [big, str(SettingsApply.res_px(big))], DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED and not DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS) and DisplayServer.window_get_size() == SettingsApply.res_px(big), "size=%s esperado=%s" % [str(DisplayServer.window_get_size()), str(SettingsApply.res_px(big))])
	o.confirm_keep()
	await q._frames(2)
	q._check("tamanho '%s' confirmado: Game.settings + disco (dreammaze_settings.json)" % big, str(Game.settings["resolution"]) == big and str(_disk().get("resolution", "")) == big, "disco=%s" % str(_disk().get("resolution", "")))
	o.set_pending("resolution", "auto")
	o.apply_pending()
	await q._w(0.7)
	var usable := DisplayServer.screen_get_usable_rect(SettingsApply.current_screen()).size
	q._check("'ajustar ao monitor': janela = área útil do monitor (%s)" % str(usable), DisplayServer.window_get_size() == usable, "size=%s" % str(DisplayServer.window_get_size()))
	o.confirm_revert()
	await q._w(0.6)
	q._check("reverter 'ajustar ao monitor': volta para '%s' (%s)" % [big, str(SettingsApply.res_px(big))], str(Game.settings["resolution"]) == big and DisplayServer.window_get_size() == SettingsApply.res_px(big), "res=%s size=%s" % [str(Game.settings["resolution"]), str(DisplayServer.window_get_size())])
	# devolve a janela ao estado do QA (1280×720, fora da tela, sem foco) e religa a trava
	restore_offscreen(w0)
	Game.qa_lock_window = true
	await q._frames(3)

	# ---------------------------------------------------------------- 5) RENDERIZAÇÃO
	var iq := o.desc_index("quality_preset")
	Game.set_setting("quality_preset", 0.0, true)
	await q._frames(3)
	q._check("predefinição BAIXO: escala 0.50, bilinear, sem MSAA/FXAA/TAA/SSAO/glow/névoa, atlas 1024, aniso off, LOD 2.0",
		absf(vp.scaling_3d_scale - 0.5) < 0.001 and vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR and vp.msaa_3d == Viewport.MSAA_DISABLED and vp.screen_space_aa == Viewport.SCREEN_SPACE_AA_DISABLED and not vp.use_taa and vp.positional_shadow_atlas_size == 1024 and not env.ssao_enabled and not env.glow_enabled and not env.volumetric_fog_enabled and vp.anisotropic_filtering_level == Viewport.ANISOTROPY_DISABLED and absf(vp.mesh_lod_threshold - 2.0) < 0.001,
		"scale=%.2f mode=%d atlas=%d ssao=%s glow=%s nevoa=%s aniso=%d lod=%.2f" % [vp.scaling_3d_scale, vp.scaling_3d_mode, vp.positional_shadow_atlas_size, str(env.ssao_enabled), str(env.glow_enabled), str(env.volumetric_fog_enabled), vp.anisotropic_filtering_level, vp.mesh_lod_threshold])
	q._check("predefinição BAIXO grava todas as chaves de renderização juntas", int(Game.settings["render_scale_mode"]) == 0 and int(Game.settings["shadow_quality"]) == 0 and int(Game.settings["volumetric_fog"]) == 0 and int(Game.settings["anisotropic"]) == 0 and bool(Game.settings["ssao"]) == false and int(Game.settings["quality_preset"]) == 0, "")
	# mudar um item à mão vira PERSONALIZADO
	Game.set_setting("ssao", true, true)
	await q._frames(3)
	q._check("mudar um item à mão liga o SSAO e marca a predefinição como PERSONALIZADO (-1)", int(float(Game.settings["quality_preset"])) == -1 and env.ssao_enabled and str(o._value_text(iq)) == "PERSONALIZADO", "preset=%s txt=%s" % [str(Game.settings["quality_preset"]), o._value_text(iq)])
	Game.set_setting("quality_preset", 3.0, true)
	await q._frames(4)
	q._check("predefinição CINEMATOGRÁFICO: escala 100%, MSAA 4×, atlas 4096, SSAO+SSR+glow+névoa, aniso 16×, LOD 0.5",
		absf(vp.scaling_3d_scale - 1.0) < 0.001 and vp.msaa_3d == Viewport.MSAA_4X and vp.positional_shadow_atlas_size == 4096 and env.ssao_enabled and env.ssr_enabled and env.glow_enabled and env.volumetric_fog_enabled and vp.anisotropic_filtering_level == Viewport.ANISOTROPY_16X and absf(vp.mesh_lod_threshold - 0.5) < 0.001,
		"scale=%.2f msaa=%d atlas=%d ssr=%s aniso=%d lod=%.2f" % [vp.scaling_3d_scale, vp.msaa_3d, vp.positional_shadow_atlas_size, str(env.ssr_enabled), vp.anisotropic_filtering_level, vp.mesh_lod_threshold])
	Game.set_setting("quality_preset", 2.0, true)
	await q._frames(4)
	q._check("predefinição ALTO = padrão do projeto: escala 0.62, sem MSAA/FXAA/TAA, atlas 2048, SSAO+glow+névoa 64 m, aniso 4×, LOD 1.0",
		absf(vp.scaling_3d_scale - 0.62) < 0.001 and vp.msaa_3d == Viewport.MSAA_DISABLED and vp.screen_space_aa == Viewport.SCREEN_SPACE_AA_DISABLED and not vp.use_taa and vp.positional_shadow_atlas_size == 2048 and env.ssao_enabled and not env.ssr_enabled and env.glow_enabled and env.volumetric_fog_enabled and absf(env.volumetric_fog_length - 64.0) < 0.1 and vp.anisotropic_filtering_level == Viewport.ANISOTROPY_4X and absf(vp.mesh_lod_threshold - 1.0) < 0.001,
		"scale=%.2f msaa=%d aa=%d taa=%s atlas=%d ssr=%s nevoa=%.0f aniso=%d lod=%.2f" % [vp.scaling_3d_scale, vp.msaa_3d, vp.screen_space_aa, str(vp.use_taa), vp.positional_shadow_atlas_size, str(env.ssr_enabled), env.volumetric_fog_length, vp.anisotropic_filtering_level, vp.mesh_lod_threshold])
	# itens individuais
	Game.set_setting("render_scale", 0.75, false)
	await q._frames(2)
	q._check("escala de renderização 3D 75% → Viewport.scaling_3d_scale = 0.75", absf(vp.scaling_3d_scale - 0.75) < 0.001, "%.3f" % vp.scaling_3d_scale)
	Game.set_setting("render_scale_mode", 1.0, false)
	await q._frames(2)
	var m_fsr := vp.scaling_3d_mode
	Game.set_setting("render_scale_mode", 2.0, false)
	await q._frames(2)
	var m_fsr2 := vp.scaling_3d_mode
	Game.set_setting("render_scale_mode", 0.0, false)
	await q._frames(2)
	q._check("algoritmo de escala: FSR 1 → SCALING_3D_MODE_FSR; FSR 2 (75%%) → SCALING_3D_MODE_FSR2; bilinear → BILINEAR", m_fsr == Viewport.SCALING_3D_MODE_FSR and m_fsr2 == Viewport.SCALING_3D_MODE_FSR2 and vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR, "fsr=%d fsr2=%d bil=%d" % [m_fsr, m_fsr2, vp.scaling_3d_mode])
	Game.set_setting("render_scale", 0.62, false)
	await q._frames(1)
	Game.set_setting("msaa_3d", 2.0, false)
	await q._frames(2)
	var m4 := vp.msaa_3d
	Game.set_setting("msaa_3d", 0.0, false)
	await q._frames(2)
	q._check("MSAA 3D: 4× → Viewport.msaa_3d = MSAA_4X; desligado → MSAA_DISABLED", m4 == Viewport.MSAA_4X and vp.msaa_3d == Viewport.MSAA_DISABLED, "4x=%d" % m4)
	Game.set_setting("anti_aliasing", 1.0, false)
	await q._frames(2)
	var fxaa := vp.screen_space_aa
	Game.set_setting("anti_aliasing", 2.0, false)
	await q._frames(2)
	var taa := vp.use_taa and vp.screen_space_aa == Viewport.SCREEN_SPACE_AA_DISABLED
	Game.set_setting("anti_aliasing", 0.0, false)
	await q._frames(2)
	q._check("anti-serrilhado: FXAA → screen_space_aa=FXAA; TAA → use_taa=true; desligado zera os dois", fxaa == Viewport.SCREEN_SPACE_AA_FXAA and taa and vp.screen_space_aa == Viewport.SCREEN_SPACE_AA_DISABLED and not vp.use_taa, "fxaa=%d taa=%s" % [fxaa, str(taa)])
	Game.set_setting("shadow_quality", 3.0, false)
	await q._frames(2)
	var a3 := vp.positional_shadow_atlas_size
	Game.set_setting("shadow_quality", 0.0, false)
	await q._frames(2)
	var a0 := vp.positional_shadow_atlas_size
	Game.set_setting("shadow_quality", 1.0, false)
	await q._frames(2)
	q._check("qualidade das sombras: ULTRA → atlas 4096; BAIXA → 1024; MÉDIA (padrão) → 2048", a3 == 4096 and a0 == 1024 and vp.positional_shadow_atlas_size == 2048, "%d/%d/%d" % [a3, a0, vp.positional_shadow_atlas_size])
	Game.set_setting("ssr", true, false)
	await q._frames(2)
	var ssr1 := env.ssr_enabled
	Game.set_setting("ssr", false, false)
	await q._frames(2)
	Game.set_setting("glow", false, false)
	await q._frames(2)
	var glow0 := env.glow_enabled
	Game.set_setting("glow", true, false)
	await q._frames(2)
	q._check("SSR e glow ligam/desligam no Environment (ssr true→false; glow false→true)", ssr1 and not env.ssr_enabled and not glow0 and env.glow_enabled, "ssr=%s glow=%s" % [str(env.ssr_enabled), str(env.glow_enabled)])
	Game.set_setting("volumetric_fog", 1.0, false)
	await q._frames(2)
	var vf1 := env.volumetric_fog_enabled and absf(env.volumetric_fog_length - 40.0) < 0.1
	Game.set_setting("volumetric_fog", 0.0, false)
	await q._frames(2)
	var vf0 := env.volumetric_fog_enabled
	Game.set_setting("volumetric_fog", 2.0, false)
	await q._frames(2)
	q._check("névoa volumétrica: BAIXA (40 m) / DESLIGADA / ALTA (64 m, padrão)", vf1 and not vf0 and env.volumetric_fog_enabled and absf(env.volumetric_fog_length - 64.0) < 0.1, "baixa=%s off=%s" % [str(vf1), str(vf0)])
	Game.set_setting("anisotropic", 4.0, false)
	await q._frames(2)
	var an4 := vp.anisotropic_filtering_level
	Game.set_setting("anisotropic", 2.0, false)
	await q._frames(2)
	q._check("filtro anisotrópico: 16× → ANISOTROPY_16X; 4× (padrão) → ANISOTROPY_4X", an4 == Viewport.ANISOTROPY_16X and vp.anisotropic_filtering_level == Viewport.ANISOTROPY_4X, "%d" % an4)
	Game.set_setting("mesh_lod", 1.0, false)
	await q._frames(2)
	q._check("itens individuais voltam a ALTO (predefinição recalculada = 2)", int(float(Game.settings["quality_preset"])) == 2, str(Game.settings["quality_preset"]))

	# ---------------------------------------------------------------- 6) CÂMERA / CONTROLES
	Game.set_setting("sensitivity", 2.0, false)
	await q._frames(2)
	q._check("sensibilidade 2.0× → player.mouse_sens = 0.0044 (base 0.0022)", absf(player.mouse_sens - 0.0044) < 0.00005, "%.5f" % player.mouse_sens)
	Game.set_setting("sensitivity", 1.0, false)
	await q._frames(1)
	var p0: float = player._target_pitch
	Game.set_setting("invert_y", false, false)
	await q._frames(1)
	player._apply_mouse_look(Vector2(0, 10))
	var p_normal: float = player._target_pitch - p0
	player._target_pitch = p0
	Game.set_setting("invert_y", true, false)
	await q._frames(1)
	player._apply_mouse_look(Vector2(0, 10))
	var p_inv: float = player._target_pitch - p0
	player._target_pitch = p0
	Game.set_setting("invert_y", false, false)
	await q._frames(1)
	q._check("inverter eixo Y: mouse para baixo olha para baixo (padrão) e para cima (invertido)", p_normal < -0.001 and p_inv > 0.001 and absf(p_normal + p_inv) < 0.0001, "normal=%.4f invertido=%.4f" % [p_normal, p_inv])
	Game.set_setting("fov", 90.0, false)
	await q._frames(4)
	q._check("FOV 90 → player.camera.fov = 90 (base 74 → volta para 74)", absf(player.camera.fov - 90.0) < 0.01 and absf(player._fov_base - 90.0) < 0.01, "%.2f" % player.camera.fov)
	Game.set_setting("fov", 74.0, false)
	await q._frames(4)
	var fov_back: float = player.camera.fov
	Game.set_setting("hand_shake", 1.5, false)
	await q._frames(2)
	var hs: float = player._shake_scale
	Game.set_setting("head_bob", 0.0, false)
	await q._frames(2)
	var hb: float = player._bob_scale
	q._check("FOV volta a 74; tremor de mão 1.5× → _shake_scale 1.5; balanço 0 → _bob_scale 0", absf(fov_back - 74.0) < 0.01 and absf(hs - 1.5) < 0.001 and absf(hb) < 0.001, "fov=%.1f shake=%.2f bob=%.2f" % [fov_back, hs, hb])
	Game.set_setting("head_bob", 1.0, false)
	Game.set_setting("reduce_motion", true, false)
	await q._frames(2)
	q._check("'reduzir movimento' zera balanço e tremor mesmo com tremor em 1.5×", absf(player._bob_scale) < 0.001 and absf(player._shake_scale) < 0.001 and bool(player._reduce_motion), "bob=%.2f shake=%.2f" % [player._bob_scale, player._shake_scale])
	Game.set_setting("reduce_motion", false, false)
	Game.set_setting("hand_shake", 1.0, false)
	await q._frames(2)

	# ---------------------------------------------------------------- 7) TECLAS (remapeamento)
	var map_raw := SettingsApply.key_raw("map")
	var map_lbl := SettingsApply.key_label("map")
	var inv_lbl := SettingsApply.key_label("inventory")
	q._check("tecla de mapa/inventário lida do InputMap em tempo de execução (mapa=%s, acervo=%s — nada fixo no código)" % [map_lbl, inv_lbl], map_raw > 0 and inv_lbl != "" and str(o._value_text(o.desc_index("bind:map"))) == map_lbl, "")
	var ib := o.desc_index("bind:interact")
	o.focus_key("bind:interact")
	await q._frames(3)
	await q._tap(KEY_ENTER)
	await q._w(0.2)
	q._check("remapear: Enter em 'interagir' entra em captura ('pressione uma tecla…' + dica do Esc)", o._capture_action == "interact" and str(o._value_text(ib)) == "pressione uma tecla…" and o._help.text.contains("esc cancela"), "cap=%s txt='%s'" % [o._capture_action, o._value_text(ib)])
	await q._shot("opcoes_captura")
	await q._tap(KEY_G)
	await q._w(0.3)
	q._check("pressionar G remapeia 'interagir': InputMap passa a usar G e settings.keys grava 71", SettingsApply.key_raw("interact") == KEY_G and SettingsApply.key_label("interact") == "G" and int((Game.settings["keys"] as Dictionary).get("interact", 0)) == KEY_G and str(o._value_text(ib)) == "G", "raw=%d keys=%s" % [SettingsApply.key_raw("interact"), str(Game.settings["keys"])])
	# dicas das telas acompanham o remapeamento (Game.key_label / SettingsApply.key_label)
	main.hud.set_prompt("porta — abrir")
	await q._frames(2)
	var prompt_g: String = str(main.hud._prompt_key.text)
	Game.set_keybind("map", KEY_K)
	await q._frames(2)
	var map_hint_k := ""
	if main.map._hint_keys.get_child_count() > 0:
		# a GUI v6 põe a tecla num keycap (PanelContainer) -> primeiro Label descendente
		for n in main.map._hint_keys.find_children("*", "Label", true, false):
			map_hint_k = str((n as Label).text)
			break
	q._check("remapear atualiza as dicas vivas: prompt do HUD vira G e rodapé do mapa vira K (via Game.key_label)", prompt_g == "G" and Game.key_label("map") == "K" and Game.key_label("interact") == "G" and map_hint_k == "K", "prompt=%s map_hint=%s" % [prompt_g, map_hint_k])
	Game.set_keybind("map", KEY_M)
	await q._frames(2)
	var crouch_before := SettingsApply.key_raw("crouch")
	o.begin_capture("crouch")
	await q._frames(1)
	await q._tap(KEY_G)
	await q._w(0.2)
	q._check("conflito duplicado: G (de 'interagir') é recusada em 'agachar'; InputMap e settings ficam intactos e a tela avisa", SettingsApply.key_raw("crouch") == crouch_before and not (Game.settings["keys"] as Dictionary).has("crouch") and o._status.text.contains("já usada"), "status='%s'" % o._status.text)
	o.begin_capture("focus")
	await q._frames(1)
	await q._tap(KEY_ESCAPE)
	await q._w(0.2)
	q._check("Esc durante a captura cancela a captura e NÃO fecha as opções (tecla intacta)", o._capture_action == "" and o.visible and SettingsApply.key_raw("focus") == KEY_Z and o._status.text.contains("cancelada"), "cap='%s' vis=%s status='%s'" % [o._capture_action, str(o.visible), o._status.text])
	o.run_action("reset_keys")
	await q._w(0.2)
	q._check("'restaurar teclas padrão': interagir volta a E e settings.keys fica vazio", SettingsApply.key_raw("interact") == KEY_E and (Game.settings["keys"] as Dictionary).is_empty() and str(o._value_text(ib)) == "E", "raw=%d keys=%s" % [SettingsApply.key_raw("interact"), str(Game.settings["keys"])])
	await q._frames(2)
	var prompt_e: String = str(main.hud._prompt_key.text)
	var map_hint_m := ""
	if main.map._hint_keys.get_child_count() > 0:
		for n in main.map._hint_keys.find_children("*", "Label", true, false):
			map_hint_m = str((n as Label).text)
			break
	q._check("restaurar teclas padrão atualiza as dicas: prompt do HUD volta a E e rodapé do mapa a M", prompt_e == "E" and map_hint_m == "M", "prompt=%s map_hint=%s" % [prompt_e, map_hint_m])
	main.hud.set_prompt("")

	# ---------------------------------------------------------------- 8) ACESSIBILIDADE
	Game.set_setting("subtitle_size", 1.5, false)
	await q._frames(3)
	var sub_big: int = main.hud._subtitle.get_theme_font_size("font_size")
	Game.set_setting("subtitle_size", 1.0, false)
	await q._frames(3)
	var sub_norm: int = main.hud._subtitle.get_theme_font_size("font_size")
	q._check("tamanho da legenda: 150%% → HUD._subtitle 51 px; 100%% → 34 px", sub_big == 51 and sub_norm == 34, "%d/%d" % [sub_big, sub_norm])
	main.hud.subtitle("teste de legenda", 5.0)
	await q._frames(2)
	var sub_on: bool = main.hud._subtitle.visible and main.hud._subtitle.text == "teste de legenda"
	Game.set_setting("legendas", false, false)
	main.hud.subtitle("outra legenda", 5.0)
	await q._frames(2)
	var sub_off: bool = main.hud._subtitle.text != "outra legenda"
	Game.set_setting("legendas", true, false)
	await q._frames(2)
	q._check("legendas: ligadas mostram a legenda do HUD; desligadas suprimem a nova (alias 'subtitles' acompanha)", sub_on and sub_off and bool(Game.settings["subtitles"]), "on=%s suprimida=%s" % [str(sub_on), str(sub_off)])
	main.hud.subtitle("", 0.1)
	# os demais itens de acessibilidade já existentes mudam o estado real
	Game.set_setting("osd_scale", 1.25, false)
	Game.set_setting("objetivo_hud", 1.0, false)
	Game.set_setting("reduzir_vhs", true, false)
	await q._frames(3)
	q._check("acessibilidade existente continua ligada ao motor: osd 125% → margem 120, reduzir_vhs → motion=0, objetivo AO MUDAR", int(o._margin.get_theme_constant("margin_left")) == 120 and float(main.vhs_overlay.mat.get_shader_parameter("motion")) == 0.0 and int(round(float(Game.settings["objetivo_hud"]))) == 1, "ml=%d motion=%.1f" % [int(o._margin.get_theme_constant("margin_left")), float(main.vhs_overlay.mat.get_shader_parameter("motion"))])
	Game.set_setting("osd_scale", 1.0, false)
	Game.set_setting("objetivo_hud", 0.0, false)
	Game.set_setting("reduzir_vhs", false, false)
	await q._frames(2)

	# ---------------------------------------------------------------- 9) RESTAURAR PADRÕES (com confirmação)
	Game.set_setting("master", 0.3, true)
	Game.set_setting("render_scale", 0.9, true)
	Game.set_setting("invert_y", true, true)
	Game.set_setting("fov", 95.0, true)
	Game.set_setting("legendas", false, true)
	Game.set_keybind("interact", KEY_G)
	await q._frames(3)
	o.focus_key("act:reset")
	await q._frames(2)
	await q._tap(KEY_ENTER)
	await q._w(0.2)
	q._check("'restaurar padrões' pede confirmação antes de mexer em nada", o._confirm_mode == "reset" and o._confirm.visible and absf(float(Game.settings["master"]) - 0.3) < 0.001 and o._confirm_title.text == "restaurar padrões?", "mode=%s master=%.2f" % [o._confirm_mode, float(Game.settings["master"])])
	await q._shot("opcoes_restaurar")
	await q._tap(KEY_ESCAPE)   # cancela
	await q._w(0.2)
	q._check("Esc cancela a restauração: confirmação fecha, opções continuam abertas e nada mudou", o._confirm_mode == "" and not o._confirm.visible and o.visible and absf(float(Game.settings["master"]) - 0.3) < 0.001, "vis=%s master=%.2f" % [str(o.visible), float(Game.settings["master"])])
	o.run_action("reset")
	await q._frames(1)
	o.confirm_keep()
	await q._frames(4)
	var diff: Array = []
	for k in Game.DEFAULTS.keys():
		if k == "boot_seen":
			continue
		if not _eq(Game.settings.get(k), Game.DEFAULTS[k]):
			diff.append("%s=%s" % [k, str(Game.settings.get(k))])
	q._check("confirmar restaura TODAS as %d opções ao padrão de fábrica (inclui teclas)" % (Game.DEFAULTS.size() - 1), diff.is_empty(), str(diff))
	q._check("restaurar padrões reaplica no motor: escala 0.62, master no padrão de fábrica, fov 74, sem inverter Y, interagir = E",
		absf(vp.scaling_3d_scale - 0.62) < 0.001 and absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Master")) - SettingsApply.bus_db_for("master", float(Game.DEFAULTS["master"]))) < 0.05 and absf(player.camera.fov - 74.0) < 0.01 and not bool(player._invert_y) and SettingsApply.key_raw("interact") == KEY_E,
		"scale=%.2f fov=%.1f db=%.2f key=%d" % [vp.scaling_3d_scale, player.camera.fov, AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Master")), SettingsApply.key_raw("interact")])

	# ---------------------------------------------------------------- 10) PERSISTÊNCIA EM DISCO → RECARREGA IGUAL
	Game.qa_lock_window = false
	Game.set_setting("vsync", 0, true)
	Game.set_setting("max_fps", 60, true)
	Game.set_setting("render_scale", 0.8, true)
	Game.set_setting("render_scale_mode", 1.0, true)
	Game.set_setting("msaa_3d", 1.0, true)
	Game.set_setting("ssr", true, true)
	Game.set_setting("master", 0.4, true)
	Game.set_setting("ui", 0.6, true)
	Game.set_setting("voice", 0.7, true)
	Game.set_setting("sensitivity", 1.6, true)
	Game.set_setting("invert_y", true, true)
	Game.set_setting("fov", 88.0, true)
	Game.set_setting("subtitle_size", 1.3, true)
	Game.set_setting("reduce_motion", true, true)
	Game.set_setting("objetivo_hud", 2.0, true)
	Game.set_setting("resolution", big, true)
	Game.set_setting("window_mode", 0, true)
	await q._frames(3)
	var kb_ok: bool = Game.set_keybind("interact", KEY_H)
	await q._frames(2)
	var disk := _disk()
	var check_keys := ["vsync", "max_fps", "render_scale", "render_scale_mode", "msaa_3d", "ssr", "master", "ui", "voice", "sensitivity", "invert_y", "fov", "subtitle_size", "reduce_motion", "objetivo_hud", "resolution", "window_mode", "quality_preset"]
	var disk_bad: Array = []
	for k in check_keys:
		if not _eq(disk.get(k), Game.settings.get(k)):
			disk_bad.append("%s=%s/%s" % [k, str(disk.get(k)), str(Game.settings.get(k))])
	q._check("remapear tecla persiste no disco (interact = H)", kb_ok and int((disk.get("keys", {}) as Dictionary).get("interact", 0)) == KEY_H, "keys=%s" % str(disk.get("keys", {})))
	q._check("gravado em user://dreammaze_settings.json (%d chaves conferidas no disco)" % check_keys.size(), FileAccess.file_exists(Game.SETTINGS_PATH) and disk_bad.is_empty(), str(disk_bad))
	# simula reiniciar: zera a memória, relê do disco e reaplica
	var snapshot: Dictionary = Game.settings.duplicate(true)
	Game.settings = Game.DEFAULTS.duplicate(true)
	await q._frames(2)
	Game.load_settings()
	Game.apply_settings()
	Game.settings_changed.emit()
	await q._frames(4)
	var back_bad: Array = []
	for k in check_keys:
		if not _eq(Game.settings.get(k), snapshot.get(k)):
			back_bad.append(k)
	q._check("relê o disco e fica igual: settings + tecla H + motor (vsync 0, fps 60, escala 0.80/FSR, MSAA 2×, master 40%, fov 88°)",
		back_bad.is_empty() and int((Game.settings["keys"] as Dictionary).get("interact", 0)) == KEY_H and SettingsApply.key_raw("interact") == KEY_H and DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED and Engine.max_fps == 60 and absf(vp.scaling_3d_scale - 0.8) < 0.001 and vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR and vp.msaa_3d == Viewport.MSAA_2X and absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Master")) - SettingsApply.bus_db_for("master", 0.4)) < 0.05 and absf(player.camera.fov - 88.0) < 0.01 and str(Game.settings["resolution"]) == big,
		"bad=%s key=%d vsync=%d fps=%d scale=%.2f mode=%d msaa=%d fov=%.1f res=%s" % [str(back_bad), SettingsApply.key_raw("interact"), DisplayServer.window_get_vsync_mode(), Engine.max_fps, vp.scaling_3d_scale, vp.scaling_3d_mode, vp.msaa_3d, player.camera.fov, str(Game.settings["resolution"])])
	# config antiga (só fullscreen:true, sem window_mode/keys) → migra e completa
	Game.settings = Game.DEFAULTS.duplicate(true)
	Game.settings.erase("window_mode")
	Game.settings.erase("keys")
	Game.settings["fullscreen"] = true
	SettingsApply.migrate(Game.settings)
	q._check("config antiga (fullscreen:true, sem window_mode/keys) migra para window_mode=1, fullscreen=true, keys={}", int(Game.settings.get("window_mode", -1)) == 1 and bool(Game.settings.get("fullscreen", false)) and (Game.settings.get("keys", null) is Dictionary), "wm=%s keys=%s" % [str(Game.settings.get("window_mode")), str(Game.settings.get("keys"))])
	# a linha 'modo de janela' também aparece como pendente e o salvar antigo espelha fullscreen
	Game.set_setting("window_mode", 1, false)
	Game.set_setting("window_mode", 0, false)

	# ---------------------------------------------------------------- 11) estado restaurado (não deixa sujeira)
	Game.qa_lock_window = false
	o.close()
	await q._frames(1)
	p.resume()
	await q._frames(2)
	Game.settings = orig.duplicate(true)
	Game.save_settings()
	Game.apply_settings()
	Game.settings_changed.emit()
	await q._w(0.5)
	restore_offscreen(w0)
	Game.qa_lock_window = lock0
	await q._frames(3)
	q._check("fim: estado e janela do QA restaurados (1280×720 fora da tela, trava religada, escala 0.62)", DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED and DisplayServer.window_get_size() == w0["size"] and DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS) and Game.qa_lock_window and absf(vp.scaling_3d_scale - 0.62) < 0.001, "size=%s lock=%s" % [str(DisplayServer.window_get_size()), str(Game.qa_lock_window)])


## Devolve a janela ao estado do QA offscreen: 1280×720 sem borda, sem foco e
## fora da tela (para a fase não deixar janela no meio do monitor).
static func restore_offscreen(w0: Dictionary) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_size(w0["size"])
	DisplayServer.window_set_position(w0["pos"])


static func _disk() -> Dictionary:
	if not FileAccess.file_exists(Game.SETTINGS_PATH):
		return {}
	var f := FileAccess.open(Game.SETTINGS_PATH, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		return parsed
	return {}


static func _eq(a: Variant, b: Variant) -> bool:
	if a == null or b == null:
		return a == b
	if a is bool or b is bool:
		return bool(a) == bool(b)
	if a is String or b is String:
		return str(a) == str(b)
	if a is Dictionary:
		return str(a) == str(b)
	return absf(float(a) - float(b)) < 0.0001
