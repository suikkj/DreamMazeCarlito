class_name Hud
extends CanvasLayer
## HUD de camcorder found-footage v3 (doc DIRECAO-ARTE-UI-FOUND-FOOTAGE §4.2).
##
## OSD em bloco: REC ● timecode (ponto vermelho pisca 1 Hz) + `SP FITA 01` no
## topo esquerdo; bateria desenhada em `_draw()` (88×40, 4 células hachuradas,
## pisca ≤15%) no topo direito; `▣ HD` / `AUTO` em bloco invertido / `F2.4` e
## olho NV no canto inferior direito; data âmbar 28 px no inferior esquerdo;
## retícula de 12 px + 4 cantos de foco só com interativo sob a mira; prompt
## `▸ [E] TEXTO` sem caixa (28 px, sombra 1 px, ▸ pisca 1 Hz); título de lugar
## transitório (2,5 s, wipe em degraus); legenda Plex Mono 30 px sobre backplate
## 70%, máx. 2 linhas; nada de barras de vida/stamina nem cards arredondados.
## A API pública é a mesma usada por Main/QA: `_subtitle`, `_objective`, `_date`
## continuam sendo Labels lidos pelos testes.

var _root: Control
var _margin: MarginContainer
var _rec_dot: Label
var _rec_text: Label
var _tape: Label
var _timecode: Label
var _battery: _BatteryOSD
var _battery_label: Label
var _nv: Label
var _mic: Label
var _focus: Label
var _breath: Label
var _date: Label
var _saved_label: Label
var _saved_timer := 0.0
var _sub_timer := 0.0
var _floor: Label
var _archive: Label
var _room_box: VBoxContainer
var _room_label: Label
var _room_timer := 0.0
var _room_wipe := 0.0
var _room_fading := false
var _room_fade := 0.0
var _prompt_root: HBoxContainer
var _prompt_arrow: Label
var _prompt_text: Label
var _subtitle: Label
var _objective: Label
var _reticle: _Reticle
var _threat_rect: ColorRect
var _death: ColorRect
var _death_label: Label
var _death_sub: Label
var _threat := 0.0
var _blink_t := 0.0


