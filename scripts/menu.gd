class_name Menu
extends CanvasLayer
## Menu principal em VHS: fita, título com aberração, ficha da run e opções.

signal new_game_requested
signal continue_requested
signal quit_requested

var _root: Control
var _continue_button: Button
var _new_button: Button
var _noise: ColorRect
var _blink: float = 0.0
var _clock := 0.0
var _rec: Label
var _timecode: Label
var _save_info: Label
var _music: AudioStreamPlayer
var _ui: AudioStreamPlayer
var _hover_sound: AudioStream = null
var _click_sound: AudioStream = null
var _options: Control
var _warning: Control
var _sens_slider: HSlider
var _vol_slider: HSlider


func _ready() -> void:
	layer = 60
	_build()
	_build_options()
	_build_warning()
	_build_audio()


func _build_audio() -> void:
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
	_ui = AudioStreamPlayer.new()
	_ui.bus = &"UI"
	_ui.volume_db = -14.0
	add_child(_ui)
	if ResourceLoader.exists("res://assets/audio/ui_hover.wav"):
		_hover_sound = load("res://assets/audio/ui_hover.wav")
	if ResourceLoader.exists("res://assets/audio/ui_click.wav"):
		_click_sound = load("res://assets/audio/ui_click.wav")


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var tint := ColorRect.new()
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	tint.color = Color(0.008, 0.010, 0.008, 0.12)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(tint)

	_noise = ColorRect.new()
	_noise.set_anchors_preset(Control.PRESET_FULL_RECT)
	_noise.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/menu_bg.gdshader")
	_noise.material = mat
	_root.add_child(_noise)

	# gradiente escuro à esquerda para o texto respirar sobre o corredor 3D
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.005, 0.007, 0.005, 0.96), Color(0.005, 0.007, 0.005, 0.72), Color(0.005, 0.007, 0.005, 0.0), Color(0.005, 0.007, 0.005, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 0.36, 0.58, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.width = 900
	gtex.height = 8
	gtex.fill_from = Vector2(0, 0)
	gtex.fill_to = Vector2(1, 0)
	var grad_rect := TextureRect.new()
	grad_rect.texture = gtex
	grad_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	grad_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grad_rect.stretch_mode = TextureRect.STRETCH_SCALE
	grad_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(grad_rect)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 64)
	margin.add_theme_constant_override("margin_right", 64)
	margin.add_theme_constant_override("margin_top", 44)
	margin.add_theme_constant_override("margin_bottom", 38)
	_root.add_child(margin)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_BEGIN
	v.add_theme_constant_override("separation", 8)
	margin.add_child(v)

	var top := HBoxContainer.new()
	v.add_child(top)
	_rec = Label.new()
	_rec.text = "● REC"
	_rec.add_theme_font_override("font", UiFonts.mono())
	_rec.add_theme_font_size_override("font_size", 16)
	_rec.add_theme_color_override("font_color", Color(0.82, 0.07, 0.07))
	top.add_child(_rec)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	_timecode = Label.new()
	_timecode.text = "SP  0:00:00:00"
	_timecode.add_theme_font_override("font", UiFonts.mono())
	_timecode.add_theme_font_size_override("font_size", 14)
	_timecode.add_theme_color_override("font_color", Color(0.72, 0.74, 0.66))
	top.add_child(_timecode)

	var gap := Control.new()
	gap.custom_minimum_size.y = 42
	v.add_child(gap)

	# título com fantasmas de chroma
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(620, 96)
	v.add_child(holder)
	for ghost: Array in [[Vector2(3, 1), Color(0.55, 0.06, 0.05, 0.55)], [Vector2(-3, -1), Color(0.06, 0.30, 0.34, 0.35)]]:
		var gl := Label.new()
		gl.text = "DREAMMAZE"
		gl.position = ghost[0]
		gl.add_theme_font_override("font", UiFonts.display())
		gl.add_theme_font_size_override("font_size", 82)
		gl.add_theme_color_override("font_color", ghost[1])
		holder.add_child(gl)
	var title := Label.new()
	title.text = "DREAMMAZE"
	title.add_theme_font_override("font", UiFonts.display())
	title.add_theme_font_size_override("font_size", 82)
	title.add_theme_color_override("font_color", Color(0.90, 0.90, 0.82))
	holder.add_child(title)

	var sub := Label.new()
	sub.text = "C A R L I T O"
	sub.add_theme_font_override("font", UiFonts.display())
	sub.add_theme_font_size_override("font_size", 28)
	sub.add_theme_color_override("font_color", Color(0.76, 0.10, 0.10))
	v.add_child(sub)

	var tag := Label.new()
	tag.text = "ARQUIVO DE CARLITO  ·  PROJETO RAM / SETOR 04  ·  FITA 04"
	tag.add_theme_font_override("font", UiFonts.mono())
	tag.add_theme_font_size_override("font_size", 12)
	tag.add_theme_color_override("font_color", Color(0.58, 0.60, 0.52))
	v.add_child(tag)

	var gap2 := Control.new()
	gap2.custom_minimum_size.y = 26
	v.add_child(gap2)

	_continue_button = _make_button(v, "CONTINUAR GRAVAÇÃO", func() -> void: continue_requested.emit())
	_new_button = _make_button(v, "NOVA GRAVAÇÃO", _show_warning)
	_make_button(v, "OPÇÕES", _open_options)
	_make_button(v, "DESLIGAR", func() -> void: quit_requested.emit())

	var flex := Control.new()
	flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(flex)

	var warn := Label.new()
	warn.text = "AVISO: distorção de imagem, som alto e perseguição.\nUse fones. Não há combate. Correr faz barulho."
	warn.add_theme_font_override("font", UiFonts.serif())
	warn.add_theme_font_size_override("font_size", 14)
	warn.add_theme_color_override("font_color", Color(0.56, 0.56, 0.48))
	v.add_child(warn)

	var foot := Label.new()
	foot.text = "v0.3 · GODOT 4.7 · 03/12/2026"
	foot.add_theme_font_override("font", UiFonts.mono())
	foot.add_theme_font_size_override("font_size", 11)
	foot.add_theme_color_override("font_color", Color(0.36, 0.37, 0.32))
	v.add_child(foot)

	_build_file_panel()


