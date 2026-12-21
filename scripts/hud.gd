class_name Hud
extends CanvasLayer
## HUD — GUI v5 "a TV na sala escura" (docs/DIRECAO-ARTE-UI-v5.md; mockup
## 02-hud-exploracao): quase nada de interface. Ponto 4 px no centro; prompt
## sob o centro em duas linhas (nome do objeto em itálico Cormorant 34 + `E` em
## Plex Mono 15 na frente da ação); anotação/legenda no rodapé esquerdo (mono
## `anotado` + itálico 34); `● REC` + timecode VCR OSD no topo direito;
## ícone de bateria (`BatteryWidget`, 5 células; scripts/asfitas/battery_widget.gd)
## com legenda mono 15 no rodapé direito. Sem data âmbar, sem barra de objetivo
## visível, sem molduras.
## F3 (20/12/2026): rastreador de objetivo de 1 linha no topo esquerdo (`▸ TÍTULO` +
## andar de destino em cinza), com a opção `objetivo_hud` (sempre / ao mudar /
## nunca). `_objective` é o rótulo do título (texto p/ QA).
## API preservada: `_subtitle`, `_objective` (título do objetivo), `_date` (oculta),
## `_margin` (96×62×92 × osd_scale), `_prompt_root/_prompt_text/_prompt_name/
## _prompt_key`, `_reticle`, `_battery`, `_rec_text`, `_saved_label`,
## `_room_box/_room_label`, setters e `death_flash()`/`toast()`/`subtitle()`.
## a10 (20/12/2026): todo texto que fica sobre a cena (prompt, legenda, rastreador,
## título de lugar, REC/timecode) ganha sombra externa preta + contorno (`_legible`),
## mais fortes no modo `osd_legivel`; ver `_apply_legibility()`.

const Missions := preload("res://scripts/missions.gd")
const BatteryWidget := preload("res://scripts/asfitas/battery_widget.gd")

var _root: Control
var _margin: MarginContainer
var _trk_margin: MarginContainer
var _trk_mark: _TrkMark
var _trk_where: Label
var _trk_title := ""
var _trk_alpha := 0.0
var _trk_pulse := 0.0
var _trk_show_t := 0.0
var _rec_text: Label
var _rec_dot: Label
var _timecode: Label
var _battery: BatteryWidget
var _nv: Label
var _mic: Label
var _focus: Label
var _breath: Label
var _date: Label
var _saved_label: Label
var _saved_timer := 0.0
var _sub_note: Label
var _sub_timer := 0.0
var _floor: Label
var _archive: Label
var _room_box: VBoxContainer
var _room_label: Label
var _room_timer := 0.0
var _prompt_scrim: Panel
var _prompt_root: VBoxContainer
var _prompt_name: Label
var _prompt_key: Label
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
var _prompt_full := ""
var _room_wipe := 0.0
var _room_fading := false
var _room_fade := 0.0


func _ready() -> void:
	layer = 70
	_build()
	_apply_margins()
	if not Game.settings_changed.is_connected(_apply_margins):
		Game.settings_changed.connect(_apply_margins)
	get_viewport().size_changed.connect(_apply_margins)


