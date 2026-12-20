extends VBoxContainer
## Configurações do KALI-OS: as mesmas chaves das opções da pausa
## (scripts/asfitas/options_ui.gd), para o jogo ter um só conjunto de ajustes.

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")
const OsWidgets := preload("res://scripts/asfitas/os/os_widgets.gd")

const ROWS := [
	{"sec": "ÁUDIO"},
	{"key": "master", "kind": "bar", "label": "Volume geral"},
	{"key": "music", "kind": "bar", "label": "Música"},
	{"key": "sfx", "kind": "bar", "label": "Efeitos sonoros"},
	{"sec": "CONTROLES"},
	{"key": "sensitivity", "kind": "range", "label": "Sensibilidade do mouse", "min": 0.2, "max": 2.5},
	{"sec": "TELA E ACESSIBILIDADE"},
	{"key": "osd_scale", "kind": "choice", "label": "Escala do OSD", "choices": [1.0, 1.25, 1.5], "names": ["100%", "125%", "150%"]},
	{"key": "objetivo_hud", "kind": "choice", "label": "Objetivo na tela", "choices": [0.0, 1.0, 2.0], "names": ["Sempre", "Ao mudar", "Nunca"]},
	{"key": "vhs_intensity", "kind": "bar", "label": "Intensidade VHS"},
	{"key": "legendas", "kind": "toggle", "label": "Legendas"},
	{"key": "osd_legivel", "kind": "toggle", "label": "OSD legível"},
	{"key": "fotossensibilidade", "kind": "toggle", "label": "Fotossensibilidade"},
	{"key": "reduzir_vhs", "kind": "toggle", "label": "Reduzir VHS"},
	{"key": "moldura_43", "kind": "toggle", "label": "Moldura 4:3 original"},
	{"sec": "INTEGRAÇÕES"},
	{"key": "discord_presence", "kind": "toggle", "label": "Presença no Discord"},
]

var shell: Node
var _controls: Dictionary = {}


func setup(sh: Node) -> void:
	shell = sh
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 0)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var mc := MarginContainer.new()
	mc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for m in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		mc.add_theme_constant_override(m, 24)
	scroll.add_child(mc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 4)
	mc.add_child(vb)
	for r: Dictionary in ROWS:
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
			var cur := float(Game.get_setting(key, 1.0 if kind == "bar" else 1.0))
			var sl := OsWidgets.OsSlider.new()
			sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sl.set_value_silent((cur - lo) / (hi - lo))
			var val := OsTheme.label("", 13, OsTheme.DIM)
			val.custom_minimum_size.x = 52.0
			val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			val.text = _fmt(kind, cur)
			sl.changed.connect(func(v: float) -> void:
				var nv := lo + v * (hi - lo)
				if kind == "range":
					nv = snappedf(nv, 0.1)
				_apply(key, nv)
				val.text = _fmt(kind, nv))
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
			var sp2 := Control.new()
			sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sp2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			line.add_child(sp2)
			var btns: Array = []
			for i in range(choices.size()):
				var b := Button.new()
				b.text = str(names[i])
				b.custom_minimum_size = Vector2(70, 30)
				OsTheme.style_button(b, is_equal_approx(cur2, float(choices[i])), false, 13)
				var val_c := float(choices[i])
				b.pressed.connect(func() -> void:
					_apply(key, val_c)
					for j in range(btns.size()):
						OsTheme.style_button(btns[j] as Button, is_equal_approx(val_c, float(choices[j])), false, 13))
				btns.append(b)
				line.add_child(b)
			_controls[key] = btns
	return line


func _fmt(kind: String, v: float) -> String:
	if kind == "range":
		return "%.1f×" % v
	return "%d%%" % int(round(v * 100.0))


func _apply(key: String, value: Variant) -> void:
	Game.set_setting(key, value, true)
	Game.apply_settings()
	shell.emit_signal("settings_changed")


func has_control(key: String) -> bool:
	return _controls.has(key)
