class_name Fita02Esfrega
extends Control
## RAM-511 no jogo: a página parece vazia. Esfregar o papel carbono faz aparecer o que o dedo lê.
## A imagem é a do site; o jogo não diz o que está escrito.

signal fechar(v: Variant)

const L := 480
const A := 134

var main: Node
var _pag: TextureRect
var _img: Image
var _tex: ImageTexture
var _rel: Image
var _pontos: Array[Vector2i] = []
var _riscados := {}
var _ant := Vector2(-1, -1)
var _som := 0.0
var _dica: Label
var _papel: ColorRect
var _fim := false


func _ready() -> void:
	name = "esfrega"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var t := get_viewport_rect().size
	var e := t.y / 1080.0
	var capa := Panel.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color("3a2c22")
	st.set_corner_radius_all(int(14 * e))
	capa.add_theme_stylebox_override("panel", st)
	var larg := minf(t.x * 0.90, 1640.0 * e)
	var alt := larg * 540.0 / 1930.0
	capa.size = Vector2(larg + 70 * e, alt + 90 * e)
	capa.position = (t - capa.size) * 0.5 - Vector2(0, 40 * e)
	add_child(capa)
	for i in 4:
		var f := ColorRect.new()
		f.color = Color("c9bd9c") if i % 2 == 0 else Color("ddd2b4")
		f.position = Vector2(26 + i * 3, 32 + i * 3) * e
		f.size = Vector2(larg + (18 - i * 4) * e, alt + (26 - i * 4) * e)
		capa.add_child(f)
	_pag = TextureRect.new()
	_pag.texture = load("res://assets/fita02/setor05/511/RAM-511_livro_tatil.png")
	_pag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pag.size = Vector2(larg, alt)
	_pag.position = Vector2(38, 44) * e
	capa.add_child(_pag)
	_img = Image.create(L, A, false, Image.FORMAT_L8)
	_tex = ImageTexture.create_from_image(_img)
	var tr := load("res://assets/fita02/ui/jar_relevo.png") as Texture2D
	_rel = tr.get_image()
	if _rel.is_compressed():
		_rel.decompress()
	_rel.resize(L, A, Image.INTERPOLATE_BILINEAR)
	for y in A:
		for x in L:
			if _rel.get_pixel(x, y).r > 0.45:
				_pontos.append(Vector2i(x, y))
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/carbono.gdshader")
	m.set_shader_parameter("relevo", tr)
	m.set_shader_parameter("risco", _tex)
	_pag.material = m
	_papel = ColorRect.new()                                  # o pedaço de carbono na mão
	_papel.color = Color("14161f")
	_papel.size = Vector2(120, 74) * e
	_papel.pivot_offset = _papel.size * 0.5
	_papel.rotation = -0.12
	_papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_papel)
	_dica = Controle.frase(HorrorUI.mono("", int(25 * e)), "SEGURE O BOTÃO E ARRASTE: ESFREGAR O CARBONO", "SEGURE A E MOVA O ANALÓGICO: ESFREGAR O CARBONO")
	_dica.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)      # margens a partir do pé da tela (position só vale com o pai já arrumado)
	_dica.offset_top = -94.0 * e
	_dica.offset_bottom = -52.0 * e
	_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_dica)
	if main.robo:
		for y in range(20, A, 14):
			_risca(Vector2(0, y), Vector2(L, y))
		assert(_completo() > 0.9)


func _completo() -> float:
	return float(_riscados.size()) / maxf(1.0, _pontos.size())


func _risca(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, int(a.distance_to(b) / 3.0))
	for i in n + 1:
		var c := a.lerp(b, float(i) / n)
		for y in range(maxi(0, int(c.y) - 9), mini(A, int(c.y) + 10)):
			for x in range(maxi(0, int(c.x) - 15), mini(L, int(c.x) + 16)):
				var d := Vector2((x - c.x) / 15.0, (y - c.y) / 9.0).length()
				if d < 1.0:
					var v := _img.get_pixel(x, y).r
					_img.set_pixel(x, y, Color(minf(1.0, v + (1.0 - d) * 0.42), 0, 0))
	for p in _pontos:
		if not _riscados.has(p) and _img.get_pixelv(p).r > 0.42:
			_riscados[p] = true
	_tex.update(_img)


func _input(ev: InputEvent) -> void:
	if _fim or not ev is InputEventMouse:
		return
	_papel.position = ev.position - _papel.size * 0.5
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		_ant = Vector2(-1, -1)
	if ev is InputEventMouseMotion and ev.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var p: Vector2 = (ev.position - _pag.global_position) / _pag.size * Vector2(L, A)
		if _ant.x >= 0.0:
			_risca(_ant, p)
			if Time.get_ticks_msec() / 1000.0 > _som:
				_som = Time.get_ticks_msec() / 1000.0 + 1.1
				main.tocar("esfrega", -12.0, randf_range(0.92, 1.1))
		_ant = p
		if _completo() > 0.93:
			_fim = true
			_papel.visible = false
			_dica.text = ""
			await get_tree().create_timer(1.6).timeout
			fechar.emit(true)
