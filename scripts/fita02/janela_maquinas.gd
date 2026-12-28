class_name Fita02Maquinas
extends Control
## Casa das máquinas de escrever (RAM-503): seis folhas soltas e as seis tiras de teste. Cada folha tem o defeito de uma
## máquina só. A lupa segue o mouse em cima de qualquer papel; clicar numa tira escolhe a máquina; o botão devolve a folha.
## As FITAS das máquinas (que têm a resposta do site) nunca aparecem aqui.

signal fechar(v: Variant)

const S503 := "res://assets/fita02/setor05/503/"
## Folha da mesa (1 a 6) -> [arquivo do autor, máquina]. A ordem da mesa não acompanha a das máquinas.
const FOLHAS := [["RAM-503_folha_03.png", 2], ["RAM-503_folha_07.png", 5], ["RAM-503_folha_14.png", 1], ["RAM-503_folha_01.png", 3], ["RAM-503_folha_09.png", 0], ["RAM-503_folha_13.png", 4]]
const MAQ := ["A", "B", "C", "D", "E", "F"]

var main: Node
var comecar := 0
var _i := 0
var _sel := -1
var _folha: TextureRect
var _tiras: Array[Control] = []
var _abas: Array[Button] = []
var _papeis: Array[TextureRect] = []
var _molduras: Array[Panel] = []
var _bt: Button
var _msg: Label
var _lupa: ColorRect
var _lm: ShaderMaterial
var _erros := 0
var _fim := false
var _t := 0.0
var _e := 1.0
var _r := 150.0
var _mouse_em := Vector2(-999, -999)


func _ready() -> void:
	name = "maquinas"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var t := get_viewport_rect().size
	_e = t.y / 1080.0
	_r = 158.0 * _e
	var w := minf(t.x, t.y * 16.0 / 9.0)                    # a altura das folhas acompanha a largura: em tela 21:9 elas cobriam o botão e o rodapé
	var x0 := (t.x - w) * 0.5
	var fundo := TextureRect.new()
	fundo.texture = load("res://assets/fita02/ph/tex/dark_wood_diff.jpg")
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.stretch_mode = TextureRect.STRETCH_TILE
	fundo.modulate = Color(0.62, 0.52, 0.44)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)
	var lf := w * 0.415
	_folha = _papel(Vector2(lf, lf * 1100.0 / 1300.0), Vector2(x0 + w * 0.030, 92 * _e), -0.007)
	var larg := w * 0.243
	var alt := larg * 640.0 / 1300.0
	for k in 6:
		var p := Vector2(x0 + w * 0.482 + (k % 2) * (larg + 22 * _e), 92 * _e + (k / 2) * (alt + 26 * _e))
		var r := _papel(Vector2(larg, alt), p, [0.006, -0.005, -0.008, 0.007, 0.005, -0.006][k])
		r.texture = load(S503 + "RAM-503_teste_maquina_%s.png" % MAQ[k])
		r.mouse_filter = Control.MOUSE_FILTER_STOP
		r.gui_input.connect(_na_tira.bind(k))
		_tiras.append(r)
		var m := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.draw_center = false
		sb.border_color = Color("f0b23c")
		sb.set_border_width_all(int(5 * _e))
		sb.set_corner_radius_all(int(4 * _e))
		m.add_theme_stylebox_override("panel", sb)
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.size = r.size + Vector2.ONE * 14 * _e
		m.position = r.position - Vector2.ONE * 7 * _e
		m.pivot_offset = m.size * 0.5
		m.rotation = r.rotation
		m.visible = false
		add_child(m)
		_molduras.append(m)
	for k in 6:
		var b := _botao("FOLHA %d" % (k + 1), Vector2(x0 + w * 0.030 + k * (lf / 6.0), 28 * _e), Vector2(lf / 6.0 - 8 * _e, 46 * _e), 21)
		b.pressed.connect(_trocar.bind(k))
		_abas.append(b)
	var y := 92 * _e + 3 * (alt + 26 * _e)
	_msg = Label.new()
	_msg.add_theme_font_override("font", load("res://assets/fonts/PatrickHand.ttf"))
	_msg.add_theme_font_size_override("font_size", int(31 * _e))
	_msg.add_theme_color_override("font_color", Color("f4ead2"))
	_msg.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02, 0.95))
	_msg.add_theme_constant_override("outline_size", int(10 * _e))
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg.position = Vector2(x0 + w * 0.482, y + 4 * _e)
	_msg.size = Vector2(larg * 2 + 22 * _e, 96 * _e)
	add_child(_msg)
	_bt = _botao("DEVOLVER", Vector2(x0 + w * 0.482, t.y - 128 * _e), Vector2(420 * _e, 56 * _e), 27)
	_bt.pressed.connect(_devolver)
	var aj := Controle.frase(HorrorUI.mono("", int(19 * _e)), "MOUSE  lupa     CLIQUE  escolher a máquina     RODA ou 1-6  trocar de folha     ENTER  devolver     ESC  sair", "ANALÓGICO  lupa     DIRECIONAL  escolher a máquina     RT / LT  trocar de folha     A  devolver     B  sair")
	aj.position = Vector2(x0 + w * 0.030, t.y - 44 * _e)
	add_child(aj)
	_lupa = ColorRect.new()
	_lupa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lupa.size = Vector2.ONE * _r * 2.0
	_lm = ShaderMaterial.new()
	_lm.shader = load("res://shaders/fita02/lupa.gdshader")
	_lupa.material = _lm
	_lupa.visible = false
	add_child(_lupa)
	_i = comecar
	if _feita(_i):
		_i = _proxima()
	_trocar(_i)


