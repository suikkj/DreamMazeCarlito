class_name AsFitasPause
extends CanvasLayer
## Tela 06 — pausa GUI v6 "fita de venda" (reforma 20/12/2026). Cena congelada + vinheta
## + degradê lateral; título `Pausado` em Cinzel 54; metadado `fita 01 · sala · 0:00:00`
## em Plex Mono 15; missão em curso (`objetivo · …`); os 4 comandos agora são BOTÕES DE
## VERDADE (UiButton com painel/borda/acento/varredura de scanline no hover) dentro de
## uma moldura (UiPanel); dicas de teclado no rodapé; `● REC` piscando no topo direito.
## Saíram: o traço "—" de seleção e a frase "ele não pausa." (pedido do autor).
## API/sinais preservados: `open()`, `resume()`, `set_time()`, `open_settings()`,
## `options_open()`, `close_options()`, `resumed`, `quit_to_desktop`, `_margin`,
## `_resume_button`, `_settings_button`, `_quit_button`, `_options`, `_rewind_button`.

signal resumed
signal quit_to_desktop
signal rewind_requested

var _active := false
var _root: Control
var _margin: MarginContainer
var _menu_panel: UiPanel
var _pause_lbl: Label
var _meta: Label
var _obj_lbl: Label
var _corner_lbl: Label
var _osd_rec: Label
var _resume_button: Button
var _settings_button: Button
var _rewind_button: Button
var _quit_button: Button
var _options: AsFitasOptions
var _quit_armed := false
var _quit_token := 0
var _time_text := "0:00:00"
var _t := 0.0

const ROOM_NAMES := {
	"corredor": "corredor", "escritorio": "escritório", "achados": "achados e perdidos",
	"arquivo": "arquivo", "enfermaria": "enfermaria", "capela": "capela",
	"maquinas": "sala de máquinas", "quarto": "quarto", "crisalida": "crisálida",
	"labirinto": "labirinto", "elevador": "elevador",
}


func _ready() -> void:
	layer = 140
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_apply_margins)
	if not Game.settings_changed.is_connected(_apply_margins):
		Game.settings_changed.connect(_apply_margins)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	# escuridão: a cena pausada aparece escurecida, vinheta radial + degradê lateral
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.78)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	var vig := HorrorUI.vignette(Vector2(0.60, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)
	var side := HorrorUI.side_gradient()
	side.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(side)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_margin)
	_apply_margins()

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	_col_ignore(col)
	_margin.add_child(col)

	# topo: ● REC no canto direito (VCR OSD Mono 22, sangue)
	var top := HBoxContainer.new()
	_col_ignore(top)
	col.add_child(top)
	var top_sp := Control.new()
	top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(top_sp)
	_osd_rec = HorrorUI.rec("● REC")
	top.add_child(_osd_rec)

	var up_gap := Control.new()
	up_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	up_gap.size_flags_stretch_ratio = 0.80
	up_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(up_gap)

	_pause_lbl = HorrorUI.title("Pausado", 54)
	_pause_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(_pause_lbl)

	var g1 := Control.new()
	g1.custom_minimum_size.y = 10
	g1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(g1)
	_meta = HorrorUI.mono("fita 01 · corredor · 0:00:00", 15, HorrorUI.DIM)
	_meta.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(_meta)
	# F3: a missão em curso (a última anotação do diário) também aparece na pausa
	_obj_lbl = HorrorUI.mono("", 17, Color(HorrorUI.INK, 0.7))
	_obj_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_obj_lbl.visible = false
	col.add_child(_obj_lbl)

	var g2 := Control.new()
	g2.custom_minimum_size.y = 26
	g2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(g2)

	# ---- menu emoldurado com botões de verdade
	_menu_panel = UiKit.panel({"bg": Color(0.040, 0.038, 0.034, 0.50), "border": Color(UiKit.INK, 0.24),
		"pad_x": 14, "pad_y": 12, "bracket_len": 14})
	_menu_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(_menu_panel)
	var opts := VBoxContainer.new()
	opts.add_theme_constant_override("separation", 8)
	opts.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	opts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_panel.add_child(opts)

	_resume_button = _make_option("Continuar", resume)
	opts.add_child(_resume_button)
	_settings_button = _make_option("Opções", _open_options)
	opts.add_child(_settings_button)
	# Decisão 1-A do autor (19/12): "voltar ao último ponto" habilitado — liga
	# ao rebobinar existente (_rebobinar_fita no Main: recarrega o local e
	# devolve o jogador ao elevador/último ponto, com o Drifter reiniciado).
	_rewind_button = _make_option("Voltar ao último ponto", _request_rewind)
	opts.add_child(_rewind_button)
	_quit_button = _make_option("Sair para o menu", _request_close)
	opts.add_child(_quit_button)

	var down_gap := Control.new()
	down_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	down_gap.size_flags_stretch_ratio = 0.70
	down_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(down_gap)

	# rodapé: dicas de teclado (o texto "ele não pausa." saiu a pedido do autor)
	var foot := HBoxContainer.new()
	_col_ignore(foot)
	col.add_child(foot)
	var hints := HorrorUI.key_hints(["↑↓", "navegar", "Enter", "confirmar", "Esc", "retomar"])
	foot.add_child(hints)
	var fsp := Control.new()
	fsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fsp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(fsp)
	_corner_lbl = HorrorUI.mono("", 15, HorrorUI.FAINT)
	_corner_lbl.visible = false
	foot.add_child(_corner_lbl)

	_options = AsFitasOptions.new()
	_options.closed.connect(_on_options_closed)
	add_child(_options)


