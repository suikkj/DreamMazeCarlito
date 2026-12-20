class_name AsFitasTapePlayer
extends CanvasLayer
## C7 — reprodução da FITA 01 picotada (7 trechos) no VCR/filmadora: tela
## found-footage com OSD de PLAY/REC, trecho gravado ou ▒▒▒▒▒▒▒ "SEM GRAVAÇÃO",
## navegação A/D (ou setas) e saída por Esc/E/J. Fechar emite `closed`.

signal closed

const F_CINZEL := preload("res://assets/fonts/Cinzel.ttf")
const F_CORMORANT := preload("res://assets/fonts/CormorantGaramond.ttf")
const F_CORMORANT_I := preload("res://assets/fonts/CormorantGaramond-Italic.ttf")
const F_MONO := preload("res://assets/fonts/IBMPlexMono-Regular.ttf")
const PAPER := Color(0.90, 0.86, 0.75)
const MUTED := Color(0.58, 0.54, 0.47)
const REC := Color(0.90, 0.15, 0.10)
const AMBER := Color(0.96, 0.74, 0.34)

var _active := false
var _index := 0
var _root: Control
var _image: TextureRect
var _video: VideoStreamPlayer
var _video_loaded := false
var _trecho: Label
var _title: Label
var _status: Label
var _footer: Label
var _clock: Label
var _hints_lbl: Label
var _t := 0.0
var _n_now := 1
var _img_alpha := 0.0
var _img_tween: Tween = null


func _ready() -> void:
	layer = 125
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	set_process(false)


func _process(delta: float) -> void:
	if not _active:
		return
	_t += delta
	if _clock != null:
		_clock.text = "● REC  0:0%d:%02d" % [_n_now, int(_t) % 60]
	if _image != null and _image.texture != null:
		var fl := 0.04 if _img_alpha > 0.5 else 0.07
		_image.modulate = Color(1.0, 1.0, 1.0, clampf(_img_alpha + fl * sin(_t * 19.0), 0.0, 1.0))
	if _video != null and _video.visible and _video_loaded:
		_video.modulate = Color(1.0, 1.0, 1.0, clampf(0.82 + 0.035 * sin(_t * 15.0), 0.0, 1.0))


func _mk_label(text: String, font: Font, size: int, color: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color(0.010, 0.012, 0.014, 0.97)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(bg)
	# C7 — quadro "de vídeo" do trecho (still found-footage gerado; locked = estática)
	_image = TextureRect.new()
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_image.anchor_left = 0.20
	_image.anchor_right = 0.80
	_image.anchor_top = 0.10
	_image.anchor_bottom = 0.63
	_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_image.modulate = Color(1, 1, 1, 0.0)
	_root.add_child(_image)
	# C7 — vídeo OGV real do trecho (zoom/noise animados) por cima do still
	_video = VideoStreamPlayer.new()
	_video.anchor_left = 0.20
	_video.anchor_right = 0.80
	_video.anchor_top = 0.10
	_video.anchor_bottom = 0.63
	_video.expand = true
	_video.loop = true
	_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video.modulate = Color(1, 1, 1, 0.0)
	_video.visible = false
	_root.add_child(_video)
	# linhas de varredura VHS
	for i in range(0, 48):
		var line := ColorRect.new()
		line.color = Color(1, 1, 1, 0.035 if i % 2 == 0 else 0.015)
		line.anchor_left = 0.0
		line.anchor_right = 1.0
		line.anchor_top = i / 48.0
		line.anchor_bottom = i / 48.0
		line.offset_top = 0.0
		line.offset_bottom = 3.0
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(line)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 90)
	margin.add_theme_constant_override("margin_right", 90)
	margin.add_theme_constant_override("margin_top", 54)
	margin.add_theme_constant_override("margin_bottom", 54)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(margin)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 10)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(col)
	var top := HBoxContainer.new()
	col.add_child(top)
	_title = _mk_label("▶ PLAY  ·  FITA 01 — TRECHO 1/7", F_MONO, 17, AMBER)
	top.add_child(_title)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	_clock = _mk_label("● REC  0:00:07", F_MONO, 16, REC)
	top.add_child(_clock)
	col.add_child(_mk_label("A NOITE DE CARLITO  ·  13 DE DEZEMBRO  ·  FITA PICOTADA EM 7 TRECHOS", F_MONO, 13, MUTED))
	var sep := ColorRect.new()
	sep.color = Color(0.56, 0.14, 0.11, 0.65)
	sep.custom_minimum_size = Vector2(0, 1)
	col.add_child(sep)
	var mid := VBoxContainer.new()
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	mid.add_theme_constant_override("separation", 18)
	col.add_child(mid)
	_status = _mk_label("GRAVADO", F_MONO, 16, AMBER)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_constant_override("outline_size", 6)
	_status.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	mid.add_child(_status)
	_trecho = _mk_label("", F_CORMORANT_I, 40, PAPER, true)
	_trecho.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_trecho.add_theme_constant_override("outline_size", 10)
	_trecho.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.96))
	mid.add_child(_trecho)
	var footsep := ColorRect.new()
	footsep.color = Color(1, 1, 1, 0.08)
	footsep.custom_minimum_size = Vector2(0, 1)
	col.add_child(footsep)
	_footer = _mk_label("", F_MONO, 15, MUTED)
	col.add_child(_footer)
	_hints_lbl = _mk_label("", F_MONO, 14, MUTED)
	col.add_child(_hints_lbl)
	_refresh_hints()


