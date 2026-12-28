extends VBoxContainer
## Álbum da FITA_02: as fotos que a Oribela tirou, na ordem em que saíram. Clique amplia; clique de novo volta.

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")
const MAO := preload("res://assets/fonts/Caveat.ttf")

var shell: Node
var _grade: HFlowContainer
var _rolagem: ScrollContainer
var _grande: Control
var _status: Label


## [[id, arquivo, legenda], ...] só do que existe no disco.
static func fotos() -> Array:
	var o := []
	if not Fita02Save.existe():
		return o
	var sv := Fita02Save.new()
	if not sv.carregar():
		return o
	var leg: Dictionary = (load("res://scripts/fita02/fita02_main.gd") as GDScript).get_script_constant_map()["FOTOS"]
	for id: String in leg.keys() + ["foto_campo"]:            # a ordem da viagem, não a do arquivo
		var arq := str(sv.d["album"].get(id, ""))
		if FileAccess.file_exists(arq):
			o.append([id, arq, str(leg.get(id, "eu" if str(sv.d["final"]) == "sozinha" else "a crisálida"))])
	return o


static func _textura(arq: String) -> Texture2D:
	var im := Image.load_from_file(ProjectSettings.globalize_path(arq))
	return null if im == null else ImageTexture.create_from_image(im)


func setup(sh: Node) -> void:
	shell = sh
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 0)
	var pilha := Control.new()
	pilha.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pilha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pilha.clip_contents = true
	add_child(pilha)
	var fundo := ColorRect.new()
	fundo.color = OsTheme.WIN_BG2
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pilha.add_child(fundo)
	_rolagem = ScrollContainer.new()
	_rolagem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pilha.add_child(_rolagem)
	var mc := MarginContainer.new()
	for m in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		mc.add_theme_constant_override(m, 26)
	mc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.add_child(mc)
	_grade = HFlowContainer.new()
	_grade.add_theme_constant_override("h_separation", 24)
	_grade.add_theme_constant_override("v_separation", 24)
	_grade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mc.add_child(_grade)
	_grande = Control.new()
	_grande.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_grande.visible = false
	pilha.add_child(_grande)
	var barra := PanelContainer.new()
	barra.custom_minimum_size.y = 28.0
	var bs := OsTheme.box_sides(OsTheme.SIDE_BG, OsTheme.FAINT, 0, 1, 0, 0)
	bs.content_margin_left = 14.0
	barra.add_theme_stylebox_override("panel", bs)
	_status = OsTheme.label("", 12, OsTheme.DIM)
	barra.add_child(_status)
	add_child(barra)
	refresh()


func refresh() -> void:
	for c in _grade.get_children():
		c.queue_free()
	var fs := fotos()
	for f: Array in fs:
		_grade.add_child(_papel(f, 230.0))
	if fs.is_empty():
		_grade.add_child(OsTheme.label("nenhuma foto ainda", 14, OsTheme.DIM))
	_status.text = "%d fotos   ·   “as que eu não consegui tirar”" % fs.size()


func contagem() -> int:
	return fotos().size()


## Foto com borda branca e a legenda dela embaixo.
func _papel(f: Array, larg: float) -> Control:
	var tx := _textura(str(f[1]))
	var b := Button.new()
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var alt := larg * 0.75 if tx == null else larg * tx.get_height() / float(tx.get_width())
	var bd := larg * 0.055
	b.custom_minimum_size = Vector2(larg + bd * 2.0, alt + bd * 2.0 + larg * 0.16)
	for n in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(n, OsTheme.box(Color(0.93, 0.91, 0.85) if n != "hover" else Color(0.98, 0.965, 0.92), OsTheme.TV if n == "focus" else OsTheme.CLEAR, 2 if n == "focus" else 0, 2, 0 if n == "focus" else 14))
	var im := TextureRect.new()
	im.texture = tx
	im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	im.stretch_mode = TextureRect.STRETCH_SCALE
	im.position = Vector2(bd, bd)
	im.size = Vector2(larg, alt)
	im.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(im)
	var l := Label.new()
	l.text = str(f[2])
	l.add_theme_font_override("font", MAO)
	l.add_theme_font_size_override("font_size", int(larg * 0.105))
	l.add_theme_color_override("font_color", Color(0.13, 0.17, 0.36))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(bd, alt + bd * 1.2)
	l.size = Vector2(larg, larg * 0.16)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	b.pressed.connect(ampliar.bind(f))
	return b


func ampliar(f: Array) -> void:
	Audio.ui("click")
	for c in _grande.get_children():
		c.queue_free()
	if _grande.visible:
		_grande.visible = false
		_rolagem.visible = true
		return
	_rolagem.visible = false
	_grande.visible = true
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_grande.add_child(cc)
	cc.add_child(_papel(f, minf(_grande.size.x * 0.80, _grande.size.y * 1.02)))
