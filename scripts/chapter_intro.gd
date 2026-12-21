class_name ChapterIntro
extends CanvasLayer
## Abertura do Capítulo 1: tela preta, voz vermelha e pensamentos em itálico.
## Não usa VHS/HUD: a câmera do Carlito ainda está desligada.

signal finished

const LINES := [
	{"who": "VOZ MISTERIOSA", "text": "Não olhe. Prossiga.", "kind": "voice", "hold": 2.6},
	{"who": "", "text": "...", "kind": "silence", "hold": 1.6},
	{"who": "VOZ MISTERIOSA", "text": "Você trilhou um caminho cosmicamente perfeito.", "kind": "voice", "hold": 3.3},
	{"who": "VOZ MISTERIOSA", "text": "As pessoas que você sacrificou foram de grande ajuda.", "kind": "voice", "hold": 3.4},
	{"who": "VOZ MISTERIOSA", "text": "Mas creio que você guarda certo remorso, não é?", "kind": "voice", "hold": 3.4},
	{"who": "", "text": "...", "kind": "silence", "hold": 1.8},
	{"who": "VOZ MISTERIOSA", "text": "Pensei que teria algo a dizer dessa vez.", "kind": "voice", "hold": 3.1},
	{"who": "", "text": "...", "kind": "silence", "hold": 1.8},
	{"who": "VOZ MISTERIOSA", "text": "Não há nada atrás de você. Prossiga.", "kind": "voice", "hold": 3.1},
	{"who": "", "text": "...", "kind": "silence", "hold": 1.6},
	{"who": "VOZ MISTERIOSA", "text": "Você serviu um bom trabalho.", "kind": "voice", "hold": 3.0},
	{"who": "VOZ MISTERIOSA", "text": "Seu fim servindo a um grande propósito será de grande ajuda.", "kind": "voice", "hold": 3.8},
	{"who": "VOZ MISTERIOSA", "text": "Obrigado pelo seu trabalho, Carlito.", "kind": "voice", "hold": 3.4},
	{"who": "VOZ MISTERIOSA", "text": "Nos vemos em sua crisálida.", "kind": "voice", "hold": 4.2},
]

var _black: ColorRect
var _chapter: Label
var _speaker: Label
var _body: Label
var _hint: Label
var _voice: AudioStreamPlayer
var _voice_streams: Array[AudioStream] = []
var _voice_idx := 0
var _bed: AudioStreamPlayer
var _running := false
var _skip := false


func _ready() -> void:
	layer = 200
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_black = ColorRect.new()
	_black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_black.color = Color(0.004, 0.005, 0.004, 1)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_black)

	_chapter = Label.new()
	_chapter.text = "DreamMaze\nFITA 01 — CARLITO PASCOAL"
	_chapter.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_chapter.offset_top = 38
	_chapter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter.add_theme_font_override("font", UiFonts.mono())
	_chapter.add_theme_color_override("font_color", Color(0.62, 0.58, 0.46))
	_chapter.add_theme_font_size_override("font_size", 16)
	_chapter.modulate.a = 0.0
	root.add_child(_chapter)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 880
	col.add_theme_constant_override("separation", 16)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(col)

	_speaker = Label.new()
	_speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speaker.add_theme_font_override("font", UiFonts.mono())
	_speaker.add_theme_font_size_override("font_size", 14)
	_speaker.modulate.a = 0.0
	col.add_child(_speaker)

	_body = Label.new()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(840, 130)
	_body.add_theme_font_override("font", _special_elite())
	_body.add_theme_font_size_override("font_size", 31)
	_body.modulate.a = 0.0
	col.add_child(_body)

	_hint = Label.new()
	_hint.text = "ESPAÇO  ·  PULAR"
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -48
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_override("font", UiFonts.mono())
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color(0.52, 0.48, 0.38))
	_hint.modulate.a = 0.0
	root.add_child(_hint)

	_voice = AudioStreamPlayer.new()
	_voice.bus = &"Voice"
	_voice.volume_db = -18.0
	add_child(_voice)
	# Voz Misteriosa (20/12/2026): 10 falas gravadas pelo Chatterbox e tratadas no
	# SoundCraft (tools/audio_voice/sc_misteriosa.py). Cada linha "voice" toca a sua.
	for i in 10:
		var vp := "res://assets/audio/voice_misteriosa_%d.ogg" % i
		if ResourceLoader.exists(vp):
			_voice_streams.append(load(vp))
	_bed = AudioStreamPlayer.new()
	_bed.bus = &"Ambience"
	_bed.volume_db = -25.0
	var amb := "res://assets/audio/ambience.ogg"
	if ResourceLoader.exists(amb):
		var s: AudioStream = load(amb)
		if s is AudioStreamOggVorbis:
			(s as AudioStreamOggVorbis).loop = true
		elif s is AudioStreamWAV:
			var w := s as AudioStreamWAV
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
			w.loop_end = int(w.get_length() * w.mix_rate)
		_bed.stream = s
	add_child(_bed)


