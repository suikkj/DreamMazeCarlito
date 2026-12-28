extends Node
## Controle (gamepad) para o jogo inteiro: traduz botões e analógicos para as ações, as teclas e o mouse que as telas já
## entendem. Nenhuma tela precisa saber que ele existe; quem quer mostrar o nome do botão usa Game.key_label() ou
## HorrorUI.key_hints(). Onde é preciso escrever, abre um teclado na tela.
##
##   NO JOGO                                            NAS JANELAS E MENUS
##   analógico esq.  andar (inclinou pouco, anda devagar)   analógico esq.  escolher opção; sem opção, move o cursor
##   analógico dir.  olhar                                  analógico dir.  move o cursor
##   A  usar     B  agachar (liga/desliga)                  A  confirmar / clicar     B  voltar
##   X  visão noturna     Y  mochila                        X  girar / clique direito     Y  fechar a mochila
##   LB  correr (segurar)     L3  correr até parar          direcional  setas
##   RT ou RB  foto     LT  olhar para trás                 RT / LT  aproximar / afastar
##   direcional: cima/baixo zoom, esq. mapa, dir. diário    START  voltar
##   Tomada 40: RT, RB ou direcional dir. = REVER; com a fita passando, direcional e analógico esq. voltam e adiantam, o resto para
##   START  pausa     BACK  diário                          ESCREVENDO: A letra, X apaga, Y espaço, START envia, B sai

signal mudou(no_controle: bool)

const ZONA := 0.20               # zona morta dos analógicos
const GIRO := 2.7                # rad/s com o analógico direito no fim do curso (vezes a sensibilidade das Opções)
const CURSOR := 1150.0           # px/s numa tela de 1080
const ESPERA_SETA := 0.36        # segurar uma direção num menu: primeira repetição e as seguintes
const RITMO_SETA := 0.12
const PASSOS := [["move_left", "move_right"], ["move_forward", "move_back"]]
const SETAS := {"move_left": KEY_LEFT, "move_right": KEY_RIGHT, "move_forward": KEY_UP, "move_back": KEY_DOWN}
const RUMO := {"move_left": Vector2i.LEFT, "move_right": Vector2i.RIGHT, "move_forward": Vector2i.UP, "move_back": Vector2i.DOWN}
const DIRECIONAL := {JOY_BUTTON_DPAD_UP: "move_forward", JOY_BUTTON_DPAD_DOWN: "move_back", JOY_BUTTON_DPAD_LEFT: "move_left", JOY_BUTTON_DPAD_RIGHT: "move_right"}
const LT := 100                  # os gatilhos são eixos; aqui viram "botões"
const RT := 101
const NOMES := {
	"interact": "A", "crouch": "B", "night_vision": "X", "inventory": "Y", "sprint": "LB", "foto": "RT", "focus": "LT",
	"map": "DIR. ESQ.", "journal": "BACK", "pause": "START", "acionar": "A", "hold_breath": "RB", "mic": "RT", "rewind": "DIR. DIR.",
}
const ROTULOS := {               # dicas escritas à mão nas telas (RODINHA = zoom da câmera, no mundo; RODA = zoom de um papel, na janela)
	"WASD": "ANALÓGICO ESQ.", "MOUSE": "ANALÓGICO DIR.", "RODINHA": "DIRECIONAL ↑↓", "RODA": "RT / LT", "CLIQUE": "RT", "ENTER": "A", "ESC": "B",
	"ESPAÇO": "A", "SETAS": "DIRECIONAL", "ARRASTAR": "SEGURAR A", "A/D": "←→", "A / D": "←→",
}

