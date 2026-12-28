class_name AsFitasTitle
extends CanvasLayer
## Tela 01 — menu principal found-footage, GUI v6 "fita de venda" (reforma 20/12/2026).
##
## Sobre o fotograma congelado do corredor (MenuBackdrop atrás): vinheta + faixa escura à
## esquerda, `● REC` piscando, logo `DREAMMAZE` em Cinzel 128 com fantasma de chroma,
## e o menu em BOTÕES DE VERDADE (UiButton: painel com borda/bisel, barra de acento,
## varredura de scanline no hover, seta e anel de foco) dentro de uma moldura (UiPanel):
## `01 Novo jogo · 02 Continuar · 03 Opções · 04 Créditos · 05 Sair`.
## Sem o traço "—" de seleção; confirmações num UiModal (painel + 2 botões).
## Abertura: 0,6 s de tela azul `PLAY ▶` + static burst (2–6 quadros); com
## fotossensibilidade, só o corte. A camada VHS cobre a tela toda (layer 85).
## API preservada: `open(has_save)`, sinais `new_game_requested`/`continue_requested`,
## `_buttons`, `_continue_button`, `_continue_meta`, `_continue_obj`, `_modal`,
## `_modal_title`, `_modal_body`, `_modal_primary`, `_modal_secondary`, `_vhs`, `_options`.

signal new_game_requested
signal continue_requested

const Missions := preload("res://scripts/missions.gd")
const SAVE_PATH := "user://dreammaze_save.json"
const INTRO_TIME := 0.6

var _root: Control
var _margin: MarginContainer
var _menu: VBoxContainer
var _menu_panel: UiPanel
var _logo_wrap: Control
var _buttons: Array[Button] = []
var _continue_button: Button
var _continue_meta: Label
var _continue_obj: Label
var _options: AsFitasOptions
var _options_origin: Button
var _pause_lbl: Label
var _date_lbl: Label
var _intro_wrap: Control
var _intro_bg: ColorRect
var _intro_lbl: Label
var _intro_t := 0.0
var _vhs: AsFitasVHSOverlay
var _entered := false

var _modal: UiModal
var _modal_title: Label
var _modal_body: Label
var _modal_primary: Button
var _modal_secondary: Button
var _modal_action := Callable()
var _modal_origin: Button
var _has_save := false

# Acervo (as três fitas do laptop da Kali) e OSD vivo.
var _tapes_box: VBoxContainer
var _tape_status: Array[Label] = []
var _tape_panels: Array[PanelContainer] = []
var _rec_dot: Label
var _bat_lbl: Label
var _counter_lbl: Label
var _logo_ghost: Label
var _open_t := 0.0
var _fita02_open := false

const TAPES := [
	{"n": "FITA 01", "who": "CARLITO PASCOAL", "id": "C-13"},
	{"n": "FITA 02", "who": "ORIBELA NARCISO", "id": "C-12"},
	{"n": "FITA 03", "who": "KALI MINERVA", "id": "—"},
]


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_on_viewport_resized)
	if not Game.settings_changed.is_connected(_apply_safe_area):
		Game.settings_changed.connect(_apply_safe_area)