func _papel(tam: Vector2, em: Vector2, giro: float) -> TextureRect:
	var s := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = int(20 * _e)
	sb.shadow_offset = Vector2(6, 9) * _e
	s.add_theme_stylebox_override("panel", sb)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.position = em
	s.size = tam
	s.pivot_offset = tam * 0.5
	s.rotation = giro
	add_child(s)
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.size = tam
	r.position = em
	r.pivot_offset = tam * 0.5
	r.rotation = giro
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	_papeis.append(r)
	return r


func _botao(txt: String, em: Vector2, tam: Vector2, corpo: int) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_override("font", load("res://assets/fonts/Oswald.ttf"))
	b.add_theme_font_size_override("font_size", int(corpo * _e))
	for q: Array in [["normal", Color("5a3a26")], ["hover", Color("7a5236")], ["pressed", Color("402818")], ["disabled", Color(0.16, 0.11, 0.08, 0.85)], ["focus", Color(0, 0, 0, 0)]]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = q[1]
		sb.set_corner_radius_all(int(5 * _e))
		sb.set_content_margin_all(6 * _e)
		b.add_theme_stylebox_override(q[0], sb)
	b.position = em
	b.size = tam
	b.focus_mode = Control.FOCUS_NONE
	add_child(b)
	return b


# ------------------------------------------------------------------ estado
func _feita(k: int) -> bool:
	return main.marcado("maq_%d" % (k + 1))


func _proxima() -> int:
	for d in 6:
		var k := (_i + d) % 6
		if not _feita(k):
			return k
	return _i


func _trocar(k: int) -> void:
	if _fim:
		return
	_i = k
	_folha.texture = load(S503 + str(FOLHAS[k][0]))
	_escolher(-1)
	if _feita(k):
		_msg.text = "Esta já voltou para a máquina %s." % MAQ[int(FOLHAS[k][1])]
	else:
		_msg.text = "Folha %d. Quem bateu isto tem um defeito. Qual das seis tiras tem o mesmo?" % (k + 1)
	main.tocar("papel", -16.0)
	for j in 6:
		_abas[j].text = "FOLHA %d%s" % [j + 1, "  %s" % MAQ[int(FOLHAS[j][1])] if _feita(j) else ""]
		_abas[j].modulate = Color(0.62, 0.95, 0.66) if _feita(j) else (Color(1.35, 1.2, 0.9) if j == k else Color(0.82, 0.82, 0.82))


