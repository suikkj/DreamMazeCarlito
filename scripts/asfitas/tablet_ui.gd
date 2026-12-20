class_name AsFitasTablet
extends CanvasLayer
## Tablet da caixa 034. Reproduz um .ogv em um painel 4:3
## ("Obelisk — The House With No Windows", vídeo de 8:24 do Lucas, em
## assets/video/caixa034_tablet.ogv). Se o arquivo não existir, a UI diz
## isso e não inventa um vídeo substituto.

signal closed
signal stored

const VIDEO_PATH := "res://assets/video/caixa034_tablet.ogv"
const VIDEO_PATH_LEGADO := "res://assets_sourced/private/video/eo01_tablet.ogv"

var _active := false
var _root: Control
var _player: VideoStreamPlayer
var _fallback: Label
var _assist: Button
var _store: Button


func _ready() -> void:
	layer = 160
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.008, 0.008, 0.01, 0.94)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	var vig := HorrorUI.vignette(Vector2(0.50, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	# F3 (G7): sem caixa verde — só o vídeo com contorno fino de tinta (idioma v6)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(900, 0)
	col.add_theme_constant_override("separation", 10)
	center.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	col.add_child(header)

	var title := Label.new()
	title.text = "EXPEDIÇÃO 03 - CASA ESTRANHA // ARQUIVO DE VÍDEO"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(HorrorUI.INK, 0.86))
	header.add_child(title)

	var close := Button.new()
	close.text = "FECHAR  [ESC]"
	HorrorUI.outline_button(close, "plain", 16)
	close.pressed.connect(_on_close)
	header.add_child(close)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color(0.56, 0.14, 0.11, 0.65)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)

	var frame := PanelContainer.new()
	var fs := StyleBoxFlat.new()
	fs.bg_color = Color(0, 0, 0, 1)
	fs.border_color = Color(HorrorUI.INK, 0.26)
	fs.set_border_width_all(1)
	fs.shadow_color = Color(0, 0, 0, 0.8)
	fs.shadow_size = 22
	frame.add_theme_stylebox_override("panel", fs)
	col.add_child(frame)

	var video_box := AspectRatioContainer.new()
	video_box.ratio = 4.0 / 3.0
	video_box.stretch_mode = AspectRatioContainer.STRETCH_FIT
	video_box.custom_minimum_size = Vector2(900, 600)
	video_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.add_child(video_box)

	_player = VideoStreamPlayer.new()
	_player.expand = true
	_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	video_box.add_child(_player)

	_fallback = Label.new()
	_fallback.text = "VÍDEO INDISPONÍVEL NESTA BUILD.\n\nO arquivo privado não foi incluído.\nO tablet continua no inventário; não há substituto."
	_fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fallback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fallback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fallback.add_theme_font_override("font", UiFonts.mono())
	_fallback.add_theme_font_size_override("font_size", 18)
	_fallback.add_theme_color_override("font_color", Color(HorrorUI.INK, 0.7))
	video_box.add_child(_fallback)

	var line := Label.new()
	line.text = "“O que? O meu video? Por que ele ta aqui?”"
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_font_override("font", UiFonts.mono())
	line.add_theme_font_size_override("font_size", 16)
	line.add_theme_color_override("font_color", Color(HorrorUI.INK, 0.68))
	col.add_child(line)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 10)
	col.add_child(actions)

	_assist = Button.new()
	_assist.text = "ASSISTIR"
	HorrorUI.outline_button(_assist, "plain", 17)
	_assist.pressed.connect(_on_assist)
	actions.add_child(_assist)

	_store = Button.new()
	_store.text = "GUARDAR NO INVENTÁRIO"
	HorrorUI.outline_button(_store, "plain", 17)
	_store.pressed.connect(_on_store)
	actions.add_child(_store)


func open() -> void:
	visible = true
	_active = true
	_ensure_stream()
	if _player.stream != null:
		_fallback.visible = false
		_player.play()
	else:
		_fallback.visible = true
	_assist.disabled = _player.stream == null
	_store.disabled = false
	Audio.play_sfx("map_paper", -12.0)


func close() -> void:
	if not _active:
		return
	_active = false
	_player.stop()
	visible = false
	closed.emit()


func _ensure_stream() -> void:
	if _player.stream != null:
		return
	var path := ""
	if ResourceLoader.exists(VIDEO_PATH) or FileAccess.file_exists(VIDEO_PATH):
		path = VIDEO_PATH
	elif ResourceLoader.exists(VIDEO_PATH_LEGADO) or FileAccess.file_exists(VIDEO_PATH_LEGADO):
		path = VIDEO_PATH_LEGADO
	if path == "":
		return
	var stream := load(path) as VideoStream
	if stream != null:
		_player.stream = stream


func _on_assist() -> void:
	if _player.stream != null:
		_player.play()


func _on_store() -> void:
	stored.emit()
	close()


func _on_close() -> void:
	close()


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()
