extends "res://scripts/test/fita02_telas.gd"
## Cada opção do jogo muda mesmo alguma coisa na Fita 02? E teclas trocadas valem em tudo, inclusive no que está escrito na tela?
##   bash g.sh 600 --resolution 1280x720 scenes/fita02.tscn -- --opcoes --saida=C:/pasta [--so=imagem,camera,hud,vhs,som,teclas,qualidade]

const FORA_DO_TESTE := ["window_mode", "resolution", "monitor", "mute_unfocused", "audio_device_index", "discord_presence"]      # são da janela e do sistema: a bateria da Fita 01 cobre
var tocadas := {}


func _muda(k: String, v: Variant) -> void:
	tocadas[k] = true
	Game.set_setting(k, v, false)
	await _seg(0.25)


func _imagem() -> Image:
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im


func _luma(area := Rect2(0, 0, 1, 1)) -> float:
	var im: Image = await _imagem()
	var r := Rect2i(Vector2i(area.position * Vector2(im.get_size())), Vector2i(area.size * Vector2(im.get_size())))
	im = im.get_region(r)
	while im.get_width() > 24 and im.get_height() > 14:
		im.shrink_x2()
	var s := 0.0
	for y in im.get_height():
		for x in im.get_width():
			s += im.get_pixel(x, y).srgb_to_linear().get_luminance()
	return s / (im.get_width() * im.get_height())


## Quanto a imagem muda de um quadro para o outro, com a câmera parada (chiado).
func _chiado() -> float:
	var a: Image = await _imagem()
	await _seg(0.12)
	var b: Image = await _imagem()
	var d := 0.0
	for i in 3000:
		var p := Vector2i((i * 7919) % a.get_width(), (i * 104729) % a.get_height())
		d += absf(a.get_pixelv(p).get_luminance() - b.get_pixelv(p).get_luminance())
	return d / 3000.0


func _rodar() -> void:
	Fita02Save.apagar()
	main.save.novo() if main.save.has_method("novo") else null
	main.save.d["aviso"] = true
	main.save.d["abertura"] = true
	main.sem_ameacas = true
	main.dar_tudo_antes_de("b")                       # com a luz do Pátio já ligada
	await main.trocar_andar("a", "")
	main._veu.color.a = 0.0
	for k: String in ["camera", "mochila", "comunicador"]:
		main.ganhar(k, true)
	main.marcar("camera")
	main.marcar("comunicador")
	await _seg(0.6)
	for p: String in str(args.get("so", "imagem,camera,hud,vhs,som,teclas,qualidade")).split(","):
		print("[TELA] ---- " + p)
		await call("_p_" + p)
	if not args.has("so"):
		var esq := []
		for d: Dictionary in SettingsApply.option_descs():
			var k := str(d.get("key", ""))
			if k != "" and not ":" in k and not tocadas.has(k) and not k in FORA_DO_TESTE:
				esq.append(k)
		_ok("nenhuma opção ficou sem teste", esq.is_empty(), ", ".join(esq))
	print("[TELA] FIM passos=%d falhas=%d" % [passos, falhas])
	get_tree().quit(1 if falhas > 0 else 0)


func _olha(p: Vector3, yaw: float, pitch := 0.0) -> void:
	main.player.teleport(p, deg_to_rad(yaw))
	main.player.set("_target_yaw", deg_to_rad(yaw))
	main.player.set("_pitch", deg_to_rad(pitch))
	main.player.set("_target_pitch", deg_to_rad(pitch))
	await _seg(0.5)


func _p_provavhs() -> void:
	await _olha(Vector3(-72.0, 0.05, -1.9), 0.0)
	for v: float in [0.6, 0.3, 0.0, 1.0]:
		await _muda("vhs_intensity", v)
		await _foto("vhs_%d" % int(v * 100))
		print("[TELA] vhs %.1f luma %.4f amb %.3f" % [v, await _luma(), main.ambiente.ambient_light_energy])


