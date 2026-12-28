class_name Fita01Menu
extends Fita02Caderno
## O menu da própria câmera, no lugar do caderno da Oribela: o que ele carrega, o que anotou, a fita do quintal e o mapa.
## Letra de câmera sobre a imagem escurecida, uma linha acesa por vez.

const MENU := [["mochila", "ITENS"], ["diario", "NOTAS"], ["quintal", "FITA"], ["mapa", "MAPA"]]
const CLARO := Color("f2efe4")
const AREA := Rect2(470, 40, 1130, 800)

var _abas := {}


static func osd(t: String, tam: int, cor := CLARO) -> Label:
	var l := HorrorUI.mono(t, tam, cor)
	l.add_theme_font_override("font", HorrorUI.font_osd())
	return l


func _ready() -> void:
	layer = 98
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_raiz = ColorRect.new()
	(_raiz as ColorRect).color = Color(0.010, 0.013, 0.022, 0.90)
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_raiz)
	var mesa := Control.new()                          # 1600 x 880 no meio da tela
	mesa.set_anchors_preset(Control.PRESET_CENTER)
	mesa.offset_left = -800
	mesa.offset_right = 800
	mesa.offset_top = -440
	mesa.offset_bottom = 440
	_raiz.add_child(mesa)
	var t := osd("MENU", 46)
	mesa.add_child(t)
	var risco := ColorRect.new()
	risco.color = Color(CLARO, 0.35)
	risco.position = Vector2(420, 40)
	risco.size = Vector2(2, 800)
	mesa.add_child(risco)
	for i in MENU.size():
		var b := Button.new()
		b.text = MENU[i][1]
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.position = Vector2(0, 110 + i * 66)
		b.size = Vector2(380, 56)
		b.add_theme_font_override("font", HorrorUI.font_osd())
		b.add_theme_font_size_override("font_size", 34)
		b.pressed.connect(mostrar.bind(MENU[i][0]))
		mesa.add_child(b)
		_abas[MENU[i][0]] = b
	_cont = Control.new()
	_cont.position = AREA.position
	_cont.size = AREA.size
	_cont.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mesa.add_child(_cont)
	_livro = TextureRect.new()                          # o caderno não existe aqui; o nó fica porque a base o conhece
	_livro.visible = false
	add_child(_livro)
	_dicas = HBoxContainer.new()
	_dicas.position = Vector2(0, 848)
	mesa.add_child(_dicas)


func _por_dicas() -> void:
	for n in _dicas.get_children():
		n.queue_free()
	_dicas.add_child(HorrorUI.key_hints([Game.tecla_de("inventory", "TAB"), "fechar", Game.teclas_lado(), "trocar"]))


func abrir(qual: String) -> void:
	if visible or not main.feito("camera") or main.andar.dirigindo:
		return
	visible = true
	_por_dicas()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	main.tocar("ui_clunk", -12.0)
	mostrar(qual)


func fechar() -> void:
	if not visible:
		return
	visible = false
	_limpar()
	get_tree().paused = false
	Input.mouse_mode = Game.capture_mode()
	main.tocar("ui_clunk", -14.0, 0.85)


func _input(ev: InputEvent) -> void:
	if not visible or not (ev is InputEventKey) or not ev.pressed or ev.is_echo():
		return
	var q := MENU.map(func(a: Array) -> String: return a[0])
	var i := q.find(aba)
	if Game.quer_sair(ev) or ev.is_action_pressed("inventory"):
		fechar()
	elif ev.is_action_pressed("journal"):
		fechar() if aba == "diario" else mostrar("diario")
	elif ev.is_action_pressed("map"):
		fechar() if aba == "mapa" else mostrar("mapa")
	elif ev.is_action_pressed("move_left") or ev.is_action_pressed("move_forward"):
		mostrar(q[(i + 3) % 4])
	elif ev.is_action_pressed("move_right") or ev.is_action_pressed("move_back"):
		mostrar(q[(i + 1) % 4])
	else:
		return
	get_viewport().set_input_as_handled()


