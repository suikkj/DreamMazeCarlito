class_name AsFitasDesktop
extends CanvasLayer
## O desktop do laptop do Kali — a moldura do jogo.
##
## Não é um "menu de jogo": é um sistema operacional antigo, com o LEIA-ME
## aberto na primeira vez, a pasta FITAS, a bateria caindo e a FITA_03 ainda
## gravando. A tela é cercada pela moldura física do laptop.

signal tape_selected(index: int)
signal run_rewound(index: int)
signal close_requested
signal quit_requested
signal settings_changed

## Senha da FITA_02 (comparada sem caixa e sem espaços nas pontas).
const ORIBELA_PASSWORD := "aurora narciso"

const LEIA_ME := """Eris,

Só você teria o acesso pra ler isso então... Você estar aqui e ler isso é porque deu muita merda, não é? Não vou me precipitar e pensar que você veio parar aqui. Então vou ser rápido.

Basicamente, eu achei duas fitas aqui. Uma do Carlito e uma da Oribela. Não sei se você já sabe sobre mas Carlito era uma pessoa que eu achei uns vídeos a um tempo atrás. Tava tudo no server da base. Os da Oribela também. Provavelmente se você já saiu você já leu mas ok ta bom. Enfim, tem fitas.

Eu vou sair do 4 andar e tentar concluir uma teoria minha. Vou deixar uma câmera no peito gravando minha visão e deixar aqui a gravação. Se der bosta então você vai ver o porquê."""

var _screen_off := false
var _leia_open := true
var _fitas_open := false
var _settings_open := false
var _selected := 0
var _battery := 89.0
var _file_size := 184.0
var _tick := 0.0
var _tape01_done := false
var _tape02_unlocked := false
var _pw_open := false
var _toast_timer := 0.0
var _toast_text := ""

var _root: Control
var _screen: Control
var _leia_window: PanelContainer
var _fitas_window: PanelContainer
var _settings_window: PanelContainer
var _fitas_intro: Label
var _tape_rows: Array[Button] = []
var _rewind_scroll: ScrollContainer
var _rewind_list: VBoxContainer
var _rewind_buttons: Array[Button] = []
var _rewind_focus := -1
var _pw_overlay: Control
var _pw_window: PanelContainer
var _pw_field: LineEdit
var _pw_error: Label
var _status: Label
var _battery_label: Label
var _osd_root: Control
var _crt: Control
var _osd_margin: MarginContainer
var _osd_rec: Label
var _osd_clock: Label
var _osd_bat: Label
var _osd_date: Label
var _osd_src: Label
var _osd_t := 0.0
var _file_size_label: Label
var _off_overlay: ColorRect
var _off_hint: Label
var _v5_taskbar: PanelContainer
var _v5_bat: Label
var _v5_subs: Dictionary = {}
var _v5_list: VBoxContainer


func _ready() -> void:
	layer = 210
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tape01_done = bool(Game.get_flag("tape01_done", false))
	_tape02_unlocked = bool(Game.get_flag("tape_oribela_unlocked", false))
	_build()
	# Decisão 2 do autor (19/12): sem OSD de camcorder sobre o KALI-OS — a
	# tela do laptop é diegética (mockup 10-desktop-kali-os). `_osd_root` e
	# `_crt` ficam nulos; o código que os usa já checa null.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_process(true)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.008, 0.010, 0.009, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)

	# A moldura física do laptop: apenas o suficiente para a tela não flutuar.
	var deck := LaptopDeck.new()
	deck.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	deck.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(deck)

	_screen = Control.new()
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.mouse_filter = Control.MOUSE_FILTER_PASS
	_root.add_child(_screen)

	# v5 (mockup 10-desktop-kali-os): fundo azul-noite radial (#0c1220 → #000 a
	# 70%) + vinheta; o papel de parede e as scanlines decorativas saem.
	var kali_bg := _KaliBg.new()
	kali_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kali_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(kali_bg)
	var kali_vig := HorrorUI.vignette(Vector2(0.55, 0.45))
	kali_vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.add_child(kali_vig)

	# v5 (mockup 10-desktop-kali-os): a chrome antiga (topbar/ícones/menubar/
	# taskbar verde) sai; entra a lista de arquivos + painel de leitura + barra.
	_build_leia()
	_build_fitas()
	_build_settings()
	_build_status()
	_build_off_overlay()
	_build_password_prompt()
	_build_v5_shell()


func _build_topbar() -> void:
	var bar := Panel.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 54
	bar.offset_right = -54
	bar.offset_top = 40
	bar.offset_bottom = 78
	bar.add_theme_stylebox_override("panel", _flat(Color(0.015, 0.030, 0.028, 0.92), Color(0.22, 0.31, 0.28, 0.55), 1))
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(bar)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 7)
	margin.add_theme_constant_override("margin_bottom", 7)
	bar.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	margin.add_child(row)

	var left := Label.new()
	left.text = "KALI-OS  //  ARQUIVO PESSOAL"
	left.add_theme_font_override("font", UiFonts.mono())
	left.add_theme_font_size_override("font_size", 14)
	left.add_theme_color_override("font_color", Color(0.68, 0.83, 0.72))
	row.add_child(left)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(spacer)

	var net := Label.new()
	net.text = "⊘ SEM REDE"
	net.add_theme_font_override("font", UiFonts.mono())
	net.add_theme_font_size_override("font_size", 14)
	net.add_theme_color_override("font_color", Color(0.58, 0.30, 0.25))
	row.add_child(net)

	_battery_label = Label.new()
	_battery_label.text = "BAT 89%"
	_battery_label.add_theme_font_override("font", UiFonts.mono())
	_battery_label.add_theme_font_size_override("font_size", 14)
	_battery_label.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	row.add_child(_battery_label)

	var clock := Label.new()
	clock.text = "03:13"
	clock.add_theme_font_override("font", UiFonts.mono())
	clock.add_theme_font_size_override("font_size", 14)
	clock.add_theme_color_override("font_color", ArchiveTokens.BONE)
	row.add_child(clock)


func _build_icons() -> void:
	var icons := VBoxContainer.new()
	icons.set_anchors_preset(Control.PRESET_TOP_LEFT)
	icons.offset_left = 72
	icons.offset_top = 80
	icons.offset_right = 228
	icons.offset_bottom = 560
	icons.custom_minimum_size = Vector2(156, 0)
	icons.add_theme_constant_override("separation", 0)
	_screen.add_child(icons)
	_icon("▣", "FITAS", func() -> void: _open_fitas(), icons)
	_icon("▤", "LEIA-ME.txt", func() -> void: _open_leia(), icons)
	_icon("▶", "PLAYER", func() -> void: _open_player(), icons)
	_icon("⚙", "SISTEMA", func() -> void: _open_settings(), icons)
	_icon("▧", "LIXEIRA", func() -> void: _toast("Lixeira Vazia"), icons)
	_icon("⏻", "DESLIGAR", func() -> void: _power_off(), icons)


func _icon(glyph: String, label_text: String, action: Callable, parent: VBoxContainer) -> void:
	var holder := VBoxContainer.new()
	holder.custom_minimum_size = Vector2(156, 78)
	holder.add_theme_constant_override("separation", 0)
	parent.add_child(holder)

	var b := Button.new()
	b.text = glyph
	b.custom_minimum_size = Vector2(64, 64)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 34)
	b.add_theme_color_override("font_color", Color(0.80, 0.92, 0.80))
	b.add_theme_color_override("font_hover_color", ArchiveTokens.AMBER)
	b.add_theme_stylebox_override("normal", _flat(Color(0.03, 0.07, 0.06, 0.55), Color(0.28, 0.39, 0.34, 0.38), 1))
	b.add_theme_stylebox_override("hover", _flat(Color(0.06, 0.10, 0.08, 0.9), ArchiveTokens.AMBER, 1))
	b.add_theme_stylebox_override("pressed", _flat(Color(0.16, 0.05, 0.03, 0.9), ArchiveTokens.RECORD, 1))
	b.add_theme_stylebox_override("focus", _flat(Color(0.06, 0.10, 0.08, 0.9), ArchiveTokens.AMBER, 2))
	b.pressed.connect(action)
	holder.add_child(b)

	var l := Label.new()
	l.text = label_text
	l.add_theme_font_override("font", UiFonts.mono())
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", ArchiveTokens.BONE)
	l.custom_minimum_size.x = 140
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	holder.add_child(l)


