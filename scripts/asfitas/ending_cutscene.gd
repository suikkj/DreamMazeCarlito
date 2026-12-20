class_name AsFitasEndingCutscene
extends CanvasLayer
## Cutscene do final do jogo: barras de cinema, falas com o NOME de quem fala
## e o texto aparecendo letra a letra, e cartão de título "FINAL — ...".
## E / Espaço / Enter / Esc / clique adianta a fala atual (ou completa a que
## ainda está sendo digitada). O mundo continua rodando atrás; o Main troca a
## câmera por planos de cinema.

const BAR_FRAC := 0.105
const CHARS_PER_SEC := 46.0

const C_TEX := Color(0.94, 0.91, 0.82)
const C_SPEAKER := Color(0.95, 0.78, 0.36)
const C_DIM := Color(0.70, 0.66, 0.56)

var _active := false
## Durante as opções no meio da cutscene o clique/teclas são da escolha.
var input_blocked := false
var _bar_target := 0.0
var _bar_h := 0.0
var _advance := false
var _fast_forward := false
var _typing := false
var _shown := 0.0
var _total := 0
var _title_on := false

var _root: Control
var _bar_top: ColorRect
var _bar_bot: ColorRect
var _tag: Label
var _box: VBoxContainer
var _speaker: Label
var _line: Label
var _hint: Label
var _title_dim: ColorRect
var _title_root: Control
var _title_big: Label
var _title_sub: Label
var _title_body: Label


func _ready() -> void:
	layer = 136
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	set_process(true)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# barras do cinema (preto) — altura animada em _process
	_bar_top = ColorRect.new()
	_bar_top.color = Color.BLACK
	_bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_top.anchor_left = 0.0
	_bar_top.anchor_right = 1.0
	_bar_top.anchor_top = 0.0
	_bar_top.anchor_bottom = 0.0
	_bar_top.offset_top = 0.0
	_bar_top.offset_bottom = 0.0
	_root.add_child(_bar_top)
	_bar_bot = ColorRect.new()
	_bar_bot.color = Color.BLACK
	_bar_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_bot.anchor_left = 0.0
	_bar_bot.anchor_right = 1.0
	_bar_bot.anchor_top = 1.0
	_bar_bot.anchor_bottom = 1.0
	_bar_bot.offset_top = 0.0
	_bar_bot.offset_bottom = 0.0
	_root.add_child(_bar_bot)

	_tag = Label.new()
	_tag.text = "FITA 01  ·  FIM DO ARQUIVO"
	_tag.add_theme_font_override("font", UiFonts.mono())
	_tag.add_theme_font_size_override("font_size", 14)
	_tag.add_theme_color_override("font_color", C_DIM)
	_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_tag.anchor_left = 1.0
	_tag.anchor_right = 1.0
	_tag.anchor_top = 0.0
	_tag.anchor_bottom = 0.0
	_tag.offset_left = -420.0
	_tag.offset_right = -44.0
	_tag.offset_top = 14.0
	_tag.offset_bottom = 38.0
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_tag)

	# caixa da fala: logo acima da barra de baixo
	_box = VBoxContainer.new()
	_box.anchor_left = 0.10
	_box.anchor_right = 0.90
	_box.anchor_top = 1.0
	_box.anchor_bottom = 1.0
	_box.offset_top = -170.0
	_box.offset_bottom = -30.0
	_box.add_theme_constant_override("separation", 6)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.alignment = BoxContainer.ALIGNMENT_END
	_root.add_child(_box)

	_speaker = Label.new()
	_speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speaker.add_theme_font_override("font", UiFonts.mono())
	_speaker.add_theme_font_size_override("font_size", 17)
	_speaker.add_theme_color_override("font_color", C_SPEAKER)
	_speaker.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_speaker.add_theme_constant_override("outline_size", 6)
	_speaker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speaker.visible = false
	_box.add_child(_speaker)

	_line = Label.new()
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.add_theme_font_override("font", UiFonts.serif())
	_line.add_theme_font_size_override("font_size", 28)
	_line.add_theme_color_override("font_color", C_TEX)
	_line.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
	_line.add_theme_constant_override("outline_size", 8)
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line.visible = false
	_box.add_child(_line)

	_hint = Label.new()
	_hint.text = "[%s]  continuar" % Game.key_label("interact", "E")
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 13)
	_hint.add_theme_color_override("font_color", Color(0.62, 0.60, 0.52))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.anchor_left = 1.0
	_hint.anchor_right = 1.0
	_hint.anchor_top = 1.0
	_hint.anchor_bottom = 1.0
	_hint.offset_left = -260.0
	_hint.offset_right = -24.0
	_hint.offset_top = -34.0
	_hint.offset_bottom = -10.0
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hint)

	# cartão de título (sobre preto)
	_title_root = Control.new()
	_title_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_root.visible = false
	_title_root.modulate.a = 0.0
	_root.add_child(_title_root)
	_title_dim = ColorRect.new()
	_title_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_dim.color = Color(0.0, 0.0, 0.0, 0.72)
	_title_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_root.add_child(_title_dim)
	var tcol := VBoxContainer.new()
	tcol.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tcol.alignment = BoxContainer.ALIGNMENT_CENTER
	tcol.add_theme_constant_override("separation", 14)
	tcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_root.add_child(tcol)
	_title_big = Label.new()
	_title_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_big.add_theme_font_override("font", UiFonts.display())
	_title_big.add_theme_font_size_override("font_size", 64)
	_title_big.add_theme_color_override("font_color", C_TEX)
	_title_big.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tcol.add_child(_title_big)
	_title_sub = Label.new()
	_title_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_sub.add_theme_font_override("font", UiFonts.mono())
	_title_sub.add_theme_font_size_override("font_size", 16)
	_title_sub.add_theme_color_override("font_color", C_SPEAKER)
	_title_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tcol.add_child(_title_sub)
	_title_body = Label.new()
	_title_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_body.add_theme_font_override("font", UiFonts.serif_italic())
	_title_body.add_theme_font_size_override("font_size", 27)
	_title_body.add_theme_color_override("font_color", Color(0.82, 0.78, 0.68))
	_title_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tcol.add_child(_title_body)


