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
var _transcript: Label
var _meta_line: Label
var _rec: Label
var _hints: HBoxContainer
var _t := 0.0
var _page_lbl: Label
var _pages: Array[String] = []
var _page := 0
var _title_base := ""
var _meta_base := ""


func _ready() -> void:
	layer = 130
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func _ign(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


var _mesa: Control
var _coluna: MarginContainer


## Papel e transcrição ficam num quadro 16:9 no meio da tela: em 21:9 o papel crescia para o lado e a transcrição, em medida fixa,
## caía por cima dele.
func _enquadra() -> void:
	var vs := get_viewport().get_visible_rect().size
	var sobra := maxf(0.0, (vs.x - vs.y * 16.0 / 9.0) * 0.5)
	_mesa.offset_left = sobra
	_mesa.offset_right = -sobra
	_coluna.add_theme_constant_override("margin_left", int(sobra) + 1240)
	_coluna.add_theme_constant_override("margin_right", int(sobra) + 96)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.012, 0.011, 0.010, 0.93)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	var vig := HorrorUI.vignette(Vector2(0.60, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)
	var side := HorrorUI.side_gradient()
	side.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(side)

	# v5: a folha fica à ESQUERDA, inclinada -2,2° e escurecida (mockup:
	# brightness .42 sepia .25) — e a transcrição legível vai na coluna direita.
	var page := Control.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(page)
	_mesa = page

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(760, 900)
	holder.anchor_left = 0.21875
	holder.anchor_top = 0.10
	holder.anchor_right = 0.6125
	holder.anchor_bottom = 0.90
	holder.rotation_degrees = -2.2
	holder.modulate = Color(0.58, 0.50, 0.38, 1.0)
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

	_osd = {}

	# coluna direita: metadado mono 15, transcrição em itálico 34 (diminui até
	# caber), dicas no rodapé (mockup: left 1240, top 170, width 560).
	var rm := MarginContainer.new()
	rm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rm.add_theme_constant_override("margin_left", 1240)
	rm.add_theme_constant_override("margin_right", 96)
	rm.add_theme_constant_override("margin_top", 170)
	rm.add_theme_constant_override("margin_bottom", 92)
	rm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(rm)
	_coluna = rm
	var rcol := VBoxContainer.new()
	rcol.add_theme_constant_override("separation", 0)
	rcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rm.add_child(rcol)
	_meta_line = HorrorUI.mono("", 15, HorrorUI.DIM)
	rcol.add_child(_meta_line)
	var rg1 := Control.new()
	rg1.custom_minimum_size.y = 26
	rg1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rcol.add_child(rg1)
	_transcript = HorrorUI.italic("", 34, Color(HorrorUI.INK, 0.88))
	_transcript.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_transcript.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_transcript.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_transcript.add_theme_constant_override("line_spacing", 12)
	rcol.add_child(_transcript)
	var rg2 := Control.new()
	rg2.custom_minimum_size.y = 18
	_page_lbl = HorrorUI.mono("1 / 2", 15, HorrorUI.FAINT)
	_page_lbl.visible = false
	_page_lbl.size_flags_horizontal = Control.SIZE_SHRINK_END
	rcol.add_child(_page_lbl)
	rg2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rcol.add_child(rg2)
	_hints = HorrorUI.key_hints(["ESC", "soltar", "A / D", "página"])
	rcol.add_child(_hints)

	var tm := MarginContainer.new()
	tm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tm.add_theme_constant_override("margin_right", 96)
	tm.add_theme_constant_override("margin_top", 62)
	_ign(tm)
	tm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tm)
	var tro := HBoxContainer.new()
	_ign(tro)
	tm.add_child(tro)
	var tsp := Control.new()
	tsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ign(tsp)
	tro.add_child(tsp)
	_rec = HorrorUI.rec("● REC")
	_rec.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tro.add_child(_rec)

	_root.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			close())


func open(title: String, body: String, meta := "ARQUIVO CONFIDENCIAL  ·  T.U.R.") -> void:
	# Decisão 5-A (19/12): páginas fixas com A/D (e ←/→) quando o texto não
	# cabe na carta/coluna; papel curto continua em página única.
	_title_base = title.to_upper()
	_meta_base = meta
	var vs := get_viewport().get_visible_rect().size
	_holder.custom_minimum_size = Vector2(minf(760.0, vs.x * 0.42), minf(900.0, vs.y - 96.0))
	_enquadra()
	_pages = [body]
	_page = 0
	visible = true
	_active = true
	_show_page(0)
	Audio.play_sfx("paper", -10.0)


func _show_page(idx: int) -> void:
	_page = clampi(idx, 0, maxi(0, _pages.size() - 1))
	var page_text: String = str(_pages[_page]) if not _pages.is_empty() else ""
	_title.text = _title_base
	_meta.text = _meta_base
	_meta_line.text = _meta_base.to_lower()
	_transcript.add_theme_font_size_override("font_size", 34)
	_transcript.text = "“" + page_text + "”"
	_body.add_theme_font_size_override("font_size", 26)
	_body.text = page_text
	# mede com o texto INTEIRO visível: get_line_count() só conta as linhas já
	# reveladas (visible_ratio), e durante o reveal o texto parecia caber no 26.
	_body.visible_ratio = 1.0
	_hint.modulate.a = 1.0
	if _rec != null:
		_rec.visible = true
	_refresh_pager()
	_fit_seq += 1
	_fit_pending = true
	_fit_and_reveal(page_text, _fit_seq)