func _build_menubar() -> void:
	var bar := Panel.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = 54
	bar.offset_right = -54
	bar.offset_top = -148
	bar.offset_bottom = -112
	bar.add_theme_stylebox_override("panel", _flat(Color(0.012, 0.022, 0.020, 0.94), Color(0.22, 0.31, 0.28, 0.45), 1))
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(bar)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 7)
	margin.add_theme_constant_override("margin_bottom", 7)
	bar.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	margin.add_child(row)

	var task := Label.new()
	task.text = "FITAS   ·   LEIA-ME.txt   ·   PLAYER"
	task.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	task.add_theme_font_override("font", UiFonts.mono())
	task.add_theme_font_size_override("font_size", 14)
	task.add_theme_color_override("font_color", Color(0.66, 0.74, 0.62))
	row.add_child(task)

	var stamp := Label.new()
	stamp.text = "4º ANDAR  //  LABIRINTO"
	stamp.add_theme_font_override("font", UiFonts.mono())
	stamp.add_theme_font_size_override("font_size", 14)
	stamp.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(stamp)


func _build_taskbar() -> void:
	var bar := Panel.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -46
	bar.offset_bottom = 0
	bar.add_theme_stylebox_override("panel", _flat(Color(0.008, 0.016, 0.014, 0.98), Color(0.28, 0.40, 0.33, 0.65), 1))
	bar.z_index = 6
	_screen.add_child(bar)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 5)
	bar.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	margin.add_child(row)

	var start_menu := PopupMenu.new()
	for entry in [["FITAS", 0], ["LEIA-ME.txt", 1], ["SISTEMA", 2], ["DESLIGAR", 3]]:
		start_menu.add_item(str(entry[0]), int(entry[1]))
	start_menu.id_pressed.connect(_on_start_menu)
	_screen.add_child(start_menu)

	var start := Button.new()
	start.text = "◈  INICIAR"
	start.custom_minimum_size = Vector2(118, 32)
	start.add_theme_font_override("font", UiFonts.mono())
	start.add_theme_font_size_override("font_size", 14)
	start.add_theme_color_override("font_color", Color(0.84, 0.95, 0.84))
	start.add_theme_color_override("font_hover_color", ArchiveTokens.AMBER)
	start.add_theme_stylebox_override("normal", _flat(Color(0.05, 0.10, 0.08, 0.9), Color(0.30, 0.45, 0.35, 0.8), 1))
	start.add_theme_stylebox_override("hover", _flat(Color(0.08, 0.14, 0.10, 1.0), ArchiveTokens.AMBER, 1))
	start.pressed.connect(func() -> void:
		var screen_size := get_viewport().get_visible_rect().size
		start_menu.position = Vector2i(10, maxi(0, int(screen_size.y) - 220))
		start_menu.popup())
	row.add_child(start)

	for spec in [["FITAS", _open_fitas], ["LEIA-ME", _open_leia], ["PLAYER", _open_player], ["SISTEMA", _open_settings]]:
		var b := Button.new()
		b.text = str(spec[0])
		b.custom_minimum_size = Vector2(92, 32)
		b.add_theme_font_override("font", UiFonts.mono())
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_color", Color(0.68, 0.79, 0.69))
		b.add_theme_color_override("font_hover_color", ArchiveTokens.AMBER)
		b.add_theme_stylebox_override("normal", _flat(Color(0.02, 0.045, 0.038, 0.75), Color(0.20, 0.30, 0.24, 0.45), 1))
		b.add_theme_stylebox_override("hover", _flat(Color(0.06, 0.10, 0.07, 0.95), ArchiveTokens.AMBER, 1))
		b.pressed.connect(spec[1])
		row.add_child(b)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(spacer)

	var tray := Label.new()
	tray.text = "⊘ SEM REDE"
	tray.add_theme_font_override("font", UiFonts.mono())
	tray.add_theme_font_size_override("font_size", 13)
	tray.add_theme_color_override("font_color", Color(0.52, 0.62, 0.52))
	tray.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(tray)


func _on_start_menu(id: int) -> void:
	match id:
		0:
			_open_fitas()
		1:
			_open_leia()
		2:
			_open_settings()
		3:
			_power_off()


func _build_leia() -> void:
	_leia_window = _window("LEIA-ME.txt", Vector2(840, 600), func() -> void:
		_leia_open = false
		_leia_window.visible = false
		_status.text = "LEIA-ME FECHADO  ·  FITAS DISPONÍVEIS")
	_screen.add_child(_leia_window)
	_place_window(_leia_window, Vector2(840, 600))
	# v5: o LEIA-ME não é janela — é o painel de leitura à direita, sem caixa,
	# sem barra de título e sem × (mockup 10-desktop-kali-os); o rótulo
	# "leia-me.txt" em mono 15 DIM aparece acima do corpo em itálico 34.
	_leia_window.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var lroot: Node = _leia_window.get_node_or_null("Root")
	if lroot != null:
		for ch in lroot.get_children():
			if ch.name != "Content" and ch is Control:
				(ch as Control).visible = false
		var lcm: Node = lroot.get_node_or_null("Content")
		if lcm is MarginContainer:
			(lcm as MarginContainer).add_theme_constant_override("margin_left", 0)
			(lcm as MarginContainer).add_theme_constant_override("margin_right", 0)
			(lcm as MarginContainer).add_theme_constant_override("margin_top", 0)
			(lcm as MarginContainer).add_theme_constant_override("margin_bottom", 0)
	var lvs := Vector2(1920.0, 1080.0)
	if _screen.size.x > 0.0 and _screen.size.y > 0.0:
		lvs = _screen.size
	var lw := minf(820.0, lvs.x - lvs.x * 0.333 - 96.0)
	var lh := minf(760.0, lvs.y - lvs.y * 0.175 - 118.0)
	_leia_window.custom_minimum_size = Vector2(lw, lh)
	_leia_window.position = Vector2(lvs.x * 0.333, lvs.y * 0.175)
	_leia_window.size = Vector2(lw, lh)

	var body_vbox := _body(_leia_window)
	var fname := Label.new()
	fname.text = "leia-me.txt"
	fname.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fname.add_theme_font_override("font", UiFonts.mono())
	fname.add_theme_font_size_override("font_size", 15)
	fname.add_theme_color_override("font_color", HorrorUI.DIM)
	body_vbox.add_child(fname)
	var fgap := Control.new()
	fgap.custom_minimum_size.y = 18
	fgap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body_vbox.add_child(fgap)
	var body := Label.new()
	body.text = LEIA_ME
	# carta longa (≈1.300 caracteres): itálico 20 para caber inteira no painel
	# com a assinatura — o mockup usa 34 num trecho curto ilustrativo.
	body.add_theme_font_override("font", HorrorUI.font_italic())
	body.add_theme_font_size_override("font_size", 20)
	body.add_theme_color_override("font_color", Color(HorrorUI.INK, 0.88))
	body.add_theme_constant_override("line_spacing", 8)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_vbox.add_child(body)

	var hint := Label.new()
	hint.text = "— K."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_override("font", UiFonts.mono())
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", HorrorUI.FAINT)
	body_vbox.add_child(hint)