func _build_file_panel() -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -364.0
	panel.offset_right = -64.0
	panel.offset_top = -150.0
	panel.offset_bottom = 150.0
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.015, 0.019, 0.015, 0.72)
	st.border_color = Color(0.28, 0.31, 0.24)
	st.set_border_width_all(1)
	st.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", st)
	_root.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	panel.add_child(v)

	var tag := Label.new()
	tag.text = "FICHA DA FITA"
	tag.add_theme_font_override("font", UiFonts.mono())
	tag.add_theme_font_size_override("font_size", 12)
	tag.add_theme_color_override("font_color", Color(0.72, 0.18, 0.15))
	v.add_child(tag)

	_save_info = Label.new()
	_save_info.text = "SEM GRAVAÇÃO"
	_save_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_save_info.custom_minimum_size.x = 268
	_save_info.add_theme_font_override("font", UiFonts.mono())
	_save_info.add_theme_font_size_override("font_size", 12)
	_save_info.add_theme_color_override("font_color", Color(0.78, 0.78, 0.68))
	v.add_child(_save_info)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color(0.28, 0.30, 0.24)
	v.add_child(rule)

	var help := Label.new()
	help.text = "WASD  mover\nMOUSE  olhar\nSHIFT  correr\nCTRL   agachar\nE      interagir\nF      visão noturna\nESC    pausa"
	help.add_theme_font_override("font", UiFonts.mono())
	help.add_theme_font_size_override("font_size", 11)
	help.add_theme_color_override("font_color", Color(0.55, 0.57, 0.50))
	v.add_child(help)


