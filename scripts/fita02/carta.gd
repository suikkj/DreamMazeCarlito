class_name Fita02Carta
extends Control
## A carta para o Carlito, no livro em branco (andar 12). Quem escreve é a jogadora: cada tecla põe umas letras e
## segurar escreve sem parar. O texto é o do vídeo da Oribela, escrito pelo autor: não reescrever.

signal fechar(v: Variant)

const PAGINAS := [
	"Eu acho que te entendo mais do que nunca, Carlito.\n\nQuando eu vi seus vídeos e vi o que você passou, eu pensava que era algo único. Um evento singular.\n\nComo você conseguiu ter tanta força para seguir em frente",
	"depois disso?\n\nComo você conseguiu viver depois disso?\n\nEu ainda carrego comigo a sua câmera. Tento tirar as fotos que você não pôde tirar e sempre limpo bem ela.",
	"Existe um momento onde fica mais fácil?\n\nExiste um momento onde eu posso apenas viver depois disso?\n\nEu mereço viver depois disso?\n\nEu sei que diriam que eu não tenho culpa mas... eu realmente não tenho?",
	"Eu escolhi viver. Eu escolhi viver mais do que escolhi me sacrificar por eles.\n\nEu escolhi que a minha vida era mais importante do que a deles.\n\nEu escolhi.",
	"Morrer depois disso parece tão egoísta. Matar para depois morrer.\n\nMas eu não sei o que fazer.\n\nEu não sei se eu conseguiria.",
	"Eu nunca vou estar livre disso.\n\nEu nunca vou estar livre.\n\nObrigada por me ajudar a continuar até aqui.\n\nObrigada, Carlito.",
]

var main: Node
var _par := 0
var _pos := 0.0                    # letras já escritas neste par de páginas
var _segura := false
var _trava := 0.5
var _riscos := 0
var _pag: Array[Label] = []
var _dica: Label
var _livro: TextureRect
var _fim := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var t := get_viewport_rect().size
	var tex: Texture2D = load("res://assets/fita02/ui/gin_livro.jpg")
	var h := t.y * 0.80
	var tam := Vector2(h * 1700.0 / 1040.0, h)
	if tam.x > t.x * 0.94:
		tam *= t.x * 0.94 / tam.x
	_livro = TextureRect.new()
	_livro.texture = tex
	_livro.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_livro.size = tam
	_livro.position = (t - tam) * 0.5 - Vector2(0, t.y * 0.03)
	add_child(_livro)
	var e := tam.x / 1700.0
	for i in 2:
		var l := Label.new()
		l.add_theme_font_override("font", load("res://assets/fonts/Caveat.ttf"))
		l.add_theme_font_size_override("font_size", int(56 * e))
		l.add_theme_constant_override("line_spacing", int(-4 * e))
		l.add_theme_color_override("font_color", Color("2b2f5e"))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.position = Vector2(150 if i == 0 else 912, 104) * e
		l.size = Vector2(640, 830) * e
		l.rotation = 0.006 if i == 0 else -0.004
		_livro.add_child(l)
		_pag.append(l)
	_dica = HorrorUI.mono("", int(24 * t.y / 1080.0))
	_dica.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)      # margens a partir do pé da tela (position só vale com o pai já arrumado)
	_dica.offset_top = -76.0 * t.y / 1080.0
	_dica.offset_bottom = -34.0 * t.y / 1080.0
	_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_dica)
	_abre_par()


func _abre_par() -> void:
	_pos = 0.0
	_trava = 0.35
	for i in 2:
		_pag[i].text = PAGINAS[_par * 2 + i]
		_pag[i].visible_characters = 0
	_dica.text = "ESCREVA — QUALQUER TECLA. SEGURE PARA NÃO PARAR." if not Controle.ativo else "ESCREVA — BOTÃO A. SEGURE PARA NÃO PARAR."


func _total() -> int:
	return _pag[0].text.length() + _pag[1].text.length()


func _escreve(n: float) -> void:
	if _pos >= _total():
		return
	# ela hesita no fim de cada frase
	var i := int(_pos)
	var tudo := _pag[0].text + _pag[1].text
	if i > 0 and i < tudo.length() and tudo[i - 1] in ".?" and tudo[i] == "\n" and _segura and n < 1.5:
		n *= 0.22
	_pos = minf(_pos + n, _total())
	var a := _pag[0].text.length()
	_pag[0].visible_characters = mini(int(_pos), a)
	_pag[1].visible_characters = maxi(0, int(_pos) - a)
	if int(_pos / 5.0) != _riscos:
		_riscos = int(_pos / 5.0)
		main.tocar("lapis", -21.0, randf_range(0.9, 1.12))
	if _pos >= _total():
		_trava = 1.6 if _par == 2 else 0.8
		_segura = false
		_dica.text = ""


func _process(delta: float) -> void:
	_trava = maxf(0.0, _trava - delta)
	if _segura and _trava <= 0.0:
		_escreve(delta * 26.0)
	if _pos >= _total() and _trava <= 0.0 and _dica.text == "":
		_dica.text = "FECHAR O LIVRO" if _par == 2 else "VIRAR A PÁGINA"


func _input(ev: InputEvent) -> void:
	var tecla: bool = (ev is InputEventKey and not ev.is_echo()) or (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT)
	if not tecla or ev.is_action("pause") or Game.quer_sair(ev):
		return
	get_viewport().set_input_as_handled()
	_segura = ev.is_pressed()
	if not ev.is_pressed() or _trava > 0.0 or _fim:
		return
	if _pos < _total():
		_escreve(3.0)
		return
	_segura = false
	if _par == 2:
		_fim = true
		main.tocar("caderno_fecha", -8.0)
		fechar.emit(true)
		return
	main.tocar("caderno_vira", -8.0)
	_par += 1
	_abre_par()
