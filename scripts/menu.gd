class_name Menu
extends CanvasLayer
## Menu principal em VHS: fita, título com aberração, ficha da run e opções.

signal new_game_requested
signal continue_requested
signal quit_requested

var _root: Control
var _continue_button: Button
var _new_button: Button
var _buttons: Array[Button] = []
var _noise: ColorRect
var _blink: float = 0.0
var _clock := 0.0
var _rec: Label
var _timecode: Label
var _save_info: Label
var _ui: AudioStreamPlayer
var _hover_sound: AudioStream = null
var _click_sound: AudioStream = null
var _options: Control
var _warning: Control
var _sens_slider: HSlider
var _vol_slider: HSlider
var _ui_slider: HSlider
var _vhs_slider: HSlider


func _ready() -> void:
	layer = 60
	_build()
	_build_options()
	_build_warning()
	_build_audio()
	if "--menuoptions" in OS.get_cmdline_user_args():
		call_deferred("_open_options")


func _build_audio() -> void:
	Music.play("menu", 1.2)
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
	_root.theme = ArchiveTheme.theme()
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
	margin.add_theme_constant_override("margin_left", 72)
	margin.add_theme_constant_override("margin_right", 72)
	margin.add_theme_constant_override("margin_top", 42)
	margin.add_theme_constant_override("margin_bottom", 34)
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
	sub.text = "C A R L I T O   P A S C O A L"
	sub.add_theme_font_override("font", UiFonts.serif())
	sub.add_theme_font_size_override("font_size", 30)
	sub.add_theme_color_override("font_color", Color(0.88, 0.24, 0.18))
	v.add_child(sub)

	var tag := Label.new()
	tag.text = "CAPÍTULO 1  ·  PROJETO RAM / SETOR 04  ·  FITA 04"
	tag.add_theme_font_override("font", UiFonts.mono())
	tag.add_theme_font_size_override("font_size", 13)
	tag.add_theme_color_override("font_color", Color(0.64, 0.65, 0.55))
	v.add_child(tag)

	var title_rule := ColorRect.new()
	title_rule.custom_minimum_size = Vector2(520, 1)
	title_rule.color = ArchiveTokens.AMBER
	title_rule.modulate.a = 0.62
	title_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(title_rule)

	var gap2 := Control.new()
	gap2.custom_minimum_size.y = 22
	v.add_child(gap2)

	_continue_button = _make_button(v, "CONTINUAR GRAVAÇÃO", func() -> void: continue_requested.emit())
	_new_button = _make_button(v, "NOVA GRAVAÇÃO", _show_warning)
	var options_button := _make_button(v, "OPÇÕES", _open_options)
	var quit_button := _make_button(v, "DESLIGAR", func() -> void: quit_requested.emit())
	_buttons = [_continue_button, _new_button, options_button, quit_button]
	for i in _buttons.size():
		var b := _buttons[i]
		b.focus_neighbor_top = _buttons[(i - 1 + _buttons.size()) % _buttons.size()].get_path()
		b.focus_neighbor_bottom = _buttons[(i + 1) % _buttons.size()].get_path()
		b.focus_next = b.focus_neighbor_bottom
		b.focus_previous = b.focus_neighbor_top

	var tape_rule := ColorRect.new()
	tape_rule.custom_minimum_size = Vector2(520, 1)
	tape_rule.color = ArchiveTokens.LINE
	tape_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(tape_rule)
	_save_info = Label.new()
	_save_info.text = "SEM GRAVAÇÃO ANTERIOR"
	_save_info.add_theme_font_override("font", UiFonts.mono())
	_save_info.add_theme_font_size_override("font_size", 12)
	_save_info.add_theme_color_override("font_color", Color(0.72, 0.73, 0.63))
	v.add_child(_save_info)

	var flex := Control.new()
	flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(flex)

	var warn := Label.new()
	warn.text = "AVISO: distorção de imagem, som alto e perseguição.\nUse fones. Não há combate. Correr faz barulho."
	warn.add_theme_font_override("font", UiFonts.serif())
	warn.add_theme_font_size_override("font_size", 15)
	warn.add_theme_color_override("font_color", Color(0.72, 0.70, 0.60))
	v.add_child(warn)

	var foot := Label.new()
	foot.text = "v0.7 · GODOT 4.7 · 03/12/2026"
	foot.add_theme_font_override("font", UiFonts.mono())
	foot.add_theme_font_size_override("font_size", 12)
	foot.add_theme_color_override("font_color", Color(0.42, 0.43, 0.37))
	v.add_child(foot)

	_build_tape_deck()


