class_name AsFitasLock
extends CanvasLayer
## Tela 08 — Cadeado/palavra GUI v5 "a TV na sala escura" (mockup 08-cadeado):
## sem painel nem teclado 2D. Fundo escuro + vinheta; bloco central: rótulo em
## Plex Mono 15 a 36 % (`gaveta 03`), posições em **Cinzel 72** (largura 86,
## gap 22, sublinhado 1 px 14 %; a posição ativa em tinta 100 %), linha de
## tentativas com bolinhas em sangue (VCR OSD 20) + texto mono 16 a 36 %,
## dicas no rodapé (`0–9`/`A–Z` digitar · ENTER tentar · ESC desistir) e
## `● REC` VCR OSD 22 sangue no topo direito. A senha nunca é mostrada.
## API/QA preservados: sinais `accepted/rejected/cancelled/lockout_started`,
## `open_keypad`, `open_text`, `open_login`, `cancel`, `_submit`, `_input_text`,
## `_attempts`, `_max_attempts`, `_locked_until`, `_user_field`, `_pass_field`,
## `_display`, `_status`, `_title`, `_hint`, `_lock_note`, `_keypad_buttons`
## (vazio na v5), `_key_pressed`, `_set_keypad_visible`, `_osd_rec` (alias).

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
var _rec: Label
var _slots_row: HBoxContainer
var _slot_labels: Array[Label] = []
var _slot_lines: Array[ColorRect] = []
var _dots: Label
var _attempts_lbl: Label
var _hints_row: HBoxContainer
var _hints_wrap: HBoxContainer
var _login_box: VBoxContainer
var _t := 0.0


func _ready() -> void:
	layer = 145
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	add_to_group("pede_teclado")      # no controle, Controle abre o teclado na tela


## Esta tela ouve tecla por tecla, sem campo de texto (o modo "login" tem campo e não precisa).
func pede_teclado() -> bool:
	return _active and _mode in ["keypad", "text"]


func _ign(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.012, 0.011, 0.010, 0.90)
	_ign(dim)
	_root.add_child(dim)
	var vig := HorrorUI.vignette(Vector2(0.60, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)

	# bloco central começa ~330/1080 (topo): VBox com espaçador expansível
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(col)
	var sp_top := Control.new()
	sp_top.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp_top.size_flags_stretch_ratio = 0.30
	_ign(sp_top)
	col.add_child(sp_top)

	_title = HorrorUI.mono("", 15, HorrorUI.DIM)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_title)
	var g0 := Control.new()
	g0.custom_minimum_size.y = 4
	_ign(g0)
	col.add_child(g0)
	_hint = HorrorUI.mono("", 15, HorrorUI.FAINT)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# mockup 08 v5: uma linha só ("gaveta 03"); a dica fica guardada para QA/API
	_hint.visible = false
	col.add_child(_hint)
	var g1 := Control.new()
	g1.custom_minimum_size.y = 50
	_ign(g1)
	col.add_child(g1)

	_slots_row = HBoxContainer.new()
	_slots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_slots_row.add_theme_constant_override("separation", 22)
	_slots_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_slots_row)

	# login (L. LINUS): dois campos de texto sem moldura no mesmo idioma
	_login_box = VBoxContainer.new()
	_login_box.visible = false
	_login_box.add_theme_constant_override("separation", 10)
	_login_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_login_box)
	_user_field = _make_field("l. linus")
	_login_box.add_child(_user_field)
	_pass_field = _make_field("piedade 2004")
	_login_box.add_child(_pass_field)

	var g2 := Control.new()
	g2.custom_minimum_size.y = 60
	_ign(g2)
	col.add_child(g2)
	var att_row := HBoxContainer.new()
	att_row.alignment = BoxContainer.ALIGNMENT_CENTER
	att_row.add_theme_constant_override("separation", 10)
	att_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(att_row)
	_dots = Label.new()
	_dots.add_theme_font_override("font", HorrorUI.font_osd())
	_dots.add_theme_font_size_override("font_size", 20)
	_dots.add_theme_color_override("font_color", HorrorUI.BLOOD)
	_dots.text = ""
	_ign(_dots)
	att_row.add_child(_dots)
	_attempts_lbl = HorrorUI.mono("", 16, HorrorUI.DIM)
	att_row.add_child(_attempts_lbl)

	var g3 := Control.new()
	g3.custom_minimum_size.y = 14
	_ign(g3)
	col.add_child(g3)
	_status = HorrorUI.mono("", 15, HorrorUI.DIM)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_status)
	_lock_note = HorrorUI.mono("", 15, HorrorUI.BLOOD)
	_lock_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lock_note.visible = false
	col.add_child(_lock_note)
	_display = HorrorUI.mono("", 15, HorrorUI.DIM)
	_display.visible = false
	col.add_child(_display)

	var sp_bot := Control.new()
	sp_bot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp_bot.size_flags_stretch_ratio = 0.70
	_ign(sp_bot)
	col.add_child(sp_bot)

	# dicas centralizadas no rodapé (bottom 92)
	var hm := MarginContainer.new()
	hm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hm.add_theme_constant_override("margin_bottom", 92)
	_ign(hm)
	_root.add_child(hm)
	_hints_wrap = HBoxContainer.new()
	_hints_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	_hints_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hm.add_child(_hints_wrap)
	_hints_row = HorrorUI.key_hints(["0–9", "digitar", "ENTER", "tentar", "ESC", "desistir"])
	_hints_row.size_flags_vertical = Control.SIZE_SHRINK_END
	_hints_wrap.add_child(_hints_row)

	# ● REC no topo direito (62 / 96)
	var tm := MarginContainer.new()
	tm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tm.add_theme_constant_override("margin_right", 96)
	tm.add_theme_constant_override("margin_top", 62)
	_ign(tm)
	_root.add_child(tm)
	var tro := HBoxContainer.new()
	_ign(tro)
	tm.add_child(tro)
	var tsp := Control.new()
	tsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ign(tsp)
	tro.add_child(tsp)
	_rec = HorrorUI.rec("● REC")
	_rec.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tro.add_child(_rec)
	_osd_rec = _rec
	_panel = null
	_keypad = null


