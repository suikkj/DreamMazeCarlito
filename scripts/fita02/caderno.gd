class_name Fita02Caderno
extends CanvasLayer
## O caderno da Oribela: mochila, álbum, diário e mapa. Um caderno aberto na mesa, escrito à mão.

const ABAS := [["mochila", "Mochila"], ["album", "Álbum"], ["diario", "Diário"], ["mapa", "Mapa"]]
const PAG := Vector2(1720, 1010)
const ESQ := Rect2(96, 74, 720, 856)
const DIR := Rect2(906, 74, 720, 856)
const TINTA := Color("262b45")
const LAPIS := Color(0.24, 0.23, 0.25, 0.72)
const VERMELHO := Color("a3201c")

var main: Node
var aba := "mochila"
var item := ""
var pagina := ""
var andar_mapa := ""
var _raiz: Control
var _livro: TextureRect
var _cont: Control
var _botoes := {}
var _dicas: Control
var _gira: Node3D
var _t := 0.0


func _ready() -> void:
	layer = 98
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_raiz = ColorRect.new()
	(_raiz as ColorRect).color = Color(0.01, 0.01, 0.012, 0.88)
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_raiz)
	_livro = TextureRect.new()
	_livro.texture = load("res://assets/fita02/ui/caderno.png")
	_livro.set_anchors_preset(Control.PRESET_CENTER)      # margens a partir do meio da tela: position só valeria com o pai já arrumado
	_livro.offset_left = -PAG.x * 0.5
	_livro.offset_right = PAG.x * 0.5
	_livro.offset_top = -PAG.y * 0.5 + 14.0
	_livro.offset_bottom = PAG.y * 0.5 + 14.0
	_raiz.add_child(_livro)
	for i in ABAS.size():
		var b := Button.new()
		b.text = ABAS[i][1]
		b.focus_mode = Control.FOCUS_NONE
		b.position = Vector2(120 + i * 212, -34)
		b.size = Vector2(196, 58)
		b.add_theme_font_override("font", load("res://assets/fonts/Caveat.ttf"))
		b.add_theme_font_size_override("font_size", 34)
		b.pressed.connect(mostrar.bind(ABAS[i][0]))
		_livro.add_child(b)
		_livro.move_child(b, 0)
		b.show_behind_parent = true
		_botoes[ABAS[i][0]] = b
	_cont = Control.new()
	_cont.size = PAG
	_cont.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_livro.add_child(_cont)
	_por_dicas()


## As teclas podem ter mudado nas Opções desde a última vez.
func _por_dicas() -> void:
	if _dicas != null:
		_dicas.queue_free()
	_dicas = HorrorUI.key_hints([Game.tecla_de("inventory", "TAB"), "fechar", Game.teclas_lado(), "trocar de aba"])
	_dicas.position = Vector2(1330, -28)                  # na altura das abas, do lado direito da capa
	_livro.add_child(_dicas)


func abrir(qual: String) -> void:
	if visible:
		return
	var pode := main.feito("comunicador") as bool
	if not pode and qual != "album" and qual != "mochila" or not main.feito("camera"):
		return
	visible = true
	_por_dicas()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	main.tocar("caderno_abre", -10.0)
	andar_mapa = main.andar.bloco
	mostrar(qual)


func fechar() -> void:
	if not visible:
		return
	visible = false
	_limpar()
	get_tree().paused = false
	Input.mouse_mode = Game.capture_mode()
	main.tocar("caderno_fecha", -12.0)


func _input(ev: InputEvent) -> void:
	if not visible or not (ev is InputEventKey) or not ev.pressed or ev.is_echo():
		return
	var q := ABAS.map(func(a: Array) -> String: return a[0])
	var i := q.find(aba)
	if Game.quer_sair(ev) or ev.is_action_pressed("inventory"):
		fechar()
	elif ev.is_action_pressed("journal"):
		fechar() if aba == "diario" else mostrar("diario")
	elif ev.is_action_pressed("map"):
		fechar() if aba == "mapa" else mostrar("mapa")
	elif ev.is_action_pressed("move_left"):
		mostrar(q[(i + 3) % 4])
	elif ev.is_action_pressed("move_right"):
		mostrar(q[(i + 1) % 4])
	else:
		return
	get_viewport().set_input_as_handled()


func _limpar() -> void:
	_gira = null
	for n in _cont.get_children():
		n.queue_free()


