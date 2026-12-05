class_name AsFitasTitle
extends CanvasLayer
## Title v2. É o único menu principal; o desktop do Kali continua sendo o menu
## in-game. Todo o layout usa containers e safe area de 5%, não posições
## absolutas de tela.

signal new_game_requested
signal continue_requested

const SAVE_PATH := "user://dreammaze_save.json"

var _root: Control
var _margin: MarginContainer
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
var _has_save := false


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_on_viewport_resized)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	var scrim := TextureRect.new()
	scrim.anchor_left = 0.03
	scrim.anchor_top = 0.18
	scrim.anchor_right = 0.47
	scrim.anchor_bottom = 0.86
	var scrim_path := "res://assets/ui/v3/title/title_panel_780.png"
	if ResourceLoader.exists(scrim_path):
		scrim.texture = load(scrim_path)
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(scrim)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.004, 0.005, 0.004, 0.46)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(shade)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_margin)
	_apply_safe_area()

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	_margin.add_child(col)

	# Cabeçalho de arquivo, não de dashboard.
	var top := HBoxContainer.new()
	top.custom_minimum_size.y = 28
	top.add_theme_constant_override("separation", 16)
	col.add_child(top)
	top.add_child(_label("T.U.R.  //  ARQUIVO 01", ArchiveTokens.BONE, ArchiveTokens.SIZE_META))
	var top_space := Control.new()
	top_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(top_space)
	top.add_child(_label("03:13", ArchiveTokens.BONE, ArchiveTokens.SIZE_META))
	top.add_child(_label("▮  13%", ArchiveTokens.AMBER, ArchiveTokens.SIZE_META))

	var top_space_big := Control.new()
	top_space_big.size_flags_vertical = Control.SIZE_EXPAND_FILL
	top_space_big.custom_minimum_size.y = 48
	col.add_child(top_space_big)

	var title := Label.new()
	title.text = "DreamMaze"
	title.theme_type_variation = &"TitleLabel"
	title.add_theme_font_size_override("font_size", ArchiveTokens.SIZE_TITLE)
	title.add_theme_color_override("font_color", ArchiveTokens.BONE)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(title)

	var sub := Label.new()
	sub.text = "──  CAPÍTULO 1  ·  FITA 01  ─────────────────"
	sub.add_theme_font_override("font", UiFonts.mono())
	sub.add_theme_font_size_override("font_size", ArchiveTokens.SIZE_BODY)
	sub.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(sub)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(560, 1)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rule.color = Color(ArchiveTokens.AMBER, 0.62)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)

	var menu_space := Control.new()
	menu_space.custom_minimum_size.y = 28
	col.add_child(menu_space)

	_menu = VBoxContainer.new()
	_menu.custom_minimum_size.x = 620
	_menu.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_menu.add_theme_constant_override("separation", 4)
	col.add_child(_menu)
	var new_game := _add_action("NOVO JOGO", _show_warning)
	new_game.name = "NewGameAction"
	var continue_action := _add_action("CONTINUAR", _on_continue)
	continue_action.name = "ContinueAction"
	_continue_button = continue_action
	_continue_meta = _label("", ArchiveTokens.BONE, ArchiveTokens.SIZE_META)
	_continue_meta.custom_minimum_size.x = 220
	_continue_meta.size_flags_horizontal = Control.SIZE_SHRINK_END
	_continue_meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_continue_button.get_parent().add_child(_continue_meta)
	_add_action("OPÇÕES", _show_options)
	_add_action("CRÉDITOS", _show_credits)
	_add_action("SAIR", _confirm_quit)
	# Remove navegação explícita antiga: a lista é reconstruída em
	# _rewire_focus() depois de o save definir quais itens estão habilitados.
	_rewire_focus()

	var bottom_space := Control.new()
	bottom_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_space.custom_minimum_size.y = 36
	col.add_child(bottom_space)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 20)
	col.add_child(foot)
	foot.add_child(_label("AVISO: distorção, som alto e perseguição. Use fones.", ArchiveTokens.BONE, ArchiveTokens.SIZE_META))
	var foot_space := Control.new()
	foot_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(foot_space)
	foot.add_child(_label("ARQUIVO 01  //  4º ANDAR", ArchiveTokens.BONE, ArchiveTokens.SIZE_META))

	_build_modal()


