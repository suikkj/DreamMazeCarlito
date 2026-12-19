class_name AsFitasJournal
extends CanvasLayer
## Tela nova (C1 — missões por descoberta): o "Diário de missões" aberto em [J].
## Mostra a PERGUNTA que move o capítulo, o OBJETIVO atual, as PISTAS achadas
## (flags do mundo) e as SUSPEITAS derivadas — em camadas, não mais uma fila de
## ordens. Fecha em [J]/[Esc]/[Backspace]/[Tab]; o main cuida do _modal e do
## mouse_mode ao fechar (sinal `closed`, igual ao inventário/mapa).

signal closed

const F_CINZEL := preload("res://assets/fonts/Cinzel.ttf")
const F_CORMORANT := preload("res://assets/fonts/CormorantGaramond.ttf")
const F_CORMORANT_I := preload("res://assets/fonts/CormorantGaramond-Italic.ttf")
const F_MONO := preload("res://assets/fonts/IBMPlexMono-Regular.ttf")
const PAPER := Color(0.88, 0.84, 0.74)
const MUTED := Color(0.55, 0.51, 0.45)
const AMBER := Color(0.95, 0.72, 0.32)
const BLOOD := Color(0.78, 0.16, 0.12)
const REC := Color(0.86, 0.14, 0.10)

var _active := false
var _root: Control
var _content: VBoxContainer
var _objective: Label
var _counts: Label
var _question: Label
var _margin: MarginContainer


func _ready() -> void:
	layer = 124
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_apply_margins)
	if not Game.settings_changed.is_connected(_apply_margins):
		Game.settings_changed.connect(_apply_margins)


func _apply_margins() -> void:
	if _margin == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	var mx := int(96.0 * s)
	var my := int(64.0 * s)
	_margin.add_theme_constant_override("margin_left", mx)
	_margin.add_theme_constant_override("margin_right", mx)
	_margin.add_theme_constant_override("margin_top", my)
	_margin.add_theme_constant_override("margin_bottom", my)


func _mk_label(text: String, font: Font, size: int, color: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var bg := ColorRect.new()
	bg.color = Color(0.012, 0.013, 0.017, 0.94)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(bg)

	# brilho frio da TV atrás do painel (mesmo motivo visual da GUI v5)
	var tv := ColorRect.new()
	tv.color = Color(0.08, 0.11, 0.16, 0.30)
	tv.set_anchors_preset(Control.PRESET_FULL_RECT)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tv)

	_margin = MarginContainer.new()
	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_margin)
	_apply_margins()

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(col)

	var header := HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(header)
	var title := _mk_label("DIÁRIO DE MISSÕES", F_CINZEL, 40, PAPER)
	header.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	header.add_child(_mk_label("● REC", F_MONO, 16, REC))
	var sub := _mk_label("A NOITE DE CARLITO  ·  13 DE DEZEMBRO  ·  FITA 01  ·  T.U.R. / KALI-OS", F_MONO, 14, MUTED)
	col.add_child(sub)
	var sep := ColorRect.new()
	sep.color = Color(0.56, 0.14, 0.11, 0.65)
	sep.custom_minimum_size = Vector2(0, 1)
	col.add_child(sep)

	# pergunta/gancho
	col.add_child(_mk_label("PERGUNTA", F_MONO, 15, AMBER))
	_question = _mk_label(Game.main_question(), F_CORMORANT, 32, PAPER, true)
	col.add_child(_question)

	# objetivo atual
	col.add_child(_mk_label("OBJETIVO ATUAL", F_MONO, 15, AMBER))
	_objective = _mk_label("", F_CORMORANT_I, 28, Color(0.82, 0.78, 0.70), true)
	col.add_child(_objective)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_child(scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 10)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(_content)

	var foot := ColorRect.new()
	foot.color = Color(1, 1, 1, 0.08)
	foot.custom_minimum_size = Vector2(0, 1)
	col.add_child(foot)
	_counts = _mk_label("", F_MONO, 14, MUTED)
	col.add_child(_counts)
	col.add_child(_mk_label("[J] / [Esc] fechar   ·   [Tab] mapa   ·   [I] inventário   ·   [R] rebobinar", F_MONO, 14, MUTED))


func _add_section(title: String, color: Color, items: Array, empty_text: String) -> void:
	var head := _mk_label(title, F_MONO, 15, color)
	_content.add_child(head)
	if items.is_empty():
		_content.add_child(_mk_label(empty_text, F_CORMORANT_I, 24, Color(0.52, 0.49, 0.44), true))
	else:
		for it in items:
			_content.add_child(_mk_label("—  " + str(it), F_CORMORANT, 26, PAPER, true))


func _refresh() -> void:
	for c in _content.get_children():
		c.queue_free()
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
	var fita_items: Array = []
	for i in range(Game.FITA01_TRECHOS.size()):
		var tr: Dictionary = Game.FITA01_TRECHOS[i]
		if Game.fita01_trecho_open(i):
			fita_items.append("📼 %d/7 — %s" % [int(tr.get("n", i + 1)), str(tr.get("text", ""))])
		else:
			fita_items.append("%d/7 — ▒▒▒▒▒▒▒  (sem gravação)" % int(tr.get("n", i + 1)))
	_add_section("FITA 01 — 7 TRECHOS", AMBER, fita_items, "")
	_add_section("PISTAS", AMBER, pistas, "Nenhuma pista ainda. Explore as salas com [E] e leia os papéis.")
	_add_section("SUSPEITAS", BLOOD, suspeitas, "Ainda sem suspeitas. Cruze duas pistas para formar uma.")
	var log := Game.get_objectives()
	var hist: Array = []
	if log is Array:
		var start := maxi(0, log.size() - 4)
		for i in range(start, log.size()):
			var e: Dictionary = log[i]
			hist.append("%s  (passo %d)" % [str(e.get("objective", "")), int(e.get("step", 0))])
	_add_section("HISTÓRICO DO OBJETIVO", MUTED, hist, "Sem histórico ainda.")
	_question.text = Game.main_question()
	_objective.text = Game.current_objective()
	_counts.text = "PISTAS %d   ·   SUSPEITAS %d   ·   NOTAS %d   ·   PASSOS SALVOS %d" % [clues.size(), sus.size(), (Game.run.get("notes", []) as Array).size() if Game.run.get("notes", []) is Array else 0, (Game.run.get("run_saves", []) as Array).size() if Game.run.get("run_saves", []) is Array else 0]
	_counts.text += "   ·   FITA 01 %d/7" % Game.fita01_unlocked_count()


func open() -> void:
	if _active:
		return
	Game.sync_clues()
	_refresh()
	visible = true
	_active = true
	_root.focus_mode = Control.FOCUS_ALL
	_root.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Audio.play_sfx("page_turn", -22.0)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	Audio.play_sfx("inventory_close", -14.0)
	closed.emit()


func is_active() -> bool:
	return _active


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_ESCAPE or k == KEY_BACKSPACE or k == KEY_TAB or k == KEY_J:
			close()
			get_viewport().set_input_as_handled()
