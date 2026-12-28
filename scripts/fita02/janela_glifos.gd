class_name Fita02Glifos
extends Control
## Piscina cheia (RAM-504): a pedra dos bichos de um lado, as traduções fora de ordem do outro. O mouse acende todos os
## sinais iguais (a fileira que olha para a direita está espelhada). A pergunta: qual destes é "primeira"?

signal fechar(v: Variant)

const PLACA1 := "res://assets/fita02/setor05/504/RAM-504_placa_1.png"
const PLACA2 := "res://assets/fita02/setor05/504/RAM-504_placa_2.png"
const LAPIS := [Color("d8402e"), Color("2468c0"), Color("2f8a44"), Color("c87a14"), Color("8a3aa8"), Color("0f8a94")]
const N := 72

var main: Node
var _casa := {}                     # Vector2i(coluna, fileira) -> sinal
var _origem := Vector2.ZERO
var _passo := Vector2.ONE
var _tam := Vector2.ONE
var _certo := ""
var _sobre := ""
var _escolhido := Vector2i(-1, -1)
var _cor := {}                      # sinal -> índice do lápis
var _foto: TextureRect
var _mat: ShaderMaterial
var _msg: Label
var _bt: Button
var _erros := 0
var _fim := false
var _t := 0.0
var _aceso := {}


func _ready() -> void:
	name = "glifos"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/fita02/glifos.json"))
	for c: Array in d["casas"]:
		_casa[Vector2i(int(c[1]), int(c[0]))] = str(c[2])
	_origem = Vector2(d["origem"][0], d["origem"][1])
	_passo = Vector2(d["passo"][0], d["passo"][1])
	_tam = Vector2(d["tam"][0], d["tam"][1])
	_certo = str(d["certo"])
	var g: Variant = main.valor("glifos_lapis", {})
	if g is Dictionary:
		for k: String in g:
			_cor[k] = int(g[k])
	var t := get_viewport_rect().size
	var e := t.y / 1080.0
	var fundo := ColorRect.new()
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mf := ShaderMaterial.new()
	mf.shader = load("res://shaders/fita02/azulejo_2d.gdshader")
	mf.set_shader_parameter("tela", t)
	fundo.material = mf
	add_child(fundo)
	var h1 := t.y * 0.875
	var k := h1 / _tam.y
	_foto = _papel(PLACA1, Vector2(_tam.x * k, h1), Vector2(t.x * 0.5 - _tam.x * k - 34 * e, 30 * e), -0.010, e)
	_foto.mouse_filter = Control.MOUSE_FILTER_STOP
	_foto.gui_input.connect(_na_pedra)
	_foto.mouse_exited.connect(func() -> void: _sobre = "")
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/fita02/glifos.gdshader")
	_mat.set_shader_parameter("meia", _passo * 0.52 / _tam)
	_foto.material = _mat
	var l2 := minf(_tam.x * k * 1.08, t.x * 0.44)
	_papel(PLACA2, Vector2(l2, l2 * 0.948), Vector2(t.x * 0.5 + 40 * e, 52 * e), 0.014, e)
	_msg = Label.new()
	_msg.add_theme_font_override("font", load("res://assets/fonts/PatrickHand.ttf"))
	_msg.add_theme_font_size_override("font_size", int(36 * e))
	_msg.add_theme_color_override("font_color", Color("f6f2e4"))
	_msg.add_theme_color_override("font_outline_color", Color(0.02, 0.10, 0.13, 0.95))
	_msg.add_theme_constant_override("outline_size", int(12 * e))
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg.position = Vector2(t.x * 0.5 + 44 * e, 52 * e + l2 * 0.948 + 34 * e)
	_msg.size = Vector2(l2, 150 * e)
	_msg.text = "Uma destas fileiras diz “primeira”. Qual é o sinal?"
	add_child(_msg)
	_bt = Button.new()
	_bt.text = "É ESTE"
	_bt.add_theme_font_override("font", load("res://assets/fonts/Oswald.ttf"))
	_bt.add_theme_font_size_override("font_size", int(30 * e))
	for q: Array in [["normal", Color("1f5d7a")], ["hover", Color("2f86ac")], ["pressed", Color("174a62")], ["disabled", Color(0.12, 0.22, 0.27, 0.75)], ["focus", Color(0, 0, 0, 0)]]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = q[1]
		sb.set_corner_radius_all(int(6 * e))
		sb.set_content_margin_all(10 * e)
		_bt.add_theme_stylebox_override(q[0], sb)
	_bt.position = Vector2(t.x * 0.5 + 44 * e, t.y - 142 * e)
	_bt.size = Vector2(230 * e, 58 * e)
	_bt.disabled = true
	_bt.focus_mode = Control.FOCUS_NONE
	_bt.pressed.connect(_responder)
	add_child(_bt)
	var aj := Controle.frase(HorrorUI.mono("", int(20 * e)), "MOUSE  acende os iguais     CLIQUE  escolher     BOTÃO DIREITO  pintar     SETAS + ENTER     ESC  sair", "ANALÓGICO  acende os iguais     DIRECIONAL  escolher     A  responder     X  pintar     B  sair")
	aj.position = Vector2(90 * e, t.y - 46 * e)
	add_child(aj)
	_pinta()


func _papel(tex: String, tam: Vector2, em: Vector2, giro: float, e: float) -> TextureRect:
	var s := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.0)
	sb.shadow_color = Color(0.01, 0.06, 0.08, 0.55)
	sb.shadow_size = int(26 * e)
	sb.shadow_offset = Vector2(8, 12) * e
	s.add_theme_stylebox_override("panel", sb)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.position = em
	s.size = tam
	s.pivot_offset = tam * 0.5
	s.rotation = giro
	add_child(s)
	var r := TextureRect.new()
	r.texture = load(tex)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.size = tam
	r.position = em
	r.pivot_offset = tam * 0.5
	r.rotation = giro
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r


