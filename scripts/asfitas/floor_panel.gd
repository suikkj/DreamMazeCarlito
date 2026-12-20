class_name AsFitasFloorPanel
extends CanvasLayer
## Painel do elevador de 15 paradas.
## Não é HUD: é o painel que o Carlito aperta. O painel só abre depois que o mapa
## do corredor foi retirado; 8 e 11 estão sem carga.
## F3 (20/12/2026): idioma v5 (sem caixa verde; só tinta, âmbar e vinheta), o
## andar da missão ativa vem destacado (losango âmbar) e o MOTIVO do bloqueio
## aparece escrito embaixo — ao passar o mouse/foco em qualquer andar — em vez de
## ficar só no tooltip. Sem seta nem rota: só o andar (decisão D7).

signal floor_selected(floor_num: int)
signal closed

const Missions := preload("res://scripts/missions.gd")
const DEAD_FLOORS := [-3, -1]
const MAP_FLOOR := 7
const AMBER := Color(0.95, 0.72, 0.32)
# (reforma 20/12/2026) o 'mapa de perguntas' do commit 7d87ae2 saiu do painel a pedido do autor.

var _floors: Array = []
var _active := false
var _current_floor := 0
var _has_map := false
var _root: Control
var _grid: GridContainer
var _status: Label
var _reason: Label
var _buttons: Array[Button] = []
var _tips: Array[String] = []
var _blocked: Array[bool] = []
var _dest_floor := -99
var _default_reason := ""


func _ready() -> void:
	layer = 146
	process_mode = Node.PROCESS_MODE_ALWAYS
	_floors = Game.FLOOR_ORDER.duplicate()
	_build()
	visible = false


