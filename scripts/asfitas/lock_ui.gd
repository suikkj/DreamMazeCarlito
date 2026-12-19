class_name AsFitasLock
extends CanvasLayer
## Fechaduras, senhas e login do Linus.
## Um único CRT para todos os teclados: o input é o mesmo; o que muda é o texto.

signal accepted(value: String)
signal rejected(attempts: int)
signal cancelled
signal lockout_started

var _active := false
var _mode := "keypad"
var _code := ""
var _expected := ""
var _alt_expected := ""
var _expected_user := "linus"
var _expected_pass := "PIEDADE2004"
var _title: Label
var _hint: Label
var _input_text := ""
var _code_length := 4
var _attempts := 0
var _max_attempts := 3
var _locked_until := 0.0
var _status_text := ""
var _user_field: LineEdit
var _pass_field: LineEdit
var _display: Label
var _status: Label
var _root: Control
var _panel: PanelContainer
var _keypad: GridContainer
var _keypad_buttons: Array[Button] = []
var _lock_note: Label
var _osd_rec: Label
var _osd_margin: MarginContainer


func _ready() -> void:
	layer = 150
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_build_osd()
	visible = false


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.76)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(660, 600)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.015, 0.028, 0.022, 0.98)
	style.border_color = Color(FoundFootageUI.OSD_WHITE, 0.55)
	style.set_border_width_all(2)
	style.shadow_color = Color(0, 0, 0, 0)
	style.shadow_size = 0
	_panel.add_theme_stylebox_override("panel", style)
	center.add_child(_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	_panel.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	margin.add_child(col)

	var top := Label.new()
	top.add_theme_font_override("font", UiFonts.mono())
	top.add_theme_font_size_override("font_size", 14)
	top.add_theme_color_override("font_color", Color(0.48, 0.67, 0.50))
	top.text = "T.U.R. // TERMINAL DE CAMPO"
	col.add_child(top)

	_title = Label.new()
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.custom_minimum_size.y = 40
	_title.add_theme_font_override("font", UiFonts.mono())
	_title.add_theme_font_size_override("font_size", 25)
	_title.add_theme_color_override("font_color", ArchiveTokens.BONE)
	col.add_child(_title)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color(0.28, 0.40, 0.30, 0.8)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)

	_hint = Label.new()
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.custom_minimum_size.y = 48
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	col.add_child(_hint)

	_display = Label.new()
	_display.custom_minimum_size.y = 54
	_display.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_display.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_display.add_theme_font_override("font", UiFonts.mono())
	_display.add_theme_font_size_override("font_size", 40)
	_display.add_theme_color_override("font_color", Color(0.58, 0.84, 0.60))
	col.add_child(_display)

	_status = Label.new()
	_status.custom_minimum_size.y = 24
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_override("font", UiFonts.mono())
	_status.add_theme_font_size_override("font_size", 14)
	_status.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	col.add_child(_status)

	_lock_note = Label.new()
	_lock_note.custom_minimum_size.y = 20
	_lock_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lock_note.add_theme_font_override("font", UiFonts.mono())
	_lock_note.add_theme_font_size_override("font_size", 14)
	_lock_note.add_theme_color_override("font_color", ArchiveTokens.RECORD)
	_lock_note.visible = false
	col.add_child(_lock_note)

	_user_field = LineEdit.new()
	_user_field.custom_minimum_size.y = 42
	_user_field.placeholder_text = "USUÁRIO"
	_user_field.add_theme_font_override("font", UiFonts.mono())
	_user_field.add_theme_font_size_override("font_size", 19)
	_user_field.visible = false
	col.add_child(_user_field)

	_pass_field = LineEdit.new()
	_pass_field.custom_minimum_size.y = 42
	_pass_field.placeholder_text = "SENHA"
	_pass_field.secret = true
	_pass_field.add_theme_font_override("font", UiFonts.mono())
	_pass_field.add_theme_font_size_override("font_size", 19)
	_pass_field.visible = false
	_pass_field.text_submitted.connect(func(_t: String) -> void: _submit())
	col.add_child(_pass_field)

	_keypad = GridContainer.new()
	_keypad.columns = 3
	_keypad.add_theme_constant_override("h_separation", 8)
	_keypad.add_theme_constant_override("v_separation", 8)
	_keypad.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_keypad)
	_build_keypad()

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(spacer)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	col.add_child(actions)

	var close := Button.new()
	close.text = "[ESC] CANCELAR"
	close.custom_minimum_size = Vector2(180, 34)
	close.add_theme_font_override("font", UiFonts.mono())
	close.add_theme_font_size_override("font_size", 14)
	close.pressed.connect(cancel)
	actions.add_child(close)

	var fill := Control.new()
	fill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actions.add_child(fill)

	var enter := Button.new()
	enter.text = "CONFIRMAR"
	enter.custom_minimum_size = Vector2(162, 34)
	enter.add_theme_font_override("font", UiFonts.mono())
	enter.add_theme_font_size_override("font_size", 14)
	enter.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	enter.pressed.connect(_submit)
	actions.add_child(enter)


