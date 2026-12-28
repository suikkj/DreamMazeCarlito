class_name AsFitasDesktop
extends CanvasLayer
## O desktop do laptop do Kali — KALI-OS v6 (reforma de 20/12/2026).
##
## Um sistema operacional de verdade, diegético (sem OSD de camcorder, decisão 2):
## painel superior, ícones na área de trabalho, janelas com barra de título que
## arrastam/minimizam/maximizam/fecham, explorador de arquivos, reprodutor de
## fitas com REBOBINAR, editor de texto, terminal e configurações.
##
## Contratos que o jogo usa (não mudam): os 5 sinais, `ORIBELA_PASSWORD`,
## `LEIA_ME`, `debug_open()`, `show_epilogue()`, as flags `tape01_done` e
## `tape_oribela_unlocked`, `tape_selected(1)` = FITA_01 e `tape_selected(2)` = FITA_02.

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

## Aparece em Documentos quando a FITA_01 termina: é daqui que sai a senha da FITA_02.
const ETIQUETA := """Copiei a etiqueta da segunda fita antes de trancar o arquivo.

FRENTE
ORIBELA NARCISO. NÃO REPRODUZIR.

VERSO, A CANETA, LETRA MIÚDA
Se achar, devolve pra minha mãe. O nome dela é Aurora e ela não dorme enquanto eu não chego.
Bloco F, 34. Refúgio Cigarra.

A senha é o nome completo de quem tá esperando.

— K."""

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")
const OsIcon := preload("res://scripts/asfitas/os/os_icon.gd")
const OsTile := preload("res://scripts/asfitas/os/os_tile.gd")
const OsWindow := preload("res://scripts/asfitas/os/os_window.gd")
const AppFiles := preload("res://scripts/asfitas/os/os_app_files.gd")
const AppPlayer := preload("res://scripts/asfitas/os/os_app_player.gd")
const AppText := preload("res://scripts/asfitas/os/os_app_text.gd")
const AppAlbum := preload("res://scripts/asfitas/os/os_app_album.gd")
const AppTerminal := preload("res://scripts/asfitas/os/os_app_terminal.gd")
const AppSettings := preload("res://scripts/asfitas/os/os_app_settings.gd")
const OsWallpaper := preload("res://scripts/asfitas/os/os_wallpaper.gd")

const PANEL_H := 36.0
const APPS := {
	"files": {"title": "Arquivos", "task": "Arquivos", "icon": "folder", "size": Vector2(1000, 610), "pos": Vector2(160, 92)},
	"player": {"title": "FITA_01 — Reprodutor", "task": "FITA_01", "icon": "tape", "size": Vector2(920, 600), "pos": Vector2(340, 120)},
	"text": {"title": "leia-me.txt", "task": "leia-me.txt", "icon": "doc", "size": Vector2(780, 540), "pos": Vector2(1040, 190)},
	"term": {"title": "Terminal — eris@kali", "task": "Terminal", "icon": "term", "size": Vector2(800, 460), "pos": Vector2(420, 250)},
	"etiqueta": {"title": "etiqueta_02.txt", "task": "etiqueta_02.txt", "icon": "doc", "size": Vector2(760, 470), "pos": Vector2(900, 240)},
	"album": {"title": "Álbum — FITA_02", "task": "Álbum", "icon": "folder", "size": Vector2(1180, 760), "pos": Vector2(300, 92)},
	"settings": {"title": "Configurações", "task": "Configurações", "icon": "gear", "size": Vector2(780, 720), "pos": Vector2(360, 90)},
}

var _battery := 89.0
var _file_size := 184.0
var _tick := 0.0
var _sync_t := 0.0
var _tape01_done := false
var _tape02_unlocked := false
var _pw_open := false
var _power_open := false
var _t2_open := false
var _t2_dialog: PanelContainer
var _t2_msg: Label
var _t2_voltar: Button
var _t2_certeza := false
var _t2_titulo: Label
var _t2_qual := 2                          # de qual arquivo o diálogo fala: 2 = FITA_02, 40 = TOMADA_40
var _pw_erros := 0
var _toast_timer := 0.0
var _quiet := true
var _active := ""
var _order: Array = []
var _windows: Dictionary = {}

var _root: Control
var _wall: Control
var _icons: VBoxContainer
var _win_layer: Control
var _chrome: Control
var _panel: PanelContainer
var _menu_btn: Button
var _tasks: HBoxContainer
var _task_btns: Dictionary = {}
var _rec_dot: Control
var _bat_label: Label
var _menu: PanelContainer
var _toast_panel: PanelContainer
var _toast_label: Label
var _modal: Control
var _pw_dialog: PanelContainer
var _pw_field: LineEdit
var _pw_error: Label
var _power_dialog: PanelContainer
var _desk_tiles: Array = []


func _ready() -> void:
	layer = 210
	process_mode = Node.PROCESS_MODE_ALWAYS
	_sync_flags()
	_build()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	visibility_changed.connect(_on_visibility_changed)
	get_viewport().size_changed.connect(_relayout)
	_quiet = false
	set_process(true)


# ------------------------------------------------------------------ construção

func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	_wall = OsWallpaper.new()
	_wall.connect("clicked", _on_wall_clicked)
	_root.add_child(_wall)

	_icons = VBoxContainer.new()
	_icons.position = Vector2(26.0, PANEL_H + 22.0)
	_icons.add_theme_constant_override("separation", 10)
	_icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_icons)
	_build_desktop_icons()

	_win_layer = Control.new()
	_win_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_win_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_win_layer)

	_chrome = Control.new()
	_chrome.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chrome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_chrome)
	_build_panel()
	_build_menu()
	_build_toast()
	_build_modal()
	_open_defaults()


