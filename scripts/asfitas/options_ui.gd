class_name AsFitasOptions
extends CanvasLayer
## Opções — GUI v6 "fita de venda" (reforma 20/12/2026, pedido do autor: botões
## de verdade, animação de hover; sem o traço de seleção). Tela com moldura
## (UiPanel), título `Opções` em Cinzel 54, linha de ajuda do item selecionado,
## lista ROLÁVEL de linhas orientadas a dados (`_descs`, ver
## `SettingsApply.option_descs()`), com seções e widgets de verdade:
##   • kind "bar"       → UiSlider (medidor de 12 células) + valor em %
##   • kind "range"     → UiSlider (trilho + cursor) + valor ("1,0×", "74°"…)
##   • kind "choice"    → UiChoice (‹ valor ›) clicável nas setas
##   • kind "choice_str"→ UiChoice (‹ valor ›) clicável nas setas
##   • kind "toggle"    → UiToggle + "ligado/desligado"
##   • kind "keybind"   → tecla em "keycap"; Enter/clique entra em escuta
##   • kind "action"    → botão de ação com seta à direita (executa ao ativar)
##   • kind "section"   → rótulo de seção (não focável)
## Teclado: ↑↓ (W/S) seleciona · ←→ (A/D) ajusta · Enter/Espaço avança · PgUp/PgDn
## salta · Home/End extremos · Esc volta. Mouse: hover acende o botão, clique
## ativa, roda rola a lista, widgets respondem ao clique/arrasto.
##
## Persistência em `dreammaze_settings.json` via `Game.set_setting()` (emite
## `settings_changed`; `SettingsApply` aplica no motor). Itens pesados (modo de
## janela, tamanho, monitor) ficam PENDENTES em `_pending` até "aplicar alterações
## de tela": aplica → "manter alterações?" com 10 s para reverter.
##
## API/QA: `_rows` (par por linha selecionável), `_values` (Label do valor por
## linha), `_widgets` (UiSlider/UiChoice/UiToggle por linha, ou null), `_descs`,
## `_selected`, `_margin`, `_scroll`, `_list`, `_help`, `_pending`,
## `_confirm_mode`, `_confirm_left`, `_capture_action`, `_status`, `_style()`,
## `_adjust()`, `_value_text()`, `desc_index()`, `row_of()`, `focus_key()`,
## `set_pending()`, `apply_pending()`, `confirm_keep()`, `confirm_revert()`,
## `run_action()`, `begin_capture()`, `open()`, `close()`, `closed`.

signal closed

const CONFIRM_SECONDS := 10.0
const CONTROL_W := 320.0
var fita := "fita 01"         # a etiqueta do cabeçalho; a pausa da Fita 02 troca

var _root: Control
var _margin: MarginContainer
var _panel: UiPanel
var _scroll: ScrollContainer
var _list: VBoxContainer
var _rows: Array[Button] = []
var _values: Array[Label] = []
var _widgets: Array[Control] = []
var _selected := 0
var _descs: Array[Dictionary] = []
var _row_of_desc: Array[int] = []
var _desc_of_row: Array[int] = []
var _help: Label
var _pos_lbl: Label
var _status: Label
var _confirm: Control
var _confirm_panel: UiPanel
var _confirm_title: Label
var _confirm_body: Label
var _confirm_count: Label
var _confirm_yes: Button
var _confirm_no: Button
var _confirm_mode := ""       # "" | "apply" | "reset"
var _confirm_left := 0.0
var _pending: Dictionary = {}
var _backup: Dictionary = {}
var _capture_action := ""


