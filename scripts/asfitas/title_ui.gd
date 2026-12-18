class_name AsFitasTitle
extends CanvasLayer
## Title v3 — menu principal no idioma de fita/VCR: lista de ações em linhas
## sobre o corredor 3D (MenuBackdrop), scrim em gradiente à esquerda,
## grão/scanlines/vinheta procedurais e foco em ciano-gelo (caret + barra).
## Mantém os mesmos textos, sinais e a API pública (open/sinais).

signal new_game_requested
signal continue_requested

const SAVE_PATH := "user://dreammaze_save.json"
const ICE := Color(0.62, 0.86, 0.90)
const OFF_WHITE := Color(0.88, 0.86, 0.80)
const SOFT_TEXT := Color(0.82, 0.84, 0.80)
const MUTED_TEXT := Color(0.66, 0.71, 0.70)
const DIM_TEXT := Color(0.50, 0.55, 0.54)

var _root: Control
var _margin: MarginContainer
var _modal_margin: MarginContainer
var _menu: VBoxContainer
var _buttons: Array[Button] = []
var _continue_button: Button
var _continue_meta: Label
var _modal: Control
var _modal_title: Label
var _modal_body: Label
var _modal_primary: Button
var _modal_secondary: Button
var _modal_action := Callable()
var _modal_origin: Button
var _has_save := false
var _fx: TapeFx
var _font_display: Font
var _font_serif: Font
var _font_mono: Font


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font_display = UiFonts.display()
	_font_serif = UiFonts.serif()
	_font_mono = UiFonts.mono()
	_build()
	visible = false
	get_viewport().size_changed.connect(_on_viewport_resized)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	# O corredor 3D continua visível: só escurecemos de leve e ancoramos a
	# leitura com um gradiente escuro à esquerda (nada de painel central).
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.006, 0.009, 0.008, 0.34)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var wash := TextureRect.new()
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash.stretch_mode = TextureRect.STRETCH_SCALE
	wash.texture = _wash_texture(
		PackedColorArray([
			Color(0.006, 0.009, 0.008, 0.93),
			Color(0.006, 0.009, 0.008, 0.74),
			Color(0.006, 0.009, 0.008, 0.0),
		]),
		PackedFloat32Array([0.0, 0.34, 0.78]))
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(wash)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_margin)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	_margin.add_child(col)

	# Faixa de arquivo: metadados em mono.
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 18)
	col.add_child(top)
	top.add_child(_label("T.U.R.  //  ARQUIVO 01", MUTED_TEXT, 20))
	var top_space := Control.new()
	top_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(top_space)
	top.add_child(_label("03:13", SOFT_TEXT, 20))
	top.add_child(_label("▮  13%", ArchiveTokens.AMBER, 20))

	var top_gap := Control.new()
	top_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	top_gap.custom_minimum_size.y = 36
	top_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top_gap)

	var block := VBoxContainer.new()
	block.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	block.add_theme_constant_override("separation", 0)
	col.add_child(block)

	# Rótulo de fita (mono, âmbar) + marca em display serif.
	block.add_child(_label("──  CAPÍTULO 1  ·  FITA 01  ─────────────────", Color(0.82, 0.70, 0.36), 21))

	var title := Label.new()
	title.text = "DreamMaze"
	title.add_theme_font_override("font", _font_display)
	title.add_theme_font_size_override("font_size", 128)
	title.add_theme_color_override("font_color", OFF_WHITE)
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(title)

	var rule_row := HBoxContainer.new()
	rule_row.add_theme_constant_override("separation", 0)
	rule_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(rule_row)
	var rule_short := ColorRect.new()
	rule_short.custom_minimum_size = Vector2(88, 2)
	rule_short.color = Color(ICE, 0.9)
	rule_short.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_row.add_child(rule_short)
	var rule_long := ColorRect.new()
	rule_long.custom_minimum_size = Vector2(560, 1)
	rule_long.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rule_long.color = Color(ICE, 0.22)
	rule_long.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_row.add_child(rule_long)

	var menu_gap := Control.new()
	menu_gap.custom_minimum_size.y = 26
	menu_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(menu_gap)

	_menu = VBoxContainer.new()
	_menu.custom_minimum_size.x = 780
	_menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_menu.add_theme_constant_override("separation", 4)
	block.add_child(_menu)

	var new_game := _add_action("NOVO JOGO", _show_warning)
	new_game.name = "NewGameAction"
	var continue_action := _add_action("CONTINUAR", _on_continue)
	continue_action.name = "ContinueAction"
	_continue_button = continue_action
	var meta_spacer := Control.new()
	meta_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meta_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	continue_action.get_parent().add_child(meta_spacer)
	_continue_meta = _label("", MUTED_TEXT, 19)
	_continue_meta.custom_minimum_size.x = 260
	_continue_meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_continue_meta.size_flags_horizontal = Control.SIZE_SHRINK_END
	_continue_meta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	continue_action.get_parent().add_child(_continue_meta)
	_add_action("OPÇÕES", _show_options)
	_add_action("CRÉDITOS", _show_credits)
	_add_action("SAIR", _confirm_quit)
	_apply_focus_modes()
	_rewire_focus()

	var bottom_gap := Control.new()
	bottom_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_gap.custom_minimum_size.y = 36
	bottom_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bottom_gap)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 16)
	col.add_child(foot)

	var foot_left := VBoxContainer.new()
	foot_left.add_theme_constant_override("separation", 4)
	foot.add_child(foot_left)
	foot_left.add_child(_label("AVISO: distorção, som alto e perseguição. Use fones.", MUTED_TEXT, 18))
	var version_raw: Variant = ProjectSettings.get_setting("application/config/version", "0.1.0")
	foot_left.add_child(_label("V %s  ·  ARQUIVO 01  //  4º ANDAR" % str(version_raw), DIM_TEXT, 16))

	var foot_space := Control.new()
	foot_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(foot_space)

	var hints := HBoxContainer.new()
	hints.add_theme_constant_override("separation", 10)
	hints.size_flags_vertical = Control.SIZE_SHRINK_END
	foot.add_child(hints)
	hints.add_child(_keycap("ENTER"))
	hints.add_child(_label("SELECIONAR", SOFT_TEXT, 18))
	hints.add_child(_label("·", DIM_TEXT, 18))
	hints.add_child(_keycap("ESC"))
	hints.add_child(_label("SAIR", SOFT_TEXT, 18))

	_build_modal()
	_apply_safe_area()

	# Grão/scanlines/vinheta por cima de tudo, sem capturar mouse.
	_fx = TapeFx.new()
	_fx.strength = 0.7
	_root.add_child(_fx)
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _action_button(text: String, font_size: int, min_w: float, expand: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.theme_type_variation = &"MenuAction"
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(min_w, 54)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL if expand else Control.SIZE_SHRINK_BEGIN
	b.add_theme_font_override("font", _font_serif)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", SOFT_TEXT)
	b.add_theme_color_override("font_hover_color", ICE)
	b.add_theme_color_override("font_focus_color", ICE)
	b.add_theme_color_override("font_pressed_color", ICE)
	b.add_theme_color_override("font_disabled_color", Color(0.46, 0.51, 0.50, 0.66))
	b.add_theme_stylebox_override("normal", _row_style(Color(0.0, 0.0, 0.0, 0.0), 6.0))
	b.add_theme_stylebox_override("hover", _row_style(Color(ICE, 0.06), 10.0))
	b.add_theme_stylebox_override("focus", _row_style(Color(ICE, 0.07), 12.0))
	b.add_theme_stylebox_override("pressed", _row_style(Color(ICE, 0.12), 12.0))
	b.add_theme_stylebox_override("disabled", _row_style(Color(0.0, 0.0, 0.0, 0.0), 6.0))
	b.mouse_entered.connect(_on_row_hover.bind(b))
	return b


func _wrap_row(parent: VBoxContainer, b: Button, row_width: float) -> HBoxContainer:
	# Linha de lista: barra fina + caret + botão transparente (sem cartão).
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(row_width, 58)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 0)
	parent.add_child(row)

	var bar := ColorRect.new()
	bar.custom_minimum_size = Vector2(3, 30)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.color = Color(ICE, 0.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bar)

	var caret := _label(">", ICE, 27)
	caret.custom_minimum_size.x = 32
	caret.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	caret.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caret.modulate.a = 0.0
	row.add_child(caret)

	row.add_child(b)
	b.focus_entered.connect(_on_row_focus.bind(bar, caret, true))
	b.focus_exited.connect(_on_row_focus.bind(bar, caret, false))
	return row