# ------------------------------------------------------------------ imagem
func _p_imagem() -> void:
	await _olha(Vector3(-72.0, 0.05, -1.9), 0.0)
	await _muda("vhs_intensity", 0.0)
	var l := []
	for v: float in [0.75, 1.0, 1.35]:
		await _muda("brightness", v)
		l.append(await _luma())
	_ok("brilho da imagem", l[0] < l[1] * 0.94 and l[1] < l[2] * 0.94, str(l))
	await _muda("brightness", 1.0)
	var e: Environment = main.ambiente
	for q: Array in [["ssao", "ssao_enabled"], ["ssr", "ssr_enabled"], ["glow", "glow_enabled"]]:
		await _muda(q[0], false)
		var a: bool = e.get(q[1])
		await _muda(q[0], true)
		_ok("opção %s liga e desliga" % q[0], not a and bool(e.get(q[1])))
	await _muda("ssr", false)
	var vp := get_viewport()
	await _muda("render_scale", 0.5)
	var rs := vp.scaling_3d_scale
	await _muda("render_scale", 1.0)
	_ok("escala de renderização", is_equal_approx(rs, 0.5) and is_equal_approx(vp.scaling_3d_scale, 1.0))
	await _muda("render_scale_mode", 1)
	_ok("algoritmo de escala", vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR)
	await _muda("render_scale_mode", 0)
	await _muda("msaa_3d", 2)
	_ok("msaa", vp.msaa_3d == Viewport.MSAA_4X)
	await _muda("msaa_3d", 0)
	await _muda("anti_aliasing", 1)
	_ok("fxaa", vp.screen_space_aa == Viewport.SCREEN_SPACE_AA_FXAA)
	await _muda("anti_aliasing", 0)
	await _muda("shadow_quality", 3)
	_ok("sombras", vp.positional_shadow_atlas_size == 4096)
	await _muda("shadow_quality", 1)
	await _muda("anisotropic", 4)
	_ok("anisotrópico", vp.anisotropic_filtering_level == Viewport.ANISOTROPY_16X)
	await _muda("anisotropic", 2)
	await _muda("mesh_lod", 2.0)
	_ok("lod", is_equal_approx(vp.mesh_lod_threshold, 2.0))
	await _muda("mesh_lod", 1.0)
	await _muda("max_fps", 30)
	_ok("limite de fps", Engine.max_fps == 30)
	await _muda("max_fps", 0)
	await _muda("vsync", 0)
	_ok("vsync", DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED)
	# névoa: só onde o andar pede
	await _muda("volumetric_fog", 2)
	_ok("andar sem névoa continua sem névoa", not main.ambiente.volumetric_fog_enabled)
	await _muda("moldura_43", true)
	var lado: float = await _luma(Rect2(0.0, 0.3, 0.05, 0.4))
	await _foto("moldura")
	await _muda("moldura_43", false)
	var sem: float = await _luma(Rect2(0.0, 0.3, 0.05, 0.4))
	_ok("moldura 4:3", lado < 0.004 and sem > 0.01, "%.4f / %.4f" % [lado, sem])
	await _muda("vhs_intensity", 0.6)


# ------------------------------------------------------------------ câmera
func _treme() -> float:
	main.tremer(1.0, 0.8)
	var maior := 0.0
	var fim := Time.get_ticks_msec() + 670                # por tempo: fora da tela o jogo roda sem limite de quadros
	while Time.get_ticks_msec() < fim:
		await get_tree().process_frame
		maior = maxf(maior, absf(main.player.camera.rotation.x) + absf(main.player.camera.rotation.z) + main.player.camera.position.length())
	await _seg(0.8)
	return maior


## Anda dois segundos e mede quanto a câmera se mexe dentro da cabeça.
func _balanca() -> float:
	await _olha(Vector3(-74.0, 0.05, 0.4), -90.0)
	Input.action_press("move_forward")
	await _seg(0.4)
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	var fim := Time.get_ticks_msec() + 1200               # quase dois ciclos do balanço
	while Time.get_ticks_msec() < fim:
		await get_tree().process_frame
		var c: Camera3D = main.player.camera
		var g: Vector3 = c.global_position - main.player.global_position
		var v := Vector3(c.position.x, g.y, c.rotation.z * 0.5)
		lo = lo.min(v)
		hi = hi.max(v)
	Input.action_release("move_forward")
	await _seg(0.3)
	return (hi - lo).length()


