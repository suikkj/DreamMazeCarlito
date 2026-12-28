extends Node
## Joga a Tomada 40 só com o controle e depois só com o teclado, por eventos de verdade (o mesmo caminho do USB), da abertura à
## escolha da cena do quintal. O robô do andar manda a ação pronta e não pega tecla mal ligada; este pega.
##   bash C:/dm-work/f02/g.sh 200 --headless scenes/test/f01_controle.tscn

var passos := 0
var falhas := 0
var m: Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()


func _ok(nome: String, certo: bool, extra := "") -> void:
	passos += 1
	if not certo:
		falhas += 1
	print("[CTRL01] %s %s %s" % ["PASS" if certo else "FAIL", nome, extra])


func _seg(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _ate(f: Callable, s: float) -> bool:
	var fim := Time.get_ticks_msec() + int(s * 1000.0)
	while Time.get_ticks_msec() < fim:
		if f.call():
			return true
		await get_tree().process_frame
	return bool(f.call())


func _bt(b: JoyButton, on: bool) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = b
	ev.pressed = on
	Input.parse_input_event(ev)


func _toque(b: JoyButton, vezes := 1) -> void:
	for i in vezes:
		_bt(b, true)
		await _seg(0.09)
		_bt(b, false)
		await _seg(0.09)


func _eixo(a: JoyAxis, v: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.axis = a
	ev.axis_value = v
	Input.parse_input_event(ev)


func _tc(k: Key, on: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = on
	Input.parse_input_event(ev)


func _tecla(k: Key, vezes := 1) -> void:
	for i in vezes:
		_tc(k, true)
		await _seg(0.09)
		_tc(k, false)
		await _seg(0.09)


func _est() -> String:
	return (m.fita.get("_estado") as Label).text


func _tocando() -> bool:
	return m.fita.rodando and _est().begins_with("▶ PLAY")


func _parada() -> bool:
	return not m.fita.rodando


func _dicas_da_fita() -> String:
	var s := ""
	for l: Label in (m.fita.get("_dicas") as Node).find_children("*", "Label", true, false):
		s += l.text + " "
	return s


func _rodar() -> void:
	Game.qa_no_capture = true
	Fita01Save.limpar()
	var raiz := get_tree().root
	get_parent().remove_child(self)
	raiz.add_child(self)
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/fita01.tscn")
	await _ate(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.get("andar") != null and not get_tree().current_scene.get("trocando"), 40.0)
	m = get_tree().current_scene
	await _controle()
	await _teclado()
	Fita01Save.limpar()
	print("[CTRL01] FIM passos=%d falhas=%d" % [passos, falhas])
	get_tree().quit(1 if falhas > 0 else 0)


func _controle() -> void:
	_ok("a abertura pede para pegar a câmera", await _ate(func() -> bool: return m.andar.prompt_cena != "", 30.0), str(m.andar.prompt_cena))
	await _seg(0.3)
	await _toque(JOY_BUTTON_A)
	_ok("controle: A pega a câmera", await _ate(func() -> bool: return m.feito("camera"), 4.0))
	_ok("e a cena devolve o olhar", await _ate(func() -> bool: return not m.andar.dirigindo, 40.0))
	_ok("a dica mostra o botão, não a tecla", Game.key_label("rewind", "R") == "DIR. DIR.", Game.key_label("rewind", "R"))
	await _seg(1.5)
	# RT
	_eixo(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _seg(0.1)
	_eixo(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_ok("controle: RT rebobina e toca", await _ate(_tocando, 5.0), _est())
	_ok("a ajuda da fita fala a língua do controle", _dicas_da_fita().contains("←→") and _dicas_da_fita().contains("DIR. DIR."), _dicas_da_fita())
	await _seg(1.2)
	_bt(JOY_BUTTON_DPAD_LEFT, true)
	await _seg(0.35)
	_ok("controle: direcional esquerdo volta a fita enquanto segura", _est() == "◀◀", _est())
	_bt(JOY_BUTTON_DPAD_LEFT, false)
	await _seg(0.15)
	_ok("soltou, volta a tocar", _tocando(), _est())
	_eixo(JOY_AXIS_LEFT_X, 0.9)
	await _seg(0.3)
	_ok("controle: analógico para a direita adianta", _est() == "▶▶" or _parada(), _est())
	_eixo(JOY_AXIS_LEFT_X, 0.0)
	await _seg(0.15)
	if _parada():
		_eixo(JOY_AXIS_TRIGGER_RIGHT, 1.0)
		await _seg(0.1)
		_eixo(JOY_AXIS_TRIGGER_RIGHT, 0.0)
		await _ate(_tocando, 5.0)
	await _toque(JOY_BUTTON_B)
	_ok("controle: B para a fita e não abre a pausa", await _ate(_parada, 1.0) and not m.pausa.visible and not get_tree().paused)
	await _seg(0.5)
	await _toque(JOY_BUTTON_DPAD_RIGHT)
	_ok("controle: direcional direito também abre", await _ate(func() -> bool: return m.fita.rodando, 2.0))
	await _ate(_tocando, 5.0)
	await _toque(JOY_BUTTON_START)
	_ok("controle: START para e não abre a pausa", await _ate(_parada, 1.0) and not m.pausa.visible)
	await _seg(0.4)
	# menu
	await _toque(JOY_BUTTON_Y)
	_ok("controle: Y abre o menu da câmera", await _ate(func() -> bool: return m.caderno.visible, 1.5))
	await _toque(JOY_BUTTON_DPAD_DOWN, 2)
	_ok("controle: direcional troca de aba até FITA", str(m.caderno.get("aba")) == "quintal", str(m.caderno.get("aba")))
	await _toque(JOY_BUTTON_B)
	_ok("controle: B fecha o menu", await _ate(func() -> bool: return not m.caderno.visible, 1.5))
	await _seg(0.4)
	# a cena do quintal
	var saiu := [-1]
	var pede := func() -> void: saiu[0] = await m.gravar_por_cima()
	pede.call()
	await _ate(func() -> bool: return m.janelas.find_child("apagar", true, false) != null, 2.0)
	await _seg(0.6)
	await _toque(JOY_BUTTON_DPAD_DOWN, 3)
	await _toque(JOY_BUTTON_A)
	await _seg(0.5)
	_ok("controle: escolher uma cena pergunta antes de apagar", int(saiu[0]) == -1 and (m.save.d["quintal"] as Array).is_empty(), _nome_foco())
	await _toque(JOY_BUTTON_A)
	await _seg(0.4)
	if int(saiu[0]) == -1:                                   # o foco começa no lado que não apaga
		_ok("o primeiro A na pergunta não apaga nada", (m.save.d["quintal"] as Array).is_empty(), _nome_foco())
		await _toque(JOY_BUTTON_A)
		await _seg(0.4)
		for lado: JoyButton in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_UP]:
			if _nome_foco().to_upper().contains("GRAVAR"):
				break
			await _toque(lado)
		await _toque(JOY_BUTTON_A)
	_ok("controle: confirmou, a cena 4 foi gravada por cima", await _ate(func() -> bool: return int(saiu[0]) == 3, 6.0), "%s %s" % [saiu, _nome_foco()])
	await _ate(func() -> bool: return not m.em_janela(), 6.0)
	await _seg(0.5)
	await _toque(JOY_BUTTON_START)
	_ok("controle: START abre a pausa", await _ate(func() -> bool: return m.pausa.visible, 1.5))
	await _toque(JOY_BUTTON_B)
	_ok("controle: B volta ao jogo", await _ate(func() -> bool: return not m.pausa.visible and not get_tree().paused, 1.5))


func _nome_foco() -> String:
	var f := get_tree().root.gui_get_focus_owner()
	return "nada" if f == null else (str(f.get("text")) if "text" in f else str(f.name))


func _teclado() -> void:
	await _seg(1.4)
	_tc(KEY_SHIFT, true)
	_tc(KEY_SHIFT, false)
	await _seg(0.3)
	_ok("pegou o teclado, a dica volta a ser a tecla", Game.key_label("rewind", "R") == "R", Game.key_label("rewind", "R"))
	await _tecla(KEY_R)
	_ok("teclado: R rebobina e toca", await _ate(_tocando, 5.0), _est())
	_ok("a ajuda da fita mostra as teclas", _dicas_da_fita().contains("A/D") and _dicas_da_fita().contains("R "), _dicas_da_fita())
	await _seg(1.0)
	_tc(KEY_A, true)
	await _seg(0.35)
	_ok("teclado: A volta a fita", _est() == "◀◀", _est())
	_tc(KEY_A, false)
	await _seg(0.15)
	await _tecla(KEY_ESCAPE)
	_ok("teclado: ESC para a fita e não abre a pausa", await _ate(_parada, 1.0) and not m.pausa.visible)
	await _seg(0.5)
	await _tecla(KEY_R)
	await _ate(_tocando, 5.0)
	await _tecla(KEY_E)
	_ok("teclado: E para a fita", await _ate(_parada, 1.0))
	await _seg(0.4)
	await _tecla(KEY_R)
	await _ate(_tocando, 5.0)
	await _tecla(KEY_R)
	_ok("teclado: R de novo para", await _ate(_parada, 1.0))
	await _seg(0.6)
	_ok("e não recomeça sozinha", _parada())
	await _tecla(KEY_TAB)
	_ok("teclado: TAB abre o menu", await _ate(func() -> bool: return m.caderno.visible, 1.5))
	await _tecla(KEY_R)
	await _seg(0.3)
	_ok("R com o menu aberto não toca a fita", _parada())
	await _tecla(KEY_TAB)
	_ok("teclado: TAB fecha", await _ate(func() -> bool: return not m.caderno.visible, 1.5))
