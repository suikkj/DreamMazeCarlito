class_name AsFitasOptions
extends CanvasLayer
## Opções — GUI v6 "fita de venda" (reforma 20/12/2026). Tela com moldura (UiPanel),
## título Cinzel 54, lista ROLÁVEL de linhas em Cormorant 32 + widgets de verdade:
##   • kind "bar"     → UiSlider (medidor de 12 células) + valor em %
##   • kind "range"   → UiSlider (trilho + cursor) + valor "1,0×"
##   • kind "choice"  → UiChoice (‹ valor ›) clicável nas setas
##   • kind "toggle"  → UiToggle + "ligado/desligado"
##   • kind "section" → rótulo de seção (não focável)
##   • kind "action"  → botão de ação (seta à direita; Enter/clique dispara)
##   • kind "keybind" → tecla atual do InputMap; Enter/clique entra em "escutar tecla"
## `_descs` continua sendo o contrato de dados (mesmas chaves), agora com seções/ações/teclas.
## Teclado: ↑↓ seleciona (pulando seções), ←→ ajusta, Enter/Espaço ativa, Esc volta.
## Mouse: hover acende o botão, clique seleciona/ajusta, roda rola a lista, arrasta slider.
## API/QA: `_descs`, `_rows` (par por desc; null em seção), `_values`, `_widgets`,
## `_selected`, `_margin`, `_scroll`, `_style()`, `_adjust(i, dir)`, `_value_text(i)`,
## `_selectable_count()`, `open()`, `close()`, `closed`, `action_requested`,
## `keybind_changed`.

signal closed
signal action_requested(id: String)
signal keybind_changed(action: String, keycode: int)

var _root: Control
var _margin: MarginContainer
var _panel: UiPanel
var _scroll: ScrollContainer
var _list: VBoxContainer
var _help_lbl: Label
var _pos_lbl: Label
var _rows: Array[Control] = []
var _values: Array[Label] = []
var _widgets: Array[Control] = []
var _selected := 0
var _descs: Array[Dictionary] = []
var _listening := -1
var _listening_saved := ""


func _ready() -> void:
	layer = 150
	process_mode = Node.PROCESS_MODE_ALWAYS
	_descs = [
		{"key": "master", "kind": "bar", "label": "volume geral"},
		{"key": "music", "kind": "bar", "label": "música"},
		{"key": "sfx", "kind": "bar", "label": "sfx"},
		{"key": "sensitivity", "kind": "range", "label": "sensibilidade do mouse", "min": 0.2, "max": 2.5, "step": 0.1},
		{"key": "osd_scale", "kind": "choice", "label": "escala de osd", "choices": [1.0, 1.25, 1.5], "names": ["100%", "125%", "150%"]},
		{"key": "objetivo_hud", "kind": "choice", "label": "objetivo na tela", "choices": [0.0, 1.0, 2.0], "names": ["SEMPRE", "AO MUDAR", "NUNCA"]},
		{"key": "legendas", "kind": "toggle", "label": "legendas"},
		{"key": "osd_legivel", "kind": "toggle", "label": "osd legível"},
		{"key": "fotossensibilidade", "kind": "toggle", "label": "fotossensibilidade"},
		{"key": "reduzir_vhs", "kind": "toggle", "label": "reduzir vhs"},
		{"key": "moldura_43", "kind": "toggle", "label": "moldura 4:3 original"},
		{"key": "discord_presence", "kind": "toggle", "label": "presença no discord"},
	]
	_build()
	visible = false
	get_viewport().size_changed.connect(_apply_margins)
	if not Game.settings_changed.is_connected(_refresh):
		Game.settings_changed.connect(_refresh)