func _p_camera() -> void:
	await _olha(Vector3(-72.0, 0.05, -1.9), 0.0)
	var c: Camera3D = main.player.camera
	await _muda("fov", 65.0)
	var f0 := c.fov
	await _muda("fov", 95.0)
	_ok("campo de visão", c.fov > f0 + 20.0, "%.0f → %.0f" % [f0, c.fov])
	await _muda("fov", 75.0)
	var padrao := [Game.get_setting("hand_shake", 1.0), Game.get_setting("head_bob", 1.0)]
	await _muda("hand_shake", 1.0)
	await _muda("head_bob", 1.0)
	var t1: float = await _treme()
	var b1: float = await _balanca()
	await _muda("head_bob", 0.0)
	var b0: float = await _balanca()
	_ok("balanço da câmera", b0 < b1 * 0.75, "%.4f → %.4f" % [b1, b0])
	await _muda("head_bob", 1.0)
	await _muda("hand_shake", 0.0)
	await _olha(Vector3(-72.0, 0.05, -1.9), 0.0)
	var t0: float = await _treme()
	_ok("tremor de mão", t0 < t1 * 0.35, "%.4f → %.4f" % [t1, t0])
	await _muda("hand_shake", 1.0)
	await _muda("reduce_motion", true)
	var t2: float = await _treme()
	var b2: float = await _balanca()
	_ok("reduzir movimento: sem tremor nem balanço", t2 < t1 * 0.35 and b2 < b1 * 0.5, "tremor %.4f balanço %.4f" % [t2, b2])
	await _muda("reduce_motion", false)
	await _muda("hand_shake", padrao[0])
	await _muda("head_bob", padrao[1])
	# mouse
	var gira := func(rel: Vector2) -> Vector2:
		var y0: float = main.player.get("_target_yaw")
		var p0: float = main.player.get("_target_pitch")
		var ev := InputEventMouseMotion.new()
		ev.relative = rel
		ev.screen_relative = rel
		main.player._apply_mouse_look(rel)
		return Vector2(main.player.get("_target_yaw") - y0, main.player.get("_target_pitch") - p0)
	var s0: float = Game.get_setting("sensitivity", 0.0022)
	await _olha(Vector3(-72.0, 0.05, -1.9), 0.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var a: Vector2 = gira.call(Vector2(40, 20))
	await _muda("sensitivity", s0 * 2.0)
	var b: Vector2 = gira.call(Vector2(40, 20))
	_ok("sensibilidade do mouse", absf(a.x) > 0.0001 and absf(b.x) > absf(a.x) * 1.6, "%s → %s" % [a, b])
	await _muda("sensitivity", s0)
	await _muda("invert_y", true)
	var i: Vector2 = gira.call(Vector2(0, 20))
	_ok("inverter eixo Y", signf(i.y) == -signf(a.y) and i.y != 0.0, "%s / %s" % [a, i])
	await _muda("invert_y", false)


# ------------------------------------------------------------------ hud
func _p_hud() -> void:
	var h: Node = main.hud
	await _olha(Vector3(-72.0, 0.05, -1.9), 0.0)
	var sub: Label = h.get("_subtitle")
	await _muda("legendas", false)
	main.legenda("Uma fala que não pode aparecer.", 2.0)
	await _seg(0.2)
	var some := not sub.visible
	await _muda("legendas", true)
	main.legenda("Uma fala que tem de aparecer.", 2.0)
	await _seg(0.2)
	_ok("legendas", some and sub.is_visible_in_tree() and sub.text != "")
	await _muda("subtitle_size", 0.8)
	var s0 := sub.get_theme_font_size("font_size")
	await _muda("subtitle_size", 1.6)
	_ok("tamanho da legenda", sub.get_theme_font_size("font_size") >= s0 * 1.8, "%d → %d" % [s0, sub.get_theme_font_size("font_size")])
	var m: MarginContainer = h.get("_margin")
	await _muda("osd_scale", 1.5)
	main.hud.set_objective("Casa das plantas, a oeste dos becos: descobrir qual prancha está valendo. Os cartazes \"PLANTA DO DIA\" mostram o caminho.", true)
	main.hud.toast("+ Meia passagem do trem   ·   TAB")
	main.legenda("A câmera do Carlito. Ele deixou... pra mim? Uma legenda comprida, que ocupa mais de uma linha mesmo na letra pequena.", 6.0, "VOZ")
	main.dica(["WASD", "andar", "MOUSE", "olhar", "E", "pegar / usar"])
	await _seg(0.6)
	var m15 := m.get_theme_constant("margin_left")
	await _foto("hud_grande")
	_cabe(main.hud, "hud a 150%, legenda a 160%")
	var dr: Rect2 = (main._dica.get_child(0) as Control).get_global_rect()
	var fr: Rect2 = main.foto._cont.get_global_rect()
	_ok("o contador de fotos não cobre a bateria", not fr.intersects((h.get("_battery") as Control).get_global_rect()) and get_viewport().get_visible_rect().encloses(fr), str(fr))
	_ok("a dica não cobre a legenda", not dr.intersects(sub.get_global_rect()), "%s / %s" % [dr, sub.get_global_rect()])
	await _muda("osd_scale", 1.0)
	await _foto("hud_normal")
	_ok("escala de osd", m15 > m.get_theme_constant("margin_left") * 1.3)
	await _muda("subtitle_size", 1.0)
	var ob: Label = h.get("_objective")
	for q: Array in [[0.0, true, true], [1.0, true, false], [2.0, false, false]]:
		await _muda("objetivo_hud", q[0])
		main.hud.set_objective("Objetivo de teste %d" % int(q[0]), true)
		await _seg(1.0)
		var logo := ob.is_visible_in_tree() and _alfa(ob) > 0.3
		await _seg(9.0)
		var depois := ob.is_visible_in_tree() and _alfa(ob) > 0.3
		_ok("objetivo na tela: %s" % ["sempre", "ao mudar", "nunca"][int(q[0])], logo == q[1] and depois == q[2], "logo %s, depois %s" % [logo, depois])
	await _muda("objetivo_hud", 0.0)


func _alfa(c: CanvasItem) -> float:
	var a := 1.0
	var n: Node = c
	while n is CanvasItem:
		a *= (n as CanvasItem).modulate.a * (n as CanvasItem).self_modulate.a if n == c else (n as CanvasItem).modulate.a
		n = n.get_parent()
	return a


# ------------------------------------------------------------------ fita
func _p_vhs() -> void:
	await _olha(Vector3(-72.0, 0.05, -1.9), 0.0)
	await _muda("reduzir_vhs", false)
	await _muda("osd_legivel", false)
	await _muda("vhs_intensity", 0.0)
	var c0: float = await _chiado()
	await _muda("vhs_intensity", 1.0)
	var c1: float = await _chiado()
	_ok("intensidade do vhs", c1 > c0 * 1.5 + 0.0005, "%.4f → %.4f" % [c0, c1])
	await _muda("reduzir_vhs", true)
	var c2: float = await _chiado()
	_ok("reduzir vhs", c2 < c1 * 0.75, "%.4f → %.4f" % [c1, c2])
	await _muda("reduzir_vhs", false)
	await _muda("osd_legivel", true)
	var c3: float = await _chiado()
	_ok("osd legível", c3 < c1 * 0.85, "%.4f → %.4f" % [c1, c3])
	await _muda("osd_legivel", false)
	await _muda("vhs_intensity", 0.6)
	await _muda("fotossensibilidade", true)
	_ok("fotossensibilidade chega à Fita 02", main.calmo and bool(main.vhs.get("_foto")))
	await _muda("fotossensibilidade", false)
	_ok("e desliga", not main.calmo)


# ------------------------------------------------------------------ som
func _p_som() -> void:
	for q: Array in [["master", "Master"], ["music", "Music"], ["sfx", "SFX"], ["ambience", "Ambience"], ["creature", "Creature"], ["ui", "UI"], ["voice", "Voice"]]:
		var i := AudioServer.get_bus_index(q[1])
		var era: Variant = Game.get_setting(q[0], 1.0)
		await _muda(q[0], 0.2)
		var a := AudioServer.get_bus_volume_db(i)
		await _muda(q[0], 1.0)
		_ok("volume %s" % q[0], i >= 0 and AudioServer.get_bus_volume_db(i) > a + 8.0, "%.1f → %.1f dB" % [a, AudioServer.get_bus_volume_db(i)])
		await _muda(q[0], era)
	# e o jogo só toca em canais que as Opções controlam?
	var fora := {}
	for n: Node in get_tree().root.find_children("*", "", true, false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			var b := str(n.get("bus"))
			var vai := b
			while vai != "Master" and not vai in ["Music", "SFX", "Ambience", "Creature", "UI", "Voice"]:
				vai = str(AudioServer.get_bus_send(AudioServer.get_bus_index(vai)))
			if vai == "Master":
				fora[b] = str(n.name)
	_ok("todo som passa por um canal das Opções", fora.is_empty(), str(fora))


# ------------------------------------------------------------------ teclas
func _p_teclas() -> void:
	tocadas["keys"] = true
	var troca := {"interact": KEY_G, "inventory": KEY_T, "journal": KEY_K, "map": KEY_N, "pause": KEY_P, "move_forward": KEY_UP, "move_back": KEY_DOWN, "move_left": KEY_LEFT, "move_right": KEY_RIGHT, "crouch": KEY_X, "sprint": KEY_V}
	for a: String in troca:
		_ok("aceita %s em %s" % [OS.get_keycode_string(troca[a]), a], Game.set_keybind(a, troca[a]))
	await _seg(0.2)
	_ok("nome das teclas de andar", Game.teclas_andar() == "↑←↓→", Game.teclas_andar())
	await _olha(Vector3(-74.0, 0.05, 0.4), -90.0)
	var p0: Vector3 = main.player.global_position
	await _segura(KEY_UP, 0.7)
	_ok("anda com a tecla nova", main.player.global_position.distance_to(p0) > 0.6)
	p0 = main.player.global_position
	await _segura(KEY_W, 0.5)
	_ok("a antiga não vale mais", main.player.global_position.distance_to(p0) < 0.1)
	# interação de verdade: a porta mais perto
	var alvo: Area3D = null
	for n: Node in main.andar.find_children("*", "Area3D", true, false):
		if str(n.get_meta("prompt", "")).begins_with("PORTA") and (n as Area3D).global_position.y < 2.0:
			alvo = n
			break
	main.dica([Game.teclas_andar(), "andar", "MOUSE", "olhar", Game.key_label("interact", "E"), "pegar / usar"])
	await _foto("dica_teclas")
	var txt := ""
	for l: Node in main._dica.find_children("*", "Label", true, false):
		txt += (l as Label).text + " "
	_ok("a dica mostra as teclas novas", "↑←↓→" in txt and " G " in " " + txt, txt)
	# janelas
	main.ler("Papel de teste", "Um texto qualquer, só para fechar com a tecla nova.")
	await _ate(func() -> bool: return main.janelas.ocupada(), 2.0)
	await _seg(0.5)
	await _foto("papel_teclas")
	await _tecla(KEY_E)
	await _seg(0.3)
	_ok("E não fecha mais o papel", main.janelas.ocupada())
	await _tecla(KEY_G)
	_ok("G fecha o papel", await _ate(func() -> bool: return not main.janelas.ocupada(), 2.0))
	main.ler("Papel de teste", "Outro texto.")
	await _ate(func() -> bool: return main.janelas.ocupada(), 2.0)
	await _seg(0.5)
	await _tecla(KEY_ESCAPE)
	_ok("ESC continua fechando", await _ate(func() -> bool: return not main.janelas.ocupada(), 2.0))
	await _tecla(KEY_T)
	_ok("T abre a mochila", main.caderno.visible and main.caderno.aba == "mochila")
	await _foto("caderno_teclas")
	await _tecla(KEY_RIGHT)
	_ok("seta troca a aba", main.caderno.aba == "album", main.caderno.aba)
	await _tecla(KEY_ESCAPE)
	_ok("ESC fecha o caderno", not main.caderno.visible)
	await _tecla(KEY_K)
	_ok("K abre o diário", main.caderno.visible and main.caderno.aba == "diario")
	await _tecla(KEY_P)
	_ok("P (pausa) também fecha", not main.caderno.visible)
	await _tecla(KEY_P)
	_ok("P pausa", main.pausa.visible)
	await _foto("pausa_teclas")
	await _tecla(KEY_ESCAPE)
	_ok("ESC retoma", await _ate(func() -> bool: return not main.pausa.visible, 2.0))
	await _tecla(KEY_ESCAPE)
	_ok("ESC pausa mesmo com a pausa em P", main.pausa.visible)
	await _tecla(KEY_P)
	_ok("P retoma", await _ate(func() -> bool: return not main.pausa.visible, 2.0))
	Game.reset_keybinds()
	await _seg(0.2)
	_ok("teclas de fábrica de volta", Game.teclas_andar() == "WASD", Game.teclas_andar())


func _segura(k: Key, s: float) -> void:
	for on: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		ev.keycode = k
		ev.pressed = on
		Input.parse_input_event(ev)
		await _seg(s if on else 0.1)


# ------------------------------------------------------------------ calibragem (não entra na rodada normal)
## Qual luz ambiente, sem a luz indireta, chega mais perto da qualidade ALTA? Imprime o melhor `sem_gi` de cada andar.
func _p_calibra() -> void:
	await _muda("vhs_intensity", 0.0)
	var ks := [1.7, 1.0, 0.6, 0.35, 0.2, 0.1, 0.0]
	for b: String in str(args.get("andares", "a,c,f,h")).split(","):
		if main.andar.bloco != b:
			main.dar_tudo_antes_de(b)
			await main.trocar_andar(b, "")
		main._veu.color.a = 0.0
		var vs: Array = main.andar.vistas()
		var soma := []
		soma.resize(ks.size())
		soma.fill(0.0)
		var n := 0
		for i in range(0, vs.size(), maxi(1, vs.size() / 12)):
			var v: Array = vs[i]
			await _muda("quality_preset", 2)
			await _olha(v[1], float(v[2]), float(v[3]) if v.size() > 3 and not v[3] is Callable else 0.0)
			await _seg(2.2)
			var alta: float = await _luma()
			await _muda("quality_preset", 0)
			var l := []
			for k in ks.size():
				main.andar.sem_gi = ks[k]
				main._graficos()
				await _seg(0.15)
				var x: float = await _luma()
				l.append(snappedf(x / maxf(alta, 0.0005), 0.01))
				soma[k] += absf(log((x + 0.004) / (alta + 0.004)))
			n += 1
			print("[CALIBRA] %s %-16s alta %.3f | %s" % [b, v[0], alta, l])
		print("[CALIBRA] %s MEDIA %s para %s" % [b, soma.map(func(x: float) -> float: return snappedf(x / n, 0.01)), ks])
	await _muda("quality_preset", 2)


# ------------------------------------------------------------------ qualidade
## Em cada andar, a mesma vista nas quatro qualidades: nenhuma pode ficar escura demais nem estourar em relação à ALTA.
func _p_qualidade() -> void:
	await _muda("vhs_intensity", 0.0)
	for b: String in str(args.get("andares", "a,b,c,d,e,f,g,h,i,j,k,l")).split(","):
		if main.andar.bloco != b:
			main.dar_tudo_antes_de(b)
			await main.trocar_andar(b, "")
		main._veu.color.a = 0.0
		var vs: Array = main.andar.vistas()
		var esc := [vs[vs.size() / 4], vs[vs.size() / 2], vs[vs.size() * 3 / 4]]
		for v: Array in esc:
			var l := []
			await _olha(v[1], float(v[2]), float(v[3]) if v.size() > 3 and not v[3] is Callable else 0.0)
			await _seg(1.5)
			for q: int in [2, 0, 1, 3]:
				await _muda("quality_preset", q)
				await _seg(1.6 if q >= 2 else 0.6)              # a luz indireta leva um tempo para assentar
				var tres := []                                  # mediana de três: há lâmpadas que falham de propósito
				for k in 3:
					tres.append(await _luma())
					await _seg(0.23)
				tres.sort()
				l.append(tres[1])
				await _foto("q_%s_%s_%d" % [b, v[0], q], 0.0)
			var pior := 1.0
			for i in range(1, 4):
				var r: float = (l[i] + 0.004) / (l[0] + 0.004)
				if absf(log(r)) > absf(log(pior)):
					pior = r
			_ok("%s %s: mesma luz nas quatro qualidades" % [b, v[0]], pior > 0.60 and pior < 1.6, "alta %.3f | baixa %.3f média %.3f ultra %.3f" % [l[0], l[1], l[2], l[3]])
	await _muda("quality_preset", 2)