func _build_tape_deck() -> void:
	var deck := TapeDeck.new()
	deck.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	deck.offset_left = -392.0
	deck.offset_right = -64.0
	deck.offset_top = -206.0
	deck.offset_bottom = -42.0
	deck.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(deck)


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
	help.text = "WASD  mover\nMOUSE  olhar\nSHIFT  correr\nCTRL   agachar\nE      interagir\nF      visão noturna\nM      mapa de portas\nESC    pausa"
	help.add_theme_font_override("font", UiFonts.mono())
	help.add_theme_font_size_override("font_size", 11)
	help.add_theme_color_override("font_color", Color(0.55, 0.57, 0.50))
	v.add_child(help)


func _make_button(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = "  " + text
	b.set_meta("base_text", text)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(470, 44)
	b.add_theme_font_override("font", UiFonts.serif())
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_color_override("font_color", Color(0.80, 0.82, 0.74))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.94, 0.80))
	b.add_theme_color_override("font_focus_color", ArchiveTokens.BONE)
	b.add_theme_color_override("font_pressed_color", Color(0.95, 0.25, 0.18))
	b.add_theme_stylebox_override("normal", _row_style(Color(0, 0, 0, 0), Color(0.20, 0.22, 0.18), 0))
	b.add_theme_stylebox_override("hover", _row_style(Color(0.10, 0.085, 0.055, 0.62), ArchiveTokens.AMBER, 2))
	b.add_theme_stylebox_override("pressed", _row_style(Color(0.16, 0.05, 0.035, 0.92), ArchiveTokens.RECORD, 4))
	b.add_theme_stylebox_override("focus", _row_style(Color(0.075, 0.070, 0.050, 0.70), ArchiveTokens.RECORD, 4))
	b.mouse_entered.connect(func() -> void:
		_play_hover()
		if not b.has_focus():
			b.text = "> " + str(b.get_meta("base_text")))
	b.mouse_exited.connect(func() -> void:
		if not b.has_focus():
			b.text = "  " + str(b.get_meta("base_text")))
	b.focus_entered.connect(func() -> void:
		b.text = "> " + str(b.get_meta("base_text")))
	b.focus_exited.connect(func() -> void:
		b.text = "  " + str(b.get_meta("base_text")))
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