func _escolher(k: int) -> void:
	_sel = k
	for j in 6:
		_molduras[j].visible = j == k
	_bt.disabled = k < 0 or _feita(_i)
	_bt.text = "ESCOLHA UMA TIRA" if k < 0 else "DEVOLVER À MÁQUINA %s" % MAQ[k]


func _na_tira(ev: InputEvent, k: int) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not _fim:
		main.tocar("tecla", -14.0)
		_escolher(k)


func _input(ev: InputEvent) -> void:
	if ev is InputEventMouse:
		_mouse_em = get_global_transform().affine_inverse() * (ev as InputEventMouse).position
	if not _fim and ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_trocar(posmod(_i + (1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -1), 6))
		get_viewport().set_input_as_handled()


func tecla(ev: InputEventKey) -> bool:
	if _fim:
		return false
	if ev.keycode >= KEY_1 and ev.keycode <= KEY_6:
		_trocar(ev.keycode - KEY_1)
		return true
	var d: int = {KEY_LEFT: -1, KEY_RIGHT: 1, KEY_UP: -2, KEY_DOWN: 2}.get(ev.keycode, 0)
	if d != 0:
		_escolher(0 if _sel < 0 else posmod(_sel + d, 6))
		return true
	if ev.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_E]:
		if not _bt.disabled:
			_devolver()
		return true
	return false


func _devolver() -> void:
	if _fim or _sel < 0 or _feita(_i):
		return
	if _sel != int(FOLHAS[_i][1]):
		_erros += 1
		main.tocar("erro", -10.0)
		_msg.text = "A máquina %s cospe a folha de volta. O defeito dela é outro." % MAQ[_sel] if _erros % 3 != 0 else \
			"Não olho o que está escrito, olho como: que letra sai torta, falha, afunda ou borra em TODAS as linhas?"
		_escolher(-1)
		return
	main.marcar("maq_%d" % (_i + 1))
	main.tocar("acerto", -8.0, 0.9 + _sel * 0.04)
	var falta := 0
	for k in 6:
		if not _feita(k):
			falta += 1
	if falta == 0:
		_fim = true
		_bt.visible = false
		_trocar_abas()
		_msg.text = "As seis voltaram. As máquinas pararam de bater cada uma a sua coisa."
		await get_tree().create_timer(0.05 if main.pressa else 2.6, true, false, true).timeout
		fechar.emit(true)
		return
	_trocar(_proxima())


func _trocar_abas() -> void:
	for j in 6:
		_abas[j].text = "FOLHA %d  %s" % [j + 1, MAQ[int(FOLHAS[j][1])]]
		_abas[j].modulate = Color(0.62, 0.95, 0.66)


# ------------------------------------------------------------------ lupa
func _process(delta: float) -> void:
	_t += delta
	var p := _mouse_em if _mouse_em.x > -900.0 else get_local_mouse_position()
	var alvo: TextureRect = null
	for r in _papeis:
		var q := r.get_transform().affine_inverse() * p
		if Rect2(Vector2.ZERO, r.size).has_point(q) and r.texture != null:
			alvo = r
			_lm.set_shader_parameter("foto", r.texture)
			_lm.set_shader_parameter("centro", q / r.size)
			_lm.set_shader_parameter("raio", Vector2(_r, _r) / r.size)
			_lm.set_shader_parameter("vezes", 2.1 if r == _folha else 2.9)
	_lupa.visible = alvo != null
	_lupa.position = p - Vector2(_r, _r) + Vector2(0, -_r * 0.92)
	if main.robo and not _fim and _t > 0.12:
		_t = 0.0
		_i = _proxima()
		_escolher(int(FOLHAS[_i][1]))
		_devolver()
