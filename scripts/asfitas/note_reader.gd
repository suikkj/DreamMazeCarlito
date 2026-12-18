class_name NoteReader
extends CanvasLayer
## Leitor de papel: uma folha ocupa a tela, com dobras e mancha. U5: leitura direta
## (sem typewriter) + moldura OSD de "papel filmado" nas bordas da tela e
## colchetes de foco nos cantos da folha (doc v3 §4.5). O corpo continua sendo
## ajustado pelo `_fit_step` para caber na carta (`body_fits()` do QA).

signal closed

var _active := false
var _body: Label
var _title: Label
var _meta: Label
var _paper: TextureRect
var _hint: Label
var _root: Control
var _reveal_tween: Tween
var _holder: Control
var _fit_seq := 0
var _fit_pending := false
var _osd: Dictionary = {}


func _ready() -> void:
	layer = 130
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var page := CenterContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(page)

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(980, 820)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(holder)
	_holder = holder

	_paper = TextureRect.new()
	_paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Folha própria do leitor (papel envelhecido, vincos de dobra, borda
	# irregular com alpha); paper_detail é só o fallback.
	var path := "res://assets/textures/note_sheet.png"
	if not ResourceLoader.exists(path):
		path = "res://assets/textures/paper_detail.png"
	if ResourceLoader.exists(path):
		_paper.texture = load(path)
	_paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_paper.stretch_mode = TextureRect.STRETCH_SCALE
	_paper.modulate = Color(1.0, 0.98, 0.94, 1.0) if path.ends_with("note_sheet.png") else Color(1.0, 0.96, 0.82, 1.0)
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(_paper)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.07, 0.05, 0.03, 0.06)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(shade)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 56)
	margin.add_theme_constant_override("margin_right", 56)
	margin.add_theme_constant_override("margin_top", 44)
	margin.add_theme_constant_override("margin_bottom", 36)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(col)

	_title = Label.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.add_theme_font_override("font", UiFonts.mono())
	_title.add_theme_font_size_override("font_size", 18)
	_title.add_theme_color_override("font_color", Color(0.22, 0.18, 0.11))
	col.add_child(_title)

	_meta = Label.new()
	_meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_meta.add_theme_font_override("font", UiFonts.mono())
	_meta.add_theme_font_size_override("font_size", 14)
	_meta.add_theme_color_override("font_color", Color(0.34, 0.28, 0.18))
	col.add_child(_meta)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color(0.30, 0.23, 0.14, 0.5)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)

	_body = Label.new()
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.add_theme_font_override("font", _special())
	_body.add_theme_font_size_override("font_size", 26)
	_body.add_theme_color_override("font_color", Color(0.15, 0.13, 0.09))
	col.add_child(_body)

	_hint = Label.new()
	# A dica visível fica na moldura OSD (fora do papel); este Label fica vazio
	# só para `_body_room()` continuar reservando a mesma linha de antes.
	_hint.text = " "
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color(0.34, 0.28, 0.18))
	col.add_child(_hint)

	_osd = FoundFootageUI.doc_frame(_root, {
		"bracket_target": _holder,
		"hint": "[E] / [ESC] FECHAR",
	})

	_root.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			close())


func open(title: String, body: String, meta := "ARQUIVO CONFIDENCIAL  ·  T.U.R.") -> void:
	_title.text = title.to_upper()
	_meta.text = meta
	# A folha cabe na tela (em 1280x720 a de 820 px passava da altura) e o
	# corpo diminui a fonte até o texto inteiro caber — textos longos (capela,
	# arquivo) não passam mais do tamanho da carta.
	var vs := get_viewport().get_visible_rect().size
	# 900 (não 820): com leitura direta o texto do desktop do Lynnus (1220 chars, 45
	# linhas no mínimo 14) precisa de ~677 px de área — a 820 só caberia com a
	# máquina de escrever escondendo linhas (visible_ratio), o que era um falso
	# positivo do body_fits(). Em 1920×1124 de canvas cabem 900 sem tocar o OSD.
	_holder.custom_minimum_size = Vector2(minf(980.0, vs.x - 80.0), minf(900.0, vs.y - 48.0))
	_body.add_theme_font_size_override("font_size", 26)
	_body.text = body
	# mede com o texto INTEIRO visível: get_line_count() só conta as linhas já
	# reveladas (visible_ratio), e durante o reveal o texto parecia caber no 26.
	_body.visible_ratio = 1.0
	_hint.modulate.a = 1.0
	if _osd.has("pause"):
		var t := Game.playtime_text()
		(_osd["pause"] as Label).text = "❚❚ PAUSA  " + (("0:" + t) if t.length() <= 5 else t)
	visible = true
	_active = true
	_fit_seq += 1
	_fit_pending = true
	_fit_and_reveal(body, _fit_seq)
	Audio.play_sfx("paper", -10.0)


## Diminui a fonte do corpo (26 → 14) até o texto inteiro caber na carta;
## leitura é direta (sem typewriter / visible_ratio em 1.0 o tempo todo).
func _fit_and_reveal(_body_text: String, seq: int) -> void:
	await _fit_step(26, seq)
	if not _active or seq != _fit_seq:
		return
	_fit_pending = false
	_body.visible_ratio = 1.0


func fit_pending() -> bool:
	return _fit_pending


func _fit_step(sz: int, seq: int) -> void:
	if not _active or seq != _fit_seq:
		return
	_body.add_theme_font_size_override("font_size", sz)
	# espera o layout aplicar a fonte antes de medir
	await get_tree().process_frame
	if not _active or seq != _fit_seq:
		return
	var needed := float(_body.get_line_count()) * float(_body.get_line_height()) + 2.0
	if needed <= _body_room() or sz <= 14:
		return
	await _fit_step(sz - 1, seq)


## Altura disponível para o corpo dentro da carta (o Label dentro de um
## Container cresce além da folha em vez de ser limitado, então size.y não
## serve de medida).
func _body_room() -> float:
	var h := _holder.custom_minimum_size.y
	return h - 44.0 - 36.0 - _title.get_combined_minimum_size().y - _meta.get_combined_minimum_size().y - 1.0 - _hint.get_combined_minimum_size().y - 8.0 * 4.0 - 4.0


## True se o corpo inteiro cabe na carta (usado pelo QA).
func body_fits() -> bool:
	var needed := float(_body.get_line_count()) * float(_body.get_line_height()) + 2.0
	return needed <= _body_room() + 2.0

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
	return FoundFootageUI.font_label()
