class_name AsFitasFloorPanel
extends CanvasLayer
## Painel do elevador de 15 paradas.
## Não é HUD: é o painel metálico que o Carlito aperta. O painel só abre
## depois que o mapa do corredor foi retirado; 8 e 11 estão sem carga.

signal floor_selected(floor_num: int)
signal closed

var _floors: Array = []
const DEAD_FLOORS := [-3, -1]
const MAP_FLOOR := 7
const FLOOR_QUESTIONS := {
	0: "Quem apertou o elevador antes de você?",
	1: "O que Lynnus guardava no armário?",
	2: "Para onde foram as transferências da gaveta 0712?",
	3: "O que a fita do Arquivo mostra?",
	4: "De quem é a caixa de música?",
	5: "Quem acendeu a vela da Capela?",
	6: "Quem desligou a energia do prédio?",
	7: "O que o mapa esconde?",
	8: "O que falta no varal da Lavanderia?",
	9: "O que a bancada do Quarto? revela?",
	10: "O que dorme na Crisálida?",
}

var _active := false
var _current_floor := 0
var _has_map := false
var _root: Control
var _grid: GridContainer
var _status: Label
var _questions: Label
var _buttons: Array[Button] = []


func _ready() -> void:
	layer = 146
	process_mode = Node.PROCESS_MODE_ALWAYS
	_floors = Game.FLOOR_ORDER.duplicate()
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
	top.add_theme_color_override("font_color", HorrorUI.DIM)
	col.add_child(top)

	var title := Label.new()
	title.text = "SELETOR DE ANDAR"
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", HorrorUI.INK)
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
	sub.add_theme_color_override("font_color", HorrorUI.DIM)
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

	for n in _floors:
		var b := Button.new()
		b.custom_minimum_size = Vector2(116, 52)
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_override("font", UiFonts.mono())
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_color", HorrorUI.INK)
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
	_status.add_theme_color_override("font_color", HorrorUI.DIM)
	col.add_child(_status)
	_questions = Label.new()
	_questions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_questions.custom_minimum_size.x = 630
	_questions.add_theme_font_override("font", UiFonts.mono())
	_questions.add_theme_font_size_override("font_size", 11)
	_questions.add_theme_color_override("font_color", Color(0.86, 0.66, 0.32, 0.95))
	col.add_child(_questions)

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
	note.text = "-3/-1: SEM ACESSO  ·  8: LAVANDERIA (ENERGIA)  ·  11: RECUSA"
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	note.add_theme_font_override("font", UiFonts.mono())
	note.add_theme_font_size_override("font_size", 11)
	note.add_theme_color_override("font_color", HorrorUI.DIM)
	actions.add_child(note)


func open(current_floor: int, has_map: bool) -> void:
	# Game.run.floor é a fonte única; o parâmetro fica só como fallback.
	_current_floor = int(Game.run.get("floor", current_floor))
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
	# No painel do elevador só os andares — sem o nome da sala.
	_status.text = "ANDAR ATUAL: %d  ·  %s" % [
		_current_floor,
		"MAPA NA MÃO: 7 LIBERADO" if _has_map else "ANDAR 7 PRECISA DO MAPA",
	]
	var qparts: Array = []
	for qn in FLOOR_QUESTIONS:
		qparts.append("%d ° %s" % [int(qn), str(FLOOR_QUESTIONS[qn])])
	_questions.text = "MAPA DE PERGUNTAS  —  " + "   ·   ".join(qparts)
	for i in range(_floors.size()):
		var n: int = _floors[i]
		var b: Button = _buttons[i]
		var dead := n in DEAD_FLOORS or (n == 8 and not bool(Game.get_flag("valves_done", false)))
		var refused := n == 11
		var locked := n == MAP_FLOOR and not _has_map
		var current := n == _current_floor
		var fallen := bool(Game.get_flag("elevator_fallen", false))
		b.text = _floor_label(n)
		b.disabled = dead or locked or current or fallen
		var tip := "ANDAR %d" % n
		var sobrecarga := (n == 3 and not bool(Game.get_flag("archive_open", false))) or (n in [4, 5] and not bool(Game.get_flag("archive_box_open", false)))
		if fallen and not current:
			tip = "QUEDA — elevador principal fora de serviço"
		elif n == 8:
			tip = "LAVANDERIA — SEM CARGA (religue a energia)" if not bool(Game.get_flag("valves_done", false)) else "ANDAR 8 — LAVANDERIA"
		elif n == 9:
			tip = "CARGA — Quarto? só pelo elevador de carga"
		elif refused:
			tip = "SEM CARGA — O ELEVADOR RECUSA"
		elif locked:
			tip = "PRECISA DO MAPA"
		elif sobrecarga and not current:
			tip = "SOBRECARGA — religue o painel no Arquivo Morto"
		elif current:
			tip = "ANDAR ATUAL"
		b.tooltip_text = tip


func _room_name(n: int) -> String:
	var rooms: Array = Game.rooms_for(n)
	return str(rooms[0]) if not rooms.is_empty() else ""


func _short_room(room: String) -> String:
	match room:
		"ACHADOS E PERDIDOS":
			return "ACHADOS"
		"SALA DE MÁQUINAS":
			return "MÁQUINAS"
		"ARQUIVO MORTO":
			return "ARQUIVO"
	return room


func _floor_label(n: int) -> String:
	# Só o número do andar (o nome da sala não aparece no painel).
	return ("B%d" % abs(n)) if n < 0 else ("%02d" % n)


func _choose(n: int) -> void:
	if not _active:
		return
	if n in DEAD_FLOORS or (n == 8 and not bool(Game.get_flag("valves_done", false))) or (n == MAP_FLOOR and not _has_map) or n == _current_floor:
		return
	Audio.play_sfx("keypad_beep", -12.0)
	floor_selected.emit(n)


func _input(_event: InputEvent) -> void:
	# O ESC é fechado por AsFitasMain, dono único do estado modal. Dois
	# handlers davam toggle duplo no mesmo evento.
	pass
