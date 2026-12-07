class_name AsFitasDesktop
extends CanvasLayer
## O desktop do laptop do Kali — a moldura do jogo.
##
## Não é um "menu de jogo": é um sistema operacional antigo, com o LEIA-ME
## aberto na primeira vez, a pasta FITAS, a bateria caindo e a FITA_03 ainda
## gravando. A tela é cercada pela moldura física do laptop.

signal tape_selected(index: int)
signal close_requested
signal quit_requested
signal settings_changed

const LEIA_ME := """Eris,

Só você teria o acesso pra ler isso então... Você estar aqui e ler isso é porque deu muita merda, não é? Não vou me precipitar e pensar que você veio parar aqui. Então vou ser rápido.

Basicamente, eu achei duas fitas aqui. Uma do Carlito e uma da Oribela. Não sei se você já sabe sobre mas Carlito era uma pessoa que eu achei uns vídeos a um tempo atrás. Tava tudo no server da base. Os da Oribela também. Provavelmente se você já saiu você já leu mas ok ta bom. Enfim, tem fitas.

Eu vou sair do 4 andar e tentar concluir uma teoria minha. Vou deixar uma câmera no peito gravando minha visão e deixar aqui a gravação. Se der bosta então você vai ver o porquê."""

var _screen_off := false
var _leia_open := true
var _fitas_open := false
var _settings_open := false
var _selected := 0
var _battery := 13.0
var _file_size := 184.0
var _tick := 0.0
var _tape01_done := false
var _toast_timer := 0.0
var _toast_text := ""

var _root: Control
var _screen: Control
var _leia_window: PanelContainer
var _fitas_window: PanelContainer
var _settings_window: PanelContainer
var _tape_rows: Array[Button] = []
var _status: Label
var _battery_label: Label
var _file_size_label: Label
var _off_overlay: ColorRect
var _off_hint: Label


func _ready() -> void:
	layer = 210
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tape01_done = bool(Game.get_flag("tape01_done", false))
	_build()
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

	var desktop := DesktopWallpaper.new()
	desktop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	desktop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(desktop)

	var scan := ScanlineOverlay.new()
	scan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(scan)

	_build_topbar()
	_build_icons()
	_build_taskbar()
	_build_leia()
	_build_fitas()
	_build_settings()
	_build_status()
	_build_off_overlay()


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
	_battery_label.text = "BAT 13%"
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
	_icon("▧", "LIXEIRA", func() -> void: _toast("A lixeira contém 1 arquivo: nao_abra.txt"), icons)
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

	var body_vbox := _body(_leia_window)
	var body := Label.new()
	body.text = LEIA_ME
	body.add_theme_font_override("font", _special())
	body.add_theme_font_size_override("font_size", 18)
	body.add_theme_color_override("font_color", Color(0.16, 0.14, 0.10))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_vbox.add_child(body)

	var hint := Label.new()
	hint.text = "ARQUIVO ABERTO NA INICIALIZAÇÃO  ·  [ESC] FECHA"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_override("font", UiFonts.mono())
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.34, 0.30, 0.22))
	body_vbox.add_child(hint)


func _build_fitas() -> void:
	_fitas_window = _window("FITAS", Vector2(720, 390), func() -> void:
		_fitas_open = false
		_fitas_window.visible = false)
	_screen.add_child(_fitas_window)
	_place_window(_fitas_window, Vector2(720, 390))
	_fitas_window.visible = false

	var body_vbox := _body(_fitas_window)
	var intro := Label.new()
	intro.text = "3 ARQUIVOS  ·  1 BLOQUEADO  ·  1 EM GRAVAÇÃO"
	intro.add_theme_font_override("font", UiFonts.mono())
	intro.add_theme_font_size_override("font_size", 14)
	intro.add_theme_color_override("font_color", Color(0.56, 0.63, 0.52))
	body_vbox.add_child(intro)

	for i in range(3):
		var b := Button.new()
		b.custom_minimum_size = Vector2(650, 58)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_override("font", UiFonts.mono())
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_stylebox_override("normal", _flat(Color(0.02, 0.035, 0.030, 0.55), Color(0.23, 0.30, 0.25, 0.5), 0))
		b.add_theme_stylebox_override("hover", _flat(Color(0.05, 0.09, 0.07, 0.9), ArchiveTokens.AMBER, 1))
		b.add_theme_stylebox_override("focus", _flat(Color(0.05, 0.09, 0.07, 0.9), ArchiveTokens.RECORD, 2))
		b.pressed.connect(_on_tape_pressed.bind(i))
		body_vbox.add_child(b)
		_tape_rows.append(b)
	_update_tape_rows()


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
	_status.offset_left = 76
	_status.offset_right = -76
	_status.offset_top = -198
	_status.offset_bottom = -174
	_status.add_theme_font_override("font", UiFonts.mono())
	_status.add_theme_font_size_override("font_size", 14)
	_status.add_theme_color_override("font_color", Color(0.62, 0.70, 0.58))
	_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(_status)
	_status.text = "LEIA-ME ABERTO  ·  [ESC] FECHA"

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
	head_panel.add_theme_stylebox_override("panel", _flat(Color(0.10, 0.16, 0.13, 0.98), Color(0.30, 0.40, 0.32, 0.7), 0))
	root.add_child(head_panel)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_panel.add_child(head)

	var t := Label.new()
	t.text = title
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_theme_font_override("font", UiFonts.mono())
	t.add_theme_font_size_override("font_size", 14)
	t.add_theme_color_override("font_color", ArchiveTokens.BONE)
	head.add_child(t)

	var close := Button.new()
	close.text = "×"
	close.custom_minimum_size = Vector2(36, 36)
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	close.add_theme_font_override("font", UiFonts.mono())
	close.add_theme_font_size_override("font_size", 22)
	close.add_theme_color_override("font_color", ArchiveTokens.RECORD)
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
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -size.x * 0.5
	panel.offset_top = -size.y * 0.5
	panel.offset_right = size.x * 0.5
	panel.offset_bottom = size.y * 0.5


