class_name AsFitasBoot
extends CanvasLayer
## Boot e login do laptop do Kali — KALI-OS v6 (reforma de 20/12/2026).
##
## Tela cheia, sem moldura de laptop: POST em texto sobre preto, depois a tela de
## login do KALI-OS (papel de parede + cartão). Na primeira vez o usuário KALI é
## recusado e entra ERIS; nas próximas só aparece o POST rápido. As linhas e a
## cena são as do UI-ART-DIRECTION; nenhum texto de história foi acrescentado.

signal finished

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")
const OsIcon := preload("res://scripts/asfitas/os/os_icon.gd")
const OsWallpaper := preload("res://scripts/asfitas/os/os_wallpaper.gd")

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
const POST_LINES := 5

var _root: Control
var _post: Control
var _text: Label
var _login: Control
var _card: PanelContainer
var _user_lbl: Label
var _pass_lbl: Label
var _msg: Label
var _name_lbl: Label
var _hint: Label
var _running := false
var _skip := false
var _seen := false
var _done := false
var _started_at := 0.0
var _run_id := 0
var _cursor_t := 0.0
var _persist := true
var _post_text := ""
var _caret_on := "user"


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
	bg.color = Color(0.004, 0.006, 0.012, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)

	# --- POST: texto sobre preto
	_post = Control.new()
	_post.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_post)
	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 96)
	mc.add_theme_constant_override("margin_right", 96)
	mc.add_theme_constant_override("margin_top", 84)
	mc.add_theme_constant_override("margin_bottom", 84)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_post.add_child(mc)
	_text = OsTheme.label("", 26, OsTheme.INK)
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mc.add_child(_text)

	# --- login: papel de parede + cartão
	_login = Control.new()
	_login.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_login.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_login.visible = false
	_root.add_child(_login)
	var wall := OsWallpaper.new()
	wall.show_wordmark = false
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_login.add_child(wall)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_login.add_child(cc)
	_card = PanelContainer.new()
	_card.custom_minimum_size.x = 520.0
	_card.add_theme_stylebox_override("panel", OsTheme.box(Color(0.039, 0.055, 0.082, 0.96), Color(OsTheme.INK.r, OsTheme.INK.g, OsTheme.INK.b, 0.24), 1, 6, 44))
	cc.add_child(_card)
	var cm := MarginContainer.new()
	cm.add_theme_constant_override("margin_left", 44)
	cm.add_theme_constant_override("margin_right", 44)
	cm.add_theme_constant_override("margin_top", 36)
	cm.add_theme_constant_override("margin_bottom", 34)
	_card.add_child(cm)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	cm.add_child(vb)
	var ic_row := CenterContainer.new()
	vb.add_child(ic_row)
	var av := OsIcon.new()
	av.call("setup", "user", 96.0)
	ic_row.add_child(av)
	_name_lbl = OsTheme.title_label("KALI-OS", 36)
	_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_name_lbl)
	var gap := Control.new()
	gap.custom_minimum_size.y = 8.0
	vb.add_child(gap)
	vb.add_child(OsTheme.label("USER", 12, OsTheme.DIM))
	_user_lbl = _field(vb)
	vb.add_child(OsTheme.label("PASSWORD", 12, OsTheme.DIM))
	_pass_lbl = _field(vb)
	_msg = OsTheme.label("", 16, OsTheme.WARN)
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.custom_minimum_size.y = 30.0
	_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	vb.add_child(_msg)

	var hint_m := MarginContainer.new()
	hint_m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hint_m.add_theme_constant_override("margin_bottom", 18)
	hint_m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(hint_m)
	_hint = OsTheme.label("KALI-OS  //  ESPAÇO PULA APÓS 3 s", 14, OsTheme.DIM)
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_hint.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_m.add_child(_hint)


func _field(parent: VBoxContainer) -> Label:
	var pc := PanelContainer.new()
	pc.custom_minimum_size.y = 46.0
	var st := OsTheme.box(OsTheme.INPUT_BG, OsTheme.SEL_LINE, 1, 3)
	st.content_margin_left = 14.0
	st.content_margin_right = 14.0
	pc.add_theme_stylebox_override("panel", st)
	parent.add_child(pc)
	var l := OsTheme.label("", 20, OsTheme.INK)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pc.add_child(l)
	return l


