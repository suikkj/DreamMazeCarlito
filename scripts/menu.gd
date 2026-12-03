class_name Menu
extends CanvasLayer
## Menu principal em VHS: título, fita, aviso e ações.

signal new_game_requested
signal continue_requested
signal quit_requested

var _root: Control
var _continue_button: Button
var _new_button: Button
var _noise: ColorRect
var _blink: float = 0.0
var _rec: Label
var _music: AudioStreamPlayer


func _ready() -> void:
	layer = 60
	_build()
	_music = AudioStreamPlayer.new()
	_music.bus = &"Music"
	_music.volume_db = -12.0
	if ResourceLoader.exists("res://assets/audio/music_menu.wav"):
		var s: AudioStream = load("res://assets/audio/music_menu.wav")
		if s is AudioStreamWAV:
			var w := s as AudioStreamWAV
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
			w.loop_end = int(w.get_length() * w.mix_rate)
		_music.stream = s
	add_child(_music)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.015, 0.018, 0.014)
	_root.add_child(bg)

	_noise = ColorRect.new()
	_noise.set_anchors_preset(Control.PRESET_FULL_RECT)
	_noise.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/menu_bg.gdshader")
	_noise.material = mat
	_root.add_child(_noise)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 72)
	margin.add_theme_constant_override("margin_right", 72)
	margin.add_theme_constant_override("margin_top", 54)
	margin.add_theme_constant_override("margin_bottom", 46)
	_root.add_child(margin)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_BEGIN
	v.add_theme_constant_override("separation", 8)
	margin.add_child(v)

	var top := HBoxContainer.new()
	v.add_child(top)
	var rec := Label.new()
	rec.text = "● REC"
	rec.add_theme_font_override("font", UiFonts.mono())
	rec.add_theme_font_size_override("font_size", 16)
	rec.add_theme_color_override("font_color", Color(0.78, 0.08, 0.08))
	top.add_child(rec)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var tc := Label.new()
	tc.text = "SP  0:00:00:00"
	tc.add_theme_font_override("font", UiFonts.mono())
	tc.add_theme_font_size_override("font_size", 14)
	tc.add_theme_color_override("font_color", Color(0.70, 0.72, 0.64))
	top.add_child(tc)

	var gap := Control.new()
	gap.custom_minimum_size.y = 64
	v.add_child(gap)

	var title := Label.new()
	title.text = "DREAMMAZE"
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 78)
	title.add_theme_color_override("font_color", Color(0.88, 0.88, 0.80))
	title.add_theme_constant_override("outline_size", 0)
	v.add_child(title)

	var sub := Label.new()
	sub.text = "C A R L I T O"
	sub.add_theme_font_override("font", UiFonts.mono())
	sub.add_theme_font_size_override("font_size", 26)
	sub.add_theme_color_override("font_color", Color(0.72, 0.10, 0.10))
	v.add_child(sub)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(360, 2)
	rule.color = Color(0.32, 0.34, 0.28)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(rule)

	var tag := Label.new()
	tag.text = "ARQUIVO DE CARLITO  ·  PROJETO RAM / SETOR 04"
	tag.add_theme_font_override("font", UiFonts.mono())
	tag.add_theme_font_size_override("font_size", 13)
	tag.add_theme_color_override("font_color", Color(0.55, 0.57, 0.50))
	v.add_child(tag)

	var gap2 := Control.new()
	gap2.custom_minimum_size.y = 26
	v.add_child(gap2)

	_continue_button = _make_button(v, "CONTINUAR GRAVAÇÃO", func() -> void: continue_requested.emit())
	_new_button = _make_button(v, "NOVA GRAVAÇÃO", func() -> void: new_game_requested.emit())
	_make_button(v, "DESLIGAR", func() -> void: quit_requested.emit())

	var flex := Control.new()
	flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(flex)

	var warn := Label.new()
	warn.text = "AVISO: este material contém distorção de imagem, som alto e perseguição.\nUse fones. Não há combate. Correr faz barulho."
	warn.add_theme_font_override("font", UiFonts.serif())
	warn.add_theme_font_size_override("font_size", 14)
	warn.add_theme_color_override("font_color", Color(0.52, 0.52, 0.46))
	v.add_child(warn)

	var foot := Label.new()
	foot.text = "v0.1 · GODOT 4.7 · 03/12/2026"
	foot.add_theme_font_override("font", UiFonts.mono())
	foot.add_theme_font_size_override("font_size", 11)
	foot.add_theme_color_override("font_color", Color(0.35, 0.36, 0.31))
	v.add_child(foot)


func _make_button(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = "  " + text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(380, 46)
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_color", Color(0.80, 0.82, 0.74))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.78))
	b.add_theme_color_override("font_pressed_color", Color(0.9, 0.2, 0.2))
	b.add_theme_stylebox_override("normal", _style(Color(0.03, 0.035, 0.03), Color(0.18, 0.19, 0.16)))
	b.add_theme_stylebox_override("hover", _style(Color(0.07, 0.075, 0.06), Color(0.55, 0.12, 0.12)))
	b.add_theme_stylebox_override("pressed", _style(Color(0.10, 0.06, 0.06), Color(0.7, 0.15, 0.15)))
	b.add_theme_stylebox_override("focus", _focus_style())
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_content_margin_all(8)
	s.content_margin_left = 14
	return s


func _focus_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.09, 0.045, 0.04)
	s.border_color = Color(0.72, 0.12, 0.10)
	s.set_border_width_all(1)
	s.border_width_left = 5
	s.set_content_margin_all(8)
	s.content_margin_left = 14
	return s


func open(has_save: bool) -> void:
	visible = true
	if _music.stream != null and not _music.playing:
		_music.play()
	_continue_button.disabled = not has_save
	_continue_button.modulate.a = 1.0 if has_save else 0.35
	if has_save:
		_continue_button.grab_focus()
	else:
		_new_button.grab_focus()


func close() -> void:
	visible = false
	if _music.playing:
		_music.stop()


func _process(delta: float) -> void:
	_blink += delta
	if _noise != null:
		var m := _noise.material as ShaderMaterial
		if m != null:
			m.set_shader_parameter("time_offset", _blink)