var ativo := false               # o último toque veio do controle
var papel: Control               # janela que usa o analógico esquerdo para mover a própria folha (quem abre se apresenta aqui)
var _eixo := {}
var _solta := {}                 # botão -> o que fazer quando ele soltar
var _forca := {}                 # ação de andar -> força que está valendo
var _avisou := {}                # ação de andar -> já saiu o evento de aperto
var _seta := {}                  # ação de andar -> tempo até repetir a seta no menu
var _dpad := {}                  # direcional apertado numa janela
var _corre := 0                  # L3: corre até soltar o analógico (hora em que apertou, ms; 0 = não)
var _agacha := false
var _cursor := Vector2.ZERO
var _cursor_vivo := false        # nesta janela, a pessoa está apontando com o analógico
var _calado := 0                 # até quando tecla e mouse são obra nossa (ms)
var _teclado: _Teclado


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -100
	# o Godot já liga A, B e o direcional às ações ui_*: sem tirar, cada botão valeria duas vezes
	for a: StringName in InputMap.get_actions():
		for ev: InputEvent in InputMap.action_get_events(a):
			if ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
				InputMap.action_erase_event(a, ev)
	get_tree().root.gui_focus_changed.connect(func(_c: Control) -> void: _cursor_vivo = false)      # abriu outra tela: a escolha volta para as setas
	var cl := CanvasLayer.new()
	cl.layer = 240                                 # acima até da área de trabalho (210)
	add_child(cl)
	_teclado = _Teclado.new()
	_teclado.visible = false
	cl.add_child(_teclado)


# ================================================================= nomes na tela
## Nome do botão desta ação ("" = não tem, ou a pessoa está no teclado).
func rotulo(acao: String) -> String:
	return str(NOMES.get(acao, "")) if ativo else ""


## Troca o nome da tecla pelo do botão, ou o do botão pelo da tecla, conforme o que a pessoa tem na mão.
func traduz(t: String) -> String:
	if not ativo:
		for a: String in NOMES:
			if NOMES[a] == t:
				return Game.tecla_de(a, "CLIQUE" if a == "foto" else t)
		return t
	var u := t.to_upper()
	if u == Game.teclas_andar():
		return ROTULOS["WASD"]
	if u == Game.teclas_lado():
		return ROTULOS["A/D"]
	if ROTULOS.has(u):
		return ROTULOS[u]
	for a: String in NOMES:
		if Game.tecla_de(a) == u:
			return NOMES[a]
	return t


## Ajuda de rodapé com duas redações: troca sozinha quando a pessoa larga o teclado e pega o controle.
func frase(l: Label, teclado: String, controle: String) -> Label:
	l.set_meta("frase", [teclado, controle])
	l.add_to_group("frase_controle")
	l.text = controle if ativo else teclado
	return l


func _refaz_dicas() -> void:
	for p: Node in get_tree().get_nodes_in_group("keycap"):
		(p.get_child(0) as Label).text = traduz(str(p.get_meta("tecla")))
	for l: Node in get_tree().get_nodes_in_group("frase_controle"):
		(l as Label).text = l.get_meta("frase")[1 if ativo else 0]


func vibra(fraco: float, forte: float, seg: float) -> void:
	if not ativo or bool(Game.get_setting("reduce_motion", false)) or float(Game.get_setting("hand_shake", 1.0)) <= 0.0:
		return
	for d: int in Input.get_connected_joypads():
		Input.start_joy_vibration(d, clampf(fraco, 0.0, 1.0), clampf(forte, 0.0, 1.0), seg)


# ================================================================= entrada
func _usa(no_controle: bool) -> void:
	if no_controle == ativo:
		return
	ativo = no_controle
	if not ativo:
		_larga_tudo()
	_refaz_dicas()
	mudou.emit(ativo)


func _larga_tudo() -> void:
	for b: int in _solta.keys():
		_botao(b, false)
	_anda(Vector2.ZERO)
	_dpad.clear()
	_seta.clear()
	_corre = 0
	if _agacha:
		_agacha = false
		_tecla("crouch", false)