const INK := Color(0.86, 0.84, 0.78)
const DIM := Color(0.86, 0.84, 0.78, 0.72)
const BLOOD := Color(0.72, 0.08, 0.06)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	# vinheta: escurece as bordas, a TV fica no centro de luz
	var vig := TextureRect.new()
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.62, 0.5)
	g.fill_to = Vector2(1.25, 1.05)
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.92)])
	g.gradient = gr
	vig.texture = g
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	_root.add_child(vig)
	# faixa escura à esquerda para o texto
	var side := TextureRect.new()
	side.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g2 := GradientTexture2D.new()
	g2.fill_from = Vector2(0, 0)
	g2.fill_to = Vector2(0.55, 0)
	var gr2 := Gradient.new()
	gr2.colors = PackedColorArray([Color(0, 0, 0, 0.85), Color(0, 0, 0, 0)])
	g2.gradient = gr2
	side.texture = g2
	side.stretch_mode = TextureRect.STRETCH_SCALE
	_root.add_child(side)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(col)

	# topo direito: só o REC da câmera que ninguém desligou
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(sp)
	_pause_lbl = FoundFootageUI.osd_label("● REC", 22, FoundFootageUI.REC_RED)
	top.add_child(_pause_lbl)

	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)

	_logo_wrap = _build_logo()
	col.add_child(_logo_wrap)

	var mg := Control.new()
	mg.custom_minimum_size.y = 26
	mg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(mg)

	# ---- menu: moldura com botões de verdade + cartão do slot de fita à direita
	var menu_row := HBoxContainer.new()
	menu_row.add_theme_constant_override("separation", 22)
	menu_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_row.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(menu_row)

	_menu_panel = UiKit.panel({"bg": Color(0.040, 0.038, 0.034, 0.52), "border": Color(UiKit.INK, 0.24),
		"pad_x": 16, "pad_y": 14, "bracket_len": 14})
	_menu_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_menu_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	menu_row.add_child(_menu_panel)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 8)
	_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_panel.add_child(_menu)

	var new_game := _add_action("1  NOVO JOGO", _show_warning)
	new_game.name = "NewGameAction"
	_continue_button = _add_action("2  CONTINUAR", _on_continue)
	_continue_button.name = "ContinueAction"
	_add_action("3  OPÇÕES", _show_options).name = "OptionsAction"
	_add_action("4  CRÉDITOS", _show_credits).name = "CreditsAction"
	_add_action("5  SAIR", _confirm_quit).name = "QuitAction"

	# cartão do slot de fita: metadado da gravação + missão em que ela parou
	var slot := UiKit.panel({"bg": Color(0.040, 0.038, 0.034, 0.42), "border": Color(UiKit.INK, 0.16),
		"pad_x": 18, "pad_y": 16, "brackets": false})
	slot.name = "SlotFita"
	slot.custom_minimum_size = Vector2(344, 0)
	slot.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	slot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	menu_row.add_child(slot)
	var scol := VBoxContainer.new()
	scol.add_theme_constant_override("separation", 8)
	scol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(scol)
	var sec := UiKit.section("slot · fita 01", true)
	scol.add_child(sec)
	_continue_meta = Label.new()
	_continue_meta.add_theme_font_override("font", FoundFootageUI.font_mono())
	_continue_meta.add_theme_font_size_override("font_size", 17)
	_continue_meta.add_theme_color_override("font_color", Color(INK, 0.78))
	_continue_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_continue_meta.custom_minimum_size = Vector2(308, 0)
	_continue_meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scol.add_child(_continue_meta)
	# F3: a missão em que a gravação parou
	_continue_obj = Label.new()
	_continue_obj.add_theme_font_override("font", FoundFootageUI.font_mono())
	_continue_obj.add_theme_font_size_override("font_size", 18)
	_continue_obj.add_theme_color_override("font_color", Color(INK, 0.90))
	_continue_obj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_continue_obj.custom_minimum_size = Vector2(308, 0)
	_continue_obj.visible = false
	_continue_obj.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scol.add_child(_continue_obj)

	var bg := Control.new()
	bg.custom_minimum_size.y = 20
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bg)

	# rodapé: dicas de teclado à esquerda, contador SP à direita
	var foot := HBoxContainer.new()
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	var hints := HorrorUI.key_hints(["↑↓", "navegar", "Enter", "confirmar", "Esc", "voltar"])
	foot.add_child(hints)
	var fs := Control.new()
	fs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(fs)
	_counter_lbl = FoundFootageUI.osd_label("0:00:00", 18, Color(INK, 0.35))
	foot.add_child(_counter_lbl)

	_build_intro()
	_build_modal()
	_vhs = AsFitasVHSOverlay.new()
	_vhs.layer_override = 85
	add_child(_vhs)
	_apply_focus_modes()
	_rewire_focus()
	_apply_safe_area()


## Compat: botões antigos chamavam isto; hoje o estado (foco/hover) é do próprio UiButton.
static func _horror_button(b: Button, font_size: int) -> void:
	if b is UiButton:
		(b as UiButton).configure("menu", font_size)
	else:
		HorrorUI.style_button(b, font_size, false)


static func _mark(_b: Button, _on: bool) -> void:
	pass


func _build_logo() -> Control:
	var wrap := Control.new()
	wrap.name = "Logo"
	wrap.custom_minimum_size = Vector2(900, 150)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var f: Font = load("res://assets/fonts/Cinzel.ttf")
	_logo_ghost = Label.new()
	_logo_ghost.text = "DREAMMAZE"
	_logo_ghost.add_theme_font_override("font", f)
	_logo_ghost.add_theme_font_size_override("font_size", 128)
	_logo_ghost.add_theme_color_override("font_color", Color(BLOOD, 0.0))
	_logo_ghost.position = Vector2(4, 0)
	_logo_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(_logo_ghost)
	var main_lbl := Label.new()
	main_lbl.name = "LogoText"
	main_lbl.text = "DREAMMAZE"
	main_lbl.add_theme_font_override("font", f)
	main_lbl.add_theme_font_size_override("font_size", 128)
	main_lbl.add_theme_color_override("font_color", INK)
	main_lbl.add_theme_constant_override("shadow_offset_x", 0)
	main_lbl.add_theme_constant_override("shadow_offset_y", 0)
	main_lbl.add_theme_constant_override("shadow_outline_size", 28)
	main_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	main_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(main_lbl)
	return wrap


