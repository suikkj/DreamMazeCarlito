extends Node
## Joga só com o controle, sem tecla nem mouse: título, opções, área de trabalho com senha, e a Fita 02 do aviso às janelas.
##   bash g.sh 400 --resolution 1600x900 scenes/test/fita02_controle.tscn        (com janela: sem ela o cursor não chega à barra da mesa; --fotos=<pasta>)
## Os eventos entram por Input.parse_input_event, o mesmo caminho de um controle ligado no USB.

var passos := 0
var falhas := 0
var fotos := ""
var main: Node
var cena: Node                  # a Fita 01 (título e área de trabalho)
var j: PlayerCharacter


func _ready() -> void:
	if get_tree().current_scene == self:                 # o jogo troca de cena; quem testa fica na raiz
		var n := Node.new()
		n.set_script(get_script())
		n.name = "TesteControle"
		get_tree().root.add_child.call_deferred(n)
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fotos="):
			fotos = a.trim_prefix("--fotos=")
			DirAccess.make_dir_recursive_absolute(fotos)
	Game.qa_no_capture = true
	_rodar()


func _ok(nome: String, certo: bool, extra := "") -> bool:
	passos += 1
	if not certo:
		falhas += 1
	print("[CTRL] %s %s %s" % ["PASS" if certo else "FAIL", nome, extra if extra != "" else ""])
	return certo


func _seg(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _ate(f: Callable, s: float) -> bool:
	var fim := Time.get_ticks_msec() + int(s * 1000.0)
	while Time.get_ticks_msec() < fim:
		if f.call():
			return true
		await get_tree().process_frame
	return bool(f.call())


func _foto(nome: String) -> void:
	if fotos == "" or DisplayServer.get_name() == "headless":
		return
	await _seg(0.35)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [fotos, nome], 0.9)


# ------------------------------------------------------------------ o controle de mentira
func _bt(b: JoyButton, on: bool) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = b
	ev.pressed = on
	ev.pressure = 1.0 if on else 0.0
	Input.parse_input_event(ev)


func _toque(b: JoyButton, vezes := 1, seg := 0.09) -> void:
	for i in vezes:
		_bt(b, true)
		await _seg(seg)
		_bt(b, false)
		await _seg(0.09)