func mostrar(qual: String) -> void:
	if qual != aba:
		main.tocar("ui_tick", -14.0)
	aba = qual
	for k: String in _abas:
		var b: Button = _abas[k]
		var on := k == aba
		b.flat = not on                                     # botão flat não desenha o fundo
		var sb := StyleBoxFlat.new()
		sb.bg_color = CLARO if on else Color(0, 0, 0, 0)
		sb.content_margin_left = 16
		for e: String in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(e, sb)
		b.add_theme_color_override("font_color", Color("14161c") if on else Color(CLARO, 0.75))
		b.add_theme_color_override("font_hover_color", Color("14161c") if on else CLARO)
	_limpar()
	match aba:
		"mochila": _itens()
		"diario": _notas()
		"quintal": _quintal()
		"mapa": _mapa()


func _l(t: String, em: Vector2, larg: float, tam: int, cor := CLARO, fonte_osd := false) -> Label:
	var l := osd(t, tam, cor) if fonte_osd else HorrorUI.text(t, tam)
	if not fonte_osd:
		l.add_theme_color_override("font_color", cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = em
	l.size = Vector2(larg, 10)
	_cont.add_child(l)
	return l


func _itens() -> void:
	var itens: Array = (main.save.d["itens"] as Array).filter(func(k: String) -> bool: return not Fita02Dados.item(k).is_empty())
	if itens.is_empty():
		_l("Nada nos bolsos.", Vector2.ZERO, 800, 34)
		return
	if not item in itens:
		item = itens[-1]
	var v := _rolagem(Rect2(0, 0, 440, 760))
	for k: String in itens:
		var b := Button.new()
		b.text = str(Fita02Dados.item(k).get("nome", k)).to_upper()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 50
		b.add_theme_font_override("font", HorrorUI.font_osd())
		b.add_theme_font_size_override("font_size", 28)
		b.add_theme_color_override("font_color", CLARO if k == item else Color(CLARO, 0.55))
		b.pressed.connect(func() -> void:
			item = k
			mostrar("mochila"))
		v.add_child(b)
	var it := Fita02Dados.item(item)
	var cx := SubViewportContainer.new()
	cx.stretch = true
	cx.position = Vector2(480, 0)
	cx.size = Vector2(640, 440)
	_cont.add_child(cx)
	var sv := SubViewport.new()
	sv.own_world_3d = true
	sv.transparent_bg = true
	sv.msaa_3d = Viewport.MSAA_4X
	cx.add_child(sv)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color("dfe4ea")
	we.environment.ambient_light_energy = 0.55
	sv.add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42, 34, 0)
	sol.light_energy = 1.6
	sv.add_child(sol)
	_gira = Node3D.new()
	sv.add_child(_gira)
	var o := Fita02Itens.visual(item)
	_gira.add_child(o)
	var bx := Fita02Andar.caixa_de(o)
	o.position = -bx.get_center()
	var cam := Camera3D.new()
	cam.fov = 30.0
	cam.near = 0.01
	var raio := maxf(bx.size.length() * 0.5, 0.02)
	cam.position = Vector3(0, raio * 0.9, raio / tan(deg_to_rad(15.0)) * 1.06)
	sv.add_child(cam)
	cam.look_at(Vector3.ZERO)
	_l(str(it.get("texto", "")), Vector2(480, 470), 640, 33)


func _notas() -> void:
	var s: Dictionary = main.save.d
	var y := 0.0
	if str(s["objetivo"]) != "":
		_l("AGORA", Vector2(0, 0), 1100, 25, Color(CLARO, 0.6), true)
		_l(str(s["objetivo"]), Vector2(0, 32), 1100, 36)
		y = 120.0
	var v := _rolagem(Rect2(0, y, 1110, 780 - y))
	v.add_theme_constant_override("separation", 20)
	if (s["notas"] as Array).is_empty():
		_l("Nenhuma nota.", Vector2(0, y), 800, 30, Color(CLARO, 0.6))
	for n: Array in s["notas"]:
		var l := HorrorUI.text(str(n[1]), 32)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(l)


