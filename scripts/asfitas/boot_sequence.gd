class_name AsFitasBoot
extends CanvasLayer
## Boot/login do laptop do Kali, visível dentro de uma moldura física 2D.
## O contrato permite o fallback 2D com bezel; o SubViewport 3D fica para a
## versão com o frame modelado. A sequência e o texto são os do UI-ART-DIRECTION.

signal finished

const LINES := [
	"KALI-OS 0.13  //  T.U.R. SECURE BOOT",
	# SENHA DO LOGIN: 0313 [PROPOSTA] — pendente de confirmação do usuário.
	"MEM CHECK .......... 640K OK",
	"CPU ............... MINERVA 1.3",
	"MOUNT /LABIRINTO ... OK",
	"CHECKSUM .......... 0x0A13",
	"",
	"USER: KALI",
	"PASSWORD: ********",
	"[ ENTER ]",
	"SENHA INCORRETA",
	"",
	"USER: ERIS",
	"PASSWORD: ********",
	"[ ENTER ]",
	"BEM-VINDA, ERIS",
]

var _root: Control
var _text: Label
var _frame: BootFrame
var _running := false
var _skip := false
var _seen := false
var _done := false
var _started_at := 0.0
var _hint: Label
var _run_id := 0
var _cursor: Label
var _cursor_t := 0.0
var _persist := true


func _ready() -> void:
	layer = 220
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.006, 0.008, 0.007, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)

	_frame = BootFrame.new()
	_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_frame)

	var screen := Control.new()
	screen.anchor_left = 0.12
	screen.anchor_top = 0.08
	screen.anchor_right = 0.88
	screen.anchor_bottom = 0.78
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(screen)

	var screen_bg := ColorRect.new()
	screen_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_bg.color = Color(0.018, 0.045, 0.035, 1.0)
	screen_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(screen_bg)

	var text_margin := MarginContainer.new()
	text_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text_margin.add_theme_constant_override("margin_left", 28)
	text_margin.add_theme_constant_override("margin_right", 28)
	text_margin.add_theme_constant_override("margin_top", 24)
	text_margin.add_theme_constant_override("margin_bottom", 20)
	text_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(text_margin)

	_text = Label.new()
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.add_theme_font_override("font", UiFonts.mono())
	_text.add_theme_font_size_override("font_size", 27)
	_text.add_theme_color_override("font_color", ArchiveTokens.PHOSPHOR)
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.text = ""
	text_margin.add_child(_text)

	var scan := BootScanlines.new()
	scan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(scan)

	var cursor_margin := MarginContainer.new()
	cursor_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cursor_margin.add_theme_constant_override("margin_left", 26)
	cursor_margin.add_theme_constant_override("margin_bottom", 10)
	cursor_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(cursor_margin)

	_cursor = Label.new()
	_cursor.text = "▌"
	_cursor.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_cursor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cursor.add_theme_font_override("font", UiFonts.mono())
	_cursor.add_theme_font_size_override("font_size", 27)
	_cursor.add_theme_color_override("font_color", ArchiveTokens.PHOSPHOR)
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cursor_margin.add_child(_cursor)

	var hint_margin := MarginContainer.new()
	hint_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hint_margin.add_theme_constant_override("margin_left", 28)
	hint_margin.add_theme_constant_override("margin_right", 28)
	hint_margin.add_theme_constant_override("margin_bottom", 10)
	hint_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(hint_margin)

	_hint = Label.new()
	_hint.text = "KALI-OS  //  ESPAÇO PULA APÓS 3 s"
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_hint.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color(0.66, 0.76, 0.66))
	hint_margin.add_child(_hint)


func open(start_at_login := false, force_full := false, persist := true) -> void:
	_run_id += 1
	visible = true
	_running = true
	_skip = false
	_done = false
	_persist = persist
	_started_at = Time.get_ticks_msec() / 1000.0
	_seen = bool(Game.settings.get("boot_seen", false)) and not force_full
	_text.text = ""
	_hint.visible = _seen
	if start_at_login:
		_run(true, _run_id)
	else:
		_run(false, _run_id)


func cancel() -> void:
	_run_id += 1
	_running = false
	_done = true
	visible = false


func _process(delta: float) -> void:
	if not visible or _cursor == null:
		return
	_cursor_t += delta
	_cursor.visible = fmod(_cursor_t, 0.9) < 0.55


func _finish() -> void:
	if _done:
		return
	_done = true
	_running = false
	if not _seen and _persist:
		Game.settings["boot_seen"] = true
		Game.save_settings()
	visible = false
	finished.emit()


func _run(start_at_login: bool, run_id: int) -> void:
	if _seen:
		_text.text += "POST .......... OK\nUSER: ERIS ...... LOGADO\n"
		await _wait(1.5, run_id)
		if run_id != _run_id:
			return
		_finish()
		return
	var lines: Array = LINES.duplicate()
	if start_at_login:
		lines = lines.slice(11)
	for line: String in lines:
		if _done or run_id != _run_id:
			return
		_text.text += line + "\n"
		await _wait(0.8, run_id)
		if run_id != _run_id:
			return
	await _wait(1.0, run_id)
	if run_id == _run_id and not _done:
		_finish()


