class_name Fita02Lascas
extends Control
## Marco de pedra (RAM-508): as lascas deitadas na areia. Arrastar encosta, clicar vira. Quando a fratura casa, as duas
## grudam e passam a andar juntas. A coluna inteira vale nos dois sentidos.

signal fechar(v: Variant)

const TEX := "res://assets/fita02/tex/pra_lasca_%d.png"

var main: Node
var tem: Array = []                  # lascas na mão (1..8)
var ordem: Array = []                # da esquerda para a direita
var vira := {}                       # lasca -> bool
var _jan: Array
var _lugar := {}                     # lasca -> posição na coluna certa
var _certa := {}                     # lasca -> virada na coluna certa
var _no := {}
var _sombra := {}
var _alvo := {}
var _giro := {}
var _k := 0.33
var _pega: Array = []
var _ini := Vector2.ZERO
var _desl := Vector2.ZERO
var _andou := false
var _sel := 0
var _na_mao := false
var _teclado := false
var _fim := false
var _msg: Label
var _t := 0.0
var _robo_t := 0.0


func _ready() -> void:
	name = "lascas"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/fita02/marco.json"))
	_jan = d["janela"]
	for i in 8:
		_lugar[int(d["ordem"][i])] = i
		_certa[int(d["ordem"][i])] = bool(d["vira"][i])
	var t := get_viewport_rect().size
	var e := t.y / 1080.0
	var soma := 0.0
	for j: Array in _jan:
		soma += float(j[3]) - float(j[2])
	_k = (t.x * 0.90 - 7.0 * 22.0 * e) / soma
	_fundo(t)
	var g: Dictionary = main.valor("lascas_fila", {}) if main.valor("lascas_fila", {}) is Dictionary else {}
	for i: Variant in g.get("ordem", []):
		if int(i) in tem:
			ordem.append(int(i))
	for i: int in tem:
		if not i in ordem:
			ordem.append(i)
		vira[i] = false
	for i: Variant in g.get("vira", []):
		vira[int(i)] = true
	for i: int in ordem:
		var tx: Texture2D = load(TEX % i)
		for sombra: bool in [true, false]:
			var r := TextureRect.new()
			r.texture = tx
			r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			r.size = Vector2(tx.get_width(), tx.get_height()) * _k
			r.pivot_offset = r.size * 0.5
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if sombra:
				r.modulate = Color(0, 0, 0, 0.55)
				_sombra[i] = r
			else:
				_no[i] = r
	for i: int in ordem:
		add_child(_sombra[i])
	for i: int in ordem:
		add_child(_no[i])
	_msg = Label.new()
	_msg.add_theme_font_override("font", load("res://assets/fonts/PatrickHand.ttf"))
	_msg.add_theme_font_size_override("font_size", int(40 * e))
	_msg.add_theme_color_override("font_color", Color("f0e6cc"))
	_msg.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_msg.add_theme_constant_override("outline_size", int(8 * e))
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.position = Vector2(0, 170 * e)
	_msg.size = Vector2(t.x, 60 * e)
	_msg.text = "Oito pedaços de uma pedra só. As fraturas dizem quem encosta em quem." if tem.size() == 8 else "Metade de uma pedra. Já dá para ver que alguns pedaços se conhecem."
	add_child(_msg)
	var aj := Controle.frase(HorrorUI.mono("", int(20 * e)), "ARRASTAR  encostar      CLIQUE  virar      SETAS + ENTER  mover      R  virar      ESC  sair", "←→  escolher      A  pegar e soltar      X  virar      B  sair")
	aj.position = Vector2(90 * e, t.y - 54 * e)
	add_child(aj)
	_arruma(true)


func _fundo(t: Vector2) -> void:
	var a := TextureRect.new()
	a.texture = load("res://assets/fita02/ph/tex/damp_sand_diff.jpg")
	a.stretch_mode = TextureRect.STRETCH_TILE
	a.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	a.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	a.modulate = Color(0.62, 0.58, 0.52)
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(a)
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gr.colors = PackedColorArray([Color(0.02, 0.02, 0.03, 0.0), Color(0.02, 0.02, 0.03, 0.30), Color(0.01, 0.01, 0.02, 0.96)])
	var tx := GradientTexture2D.new()
	tx.gradient = gr
	tx.fill = GradientTexture2D.FILL_RADIAL
	tx.fill_from = Vector2(0.5, 0.52)
	tx.fill_to = Vector2(1.02, 0.52)
	tx.width = 512
	tx.height = 288
	var v := TextureRect.new()
	v.texture = tx
	v.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v.size = t
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)