func _add_action(text: String, action: Callable) -> Button:
	var b := _action_button(text, 38, 360.0, false)
	b.pressed.connect(action)
	_wrap_row(_menu, b, 780.0)
	_buttons.append(b)
	return b


func _row_style(bg: Color, left_pad: float = 6.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = Color(0.0, 0.0, 0.0, 0.0)
	s.set_border_width_all(0)
	s.content_margin_left = left_pad
	s.content_margin_right = 12
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	return s


func _label(text: String, color: Color, size_px: int, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	var f: Font = _font_mono
	if font != null:
		f = font
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _keycap(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.84, 0.92, 0.93, 0.05)
	s.border_color = Color(0.72, 0.82, 0.84, 0.42)
	s.set_border_width_all(1)
	s.corner_radius_top_left = 2
	s.corner_radius_top_right = 2
	s.corner_radius_bottom_left = 2
	s.corner_radius_bottom_right = 2
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 1
	s.content_margin_bottom = 1
	p.add_theme_stylebox_override("panel", s)
	var l := _label(text, Color(0.84, 0.87, 0.84), 18)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


func _wash_texture(colors: PackedColorArray, offsets: PackedFloat32Array) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = offsets
	g.colors = colors
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 4
	t.fill = GradientTexture2D.FILL_LINEAR
	t.fill_from = Vector2(0.0, 0.0)
	t.fill_to = Vector2(1.0, 0.0)
	return t


func _on_row_focus(bar: ColorRect, caret: Label, active: bool) -> void:
	bar.color = Color(ICE, 0.92 if active else 0.0)
	caret.modulate.a = 1.0 if active else 0.0


func _on_row_hover(b: Button) -> void:
	if b == null or not is_instance_valid(b):
		return
	if _modal != null and _modal.visible and not _modal.is_ancestor_of(b):
		return
	if b.disabled or b.focus_mode == Control.FOCUS_NONE or not visible:
		return
	if b.has_focus():
		return
	Audio.play_sfx("paper", -22.0)
	b.grab_focus()


func _build_modal() -> void:
	_modal = Control.new()
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal.visible = false
	_root.add_child(_modal)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.004, 0.006, 0.006, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal.add_child(dim)

	var wash := TextureRect.new()
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash.stretch_mode = TextureRect.STRETCH_SCALE
	wash.texture = _wash_texture(
		PackedColorArray([
			Color(0.006, 0.010, 0.009, 0.94),
			Color(0.006, 0.010, 0.009, 0.70),
			Color(0.006, 0.010, 0.009, 0.0),
		]),
		PackedFloat32Array([0.0, 0.38, 0.86]))
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal.add_child(wash)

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

	var mrow := HBoxContainer.new()
	mrow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mcol.add_child(mrow)

	var mblock := VBoxContainer.new()
	mblock.custom_minimum_size.x = 980
	mblock.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	mblock.add_theme_constant_override("separation", 0)
	mrow.add_child(mblock)

	var mspacer := Control.new()
	mspacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mspacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mrow.add_child(mspacer)

	var mbot := Control.new()
	mbot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mbot.custom_minimum_size.y = 24
	mbot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mcol.add_child(mbot)

	_modal_title = Label.new()
	_modal_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_title.add_theme_font_override("font", _font_display)
	_modal_title.add_theme_font_size_override("font_size", 54)
	_modal_title.add_theme_color_override("font_color", OFF_WHITE)
	_modal_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.6))
	_modal_title.add_theme_constant_override("shadow_offset_y", 3)
	_modal_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(_modal_title)

	var title_gap := Control.new()
	title_gap.custom_minimum_size.y = 18
	title_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(title_gap)

	_modal_body = Label.new()
	_modal_body.custom_minimum_size = Vector2(980, 0)
	_modal_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_body.add_theme_font_override("font", _font_serif)
	_modal_body.add_theme_font_size_override("font_size", 30)
	_modal_body.add_theme_color_override("font_color", Color(0.84, 0.84, 0.78))
	_modal_body.add_theme_constant_override("line_spacing", 8)
	_modal_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(_modal_body)

	var body_gap := Control.new()
	body_gap.custom_minimum_size.y = 14
	body_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(body_gap)

	var rule_row := HBoxContainer.new()
	rule_row.add_theme_constant_override("separation", 0)
	rule_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(rule_row)
	var rule_short := ColorRect.new()
	rule_short.custom_minimum_size = Vector2(64, 2)
	rule_short.color = Color(ICE, 0.85)
	rule_short.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_row.add_child(rule_short)
	var rule_long := ColorRect.new()
	rule_long.custom_minimum_size = Vector2(700, 1)
	rule_long.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rule_long.color = Color(ICE, 0.2)
	rule_long.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_row.add_child(rule_long)

	var actions_gap := Control.new()
	actions_gap.custom_minimum_size.y = 14
	actions_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(actions_gap)

	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 4)
	mblock.add_child(actions)

	_modal_primary = _action_button("INICIAR GRAVAÇÃO", 34, 360.0, true)
	_modal_primary.add_theme_color_override("font_color", Color(0.86, 0.80, 0.60))
	_modal_primary.pressed.connect(_on_modal_primary)
	_wrap_row(actions, _modal_primary, 980.0)

	_modal_secondary = _action_button("VOLTAR", 34, 360.0, true)
	_modal_secondary.add_theme_color_override("font_color", Color(0.72, 0.76, 0.74))
	_modal_secondary.pressed.connect(_close_modal)
	_wrap_row(actions, _modal_secondary, 980.0)

	var foot_gap := Control.new()
	foot_gap.custom_minimum_size.y = 22
	foot_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(foot_gap)

	var hints := HBoxContainer.new()
	hints.add_theme_constant_override("separation", 10)
	mblock.add_child(hints)
	hints.add_child(_keycap("ENTER"))
	hints.add_child(_label("CONFIRMAR", Color(0.78, 0.81, 0.78), 18))
	hints.add_child(_label("·", DIM_TEXT, 18))
	hints.add_child(_keycap("ESC"))
	hints.add_child(_label("VOLTAR", Color(0.78, 0.81, 0.78), 18))

	# Navegação do modal presa a ele (não escapa para a lista de trás).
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
	if _buttons.size() > 0 and _buttons[0].focus_mode != Control.FOCUS_NONE:
		_buttons[0].grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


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
			var playtime := float(d.get("playtime", 0.0))
			var total := int(playtime)
			var mm := int(float(total) / 60.0)
			var ss := total % 60
			summary = "FITA 01  ·  %s  ·  %02d:%02d" % [loc.to_upper() if loc != "" else "ARQUIVO", mm, ss]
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
		"VÍDEO  ·  ÁUDIO  ·  CONTROLES  ·  ACESSIBILIDADE\n\nOs controles de acessibilidade e áudio ficam no desktop do KALI-OS durante a fita.",
		"VOLTAR",
		func() -> void: _close_modal())