func _build_tapes() -> VBoxContainer:
	# O acervo: três lombadas de fita com etiqueta de papel escrita à máquina.
	var box := VBoxContainer.new()
	box.name = "Acervo"
	box.add_theme_constant_override("separation", 14)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var head := FoundFootageUI.osd_label("ACERVO  ·  3 ARQUIVOS", 20, FoundFootageUI.LCD_OSD)
	box.add_child(head)
	for i in range(TAPES.size()):
		var t: Dictionary = TAPES[i]
		var spine := PanelContainer.new()
		spine.name = "Fita%02d" % (i + 1)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.055, 0.055, 0.05, 0.92)  # plástico preto da fita
		sb.border_color = Color(0.2, 0.2, 0.19)
		sb.set_border_width_all(1)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 10
		sb.content_margin_bottom = 10
		spine.add_theme_stylebox_override("panel", sb)
		spine.custom_minimum_size = Vector2(580, 0)
		spine.rotation_degrees = [-0.6, 0.4, -0.3][i]
		spine.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(spine)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spine.add_child(row)
		# etiqueta de papel
		var paper := PanelContainer.new()
		var ps := StyleBoxFlat.new()
		ps.bg_color = FoundFootageUI.LABEL_PAPER
		ps.content_margin_left = 10
		ps.content_margin_right = 10
		ps.content_margin_top = 3
		ps.content_margin_bottom = 3
		paper.add_theme_stylebox_override("panel", ps)
		paper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(paper)
		var lab := Label.new()
		lab.text = "%s — %s" % [t["n"], t["who"]]
		lab.add_theme_font_override("font", FoundFootageUI.font_label())
		lab.add_theme_font_size_override("font_size", 27)
		lab.add_theme_color_override("font_color", FoundFootageUI.LABEL_INK)
		lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
		paper.add_child(lab)
		var st := FoundFootageUI.osd_label("", 18, FoundFootageUI.LCD_OSD)
		st.custom_minimum_size.x = 150
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(st)
		_tape_status.append(st)
		_tape_panels.append(spine)
	return box


func _refresh_tapes(summary: String) -> void:
	if _tape_status.size() < 3:
		return
	_tape_status[0].text = "C-13 · " + ("EM CURSO" if _has_save else "NOVA")
	_tape_status[0].add_theme_color_override("font_color", FoundFootageUI.OSD_WHITE)
	_tape_panels[0].modulate = Color(1, 1, 1, 1)
	if Fita02Save.existe():
		_tape_status[1].text = "C-12 · " + Fita02Save.estado().to_upper()
		_tape_panels[1].modulate = Color(1, 1, 1, 1)
	elif _fita02_open:
		_tape_status[1].text = "C-12 · LIBERADA"
		_tape_panels[1].modulate = Color(1, 1, 1, 1)
	else:
		_tape_status[1].text = "C-12 · LACRADA"
		_tape_panels[1].modulate = Color(1, 1, 1, 0.55)
	_tape_status[2].text = "● GRAVANDO"
	_tape_status[2].add_theme_color_override("font_color", FoundFootageUI.REC_RED)
	_tape_panels[2].modulate = Color(1, 1, 1, 0.62)
	if _counter_lbl != null and summary != "":
		_counter_lbl.text = "SP  ·  " + summary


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


func _action_button(text: String, font_size: int) -> Button:
	var idx := ""
	var label := text
	if text.length() > 3 and text[1] == " ":
		idx = text.substr(0, 1).pad_zeros(2)
		label = text.substr(3)
	var b := UiKit.button(label, "menu", font_size, idx)
	b.custom_minimum_size = Vector2(520, 56)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return b


func _add_action(text: String, action: Callable, into: Node = null) -> Button:
	var b := _action_button(text, 44)
	b.set_meta("menu_id", text)
	b.pressed.connect(action)
	var parent: Node = into if into != null else _menu
	parent.add_child(b)
	_buttons.append(b)
	return b


func _build_modal() -> void:
	_modal = UiModal.new()
	_modal.name = "Modal"
	_root.add_child(_modal)
	_modal_title = _modal.title_label
	_modal_body = _modal.body_label
	_modal_primary = _modal.primary_button
	_modal_secondary = _modal.secondary_button