func _build_desktop_icons() -> void:
	var defs := [
		["fitas", "folder", "Fitas"],
		["leia", "doc", "leia-me.txt"],
		["rebobinar", "restore", "Rebobinar"],
		["term", "term", "Terminal"],
		["lixeira", "trash", "Lixeira"],
	]
	for d: Array in defs:
		var t := OsTile.new()
		_icons.add_child(t)
		t.call("setup", str(d[1]), str(d[2]), "", true)
		t.data = {"id": str(d[0])}
		t.connect("selected", _on_desk_selected)
		t.connect("activated", _on_desk_activated)
		_desk_tiles.append(t)


func _panel_button(text: String, icon_kind: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(0, 28)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", OsTheme.mono())
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", OsTheme.INK)
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", OsTheme.INK)
	b.add_theme_color_override("font_focus_color", OsTheme.INK)
	var nb := OsTheme.box(OsTheme.CLEAR, OsTheme.CLEAR, 1, 3)
	nb.content_margin_left = 12.0
	nb.content_margin_right = 12.0
	b.add_theme_stylebox_override("normal", nb)
	var hb := OsTheme.box(Color(1, 1, 1, 0.07), OsTheme.CLEAR, 1, 3)
	hb.content_margin_left = 12.0
	hb.content_margin_right = 12.0
	b.add_theme_stylebox_override("hover", hb)
	b.add_theme_stylebox_override("pressed", hb)
	var fb := OsTheme.box(OsTheme.CLEAR, OsTheme.SEL_LINE, 1, 3)
	fb.content_margin_left = 12.0
	fb.content_margin_right = 12.0
	b.add_theme_stylebox_override("focus", fb)
	if icon_kind != "":
		var ic := OsIcon.new()
		ic.call("setup", icon_kind, 16.0)
		ic.position = Vector2(12.0, 6.0)
		b.add_child(ic)
		nb.content_margin_left = 34.0
		hb.content_margin_left = 34.0
		fb.content_margin_left = 34.0
	return b


func _build_panel() -> void:
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_panel.offset_bottom = PANEL_H
	_panel.custom_minimum_size.y = PANEL_H
	var st := OsTheme.box_sides(OsTheme.PANEL_BG, OsTheme.FAINT, 0, 0, 0, 1)
	st.content_margin_left = 8.0
	st.content_margin_right = 16.0
	st.content_margin_top = 3.0
	st.content_margin_bottom = 3.0
	_panel.add_theme_stylebox_override("panel", st)
	_chrome.add_child(_panel)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	_panel.add_child(hb)
	_menu_btn = _panel_button("Aplicativos", "chev_down")
	_menu_btn.pressed.connect(_toggle_menu)
	hb.add_child(_menu_btn)
	var sep := ColorRect.new()
	sep.color = OsTheme.FAINT
	sep.custom_minimum_size = Vector2(1, 18)
	sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(sep)
	var qf := _panel_button("Arquivos")
	qf.pressed.connect(func() -> void: open_app("files"))
	hb.add_child(qf)
	var qt := _panel_button("Terminal")
	qt.pressed.connect(func() -> void: open_app("term"))
	hb.add_child(qt)
	var sep2 := ColorRect.new()
	sep2.color = OsTheme.FAINT
	sep2.custom_minimum_size = Vector2(1, 18)
	sep2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sep2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(sep2)
	_tasks = HBoxContainer.new()
	_tasks.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tasks.add_theme_constant_override("separation", 6)
	hb.add_child(_tasks)
	# bandeja
	_rec_dot = OsIcon.new()
	_rec_dot.call("setup", "dot", 18.0)
	(_rec_dot as Object).set("tint", OsTheme.BLOOD)
	_rec_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(_rec_dot)
	var rec_l := OsTheme.label("FITA_03", 14, OsTheme.DIM)
	rec_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(rec_l)
	hb.add_child(_gap(14.0))
	var user_l := OsTheme.label("eris", 14, OsTheme.DIM)
	user_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(user_l)
	hb.add_child(_gap(14.0))
	_bat_label = OsTheme.label("89%", 14, OsTheme.INK)
	_bat_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(_bat_label)
	hb.add_child(_gap(14.0))
	var clock := OsTheme.label("03:13", 14, OsTheme.DIM)
	clock.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(clock)


func _gap(w: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.x = w
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _menu_item(text: String, icon_kind: String, cb: Callable) -> Button:
	var b := _panel_button(text, icon_kind)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(280, 36)
	b.pressed.connect(func() -> void:
		_close_menu()
		cb.call())
	return b


func _build_menu() -> void:
	_menu = PanelContainer.new()
	_menu.position = Vector2(8.0, PANEL_H + 2.0)
	_menu.visible = false
	_menu.add_theme_stylebox_override("panel", OsTheme.box(Color(0.027, 0.039, 0.063, 0.985), Color(OsTheme.INK.r, OsTheme.INK.g, OsTheme.INK.b, 0.20), 1, 4, 30))
	_chrome.add_child(_menu)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	_menu.add_child(vb)
	vb.add_child(_menu_item("Arquivos", "folder", func() -> void: open_app("files")))
	vb.add_child(_menu_item("Reprodutor de fitas", "tape", func() -> void: open_app("player")))
	vb.add_child(_menu_item("Editor de texto", "doc", func() -> void: open_app("text")))
	vb.add_child(_menu_item("Terminal", "term", func() -> void: open_app("term")))
	var hr := ColorRect.new()
	hr.color = OsTheme.FAINT
	hr.custom_minimum_size.y = 1.0
	hr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(hr)
	vb.add_child(_menu_item("Configurações", "gear", func() -> void: open_app("settings")))
	var hr2 := ColorRect.new()
	hr2.color = OsTheme.FAINT
	hr2.custom_minimum_size.y = 1.0
	hr2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(hr2)
	vb.add_child(_menu_item("Desligar", "power", open_power_dialog))


func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_toast_panel.offset_left = -440.0
	_toast_panel.offset_right = -22.0
	_toast_panel.offset_top = PANEL_H + 16.0
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := OsTheme.box_sides(Color(0.039, 0.055, 0.082, 0.98), OsTheme.TV, 3, 1, 1, 1, 4)
	st.border_color = OsTheme.TV
	st.content_margin_left = 16.0
	st.content_margin_right = 16.0
	st.content_margin_top = 12.0
	st.content_margin_bottom = 12.0
	st.shadow_size = 24
	st.shadow_color = Color(0, 0, 0, 0.6)
	_toast_panel.add_theme_stylebox_override("panel", st)
	_chrome.add_child(_toast_panel)
	_toast_label = OsTheme.label("", 14, OsTheme.INK)
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.custom_minimum_size.x = 370.0
	_toast_panel.add_child(_toast_label)


func _build_modal() -> void:
	_modal = Control.new()
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal.visible = false
	_root.add_child(_modal)
	var veil := ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0, 0, 0, 0.58)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal.add_child(veil)
	_build_password_dialog()
	_build_power_dialog()
	_build_tape2_dialog()


func _dialog_shell(title_text: String, width: float) -> Array:
	var d := PanelContainer.new()
	d.visible = false
	d.custom_minimum_size.x = width
	d.add_theme_stylebox_override("panel", OsTheme.box(OsTheme.WIN_BG2, Color(OsTheme.INK.r, OsTheme.INK.g, OsTheme.INK.b, 0.28), 1, 6, 40))
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal.add_child(cc)
	cc.add_child(d)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	d.add_child(vb)
	var tb := PanelContainer.new()
	var tbs := OsTheme.box(OsTheme.TB_ON, OsTheme.CLEAR, 0, 5)
	tbs.corner_radius_bottom_left = 0
	tbs.corner_radius_bottom_right = 0
	tbs.content_margin_left = 16.0
	tbs.content_margin_right = 12.0
	tbs.content_margin_top = 9.0
	tbs.content_margin_bottom = 9.0
	tb.add_theme_stylebox_override("panel", tbs)
	tb.add_child(OsTheme.label(title_text, 14, OsTheme.INK))
	vb.add_child(tb)
	var mc := MarginContainer.new()
	for m in ["margin_left", "margin_right"]:
		mc.add_theme_constant_override(m, 24)
	mc.add_theme_constant_override("margin_top", 20)
	mc.add_theme_constant_override("margin_bottom", 18)
	vb.add_child(mc)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	mc.add_child(body)
	return [d, body]


func _build_password_dialog() -> void:
	var parts := _dialog_shell("FITA PROTEGIDA", 560.0)
	_pw_dialog = parts[0]
	var body: VBoxContainer = parts[1]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	body.add_child(row)
	var lock := OsIcon.new()
	lock.call("setup", "lock", 54.0)
	row.add_child(lock)
	var prompt := OsTheme.label("A FITA_02 — ORIBELA NARCISO está protegida por senha.\nDigite a senha para abrir o arquivo:", 14, OsTheme.INK)
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt.custom_minimum_size.x = 400.0
	row.add_child(prompt)
	_pw_field = LineEdit.new()
	_pw_field.placeholder_text = "DIGITE A SENHA"
	_pw_field.keep_editing_on_text_submit = true             # sem isto o Enter tira o campo da edição: a segunda tentativa não escrevia nada
	_pw_field.custom_minimum_size.y = 42.0
	OsTheme.style_input(_pw_field, 18)
	_pw_field.text_submitted.connect(func(text: String) -> void: _apply_password(text))
	body.add_child(_pw_field)
	_pw_error = OsTheme.label("SENHA INCORRETA", 14, OsTheme.WARN)
	_pw_error.visible = false
	body.add_child(_pw_error)
	var hint := OsTheme.label("[ENTER] CONFIRMAR  ·  [ESC] CANCELAR", 12, OsTheme.DIM)
	body.add_child(hint)
	var acts := HBoxContainer.new()
	acts.alignment = BoxContainer.ALIGNMENT_END
	acts.add_theme_constant_override("separation", 10)
	body.add_child(acts)
	var cancel := Button.new()
	cancel.text = "CANCELAR"
	cancel.custom_minimum_size = Vector2(130, 38)
	OsTheme.style_button(cancel, false, false, 14)
	cancel.pressed.connect(_close_password_prompt)
	acts.add_child(cancel)
	var ok := Button.new()
	ok.text = "CONFIRMAR"
	ok.custom_minimum_size = Vector2(150, 38)
	OsTheme.style_button(ok, true, false, 14)
	ok.pressed.connect(func() -> void: _apply_password(_pw_field.text))
	acts.add_child(ok)


func _build_power_dialog() -> void:
	var parts := _dialog_shell("Desligar", 520.0)
	_power_dialog = parts[0]
	var body: VBoxContainer = parts[1]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	body.add_child(row)
	var ic := OsIcon.new()
	ic.call("setup", "power", 54.0)
	row.add_child(ic)
	var msg := OsTheme.label("Voltar ao título ou fechar o jogo?", 15, OsTheme.INK)
	msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	msg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(msg)
	var acts := HBoxContainer.new()
	acts.alignment = BoxContainer.ALIGNMENT_END
	acts.add_theme_constant_override("separation", 10)
	body.add_child(acts)
	var b_cancel := Button.new()
	b_cancel.text = "CANCELAR"
	b_cancel.custom_minimum_size = Vector2(120, 38)
	OsTheme.style_button(b_cancel, false, false, 14)
	b_cancel.pressed.connect(close_power_dialog)
	acts.add_child(b_cancel)
	var b_title := Button.new()
	b_title.text = "VOLTAR AO TÍTULO"
	b_title.custom_minimum_size = Vector2(190, 38)
	OsTheme.style_button(b_title, true, false, 14)
	b_title.pressed.connect(func() -> void:
		close_power_dialog()
		close_requested.emit())
	acts.add_child(b_title)
	var b_quit := Button.new()
	b_quit.text = "SAIR DO JOGO"
	b_quit.custom_minimum_size = Vector2(170, 38)
	OsTheme.style_button(b_quit, false, false, 14)
	b_quit.pressed.connect(func() -> void:
		close_power_dialog()
		quit_requested.emit())
	acts.add_child(b_quit)


# ------------------------------------------------------------------ janelas

func _open_defaults() -> void:
	open_app("files")
	open_app("text")
	_relayout()


func _fit_rect(id: String) -> Rect2:
	var vp := get_viewport().get_visible_rect().size
	var def: Dictionary = APPS[id]
	var sz: Vector2 = def["size"]
	var margin := Vector2(24.0, 24.0)
	sz.x = minf(sz.x, vp.x - margin.x * 2.0)
	sz.y = minf(sz.y, vp.y - PANEL_H - margin.y * 2.0)
	var pos: Vector2 = def["pos"]
	pos.x = clampf(pos.x, margin.x, maxf(margin.x, vp.x - sz.x - margin.x))
	pos.y = clampf(pos.y, PANEL_H + 12.0, maxf(PANEL_H + 12.0, vp.y - sz.y - margin.y))
	return Rect2(pos, sz)


func _make_app(id: String) -> Control:
	match id:
		"files":
			return AppFiles.new()
		"player":
			return AppPlayer.new()
		"text":
			return AppText.new()
		"etiqueta":
			var et := AppText.new()
			et.fonte = "etiqueta_text"
			return et
		"album":
			return AppAlbum.new()
		"term":
			return AppTerminal.new()
	return AppSettings.new()


func open_app(id: String) -> Control:
	if not APPS.has(id):
		return null
	_close_menu()
	if _windows.has(id):
		var w0: Control = _windows[id]
		w0.visible = true
		focus_app(id)
		return w0
	var def: Dictionary = APPS[id]
	var r := _fit_rect(id)
	var win := OsWindow.new()
	_win_layer.add_child(win)
	win.call("setup", id, str(def["title"]), r.size, str(def["icon"]))
	win.position = r.position
	win.top_limit = PANEL_H
	win.connect("focus_requested", _on_win_focus)
	win.connect("close_requested", _on_win_close)
	win.connect("minimize_requested", _on_win_minimize)
	_windows[id] = win
	var app := _make_app(id)
	win.content.add_child(app)
	app.call("setup", self)
	_order.append(id)
	if not _quiet:
		Audio.ui("win_open")
	focus_app(id)
	return win


func focus_app(id: String) -> void:
	if not _windows.has(id):
		return
	var win: Control = _windows[id]
	win.visible = true
	_order.erase(id)
	_order.append(id)
	_win_layer.move_child(win, _win_layer.get_child_count() - 1)
	_active = id
	for k: String in _windows.keys():
		(_windows[k] as Control).call("set_active", k == id)
	_refresh_tasks()


func minimize_app(id: String) -> void:
	if not _windows.has(id):
		return
	(_windows[id] as Control).visible = false
	if _active == id:
		_active = ""
		for i in range(_order.size() - 1, -1, -1):
			var k := str(_order[i])
			if k != id and _windows.has(k) and (_windows[k] as Control).visible:
				focus_app(k)
				return
	_refresh_tasks()


func close_app(id: String) -> void:
	if not _windows.has(id):
		return
	var win: Control = _windows[id]
	_windows.erase(id)
	_order.erase(id)
	win.queue_free()
	if not _quiet:
		Audio.ui("win_close")
	if _active == id:
		_active = ""
		for i in range(_order.size() - 1, -1, -1):
			var k := str(_order[i])
			if _windows.has(k) and (_windows[k] as Control).visible:
				focus_app(k)
				return
	_refresh_tasks()


func is_open(id: String) -> bool:
	return _windows.has(id) and (_windows[id] as Control).visible


func window_node(id: String) -> Control:
	return _windows.get(id, null) as Control


func app_node(id: String) -> Control:
	var w := window_node(id)
	if w == null:
		return null
	var cont: VBoxContainer = w.get("content")
	return cont.get_child(0) as Control if cont != null and cont.get_child_count() > 0 else null


func active_window() -> String:
	return _active


func task_button(id: String) -> Button:
	return _task_btns.get(id, null) as Button


func desk_tile(tile_id: String) -> Control:
	for t: Control in _desk_tiles:
		if str(t.data.get("id", "")) == tile_id:
			return t
	return null


func menu_control() -> Control:
	return _menu


func menu_button() -> Button:
	return _menu_btn


func panel_control() -> Control:
	return _panel


func window_layer() -> Control:
	return _win_layer


func battery_text() -> String:
	return _bat_label.text if _bat_label != null else ""


func open_window_ids() -> Array:
	return _order.duplicate()


func _on_win_focus(win: Control) -> void:
	focus_app(str(win.get("app_id")))


func _on_win_close(win: Control) -> void:
	close_app(str(win.get("app_id")))


func _on_win_minimize(win: Control) -> void:
	minimize_app(str(win.get("app_id")))


func _refresh_tasks() -> void:
	for c in _tasks.get_children():
		_tasks.remove_child(c)
		c.queue_free()
	_task_btns.clear()
	for id: String in _order:
		if not _windows.has(id):
			continue
		var b := _panel_button(str((APPS[id] as Dictionary)["task"]))
		b.custom_minimum_size.x = 150.0
		var on := id == _active and (_windows[id] as Control).visible
		var st := OsTheme.box(OsTheme.SEL if on else OsTheme.CLEAR, OsTheme.SEL_LINE if on else OsTheme.CLEAR, 1, 3)
		st.content_margin_left = 14.0
		st.content_margin_right = 14.0
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_color_override("font_color", OsTheme.INK if on else OsTheme.DIM)
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.pressed.connect(_on_task_pressed.bind(id))
		_tasks.add_child(b)
		_task_btns[id] = b


func _on_task_pressed(id: String) -> void:
	if not _windows.has(id):
		return
	var w: Control = _windows[id]
	if w.visible and _active == id:
		minimize_app(id)
	else:
		w.visible = true
		focus_app(id)


func _relayout() -> void:
	if _win_layer == null:
		return
	var vp := get_viewport().get_visible_rect().size
	for id: String in _windows.keys():
		var w: Control = _windows[id]
		if bool(w.get("maximized")):
			w.position = Vector2(0.0, PANEL_H)
			w.size = Vector2(vp.x, vp.y - PANEL_H)
			continue
		var sz := Vector2(minf(w.size.x, vp.x - 16.0), minf(w.size.y, vp.y - PANEL_H - 12.0))
		w.size = sz
		w.position = Vector2(clampf(w.position.x, 0.0, maxf(0.0, vp.x - sz.x)), clampf(w.position.y, PANEL_H, maxf(PANEL_H, vp.y - sz.y)))


# ------------------------------------------------------------------ ícones e menu

func _on_desk_selected(t: Control) -> void:
	for o: Control in _desk_tiles:
		o.call("set_selected", o == t)


func _on_desk_activated(t: Control) -> void:
	match str(t.data.get("id", "")):
		"fitas":
			open_app("files")
		"leia":
			open_app("text")
		"rebobinar":
			open_app("player")
		"term":
			open_app("term")
		"lixeira":
			toast("A lixeira está vazia.")


func _on_wall_clicked() -> void:
	_close_menu()
	for o: Control in _desk_tiles:
		o.call("set_selected", false)


func _toggle_menu() -> void:
	if _menu.visible:
		_close_menu()
	else:
		_menu.visible = true
		(_menu.get_child(0).get_child(0) as Control).call_deferred("grab_focus")


func _close_menu() -> void:
	if _menu != null:
		_menu.visible = false


func menu_open() -> bool:
	return _menu != null and _menu.visible


# ------------------------------------------------------------------ fitas

func _sync_flags() -> void:
	# a FITA_02 tem save próprio: depois de destrancada, ela não depende mais da run da FITA_01
	var tem2 := Fita02Save.existe()
	_tape01_done = tem2 or bool(Game.get_flag("tape01_done", false))
	_tape02_unlocked = tem2 or bool(Game.get_flag("tape_oribela_unlocked", false))


func tape01_done() -> bool:
	return _tape01_done


func tape02_unlocked() -> bool:
	return _tape02_unlocked


func fita02_estado() -> String:
	var e := Fita02Save.estado()
	return "aberta" if e == "" and _tape02_unlocked else e


func etiqueta_text() -> String:
	return ETIQUETA


func leia_me_text() -> String:
	return LEIA_ME + "\n\n— K."


func battery() -> float:
	return _battery


func tape_info(i: int) -> Dictionary:
	match i:
		0:
			return {"kind": "tape", "name": "FITA_01", "accent": OsTheme.TV, "locked": false, "rec": false,
				"sub": "Carlito Pascoal\n" + ("vista" if _tape01_done else "abrir"), "sub_color": OsTheme.DIM,
				"state_text": "vista" if _tape01_done else "pronta para abrir"}
		1:
			return {"kind": "tape", "name": "FITA_02", "accent": OsTheme.INK, "locked": not _tape02_unlocked, "rec": false,
				"sub": "Oribela Narciso\n" + (fita02_estado() if _tape02_unlocked else "lacrada"), "sub_color": OsTheme.DIM,
				"state_text": fita02_estado() if _tape02_unlocked else "lacrada, protegida por senha"}
	return {"kind": "tape", "name": "FITA_03", "accent": OsTheme.WARN, "locked": false, "rec": true,
		"sub": "Dr. Minerva\n● gravando · %s MB" % ("%.1f" % _file_size).replace(".", ","), "sub_color": OsTheme.WARN,
		"state_text": "gravando · %s MB" % ("%.1f" % _file_size).replace(".", ",")}


func _on_tape_pressed(index: int) -> void:
	if index == 0:
		tape_selected.emit(1)
		return
	if index == 1:
		if not _tape01_done:
			toast("O arquivo está bloqueado até a FITA_01 terminar.")
			return
		if not _tape02_unlocked:
			_open_password_prompt()
			return
		if fita02_estado() in ["em curso", "vista"]:
			_open_tape2_dialog()
			return
		_tocar_fita02()
		return
	toast("O arquivo está em uso. Não é possível reproduzir\nenquanto a gravação não terminar.")


func _tocar_fita02() -> void:
	toast("REPRODUZINDO  ·  CAPÍTULO 2: ORIBELA NARCISO")
	tape_selected.emit(2)


# ------------------------------------------------------------------ FITA_02 já começada: continuar ou rebobinar

func _build_tape2_dialog() -> void:
	var parts := _dialog_shell("FITA_02 — ORIBELA NARCISO", 660.0)
	_t2_dialog = parts[0]
	_t2_titulo = _t2_dialog.get_child(0).get_child(0).get_child(0) as Label
	var body: VBoxContainer = parts[1]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	body.add_child(row)
	var ic := OsIcon.new()
	ic.call("setup", "tape", 54.0)
	row.add_child(ic)
	_t2_msg = OsTheme.label("", 15, OsTheme.INK)
	_t2_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_t2_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_t2_msg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_t2_msg.custom_minimum_size = Vector2(500.0, 76.0)
	row.add_child(_t2_msg)
	var acts := HBoxContainer.new()
	acts.alignment = BoxContainer.ALIGNMENT_END
	acts.add_theme_constant_override("separation", 10)
	body.add_child(acts)
	var cancel := Button.new()
	cancel.text = "CANCELAR"
	cancel.custom_minimum_size = Vector2(120, 38)
	OsTheme.style_button(cancel, false, false, 14)
	cancel.pressed.connect(close_tape2_dialog)
	acts.add_child(cancel)
	_t2_voltar = Button.new()
	_t2_voltar.custom_minimum_size = Vector2(230, 38)
	OsTheme.style_button(_t2_voltar, false, false, 14)
	_t2_voltar.pressed.connect(_rebobinar_fita02)
	acts.add_child(_t2_voltar)
	var ok := Button.new()
	ok.name = "Continuar"
	ok.text = "CONTINUAR"
	ok.custom_minimum_size = Vector2(150, 38)
	OsTheme.style_button(ok, true, false, 14)
	ok.pressed.connect(func() -> void:
		close_tape2_dialog()
		if _t2_qual == 40:
			_tocar_tomada40()
		else:
			_tocar_fita02())
	acts.add_child(ok)


func _open_tape2_dialog() -> void:
	_close_menu()
	_t2_qual = 2
	_t2_titulo.text = "FITA_02 — ORIBELA NARCISO"
	var sv := Fita02Save.new()
	sv.carregar()
	var andares: Dictionary = (load("res://scripts/fita02/fita02_main.gd") as GDScript).get_script_constant_map()["ANDARES"]
	var a: Array = andares.get(str(sv.d["andar"]), ["", "", ""])
	var onde := ", ".join(PackedStringArray([str(a[1]), str(a[2])]).duplicate()).trim_prefix(", ").trim_suffix(", ")
	var min_ := int(float(sv.d["tempo"]) / 60.0)
	_t2_msg.text = "%s\n%s de 10 fotos  ·  %dh%02d de fita" % ["A fita chegou ao fim. Dá para voltar à última cena." if str(sv.d["final"]) != "" else "Parou em: %s." % (onde if onde != "" else "céu aberto"), mini((sv.d["album"] as Dictionary).size(), 10), int(min_ / 60.0), min_ % 60]
	_mostrar_tape2_dialog()


func _mostrar_tape2_dialog() -> void:
	_t2_certeza = false
	_t2_voltar.text = "REBOBINAR DO COMEÇO"
	_t2_open = true
	_modal.visible = true
	_t2_dialog.visible = true
	(_t2_dialog.find_child("Continuar", true, false) as Button).call_deferred("grab_focus")
	if not _quiet:
		Audio.ui("notify")


func close_tape2_dialog() -> void:
	if not _t2_open:
		return
	_t2_open = false
	_t2_dialog.visible = false
	_modal.visible = _pw_open or _power_open


## Rebobinar apaga o save e as fotos: pede duas vezes.
func _rebobinar_fita02() -> void:
	if _t2_qual == 40:
		_rebobinar_tomada40()
		return
	if not _t2_certeza:
		_t2_certeza = true
		_t2_voltar.text = "APAGAR FOTOS E SAVE?"
		_t2_msg.text = "Rebobinar grava por cima de tudo: progresso, diário e álbum. Aperte de novo para confirmar."
		Audio.ui("error")
		return
	close_tape2_dialog()
	Fita02Save.apagar()
	Game.set_flag("tape01_done", true)
	Game.set_flag("tape_oribela_unlocked", true)
	Fita02Save.new().gravar()
	close_app("album")
	_sync_flags()
	_refresh_apps()
	_tocar_fita02()


func tape2_dialog_open() -> bool:
	return _t2_open


# ------------------------------------------------------------------ TOMADA_40: a Fita 01 nova, com save próprio

func tomada40_info() -> Dictionary:
	var e := Fita01Save.situacao()
	return {"kind": "tape", "name": "TOMADA_40", "accent": OsTheme.TV, "locked": false, "rec": false,
		"sub": "Carlito Pascoal\n" + ("abrir" if e == "" else e), "sub_color": OsTheme.DIM,
		"state_text": "pronta para abrir" if e == "" else e}


func _on_tomada40_pressed() -> void:
	if Fita01Save.situacao() == "":
		_tocar_tomada40()
		return
	_close_menu()
	var sv := Fita01Save.new()
	sv.carregar()
	var andares: Dictionary = (load("res://scripts/fita01/fita01_main.gd") as GDScript).get_script_constant_map()["ANDARES01"]
	var onde := str((andares.get(str(sv.d["andar"]), ["", "", "a van"]) as Array)[2])
	var min_ := int(float(sv.d["tempo"]) / 60.0)
	_t2_qual = 40
	_t2_titulo.text = "TOMADA_40 — CARLITO PASCOAL"
	_t2_msg.text = "%s\n%d de 15 cenas do quintal  ·  %dh%02d de fita" % ["O resto ainda não foi gravado. Dá para voltar à cabine." if Fita01Save.situacao() == "parou aqui" else "Parou em: %s." % onde,
		15 - (sv.d["quintal"] as Array).size(), min_ / 60, min_ % 60]
	_mostrar_tape2_dialog()


func _tocar_tomada40() -> void:
	toast("REPRODUZINDO  ·  TOMADA 40: CARLITO PASCOAL")
	tape_selected.emit(40)


func _rebobinar_tomada40() -> void:
	if not _t2_certeza:
		_t2_certeza = true
		_t2_voltar.text = "APAGAR O SAVE?"
		_t2_msg.text = "Rebobinar grava por cima de tudo o que você fez nesta fita. Aperte de novo para confirmar."
		Audio.ui("error")
		return
	close_tape2_dialog()
	Fita01Save.limpar()
	_refresh_apps()
	_tocar_tomada40()


## Volta da cena da TOMADA_40. fim: "" (saiu no meio) | "trecho" (chegou ao fim do que está gravado)
func volta_da_tomada40(fim: String) -> void:
	_sync_flags()
	_refresh_apps()
	open_app("files")
	var fa := app_node("files")
	if fa != null:
		fa.call("_go", "fitas")
	toast("TOMADA_40 pausada. O ponto ficou gravado." if fim == "" else "O resto da TOMADA_40 ainda não foi gravado.")


## Volta da cena da FITA_02. fim: "" (saiu no meio) | "sozinha" | "maculada"
func volta_da_fita02(fim: String) -> void:
	_sync_flags()
	_refresh_apps()
	var fa := app_node("files")
	if fim == "":
		open_app("files")
		if fa != null:
			fa.call("_go", "fitas")
		toast("FITA_02 pausada. O ponto ficou gravado.")
		return
	_battery = 3.0
	open_app("files")
	if fa != null:
		fa.call("_go", "documentos")
	var n := AppAlbum.fotos().size()
	if n > 0:
		open_app("album")
	toast("O arquivo terminou.\n%d fotos recuperadas em Documentos / álbum." % n if n > 0 else "O arquivo terminou.")


func _on_rewind_pressed(save_index: int) -> void:
	if _pw_open or _t2_open:
		return
	if not Game.rewind_to_run_save(save_index):
		toast("NÃO FOI POSSÍVEL REBOBINAR ESTE PONTO.")
		_refresh_apps()
		return
	_sync_flags()
	_refresh_apps()
	toast("RUN REBOBINADA — PONTO %02d RESTAURADO." % (save_index + 1))
	run_rewound.emit(save_index)


func _refresh_apps() -> void:
	var f := app_node("files")
	if f != null:
		f.call("refresh")
	var p := app_node("player")
	if p != null:
		p.call("refresh")


func debug_open(window_name: String) -> void:
	match window_name:
		"leia":
			open_app("text")
		"fitas":
			open_app("files")
		"settings":
			open_app("settings")
		"player":
			open_app("player")
		"term":
			open_app("term")


func show_epilogue() -> void:
	_tape01_done = true
	_battery = 9.0
	var f := open_app("files")
	if f != null:
		var fa := app_node("files")
		if fa != null:
			fa.call("refresh")
	_refresh_apps()
	toast("O arquivo terminou. A FITA_02 está protegida por senha.\nArquivo novo em Documentos.")


# ------------------------------------------------------------------ senha (FITA_02)

func _open_password_prompt() -> void:
	if _pw_dialog == null:
		return
	_close_menu()
	_pw_open = true
	if not _quiet:
		Audio.ui("notify")
	_pw_field.text = ""
	_pw_error.visible = false
	_modal.visible = true
	_pw_dialog.visible = true
	_pw_field.call_deferred("grab_focus")


func _close_password_prompt() -> void:
	if not _pw_open:
		return
	_pw_open = false
	_pw_dialog.visible = false
	_modal.visible = _power_open
	_pw_field.text = ""
	_pw_field.release_focus()
	_pw_error.visible = false
	Audio.ui("back")


func _apply_password(raw: String) -> void:
	if not _pw_open:
		return
	var attempt := raw.strip_edges().to_lower()
	if attempt == ORIBELA_PASSWORD:
		_unlock_tape02()
		return
	_pw_erros += 1
	_pw_error.text = "SENHA INCORRETA" if _pw_erros < 2 else "SENHA INCORRETA  ·  dica: Documentos / etiqueta_02.txt"
	_pw_error.visible = true
	_pw_field.text = ""
	_pw_field.grab_focus()
	Audio.ui("error")
	var tw := create_tween()
	var x0 := _pw_dialog.position.x
	tw.tween_property(_pw_dialog, "position:x", x0 - 9.0, 0.045)
	tw.tween_property(_pw_dialog, "position:x", x0 + 9.0, 0.045)
	tw.tween_property(_pw_dialog, "position:x", x0 - 5.0, 0.045)
	tw.tween_property(_pw_dialog, "position:x", x0, 0.045)


func _unlock_tape02() -> void:
	_pw_open = false
	_pw_dialog.visible = false
	_modal.visible = _power_open
	_pw_field.text = ""
	_pw_field.release_focus()
	_pw_error.visible = false
	_tape02_unlocked = true
	Game.set_flag("tape_oribela_unlocked", true)
	if not Fita02Save.existe():
		Fita02Save.new().gravar()                 # a partir daqui a fita é do jogador, mesmo se ele rebobinar a primeira
	_refresh_apps()
	toast("FITA_02 — ORIBELA NARCISO  ·  DESBLOQUEADA")


func password_open() -> bool:
	return _pw_open


func password_field() -> LineEdit:
	return _pw_field


func password_error_visible() -> bool:
	return _pw_error != null and _pw_error.visible


# ------------------------------------------------------------------ desligar

func open_power_dialog() -> void:
	if _power_dialog == null or _pw_open or _t2_open:
		return
	_close_menu()
	_power_open = true
	_modal.visible = true
	_power_dialog.visible = true
	((_power_dialog.find_children("*", "Button", true, false)[0]) as Button).call_deferred("grab_focus")


func close_power_dialog() -> void:
	if not _power_open:
		return
	_power_open = false
	_power_dialog.visible = false
	_modal.visible = _pw_open


func power_open() -> bool:
	return _power_open


# ------------------------------------------------------------------ avisos

func toast(text: String) -> void:
	if _toast_label == null:
		return
	_toast_label.text = text
	_toast_panel.visible = true
	_toast_timer = 3.4
	if not _quiet:
		Audio.ui("notify")


func _toast(text: String) -> void:
	toast(text)


func toast_text() -> String:
	return _toast_label.text if _toast_label != null and _toast_panel.visible else ""


# ------------------------------------------------------------------ ciclo

func _on_visibility_changed() -> void:
	if not visible:
		return
	_sync_flags()
	_refresh_apps()
	call_deferred("_default_focus")


func _default_focus() -> void:
	if not visible or _pw_open or _power_open or _t2_open:
		return
	var f := app_node("files")
	if f != null and is_open("files") and _active == "files":
		var t: Control = f.call("tile_control", "tape0")
		if t != null:
			t.grab_focus()


func _process(delta: float) -> void:
	_tick += delta
	_battery = maxf(0.0, _battery - delta * 0.012)
	_file_size += delta * 2.4
	if _bat_label != null:
		var pct := int(round(clampf(_battery, 0.0, 100.0)))
		_bat_label.text = "%d%%" % pct
		_bat_label.add_theme_color_override("font_color", OsTheme.WARN if pct <= 20 else OsTheme.INK)
	if _rec_dot != null:
		_rec_dot.modulate.a = 1.0 if fmod(_tick, 1.0) < 0.6 else 0.25
	_sync_t += delta
	if _sync_t >= 0.5:
		_sync_t = 0.0
		var d1 := _tape01_done
		var d2 := _tape02_unlocked
		_sync_flags()
		if d1 != _tape01_done or d2 != _tape02_unlocked:
			_refresh_apps()
		var fa := app_node("files")
		if fa != null:
			fa.call("tick")
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_on_global_click(mb.position)
		return
	var ek := event as InputEventKey
	if ek == null or not ek.pressed or ek.echo:
		return
	var k := ek.keycode
	if k == KEY_ESCAPE:
		if _pw_open:
			_close_password_prompt()
		elif _t2_open:
			close_tape2_dialog()
		elif _power_open:
			close_power_dialog()
		elif menu_open():
			_close_menu()
		elif _active != "":
			close_app(_active)
		get_viewport().set_input_as_handled()
		return
	if _pw_open or _power_open or _t2_open:
		return
	var fo := get_viewport().gui_get_focus_owner()
	if fo is LineEdit or fo is TextEdit:
		return
	if k == KEY_1:
		_on_tape_pressed(0)


func _on_global_click(pos: Vector2) -> void:
	if menu_open() and not _menu.get_global_rect().has_point(pos) and not _menu_btn.get_global_rect().has_point(pos):
		_close_menu()
	if _pw_open or _power_open or _t2_open:
		return
	for i in range(_order.size() - 1, -1, -1):
		var id := str(_order[i])
		if not _windows.has(id):
			continue
		var w: Control = _windows[id]
		if w.visible and w.get_global_rect().has_point(pos):
			if _active != id:
				focus_app(id)
			return
