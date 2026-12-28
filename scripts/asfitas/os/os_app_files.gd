extends HBoxContainer
## Explorador de arquivos do KALI-OS: Início, Fitas, Documentos e Lixeira.

const OsTheme := preload("res://scripts/asfitas/os/os_theme.gd")
const OsIcon := preload("res://scripts/asfitas/os/os_icon.gd")
const OsTile := preload("res://scripts/asfitas/os/os_tile.gd")
const AppAlbum := preload("res://scripts/asfitas/os/os_app_album.gd")

const PLACES := [
	["inicio", "Início", "home"],
	["fitas", "Fitas", "folder"],
	["documentos", "Documentos", "doc"],
	["lixeira", "Lixeira", "trash"],
]
const PATHS := {
	"inicio": "/ home / eris",
	"fitas": "/ home / eris / fitas",
	"documentos": "/ home / eris / documentos",
	"lixeira": "/ home / eris / .lixeira",
}

var shell: Node
var location := "fitas"
var _grid: HFlowContainer
var _path: Label
var _status: Label
var _side: Dictionary = {}
var _tiles: Array = []
var _hist: Array = ["fitas"]
var _hpos := 0
var _btn_back: Button
var _btn_fwd: Button
var _btn_up: Button
var _sel_id := ""


func setup(sh: Node) -> void:
	shell = sh
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 0)
	_build_sidebar()
	_build_main()
	refresh()


func _section(text: String) -> Label:
	var l := OsTheme.label(text, 12, OsTheme.DIM)
	l.custom_minimum_size.y = 26.0
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	l.add_theme_constant_override("line_spacing", 0)
	return l


func _side_button(text: String, icon_kind: String) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 34.0
	b.add_theme_font_override("font", OsTheme.mono())
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", OsTheme.INK)
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", OsTheme.INK)
	b.add_theme_color_override("font_focus_color", OsTheme.INK)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var hov := OsTheme.box(Color(1, 1, 1, 0.05), OsTheme.CLEAR, 0, 0)
	hov.content_margin_left = 44.0
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("pressed", hov)
	b.add_theme_stylebox_override("focus", OsTheme.box(OsTheme.CLEAR, OsTheme.SEL_LINE, 1, 0))
	_side_style(b, false)
	var ic := OsIcon.new()
	ic.call("setup", icon_kind, 20.0)
	ic.position = Vector2(16.0, 7.0)
	b.add_child(ic)
	return b


func _side_style(b: Button, selected: bool) -> void:
	var st: StyleBoxFlat
	if selected:
		st = OsTheme.box_sides(OsTheme.SEL, OsTheme.TV, 3, 0, 0, 0)
	else:
		st = OsTheme.box(OsTheme.CLEAR, OsTheme.CLEAR, 0, 0)
	st.content_margin_left = 44.0
	b.add_theme_stylebox_override("normal", st)


func _build_sidebar() -> void:
	var sb := PanelContainer.new()
	sb.custom_minimum_size.x = 190.0
	var st := OsTheme.box_sides(OsTheme.SIDE_BG, OsTheme.FAINT, 0, 0, 1, 0)
	st.content_margin_top = 12.0
	st.content_margin_bottom = 12.0
	sb.add_theme_stylebox_override("panel", st)
	add_child(sb)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	sb.add_child(vb)
	var s1 := _section("   LOCAIS")
	vb.add_child(s1)
	for p: Array in PLACES:
		var b := _side_button(str(p[1]), str(p[2]))
		b.pressed.connect(_go.bind(str(p[0])))
		vb.add_child(b)
		_side[str(p[0])] = b
	vb.add_child(_section("   DISPOSITIVOS"))
	var dev := _side_button("/secure (T.U.R.)", "device")
	dev.pressed.connect(func() -> void: shell.call("toast", "Permissão negada."))
	vb.add_child(dev)