func _process(delta: float) -> void:
	var vp := get_viewport().get_visible_rect().size
	_bar_h = move_toward(_bar_h, _bar_target, delta * 0.38)
	var px := _bar_h * vp.y
	if _bar_top != null:
		_bar_top.offset_bottom = px
		_bar_bot.offset_top = -px
		_box.offset_bottom = -(px + 34.0)
		_box.offset_top = -(px + 200.0)
		_hint.modulate.a = clampf(px / 30.0, 0.0, 1.0)
		_tag.modulate.a = clampf(px / 30.0, 0.0, 1.0)


func is_active() -> bool:
	return _active


func fast_forward() -> void:
	_fast_forward = true


func is_fast_forward() -> bool:
	return _fast_forward


func enter(seconds := 0.8) -> void:
	_active = true
	_fast_forward = false
	_advance = false
	_bar_target = BAR_FRAC
	_title_root.visible = false
	_title_on = false
	visible = true
	await get_tree().create_timer(0.05 if _fast_forward else maxf(0.05, seconds)).timeout


func leave() -> void:
	_bar_target = 0.0
	_line.visible = false
	_speaker.visible = false
	await get_tree().create_timer(0.05 if _fast_forward else 0.35).timeout
	visible = false
	_active = false
	_advance = false


func _fade_pixel_wait(seconds: float) -> void:
	await get_tree().create_timer(maxf(0.02, seconds)).timeout


## Fala com nome de quem fala (opcional) + texto aparecendo letra a letra.
## Segura por `hold` segundos depois de digitada, ou até o jogador adiantar.
func say(speaker: String, text: String, hold := 2.8) -> void:
	if not _active:
		return
	_speaker.text = speaker.to_upper()
	_speaker.visible = speaker != ""
	_speaker.modulate.a = 1.0 if speaker != "" else 0.0
	_line.text = text
	_line.visible = true
	_line.modulate.a = 1.0
	_line.visible_characters = 0
	_total = text.length()
	_shown = 0.0
	_typing = true
	_advance = false
	var hold_left := maxf(0.8, hold)
	if _fast_forward:
		_line.visible_characters = -1
		_typing = false
		await _fade_pixel_wait(0.04)
		_speaker.modulate.a = 0.0
		_line.visible = false
		return
	while _active:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		if _fast_forward:
			_line.visible_characters = -1
			_typing = false
			break
		if _typing:
			_shown += dt * CHARS_PER_SEC
			_line.visible_characters = mini(_total, int(_shown))
			if _line.visible_characters >= _total:
				_typing = false
			elif _advance:
				_advance = false
				_line.visible_characters = -1
				_typing = false
		else:
			hold_left -= dt
			if _advance or hold_left <= 0.0:
				break
	_advance = false
	var tw := create_tween()
	tw.tween_property(_line, "modulate:a", 0.0, 0.16)
	tw.parallel().tween_property(_speaker, "modulate:a", 0.0, 0.16)
	await tw.finished
	_line.visible = false
	_speaker.visible = false


func narrator(text: String, hold := 3.0) -> void:
	await say("", text, hold)


## Cartão de título sobre preto: título (display), legenda (mono) e uma linha
## de corpo (itálico). Fica `hold` segundos ou até o jogador adiantar.
func title_card(title_text: String, sub: String, body := "", hold := 3.4) -> void:
	_title_big.text = title_text
	_title_sub.text = sub.to_upper()
	_title_body.text = body
	_title_body.visible = body != ""
	_title_root.visible = true
	_title_root.modulate.a = 0.0
	_title_on = true
	_advance = false
	var tw := create_tween()
	tw.tween_property(_title_root, "modulate:a", 1.0, 0.7)
	await tw.finished
	if _fast_forward:
		await _fade_pixel_wait(0.05)
	else:
		var t := 0.0
		while t < hold and _active and not _advance and not _fast_forward:
			await get_tree().process_frame
			t += get_process_delta_time()
		_advance = false
	var tw2 := create_tween()
	tw2.tween_property(_title_root, "modulate:a", 0.0, 0.55)
	await tw2.finished
	_title_root.visible = false
	_title_on = false


func _input(event: InputEvent) -> void:
	if not _active or input_blocked:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_E or k == KEY_SPACE or k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_ESCAPE:
			_advance = true
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_advance = true
		get_viewport().set_input_as_handled()