func _apply_margins() -> void:
	if _margin == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	var mx := int(96.0 * s)
	_margin.add_theme_constant_override("margin_left", mx)
	_margin.add_theme_constant_override("margin_right", mx)
	_margin.add_theme_constant_override("margin_top", int(54.0 * s))
	_margin.add_theme_constant_override("margin_bottom", int(54.0 * s))


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	# fundo escuro + vinheta + degradê lateral (a sala escura continua; o menu agora tem corpo)
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.014, 0.013, 0.012, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)
	var vig := HorrorUI.vignette(Vector2(0.60, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)
	var side := HorrorUI.side_gradient()
	side.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(side)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_margin)
	_apply_margins()

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(col)

	# ---- cabeçalho: título + indicador de fita
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 22)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	var ttl := HorrorUI.title("Opções", 54)
	ttl.name = "TituloOpcoesV5"
	top.add_child(ttl)
	var top_space := Control.new()
	top_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(top_space)
	var tag := HorrorUI.mono("● REC   fita 01 · ajustes", 15, HorrorUI.DIM)
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(tag)

	var gap := Control.new()
	gap.custom_minimum_size.y = 20
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)

	# ---- painel com a lista rolável + coluna de ajuda
	_panel = UiKit.panel({"bg": Color(0.045, 0.043, 0.038, 0.82), "border": Color(UiKit.INK, 0.22),
		"pad_x": 24, "pad_y": 20, "bracket_len": 16})
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_panel)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 22)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(body)

	_scroll = ScrollContainer.new()
	_scroll.name = "ListaRolavel"
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.follow_focus = true
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	body.add_child(_scroll)

	_list = VBoxContainer.new()
	_list.name = "Linhas"
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.add_child(_list)
	_build_rows()

	var help := UiPanel.new()
	help.configure({"bg": Color(0.030, 0.029, 0.026, 0.55), "border": Color(UiKit.INK, 0.12),
		"pad_x": 18, "pad_y": 16, "brackets": false})
	help.custom_minimum_size = Vector2(230, 0)
	help.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(help)
	var hcol := VBoxContainer.new()
	hcol.add_theme_constant_override("separation", 10)
	hcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	help.add_child(hcol)
	hcol.add_child(UiKit.section("ajuda", false))
	_help_lbl = Label.new()
	_help_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help_lbl.add_theme_font_override("font", HorrorUI.font_italic())
	_help_lbl.add_theme_font_size_override("font_size", 24)
	_help_lbl.add_theme_color_override("font_color", Color(UiKit.INK, 0.78))
	_help_lbl.add_theme_constant_override("line_spacing", 4)
	_help_lbl.custom_minimum_size = Vector2(190, 0)
	_help_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hcol.add_child(_help_lbl)
	var hsp := Control.new()
	hsp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hsp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hcol.add_child(hsp)
	_pos_lbl = HorrorUI.mono("", 15, HorrorUI.DIM)
	hcol.add_child(_pos_lbl)

	var gap2 := Control.new()
	gap2.custom_minimum_size.y = 16
	gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap2)

	var hints := HorrorUI.key_hints(["↑↓", "selecionar", "←→", "ajustar", "Enter", "ativar", "Esc", "voltar"])
	col.add_child(hints)