func _nav_button(kind: String, cb: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(36, 30)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("normal", OsTheme.box(Color(1, 1, 1, 0.035), OsTheme.FAINT, 1, 3))
	b.add_theme_stylebox_override("hover", OsTheme.box(Color(1, 1, 1, 0.10), OsTheme.FAINT, 1, 3))
	b.add_theme_stylebox_override("pressed", OsTheme.box(OsTheme.SEL, OsTheme.SEL_LINE, 1, 3))
	b.add_theme_stylebox_override("disabled", OsTheme.box(Color(1, 1, 1, 0.01), OsTheme.FAINT, 1, 3))
	var g := OsIcon.new()
	g.call("setup", kind, 20.0)
	g.position = Vector2(8.0, 5.0)
	b.add_child(g)
	b.pressed.connect(cb)
	return b


func _build_main() -> void:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	add_child(col)
	var tool := PanelContainer.new()
	tool.custom_minimum_size.y = 48.0
	var ts := OsTheme.box_sides(OsTheme.WIN_BG2, OsTheme.FAINT, 0, 0, 0, 1)
	ts.content_margin_left = 14.0
	ts.content_margin_right = 14.0
	tool.add_theme_stylebox_override("panel", ts)
	col.add_child(tool)
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 6)
	tool.add_child(th)
	_btn_back = _nav_button("back", _nav.bind(-1))
	_btn_fwd = _nav_button("forward", _nav.bind(1))
	_btn_up = _nav_button("up", _up)
	th.add_child(_btn_back)
	th.add_child(_btn_fwd)
	th.add_child(_btn_up)
	var pp := PanelContainer.new()
	pp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ps := OsTheme.box(OsTheme.INPUT_BG, OsTheme.FAINT, 1, 3)
	ps.content_margin_left = 12.0
	ps.content_margin_right = 12.0
	ps.content_margin_top = 5.0
	ps.content_margin_bottom = 5.0
	pp.add_theme_stylebox_override("panel", ps)
	_path = OsTheme.label("", 14, OsTheme.INK)
	pp.add_child(_path)
	th.add_child(pp)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var bg := PanelContainer.new()
	bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bg.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bg.add_theme_stylebox_override("panel", OsTheme.box(OsTheme.WIN_BG2))
	col.add_child(scroll)
	scroll.add_child(bg)
	var mc := MarginContainer.new()
	mc.add_theme_constant_override("margin_left", 24)
	mc.add_theme_constant_override("margin_top", 22)
	mc.add_theme_constant_override("margin_right", 24)
	mc.add_theme_constant_override("margin_bottom", 22)
	mc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bg.add_child(mc)
	_grid = HFlowContainer.new()
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 12)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mc.add_child(_grid)
	var sbar := PanelContainer.new()
	sbar.custom_minimum_size.y = 30.0
	var ss := OsTheme.box_sides(OsTheme.SIDE_BG, OsTheme.FAINT, 0, 1, 0, 0)
	ss.content_margin_left = 14.0
	ss.content_margin_right = 14.0
	sbar.add_theme_stylebox_override("panel", ss)
	col.add_child(sbar)
	_status = OsTheme.label("", 12, OsTheme.DIM)
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sbar.add_child(_status)


func _add(kind: String, name_text: String, sub_text: String, data: Dictionary, accent: Color = Color(0.616, 0.706, 0.910)) -> Control:
	var t := OsTile.new()
	_grid.add_child(t)
	t.call("setup", kind, name_text, sub_text, false, accent)
	t.data = data
	t.connect("selected", _on_selected)
	t.connect("activated", _on_activated)
	_tiles.append(t)
	return t


