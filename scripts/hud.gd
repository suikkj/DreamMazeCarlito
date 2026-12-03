class_name Hud
extends CanvasLayer
## HUD diegético de filmadora: discreto, granulado, sem caixas grandes.

var _rec_dot: Label
var _rec_text: Label
var _timecode: Label
var _battery: ProgressBar
var _battery_label: Label
var _nv: Label
var _room: Label
var _prompt_box: PanelContainer
var _prompt_key: Label
var _prompt_text: Label
var _subtitle: Label
var _threat_rect: ColorRect
var _death: ColorRect
var _death_label: Label
var _death_sub: Label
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

	# faixas de leitura no topo e no rodapé
	var top_grad := _gradient(Color(0, 0, 0, 0.62))
	top_grad.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_grad.offset_bottom = 92
	root.add_child(top_grad)
	var bottom_grad := _gradient(Color(0, 0, 0, 0.66), true)
	bottom_grad.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_grad.offset_top = -118
	root.add_child(bottom_grad)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	root.add_child(margin)

	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(v)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 7)
	v.add_child(top)

	_rec_dot = Label.new()
	_rec_dot.text = "●"
	_rec_dot.add_theme_font_override("font", UiFonts.mono())
	_rec_dot.add_theme_font_size_override("font_size", 16)
	_rec_dot.add_theme_color_override("font_color", Color(0.95, 0.10, 0.08))
	top.add_child(_rec_dot)
	_rec_text = Label.new()
	_rec_text.text = "REC"
	_rec_text.add_theme_font_override("font", UiFonts.mono())
	_rec_text.add_theme_font_size_override("font_size", 11)
	_rec_text.add_theme_color_override("font_color", Color(0.82, 0.82, 0.74))
	top.add_child(_rec_text)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	_room = Label.new()
	_room.text = ""
	_room.add_theme_font_override("font", UiFonts.mono())
	_room.add_theme_font_size_override("font_size", 10)
	_room.add_theme_color_override("font_color", Color(0.46, 0.50, 0.44))
	top.add_child(_room)

	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp2)

	_battery_label = Label.new()
	_battery_label.text = "BAT"
	_battery_label.add_theme_font_override("font", UiFonts.mono())
	_battery_label.add_theme_font_size_override("font_size", 10)
	_battery_label.add_theme_color_override("font_color", Color(0.62, 0.64, 0.56))
	top.add_child(_battery_label)

	_battery = ProgressBar.new()
	_battery.max_value = 1.0
	_battery.value = 1.0
	_battery.show_percentage = false
	_battery.custom_minimum_size = Vector2(64, 6)
	_battery.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_battery.add_theme_stylebox_override("background", _bar_style(Color(0.10, 0.10, 0.09, 0.85), Color(0.28, 0.29, 0.25)))
	_battery.add_theme_stylebox_override("fill", _bar_style(Color(0.72, 0.72, 0.60, 0.95), Color(0, 0, 0, 0)))
	top.add_child(_battery)

	_nv = Label.new()
	_nv.text = " NV "
	_nv.add_theme_font_override("font", UiFonts.mono())
	_nv.add_theme_font_size_override("font_size", 10)
	_nv.add_theme_color_override("font_color", Color(0.42, 0.94, 0.48))
	_nv.visible = false
	top.add_child(_nv)

	_timecode = Label.new()
	_timecode.text = "  SP 00:00"
	_timecode.add_theme_font_override("font", UiFonts.mono())
	_timecode.add_theme_font_size_override("font_size", 10)
	_timecode.add_theme_color_override("font_color", Color(0.60, 0.62, 0.55))
	top.add_child(_timecode)

	var flex := Control.new()
	flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	flex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(flex)

	_prompt_box = PanelContainer.new()
	_prompt_box.visible = false
	_prompt_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.01, 0.014, 0.01, 0.72)
	ps.border_color = Color(0.34, 0.48, 0.32)
	ps.border_width_top = 1
	ps.set_content_margin_all(6)
	ps.content_margin_left = 16
	ps.content_margin_right = 16
	_prompt_box.add_theme_stylebox_override("panel", ps)
	v.add_child(_prompt_box)
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 8)
	_prompt_box.add_child(ph)
	_prompt_key = Label.new()
	_prompt_key.text = "[ E ]"
	_prompt_key.add_theme_font_override("font", UiFonts.mono())
	_prompt_key.add_theme_font_size_override("font_size", 11)
	_prompt_key.add_theme_color_override("font_color", Color(0.60, 0.86, 0.58))
	ph.add_child(_prompt_key)
	_prompt_text = Label.new()
	_prompt_text.text = ""
	_prompt_text.add_theme_font_override("font", UiFonts.mono())
	_prompt_text.add_theme_font_size_override("font_size", 11)
	_prompt_text.add_theme_color_override("font_color", Color(0.86, 0.84, 0.70))
	ph.add_child(_prompt_text)

	var gap := Control.new()
	gap.custom_minimum_size.y = 10
	v.add_child(gap)

	_subtitle = Label.new()
	_subtitle.text = ""
	_subtitle.visible = false
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle.custom_minimum_size.x = 720
	_subtitle.add_theme_font_override("font", UiFonts.serif())
	_subtitle.add_theme_font_size_override("font_size", 17)
	_subtitle.add_theme_color_override("font_color", Color(0.90, 0.87, 0.76))
	_subtitle.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_subtitle.add_theme_constant_override("shadow_offset_x", 1)
	_subtitle.add_theme_constant_override("shadow_offset_y", 2)
	v.add_child(_subtitle)

	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(bottom)
	var date := Label.new()
	date.text = "03/12/2026  02:14"
	date.add_theme_font_override("font", UiFonts.mono())
	date.add_theme_font_size_override("font_size", 9)
	date.add_theme_color_override("font_color", Color(0.46, 0.48, 0.42))
	bottom.add_child(date)
	var sp3 := Control.new()
	sp3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(sp3)
	var play := Label.new()
	play.text = "FITA 04  ·  ARQUIVO"
	play.add_theme_font_override("font", UiFonts.mono())
	play.add_theme_font_size_override("font_size", 9)
	play.add_theme_color_override("font_color", Color(0.46, 0.48, 0.42))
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
	_death_label.add_theme_font_size_override("font_size", 36)
	_death_label.add_theme_color_override("font_color", Color(0.78, 0.08, 0.08))
	_death_label.modulate.a = 0.0
	root.add_child(_death_label)
	_death_sub = Label.new()
	_death_sub.set_anchors_preset(Control.PRESET_CENTER)
	_death_sub.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_death_sub.grow_vertical = Control.GROW_DIRECTION_BOTH
	_death_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_sub.text = "FITA CORROMPIDA  //  REBOBINANDO"
	_death_sub.add_theme_font_override("font", UiFonts.mono())
	_death_sub.add_theme_font_size_override("font_size", 10)
	_death_sub.add_theme_color_override("font_color", Color(0.62, 0.52, 0.44))
	_death_sub.position.y = 34
	_death_sub.modulate.a = 0.0
	root.add_child(_death_sub)