func open(has_save: bool) -> void:
	_has_save = has_save
	visible = true
	_modal_origin = null
	_close_modal()
	_refresh_save()
	_intro_t = INTRO_TIME
	_open_t = 0.0
	_entered = false
	_intro_bg.color = FoundFootageUI.VCR_BLUE
	_intro_wrap.visible = true
	_focus_first()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _start_enter() -> void:
	if _entered:
		return
	_entered = true
	UiKit.enter(_root, _menu_panel, 0.26)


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
	_fita02_open = false
	_refresh_tapes("")
	if _continue_obj != null:
		_continue_obj.visible = false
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
			_fita02_open = flags.has("ending_look")
			var loc := str(flags.get("location", ""))
			var total := int(float(d.get("playtime", 0.0)))
			var mm := int(float(total) / 60.0)
			var ss := total % 60
			var room_name := str(Game.ROOM_NAMES.get(loc, loc.to_upper())) if loc != "" else "ARQUIVO"
			summary = "FITA 01 · %s · %02d:%02d" % [room_name, mm, ss]
			var obj := Missions.current_title(flags)
			if bool(flags.get("tape01_done", false)):      # a primeira acabou: o que importa agora é a segunda
				var e2 := Fita02Save.estado()
				summary = "FITA 01 VISTA\nFITA 02 %s" % ("LACRADA" if e2 == "" else e2.to_upper())
				obj = ""
			if _continue_obj != null and obj != "":
				_continue_obj.text = obj
				_continue_obj.visible = true
	_continue_meta.text = summary
	_refresh_tapes("")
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


## F3 (G11): as opções reais abrem já no título — volume, legendas, objetivo na
## tela… — em vez de um aviso dizendo que ficam "no desktop durante a fita".
func _show_options() -> void:
	if _options == null:
		_options = AsFitasOptions.new()
		_options.closed.connect(_on_options_closed)
		add_child(_options)
	var fo: Control = get_viewport().gui_get_focus_owner()
	_options_origin = fo as Button
	_options.open()


func _on_options_closed() -> void:
	if _options_origin != null and is_instance_valid(_options_origin) and visible:
		_options_origin.grab_focus()


func options_open() -> bool:
	return _options != null and _options.visible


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
	_modal_action = action
	for i in range(_buttons.size()):
		_buttons[i].focus_mode = Control.FOCUS_NONE
	_modal.open(title_text, body_text, primary_text, "Voltar", _on_modal_primary, _close_modal,
		"fita 01  ·  confirmação")


func _on_modal_primary() -> void:
	if _modal_action.is_valid():
		_modal_action.call()


func _close_modal() -> void:
	if _modal != null and _modal.is_open():
		_modal.close()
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
	# `● REC` pisca devagar; `:` da data pisca 1 Hz.
	if _pause_lbl != null:
		_pause_lbl.modulate.a = 1.0 if fmod(now, 1.0) < 0.55 else 0.0
	if _date_lbl != null:
		_date_lbl.text = "17. DEZ. 5912  03%s13" % (":" if fmod(now, 1.0) < 0.5 else " ")
	_open_t += delta
	# FITA 03 ainda está gravando: o ponto vermelho pisca 1 Hz.
	if _tape_status.size() >= 3:
		_tape_status[2].modulate.a = 1.0 if fmod(now, 1.0) < 0.6 else 0.25
	if _counter_lbl != null:
		var secs := int(_open_t)
		_counter_lbl.text = "SP  ·  %d:%02d:%02d" % [secs / 3600, (secs / 60) % 60, secs % 60]
	# fantasma de chroma do logo treme de vez em quando (tracking ruim)
	if _logo_ghost != null:
		var glitch := fmod(now * 0.37, 1.0) > 0.965
		_logo_ghost.position = Vector2(4 + (randf_range(-18, 18) if glitch else 0.0), 0)
		_logo_ghost.add_theme_color_override("font_color", Color(BLOOD, 0.75 if glitch else 0.0))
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
			_start_enter()
			if _vhs != null:
				_vhs.pulse("tracking")


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if _options != null and _options.visible:
		return   # as opções têm o próprio Esc
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = (event as InputEventKey).keycode
		if k == KEY_ESCAPE:
			if _intro_t > 0.0:
				# pula a abertura
				_intro_t = 0.0
				_intro_wrap.visible = false
				_start_enter()
			elif _modal.visible:
				_close_modal()
			else:
				_confirm_quit()
			get_viewport().set_input_as_handled()