func _build_rows() -> void:
	_rows.clear()
	_values.clear()
	_widgets.clear()
	for i in _descs.size():
		var d: Dictionary = _descs[i]
		var kind := str(d.get("kind", "toggle"))
		if kind == "section":
			var sec := UiKit.section(str(d.get("label", "")))
			sec.custom_minimum_size.y = 30
			if _list.get_child_count() > 0:
				var pre := Control.new()
				pre.custom_minimum_size.y = 8
				pre.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_list.add_child(pre)
			_list.add_child(sec)
			_rows.append(null)
			_values.append(null)
			_widgets.append(null)
			continue
		var row := HBoxContainer.new()
		row.name = "Linha_%s" % str(d.get("key", str(i)))
		row.add_theme_constant_override("separation", 14)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.custom_minimum_size.y = 52
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_list.add_child(row)

		var b := UiKit.button(str(d.get("label", "")), "opt", 32)
		b.text = UiKit.pretty(str(d.get("label", "")))
		b.fit()
		b.name = "Botao_%s" % str(d.get("key", str(i)))
		b.custom_minimum_size = Vector2(220, 52)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_entered.connect(_on_row_focus.bind(i))
		b.pressed.connect(_on_row_pressed.bind(i))
		row.add_child(b)

		var val: Label = null
		var w: Control = null
		# coluna fixa (200 px) para alinhar todos os widgets e valores na mesma vertical
		var wbox := HBoxContainer.new()
		wbox.alignment = BoxContainer.ALIGNMENT_END
		wbox.custom_minimum_size = Vector2(200, 44)
		wbox.size_flags_horizontal = Control.SIZE_SHRINK_END
		wbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		wbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if kind in ["bar", "range", "choice", "toggle", "keybind"]:
			row.add_child(wbox)
		match kind:
			"bar":
				var sl := UiSlider.new()
				sl.setup("bar", 0.0, 1.0, 0.1, float(Game.get_setting(str(d["key"]), 0.85)))
				sl.custom_minimum_size = Vector2(200, 40)
				sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				sl.value_changed.connect(_on_slider_value.bind(i))
				wbox.add_child(sl)
				w = sl
				val = _value_label(84)
				row.add_child(val)
			"range":
				var sl2 := UiSlider.new()
				sl2.setup("range", float(d.get("min", 0.2)), float(d.get("max", 2.5)), float(d.get("step", 0.1)), float(Game.get_setting(str(d["key"]), 1.0)))
				sl2.custom_minimum_size = Vector2(200, 40)
				sl2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				sl2.value_changed.connect(_on_slider_value.bind(i))
				wbox.add_child(sl2)
				w = sl2
				val = _value_label(84)
				row.add_child(val)
			"choice":
				var ch := UiChoice.new()
				ch.custom_minimum_size = Vector2(160, 40)
				ch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				ch.stepped.connect(_on_choice_step.bind(i))
				wbox.add_child(ch)
				w = ch
				val = ch.value_label
				val.add_theme_font_override("font", HorrorUI.font_mono())
				val.add_theme_font_size_override("font_size", 18)
				val.add_theme_color_override("font_color", UiKit.INK)
				val.text = _value_text(i)
			"toggle":
				var tg := UiToggle.new()
				tg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				tg.toggled.connect(_on_toggle_value.bind(i))
				wbox.add_child(tg)
				w = tg
				val = _value_label(84)
				row.add_child(val)
			"keybind":
				var cap := PanelContainer.new()
				var sb := StyleBoxFlat.new()
				sb.bg_color = Color(0.035, 0.033, 0.030, 0.86)
				sb.border_color = Color(UiKit.INK, 0.40)
				sb.set_border_width_all(1)
				sb.border_width_bottom = 2
				sb.set_corner_radius_all(0)
				sb.content_margin_left = 10
				sb.content_margin_right = 10
				sb.content_margin_top = 2
				sb.content_margin_bottom = 3
				cap.add_theme_stylebox_override("panel", sb)
				cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				cap.custom_minimum_size = Vector2(84, 0)
				cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
				wbox.add_child(cap)
				val = Label.new()
				val.add_theme_font_override("font", HorrorUI.font_mono())
				val.add_theme_font_size_override("font_size", 16)
				val.add_theme_color_override("font_color", UiKit.INK)
				val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				val.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cap.add_child(val)
				w = null
			"action":
				b.set_arrow(true)
				val = _value_label(120)
				row.add_child(val)
			_:
				val = _value_label(84)
				row.add_child(val)
		_rows.append(b)
		_values.append(val)
		_widgets.append(w)


## Reconstrói as linhas a partir de `_descs` (o a02_opcoes troca a tabela; QA usa isto).
func rebuild() -> void:
	for c in _list.get_children():
		c.queue_free()
	_rows.clear()
	_values.clear()
	_widgets.clear()
	_build_rows()
	_selected = clampi(_selected, 0, _descs.size() - 1)
	_style()
	_refresh_help()


func _value_label(width: int) -> Label:
	var v := HorrorUI.mono("", 18, UiKit.INK)
	v.custom_minimum_size.x = width
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.size_flags_horizontal = Control.SIZE_SHRINK_END
	return v


