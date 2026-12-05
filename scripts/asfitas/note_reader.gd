class_name NoteReader
extends CanvasLayer
## Leitor de papel: uma folha ocupa a tela, com dobras, mancha e typewriter.
## Não é um painel de website; o mundo pausa e o HUD some enquanto a nota está aberta.

signal closed

var _active := false
var _body: Label
var _title: Label
var _meta: Label
var _paper: TextureRect
var _hint: Label
var _root: Control
var _reveal_tween: Tween


func _ready() -> void:
	layer = 130
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var page := CenterContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(page)

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(980, 820)
	holder.size = Vector2(980, 820)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(holder)

	_paper = TextureRect.new()
	_paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var path := "res://assets/textures/paper_detail.png"
	if ResourceLoader.exists(path):
		_paper.texture = load(path)
	_paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_paper.stretch_mode = TextureRect.STRETCH_SCALE
	_paper.modulate = Color(1.0, 0.96, 0.82, 1.0)
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(_paper)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.07, 0.05, 0.03, 0.06)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(shade)

	_title = Label.new()
	_title.position = Vector2(56, 44)
	_title.size = Vector2(868, 36)
	_title.add_theme_font_override("font", UiFonts.mono())
	_title.add_theme_font_size_override("font_size", 18)
	_title.add_theme_color_override("font_color", Color(0.22, 0.18, 0.11))
	holder.add_child(_title)

	_meta = Label.new()
	_meta.position = Vector2(56, 74)
	_meta.size = Vector2(868, 24)
	_meta.add_theme_font_override("font", UiFonts.mono())
	_meta.add_theme_font_size_override("font_size", 14)
	_meta.add_theme_color_override("font_color", Color(0.34, 0.28, 0.18))
	holder.add_child(_meta)

	var rule := ColorRect.new()
	rule.position = Vector2(56, 102)
	rule.size = Vector2(868, 1)
	rule.color = Color(0.30, 0.23, 0.14, 0.5)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(rule)

	_body = Label.new()
	_body.position = Vector2(56, 124)
	_body.size = Vector2(868, 630)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_body.add_theme_font_override("font", _special())
	_body.add_theme_font_size_override("font_size", 26)
	_body.add_theme_color_override("font_color", Color(0.15, 0.13, 0.09))
	holder.add_child(_body)

	_hint = Label.new()
	_hint.text = "[E]  /  [ESC]  FECHAR"
	_hint.position = Vector2(56, 778)
	_hint.size = Vector2(868, 22)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color(0.34, 0.28, 0.18))
	holder.add_child(_hint)

	# uma dobra vertical discreta, sem parecer papel de caderno
	var fold := ColorRect.new()
	fold.position = Vector2(490, 0)
	fold.size = Vector2(1, 820)
	fold.color = Color(0.28, 0.21, 0.13, 0.12)
	fold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(fold)

	_root.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			close())


func open(title: String, body: String, meta := "ARQUIVO CONFIDENCIAL  ·  T.U.R.") -> void:
	_title.text = title.to_upper()
	_meta.text = meta
	_body.text = body
	_body.visible_ratio = 0.0
	_hint.modulate.a = 0.4
	visible = true
	_active = true
	if _reveal_tween != null and _reveal_tween.is_valid():
		_reveal_tween.kill()
	_reveal_tween = create_tween()
	_reveal_tween.tween_property(_body, "visible_ratio", 1.0, clampf(body.length() / 95.0, 0.4, 3.4))
	var tw := create_tween()
	tw.tween_property(_hint, "modulate:a", 1.0, 0.6)
	Audio.play_sfx("paper", -10.0)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	closed.emit()
	Audio.play_sfx("paper", -14.0)


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_ESCAPE or k == KEY_E or k == KEY_ENTER or k == KEY_SPACE:
			close()
			get_viewport().set_input_as_handled()


func _special() -> Font:
	var path := "res://assets/fonts/SpecialElite-Regular.ttf"
	if ResourceLoader.exists(path):
		return load(path)
	return UiFonts.serif()