func _make_field(placeholder: String) -> LineEdit:
	var le := LineEdit.new()
	le.placeholder_text = placeholder
	le.focus_mode = Control.FOCUS_ALL
	le.keep_editing_on_text_submit = true                    # errou a palavra, continua escrevendo
	le.custom_minimum_size = Vector2(520, 54)
	le.alignment = HORIZONTAL_ALIGNMENT_CENTER
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "focus", "read_only"]:
		le.add_theme_stylebox_override(st, empty)
	le.add_theme_font_override("font", HorrorUI.font_text())
	le.add_theme_font_size_override("font_size", 34)
	le.add_theme_color_override("font_color", HorrorUI.INK)
	le.add_theme_color_override("font_placeholder_color", HorrorUI.OFF)
	le.add_theme_color_override("caret_color", HorrorUI.BLOOD)
	le.text_submitted.connect(func(_t: String) -> void: _submit())
	return le


func _build_osd() -> void:
	pass


func _apply_osd_scale() -> void:
	pass


func _slot_count() -> int:
	if _mode == "text":
		return maxi(1, _expected.length())
	return clampi(_code_length, 1, 8)


func _active_index() -> int:
	return _input_text.length()


func _refresh_slots() -> void:
	for c in _slots_row.get_children():
		c.queue_free()
	_slot_labels.clear()
	_slot_lines.clear()
	var n := _slot_count()
	var pad := "_" if _mode != "keypad" else "_"
	for i in n:
		var ch := pad
		if i < _input_text.length():
			ch = _input_text.substr(i, 1).to_upper()
		var cell := VBoxContainer.new()
		cell.custom_minimum_size.x = 86
		cell.add_theme_constant_override("separation", 8)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_slots_row.add_child(cell)
		var l := Label.new()
		l.text = ch
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var fv := FontVariation.new()
		fv.base_font = HorrorUI.font_title()
		l.add_theme_font_override("font", fv)
		l.add_theme_font_size_override("font_size", 72)
		l.add_theme_color_override("font_color", HorrorUI.INK)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
		l.add_theme_constant_override("shadow_offset_x", 2)
		l.add_theme_constant_override("shadow_offset_y", 2)
		_ign(l)
		cell.add_child(l)
		var line := ColorRect.new()
		line.custom_minimum_size.y = 1
		line.color = Color(HorrorUI.INK, 1.0) if i == _active_index() else HorrorUI.FAINT
		_ign(line)
		cell.add_child(line)
		_slot_labels.append(l)
		_slot_lines.append(line)
	if _display != null:
		_display.text = _input_text.rpad(n, "-" if _mode == "keypad" else "_")


func _refresh_attempts() -> void:
	if _dots == null:
		return
	var used := mini(_attempts, _max_attempts)
	_dots.text = "● ".repeat(used).strip_edges()
	var left := maxi(0, _max_attempts - used)
	if left == 0:
		_attempts_lbl.text = "trava de segurança"
	elif left == 1:
		_attempts_lbl.text = "○ uma tentativa"
	else:
		_attempts_lbl.text = "○ %d tentativas" % left


func _refresh_hints() -> void:
	if _hints_wrap == null:
		return
	for c in _hints_wrap.get_children():
		c.queue_free()
	var entries: Array = ["0–9", "digitar", "ENTER", "tentar", "ESC", "desistir"]
	if _mode == "text":
		entries = ["A–Z", "letra", "ENTER", "tentar", "ESC", "desistir"]
	elif _mode == "login":
		entries = ["ENTER", "tentar", "ESC", "desistir"]
	_hints_row = HorrorUI.key_hints(entries)
	_hints_row.size_flags_vertical = Control.SIZE_SHRINK_END
	_hints_wrap.add_child(_hints_row)