## A fita do quintal: quinze imagens; as que ele gravou por cima viraram chuvisco.
func _quintal() -> void:
	var vivas: Array = main.cenas_vivas()
	var min_ := 0
	for i: int in vivas:
		min_ += int(main.QUINTAL[i][1])
	_l("QUINTAL. 135 min. Não gravar por cima.", Vector2.ZERO, 760, 33)
	var r := _l("RESTAM %d MIN" % min_, Vector2(790, 4), 330, 27, Color(CLARO, 0.75), true)
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i in main.QUINTAL.size():
		var em := Vector2((i % 5) * 224, 66 + (i / 5) * 238)
		var q := TextureRect.new()
		q.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		q.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		q.position = em
		q.size = Vector2(212, 159)
		_cont.add_child(q)
		if main._apagada(i):
			var cr := ColorRect.new()
			var mt := ShaderMaterial.new()
			mt.shader = load("res://shaders/fita01/chuvisco.gdshader")
			mt.set_shader_parameter("forca", 1.0)
			cr.material = mt
			cr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			q.add_child(cr)
		elif ResourceLoader.exists(main.arte_do_quintal(i)):
			q.texture = load(main.arte_do_quintal(i))
		var n := _l("gravado por cima" if main._apagada(i) else str(main.QUINTAL[i][0]), em + Vector2(0, 163), 212, 22, Color(CLARO, 0.45 if main._apagada(i) else 0.9))
		n.add_theme_constant_override("line_spacing", -4)


func _mapa() -> void:
	_l(str(main.ANDARES01[main.andar.bloco][2]).to_upper(), Vector2.ZERO, 1100, 32, CLARO, true)
	var m := _Planta.new()
	m.main = main
	m.position = Vector2(0, 70)
	m.size = Vector2(1120, 690)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cont.add_child(m)


class _Planta extends Control:
	var main: Node

	func _draw() -> void:
		var d := Fita02Dados.salas()
		var f := HorrorUI.font_osd()
		var vistas: Array = main.save.d["salas"]
		var salas := {}
		var r := Rect2()
		for s: Dictionary in d["salas"]:
			if s["bloco"] == main.andar.bloco:
				var p := Vector2(float(s["col"]), float(s["lin"]))
				r = Rect2(p, Vector2.ZERO) if salas.is_empty() else r.expand(p)
				salas[s["id"]] = s
		var cel := Vector2(size.x / (r.size.x + 1.0), minf(180.0, size.y / (r.size.y + 1.0)))
		var pos := func(id: String) -> Vector2: return (Vector2(float(salas[id]["col"]), float(salas[id]["lin"])) - r.position + Vector2(0.5, 0.5)) * cel
		var cx := Vector2(cel.x - 40.0, minf(84.0, cel.y - 50.0))
		var viz := {}
		for c: Dictionary in d["caminhos"]:
			if salas.has(c["de"]) and salas.has(c["para"]) and (c["de"] in vistas or c["para"] in vistas):
				var os_dois: bool = c["de"] in vistas and c["para"] in vistas
				var a: Vector2 = pos.call(c["de"])
				var b: Vector2 = pos.call(c["para"])
				if os_dois:
					draw_line(a, b, Color(CLARO, 0.8), 2.0, true)
				else:
					draw_dashed_line(a, b, Color(CLARO, 0.35), 2.0, 9.0)
				viz[c["de"]] = true
				viz[c["para"]] = true
		for id: String in salas:
			if id in vistas:
				viz[id] = true
		for id: String in viz:
			var visto: bool = id in vistas
			var q := Rect2((pos.call(id) as Vector2) - cx * 0.5, cx)
			var aqui: bool = id == main.sala
			draw_rect(q, CLARO if aqui else Color("10131b"))
			draw_rect(q, Color(CLARO, 0.9 if visto else 0.35), false, 2.0)
			var t := str(salas[id]["nome"]).to_upper() if visto else "?"
			var ht := f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, cx.x - 12, 21, 2).y
			draw_multiline_string(f, q.position + Vector2(6, (cx.y - ht) * 0.5 + f.get_ascent(21)), t, HORIZONTAL_ALIGNMENT_CENTER, cx.x - 12, 21, 2, Color("14161c") if aqui else Color(CLARO, 0.95 if visto else 0.4))