func _build_fitas() -> void:
	_fitas_window = _window("FITAS", Vector2(720, 580), func() -> void:
		_fitas_open = false
		_fitas_window.visible = false)
	_screen.add_child(_fitas_window)
	_place_window(_fitas_window, Vector2(720, 580))
	_fitas_window.visible = false

	var body_vbox := _body(_fitas_window)
	_fitas_intro = Label.new()
	_fitas_intro.text = "3 ARQUIVOS  ·  1 BLOQUEADO  ·  1 EM GRAVAÇÃO"
	_fitas_intro.add_theme_font_override("font", UiFonts.mono())
	_fitas_intro.add_theme_font_size_override("font_size", 15)
	_fitas_intro.add_theme_color_override("font_color", HorrorUI.DIM)
	body_vbox.add_child(_fitas_intro)

	for i in range(3):
		var b := Button.new()
		b.custom_minimum_size = Vector2(650, 58)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_override("font", UiFonts.mono())
		b.add_theme_font_size_override("font_size", 15)
		# v5: linhas sem caixa (como lista de arquivos); foco = borda sangue 1 px
		b.add_theme_stylebox_override("normal", _flat(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0))
		b.add_theme_stylebox_override("hover", _flat(Color(0.93, 0.89, 0.84, 0.06), Color(0.0, 0.0, 0.0, 0.0), 0))
		b.add_theme_stylebox_override("focus", _flat(Color(0.93, 0.89, 0.84, 0.08), HorrorUI.BLOOD, 1))
		b.pressed.connect(_on_tape_pressed.bind(i))
		body_vbox.add_child(b)
		_tape_rows.append(b)
	_build_rewind_section(body_vbox)
	_update_tape_rows()


func _build_rewind_section(parent: VBoxContainer) -> void:
	var sep := ColorRect.new()
	sep.custom_minimum_size.y = 1
	sep.color = Color(HorrorUI.INK, 0.14)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(sep)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	parent.add_child(head)

	var glyph := RewindGlyph.new()
	glyph.custom_minimum_size = Vector2(26, 15)
	glyph.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(glyph)

	var title := Label.new()
	title.text = "REBOBINAR"
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", HorrorUI.DIM)
	head.add_child(title)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(spacer)

	var hint := Label.new()
	hint.text = "[↑↓] SELECIONA  ·  [ENTER] REBOBINAR"
	hint.add_theme_font_override("font", UiFonts.mono())
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.34, 0.30, 0.22))
	head.add_child(hint)

	_rewind_scroll = ScrollContainer.new()
	_rewind_scroll.custom_minimum_size = Vector2(0, 176)
	_rewind_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rewind_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rewind_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(_rewind_scroll)

	var vsb := _rewind_scroll.get_v_scroll_bar()
	if vsb != null:
		vsb.custom_minimum_size.x = 10
		_style_scrollbar_part(vsb, "scroll", Color(0.10, 0.10, 0.08, 0.22))
		_style_scrollbar_part(vsb, "grabber", Color(0.30, 0.32, 0.26, 0.85))
		_style_scrollbar_part(vsb, "grabber_highlight", ArchiveTokens.AMBER)
		_style_scrollbar_part(vsb, "grabber_pressed", ArchiveTokens.RECORD)

	_rewind_list = VBoxContainer.new()
	_rewind_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rewind_list.add_theme_constant_override("separation", 4)
	_rewind_scroll.add_child(_rewind_list)

	_refresh_rewind_rows()


func _build_settings() -> void:
	_settings_window = _window("SISTEMA > CONFIGURAÇÕES", Vector2(760, 600), func() -> void:
		_settings_open = false
		_settings_window.visible = false)
	_screen.add_child(_settings_window)
	_place_window(_settings_window, Vector2(760, 600))
	_settings_window.visible = false

	var body_vbox := _body(_settings_window)
	_slider_row(body_vbox, "VOLUME GERAL", float(Game.settings.get("master", 0.85)), func(v: float) -> void:
		Game.settings["master"] = v
		Game.apply_settings()
		Game.save_settings())
	_slider_row(body_vbox, "MÚSICA", float(Game.settings.get("music", 0.65)), func(v: float) -> void:
		Game.settings["music"] = v
		Game.apply_settings()
		Game.save_settings())
	_slider_row(body_vbox, "INTENSIDADE VHS", float(Game.settings.get("vhs_intensity", 1.0)), func(v: float) -> void:
		Game.settings["vhs_intensity"] = v
		Game.save_settings())
	_toggle_row(body_vbox, "LEGENDAS", bool(Game.settings.get("subtitles", true)), func(on: bool) -> void:
		Game.settings["subtitles"] = on
		Game.save_settings())
	_toggle_row(body_vbox, "FOTOSSENSIBILIDADE", bool(Game.settings.get("photosensitivity", false)), func(on: bool) -> void:
		Game.settings["photosensitivity"] = on
		Game.save_settings())

	var quit := Button.new()
	quit.text = "SAIR DO JOGO"
	quit.custom_minimum_size = Vector2(220, 38)
	quit.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	quit.add_theme_font_override("font", UiFonts.mono())
	quit.add_theme_font_size_override("font_size", 14)
	quit.add_theme_color_override("font_color", Color(0.20, 0.18, 0.13))
	quit.add_theme_color_override("font_hover_color", Color(0.10, 0.08, 0.04))
	quit.add_theme_stylebox_override("normal", _flat(Color(0.86, 0.82, 0.70, 1.0), Color(0.30, 0.34, 0.26, 1.0), 1))
	quit.add_theme_stylebox_override("hover", _flat(Color(0.93, 0.88, 0.74, 1.0), ArchiveTokens.AMBER, 1))
	quit.pressed.connect(func() -> void: quit_requested.emit())
	body_vbox.add_child(quit)

	var note := Label.new()
	note.text = "A gravação da FITA_03 continua em segundo plano.\nA bateria cai enquanto a tela está ligada."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_override("font", UiFonts.mono())
	note.add_theme_font_size_override("font_size", 14)
	note.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	body_vbox.add_child(note)


func _build_status() -> void:
	_status = Label.new()
	_status.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_status.offset_left = 96
	_status.offset_right = -96
	_status.offset_top = -86
	_status.offset_bottom = -62
	_status.add_theme_font_override("font", UiFonts.mono())
	_status.add_theme_font_size_override("font_size", 15)
	_status.add_theme_color_override("font_color", HorrorUI.DIM)
	_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(_status)
	_status.text = "LEIA-ME ABERTO  ·  [ESC] FECHA"
	# v5: o mockup 10 não tem linha de status; o texto continua atualizado
	# para QA/feedback interno, mas invisível (a barra de tarefas é o rodapé).
	_status.visible = false

	_file_size_label = Label.new()
	_file_size_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_file_size_label.offset_left = -360
	_file_size_label.offset_top = -198
	_file_size_label.offset_right = -76
	_file_size_label.add_theme_font_override("font", UiFonts.mono())
	_file_size_label.add_theme_font_size_override("font_size", 14)
	_file_size_label.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	_file_size_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_file_size_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_file_size_label.visible = false
	_screen.add_child(_file_size_label)