func _ign(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE

## Sombra externa legível sobre qualquer fundo: contorno preto curto em volta da
## letra + cópia deslocada com contorno maior (halo duro). `forca` 0 = normal,
## 1 = modo `osd_legivel` (contorno +2 px, sombra +1 px). `sho` = contorno da
## sombra (padrão: contorno + 1 px, para o halo aparecer do lado da sombra).
static func _legible(l: Label, outline: int, offset: int, forca: int = 0, sho: int = -1) -> void:
	if l == null:
		return
	var o := outline + 2 * forca
	var d := offset + forca
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	l.add_theme_constant_override("shadow_offset_x", d)
	l.add_theme_constant_override("shadow_offset_y", d)
	l.add_theme_constant_override("shadow_outline_size", sho if sho >= 0 else o + 1)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1.0))
	l.add_theme_constant_override("outline_size", o)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(_root)
	add_child(_root)

	# vinheta radial discreta (a mesma linguagem do menu/pausa)
	var vig := HorrorUI.vignette(Vector2(0.60, 0.50))
	vig.modulate.a = 0.55
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)

	# ponto 4 px no centro (retícula); some quando o prompt está ativo? não: o
	# mockup mostra o ponto com o prompt visível.
	_reticle = _Reticle.new()
	_reticle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(_reticle)
	_root.add_child(_reticle)

	# ---- prompt sob o centro (top ~590/1080)
	# cápsula escura atrás do prompt (nome + linha da tecla). A sombra externa do
	# a10 sozinha lia bem sobre escuro, mas em 1080p, sobre a mesa do escritório, a
	# tinta contra o fundo media 3,3–4,0:1 (limite do alvo 4,5); com o scrim (α 0,78)
	# a tinta passa de 6:1 e o halo preto continua separando do papel claro.
	_prompt_scrim = Panel.new()
	_prompt_scrim.name = "PromptScrim"
	_prompt_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_scrim.visible = false
	var pscrim := StyleBoxFlat.new()
	pscrim.bg_color = Color(0.012, 0.012, 0.014, 0.78)
	pscrim.set_corner_radius_all(12)
	pscrim.anti_aliasing = true
	_prompt_scrim.add_theme_stylebox_override("panel", pscrim)
	_root.add_child(_prompt_scrim)
	_prompt_root = VBoxContainer.new()
	_prompt_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_prompt_root.add_theme_constant_override("separation", 0)
	_prompt_root.alignment = BoxContainer.ALIGNMENT_BEGIN
	_prompt_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_prompt_root)
	var ptop := Control.new()
	ptop.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ptop.size_flags_stretch_ratio = 0.535
	_ign(ptop)
	_prompt_root.add_child(ptop)
	_prompt_name = HorrorUI.italic("", 34, HorrorUI.INK)
	_prompt_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prompt_root.add_child(_prompt_name)
	var pgap := Control.new()
	pgap.custom_minimum_size.y = 6
	_ign(pgap)
	_prompt_root.add_child(pgap)
	var prow := HBoxContainer.new()
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	prow.add_theme_constant_override("separation", 8)
	prow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_root.add_child(prow)
	_prompt_key = HorrorUI.mono("E", 20, HorrorUI.INK)
	prow.add_child(_prompt_key)
	_prompt_text = HorrorUI.mono("", 20, Color(HorrorUI.INK, 0.9))
	prow.add_child(_prompt_text)
	var pbot := Control.new()
	pbot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pbot.size_flags_stretch_ratio = 0.465
	_ign(pbot)
	_prompt_root.add_child(pbot)
	_prompt_root.visible = false

	# ---- cantos: REC/timecode (topo dir.) e anotação/bateria (rodapé)
	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(_margin)
	_root.add_child(_margin)
	_apply_margins()
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(col)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	var tsp := Control.new()
	tsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ign(tsp)
	top.add_child(tsp)
	var tr := VBoxContainer.new()
	tr.add_theme_constant_override("separation", 2)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(tr)
	_rec_text = HorrorUI.rec("● REC")
	_rec_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr.add_child(_rec_text)
	_rec_dot = _rec_text
	_timecode = HorrorUI.timecode("0:00:00")
	_timecode.add_theme_color_override("font_color", Color(HorrorUI.INK, 0.78))
	_timecode.add_theme_font_size_override("font_size", 18)
	_timecode.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr.add_child(_timecode)
	# estados discretos (MIC/FOCO/PRENDE) em mono 15 — só quando ligados; o "● NV"
	# mora no widget da bateria, acima do ícone (ver _battery/set_night_vision).
	_mic = HorrorUI.mono("MIC OFF", 15, HorrorUI.AMBIENT)
	_mic.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mic.visible = false
	tr.add_child(_mic)
	_focus = HorrorUI.mono("FOCO", 15, HorrorUI.INK)
	_focus.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_focus.visible = false
	tr.add_child(_focus)
	_breath = HorrorUI.mono("PRENDE", 15, HorrorUI.BLOOD)
	_breath.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_breath.visible = false
	tr.add_child(_breath)

	var mid := Control.new()
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ign(mid)
	col.add_child(mid)

	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bottom)
	var bl := VBoxContainer.new()
	bl.add_theme_constant_override("separation", 4)
	bl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(bl)
	_sub_note = HorrorUI.mono("anotado", 15, HorrorUI.AMBIENT)
	_sub_note.visible = false
	bl.add_child(_sub_note)
	_subtitle = HorrorUI.italic("", 34, HorrorUI.INK)
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle.custom_minimum_size = Vector2(900, 0)
	_subtitle.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_subtitle.visible = false
	bl.add_child(_subtitle)
	_saved_label = HorrorUI.mono("● salvo", 15, HorrorUI.INK)
	_saved_label.visible = false
	bl.add_child(_saved_label)
	_date = HorrorUI.mono("17/12/5912  03:13", 15, HorrorUI.AMBIENT)
	_date.visible = false
	bl.add_child(_date)
	_archive = HorrorUI.mono("", 15, HorrorUI.AMBIENT)
	_archive.visible = false
	bl.add_child(_archive)
	_floor = HorrorUI.mono("", 15, HorrorUI.AMBIENT)
	_floor.visible = false
	bl.add_child(_floor)

	# bateria: ícone de verdade (5 células) + legenda, no rodapé direito
	_battery = BatteryWidget.new()
	bottom.add_child(_battery)
	_nv = _battery.nv_label

	# título de lugar (transitório, canto superior esquerdo) e overlays
	_room_box = VBoxContainer.new()
	_room_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_room_box.offset_left = 96
	_room_box.offset_top = 62
	_room_box.offset_right = -96
	_room_box.offset_bottom = -92
	_room_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_room_box.visible = false
	_root.add_child(_room_box)
	_room_label = HorrorUI.title("", 40)
	_room_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_room_box.add_child(_room_label)

	_threat_rect = ColorRect.new()
	_threat_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_threat_rect.color = Color(HorrorUI.BLOOD, 0.0)
	_threat_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_threat_rect)
	# _threat_rect fica por baixo dos textos? é só um tint full-screen aditivo
	_root.move_child(_threat_rect, 0)

	_death = ColorRect.new()
	_death.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_death.color = Color(0, 0, 0, 0)
	_death.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_death)
	_death_label = HorrorUI.title("", 54, HorrorUI.BLOOD)
	_death_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_death_label.visible = false
	_root.add_child(_death_label)
	_death_sub = HorrorUI.italic("", 30, HorrorUI.INK)
	_death_sub.visible = false
	_death_sub.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_root.add_child(_death_sub)
	_threat_rect.visible = false
	_build_tracker()
	# ajustes finos de posição dos overlays de morte após entrar na árvore
	call_deferred("_place_overlay_labels")