func start() -> void:
	visible = true
	_running = true
	_skip = false
	_voice_idx = 0
	if _bed.stream != null:
		_bed.play()
	var tw := create_tween()
	tw.tween_property(_chapter, "modulate:a", 1.0, 1.2)
	await tw.finished
	await get_tree().create_timer(1.0).timeout
	var hint := create_tween()
	hint.tween_interval(1.0)
	hint.tween_property(_hint, "modulate:a", 1.0, 0.8)
	for line: Dictionary in LINES:
		if _skip:
			break
		await _show_line(line)
	await _end()
	_running = false
	if _bed.playing:
		_bed.stop()
	visible = false
	finished.emit()


func _show_line(line: Dictionary) -> void:
	var kind := str(line.get("kind", "thought"))
	var who := str(line.get("who", ""))
	var text := str(line.get("text", ""))
	var hold := float(line.get("hold", 3.0))

	_speaker.text = who
	_body.text = text
	_speaker.modulate.a = 0.0
	_body.modulate.a = 0.0
	_body.visible_ratio = 0.0

	match kind:
		"voice":
			_speaker.add_theme_color_override("font_color", Color(0.72, 0.15, 0.12))
			_body.add_theme_font_override("font", _special_elite())
			_body.add_theme_color_override("font_color", Color(0.88, 0.18, 0.14))
			_body.add_theme_font_size_override("font_size", 31)
			if _voice_idx < _voice_streams.size():
				_voice.stream = _voice_streams[_voice_idx]
				_voice.volume_db = -8.0
				_voice.play()
				hold = maxf(hold, _voice.stream.get_length() - 2.4)
			_voice_idx += 1
		"thought":
			_speaker.add_theme_color_override("font_color", Color(0.42, 0.40, 0.33))
			_body.add_theme_font_override("font", UiFonts.serif_italic())
			_body.add_theme_color_override("font_color", Color(0.84, 0.81, 0.70))
			_body.add_theme_font_size_override("font_size", 33)
		"ellipsis":
			_speaker.text = ""
			_body.add_theme_font_override("font", _special_elite())
			_body.add_theme_color_override("font_color", Color(0.43, 0.40, 0.32))
			_body.add_theme_font_size_override("font_size", 30)
		"silence":
			_speaker.text = ""
			_body.text = "..."
			_body.add_theme_font_override("font", _special_elite())
			_body.add_theme_color_override("font_color", Color(0.34, 0.31, 0.25))
			_body.add_theme_font_size_override("font_size", 25)

	var fade := create_tween().set_parallel(true)
	fade.tween_property(_speaker, "modulate:a", 1.0, 0.35)
	fade.tween_property(_body, "modulate:a", 1.0, 0.5)
	await fade.finished
	var typing := clampf(text.length() / 46.0, 0.35, 4.0)
	var type_tw := create_tween()
	type_tw.tween_property(_body, "visible_ratio", 1.0, typing)
	await type_tw.finished
	if _skip:
		return
	await get_tree().create_timer(hold).timeout
	if _voice.playing:
		var vf := create_tween()
		vf.tween_property(_voice, "volume_db", -60.0, 0.5)
		vf.tween_callback(_stop_voice)
	var out := create_tween().set_parallel(true)
	out.tween_property(_speaker, "modulate:a", 0.0, 0.35)
	out.tween_property(_body, "modulate:a", 0.0, 0.35)
	await out.finished


func _stop_voice() -> void:
	_voice.stop()
	_voice.volume_db = -8.0


func _end() -> void:
	if _voice.playing:
		_stop_voice()
	var out := create_tween().set_parallel(true)
	out.tween_property(_chapter, "modulate:a", 0.0, 0.8)
	out.tween_property(_hint, "modulate:a", 0.0, 0.4)
	out.tween_property(_speaker, "modulate:a", 0.0, 0.2)
	out.tween_property(_body, "modulate:a", 0.0, 0.2)
	await out.finished
	_black.color.a = 1.0


func _special_elite() -> Font:
	var path := "res://assets/fonts/SpecialElite-Regular.ttf"
	if ResourceLoader.exists(path):
		return load(path)
	return UiFonts.serif()


func _input(event: InputEvent) -> void:
	if not _running or _skip:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		if key == KEY_SPACE or key == KEY_ENTER or key == KEY_ESCAPE:
			_skip = true
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		_skip = true
		get_viewport().set_input_as_handled()
