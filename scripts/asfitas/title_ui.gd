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

const Missions := preload("res://scripts/missions.gd")
const SAVE_PATH := "user://dreammaze_save.json"
const INTRO_TIME := 0.6

var _root: Control
var _margin: MarginContainer
var _modal_margin: MarginContainer
var _menu: VBoxContainer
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

var _modal: Control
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


## Menu v6 — "a TV na sala escura". Composição de terror moderno (Mouthwashing, Iron Lung,
## Outlast, Signalis): uma imagem forte em 3D e quase nada de interface. Título serifado
## enorme, itens em texto puro (sem caixas), o selecionado ganha um traço e fica branco.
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

	col.add_child(_build_logo())

	var mg := Control.new()
	mg.custom_minimum_size.y = 46
	mg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(mg)

	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 2)
	_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_menu)
	var new_game := _add_action("1  NOVO JOGO", _show_warning)
	new_game.name = "NewGameAction"
	_continue_button = _add_action("2  CONTINUAR", _on_continue)
	_continue_button.name = "ContinueAction"
	_continue_meta = Label.new()
	_continue_meta.add_theme_font_override("font", FoundFootageUI.font_mono())
	_continue_meta.add_theme_font_size_override("font_size", 16)
	_continue_meta.add_theme_color_override("font_color", Color(INK, 0.72))
	_continue_meta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_continue_button.get_parent().add_child(_continue_meta)
	# F3: a missão em que a gravação parou, numa linha discreta sob o CONTINUAR
	_continue_obj = Label.new()
	_continue_obj.add_theme_font_override("font", FoundFootageUI.font_mono())
	_continue_obj.add_theme_font_size_override("font_size", 16)
	_continue_obj.add_theme_color_override("font_color", Color(INK, 0.80))
	_continue_obj.visible = false
	_menu.add_child(_continue_obj)
	_menu.move_child(_continue_obj, _continue_button.get_parent().get_index() + 1)
	_add_action("3  OPÇÕES", _show_options).name = "OptionsAction"
	_add_action("4  CRÉDITOS", _show_credits).name = "CreditsAction"
	_add_action("5  SAIR", _confirm_quit).name = "QuitAction"

	var bg := Control.new()
	bg.custom_minimum_size.y = 40
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bg)
	var foot := HBoxContainer.new()
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	# (reforma 20/12/2026) a frase do rodapé saiu a pedido do autor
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


static func _horror_button(b: Button, font_size: int) -> void:
	# v5: estilo vem do helper compartilhado (HorrorUI); o traço `—  ` aqui só
	# marca botões com meta "menu_id" (comportamento do menu v7 inalterado).
	HorrorUI.style_button(b, font_size, false)
	b.focus_entered.connect(func() -> void: _mark(b, true))
	b.focus_exited.connect(func() -> void: _mark(b, false))
	b.mouse_entered.connect(func() -> void:
		if b.focus_mode != Control.FOCUS_NONE and not b.disabled:
			b.grab_focus())


static func _mark(b: Button, on: bool) -> void:
	if not b.has_meta("menu_id"):
		return
	# o item selecionado ganha um traço vermelho à esquerda
	var base := str(b.get_meta("label", b.text))
	b.set_meta("label", base)
	b.text = ("—  " + base) if on else base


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
	if _fita02_open:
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


func _action_button(text: String, font_size: int, expand: bool) -> Button:
	var b := Button.new()
	b.text = text
	_horror_button(b, font_size)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 56)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL if expand else Control.SIZE_SHRINK_BEGIN
	return b


func _add_action(text: String, action: Callable) -> Button:
	var b := _action_button(text.substr(3) if text.length() > 3 and text[1] == " " else text, 44, false)
	b.set_meta("menu_id", text)
	b.pressed.connect(action)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	row.custom_minimum_size = Vector2(780, 56)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu.add_child(row)
	row.add_child(b)
	_buttons.append(b)
	return b


var _modal_row_p: HBoxContainer
var _modal_row_s: HBoxContainer
var _modal_dash_p: Label
var _modal_dash_s: Label


