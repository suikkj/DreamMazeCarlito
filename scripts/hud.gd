class_name Hud
extends CanvasLayer
## HUD de camcorder: camada fina sobre o mundo, sem painéis de dashboard.
## A API pública é a mesma usada por Main/Player; a composição mudou.

var _root: Control
var _rec_dot: Label
var _rec_text: Label
var _tape: Label
var _timecode: Label
var _battery: BatteryGauge
var _battery_label: Label
var _nv: Label
var _mic: Label
var _focus: Label
var _breath: Label
var _date: Label
var _saved_label: Label
var _saved_timer := 0.0
var _floor: Label
var _archive: Label
var _room_box: VBoxContainer
var _room_label: Label
var _room_timer := 0.0
var _room_tween: Tween
var _prompt_root: VBoxContainer
var _prompt_key: Keycap
var _prompt_icon: TextureRect
var _prompt_text: Label
var _subtitle: Label
var _objective: Label
var _threat_rect: ColorRect
var _death: ColorRect
var _death_label: Label
var _death_sub: Label
var _blink := 0.0
var _sub_timer := 0.0
var _threat := 0.0


func _ready() -> void:
	layer = 70
	_build()


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	_threat_rect = ColorRect.new()
	_threat_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_threat_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tm := ShaderMaterial.new()
	tm.shader = load("res://shaders/vignette.gdshader")
	_threat_rect.material = tm
	_root.add_child(_threat_rect)

	var top_grad := _gradient(Color(0, 0, 0, 0.64))
	top_grad.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_grad.offset_bottom = 96
	_root.add_child(top_grad)
	var bottom_grad := _gradient(Color(0, 0, 0, 0.68), true)
	bottom_grad.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_grad.offset_top = -128
	_root.add_child(bottom_grad)

	var viewfinder := ViewfinderFrame.new()
	_root.add_child(viewfinder)

	# Moldura física do viewfinder: cantos, riscos e scanlines.
	var frame_path := "res://assets/textures/hud_frame.png"
	if ResourceLoader.exists(frame_path):
		var frame := TextureRect.new()
		frame.texture = load(frame_path)
		frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.stretch_mode = TextureRect.STRETCH_SCALE
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.modulate = Color(1, 1, 1, 0.72)
		_root.add_child(frame)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 96)
	margin.add_theme_constant_override("margin_right", 96)
	margin.add_theme_constant_override("margin_top", 54)
	margin.add_theme_constant_override("margin_bottom", 54)
	_root.add_child(margin)

	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 8)
	margin.add_child(col)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 9)
	col.add_child(top)

	# ícone de camcorder do pacote GUI do Game-icons.net (CC BY 3.0)
	var cam_icon := TextureRect.new()
	cam_icon.texture = load("res://assets/ui/icons/video-camera.png")
	cam_icon.custom_minimum_size = Vector2(19, 19)
	cam_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cam_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cam_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cam_icon.modulate = ArchiveTokens.BONE
	cam_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(cam_icon)

	_rec_dot = _label("●", &"HudAlert", 18)
	_rec_dot.add_theme_color_override("font_color", ArchiveTokens.RECORD)
	top.add_child(_rec_dot)
	_rec_text = _label("REC", &"HudLabel")
	top.add_child(_rec_text)
	_tape = _label("FITA 01", &"HudDim")
	top.add_child(_tape)

	var top_spacer := Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(top_spacer)

	_battery_label = _label("BAT", &"HudDim")
	top.add_child(_battery_label)
	_battery = BatteryGauge.new()
	_battery.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(_battery)
	_nv = _label("NV", &"HudLabel")
	_nv.add_theme_color_override("font_color", ArchiveTokens.COLD)
	_nv.visible = false
	top.add_child(_nv)
	_mic = _label("MIC", &"HudAlert")
	_mic.visible = false
	top.add_child(_mic)
	_focus = _label("FOCO", &"HudLabel")
	_focus.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	_focus.visible = false
	top.add_child(_focus)
	_breath = _label("PRENDE", &"HudLabel")
	_breath.add_theme_color_override("font_color", ArchiveTokens.RECORD)
	_breath.visible = false
	top.add_child(_breath)
	_timecode = _label("SP 00:00", &"HudValue")
	_timecode.custom_minimum_size.x = 104
	_timecode.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(_timecode)

	var flex := Control.new()
	flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	flex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(flex)

	var prompt_center := CenterContainer.new()
	prompt_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(prompt_center)

	_prompt_root = VBoxContainer.new()
	_prompt_root.visible = false
	_prompt_root.add_theme_constant_override("separation", 4)
	_prompt_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_center.add_child(_prompt_root)

	var prompt_rule := ColorRect.new()
	prompt_rule.custom_minimum_size = Vector2(420, 1)
	prompt_rule.color = ArchiveTokens.LINE
	prompt_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_root.add_child(prompt_rule)

	var prompt_line := HBoxContainer.new()
	prompt_line.add_theme_constant_override("separation", 10)
	prompt_line.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_root.add_child(prompt_line)
	_prompt_icon = TextureRect.new()
	_prompt_icon.custom_minimum_size = Vector2(18, 18)
	_prompt_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prompt_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_prompt_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_prompt_icon.modulate = ArchiveTokens.AMBER
	_prompt_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_line.add_child(_prompt_icon)
	_prompt_key = Keycap.new()
	_prompt_key.key_text = "E"
	prompt_line.add_child(_prompt_key)
	_prompt_text = _label("", &"HudLabel")
	_prompt_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_line.add_child(_prompt_text)

	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	col.add_child(gap)

	_subtitle = _label("", &"SubtitleLabel")
	_subtitle.visible = false
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle.custom_minimum_size.x = 760
	_subtitle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_subtitle)

	# Objetivo persistente da missão: não usa o timer dos avisos/subtítulos.
	_objective = _label("", &"HudLabel")
	_objective.visible = false
	_objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective.custom_minimum_size.x = 760
	_objective.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_objective)

	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bottom)
	var date := _label("17/12/5912  03:13", &"HudDim")
	_date = date
	bottom.add_child(date)
	# Indicador de save: aparece quando o jogador conclui um objetivo.
	_saved_label = _label("", &"HudLabel")
	_saved_label.add_theme_color_override("font_color", Color(0.62, 0.86, 0.90))
	_saved_label.visible = false
	bottom.add_child(_saved_label)
	var bottom_spacer := Control.new()
	bottom_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(bottom_spacer)
	_floor = _label("ANDAR --", &"HudDim")
	_floor.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bottom.add_child(_floor)
	var floor_gap := Control.new()
	floor_gap.custom_minimum_size.x = 16
	bottom.add_child(floor_gap)
	var archive := _label("FITA 01  ·  ARQUIVO  ·  TAB MAPA", &"HudDim")
	archive.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_archive = archive
	bottom.add_child(archive)

	# OSD físico do camcorder: HD / AUTO / abertura, como no viewfinder de referência
	var osd := VBoxContainer.new()
	osd.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	osd.offset_left = 32
	osd.offset_top = -112
	osd.offset_bottom = -54
	osd.add_theme_constant_override("separation", 1)
	osd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(osd)
	for line: String in ["▣ HD", "AUTO", "F2.4"]:
		var l := _label(line, &"HudLabel", 14 if line.begins_with("▣") else 13)
		l.add_theme_color_override("font_color", Color(0.72, 0.70, 0.58, 0.82))
		osd.add_child(l)

	# Card de sala: aparece por 2,5 s ao entrar; não fica permanente.
	var room_center := CenterContainer.new()
	room_center.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	room_center.offset_top = 62
	room_center.offset_bottom = 150
	room_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(room_center)
	_room_box = VBoxContainer.new()
	_room_box.visible = false
	_room_box.modulate.a = 0.0
	_room_box.add_theme_constant_override("separation", 5)
	_room_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room_center.add_child(_room_box)
	var room_rule := ColorRect.new()
	room_rule.custom_minimum_size = Vector2(340, 1)
	room_rule.color = ArchiveTokens.AMBER
	room_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_room_box.add_child(room_rule)
	_room_label = _label("", &"RoomTitle")
	_room_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_room_box.add_child(_room_label)

	# Morte / rebobinamento.
	_death = ColorRect.new()
	_death.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_death.color = Color(0, 0, 0, 0)
	_death.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_death)
	var death_center := CenterContainer.new()
	death_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	death_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(death_center)
	var death_box := VBoxContainer.new()
	death_box.add_theme_constant_override("separation", 8)
	death_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	death_center.add_child(death_box)
	_death_label = _label("SINAL PERDIDO", &"HudAlert")
	_death_label.add_theme_font_size_override("font_size", 40)
	_death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_label.modulate.a = 0.0
	death_box.add_child(_death_label)
	_death_sub = _label("FITA CORROMPIDA  //  REBOBINANDO", &"HudDim")
	_death_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_sub.modulate.a = 0.0
	death_box.add_child(_death_sub)