func _gradient(tint: Color, flip := false) -> TextureRect:
	var g := Gradient.new()
	g.colors = PackedColorArray([tint, Color(tint.r, tint.g, tint.b, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 1.0])
	if flip:
		g.colors = PackedColorArray([Color(tint.r, tint.g, tint.b, 0.0), tint])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 8
	tex.height = 64
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _bar_style(fill: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(0)
	if border.a > 0.0:
		s.border_width_bottom = 1
	return s


func set_time(t: String) -> void:
	_timecode.text = "  SP " + t


func set_battery(ratio: float) -> void:
	_battery.value = clampf(ratio, 0.0, 1.0)
	var low := ratio < 0.2
	_battery.add_theme_stylebox_override("fill", _bar_style(Color(0.72, 0.16, 0.12, 0.95) if low else Color(0.72, 0.72, 0.60, 0.95), Color(0, 0, 0, 0)))
	_battery_label.add_theme_color_override("font_color", Color(0.78, 0.22, 0.16) if low else Color(0.62, 0.64, 0.56))


func set_prompt(text: String) -> void:
	if text == "":
		_prompt_box.visible = false
		return
	_prompt_box.visible = true
	_prompt_text.text = text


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
	_subtitle.visible = true
	_sub_timer = seconds


func death_flash() -> void:
	_subtitle.visible = false
	_prompt_box.visible = false
	var tw := create_tween()
	tw.tween_property(_death, "color:a", 1.0, 0.18)
	tw.parallel().tween_property(_death_label, "modulate:a", 1.0, 0.18)
	tw.parallel().tween_property(_death_sub, "modulate:a", 1.0, 0.18)
	await get_tree().create_timer(1.2).timeout
	var tw2 := create_tween()
	tw2.tween_property(_death, "color:a", 0.0, 0.5)
	tw2.parallel().tween_property(_death_label, "modulate:a", 0.0, 0.5)
	tw2.parallel().tween_property(_death_sub, "modulate:a", 0.0, 0.5)


func toast(text: String) -> void:
	subtitle(text, 3.0)


func _process(delta: float) -> void:
	_blink += delta
	if _rec_dot != null:
		_rec_dot.modulate.a = 1.0 if fmod(_blink, 1.2) < 0.78 else 0.06
	if _sub_timer > 0.0:
		_sub_timer -= delta
		if _sub_timer <= 0.0:
			_subtitle.visible = false