func _v5_modal_button(label_text: String) -> Button:
	var b := Button.new()
	b.set_meta("label", label_text)
	b.text = label_text
	b.focus_mode = Control.FOCUS_ALL
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(0, 48)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	HorrorUI.style_button(b, 32, false)
	b.add_theme_color_override("font_color", HorrorUI.DIM)
	b.add_theme_color_override("font_hover_color", HorrorUI.INK)
	b.add_theme_color_override("font_focus_color", HorrorUI.INK)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.focus_entered.connect(_mark_modal_focus)
	b.focus_exited.connect(_mark_modal_focus)
	return b


func _mark_modal_focus() -> void:
	for pair in [[_modal_primary, _modal_dash_p], [_modal_secondary, _modal_dash_s]]:
		var b: Button = pair[0]
		var d: Label = pair[1]
		if b == null:
			continue
		var base := str(b.get_meta("label", "opção")) if b.has_meta("label") else str(b.text)
		b.set_meta("label", base)
		var on: bool = b.has_focus()
		b.text = base
		b.add_theme_color_override("font_color", HorrorUI.INK if on else HorrorUI.DIM)
		if d != null:
			d.visible = on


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
	mblock.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mblock.add_theme_constant_override("separation", 0)
	mcol.add_child(mblock)

	# v5 (decisão 4): modal sem caixa — véu preto, título em Cinzel 56
	# centralizado, corpo em itálico Cormorant 28 a 62 % e opções com `—` sangue.
	_modal_title = HorrorUI.title("", 56)
	_modal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	_modal_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_body.add_theme_font_override("font", HorrorUI.font_italic())
	_modal_body.add_theme_font_size_override("font_size", 28)
	_modal_body.add_theme_color_override("font_color", Color(HorrorUI.INK, 0.62))
	_modal_body.add_theme_constant_override("line_spacing", 8)
	_modal_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(_modal_body)

	var g2 := Control.new()
	g2.custom_minimum_size.y = 22
	g2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(g2)

	_modal_primary = _v5_modal_button("iniciar gravação")
	_modal_primary.pressed.connect(_on_modal_primary)
	_modal_row_p = HBoxContainer.new()
	_modal_row_p.alignment = BoxContainer.ALIGNMENT_CENTER
	_modal_row_p.add_theme_constant_override("separation", 18)
	_modal_row_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal_dash_p = HorrorUI.text("—", 32, HorrorUI.BLOOD)
	_modal_dash_p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_modal_dash_p.visible = false
	_modal_dash_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal_row_p.add_child(_modal_dash_p)
	_modal_row_p.add_child(_modal_primary)
	mblock.add_child(_modal_row_p)

	var g3 := Control.new()
	g3.custom_minimum_size.y = 6
	g3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(g3)

	_modal_secondary = _v5_modal_button("voltar")
	_modal_secondary.pressed.connect(_close_modal)
	_modal_row_s = HBoxContainer.new()
	_modal_row_s.alignment = BoxContainer.ALIGNMENT_CENTER
	_modal_row_s.add_theme_constant_override("separation", 18)
	_modal_row_s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal_dash_s = HorrorUI.text("—", 32, HorrorUI.BLOOD)
	_modal_dash_s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_modal_dash_s.visible = false
	_modal_dash_s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal_row_s.add_child(_modal_dash_s)
	_modal_row_s.add_child(_modal_secondary)
	mblock.add_child(_modal_row_s)

	var g4 := Control.new()
	g4.custom_minimum_size.y = 24
	g4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mblock.add_child(g4)
	var mh := HorrorUI.key_hints(["↑↓", "escolher", "ENTER", "confirmar", "ESC", "voltar"])
	mh.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mblock.add_child(mh)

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
	_open_t = 0.0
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
	_modal_title.text = title_text.to_upper()
	_modal_body.text = body_text
	_modal_primary.set_meta("label", primary_text.to_lower())
	_modal_primary.text = primary_text.to_lower()
	_modal_action = action
	for i in range(_buttons.size()):
		_buttons[i].focus_mode = Control.FOCUS_NONE
	_modal.visible = true
	# Foco inicial em VOLTAR (ação segura): Enter nunca confirma SOBRESCREVER/SAIR por engano.
	_modal_secondary.grab_focus()
	_mark_modal_focus()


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
			elif _modal.visible:
				_close_modal()
			else:
				_confirm_quit()
			get_viewport().set_input_as_handled()