func _show_credits() -> void:
	_open_modal(
		"CRÉDITOS",
		"DreamMaze\nCapítulo 1 — Fita 01: Carlito Pascoal\n\nAssets CC0/CC BY listados em CREDITS.md.\nFontes: Cinzel, IBM Plex Mono, Cormorant Garamond, Special Elite e Oswald.\n\nObrigado por jogar.",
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
	_modal_title.text = title_text
	_modal_body.text = body_text
	_modal_primary.text = primary_text
	_modal_action = action
	for i in range(_buttons.size()):
		_buttons[i].focus_mode = Control.FOCUS_NONE
	_modal.visible = true
	_modal_primary.grab_focus()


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
	elif _buttons.size() > 0 and _buttons[0].focus_mode != Control.FOCUS_NONE:
		_buttons[0].grab_focus()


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
	var sz := get_viewport().get_visible_rect().size
	var mx := int(sz.x * 0.05)
	var my := int(sz.y * 0.05)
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


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = (event as InputEventKey).keycode
		if k == KEY_ESCAPE:
			if _modal.visible:
				_close_modal()
			else:
				_confirm_quit()
			get_viewport().set_input_as_handled()


class TapeFx extends Control:
	## Grão, scanlines, faixa de tracking (só quando danger) e vinheta.
	## Texturas geradas uma única vez em _ready(); nada é criado por frame.

	var danger := false
	var strength := 0.65
	var burst := 0.0

	var _t := 0.0
	var _grain: ImageTexture
	var _lines: ImageTexture
	var _vignette: GradientTexture2D

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_grain = _make_grain()
		_lines = _make_scanlines()
		_vignette = _make_vignette()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		if burst > 0.0:
			burst = maxf(0.0, burst - delta * 2.4)
		queue_redraw()

	func kick(amount: float) -> void:
		burst = maxf(burst, amount)
		_t = 0.0

	func _make_grain() -> ImageTexture:
		var rng := RandomNumberGenerator.new()
		rng.seed = 90210
		var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
		for y in range(128):
			for x in range(128):
				var v: float = rng.randf()
				img.set_pixel(x, y, Color(v, v, v, 1.0))
		return ImageTexture.create_from_image(img)

	func _make_scanlines() -> ImageTexture:
		var alphas: Array[float] = [0.14, 0.05, 0.0, 0.0, 0.06, 0.0]
		var img := Image.create(2, 6, false, Image.FORMAT_RGBA8)
		for y in range(6):
			var a: float = alphas[y]
			for x in range(2):
				img.set_pixel(x, y, Color(0.0, 0.0, 0.0, a))
		return ImageTexture.create_from_image(img)

	func _make_vignette() -> GradientTexture2D:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.56, 1.0])
		g.colors = PackedColorArray([
			Color(0.0, 0.0, 0.0, 0.0),
			Color(0.0, 0.0, 0.0, 0.10),
			Color(0.0, 0.0, 0.0, 0.92),
		])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 256
		t.height = 256
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		return t

	func _hash(n: int) -> float:
		var v: float = sin(float(n) * 12.9898) * 43758.5453
		return float(fposmod(v, 1.0))

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 0.0 or h <= 0.0 or _grain == null:
			return
		var s: float = clampf(strength, 0.0, 1.0)
		var w_step: int = int(_t * 14.0)
		var gx: float = -float((w_step * 53) % 128)
		var gy: float = -float((w_step * 97) % 128)
		var grain_alpha: float = ((0.075 if danger else 0.055) * s) + burst * 0.20
		if grain_alpha > 0.001:
			draw_texture_rect(_grain, Rect2(Vector2(gx, gy), Vector2(w + 128.0, h + 128.0)), true, Color(0.86, 0.94, 0.96, grain_alpha))
		if s > 0.001:
			draw_texture_rect(_lines, Rect2(Vector2.ZERO, Vector2(w, h)), true, Color(1.0, 1.0, 1.0, s))
		if danger:
			_draw_tracking(w, h)
		draw_texture_rect(_vignette, Rect2(Vector2.ZERO, Vector2(w, h)), false, Color(1.0, 1.0, 1.0, (0.86 if danger else 0.62) * s))

	func _draw_tracking(w: float, h: float) -> void:
		var t: float = _t
		var band_y: float = fposmod(t * 0.07 + 0.16, 1.0) * h
		var band_h: float = 22.0 + 8.0 * sin(t * 2.3)
		var flick: float = 0.6 + 0.4 * sin(t * 37.0)
		draw_rect(Rect2(0.0, band_y, w, band_h), Color(0.60, 0.82, 0.88, 0.035 + 0.05 * flick + burst * 0.06))
		draw_rect(Rect2(0.0, band_y, w, 1.5), Color(0.78, 0.90, 0.93, 0.16 + 0.18 * burst))
		draw_rect(Rect2(0.0, band_y + band_h - 1.0, w, 1.0), Color(0.0, 0.0, 0.0, 0.35))
		draw_rect(Rect2(0.0, band_y - 4.0, w, 1.0), Color(0.86, 0.22, 0.18, 0.12 + 0.15 * flick))
		draw_rect(Rect2(0.0, band_y + band_h + 3.0, w, 1.0), Color(0.28, 0.74, 0.86, 0.10 + 0.12 * flick))
		var step: int = int(t * 18.0)
		for i in range(6):
			var a: float = _hash(step * 13 + i * 7)
			if a < 0.42:
				continue
			var rw: float = 18.0 + 90.0 * _hash(step * 29 + i * 11)
			var rx: float = _hash(step * 17 + i * 3) * w
			var ry: float = band_y + _hash(step * 5 + i) * band_h
			draw_rect(Rect2(rx, ry, rw, 1.2), Color(0.84, 0.92, 0.94, 0.10 + 0.25 * a + burst * 0.2))
		var y2: float = h * (0.11 + 0.012 * sin(t * 0.9))
		draw_rect(Rect2(0.0, y2, w, 3.0), Color(0.70, 0.86, 0.90, 0.05 + 0.05 * flick))
		draw_rect(Rect2(0.0, y2, w, 1.0), Color(0.85, 0.93, 0.95, 0.10))