func _build_off_overlay() -> void:
	_off_overlay = ColorRect.new()
	_off_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_off_overlay.color = Color(0, 0, 0, 0)
	_off_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_off_overlay.visible = false
	_root.add_child(_off_overlay)
	_off_hint = Label.new()
	_off_hint.text = "A TELA APAGOU.\n\nALGO SE MOVE FORA DO CÍRCULO DE LUZ.\n\nCLIQUE PARA ACENDER."
	_off_hint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_off_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_off_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_off_hint.add_theme_font_override("font", UiFonts.mono())
	_off_hint.add_theme_font_size_override("font_size", 14)
	_off_hint.add_theme_color_override("font_color", Color(0.54, 0.10, 0.08))
	_off_hint.visible = false
	_root.add_child(_off_hint)
	_off_overlay.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			_wake_screen())


func _v5_file_button(label_text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = label_text
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size = Vector2(0, 32)
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, empty)
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", HorrorUI.INK)
	b.add_theme_color_override("font_hover_color", HorrorUI.BLOOD)
	b.add_theme_color_override("font_pressed_color", HorrorUI.BLOOD)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(on_press)
	return b


func _build_v5_shell() -> void:
	# coluna esquerda (x 96, top 120): arquivos, mono 20; sub mono 15 (46 px entre
	# entradas), como no mockup 10-desktop-kali-os.
	var lm := MarginContainer.new()
	lm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lm.add_theme_constant_override("margin_left", 96)
	lm.add_theme_constant_override("margin_right", 1460)
	lm.add_theme_constant_override("margin_top", 108)
	lm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(lm)
	_v5_list = VBoxContainer.new()
	_v5_list.add_theme_constant_override("separation", 46)
	_v5_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lm.add_child(_v5_list)
	var entries := [
		["FITA_01", "fita01", _on_tape_pressed.bind(0)],
		["FITA_02", "fita02", _on_tape_pressed.bind(1)],
		["FITA_03", "fita03", _on_tape_pressed.bind(2)],
		["LEIA-ME.txt", "leia", _open_leia],
	]
	for e in entries:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_v5_list.add_child(col)
		col.add_child(_v5_file_button(str(e[0]), e[2]))
		var sub := Label.new()
		sub.text = ""
		sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sub.add_theme_font_override("font", UiFonts.mono())
		sub.add_theme_font_size_override("font_size", 15)
		sub.add_theme_color_override("font_color", HorrorUI.DIM)
		col.add_child(sub)
		_v5_subs[str(e[1])] = sub

	# barra de tarefas de 48 px (borda superior 1 px a 14 %)
	_v5_taskbar = PanelContainer.new()
	_v5_taskbar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_v5_taskbar.offset_top = -48
	_v5_taskbar.offset_bottom = 0
	_v5_taskbar.offset_left = 0
	_v5_taskbar.offset_right = 0
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.0, 0.0, 0.0, 0.30)
	st.border_color = Color(HorrorUI.INK, 0.14)
	st.border_width_top = 1
	st.content_margin_left = 96
	st.content_margin_right = 96
	_v5_taskbar.add_theme_stylebox_override("panel", st)
	_screen.add_child(_v5_taskbar)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 40)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_v5_taskbar.add_child(bar)
	var brand := Label.new()
	brand.text = "KALI-OS"
	brand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brand.add_theme_font_override("font", UiFonts.mono())
	brand.add_theme_font_size_override("font_size", 15)
	brand.add_theme_color_override("font_color", HorrorUI.INK)
	bar.add_child(brand)
	for item in [["arquivos", _open_fitas], ["opções", _open_settings]]:
		var tb := Button.new()
		tb.text = str(item[0])
		tb.focus_mode = Control.FOCUS_NONE
		var e2 := StyleBoxEmpty.new()
		for stn in ["normal", "hover", "pressed", "focus"]:
			tb.add_theme_stylebox_override(stn, e2)
		tb.add_theme_font_override("font", UiFonts.mono())
		tb.add_theme_font_size_override("font_size", 15)
		tb.add_theme_color_override("font_color", HorrorUI.DIM)
		tb.add_theme_color_override("font_hover_color", HorrorUI.INK)
		tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tb.pressed.connect(item[1])
		bar.add_child(tb)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(sp)
	var user := Label.new()
	user.text = "eris"
	user.mouse_filter = Control.MOUSE_FILTER_IGNORE
	user.add_theme_font_override("font", UiFonts.mono())
	user.add_theme_font_size_override("font_size", 15)
	user.add_theme_color_override("font_color", HorrorUI.DIM)
	bar.add_child(user)
	_v5_bat = Label.new()
	_v5_bat.text = "89%"
	_v5_bat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_v5_bat.add_theme_font_override("font", UiFonts.mono())
	_v5_bat.add_theme_font_size_override("font_size", 15)
	_v5_bat.add_theme_color_override("font_color", HorrorUI.BLOOD)
	bar.add_child(_v5_bat)
	var clock := Label.new()
	clock.text = "03:13"
	clock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clock.add_theme_font_override("font", UiFonts.mono())
	clock.add_theme_font_size_override("font_size", 15)
	clock.add_theme_color_override("font_color", HorrorUI.DIM)
	bar.add_child(clock)
	_refresh_v5_shell()


func _refresh_v5_shell() -> void:
	if _v5_taskbar == null:
		return
	_v5_bat.text = "%d%%" % int(round(clampf(_battery, 0.0, 100.0)))
	if _v5_subs.is_empty():
		return
	var s1: Label = _v5_subs.get("fita01")
	if s1 != null:
		s1.text = "vista" if _tape01_done else ""
		s1.add_theme_color_override("font_color", HorrorUI.DIM)
	var s2: Label = _v5_subs.get("fita02")
	if s2 != null:
		s2.text = "aberta" if _tape02_unlocked else "lacrada"
		s2.add_theme_color_override("font_color", HorrorUI.DIM)
	var s3: Label = _v5_subs.get("fita03")
	if s3 != null:
		s3.text = "● gravando"
		s3.add_theme_color_override("font_color", HorrorUI.BLOOD)


func _window(title: String, size: Vector2, close_cb: Callable) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = size
	panel.add_theme_stylebox_override("panel", _window_style())
	panel.z_index = 5

	var root := VBoxContainer.new()
	root.name = "Root"
	root.add_theme_constant_override("separation", 0)
	panel.add_child(root)

	var head_panel := PanelContainer.new()
	head_panel.custom_minimum_size.y = 40
	head_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	head_panel.add_theme_stylebox_override("panel", _flat(Color(0.0, 0.0, 0.0, 0.32), Color(HorrorUI.INK, 0.10), 0))
	root.add_child(head_panel)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_panel.add_child(head)

	var t := Label.new()
	t.text = title.to_lower()
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_theme_font_override("font", UiFonts.mono())
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", HorrorUI.DIM)
	head.add_child(t)

	var close := Button.new()
	close.text = "×"
	close.custom_minimum_size = Vector2(36, 36)
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	close.add_theme_font_override("font", UiFonts.mono())
	close.add_theme_font_size_override("font_size", 22)
	close.add_theme_color_override("font_color", HorrorUI.INK)
	close.pressed.connect(close_cb)
	head.add_child(close)

	var margin := MarginContainer.new()
	margin.name = "Content"
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	root.add_child(margin)

	var body := VBoxContainer.new()
	body.name = "Body"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	margin.add_child(body)

	# Arrastar pela barra de título; a janela fica contida na tela do laptop.
	var drag := {"on": false}
	head_panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			drag["on"] = (ev as InputEventMouseButton).pressed
		elif ev is InputEventMouseMotion and bool(drag["on"]):
			var screen_size := _screen.size
			if screen_size.x <= 0.0 or screen_size.y <= 0.0:
				screen_size = Vector2(1920, 1080)
			var target := panel.position + (ev as InputEventMouseMotion).relative
			target.x = clampf(target.x, 40.0, maxf(40.0, screen_size.x - panel.size.x - 40.0))
			target.y = clampf(target.y, 40.0, maxf(40.0, screen_size.y - panel.size.y - 40.0))
			panel.position = target)
	return panel