func refresh() -> void:
	for c in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	_tiles.clear()
	match location:
		"inicio":
			_add("folder", "fitas", "pasta", {"id": "dir:fitas"})
			_add("folder", "documentos", "pasta", {"id": "dir:documentos"})
		"fitas":
			for i in 3:
				var inf: Dictionary = shell.call("tape_info", i)
				var t := _add(str(inf["kind"]), str(inf["name"]), str(inf["sub"]), {"id": "tape%d" % i}, inf["accent"])
				t.call("set_locked", bool(inf["locked"]))
				t.call("set_rec", bool(inf["rec"]))
				t.call("set_sub", str(inf["sub"]), inf["sub_color"])
			var t40: Dictionary = shell.call("tomada40_info")
			var q := _add(str(t40["kind"]), str(t40["name"]), str(t40["sub"]), {"id": "tomada40"}, t40["accent"])
			q.call("set_sub", str(t40["sub"]), t40["sub_color"])
			var kb := float(str(shell.call("leia_me_text")).to_utf8_buffer().size()) / 1024.0
			_add("doc", "leia-me.txt", "texto · %s KB" % ("%.1f" % kb).replace(".", ","), {"id": "leia"})
		"documentos":                              # o que sobra das fitas: a etiqueta da segunda e as fotos dela
			if bool(shell.call("tape01_done")):
				_add("doc", "etiqueta_02.txt", "texto · 0,4 KB", {"id": "etiqueta"})
			var nf := AppAlbum.fotos().size()
			if nf > 0:
				_add("folder", "álbum", "%d foto%s" % [nf, "" if nf == 1 else "s"], {"id": "album"})
			if _tiles.is_empty():
				_grid.add_child(OsTheme.label("pasta vazia", 14, OsTheme.DIM))
		_:
			_grid.add_child(OsTheme.label("a lixeira está vazia", 14, OsTheme.DIM))
	for p: Array in PLACES:
		_side_style(_side[str(p[0])] as Button, str(p[0]) == location)
	_path.text = str(PATHS.get(location, "/"))
	_btn_back.disabled = _hpos <= 0
	_btn_fwd.disabled = _hpos >= _hist.size() - 1
	_btn_up.disabled = location == "inicio"
	_update_status()
	if _sel_id != "":
		for t: Control in _tiles:
			if str(t.data.get("id", "")) == _sel_id:
				t.call("set_selected", true)


func _update_status() -> void:
	if _status == null:
		return
	match location:
		"fitas":
			var prot := "1 protegido" if not bool(shell.call("tape02_unlocked")) else "nenhum protegido"
			_status.text = "5 itens   ·   %s   ·   1 gravando" % prot
		"inicio":
			_status.text = "2 itens"
		_:
			_status.text = "%d ite%s" % [_tiles.size(), "m" if _tiles.size() == 1 else "ns"]


## Chamado pelo desktop a cada meio segundo: só atualiza o texto vivo da FITA_03.
func tick() -> void:
	if location != "fitas":
		return
	for t: Control in _tiles:
		if str(t.data.get("id", "")) == "tape2":
			var inf: Dictionary = shell.call("tape_info", 2)
			t.call("set_sub", str(inf["sub"]), inf["sub_color"])


func selected_id() -> String:
	return _sel_id


func tile_count() -> int:
	return _tiles.size()


func tile_sub(tile_id: String) -> String:
	for t: Control in _tiles:
		if str(t.data.get("id", "")) == tile_id:
			return str(t.call("sub_text"))
	return ""


func tile_control(tile_id: String) -> Control:
	for t: Control in _tiles:
		if str(t.data.get("id", "")) == tile_id:
			return t
	return null


func _on_selected(t: Control) -> void:
	_sel_id = str(t.data.get("id", ""))
	for o: Control in _tiles:
		o.call("set_selected", o == t)


func _on_activated(t: Control) -> void:
	activate(str(t.data.get("id", "")))


func activate(tile_id: String) -> void:
	if tile_id.begins_with("dir:"):
		_go(tile_id.trim_prefix("dir:"))
		return
	match tile_id:
		"tape0":
			shell.call("open_app", "player")
		"tape1":
			shell.call("_on_tape_pressed", 1)
		"tape2":
			shell.call("_on_tape_pressed", 2)
		"tomada40":
			shell.call("_on_tomada40_pressed")
		"leia":
			shell.call("open_app", "text")
		"etiqueta", "album":
			shell.call("open_app", tile_id)


func _go(loc: String) -> void:
	if loc == location:
		return
	Audio.ui("hdd")
	_hist = _hist.slice(0, _hpos + 1)
	_hist.append(loc)
	_hpos = _hist.size() - 1
	location = loc
	_sel_id = ""
	refresh()


func _nav(step: int) -> void:
	var np := _hpos + step
	if np < 0 or np >= _hist.size():
		return
	_hpos = np
	location = str(_hist[_hpos])
	_sel_id = ""
	refresh()


func _up() -> void:
	if location != "inicio":
		_go("inicio")


func _unhandled_key_input(event: InputEvent) -> void:
	var ek := event as InputEventKey
	if ek == null or not ek.pressed or ek.echo or ek.keycode != KEY_BACKSPACE:
		return
	if str(shell.call("active_window")) != "files":
		return
	_up()
	get_viewport().set_input_as_handled()