func _mono(l: Label, size: int, color: Color) -> void:
	l.add_theme_font_override("font", UiFonts.mono())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.012, 0.012, 0.014, 0.90)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	var vig := HorrorUI.vignette(Vector2(0.50, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(700, 0)
	col.add_theme_constant_override("separation", 6)
	center.add_child(col)

	var top := Label.new()
	top.text = "T.U.R. // ELEVADOR DE SERVIÇO"
	_mono(top, 14, Color(HorrorUI.INK, 0.74))
	col.add_child(top)

	var title := HorrorUI.title("SELETOR DE ANDAR", 40)
	title.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(title)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color(0.56, 0.14, 0.11, 0.65)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)

	var sub := Label.new()
	sub.text = "15 PARADAS  ·  -3 A 11  ·  O MAPA LIBERA O ACESSO"
	_mono(sub, 14, Color(HorrorUI.INK, 0.74))
	col.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 10
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(spacer)

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	_grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(_grid)

	for i in range(_floors.size()):
		var n: int = _floors[i]
		var b := Button.new()
		b.custom_minimum_size = Vector2(126, 58)
		b.focus_mode = Control.FOCUS_ALL
		b.pressed.connect(_choose.bind(n))
		b.mouse_entered.connect(_show_reason.bind(i))
		b.focus_entered.connect(_show_reason.bind(i))
		b.mouse_exited.connect(_show_default_reason)
		_grid.add_child(b)
		_buttons.append(b)
		_tips.append("")
		_blocked.append(false)

	var spacer2 := Control.new()
	spacer2.custom_minimum_size.y = 6
	spacer2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(spacer2)

	_status = Label.new()
	_mono(_status, 15, Color(HorrorUI.INK, 0.82))
	col.add_child(_status)

	_reason = Label.new()
	_mono(_reason, 17, HorrorUI.INK)
	_reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reason.custom_minimum_size = Vector2(700, 60)
	col.add_child(_reason)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	col.add_child(actions)

	var close_button := Button.new()
	close_button.text = "[ESC] FECHAR"
	close_button.custom_minimum_size = Vector2(170, 38)
	close_button.pressed.connect(close)
	HorrorUI.outline_button(close_button, "plain", 16)
	actions.add_child(close_button)

	var note := Label.new()
	note.text = "-3/-1: SEM ACESSO  ·  8: LAVANDERIA (ENERGIA)  ·  11: RECUSA"
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mono(note, 14, Color(HorrorUI.INK, 0.78))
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
	var fallen := bool(Game.get_flag("elevator_fallen", false))
	_dest_floor = Missions.active_floor()
	for i in range(_floors.size()):
		var n: int = _floors[i]
		var b: Button = _buttons[i]
		for old in b.get_children():
			old.queue_free()
		var dead := n in DEAD_FLOORS or (n == 8 and not bool(Game.get_flag("valves_done", false)))
		var refused := n == 11
		var locked := n == MAP_FLOOR and not _has_map
		var current := n == _current_floor
		b.text = _floor_label(n)
		b.disabled = dead or locked or current or fallen
		var tip := "ANDAR %d" % n
		var blocked := false
		var sobrecarga := (n == 3 and not bool(Game.get_flag("archive_open", false))) or (n in [4, 5] and not bool(Game.get_flag("archive_box_open", false)))
		if fallen and not current:
			tip = "QUEDA — elevador principal fora de serviço"
			blocked = true
		elif n == 8:
			blocked = not bool(Game.get_flag("valves_done", false))
			tip = "LAVANDERIA — SEM CARGA (religue a energia)" if blocked else "ANDAR 8 — LAVANDERIA"
		elif n == 9:
			tip = "CARGA — Quarto? só pelo elevador de carga"
			blocked = true
		elif refused:
			tip = "SEM CARGA — O ELEVADOR RECUSA"
			blocked = true
		elif locked:
			tip = "PRECISA DO MAPA"
			blocked = true
		elif sobrecarga and not current:
			blocked = true
			if n == 3:
				tip = "SOBRECARGA — o elevador não para no andar 3. Use a escada de emergência dos Achados."
			else:
				tip = "SOBRECARGA — religue o painel no Arquivo Morto primeiro."
		elif current:
			tip = "ANDAR ATUAL"
		b.tooltip_text = tip
		_tips[i] = tip
		_blocked[i] = blocked
		var is_dest := n == _dest_floor and not current
		HorrorUI.outline_button(b, "current" if current else ("dest" if is_dest else "plain"), 24)
		if is_dest:
			var pin := _Pin.new()
			pin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			b.add_child(pin)
	# texto padrão (sem mouse): o destino da missão ou a queda do elevador
	if fallen:
		_default_reason = "QUEDA — o elevador principal está fora de serviço. O caminho é o elevador de carga, na Sala de Máquinas."
	elif _dest_floor != -99:
		var loc := Game.location_for_floor(_dest_floor)
		var room := str(Game.ROOM_NAMES.get(loc, loc.to_upper()))
		_default_reason = "DESTINO DA MISSÃO  ·  ANDAR %s  ·  %s" % [Game.floor_label(_dest_floor), room]
		if _dest_floor == _current_floor:
			_default_reason = "DESTINO DA MISSÃO  ·  você já está no andar certo"
		else:
			var di := _floors.find(_dest_floor)
			if di >= 0 and _blocked[di]:
				_default_reason += "\n" + _tips[di]
	else:
		_default_reason = "Escolha um andar."
	_show_default_reason()


func _show_reason(i: int) -> void:
	if _reason != null and i >= 0 and i < _tips.size():
		var n: int = _floors[i]
		var txt := _tips[i]
		if n == _dest_floor and n != _current_floor:
			txt = "DESTINO DA MISSÃO  ·  " + txt
		_reason.text = txt


func _show_default_reason() -> void:
	if _reason != null:
		_reason.text = _default_reason


## Texto visível do motivo/destino (QA).
func reason_text() -> String:
	return _reason.text if _reason != null else ""


func dest_floor() -> int:
	return _dest_floor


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


## Losango âmbar no canto do botão do andar de destino (vetor: a fonte não tem ◆).
class _Pin extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(size.x - 13.0, 13.0)
		var r := 6.0
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)]), Color(0.95, 0.72, 0.32))