func _make_button(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = "  " + text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(400, 44)
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_color_override("font_color", Color(0.80, 0.82, 0.74))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.94, 0.80))
	b.add_theme_color_override("font_pressed_color", Color(0.9, 0.2, 0.2))
	b.add_theme_stylebox_override("normal", _style(Color(0.02, 0.026, 0.02, 0.80), Color(0.20, 0.22, 0.18)))
	b.add_theme_stylebox_override("hover", _style(Color(0.07, 0.075, 0.06, 0.92), Color(0.62, 0.13, 0.11)))
	b.add_theme_stylebox_override("pressed", _style(Color(0.10, 0.05, 0.05, 0.95), Color(0.75, 0.16, 0.14)))
	b.add_theme_stylebox_override("focus", _focus_style())
	b.mouse_entered.connect(func() -> void: _play_hover())
	b.pressed.connect(func() -> void:
		_play_click()
		cb.call())
	parent.add_child(b)
	return b


func _play_hover() -> void:
	if _hover_sound != null:
		_ui.stream = _hover_sound
		_ui.pitch_scale = randf_range(0.94, 1.06)
		_ui.play()


func _play_click() -> void:
	if _click_sound != null:
		_ui.stream = _click_sound
		_ui.pitch_scale = randf_range(0.96, 1.04)
		_ui.play()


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
	s.bg_color = Color(0.10, 0.045, 0.04, 0.95)
	s.border_color = Color(0.78, 0.13, 0.11)
	s.set_border_width_all(1)
	s.border_width_left = 5
	s.set_content_margin_all(8)
	s.content_margin_left = 14
	return s


func _build_options() -> void:
	_options = _overlay_base()
	var panel := _overlay_panel(_options, Vector2(520, 420))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)

	var title := Label.new()
	title.text = "OPÇÕES"
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.88, 0.88, 0.78))
	v.add_child(title)

	_vol_slider = _slider_row(v, "VOLUME", 0, 100, float(Game.settings.get("master", 0.85)) * 100.0)
	_vol_slider.value_changed.connect(func(val: float) -> void:
		Game.settings["master"] = val / 100.0
		Game.apply_settings()
		Game.save_settings())
	_sens_slider = _slider_row(v, "SENSIBILIDADE", 20, 250, float(Game.settings.get("sensitivity", 1.0)) * 100.0)
	_sens_slider.value_changed.connect(func(val: float) -> void:
		Game.settings["sensitivity"] = val / 100.0
		Game.save_settings())

	var full := Button.new()
	full.text = ("[X]  TELA CHEIA" if bool(Game.settings.get("fullscreen", false)) else "[  ]  TELA CHEIA")
	full.flat = true
	full.alignment = HORIZONTAL_ALIGNMENT_LEFT
	full.add_theme_font_override("font", UiFonts.mono())
	full.add_theme_font_size_override("font_size", 13)
	full.add_theme_color_override("font_color", Color(0.68, 0.72, 0.62))
	full.add_theme_color_override("font_hover_color", Color(0.94, 0.90, 0.74))
	full.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	full.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	full.pressed.connect(func() -> void:
		_play_click()
		var on := not bool(Game.settings.get("fullscreen", false))
		Game.settings["fullscreen"] = on
		full.text = "[X]  TELA CHEIA" if on else "[  ]  TELA CHEIA"
		Game.apply_settings()
		Game.save_settings())
	v.add_child(full)

	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	v.add_child(gap)
	var back := Button.new()
	back.text = "VOLTAR"
	back.custom_minimum_size = Vector2(180, 40)
	back.add_theme_font_override("font", UiFonts.mono())
	back.pressed.connect(func() -> void:
		_play_click()
		_options.visible = false)
	v.add_child(back)


func _slider_row(parent: VBoxContainer, label: String, lo: float, hi: float, value: float) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	var lab := Label.new()
	lab.text = label
	lab.custom_minimum_size.x = 150
	lab.add_theme_font_override("font", UiFonts.mono())
	lab.add_theme_font_size_override("font_size", 13)
	row.add_child(lab)
	var sl := HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = 1
	sl.value = value
	sl.custom_minimum_size = Vector2(280, 22)
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.10, 0.11, 0.09, 0.9)
	track.border_color = Color(0.32, 0.36, 0.29)
	track.border_width_bottom = 1
	sl.add_theme_stylebox_override("slider", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.44, 0.58, 0.40, 0.9)
	sl.add_theme_stylebox_override("grabber_area", fill)
	sl.add_theme_stylebox_override("grabber_area_highlight", fill)
	row.add_child(sl)
	return sl