func _place_overlay_labels() -> void:
	if _death_label != null:
		_death_label.position = Vector2(96, 420)
	if _death_sub != null:
		_death_sub.position = Vector2(96, 510)


func _apply_margins() -> void:
	if _margin == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	var mx := int(96.0 * s)
	_margin.add_theme_constant_override("margin_left", mx)
	_margin.add_theme_constant_override("margin_right", mx)
	_margin.add_theme_constant_override("margin_top", int(62.0 * s))
	_margin.add_theme_constant_override("margin_bottom", int(92.0 * s))
	if _prompt_key != null:
		_prompt_key.add_theme_font_size_override("font_size", int(round(20.0 * s)))
		_prompt_text.add_theme_font_size_override("font_size", int(round(20.0 * s)))
		# tecla de interagir lida do InputMap: remapear em Opções atualiza o prompt
		_prompt_key.text = Game.key_label("interact", "E")
	if _battery != null:
		_battery.set_ui_scale(s)
	if _trk_margin != null:
		_trk_margin.add_theme_constant_override("margin_left", mx)
		_trk_margin.add_theme_constant_override("margin_right", mx)
		_trk_margin.add_theme_constant_override("margin_top", int(62.0 * s))
		_objective.add_theme_font_size_override("font_size", int(round(19.0 * s)))
		_trk_where.add_theme_font_size_override("font_size", int(round(16.0 * s)))
		_trk_mark.custom_minimum_size = Vector2(20.0 * s, 24.0 * s)
		_trk_mark.queue_redraw()
	# Opções > acessibilidade > "tamanho da legenda" (100% = 34 px original)
	if _subtitle != null:
		_subtitle.add_theme_font_size_override("font_size", int(round(34.0 * clampf(float(Game.get_setting("subtitle_size", 1.0)), 0.8, 1.6))))
	_apply_legibility()