func _ready() -> void:
	layer = 150
	process_mode = Node.PROCESS_MODE_ALWAYS
	_descs = SettingsApply.option_descs()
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
	_margin.add_theme_constant_override("margin_top", int(56.0 * s))
	_margin.add_theme_constant_override("margin_bottom", int(56.0 * s))


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	# fundo escuro + vinheta + degradê lateral (a sala escura continua; agora com corpo)
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.012, 0.011, 0.010, 1.0)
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
	var tag := HorrorUI.mono("● REC   %s · ajustes" % fita, 15, HorrorUI.DIM)
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(tag)

	var gap := Control.new()
	gap.custom_minimum_size.y = 14
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)

	# ---- painel com a lista rolável + ajuda do item
	_panel = UiKit.panel({"bg": Color(0.045, 0.043, 0.038, 0.84), "border": Color(UiKit.INK, 0.22),
		"pad_x": 22, "pad_y": 16, "bracket_len": 16})
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_panel)

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 0)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(inner)

	# linha de ajuda do item selecionado ("o que cada item custa")
	var help_row := HBoxContainer.new()
	help_row.add_theme_constant_override("separation", 16)
	help_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(help_row)
	_help = Label.new()
	_help.text = ""
	_help.add_theme_font_override("font", HorrorUI.font_italic())
	_help.add_theme_font_size_override("font_size", 24)
	_help.add_theme_color_override("font_color", Color(UiKit.INK, 0.82))
	_help.add_theme_constant_override("line_spacing", 4)
	_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help.custom_minimum_size = Vector2(0, 62)
	_help.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_help.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_help.mouse_filter = Control.MOUSE_FILTER_IGNORE
	help_row.add_child(_help)
	_pos_lbl = HorrorUI.mono("", 15, HorrorUI.DIM)
	_pos_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_pos_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_pos_lbl.custom_minimum_size.x = 84
	help_row.add_child(_pos_lbl)

	var gap_a := Control.new()
	gap_a.custom_minimum_size.y = 8
	gap_a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(gap_a)
	var rule := ColorRect.new()
	rule.color = Color(UiKit.INK, 0.12)
	rule.custom_minimum_size = Vector2(0, 1)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(rule)
	var gap_b := Control.new()
	gap_b.custom_minimum_size.y = 8
	gap_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(gap_b)

	# lista rolável (cabe em 1280×720 e 1920×1080; a lógica é 1920×1080)
	_scroll = ScrollContainer.new()
	_scroll.name = "ListaRolavel"
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.follow_focus = true
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	inner.add_child(_scroll)

	_list = VBoxContainer.new()
	_list.name = "Linhas"
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 6)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.add_child(_list)
	_build_rows()

	var gap_s := Control.new()
	gap_s.custom_minimum_size.y = 8
	gap_s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap_s)
	_status = HorrorUI.mono("", 15, HorrorUI.BLOOD)
	_status.custom_minimum_size.y = 22
	_status.clip_text = true
	_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_status)
	var gap_c := Control.new()
	gap_c.custom_minimum_size.y = 6
	gap_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap_c)

	var hints := HorrorUI.key_hints(["↑↓", "selecionar", "←→", "ajustar", "Enter", "ativar", "Esc", "voltar"])
	col.add_child(hints)

	_build_confirm()


