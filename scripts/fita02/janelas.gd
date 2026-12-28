class_name Fita02Janelas
extends CanvasLayer
## Janelas que param o mundo: papel com as ferramentas do comunicador, campo de texto, escolha, telefone e aviso.
## Tudo devolve com await. Um Control próprio também serve: tenha `signal fechar(valor)` e chame main.janela(c).

signal _fim(valor: Variant)
signal mostrou(nome: String)      # o robô fotografa aqui

const UI := "res://assets/fita02/ui/"

var main: Node
var _fundo: ColorRect
var _atual: Control
var _pode_sair := true


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS


func ocupada() -> bool:
	return _atual != null


func fechar_tudo() -> void:
	if _atual != null:
		_fim.emit(null)


func abrir(c: Control, pode_sair := true, escuro := 0.86) -> Variant:
	while _atual != null:
		await _fim
		await get_tree().process_frame
	_fundo = ColorRect.new()
	_fundo.color = Color(0.008, 0.009, 0.009, escuro)
	_fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_fundo)
	_atual = c
	_pode_sair = pode_sair
	_fundo.add_child(c)
	if c.has_signal("fechar"):
		c.connect("fechar", func(v: Variant = null) -> void: _fim.emit(v))
	var pausado := get_tree().paused
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var v: Variant = null
	if main.robo and not c.get_meta("robo_espera", false):
		await get_tree().process_frame
		await get_tree().process_frame
		mostrou.emit(str(c.name))
		await get_tree().process_frame
	else:
		_fundo.modulate.a = 0.0
		_fundo.create_tween().tween_property(_fundo, "modulate:a", 1.0, 0.16)
		v = await _fim
	_fundo.queue_free()
	_fundo = null
	_atual = null
	get_tree().paused = pausado
	if not pausado:
		Input.mouse_mode = Game.capture_mode()
	return v


func _input(ev: InputEvent) -> void:
	if _atual == null:
		return
	if _pode_sair and Game.quer_sair(ev):
		get_viewport().set_input_as_handled()
		_fim.emit(null)
	elif _atual.has_method("tecla") and ev is InputEventKey and ev.pressed:
		if _atual.call("tecla", ev):
			get_viewport().set_input_as_handled()


# ================================================================= papel
func leitura(titulo: String, texto: String, imagens: Array, o: Dictionary) -> void:
	var c := _Leitura.new()
	c.name = "leitura"
	c.main = main
	c.titulo = titulo
	c.texto = texto
	c.imagens = imagens
	c.o = o
	main.tocar("caderno_vira", -14.0)
	await abrir(c)


static func manuscrito(t: String, tam := 34, cor := Color("23283a")) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", load("res://assets/fonts/Caveat.ttf"))
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_constant_override("line_spacing", -4)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func datilografado(t: String, tam := 25, cor := Color("26231e")) -> Label:
	var l := manuscrito(t, tam, cor)
	l.add_theme_font_override("font", load("res://assets/fonts/SpecialElite-Regular.ttf"))
	l.add_theme_constant_override("line_spacing", 4)
	return l