func _refresh_pager() -> void:
	if _page_lbl == null:
		return
	_page_lbl.visible = _pages.size() > 1
	_page_lbl.text = "%d / %d" % [_page + 1, maxi(1, _pages.size())]


func _turn_page(d: int) -> void:
	if not _active or _pages.size() <= 1:
		return
	var np := clampi(_page + d, 0, _pages.size() - 1)
	if np == _page:
		return
	Audio.play_sfx("paper", -24.0)
	_show_page(np)


## Diminui a fonte do corpo (26 → 14) até o texto inteiro caber na carta;
## leitura é direta (sem typewriter / visible_ratio em 1.0 o tempo todo).
func _fit_and_reveal(_body_text: String, seq: int) -> void:
	# Decisão 5-A: fonte-base (corpo 26 / transcrição 34, como o mockup). Se o
	# texto não cabe, vira PÁGINAS FIXAS em vez de encolher a letra; só uma
	# página já dividida que ainda estoure cai no encolhimento de segurança.
	await get_tree().process_frame
	await get_tree().process_frame
	if not _active or seq != _fit_seq:
		return
	_body.visible_ratio = 1.0
	if _page_overflow():
		if _pages.size() == 1:
			_paginate_current()
			return
		await _fit_step(26, seq)
		if not _active or seq != _fit_seq:
			return
		await _fit_transcript_stack(seq)
		if not _active or seq != _fit_seq:
			return
		_fit_pending = false
		return
	_fit_pending = false


## True se o texto da página ainda passa da carta ou da coluna na fonte-base
## (aí a página é dividida em páginas fixas — decisão 5-A).
func _page_overflow() -> bool:
	var need_b := float(_body.get_line_count()) * float(_body.get_line_height()) + 2.0
	var need_t := float(_transcript.get_line_count()) * float(_transcript.get_line_height()) + 4.0
	return need_b > _body_room() + 2.0 or need_t > _transcript.size.y + 3.0


func _paginate_current() -> void:
	var page_text: String = str(_pages[0]) if not _pages.is_empty() else ""
	if page_text.strip_edges() == "":
		_fit_pending = false
		return
	var ratio_b := _body_room() / maxf(1.0, float(_body.get_line_count()) * float(_body.get_line_height()))
	var ratio_t := _transcript.size.y / maxf(1.0, float(_transcript.get_line_count()) * float(_transcript.get_line_height()) + 4.0)
	var ratio := clampf(minf(ratio_b, ratio_t) * 0.84, 0.06, 0.9)
	var budget := maxi(60, int(float(page_text.length()) * ratio))
	_pages = _split_pages(page_text, budget)
	_show_page(0)


## Divide o texto em páginas por parágrafo/linha/palavra respeitando o
## orçamento de caracteres (páginas fixas; A/D ou ←/→ viram a página).
func _split_pages(text: String, budget: int) -> Array[String]:
	var out: Array[String] = []
	var rest := text.strip_edges()
	while rest.length() > budget:
		var cut := rest.rfind("\n\n", budget)
		if cut < int(budget * 0.4):
			cut = rest.rfind("\n", budget)
		if cut < int(budget * 0.4):
			cut = rest.rfind(" ", budget)
		if cut <= 0:
			cut = budget
		var head := rest.substr(0, cut).strip_edges()
		if head != "":
			out.append(head)
		rest = rest.substr(cut).strip_edges()
	if rest != "":
		out.append(rest)
	if out.is_empty():
		out.append(text)
	return out


## Reduz a transcrição (34 → 16 px) até o texto inteiro caber na coluna.
func _fit_transcript_stack(seq: int) -> void:
	var sz := 34
	while sz >= 16:
		if not _active or seq != _fit_seq:
			return
		_transcript.add_theme_font_size_override("font_size", sz)
		await get_tree().process_frame
		if not _active or seq != _fit_seq:
			return
		var needed := float(_transcript.get_line_count()) * float(_transcript.get_line_height()) + 4.0
		if needed <= _transcript.size.y + 2.0 or sz == 16:
			return
		sz -= 1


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


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _rec != null:
		_rec.modulate.a = 1.0 if fmod(_t, 1.0) < 0.5 else 0.35


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_A or k == KEY_LEFT:
			_turn_page(-1)
			get_viewport().set_input_as_handled()
			return
		if k == KEY_D or k == KEY_RIGHT:
			_turn_page(1)
			get_viewport().set_input_as_handled()
			return
		if k == KEY_ESCAPE or k == KEY_E or k == KEY_ENTER or k == KEY_SPACE:
			close()
			get_viewport().set_input_as_handled()


func _special() -> Font:
	return FoundFootageUI.font_label()
