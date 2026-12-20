class_name AsFitasOptions
extends CanvasLayer
## Opções — GUI v5 "a TV na sala escura" (mesma linguagem do menu v7/pausa):
## fundo preto + vinheta + degradê lateral, título `opções` em Cinzel 54,
## linhas em Cormorant Garamond 32 (selecionada = tinta + `—  ` vermelho; não
## selecionada 36 %) e o valor ao lado em Plex Mono 15 (36 %). Sem caixa,
## painel, moldura ou tela azul. Persiste em `dreammaze_settings.json` via
## `Game.set_setting()` (emite `settings_changed`). Teclado: ↑↓ seleciona,
## ←→ ajusta, Enter alterna, Esc volta à pausa. Mouse: clique seleciona;
## clique de novo avança. API/QA: `_rows`, `_values`, `_descs`, `_selected`,
## `_margin`, `_style()`, `_adjust()`, `open()`, `close()`, `closed`.

signal closed

var _root: Control
var _margin: MarginContainer
var _rows: Array[Button] = []
var _values: Array[Label] = []
var _selected := 0
var _descs: Array[Dictionary] = []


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

	var gap := Control.new()
	gap.custom_minimum_size.y = 40
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)

	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 10)
	list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(list)
	for i in _descs.size():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		list.add_child(row)
		var b := Button.new()
		b.text = str(_descs[i]["label"])
		b.focus_mode = Control.FOCUS_ALL
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.custom_minimum_size = Vector2(0, 44)
		b.set_meta("label", str(_descs[i]["label"]))
		HorrorUI.style_button(b, 32)
		b.focus_entered.connect(_on_row_focus.bind(i))
		b.pressed.connect(_on_row_pressed.bind(i))
		row.add_child(b)
		_rows.append(b)
		var v := HorrorUI.mono("", 15, HorrorUI.DIM)
		v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(v)
		_values.append(v)

	var bot_space := Control.new()
	bot_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bot_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bot_space)

	var hints := HorrorUI.key_hints(["↑↓", "selecionar", "←→", "ajustar", "enter", "alternar", "esc", "voltar"])
	col.add_child(hints)


func _value_text(i: int) -> String:
	var d: Dictionary = _descs[i]
	var key := str(d["key"])
	match str(d["kind"]):
		"bar":
			var v := clampf(float(Game.get_setting(key, 0.85)), 0.0, 1.0)
			var n := int(round(v * 5.0))
			return "[" + "#".repeat(n) + "-".repeat(5 - n) + "]  %d%%" % int(round(v * 100.0))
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
		_:
			return "ligado" if bool(Game.get_setting(key, false)) else "desligado"


func _style() -> void:
	for i in _rows.size():
		_values[i].text = _value_text(i)


func _refresh() -> void:
	if not visible:
		return
	_apply_margins()
	_style()


func open() -> void:
	_selected = 0
	visible = true
	_refresh()
	if _rows.size() > 0:
		_rows[0].grab_focus()
	Audio.play_sfx("ui_clunk", -14.0)


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()
	Audio.play_sfx("ui_clunk", -16.0)


func _on_row_focus(i: int) -> void:
	_selected = clampi(i, 0, _rows.size() - 1)


func _on_row_pressed(i: int) -> void:
	if i == _selected:
		_adjust(i, 1)
		return
	_selected = clampi(i, 0, _rows.size() - 1)
	if _selected < _rows.size():
		_rows[_selected].grab_focus()


func _adjust(i: int, dir: int) -> void:
	if i < 0 or i >= _descs.size():
		return
	var d: Dictionary = _descs[i]
	var key := str(d["key"])
	match str(d["kind"]):
		"bar":
			var v := clampf(snappedf(float(Game.get_setting(key, 0.85)) + float(dir) * 0.1, 0.01), 0.0, 1.0)
			Game.set_setting(key, v, true)
			Game.apply_settings()
		"range":
			var lo := float(d["min"])
			var hi := float(d["max"])
			var v2 := clampf(snappedf(float(Game.get_setting(key, 1.0)) + float(dir) * float(d["step"]), float(d["step"])), lo, hi)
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


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		match k:
			KEY_UP, KEY_W:
				_selected = maxi(0, _selected - 1)
				if _selected < _rows.size():
					_rows[_selected].grab_focus()
				get_viewport().set_input_as_handled()
			KEY_DOWN, KEY_S:
				_selected = mini(_rows.size() - 1, _selected + 1)
				if _selected < _rows.size():
					_rows[_selected].grab_focus()
				get_viewport().set_input_as_handled()
			KEY_LEFT, KEY_A:
				_adjust(_selected, -1)
				get_viewport().set_input_as_handled()
			KEY_RIGHT, KEY_D, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E:
				_adjust(_selected, 1)
				get_viewport().set_input_as_handled()
			KEY_ESCAPE, KEY_BACKSPACE:
				close()
				get_viewport().set_input_as_handled()