# ------------------------------------------------------------------ regra
func casa(a: int, b: int) -> bool:
	return (_lugar[a] + 1 == _lugar[b] and vira[a] == _certa[a] and vira[b] == _certa[b]) or (_lugar[b] + 1 == _lugar[a] and vira[a] != _certa[a] and vira[b] != _certa[b])


func grupos() -> Array:
	var g := []
	for i: int in ordem:
		if not g.is_empty() and casa(g[-1][-1], i):
			g[-1].append(i)
		else:
			g.append([i])
	return g


func _grupo_de(i: int) -> Array:
	for g: Array in grupos():
		if i in g:
			return g
	return []


func girar(g: Array) -> void:
	var p := ordem.find(g[0])
	var r := g.duplicate()
	r.reverse()
	for i: int in r:
		vira[i] = not vira[i]
	for k in r.size():
		ordem[p + k] = r[k]
	main.tocar("pega", -12.0, 0.8)
	_depois()


## Põe o grupo na posição p (contada sem ele).
func mover(g: Array, p: int) -> void:
	for i: int in g:
		ordem.erase(i)
	p = clampi(p, 0, ordem.size())
	for k in g.size():
		ordem.insert(p + k, g[k])
	_depois()


var _antes := 99

func _depois() -> void:
	var g := grupos()
	if g.size() < _antes and _antes < 99:
		main.tocar("qce_tijolo", -5.0, 0.7)
		_msg.text = "Encaixou." if g.size() > 1 else ""
	_antes = g.size()
	_sel = clampi(_sel, 0, g.size() - 1)
	var vs := []
	for i: int in ordem:
		if vira[i]:
			vs.append(i)
	main.marcar("lascas_fila", {"ordem": ordem.duplicate(), "vira": vs})
	_arruma()
	if g.size() == 1 and tem.size() == 8 and not _fim:
		_fim = true
		_msg.text = "A fratura fechou."
		main.tocar("acerto", -6.0)
		await get_tree().create_timer(0.05 if main.pressa else 1.9, true, false, true).timeout
		fechar.emit(true)


# ------------------------------------------------------------------ desenho
func _arruma(ja := false) -> void:
	var t := get_viewport_rect().size
	var e := t.y / 1080.0
	var gs := grupos()
	if _antes == 99:
		_antes = gs.size()
	var total := 0.0
	for i: int in ordem:
		total += (float(_jan[i - 1][3]) - float(_jan[i - 1][2])) * _k
	total += (gs.size() - 1) * 22.0 * e
	var x := (t.x - total) * 0.5
	for n in gs.size():
		var g: Array = gs[n]
		var solto := gs.size() > 1
		var dy := sin(float(g[0]) * 12.7) * 26.0 * e if solto else 0.0
		var ang := sin(float(g[0]) * 7.3) * 0.022 if solto and g.size() == 1 else 0.0
		for i: int in g:
			var j: Array = _jan[i - 1]
			var w := (float(j[3]) - float(j[2])) * _k
			var fora := (float(j[0]) * 0.5 - (float(j[2]) + float(j[3])) * 0.5) * _k * (-1.0 if vira[i] else 1.0)
			_alvo[i] = Vector2(x + w * 0.5 + fora, t.y * 0.53 + dy)
			_giro[i] = (PI if vira[i] else 0.0) + ang
			x += w
		x += 22.0 * e
	if ja:
		for i: int in ordem:
			_poe(i, _alvo[i], _giro[i])


func _poe(i: int, c: Vector2, a: float) -> void:
	for n: TextureRect in [_no[i], _sombra[i]]:
		n.position = c - n.size * 0.5 + (Vector2(7, 10) * _k * 3.0 if n == _sombra[i] else Vector2.ZERO)
		n.rotation = a