func _wait(seconds: float, run_id: int) -> void:
	var elapsed := 0.0
	while elapsed < seconds and not _done and not _skip and run_id == _run_id:
		await get_tree().process_frame
		elapsed += get_process_delta_time()


func _input(event: InputEvent) -> void:
	if not visible or not _running or _done:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_SPACE or k == KEY_ESCAPE:
			var elapsed := Time.get_ticks_msec() / 1000.0 - _started_at
			if _seen and elapsed >= 3.0:
				_skip = true
				_finish()
			get_viewport().set_input_as_handled()


class BootFrame extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := get_rect()
		# corpo físico do laptop
		draw_rect(r, Color(0.010, 0.012, 0.011))
		var body := Rect2(Vector2(r.size.x * 0.085, r.size.y * 0.045), Vector2(r.size.x * 0.83, r.size.y * 0.80))
		draw_rect(body, Color(0.048, 0.052, 0.047))
		draw_rect(body, Color(0.16, 0.17, 0.15), false, 2.0)
		draw_rect(body.grow(-7), Color(0.024, 0.027, 0.025))
		var screen := Rect2(r.size * Vector2(0.12, 0.08), r.size * Vector2(0.76, 0.70))
		draw_rect(screen.grow(12), Color(0.075, 0.082, 0.075))
		draw_rect(screen.grow(4), Color(0.015, 0.018, 0.016))
		# câmera e marca no bezel
		draw_circle(Vector2(screen.position.x + screen.size.x * 0.5, screen.position.y - 7), 2.2, Color(0.05, 0.06, 0.05))
		draw_string(UiFonts.mono(), Vector2(screen.position.x + 6, screen.position.y - 8), "T.U.R.", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.42, 0.46, 0.40))
		# dobradiça e teclado em perspectiva baixa
		var base_top_l := Vector2(r.size.x * 0.115, r.size.y * 0.79)
		var base_top_r := Vector2(r.size.x * 0.885, r.size.y * 0.79)
		var base_bot_r := Vector2(r.size.x * 0.925, r.size.y * 0.955)
		var base_bot_l := Vector2(r.size.x * 0.075, r.size.y * 0.955)
		draw_polygon(PackedVector2Array([base_top_l, base_top_r, base_bot_r, base_bot_l]), PackedColorArray([Color(0.052, 0.055, 0.049)]))
		draw_line(base_top_l, base_top_r, Color(0.24, 0.25, 0.22), 2.0)
		draw_line(base_bot_l, base_bot_r, Color(0.10, 0.11, 0.10), 2.0)
		draw_line(base_top_l, base_bot_l, Color(0.15, 0.16, 0.14), 1.0)
		draw_line(base_top_r, base_bot_r, Color(0.15, 0.16, 0.14), 1.0)
		var base := Rect2(Vector2(r.size.x * 0.13, r.size.y * 0.805), Vector2(r.size.x * 0.74, r.size.y * 0.135))
		var key_gap := 6.0
		var key_w := 30.0
		var cols := int((base.size.x - 36.0) / (key_w + key_gap))
		for row in range(3):
			for col in range(cols):
				var p := base.position + Vector2(18 + col * (key_w + key_gap), 10 + row * 14)
				draw_rect(Rect2(p, Vector2(key_w, 9)), Color(0.10, 0.104, 0.09))
		# trackpad e descanso de pulso
		draw_rect(Rect2(base.position + Vector2(base.size.x * 0.39, base.size.y * 0.51), Vector2(base.size.x * 0.22, base.size.y * 0.32)), Color(0.075, 0.078, 0.069))
		draw_rect(Rect2(base.position + Vector2(base.size.x * 0.39, base.size.y * 0.51), Vector2(base.size.x * 0.22, base.size.y * 0.32)), Color(0.17, 0.18, 0.15), false, 1.0)
		# etiqueta de patrimônio, não uma pista
		draw_rect(Rect2(Vector2(r.size.x * 0.835, r.size.y * 0.13), Vector2(82, 58)), Color(0.72, 0.62, 0.29, 0.78))
		draw_string(UiFonts.mono(), Vector2(r.size.x * 0.845, r.size.y * 0.16), "T.U.R.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.14, 0.12, 0.07))
		draw_string(UiFonts.mono(), Vector2(r.size.x * 0.845, r.size.y * 0.18), "PATRIMÔNIO", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.14, 0.12, 0.07))
		draw_string(UiFonts.mono(), Vector2(r.size.x * 0.845, r.size.y * 0.20), "NÃO REMOVER", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.14, 0.12, 0.07))


class BootScanlines extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := get_rect()
		var y := 0.0
		while y < r.size.y:
			draw_line(Vector2(0, y), Vector2(r.size.x, y), Color(0, 0, 0, 0.13), 1.0)
			y += 3.0
		draw_rect(r, Color(0.01, 0.02, 0.015, 0.08))