func _input(ev: InputEvent) -> void:
	if ev is InputEventJoypadMotion:
		var m := ev as InputEventJoypadMotion
		_eixo[m.axis] = m.axis_value
		if absf(m.axis_value) > 0.35:
			_usa(true)
		if m.axis == JOY_AXIS_TRIGGER_LEFT or m.axis == JOY_AXIS_TRIGGER_RIGHT:
			var b := LT if m.axis == JOY_AXIS_TRIGGER_LEFT else RT
			if m.axis_value > 0.5 and not _solta.has(b):
				_botao(b, true)
			elif m.axis_value < 0.3 and _solta.has(b):
				_botao(b, false)
		get_viewport().set_input_as_handled()
	elif ev is InputEventJoypadButton:
		var jb := ev as InputEventJoypadButton
		_usa(true)
		_botao(jb.button_index, jb.pressed)
		get_viewport().set_input_as_handled()
	elif ativo and Time.get_ticks_msec() > _calado:
		if ev is InputEventKey or ev is InputEventMouseButton or (ev is InputEventMouseMotion and (ev as InputEventMouseMotion).relative.length() > 4.0):
			_usa(false)


## Está andando pelo mundo (true) ou há janela, menu ou caderno aberto (false)?
func no_jogo() -> bool:
	var c := get_tree().current_scene
	if c != null and c.has_method("em_janela"):
		return not bool(c.call("em_janela"))
	return Input.mouse_mode != Input.MOUSE_MODE_VISIBLE


func _fita02() -> bool:
	var c := get_tree().current_scene
	return c != null and c.is_in_group("fita02_main")


## A Fita 01 nova herda a cena da 02, mas lá não há foto nem diário: há a fita para rever.
func _fita01() -> bool:
	var c := get_tree().current_scene
	return c != null and c.is_in_group("fita01_main")


func _revendo() -> bool:
	return _fita01() and bool(get_tree().current_scene.get("fita").get("rodando"))


func _na_maquina() -> bool:
	var c := get_tree().current_scene
	return c != null and "jogando" in c and c.get("jogando") != null


func _emite(ev: InputEvent) -> void:
	_calado = Time.get_ticks_msec() + 160
	Input.parse_input_event(ev)


## Aperta ou solta a tecla que hoje está ligada à ação (respeita o remapeamento das Opções).
func _tecla(acao: String, on: bool) -> void:
	if not InputMap.has_action(acao):
		return
	for e: InputEvent in InputMap.action_get_events(acao):
		if e is InputEventKey:
			var k := (e as InputEventKey).physical_keycode
			_crua(k if k != KEY_NONE else (e as InputEventKey).keycode, on)
			return


func _crua(k: Key, on: bool, letra := 0) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.unicode = letra if on else 0
	ev.pressed = on
	_emite(ev)