func _process(delta: float) -> void:
	_t += delta
	var gs := grupos()
	var marcado: Array = _pega if not _pega.is_empty() else (gs[_sel] if _teclado and _sel < gs.size() else [])
	for i: int in ordem:
		var n: TextureRect = _no[i]
		var c := n.position + n.size * 0.5
		var alvo: Vector2 = _alvo[i]
		if i in _pega and _andou:
			alvo += _desl + Vector2(0, -14)
		elif i in marcado and _na_mao:
			alvo += Vector2(0, -22)
		_poe(i, c.lerp(alvo, 1.0 - exp(-delta * 16.0)), lerp_angle(n.rotation, _giro[i], 1.0 - exp(-delta * 14.0)))
		n.modulate = n.modulate.lerp(Color(1.22, 1.18, 1.06) if i in marcado else Color(0.94, 0.92, 0.88), minf(1.0, delta * 10.0))
	if main.robo and not _fim:
		_robo_t += delta
		if _robo_t > 0.06:
			_robo_t = 0.0
			_robo()


# ------------------------------------------------------------------ mouse e teclado
func _debaixo(p: Vector2) -> int:
	for k in range(ordem.size() - 1, -1, -1):
		var n: TextureRect = _no[ordem[k]]
		var c := n.position + n.size * 0.5
		if Rect2(c - n.size * 0.46, n.size * 0.92).has_point(p):
			return ordem[k]
	return 0


func _gui_input(ev: InputEvent) -> void:
	if _fim:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			var i := _debaixo(ev.position)
			_teclado = false
			if i > 0:
				_pega = _grupo_de(i)
				_ini = ev.position
				_desl = Vector2.ZERO
				_andou = false
				main.tocar("pega", -14.0, 1.0)
				for j: int in _pega:
					_no[j].move_to_front()
		elif not _pega.is_empty():
			var g := _pega
			_pega = []
			if not _andou:
				girar(g)
			else:
				var c := 0.0
				for j: int in g:
					c += float(_alvo[j].x) + _desl.x
				c /= g.size()
				var p := 0
				for j: int in ordem:
					if not j in g and float(_alvo[j].x) < c:
						p += 1
				mover(g, p)
		accept_event()
	elif ev is InputEventMouseMotion and not _pega.is_empty():
		_desl = ev.position - _ini
		if _desl.length() > 9.0:
			_andou = true


func tecla(ev: InputEventKey) -> bool:
	if _fim:
		return false
	var gs := grupos()
	match ev.keycode:
		KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D:
			var s := -1 if ev.keycode in [KEY_LEFT, KEY_A] else 1
			_teclado = true
			if _na_mao:
				var g: Array = gs[_sel]
				var q := clampi(_sel + s, 0, gs.size() - 1)
				if q != _sel:
					var viz: Array = gs[q]
					var p := ordem.find(g[0]) + (viz.size() if s > 0 else -viz.size())
					mover(g, p)
					gs = grupos()
					for k in gs.size():
						if g[0] in gs[k]:
							_sel = k
			else:
				_sel = clampi(_sel + s, 0, gs.size() - 1)
			return true
		KEY_ENTER, KEY_KP_ENTER, KEY_E:
			_teclado = true
			_na_mao = not _na_mao
			return true
		KEY_R, KEY_SPACE:
			_teclado = true
			girar(gs[_sel])
			return true
	return false


# ------------------------------------------------------------------ o robô joga pelas mesmas funções
func _robo() -> void:
	var certo := _lugar.keys()
	certo.sort_custom(func(a: int, b: int) -> bool: return _lugar[a] < _lugar[b])
	certo = certo.filter(func(i: int) -> bool: return i in tem)
	for i: int in certo:
		if vira[i] != _certa[i]:
			girar(_grupo_de(i))
			return
	for k in certo.size() - 1:
		if ordem.find(certo[k + 1]) != ordem.find(certo[k]) + 1:
			var g := _grupo_de(certo[k + 1])
			var sem := ordem.filter(func(i: int) -> bool: return not i in g)
			mover(g, sem.find(certo[k]) + 1)
			return
	if tem.size() < 8:
		fechar.emit(null)
