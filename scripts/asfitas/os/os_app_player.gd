extends HBoxContainer
## Reprodutor de fitas: ficha da FITA_01, botão Reproduzir e os pontos de
## restauração (o antigo "REBOBINAR").

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")
const OsIcon := preload("res://scripts/asfitas/os/os_icon.gd")

var shell: Node
var rewind_list: VBoxContainer
var play_button: Button
var _vals: Dictionary = {}
var _scroll: ScrollContainer


func setup(sh: Node) -> void:
	shell = sh
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 0)
	var mc := MarginContainer.new()
	mc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for m in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		mc.add_theme_constant_override(m, 26)
	add_child(mc)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 28)
	mc.add_child(row)
	# coluna da esquerda: cassete e botão
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 230.0
	left.add_theme_constant_override("separation", 18)
	row.add_child(left)
	var cc := CenterContainer.new()
	left.add_child(cc)
	var tape := OsIcon.new()
	tape.call("setup", "tape", 200.0)
	cc.add_child(tape)
	play_button = Button.new()
	play_button.text = "Reproduzir"
	play_button.custom_minimum_size.y = 46.0
	OsTheme.style_button(play_button, true, false, 16)
	play_button.pressed.connect(func() -> void: shell.call("_on_tape_pressed", 0))
	left.add_child(play_button)
	# coluna da direita: ficha e pontos de restauração
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 4)
	row.add_child(right)
	right.add_child(OsTheme.title_label("FITA_01", 30))
	var sub := OsTheme.label("Carlito Pascoal  ·  A Noite de Carlito", 14, OsTheme.DIM)
	sub.custom_minimum_size.y = 28.0
	right.add_child(sub)
	for k in [["estado", "Estado"], ["trechos", "Trechos gravados"], ["local", "Local salvo"], ["tempo", "Tempo de gravação"]]:
		var line := HBoxContainer.new()
		line.custom_minimum_size.y = 30.0
		var l := OsTheme.label(str(k[1]), 14, OsTheme.DIM)
		l.custom_minimum_size.x = 170.0
		line.add_child(l)
		var v := OsTheme.label("", 14, OsTheme.INK)
		line.add_child(v)
		right.add_child(line)
		var sep := ColorRect.new()
		sep.color = OsTheme.FAINT
		sep.custom_minimum_size.y = 1.0
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		right.add_child(sep)
		_vals[str(k[0])] = v
	var gap := Control.new()
	gap.custom_minimum_size.y = 14.0
	right.add_child(gap)
	var rhead := HBoxContainer.new()
	rhead.add_child(OsTheme.label("REBOBINAR", 12, OsTheme.DIM))
	var rsp := Control.new()
	rsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rsp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rhead.add_child(rsp)
	rhead.add_child(OsTheme.label("[↑↓] SELECIONA  ·  [ENTER] REBOBINAR", 12, OsTheme.DIM))
	right.add_child(rhead)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.custom_minimum_size.y = 150.0
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(_scroll)
	rewind_list = VBoxContainer.new()
	rewind_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rewind_list.add_theme_constant_override("separation", 6)
	_scroll.add_child(rewind_list)
	refresh()
	play_button.call_deferred("grab_focus")


func refresh() -> void:
	var done := bool(shell.call("tape01_done"))
	(_vals["estado"] as Label).text = "vista" if done else "pronta para reproduzir"
	(_vals["trechos"] as Label).text = "%d / 7" % Game.fita01_unlocked_count()
	var loc := str(Game.get_flag("location", ""))
	(_vals["local"] as Label).text = str(Game.ROOM_NAMES.get(loc, loc.to_upper())) if loc != "" else "—"
	var pt := float(Game.run.get("playtime", 0.0))
	(_vals["tempo"] as Label).text = Game.playtime_text() if pt > 0.0 else "—"
	_rebuild_rewind()


func _fmt(seconds: float) -> String:
	var total := int(maxf(0.0, seconds))
	return "%02d:%02d" % [floori(float(total) / 60.0), total % 60]


func _rebuild_rewind() -> void:
	for c in rewind_list.get_children():
		rewind_list.remove_child(c)
		c.queue_free()
	var saves: Array = Game.get_run_saves()
	if saves.is_empty():
		var e := OsTheme.label("NENHUM PONTO DE REBOBINAR AINDA — O JOGO SALVA AO CONCLUIR OBJETIVOS", 13, OsTheme.DIM)
		e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		e.custom_minimum_size = Vector2(380.0, 40.0)
		e.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rewind_list.add_child(e)
		return
	for i in range(saves.size()):
		var entry: Variant = saves[i]
		if not (entry is Dictionary):
			continue
		var d: Dictionary = entry
		var save_index := int(d.get("index", i))
		var label := str(d.get("label", "OBJETIVO CONCLUÍDO")).strip_edges()
		if label == "":
			label = "OBJETIVO CONCLUÍDO"
		var objective := str(d.get("objective", "")).strip_edges()
		var line := "%02d — %s" % [i + 1, label]
		if objective != "":
			line += "  ·  " + objective
		line += "  (%s)" % _fmt(float(d.get("playtime", 0.0)))
		var b := Button.new()
		b.text = line
		b.tooltip_text = "%s\nREBOBINAR PARA ESTE PONTO  (%s)" % [line, _fmt(float(d.get("playtime", 0.0)))]
		b.custom_minimum_size = Vector2(0, 34)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		OsTheme.style_button(b, false, false, 13)
		b.pressed.connect(func() -> void: shell.call("_on_rewind_pressed", save_index))
		rewind_list.add_child(b)


func rewind_count() -> int:
	var n := 0
	for c in rewind_list.get_children():
		if c is Button:
			n += 1
	return n
