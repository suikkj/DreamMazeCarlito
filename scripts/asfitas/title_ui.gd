class_name AsFitasTitle
extends CanvasLayer
## Tela 01 — menu principal found-footage v3 (doc DIRECAO-ARTE-UI-FOUND-FOOTAGE §4.1).
##
## VCR OSD sobre o fotograma congelado do corredor (MenuBackdrop atrás):
## `❚❚ PAUSE` piscando devagar, etiqueta de fita física ("DREAMMAZE — FITA 01"),
## lista `1 NOVO JOGO … 5 SAIR` em VCR OSD Mono com seleção = bloco invertido,
## data âmbar com `:` piscando 1 Hz, dicas no rodapé, `SP · contador`.
## Abertura: 0,6 s de tela azul `PLAY ▶` + static burst (2–6 quadros); com
## fotossensibilidade, só o corte. A camada VHS v3 cobre a tela toda (layer 85).
## API preservada: `open(has_save)`, sinais `new_game_requested`/`continue_requested`.

signal new_game_requested
signal continue_requested

const SAVE_PATH := "user://dreammaze_save.json"
const INTRO_TIME := 0.6

var _root: Control
var _margin: MarginContainer
var _modal_margin: MarginContainer
var _menu: VBoxContainer
var _buttons: Array[Button] = []
var _continue_button: Button
var _continue_meta: Label
var _pause_lbl: Label
var _date_lbl: Label
var _intro_wrap: Control
var _intro_bg: ColorRect
var _intro_lbl: Label
var _intro_t := 0.0
var _vhs: AsFitasVHSOverlay

var _modal: Control
var _modal_title: Label
var _modal_body: Label
var _modal_primary: Button
var _modal_secondary: Button
var _modal_action := Callable()
var _modal_origin: Button
var _has_save := false


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_on_viewport_resized)
	if not Game.settings_changed.is_connected(_apply_safe_area):
		Game.settings_changed.connect(_apply_safe_area)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	# O corredor 3D congelado continua visível atrás; só um véu escuro leve.
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(FoundFootageUI.TAPE_BLACK, 0.26)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_margin)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(col)

	# ---- topo: ❚❚ PAUSE (pisca devagar) … data âmbar (":" pisca 1 Hz)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 24)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	_pause_lbl = FoundFootageUI.osd_label("❚❚ PAUSE", 28, FoundFootageUI.OSD_WHITE)
	top.add_child(_pause_lbl)
	var top_space := Control.new()
	top_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(top_space)
	_date_lbl = FoundFootageUI.osd_label("17. DEZ. 5912  03:13", 28, FoundFootageUI.DATE_AMBER)
	top.add_child(_date_lbl)

	var up_gap := Control.new()
	up_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	up_gap.custom_minimum_size.y = 48
	up_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(up_gap)

	# ---- bloco esquerdo: etiqueta de fita + linha OSD + lista VCR
	var block := VBoxContainer.new()
	block.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	block.add_theme_constant_override("separation", 0)
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(block)

	var tag := FoundFootageUI.tape_label("DREAMMAZE — FITA 01", 56, -1.8)
	tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	block.add_child(tag)

	var tag_gap := Control.new()
	tag_gap.custom_minimum_size.y = 12
	tag_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(tag_gap)

	var sub := Label.new()
	sub.text = "FITA 01 — CARLITO PASCOAL   SP   0:00:00"
	FoundFootageUI.subtitle_style(sub, 22)
	sub.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	block.add_child(sub)

	var menu_gap := Control.new()
	menu_gap.custom_minimum_size.y = 26
	menu_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(menu_gap)

	_menu = VBoxContainer.new()
	_menu.custom_minimum_size.x = 780
	_menu.add_theme_constant_override("separation", 4)
	_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(_menu)

	var new_game := _add_action("1  NOVO JOGO", _show_warning)
	new_game.name = "NewGameAction"
	_continue_button = _add_action("2  CONTINUAR", _on_continue)
	_continue_button.name = "ContinueAction"
	_continue_meta = FoundFootageUI.osd_label("", 20, FoundFootageUI.LCD_OSD)
	_continue_meta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_continue_button.get_parent().add_child(_continue_meta)
	_add_action("3  OPÇÕES", _show_options).name = "OptionsAction"
	_add_action("4  CRÉDITOS", _show_credits).name = "CreditsAction"
	_add_action("5  SAIR", _confirm_quit).name = "QuitAction"

	var down_gap := Control.new()
	down_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	down_gap.custom_minimum_size.y = 36
	down_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(down_gap)

	# ---- rodapé: dicas OSD … SP · contador
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 18)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	foot.add_child(FoundFootageUI.osd_label("▲▼ SELECIONAR   ENTER CONFIRMAR   ESC VOLTAR", 20, FoundFootageUI.OSD_WHITE))
	var foot_space := Control.new()
	foot_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(foot_space)
	foot.add_child(FoundFootageUI.osd_label("SP  ·  0:00:00", 20, FoundFootageUI.LCD_OSD))

	_build_intro()
	_build_modal()

	# A camada VHS v3 cobre a tela toda do menu (layer 85 > 80).
	_vhs = AsFitasVHSOverlay.new()
	_vhs.layer_override = 85
	add_child(_vhs)

	_apply_focus_modes()
	_rewire_focus()
	_apply_safe_area()