## Cria as linhas (botões + widgets) a partir de `_descs`.
func _build_rows() -> void:
	_rows.clear()
	_values.clear()
	_widgets.clear()
	_row_of_desc.clear()
	_desc_of_row.clear()
	for i in _descs.size():
		var d: Dictionary = _descs[i]
		var kind := str(d.get("kind", "toggle"))
		if kind == "section":
			_row_of_desc.append(-1)
			if _list.get_child_count() > 0:
				var pre := Control.new()
				pre.custom_minimum_size.y = 12
				pre.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_list.add_child(pre)
			var sec := UiKit.section(str(d.get("label", "")))
			sec.name = "Secao_" + str(d.get("label", ""))
			sec.custom_minimum_size.y = 34
			_list.add_child(sec)
			continue
		_row_of_desc.append(_rows.size())
		_desc_of_row.append(i)
		var key := str(d.get("key", str(i)))
		var row := HBoxContainer.new()
		row.name = "Linha_%s" % key
		row.add_theme_constant_override("separation", 12)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.custom_minimum_size.y = 56
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_list.add_child(row)

		var b := UiKit.button(str(d.get("label", "")), "opt", 32)
		b.text = UiKit.pretty(str(d.get("label", "")))
		b.fit()
		b.name = "Botao_%s" % key
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 52)
		b.focus_entered.connect(_on_row_focus.bind(i))
		b.pressed.connect(_on_row_pressed.bind(i))
		if kind == "action":
			b.set_arrow(true)
		row.add_child(b)

		var col := HBoxContainer.new()
		col.name = "Controle"
		col.custom_minimum_size = Vector2(CONTROL_W, 44)
		col.size_flags_horizontal = Control.SIZE_SHRINK_END
		col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		col.alignment = BoxContainer.ALIGNMENT_END
		col.add_theme_constant_override("separation", 10)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(col)

		var val: Label = null
		var w: Control = null
		match kind:
			"bar":
				var sl := UiSlider.new()
				sl.setup("bar", 0.0, 1.0, 0.01, float(_val(d)))   # 1%: acompanha valores como 0,85 sem arredondar
				sl.focus_mode = Control.FOCUS_NONE
				sl.custom_minimum_size = Vector2(200, 40)
				sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				sl.value_changed.connect(_on_slider_value.bind(i))
				col.add_child(sl)
				w = sl
				val = _value_label(100)
				col.add_child(val)
			"range":
				var sl2 := UiSlider.new()
				sl2.setup("range", float(d.get("min", 0.0)), float(d.get("max", 1.0)), float(d.get("step", 0.1)), float(_val(d)))
				sl2.focus_mode = Control.FOCUS_NONE
				sl2.custom_minimum_size = Vector2(200, 40)
				sl2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				sl2.value_changed.connect(_on_slider_value.bind(i))
				col.add_child(sl2)
				w = sl2
				val = _value_label(100)
				col.add_child(val)
			"choice", "choice_str":
				var ch := UiChoice.new()
				ch.focus_mode = Control.FOCUS_NONE
				ch.size_flags_horizontal = Control.SIZE_SHRINK_END
				ch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				ch.stepped.connect(_on_choice_step.bind(i))
				ch.value_label.add_theme_font_override("font", HorrorUI.font_mono())
				ch.value_label.add_theme_font_size_override("font_size", 18)
				ch.value_label.add_theme_color_override("font_color", UiKit.INK)
				col.add_child(ch)
				w = ch
				val = ch.value_label
			"toggle":
				var tg := UiToggle.new()
				tg.focus_mode = Control.FOCUS_NONE
				tg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				tg.toggled.connect(_on_toggle_value.bind(i))
				col.add_child(tg)
				w = tg
				val = _value_label(124)
				col.add_child(val)
			"keybind":
				var cap := _keycap()
				cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				col.add_child(cap)
				val = cap.get_meta("value_label") as Label
			_:
				val = _value_label(int(CONTROL_W))
				col.add_child(val)
		if w != null:
			w.mouse_entered.connect(_on_widget_hover.bind(i))
		_rows.append(b)
		_values.append(val)
		_widgets.append(w)
	# respiro no fim da lista (o anel de foco do último botão não encosta na borda)
	var tail := Control.new()
	tail.custom_minimum_size.y = 10
	tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_child(tail)


## Reconstrói as linhas a partir de `_descs` (QA e telas que trocam a tabela).
func rebuild() -> void:
	for c in _list.get_children():
		c.queue_free()
	_build_rows()
	_selected = clampi(_selected, 0, maxi(_descs.size() - 1, 0))
	_style()


func _value_label(width: int) -> Label:
	var v := HorrorUI.mono("", 18, UiKit.INK)
	v.custom_minimum_size.x = width
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.size_flags_horizontal = Control.SIZE_SHRINK_END
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


func _keycap() -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.035, 0.033, 0.030, 0.88)
	sb.border_color = Color(UiKit.INK, 0.42)
	sb.set_border_width_all(1)
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(0)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 4
	sb.content_margin_bottom = 5
	p.add_theme_stylebox_override("panel", sb)
	var l := Label.new()
	l.add_theme_font_override("font", HorrorUI.font_mono())
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", UiKit.INK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(96, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	p.set_meta("value_label", l)
	return p