func _col_ignore(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _make_option(text_: String, action: Callable) -> Button:
	var b := UiKit.button(text_, "menu", 44)
	b.custom_minimum_size = Vector2(520, 56)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.set_meta("label", text_.to_lower())
	if action.is_valid():
		b.pressed.connect(action)
	return b


func _apply_margins() -> void:
	if _margin == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	var mx := int(96.0 * s)
	_margin.add_theme_constant_override("margin_left", mx)
	_margin.add_theme_constant_override("margin_right", mx)
	_margin.add_theme_constant_override("margin_top", int(62.0 * s))
	_margin.add_theme_constant_override("margin_bottom", int(70.0 * s))


func _room_name() -> String:
	var loc := ""
	var par := get_parent()
	if par != null and par.get("current_location") != null:
		loc = str(par.get("current_location"))
	# nomes completos do jogo (inclui poço de carga, lavanderia, câmara escura…)
	return str(Game.ROOM_NAMES.get(loc, str(ROOM_NAMES.get(loc, "corredor")))).to_lower()


func _refresh_meta() -> void:
	if _meta != null:
		_meta.text = "fita 01 · %s · %s" % [_room_name(), _time_text]
	if _obj_lbl != null:
		var obj := Game.current_objective()
		_obj_lbl.text = "objetivo  ·  " + obj.to_lower() if obj != "" else ""
		_obj_lbl.visible = obj != ""


func _wire_focus() -> void:
	var list: Array[Button] = [_resume_button, _settings_button, _rewind_button, _quit_button]
	var n := list.size()
	for i in n:
		var b: Button = list[i]
		b.focus_neighbor_top = b.get_path_to(list[(i - 1 + n) % n])
		b.focus_neighbor_bottom = b.get_path_to(list[(i + 1) % n])
		b.focus_next = b.focus_neighbor_bottom
		b.focus_previous = b.focus_neighbor_top


func _open_options() -> void:
	if _options != null:
		_options.open()


## Usados pelo AsFitasMain no Esc: fecha primeiro a tela de Opções (se aberta)
## e só então a pausa — independente da ordem de entrega do input.
func options_open() -> bool:
	return _options != null and _options.visible


func close_options() -> void:
	if _options != null and _options.visible:
		_options.close()


func _on_options_closed() -> void:
	# O Main lê Esc por polling (Input.is_key_pressed em _process). O mesmo
	# apertar que fechou as Opções em _input não pode ser visto como um NOVO
	# Esc no _process do mesmo quadro (isso retomava o jogo). Marca a tecla como
	# já vista; a soltura zera de novo.
	var par := get_parent()
	if par != null and par.get("_esc_down") != null:
		par.set("_esc_down", true)


func open() -> void:
	visible = true
	_active = true
	_quit_armed = false
	_quit_token += 1
	if _quit_button != null:
		HorrorUI.remap_label(_quit_button, "sair para o menu")
	_refresh_meta()
	if _options != null and _options.visible:
		_options.close()
	_wire_focus()
	if _resume_button != null:
		_resume_button.grab_focus()
	UiKit.enter(_root, _menu_panel)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _request_close() -> void:
	if _quit_armed:
		quit_to_desktop.emit()
		return
	_quit_armed = true
	_quit_token += 1
	var token: int = _quit_token
	if _quit_button != null:
		HorrorUI.remap_label(_quit_button, "confirmar?")
	await get_tree().create_timer(3.0).timeout
	if token == _quit_token and _quit_button != null:
		_quit_armed = false
		HorrorUI.remap_label(_quit_button, "sair para o menu")


func _request_rewind() -> void:
	if not _active:
		return
	resume()
	rewind_requested.emit()


func resume() -> void:
	if not _active:
		return
	_active = false
	visible = false
	_quit_token += 1
	_quit_armed = false
	if _quit_button != null:
		HorrorUI.remap_label(_quit_button, "sair para o menu")
	if _options != null and _options.visible:
		_options.close()
	resumed.emit()


## `set_time("00:13")` ou "0:00:13": entra no metadado do topo.
func set_time(text: String) -> void:
	var t := str(text)
	_time_text = ("0:" + t) if t.length() <= 5 else t
	_refresh_meta()


func open_settings() -> void:
	if not _active:
		open()
	if _options != null:
		_options.open()


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	# ● REC pisca a 1 Hz (meio período aceso), como no HUD.
	if _osd_rec != null:
		_osd_rec.modulate.a = 1.0 if fmod(_t, 1.0) < 0.5 else 0.35
