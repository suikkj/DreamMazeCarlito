class_name AsFitasFloorPanel
extends CanvasLayer
## Painel do elevador de 15 paradas.
## Não é HUD: é o painel metálico que o Carlito aperta. O painel só abre
## depois que o mapa do corredor foi retirado; 8 e 11 estão sem carga.

signal floor_selected(floor_num: int)
signal closed

const FLOORS := [-3, -2, -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
const DEAD_FLOORS := [8]
const MAP_FLOOR := 7

var _active := false
var _current_floor := -3
var _has_map := false
var _root: Control
var _grid: GridContainer
var _status: Label
var _buttons: Array[Button] = []


func _ready() -> void:
	layer = 146
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = ArchiveTheme.theme()
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.80)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(690, 570)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.018, 0.027, 0.024, 0.98)
	style.border_color = Color(0.34, 0.46, 0.31, 0.95)
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.75)
	style.shadow_size = 28
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 22)
	panel.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	margin.add_child(col)

	var top := Label.new()
	top.text = "T.U.R. // ELEVADOR DE SERVIÇO"
	top.add_theme_font_override("font", UiFonts.mono())
	top.add_theme_font_size_override("font_size", 13)
	top.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	col.add_child(top)

	var title := Label.new()
	title.text = "SELETOR DE ANDAR"
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", ArchiveTokens.BONE)
	col.add_child(title)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color(0.28, 0.40, 0.30, 0.8)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)

	var sub := Label.new()
	sub.text = "15 PARADAS  ·  -3 A 11  ·  O MAPA LIBERA O ACESSO"
	sub.add_theme_font_override("font", UiFonts.mono())
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	col.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 10
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(spacer)

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_grid)

	for n in FLOORS:
		var b := Button.new()
		b.custom_minimum_size = Vector2(116, 52)
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_override("font", UiFonts.mono())
		b.add_theme_font_size_override("font_size", 18)
		b.add_theme_color_override("font_color", ArchiveTokens.BONE)
		b.add_theme_color_override("font_disabled_color", Color(0.27, 0.31, 0.27))
		b.pressed.connect(_choose.bind(n))
		_grid.add_child(b)
		_buttons.append(b)

	var spacer2 := Control.new()
	spacer2.custom_minimum_size.y = 8
	spacer2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(spacer2)

	_status = Label.new()
	_status.add_theme_font_override("font", UiFonts.mono())
	_status.add_theme_font_size_override("font_size", 13)
	_status.add_theme_color_override("font_color", ArchiveTokens.AMBER)
	col.add_child(_status)

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(fill)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	col.add_child(actions)

	var close_button := Button.new()
	close_button.text = "[ESC] FECHAR"
	close_button.custom_minimum_size = Vector2(170, 34)
	close_button.add_theme_font_override("font", UiFonts.mono())
	close_button.add_theme_font_size_override("font_size", 14)
	close_button.pressed.connect(close)
	actions.add_child(close_button)

	var note := Label.new()
	note.text = "BOTÕES 8 E 11 SEM CARGA. O 11 NÃO ABRE."
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	note.add_theme_font_override("font", UiFonts.mono())
	note.add_theme_font_size_override("font_size", 11)
	note.add_theme_color_override("font_color", ArchiveTokens.MUTED)
	actions.add_child(note)


func open(current_floor: int, has_map: bool) -> void:
	_current_floor = current_floor
	_has_map = has_map
	_refresh()
	visible = true
	_active = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Audio.play_sfx("map_paper", -14.0)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	closed.emit()


func is_active() -> bool:
	return _active


func _refresh() -> void:
	_status.text = "ANDAR ATUAL: %d  ·  %s" % [
		_current_floor,
		"MAPA NA MÃO: 7 LIBERADO" if _has_map else "MAPA AUSENTE: SÓ -3 RESPONDE",
	]
	for i in range(FLOORS.size()):
		var n: int = FLOORS[i]
		var b: Button = _buttons[i]
		var dead := n in DEAD_FLOORS
		var refused := n == 11
		var locked := n == MAP_FLOOR and not _has_map
		var current := n == _current_floor
		b.text = _floor_label(n)
		b.disabled = dead or locked or current
		b.tooltip_text = "INTERDITADO — SEM CARGA" if n == 8 else ("SEM CARGA — O ELEVADOR RECUSA" if refused else ("PRECISA DO MAPA" if locked else ("ANDAR ATUAL" if current else "ANDAR %d" % n)))


func _floor_label(n: int) -> String:
	if n < 0:
		return "B%d" % abs(n)
	return "%02d" % n


func _choose(n: int) -> void:
	if not _active:
		return
	if n in DEAD_FLOORS or (n == MAP_FLOOR and not _has_map) or n == _current_floor:
		return
	Audio.play_sfx("switch", -10.0)
	floor_selected.emit(n)


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()