func _ready() -> void:
	layer = 70
	_build()
	if not Game.settings_changed.is_connected(_apply_margins):
		Game.settings_changed.connect(_apply_margins)
	get_viewport().size_changed.connect(_apply_margins)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Vinheta de ameaça (Drifter perto): mesmo shader de antes, sem mudar o OSD.
	_threat_rect = ColorRect.new()
	_threat_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_threat_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tm := ShaderMaterial.new()
	tm.shader = load("res://shaders/vignette.gdshader")
	_threat_rect.material = tm
	_root.add_child(_threat_rect)

	_reticle = _Reticle.new()
	_reticle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_reticle)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_margin)
	_apply_margins()

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(col)

	# ---- topo: REC (esq.) … bateria (dir.)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 24)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)

	var tl := VBoxContainer.new()
	tl.add_theme_constant_override("separation", 2)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(tl)

	var rec_row := HBoxContainer.new()
	rec_row.add_theme_constant_override("separation", 8)
	rec_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl.add_child(rec_row)
	_rec_text = FoundFootageUI.osd_label("REC", 26, FoundFootageUI.OSD_WHITE)
	rec_row.add_child(_rec_text)
	_rec_dot = FoundFootageUI.osd_label("●", 26, FoundFootageUI.REC_RED)
	rec_row.add_child(_rec_dot)
	_timecode = FoundFootageUI.osd_label("0:00:00", 26, FoundFootageUI.OSD_WHITE)
	rec_row.add_child(_timecode)

	_tape = FoundFootageUI.osd_label("SP   FITA 01", 20, FoundFootageUI.LCD_OSD)
	tl.add_child(_tape)

	# Título de lugar transitório (2,5 s) logo abaixo do REC, wipe em degraus.
	_room_box = VBoxContainer.new()
	_room_box.visible = false
	_room_box.add_theme_constant_override("separation", 0)
	_room_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tl.add_child(_room_box)
	_room_label = FoundFootageUI.osd_label("", 30, FoundFootageUI.DATE_AMBER)
	_room_box.add_child(_room_label)

	var top_space := Control.new()
	top_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(top_space)

	var tr := VBoxContainer.new()
	tr.add_theme_constant_override("separation", 4)
	tr.alignment = BoxContainer.ALIGNMENT_BEGIN
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(tr)

	var bat_row := HBoxContainer.new()
	bat_row.alignment = BoxContainer.ALIGNMENT_END
	bat_row.add_theme_constant_override("separation", 10)
	bat_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.add_child(bat_row)
	_battery_label = FoundFootageUI.osd_label("BAT", 20, FoundFootageUI.LCD_OSD)
	_battery_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bat_row.add_child(_battery_label)
	_battery = _BatteryOSD.new()
	_battery.custom_minimum_size = Vector2(88, 40)
	_battery.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_battery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bat_row.add_child(_battery)

	_mic = FoundFootageUI.osd_label("MIC OFF", 20, FoundFootageUI.LCD_OSD)
	_mic.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mic.visible = false
	tr.add_child(_mic)

	var stat_row := HBoxContainer.new()
	stat_row.alignment = BoxContainer.ALIGNMENT_END
	stat_row.add_theme_constant_override("separation", 14)
	stat_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.add_child(stat_row)
	_focus = FoundFootageUI.osd_label("FOCO", 20, FoundFootageUI.DATE_AMBER)
	_focus.visible = false
	stat_row.add_child(_focus)
	_breath = FoundFootageUI.osd_label("PRENDE", 20, FoundFootageUI.REC_RED)
	_breath.visible = false
	stat_row.add_child(_breath)

	# ---- espaço central: retícula + prompt + legenda + objetivo no rodapé
	var flex := Control.new()
	flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	flex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(flex)

	# Prompt SEM caixa: `▸ [E] TEXTO`, ▸ pisca 1 Hz, sombra dura 1 px.
	var prompt_center := CenterContainer.new()
	prompt_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(prompt_center)
	_prompt_root = HBoxContainer.new()
	_prompt_root.visible = false
	_prompt_root.add_theme_constant_override("separation", 12)
	_prompt_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_center.add_child(_prompt_root)
	_prompt_arrow = FoundFootageUI.osd_label(">", 28, FoundFootageUI.DATE_AMBER)  # ASCII: VCR OSD Mono não tem ▸
	_prompt_root.add_child(_prompt_arrow)
	_prompt_text = FoundFootageUI.osd_label("", 28, FoundFootageUI.OSD_WHITE)
	_prompt_root.add_child(_prompt_text)

	var gap1 := Control.new()
	gap1.custom_minimum_size.y = 10
	gap1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap1)

	# Legenda: IBM Plex Mono 30 px sobre backplate preto 70%, máx. 2 linhas.
	_subtitle = Label.new()
	_subtitle.visible = false
	FoundFootageUI.subtitle_style(_subtitle, 30)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle.custom_minimum_size = Vector2(980, 0)
	_subtitle.max_lines_visible = 2
	_subtitle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_subtitle)

	var gap2 := Control.new()
	gap2.custom_minimum_size.y = 8
	gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap2)

	# Objetivo persistente: OSD centralizado, sem caixa; strings exatas do Main.
	_objective = FoundFootageUI.osd_label("", 24, FoundFootageUI.OSD_WHITE)
	_objective.visible = false
	_objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective.custom_minimum_size = Vector2(900, 0)
	_objective.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_objective)

	var gap3 := Control.new()
	gap3.custom_minimum_size.y = 14
	gap3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap3)

	# ---- rodapé: data âmbar (esq.) … andar/arquivo + HD/AUTO/F2.4/NV (dir.)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 16)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bottom)

	var bl := VBoxContainer.new()
	bl.add_theme_constant_override("separation", 2)
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(bl)
	_saved_label = FoundFootageUI.osd_label("", 22, FoundFootageUI.NV_GREEN)
	_saved_label.visible = false
	bl.add_child(_saved_label)
	_date = FoundFootageUI.osd_label("17/12/5912  03:13", 28, FoundFootageUI.DATE_AMBER)
	bl.add_child(_date)

	var bottom_space := Control.new()
	bottom_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(bottom_space)

	var br := VBoxContainer.new()
	br.add_theme_constant_override("separation", 2)
	br.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(br)

	var info_row := HBoxContainer.new()
	info_row.alignment = BoxContainer.ALIGNMENT_END
	info_row.add_theme_constant_override("separation", 16)
	info_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	br.add_child(info_row)
	_floor = FoundFootageUI.osd_label("ANDAR --", 20, FoundFootageUI.LCD_OSD)
	info_row.add_child(_floor)
	_archive = FoundFootageUI.osd_label("FITA 01  ·  ARQUIVO  ·  TAB MAPA", 20, FoundFootageUI.LCD_OSD)
	info_row.add_child(_archive)

	var osd_row := HBoxContainer.new()
	osd_row.alignment = BoxContainer.ALIGNMENT_END
	osd_row.add_theme_constant_override("separation", 14)
	osd_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	br.add_child(osd_row)
	osd_row.add_child(FoundFootageUI.osd_label("HD", 20, FoundFootageUI.LCD_OSD))
	var auto_lbl := FoundFootageUI.osd_label("AUTO", 18, FoundFootageUI.TAPE_BLACK)
	auto_lbl.add_theme_stylebox_override("normal", FoundFootageUI.invert_stylebox(8, 1))
	auto_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	osd_row.add_child(auto_lbl)
	osd_row.add_child(FoundFootageUI.osd_label("F2.4", 20, FoundFootageUI.LCD_OSD))
	_nv = FoundFootageUI.osd_label("● NV", 20, FoundFootageUI.NV_GREEN)
	_nv.visible = false
	osd_row.add_child(_nv)

	# ---- morte: SINAL PERDIDO (mesma sequência de antes)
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
	death_box.add_theme_constant_override("separation", 10)
	death_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	death_center.add_child(death_box)
	_death_label = FoundFootageUI.osd_label("SINAL PERDIDO", 52, FoundFootageUI.REC_RED)
	_death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_label.modulate.a = 0.0
	death_box.add_child(_death_label)
	_death_sub = FoundFootageUI.osd_label("FITA CORROMPIDA  //  REBOBINANDO", 24, FoundFootageUI.LCD_OSD)
	_death_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_sub.modulate.a = 0.0
	death_box.add_child(_death_sub)