func mostrar(qual: String) -> void:
	if qual != aba:
		main.tocar("caderno_vira", -14.0)
	aba = qual
	for k: String in _botoes:
		var b: Button = _botoes[k]
		var on := k == aba
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("d9cfb4") if on else Color("8d8467")
		sb.set_corner_radius_all(6)
		sb.content_margin_bottom = 14
		for e: String in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(e, sb)
		b.add_theme_color_override("font_color", TINTA if on else Color("2c2a20"))
		b.add_theme_color_override("font_hover_color", VERMELHO)
		b.position.y = -40.0 if on else -28.0
	_limpar()
	call("_aba_" + aba)


func _txt(t: String, r: Rect2, tam := 34, cor := TINTA, centro := false) -> Label:
	var l := Fita02Janelas.manuscrito(t, tam, cor)
	l.position = r.position
	l.size = r.size
	if centro:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cont.add_child(l)
	return l


func _rolagem(r: Rect2) -> VBoxContainer:
	var s := ScrollContainer.new()
	s.position = r.position
	s.size = r.size
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_cont.add_child(s)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	s.add_child(v)
	return v


## Lista comprida: a janela da rolagem fecha numa linha inteira, para a última não sair cortada ao meio.
func _so_inteiras(v: VBoxContainer) -> void:
	var s := v.get_parent() as ScrollContainer
	var n := v.get_child_count()
	if n == 0:
		return
	var h := (v.get_child(0) as Control).get_combined_minimum_size().y + 4.0
	if n * h - 4.0 <= s.size.y:
		return
	s.size.y = floorf((s.size.y + 4.0) / h) * h - 4.0
	for b: Button in v.get_children():                        # clicar remonta a aba: a lista volta mostrando a linha escolhida, não o topo
		if b.text.begins_with("★"):
			for i in 2:                                          # o contêiner mede a lista num quadro e a barra no seguinte
				await get_tree().process_frame
			if is_instance_valid(b):
				s.scroll_vertical = maxi(0, ceili(b.position.y + b.size.y - s.size.y))
			return


func _linha(pai: Control, t: String, ativa: bool, f: Callable, tam := 34) -> Button:
	var b := Button.new()
	b.text = ("★ " if ativa else "") + t
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.custom_minimum_size.y = tam + 12
	b.add_theme_font_override("font", load("res://assets/fonts/Caveat.ttf"))
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_color_override("font_color", VERMELHO if ativa else TINTA)
	b.add_theme_color_override("font_hover_color", VERMELHO)
	b.pressed.connect(f)
	pai.add_child(b)
	return b