func _row_style(bg: Color, border: Color, left_width: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(0)
	s.border_width_bottom = 1
	if left_width > 0:
		s.border_width_left = left_width
	s.set_content_margin_all(8)
	s.content_margin_left = 18
	s.content_margin_right = 12
	return s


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
	var panel := _overlay_panel(_options, Vector2(600, 540))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)

	var title := Label.new()
	title.text = "CALIBRAGEM DA FITA"
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.88, 0.88, 0.78))
	v.add_child(title)
	var hint := Label.new()
	hint.text = "AJUSTES CONVENCIONAIS  //  APLICADOS NA HORA"
	hint.add_theme_font_override("font", UiFonts.mono())
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	v.add_child(hint)

	_vol_slider = _slider_row(v, "VOLUME", 0, 100, float(Game.settings.get("master", 0.85)) * 100.0)
	_vol_slider.value_changed.connect(func(val: float) -> void:
		Game.settings["master"] = val / 100.0
		Game.apply_settings()
		Game.save_settings())
	_sens_slider = _slider_row(v, "SENSIBILIDADE", 20, 250, float(Game.settings.get("sensitivity", 1.0)) * 100.0)
	_sens_slider.value_changed.connect(func(val: float) -> void:
		Game.settings["sensitivity"] = val / 100.0
		Game.save_settings())
	_ui_slider = _slider_row(v, "ESCALA DA INTERFACE", 75, 150, float(Game.settings.get("ui_scale", 1.0)) * 100.0)
	_ui_slider.value_changed.connect(func(val: float) -> void:
		Game.settings["ui_scale"] = val / 100.0
		Game.apply_settings()
		Game.save_settings())
	_vhs_slider = _slider_row(v, "INTENSIDADE DA FITA", 0, 100, float(Game.settings.get("vhs_intensity", 1.0)) * 100.0)
	_vhs_slider.value_changed.connect(func(val: float) -> void:
		Game.settings["vhs_intensity"] = val / 100.0
		Game.save_settings())

	_toggle_option(v, "LEGENDAS", "subtitles")
	_toggle_option(v, "TELA CHEIA", "fullscreen", true)
	_toggle_option(v, "FOTOSSENSIBILIDADE", "photosensitivity")

	var controls := Label.new()
	controls.text = "WASD MOVER   ·   E INTERAGIR   ·   F VISÃO NOTURNA   ·   M MAPA   ·   ESC PAUSA"
	controls.add_theme_font_override("font", UiFonts.mono())
	controls.add_theme_font_size_override("font_size", 11)
	controls.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	v.add_child(controls)

	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	v.add_child(gap)
	var back := Button.new()
	back.text = "VOLTAR"
	back.custom_minimum_size = Vector2(180, 40)
	back.add_theme_font_override("font", UiFonts.mono())
	back.pressed.connect(func() -> void:
		_play_click()
		_options.visible = false
		_restore_menu_focus())
	v.add_child(back)


func _toggle_option(parent: VBoxContainer, label: String, key: String, apply := false) -> void:
	var b := Button.new()
	var on := bool(Game.settings.get(key, true))
	b.text = ("[X]  " if on else "[  ]  ") + label
	b.flat = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", Color(0.68, 0.72, 0.62))
	b.add_theme_color_override("font_hover_color", ArchiveTokens.AMBER)
	b.add_theme_color_override("font_focus_color", ArchiveTokens.BONE)
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus", _row_style(Color(0.075, 0.065, 0.045, 0.82), ArchiveTokens.RECORD, 4))
	b.pressed.connect(func() -> void:
		_play_click()
		var now := not bool(Game.settings.get(key, true))
		Game.settings[key] = now
		b.text = ("[X]  " if now else "[  ]  ") + label
		if apply:
			Game.apply_settings()
		Game.save_settings())
	parent.add_child(b)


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
		_warning.visible = false
		_restore_menu_focus())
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
	_ui_slider.value = float(Game.settings.get("ui_scale", 1.0)) * 100.0
	_vhs_slider.value = float(Game.settings.get("vhs_intensity", 1.0)) * 100.0
	_set_menu_focus(false)
	_options.visible = true
	_vol_slider.grab_focus()


func _set_menu_focus(enabled: bool) -> void:
	for b in _buttons:
		b.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE


func _restore_menu_focus() -> void:
	_set_menu_focus(true)
	if _continue_button != null and not _continue_button.disabled:
		_continue_button.grab_focus()
	elif _new_button != null:
		_new_button.grab_focus()


func _show_warning() -> void:
	_play_click()
	_set_menu_focus(false)
	_warning.visible = true


func open(has_save: bool) -> void:
	visible = true
	_options.visible = false
	_warning.visible = false
	_set_menu_focus(true)
	Music.play("menu", 1.2)
	_continue_button.disabled = not has_save
	_continue_button.modulate.a = 1.0 if has_save else 0.35
	if has_save:
		var doors: Dictionary = Game.run.get("doors", {})
		var deaths := int(Game.run.get("deaths", 0))
		_save_info.text = "TEMPO %s   ·   MORTES %d   ·   SALAS %d / 10   ·   SEED %d" % [Game.playtime_text(), deaths, doors.size(), int(Game.run.get("seed", 0))]
		_continue_button.grab_focus()
	else:
		_save_info.text = "SEM GRAVAÇÃO ANTERIOR   ·   A FITA COMEÇA DO ZERO"
		_new_button.grab_focus()


func close() -> void:
	visible = false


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
