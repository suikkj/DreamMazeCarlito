class_name AsFitasOptions
extends CanvasLayer
## Opções — GUI v5 "a TV na sala escura" (mesma linguagem do menu v7/pausa):
## fundo preto + vinheta + degradê lateral, título `opções` em Cinzel 54,
## linhas em Cormorant Garamond 32 (selecionada = tinta + `—  ` vermelho; não
## selecionada 36 %), valor ao lado em Plex Mono 15 (36 %), lista ROLÁVEL com
## seções. A tela é orientada a dados: `_descs` (ver `SettingsApply.option_descs()`)
## com tipos `section`, `bar`, `range`, `choice`, `choice_str`, `toggle`,
## `keybind` e `action`.
##
## Persistência em `dreammaze_settings.json` via `Game.set_setting()` (emite
## `settings_changed`; `SettingsApply` aplica no motor). Itens pesados (modo de
## janela, tamanho, monitor) ficam PENDENTES em `_pending` até "aplicar alterações
## de tela": aplica → "manter alterações?" com 10 s para reverter.
##
## Teclado: ↑↓ (W/S) seleciona · ←→ (A/D) ajusta · Enter/Espaço avança · PgUp/PgDn
## salta · Esc volta. Mouse: roda rola; clique seleciona; clique de novo avança.
## API/QA: `_rows`, `_values`, `_descs`, `_selected`, `_margin`, `_scroll`,
## `_pending`, `_confirm_mode`, `_confirm_left`, `_capture_action`, `_status`,
## `_style()`, `_adjust()`, `_value_text()`, `desc_index()`, `row_of()`,
## `focus_key()`, `set_pending()`, `apply_pending()`, `confirm_keep()`,
## `confirm_revert()`, `run_action()`, `begin_capture()`, `open()`, `close()`,
## `closed`.

signal closed

const ROW_W := 600.0
const CONFIRM_SECONDS := 10.0

var _root: Control
var _margin: MarginContainer
var _scroll: ScrollContainer
var _list: VBoxContainer
var _rows: Array[Button] = []
var _values: Array[Label] = []
var _selected := 0
var _descs: Array[Dictionary] = []
var _row_of_desc: Array[int] = []
var _desc_of_row: Array[int] = []
var _help: Label
var _status: Label
var _confirm: Control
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
	_margin.add_theme_constant_override("margin_bottom", int(60.0 * s))


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	# mockup: fundo escuro + vinheta + degradê lateral; nada de cor de tela azul.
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

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 22)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	var ttl := HorrorUI.title("opções", 54)
	ttl.name = "TituloOpcoesV5"
	top.add_child(ttl)
	var top_space := Control.new()
	top_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(top_space)
	var tag := HorrorUI.mono("fita 01 · ajustes", 15, HorrorUI.DIM)
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(tag)

	# linha de ajuda do item selecionado ("o que cada item custa")
	var gap := Control.new()
	gap.custom_minimum_size.y = 12
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)
	_help = HorrorUI.mono("", 15, HorrorUI.DIM)
	_help.custom_minimum_size.y = 22
	_help.clip_text = true
	_help.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_help.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_help.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_help)
	var gap2 := Control.new()
	gap2.custom_minimum_size.y = 10
	gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap2)

	# lista rolável (cabe em 1280×720 e 1920×1080; a lógica é 1920×1080)
	_scroll = ScrollContainer.new()
	_scroll.name = "ListaRolavel"
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.follow_focus = true
	col.add_child(_scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 0)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.add_child(_list)

	for i in _descs.size():
		var d: Dictionary = _descs[i]
		var kind := str(d["kind"])
		if kind == "section":
			_row_of_desc.append(-1)
			if _list.get_child_count() > 0:
				var sg := Control.new()
				sg.custom_minimum_size.y = 18
				sg.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_list.add_child(sg)
			var sec := HorrorUI.mono(str(d["label"]).to_upper(), 15, HorrorUI.INK)
			sec.name = "Secao_" + str(d["label"])
			sec.custom_minimum_size.y = 30.0
			sec.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			sec.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_list.add_child(sec)
			continue
		_row_of_desc.append(_rows.size())
		_desc_of_row.append(i)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_list.add_child(row)
		var b := Button.new()
		b.text = str(d["label"])
		b.focus_mode = Control.FOCUS_ALL
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.custom_minimum_size = Vector2(ROW_W, 44)
		b.set_meta("label", str(d["label"]))
		HorrorUI.style_button(b, 32)
		b.focus_entered.connect(_on_row_focus.bind(i))
		b.pressed.connect(_on_row_pressed.bind(i))
		row.add_child(b)
		_rows.append(b)
		var v := HorrorUI.mono("", 15, HorrorUI.DIM)
		v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(v)
		_values.append(v)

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
	var gap_b := Control.new()
	gap_b.custom_minimum_size.y = 8
	gap_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap_b)

	var hints := HorrorUI.key_hints(["↑↓", "selecionar", "←→", "ajustar", "enter", "alternar", "esc", "voltar"])
	col.add_child(hints)

	_build_confirm()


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
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	box.custom_minimum_size.x = 820
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(box)
	_confirm_title = HorrorUI.title("manter alterações?", 44)
	box.add_child(_confirm_title)
	_confirm_body = HorrorUI.text("", 30, HorrorUI.INK)
	_confirm_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_body.custom_minimum_size.x = 820
	box.add_child(_confirm_body)
	_confirm_count = HorrorUI.mono("", 15, HorrorUI.DIM)
	box.add_child(_confirm_count)
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 64)
	btns.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(btns)
	_confirm_yes = Button.new()
	_confirm_yes.focus_mode = Control.FOCUS_ALL
	_confirm_yes.set_meta("label", "manter")
	HorrorUI.style_button(_confirm_yes, 32)
	_confirm_yes.pressed.connect(_on_confirm_yes)
	btns.add_child(_confirm_yes)
	_confirm_no = Button.new()
	_confirm_no.focus_mode = Control.FOCUS_ALL
	_confirm_no.set_meta("label", "reverter agora")
	HorrorUI.style_button(_confirm_no, 32)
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
			var n := int(round(v * 5.0))
			return "[" + "#".repeat(n) + "-".repeat(5 - n) + "]  %d%%" % int(round(v * 100.0))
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
		var r := _row_of_desc[i]
		if r < 0:
			continue
		_values[r].text = _value_text(i)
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


func _refresh() -> void:
	if not visible:
		return
	_apply_margins()
	_style()


func _set_status(text: String) -> void:
	if _status != null:
		_status.text = text


# ------------------------------------------------------------------ navegação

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
	var r := row_of(i)
	if r >= 0:
		_rows[r].grab_focus()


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