## Cartão de confirmação (véu escuro + pergunta + contagem): "manter alterações?
## (reverte em 10 s)" e "restaurar padrões?".
func _build_confirm() -> void:
	_confirm = Control.new()
	_confirm.name = "Confirmacao"
	_confirm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm.visible = false
	_root.add_child(_confirm)
	var veil := ColorRect.new()
	veil.color = Color(0.012, 0.011, 0.010, 0.975)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm.add_child(veil)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm.add_child(center)
	_confirm_panel = UiKit.panel({"bg": Color(0.045, 0.043, 0.038, 0.98), "border": Color(UiKit.INK, 0.30),
		"pad_x": 42, "pad_y": 30, "bracket_len": 18})
	_confirm_panel.custom_minimum_size = Vector2(820, 0)
	center.add_child(_confirm_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_panel.add_child(box)
	var eyebrow := HorrorUI.mono("%s  ·  confirmação" % fita, 15, UiKit.AMBER)
	box.add_child(eyebrow)
	_confirm_title = HorrorUI.title("manter alterações?", 44)
	box.add_child(_confirm_title)
	_confirm_body = HorrorUI.text("", 30, UiKit.INK)
	_confirm_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_body.custom_minimum_size.x = 736
	box.add_child(_confirm_body)
	_confirm_count = HorrorUI.mono("", 15, HorrorUI.DIM)
	box.add_child(_confirm_count)
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 28)
	btns.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(btns)
	_confirm_yes = UiKit.button("Manter", "primary", 32)
	_confirm_yes.set_meta("label", "manter")
	_confirm_yes.custom_minimum_size = Vector2(340, 56)
	_confirm_yes.pressed.connect(_on_confirm_yes)
	btns.add_child(_confirm_yes)
	_confirm_no = UiKit.button("Reverter agora", "ghost", 32)
	_confirm_no.set_meta("label", "reverter agora")
	_confirm_no.custom_minimum_size = Vector2(340, 56)
	_confirm_no.pressed.connect(_on_confirm_no)
	btns.add_child(_confirm_no)


# ------------------------------------------------------------------ valores

func _is_heavy(d: Dictionary) -> bool:
	return bool(d.get("heavy", false))


func _val(d: Dictionary) -> Variant:
	var key := str(d["key"])
	if _is_heavy(d) and _pending.has(key):
		return _pending[key]
	var fb: Variant = Game.DEFAULTS.get(key, 0.0) if Game.DEFAULTS.has(key) else 0.0
	return Game.get_setting(key, fb)


func _same_value(a: Variant, b: Variant) -> bool:
	if a is String or b is String:
		return str(a) == str(b)
	if a == null or b == null:
		return false
	return absf(float(a) - float(b)) < 0.0001


func _value_text(i: int) -> String:
	if i < 0 or i >= _descs.size():
		return ""
	var d: Dictionary = _descs[i]
	var kind := str(d["kind"])
	match kind:
		"bar":
			var v := clampf(float(_val(d)), 0.0, 1.0)
			return "%d%%" % int(round(v * 100.0))
		"range":
			var rv := float(_val(d))
			match str(d.get("fmt", "x")):
				"pct":
					return "%d%%" % int(round(rv * 100.0))
				"deg":
					return "%d°" % int(round(rv))
				"lod":
					return "%.2f×" % rv
				_:
					return "%.1f×" % rv
		"choice":
			var choices: Array = d["choices"]
			var names: Array = d["names"]
			var cur := float(_val(d))
			var idx := 0
			for j in choices.size():
				if absf(float(choices[j]) - cur) < 0.001:
					idx = j
			var t := str(names[idx])
			if _is_heavy(d) and _pending.has(str(d["key"])):
				t += "  · pendente"
			return t
		"choice_str":
			var values: Array = d["values"]
			var names2: Array = d["names"]
			var cur2 := str(_val(d))
			var idx2 := 0
			for j in values.size():
				if str(values[j]) == cur2:
					idx2 = j
			var t2 := str(names2[idx2])
			if _is_heavy(d) and _pending.has(str(d["key"])):
				t2 += "  · pendente"
			return t2
		"toggle":
			return "ligado" if bool(_val(d)) else "desligado"
		"keybind":
			if _capture_action == str(d["action"]):
				return "pressione uma tecla…"
			return SettingsApply.key_label(str(d["action"]))
		"action":
			match str(d.get("id", "")):
				"apply_video":
					var n2 := _pending.size()
					return ("pendente (%d)  · enter aplica" % n2) if n2 > 0 else "em vigor"
			return ""
	return ""


