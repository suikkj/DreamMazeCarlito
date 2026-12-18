class_name AsFitasOptions
extends CanvasLayer
## Tela de OPÇÕES — a única tela "convencional" (não-diegética) do jogo
## (doc DIRECAO-ARTE-UI-FOUND-FOOTAGE: PESQUISA §10 / plano U6).
##
## Tela azul de VCR + OSD: lista legível com foco em bloco invertido. Ajusta e
## persiste em `user://dreammaze_settings.json` via `Game.set_setting()`, que
## emite `settings_changed` (overlay VHS, HUD, pausa e moldura 4:3 reagem na
## hora). Teclado: ↑↓ seleciona, ←→ ajusta, Enter alterna, Esc volta à pausa.
## Mouse: clique seleciona; clique de novo avança o valor.

signal closed

const ROW_W := 980.0
const ROW_H := 48.0

var _root: Control
var _margin: MarginContainer
var _rows: Array[Button] = []
var _selected := 0
var _descs: Array[Dictionary] = []


func _ready() -> void:
	layer = 150
	process_mode = Node.PROCESS_MODE_ALWAYS
	_descs = [
		{"key": "master", "kind": "bar", "label": "VOLUME GERAL"},
		{"key": "music", "kind": "bar", "label": "MÚSICA"},
		{"key": "sfx", "kind": "bar", "label": "SFX"},
		{"key": "sensitivity", "kind": "range", "label": "SENSIBILIDADE DO MOUSE", "min": 0.2, "max": 2.5, "step": 0.1},
		{"key": "osd_scale", "kind": "choice", "label": "ESCALA DE OSD", "choices": [1.0, 1.25, 1.5], "names": ["100%", "125%", "150%"]},
		{"key": "legendas", "kind": "toggle", "label": "LEGENDAS"},
		{"key": "osd_legivel", "kind": "toggle", "label": "OSD LEGÍVEL"},
		{"key": "fotossensibilidade", "kind": "toggle", "label": "FOTOSSENSIBILIDADE"},
		{"key": "reduzir_vhs", "kind": "toggle", "label": "REDUZIR VHS"},
		{"key": "moldura_43", "kind": "toggle", "label": "MOLDURA 4:3 ORIGINAL"},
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
	var my := int(54.0 * s)
	_margin.add_theme_constant_override("margin_left", mx)
	_margin.add_theme_constant_override("margin_right", mx)
	_margin.add_theme_constant_override("margin_top", my)
	_margin.add_theme_constant_override("margin_bottom", my)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = FoundFootageUI.VCR_BLUE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)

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
	top.add_child(FoundFootageUI.osd_label("OPÇÕES", 48, FoundFootageUI.OSD_WHITE))
	var top_space := Control.new()
	top_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(top_space)
	var tag := FoundFootageUI.osd_label("FITA 01  ·  AJUSTES", 22, FoundFootageUI.LCD_OSD)
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(tag)

	var gap := Control.new()
	gap.custom_minimum_size.y = 26
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)

	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(list)
	for i in _descs.size():
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(ROW_W, ROW_H)
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.add_theme_font_override("font", FoundFootageUI.font_osd())
		b.add_theme_font_size_override("font_size", 30)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(_on_row_pressed.bind(i))
		list.add_child(b)
		_rows.append(b)

	var bot_space := Control.new()
	bot_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bot_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bot_space)

	col.add_child(FoundFootageUI.osd_label("↑↓ SELECIONAR   ←→ AJUSTAR   ENTER ALTERNAR   ESC VOLTAR", 20, FoundFootageUI.OSD_WHITE))


func _pad(s: String, n: int) -> String:
	if s.length() >= n:
		return s
	return s + " ".repeat(n - s.length())


func _row_text(i: int) -> String:
	var d: Dictionary = _descs[i]
	var key := str(d["key"])
	var label := _pad(str(d["label"]), 26)
	match str(d["kind"]):
		"bar":
			var v := clampf(float(Game.get_setting(key, 0.85)), 0.0, 1.0)
			var n := int(round(v * 5.0))
			var bar := "[" + "#".repeat(n) + "-".repeat(5 - n) + "]"
			return "%s  %s  %3d%%" % [label, bar, int(round(v * 100.0))]
		"range":
			var v2 := float(Game.get_setting(key, 1.0))
			return "%s  [ %.1fx ]" % [label, v2]
		"choice":
			var choices: Array = d["choices"]
			var names: Array = d["names"]
			var cur := float(Game.get_setting(key, 1.0))
			var idx := 0
			for j in choices.size():
				if absf(float(choices[j]) - cur) < 0.001:
					idx = j
			return "%s  [ %s ]" % [label, str(names[idx])]
		_:
			var on := bool(Game.get_setting(key, false))
			return "%s  [ %s ]" % [label, "ON" if on else "OFF"]


func _style() -> void:
	for i in _rows.size():
		var b := _rows[i]
		var sel := i == _selected
		b.text = (" > " if sel else "   ") + _row_text(i)
		if sel:
			b.add_theme_stylebox_override("normal", FoundFootageUI.invert_stylebox(10, 2))
			b.add_theme_color_override("font_color", FoundFootageUI.TAPE_BLACK)
			b.add_theme_color_override("font_hover_color", FoundFootageUI.TAPE_BLACK)
			b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		else:
			b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
			b.add_theme_color_override("font_color", FoundFootageUI.OSD_WHITE)
			b.add_theme_color_override("font_hover_color", FoundFootageUI.OSD_WHITE)
			b.add_theme_color_override("font_shadow_color", FoundFootageUI.OSD_SHADOW)


func _refresh() -> void:
	if not visible:
		return
	_apply_margins()
	_style()


func open() -> void:
	_selected = 0
	visible = true
	_refresh()
	Audio.play_sfx("ui_clunk", -14.0)


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()
	Audio.play_sfx("ui_clunk", -16.0)


func _on_row_pressed(i: int) -> void:
	if i == _selected:
		_adjust(i, 1)
		return
	_selected = clampi(i, 0, _rows.size() - 1)
	_style()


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
				_selected = (maxi(0, _selected - 1))
				_style()
				get_viewport().set_input_as_handled()
			KEY_DOWN, KEY_S:
				_selected = (mini(_rows.size() - 1, _selected + 1))
				_style()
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
