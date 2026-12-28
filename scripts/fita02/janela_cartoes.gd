class_name Fita02Cartoes
extends Control
## RAM-505 no jogo: a leitora come dezessete cartões na ordem do número do canto. Uns estão de ponta-cabeça (o canto
## cortado diz) e existem dois cartões 13: vale o de data mais nova, mesmo que o rodapé diga outra coisa.
## A pergunta do site é outra; aqui só importa a ordem dos arquivos.

signal fechar(v: Variant)

const PASTA := "res://assets/fita02/setor05/505/RAM-505_cartao_%02d.jpg"
const VIRADOS := [2, 7, 8, 10, 11, 14]      # nessas imagens o cartão já vem de ponta-cabeça
const PROP := 1870.0 / 820.0

var main: Node
var lidos := 0
var _cartas: Array[Button] = []
var _visor: Control
var _msg: Label
var _leds: Array[ColorRect] = []
var _fenda: Panel
var _erros := 0
var _fim := false


func _ready() -> void:
	name = "cartoes"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lidos = int(main.valor("cartoes_lidos", 0))
	var t := get_viewport_rect().size
	var esc := t.y / 1080.0
	var w := _largura()
	var x0 := (t.x - w) * 0.5
	# a leitora
	var maq := Panel.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color("20262a")
	st.border_color = Color("56646a")
	st.set_border_width_all(3)
	st.set_corner_radius_all(10)
	maq.add_theme_stylebox_override("panel", st)
	maq.position = Vector2(x0 + w * 0.5 + 20 * esc, 60 * esc)
	maq.size = Vector2(w * 0.5 - 110 * esc, 400 * esc)
	add_child(maq)
	var tit := HorrorUI.mono("LEITORA DE ROTA  ·  RAM-505", int(24 * esc))
	tit.position = Vector2(28, 20) * esc
	maq.add_child(tit)
	_fenda = Panel.new()
	var sf := StyleBoxFlat.new()
	sf.bg_color = Color("050607")
	sf.border_color = Color("8a9296")
	sf.border_width_bottom = 4
	_fenda.add_theme_stylebox_override("panel", sf)
	_fenda.position = Vector2(28, 78) * esc
	_fenda.size = Vector2(maq.size.x - 56 * esc, 30 * esc)
	maq.add_child(_fenda)
	var larg := (maq.size.x - 56 * esc) / 17.0
	for i in 17:
		var c := ColorRect.new()
		c.position = Vector2(28 * esc + i * larg, 140 * esc)
		c.size = Vector2(larg - 7 * esc, 26 * esc)
		maq.add_child(c)
		_leds.append(c)
	_msg = HorrorUI.mono("", int(25 * esc))
	_msg.position = Vector2(28, 196) * esc
	_msg.size = Vector2(maq.size.x - 56 * esc, 170 * esc)
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg.add_theme_color_override("font_color", Color("9fe0b8"))
	maq.add_child(_msg)
	# cartão de perto
	_visor = Control.new()
	_visor.position = Vector2(x0 + 90 * esc, 84 * esc)
	_visor.size = Vector2(1, 1)
	add_child(_visor)
	# mesa: dezoito cartões embaralhados
	var nums := range(1, 18)
	nums.append(-13)
	var g := RandomNumberGenerator.new()
	g.seed = 505
	for i in range(nums.size() - 1, 0, -1):
		var j := g.randi_range(0, i)
		var x: int = nums[i]
		nums[i] = nums[j]
		nums[j] = x
	var cl := (w - 180 * esc) / 6.0
	var ch := 178 * esc
	for k in nums.size():
		var n: int = nums[k]
		if absi(n) <= lidos and n > 0:
			continue
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_ALL
		var alt := minf(ch * 0.92, (cl - 16 * esc) / PROP)
		b.custom_minimum_size = Vector2(alt * PROP, alt)
		b.size = b.custom_minimum_size
		b.position = Vector2(x0 + 90 * esc + (k % 6) * cl, 500 * esc + floorf(k / 6.0) * ch)
		b.set_meta("n", n)
		b.set_meta("virado", absi(n) in VIRADOS or absi(n) in [5, 16])
		b.set_meta("tam", b.size)
		var c := _cartao(n, b.size)
		c.name = "face"
		c.rotation = PI if b.get_meta("virado") else 0.0
		b.add_child(c)
		b.mouse_entered.connect(func() -> void: b.grab_focus())
		b.focus_entered.connect(_mostrar.bind(b))
		b.gui_input.connect(_entrada.bind(b))
		add_child(b)
		_cartas.append(b)
	var r := Controle.frase(HorrorUI.mono("", int(20 * esc)), "CLIQUE ou ENTER  pôr na leitora      BOTÃO DIREITO ou R  virar o cartão      ESC  sair", "←→  escolher      A  pôr na leitora      X  virar o cartão      B  sair")
	r.position = Vector2(x0 + 90 * esc, t.y - 38 * esc)
	add_child(r)
	_luzes()
	_dizer("PRONTA. CANTO CORTADO EM CIMA, À ESQUERDA.\nPRÓXIMO CARTÃO: %02d" % (lidos + 1))
	if not _cartas.is_empty():
		_cartas[0].grab_focus.call_deferred()


## A mesa nunca passa de 16:9: a altura do cartão de perto acompanha a largura, e em tela 21:9 ele entrava por baixo dos outros.
func _largura() -> float:
	var t := get_viewport_rect().size
	return minf(t.x, t.y * 16.0 / 9.0)