func _label(text_value: String, variation: StringName, size: int = -1) -> Label:
	var l := Label.new()
	l.text = text_value
	l.theme_type_variation = variation
	if size > 0:
		l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _gradient(tint: Color, flip := false) -> TextureRect:
	var g := Gradient.new()
	g.colors = PackedColorArray([tint, Color(tint.r, tint.g, tint.b, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 1.0])
	if flip:
		g.colors = PackedColorArray([Color(tint.r, tint.g, tint.b, 0.0), tint])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 8
	tex.height = 64
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func set_time(t: String) -> void:
	_timecode.text = "SP " + t


func set_tape(t: String) -> void:
	if _tape != null:
		_tape.text = t


func set_date(t: String) -> void:
	if _date != null:
		_date.text = t


## Pisca "● SALVO" no rodapé quando um objetivo é concluído e o jogo grava.
func flash_saved(text: String = "● SALVO  ·  OBJETIVO CONCLUÍDO") -> void:
	if _saved_label == null:
		return
	_saved_label.text = text
	_saved_label.visible = true
	_saved_label.modulate.a = 1.0
	_saved_timer = 3.2


func set_floor(n: int) -> void:
	if _floor != null:
		var game := get_node_or_null("/root/Game")
		if game != null:
			_floor.text = "ANDAR " + str(game.floor_label(n))
		else:
			_floor.text = "ANDAR " + (("B%d" % abs(n)) if n < 0 else ("%02d" % n))


func set_archive(t: String) -> void:
	if _archive != null:
		_archive.text = t


func set_battery(ratio: float) -> void:
	var r := clampf(ratio, 0.0, 1.0)
	_battery.ratio = r
	var low := r <= 0.2
	_battery_label.add_theme_color_override("font_color", ArchiveTokens.RECORD if low else ArchiveTokens.MUTED)
	_battery_label.text = "BAT!" if low else "BAT"


func set_prompt(text: String) -> void:
	if text.is_empty():
		_prompt_root.visible = false
		return
	_prompt_root.visible = true
	_prompt_key.visible = false
	_prompt_text.text = "[E] para interagir — " + text
	_prompt_icon.texture = _icon_for_prompt(text)


func _icon_for_prompt(text: String) -> Texture2D:
	var icon := "keyboard"
	var upper := text.to_upper()
	if upper.contains("SAÍDA") or upper.contains("VOLTAR"):
		icon = "exit-door"
	elif upper.contains("ENTRAR") or upper.contains("ABRIR"):
		icon = "entry-door"
	elif upper.contains("MAPA"):
		icon = "files"
	elif upper.contains("REGISTRO") or upper.contains("CONSULTAR"):
		icon = "open-book"
	var path := "res://assets/ui/icons/%s.png" % icon
	if ResourceLoader.exists(path):
		return load(path)
	return null


func set_night_vision(on: bool) -> void:
	_nv.visible = on


func set_mic(on: bool) -> void:
	if _mic == null:
		return
	_mic.visible = true
	_mic.text = "MIC" if on else "MIC OFF"
	_mic.add_theme_color_override("font_color", ArchiveTokens.RECORD if on else ArchiveTokens.MUTED)


func set_focus(on: bool) -> void:
	if _focus != null:
		_focus.visible = on


func set_breath(on: bool) -> void:
	if _breath != null:
		_breath.visible = on


func set_room(room_name: String) -> void:
	if _room_tween != null and _room_tween.is_valid():
		_room_tween.kill()
		_room_tween = null
	if room_name.strip_edges() == "":
		_room_box.visible = false
		_room_timer = 0.0
		return
	_room_label.text = room_name.to_upper()
	_room_box.visible = true
	_room_box.modulate.a = 1.0
	_room_timer = 2.5


func set_threat(v: float) -> void:
	_threat = lerpf(_threat, clampf(v, 0.0, 1.0), 0.08)
	var m := _threat_rect.material as ShaderMaterial
	if m != null:
		m.set_shader_parameter("threat", _threat)


func subtitle(text: String, seconds: float = 4.0) -> void:
	var game := get_node_or_null("/root/Game")
	if game != null and not bool(game.settings.get("subtitles", true)):
		return
	_subtitle.text = text
	_subtitle.visible = true
	_sub_timer = seconds


## Objetivo da missão: fica na tela até o estado da história mudar.
func set_objective(text: String) -> void:
	if _objective == null:
		return
	_objective.text = text
	_objective.visible = text.strip_edges() != ""


func death_flash() -> void:
	_subtitle.visible = false
	_prompt_root.visible = false
	var tw := create_tween()
	tw.tween_property(_death, "color:a", 1.0, 0.18)
	tw.parallel().tween_property(_death_label, "modulate:a", 1.0, 0.18)
	tw.parallel().tween_property(_death_sub, "modulate:a", 1.0, 0.18)
	await get_tree().create_timer(1.2).timeout
	var tw2 := create_tween()
	tw2.tween_property(_death, "color:a", 0.0, 0.5)
	tw2.parallel().tween_property(_death_label, "modulate:a", 0.0, 0.5)
	tw2.parallel().tween_property(_death_sub, "modulate:a", 0.0, 0.5)


func toast(text: String) -> void:
	subtitle(text, 3.0)


func _process(delta: float) -> void:
	_blink += delta
	if _saved_timer > 0.0:
		_saved_timer -= delta
		if _saved_label != null:
			if _saved_timer <= 0.0:
				_saved_label.visible = false
			elif _saved_timer < 0.7:
				_saved_label.modulate.a = clampf(_saved_timer / 0.7, 0.0, 1.0)
	if _rec_dot != null:
		_rec_dot.modulate.a = 1.0 if fmod(_blink, 1.2) < 0.78 else 0.06
	if _sub_timer > 0.0:
		_sub_timer -= delta
		if _sub_timer <= 0.0:
			_subtitle.visible = false
	if _room_timer > 0.0:
		_room_timer -= delta
		if _room_timer <= 0.0 and _room_box.visible:
			_room_tween = create_tween()
			_room_tween.tween_property(_room_box, "modulate:a", 0.0, 0.4)
			_room_tween.tween_callback(func() -> void:
				_room_box.visible = false
				_room_tween = null)