func _mouse(botao: MouseButton, on: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = botao
	ev.pressed = on
	ev.position = Vector2(get_window().size) * 0.5
	if not no_jogo():                              # sem cursor na tela, a roda vale para a folha, que fica à esquerda das ferramentas
		ev.position = _cursor if _cursor_vivo else Vector2(get_window().size) * Vector2(0.38, 0.5)
	ev.global_position = ev.position
	if on:
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if botao == MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT
	_emite(ev)


func _gira_roda(cima: bool) -> void:
	_mouse(MOUSE_BUTTON_WHEEL_UP if cima else MOUSE_BUTTON_WHEEL_DOWN, true)
	_mouse(MOUSE_BUTTON_WHEEL_UP if cima else MOUSE_BUTTON_WHEEL_DOWN, false)


func _botao(b: int, on: bool) -> void:
	if not on:                                    # solta o que apertou, mesmo que a tela tenha mudado no meio
		if _solta.has(b):
			var c: Callable = _solta[b]
			_solta.erase(b)
			c.call()
		return
	_solta[b] = func() -> void: pass
	if _revendo():
		_botao_fita(b)
	elif no_jogo():
		_botao_jogo(b)
	else:
		_botao_janela(b)


func _botao_fita(b: int) -> void:
	match b:
		JOY_BUTTON_DPAD_LEFT: _segura(b, "move_left")
		JOY_BUTTON_DPAD_RIGHT: _segura(b, "move_right")
		JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_STICK: pass
		_: _segura(b, "rewind")


func _segura(b: int, acao: String) -> void:
	_tecla(acao, true)
	_solta[b] = _tecla.bind(acao, false)


func _segura_crua(b: int, k: Key) -> void:
	_crua(k, true)
	_solta[b] = _crua.bind(k, false)


func _segura_mouse(b: int, botao: MouseButton) -> void:
	_mouse(botao, true)
	_solta[b] = _mouse.bind(botao, false)


func _botao_jogo(b: int) -> void:
	match b:
		JOY_BUTTON_A: _segura(b, "interact")
		JOY_BUTTON_B:
			if _na_maquina():
				_segura(b, "pause")
			else:
				_agacha = not Input.is_action_pressed("crouch")      # (perder o foco da janela solta a tecla sozinho)
				_tecla("crouch", _agacha)
		JOY_BUTTON_X: _segura(b, "night_vision")
		JOY_BUTTON_Y: _segura(b, "inventory")
		JOY_BUTTON_LEFT_SHOULDER: _segura(b, "sprint")
		JOY_BUTTON_LEFT_STICK: _corre = Time.get_ticks_msec()
		JOY_BUTTON_RIGHT_SHOULDER, RT:
			if _fita01():
				_segura(b, "rewind")
			elif _fita02():
				_segura_mouse(b, MOUSE_BUTTON_LEFT)
			else:
				_segura(b, "hold_breath" if b == JOY_BUTTON_RIGHT_SHOULDER else "mic")
		LT, JOY_BUTTON_RIGHT_STICK: _segura(b, "focus")
		JOY_BUTTON_BACK: _segura(b, "journal")
		JOY_BUTTON_START: _segura(b, "pause")
		JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT:
			if _na_maquina():                       # no fliperama o direcional é o direcional
				_segura(b, DIRECIONAL[b])
			elif b == JOY_BUTTON_DPAD_UP or b == JOY_BUTTON_DPAD_DOWN:
				_gira_roda(b == JOY_BUTTON_DPAD_UP)
			elif b == JOY_BUTTON_DPAD_LEFT:
				_segura(b, "map")
			else:
				_segura(b, "journal" if _fita02() and not _fita01() else "rewind")


func _foco() -> Control:
	return get_viewport().gui_get_focus_owner()


func _botao_janela(b: int) -> void:
	var escreve := _escrevendo()
	match b:
		JOY_BUTTON_A:
			if _cursor_vivo:
				_segura_mouse(b, MOUSE_BUTTON_LEFT)
			elif escreve:
				_digita(_teclado.valor())
			elif _foco() != null:
				_segura_crua(b, KEY_ENTER)
			else:
				_segura(b, "interact")
		JOY_BUTTON_B: _segura(b, "pause")
		JOY_BUTTON_START:
			if escreve:
				_segura_crua(b, KEY_ENTER)
			else:
				_segura(b, "pause")
		JOY_BUTTON_X:
			if escreve:
				_segura_crua(b, KEY_BACKSPACE)
			elif _cursor_vivo:
				_segura_mouse(b, MOUSE_BUTTON_RIGHT)
			else:
				_segura_crua(b, KEY_R)
		JOY_BUTTON_Y:
			if escreve:
				_digita(" ")
			else:
				_segura(b, "inventory")
		JOY_BUTTON_BACK: _segura(b, "journal")
		RT, JOY_BUTTON_RIGHT_SHOULDER: _gira_roda(true)
		LT, JOY_BUTTON_LEFT_SHOULDER: _gira_roda(false)
		JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT:
			_cursor_vivo = false
			var a: String = DIRECIONAL[b]
			_dpad[a] = true
			_seta[a] = ESPERA_SETA
			_toca_seta(a)
			_solta[b] = func() -> void: _dpad.erase(a)


# ================================================================= escrever
## Há um campo de texto esperando? (ou uma tela que ouve letra por letra, no grupo "pede_teclado")
func _escrevendo() -> bool:
	if not ativo or no_jogo():
		return false
	var f := _foco()
	if f is LineEdit:
		return (f as LineEdit).editable and f.is_visible_in_tree()
	return get_tree().get_nodes_in_group("pede_teclado").any(func(n: Node) -> bool: return bool(n.call("pede_teclado")))


func _digita(v: String) -> void:
	match v:
		"apagar":
			_crua(KEY_BACKSPACE, true)
			_crua(KEY_BACKSPACE, false)
		"enviar":
			_crua(KEY_ENTER, true)
			_crua(KEY_ENTER, false)
		_:
			var u := v.unicode_at(0)
			_crua(u as Key, true, u)
			_crua(u as Key, false)


# ================================================================= analógicos
func esquerdo() -> Vector2:
	return _analogico(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y) if ativo else Vector2.ZERO


func _analogico(x: JoyAxis, y: JoyAxis) -> Vector2:
	var v := Vector2(float(_eixo.get(x, 0.0)), float(_eixo.get(y, 0.0)))
	var n := v.length()
	if n <= ZONA:
		return Vector2.ZERO
	return v / n * minf(1.0, (n - ZONA) / (0.95 - ZONA))


func _process(delta: float) -> void:
	_teclado.visible = _escrevendo()
	if not ativo:
		return
	var esq := _analogico(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y)
	var dir := _analogico(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)
	if _revendo():
		_cursor_vivo = false
		_anda(Vector2(esq.x, 0.0))
		return
	if no_jogo():
		_cursor_vivo = false
		_seta.clear()
		_dpad.clear()
		if _na_maquina() and esq != Vector2.ZERO:   # máquina: uma direção de cada vez, sem diagonal
			esq = Vector2(signf(esq.x), 0) if absf(esq.x) >= absf(esq.y) else Vector2(0, signf(esq.y))
		_anda(esq)
		if dir != Vector2.ZERO:
			var ev := InputEventMouseMotion.new()
			ev.relative = dir.normalized() * pow(dir.length(), 1.7) * GIRO / 0.0022 * delta * get_tree().root.get_final_transform().get_scale()      # o Godot desfaz a escala da janela
			ev.position = Vector2(get_window().size) * 0.5
			_emite(ev)
		return
	_anda(Vector2.ZERO)
	if is_instance_valid(papel) and papel.is_visible_in_tree():
		esq = Vector2.ZERO
	var d := Vector2.ZERO
	for a: String in _dpad:
		d += Vector2(RUMO[a])
	if d != Vector2.ZERO:
		_setas(d, delta)
	elif (_foco() != null or _teclado.visible) and not _cursor_vivo:
		_setas(esq, delta)
	else:
		_seta.clear()
		if esq.length() > dir.length():
			dir = esq
	_move_cursor(dir, delta)


## Andar: a força vai por Input.action_press (inclinou pouco, anda devagar); o "apertou" sai como evento, uma vez por toque.
func _anda(v: Vector2) -> void:
	for e in 2:
		for lado in 2:
			var a: String = PASSOS[e][lado]
			var f := maxf(0.0, v[e] * (-1.0 if lado == 0 else 1.0))
			if f > 0.0:
				Input.action_press(a, f)
				_forca[a] = f
			elif float(_forca.get(a, 0.0)) > 0.0:
				Input.action_release(a)
				_forca[a] = 0.0
			var on: bool = f > (0.35 if _avisou.get(a, false) else 0.55)
			if on != bool(_avisou.get(a, false)):
				_avisou[a] = on
				if _na_maquina() or not on:
					var ev := InputEventAction.new()
					ev.action = a
					ev.pressed = on
					ev.strength = 0.01
					Input.parse_input_event(ev)
	if _corre > 0:
		if v.length() > 0.3:
			_corre = Time.get_ticks_msec()
			Input.action_press("sprint")
		elif Time.get_ticks_msec() - _corre > 500:      # meio segundo de folga: dá para apertar antes de inclinar
			_corre = 0
			Input.action_release("sprint")


## Uma direção num menu: anda uma casa na hora e repete enquanto a pessoa segura.
func _setas(v: Vector2, delta: float) -> void:
	for e in 2:
		for lado in 2:
			var a: String = PASSOS[e][lado]
			if v[e] * (-1.0 if lado == 0 else 1.0) <= 0.55 or absf(v[e]) < absf(v[1 - e]):
				_seta.erase(a)
				continue
			if not _seta.has(a):
				_seta[a] = ESPERA_SETA
			else:
				_seta[a] -= delta
				if _seta[a] > 0.0:
					continue
				_seta[a] = RITMO_SETA
			_toca_seta(a)


func _toca_seta(a: String) -> void:
	if _escrevendo():
		_teclado.mover(RUMO[a])
	else:
		_crua(SETAS[a], true)
		_crua(SETAS[a], false)


func _move_cursor(v: Vector2, delta: float) -> void:
	if v == Vector2.ZERO:
		return
	var tela := Vector2(get_window().size)
	if not _cursor_vivo:
		_cursor_vivo = true
		var root := get_tree().root
		_cursor = root.get_final_transform() * root.get_mouse_position()
		if not Rect2(Vector2.ZERO, tela).has_point(_cursor):
			_cursor = tela * 0.5
	var antes := _cursor
	_cursor = (_cursor + v.normalized() * pow(v.length(), 1.6) * CURSOR * tela.y / 1080.0 * delta).clamp(Vector2(2, 2), tela - Vector2(2, 2))
	if not Game.qa_no_capture:                     # teste não puxa o mouse de quem está usando o computador
		Input.warp_mouse(_cursor)
	var ev := InputEventMouseMotion.new()
	ev.position = _cursor
	ev.global_position = _cursor
	ev.relative = _cursor - antes
	if _solta.has(JOY_BUTTON_A):
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT
	_emite(ev)


# ================================================================= teclado na tela
class _Teclado extends Control:
	const FILAS := ["1234567890", "QWERTYUIOP", "ASDFGHJKLÇ", "ZXCVBNM-.?"]
	const LARGAS := [["ESPAÇO", " "], ["APAGAR", "apagar"], ["ENVIAR", "enviar"]]
	const CEL := Vector2(68, 54)
	const VAO := 6.0

	var sel := Vector2i(0, 1)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func mover(d: Vector2i) -> void:
		var y := posmod(sel.y + d.y, 5)
		var x := posmod(sel.x + d.x, 10)
		if sel.y == 4 and d.x != 0:                  # teclas largas: três na fila
			x = [1, 5, 8][posmod(_larga(sel.x) + d.x, 3)]
		sel = Vector2i(x, y)
		Audio.ui("hover")
		queue_redraw()

	func valor() -> String:
		return LARGAS[_larga(sel.x)][1] if sel.y == 4 else FILAS[sel.y][sel.x]

	func _larga(x: int) -> int:
		return 0 if x < 4 else (1 if x < 7 else 2)

	func _tecla(r: Rect2, t: String, on: bool, tam: int) -> void:
		draw_rect(r, HorrorUI.INK if on else Color(0.05, 0.05, 0.048, 0.94))
		draw_rect(r, Color(HorrorUI.INK, 0.9 if on else 0.28), false, 1.0)
		var f := HorrorUI.font_mono()
		draw_string(f, Vector2(r.position.x, r.position.y + r.size.y * 0.5 + tam * 0.36), t, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, tam, Color("0c0b0a") if on else HorrorUI.INK)

	func _draw() -> void:
		var larg := 10.0 * CEL.x + 9.0 * VAO
		var alt := 5.0 * CEL.y + 4.0 * VAO
		var o := Vector2((size.x - larg) * 0.5, size.y - alt - 92.0)
		draw_rect(Rect2(o - Vector2(22, 20), Vector2(larg + 44, alt + 76)), Color(0.012, 0.012, 0.012, 0.93))
		for y in 4:
			for x in 10:
				_tecla(Rect2(o + Vector2(x * (CEL.x + VAO), y * (CEL.y + VAO)), CEL), FILAS[y][x], sel == Vector2i(x, y), 26)
		var l3 := (larg - 2.0 * VAO) / 3.0
		for k in 3:
			_tecla(Rect2(o + Vector2(k * (l3 + VAO), 4.0 * (CEL.y + VAO)), Vector2(l3, CEL.y)), LARGAS[k][0], sel.y == 4 and _larga(sel.x) == k, 19)
		draw_string(HorrorUI.font_mono(), o + Vector2(0, alt + 34), "A  letra      X  apagar      Y  espaço      START  enviar      B  sair", HORIZONTAL_ALIGNMENT_CENTER, larg, 17, Color(HorrorUI.INK, 0.62))