# ---------------------------------------------------------------- mochila
func _aba_mochila() -> void:
	var itens: Array = (main.save.d["itens"] as Array).filter(func(k: String) -> bool: return not Fita02Dados.item(k).is_empty())      # a própria mochila e a melodia não têm ficha
	_txt("O que eu tô carregando", Rect2(ESQ.position, Vector2(ESQ.size.x, 60)), 48)
	if itens.is_empty():
		_txt("Nada. Nem lanche.", Rect2(ESQ.position + Vector2(0, 90), Vector2(ESQ.size.x, 50)), 36, LAPIS)
		return
	if not item in itens:
		item = itens[-1]
	var v := _rolagem(Rect2(ESQ.position + Vector2(0, 80), ESQ.size - Vector2(0, 90)))
	for k: String in itens:
		_linha(v, str(Fita02Dados.item(k).get("nome", k)), k == item, func() -> void:
			item = k
			mostrar("mochila"))
	_so_inteiras(v)
	var it := Fita02Dados.item(item)
	var fundo := Panel.new()                              # um pedaço de papel pardo atrás: papel claro sumia na página clara
	var pardo := StyleBoxFlat.new()
	pardo.bg_color = Color("9c855f")
	pardo.shadow_color = Color(0.16, 0.10, 0.04, 0.45)
	pardo.shadow_size = 9
	pardo.shadow_offset = Vector2(3, 5)
	fundo.add_theme_stylebox_override("panel", pardo)
	fundo.position = DIR.position + Vector2(96, 14)
	fundo.size = Vector2(528, 456)
	fundo.pivot_offset = fundo.size * 0.5
	fundo.rotation = 0.012
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cont.add_child(fundo)
	for lado in 2:
		var fita := ColorRect.new()
		fita.color = Color(0.93, 0.90, 0.78, 0.62)
		fita.size = Vector2(128, 34)
		fita.pivot_offset = fita.size * 0.5
		fita.position = DIR.position + Vector2(96 + lado * 528 - 64, 4)
		fita.rotation = -0.70 if lado == 0 else 0.74
		fita.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cont.add_child(fita)
	var cx := SubViewportContainer.new()
	cx.stretch = true
	cx.position = DIR.position + Vector2(60, 10)
	cx.size = Vector2(600, 480)
	_cont.add_child(cx)
	var sv := SubViewport.new()
	sv.own_world_3d = true
	sv.transparent_bg = true
	sv.msaa_3d = Viewport.MSAA_4X
	cx.add_child(sv)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.background_mode = Environment.BG_CLEAR_COLOR
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color("efe6d2")
	we.environment.ambient_light_energy = 0.7
	sv.add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42, 34, 0)
	sol.light_energy = 1.5
	sv.add_child(sol)
	_gira = Node3D.new()
	sv.add_child(_gira)
	var o := Fita02Itens.visual(item)
	var de_pe := Node3D.new()
	_gira.add_child(de_pe)
	de_pe.add_child(o)
	var b := Fita02Andar.caixa_de(o)
	o.position = -b.get_center()
	# coisa chata (papel, cartão, tira de bilhetes): vira a face para a lente e balança; girando inteira ela sumia de lado
	var m := [b.size.x, b.size.y, b.size.z]
	var fino: int = m.find(m.min())
	var chato: bool = float(m[fino]) < 0.22 * minf(m[(fino + 1) % 3], m[(fino + 2) % 3])
	if chato:
		de_pe.rotation = [Vector3(0, PI * 0.5, 0), Vector3(deg_to_rad(62.0), 0, 0), Vector3.ZERO][fino]
	_gira.set_meta("chato", chato)
	var cam := Camera3D.new()
	cam.fov = 30.0
	cam.near = 0.01
	var raio := maxf(b.size.length() * 0.5, 0.02)
	cam.position = Vector3(0, raio * 0.9, raio / tan(deg_to_rad(15.0)) * 1.06)
	sv.add_child(cam)
	cam.look_at(Vector3.ZERO)
	_txt(str(it.get("nome", item)), Rect2(DIR.position + Vector2(0, 500), Vector2(DIR.size.x, 60)), 46, TINTA, true)
	_txt(str(it.get("texto", "")), Rect2(DIR.position + Vector2(30, 566), Vector2(DIR.size.x - 60, 280)), 35, TINTA, true)


func _process(d: float) -> void:
	if not visible:
		return
	_t += d
	if _gira != null and is_instance_valid(_gira):
		_gira.rotation = Vector3(0.36 + sin(_t * 0.5) * 0.10, sin(_t * 0.8) * 0.50, 0) if _gira.get_meta("chato", false) else Vector3(sin(_t * 0.5) * 0.18, _t * 0.7, 0)


# ---------------------------------------------------------------- álbum
func _aba_album() -> void:
	var n := 0
	for id: String in main.FOTOS:
		var r: Rect2 = ESQ if n < 5 else DIR
		var k := n % 5
		var c := k % 2
		var l := k / 2
		var p := r.position + Vector2(18 + c * 356, 4 + l * 286)
		if k == 4:
			p.x = r.position.x + 196
		_moldura(id, p, n)
		n += 1
	_txt("as que eu não consegui tirar", Rect2(Vector2(ESQ.position.x + 8, 690), Vector2(176, 190)), 34, LAPIS).rotation = -0.05


func _moldura(id: String, p: Vector2, n: int) -> void:
	var fr := ColorRect.new()
	fr.color = Color("f1ecdf")
	fr.position = p
	fr.size = Vector2(326, 268)
	fr.pivot_offset = fr.size * 0.5
	fr.rotation = [-0.025, 0.018, 0.012, -0.02, 0.008][n % 5]
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cont.add_child(fr)
	var dentro := Rect2(12, 12, 302, 208)
	var arq := str(main.save.d["album"].get(id, ""))
	if main.save.d["album"].has(id):
		var t := TextureRect.new()
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.position = dentro.position
		t.size = dentro.size
		var tx := foto_do_album(arq)
		if tx != null:
			t.texture = tx
		fr.add_child(t)
	else:
		var v := ColorRect.new()
		v.color = Color("25232a")
		v.position = dentro.position
		v.size = dentro.size
		fr.add_child(v)
		var q := Fita02Janelas.manuscrito("?", 110, Color(1, 1, 1, 0.13))
		q.position = dentro.position
		q.size = dentro.size
		q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fr.add_child(q)
	var cap := Fita02Janelas.manuscrito(str(main.FOTOS[id]) if main.save.d["album"].has(id) else "", 28)
	cap.position = Vector2(8, 222)
	cap.size = Vector2(310, 40)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fr.add_child(cap)


