extends "res://scripts/test/fita02_telas.gd"
## De ponta a ponta, com mouse e teclado de verdade e trocando de cena como o jogo troca: título, área de trabalho, senha da FITA_02,
## aviso, sair pela pausa, voltar, andar até a Crisálida, os dois finais e a volta de cada um.
##   bash C:/dm-work/f02/g.sh 900 --resolution 1280x720 scenes/test/fita02_ponta.tscn -- --saida=<pasta>
## Só uma coisa é de mentira: entre a primeira saída e a volta, o save pula para o Campo com as dez fotos.

const FOTOS := ["foto_patio", "foto_vila", "foto_piscinas", "foto_fliperama", "foto_escola", "foto_shopping", "foto_praia", "foto_hotel", "foto_conjunto", "foto_ginasio"]
var cena: Node


func _ready() -> void:
	if get_tree().current_scene == self:                 # o jogo troca de cena; quem testa fica na raiz
		var n := Node.new()
		n.set_script(get_script())
		n.name = "TestePonta"
		get_tree().root.add_child.call_deferred(n)
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.trim_prefix("--saida=")
			DirAccess.make_dir_recursive_absolute(saida)
	Game.qa_no_capture = true
	_rodar()


func _rodar() -> void:
	await get_tree().process_frame
	Fita02Save.apagar()
	Game.new_run(20261224)
	Game.set_flag("tape01_done", true)
	Game.set_flag("location", "crisalida")
	Game.in_game = true
	Game.save_game(true)
	Game.in_game = false
	await _abre_titulo()
	await _terminal()
	if not await _entra_com_senha():
		print("[PONTA] FIM parou na entrada")
		get_tree().quit(1)
		return
	if "--so-entrada" in OS.get_cmdline_user_args():
		print("[PONTA] FIM passos=%d falhas=%d" % [passos, falhas])
		get_tree().quit()
		return
	await _sai_pela_pausa()
	await _volta_ao_campo("Parou em")
	await _final("sozinha")
	await _volta_ao_campo("última cena")
	await _final("maculada")
	await _fecha_no_titulo()
	print("[PONTA] FIM passos=%d falhas=%d" % [passos, falhas])
	get_tree().quit(1 if falhas > 0 else 0)


## A tela mostra alguma coisa: parte dos pontos acima de um cinza escuro. Tela toda preta reprova.
func _acesa(nome: String, minimo := 0.03) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	im.resize(320, 180, Image.INTERPOLATE_BILINEAR)
	var n := 0
	for y in 180:
		for x in 320:
			if im.get_pixel(x, y).get_luminance() > 0.12:
				n += 1
	_ok(nome, n / 57600.0 > minimo, "%.1f%% da tela acesa" % (n / 576.0))


func _no_disco() -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(Fita02Save.CAMINHO))
	return v if v is Dictionary else {}


func _asfitas() -> bool:
	return await _ate(func() -> bool: return get_tree().current_scene != null and "desktop" in get_tree().current_scene and get_tree().current_scene.get("desktop") != null, 60.0)