func _build_keypad() -> void:
	_keypad_buttons.clear()
	var labels := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "*", "0", "#"]
	for i in range(12):
		var b := Button.new()
		b.text = labels[i]
		b.custom_minimum_size = Vector2(102, 42)
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_override("font", FoundFootageUI.font_osd())
		b.add_theme_font_size_override("font_size", 24)
		b.add_theme_color_override("font_color", FoundFootageUI.LCD_OSD)
		b.add_theme_color_override("font_focus_color", FoundFootageUI.TAPE_BLACK)
		b.add_theme_color_override("font_pressed_color", FoundFootageUI.TAPE_BLACK)
		b.add_theme_stylebox_override("focus", FoundFootageUI.invert_stylebox(4, 2))
		b.add_theme_stylebox_override("normal", _key_style(Color(0.03, 0.06, 0.045, 0.9), Color(0.20, 0.32, 0.23, 0.7)))
		b.add_theme_stylebox_override("hover", _key_style(Color(0.06, 0.10, 0.07, 1.0), FoundFootageUI.OSD_WHITE))
		b.pressed.connect(_key_pressed.bind(labels[i]))
		_keypad.add_child(b)
		_keypad_buttons.append(b)


func open_keypad(title: String, hint: String, code: String, max_attempts := 3, code_length := 4) -> void:
	_mode = "keypad"
	_title.text = title
	_hint.text = hint
	_code = code.strip_edges()
	_code_length = clampi(code_length, 1, 8)
	_expected = ""
	_input_text = ""
	_attempts = 0
	_max_attempts = max_attempts
	_locked_until = 0.0
	_set_keypad_visible(true)
	_user_field.visible = false
	_pass_field.visible = false
	_display.visible = true
	_display.text = "-".repeat(_code_length)
	_status.text = "DIGITE O CÓDIGO"
	_lock_note.visible = false
	visible = true
	_active = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func open_text(title: String, hint: String, expected: String, max_attempts := 3, alt_expected := "") -> void:
	_mode = "text"
	_title.text = title
	_hint.text = hint
	_expected = expected.strip_edges().to_upper()
	_alt_expected = alt_expected.strip_edges().to_upper()
	_code = ""
	_input_text = ""
	_attempts = 0
	_max_attempts = max_attempts
	_locked_until = 0.0
	_set_keypad_visible(false)
	_user_field.visible = false
	_pass_field.visible = false
	_display.visible = true
	_display.text = "_".repeat(_expected.length())
	_status.text = "DIGITE A PALAVRA"
	_lock_note.visible = false
	_input_text = ""
	visible = true
	_active = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func open_login() -> void:
	_mode = "login"
	_title.text = "L. LYNNUS // ACESSO"
	_hint.text = "Usuário: o nome neste monitor (L. LYNNUS). Senha: a palavra da nota amarela decifrada com o manual de criptografia, seguida do ano da foto do peixe."
	_expected = "PIEDADE2004"
	_attempts = 0
	_max_attempts = 3
	_locked_until = 0.0
	_set_keypad_visible(false)
	_user_field.visible = true
	_pass_field.visible = true
	_display.visible = false
	_display.text = ""
	_status.text = "AGUARDANDO CREDENCIAIS"
	_lock_note.visible = false
	_user_field.text = ""
	_pass_field.text = ""
	_user_field.grab_focus()
	visible = true
	_active = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _set_keypad_visible(on: bool) -> void:
	for b in _keypad_buttons:
		b.visible = on
	if _keypad != null:
		_keypad.visible = on


func _key_pressed(key: String) -> void:
	if not _active or _mode != "keypad":
		return
	if key == "*":
		_input_text = ""
	elif key == "#":
		_submit()
		return
	elif _input_text.length() < _code_length:
		_input_text += key
	_display.text = _input_text.rpad(_code_length, "-")


func _submit() -> void:
	if not _active:
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now < _locked_until:
		_status.text = "BLOQUEADO POR %d s" % int(ceil(_locked_until - now))
		return
	if _mode == "keypad":
		if _input_text == _code:
			_accepted()
		else:
			_reject("CÓDIGO INCORRETO")
	elif _mode == "text":
		var value := _input_text.strip_edges().to_upper()
		if value == _expected or (_alt_expected != "" and value == _alt_expected):
			_accepted()
		else:
			_reject("A PALAVRA NÃO FECHA")
	elif _mode == "login":
		var user := _user_field.text.strip_edges().to_lower()
		var password := _pass_field.text.strip_edges().to_upper().replace(" ", "")
		var user_clean := user.replace(".", "").replace(" ", "")
		var user_ok := user_clean == "linus" or user_clean == "lynnus" or user_clean == "llynnus" or user == _expected_user
		if user_ok and password == _expected_pass:
			_accepted()
		else:
			_reject("ACESSO NEGADO")


func _accepted() -> void:
	_active = false
	visible = false
	_status.text = ""
	Audio.play_sfx("switch", -8.0)
	accepted.emit(_input_text.strip_edges() if _mode != "login" else "linus")