func _style() -> void:
	for i in _descs.size():
		var d: Dictionary = _descs[i]
		var kind := str(d.get("kind", ""))
		if kind == "section":
			continue
		var r := _row_of_desc[i]
		if r < 0:
			continue
		var val: Label = _values[r] if r < _values.size() else null
		var w: Control = _widgets[r] if r < _widgets.size() else null
		var t := _value_text(i)
		match kind:
			"bar":
				if w is UiSlider:
					(w as UiSlider).set_value(clampf(float(_val(d)), 0.0, 1.0), false)
			"range":
				if w is UiSlider:
					(w as UiSlider).set_value(float(_val(d)), false)
			"toggle":
				if w is UiToggle:
					(w as UiToggle).set_instant(bool(_val(d)))
		if kind in ["choice", "choice_str"] and w is UiChoice:
			(w as UiChoice).set_text(t)
		elif val != null:
			val.text = t
	_update_help()


func _update_help() -> void:
	if _help == null:
		return
	var h := ""
	if _selected >= 0 and _selected < _descs.size():
		h = str(_descs[_selected].get("help", ""))
	if _capture_action != "":
		h = "pressione a tecla nova — esc cancela"
	_help.text = h
	if _pos_lbl != null:
		var s := _selectable()
		var pos := s.find(_selected)
		_pos_lbl.text = "%02d / %02d" % [pos + 1, s.size()] if pos >= 0 else ""


func _refresh() -> void:
	if not visible:
		return
	_apply_margins()
	_style()
	call_deferred("_ensure_visible")


## Mantém a linha selecionada dentro da área visível (o osd_scale muda a moldura e,
## com ela, a altura da lista; sem isto a linha em foco pode sair de vista). Espera
## alguns quadros para o layout assentar depois da troca de margens.
func _ensure_visible() -> void:
	for _k in 4:
		await get_tree().process_frame
		if not visible or _scroll == null:
			return
		var r := row_of(_selected)
		if r >= 0 and r < _rows.size() and is_instance_valid(_rows[r]) and _rows[r].is_visible_in_tree() and _rows[r].has_focus():
			_scroll.ensure_control_visible(_rows[r])


func _set_status(text: String) -> void:
	if _status != null:
		_status.text = text


# ------------------------------------------------------------------ navegação

func _selectable() -> Array[int]:
	var out: Array[int] = []
	for i in _descs.size():
		if str(_descs[i].get("kind", "toggle")) != "section":
			out.append(i)
	return out


func _selectable_count() -> int:
	return _rows.size()


func desc_index(key: String) -> int:
	for i in _descs.size():
		if str(_descs[i].get("key", "")) == key:
			return i
	return -1


## Índice da linha (botão) para um índice de `_descs` (-1 em seções).
func row_of(desc_i: int) -> int:
	if desc_i < 0 or desc_i >= _row_of_desc.size():
		return -1
	return _row_of_desc[desc_i]


func _first_interactive() -> int:
	for i in _descs.size():
		if str(_descs[i]["kind"]) != "section":
			return i
	return 0


func _grab_selected() -> void:
	var r := row_of(_selected)
	if r >= 0 and r < _rows.size() and _rows[r].is_inside_tree() and _rows[r].focus_mode != Control.FOCUS_NONE:
		_rows[r].grab_focus()
	_update_help()


## Seleciona pelo `key` do desc e rola até ele (usado pelo QA e por atalhos).
func focus_key(key: String) -> bool:
	var i := desc_index(key)
	if i < 0:
		return false
	_selected = i
	_grab_selected()
	_style()
	return true


func _move(step: int) -> void:
	if _descs.is_empty():
		return
	var n := _descs.size()
	var d := 1 if step > 0 else -1
	var i := _selected
	for _k in absi(step):
		var guard := 0
		while guard < n:
			i = (i + d + n) % n
			guard += 1
			if str(_descs[i]["kind"]) != "section":
				break
	if str(_descs[i]["kind"]) == "section":
		return
	_selected = i
	_grab_selected()


func _on_row_focus(i: int) -> void:
	_selected = i
	if _capture_action != "":
		# sair da linha com captura ativa cancela a captura; o foco veio de outro
		# caminho (mouse/teclado), então a captura não faz mais sentido
		_capture_action = ""
		_set_status("")
	_update_help()


func _on_row_pressed(i: int) -> void:
	if i == _selected:
		_adjust(i, 1)
		return
	_selected = i
	_grab_selected()