func _body(panel: PanelContainer) -> VBoxContainer:
	return panel.find_child("Body", true, false) as VBoxContainer


func _window_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.91, 0.87, 0.75, 0.98)
	style.border_color = Color(0.18, 0.20, 0.16, 1)
	style.set_border_width_all(2)
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 18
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
	_update_tape_rows()
	_status.text = "FITAS  ·  SELECIONE UM ARQUIVO"


func _open_player() -> void:
	_status.text = "PLAYER DE MÍDIA  ·  NENHUM ARQUIVO ABERTO"


func show_epilogue() -> void:
	_tape01_done = true
	_battery = 9.0
	_update_tape_rows()
	_open_fitas()
	_status.text = "FITA_01 — VISTO  ·  FITA_02 — DISPONÍVEL  ·  A BATERIA CAIU"
	_toast("O arquivo terminou. A FITA_02 está disponível.")


func _open_settings() -> void:
	_settings_open = true
	_settings_window.visible = true
	_status.text = "SISTEMA  ·  CONFIGURAÇÕES"


func _on_tape_pressed(index: int) -> void:
	if index == 0:
		if _tape01_done:
			_status.text = "FITA_01 — C. PASCOAL  ·  VISTO"
		tape_selected.emit(1)
		return
	if index == 1:
		if not _tape01_done:
			_toast("O arquivo está bloqueado até a FITA_01 terminar.")
			return
		_toast("FITA_02 — O. NARCISO  ·  CAPÍTULO 2 AINDA NÃO GRAVADO.")
		return
	_toast("O arquivo está em uso. Não é possível reproduzir\nenquanto a gravação não terminar.")


func _update_tape_rows() -> void:
	if _tape_rows.size() < 3:
		return
	_tape_rows[0].text = "  ▶  FITA_01 — C. PASCOAL             " + ("[VISTO]" if _tape01_done else "[ABRIR]")
	_tape_rows[0].add_theme_color_override("font_color", ArchiveTokens.BONE)
	if _tape01_done:
		_tape_rows[1].text = "  ▶  FITA_02 — O. NARCISO            [DISPONÍVEL]"
		_tape_rows[1].add_theme_color_override("font_color", ArchiveTokens.BONE)
	else:
		_tape_rows[1].text = "  ▣  FITA_02 — O. NARCISO            [BLOQUEADA]"
		_tape_rows[1].add_theme_color_override("font_color", Color(0.35, 0.34, 0.28))
	_tape_rows[2].text = "  ●  FITA_03 — K. MINERVA             [GRAVANDO]  " + "%.1f MB" % _file_size
	_tape_rows[2].add_theme_color_override("font_color", ArchiveTokens.RECORD)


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


func _process(delta: float) -> void:
	if _screen_off:
		return
	_tick += delta
	_battery = maxf(0.0, _battery - delta * 0.012)
	_battery_label.text = "BAT %d%%" % int(round(_battery))
	_file_size += delta * 2.4
	_file_size_label.text = "FITA_03  GRAVANDO  ·  %.1f MB" % _file_size
	_update_tape_rows()
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_status.text = "FITAS  ·  SELECIONE UM ARQUIVO" if _fitas_open else "LEIA-ME ABERTO  ·  [ESC] FECHA"


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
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
		if k == KEY_1:
			_on_tape_pressed(0)


# ------------------------------------------------------------------ desenho

class DesktopWallpaper extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := get_rect()
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.020, 0.035, 0.032), Color(0.012, 0.018, 0.017), Color(0.030, 0.043, 0.038)])
		g.offsets = PackedFloat32Array([0.0, 0.58, 1.0])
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