func _eixo(a: JoyAxis, v: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.axis = a
	ev.axis_value = v
	Input.parse_input_event(ev)


func _esq(v: Vector2) -> void:
	_eixo(JOY_AXIS_LEFT_X, v.x)
	_eixo(JOY_AXIS_LEFT_Y, v.y)


func _dir(v: Vector2) -> void:
	_eixo(JOY_AXIS_RIGHT_X, v.x)
	_eixo(JOY_AXIS_RIGHT_Y, v.y)


func _gatilho(a: JoyAxis, seg := 0.1) -> void:
	_eixo(a, 1.0)
	await _seg(seg)
	_eixo(a, 0.0)
	await _seg(0.1)


func _foco() -> Control:
	return get_tree().root.gui_get_focus_owner()


func _nome_foco() -> String:
	var f := _foco()
	return "nada" if f == null else (str(f.get("text")) if "text" in f else str(f.name))


## Onde o cursor do controle está (o teste não puxa o mouse de verdade, então não dá para perguntar à janela).
func _cur() -> Vector2:
	return get_tree().root.get_final_transform().affine_inverse() * Controle._cursor


## Leva o cursor até o ponto com o analógico, corrigindo como uma pessoa.
func _aponta(p: Vector2, lado := "dir") -> bool:
	var fim := Time.get_ticks_msec() + 6000
	_dir(Vector2(0.4, 0)) if lado == "dir" else _esq(Vector2(0.4, 0))
	await _seg(0.05)
	while Time.get_ticks_msec() < fim:
		var err := p - _cur()
		if err.length() < 7.0:
			break
		var v := err.normalized() * clampf(err.length() / 260.0 + 0.30, 0.0, 1.0)
		_dir(v) if lado == "dir" else _esq(v)
		await get_tree().process_frame
	_dir(Vector2.ZERO)
	_esq(Vector2.ZERO)
	await _seg(0.08)
	return _cur().distance_to(p) < 14.0


## Vira a câmera para o ponto com o analógico direito.
func _mira(p: Vector3) -> bool:
	var fim := Time.get_ticks_msec() + 6000
	var certo := 0
	while Time.get_ticks_msec() < fim and certo < 6:
		var c: Camera3D = j.camera
		var d := (p - c.global_position).normalized()
		var l := c.global_basis.inverse() * d
		var ex := atan2(l.x, -l.z)
		var ey := atan2(l.y, Vector2(l.x, l.z).length())
		certo = certo + 1 if absf(ex) < 0.03 and absf(ey) < 0.03 else 0
		var v := Vector2(ex, -ey)
		if OS.get_cmdline_user_args().has("--dbg") and Engine.get_process_frames() % 12 == 0:
			print("[DBG] ex %.3f ey %.3f alvo_yaw %.3f yaw %.3f alvo_pitch %.3f v %s dt %.4f" % [ex, ey, j.get("_target_yaw"), j.rotation.y, j.get("_target_pitch"), v, get_process_delta_time()])
		_dir(Vector2.ZERO if v.length() < 0.02 else v.normalized() * clampf(v.length() * 1.6 + 0.26, 0.0, 1.0))
		await get_tree().process_frame
	_dir(Vector2.ZERO)
	return certo >= 6


## Anda até o ponto com o analógico esquerdo, sem virar a câmera.
func _vai(p: Vector3, folga := 0.35, forca := 1.0) -> bool:
	var fim := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < fim:
		var d := p - j.global_position
		d.y = 0.0
		if d.length() < folga:
			break
		var l := j.global_basis.inverse() * d.normalized()
		_esq(Vector2(l.x, l.z) * forca)
		await get_tree().process_frame
	_esq(Vector2.ZERO)
	await _seg(0.15)
	return Vector2(p.x - j.global_position.x, p.z - j.global_position.z).length() < folga + 0.3


func _area(texto: String) -> Area3D:
	for n: Node in main.andar.find_children("*", "Area3D", true, false):
		if n.has_meta("interaction") and str(n.get_meta("interaction")["prompt"]).containsn(texto):
			return n
	return null


func _rapidez(seg := 0.9) -> float:
	await _seg(0.35)
	var de := j.global_position
	var t0 := Time.get_ticks_usec()
	await _seg(seg)
	return de.distance_to(j.global_position) / ((Time.get_ticks_usec() - t0) / 1000000.0)


# ------------------------------------------------------------------ o teste
func _rodar() -> void:
	await get_tree().process_frame
	await _titulo()
	await _mesa()
	await _fita()
	await _janelas()
	await _maquina()
	await _volta_ao_teclado()
	print("[CTRL] FIM passos=%d falhas=%d" % [passos, falhas])
	get_tree().quit(1 if falhas > 0 else 0)


func _titulo() -> void:
	get_tree().change_scene_to_file("res://scenes/asfitas.tscn")
	await _ate(func() -> bool: return get_tree().current_scene != null and "title" in get_tree().current_scene, 20.0)
	cena = get_tree().current_scene
	await _ate(func() -> bool: return cena.mode == "title" and cena.title.visible, 20.0)
	await _seg(0.6)
	await _toque(JOY_BUTTON_B)                             # B pula a abertura
	_ok("título: B pula a abertura", await _ate(func() -> bool: return _foco() is Button, 5.0), "foco em " + _nome_foco())
	_ok("o jogo percebe o controle", Controle.ativo)
	var a := _nome_foco()
	await _toque(JOY_BUTTON_DPAD_DOWN)
	var b := _nome_foco()
	_ok("título: direcional anda na lista", a != b, "%s -> %s" % [a, b])
	_esq(Vector2(0, 1))
	await _seg(0.12)
	_esq(Vector2.ZERO)
	await _seg(0.1)
	_ok("título: analógico anda na lista", _nome_foco() != b, "%s -> %s" % [b, _nome_foco()])
	for i in 8:
		if _nome_foco().containsn("OP"):
			break
		await _toque(JOY_BUTTON_DPAD_DOWN)
	await _foto("titulo")
	await _toque(JOY_BUTTON_A)
	_ok("título: A abre as opções", await _ate(func() -> bool: return cena.title.options_open(), 3.0), _nome_foco())
	await _seg(0.4)
	var antes := JSON.stringify(Game.settings)
	for i in 5:
		await _toque(JOY_BUTTON_DPAD_DOWN)                 # Limite de FPS
	await _toque(JOY_BUTTON_DPAD_RIGHT, 2)
	await _toque(JOY_BUTTON_DPAD_LEFT, 1)
	await _foto("opcoes")
	_ok("opções: direcional muda um valor", JSON.stringify(Game.settings) != antes)
	await _toque(JOY_BUTTON_B)
	_ok("opções: B volta", await _ate(func() -> bool: return not cena.title.options_open(), 3.0))


func _mesa() -> void:
	cena.call("_show_desktop")
	await _seg(1.0)
	var d: Node = cena.desktop
	d.set("_tape01_done", true)
	d.set("_tape02_unlocked", false)
	d.call("_open_password_prompt")
	await _seg(0.4)
	_ok("área de trabalho: o teclado na tela abre com o campo da senha", await _ate(func() -> bool: return Controle._teclado.visible, 3.0), _nome_foco())
	await _foto("mesa_senha")
	await _escreve("ola")
	var f: LineEdit = d.call("password_field")
	_ok("área de trabalho: A escreve", f.text.to_lower() == "ola", f.text)
	await _toque(JOY_BUTTON_X)
	_ok("área de trabalho: X apaga", f.text.to_lower() == "ol", f.text)
	await _toque(JOY_BUTTON_B)
	await _seg(0.3)
	_ok("área de trabalho: B fecha a senha", not bool(d.get("_pw_open")) and not Controle._teclado.visible)
	var b: Button = d.get("_menu_btn")
	var c := b.get_global_rect().get_center()
	_ok("área de trabalho: analógico leva o cursor", await _aponta(c, "esq"), "%s em %s" % [_cur().round(), c])
	await _toque(JOY_BUTTON_A)
	_ok("área de trabalho: A clica", await _ate(func() -> bool: return bool(d.call("menu_open")), 2.0))
	await _foto("mesa")
	await _toque(JOY_BUTTON_B)
	_ok("área de trabalho: B fecha o menu", await _ate(func() -> bool: return not bool(d.call("menu_open")), 2.0))


## Escreve pelo teclado da tela, andando casa a casa.
func _escreve(t: String) -> void:
	for ch in t.to_upper():
		var alvo := Vector2i(-1, -1)
		for y in 4:
			var x: int = Controle._teclado.FILAS[y].find(ch)
			if x >= 0:
				alvo = Vector2i(x, y)
		for i in 20:
			var s: Vector2i = Controle._teclado.sel
			if s == alvo:
				break
			if s.y != alvo.y:
				await _toque(JOY_BUTTON_DPAD_DOWN if alvo.y > s.y else JOY_BUTTON_DPAD_UP, 1, 0.03)
			else:
				await _toque(JOY_BUTTON_DPAD_RIGHT if alvo.x > s.x else JOY_BUTTON_DPAD_LEFT, 1, 0.03)
		await _toque(JOY_BUTTON_A, 1, 0.03)


func _fita() -> void:
	Fita02Save.apagar()
	get_tree().change_scene_to_file("res://scenes/fita02.tscn")
	await _ate(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.is_in_group("fita02_main"), 20.0)
	main = get_tree().current_scene
	_ok("fita 02: o aviso abre com a opção escolhida", await _ate(func() -> bool: return _foco() is Button, 8.0), _nome_foco())
	await _foto("aviso")
	await _toque(JOY_BUTTON_A)
	Engine.time_scale = 4.0
	_ok("fita 02: A começa a fita e ela levanta", await _ate(func() -> bool: return main.andar != null and main.livre() and main.save.d["abertura"] and main._dica != null and is_instance_valid(main._dica), 60.0))
	Engine.time_scale = 1.0
	j = main.player
	var dicas := ""
	for p: Node in get_tree().get_nodes_in_group("keycap"):
		dicas += (p.get_child(0) as Label).text + " | "
	_ok("dica do começo fala do controle", "ANALÓGICO ESQ." in dicas and "ANALÓGICO DIR." in dicas and not "WASD" in dicas, dicas)
	await _foto("acordou")
	# olhar
	var y0: float = j.rotation.y
	_dir(Vector2(1, 0))
	await _seg(0.4)
	_dir(Vector2.ZERO)
	await _seg(0.2)
	_ok("analógico direito vira para a direita", wrapf(j.rotation.y - y0, -PI, PI) < -0.3, "%.2f rad" % wrapf(j.rotation.y - y0, -PI, PI))
	var p0: float = j.get("_target_pitch")
	_dir(Vector2(0, -1))
	await _seg(0.2)
	_dir(Vector2.ZERO)
	_ok("analógico direito para cima olha para cima", float(j.get("_target_pitch")) > p0 + 0.1, "%.2f -> %.2f" % [p0, j.get("_target_pitch")])
	# pegar a câmera
	var ar := _area("CÂMERA")
	_ok("mira a câmera do Carlito", await _mira(ar.global_position))
	_ok("o aviso mostra o botão A", main.hud._prompt_root.visible and main.hud._prompt_key.text == "A", "%s: %s" % [main.hud._prompt_key.text, main.hud._prompt_text.text])
	await _foto("prompt")
	await _toque(JOY_BUTTON_A)
	_ok("A pega a câmera", await _ate(func() -> bool: return main.feito("camera"), 4.0))
	await _ate(func() -> bool: return main.livre(), 20.0)
	# andar: um corredor vazio do Pátio
	for k: String in ["mochila", "comunicador"]:
		main.ganhar(k, true)
	j.teleport(Vector3(-18.0, 0.05, 0.0), 0.0)
	await _seg(0.5)
	_esq(Vector2(0, -1))
	var v_cheio := await _rapidez()
	_esq(Vector2(0, -0.55))
	var v_meio := await _rapidez()
	_esq(Vector2(0, -1))
	_bt(JOY_BUTTON_LEFT_SHOULDER, true)
	var v_corre := await _rapidez(0.7)
	_bt(JOY_BUTTON_LEFT_SHOULDER, false)
	_esq(Vector2.ZERO)
	await _seg(0.4)
	_ok("anda no passo certo", absf(v_cheio - 2.15) < 0.35, "%.2f m/s" % v_cheio)
	_ok("inclinar pouco anda devagar", v_meio < v_cheio * 0.72 and v_meio > 0.3, "%.2f m/s" % v_meio)
	_ok("LB corre", v_corre > 3.2, "%.2f m/s" % v_corre)
	var v_parada := await _rapidez(0.4)
	_ok("soltou, parou", v_parada < 0.1, "%.2f m/s" % v_parada)
	j.teleport(Vector3(-18.0, 0.05, 0.0), 0.0)
	await _toque(JOY_BUTTON_LEFT_STICK)
	_esq(Vector2(0, -1))
	var v_l3 := await _rapidez(0.7)
	_esq(Vector2.ZERO)
	await _seg(0.9)
	_ok("L3 corre até parar", v_l3 > 3.2 and not Input.is_action_pressed("sprint"), "%.2f m/s" % v_l3)
	await _toque(JOY_BUTTON_B)
	_esq(Vector2(0, -1))
	var v_ag := await _rapidez()
	_esq(Vector2.ZERO)
	_ok("B agacha e fica agachado", v_ag < 1.4 and Input.is_action_pressed("crouch"), "%.2f m/s" % v_ag)
	await _toque(JOY_BUTTON_B)
	await _seg(0.2)
	_ok("B de novo levanta", not Input.is_action_pressed("crouch"))
	# zoom, foto
	await _toque(JOY_BUTTON_DPAD_UP, 3)
	_ok("direcional para cima aproxima a câmera", j.zoom > 1.6, "%.2fx" % j.zoom)
	await _toque(JOY_BUTTON_DPAD_DOWN, 5)
	_ok("direcional para baixo afasta", j.zoom < 1.05, "%.2fx" % j.zoom)
	var tirou := [0]
	main.foto.tirada.connect(func(_ids: Array) -> void: tirou[0] += 1)
	_eixo(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _seg(0.12)
	_eixo(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_ok("RT tira foto", await _ate(func() -> bool: return tirou[0] == 1, 3.0), "%d foto" % tirou[0])
	await _seg(1.5)


func _janelas() -> void:
	# caderno
	await _toque(JOY_BUTTON_Y)
	_ok("Y abre a mochila", main.caderno.visible and main.caderno.aba == "mochila")
	await _toque(JOY_BUTTON_DPAD_RIGHT)
	_ok("direcional troca de aba", main.caderno.aba == "album", main.caderno.aba)
	await _toque(JOY_BUTTON_DPAD_LEFT)
	var lin: Array = main.caderno._cont.find_children("*", "Button", true, false)
	var alvo: Button = lin[0]
	var it0: String = main.caderno.item
	await _aponta(alvo.get_global_rect().get_center(), "esq")
	await _foto("mochila")
	await _toque(JOY_BUTTON_A)
	_ok("cursor e A escolhem um item", main.caderno.item != it0, "%s -> %s" % [it0, main.caderno.item])
	await _toque(JOY_BUTTON_Y)
	await _seg(0.2)
	_ok("Y fecha", not main.caderno.visible and main.livre())
	await _toque(JOY_BUTTON_BACK)
	_ok("BACK abre o diário", main.caderno.visible and main.caderno.aba == "diario")
	await _toque(JOY_BUTTON_B)
	await _toque(JOY_BUTTON_DPAD_LEFT)
	_ok("direcional esquerdo abre o mapa", main.caderno.visible and main.caderno.aba == "mapa")
	await _toque(JOY_BUTTON_B)
	await _seg(0.2)
	# pausa
	await _toque(JOY_BUTTON_START)
	_ok("START pausa", main.pausa.visible and get_tree().paused, _nome_foco())
	var pf := _nome_foco()
	await _toque(JOY_BUTTON_DPAD_DOWN)
	_ok("pausa: direcional anda", _nome_foco() != pf, "%s -> %s" % [pf, _nome_foco()])
	await _toque(JOY_BUTTON_DPAD_UP)
	await _foto("pausa")
	await _toque(JOY_BUTTON_A)
	_ok("pausa: A retoma", await _ate(func() -> bool: return not main.pausa.visible and not get_tree().paused, 3.0))
	await _seg(0.3)
	# escrever
	var r := {}
	var esc := func() -> void: r["texto"] = await main.digitar("Teste do teclado", "Escreva OI 7", {"max": 12})
	esc.call()
	await _seg(0.4)
	await _escreve("OI")
	await _toque(JOY_BUTTON_Y)
	await _escreve("7")
	await _foto("digitar")
	await _toque(JOY_BUTTON_START)
	await _seg(0.3)
	_ok("teclado na tela: escreve e envia", str(r.get("texto", "")) == "OI 7", str(r))
	# escolher
	var es := func() -> void: r["op"] = await main.escolher("Teste", ["um", "dois", "três"], {})
	es.call()
	await _seg(0.4)
	await _toque(JOY_BUTTON_DPAD_DOWN)
	await _toque(JOY_BUTTON_A)
	await _seg(0.3)
	_ok("escolha: segunda opção", int(r.get("op", -9)) == 1, str(r))
	es.call()
	await _seg(0.4)
	await _toque(JOY_BUTTON_B)
	await _seg(0.3)
	_ok("escolha: B desiste", int(r.get("op", -9)) == -1, str(r))
	# papel com imagem
	var ler := func() -> void:
		r["leu"] = false
		await main.ler("Teste de papel", "Texto ao lado.", ["res://assets/fita02/tex/hot_projecao.png", "res://assets/fita02/ui/caderno.png"], {})
		r["leu"] = true
	ler.call()
	await _seg(0.5)
	var c: Node = main.janelas._atual
	await _gatilho(JOY_AXIS_TRIGGER_RIGHT)
	await _gatilho(JOY_AXIS_TRIGGER_RIGHT)
	await _gatilho(JOY_AXIS_TRIGGER_RIGHT)
	_ok("papel: RT aproxima", float(c.get("_zoom")) > 1.4, "%.2fx" % float(c.get("_zoom")))
	var pan0: Vector2 = c.get("_pan")
	_esq(Vector2(1, 0))
	await _seg(0.2)
	_esq(Vector2.ZERO)
	_ok("papel: analógico esquerdo move", (c.get("_pan") as Vector2).x < pan0.x - 40.0, "%s -> %s" % [pan0, c.get("_pan")])
	await _foto("papel")
	var bt: Button
	for n: Node in c.find_children("*", "Button", true, false):
		if (n as Button).text == "negativo":
			bt = n
	if bt != null:
		await _aponta(bt.get_global_rect().get_center())
		await _toque(JOY_BUTTON_A)
		_ok("papel: cursor usa a ferramenta", (c.get("_mat") as ShaderMaterial).get_shader_parameter("inverter") == true)
	await _toque(JOY_BUTTON_DPAD_RIGHT)
	_ok("papel: direcional troca a folha", int(c.get("_i")) == 1)
	await _toque(JOY_BUTTON_B)
	await _seg(0.3)
	_ok("papel: B guarda", bool(r["leu"]) and main.livre())
	# telefone
	var lig := func() -> void:
		r["tel"] = false
		await main.ligacao([["voz", "Alô?"], ["", "Desligou."]], "voz")
		r["tel"] = true
	lig.call()
	await _seg(0.4)
	for i in 8:
		if bool(r["tel"]):
			break
		await _toque(JOY_BUTTON_A)
	_ok("telefone: A avança até o fim", bool(r["tel"]))


func _maquina() -> void:
	main.dar_tudo_antes_de("d")
	main.sem_ameacas = true
	await main.trocar_andar("d", "")
	await _ate(func() -> bool: return main.livre(), 20.0)
	j = main.player
	var g: Fita02Gabinete = main.andar.find_children("*", "Fita02Gabinete", true, false)[0]
	main.sentar(g)
	await _seg(0.8)
	_ok("fliperama: LT olha para trás", await _segura_lt())
	await _toque(JOY_BUTTON_A)
	await _seg(0.4)
	_ok("fliperama: A começa a partida", g.jogo.estado == Fita02Minijogo.JOGANDO)
	await _foto("maquina")
	var visto := []
	var ouvidor := func(d: Vector2i) -> void: visto.append(d)
	if g.jogo.has_signal("apertou"):
		g.jogo.connect("apertou", ouvidor)
	for d: Array in [[JOY_BUTTON_DPAD_LEFT, "move_left"], [JOY_BUTTON_DPAD_RIGHT, "move_right"], [JOY_BUTTON_DPAD_UP, "move_forward"], [JOY_BUTTON_DPAD_DOWN, "move_back"]]:
		_bt(d[0], true)
		await _seg(0.05)
		_ok("fliperama: direcional " + d[1], Input.is_action_pressed(d[1]))
		_bt(d[0], false)
		await _seg(0.05)
	_esq(Vector2(-0.9, -0.5))
	await _seg(0.08)
	_ok("fliperama: analógico não faz diagonal", Input.is_action_pressed("move_left") and not Input.is_action_pressed("move_forward"))
	_esq(Vector2.ZERO)
	await _toque(JOY_BUTTON_B)
	_ok("fliperama: B larga a máquina", await _ate(func() -> bool: return main.jogando == null, 3.0))
	await _seg(0.6)


func _segura_lt() -> bool:
	var a: float = main._giro
	_eixo(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _seg(0.5)
	var b: float = main._giro
	_eixo(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _seg(0.5)
	return b > a + 0.2


func _volta_ao_teclado() -> void:
	main.dica([Game.key_label("interact", "E"), "usar", "ESC", "largar"], 9.0)
	await _seg(0.2)
	var cap: Label = null
	for p: Node in get_tree().get_nodes_in_group("keycap"):
		if main.hud.is_ancestor_of(p):
			cap = p.get_child(0)
			break
	var antes := cap.text
	await _seg(0.3)
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_W
	ev.keycode = KEY_W
	ev.pressed = true
	Input.parse_input_event(ev)
	await _seg(0.1)
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)
	await _seg(0.1)
	_ok("tocou no teclado: as dicas voltam a falar de tecla", not Controle.ativo and antes == "A" and cap.text == "E", "%s -> %s" % [antes, cap.text])
	await _toque(JOY_BUTTON_X)
	_ok("tocou no controle: voltam a falar de botão", Controle.ativo and cap.text == "A", cap.text)