func _place_window(panel: Control, size: Vector2) -> void:
	# v5: a janela vira o painel de leitura à direita (x ≈ 640, top ≈ 170 no
	# canvas 1920×1080 do mockup; nunca cobre a lista de arquivos da esquerda).
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	var vp := Vector2(1920.0, 1080.0)
	if _screen != null and _screen.size.x > 0.0 and _screen.size.y > 0.0:
		vp = _screen.size
	var w := minf(size.x, maxf(480.0, vp.x - vp.x * 0.333 - 96.0))
	var h := minf(size.y, maxf(340.0, vp.y - vp.y * 0.16 - 150.0))
	panel.custom_minimum_size = Vector2(w, h)
	panel.position = Vector2(vp.x * 0.333, vp.y * 0.16)
	panel.size = Vector2(w, h)


func _body(panel: PanelContainer) -> VBoxContainer:
	return panel.find_child("Body", true, false) as VBoxContainer


func _window_style() -> StyleBoxFlat:
	# v5: painel escuro azul-noite translúcido, borda 1 px a 14 % (faint)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012, 0.016, 0.026, 0.97)
	style.border_color = Color(HorrorUI.INK, 0.14)
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.5)
	style.shadow_size = 24
	return style


func debug_open(window_name: String) -> void:
	match window_name:
		"leia":
			_open_leia()
		"fitas":
			_open_fitas()
		"settings":
			_open_settings()


func _open_leia() -> void:
	_leia_open = true
	_leia_window.visible = true
	_status.text = "LEIA-ME.txt  ·  [ESC] FECHA"


func _open_fitas() -> void:
	_fitas_open = true
	_fitas_window.visible = true
	if not _tape01_done and bool(Game.get_flag("tape01_done", false)):
		_tape01_done = true
	_tape02_unlocked = bool(Game.get_flag("tape_oribela_unlocked", false))
	_update_tape_rows()
	_refresh_rewind_rows()
	_status.text = "FITAS  ·  SELECIONE UM ARQUIVO"


func _open_player() -> void:
	_status.text = "PLAYER DE MÍDIA  ·  NENHUM ARQUIVO ABERTO"


func show_epilogue() -> void:
	_tape01_done = true
	_battery = 9.0
	_update_tape_rows()
	_open_fitas()
	_status.text = "FITA_01 — VISTO  ·  FITA_02 — PROTEGIDA POR SENHA  ·  A BATERIA CAIU"
	_toast("O arquivo terminou. A FITA_02 está protegida por senha.")


func _open_settings() -> void:
	_settings_open = true
	_settings_window.visible = true
	_status.text = "SISTEMA  ·  CONFIGURAÇÕES"


func _on_tape_pressed(index: int) -> void:
	if index == 0:
		if _tape01_done:
			_status.text = "FITA_01 — CARLITO PASCOAL  ·  VISTO"
		tape_selected.emit(1)
		return
	if index == 1:
		if not _tape01_done:
			_toast("O arquivo está bloqueado até a FITA_01 terminar.")
			return
		if not _tape02_unlocked:
			_open_password_prompt()
			return
		_toast("FITA_02 — ORIBELA NARCISO  ·  CAPÍTULO 2 AINDA NÃO GRAVADO.")
		tape_selected.emit(2)
		return
	_toast("O arquivo está em uso. Não é possível reproduzir\nenquanto a gravação não terminar.")


func _update_tape_rows() -> void:
	if _tape_rows.size() < 3:
		return
	if not _tape01_done and bool(Game.get_flag("tape01_done", false)):
		_tape01_done = true
	_tape02_unlocked = bool(Game.get_flag("tape_oribela_unlocked", false))
	_tape_rows[0].text = "  ▶  FITA_01 — CARLITO PASCOAL             " + ("[VISTO]" if _tape01_done else "[ABRIR]")
	_tape_rows[0].add_theme_color_override("font_color", HorrorUI.INK)
	if _tape02_unlocked:
		_tape_rows[1].text = "  ▶  FITA_02 — ORIBELA NARCISO            [DESBLOQUEADA]"
		_tape_rows[1].add_theme_color_override("font_color", HorrorUI.INK)
	elif _tape01_done:
		_tape_rows[1].text = "  ▣  FITA_02 — ORIBELA NARCISO            [SENHA]"
		_tape_rows[1].add_theme_color_override("font_color", HorrorUI.DIM)
	else:
		_tape_rows[1].text = "  ▣  FITA_02 — ORIBELA NARCISO            [BLOQUEADA]"
		_tape_rows[1].add_theme_color_override("font_color", HorrorUI.OFF)
	_tape_rows[2].text = "  ●  FITA_03 — DR. MINERVA             [GRAVANDO]  " + "%.1f MB" % _file_size
	_tape_rows[2].add_theme_color_override("font_color", HorrorUI.BLOOD)
	if _fitas_intro != null:
		var intro := "3 ARQUIVOS  ·  2 DISPONÍVEIS  ·  1 EM GRAVAÇÃO" if _tape02_unlocked else "3 ARQUIVOS  ·  1 BLOQUEADO  ·  1 EM GRAVAÇÃO"
		if _fitas_intro.text != intro:
			_fitas_intro.text = intro


func _open_password_prompt() -> void:
	if _pw_overlay == null or _pw_field == null:
		return
	_pw_open = true
	_pw_field.text = ""
	_pw_error.visible = false
	_pw_overlay.visible = true
	_status.text = "FITA PROTEGIDA  ·  DIGITE A SENHA PARA ABRIR A FITA_02"
	_pw_field.call_deferred("grab_focus")


func _close_password_prompt() -> void:
	if not _pw_open:
		return
	_pw_open = false
	_pw_overlay.visible = false
	if _pw_field != null:
		_pw_field.text = ""
		_pw_field.release_focus()
	if _pw_error != null:
		_pw_error.visible = false
	if _fitas_open:
		_status.text = "FITAS  ·  SELECIONE UM ARQUIVO"


func _on_password_submitted(text: String) -> void:
	_apply_password(text)


func _submit_password() -> void:
	_apply_password(_pw_field.text if _pw_field != null else "")


func _apply_password(raw: String) -> void:
	if not _pw_open or _pw_field == null:
		return
	var attempt := raw.strip_edges().to_lower()
	if attempt == ORIBELA_PASSWORD:
		_unlock_tape02()
		return
	_pw_error.text = "SENHA INCORRETA"
	_pw_error.visible = true
	_pw_field.text = ""
	_pw_field.grab_focus()


func _unlock_tape02() -> void:
	_pw_open = false
	_pw_overlay.visible = false
	_pw_field.text = ""
	_pw_field.release_focus()
	_pw_error.visible = false
	_tape02_unlocked = true
	Game.set_flag("tape_oribela_unlocked", true)
	_update_tape_rows()
	_toast("FITA_02 — ORIBELA NARCISO  ·  DESBLOQUEADA")


