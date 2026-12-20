class_name AsFitasJournal
extends CanvasLayer
## Diário de missões v6 (reforma de 20/12/2026, Fase 3) — aberto em [J].
##
## Duas colunas: à esquerda a CADEIA de missões (feita / atual / opcional, em
## seções por lugar; as futuras só aparecem como "+ N a descobrir", sem
## spoiler); à direita o DETALHE da selecionada — título, andar/sala, passos,
## dicas sob demanda (3 níveis, gravadas na run) — e, embaixo, PISTAS,
## SUSPEITAS e a FITA 01 como barra de progresso. Fonte única: missions.gd.
##
## Teclas: [J]/[Esc]/[Backspace] fecham · [↑]/[↓] (ou W/S) escolhem a
## missão · [Enter]/[Espaço] pedem a próxima dica. O main cuida do _modal e do
## mouse_mode ao fechar (sinal `closed`, igual ao inventário/mapa).

signal closed

const Missions := preload("res://scripts/missions.gd")
const F_CINZEL := preload("res://assets/fonts/Cinzel.ttf")
const F_CORMORANT := preload("res://assets/fonts/CormorantGaramond.ttf")
const F_CORMORANT_I := preload("res://assets/fonts/CormorantGaramond-Italic.ttf")
const F_MONO := preload("res://assets/fonts/IBMPlexMono-Regular.ttf")
const PAPER := Color(0.88, 0.84, 0.74)
const MUTED := Color(0.62, 0.58, 0.51)
const AMBER := Color(0.95, 0.72, 0.32)
const BLOOD := Color(0.78, 0.16, 0.12)
const REC := Color(0.86, 0.14, 0.10)

var _active := false
var _root: Control
var _content: VBoxContainer          # pistas / suspeitas / fita (coluna direita, embaixo)
var _objective: Label                # título da missão selecionada
var _counts: Label
var _question: Label
var _margin: MarginContainer
var _list: VBoxContainer             # coluna esquerda
var _list_scroll: ScrollContainer
var _detail_scroll: ScrollContainer
var _detail: VBoxContainer           # coluna direita (cabeçalho, passos, dicas)
var _where: Label
var _hint_btn: Button
var _sel_id := ""
var _rows: Dictionary = {}           # id -> _Row
var _order: Array = []               # ids navegáveis, na ordem da lista
var _scale := 1.0


func _ready() -> void:
	layer = 124
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_apply_margins)
	if not Game.settings_changed.is_connected(_apply_margins):
		Game.settings_changed.connect(_apply_margins)


func _osd() -> float:
	return clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)


func _apply_margins() -> void:
	if _margin == null:
		return
	var s := _osd()
	var mx := int(96.0 * s)
	var my := int(56.0 * s)
	_margin.add_theme_constant_override("margin_left", mx)
	_margin.add_theme_constant_override("margin_right", mx)
	_margin.add_theme_constant_override("margin_top", my)
	_margin.add_theme_constant_override("margin_bottom", my)


func _fs(base: int) -> int:
	return int(round(float(base) * _scale))