func _selectable() -> Array[int]:
	var out: Array[int] = []
	for i in _descs.size():
		if str(_descs[i].get("kind", "toggle")) != "section":
			out.append(i)
	return out


func _selectable_count() -> int:
	return _selectable().size()


func _first_selectable() -> int:
	var s := _selectable()
	return s[0] if s.size() > 0 else 0


func _step_selectable(from_i: int, dir: int) -> int:
	var s := _selectable()
	if s.is_empty():
		return from_i
	var pos := s.find(from_i)
	if pos < 0:
		pos = 0 if dir > 0 else s.size() - 1
	else:
		pos = clampi(pos + dir, 0, s.size() - 1)
	return s[pos]


func _opt_action(d: Dictionary) -> String:
	return str(d.get("action", d.get("key", "")))


func _key_text_for(i: int) -> String:
	if i < 0 or i >= _descs.size():
		return ""
	var d: Dictionary = _descs[i]
	var act := _opt_action(d)
	var want := str(d.get("default_key", ""))
	if InputMap.has_action(act):
		for ev in InputMap.action_get_events(act):
			if ev is InputEventKey:
				var k := ev as InputEventKey
				var code := k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
				if code != KEY_NONE:
					return OS.get_keycode_string(code)
	return want if want != "" else "sem tecla"


func _value_text(i: int) -> String:
	if i < 0 or i >= _descs.size():
		return ""
	var d: Dictionary = _descs[i]
	var key := str(d.get("key", ""))
	match str(d.get("kind", "toggle")):
		"bar":
			var v := clampf(float(Game.get_setting(key, 0.85)), 0.0, 1.0)
			return "%d%%" % int(round(v * 100.0))
		"range":
			return "%.1f×" % float(Game.get_setting(key, 1.0))
		"choice":
			var choices: Array = d["choices"]
			var names: Array = d["names"]
			var cur := float(Game.get_setting(key, 1.0))
			var idx := 0
			for j in choices.size():
				if absf(float(choices[j]) - cur) < 0.001:
					idx = j
			return str(names[idx])
		"toggle":
			return "ligado" if bool(Game.get_setting(key, false)) else "desligado"
		"keybind":
			return _key_text_for(i)
		"action":
			return str(d.get("hint", ""))
		_:
			return ""


func _help_text(i: int) -> String:
	if i < 0 or i >= _descs.size():
		return ""
	var d: Dictionary = _descs[i]
	match str(d.get("kind", "toggle")):
		"bar":
			return "Arraste a barra ou use ← → para ajustar."
		"range":
			return "Arraste o cursor ou use ← → para ajustar."
		"choice":
			return "Clique nas setas ou use ← → para trocar."
		"toggle":
			return "Enter ou clique para ligar e desligar."
		"section":
			return ""
		"action":
			return str(d.get("desc", "Enter ou clique para executar."))
		"keybind":
			if _listening == i:
				return "Pressione a nova tecla… (Esc cancela)"
			return "Enter ou clique e pressione a nova tecla."
		_:
			return ""


func _refresh_help() -> void:
	if _help_lbl == null:
		return
	_help_lbl.text = _help_text(_selected)
	var s := _selectable()
	if _pos_lbl != null:
		var pos := s.find(_selected)
		_pos_lbl.text = "%02d / %02d" % [pos + 1, s.size()] if pos >= 0 else ""


func _style() -> void:
	for i in _descs.size():
		var d: Dictionary = _descs[i]
		var key := str(d.get("key", ""))
		var kind := str(d.get("kind", "toggle"))
		var val: Label = _values[i] if i < _values.size() else null
		var w: Control = _widgets[i] if i < _widgets.size() else null
		match kind:
			"bar":
				if val != null:
					val.text = _value_text(i)
				if w is UiSlider:
					(w as UiSlider).set_value(clampf(float(Game.get_setting(key, 0.85)), 0.0, 1.0), false)
			"range":
				if val != null:
					val.text = _value_text(i)
				if w is UiSlider:
					(w as UiSlider).set_value(float(Game.get_setting(key, 1.0)), false)
			"choice":
				var t := _value_text(i)
				if w is UiChoice:
					(w as UiChoice).set_text(t)
				elif val != null:
					val.text = t
			"toggle":
				var on := bool(Game.get_setting(key, false))
				if w is UiToggle:
					(w as UiToggle).set_instant(on)
				if val != null:
					val.text = "ligado" if on else "desligado"
			"keybind":
				if val != null:
					val.text = "…" if _listening == i else _value_text(i)
			"action":
				if val != null:
					val.text = _value_text(i)