## Reaplica sombra/contorno dos textos sobre a cena. `_apply_margins()` é chamado
## no `_build()` (fim do `_build_tracker`), no `settings_changed` e no resize.
func _apply_legibility() -> void:
	var f := 1 if bool(Game.get_setting("osd_legivel", false)) else 0
	_legible(_prompt_name, 2, 2, f)
	_legible(_prompt_key, 2, 2, f)
	_legible(_prompt_text, 2, 2, f)
	_legible(_subtitle, 2, 2, f)
	_legible(_sub_note, 2, 2, f)
	_legible(_saved_label, 2, 2, f)
	_legible(_room_label, 3, 2, f)
	_legible(_objective, 2, 2, f)
	_legible(_trk_where, 2, 2, f)
	_legible(_rec_text, 4, 2, 0, 4)
	_legible(_timecode, 4, 2, 0, 4)



func set_time(t: String) -> void:
	if _timecode != null:
		var s := str(t)
		_timecode.text = ("0:" + s) if s.length() <= 5 else s


func set_tape(t: String) -> void:
	# v5 não mostra fita no OSD; guarda para compatibilidade dos setters.
	if _archive != null:
		_archive.set_meta("tape", str(t))


func set_date(t: String) -> void:
	if _date != null:
		_date.text = str(t)


func flash_saved(text: String = "● SALVO  ·  OBJETIVO CONCLUÍDO") -> void:
	if _saved_label == null:
		return
	_saved_label.text = str(text)
	_saved_label.visible = true
	_saved_timer = 3.0


func set_floor(n: int) -> void:
	if _floor != null:
		_floor.set_meta("floor", n)


func set_archive(t: String) -> void:
	if _archive != null:
		_archive.text = str(t)


func set_battery(ratio: float) -> void:
	if _battery != null:
		_battery.set_ratio(ratio)


static func _split_prompt(text: String) -> Array:
	var t := text.strip_edges()
	if t.contains(" — "):
		var parts := t.split(" — ", true, 1)
		return [parts[0].to_lower(), parts[1].to_lower()]
	if t.contains(" - "):
		var p2 := t.split(" - ", true, 1)
		return [p2[0].to_lower(), p2[1].to_lower()]
	return [t.to_lower(), "examinar"]


## Ajusta a cápsula escura ao retângulo do nome + linha da tecla (chamada no
## set_prompt e a cada quadro enquanto o prompt está visível, pois o layout do
## VBox assenta depois do texto).
func _fit_prompt_scrim() -> void:
	if _prompt_scrim == null or _prompt_root == null:
		return
	var show_it := _prompt_root.visible
	if _prompt_scrim.visible != show_it:
		_prompt_scrim.visible = show_it
	if not show_it:
		return
	if _prompt_name == null or _prompt_key == null or _prompt_text == null:
		return
	var r := _prompt_name.get_global_rect()
	r = r.merge(_prompt_key.get_global_rect()).merge(_prompt_text.get_global_rect())
	if r.size.x <= 0.0:
		return
	var base := _root.get_global_rect().position
	_prompt_scrim.position = r.position - base - Vector2(30.0, 8.0)
	_prompt_scrim.size = Vector2(r.size.x + 60.0, r.size.y + 16.0)


func set_prompt(text: String) -> void:
	if _prompt_root == null:
		return
	var act := not text.is_empty()
	_prompt_full = text
	if _reticle != null:
		_reticle.active = act
		_reticle.queue_redraw()
	if not act:
		_prompt_root.visible = false
		if _prompt_scrim != null:
			_prompt_scrim.visible = false
		return
	var nm := _split_prompt(text)
	_prompt_name.text = str(nm[0])
	_prompt_key.text = Game.key_label("interact", "E")
	_prompt_text.text = str(nm[1])
	_prompt_root.visible = true
	_fit_prompt_scrim()


