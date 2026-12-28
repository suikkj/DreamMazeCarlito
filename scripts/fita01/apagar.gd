class_name Fita01Apagar
extends Control
## A câmera pede fita e só há a do quintal. À esquerda, as quinze cenas (as perdidas, riscadas); à direita, a imagem parada da que
## está na mira. Escolher pede uma confirmação, e não há como sair sem perder uma.

signal fechar(v: Variant)

const CLARO := Color("f2efe4")

var main: Node
var _img: TextureRect
var _nome: Label
var _tempo: Label
var _lista: VBoxContainer
var _pe: HBoxContainer
var _ruido: ColorRect
var _atual := -1
var _travada := -1
var _botoes := {}


func _osd(t: String, tam: int, cor := CLARO) -> Label:
	var l := HorrorUI.mono(t, tam, cor)
	l.add_theme_font_override("font", HorrorUI.font_osd())
	return l


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for l: Array in [["left", 110], ["right", 110], ["top", 66], ["bottom", 60]]:
		m.add_theme_constant_override("margin_" + l[0], l[1])
	add_child(m)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	m.add_child(col)
	var topo := HBoxContainer.new()
	col.add_child(topo)
	topo.add_child(_osd("FITA CHEIA", 44))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(sp)
	topo.add_child(_osd("QUINTAL · 135 MIN", 30, Color(CLARO, 0.7)))
	var meio := HBoxContainer.new()
	meio.add_theme_constant_override("separation", 56)
	meio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(meio)
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 0)
	_lista.custom_minimum_size.x = 690
	meio.add_child(_lista)
	for i in main.QUINTAL.size():
		var morta: bool = main._apagada(i)
		var b := Button.new()
		b.flat = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(690, 49)
		b.text = "%02d  %s" % [i + 1, "▒▒▒▒▒▒▒▒▒▒▒▒" if morta else str(main.QUINTAL[i][0])]
		b.disabled = morta
		b.focus_mode = Control.FOCUS_NONE if morta else Control.FOCUS_ALL
		b.add_theme_font_override("font", HorrorUI.font_osd())
		b.add_theme_font_size_override("font_size", 27)
		b.add_theme_color_override("font_color", Color(CLARO, 0.78))
		b.add_theme_color_override("font_disabled_color", Color(CLARO, 0.25))
		for e: String in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(e, Color("14161c"))
		var on := StyleBoxFlat.new()
		on.bg_color = CLARO
		on.content_margin_left = 14
		var off := StyleBoxEmpty.new()
		off.content_margin_left = 14
		for e: String in ["normal", "disabled"]:
			b.add_theme_stylebox_override(e, off)
		for e: String in ["hover", "pressed", "focus", "hover_pressed"]:
			b.add_theme_stylebox_override(e, on)
		b.mouse_entered.connect(func() -> void: if _travada < 0 and not morta: b.grab_focus())
		b.focus_entered.connect(_mostrar.bind(i))
		b.pressed.connect(_escolher.bind(i))
		_lista.add_child(b)
		_botoes[i] = b
	var dir := VBoxContainer.new()
	dir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dir.add_theme_constant_override("separation", 12)
	meio.add_child(dir)
	var quadro := AspectRatioContainer.new()
	quadro.ratio = 4.0 / 3.0
	quadro.size_flags_vertical = Control.SIZE_EXPAND_FILL
	quadro.alignment_horizontal = AspectRatioContainer.ALIGNMENT_BEGIN
	quadro.alignment_vertical = AspectRatioContainer.ALIGNMENT_BEGIN
	dir.add_child(quadro)
	_img = TextureRect.new()
	_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	quadro.add_child(_img)
	_ruido = ColorRect.new()
	var mt := ShaderMaterial.new()
	mt.shader = load("res://shaders/fita01/chuvisco.gdshader")
	_ruido.material = mt
	_ruido.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ruido.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_img.add_child(_ruido)
	var osd := _osd("❚❚ PAUSE", 28)
	osd.position = Vector2(26, 18)
	_img.add_child(osd)
	_nome = HorrorUI.italic("", 44)
	dir.add_child(_nome)
	_tempo = _osd("", 25, Color(CLARO, 0.7))
	dir.add_child(_tempo)
	_pe = HBoxContainer.new()
	_pe.add_theme_constant_override("separation", 30)
	_pe.custom_minimum_size.y = 58
	col.add_child(_pe)
	_por_pe()
	var vivas: Array = main.cenas_vivas()
	(_botoes[vivas[0]] as Button).grab_focus.call_deferred()


func _por_pe() -> void:
	for n in _pe.get_children():
		n.queue_free()
	if _travada < 0:
		_pe.add_child(_osd("ESCOLHA O QUE VAI EMBAIXO DA SUBIDA. NÃO VOLTA.", 27, Color(CLARO, 0.8)))
		return
	for op: Array in [["GRAVAR POR CIMA", true], ["ESCOLHER OUTRA", false]]:
		var b := Button.new()
		b.text = op[0]
		b.custom_minimum_size = Vector2(400, 56)
		b.add_theme_font_override("font", HorrorUI.font_osd())
		b.add_theme_font_size_override("font_size", 30)
		b.add_theme_color_override("font_color", CLARO)
		for e: String in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(e, Color("14161c"))
		for e: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(CLARO, 0.0) if e == "normal" else CLARO
			sb.border_color = Color(CLARO, 0.55)
			sb.set_border_width_all(2)
			b.add_theme_stylebox_override(e, sb)
		b.mouse_entered.connect(b.grab_focus)
		b.pressed.connect(_decidir.bind(op[1]))
		_pe.add_child(b)
		if not op[1]:
			b.grab_focus.call_deferred()


func _mostrar(i: int) -> void:
	if _travada >= 0:
		return
	_atual = i
	var arq: String = main.arte_do_quintal(i)
	_img.texture = load(arq) if ResourceLoader.exists(arq) else null
	_nome.text = str(main.QUINTAL[i][0])
	_tempo.text = "%d MIN" % int(main.QUINTAL[i][1])
	(_ruido.material as ShaderMaterial).set_shader_parameter("forca", 0.10)
	main.tocar("ui_tick", -18.0)


func _escolher(i: int) -> void:
	if _travada >= 0:
		return
	_atual = i
	_travada = i
	for k: int in _botoes:
		(_botoes[k] as Button).focus_mode = Control.FOCUS_NONE
	_por_pe()


func _decidir(sim: bool) -> void:
	if not sim:
		var i := _travada
		_travada = -1
		for k: int in _botoes:
			(_botoes[k] as Button).focus_mode = Control.FOCUS_NONE if (_botoes[k] as Button).disabled else Control.FOCUS_ALL
		_por_pe()
		(_botoes[i] as Button).grab_focus.call_deferred()
		return
	for n in _pe.get_children():
		n.queue_free()
	main.tocar("vhs_insert", -8.0)
	(_botoes[_travada] as Button).text = "%02d  ▒▒▒▒▒▒▒▒▒▒▒▒" % (_travada + 1)
	var mt := _ruido.material as ShaderMaterial
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: mt.set_shader_parameter("forca", v), 0.10, 1.0, 1.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_nome, "modulate:a", 0.0, 1.6)
	tw.tween_interval(0.5)
	await tw.finished
	fechar.emit(_travada)