func _refresh_rewind_rows() -> void:
	if _rewind_list == null:
		return
	for child in _rewind_list.get_children():
		_rewind_list.remove_child(child)
		child.queue_free()
	_rewind_buttons.clear()
	_rewind_focus = -1
	var saves: Array = Game.get_run_saves()
	if saves.is_empty():
		var empty := Label.new()
		empty.text = "NENHUM PONTO DE REBOBINAR AINDA — O JOGO SALVA AO CONCLUIR OBJETIVOS"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty.custom_minimum_size = Vector2(0, 64)
		empty.add_theme_font_override("font", UiFonts.mono())
		empty.add_theme_font_size_override("font_size", 13)
		empty.add_theme_color_override("font_color", Color(0.34, 0.30, 0.22))
		_rewind_list.add_child(empty)
		return
	for i in range(saves.size()):
		var entry: Variant = saves[i]
		if not (entry is Dictionary):
			continue
		var d: Dictionary = entry
		var save_index := int(d.get("index", i))
		var label := str(d.get("label", "OBJETIVO CONCLUÍDO")).strip_edges()
		if label == "":
			label = "OBJETIVO CONCLUÍDO"
		var objective := str(d.get("objective", "")).strip_edges()
		var playtime := float(d.get("playtime", 0.0))
		var line := "  ◀◀ %02d — %s" % [i + 1, label]
		if objective != "":
			line += "  ·  " + objective
		line += "  (%s)" % _format_playtime(playtime)

		var b := Button.new()
		b.text = line
		b.tooltip_text = "%s\nREBOBINAR PARA ESTE PONTO  (%s)" % [line.strip_edges(), _format_playtime(playtime)]
		b.custom_minimum_size = Vector2(0, 34)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.add_theme_font_override("font", UiFonts.mono())
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_color", ArchiveTokens.BONE)
		b.add_theme_color_override("font_hover_color", ArchiveTokens.AMBER)
		b.add_theme_color_override("font_pressed_color", ArchiveTokens.BONE)
		b.add_theme_color_override("font_focus_color", ArchiveTokens.BONE)
		b.add_theme_stylebox_override("normal", _flat(Color(0.02, 0.035, 0.030, 0.55), Color(0.23, 0.30, 0.25, 0.5), 0))
		b.add_theme_stylebox_override("hover", _flat(Color(0.05, 0.09, 0.07, 0.9), ArchiveTokens.AMBER, 1))
		b.add_theme_stylebox_override("pressed", _flat(Color(0.16, 0.05, 0.03, 0.9), ArchiveTokens.RECORD, 1))
		b.add_theme_stylebox_override("focus", _flat(Color(0.05, 0.09, 0.07, 0.9), ArchiveTokens.RECORD, 2))
		var pos := _rewind_buttons.size()
		b.pressed.connect(_on_rewind_pressed.bind(save_index))
		b.focus_entered.connect(_on_rewind_focus.bind(pos))
		_rewind_list.add_child(b)
		_rewind_buttons.append(b)


func _on_rewind_focus(pos: int) -> void:
	_rewind_focus = pos


func _move_rewind_focus(step: int) -> void:
	if _rewind_buttons.is_empty():
		return
	var pos := _rewind_focus
	if pos < 0 or pos >= _rewind_buttons.size():
		pos = 0 if step > 0 else _rewind_buttons.size() - 1
	else:
		pos = clampi(pos + step, 0, _rewind_buttons.size() - 1)
	var b := _rewind_buttons[pos]
	if is_instance_valid(b):
		b.grab_focus()
		if _rewind_scroll != null:
			_rewind_scroll.ensure_control_visible(b)


func _on_rewind_pressed(save_index: int) -> void:
	if _pw_open:
		return
	if not Game.rewind_to_run_save(save_index):
		_toast("NÃO FOI POSSÍVEL REBOBINAR ESTE PONTO.")
		_refresh_rewind_rows()
		return
	_tape01_done = bool(Game.get_flag("tape01_done", false))
	_tape02_unlocked = bool(Game.get_flag("tape_oribela_unlocked", false))
	_update_tape_rows()
	_refresh_rewind_rows()
	_toast("RUN REBOBINADA — PONTO %02d RESTAURADO." % (save_index + 1))
	run_rewound.emit(save_index)


func _format_playtime(seconds: float) -> String:
	var total := int(maxf(0.0, seconds))
	return "%02d:%02d" % [floori(float(total) / 60.0), total % 60]


func _build_password_prompt() -> void:
	_pw_overlay = Control.new()
	_pw_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pw_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_pw_overlay.z_index = 30
	_pw_overlay.visible = false
	_root.add_child(_pw_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pw_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pw_overlay.add_child(center)

	_pw_window = _window("FITA PROTEGIDA", Vector2(560, 300), _close_password_prompt)
	center.add_child(_pw_window)

	var body := _body(_pw_window)
	var prompt := Label.new()
	prompt.text = "A FITA_02 — ORIBELA NARCISO está protegida por senha.\nDigite a senha para abrir o arquivo:"
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.add_theme_font_override("font", UiFonts.mono())
	prompt.add_theme_font_size_override("font_size", 14)
	prompt.add_theme_color_override("font_color", Color(0.18, 0.18, 0.14))
	body.add_child(prompt)

	_pw_field = LineEdit.new()
	_pw_field.custom_minimum_size.y = 42
	_pw_field.placeholder_text = "DIGITE A SENHA"
	_pw_field.max_length = 64
	_pw_field.add_theme_font_override("font", UiFonts.mono())
	_pw_field.add_theme_font_size_override("font_size", 18)
	_pw_field.text_submitted.connect(_on_password_submitted)
	body.add_child(_pw_field)

	_pw_error = Label.new()
	_pw_error.text = "SENHA INCORRETA"
	_pw_error.custom_minimum_size.y = 20
	_pw_error.add_theme_font_override("font", UiFonts.mono())
	_pw_error.add_theme_font_size_override("font_size", 14)
	_pw_error.add_theme_color_override("font_color", ArchiveTokens.RECORD)
	_pw_error.visible = false
	body.add_child(_pw_error)

	var hint := Label.new()
	hint.text = "[ENTER] CONFIRMAR  ·  [ESC] CANCELAR"
	hint.add_theme_font_override("font", UiFonts.mono())
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.34, 0.30, 0.22))
	body.add_child(hint)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	body.add_child(actions)
	actions.add_child(_dialog_button("CONFIRMAR", _submit_password))
	actions.add_child(_dialog_button("CANCELAR", _close_password_prompt))

	_pw_overlay.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			if _pw_field != null:
				_pw_field.grab_focus())


func _dialog_button(label: String, action: Callable) -> Button:
	var btn := Button.new()
	btn.text = label
	btn.custom_minimum_size = Vector2(150, 34)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", UiFonts.mono())
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color(0.20, 0.18, 0.13))
	btn.add_theme_color_override("font_hover_color", Color(0.10, 0.08, 0.04))
	btn.add_theme_stylebox_override("normal", _flat(Color(0.86, 0.82, 0.70, 1.0), Color(0.30, 0.34, 0.26, 1.0), 1))
	btn.add_theme_stylebox_override("hover", _flat(Color(0.93, 0.88, 0.74, 1.0), ArchiveTokens.AMBER, 1))
	btn.add_theme_stylebox_override("pressed", _flat(Color(0.93, 0.88, 0.74, 1.0), ArchiveTokens.RECORD, 1))
	btn.pressed.connect(action)
	return btn


func _style_scrollbar_part(bar: VScrollBar, part: String, color: Color) -> void:
	var sb := _flat(color, Color(0, 0, 0, 0), 0)
	sb.content_margin_left = 2
	sb.content_margin_right = 2
	bar.add_theme_stylebox_override(part, sb)


func _power_off() -> void:
	_screen_off = true
	_off_overlay.visible = true
	_off_hint.visible = true
	_off_overlay.color = Color(0, 0, 0, 1)
	_off_hint.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_off_hint, "modulate:a", 1.0, 0.8)
	Audio.play_sfx("switch", -16.0)


func _wake_screen() -> void:
	if not _screen_off:
		return
	_screen_off = false
	_off_hint.visible = false
	_off_overlay.visible = false
	_status.text = "SISTEMA REINICIADO  ·  A BATERIA CAIU"
	_battery = maxf(3.0, _battery - 0.4)
	Audio.play_sfx("switch", -16.0)


func _toast(text: String) -> void:
	_toast_text = text
	_toast_timer = 3.2
	_status.text = text