## Um cartão com a cara certa para cima quando rotation = 0.
func _cartao(n: int, tam: Vector2) -> Control:
	var c := Control.new()
	c.size = tam
	c.pivot_offset = tam * 0.5
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var im := TextureRect.new()
	im.texture = load(PASTA % absi(n))
	im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	im.size = tam
	im.pivot_offset = tam * 0.5
	im.rotation = PI if absi(n) in VIRADOS else 0.0
	im.mouse_filter = Control.MOUSE_FILTER_IGNORE
	im.modulate = Color(0.86, 0.83, 0.78) if n < 0 else Color.WHITE
	c.add_child(im)
	var l := Fita02Janelas.manuscrito("%02d" % absi(n), int(tam.y * 0.27), Color("3a3f55"))
	l.autowrap_mode = TextServer.AUTOWRAP_OFF          # com quebra e sem largura, cada algarismo caía numa linha
	l.position = Vector2(tam.x - tam.y * 0.42, tam.y * 0.60)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(l)
	if absi(n) == 13:
		var e := Fita02Janelas.datilografado("VERSÃO 2   02/03/1979" if n < 0 else "VERSÃO 1   14/03/1979", int(tam.y * 0.095), Color("7a2a22"))
		e.autowrap_mode = TextServer.AUTOWRAP_OFF
		e.position = Vector2(tam.y * 0.16, tam.y * 0.86)
		e.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(e)
	return c


func _mostrar(b: Button) -> void:
	for f in _visor.get_children():
		f.queue_free()
	var larg := _largura() * 0.5 - 100 * get_viewport_rect().size.y / 1080.0
	var c := _cartao(b.get_meta("n"), Vector2(larg, larg / PROP))
	c.rotation = PI if b.get_meta("virado") else 0.0
	_visor.add_child(c)
	for o in _cartas:
		if is_instance_valid(o):
			o.modulate = Color.WHITE if o == b else Color(0.72, 0.72, 0.72)


func _entrada(ev: InputEvent, b: Button) -> void:
	if _fim:
		return
	if ev is InputEventMouseButton and ev.pressed:
		if ev.button_index == MOUSE_BUTTON_LEFT:
			_por(b)
		elif ev.button_index == MOUSE_BUTTON_RIGHT:
			_virar(b)
		b.accept_event()
	elif ev.is_action_pressed("ui_accept") or ev.is_action_pressed("interact"):
		_por(b)
		b.accept_event()
	elif ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_R:
		_virar(b)
		b.accept_event()


func _virar(b: Button) -> void:
	b.set_meta("virado", not b.get_meta("virado"))
	main.tocar("papel", -14.0, 1.2)
	var f := b.get_node("face") as Control
	b.create_tween().tween_property(f, "rotation", PI if b.get_meta("virado") else 0.0, 0.16)
	_mostrar(b)


func _por(b: Button) -> void:
	if _fim or not is_instance_valid(b) or b.get_meta("indo", false):
		return
	var n: int = b.get_meta("n")
	if b.get_meta("virado"):
		_recusar(b, "DEVOLVIDO: CANTO CORTADO DO LADO ERRADO.")
	elif absi(n) != lidos + 1:
		_recusar(b, "DEVOLVIDO: FORA DE ORDEM.\nPRÓXIMO CARTÃO: %02d" % (lidos + 1))
	elif n < 0:
		_recusar(b, "CARTÃO 13 VENCIDO.\nVALE A DATA, NÃO A VERSÃO.")
	else:
		lidos += 1
		main.marcar("cartoes_lidos", lidos)
		main.tocar("leitora", -8.0, 1.0 + lidos * 0.012)
		b.set_meta("indo", true)
		_cartas.erase(b)
		var tw := b.create_tween().set_parallel()
		tw.tween_property(b, "global_position", _fenda.global_position + Vector2(_fenda.size.x * 0.5 - b.size.x * 0.5, -b.size.y * 0.5), 0.22).set_trans(Tween.TRANS_CUBIC)
		tw.tween_property(b, "scale:y", 0.02, 0.18).set_delay(0.2)
		tw.chain().tween_callback(b.queue_free)
		_luzes()
		if lidos >= 17:
			_acabar()
		else:
			_dizer("LIDO.\nPRÓXIMO CARTÃO: %02d" % (lidos + 1))
			if not _cartas.is_empty():
				_cartas[0].grab_focus.call_deferred()


func _recusar(b: Button, t: String) -> void:
	_erros += 1
	main.tocar("erro", -10.0)
	_dizer(t)
	var x := b.position.x
	var tw := b.create_tween()
	for d: float in [9.0, -9.0, 5.0, 0.0]:
		tw.tween_property(b, "position:x", x + d, 0.05)


func _acabar() -> void:
	_fim = true
	for b in _cartas:
		b.visible = false
	_dizer("ROTA ACEITA.\nDESTINO: CARROSSEL. MEIA VOLTA.")
	main.tocar("acerto", -6.0)
	await get_tree().create_timer(1.6, true, false, true).timeout
	fechar.emit(true)


func _luzes() -> void:
	for i in 17:
		_leds[i].color = Color("7fe0a0") if i < lidos else Color("2c3438")


func _dizer(t: String) -> void:
	_msg.text = t