func _segura(k: Key, on: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = on
	Input.parse_input_event(ev)


func _botao_de(raiz: Node, texto: String) -> Button:
	for b: Button in raiz.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and texto.to_upper() in b.text.to_upper():
			return b
	return null


## Clica num botão pelo texto. Diz a falha se ele não estiver na tela.
func _aperta_botao(raiz: Node, texto: String) -> bool:
	var achou := await _ate(func() -> bool: return _botao_de(raiz, texto) != null, 6.0)
	if not achou:
		_ok("o botão %s está na tela" % texto, false)
		return false
	await _clica(_centro(_botao_de(raiz, texto)))
	return true


func _duplo(p: Vector2) -> void:
	await _clica(p)
	await _move(p)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.double_click = true
	ev.position = _px(p)
	ev.global_position = ev.position
	Input.parse_input_event(ev)
	await _seg(0.05)
	await _botao(false)
	await _seg(0.1)


# ------------------------------------------------------------------ os trechos
func _abre_titulo() -> void:
	get_tree().change_scene_to_file("res://scenes/asfitas.tscn")
	await _asfitas()
	cena = get_tree().current_scene
	await _ate(func() -> bool: return cena.mode == "title" and cena.title.visible, 20.0)
	await _seg(0.8)
	await _tecla(KEY_ESCAPE)
	await _seg(1.2)
	await _foto("p01_titulo")
	await _aperta_botao(cena.title, "CONTINUAR")
	_ok("título: CONTINUAR leva à área de trabalho", await _ate(func() -> bool: return cena.mode == "frame" and cena.desktop.visible, 10.0), str(cena.mode))
	await _seg(1.0)


## O terminal tem de aceitar um comando depois do outro, sem clicar de novo.
func _terminal() -> void:
	var d: AsFitasDesktop = cena.desktop
	d.open_app("term")
	await _seg(0.6)
	var t: Control = d.app_node("term")
	for c: String in ["ajuda", "ls", "data"]:
		await _escreve(c)
		await _tecla(KEY_ENTER)
		await _seg(0.15)
	_ok("terminal: três comandos seguidos só com o teclado", (t.get("_history") as Array).size() == 3, str(t.get("_history")))
	await _foto("p01b_terminal")
	d.close_app("term")


func _fitas() -> Control:
	var d: AsFitasDesktop = cena.desktop
	d.open_app("files")
	var f: Control = d.app_node("files")
	f.call("_go", "fitas")
	await _seg(0.5)
	return f


func _entra_com_senha() -> bool:
	var f := await _fitas()
	var d: AsFitasDesktop = cena.desktop
	_ok("a FITA_02 começa lacrada", str(f.call("tile_sub", "tape1")).contains("lacrada"), str(f.call("tile_sub", "tape1")))
	await _duplo(_centro(f.call("tile_control", "tape1")))
	_ok("dois cliques na fita pedem a senha", await _ate(func() -> bool: return bool(d.get("_pw_open")), 3.0))
	await _escreve("carlito")
	await _tecla(KEY_ENTER)
	await _seg(0.3)
	_ok("senha errada não abre", bool(d.get("_pw_open")) and (d.get("_pw_error") as Label).visible, (d.get("_pw_error") as Label).text)
	(d.call("password_field") as LineEdit).select_all()
	await _escreve("aurora narciso")
	await _foto("p02_senha")
	await _tecla(KEY_ENTER)
	await _seg(0.6)
	_ok("a senha certa libera a fita", d.call("tape02_unlocked") if d.has_method("tape02_unlocked") else bool(d.get("_tape02_unlocked")))
	if await _ate(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.is_in_group("fita02_main"), 4.0) == false:
		f = await _fitas()
		await _duplo(_centro(f.call("tile_control", "tape1")))
	if not await _na_fita():
		return false
	_ok("o aviso abre antes da fita", await _ate(func() -> bool: return get_tree().root.gui_get_focus_owner() is Button, 10.0))
	await _seg(0.4)
	await _acesa("o aviso aparece na tela", 0.008)
	await _foto("p03_aviso")
	await _tecla(KEY_DOWN)                                 # "Voltar" devolve ao desktop e o aviso continua por ler
	await _tecla(KEY_ENTER)
	_ok("aviso: Voltar devolve à área de trabalho", await _asfitas())
	cena = get_tree().current_scene
	await _seg(1.5)
	_ok("aviso: quem voltou não fica com o aviso marcado", not bool(_no_disco().get("aviso", true)), str(_no_disco().get("aviso", "?")))
	f = await _fitas()
	await _duplo(_centro(f.call("tile_control", "tape1")))
	if not await _na_fita():
		return false
	_ok("o aviso abre de novo", await _ate(func() -> bool: return get_tree().root.gui_get_focus_owner() is Button, 10.0))
	await _seg(0.4)
	await _acesa("o aviso aparece de novo", 0.008)
	await _tecla(KEY_ENTER)
	if "--filma" in OS.get_cmdline_user_args():           # a abertura inteira em tempo real, um quadro por segundo
		for i in 60:
			await _foto("f%02d" % i, 1.0)
			if main.andar != null and main.livre() and main.save.d["abertura"] and i > 8:
				break
	Engine.time_scale = 4.0
	_ok("a fita começa no Pátio", await _ate(func() -> bool: return main.andar != null and main.andar.bloco == "a" and main.livre() and main.save.d["abertura"], 90.0))
	Engine.time_scale = 1.0
	return true


func _na_fita() -> bool:
	var ok := await _ate(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.is_in_group("fita02_main"), 30.0)
	_ok("a cena da fita abre", ok)
	main = get_tree().current_scene
	return ok


func _sai_pela_pausa() -> void:
	# o pulo: tudo o que ela teria ao chegar no Campo
	main.dar_tudo_antes_de("l")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://fita02_fotos"))
	for i in FOTOS.size():
		var im := (load("res://assets/fita02/tex/fli_painel_%d.jpg" % (1 + i % 7)) as Texture2D).get_image()
		if im.is_compressed():
			im.decompress()
		im.resize(960, 720)
		im.save_jpg("user://fita02_fotos/%s.jpg" % FOTOS[i], 0.9)
		main.save.d["album"][FOTOS[i]] = "user://fita02_fotos/%s.jpg" % FOTOS[i]
	main.save.d["andar"] = "l"
	main.save.d["ponto"] = "inicio"
	await _seg(0.5)
	await _tecla(KEY_ESCAPE)
	_ok("ESC abre a pausa", await _ate(func() -> bool: return get_tree().paused, 3.0))
	await _seg(0.4)
	await _acesa("a pausa aparece", 0.004)
	await _foto("p04_pausa")
	for i in 2:                                            # "sair para o menu" e "confirmar?" são o mesmo botão
		await _clica(_centro(main.pausa.get("_quit_button")))
		await _seg(0.4)
	_ok("a pausa devolve à área de trabalho", await _asfitas())
	cena = get_tree().current_scene
	await _ate(func() -> bool: return cena.desktop.visible, 10.0)
	await _seg(1.0)
	_ok("saiu no meio: avisa que o ponto ficou gravado", cena.desktop.toast_text().contains("pausada"), cena.desktop.toast_text().replace("\n", " / "))
	_ok("o jogo não ficou parado nem mais lento", not get_tree().paused and is_equal_approx(Engine.time_scale, 1.0), "time_scale %.2f" % Engine.time_scale)


func _volta_ao_campo(espera: String) -> void:
	var f := await _fitas()
	await _duplo(_centro(f.call("tile_control", "tape1")))
	var d: AsFitasDesktop = cena.desktop
	_ok("a fita começada abre o diálogo", await _ate(func() -> bool: return d.tape2_dialog_open(), 3.0))
	var msg := (d.get("_t2_msg") as Label).text
	_ok("o diálogo diz onde parou", espera in msg, msg.replace("\n", " / "))
	await _foto("p05_dialogo_" + espera.replace(" ", "_"))
	await _aperta_botao(d.get("_t2_dialog"), "CONTINUAR")
	await _na_fita()
	_ok("volta direto no Campo", await _ate(func() -> bool: return main.andar != null and main.andar.bloco == "l" and main.livre() and float(main.get("_veu").color.a) < 0.05, 60.0), str(main.save.d["andar"]))


func _final(qual: String) -> void:
	var j: PlayerCharacter = main.player
	_ok("chega de frente para a Crisálida, com uma pose", int(main.save.d["poses"]) == 1 and (-j.global_basis.z).dot(Vector3(0, 0, -1)) > 0.8, "poses %d" % int(main.save.d["poses"]))
	Engine.time_scale = 3.0
	_segura(KEY_SHIFT, true)
	_segura(KEY_W, true)
	var chegou := await _ate(func() -> bool: return str(main.andar.get("_estado")) != "", 120.0)
	_segura(KEY_W, false)
	_segura(KEY_SHIFT, false)
	_ok("andando reto ela chega à pergunta", chegou, "a %.1f m" % Vector2(j.global_position.x, j.global_position.z).length())
	_ok("a voz pergunta e as duas teclas aparecem", await _ate(func() -> bool: return str(main.andar.get("_estado")) == "pergunta", 30.0))
	Engine.time_scale = 1.0
	await _seg(0.8)
	await _acesa("o Campo aparece", 0.5)
	await _foto("p06_pergunta_" + qual)
	if qual == "sozinha":
		await _tecla(KEY_E)
	else:
		var alvo := Vector3(0, main.andar.H + 1.8, 0)              # vira a cabeça com o mouse até a Crisálida
		for i in 60:
			var l: Vector3 = j.camera.global_basis.inverse() * (alvo - j.camera.global_position).normalized()
			var e := Vector2(atan2(l.x, -l.z), atan2(l.y, -l.z))
			if e.length() < 0.05:
				break
			j.set("_target_yaw", float(j.get("_target_yaw")) - e.x * 0.5)
			j.set("_target_pitch", float(j.get("_target_pitch")) + e.y * 0.5)
			await get_tree().process_frame
		await _clica(Vector2(960, 540))
	_ok("a escolha começa o final " + qual, await _ate(func() -> bool: return str(main.save.d["final"]) == qual, 5.0), str(main.save.d["final"]))
	Engine.time_scale = 3.0
	var foi := await _ate(func() -> bool: return get_tree().current_scene != main and get_tree().current_scene != null, 150.0)
	Engine.time_scale = 1.0
	_ok("o final termina sozinho e devolve à área de trabalho", foi and await _asfitas())
	cena = get_tree().current_scene
	await _ate(func() -> bool: return cena.desktop.visible, 10.0)
	await _seg(1.2)
	var d: AsFitasDesktop = cena.desktop
	_ok("fim da fita: o álbum abre com as fotos", d.is_open("album") and int(d.app_node("album").call("contagem")) >= 11, "%d fotos, %s" % [int(d.app_node("album").call("contagem")) if d.is_open("album") else 0, d.toast_text().replace("\n", " / ")])
	_ok("o save guarda o final", Fita02Save.estado() == "vista", Fita02Save.estado())
	await _acesa("o álbum aparece", 0.05)
	await _foto("p07_volta_" + qual)
	d.close_app("album")


func _fecha_no_titulo() -> void:
	cena.call("_show_title")
	await _seg(2.0)
	var meta := str((cena.title.get("_continue_meta") as Label).text)
	_ok("título: as duas fitas aparecem vistas", meta.contains("FITA 01 VISTA") and meta.contains("FITA 02 VISTA"), meta)
	await _foto("p08_titulo")