func open(start_at_login := false, force_full := false, persist := true) -> void:
	_run_id += 1
	visible = true
	_running = true
	_skip = false
	_done = false
	_persist = persist
	_started_at = Time.get_ticks_msec() / 1000.0
	_seen = bool(Game.settings.get("boot_seen", false)) and not force_full
	_post_text = ""
	_text.text = ""
	_post.visible = true
	_login.visible = false
	_card.position.x = 0.0
	_user_lbl.text = ""
	_pass_lbl.text = ""
	_msg.text = ""
	_hint.visible = _seen
	_run(start_at_login, _run_id)


func cancel() -> void:
	_run_id += 1
	_running = false
	_done = true
	visible = false


func _process(delta: float) -> void:
	if not visible:
		return
	_cursor_t += delta
	var on := fmod(_cursor_t, 0.9) < 0.55
	if _post.visible:
		_text.text = _post_text + ("_" if on else " ")
	elif _login.visible and not _done:
		var caret := "_" if on else ""
		if _caret_on == "user":
			_user_lbl.text = _user_lbl.text.trim_suffix("_") + caret
		elif _caret_on == "pass":
			_pass_lbl.text = _pass_lbl.text.trim_suffix("_") + caret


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
		_post_text = "POST .......... OK\nUSER: ERIS ...... LOGADO\n"
		await _wait(1.5, run_id)
		if run_id != _run_id:
			return
		_finish()
		return
	if not start_at_login:
		Audio.ui("hdd")   # o disco gira antes das linhas do POST
		for i in range(POST_LINES):
			if _done or run_id != _run_id:
				return
			_post_text += str(LINES[i]) + "\n"
			Audio.ui("tick")
			await _wait(0.55, run_id)
			if run_id != _run_id:
				return
		await _wait(0.5, run_id)
		if run_id != _run_id or _done:
			return
	_post.visible = false
	_login.visible = true
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_card, "modulate:a", 1.0, 0.35)
	await _wait(0.5, run_id)
	if run_id != _run_id or _done:
		return
	if not start_at_login:
		await _attempt("KALI", false, run_id)
		if run_id != _run_id or _done:
			return
		await _wait(0.5, run_id)
		if run_id != _run_id or _done:
			return
	await _attempt("ERIS", true, run_id)
	if run_id != _run_id or _done:
		return
	await _wait(1.0, run_id)
	if run_id == _run_id and not _done:
		_finish()


## Digita usuário e senha; no fim mostra a mensagem. `ok` = login aceito.
func _attempt(user: String, ok: bool, run_id: int) -> void:
	_msg.text = ""
	_user_lbl.text = ""
	_pass_lbl.text = ""
	_caret_on = "user"
	await _wait(0.3, run_id)
	var typed := ""
	for ch in user:
		if _done or run_id != _run_id:
			return
		typed += ch
		_user_lbl.text = typed
		Audio.ui("tick")
		await _wait(0.13, run_id)
	await _wait(0.35, run_id)
	_caret_on = "pass"
	var stars := ""
	for i in 8:
		if _done or run_id != _run_id:
			return
		stars += "*"
		_pass_lbl.text = stars
		Audio.ui("tick")
		await _wait(0.07, run_id)
	await _wait(0.4, run_id)
	if _done or run_id != _run_id:
		return
	_caret_on = ""
	_user_lbl.text = user
	_pass_lbl.text = stars
	if ok:
		_msg.add_theme_color_override("font_color", OsTheme.INK)
		_msg.text = "BEM-VINDA, ERIS"
		Audio.ui("chime")
		return
	_msg.add_theme_color_override("font_color", OsTheme.WARN)
	_msg.text = "SENHA INCORRETA"
	Audio.ui("error")
	var x0 := _card.position.x
	var tw := create_tween()
	tw.tween_property(_card, "position:x", x0 - 10.0, 0.05)
	tw.tween_property(_card, "position:x", x0 + 10.0, 0.05)
	tw.tween_property(_card, "position:x", x0 - 6.0, 0.05)
	tw.tween_property(_card, "position:x", x0, 0.05)
	await _wait(0.9, run_id)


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