func _mk_label(text: String, font: Font, size: int, color: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.custom_minimum_size.x = 120
	return l


func _build() -> void:
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_scale = _osd()
	_rows.clear()
	_order.clear()
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var bg := ColorRect.new()
	bg.color = Color(0.012, 0.013, 0.017, 0.95)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(bg)
	# brilho frio da TV atrás do painel (mesmo motivo visual da GUI v5)
	var tv := ColorRect.new()
	tv.color = Color(0.08, 0.11, 0.16, 0.28)
	tv.set_anchors_preset(Control.PRESET_FULL_RECT)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tv)

	_margin = MarginContainer.new()
	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_margin)
	_apply_margins()

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", int(6 * _scale))
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(col)

	# ---- cabeçalho
	var header := HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(header)
	header.add_child(_mk_label("DIÁRIO DE MISSÕES", F_CINZEL, 38, PAPER))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(spacer)
	header.add_child(_mk_label("● REC", F_MONO, 16, REC))
	col.add_child(_mk_label("A NOITE DE CARLITO  ·  13 DE DEZEMBRO  ·  FITA 01  ·  T.U.R. / KALI-OS", F_MONO, 14, MUTED))
	var sep := ColorRect.new()
	sep.color = Color(0.56, 0.14, 0.11, 0.65)
	sep.custom_minimum_size = Vector2(0, 1)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(sep)

	# ---- pergunta
	var qrow := HBoxContainer.new()
	qrow.add_theme_constant_override("separation", int(14 * _scale))
	qrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(qrow)
	var qtag := _mk_label("PERGUNTA", F_MONO, 15, AMBER)
	qtag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	qrow.add_child(qtag)
	_question = _mk_label(Game.main_question(), F_CORMORANT, 28, PAPER, true)
	qrow.add_child(_question)

	# ---- duas colunas
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", int(28 * _scale))
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(cols)

	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 400.0 * _scale
	left.size_flags_stretch_ratio = 0.9
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cols.add_child(left)
	_list_scroll = ScrollContainer.new()
	_list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	left.add_child(_list_scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", int(2 * _scale))
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list_scroll.add_child(_list)

	var vsep := ColorRect.new()
	vsep.color = Color(1, 1, 1, 0.07)
	vsep.custom_minimum_size = Vector2(1, 0)
	vsep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cols.add_child(vsep)

	_detail_scroll = ScrollContainer.new()
	_detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_scroll.size_flags_stretch_ratio = 1.2
	_detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_detail_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	cols.add_child(_detail_scroll)
	_detail = VBoxContainer.new()
	_detail.add_theme_constant_override("separation", int(8 * _scale))
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail_scroll.add_child(_detail)

	# ---- rodapé
	var foot := ColorRect.new()
	foot.color = Color(1, 1, 1, 0.08)
	foot.custom_minimum_size = Vector2(0, 1)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	_counts = _mk_label("", F_MONO, 14, MUTED)
	col.add_child(_counts)
	# As teclas vêm do InputMap (Game.key_label): remapear em Opções atualiza a dica.
	col.add_child(_mk_label("[%s] / [Esc] fechar   ·   [↑] [↓] missões   ·   [Enter] dica   ·   [%s] mapa   ·   [%s] inventário   ·   [R] rebobinar" % [Game.key_label("journal", "J"), Game.key_label("map", "M"), Game.key_label("inventory", "TAB")], F_MONO, 14, MUTED))


# ------------------------------------------------------------------ conteúdo

func _section_head(text: String) -> Label:
	var l := _mk_label(text, F_MONO, 14, AMBER)
	l.add_theme_constant_override("line_spacing", 0)
	return l


func _refresh() -> void:
	_build_list()
	_build_detail()
	_counts.text = "PISTAS %d   ·   SUSPEITAS %d   ·   MISSÕES %d/%d   ·   FITA 01 %d/7" % [
		Game.get_clues("pista").size(), Game.get_clues("suspeita").size(),
		Missions.done_main(), Missions.total_main(), Game.fita01_unlocked_count()]
	_question.text = Game.main_question()


func _build_list() -> void:
	for c in _list.get_children():
		c.queue_free()
	_rows.clear()
	_order.clear()
	var v: Dictionary = Missions.view()
	var rows: Array = v["rows"]
	var head := _mk_label("MISSÕES  %d/%d" % [int(v["done"]), int(v["total"])], F_MONO, 15, AMBER)
	_list.add_child(head)
	var gap := Control.new()
	gap.custom_minimum_size.y = 4.0 * _scale
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_child(gap)
	var last_section := ""
	var active_id := ""
	for r in rows:
		var d: Dictionary = r
		if str(d["section"]) != last_section:
			last_section = str(d["section"])
			var sh := _mk_label(last_section, F_MONO, 13, MUTED)
			sh.custom_minimum_size.y = 22.0 * _scale
			sh.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			_list.add_child(sh)
		var st := str(d["state"])
		var shown := str(d["title"]) + ("" if str(d["progress"]) == "" else "   " + str(d["progress"]))
		if bool(d["optional"]):
			shown = str(d["title"]) + "   (opcional)"
		var lcol: Color = PAPER if st == "active" else (MUTED if st == "done" else Color(0.74, 0.70, 0.62))
		var row := _Row.new()
		row.setup(d, _scale, _mk_label(shown, F_CORMORANT, 24, lcol, true))
		row.picked.connect(_select)
		_list.add_child(row)
		_rows[str(d["id"])] = row
		_order.append(str(d["id"]))
		if str(d["state"]) == "active" and active_id == "":
			active_id = str(d["id"])
	if int(v["upcoming"]) > 0:
		var more := _mk_label("+ %d a descobrir" % int(v["upcoming"]), F_CORMORANT_I, 24, MUTED)
		more.custom_minimum_size.y = 34.0 * _scale
		more.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_list.add_child(more)
	if _sel_id == "" or not _rows.has(_sel_id):
		_sel_id = active_id if active_id != "" else (str(_order[_order.size() - 1]) if not _order.is_empty() else "")
	_mark_selected()


func _mark_selected() -> void:
	for k in _rows.keys():
		(_rows[k] as _Row).set_selected(str(k) == _sel_id)


func _select(id: String) -> void:
	if not _rows.has(id) or id == _sel_id:
		return
	_sel_id = id
	_mark_selected()
	_build_detail()
	Audio.play_sfx("paper", -26.0)


func _row_view(id: String) -> Dictionary:
	for r in (Missions.view()["rows"] as Array):
		if str((r as Dictionary)["id"]) == id:
			return r
	return {}


func _build_detail() -> void:
	for c in _detail.get_children():
		c.queue_free()
	_objective = null
	_where = null
	_hint_btn = null
	var d := _row_view(_sel_id)
	if d.is_empty():
		_objective = _mk_label("A noite acabou. Não há mais o que fazer aqui.", F_CORMORANT_I, 30, PAPER, true)
		_detail.add_child(_objective)
	else:
		var state := str(d["state"])
		var tag := "OBJETIVO ATUAL" if state == "active" else ("FEITA" if state == "done" else "OPCIONAL")
		_detail.add_child(_mk_label(tag, F_MONO, 15, AMBER if state == "active" else MUTED))
		_objective = _mk_label(str(d["title"]), F_CORMORANT, 32, PAPER, true)
		_detail.add_child(_objective)
		if str(d["where"]) != "":
			_where = _mk_label(str(d["where"]), F_MONO, 15, MUTED)
			_detail.add_child(_where)
		var steps: Array = d["steps"]
		if not steps.is_empty():
			var sbox := VBoxContainer.new()
			sbox.add_theme_constant_override("separation", int(2 * _scale))
			sbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_detail.add_child(sbox)
			for st in steps:
				var srow := HBoxContainer.new()
				srow.add_theme_constant_override("separation", int(8 * _scale))
				srow.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var mk := _Mark.new()
				mk.state = "done" if bool(st["done"]) else "open"
				mk.custom_minimum_size = Vector2(20, 22) * _scale
				srow.add_child(mk)
				srow.add_child(_mk_label(str(st["label"]), F_CORMORANT, 25, PAPER if bool(st["done"]) else MUTED))
				sbox.add_child(srow)
		# ---- dicas sob demanda
		var lvl := int(d["hint_level"])
		var hints: Array = d["hints"]
		if state == "active" or lvl > 0:
			_detail.add_child(_mk_label("DICAS", F_MONO, 15, AMBER))
			for i in range(hints.size()):
				_detail.add_child(_mk_label("%d.  %s" % [i + 1, str(hints[i])], F_CORMORANT_I, 25, Color(0.82, 0.78, 0.70), true))
			if state == "active":
				_hint_btn = Button.new()
				_hint_btn.flat = true
				_hint_btn.focus_mode = Control.FOCUS_NONE
				_hint_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
				_hint_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				_hint_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				_hint_btn.add_theme_font_override("font", F_MONO)
				_hint_btn.add_theme_font_size_override("font_size", _fs(16))
				_hint_btn.add_theme_color_override("font_color", AMBER)
				_hint_btn.add_theme_color_override("font_hover_color", PAPER)
				_hint_btn.add_theme_color_override("font_disabled_color", MUTED)
				var empty := StyleBoxEmpty.new()
				for sn in ["normal", "hover", "pressed", "focus", "disabled"]:
					_hint_btn.add_theme_stylebox_override(sn, empty)
				if lvl >= Missions.MAX_HINT:
					_hint_btn.text = "SEM MAIS DICAS"
					_hint_btn.disabled = true
				else:
					_hint_btn.text = "[ENTER]  PEDIR %s DICA  (%d/%d)" % ["A PRIMEIRA" if lvl == 0 else "OUTRA", lvl, Missions.MAX_HINT]
				_hint_btn.pressed.connect(_ask_hint)
				_detail.add_child(_hint_btn)
	# ---- pistas / suspeitas / fita
	var rule := ColorRect.new()
	rule.color = Color(1, 1, 1, 0.07)
	rule.custom_minimum_size = Vector2(0, 1)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail.add_child(rule)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", int(8 * _scale))
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail.add_child(_content)
	_fill_content()


func _ask_hint() -> void:
	if _sel_id == "":
		return
	var txt := Missions.reveal_hint(_sel_id)
	if txt == "":
		return
	Audio.play_sfx("page_turn", -24.0)
	_build_detail()


func _add_section(title: String, color: Color, items: Array, empty_text: String) -> void:
	_content.add_child(_mk_label(title, F_MONO, 15, color))
	if items.is_empty():
		if empty_text != "":
			_content.add_child(_mk_label(empty_text, F_CORMORANT_I, 23, MUTED, true))
		return
	for it in items:
		_content.add_child(_mk_label("·  " + str(it), F_CORMORANT, 25, PAPER, true))


func _fill_content() -> void:
	var clues := Game.get_clues("pista")
	var sus := Game.get_clues("suspeita")
	var pistas: Array = []
	for c in clues:
		var target := str(c.get("target", ""))
		var suffix := "  → " + target if target != "" else ""
		pistas.append(str(c.get("text", "")) + suffix)
	var suspeitas: Array = []
	for c in sus:
		suspeitas.append(str(c.get("text", "")))
	_add_section("PISTAS", AMBER, pistas, "Nenhuma pista ainda. Explore as salas com [%s] e leia os papéis." % Game.key_label("interact", "E"))
	_add_section("SUSPEITAS", BLOOD, suspeitas, "Ainda sem suspeitas. Cruze duas pistas para formar uma.")
	# FITA 01: barra de 7 trechos + só os trechos já gravados (sem linhas de placeholder)
	var got := Game.fita01_unlocked_count()
	var frow := HBoxContainer.new()
	frow.add_theme_constant_override("separation", int(12 * _scale))
	frow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(frow)
	frow.add_child(_mk_label("FITA 01 · 7 TRECHOS", F_MONO, 15, AMBER))
	var bar := _Bar.new()
	bar.total = Game.FITA01_TRECHOS.size()
	bar.filled = got
	bar.custom_minimum_size = Vector2(150, 12) * _scale
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frow.add_child(bar)
	frow.add_child(_mk_label("%d/7" % got, F_MONO, 15, PAPER))
	for i in range(Game.FITA01_TRECHOS.size()):
		if Game.fita01_trecho_open(i):
			var tr: Dictionary = Game.FITA01_TRECHOS[i]
			_content.add_child(_mk_label("%d/7 · %s" % [int(tr.get("n", i + 1)), str(tr.get("text", ""))], F_CORMORANT, 23, Color(0.78, 0.74, 0.66), true))


# ------------------------------------------------------------------ ciclo

func open() -> void:
	if _active:
		return
	Game.sync_clues()
	_build()   # reconstrói com a escala de OSD atual
	_sel_id = ""
	_refresh()
	visible = true
	_active = true
	_root.focus_mode = Control.FOCUS_ALL
	_root.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Audio.play_sfx("page_turn", -22.0)
	call_deferred("_scroll_to_selected")


func _scroll_to_selected() -> void:
	if _rows.has(_sel_id) and is_instance_valid(_list_scroll):
		_list_scroll.ensure_control_visible(_rows[_sel_id] as Control)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	Audio.play_sfx("inventory_close", -14.0)
	closed.emit()


func is_active() -> bool:
	return _active


## Missão selecionada no detalhe (QA).
func selected_id() -> String:
	return _sel_id


func row_ids() -> Array:
	return _order.duplicate()


func row_control(id: String) -> Control:
	return _rows.get(id, null) as Control


func hint_button() -> Button:
	return _hint_btn


func _move_selection(step: int) -> void:
	if _order.is_empty():
		return
	var i := _order.find(_sel_id)
	i = clampi(i + step, 0, _order.size() - 1)
	_select(str(_order[i]))
	call_deferred("_scroll_to_selected")


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_ESCAPE or k == KEY_BACKSPACE or event.is_action_pressed("journal"):
			close()
			get_viewport().set_input_as_handled()
		elif k == KEY_UP or k == KEY_W:
			_move_selection(-1)
			get_viewport().set_input_as_handled()
		elif k == KEY_DOWN or k == KEY_S:
			_move_selection(1)
			get_viewport().set_input_as_handled()
		elif k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			if _hint_btn != null and not _hint_btn.disabled:
				_ask_hint()
			get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ peças

## Marcador vetorial (a fonte do jogo não tem ✓/▸): feita = visto, ativa =
## triângulo âmbar, aberta/opcional = anel.
class _Mark extends Control:
	var state := "open"

	func _init() -> void:
		custom_minimum_size = Vector2(22, 24)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.5 + 1.0)
		var u := minf(size.x, size.y) / 22.0
		match state:
			"done":
				draw_polyline(PackedVector2Array([c + Vector2(-6, 0) * u, c + Vector2(-2, 5) * u, c + Vector2(6, -6) * u]), Color(0.66, 0.63, 0.56), 2.2 * u, true)
			"active":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -7) * u, c + Vector2(6, 0) * u, c + Vector2(-5, 7) * u]), Color(0.95, 0.72, 0.32))
			_:
				draw_arc(c, 5.0 * u, 0.0, TAU, 20, Color(0.66, 0.63, 0.56), 1.6 * u, true)