# ------------------------------------------------------------------ mouse e teclado
func _em(p: Vector2) -> Vector2i:
	var q := (p / _foto.size * _tam - _origem) / _passo
	return Vector2i(floori(q.x), floori(q.y))


func _na_pedra(ev: InputEvent) -> void:
	if _fim:
		return
	if ev is InputEventMouseMotion:
		_sobre = _casa.get(_em(ev.position), "")
	elif ev is InputEventMouseButton and ev.pressed:
		var c := _em(ev.position)
		if not _casa.has(c):
			return
		if ev.button_index == MOUSE_BUTTON_LEFT:
			_escolher(c)
		elif ev.button_index == MOUSE_BUTTON_RIGHT:
			_pintar(_casa[c])
		_foto.accept_event()


func _escolher(c: Vector2i) -> void:
	_escolhido = c
	_bt.disabled = false
	main.tocar("lapis", -14.0)
	_msg.text = "Este sinal quer dizer “primeira”?"


func _pintar(s: String) -> void:
	var i := int(_cor.get(s, -1)) + 1
	if i >= LAPIS.size():
		_cor.erase(s)
	else:
		_cor[s] = i
	main.tocar("lapis", -14.0, 1.15)
	main.marcar("glifos_lapis", _cor.duplicate())


func tecla(ev: InputEventKey) -> bool:
	if _fim:
		return false
	var passo := {KEY_LEFT: Vector2i.LEFT, KEY_A: Vector2i.LEFT, KEY_RIGHT: Vector2i.RIGHT, KEY_D: Vector2i.RIGHT, KEY_UP: Vector2i.UP, KEY_W: Vector2i.UP, KEY_DOWN: Vector2i.DOWN, KEY_S: Vector2i.DOWN}
	if passo.has(ev.keycode):
		var c := _escolhido
		if not _casa.has(c):
			c = Vector2i(0, 0)
		else:
			var d: Vector2i = passo[ev.keycode]
			for i in 12:
				c += d
				c = Vector2i(posmod(c.x, 9), posmod(c.y, 11))
				if _casa.has(c):
					break
		if _casa.has(c):
			_escolher(c)
		return true
	match ev.keycode:
		KEY_ENTER, KEY_KP_ENTER, KEY_E:
			if _casa.has(_escolhido):
				_responder()
			return true
		KEY_R:
			if _casa.has(_escolhido):
				_pintar(_casa[_escolhido])
			return true
	return false


func _quantos(s: String) -> int:
	var n := 0
	for c: Vector2i in _casa:
		if _casa[c] == s:
			n += 1
	return n


func _responder() -> void:
	if _fim or not _casa.has(_escolhido):
		return
	var s: String = _casa[_escolhido]
	if s == _certo:
		_fim = true
		_bt.visible = false
		_sobre = ""
		_msg.text = "“Primeira.” Uma bandeirinha com um ponto embaixo. É o único sinal da pedra que não se repete, igual à palavra."
		main.tocar("acerto", -6.0)
		await get_tree().create_timer(0.05 if main.pressa else 3.4, true, false, true).timeout
		fechar.emit(true)
		return
	_erros += 1
	main.tocar("erro", -10.0)
	_bt.disabled = true
	_escolhido = Vector2i(-1, -1)
	if _erros < 3:
		_msg.text = "Não. Esse sinal aparece %d vezes na pedra. Quantas vezes “primeira” aparece nas traduções?" % _quantos(s)
	else:
		_msg.text = "Criatura, noite, ouve, não: tudo se repete. Uma palavra só está sozinha. O sinal dela também tem que estar."


# ------------------------------------------------------------------ desenho
func _process(delta: float) -> void:
	_t += delta
	var alvo := {}
	for c: Vector2i in _casa:
		var s: String = _casa[c]
		var f := 0.0
		if s == _sobre and _sobre != "":
			f = 0.75
		if _escolhido != Vector2i(-1, -1) and s == _casa.get(_escolhido, ""):
			f = 1.0
		alvo[c] = f
	for c: Vector2i in alvo:
		_aceso[c] = lerpf(float(_aceso.get(c, 0.0)), alvo[c], 1.0 - exp(-delta * 14.0))
	_pinta()
	if main.robo and not _fim and _t > 0.25:
		for c: Vector2i in _casa:
			if _casa[c] == _certo:
				_escolher(c)
		_responder()


func _pinta() -> void:
	var a := PackedVector4Array()
	var cs := PackedColorArray()
	a.resize(N)
	cs.resize(N)
	var i := 0
	for c: Vector2i in _casa:
		var s: String = _casa[c]
		var m := (_origem + (Vector2(c) + Vector2(0.5, 0.5)) * _passo) / _tam
		var k := float(_aceso.get(c, 0.0))
		var pint := int(_cor.get(s, -1))
		a[i] = Vector4(m.x, m.y, k, 1.0 if pint >= 0 else 0.0)
		var cor: Color = LAPIS[pint] if pint >= 0 else Color("c22a1c")
		if c == _escolhido:
			cor.a = 1.0
		else:
			cor.a = 0.0
		cs[i] = cor
		i += 1
	_mat.set_shader_parameter("casas", a)
	_mat.set_shader_parameter("cores", cs)
	_mat.set_shader_parameter("n", i)