func _build_intro() -> void:
	_intro_wrap = Control.new()
	_intro_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_wrap.mouse_filter = Control.MOUSE_FILTER_STOP
	_intro_wrap.visible = false
	_root.add_child(_intro_wrap)
	_intro_bg = ColorRect.new()
	_intro_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_bg.color = FoundFootageUI.VCR_BLUE
	_intro_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_wrap.add_child(_intro_bg)
	_intro_lbl = FoundFootageUI.osd_label("PLAY ▶", 104, FoundFootageUI.OSD_WHITE)
	_intro_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intro_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_intro_wrap.add_child(_intro_lbl)


func _action_button(text: String, font_size: int, expand: bool) -> Button:
	var b := Button.new()
	b.text = text
	FoundFootageUI.apply_vcr_row(b)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", font_size)
	b.custom_minimum_size = Vector2(640, 60)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL if expand else Control.SIZE_SHRINK_BEGIN
	return b


func _add_action(text: String, action: Callable) -> Button:
	var b := _action_button(text, 44, false)
	b.pressed.connect(action)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	row.custom_minimum_size = Vector2(780, 60)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu.add_child(row)
	row.add_child(b)
	_buttons.append(b)
	return b


func _build_modal() -> void:
	_modal = Control.new()
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal.visible = false
	_root.add_child(_modal)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(FoundFootageUI.TAPE_BLACK, 0.97)  # quase opaco: nada do menu vaza atrás do modal
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal.add_child(dim)

	_modal_margin = MarginContainer.new()
	_modal_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal.add_child(_modal_margin)

	var mcol := VBoxContainer.new()
	mcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mcol.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mcol.add_theme_constant_override("separation", 0)
	_modal_margin.add_child(mcol)

	var mtop := Control.new()
	mtop.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mtop.custom_minimum_size.y = 24
	mtop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mcol.add_child(mtop)

	var mblock := VBoxContainer.new()
	mblock.custom_minimum_size.x = 980
	mblock.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	mblock.add_theme_constant_override("separation", 0)
	mcol.add_child(mblock)

	_modal_title = FoundFootageUI.osd_label("", 46, FoundFootageUI.OSD_WHITE)
	_modal_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_title.custom_minimum_size = Vector2(980, 0)
	mblock.add_child(_modal_title)

	var g1 := Control.new()
	g1.custom_minimum_size.y = 18
	g1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(g1)

	_modal_body = Label.new()
	_modal_body.custom_minimum_size = Vector2(980, 0)
	_modal_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_body.add_theme_font_override("font", FoundFootageUI.font_mono())
	_modal_body.add_theme_font_size_override("font_size", 26)
	_modal_body.add_theme_color_override("font_color", Color(0.86, 0.88, 0.84))
	_modal_body.add_theme_constant_override("line_spacing", 6)
	_modal_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(_modal_body)

	var g2 := Control.new()
	g2.custom_minimum_size.y = 22
	g2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(g2)

	_modal_primary = _action_button("INICIAR GRAVAÇÃO", 38, true)
	_modal_primary.custom_minimum_size = Vector2(760, 58)
	_modal_primary.pressed.connect(_on_modal_primary)
	mblock.add_child(_modal_primary)

	var g3 := Control.new()
	g3.custom_minimum_size.y = 6
	g3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(g3)

	_modal_secondary = _action_button("VOLTAR", 38, true)
	_modal_secondary.custom_minimum_size = Vector2(760, 58)
	_modal_secondary.pressed.connect(_close_modal)
	mblock.add_child(_modal_secondary)

	var g4 := Control.new()
	g4.custom_minimum_size.y = 24
	g4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(g4)
	mblock.add_child(FoundFootageUI.osd_label("ENTER CONFIRMAR   ESC VOLTAR", 20, FoundFootageUI.LCD_OSD))

	var mbot := Control.new()
	mbot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mbot.custom_minimum_size.y = 24
	mbot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mcol.add_child(mbot)

	_modal_primary.focus_neighbor_top = _modal_primary.get_path_to(_modal_secondary)
	_modal_primary.focus_neighbor_bottom = _modal_primary.get_path_to(_modal_secondary)
	_modal_primary.focus_next = _modal_primary.focus_neighbor_bottom
	_modal_primary.focus_previous = _modal_primary.focus_neighbor_top
	_modal_secondary.focus_neighbor_top = _modal_secondary.get_path_to(_modal_primary)
	_modal_secondary.focus_neighbor_bottom = _modal_secondary.get_path_to(_modal_primary)
	_modal_secondary.focus_next = _modal_secondary.focus_neighbor_bottom
	_modal_secondary.focus_previous = _modal_secondary.focus_neighbor_top