func set_night_vision(on: bool) -> void:
	if _nv != null:
		_nv.visible = on


func set_mic(on: bool) -> void:
	if _mic != null:
		_mic.text = "MIC ON" if on else "MIC OFF"
		_mic.visible = on


func set_focus(on: bool) -> void:
	if _focus != null:
		_focus.visible = on


func set_breath(on: bool) -> void:
	if _breath != null:
		_breath.visible = on


func set_room(room_name: String) -> void:
	if _room_box == null:
		return
	var t := str(room_name)
	if t.is_empty():
		_room_box.visible = false
		return
	_room_label.text = t
	_room_label.visible_characters = 0
	_room_wipe = 0.0
	_room_fading = false
	_room_fade = 1.0
	_room_timer = 2.5
	_room_box.visible = true


func set_threat(v: float) -> void:
	_threat = clampf(v, 0.0, 1.0)
	if _threat_rect != null:
		_threat_rect.visible = _threat > 0.02
		var p := 0.55 + 0.25 * sin(_blink_t * TAU * 0.9)
		_threat_rect.color = Color(HorrorUI.BLOOD, 0.10 * _threat * p)


func subtitle(text: String, seconds: float = 4.0) -> void:
	if not bool(Game.get_setting("subtitles", true)) and not bool(Game.get_setting("legendas", true)):
		return
	var t := str(text)
	if t.is_empty():
		_subtitle.text = ""
		_subtitle.visible = false
		_sub_note.visible = false
		return
	_sub_note.text = "anotado"
	_sub_note.visible = true
	_subtitle.text = t
	_subtitle.visible = true
	_sub_timer = maxf(seconds, 0.1)


## Rastreador do objetivo (F3). `text` pode vir com o prefixo antigo "OBJETIVO · ".
func set_objective(text: String, show := false) -> void:
	if _objective == null:
		return
	var t := str(text).strip_edges()
	if t.begins_with("OBJETIVO · "):
		t = t.substr(11)
	var before := _trk_title
	_trk_title = t
	_objective.text = t
	var where := ""
	if t != "":
		var info: Dictionary = Missions.hud()
		if not info.is_empty() and str(info.get("title", "")) == t:
			if int(info.get("floor", -99)) != Game.current_floor() and str(info.get("where", "")) != "":
				where = str(info["where"])
			var extra := int(info.get("extra", 0))
			if extra > 0:
				where = (where + "   " if where != "" else "") + "+%d em aberto" % extra
	_trk_where.text = where
	_trk_where.visible = where != ""
	if t == "":
		return
	if before != "" and before != t:
		# o objetivo mudou de verdade: pulso + folha virando (regra C1: "anotado")
		_trk_pulse = 1.0
		_trk_show_t = 9.0
		Audio.play_sfx("page_turn", -24.0)
	elif show:
		_trk_show_t = maxf(_trk_show_t, 6.0)


## Modo da opção: 0 sempre · 1 ao mudar · 2 nunca.
func _trk_mode() -> int:
	return clampi(int(round(float(Game.get_setting("objetivo_hud", 0.0)))), 0, 2)


## Visível agora? (QA) — alfa do rastreador acima de 0,5.
func tracker_visible() -> bool:
	return _trk_margin != null and _trk_margin.visible and _trk_alpha > 0.5


func tracker_where() -> String:
	return _trk_where.text if _trk_where != null else ""


