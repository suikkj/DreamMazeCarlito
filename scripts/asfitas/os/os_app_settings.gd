extends VBoxContainer
## Configurações do KALI-OS: a MESMA fonte de dados das Opções da pausa/título
## (SettingsApply.option_descs → desktop_rows), para o jogo ter um só conjunto
## de ajustes. O layout compacto do app não tem captura de tecla nem botões de
## ação, então teclas/ações ficam só nas Opções; resolução e saída de áudio
## aparecem como botão que gira o valor.

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")
const OsWidgets := preload("res://scripts/asfitas/os/os_widgets.gd")

var shell: Node
var _controls: Dictionary = {}
var _scroll: ScrollContainer


func setup(sh: Node) -> void:
	shell = sh
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 0)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_scroll = scroll
	var mc := MarginContainer.new()
	mc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for m in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		mc.add_theme_constant_override(m, 24)
	scroll.add_child(mc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 4)
	mc.add_child(vb)
	for r: Dictionary in SettingsApply.desktop_rows():
		if r.has("sec"):
			var sec := OsTheme.label(str(r["sec"]), 12, OsTheme.DIM)
			sec.custom_minimum_size.y = 30.0
			sec.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			vb.add_child(sec)
			continue
		vb.add_child(_row(r))
	var note := OsTheme.label("A gravação da FITA_03 continua em segundo plano.\nA bateria cai enquanto a tela está ligada.", 13, OsTheme.DIM)
	note.custom_minimum_size.y = 56.0
	note.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	vb.add_child(note)


func _row(r: Dictionary) -> Control:
	var key := str(r["key"])
	var kind := str(r["kind"])
	var fmt := str(r.get("fmt", "x"))
	var line := HBoxContainer.new()
	line.custom_minimum_size.y = 32.0
	line.add_theme_constant_override("separation", 14)
	var l := OsTheme.label(str(r["label"]), 14, OsTheme.INK)
	l.custom_minimum_size.x = 230.0
	line.add_child(l)
	match kind:
		"bar", "range":
			var lo := float(r.get("min", 0.0))
			var hi := float(r.get("max", 1.0))
			var cur := float(Game.get_setting(key, 1.0))
			var sl := OsWidgets.OsSlider.new()
			sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sl.set_value_silent((cur - lo) / (hi - lo))
			var val := OsTheme.label("", 13, OsTheme.DIM)
			val.custom_minimum_size.x = 52.0
			val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			val.text = _fmt(kind, cur, fmt)
			sl.changed.connect(func(v: float) -> void:
				var nv := lo + v * (hi - lo)
				if kind == "range":
					nv = snappedf(nv, float(r.get("step", 0.1)))
				_apply(key, nv)
				val.text = _fmt(kind, nv, fmt))
			line.add_child(sl)
			line.add_child(val)
			_controls[key] = sl
		"toggle":
			var sw := OsWidgets.OsSwitch.new()
			sw.set_on_silent(bool(Game.get_setting(key, false)))
			sw.toggled_to.connect(func(on: bool) -> void: _apply(key, on))
			var sp := Control.new()
			sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			line.add_child(sp)
			line.add_child(sw)
			_controls[key] = sw
		"choice":
			var choices: Array = r["choices"]
			var names: Array = r["names"]
			var cur2 := float(Game.get_setting(key, 1.0))
			# lista longa (ex.: dispositivos de som) vira botão único que gira: uma
			# fileira de pílulas com nomes longos estouraria a janela de 780 px
			var est := 0
			for nm in names:
				est += str(nm).length() * 8 + 16
			est += maxi(0, names.size() - 1) * 14
			if est > 450:
				var spc := Control.new()
				spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				spc.mouse_filter = Control.MOUSE_FILTER_IGNORE
				line.add_child(spc)
				var bc := Button.new()
				bc.custom_minimum_size = Vector2(160, 30)
				OsTheme.style_button(bc, false, false, 13)
				bc.text = _choice_name(choices, names, cur2) + "  ▸"
				bc.pressed.connect(func() -> void:
					var ci := 0
					for j in range(choices.size()):
						if is_equal_approx(float(choices[j]), float(Game.get_setting(key, choices[0]))):
							ci = j
					ci = (ci + 1) % choices.size()
					var nv_c := float(choices[ci])
					_apply(key, nv_c)
					bc.text = _choice_name(choices, names, nv_c) + "  ▸")
				line.add_child(bc)
				_controls[key] = bc
				return line
			var sp2 := Control.new()
			sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sp2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			line.add_child(sp2)
			var btns: Array = []
			for i in range(choices.size()):
				var b := Button.new()
				b.text = str(names[i])
				b.custom_minimum_size = Vector2(52, 30)
				OsTheme.style_button(b, is_equal_approx(cur2, float(choices[i])), false, 13)
				var val_c := float(choices[i])
				b.pressed.connect(func() -> void:
					_apply(key, val_c)
					for j in range(btns.size()):
						OsTheme.style_button(btns[j] as Button, is_equal_approx(val_c, float(choices[j])), false, 13))
				btns.append(b)
				line.add_child(b)
			_controls[key] = btns
		"choice_str":
			# botão único que gira o valor (texto livre: resolução, dispositivo de som)
			var values: Array = r["values"]
			var names2: Array = r["names"]
			var sp3 := Control.new()
			sp3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sp3.mouse_filter = Control.MOUSE_FILTER_IGNORE
			line.add_child(sp3)
			var b3 := Button.new()
			b3.custom_minimum_size = Vector2(160, 30)
			OsTheme.style_button(b3, false, false, 13)
			b3.text = _str_name(key, values, names2) + "  ▸"
			b3.pressed.connect(func() -> void:
				var idx := 0
				for j in range(values.size()):
					if str(values[j]) == str(Game.get_setting(key, values[0])):
						idx = j
				idx = (idx + 1) % values.size()
				_apply(key, str(values[idx]))
				b3.text = _str_name(key, values, names2) + "  ▸")
			line.add_child(b3)
			_controls[key] = b3
	return line


func _choice_name(choices: Array, names: Array, cur: float) -> String:
	for j in range(choices.size()):
		if is_equal_approx(float(choices[j]), cur):
			return str(names[j])
	return str(names[0]) if names.size() > 0 else "—"


func _str_name(key: String, values: Array, names: Array) -> String:
	var cur := str(Game.get_setting(key, values[0] if values.size() > 0 else ""))
	for j in range(values.size()):
		if str(values[j]) == cur:
			return str(names[j])
	return str(names[0]) if names.size() > 0 else "—"


func _fmt(kind: String, v: float, fmt := "x") -> String:
	if kind == "range":
		match fmt:
			"pct":
				return "%d%%" % int(round(v * 100.0))
			"deg":
				return "%d°" % int(round(v))
			"lod":
				return "%.2f×" % v
			_:
				return "%.1f×" % v
	return "%d%%" % int(round(v * 100.0))


func _apply(key: String, value: Variant) -> void:
	Game.set_setting(key, value, true)
	Game.apply_settings()
	shell.emit_signal("settings_changed")


func has_control(key: String) -> bool:
	return _controls.has(key)


## Rola a lista até o controle da chave (usado pelo QA e por "ir para").
func scroll_to_control(key: String) -> void:
	if not _controls.has(key) or _scroll == null:
		return
	var v: Variant = _controls[key]
	var c: Control = null
	if v is Array and (v as Array).size() > 0:
		c = v[0] as Control
	elif v is Control:
		c = v as Control
	if c != null:
		_scroll.ensure_control_visible(c)