class _Leitura extends Control:
	signal fechar(v: Variant)
	var main: Node
	var titulo := ""
	var texto := ""
	var imagens := []
	var o := {}
	var _i := 0
	var _tex: TextureRect
	var _mat: ShaderMaterial
	var _area: Control
	var _zoom := 1.0
	var _pan := Vector2.ZERO
	var _giro := 0
	var _espelho := false
	var _arrasta := false
	var _cont: Label
	var _sc: ScrollContainer
	var _tool := false
	var _pe: Control

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if imagens.is_empty():
			_so_texto()
		else:
			_com_imagem()
		_dicas(Controle.ativo)
		get_tree().process_frame.connect(func() -> void: _dicas(Controle.ativo), CONNECT_ONE_SHOT)      # a altura do texto só existe depois de arrumado
		Controle.mudou.connect(_dicas)
		Controle.papel = self

	func _exit_tree() -> void:
		Controle.mudou.disconnect(_dicas)

	## No controle o analógico esquerdo move a folha (ou rola o texto) e o direito leva o cursor até as ferramentas.
	func _process(delta: float) -> void:
		var v := Controle.esquerdo()
		if v == Vector2.ZERO:
			return
		if _sc != null:
			_sc.scroll_vertical += int(v.y * 1100.0 * delta)
		elif _tex != null:
			_pan -= v * 950.0 * delta
			_ajeitar(false)

	## A roda rola o texto com o ponteiro em qualquer lugar da tela, não só em cima da folha.
	func _gui_input(ev: InputEvent) -> void:
		if _sc != null and ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_sc.scroll_vertical += int(_sc.size.y * (0.125 if ev.button_index == MOUSE_BUTTON_WHEEL_DOWN else -0.125))
			accept_event()

	func _dicas(no_controle: bool) -> void:
		var pares := []
		if _tex != null:
			pares = ["ANALÓGICO ESQ.", "mover", "RODA", "zoom"] if no_controle else ["RODA", "zoom", "ARRASTAR", "mover"]
			if no_controle and _tool:
				pares.append_array(["ANALÓGICO DIR.", "ferramentas"])
			if imagens.size() > 1:
				pares.append_array([Game.teclas_lado(), "trocar folha"])
		elif _rola():
			pares = ["ANALÓGICO ESQ." if no_controle else "RODA", "continuar lendo"]
		pares.append_array(["ESC" if no_controle else Game.tecla_de("interact", "E"), "guardar"])
		_rodape(pares)

	## O texto passa do pé da folha?
	func _rola() -> bool:
		return _sc != null and _sc.get_child(0).get_combined_minimum_size().y > _sc.size.y + 1.0

	func _papel(larg: float, alt: float) -> Control:
		var p := TextureRect.new()
		p.texture = load(UI + str(o.get("papel", "papel")) + ".png")
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p.stretch_mode = TextureRect.STRETCH_SCALE
		p.custom_minimum_size = Vector2(larg, alt)
		p.size = Vector2(larg, alt)
		return p

	func _corpo(larg: float) -> Label:
		var curto := remap(clampf(texto.length(), 90.0, 420.0), 90.0, 420.0, 1.0, 0.0)      # bilhete curto em letra maior: sobra papel
		if o.get("letra", "maquina") == "mao":
			return Fita02Janelas.manuscrito(texto, int(o.get("tam", 36 + 10 * curto)))
		return Fita02Janelas.datilografado(texto, int(o.get("tam", 26 + 8 * curto)))

	func _so_texto() -> void:
		var tela := get_viewport_rect().size
		var p := _papel(840, minf(tela.y - 90.0, 960))
		p.position = (tela - p.size) * 0.5
		p.rotation = -0.006
		add_child(p)
		var sc := ScrollContainer.new()
		sc.position = Vector2(92, 84)
		sc.size = p.size - Vector2(184, 170)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		p.add_child(sc)
		var cx := VBoxContainer.new()
		cx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cx.add_theme_constant_override("separation", 20)
		sc.add_child(cx)
		if titulo != "":
			var t := Fita02Janelas.datilografado(titulo, 34) if o.get("letra", "maquina") != "mao" else Fita02Janelas.manuscrito(titulo, 52)
			cx.add_child(t)
		var b := _corpo(640)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cx.add_child(b)
		_sc = sc

	func _rodape(pares: Array) -> void:
		if _pe != null:
			_pe.queue_free()
		var h := HorrorUI.key_hints(pares)
		_pe = h
		h.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		h.position += Vector2(60, -52)
		add_child(h)

	func _com_imagem() -> void:
		var tela := get_viewport_rect().size
		var tem_tool: bool = o.get("ferramentas", main.feito("comunicador"))
		var lado := 430.0 if tem_tool or texto != "" else 0.0
		_area = Control.new()
		_area.position = Vector2(50, 40)
		_area.size = Vector2(tela.x - lado - 130, tela.y - 130)
		_area.clip_contents = true
		add_child(_area)
		_tex = TextureRect.new()
		_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex.stretch_mode = TextureRect.STRETCH_SCALE
		_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/fita02/comunicador.gdshader")
		_tex.material = _mat
		_area.add_child(_tex)
		_area.gui_input.connect(_mouse)
		var col := VBoxContainer.new()
		col.position = Vector2(tela.x - lado - 40, 46)
		col.size = Vector2(lado, tela.y - 150)
		col.add_theme_constant_override("separation", 12)
		add_child(col)
		if titulo != "":
			var t := HorrorUI.title(titulo, 30)
			t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			col.add_child(t)
		_cont = HorrorUI.mono("", 16, HorrorUI.DIM)
		col.add_child(_cont)
		if texto != "":
			var b := Fita02Janelas.manuscrito(texto, 30, Color("e6dfcb"))
			b.custom_minimum_size.x = lado - 10
			col.add_child(b)
		if tem_tool:
			_ferramentas(col, lado)
		_tool = tem_tool
		_por(0)

	func _ferramentas(col: VBoxContainer, lado: float) -> void:
		var esp := Control.new()
		esp.size_flags_vertical = Control.SIZE_EXPAND_FILL
		col.add_child(esp)
		col.add_child(HorrorUI.mono("comunicador", 15, Color("ffb765")))
		var gr := GridContainer.new()
		gr.columns = 3
		gr.add_theme_constant_override("h_separation", 8)
		gr.add_theme_constant_override("v_separation", 8)
		col.add_child(gr)
		var bt := func(t: String, f: Callable) -> void:
			var b := Button.new()
			b.text = t
			b.custom_minimum_size = Vector2((lado - 30) / 3.0, 40)
			HorrorUI.outline_button(b, "plain", 15)
			b.focus_mode = Control.FOCUS_NONE
			b.pressed.connect(f)
			gr.add_child(b)
		bt.call("girar", func() -> void:
			_giro = (_giro + 1) % 4
			_ajeitar(true))
		bt.call("espelhar", func() -> void:
			_espelho = not _espelho
			_ajeitar(false))
		bt.call("negativo", func() -> void: _mat.set_shader_parameter("inverter", _mat.get_shader_parameter("inverter") != true))      # nunca mexido = null
		for k: Array in [["cor: tudo", 0], ["só vermelho", 1], ["só verde", 2], ["só azul", 3], ["só amarelo", 4]]:
			bt.call(k[0], func() -> void: _mat.set_shader_parameter("canal", k[1]))
		bt.call("limpar", func() -> void:
			for x: Array in [["canal", 0], ["inverter", false], ["contraste", 0.0], ["luz", 0.5]]:
				_mat.set_shader_parameter(x[0], x[1])
			_giro = 0
			_espelho = false
			_ajeitar(true))
		for k: Array in [["contraste", 0.0], ["luz", 0.5]]:
			var ln := HBoxContainer.new()
			var l := HorrorUI.mono(k[0], 15, HorrorUI.DIM)
			l.custom_minimum_size.x = 100
			ln.add_child(l)
			var s := HSlider.new()
			s.min_value = 0.0
			s.max_value = 1.0
			s.step = 0.005
			s.value = k[1]
			s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			s.focus_mode = Control.FOCUS_NONE
			s.value_changed.connect(func(v: float) -> void: _mat.set_shader_parameter(k[0], v))
			ln.add_child(s)
			col.add_child(ln)

	func _por(i: int) -> void:
		_i = wrapi(i, 0, imagens.size())
		var im: Variant = imagens[_i]
		_tex.texture = im if im is Texture2D else load(str(im))
		_cont.text = "folha %d de %d" % [_i + 1, imagens.size()] if imagens.size() > 1 else ""
		var leg: Array = o.get("legendas", [])
		if _i < leg.size():
			_cont.text += "   " + str(leg[_i])
		_ajeitar(true)

	func _ajeitar(encaixar: bool) -> void:
		var t := Vector2(_tex.texture.get_size())
		var q := Vector2(t.y, t.x) if _giro % 2 == 1 else t
		var f := minf(_area.size.x / q.x, _area.size.y / q.y)
		if encaixar:
			_zoom = 1.0
			_pan = Vector2.ZERO
		_tex.size = t * f * _zoom
		var sobra := ((q * f * _zoom - _area.size) * 0.5).max(Vector2.ZERO) + Vector2(220, 160)      # a folha nunca some da mesa
		_pan = _pan.clamp(-sobra, sobra)
		_tex.pivot_offset = _tex.size * 0.5
		_tex.rotation = _giro * PI * 0.5
		_tex.scale = Vector2(-1.0 if _espelho else 1.0, 1.0)
		_tex.position = _area.size * 0.5 - _tex.size * 0.5 + _pan

	func _mouse(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			if ev.button_index == MOUSE_BUTTON_LEFT:
				_arrasta = ev.pressed
			elif ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				var z0 := _zoom
				_zoom = clampf(_zoom * (1.16 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.16), 1.0, 9.0)
				var c: Vector2 = ev.position - _area.size * 0.5
				_pan = c - (c - _pan) * _zoom / z0
				if _zoom <= 1.001:
					_pan = Vector2.ZERO
				_ajeitar(false)
		elif ev is InputEventMouseMotion and _arrasta:
			_pan += ev.relative
			_ajeitar(false)

	func tecla(ev: InputEventKey) -> bool:
		if ev.is_action_pressed("interact"):
			fechar.emit(null)
			return true
		if imagens.size() > 1 and ev.is_action_pressed("move_left"):
			_por(_i - 1)
			return true
		if imagens.size() > 1 and ev.is_action_pressed("move_right"):
			_por(_i + 1)
			return true
		return false


# ================================================================= digitar
## o: {max, numeros: bool, exemplo}. Devolve o texto em MAIÚSCULAS sem espaço nas pontas ("" = desistiu).
func digitar(titulo: String, dica: String, o: Dictionary) -> String:
	var c := _Digitar.new()
	c.name = "digitar"
	c.titulo = titulo
	c.dica = dica
	c.o = o
	var v: Variant = await abrir(c)
	return str(v) if v != null else ""


class _Digitar extends Control:
	signal fechar(v: Variant)
	var titulo := ""
	var dica := ""
	var o := {}
	var _le: LineEdit

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var cx := CenterContainer.new()
		cx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(cx)
		var p := UiKit.panel({"bg": Color(0.03, 0.04, 0.032, 0.96), "border": Color("8fb08a"), "pad_x": 46, "pad_y": 34})
		cx.add_child(p)
		var v := VBoxContainer.new()
		v.custom_minimum_size.x = 720
		v.add_theme_constant_override("separation", 16)
		p.add_child(v)
		var t := HorrorUI.mono(titulo, 24, Color("cfe8c4"))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(t)
		if dica != "":
			var d := HorrorUI.mono(dica, 17, Color("8fb08a"))
			d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(d)
		_le = LineEdit.new()
		_le.max_length = int(o.get("max", 32))
		_le.placeholder_text = str(o.get("exemplo", ""))
		_le.alignment = HORIZONTAL_ALIGNMENT_CENTER
		_le.add_theme_font_override("font", HorrorUI.font_osd())
		_le.add_theme_font_size_override("font_size", 42)
		_le.add_theme_color_override("font_color", Color("d9ffc9"))
		_le.add_theme_stylebox_override("normal", UiKit.box(Color(0.05, 0.10, 0.06, 1), Color("8fb08a"), 1, 18, 12))
		_le.add_theme_stylebox_override("focus", UiKit.box(Color(0.06, 0.13, 0.07, 1), Color("d9ffc9"), 2, 18, 12))
		_le.text_changed.connect(_mudou)
		_le.text_submitted.connect(func(x: String) -> void: fechar.emit(x.strip_edges().to_upper()))
		v.add_child(_le)
		var pe := HorrorUI.key_hints(["ENTER", "enviar", "ESC", "desistir"])
		v.add_child(pe)
		pe.modulate.a = 0.0 if Controle.ativo else 1.0      # no controle, o teclado na tela já diz o que cada botão faz
		_le.grab_focus.call_deferred()

	func _mudou(t: String) -> void:
		var n := ""
		for ch in t.to_upper():
			if not o.get("numeros", false) or ch in "0123456789 ":
				n += ch
		if n != t:
			var c := _le.caret_column
			_le.text = n
			_le.caret_column = mini(c, n.length())


# ================================================================= escolha
## Devolve o índice; -1 = desistiu. o: {pode_sair: true, texto: ""}
func escolher(titulo: String, opcoes: Array, o: Dictionary) -> int:
	var c := _Escolha.new()
	c.name = "escolha"
	c.titulo = titulo
	c.opcoes = opcoes
	c.texto = str(o.get("texto", ""))
	var v: Variant = await abrir(c, bool(o.get("pode_sair", true)), float(o.get("escuro", 0.72)))
	return int(v) if v != null else -1


class _Escolha extends Control:
	signal fechar(v: Variant)
	var titulo := ""
	var texto := ""
	var opcoes := []

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 180
		v.offset_right = -180
		v.offset_bottom = -110
		v.alignment = BoxContainer.ALIGNMENT_END
		v.add_theme_constant_override("separation", 10)
		add_child(v)
		var t := HorrorUI.italic(titulo, 46)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(t)
		if texto != "":
			var d := HorrorUI.mono(texto, 21)
			d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(d)
		var sp := Control.new()
		sp.custom_minimum_size.y = 14
		v.add_child(sp)
		for i in opcoes.size():
			var b := UiKit.button(str(opcoes[i]), "menu", 32)
			b.custom_minimum_size = Vector2(760, 50)
			b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			b.pressed.connect(func() -> void: fechar.emit(i))
			v.add_child(b)
			if i == 0:
				b.grab_focus.call_deferred()

	func tecla(ev: InputEventKey) -> bool:
		var n := ev.physical_keycode - KEY_1
		if n >= 0 and n < opcoes.size():
			fechar.emit(n)
			return true
		return false


# ================================================================= telefone
func ligacao(linhas: Array, som: String) -> void:
	var c := _Ligacao.new()
	c.name = "ligacao"
	c.main = main
	c.linhas = linhas
	c.som = som
	await abrir(c, false, 0.55)


class _Ligacao extends Control:
	signal fechar(v: Variant)
	var main: Node
	var linhas := []
	var som := "voz"
	var _i := -1
	var _t := 0.0
	var _quem: Label
	var _txt: Label
	var _onda := 0.0
	var _voz: AudioStreamPlayer

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 180
		v.offset_right = -180
		v.offset_bottom = -120
		v.alignment = BoxContainer.ALIGNMENT_END
		v.add_theme_constant_override("separation", 6)
		add_child(v)
		_quem = HorrorUI.mono("", 18, Color("ffb765"))
		v.add_child(_quem)
		_txt = HorrorUI.italic("", 44)
		_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_txt.custom_minimum_size.y = 170
		v.add_child(_txt)
		v.add_child(HorrorUI.key_hints([Game.key_label("interact", "E"), "continuar"]))
		_prox()

	func _prox() -> void:
		_i += 1
		if _voz != null and is_instance_valid(_voz):
			_voz.stop()
		if _i >= linhas.size():
			fechar.emit(null)
			return
		var l: Array = linhas[_i]
		_quem.text = str(l[0]) if str(l[0]) != "" else "oribela"
		_quem.add_theme_color_override("font_color", HorrorUI.DIM if str(l[0]) == "" else Color("ffb765"))
		_txt.text = str(l[1])
		_txt.visible_characters = 0
		_t = 0.0
		if str(l[0]) != "" and som != "":
			var n := {"voz": 8, "atendente": 4, "aurora": 4, "magrelo": 5}.get(som, 1) as int
			_voz = main.tocar("%s_%d" % [som, 1 + (_i + _txt.text.length()) % n], -7.0)

	func _process(d: float) -> void:
		_t += d
		_txt.visible_characters = int(_t * 46.0)
		_onda = lerpf(_onda, 1.0 if _quem.text != "oribela" and _txt.visible_characters < _txt.text.length() else 0.06, d * 7.0)
		queue_redraw()

	func _draw() -> void:
		var tela := get_viewport_rect().size
		var y := tela.y * 0.40
		var ant := Vector2(180, y)
		for i in 150:
			var x := 180.0 + (tela.x - 360.0) * i / 149.0
			var env := sin(PI * i / 149.0)
			var a := sin(i * 0.33 + _t * 21.0) * 0.6 + sin(i * 0.91 - _t * 33.0) * 0.4
			var p := Vector2(x, y + a * env * 74.0 * _onda)
			draw_line(ant, p, Color(1.0, 0.72, 0.4, 0.55), 2.0, true)
			ant = p

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_avancar()

	func _avancar() -> void:
		if _txt.visible_characters < _txt.text.length():
			_t = 999.0
		else:
			_prox()

	func tecla(ev: InputEventKey) -> bool:
		if ev.is_echo():
			return false
		if ev.is_action_pressed("interact") or ev.is_action_pressed("acionar") or ev.is_action_pressed("ui_accept") or Game.quer_sair(ev):
			_avancar()
			return true
		return false


# ================================================================= aviso de conteúdo
func aviso() -> bool:
	var c := _Aviso.new()
	c.name = "aviso"
	var v: Variant = await abrir(c, false, 1.0)
	if v is bool and not v:
		main.sair()
		return false
	return true


class _Aviso extends Control:
	signal fechar(v: Variant)

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 220
		v.offset_right = -560
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 22)
		add_child(v)
		v.add_child(HorrorUI.title("Antes da fita", 50))
		for t: String in [
			"Esta fita fala de culpa, de luto e de vontade de desistir. Tem perseguição, lugares fechados, escuro e luz de flash.",
			"Se você não estiver bem, deixe para outro dia e converse com alguém. No Brasil, o CVV atende de graça, a qualquer hora, pelo telefone 188 e em cvv.org.br.",
		]:
			var l := HorrorUI.text(t, 32)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(l)
		var sp := Control.new()
		sp.custom_minimum_size.y = 12
		v.add_child(sp)
		for op: Array in [["Assistir à fita", true], ["Voltar", false]]:
			var b := UiKit.button(op[0], "menu", 36)
			b.custom_minimum_size = Vector2(520, 54)
			b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			b.pressed.connect(func() -> void: fechar.emit(op[1]))
			v.add_child(b)
			if op[1]:
				b.grab_focus.call_deferred()