func _apply_margins() -> void:
	if _margin == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	var mx := int(96.0 * s)
	var my := int(54.0 * s)
	_margin.add_theme_constant_override("margin_left", mx)
	_margin.add_theme_constant_override("margin_right", mx)
	_margin.add_theme_constant_override("margin_top", my)
	_margin.add_theme_constant_override("margin_bottom", my)


func set_time(t: String) -> void:
	if _timecode != null:
		# playtime_text() vem "mm:ss"; o doc mostra "0:mm:ss"
		_timecode.text = ("0:" + t) if t.length() <= 5 else t


func set_tape(t: String) -> void:
	if _tape != null:
		_tape.text = "SP   " + t


func set_date(t: String) -> void:
	if _date != null:
		_date.text = t


## "● SALVO  ·  OBJETIVO CONCLUÍDO" — 3 s (texto exato do doc/QA).
func flash_saved(text: String = "● SALVO  ·  OBJETIVO CONCLUÍDO") -> void:
	if _saved_label == null:
		return
	_saved_label.text = text
	_saved_label.visible = true
	_saved_label.modulate.a = 1.0
	_saved_timer = 3.0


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
	if _battery != null:
		_battery.ratio = r
	var low := r <= 0.15
	if _battery_label != null:
		_battery_label.text = "BAT!" if low else "BAT"
		_battery_label.add_theme_color_override("font_color", FoundFootageUI.REC_RED if low else FoundFootageUI.LCD_OSD)