func _slider_row(parent: VBoxContainer, label_text: String, value: float, cb: Callable) -> void:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	parent.add_child(line)
	var l := Label.new()
	l.text = label_text
	l.custom_minimum_size.x = 220
	l.add_theme_font_override("font", UiFonts.mono())
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Color(0.18, 0.18, 0.14))
	line.add_child(l)
	var s := HSlider.new()
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.custom_minimum_size.y = 18
	s.min_value = 0
	s.max_value = 100
	s.step = 1
	s.value = value * 100.0
	s.value_changed.connect(func(v: float) -> void: cb.call(v / 100.0))
	line.add_child(s)


func _toggle_row(parent: VBoxContainer, label_text: String, on: bool, cb: Callable) -> void:
	var b := Button.new()
	var state := {"on": on}
	b.text = ("[X] " if on else "[ ] ") + label_text
	b.custom_minimum_size = Vector2(360, 28)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", Color(0.18, 0.18, 0.14))
	b.pressed.connect(func() -> void:
		state["on"] = not bool(state["on"])
		b.text = ("[X] " if bool(state["on"]) else "[ ] ") + label_text
		cb.call(bool(state["on"])))
	parent.add_child(b)


func _special() -> Font:
	var path := "res://assets/fonts/SpecialElite-Regular.ttf"
	if ResourceLoader.exists(path):
		return load(path)
	return UiFonts.serif()


func _flat(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	return s


## U6: camada OSD de camcorder por cima do desktop (doc v3 "desktop filmado"):
## `● REC <tempo>`, bateria `[###-] nn%`, data âmbar e `TELA: KALI-OS`, mais
## scanlines/vinheta CRT leves. Só visual — a lógica de FITAS/senha/rebobinar
## continua intacta.
func _build_osd() -> void:
	# Tudo dentro do `_root` (mesmo canvas 210 do desktop): herda o visible do
	# desktop — CanvasLayers filhas não herdavam e o OSD ficava sobre o jogo.
	_crt = _CrtScan.new()
	_crt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_crt)
	_osd_root = Control.new()
	_osd_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_osd_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_osd_root)
	_osd_margin = MarginContainer.new()
	_osd_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_osd_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_osd_root.add_child(_osd_margin)
	_apply_osd_scale()
	if not Game.settings_changed.is_connected(_apply_osd_scale):
		Game.settings_changed.connect(_apply_osd_scale)
	var m := _osd_margin
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(col)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	_osd_rec = FoundFootageUI.osd_label("● REC", 22, FoundFootageUI.REC_RED)
	top.add_child(_osd_rec)
	_osd_clock = FoundFootageUI.osd_label("0:00:00", 22, FoundFootageUI.OSD_WHITE)
	top.add_child(_osd_clock)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(sp)
	var tr := VBoxContainer.new()
	tr.add_theme_constant_override("separation", 0)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(tr)
	_osd_bat = FoundFootageUI.osd_label("BAT [####-]", 20, FoundFootageUI.LCD_OSD)
	_osd_bat.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr.add_child(_osd_bat)
	_osd_date = FoundFootageUI.osd_label("17/12/5912  03:13", 20, FoundFootageUI.DATE_AMBER)
	_osd_date.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr.add_child(_osd_date)

	var mid := Control.new()
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(mid)

	var foot := HBoxContainer.new()
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	var fsp := Control.new()
	fsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fsp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(fsp)
	_osd_src = FoundFootageUI.osd_label("TELA: KALI-OS", 18, FoundFootageUI.LCD_OSD)
	foot.add_child(_osd_src)


func _apply_osd_scale() -> void:
	if _osd_margin == null:
		return
	var os := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	_osd_margin.add_theme_constant_override("margin_left", int(26.0 * os))
	_osd_margin.add_theme_constant_override("margin_right", int(26.0 * os))
	_osd_margin.add_theme_constant_override("margin_top", int(12.0 * os))
	_osd_margin.add_theme_constant_override("margin_bottom", int(10.0 * os))


func _osd_tick(delta: float) -> void:
	if _osd_root == null:
		return
	_osd_t += delta
	if _osd_rec != null:
		_osd_rec.modulate.a = 1.0 if FoundFootageUI.blink() else 0.35
	if _osd_clock != null and _osd_t >= 0.25:
		_osd_t = 0.0
		var t := Game.playtime_text()
		_osd_clock.text = ("0:" + t) if t.length() <= 5 else t
	if _osd_bat != null:
		var n := clampi(int(ceil(_battery / 20.0)), 0, 5)
		_osd_bat.text = "BAT [" + "#".repeat(n) + "-".repeat(5 - n) + "] %d%%" % int(round(_battery))


class _CrtScan extends Control:
	var _t := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_t += delta
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w <= 0.0 or h <= 0.0:
			return
		# scanlines leves (3 px) + faixa de moiré quase imperceptível
		var y := 0.0
		while y < h:
			draw_line(Vector2(0, y), Vector2(w, y), Color(0, 0, 0, 0.08), 1.0)
			y += 3.0
		var my := fmod(_t * 9.0, h + 80.0) - 40.0
		draw_rect(Rect2(0, my, w, 46.0), Color(1, 1, 1, 0.025))
		# vinheta CRT discreta nas quatro bordas
		draw_rect(Rect2(0, 0, w, 28), Color(0, 0, 0, 0.30))
		draw_rect(Rect2(0, h - 30, w, 30), Color(0, 0, 0, 0.34))
		draw_rect(Rect2(0, 0, 26, h), Color(0, 0, 0, 0.26))
		draw_rect(Rect2(w - 26, 0, 26, h), Color(0, 0, 0, 0.26))


func _process(delta: float) -> void:
	_refresh_v5_shell()
	if _screen_off:
		return
	_tick += delta
	_battery = maxf(0.0, _battery - delta * 0.012)
	# topbar v3 saiu (v5): a bateria agora vive na barra de tarefas (_refresh_v5_shell)
	if _battery_label != null:
		_battery_label.text = "BAT %d%%" % int(round(_battery))
	_osd_tick(delta)
	_file_size += delta * 2.4
	_file_size_label.text = "FITA_03  GRAVANDO  ·  %.1f MB" % _file_size
	_update_tape_rows()
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			if _pw_open:
				_status.text = "FITA PROTEGIDA  ·  DIGITE A SENHA PARA ABRIR A FITA_02"
			else:
				_status.text = "FITAS  ·  SELECIONE UM ARQUIVO" if _fitas_open else "LEIA-ME ABERTO  ·  [ESC] FECHA"


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var ek := event as InputEventKey
	if ek == null or not ek.pressed or ek.echo:
		return
	var k := ek.keycode
	if _pw_open:
		# Com o modal de senha aberto, só o ESC é tratado aqui; o resto vai
		# para o LineEdit (texto, Enter, setas do cursor).
		if k == KEY_ESCAPE:
			_close_password_prompt()
			get_viewport().set_input_as_handled()
		return
	if k == KEY_ESCAPE:
		if _settings_open:
			_settings_open = false
			_settings_window.visible = false
		elif _fitas_open:
			_fitas_open = false
			_fitas_window.visible = false
		elif _leia_open:
			_leia_open = false
			_leia_window.visible = false
		get_viewport().set_input_as_handled()
		return
	if _fitas_open and not _settings_open and (k == KEY_UP or k == KEY_DOWN):
		_move_rewind_focus(1 if k == KEY_DOWN else -1)
		get_viewport().set_input_as_handled()
		return
	if k == KEY_1:
		_on_tape_pressed(0)


# ------------------------------------------------------------------ desenho