func _build_warning() -> void:
	_warning = _overlay_base()
	var panel := _overlay_panel(_warning, Vector2(620, 360))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	var title := Label.new()
	title.text = "ANTES DE GRAVAR"
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.85, 0.12, 0.10))
	v.add_child(title)
	var body := Label.new()
	body.text = "Este material contém escuridão, distorção de imagem, som alto e uma criatura que persegue você.\n\nNão há combate. Correr faz barulho. A bateria da câmera é finita. Se ela acabar, a visão noturna morre com ela.\n\nGrave com fones."
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = 540
	body.add_theme_font_override("font", UiFonts.serif())
	body.add_theme_font_size_override("font_size", 16)
	body.add_theme_color_override("font_color", Color(0.74, 0.73, 0.64))
	v.add_child(body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)
	var accept := Button.new()
	accept.text = "ACEITAR E GRAVAR"
	accept.custom_minimum_size = Vector2(220, 42)
	accept.add_theme_font_override("font", UiFonts.mono())
	accept.pressed.connect(func() -> void:
		_play_click()
		_warning.visible = false
		new_game_requested.emit())
	row.add_child(accept)
	var back := Button.new()
	back.text = "VOLTAR"
	back.custom_minimum_size = Vector2(140, 42)
	back.add_theme_font_override("font", UiFonts.mono())
	back.pressed.connect(func() -> void:
		_play_click()
		_warning.visible = false)
	row.add_child(back)


func _overlay_base() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.visible = false
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(c)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.78)
	c.add_child(dim)
	return c


func _overlay_panel(parent: Control, size: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size = size
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.025, 0.032, 0.025, 0.98)
	st.border_color = Color(0.38, 0.42, 0.32)
	st.set_border_width_all(2)
	st.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", st)
	parent.add_child(panel)
	return panel


func _open_options() -> void:
	_play_click()
	_vol_slider.value = float(Game.settings.get("master", 0.85)) * 100.0
	_sens_slider.value = float(Game.settings.get("sensitivity", 1.0)) * 100.0
	_options.visible = true


func _show_warning() -> void:
	_play_click()
	_warning.visible = true


func open(has_save: bool) -> void:
	visible = true
	_options.visible = false
	_warning.visible = false
	if _music.stream != null and not _music.playing:
		_music.play()
	_continue_button.disabled = not has_save
	_continue_button.modulate.a = 1.0 if has_save else 0.35
	if has_save:
		var doors: Dictionary = Game.run.get("doors", {})
		var deaths := int(Game.run.get("deaths", 0))
		_save_info.text = "TEMPO  %s\nMORTES  %d\nSALAS  %d / 8\nSEED  %d" % [Game.playtime_text(), deaths, doors.size(), int(Game.run.get("seed", 0))]
		_continue_button.grab_focus()
	else:
		_save_info.text = "SEM GRAVAÇÃO\n\nNenhuma fita anterior.\nA primeira gravação começa do zero."
		_new_button.grab_focus()


func close() -> void:
	visible = false
	if _music.playing:
		_music.stop()


func _process(delta: float) -> void:
	_blink += delta
	_clock += delta
	if _noise != null:
		var m := _noise.material as ShaderMaterial
		if m != null:
			m.set_shader_parameter("time_offset", _blink)
	if _rec != null:
		_rec.modulate.a = 1.0 if fmod(_blink, 1.2) < 0.78 else 0.15
	if _timecode != null:
		var s := int(_clock)
		_timecode.text = "SP  0:%02d:%02d:%02d" % [int(s / 60), s % 60, int(_clock * 24) % 24]