func _add_action(text: String, action: Callable) -> Button:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 54
	row.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	row.add_theme_constant_override("separation", 16)
	_menu.add_child(row)
	var b := Button.new()
	b.text = text
	b.theme_type_variation = &"MenuAction"
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size = Vector2(360, 50)
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", ArchiveTokens.SIZE_MENU)
	b.add_theme_color_override("font_disabled_color", Color(0.58, 0.54, 0.46, 0.72))
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(action)
	b.mouse_entered.connect(func() -> void: Audio.play_sfx("paper", -22.0))
	row.add_child(b)
	_buttons.append(b)
	return b


func _label(text: String, color: Color, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", UiFonts.mono())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _build_modal() -> void:
	_modal = Control.new()
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal.visible = false
	_root.add_child(_modal)
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.78)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 0)
	center.add_child(panel)
	var pad := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 32)
	panel.add_child(pad)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	pad.add_child(col)
	_modal_title = Label.new()
	_modal_title.theme_type_variation = &"TitleLabel"
	_modal_title.add_theme_font_size_override("font_size", 34)
	col.add_child(_modal_title)
	_modal_body = Label.new()
	_modal_body.custom_minimum_size = Vector2(600, 0)
	_modal_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_body.add_theme_font_override("font", UiFonts.mono())
	_modal_body.add_theme_font_size_override("font_size", ArchiveTokens.SIZE_BODY)
	_modal_body.add_theme_color_override("font_color", ArchiveTokens.BONE)
	col.add_child(_modal_body)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	col.add_child(buttons)
	_modal_primary = Button.new()
	_modal_primary.text = "INICIAR GRAVAÇÃO"
	_modal_primary.custom_minimum_size = Vector2(250, 46)
	_modal_primary.add_theme_font_override("font", UiFonts.mono())
	_modal_primary.add_theme_font_size_override("font_size", ArchiveTokens.SIZE_BODY)
	_modal_primary.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	_modal_primary.pressed.connect(_on_modal_primary)
	buttons.add_child(_modal_primary)
	_modal_secondary = Button.new()
	_modal_secondary.text = "VOLTAR"
	_modal_secondary.custom_minimum_size = Vector2(150, 46)
	_modal_secondary.add_theme_font_override("font", UiFonts.mono())
	_modal_secondary.add_theme_font_size_override("font_size", ArchiveTokens.SIZE_BODY)
	_modal_secondary.pressed.connect(_close_modal)
	buttons.add_child(_modal_secondary)


func open(has_save: bool) -> void:
	_has_save = has_save
	visible = true
	_close_modal()
	_refresh_save()
	_buttons[0].grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _refresh_save() -> void:
	var has := FileAccess.file_exists(SAVE_PATH)
	_has_save = has
	_continue_button.disabled = not has
	if not has:
		_continue_meta.text = "SEM GRAVAÇÃO"
		_continue_button.focus_mode = Control.FOCUS_NONE
		call_deferred("_rewire_focus")
		return
	_continue_button.focus_mode = Control.FOCUS_ALL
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
			var mm := int(playtime) / 60
			var ss := int(playtime) % 60
			summary = "FITA 01  ·  %s  ·  %02d:%02d" % [loc.to_upper() if loc != "" else "ARQUIVO", mm, ss]
	_continue_meta.text = summary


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


func _open_modal(title: String, body: String, primary: String, action: Callable) -> void:
	_modal_title.text = title
	_modal_body.text = body
	_modal_primary.text = primary
	_modal_action = action
	_modal.visible = true
	_modal_primary.grab_focus()


func _on_modal_primary() -> void:
	if _modal_action.is_valid():
		_modal_action.call()


func _close_modal() -> void:
	if _modal != null:
		_modal.visible = false
	if _buttons.size() > 0 and visible:
		_buttons[0].grab_focus()


func _apply_safe_area() -> void:
	if _margin == null:
		return
	var sz := get_viewport().get_visible_rect().size
	var safe := int(sz.x * 0.05)
	for side in ["left", "right", "top", "bottom"]:
		_margin.add_theme_constant_override("margin_" + side, safe)


func _rewire_focus() -> void:
	var focusable: Array[Button] = []
	for b in _buttons:
		if is_instance_valid(b) and not b.disabled:
			focusable.append(b)
	if focusable.is_empty():
		return
	for i in focusable.size():
		var b := focusable[i]
		b.focus_neighbor_top = b.get_path_to(focusable[(i - 1 + focusable.size()) % focusable.size()])
		b.focus_neighbor_bottom = b.get_path_to(focusable[(i + 1) % focusable.size()])
		b.focus_next = b.focus_neighbor_bottom
		b.focus_previous = b.focus_neighbor_top


func _on_viewport_resized() -> void:
	_apply_safe_area()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_ESCAPE:
			if _modal.visible:
				_close_modal()
			get_viewport().set_input_as_handled()