func _reject(msg: String) -> void:
	_attempts += 1
	_status.text = msg + "  ·  TENTATIVA %d/%d" % [_attempts, _max_attempts]
	Audio.play_sfx("door_locked", -14.0)
	_flash_reject()
	rejected.emit(_attempts)
	if _attempts >= _max_attempts:
		_attempts = 0
		_locked_until = Time.get_ticks_msec() / 1000.0 + 30.0
		_lock_note.visible = true
		_lock_note.text = "TRAVA DE SEGURANÇA  ·  30 s  ·  ALGO SE APROXIMA"
		lockout_started.emit()
		_status.text = "BLOQUEADO"
	else:
		_lock_note.visible = false
	if _mode == "keypad":
		_input_text = ""
		_display.text = "-".repeat(_code_length)
	elif _mode == "text":
		_input_text = ""
		_display.text = "_".repeat(_expected.length())


func cancel() -> void:
	if not _active:
		return
	_active = false
	visible = false
	cancelled.emit()


## U6: OSD de camcorder sobre o CRT — `● REC` (pisca 1 Hz) + `ZOOM 3,2×` no
## topo e 4 colchetes de foco ao redor do painel (a senha nunca é mostrada).
func _build_osd() -> void:
	var ov := Control.new()
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(ov)
	var br := FoundFootageUI.SheetBrackets.new()
	br.target = _panel
	br.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	br.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.add_child(br)
	_osd_margin = MarginContainer.new()
	_osd_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_osd_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.add_child(_osd_margin)
	_apply_osd_scale()
	if not Game.settings_changed.is_connected(_apply_osd_scale):
		Game.settings_changed.connect(_apply_osd_scale)
	var m := _osd_margin
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 18)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	_osd_rec = FoundFootageUI.osd_label("● REC", 22, FoundFootageUI.REC_RED)
	top.add_child(_osd_rec)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(sp)
	var zl := FoundFootageUI.osd_label("ZOOM 3,2×", 22, FoundFootageUI.LCD_OSD)
	top.add_child(zl)
	var mid := Control.new()
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(mid)


func _apply_osd_scale() -> void:
	if _osd_margin == null:
		return
	var os := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	_osd_margin.add_theme_constant_override("margin_left", int(26.0 * os))
	_osd_margin.add_theme_constant_override("margin_right", int(26.0 * os))
	_osd_margin.add_theme_constant_override("margin_top", int(12.0 * os))
	_osd_margin.add_theme_constant_override("margin_bottom", int(10.0 * os))


func _flash_reject() -> void:
	if _panel == null or _status == null:
		return
	var base := _panel.position
	var tw := create_tween()
	for _k in 2:
		tw.tween_property(_panel, "position", base + Vector2(2, 0), 0.045)
		tw.tween_property(_panel, "position", base - Vector2(2, 0), 0.045)
		tw.tween_property(_status, "modulate:a", 0.2, 0.06)
		tw.tween_property(_status, "modulate:a", 1.0, 0.08)
	tw.tween_property(_panel, "position", base, 0.04)


func _process(_delta: float) -> void:
	if _osd_rec != null and visible:
		_osd_rec.modulate.a = 1.0 if FoundFootageUI.blink() else 0.35


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_ESCAPE:
			cancel()
			get_viewport().set_input_as_handled()
			return
		if _mode == "keypad":
			# dígitos também pelo teclado numérico (KEY_KP_0..9): antes só a
			# fileira de cima funcionava e o numpad parecia "gaveta bugada"
			var digit := -1
			if k >= KEY_0 and k <= KEY_9:
				digit = k - KEY_0
			elif k >= KEY_KP_0 and k <= KEY_KP_9:
				digit = k - KEY_KP_0
			if digit >= 0:
				_key_pressed(str(digit))
				get_viewport().set_input_as_handled()
			elif k == KEY_ENTER or k == KEY_KP_ENTER:
				_submit()
				get_viewport().set_input_as_handled()
			elif k == KEY_BACKSPACE:
				_input_text = _input_text.substr(0, max(0, _input_text.length() - 1))
				_display.text = _input_text.rpad(_code_length, "-")
				get_viewport().set_input_as_handled()
		elif _mode == "text":
			if k >= KEY_A and k <= KEY_Z:
				if _input_text.length() < 12:
					_input_text += char(k)
					_display.text = _input_text.rpad(_expected.length(), "_")
				get_viewport().set_input_as_handled()
			elif (k >= KEY_0 and k <= KEY_9) or (k >= KEY_KP_0 and k <= KEY_KP_9):
				if _input_text.length() < 12:
					var dg := (k - KEY_0) if k <= KEY_9 else (k - KEY_KP_0)
					_input_text += str(dg)
					_display.text = _input_text.rpad(_expected.length(), "_")
				get_viewport().set_input_as_handled()
			elif k == KEY_BACKSPACE:
				_input_text = _input_text.substr(0, max(0, _input_text.length() - 1))
				_display.text = _input_text.rpad(_expected.length(), "_")
				get_viewport().set_input_as_handled()
			elif k == KEY_ENTER:
				_submit()
				get_viewport().set_input_as_handled()


func _key_style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.content_margin_left = 8
	s.content_margin_right = 8
	return s
