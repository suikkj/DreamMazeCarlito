class_name AsFitasPause
extends CanvasLayer
## Tela 06 — pausa VCR found-footage v3 (doc DIRECAO-ARTE-UI-FOUND-FOOTAGE §4.6).
##
## Fotograma congelado (o mundo já pausa; só um véu leve), `❚❚ PAUSE` gigante
## piscando 1 Hz no topo esquerdo, contador `0:mm:ss` + `SP` + data no topo
## direito, etiqueta de fita (`FITA 01 — CARLITO PASCOAL`) no rodapé esquerdo e
## a lista `CONTINUAR` / `OPÇÕES` / `FECHAR A FITA` em VCR OSD com seleção em
## bloco invertido. `OPÇÕES` abre a tela convencional `AsFitasOptions` (tela azul
## de VCR). API/sinais preservados: `open()`, `resume()`, `set_time(text)`,
## `open_settings()`, `resumed`, `quit_to_desktop`.

signal resumed
signal quit_to_desktop

var _active := false
var _root: Control
var _margin: MarginContainer
var _time: Label
var _date: Label
var _sp: Label
var _pause_lbl: Label
var _resume_button: Button
var _settings_button: Button
var _quit_button: Button
var _options: AsFitasOptions
var _quit_armed := false
var _quit_token := 0
var _t := 0.0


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

	# Fotograma congelado: o mundo pausado continua visível, só escurecido de leve.
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(FoundFootageUI.TAPE_BLACK, 0.40)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_margin)
	_apply_margins()

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(col)

	# ---- topo: ❚❚ PAUSE (96 px, pisca 1 Hz) … contador + SP + data
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 24)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	_pause_lbl = FoundFootageUI.osd_label("❚❚ PAUSE", 96, FoundFootageUI.OSD_WHITE)
	top.add_child(_pause_lbl)
	var top_space := Control.new()
	top_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(top_space)
	var tr := VBoxContainer.new()
	tr.add_theme_constant_override("separation", 2)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(tr)
	_time = FoundFootageUI.osd_label("0:00:00", 34, FoundFootageUI.OSD_WHITE)
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr.add_child(_time)
	_sp = FoundFootageUI.osd_label("SP", 22, FoundFootageUI.LCD_OSD)
	_sp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr.add_child(_sp)
	_date = FoundFootageUI.osd_label("17/12/5912  03:13", 22, FoundFootageUI.DATE_AMBER)
	_date.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr.add_child(_date)

	var up_gap := Control.new()
	up_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	up_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(up_gap)

	# ---- lista VCR: CONTINUAR / OPÇÕES / FECHAR A FITA
	var block := VBoxContainer.new()
	block.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	block.add_theme_constant_override("separation", 6)
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(block)

	_resume_button = _make_row("CONTINUAR", resume)
	block.add_child(_resume_button)
	_settings_button = _make_row("OPÇÕES", _open_options)
	block.add_child(_settings_button)
	_quit_button = _make_row("FECHAR A FITA", _request_close)
	block.add_child(_quit_button)

	var down_gap := Control.new()
	down_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	down_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(down_gap)

	# ---- rodapé: etiqueta de fita (esq.) … dicas (dir.)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 18)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	var tag := FoundFootageUI.tape_label("FITA 01 — CARLITO PASCOAL", 30, -1.2)
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(tag)
	var foot_space := Control.new()
	foot_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(foot_space)
	var hint := FoundFootageUI.osd_label("▲▼ SELECIONAR   ENTER CONFIRMAR   ESC VOLTAR", 20, FoundFootageUI.LCD_OSD)
	hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(hint)

	# Tela de opções (convencional, azul de VCR) por cima desta camada.
	_options = AsFitasOptions.new()
	_options.closed.connect(_on_options_closed)
	add_child(_options)


func _make_row(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	FoundFootageUI.apply_vcr_row(b)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 46)
	b.custom_minimum_size = Vector2(640, 62)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.pressed.connect(action)
	return b


func _apply_margins() -> void:
	if _margin == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	var mx := int(96.0 * s)
	var my := int(54.0 * s)
	_margin.add_theme_constant_override("margin_left", mx)
	_margin.add_theme_constant_override("margin_right", mx)
	_margin.add_theme_constant_override("margin_top", my)
	_margin.add_theme_constant_override("margin_bottom", my)


func _wire_focus() -> void:
	var list: Array[Button] = [_resume_button, _settings_button, _quit_button]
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


func _on_options_closed() -> void:
	# O Main lê Esc por polling (Input.is_key_pressed em _process). O mesmo
	# apertar que fechou as Opções em _input não pode ser visto como um NOVO
	# Esc no _process do mesmo quadro (isso retomava o jogo). Marca a tecla como
	# já vista; a soltura zera de novo.
	var par := get_parent()
	if par != null and par.get("_esc_down") != null:
		par.set("_esc_down", true)


## Usados pelo AsFitasMain no Esc: fecha primeiro a tela de Opções (se aberta)
## e só então a pausa — independente da ordem de entrega do input.
func options_open() -> bool:
	return _options != null and _options.visible


func close_options() -> void:
	if _options != null and _options.visible:
		_options.close()


func open() -> void:
	visible = true
	_active = true
	_quit_armed = false
	_quit_token += 1
	if _quit_button != null:
		_quit_button.text = "FECHAR A FITA"
	if _options != null and _options.visible:
		_options.close()
	_wire_focus()
	if _resume_button != null:
		_resume_button.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _request_close() -> void:
	if _quit_armed:
		quit_to_desktop.emit()
		return
	_quit_armed = true
	_quit_token += 1
	var token: int = _quit_token
	if _quit_button != null:
		_quit_button.text = "CONFIRMAR?"
	await get_tree().create_timer(3.0).timeout
	if token == _quit_token and _quit_button != null:
		_quit_armed = false
		_quit_button.text = "FECHAR A FITA"


func resume() -> void:
	if not _active:
		return
	_active = false
	visible = false
	_quit_token += 1
	_quit_armed = false
	if _quit_button != null:
		_quit_button.text = "FECHAR A FITA"
	if _options != null and _options.visible:
		_options.close()
	resumed.emit()


## `set_time("00:13")` ou "0:00:13": mostra no contador do topo direito.
func set_time(text: String) -> void:
	if _time == null:
		return
	var t := str(text)
	if t.length() <= 5:
		_time.text = "0:" + t
	else:
		_time.text = t


func open_settings() -> void:
	if not _active:
		open()
	if _options != null:
		_options.open()


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	# PAUSE pisca 1 Hz (50% duty), como o ponto REC.
	if _pause_lbl != null:
		_pause_lbl.modulate.a = 1.0 if FoundFootageUI.blink() else 0.30


func _input(_event: InputEvent) -> void:
	# ESC da pausa é do AsFitasMain (dono do toggle); a tela de opções trata o
	# próprio ESC antes de chegar aqui.
	pass