static func foto_do_album(arq: String) -> Texture2D:
	if arq == "" or not FileAccess.file_exists(arq):
		return null
	var im := Image.load_from_file(ProjectSettings.globalize_path(arq))
	return ImageTexture.create_from_image(im) if im != null else null


# ---------------------------------------------------------------- diário
func _aba_diario() -> void:
	var s: Dictionary = main.save.d
	var txt := Fita02Dados.diario()
	var lista := []
	var paginas: Array = (s["diario"] as Array).duplicate()
	paginas.sort()                                        # as páginas dela seguem a numeração, não a ordem em que o jogador achou
	for p: String in paginas:
		var e: Dictionary = txt.get("RAM-" + p, {})
		if not e.is_empty():
			lista.append(["d" + p, str(e["titulo"]), str(e["texto"])])
	var por := {}
	for n: Array in s["notas"]:
		var b := str(n[2]) if n.size() > 2 else ""
		if not por.has(b):
			por[b] = []
		por[b].append(n[1])
	for b: String in por:
		var nome := "Anotações: " + str(main.ANDARES.get(b, ["", "", "?"])[2])
		lista.append(["n" + b, nome, "\n\n".join(por[b].map(func(x: String) -> String: return "·  " + x))])
	_txt("Diário", Rect2(ESQ.position, Vector2(ESQ.size.x, 60)), 48)
	if str(s["objetivo"]) != "":
		_txt("agora: " + str(s["objetivo"]), Rect2(ESQ.position + Vector2(0, 62), Vector2(ESQ.size.x, 84)), 32, VERMELHO)
	if lista.is_empty():
		_txt("Ainda em branco.", Rect2(ESQ.position + Vector2(0, 160), Vector2(600, 50)), 34, LAPIS)
		return
	var atual := lista[-1] as Array
	for e: Array in lista:
		if e[0] == pagina:
			atual = e
	var v := _rolagem(Rect2(ESQ.position + Vector2(0, 156), ESQ.size - Vector2(0, 166)))
	for e: Array in lista:
		_linha(v, e[1], e[0] == atual[0], func() -> void:
			pagina = e[0]
			mostrar("diario"))
	_so_inteiras(v)
	_txt(atual[1], Rect2(DIR.position, Vector2(DIR.size.x, 60)), 44)
	var vd := _rolagem(Rect2(DIR.position + Vector2(0, 74), DIR.size - Vector2(0, 80)))
	var l := Fita02Janelas.manuscrito(atual[2], 33, TINTA)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vd.add_child(l)


# ---------------------------------------------------------------- mapa
func _aba_mapa() -> void:
	var vistos := []
	for id: String in main.save.d["salas"]:
		var b := str(id)[0]
		if not b in vistos:
			vistos.append(b)
	if not andar_mapa in vistos and not vistos.is_empty():
		andar_mapa = vistos[-1]
	var k := 0
	for b: String in vistos:
		var a: Array = main.ANDARES[b]
		if a[2] == "":
			continue
		var bt := _linha(_cont, str(a[2]).get_slice(" ", 0) if a[1] == "" else a[1], b == andar_mapa, func() -> void:
			andar_mapa = b
			mostrar("mapa"), 28)
		bt.position = (ESQ.position if k < 6 else DIR.position) + Vector2((k % 6) * 120, -18)      # seis andares em cada página, longe da espiral
		bt.size = Vector2(118, 40)
		bt.alignment = HORIZONTAL_ALIGNMENT_CENTER
		k += 1
	_txt(str(main.ANDARES[andar_mapa][2]), Rect2(ESQ.position + Vector2(0, 34), Vector2(ESQ.size.x, 60)), 46)
	var m := _Mapa.new()
	m.main = main
	m.bloco = andar_mapa
	m.position = Vector2(96, 150)
	m.size = Vector2(1530, 790)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cont.add_child(m)