## Hover num widget (slider/choice/toggle) seleciona a linha dele e foca o botão.
func _on_widget_hover(i: int) -> void:
	if i < 0 or i >= _descs.size() or i == _selected:
		return
	_selected = i
	_grab_selected()


# ------------------------------------------------------------------ ajuste

func _adjust(i: int, dir: int) -> void:
	if i < 0 or i >= _descs.size():
		return
	var d: Dictionary = _descs[i]
	var kind := str(d["kind"])
	var key := str(d["key"])
	if kind == "section":
		return
	_capture_action = ""
	_set_status("")
	match kind:
		"bar":
			var v := clampf(snappedf(float(_val(d)) + float(dir) * 0.1, 0.01), 0.0, 1.0)
			Game.set_setting(key, v, true)
		"range":
			var lo := float(d["min"])
			var hi := float(d["max"])
			var step := float(d.get("step", 0.1))
			var v2 := clampf(snappedf(float(_val(d)) + float(dir) * step, step), lo, hi)
			Game.set_setting(key, v2, true)
		"choice":
			var choices: Array = d["choices"]
			var cur := float(_val(d))
			var idx := 0
			for j in choices.size():
				if absf(float(choices[j]) - cur) < 0.001:
					idx = j
			idx = (idx + dir + choices.size()) % choices.size()
			_set_option_value(d, float(choices[idx]))
		"choice_str":
			var values: Array = d["values"]
			var cur2 := str(_val(d))
			var idx2 := 0
			for j in values.size():
				if str(values[j]) == cur2:
					idx2 = j
			idx2 = (idx2 + dir + values.size()) % values.size()
			_set_option_value(d, str(values[idx2]))
		"toggle":
			Game.set_setting(key, not bool(_val(d)), true)
		"keybind":
			begin_capture(str(d["action"]))
			return
		"action":
			run_action(str(d.get("id", "")))
			return
	_refresh()
	Audio.play_sfx("ui_clunk", -20.0)


## Itens pesados (modo de janela, tamanho, monitor) ficam pendentes até "aplicar";
## os leves aplicam na hora via Game.set_setting → SettingsApply.
func _set_option_value(d: Dictionary, v: Variant) -> void:
	var key := str(d["key"])
	if _is_heavy(d):
		var cur: Variant = Game.get_setting(key, Game.DEFAULTS.get(key, null)) if Game.DEFAULTS.has(key) else Game.get_setting(key, null)
		if _same_value(v, cur):
			_pending.erase(key)
		else:
			_pending[key] = v
		if _pending.is_empty():
			_set_status("")
		else:
			_set_status("alteração de tela pendente — enter em 'aplicar alterações de tela'")
	else:
		Game.set_setting(key, v, true)


func set_pending(key: String, value: Variant) -> bool:
	var i := desc_index(key)
	if i < 0:
		return false
	var d: Dictionary = _descs[i]
	if not _is_heavy(d):
		Game.set_setting(key, value, true)
	else:
		_set_option_value(d, value)
	_refresh()
	return true


func pending_changes() -> Dictionary:
	return _pending.duplicate()


## Aplica de uma vez o que está pendente (modo/tamanho/monitor) e abre o
## "manter alterações?" com 10 s para reverter.
func apply_pending() -> bool:
	if _pending.is_empty():
		_set_status("nada pendente: escolha modo de janela ou tamanho primeiro")
		Audio.play_sfx("ui_error", -16.0)
		return false
	_backup = {}
	for k in _pending.keys():
		_backup[k] = Game.settings.get(k, Game.DEFAULTS.get(k, null))
	for k in _pending.keys():
		Game.settings[k] = _pending[k]
		SettingsApply.after_set(Game, k)
	Game.save_settings()
	Game.apply_settings()
	Game.settings_changed.emit()
	_show_confirm("apply")
	return true


func confirm_keep() -> void:
	if _confirm_mode == "":
		return
	var mode := _confirm_mode
	_hide_confirm()
	if mode == "apply":
		_pending.clear()
		_backup.clear()
		_set_status("alterações de tela mantidas")
		Audio.play_sfx("ui_clunk", -18.0)
	elif mode == "reset":
		_pending.clear()
		_backup.clear()
		_capture_action = ""
		Game.reset_settings()
		_set_status("todas as opções voltaram ao padrão")
		Audio.play_sfx("ui_clunk", -18.0)
	_refresh()