## Barra de progresso da FITA 01 (7 trechos).
class _Bar extends Control:
	var total := 7
	var filled := 0

	func _draw() -> void:
		var gap := 3.0
		var w := (size.x - gap * float(total - 1)) / float(maxi(total, 1))
		for i in range(total):
			var r := Rect2(float(i) * (w + gap), 0.0, w, size.y)
			if i < filled:
				draw_rect(r, Color(0.86, 0.14, 0.10, 0.9))
			else:
				draw_rect(r, Color(1, 1, 1, 0.10))


## Linha da cadeia: marcador + título (quebra em 2 linhas) + clique para selecionar.
class _Row extends PanelContainer:
	signal picked(id: String)
	var mission_id := ""
	var _sel := false
	var _hover := false
	var _base := StyleBoxEmpty.new()
	var _on := StyleBoxFlat.new()
	var _hov := StyleBoxFlat.new()

	func setup(d: Dictionary, sc: float, lbl: Label) -> void:
		mission_id = str(d["id"])
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_on.bg_color = Color(1, 1, 1, 0.06)
		_on.border_color = Color(0.95, 0.72, 0.32, 0.95)
		_on.border_width_left = 3
		_on.content_margin_left = 6
		_on.content_margin_right = 6
		_on.content_margin_top = 3
		_on.content_margin_bottom = 3
		_hov.bg_color = Color(1, 1, 1, 0.075)
		_hov.border_color = Color(0.86, 0.84, 0.78, 0.55)
		_hov.border_width_left = 3
		_hov.content_margin_left = 6
		_hov.content_margin_right = 6
		_hov.content_margin_top = 3
		_hov.content_margin_bottom = 3
		_base.content_margin_left = 8
		_base.content_margin_right = 6
		_base.content_margin_top = 3
		_base.content_margin_bottom = 3
		add_theme_stylebox_override("panel", _base)
		mouse_entered.connect(_set_hover.bind(true))
		mouse_exited.connect(_set_hover.bind(false))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", int(8 * sc))
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(h)
		var mk := _Mark.new()
		var st := str(d["state"])
		mk.state = st
		mk.custom_minimum_size = Vector2(22, 24) * sc
		h.add_child(mk)
		h.add_child(lbl)
		gui_input.connect(_on_gui_input)

	func set_selected(on: bool) -> void:
		_sel = on
		_apply_style()

	func _set_hover(on: bool) -> void:
		_hover = on
		_apply_style()

	func _apply_style() -> void:
		add_theme_stylebox_override("panel", _on if _sel else (_hov if _hover else _base))

	func _on_gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				picked.emit(mission_id)
				accept_event()
