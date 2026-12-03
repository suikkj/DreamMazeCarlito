class_name Hud
extends CanvasLayer
## HUD de filmadora: REC, timecode, bateria, sala, prompt, legenda e ameaça.

var _rec_dot: Label
var _timecode: Label
var _battery: Label
var _nv: Label
var _room: Label
var _prompt_box: PanelContainer
var _prompt: Label
var _subtitle_box: PanelContainer
var _subtitle: Label
var _threat_rect: ColorRect
var _death: ColorRect
var _death_label: Label
var _blink := 0.0
var _sub_timer := 0.0
var _threat := 0.0


func _ready() -> void:
	layer = 70
	_build()


func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_threat_rect = ColorRect.new()
	_threat_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_threat_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tm := ShaderMaterial.new()
	tm.shader = load("res://shaders/vignette.gdshader")
	_threat_rect.material = tm
	root.add_child(_threat_rect)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 34)
	margin.add_theme_constant_override("margin_right", 34)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 26)
	root.add_child(margin)

	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(v)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(top)

	_rec_dot = Label.new()
	_rec_dot.text = "●"
	_rec_dot.add_theme_font_override("font", UiFonts.mono())
	_rec_dot.add_theme_font_size_override("font_size", 18)
	_rec_dot.add_theme_color_override("font_color", Color(0.85, 0.08, 0.08))
	top.add_child(_rec_dot)

	var rec_txt := Label.new()
	rec_txt.text = " REC"
	rec_txt.add_theme_font_override("font", UiFonts.mono())
	rec_txt.add_theme_font_size_override("font_size", 15)
	rec_txt.add_theme_color_override("font_color", Color(0.86, 0.86, 0.80))
	top.add_child(rec_txt)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	_room = Label.new()
	_room.text = ""
	_room.add_theme_font_override("font", UiFonts.mono())
	_room.add_theme_font_size_override("font_size", 13)
	_room.add_theme_color_override("font_color", Color(0.62, 0.66, 0.57))
	top.add_child(_room)

	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp2)

	_battery = Label.new()
	_battery.text = "BAT ██████████"
	_battery.add_theme_font_override("font", UiFonts.mono())
	_battery.add_theme_font_size_override("font_size", 14)
	_battery.add_theme_color_override("font_color", Color(0.78, 0.80, 0.70))
	top.add_child(_battery)

	_nv = Label.new()
	_nv.text = " NV "
	_nv.add_theme_font_override("font", UiFonts.mono())
	_nv.add_theme_font_size_override("font_size", 14)
	_nv.add_theme_color_override("font_color", Color(0.35, 0.95, 0.45))
	_nv.visible = false
	top.add_child(_nv)

	_timecode = Label.new()
	_timecode.text = "  00:00:00"
	_timecode.add_theme_font_override("font", UiFonts.mono())
	_timecode.add_theme_font_size_override("font_size", 14)
	_timecode.add_theme_color_override("font_color", Color(0.70, 0.72, 0.64))
	top.add_child(_timecode)

	var flex := Control.new()
	flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	flex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(flex)

	_prompt_box = PanelContainer.new()
	_prompt_box.visible = false
	_prompt_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_prompt_box.add_theme_stylebox_override("panel", _panel(Color(0.02, 0.025, 0.02, 0.78), Color(0.55, 0.58, 0.48)))
	v.add_child(_prompt_box)
	_prompt = Label.new()
	_prompt.text = ""
	_prompt.add_theme_font_override("font", UiFonts.mono())
	_prompt.add_theme_font_size_override("font_size", 16)
	_prompt.add_theme_color_override("font_color", Color(0.94, 0.90, 0.76))
	_prompt_box.add_child(_prompt)

	var gap := Control.new()
	gap.custom_minimum_size.y = 12
	v.add_child(gap)

	_subtitle_box = PanelContainer.new()
	_subtitle_box.visible = false
	_subtitle_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_subtitle_box.add_theme_stylebox_override("panel", _panel(Color(0.0, 0.0, 0.0, 0.55), Color(0, 0, 0, 0)))
	v.add_child(_subtitle_box)
	_subtitle = Label.new()
	_subtitle.text = ""
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle.custom_minimum_size.x = 760
	_subtitle.add_theme_font_override("font", UiFonts.serif())
	_subtitle.add_theme_font_size_override("font_size", 19)
	_subtitle.add_theme_color_override("font_color", Color(0.93, 0.90, 0.82))
	_subtitle_box.add_child(_subtitle)

	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(bottom)
	var date := Label.new()
	date.text = "03/12/2026  02:14"
	date.add_theme_font_override("font", UiFonts.mono())
	date.add_theme_font_size_override("font_size", 12)
	date.add_theme_color_override("font_color", Color(0.58, 0.60, 0.52))
	bottom.add_child(date)
	var sp3 := Control.new()
	sp3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(sp3)
	var play := Label.new()
	play.text = "PLAY  ▶"
	play.add_theme_font_override("font", UiFonts.mono())
	play.add_theme_font_size_override("font_size", 12)
	play.add_theme_color_override("font_color", Color(0.58, 0.60, 0.52))
	bottom.add_child(play)

	_death = ColorRect.new()
	_death.set_anchors_preset(Control.PRESET_FULL_RECT)
	_death.color = Color(0, 0, 0, 0)
	_death.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_death)
	_death_label = Label.new()
	_death_label.set_anchors_preset(Control.PRESET_CENTER)
	_death_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_death_label.grow_vertical = Control.GROW_DIRECTION_BOTH
	_death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_label.text = "SINAL PERDIDO"
	_death_label.add_theme_font_override("font", UiFonts.mono())
	_death_label.add_theme_font_size_override("font_size", 44)
	_death_label.add_theme_color_override("font_color", Color(0.85, 0.10, 0.10))
	_death_label.modulate.a = 0.0
	root.add_child(_death_label)