## Rodapé com as teclas lidas do InputMap (remapear em Opções atualiza ao reabrir).
func _refresh_hints() -> void:
	if _hints_lbl != null:
		_hints_lbl.text = "[A]/[←] anterior   ·   [D]/[→] próximo   ·   [Esc]/[%s]/[%s] sair   ·   FITA 01 — VCR / FILMADORA" % [Game.key_label("interact", "E"), Game.key_label("journal", "J")]


func open() -> void:
	if _active:
		return
	_refresh_hints()
	_active = true
	_index = 0
	visible = true
	_t = 0.0
	_render()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Audio.play_sfx("vhs_insert", -20.0)
	set_process(true)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	set_process(false)
	if _img_tween != null and _img_tween.is_valid():
		_img_tween.kill()
	if _video != null:
		_video.stop()
		_video.visible = false
		_video_loaded = false
	Audio.play_sfx("inventory_close", -14.0)
	closed.emit()


func is_active() -> bool:
	return _active


func current_index() -> int:
	return _index


func current_text() -> String:
	return _trecho.text if _trecho != null else ""


func current_has_image() -> bool:
	return _image != null and _image.visible and _image.modulate.a > 0.05 and _image.texture != null


func video_playing() -> bool:
	return _video != null and _video.visible and _video_loaded and _video.stream != null


func image_scale() -> float:
	return _image.scale.x if _image != null else 0.0


func next() -> void:
	if not _active:
		return
	_index = (_index + 1) % Game.FITA01_TRECHOS.size()
	_render()


func prev() -> void:
	if not _active:
		return
	_index = (_index - 1 + Game.FITA01_TRECHOS.size()) % Game.FITA01_TRECHOS.size()
	_render()


func _render() -> void:
	if _trecho == null:
		return
	var tr: Dictionary = Game.FITA01_TRECHOS[_index]
	var n := int(tr.get("n", _index + 1))
	var opened := Game.fita01_trecho_open(_index)
	_title.text = "▶ PLAY  ·  FITA 01 — TRECHO %d/7" % n
	_clock.text = "● REC  0:0%d:0%d" % [n, (n * 3) % 10]
	_n_now = n
	if _img_tween != null and _img_tween.is_valid():
		_img_tween.kill()
	if opened:
		_status.text = "GRAVADO  ·  ▶"
		_status.add_theme_color_override("font_color", AMBER)
		_trecho.text = str(tr.get("text", ""))
		_trecho.add_theme_color_override("font_color", PAPER)
		var tpath := "res://assets/textures/fita01_t%d.png" % n
		if _image != null and ResourceLoader.exists(tpath):
			_image.texture = load(tpath)
			_img_alpha = 0.36
			_image.modulate = Color(1, 1, 1, 0.36)
		else:
			_image.texture = null
			_img_alpha = 0.0
			_image.modulate = Color(1, 1, 1, 0.0)
		var vpath := "res://assets/video/fita01_t%d.ogv" % n
		if _video != null and ResourceLoader.exists(vpath):
			_video.stream = load(vpath)
			_video.visible = true
			_video.modulate = Color(1, 1, 1, 0.82)
			_video.play()
			_video_loaded = true
			if _image.texture == null:
				_img_alpha = 0.0
		else:
			_video_loaded = false
			if _video != null:
				_video.stop()
				_video.visible = false
	else:
		_status.text = "▒▒▒▒▒▒▒"
		_status.add_theme_color_override("font_color", REC)
		_trecho.text = "SEM GRAVAÇÃO  ·  ▒▒▒▒▒▒▒"
		_trecho.add_theme_color_override("font_color", Color(0.50, 0.46, 0.40))
		var spath := "res://assets/textures/fita01_static.png"
		if _image != null and ResourceLoader.exists(spath):
			_image.texture = load(spath)
			_img_alpha = 0.38
			_image.modulate = Color(0.55, 0.55, 0.58, 0.38)
		_video_loaded = false
		if _video != null:
			_video.stop()
			_video.visible = false
	_footer.text = "TRECHO %d / 7   ·   GRAVADOS %d/7   ·   %s" % [n, Game.fita01_unlocked_count(), "OK" if opened else "SEM GRAVAÇÃO"]
	call_deferred("_start_image_move", opened)
	if _trecho != null:
		_trecho.modulate.a = 0.25
		var tw := create_tween()
		tw.tween_property(_trecho, "modulate:a", 1.0, 0.22)


func _start_image_move(opened: bool) -> void:
	if _image == null or not is_instance_valid(_image):
		return
	_image.pivot_offset = _image.size * 0.5
	if _img_tween != null and _img_tween.is_valid():
		_img_tween.kill()
	if opened:
		_image.scale = Vector2(1.02, 1.02)
		_img_tween = create_tween()
		_img_tween.tween_property(_image, "scale", Vector2(1.075, 1.075), 8.0).set_trans(Tween.TRANS_LINEAR)
	else:
		_image.scale = Vector2(1.0, 1.0)


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_A or k == KEY_LEFT:
			prev()
			get_viewport().set_input_as_handled()
		elif k == KEY_D or k == KEY_RIGHT:
			next()
			get_viewport().set_input_as_handled()
		elif k == KEY_ESCAPE or k == KEY_BACKSPACE or k == KEY_J or k == KEY_E:
			close()
			get_viewport().set_input_as_handled()