func open(has_save: bool) -> void:
	_has_save = has_save
	visible = true
	_modal_origin = null
	_close_modal()
	_refresh_save()
	_intro_t = INTRO_TIME
	_intro_bg.color = FoundFootageUI.VCR_BLUE
	_intro_wrap.visible = true
	_focus_first()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _focus_first() -> void:
	for i in range(_buttons.size()):
		var b: Button = _buttons[i]
		if is_instance_valid(b) and b.focus_mode != Control.FOCUS_NONE and not b.disabled:
			b.grab_focus()
			return


func _refresh_save() -> void:
	var has := FileAccess.file_exists(SAVE_PATH)
	_has_save = has
	_continue_button.disabled = not has
	if not has:
		_continue_meta.text = "SEM GRAVAÇÃO"
		_apply_focus_modes()
		call_deferred("_rewire_focus")
		return
	_continue_meta.text = ""
	var summary := "FITA 01"
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f != null:
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(parsed) == TYPE_DICTIONARY:
			var d: Dictionary = parsed
			var flags: Dictionary = d.get("flags", {})
			var loc := str(flags.get("location", ""))
			var total := int(float(d.get("playtime", 0.0)))
			var mm := int(float(total) / 60.0)
			var ss := total % 60
			summary = "FITA 01 · %s · %02d:%02d" % [loc.to_upper() if loc != "" else "ARQUIVO", mm, ss]
	_continue_meta.text = summary
	_apply_focus_modes()
	call_deferred("_rewire_focus")


func _show_warning() -> void:
	_open_modal(
		"SOBRESCREVER GRAVAÇÃO?" if _has_save else "ANTES DE GRAVAR",
		"Distorção de imagem, som alto e perseguição.\nNão há combate. Correr faz barulho.\nA bateria da câmera é finita." if not _has_save else "Já existe uma gravação. Começar uma nova apaga o checkpoint atual.",
		"SOBRESCREVER" if _has_save else "INICIAR GRAVAÇÃO",
		func() -> void:
			_close_modal()
			visible = false
			new_game_requested.emit())


func _on_continue() -> void:
	if not _has_save:
		return
	_close_modal()
	visible = false
	continue_requested.emit()


func _show_options() -> void:
	_open_modal(
		"OPÇÕES",
		"VÍDEO · ÁUDIO · CONTROLES · ACESSIBILIDADE\n\nOs controles de acessibilidade e áudio ficam no desktop do KALI-OS durante a fita.",
		"VOLTAR",
		func() -> void: _close_modal())


func _show_credits() -> void:
	_open_modal(
		"CRÉDITOS",
		"DreamMaze\nCapítulo 1 — Fita 01: Carlito Pascoal\n\nAssets CC0/CC BY listados em CREDITS.md.\nFontes: VCR OSD Mono (Riciery Leal), Cinzel, IBM Plex Mono, Cormorant Garamond, Special Elite e Oswald.\n\nObrigado por jogar.",
		"VOLTAR",
		func() -> void: _close_modal())


func _confirm_quit() -> void:
	_open_modal(
		"ENCERRAR A GRAVAÇÃO?",
		"A gravação será encerrada e o jogo fechará.",
		"SAIR",
		func() -> void: get_tree().quit())


func _open_modal(title_text: String, body_text: String, primary_text: String, action: Callable) -> void:
	var fo: Control = get_viewport().gui_get_focus_owner()
	_modal_origin = fo as Button
	_modal_title.text = title_text.to_upper()
	_modal_body.text = body_text
	_modal_primary.text = primary_text.to_upper()
	_modal_action = action
	for i in range(_buttons.size()):
		_buttons[i].focus_mode = Control.FOCUS_NONE
	_modal.visible = true
	# Foco inicial em VOLTAR (ação segura): Enter nunca confirma SOBRESCREVER/SAIR por engano.
	_modal_secondary.grab_focus()