func _refresh() -> void:
	if not visible:
		return
	_apply_margins()
	_style()
	_refresh_help()


func open() -> void:
	_selected = _first_selectable()
	_listening = -1
	visible = true
	_refresh()
	_focus_selected()
	UiKit.enter(_root, _panel)
	Audio.play_sfx("ui_clunk", -14.0)


func close() -> void:
	if not visible:
		return
	_listening = -1
	visible = false
	closed.emit()
	Audio.play_sfx("ui_clunk", -16.0)


func _focus_selected() -> void:
	if _selected >= 0 and _selected < _rows.size() and _rows[_selected] != null and is_instance_valid(_rows[_selected]):
		var b: Control = _rows[_selected]
		if b.focus_mode != Control.FOCUS_NONE and not b.is_inside_tree():
			return
		b.grab_focus()
		_ensure_visible(_selected)


func _ensure_visible(i: int) -> void:
	if _scroll == null or i < 0 or i >= _rows.size() or _rows[i] == null:
		return
	_scroll.ensure_control_visible(_rows[i])


func _on_row_focus(i: int) -> void:
	if i < 0 or i >= _descs.size() or str(_descs[i].get("kind", "toggle")) == "section":
		return
	_selected = i
	_refresh_help()


func _on_row_pressed(i: int) -> void:
	if i < 0 or i >= _descs.size():
		return
	if i != _selected:
		_selected = i
		_refresh_help()
		_focus_selected()
		return
	_activate(i)


func _activate(i: int) -> void:
	if i < 0 or i >= _descs.size():
		return
	var kind := str(_descs[i].get("kind", "toggle"))
	if kind == "action":
		_run_action(i)
	elif kind == "keybind":
		_begin_bind(i)
	else:
		_adjust(i, 1)


func _run_action(i: int) -> void:
	var d: Dictionary = _descs[i]
	var cb: Variant = d.get("callable", Callable())
	var aid := _opt_action(d)
	Audio.ui("click")
	if cb is Callable and (cb as Callable).is_valid():
		(cb as Callable).call()
	elif aid != "" and Game.has_method(aid):
		Game.call(aid)
	elif aid != "" and has_node("/root/Game") and Game.has_method("run_option_action"):
		Game.call("run_option_action", aid)
	action_requested.emit(aid)
	_refresh()


func _begin_bind(i: int) -> void:
	if i < 0 or i >= _descs.size():
		return
	_listening = i
	_listening_saved = _key_text_for(i)
	_style()
	_refresh_help()
	Audio.ui("click")


func _cancel_bind() -> void:
	_listening = -1
	_style()
	_refresh_help()


func _bind_key(i: int, keycode: int) -> void:
	var d: Dictionary = _descs[i]
	var act := _opt_action(d)
	if act != "" and keycode != KEY_NONE:
		if InputMap.has_action(act):
			for ev in InputMap.action_get_events(act):
				InputMap.action_erase_event(act, ev)
			var ev2 := InputEventKey.new()
			ev2.physical_keycode = keycode
			InputMap.action_add_event(act, ev2)
		var keys_v: Variant = Game.get_setting("keys", {})
		var keys: Dictionary = keys_v if keys_v is Dictionary else {}
		keys[act] = keycode
		Game.set_setting("keys", keys, true)
		keybind_changed.emit(act, keycode)
	_listening = -1
	_style()
	_refresh_help()
	Audio.ui("click")


