class_name AsFitasPhotoReveal
extends CanvasLayer
## C6/CS14 — a polaroid revelada na Câmara Escura: overlay found-footage de 8 s
## com a foto surgindo aos poucos sob a luz vermelha, legenda e OSD; qualquer
## tecla/clique pula; ao terminar emite `finished`.

signal finished

const F_CINZEL := preload("res://assets/fonts/Cinzel.ttf")
const F_CORMORANT := preload("res://assets/fonts/CormorantGaramond-Italic.ttf")
const F_MONO := preload("res://assets/fonts/IBMPlexMono-Regular.ttf")
const DURATION := 8.0

var _active := false
var _t := 0.0
var _photo: TextureRect
var _overlay: ColorRect
var _caption: Label
var _clock: Label
var _root: Control


func _ready() -> void:
	layer = 126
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
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color(0.012, 0.004, 0.004, 0.97)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)
	_photo = TextureRect.new()
	_photo.texture = load("res://assets/textures/camara_revelada.png")
	_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_photo.anchor_left = 0.18
	_photo.anchor_right = 0.82
	_photo.anchor_top = 0.13
	_photo.anchor_bottom = 0.78
	_photo.modulate = Color(1, 1, 1, 0)
	_root.add_child(_photo)
	_overlay = ColorRect.new()
	_overlay.color = Color(0.45, 0.04, 0.02, 0.20)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_overlay)
	# OSD de gravação
	var rec := _mk_label("● REC   CÂMARA ESCURA  ·  ANDAR 09", F_MONO, 16, Color(0.90, 0.15, 0.10))
	rec.anchor_left = 0.05
	rec.anchor_right = 0.95
	rec.anchor_top = 0.035
	rec.offset_top = 0
	_root.add_child(rec)
	_clock = _mk_label("0:00.0 / 0:08.0", F_MONO, 15, Color(0.72, 0.68, 0.60))
	_clock.anchor_left = 0.05
	_clock.anchor_right = 0.95
	_clock.anchor_top = 0.075
	_root.add_child(_clock)
	_caption = _mk_label("A ÚLTIMA — ANTES", F_CINZEL, 42, Color(0.93, 0.89, 0.78))
	_caption.anchor_left = 0.08
	_caption.anchor_right = 0.92
	_caption.anchor_top = 0.80
	_caption.anchor_bottom = 0.87
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_root.add_child(_caption)
	var sub := _mk_label("A parede do Quarto está aberta. Uma criança aponta para a bancada.", F_CORMORANT, 26, Color(0.84, 0.80, 0.70), true)
	sub.anchor_left = 0.12
	sub.anchor_right = 0.88
	sub.anchor_top = 0.875
	sub.anchor_bottom = 0.94
	_root.add_child(sub)
	var skip := _mk_label("[qualquer tecla / clique] pular", F_MONO, 13, Color(0.50, 0.46, 0.40))
	skip.anchor_left = 0.05
	skip.anchor_right = 0.95
	skip.anchor_top = 0.955
	_root.add_child(skip)


func _process(delta: float) -> void:
	if not _active:
		return
	_t += delta
	_clock.text = "0:%04.1f / 0:%04.1f" % [minf(_t, DURATION), DURATION]
	if _t >= DURATION:
		close()


func open() -> void:
	if _active:
		return
	_active = true
	_t = 0.0
	visible = true
	_photo.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(_photo, "modulate", Color(1, 1, 1, 1), 5.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Audio.play_sfx("vhs_insert", -20.0)
	Audio.play_sfx("heartbeat", -24.0)
	set_process(true)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	set_process(false)
	Audio.play_sfx("inventory_close", -16.0)
	finished.emit()


func is_active() -> bool:
	return _active


func _input(event: InputEvent) -> void:
	if not _active:
		return
	var skip := false
	if event is InputEventKey and event.pressed and not event.echo:
		skip = true
	elif event is InputEventMouseButton and event.pressed:
		skip = true
	if skip:
		get_viewport().set_input_as_handled()
		close()