func set_prompt(text: String) -> void:
	if _prompt_root == null:
		return
	var act := not text.is_empty()
	if _reticle != null and _reticle.active != act:
		# _draw() só roda de novo com queue_redraw(): sem isso os 4 cantos de foco
		# nunca apareciam (a retícula tinha sido desenhada com active=false).
		_reticle.active = act
		_reticle.queue_redraw()
	if not act:
		_prompt_root.visible = false
		return
	_prompt_root.visible = true
	_prompt_text.text = "[E] " + text


func set_night_vision(on: bool) -> void:
	if _nv != null:
		_nv.visible = on


func set_mic(on: bool) -> void:
	if _mic == null:
		return
	_mic.visible = true
	_mic.text = "MIC ON" if on else "MIC OFF"
	_mic.add_theme_color_override("font_color", FoundFootageUI.NV_GREEN if on else FoundFootageUI.LCD_OSD)


func set_focus(on: bool) -> void:
	if _focus != null:
		_focus.visible = on


func set_breath(on: bool) -> void:
	if _breath != null:
		_breath.visible = on


func set_room(room_name: String) -> void:
	if _room_box == null:
		return
	if room_name.strip_edges() == "":
		_room_box.visible = false
		_room_timer = 0.0
		return
	_room_label.text = room_name.to_upper()
	_room_label.visible_characters = 0
	_room_box.visible = true
	_room_box.modulate.a = 1.0
	_room_timer = 2.5
	_room_wipe = 0.0
	_room_fading = false
	_room_fade = 0.0


func set_threat(v: float) -> void:
	_threat = lerpf(_threat, clampf(v, 0.0, 1.0), 0.08)
	var m := _threat_rect.material as ShaderMaterial
	if m != null:
		m.set_shader_parameter("threat", _threat)


func subtitle(text: String, seconds: float = 4.0) -> void:
	var leg := bool(Game.get_setting("legendas", true))
	var sub_alt := bool(Game.get_setting("subtitles", true))
	if not leg and not sub_alt:
		return
	_subtitle.text = text
	_subtitle.visible = true
	_sub_timer = seconds


## Objetivo da missão: fica na tela até o estado da história mudar.
func set_objective(text: String) -> void:
	if _objective == null:
		return
	_objective.text = text.to_upper()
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
	_blink_t += delta
	# 1 Hz global (FoundFootageUI.blink): ponto REC e seta do prompt.
	var on := FoundFootageUI.blink()
	if _rec_dot != null:
		_rec_dot.modulate.a = 1.0 if on else 0.12
	if _prompt_arrow != null and _prompt_root != null and _prompt_root.visible:
		_prompt_arrow.modulate.a = 1.0 if on else 0.45
	if _battery != null:
		_battery.low_on = on
		_battery.queue_redraw()
	if _saved_timer > 0.0:
		_saved_timer -= delta
		if _saved_label != null:
			if _saved_timer <= 0.0:
				_saved_label.visible = false
			elif _saved_timer < 0.7:
				_saved_label.modulate.a = clampf(_saved_timer / 0.7, 0.0, 1.0)
	if _sub_timer > 0.0:
		_sub_timer -= delta
		if _sub_timer <= 0.0:
			_subtitle.visible = false
	if _room_box != null and _room_box.visible:
		if not _room_fading:
			# wipe em degraus: 8 saltos em 0,32 s
			_room_wipe = minf(1.0, _room_wipe + delta / 0.32)
			var steps := 8
			var shown := int(_room_wipe * float(steps))
			var total := _room_label.text.length()
			_room_label.visible_characters = int(ceil(float(total) * float(shown) / float(steps)))
			if _room_timer > 0.0:
				_room_timer -= delta
				if _room_timer <= 0.0:
					_room_fading = true
					_room_fade = 1.0
		else:
			_room_fade -= delta / 0.4
			_room_box.modulate.a = clampf(_room_fade, 0.0, 1.0)
			if _room_fade <= 0.0:
				_room_box.visible = false
				_room_fading = false


