extends Control
## Ícone com legenda: arquivo no explorador (grande) ou atalho da área de
## trabalho (compacto). Clique seleciona; duplo clique ou Enter ativa.

signal selected(tile: Control)
signal activated(tile: Control)

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")
const OsIcon := preload("res://scripts/asfitas/os/os_icon.gd")

var data: Dictionary = {}
var is_selected := false
var compact := false
var _hover := false
var _icon: Control
var _name: Label
var _sub: Label


func setup(kind: String, name_text: String, sub_text: String = "", is_compact: bool = false, accent: Color = Color(0.616, 0.706, 0.910)) -> void:
	compact = is_compact
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(104, 98) if compact else Vector2(168, 156)
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 4 if compact else 7)
	add_child(vb)
	var pad := Control.new()
	pad.custom_minimum_size.y = 6.0
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(pad)
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(cc)
	_icon = OsIcon.new()
	_icon.call("setup", kind, 48.0 if compact else 66.0, accent)
	cc.add_child(_icon)
	_name = OsTheme.label(name_text, 13 if compact else 15, OsTheme.INK)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name.custom_minimum_size.x = custom_minimum_size.x - 8.0
	if compact:
		_name.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		_name.add_theme_constant_override("shadow_offset_x", 1)
		_name.add_theme_constant_override("shadow_offset_y", 1)
	vb.add_child(_name)
	_sub = OsTheme.label(sub_text, 13, OsTheme.DIM)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub.custom_minimum_size.x = custom_minimum_size.x - 8.0
	_sub.visible = sub_text != ""
	vb.add_child(_sub)
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))
	focus_entered.connect(_on_focus_in)
	focus_exited.connect(queue_redraw)


func set_sub(text: String, color: Color = Color(0.86, 0.84, 0.78, 0.55)) -> void:
	if _sub == null:
		return
	_sub.text = text
	_sub.visible = text != ""
	_sub.add_theme_color_override("font_color", color)


func set_locked(on: bool) -> void:
	if _icon != null:
		_icon.call("set_locked", on)


func set_rec(on: bool) -> void:
	if _icon != null:
		_icon.call("set_rec", on)


func set_selected(on: bool) -> void:
	is_selected = on
	queue_redraw()


func name_text() -> String:
	return _name.text if _name != null else ""


func sub_text() -> String:
	return _sub.text if _sub != null else ""


func _on_hover(on: bool) -> void:
	_hover = on
	if on:
		Audio.ui("hover")
	queue_redraw()


func _on_focus_in() -> void:
	selected.emit(self)
	queue_redraw()


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			grab_focus()
			if mb.double_click:
				Audio.ui("click")
				activated.emit(self)
			else:
				selected.emit(self)
			accept_event()
	elif ev is InputEventKey and ev.pressed and not (ev as InputEventKey).echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			Audio.ui("click")
			activated.emit(self)
			accept_event()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	if is_selected:
		draw_style_box(OsTheme.box(OsTheme.SEL, OsTheme.SEL_LINE, 1, 4), r)
	elif _hover:
		draw_style_box(OsTheme.box(Color(1, 1, 1, 0.05), OsTheme.CLEAR, 0, 4), r)
	if has_focus():
		draw_style_box(OsTheme.box(OsTheme.CLEAR, OsTheme.SEL_LINE, 2, 4), r)
