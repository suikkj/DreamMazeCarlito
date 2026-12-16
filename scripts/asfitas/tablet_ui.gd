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
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.92)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(980, 760)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012, 0.016, 0.014, 0.98)
	style.border_color = Color(0.30, 0.36, 0.28, 0.8)
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.8)
	style.shadow_size = 30
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	margin.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	col.add_child(header)

	var title := Label.new()
	title.text = "EXPEDIÇÃO 03 - CASA ESTRANHA // ARQUIVO DE VÍDEO"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", ArchiveTokens.BONE)
	header.add_child(title)

	var close := Button.new()
	close.text = "FECHAR  [ESC]"
	close.add_theme_font_override("font", UiFonts.mono())
	close.add_theme_font_size_override("font_size", 12)
	close.pressed.connect(_on_close)
	header.add_child(close)

	var video_box := AspectRatioContainer.new()
	video_box.ratio = 4.0 / 3.0
	video_box.stretch_mode = AspectRatioContainer.STRETCH_FIT
	video_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	video_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(video_box)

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
	_fallback.add_theme_font_size_override("font_size", 16)
	_fallback.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	video_box.add_child(_fallback)

	var line := Label.new()
	line.text = "“O que? O meu video? Por que ele ta aqui?”"
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_font_override("font", UiFonts.mono())
	line.add_theme_font_size_override("font_size", 14)
	line.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	col.add_child(line)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 10)
	col.add_child(actions)

	_assist = Button.new()
	_assist.text = "ASSISTIR"
	_assist.add_theme_font_override("font", UiFonts.mono())
	_assist.add_theme_font_size_override("font_size", 14)
	_assist.pressed.connect(_on_assist)
	actions.add_child(_assist)

	_store = Button.new()
	_store.text = "GUARDAR NO INVENTÁRIO"
	_store.add_theme_font_override("font", UiFonts.mono())
	_store.add_theme_font_size_override("font_size", 14)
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