## Bateria desenhada em `_draw()`: contorno 88×40, 4 células hachuradas e
## piscada quando ≤15%. Sempre igual à mecânica de `set_battery(ratio)`.
class _BatteryOSD extends Control:
	var ratio := 1.0
	var low_on := true

	func _draw() -> void:
		var w := 88.0
		var h := 40.0
		var col := Color(FoundFootageUI.OSD_WHITE, 0.88)
		if ratio <= 0.15 and not low_on:
			col = Color(FoundFootageUI.REC_RED, 0.35)
		elif ratio <= 0.15:
			col = FoundFootageUI.REC_RED
		# corpo + pino
		draw_rect(Rect2(0, 0, w, h), col, false, 2.0)
		draw_rect(Rect2(w, h * 0.28, 6.0, h * 0.44), col)
		# 4 células hachuradas
		var pad := 5.0
		var cell_w := (w - pad * 2.0 - 3.0 * 3.0) / 4.0
		var filled := int(ceil(clampf(ratio, 0.0, 1.0) * 4.0))
		for i in 4:
			var x := pad + float(i) * (cell_w + 3.0)
			var r := Rect2(x, pad, cell_w, h - pad * 2.0)
			if i < filled:
				# hachura diagonal dentro da célula
				var step := 4.5
				var k := -r.size.y
				while k < r.size.x:
					var x0 := maxf(0.0, k)
					var y0 := maxf(0.0, -k)
					var x1 := minf(r.size.x, k + r.size.y)
					var y1 := minf(r.size.y, r.size.x - k + r.size.y)
					if x1 > x0:
						draw_line(r.position + Vector2(x0, r.size.y - y0), r.position + Vector2(x1, r.size.y - y1), col, 2.0)
					k += step
			else:
				draw_rect(r, Color(col, 0.22), false, 1.0)


## Retícula: cruz de 12 px sempre; 4 cantos de foco finos quando há interativo
## sob a mira; poeira de lente fixa (determinística por seed) em baixa opacidade.
class _Reticle extends Control:
	var active := false

	func _draw() -> void:
		var sz := size
		if sz.x <= 0.0 or sz.y <= 0.0:
			return
		var c := sz * 0.5
		var white := Color(FoundFootageUI.OSD_WHITE, 0.95)
		var under := Color(0, 0, 0, 0.55)
		# sub-traço escuro p/ a cruz aparecer sobre cenas claras
		draw_line(c + Vector2(-7, 0), c + Vector2(7, 0), under, 3.0)
		draw_line(c + Vector2(0, -7), c + Vector2(0, 7), under, 3.0)
		draw_line(c + Vector2(-7, 0), c + Vector2(7, 0), white, 2.0)
		draw_line(c + Vector2(0, -7), c + Vector2(0, 7), white, 2.0)
		# poeira de lente: 3 pontos estáticos (seed fixa)
		var rng := RandomNumberGenerator.new()
		rng.seed = 5912
		for i in 3:
			var p := Vector2(rng.randf_range(0.08, 0.92) * sz.x, rng.randf_range(0.10, 0.90) * sz.y)
			var rad := rng.randf_range(1.2, 2.8)
			draw_circle(p, rad, Color(0, 0, 0, 0.35))
			draw_circle(p + Vector2(-0.6, -0.6), rad * 0.5, Color(0.9, 0.9, 0.85, 0.10))
		if active:
			var o := 30.0
			var arm := 11.0
			for sx in [-1.0, 1.0]:
				for sy in [-1.0, 1.0]:
					var corner: Vector2 = c + Vector2(sx * o, sy * o)
					draw_line(corner, corner - Vector2(sx * arm, 0), Color(0, 0, 0, 0.55), 3.5)
					draw_line(corner, corner - Vector2(0, sy * arm), Color(0, 0, 0, 0.55), 3.5)
					draw_line(corner, corner - Vector2(sx * arm, 0), Color(FoundFootageUI.OSD_WHITE, 0.92), 2.0)
					draw_line(corner, corner - Vector2(0, sy * arm), Color(FoundFootageUI.OSD_WHITE, 0.92), 2.0)