func confirm_revert() -> void:
	if _confirm_mode == "":
		return
	var mode := _confirm_mode
	_hide_confirm()
	if mode == "apply":
		for k in _backup.keys():
			Game.settings[k] = _backup[k]
			SettingsApply.after_set(Game, k)
		_backup.clear()
		_pending.clear()
		Game.save_settings()
		Game.apply_settings()
		Game.settings_changed.emit()
		_set_status("alterações de tela revertidas")
		Audio.play_sfx("ui_clunk", -18.0)
	elif mode == "reset":
		_set_status("restauração cancelada")
		_refresh()


func run_action(id: String) -> void:
	match id:
		"apply_video":
			apply_pending()
		"reset_keys":
			_capture_action = ""
			Game.reset_keybinds()
			_set_status("teclas padrão restauradas")
			Audio.play_sfx("ui_clunk", -18.0)
			_refresh()
		"reset":
			_capture_action = ""
			_show_confirm("reset")


func begin_capture(action: String) -> void:
	_capture_action = action
	var lbl := action
	for kb in SettingsApply.KEYBINDS:
		if str(kb[0]) == action:
			lbl = str(kb[1])
	_set_status("pressione a tecla nova para %s — esc cancela" % lbl)
	_style()


func _try_bind(action: String, kc: int) -> void:
	var lbl := action
	for kb in SettingsApply.KEYBINDS:
		if str(kb[0]) == action:
			lbl = str(kb[1])
	if kc in SettingsApply.RESERVED_KEYS:
		_set_status("tecla reservada — escolha outra")
		Audio.play_sfx("ui_error", -16.0)
	else:
		var other := SettingsApply.key_conflict(action, kc)
		if other != "":
			_set_status("tecla já usada em %s — escolha outra" % other)
			Audio.play_sfx("ui_error", -16.0)
		elif Game.set_keybind(action, kc):
			_set_status("tecla de %s: %s" % [lbl, OS.get_keycode_string(kc)])
			Audio.play_sfx("ui_clunk", -18.0)
		else:
			_set_status("não deu para trocar a tecla de %s" % lbl)
			Audio.play_sfx("ui_error", -16.0)
	_refresh()


# ------------------------------------------------------------------ confirmação

func _show_confirm(mode: String) -> void:
	_confirm_mode = mode
	_confirm_left = CONFIRM_SECONDS if mode == "apply" else 0.0
	if mode == "apply":
		_confirm_title.text = "manter alterações?"
		_confirm_body.text = "o modo de janela e o tamanho da tela mudaram. sem confirmação, tudo volta como estava em 10 s."
		_confirm_count.text = "revertendo em 10 s"
		HorrorUI.remap_label(_confirm_yes, "manter")
		HorrorUI.remap_label(_confirm_no, "reverter agora")
		HorrorUI.mark(_confirm_yes, true)
	else:
		_confirm_title.text = "restaurar padrões?"
		_confirm_body.text = "todas as opções — tela, renderização, som, controles, teclas e acessibilidade — voltam ao padrão de fábrica."
		_confirm_count.text = "enter confirma · esc cancela"
		HorrorUI.remap_label(_confirm_yes, "restaurar")
		HorrorUI.remap_label(_confirm_no, "cancelar")
		HorrorUI.mark(_confirm_yes, true)
	_confirm.visible = true
	if get_viewport() != null:
		get_viewport().gui_release_focus()


func _hide_confirm() -> void:
	_confirm.visible = false
	_confirm_mode = ""
	_confirm_left = 0.0
	_grab_selected()


func _on_confirm_yes() -> void:
	confirm_keep()


func _on_confirm_no() -> void:
	if _confirm_mode == "apply":
		confirm_revert()
	else:
		_hide_confirm()
		_set_status("restauração cancelada")


func _process(delta: float) -> void:
	if not visible or _confirm_mode != "apply":
		return
	_confirm_left = maxf(0.0, _confirm_left - delta)
	_confirm_count.text = "revertendo em %d s" % int(ceil(_confirm_left))
	if _confirm_left <= 0.0:
		confirm_revert()


# ------------------------------------------------------------------ widgets (mouse)