func _on_modal_primary() -> void:
	if _modal_action.is_valid():
		_modal_action.call()


func _close_modal() -> void:
	if _modal != null:
		_modal.visible = false
	_apply_focus_modes()
	if not visible:
		_modal_origin = null
		return
	_rewire_focus()
	var origin: Button = _modal_origin
	_modal_origin = null
	if origin != null and is_instance_valid(origin) and origin.focus_mode != Control.FOCUS_NONE and not origin.disabled:
		origin.grab_focus()


func _apply_focus_modes() -> void:
	for i in range(_buttons.size()):
		var b: Button = _buttons[i]
		if b == null:
			continue
		if _modal != null and _modal.visible:
			b.focus_mode = Control.FOCUS_NONE
		elif b == _continue_button and not _has_save:
			b.focus_mode = Control.FOCUS_NONE
		else:
			b.focus_mode = Control.FOCUS_ALL


func _apply_safe_area() -> void:
	# Doc v3 §4: margem 96×54 (horizontal/vertical) em 1280×720; proporcional acima.
	var sz := get_viewport().get_visible_rect().size
	var os := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	var mx := int(clampf(sz.x * 0.075, 56.0, 96.0) * os)
	var my := int(clampf(sz.y * 0.075, 40.0, 54.0) * os)
	if _margin != null:
		_margin.add_theme_constant_override("margin_left", mx)
		_margin.add_theme_constant_override("margin_right", mx)
		_margin.add_theme_constant_override("margin_top", my)
		_margin.add_theme_constant_override("margin_bottom", my)
	if _modal_margin != null:
		_modal_margin.add_theme_constant_override("margin_left", mx)
		_modal_margin.add_theme_constant_override("margin_right", mx)
		_modal_margin.add_theme_constant_override("margin_top", my)
		_modal_margin.add_theme_constant_override("margin_bottom", my)


func _rewire_focus() -> void:
	var focusable: Array[Button] = []
	for i in range(_buttons.size()):
		var b: Button = _buttons[i]
		if is_instance_valid(b) and not b.disabled and b.focus_mode != Control.FOCUS_NONE:
			focusable.append(b)
	var n: int = focusable.size()
	if n == 0:
		return
	for i in range(n):
		var b: Button = focusable[i]
		var prev: Button = focusable[(i - 1 + n) % n]
		var next: Button = focusable[(i + 1) % n]
		b.focus_neighbor_top = b.get_path_to(prev)
		b.focus_neighbor_bottom = b.get_path_to(next)
		b.focus_next = b.focus_neighbor_bottom
		b.focus_previous = b.focus_neighbor_top


func _on_viewport_resized() -> void:
	_apply_safe_area()


func _process(delta: float) -> void:
	if not visible:
		return
	var now := Time.get_ticks_msec() / 1000.0
	# `❚❚ PAUSE` pisca devagar; `:` da data pisca 1 Hz.
	if _pause_lbl != null:
		_pause_lbl.modulate.a = 1.0 if fmod(now * 0.7, 1.0) < 0.58 else 0.12
	if _date_lbl != null:
		_date_lbl.text = "17. DEZ. 5912  03%s13" % (":" if fmod(now, 1.0) < 0.5 else " ")
	if _intro_t > 0.0:
		_intro_t -= delta
		var el := INTRO_TIME - _intro_t
		var fr := int(el * 30.0)
		var photo := bool(Game.get_setting("fotossensibilidade", false))
		if not photo and fr <= 5 and fr >= 1:
			# static burst de 2–6 quadros: branco/ruído nos quadros 1, 3, 4
			if fr == 1 or fr == 3 or fr == 4:
				_intro_bg.color = Color(0.80, 0.82, 0.78)
			elif fr == 2:
				_intro_bg.color = FoundFootageUI.VCR_BLUE.darkened(0.25)
			else:
				_intro_bg.color = FoundFootageUI.VCR_BLUE
		elif photo:
			_intro_bg.color = FoundFootageUI.VCR_BLUE
		if _intro_t <= 0.0:
			_intro_t = 0.0
			_intro_wrap.visible = false
			if _vhs != null:
				_vhs.pulse("tracking")


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = (event as InputEventKey).keycode
		if k == KEY_ESCAPE:
			if _intro_t > 0.0:
				# pula a abertura
				_intro_t = 0.0
				_intro_wrap.visible = false
			elif _modal.visible:
				_close_modal()
			else:
				_confirm_quit()
			get_viewport().set_input_as_handled()