class _Mapa extends Control:
	var main: Node
	var bloco := "a"

	func _draw() -> void:
		var d := Fita02Dados.salas()
		var f: Font = load("res://assets/fonts/Caveat.ttf")
		var vistas: Array = main.save.d["salas"]
		var salas := {}
		var viz := {}
		for s: Dictionary in d["salas"]:
			if s["bloco"] == bloco:
				salas[s["id"]] = s
		var ligas := []
		for c: Dictionary in d["caminhos"]:
			if salas.has(c["de"]) and salas.has(c["para"]):
				var va: bool = c["de"] in vistas
				var vb: bool = c["para"] in vistas
				if va or vb:
					ligas.append([c["de"], c["para"], va and vb, c["tipo"]])
					viz[c["de"]] = true
					viz[c["para"]] = true
		for id: String in salas:
			if id in vistas:
				viz[id] = true
		if viz.is_empty():
			return
		var r := Rect2()
		var pri := true
		for id: String in salas:
			var p := Vector2(float(salas[id]["col"]), float(salas[id]["lin"]))
			r = Rect2(p, Vector2.ZERO) if pri else r.expand(p)
			pri = false
		# metade das colunas em cada página: nenhuma caixa cai em cima da espiral
		var cols := int(r.size.x) + 1
		var na_esq := ceili(cols * 0.5)
		var pag := 720.0
		var cel := Vector2(minf(262.0, pag / na_esq), minf(166.0, (size.y - 110.0) / maxf(r.size.y, 1.0)))
		var y0 := size.y * 0.5 - (r.position.y + r.size.y * 0.5) * cel.y
		var pos := func(id: String) -> Vector2:
			var c := int(salas[id]["col"]) - int(r.position.x)
			var x := pag - cel.x * (na_esq - c - 0.5) if c < na_esq else size.x - pag + cel.x * (c - na_esq + 0.5)
			return Vector2(x, y0 + float(salas[id]["lin"]) * cel.y)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(bloco)
		for l: Array in ligas:
			_risco(pos.call(l[0]), pos.call(l[1]), TINTA if l[2] else LAPIS, rng, not l[2])
		var cx := Vector2(minf(224.0, cel.x - 26.0), minf(76.0, cel.y - 34.0))
		for id: String in viz:
			var c: Vector2 = pos.call(id)
			var q := Rect2(c - cx * 0.5, cx)
			var visto: bool = id in vistas
			draw_rect(q, Color("e6dcc2") if visto else Color("d6ccb0"))
			for k in 2:
				var j := func() -> Vector2: return Vector2(rng.randf_range(-2.5, 2.5), rng.randf_range(-2.5, 2.5))
				var pts := PackedVector2Array([q.position + j.call(), q.position + Vector2(cx.x, 0) + j.call(), q.end + j.call(), q.position + Vector2(0, cx.y) + j.call()])
				pts.append(pts[0])
				draw_polyline(pts, TINTA if visto else LAPIS, 2.0 if visto else 1.2, true)
			var t := str(salas[id]["nome"]) if visto else "?"
			var ht := f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, cx.x - 12, 26, 2).y
			draw_multiline_string(f, q.position + Vector2(6, (cx.y - ht) * 0.5 + f.get_ascent(26)), t, HORIZONTAL_ALIGNMENT_CENTER, cx.x - 12, 26, 2, TINTA if visto else LAPIS)
			if id == main.sala:
				_estrela(q.position + Vector2(4, 2), 17.0)
		var leva := {}                                          # sala com duas escadas (o Saguão do Hotel): os nomes vão juntos, e não um em cima do outro
		for e: Dictionary in d["escadas"]:
			if not e["codigo"] in main.save.d["escadas"]:
				continue
			for lado: Array in [[e["de"], e["para"]], [e["para"], e["de"]]]:
				if salas.has(lado[0]) and viz.has(lado[0]):
					if not leva.has(lado[0]):
						leva[lado[0]] = []
					(leva[lado[0]] as Array).append(str(main.ANDARES[str(lado[1])[0]][2]))
		for id: String in leva:
			var n: Array = leva[id]
			var t := ("escada: " if n.size() == 1 else "escadas: ") + ", ".join(n)
			var larg := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
			draw_string(f, pos.call(id) + Vector2(-larg * 0.5, cx.y * 0.5 + 24), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, VERMELHO)

	func _risco(a: Vector2, b: Vector2, cor: Color, rng: RandomNumberGenerator, tracejado: bool) -> void:
		var n := maxi(3, int(a.distance_to(b) / 26.0))
		var ant := a
		for i in n:
			var p := a.lerp(b, float(i + 1) / n) + Vector2(rng.randf_range(-2.2, 2.2), rng.randf_range(-2.2, 2.2))
			if not tracejado or i % 2 == 0:
				draw_line(ant, p, cor, 2.2, true)
			ant = p

	func _estrela(c: Vector2, r: float) -> void:
		var p := PackedVector2Array()
		for i in 6:
			var a := -PI * 0.5 + i * TAU * 2.0 / 5.0
			p.append(c + Vector2(cos(a), sin(a)) * r)
		draw_polyline(p, VERMELHO, 3.0, true)
