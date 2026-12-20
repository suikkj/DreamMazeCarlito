class_name AsFitasWallCutscene
extends CanvasLayer
## C6/CS15 — overlay found-footage da parede do Quarto? deslizando: OSD de
## gravação, barras de letterbox e três legendas em sequência; não captura
## input (o slide + luz + poeira continuam no mundo) e fecha sozinho em 4,2 s.

signal finished

const F_CORMORANT := preload("res://assets/fonts/CormorantGaramond-Italic.ttf")
const F_MONO := preload("res://assets/fonts/IBMPlexMono-Regular.ttf")
const DURATION := 4.2
const LINES := [
	{"t0": 0.0, "t1": 1.45, "text": "Silêncio. Os objetos se acomodam na bancada."},
	{"t0": 1.35, "t1": 2.75, "text": "Um estalo. Poeira cai do teto."},
	{"t0": 2.65, "t1": 4.2, "text": "A parede desliza — e uma luz quente entra pelo vão."},
]

var _active := false
var _t := 0.0
var _root: Control
var _osd: Label
var _clock: Label
var _cap: Label


func _ready() -> void:
	layer = 127
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	set_process(false)


func _mk_label(text: String, font: Font, size: int, color: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	# barras de letterbox
	var top_bar := ColorRect.new()
	top_bar.color = Color(0.0, 0.0, 0.0, 0.92)
	top_bar.anchor_right = 1.0
	top_bar.anchor_bottom = 0.105
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(top_bar)
	var bot_bar := ColorRect.new()
	bot_bar.color = Color(0.0, 0.0, 0.0, 0.92)
	bot_bar.anchor_right = 1.0
	bot_bar.anchor_top = 0.875
	bot_bar.anchor_bottom = 1.0
	bot_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bot_bar)
	# OSD de gravação
	_osd = _mk_label("● REC   QUARTO?  ·  ANDAR 09", F_MONO, 16, Color(0.90, 0.15, 0.10))
	_osd.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_osd.anchor_left = 0.05
	_osd.anchor_right = 0.95
	_osd.anchor_top = 0.025
	_root.add_child(_osd)
	_clock = _mk_label("0:00.0 / 0:04.2", F_MONO, 14, Color(0.72, 0.68, 0.60))
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_clock.anchor_left = 0.05
	_clock.anchor_right = 0.95
	_clock.anchor_top = 0.065
	_root.add_child(_clock)
	var tag := _mk_label("CS15  ·  A PAREDE", F_MONO, 13, Color(0.62, 0.56, 0.42))
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tag.anchor_left = 0.05
	tag.anchor_right = 0.95
	tag.anchor_top = 0.025
	_root.add_child(tag)
	# legenda
	_cap = _mk_label("", F_CORMORANT, 32, Color(0.93, 0.89, 0.78), true)
	_cap.add_theme_constant_override("outline_size", 8)
	_cap.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	_cap.anchor_left = 0.10
	_cap.anchor_right = 0.90
	_cap.anchor_top = 0.775
	_cap.anchor_bottom = 0.865
	_cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cap.modulate = Color(1, 1, 1, 0)
	_root.add_child(_cap)


func _process(delta: float) -> void:
	if not _active:
		return
	_t += delta
	_clock.text = "0:%04.1f / 0:%04.1f" % [minf(_t, DURATION), DURATION]
	var found := false
	for ln in LINES:
		if _t >= float(ln["t0"]) and _t <= float(ln["t1"]):
			_cap.text = str(ln["text"])
			found = true
			break
	if found:
		var fade := 1.0
		for ln in LINES:
			if _t >= float(ln["t0"]) and _t <= float(ln["t1"]):
				var t0 := float(ln["t0"])
				var t1 := float(ln["t1"])
				fade = clampf(minf((_t - t0) / 0.22, (t1 - _t) / 0.22), 0.0, 1.0)
				break
		_cap.modulate = Color(1, 1, 1, fade)
	else:
		_cap.modulate = Color(1, 1, 1, 0)
	if _t >= DURATION:
		close()


func open() -> void:
	if _active:
		return
	_active = true
	_t = 0.0
	_cap.text = ""
	_cap.modulate = Color(1, 1, 1, 0)
	visible = true
	set_process(true)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	set_process(false)
	finished.emit()


func is_active() -> bool:
	return _active


func current_caption() -> String:
	return _cap.text if _cap != null else ""