func _panel(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_content_margin_all(8)
	s.content_margin_left = 16
	s.content_margin_right = 16
	return s


func set_time(t: String) -> void:
	_timecode.text = "  " + t


func set_battery(ratio: float) -> void:
	var n := clampi(int(round(ratio * 10.0)), 0, 10)
	_battery.text = "BAT " + "█".repeat(n) + "░".repeat(10 - n)
	_battery.add_theme_color_override("font_color", Color(0.80, 0.22, 0.16) if ratio < 0.2 else Color(0.78, 0.80, 0.70))


func set_prompt(text: String) -> void:
	if text == "":
		_prompt_box.visible = false
		return
	_prompt_box.visible = true
	_prompt.text = "[ E ]  " + text


func set_night_vision(on: bool) -> void:
	_nv.visible = on


func set_room(name: String) -> void:
	_room.text = name.to_upper()


func set_threat(v: float) -> void:
	_threat = lerpf(_threat, v, 0.08)
	var m := _threat_rect.material as ShaderMaterial
	if m != null:
		m.set_shader_parameter("threat", _threat)


func subtitle(text: String, seconds: float = 4.0) -> void:
	_subtitle.text = text
	_subtitle_box.visible = true
	_sub_timer = seconds


func death_flash() -> void:
	_subtitle_box.visible = false
	_prompt_box.visible = false
	var tw := create_tween()
	tw.tween_property(_death, "color:a", 1.0, 0.18)
	tw.parallel().tween_property(_death_label, "modulate:a", 1.0, 0.18)
	await get_tree().create_timer(1.1).timeout
	var tw2 := create_tween()
	tw2.tween_property(_death, "color:a", 0.0, 0.5)
	tw2.parallel().tween_property(_death_label, "modulate:a", 0.0, 0.5)


func toast(text: String) -> void:
	subtitle(text, 3.0)


func _process(delta: float) -> void:
	_blink += delta
	if _rec_dot != null:
		_rec_dot.modulate.a = 1.0 if fmod(_blink, 1.2) < 0.78 else 0.08
	if _sub_timer > 0.0:
		_sub_timer -= delta
		if _sub_timer <= 0.0:
			_subtitle_box.visible = false