class RewindGlyph extends Control:
	## Símbolo de rebobinar desenhado (dois triângulos para a esquerda) para
	## não depender de glifo na fonte.
	var color := Color(0.20, 0.18, 0.13)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := get_rect()
		var gap := 3.0
		var tri_w := maxf(1.0, (r.size.x - gap) * 0.5)
		for i in range(2):
			var x := i * (tri_w + gap)
			draw_colored_polygon(PackedVector2Array([
				Vector2(x + tri_w, 0.0),
				Vector2(x + tri_w, r.size.y),
				Vector2(x, r.size.y * 0.5),
			]), color)


class DesktopWallpaper extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := get_rect()
		draw_rect(r, Color(0.012, 0.020, 0.018))
		# corredor de laboratório ao fundo — geometria simples, sem foto externa
		var vanishing := Vector2(r.size.x * 0.58, r.size.y * 0.42)
		for i in range(7):
			var x := r.size.x * (0.10 + i * 0.13)
			draw_line(Vector2(x, r.size.y), vanishing, Color(0.08, 0.13, 0.11, 0.55), 1.0)
			draw_line(Vector2(x, 0), vanishing, Color(0.06, 0.10, 0.09, 0.35), 1.0)
		for i in range(4):
			var y := r.size.y * (0.30 + i * 0.16)
			draw_line(Vector2(0, y), Vector2(r.size.x, y + 22), Color(0.08, 0.13, 0.11, 0.22), 1.0)
		# duas silhuetas na “foto”: Kali e Eris, sem rostos
		draw_circle(Vector2(r.size.x * 0.46, r.size.y * 0.48), 24, Color(0.08, 0.11, 0.09, 0.9))
		draw_rect(Rect2(Vector2(r.size.x * 0.46 - 38, r.size.y * 0.51), Vector2(76, 150)), Color(0.07, 0.10, 0.08, 0.9))
		draw_circle(Vector2(r.size.x * 0.53, r.size.y * 0.50), 21, Color(0.10, 0.13, 0.10, 0.9))
		draw_rect(Rect2(Vector2(r.size.x * 0.53 - 34, r.size.y * 0.53), Vector2(68, 132)), Color(0.09, 0.12, 0.09, 0.9))
		draw_string(UiFonts.mono(), Vector2(r.size.x * 0.46 - 58, r.size.y * 0.72), "KALI + ERIS  ·  4º ANDAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.45, 0.58, 0.47, 0.7))
		draw_string(UiFonts.mono(), Vector2(72, r.size.y - 124), "ARQUIVO PESSOAL  //  NÃO REDIMENSIONAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.35, 0.45, 0.37, 0.55))


class ScanlineOverlay extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := get_rect()
		var y := 0.0
		while y < r.size.y:
			draw_line(Vector2(0, y), Vector2(r.size.x, y), Color(0, 0, 0, 0.10), 1.0)
			y += 3.0
		# vinheta de tubo
		draw_rect(Rect2(Vector2.ZERO, r.size), Color(0.01, 0.02, 0.015, 0.10))
		draw_line(Vector2(0, r.size.y * 0.5), Vector2(r.size.x, r.size.y * 0.5), Color(0.6, 0.8, 0.65, 0.025), 2.0)


class LaptopBezel extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := get_rect()
		var b := 16.0
		# moldura preta do monitor
		draw_rect(Rect2(Vector2.ZERO, Vector2(r.size.x, b)), Color(0.015, 0.017, 0.015))
		draw_rect(Rect2(Vector2(0, r.size.y - b), Vector2(r.size.x, b)), Color(0.015, 0.017, 0.015))
		draw_rect(Rect2(Vector2.ZERO, Vector2(b, r.size.y)), Color(0.015, 0.017, 0.015))
		draw_rect(Rect2(Vector2(r.size.x - b, 0), Vector2(b, r.size.y)), Color(0.015, 0.017, 0.015))
		# bisel interno e parafusos
		draw_rect(Rect2(Vector2(b, b), r.size - Vector2(b * 2, b * 2)), Color(0.12, 0.12, 0.10), false, 1.0)
		draw_circle(Vector2(r.size.x * 0.5, b * 0.5), 2.2, Color(0.32, 0.10, 0.07))
		draw_circle(Vector2(b * 0.55, r.size.y - b * 0.55), 1.8, Color(0.24, 0.23, 0.19))
		draw_circle(Vector2(r.size.x - b * 0.55, r.size.y - b * 0.55), 1.8, Color(0.24, 0.23, 0.19))
		# reflexo de vidro no canto
		draw_line(Vector2(b, r.size.y * 0.16), Vector2(r.size.x * 0.16, b), Color(0.7, 0.85, 0.72, 0.035), 2.0)


class LaptopBase extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := get_rect()
		# dobradiça e espessura da base
		draw_rect(Rect2(Vector2(0, 0), Vector2(r.size.x, 18)), Color(0.020, 0.022, 0.020))
		draw_rect(Rect2(Vector2(0, 9), Vector2(r.size.x, 3)), Color(0.16, 0.15, 0.13))
		draw_rect(Rect2(Vector2(0, 18), r.size), Color(0.030, 0.032, 0.029))
		var left := r.size.x * 0.06
		var right := r.size.x * 0.94
		var top := 24.0
		var width := right - left
		# teclas em perspectiva baixa
		for row in range(3):
			for col in range(18):
				var kw := width / 20.0
				var x := left + 16 + col * kw + row * 8
				var y := top + row * 15
				if x + kw - 8 > right:
					continue
				draw_rect(Rect2(Vector2(x, y), Vector2(kw - 8, 10)), Color(0.075, 0.078, 0.068))
				draw_line(Vector2(x, y + 10), Vector2(x + kw - 8, y + 10), Color(0.012, 0.013, 0.011), 1.0)
		draw_rect(Rect2(Vector2(r.size.x * 0.35, 68), Vector2(r.size.x * 0.30, 12)), Color(0.055, 0.058, 0.050))


class LaptopDeck extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := get_rect()
		var screen := Rect2(r.size * Vector2(0.055, 0.045), r.size * Vector2(0.89, 0.84))
		# moldura do monitor
		draw_rect(screen.grow(18), Color(0.025, 0.028, 0.026))
		draw_rect(screen.grow(10), Color(0.09, 0.10, 0.09))
		draw_rect(screen.grow(4), Color(0.015, 0.018, 0.016))
		# teclado/base inclinada
		var base := Rect2(Vector2(r.size.x * 0.08, r.size.y * 0.88), Vector2(r.size.x * 0.84, r.size.y * 0.11))
		draw_rect(base, Color(0.035, 0.037, 0.034))
		draw_line(base.position, base.position + Vector2(base.size.x, 0), Color(0.16, 0.17, 0.15), 2.0)
		for row in range(4):
			for col in range(16):
				var p := base.position + Vector2(46 + col * 48, 9 + row * 12)
				draw_rect(Rect2(p, Vector2(34, 7)), Color(0.07, 0.073, 0.064))

## v5: fundo azul-noite radial do KALI-OS (CSS radial-gradient ellipse at 55%
## 45%, #0c1220 → #000 70%) — desenhado sem GradientTexture2D.
class _KaliBg extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.0, 0.0, 0.0, 1.0))
		var c := Vector2(size.x * 0.55, size.y * 0.45)
		var r := maxf(size.x, size.y) * 0.78
		draw_set_transform(c, 0.0, Vector2(1.25, 0.70))
		var deep := Color(0.047, 0.071, 0.125, 1.0)
		for i in 12:
			var k := 1.0 - float(i) / 12.0
			var col := Color(0.0, 0.0, 0.0).lerp(deep, float(i + 1) / 12.0)
			draw_circle(Vector2.ZERO, r * k * 0.70, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