func _refresh_ui() -> void:
	_slots_row.visible = _mode != "login"
	_login_box.visible = _mode == "login"
	_refresh_slots()
	_refresh_attempts()
	_refresh_hints()


func open_keypad(title: String, hint: String, code: String, max_attempts := 3, code_length := 4) -> void:
	_mode = "keypad"
	_title.text = title.to_lower()
	_hint.text = hint.to_lower()
	_code = code.strip_edges()
	_code_length = clampi(code_length, 1, 8)
	_expected = ""
	_input_text = ""
	_attempts = 0
	_max_attempts = max_attempts
	_locked_until = 0.0
	_user_field.visible = false
	_pass_field.visible = false
	_status.text = ""
	_lock_note.visible = false
	_refresh_ui()
	visible = true
	_active = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func open_text(title: String, hint: String, expected: String, max_attempts := 3, alt_expected := "") -> void:
	_mode = "text"
	_title.text = title.to_lower()
	_hint.text = hint.to_lower()
	_expected = expected.strip_edges().to_upper()
	_alt_expected = alt_expected.strip_edges().to_upper()
	_code = ""
	_input_text = ""
	_attempts = 0
	_max_attempts = max_attempts
	_locked_until = 0.0
	_user_field.visible = false
	_pass_field.visible = false
	_status.text = ""
	_lock_note.visible = false
	_refresh_ui()
	visible = true
	_active = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func open_login() -> void:
	_mode = "login"
	_title.text = "l. linus // acesso"
	_hint.text = "usuário: o nome neste monitor (l. linus). senha: a palavra da nota amarela decifrada com o manual de criptografia."
	_expected = "PIEDADE2004"
	_attempts = 0
	_max_attempts = 3
	_locked_until = 0.0
	_status.text = ""
	_lock_note.visible = false
	_user_field.visible = true
	_pass_field.visible = true
	_user_field.text = ""
	_pass_field.text = ""
	_refresh_ui()
	_user_field.grab_focus()
	visible = true
	_active = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _set_keypad_visible(_on: bool) -> void:
	pass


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
	_refresh_slots()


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
		var user_ok := user_clean == "linus" or user_clean == "llinus" or user_clean == "lynnus" or user_clean == "llynnus" or user == _expected_user
		if user_ok and password == _expected_pass:
			_accepted()
		else:
			_reject("ACESSO NEGADO")


func _accepted() -> void:
	_active = false
	visible = false
	_status.text = ""
	Audio.play_sfx("lock_accept", -8.0)
	accepted.emit(_input_text.strip_edges() if _mode != "login" else "linus")


func _reject(msg: String) -> void:
	_attempts += 1
	_status.text = msg + "  ·  TENTATIVA %d/%d" % [_attempts, _max_attempts]
	Audio.play_sfx("lock_reject", -12.0)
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
		_refresh_slots()
	elif _mode == "text":
		_input_text = ""
		_refresh_slots()
	_refresh_attempts()


func cancel() -> void:
	if not _active:
		return
	_active = false
	visible = false
	cancelled.emit()


func _flash_reject() -> void:
	if _status == null:
		return
	var base := _slots_row.position
	var tw := create_tween()
	for _k in 2:
		tw.tween_property(_slots_row, "position", base + Vector2(2, 0), 0.045)
		tw.tween_property(_slots_row, "position", base - Vector2(2, 0), 0.045)
		tw.tween_property(_status, "modulate:a", 0.2, 0.06)
		tw.tween_property(_status, "modulate:a", 1.0, 0.08)
	tw.tween_property(_slots_row, "position", base, 0.04)


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _rec != null:
		_rec.modulate.a = 1.0 if fmod(_t, 1.0) < 0.5 else 0.35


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
				_refresh_slots()
				get_viewport().set_input_as_handled()
		elif _mode == "text":
			if k >= KEY_A and k <= KEY_Z:
				if _input_text.length() < _slot_count():
					_input_text += char(k)
					_refresh_slots()
				get_viewport().set_input_as_handled()
			elif (k >= KEY_0 and k <= KEY_9) or (k >= KEY_KP_0 and k <= KEY_KP_9):
				if _input_text.length() < _slot_count():
					var dg := (k - KEY_0) if k <= KEY_9 else (k - KEY_KP_0)
					_input_text += str(dg)
					_refresh_slots()
				get_viewport().set_input_as_handled()
			elif k == KEY_BACKSPACE:
				_input_text = _input_text.substr(0, max(0, _input_text.length() - 1))
				_refresh_slots()
				get_viewport().set_input_as_handled()
			elif k == KEY_ENTER:
				_submit()
				get_viewport().set_input_as_handled()