func _build_tracker() -> void:
	_trk_margin = MarginContainer.new()
	_trk_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(_trk_margin)
	_root.add_child(_trk_margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_ign(box)
	_trk_margin.add_child(box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_ign(row)
	box.add_child(row)
	_trk_mark = _TrkMark.new()
	row.add_child(_trk_mark)
	_objective = HorrorUI.mono("", 19, HorrorUI.INK)
	row.add_child(_objective)
	var line2 := HBoxContainer.new()
	_ign(line2)
	box.add_child(line2)
	var indent := Control.new()
	indent.custom_minimum_size.x = 28
	_ign(indent)
	line2.add_child(indent)
	_trk_where = HorrorUI.mono("", 16, Color(HorrorUI.INK, 0.78))
	_trk_where.visible = false
	line2.add_child(_trk_where)
	_trk_margin.modulate.a = 0.0
	_apply_margins()


func death_flash() -> void:
	if _death == null:
		return
	_death.color = Color(0, 0, 0, 1)
	_death_label.visible = true
	_death_sub.visible = false


## a22 — tira o preto da morte do HUD. `death_flash()` pinta um ColorRect preto
## em tela cheia (filho do HUD); sem isto ele continuava por cima da cena
## depois de renascer, e a cena só aparecia ao pausar (que esconde o HUD).
func clear_death_flash() -> void:
	if _death != null:
		_death.color = Color(0, 0, 0, 0)
	if _death_label != null:
		_death_label.visible = false
	if _death_sub != null:
		_death_sub.visible = false


func toast(text: String) -> void:
	# mensagens curtas do Main: reaproveita a anotação do rodapé esquerdo
	if _saved_label == null:
		return
	_saved_label.text = str(text)
	_saved_label.visible = true
	_saved_timer = 2.4


func _process(delta: float) -> void:
	_fit_prompt_scrim()
	_blink_t += delta
	if _rec_text != null:
		_rec_text.modulate.a = 1.0 if fmod(_blink_t, 1.0) < 0.5 else 0.35
	if _saved_timer > 0.0:
		_saved_timer -= delta
		if _saved_timer <= 0.0 and _saved_label != null:
			_saved_label.visible = false
	if _sub_timer > 0.0:
		_sub_timer -= delta
		if _sub_timer <= 0.0:
			if _subtitle != null:
				_subtitle.visible = false
			if _sub_note != null:
				_sub_note.visible = false
	if _room_box != null and _room_box.visible:
		if _room_wipe < 1.0:
			_room_wipe = minf(1.0, _room_wipe + delta / 0.45)
			_room_label.visible_characters = int(ceil(float(_room_label.text.length()) * _room_wipe))
		_room_timer -= delta
		if _room_timer <= 0.0:
			_room_fade -= delta / 0.4
			_room_box.modulate.a = clampf(_room_fade, 0.0, 1.0)
			if _room_fade <= 0.0:
				_room_box.visible = false
	if _trk_margin != null:
		if _trk_show_t > 0.0:
			_trk_show_t -= delta
		var mode := _trk_mode()
		var want := 0.0
		if _trk_title != "" and mode != 2 and not (_room_box != null and _room_box.visible):
			if mode == 0 or _trk_show_t > 0.0:
				want = 1.0
		_trk_alpha = move_toward(_trk_alpha, want, delta * 3.0)
		_trk_pulse = maxf(0.0, _trk_pulse - delta / 1.3)
		var glow := 1.0 + 0.55 * _trk_pulse
		_trk_margin.modulate = Color(glow, glow, glow * 0.92, _trk_alpha * 0.94)
		_trk_margin.visible = _trk_alpha > 0.01
	if _threat_rect != null and _threat > 0.02:
		var p := 0.55 + 0.25 * sin(_blink_t * TAU * 0.9)
		_threat_rect.color = Color(HorrorUI.BLOOD, 0.10 * _threat * p)


class _TrkMark extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(20, 24)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var h := minf(size.y, size.x * 1.2) * 0.26
		var w := h * 0.95
		var col := Color(HorrorUI.INK, 0.95)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-w * 0.55, -h), c + Vector2(w * 0.9, 0.0), c + Vector2(-w * 0.55, h)]), Color(0, 0, 0, 0.55))
		draw_colored_polygon(PackedVector2Array([c + Vector2(-w * 0.55 - 0.5, -h - 0.5), c + Vector2(w * 0.9 - 0.5, -0.5), c + Vector2(-w * 0.55 - 0.5, h - 0.5)]), col)


class _Reticle extends Control:
	var active := false

	func _draw() -> void:
		var c := size * 0.5
		var r := 2.0
		var a := 0.82 if active else 0.70
		draw_circle(c, r, Color(HorrorUI.INK, a))
		draw_circle(c, 1.0, Color(0, 0, 0, 0.35))