func _on_slider_value(v: float, i: int) -> void:
	if i < 0 or i >= _descs.size():
		return
	var d: Dictionary = _descs[i]
	_selected = i
	_update_help()
	if _is_heavy(d):
		_set_option_value(d, v)
	else:
		_set_status("")
		Game.set_setting(str(d["key"]), v, true)
	_refresh()


func _on_choice_step(dir: int, i: int) -> void:
	_selected = i
	_adjust(i, dir)
	_update_help()


func _on_toggle_value(on: bool, i: int) -> void:
	if i < 0 or i >= _descs.size():
		return
	var d: Dictionary = _descs[i]
	_selected = i
	_set_status("")
	if _is_heavy(d):
		_set_option_value(d, on)
	else:
		Game.set_setting(str(d["key"]), on, true)
	_refresh()
	Audio.play_sfx("ui_clunk", -20.0)


# ------------------------------------------------------------------ teclado

## O Main lê Esc por polling (`Input.is_key_pressed`): um Esc consumido aqui
## (cancelar captura, reverter confirmação) não pode virar um NOVO Esc lá.
func _swallow_escape_poll() -> void:
	var m := get_tree().current_scene
	if m != null and m.get("_esc_down") != null:
		m.set("_esc_down", true)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if not (event is InputEventKey):
		return
	var ke := event as InputEventKey
	if not ke.pressed or ke.echo:
		return
	var k := int(ke.physical_keycode)
	if k <= 0:
		k = int(ke.keycode)
	if _capture_action != "":
		_handle_capture_key(k)
		get_viewport().set_input_as_handled()
		return
	if _confirm_mode != "":
		match k:
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_Y:
				confirm_keep()
			KEY_ESCAPE, KEY_BACKSPACE, KEY_N:
				_swallow_escape_poll()
				if _confirm_mode == "apply":
					confirm_revert()
				else:
					_hide_confirm()
					_set_status("restauração cancelada")
		get_viewport().set_input_as_handled()
		return
	match k:
		KEY_UP, KEY_W:
			_move(-1)
		KEY_DOWN, KEY_S:
			_move(1)
		KEY_PAGEUP:
			_move(-8)
		KEY_PAGEDOWN:
			_move(8)
		KEY_HOME:
			_selected = _first_interactive()
			_grab_selected()
			if _scroll != null:
				_scroll.set_deferred("scroll_vertical", 0)
		KEY_END:
			var s := _selectable()
			if not s.is_empty():
				_selected = s[s.size() - 1]
				_grab_selected()
				if _scroll != null:
					_scroll.set_deferred("scroll_vertical", maxi(0, int(_list.size.y - _scroll.size.y) + 80))
		KEY_LEFT, KEY_A:
			_adjust(_selected, -1)
		KEY_RIGHT, KEY_D, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E:
			_adjust(_selected, 1)
		KEY_ESCAPE, KEY_BACKSPACE:
			close()
		_:
			return
	get_viewport().set_input_as_handled()


func _handle_capture_key(k: int) -> void:
	var action := _capture_action
	_capture_action = ""
	if k == KEY_ESCAPE or k == KEY_BACKSPACE:
		_swallow_escape_poll()
		_set_status("captura cancelada")
		_style()
		return
	_try_bind(action, k)


# ------------------------------------------------------------------ abrir/fechar

func open() -> void:
	_pending.clear()
	_capture_action = ""
	_confirm.visible = false
	_confirm_mode = ""
	_confirm_left = 0.0
	_set_status("")
	_selected = _first_interactive()
	visible = true
	_apply_margins()
	_style()
	if _scroll != null:
		_scroll.scroll_vertical = 0
	_grab_selected()
	if _scroll != null:
		# o follow_focus do ScrollContainer ajusta com o layout ainda velho no
		# primeiro open(); volta ao topo depois que o layout assenta
		_scroll.set_deferred("scroll_vertical", 0)
	UiKit.enter(_root, _panel)
	Audio.play_sfx("ui_clunk", -14.0)


func close() -> void:
	if not visible:
		return
	if _confirm_mode == "apply":
		confirm_revert()
	_confirm.visible = false
	_confirm_mode = ""
	_confirm_left = 0.0
	_capture_action = ""
	_pending.clear()
	_set_status("")
	visible = false
	closed.emit()
	Audio.play_sfx("ui_clunk", -16.0)