func _adjust(i: int, dir: int) -> void:
	if i < 0 or i >= _descs.size():
		return
	var d: Dictionary = _descs[i]
	var kind := str(d.get("kind", "toggle"))
	if kind == "section":
		return
	if kind == "action":
		_run_action(i)
		return
	if kind == "keybind":
		_begin_bind(i)
		return
	var key := str(d.get("key", ""))
	match kind:
		"bar":
			var v := clampf(snappedf(float(Game.get_setting(key, 0.85)) + float(dir) * 0.1, 0.01), 0.0, 1.0)
			Game.set_setting(key, v, true)
			Game.apply_settings()
		"range":
			var lo := float(d.get("min", 0.2))
			var hi := float(d.get("max", 2.5))
			var st := float(d.get("step", 0.1))
			var v2 := clampf(snappedf(float(Game.get_setting(key, 1.0)) + float(dir) * st, st), lo, hi)
			Game.set_setting(key, v2, true)
			Game.apply_settings()
		"choice":
			var choices: Array = d["choices"]
			var cur := float(Game.get_setting(key, 1.0))
			var idx := 0
			for j in choices.size():
				if absf(float(choices[j]) - cur) < 0.001:
					idx = j
			idx = (idx + dir + choices.size()) % choices.size()
			Game.set_setting(key, float(choices[idx]), true)
		_:
			Game.set_setting(key, not bool(Game.get_setting(key, false)), true)
	_refresh()
	Audio.play_sfx("ui_clunk", -20.0)


func _on_slider_value(v: float, i: int) -> void:
	if i < 0 or i >= _descs.size():
		return
	var key := str(_descs[i].get("key", ""))
	Game.set_setting(key, v, true)
	Game.apply_settings()
	_style()
	if _selected != i:
		_selected = i
	_refresh_help()


func _on_choice_step(dir: int, i: int) -> void:
	_selected = i
	_adjust(i, dir)
	_refresh_help()


func _on_toggle_value(on: bool, i: int) -> void:
	if i < 0 or i >= _descs.size():
		return
	var key := str(_descs[i].get("key", ""))
	Game.set_setting(key, on, true)
	_selected = i
	_refresh()
	Audio.play_sfx("ui_clunk", -20.0)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is not InputEventKey or not (event as InputEventKey).pressed or (event as InputEventKey).echo:
		return
	var k := (event as InputEventKey).keycode
	# --- escutando tecla para um keybind
	if _listening >= 0 and _listening < _descs.size():
		var code: int = (event as InputEventKey).physical_keycode
		if code == KEY_NONE:
			code = k
		if k == KEY_ESCAPE:
			_cancel_bind()
		elif code != KEY_NONE and code not in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_CAPSLOCK]:
			_bind_key(_listening, code)
		get_viewport().set_input_as_handled()
		return
	match k:
		KEY_UP, KEY_W:
			_selected = _step_selectable(_selected, -1)
			_focus_selected()
			_refresh_help()
			get_viewport().set_input_as_handled()
		KEY_DOWN, KEY_S:
			_selected = _step_selectable(_selected, 1)
			_focus_selected()
			_refresh_help()
			get_viewport().set_input_as_handled()
		KEY_PAGEUP:
			_scroll.scroll_vertical = maxi(0, _scroll.scroll_vertical - 260)
			get_viewport().set_input_as_handled()
		KEY_PAGEDOWN:
			_scroll.scroll_vertical += 260
			get_viewport().set_input_as_handled()
		KEY_HOME:
			_selected = _first_selectable()
			_focus_selected()
			_refresh_help()
			get_viewport().set_input_as_handled()
		KEY_END:
			var s := _selectable()
			if s.size() > 0:
				_selected = s[s.size() - 1]
				_focus_selected()
				_refresh_help()
			get_viewport().set_input_as_handled()
		KEY_LEFT, KEY_A:
			_adjust(_selected, -1)
			get_viewport().set_input_as_handled()
		KEY_RIGHT, KEY_D:
			_adjust(_selected, 1)
			get_viewport().set_input_as_handled()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E:
			_activate(_selected)
			get_viewport().set_input_as_handled()
		KEY_ESCAPE, KEY_BACKSPACE:
			close()
			get_viewport().set_input_as_handled()
