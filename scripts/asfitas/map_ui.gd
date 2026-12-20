class_name AsFitasMap
extends CanvasLayer
## Planta de papel do arquivo. Sem minimapa, sem ícone do inimigo.
## Reforma 20/12/2026 (a06_mapa) — leitura imediata: papel RETO, grande e claro,
## UMA lista de andares (seletor com andar atual, destino e você), título grande,
## VOCÊ com direção e DESTINO com pulso, zoom pela roda (ou Q/E, + / -) e arraste
## com o botão esquerdo; R ou duplo clique recentra. A tecla do mapa é lida do
## InputMap (ação "map"), nunca escrita fixa. Regra D7 preservada: o mapa aponta
## o ANDAR do destino (e a porta da sala desse andar), nunca um caminho escondido.

const Missions := preload("res://scripts/missions.gd")

signal closed

# --- papel e tintas do mapa (contraste tinta/papel >= 7:1 — medido na fase `mapa`)
const PAPER := Color(0.905, 0.862, 0.745)         # papel iluminado
const PLAN_BG := Color(0.878, 0.832, 0.708)       # fundo do desenho (dentro do papel)
const INK := Color(0.105, 0.090, 0.065)           # tinta preta
const RED := Color(0.470, 0.065, 0.040)           # tinta vermelha: destino, elevador, porta
const BLUE := Color(0.045, 0.240, 0.380)          # tinta azul: você
const AMBER := Color(0.480, 0.270, 0.030)         # tinta âmbar: caminho sugerido
# --- marcadores na tela escura (lista / legenda / dicas)
const AMBER_UI := Color(0.95, 0.72, 0.32)
const RED_UI := Color(0.93, 0.42, 0.32)
const BLUE_UI := Color(0.40, 0.72, 0.88)
const PULSE_SECS := 1.4
const ZOOM_MIN := 1.0
const ZOOM_MAX := 4.0

var _active := false
var _current := ""
var _visited: Array[String] = []
var _objective := ""
var _root: Control
var _dim: ColorRect
var _glow: TextureRect
var _drawing: MapPaper
var _head: VBoxContainer
var _sub_row: HBoxContainer
var _hint: Label
var _layer_floor := -2
var objective_floor := -99
var _player_floor := 0
var _player_pos := Vector3.ZERO
var _player_yaw := 0.0
var _player_loc := ""
var _osd: Dictionary = {}
var _title_lbl: Label
var _sub_lbl: Label
var _dest_lbl: Label
var _floors_box: FloorList
var _floor_buttons := {}
var _legend: LegendBox
var _rec: Label
var _hint_keys: HBoxContainer
var _t := 0.0
var _s := 1.0
var _ui := Rect2()


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_apply_layout)
	if not Game.settings_changed.is_connected(_apply_layout):
		Game.settings_changed.connect(_apply_layout)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_dim = ColorRect.new()
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.color = Color(0.014, 0.013, 0.012, 0.95)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_dim)
	var vig := HorrorUI.vignette(Vector2(0.62, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)
	# halo quente atrás do papel: é a luz da sala que ilumina o mapa (não escurece o papel)
	_glow = TextureRect.new()
	_glow.texture = HorrorUI.soft_glow_texture(Color(1.0, 0.86, 0.62), 0.12)
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.material = HorrorUI.dither_material()
	_root.add_child(_glow)

	# cabeçalho: título grande do andar + linha (planta · destino da missão)
	_head = VBoxContainer.new()
	_head.add_theme_constant_override("separation", 2)
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_head)
	_title_lbl = HorrorUI.title("ANDAR 00", 54)
	_title_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_head.add_child(_title_lbl)
	_sub_row = HBoxContainer.new()
	_sub_row.add_theme_constant_override("separation", 30)
	_sub_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_head.add_child(_sub_row)
	_sub_lbl = HorrorUI.mono("", 23, Color(HorrorUI.INK, 0.88))
	_sub_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_sub_row.add_child(_sub_lbl)
	_dest_lbl = HorrorUI.mono("", 21, RED_UI)
	_dest_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_sub_row.add_child(_dest_lbl)

	# coluna esquerda: UMA lista de andares (o seletor) + legenda
	_floors_box = FloorList.new()
	_root.add_child(_floors_box)
	var fl_rev: Array = floors_list()
	for f in fl_rev:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.set_meta("floor", int(f))
		b.text = _row_text(int(f))
		_style_row(b)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(_select_floor.bind(int(f)))
		_floors_box.add_child(b)
		_floor_buttons[int(f)] = b
	_legend = LegendBox.new()
	_root.add_child(_legend)

	# dicas no rodapé (tecla do mapa lida do InputMap)
	_hint_keys = HorrorUI.key_hints(_hint_entries())
	_root.add_child(_hint_keys)

	# ● REC no topo direito
	_rec = HorrorUI.rec("● REC")
	_root.add_child(_rec)

	# papel (planta) — por cima do fundo, com a vista recortada dentro
	_drawing = MapPaper.new()
	_drawing.map_view = self
	_root.add_child(_drawing)
	_drawing.set_pose(_layer_floor, _player_floor, _player_pos, _player_yaw, _player_loc)

	_hint = Label.new()
	_hint.visible = false
	_osd = {}
	_apply_layout()


## Linha do seletor: sem caixa, fonte mono, goteira à esquerda para os marcadores.
func _style_row(b: Button) -> void:
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 76.0
	empty.content_margin_right = 8.0
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty)
	b.add_theme_font_override("font", UiFonts.mono())
	b.add_theme_font_size_override("font_size", 25)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_color_override("font_color", HorrorUI.DIM)
	b.add_theme_color_override("font_hover_color", HorrorUI.INK)
	b.add_theme_color_override("font_pressed_color", HorrorUI.INK)


func open(location: String, visited: Array[String], objective := "") -> void:
	_current = location
	_visited = visited.duplicate()
	_objective = objective
	var p := get_tree().get_first_node_in_group("player") as Node3D
	_player_floor = Game.current_floor()   # no labirinto do andar N vale N
	_player_loc = location
	_player_pos = p.global_position if p != null else Vector3.ZERO
	_player_yaw = p.rotation.y if p != null else 0.0
	_layer_floor = _player_floor
	objective_floor = Missions.active_floor()
	if _drawing != null and _drawing.view != null:
		_drawing.view.reset_view()
	_refresh_hint_texts()
	_update_layer_label()
	_set_drawing_pose()
	_apply_layout()
	call_deferred("_apply_layout")
	visible = true
	_active = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_drawing.queue_redraw()
	Audio.play_sfx("map_paper", -12.0)


func rooms_for(floor_num: int) -> Array:
	return Game.rooms_for(floor_num)


## Andares que têm sala (camadas do mapa), do topo para a base.
func floors_list() -> Array:
	var out: Array = []
	for i in range(Game.FLOOR_ORDER.size() - 1, -1, -1):
		var f := int(Game.FLOOR_ORDER[i])
		if Game.location_for_floor(f) != "":
			out.append(f)
	return out


## Tecla do mapa (ação "map" do InputMap — o padrão é trocado em game.gd).
static func map_key() -> int:
	for ev in InputMap.action_get_events("map"):
		if ev is InputEventKey:
			var kev := ev as InputEventKey
			var k := kev.physical_keycode
			if k == 0:
				k = kev.keycode
			if k != 0:
				return k
	return KEY_M


## Rótulo curto da tecla do mapa: lê o InputMap vivo via Game.key_label (o mesmo
## helper do Acervo/Diário), então acompanha remapeamento feito em Opções.
static func map_key_name() -> String:
	return Game.key_label("map", "M")


func _hint_entries() -> Array:
	return [map_key_name(), "fechar", "W / S", "alternar andar", "RODA", "zoom", "ARRASTAR", "mover", "R", "recentrar"]

## Reescreve os rótulos do rodapé com as entradas atuais (a tecla do mapa pode ter
## sido remapeada em Opções depois do _build) — chamado ao abrir o mapa.
func _refresh_hint_texts() -> void:
	if _hint_keys == null:
		return
	var entries := _hint_entries()
	# HorrorUI.key_hints (GUI v6) monta trios [keycap(PanelContainer com Label), descrição(Label), espaço]
	var pair := 0
	for c in _hint_keys.get_children():
		if c is PanelContainer:
			for x in c.find_children("*", "Label", true, false):
				if pair * 2 < entries.size():
					(x as Label).text = str(entries[pair * 2])
				break
		elif c is Label:
			if pair * 2 + 1 < entries.size():
				(c as Label).text = str(entries[pair * 2 + 1])
			pair += 1


## Largura que a linha de dicas ocupa com a fonte `fs` e o espaçamento `sep`.
func _hint_row_width(fs: int, sep: int) -> float:
	var font := UiFonts.mono()
	var w := 0.0
	for c in _hint_keys.get_children():
		if c is Label:
			w += font.get_string_size((c as Label).text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		elif c is PanelContainer:
			# keycap da tecla: Label interno em mono 14 + margens 8+8 do StyleBox
			for x in c.find_children("*", "Label", true, false):
				w += font.get_string_size((x as Label).text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 18.0
				break
	return w + float(maxi(0, _hint_keys.get_child_count() - 1)) * float(sep)


func _set_drawing_pose() -> void:
	if _drawing == null:
		return
	_drawing.set_pose(_layer_floor, _player_floor, _player_pos, _player_yaw, _player_loc)
	_drawing.queue_redraw()


func _update_layer_label() -> void:
	_refresh_left()


func cycle_layer(step: int) -> void:
	var idx: int = Game.FLOOR_ORDER.find(_layer_floor)
	if idx < 0:
		idx = Game.FLOOR_ORDER.find(_player_floor)
	idx = (idx + step + Game.FLOOR_ORDER.size()) % Game.FLOOR_ORDER.size()
	_layer_floor = Game.FLOOR_ORDER[idx]
	if _drawing != null and _drawing.view != null:
		_drawing.view.reset_view()
	_update_layer_label()
	_set_drawing_pose()


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	closed.emit()


func is_active() -> bool:
	return _active


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == map_key() or k == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()
			return
		if k == KEY_LEFT or k == KEY_BRACKETLEFT or k == KEY_W or k == KEY_UP:
			cycle_layer(-1)
			get_viewport().set_input_as_handled()
			return
		if k == KEY_RIGHT or k == KEY_BRACKETRIGHT or k == KEY_S or k == KEY_DOWN:
			cycle_layer(1)
			get_viewport().set_input_as_handled()
			return
		if k == KEY_R:
			if _drawing != null and _drawing.view != null:
				_drawing.view.reset_view()
			get_viewport().set_input_as_handled()
			return
		if k == KEY_Q or k == KEY_MINUS or k == KEY_KP_SUBTRACT:
			if _drawing != null and _drawing.view != null:
				_drawing.view.zoom_by(1.0 / 1.25)
			get_viewport().set_input_as_handled()
			return
		if k == KEY_E or k == KEY_EQUAL or k == KEY_PLUS or k == KEY_KP_ADD:
			if _drawing != null and _drawing.view != null:
				_drawing.view.zoom_by(1.25)
			get_viewport().set_input_as_handled()


## Reposiciona tudo a partir do tamanho da janela, da escala de OSD e da moldura 4:3.
func _apply_layout() -> void:
	if _root == null or _drawing == null or _head == null:
		return
	var vp := get_viewport().get_visible_rect().size
	_s = clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	# área útil: com a moldura 4:3 os pilares pretos comem as laterais
	var usable := Rect2(Vector2.ZERO, vp)
	if bool(Game.get_setting("moldura_43", false)):
		var w43 := minf(vp.x, vp.y * 4.0 / 3.0)
		usable = Rect2(roundf((vp.x - w43) * 0.5), 0.0, w43, vp.y)
	_ui = usable
	var ml := roundf(48.0 * _s)
	var mr := roundf(48.0 * _s)
	var mt := roundf(30.0 * _s)
	var mb := roundf(24.0 * _s)
	var x0 := usable.position.x + ml
	var x1 := usable.end.x - mr
	var y0 := usable.position.y + mt
	var y1 := usable.end.y - mb

	# --- cabeçalho
	var hs := minf(_s, 1.25)
	_title_lbl.add_theme_font_size_override("font_size", int(roundf(54.0 * hs)))
	_sub_lbl.add_theme_font_size_override("font_size", int(roundf(23.0 * hs)))
	_dest_lbl.add_theme_font_size_override("font_size", int(roundf(21.0 * hs)))
	_sub_row.add_theme_constant_override("separation", int(roundf(30.0 * hs)))
	_head.position = Vector2(x0, y0)
	_head.size = Vector2(x1 - x0, 0.0)
	var head_h := _head.size.y

	# --- rodapé de dicas: aperta o espaçamento e, se ainda faltar, a fonte para
	# caber na largura útil (ex.: moldura 4:3 + OSD 150 %)
	var hfs := int(roundf(22.0 * hs))
	var hsep := int(roundf(34.0 * hs))
	var hi := 0
	for c in _hint_keys.get_children():
		if c is Label:
			(c as Label).add_theme_font_size_override("font_size", hfs)
			(c as Label).add_theme_color_override("font_color", HorrorUI.INK if hi % 2 == 0 else Color(HorrorUI.INK, 0.86))
			hi += 1
	var hmax := x1 - x0
	var hw := _hint_row_width(hfs, hsep)
	while hw > hmax and hsep > 10:
		hsep -= 2
		hw = _hint_row_width(hfs, hsep)
	while hw > hmax and hfs > 13:
		hfs -= 1
		for c in _hint_keys.get_children():
			if c is Label:
				(c as Label).add_theme_font_size_override("font_size", hfs)
		hw = _hint_row_width(hfs, hsep)
	_hint_keys.add_theme_constant_override("separation", hsep)
	# as dicas vêm do InputMap (Game.key_label): remapear em Opções atualiza o rodapé na hora
	_refresh_hint_texts()
	_hint_keys.position = Vector2(x0, y1)
	_hint_keys.size = Vector2(hmax, 0.0)
	var hints_h := _hint_keys.size.y
	_hint_keys.position = Vector2(x0, y1 - hints_h)
	_hint_keys.size = Vector2(hmax, hints_h)

	var content_top := y0 + head_h + roundf(10.0 * _s)
	var content_bottom := y1 - hints_h - roundf(12.0 * _s)
	var content_h := maxf(140.0, content_bottom - content_top)

	# --- coluna esquerda: lista única + legenda (tudo cabe sem corte em 100/125/150 %)
	var mono := UiFonts.mono()
	var sep := maxf(2.0, roundf(2.0 * _s))
	var ls := minf(_s, 1.25)
	var leg_row := roundf(32.0 * ls)
	var leg_head := roundf(30.0 * ls)
	var leg_fs := int(roundf(21.0 * ls))
	var leg_gap := roundf(16.0 * _s)
	var gutter := roundf(76.0 * _s)
	var leg_h := leg_head + 5.0 * leg_row
	var n_rows := maxi(1, _floor_buttons.size())
	var avail_rows := content_h - leg_h - leg_gap - float(n_rows - 1) * sep
	var row_h := clampf(avail_rows / float(n_rows), 22.0, roundf(44.0 * _s))
	var row_fs := clampi(int(minf(roundf(25.0 * _s), row_h / 1.36)), 14, 40)
	# a fonte da linha nunca pode ficar mais alta que a linha (senão as linhas vazam)
	for _i in 10:
		var need := 0.0
		for f in _floor_buttons.keys():
			var bb: Button = _floor_buttons[f]
			bb.add_theme_font_size_override("font_size", row_fs)
			need = maxf(need, bb.get_combined_minimum_size().y)
		if need <= row_h + 0.01 or row_fs <= 12:
			break
		row_fs -= 1
	# se ainda faltar espaço, a legenda encolhe junto
	if row_h <= 23.0 and leg_h + leg_gap + float(n_rows) * (23.0 + sep) > content_h:
		var room_h := maxf(60.0, content_h - leg_gap - float(n_rows) * (23.0 + sep))
		var kf := clampf(room_h / maxf(1.0, leg_h), 0.55, 1.0)
		leg_row = roundf(leg_row * kf)
		leg_head = roundf(leg_head * kf)
		leg_fs = maxi(11, int(roundf(leg_fs * kf)))
		leg_h = leg_head + 5.0 * leg_row
	var maxw := 0.0
	for f in _floor_buttons.keys():
		maxw = maxf(maxw, mono.get_string_size(_row_text(int(f)), HORIZONTAL_ALIGNMENT_LEFT, -1, row_fs).x)
	var col_w := clampf(maxw + gutter + roundf(14.0 * _s), roundf(330.0 * _s), roundf(600.0 * _s))

	# --- legenda (embaixo da lista)
	_legend.sc = ls
	_legend.row_h = leg_row
	_legend.head_h = leg_head
	_legend.fs = leg_fs
	_legend.position = Vector2(x0, content_bottom - leg_h)
	_legend.size = Vector2(col_w, leg_h)
	_legend.queue_redraw()

	# --- lista de andares
	_floors_box.sc = _s
	_floors_box.row_h = row_h
	_floors_box.row_sep = sep
	_floors_box.add_theme_constant_override("separation", int(sep))
	_floors_box.position = Vector2(x0, content_top)
	for f in _floor_buttons.keys():
		var b: Button = _floor_buttons[f]
		b.add_theme_font_size_override("font_size", row_fs)
		b.custom_minimum_size = Vector2(col_w, row_h)
		var sb := b.get_theme_stylebox("normal") as StyleBoxEmpty
		if sb != null:
			sb.content_margin_left = gutter
			sb.content_margin_right = 8.0
	_floors_box.size = Vector2(col_w, 0.0)
	_floors_box.queue_redraw()

	# --- papel: reto, grande (>= 70 % da altura útil), à direita da coluna
	var px := x0 + col_w + roundf(30.0 * _s)
	var paper_h := maxf(120.0, content_bottom - content_top)
	var paper := Rect2(px, content_top, maxf(200.0, x1 - px), paper_h)
	_drawing.pivot_offset = Vector2.ZERO
	_drawing.rotation_degrees = 0.0
	_drawing.scale = Vector2.ONE
	_drawing.modulate = Color(1, 1, 1, 1)
	_drawing.position = paper.position
	_drawing.size = paper.size
	_drawing.layout()
	_drawing.queue_redraw()
	_glow.position = paper.position - Vector2(120.0, 110.0) * _s
	_glow.size = paper.size + Vector2(240.0, 220.0) * _s
	_rec.reset_size()
	_rec.position = Vector2(x1 - _rec.size.x, y0 - roundf(2.0 * _s))


## Mantido com o nome antigo (papel agora é reto; quem chama posiciona o papel).
func _apply_paper_pose() -> void:
	_apply_layout()


func _plan_name(f: int) -> String:
	if f == 0:
		return "CORREDOR"
	var loc := Game.location_for_floor(f)
	if loc == "":
		return "SEM SALAS MAPEADAS"
	var rn := str(Game.ROOM_NAMES.get(loc, loc.to_upper()))
	if f == -2:
		return "LABIRINTO"
	return "LABIRINTO  +  " + rn


func _row_text(f: int) -> String:
	var rooms: Array = rooms_for(f)
	var rn := str(rooms[0]) if not rooms.is_empty() else "SEM SALA"
	return "%s   %s" % [Game.floor_label(f), rn]


func _refresh_left() -> void:
	if _title_lbl == null:
		return
	_title_lbl.text = "ANDAR " + Game.floor_label(_layer_floor)
	if _sub_lbl != null:
		_sub_lbl.text = _plan_name(_layer_floor)
	if _dest_lbl != null:
		var obj := int(objective_floor)
		if obj == -99:
			_dest_lbl.text = "SEM MISSÃO ATIVA"
			_dest_lbl.add_theme_color_override("font_color", Color(HorrorUI.INK, 0.60))
		elif obj == int(_layer_floor):
			_dest_lbl.text = "DESTINO DA MISSÃO  ·  ESTE ANDAR"
			_dest_lbl.add_theme_color_override("font_color", RED_UI)
		else:
			_dest_lbl.text = "DESTINO DA MISSÃO  ·  " + Missions.where_text(Missions.active())
			_dest_lbl.add_theme_color_override("font_color", RED_UI)
	for f in _floor_buttons.keys():
		var b: Button = _floor_buttons[f]
		var sel: bool = int(f) == int(_layer_floor)
		var is_obj: bool = int(f) == int(objective_floor)
		b.text = _row_text(int(f))
		b.add_theme_color_override("font_color", HorrorUI.INK if sel else (RED_UI if is_obj else HorrorUI.DIM))
		b.add_theme_color_override("font_hover_color", HorrorUI.INK)
		b.add_theme_color_override("font_pressed_color", HorrorUI.INK)
	if _floors_box != null:
		_floors_box.sel_floor = int(_layer_floor)
		_floors_box.obj_floor = int(objective_floor)
		_floors_box.player_floor = int(_player_floor)
		_floors_box.queue_redraw()
	if _legend != null:
		_legend.queue_redraw()
	_apply_layout()


func _select_floor(f: int) -> void:
	if f == _layer_floor:
		return
	_layer_floor = f
	if _drawing != null and _drawing.view != null:
		_drawing.view.reset_view()
	_update_layer_label()
	_set_drawing_pose()
	Audio.play_sfx("paper", -24.0)


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _rec != null:
		_rec.modulate.a = 1.0 if fmod(_t, 1.0) < 0.5 else 0.35


# =====================================================================  lista
## Lista única de andares: faixa clara no andar escolhido, anel azul = você está
## neste andar, losango âmbar = destino da missão.
class FloorList extends VBoxContainer:
	var sel_floor := -2
	var obj_floor := -99
	var player_floor := 0
	var row_h := 42.0
	var row_sep := 2.0
	var sc := 1.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _diamond(c: Vector2, r: float, col: Color) -> void:
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)]), col)

	func _draw() -> void:
		for i in range(get_child_count()):
			var b := get_child(i) as Button
			if b == null:
				continue
			var fl := int(b.get_meta("floor", 0))
			var y := i * (row_h + row_sep)
			var mid := y + row_h * 0.5
			if fl == sel_floor:
				draw_rect(Rect2(0.0, y, size.x, row_h), Color(HorrorUI.INK, 0.14))
				draw_rect(Rect2(0.0, y, 5.0 * sc, row_h), HorrorUI.INK)
			if fl == player_floor:
				var c := Vector2(26.0 * sc, mid)
				draw_arc(c, 8.0 * sc, 0.0, TAU, 22, AsFitasMap.BLUE_UI, 2.4 * sc, true)
				draw_circle(c, 3.2 * sc, AsFitasMap.BLUE_UI)
			if fl == obj_floor:
				_diamond(Vector2(50.0 * sc, mid), 8.5 * sc, AsFitasMap.RED_UI)


# =====================================================================  legenda
class LegendBox extends Control:
	var sc := 1.0
	var row_h := 32.0
	var head_h := 30.0
	var fs := 21
	var rows: Array = [
		["you", "VOCÊ — SUA POSIÇÃO"],
		["dest", "DESTINO DA MISSÃO"],
		["elev", "ELEVADOR"],
		["door", "PORTA DA SALA"],
		["path", "CAMINHO SUGERIDO"],
	]

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _diamond(c: Vector2, r: float, col: Color) -> void:
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)]), col)

	func _draw() -> void:
		var font := UiFonts.mono()
		draw_string(font, Vector2(0.0, head_h * 0.72), "LEGENDA", HORIZONTAL_ALIGNMENT_LEFT, -1, int(roundf(16.0 * sc)), Color(HorrorUI.INK, 0.70))
		var y := head_h
		for r in rows:
			var kind := str(r[0])
			var cy := y + row_h * 0.5
			match kind:
				"dest":
					_diamond(Vector2(14.0 * sc, cy), 7.5 * sc, AsFitasMap.RED_UI)
				"you":
					var c := Vector2(14.0 * sc, cy)
					draw_arc(c, 7.5 * sc, 0.0, TAU, 20, AsFitasMap.BLUE_UI, 2.4 * sc, true)
					draw_circle(c, 3.0 * sc, AsFitasMap.BLUE_UI)
				"elev":
					# elevador: caixa cheia com as duas portas (fiel à plaquinha do mapa)
					var rr := Rect2(4.0 * sc, cy - 8.0 * sc, 22.0 * sc, 16.0 * sc)
					draw_rect(rr, AsFitasMap.RED_UI)
					draw_line(Vector2(12.0 * sc, cy - 6.0 * sc), Vector2(12.0 * sc, cy + 6.0 * sc), Color(0.05, 0.05, 0.05), 1.8 * sc)
					draw_line(Vector2(18.0 * sc, cy - 6.0 * sc), Vector2(18.0 * sc, cy + 6.0 * sc), Color(0.05, 0.05, 0.05), 1.8 * sc)
				"door":
					# porta da sala: dois batentes + lintel (Π), sem preenchimento
					draw_line(Vector2(7.0 * sc, cy + 9.0 * sc), Vector2(7.0 * sc, cy - 6.0 * sc), AsFitasMap.RED_UI, 2.8 * sc)
					draw_line(Vector2(23.0 * sc, cy + 9.0 * sc), Vector2(23.0 * sc, cy - 6.0 * sc), AsFitasMap.RED_UI, 2.8 * sc)
					draw_line(Vector2(7.0 * sc, cy - 6.0 * sc), Vector2(23.0 * sc, cy - 6.0 * sc), AsFitasMap.RED_UI, 2.4 * sc)
				"path":
					draw_dashed_line(Vector2(2.0 * sc, cy), Vector2(24.0 * sc, cy), AsFitasMap.AMBER_UI, 3.0 * sc, 5.0 * sc)
			draw_string(font, Vector2(36.0 * sc, cy + fs * 0.36), str(r[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(HorrorUI.INK, 0.92))
			y += row_h


# =====================================================================  papel
class MapPaper extends Control:
	## Labirinto por andar: cada andar (B2 e 01..10) tem a sua própria planta.
	## B2 vem do layout fixo (data/labyrinth_layout.json, com os vãos de sala
	## selados igual ao 3D); os demais andares usam o MazeGen com a MESMA
	## semente de world_builder._build_maze — o mapa existe antes de o
	## jogador visitar o andar e bate com o labirinto de verdade.
	## Fase 20/12 (a06_mapa): o papel desenha só o "impresso" (cabeçalho, moldura,
	## rodapé); a planta com zoom/arraste mora na PlanView recortada por dentro.
	const MG := preload("res://scripts/asfitas/maze_gen.gd")
	const MAZE_COLS := 16
	const MAZE_ROWS := 12
	const MAZE_CELL := 2.0
	const MAZE_X0 := 8.0
	const MAZE_Z0 := 6.0
	const ELEV_COL := 8

	var map_view: AsFitasMap
	var layer_floor := -2
	var player_floor := 0
	var player_pos := Vector3.ZERO
	var player_yaw := 0.0
	var player_loc := ""
	var view: PlanView
	var k := 1.0
	var pad := 30.0
	var head_h := 46.0
	var foot_h := 44.0
	var _pulse_t := 0.0
	var _acc := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		view = PlanView.new()
		view.paper = self
		view.clip_contents = true
		view.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(view)

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_pulse_t += delta
		_acc += delta
		if _acc >= 0.04:
			_acc = 0.0
			queue_redraw()
			if view != null:
				view.queue_redraw()

	func set_pose(layer: int, pfloor: int, ppos: Vector3, pyaw: float, ploc: String) -> void:
		var changed := layer != layer_floor
		layer_floor = layer
		player_floor = pfloor
		player_pos = ppos
		player_yaw = pyaw
		player_loc = ploc
		if view != null:
			if changed:
				view.reset_view()
			view.clamp_pan()
			view.queue_redraw()
		queue_redraw()

	func layout() -> void:
		k = clampf(minf(size.x / 1384.0, size.y / 890.0), 0.62, 1.6)
		pad = roundf(30.0 * k)
		head_h = roundf(46.0 * k)
		foot_h = roundf(44.0 * k)
		if view != null:
			view.k = k
			view.position = Vector2(pad, head_h)
			view.size = Vector2(maxf(20.0, size.x - pad * 2.0), maxf(20.0, size.y - head_h - foot_h))
			view.clamp_pan()
			view.queue_redraw()

	## Pulso do DESTINO (0,10..1,00) — o QA amostra em instantes diferentes.
	func dest_pulse() -> float:
		return 0.55 + 0.45 * sin(_pulse_t * TAU / AsFitasMap.PULSE_SECS)

	func _diamond(c: Vector2, r: float, col: Color) -> void:
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)]), col)

	func _head_text() -> String:
		return "T.U.R.  ·  PLANTA BAIXA  ·  ANDAR %s  ·  %s" % [Game.floor_label(layer_floor), _plan_name()]

	func _plan_name() -> String:
		if map_view != null:
			return map_view._plan_name(layer_floor)
		return ""

	func _floor_short(f: int) -> String:
		var loc := Game.location_for_floor(f)
		var rn := str(Game.ROOM_NAMES.get(loc, loc.to_upper())) if loc != "" else ""
		if rn == "":
			return "ANDAR %s" % Game.floor_label(f)
		return "ANDAR %s  ·  %s" % [Game.floor_label(f), rn]

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var font := UiFonts.mono()
		# sombra (papel pousado, luz vindo de cima) e papel
		draw_rect(Rect2(Vector2(7.0 * k, 10.0 * k), Vector2(w, h)), Color(0, 0, 0, 0.50))
		draw_rect(Rect2(Vector2(3.0 * k, 4.0 * k), Vector2(w, h)), Color(0, 0, 0, 0.35))
		draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), AsFitasMap.PAPER)
		draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color(AsFitasMap.INK, 0.9), false, 2.0 * k)
		draw_rect(Rect2(Vector2(7.0 * k, 7.0 * k), Vector2(w - 14.0 * k, h - 14.0 * k)), Color(AsFitasMap.INK, 0.26), false, 1.0 * k)
		# faixa do cabeçalho: quem é a planta + destino
		# (em papel estreito — moldura 4:3 + OSD 150 % — a fonte do título desce e,
		#  se ainda colidir com a etiqueta de DESTINO, o título vira a versão curta)
		var hy := roundf(head_h * 0.70)
		var tfs := int(roundf(24.0 * k))
		var title := _head_text()
		var tag_w := _dest_tag_width(font)
		var here_dest := _dest_here()
		var max_left := w - pad * 2.0 - (tag_w + 30.0 * k + (36.0 * k if here_dest else 0.0)) if tag_w > 0.0 else w - pad * 2.0
		var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x
		while tw > max_left and tfs > 12:
			tfs -= 1
			tw = font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x
		if tw > max_left:
			title = "ANDAR %s  ·  %s" % [Game.floor_label(layer_floor), _plan_name()]
			tw = font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x
			while tw > max_left and tfs > 10:
				tfs -= 1
				tw = font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x
		draw_string(font, Vector2(pad, hy), title, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs, AsFitasMap.INK)
		_draw_dest_tag(font, w, hy, tw)
		draw_line(Vector2(pad, head_h - 7.0 * k), Vector2(w - pad, head_h - 7.0 * k), Color(AsFitasMap.INK, 0.55), maxf(1.0, 1.5 * k))
		# rodapé: escala + zoom + onde você está
		var fy := h - roundf(foot_h * 0.30)
		draw_line(Vector2(pad, h - foot_h + 5.0 * k), Vector2(w - pad, h - foot_h + 5.0 * k), Color(AsFitasMap.INK, 0.55), maxf(1.0, 1.5 * k))
		var lfs := int(roundf(20.0 * k))
		var foot_l := "PLANTA DO LABIRINTO  ·  SEM ESCALA" if layer_floor != 0 else "PLANTA DO ANDAR  ·  SEM ESCALA"
		draw_string(font, Vector2(pad, fy), foot_l, HORIZONTAL_ALIGNMENT_LEFT, -1, lfs, Color(AsFitasMap.INK, 0.82))
		var rf := int(roundf(21.0 * k))
		var here := player_floor == layer_floor
		var foot_r := "VOCÊ ESTÁ NESTE ANDAR" if here else ("VOCÊ ESTÁ NO ANDAR " + Game.floor_label(player_floor))
		var rw := font.get_string_size(foot_r, HORIZONTAL_ALIGNMENT_LEFT, -1, rf).x
		draw_string(font, Vector2(w - pad - rw, fy), foot_r, HORIZONTAL_ALIGNMENT_LEFT, -1, rf, AsFitasMap.RED if here else Color(AsFitasMap.INK, 0.80))
		if view != null and view.zoom > 1.005:
			var zt := "ZOOM %d%%  ·  R RECENTRAR" % int(roundf(view.zoom * 100.0))
			var zw := font.get_string_size(zt, HORIZONTAL_ALIGNMENT_LEFT, -1, lfs).x
			var zx := clampf((w - zw) * 0.5, pad + font.get_string_size(foot_l, HORIZONTAL_ALIGNMENT_LEFT, -1, lfs).x + 18.0 * k, w - pad - rw - zw - 18.0 * k)
			draw_string(font, Vector2(zx, fy), zt, HORIZONTAL_ALIGNMENT_LEFT, -1, lfs, AsFitasMap.INK)

	func _dest_obj() -> int:
		return int(map_view.objective_floor) if map_view != null else -99

	func _dest_here() -> bool:
		return _dest_obj() == layer_floor

	func _dest_tag_text() -> String:
		var obj := _dest_obj()
		if obj == -99:
			return ""
		return "DESTINO DA MISSÃO" if obj == layer_floor else "DESTINO  ·  " + _floor_short(obj)

	## Largura da etiqueta de DESTINO na fonte-base (sem encolher) — é o espaço
	## que o título à esquerda tem de respeitar.
	func _dest_tag_width(font: Font) -> float:
		var txt := _dest_tag_text()
		if txt == "":
			return 0.0
		return font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, int(roundf(22.0 * k))).x

	func _draw_dest_tag(font: Font, w: float, hy: float, left_w: float) -> void:
		var obj := _dest_obj()
		if obj == -99:
			return
		var fs := int(roundf(22.0 * k))
		var here := obj == layer_floor
		var txt := _dest_tag_text()
		var col := AsFitasMap.RED if here else Color(AsFitasMap.INK, 0.74)
		var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var avail := w - pad * 2.0 - left_w - 26.0 * k
		if here:
			avail -= 36.0 * k
		while tw > avail and fs > 12:
			fs -= 1
			tw = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var x_right := w - pad
		draw_string(font, Vector2(x_right - tw, hy), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		if here:
			var p := dest_pulse()
			var c := Vector2(x_right - tw - 20.0 * k, hy - fs * 0.34)
			_diamond(c, (8.0 + 3.0 * p) * k, Color(AsFitasMap.RED, 0.55 + 0.45 * p))
			draw_arc(c, (13.0 + 5.0 * p) * k, 0.0, TAU, 24, Color(AsFitasMap.RED, 0.15 + 0.35 * (1.0 - p)), 2.0 * k, true)

	## Semente do labirinto do andar — idêntica à de world_builder._build_maze.
	static func maze_seed_for(floor_num: int) -> int:
		return int(Game.run.get("seed", 1)) * 131 + floor_num * 17

	## Dimensões da grade do labirinto (vêm do layout: 35x26 no B2 e nos gerados).
	static func maze_grid() -> Dictionary:
		var layout: Dictionary = Game.layout_data()
		var grid: Dictionary = layout.get("grid", {}) if layout is Dictionary else {}
		var cols := int(grid.get("cols", MAZE_COLS))
		var rows := int(grid.get("rows", MAZE_ROWS))
		var ecol := int(cols / 2)
		var entry: Dictionary = layout.get("entry", {}) if layout is Dictionary else {}
		var ecell: Variant = entry.get("cell", [])
		if ecell is Array and (ecell as Array).size() >= 1:
			ecol = int((ecell as Array)[0])
		return {"cols": cols, "rows": rows, "ecol": ecol}

	## Coluna da porta da sala no labirinto gerado (1º randi da RNG do andar).
	static func maze_door_col(floor_num: int) -> int:
		var rng := RandomNumberGenerator.new()
		rng.seed = maze_seed_for(floor_num)
		return 2 + int(rng.randi() % maxi(1, int(maze_grid()["cols"]) - 4))

	## Mesma conversão de world_builder._maze_cell_for_door (slot → célula/bit).
	static func cell_for_door(side: String, pos: Vector2, x0: float, z0: float, cell: float, cols: int, rows: int) -> Array:
		var col := 0
		var row := 0
		var bit := 0
		match side:
			"W":
				col = 0
				row = int(floor((pos.y - z0) / cell))
				bit = 8
			"E":
				col = cols - 1
				row = int(floor((pos.y - z0) / cell))
				bit = 2
			"S":
				col = int(floor((pos.x - x0) / cell))
				row = rows - 1
				bit = 4
			"N":
				col = int(floor((pos.x - x0) / cell))
				row = 0
				bit = 1
			_:
				return []
		if col < 0 or col >= cols or row < 0 or row >= rows:
			return []
		return [col, row, bit]

	## Planta do labirinto do andar: {cols, rows, walls, ecol, dcol, has_room}.
	func _maze_plan(floor_num: int) -> Dictionary:
		if floor_num == -2:
			var layout: Dictionary = Game.layout_data()
			if layout.is_empty():
				return {}
			var grid: Dictionary = layout.get("grid", {})
			var origin: Array = grid.get("origin", [8.0, 6.0])
			var x0 := float(origin[0])
			var z0 := float(origin[1])
			var cell := float(grid.get("cell", MAZE_CELL))
			var cols := int(grid.get("cols", MAZE_COLS))
			var rows := int(grid.get("rows", MAZE_ROWS))
			var walls: Array = (layout.get("walls", []) as Array).duplicate(true)
			if walls.is_empty():
				return {}
			for item in layout.get("rooms", []):
				if not item is Dictionary:
					continue
				var rs: Dictionary = item
				var rid := str(rs.get("id", ""))
				if rid == "" or Game.door_slots(rid).is_empty():
					continue
				var side := str(rs.get("side", "S"))
				for slot in Game.door_slots(rid):
					var seal := cell_for_door(side, slot, x0, z0, cell, cols, rows)
					if seal.size() == 3:
						walls[int(seal[1])][int(seal[0])] = int(walls[int(seal[1])][int(seal[0])]) | int(seal[2])
			var entry_d: Dictionary = layout.get("entry", {})
			var entry_cell: Variant = entry_d.get("cell", [ELEV_COL, rows - 1])
			var ecol_b2 := ELEV_COL
			if entry_cell is Array and (entry_cell as Array).size() >= 1:
				ecol_b2 = int((entry_cell as Array)[0])
			return {"cols": cols, "rows": rows, "walls": walls, "ecol": ecol_b2, "dcol": -1, "has_room": false}
		var seed_v := maze_seed_for(floor_num)
		var mg := maze_grid()
		var gcols := int(mg["cols"])
		var grows := int(mg["rows"])
		var gecol := int(mg["ecol"])
		var gen: Dictionary = MG.generate(gcols, grows, seed_v)
		var w2: Array = gen.get("walls", [])
		if w2.is_empty():
			return {}
		var dcol := maze_door_col(floor_num)
		w2[grows - 1][gecol] = int(w2[grows - 1][gecol]) & ~4
		w2[0][dcol] = int(w2[0][dcol]) & ~1
		return {"cols": gcols, "rows": grows, "walls": w2, "ecol": gecol, "dcol": dcol, "has_room": true}


# =====================================================================  planta
class PlanView extends Control:
	## Área desenhada do papel (recortada): planta do labirinto ou da sala.
	## Roda do mouse = zoom no cursor; botão esquerdo arrastado = mover; R ou
	## duplo clique = recentrar; Q/E ou +/- = zoom pelo teclado.
	var paper: MapPaper
	var k := 1.0
	var zoom := 1.0
	var pan := Vector2.ZERO
	var _drag := false
	var _path_key := ""
	var _path: Array = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		clip_contents = true
		resized.connect(clamp_pan)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
				zoom_by(1.18, mb.position)
				accept_event()
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
				zoom_by(1.0 / 1.18, mb.position)
				accept_event()
			elif mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed and mb.double_click:
					reset_view()
					_drag = false
				else:
					_drag = mb.pressed
				accept_event()
			elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
				reset_view()
				accept_event()
		elif event is InputEventMouseMotion and _drag:
			pan_by((event as InputEventMouseMotion).relative)
			accept_event()

	func zoom_by(factor: float, anchor := Vector2.INF) -> void:
		var z0 := zoom
		var z1 := clampf(zoom * factor, AsFitasMap.ZOOM_MIN, AsFitasMap.ZOOM_MAX)
		if absf(z1 - z0) < 0.0001:
			return
		if anchor == Vector2.INF:
			anchor = size * 0.5
		var r := z1 / z0
		pan = (anchor - size * 0.5) * (1.0 - r) + pan * r
		zoom = z1
		clamp_pan()
		_redraw()

	func pan_by(d: Vector2) -> void:
		pan += d
		clamp_pan()
		_redraw()

	func reset_view() -> void:
		var was := zoom
		zoom = 1.0
		pan = Vector2.ZERO
		if absf(was - 1.0) > 0.0001 or paper != null:
			_redraw()

	func _redraw() -> void:
		queue_redraw()
		if paper != null:
			paper.queue_redraw()

	func _diamond(c: Vector2, r: float, col: Color) -> void:
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)]), col)

	func _xform(b: Dictionary) -> Dictionary:
		var anchor := size * 0.5
		var org: Vector2 = anchor + ((b["origin"] as Vector2) - anchor) * zoom + pan
		var cell := float(b.get("cs", b.get("scl", 1.0))) * zoom
		var full: Vector2 = (b["size"] as Vector2) * zoom
		return {"origin": org, "size": full, "cell": cell}

	func clamp_pan() -> void:
		if size.x < 8.0 or size.y < 8.0 or paper == null:
			return
		var b := base_layout()
		if b.is_empty() or bool(b.get("empty", false)):
			pan = Vector2.ZERO
			return
		var anchor := size * 0.5
		var org0: Vector2 = anchor + ((b["origin"] as Vector2) - anchor) * zoom
		var full: Vector2 = (b["size"] as Vector2) * zoom
		var org := org0 + pan
		if full.x <= size.x:
			org.x = clampf(org.x, 0.0, size.x - full.x)
		else:
			org.x = clampf(org.x, size.x - full.x, 0.0)
		if full.y <= size.y:
			org.y = clampf(org.y, 0.0, size.y - full.y)
		else:
			org.y = clampf(org.y, size.y - full.y, 0.0)
		pan = org - org0

	## Geometria-base (zoom 1, sem arraste) da planta da camada atual.
	func base_layout() -> Dictionary:
		if paper == null:
			return {}
		if int(paper.layer_floor) == 0:
			return _layout_room()
		return _layout_maze()

	func _layout_maze() -> Dictionary:
		var fl: int = int(paper.layer_floor)
		var room_loc := Game.location_for_floor(fl)
		var room_nm := str(Game.ROOM_NAMES.get(room_loc, room_loc.to_upper())) if room_loc != "" else ""
		var has_room := fl != -2 and room_nm != ""
		var plan: Dictionary = paper._maze_plan(fl)
		if plan.is_empty():
			return {"kind": "maze", "empty": true, "has_room": has_room, "room_nm": room_nm}
		var cols := int(plan.get("cols", 16))
		var rows := int(plan.get("rows", 12))
		var pad_x := 22.0 * k
		var door_band := 64.0 * k if has_room else 0.0
		var elev_band := 58.0 * k
		var top := 10.0 * k + door_band
		var box := Rect2(Vector2(pad_x, top), Vector2(maxf(20.0, size.x - pad_x * 2.0), maxf(20.0, size.y - top - elev_band - 10.0 * k)))
		var cs := minf(box.size.x / float(cols), box.size.y / float(rows))
		var msize := Vector2(cs * cols, cs * rows)
		var origin := box.position + (box.size - msize) * 0.5
		return {"kind": "maze", "empty": false, "cols": cols, "rows": rows, "walls": plan.get("walls", []),
			"ecol": int(plan.get("ecol", 8)), "dcol": int(plan.get("dcol", -1)), "has_room": has_room,
			"room_nm": room_nm, "room_loc": room_loc, "cs": cs, "msize": msize, "origin": origin, "size": msize}

	func _layout_room() -> Dictionary:
		var fl: int = int(paper.layer_floor)
		var loc := Game.location_for_floor(fl)
		var data: Variant = Game.room_plans.get(loc, null)
		if not (data is Dictionary):
			return {"kind": "room", "empty": true, "loc": loc}
		var spec: Dictionary = data
		var walls: Array = spec.get("walls", [])
		var elev: Array = spec.get("elevator", [])
		if walls.is_empty() and elev.is_empty():
			return {"kind": "room", "empty": true, "loc": loc}
		var minx := INF
		var maxx := -INF
		var minz := INF
		var maxz := -INF
		for wl in walls:
			var a: Array = wl
			var wx := float(a[0])
			var wz := float(a[1])
			minx = minf(minx, wx - float(a[2]) * 0.5)
			maxx = maxf(maxx, wx + float(a[2]) * 0.5)
			minz = minf(minz, wz - float(a[3]) * 0.5)
			maxz = maxf(maxz, wz + float(a[3]) * 0.5)
		if elev.size() >= 2:
			minx = minf(minx, float(elev[0]) - 1.1)
			maxx = maxf(maxx, float(elev[0]) + 1.1)
			minz = minf(minz, float(elev[1]) - 0.6)
			maxz = maxf(maxz, float(elev[1]) + 1.1)
		if not is_finite(minx) or not is_finite(maxx):
			return {"kind": "room", "empty": true, "loc": loc}
		var top := 46.0 * k
		var box := Rect2(Vector2(40.0 * k, top), Vector2(maxf(20.0, size.x - 80.0 * k), maxf(20.0, size.y - top - 18.0 * k)))
		var span := Vector2(maxf(maxx - minx, 0.1), maxf(maxz - minz, 0.1))
		var scl := minf(box.size.x / span.x, box.size.y / span.y)
		var msize := span * scl
		var origin := box.position + (box.size - msize) * 0.5
		return {"kind": "room", "empty": false, "walls": walls, "elev": elev, "loc": loc,
			"minx": minx, "minz": minz, "scl": scl, "msize": msize, "origin": origin, "size": msize}

	func _dest_is_elevator() -> bool:
		if paper == null or paper.map_view == null:
			return false
		if int(paper.map_view.objective_floor) != int(paper.layer_floor):
			return false
		return str(paper.map_view._objective).to_upper().contains("ELEVADOR")

	func _has_dest_here() -> bool:
		return paper != null and paper.map_view != null and int(paper.map_view.objective_floor) == int(paper.layer_floor)

	func _draw() -> void:
		if paper == null:
			return
		draw_rect(Rect2(Vector2.ZERO, size), AsFitasMap.PLAN_BG)
		draw_rect(Rect2(Vector2.ZERO, size), Color(AsFitasMap.INK, 0.5), false, maxf(1.0, 1.5 * k))
		var b := base_layout()
		if b.is_empty():
			return
		if bool(b.get("empty", false)):
			_draw_empty(b)
			return
		if str(b.get("kind", "")) == "room":
			_draw_room_plan(b)
		else:
			_draw_maze_plan(b)

	func _draw_empty(b: Dictionary) -> void:
		var font := UiFonts.mono()
		var fs := int(roundf(30.0 * k))
		var is_room := str(b.get("kind", "")) == "room"
		var msg := "PLANTA NÃO MAPEADA" if is_room else "PLANTA INDISPONÍVEL"
		var w := font.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(font, Vector2((size.x - w) * 0.5, size.y * 0.46), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, AsFitasMap.INK)
		if is_room:
			var sub := "VISITE ESTE ANDAR PARA REGISTRAR A PLANTA"
			var fs2 := int(roundf(21.0 * k))
			var w2 := font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
			draw_string(font, Vector2((size.x - w2) * 0.5, size.y * 0.46 + 42.0 * k), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, Color(AsFitasMap.INK, 0.72))

	func _draw_maze_plan(b: Dictionary) -> void:
		var font := UiFonts.mono()
		var tf := _xform(b)
		var origin: Vector2 = tf["origin"]
		var cell: float = tf["cell"]
		var cols := int(b["cols"])
		var rows := int(b["rows"])
		var walls: Array = b["walls"]
		var msize := Vector2(cell * cols, cell * rows)
		var lw := maxf(3.0, cell * 0.17)
		# campo do labirinto (papel) e paredes
		draw_rect(Rect2(origin, msize), AsFitasMap.PAPER, true)
		for r in range(rows):
			if r >= walls.size():
				break
			var row_arr: Array = walls[r]
			for c in range(cols):
				if c >= row_arr.size():
					break
				var bits := int(row_arr[c])
				var x := origin.x + c * cell
				var y := origin.y + r * cell
				if (bits & 1) != 0:
					draw_line(Vector2(x, y), Vector2(x + cell, y), AsFitasMap.INK, lw, true)
				if (bits & 8) != 0:
					draw_line(Vector2(x, y), Vector2(x, y + cell), AsFitasMap.INK, lw, true)
				if r == rows - 1 and (bits & 4) != 0:
					draw_line(Vector2(x, y + cell), Vector2(x + cell, y + cell), AsFitasMap.INK, lw, true)
				if c == cols - 1 and (bits & 2) != 0:
					draw_line(Vector2(x + cell, y), Vector2(x + cell, y + cell), AsFitasMap.INK, lw, true)
		draw_rect(Rect2(origin, msize), AsFitasMap.INK, false, lw * 1.3)

		# --- porta da sala (norte), com o nome da sala e o DESTINO pulsante
		var has_room: bool = bool(b["has_room"])
		var dcol := int(b["dcol"])
		var dest_on := false
		if has_room and dcol >= 0:
			var dx := origin.x + (dcol + 0.5) * cell
			var dy := origin.y
			draw_line(Vector2(dx - cell * 0.5, dy), Vector2(dx + cell * 0.5, dy), AsFitasMap.PAPER, lw * 1.9)
			var jh := cell * 0.30
			var hw := cell * 0.40
			draw_line(Vector2(dx - hw, dy), Vector2(dx - hw, dy - jh), AsFitasMap.RED, lw * 1.15, true)
			draw_line(Vector2(dx + hw, dy), Vector2(dx + hw, dy - jh), AsFitasMap.RED, lw * 1.15, true)
			draw_line(Vector2(dx - hw, dy), Vector2(dx + hw, dy), AsFitasMap.RED, lw * 0.9, true)
			dest_on = _has_dest_here()
			var lfs := int(roundf(25.0 * k))
			var rn := str(b["room_nm"])
			var label := rn if rn.begins_with("SALA") else "SALA  ·  " + rn
			if dest_on:
				label = "DESTINO  ·  " + label
			var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, lfs).x
			var rw := tw + 30.0 * k
			var rh := 36.0 * k
			var rx := clampf(dx - rw * 0.5, 6.0 * k, maxf(6.0 * k, size.x - 6.0 * k - rw))
			var ry := origin.y - rh - 28.0 * k
			var rr := Rect2(rx, ry, rw, rh)
			draw_rect(rr, AsFitasMap.PAPER, true)
			draw_rect(rr, AsFitasMap.RED, false, (3.4 if dest_on else 2.6) * k)
			draw_string(font, Vector2(rx, ry + rh * 0.72), label, HORIZONTAL_ALIGNMENT_CENTER, rw, lfs, AsFitasMap.RED)
			# losango do DESTINO no vão da porta (pulsa de tamanho e de tinta), entre a
			# parede e a placa — não fica por cima do tracejado do labirinto
			if dest_on:
				var p := paper.dest_pulse()
				# haste curta ligando o losango ao vão
				var dc := Vector2(dx, dy - 14.5 * k)
				_diamond(dc, (6.5 + 3.0 * p) * k, Color(AsFitasMap.RED, 0.55 + 0.45 * p))
				draw_line(Vector2(dx, dy), Vector2(dx, dy - 8.0 * k), Color(AsFitasMap.RED, 0.6 + 0.4 * p), 2.8 * k)

		# --- elevador (sul): vão + plaquinha
		var ecol := int(b["ecol"])
		var ex := origin.x + (ecol + 0.5) * cell
		var ey := origin.y + rows * cell
		draw_line(Vector2(ex - cell * 0.5, ey), Vector2(ex + cell * 0.5, ey), AsFitasMap.PAPER, lw * 2.0)
		draw_line(Vector2(ex - cell * 0.42, ey), Vector2(ex + cell * 0.42, ey), AsFitasMap.RED, lw * 1.1, true)
		draw_line(Vector2(ex - cell * 0.42, ey), Vector2(ex - cell * 0.42, ey + 9.0 * k), AsFitasMap.RED, lw * 0.9, true)
		draw_line(Vector2(ex + cell * 0.42, ey), Vector2(ex + cell * 0.42, ey + 9.0 * k), AsFitasMap.RED, lw * 0.9, true)
		var efs := int(roundf(24.0 * k))
		var etxt := "ELEVADOR"
		var etw := font.get_string_size(etxt, HORIZONTAL_ALIGNMENT_LEFT, -1, efs).x
		var eh := 36.0 * k
		var ew := maxf(cell * 2.8, etw + 18.0 * k)
		var erx := clampf(ex - ew * 0.5, 6.0 * k, maxf(6.0 * k, size.x - 6.0 * k - ew))
		var er := Rect2(erx, ey + 18.0 * k, ew, eh)
		draw_rect(er, AsFitasMap.PAPER, true)
		draw_rect(er, AsFitasMap.RED, false, 2.8 * k)
		draw_string(font, Vector2(er.position.x, er.position.y + eh * 0.72), etxt, HORIZONTAL_ALIGNMENT_CENTER, ew, efs, AsFitasMap.RED)
		draw_line(Vector2(ex, ey + 9.0 * k), Vector2(clampf(ex, er.position.x + 8.0 * k, er.position.x + ew - 8.0 * k), er.position.y), AsFitasMap.RED, 2.4 * k)

		# --- VOCÊ (posição + direção) e caminho sugerido até a porta da sala
		var show_you: bool = paper.player_loc == "labirinto" and int(paper.player_floor) == int(paper.layer_floor) and paper.player_pos != Vector3.ZERO
		var you_at := Vector2.INF
		if show_you:
			var px := origin.x + (paper.player_pos.x - MapPaper.MAZE_X0) / MapPaper.MAZE_CELL * cell
			var py := origin.y + (paper.player_pos.z - MapPaper.MAZE_Z0) / MapPaper.MAZE_CELL * cell
			you_at = Vector2(
				clampf(px, origin.x + 22.0 * k + lw, origin.x + msize.x - 22.0 * k - lw),
				clampf(py, origin.y + 24.0 * k + lw, origin.y + msize.y - 26.0 * k - lw))
			if dest_on and has_room and dcol >= 0:
				_draw_path(origin, cell, Vector2i(cols, rows), b, dcol)
			_draw_you(you_at, paper.player_yaw)

	## Caminho sugerido (tracejado) da célula do jogador até a porta da sala —
	## só aparece quando o DESTINO está neste andar e o jogador está neste labirinto.
	func _draw_path(origin: Vector2, cell: float, grid: Vector2i, b: Dictionary, dcol: int) -> void:
		var path := _path_to_door(b["walls"], grid.x, grid.y, dcol)
		if path.size() < 2:
			return
		var pts := PackedVector2Array()
		for pc in path:
			pts.append(Vector2(origin.x + (float((pc as Vector2i).x) + 0.5) * cell, origin.y + (float((pc as Vector2i).y) + 0.5) * cell))
		pts.append(Vector2(origin.x + (dcol + 0.5) * cell, origin.y))
		var w := maxf(4.0, cell * 0.18)
		var dash := maxf(10.0 * k, cell * 0.42)
		for i in range(pts.size() - 1):
			draw_dashed_line(pts[i], pts[i + 1], AsFitasMap.AMBER, w, dash, true, true)

	func _player_cell() -> Vector2i:
		var pos: Vector3 = paper.player_pos
		return Vector2i(int(floor((pos.x - MapPaper.MAZE_X0) / MapPaper.MAZE_CELL)), int(floor((pos.z - MapPaper.MAZE_Z0) / MapPaper.MAZE_CELL)))

	func _path_to_door(walls: Array, cols: int, rows: int, dcol: int) -> Array:
		var pc := _player_cell()
		var key := "%d|%d|%d|%d" % [int(paper.layer_floor), pc.x, pc.y, dcol]
		if key == _path_key:
			return _path
		_path_key = key
		_path = []
		var target := Vector2i(dcol, 0)
		if pc.x < 0 or pc.y < 0 or pc.x >= cols or pc.y >= rows or dcol < 0 or dcol >= cols:
			return _path
		var prev := {}
		var q: Array[Vector2i] = [pc]
		prev[pc] = pc
		var head := 0
		while head < q.size():
			var cur: Vector2i = q[head]
			head += 1
			if cur == target:
				break
			var bits := int((walls[cur.y] as Array)[cur.x])
			for mv in [[1, Vector2i(0, -1)], [2, Vector2i(1, 0)], [4, Vector2i(0, 1)], [8, Vector2i(-1, 0)]]:
				if (bits & int(mv[0])) != 0:
					continue
				var nb: Vector2i = cur + (mv[1] as Vector2i)
				if nb.x < 0 or nb.y < 0 or nb.x >= cols or nb.y >= rows:
					continue
				if prev.has(nb):
					continue
				prev[nb] = cur
				q.append(nb)
		if not prev.has(target):
			return _path
		var cur2 := target
		while cur2 != pc:
			_path.append(cur2)
			cur2 = prev[cur2]
		_path.append(pc)
		_path.reverse()
		return _path

	func _draw_you(pp: Vector2, yaw: float) -> void:
		var font := UiFonts.mono()
		var dir := Vector2(-sin(yaw), -cos(yaw))
		var tip := pp + dir * 46.0 * k
		# seta de direção (halo de papel + tinta azul)
		draw_line(pp, tip, AsFitasMap.PAPER, 12.0 * k, true)
		draw_line(pp, tip, AsFitasMap.BLUE, 5.5 * k, true)
		var perp := Vector2(-dir.y, dir.x)
		draw_colored_polygon(PackedVector2Array([tip + dir * 11.0 * k, tip - dir * 5.0 * k + perp * 10.0 * k, tip - dir * 5.0 * k - perp * 10.0 * k]), AsFitasMap.BLUE)
		# disco
		draw_circle(pp, 22.0 * k, AsFitasMap.PAPER)
		draw_circle(pp, 17.0 * k, AsFitasMap.BLUE)
		draw_arc(pp, 17.0 * k, 0.0, TAU, 30, AsFitasMap.INK, 2.4 * k, true)
		# rótulo VOCÊ com contorno de papel (lê mesmo sobre as paredes)
		var fs := int(roundf(29.0 * k))
		var tw := font.get_string_size("VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var lp := pp + Vector2(32.0 * k, -22.0 * k)
		if lp.x + tw > size.x - 6.0 * k:
			lp.x = pp.x - 32.0 * k - tw
		lp.x = clampf(lp.x, 6.0 * k, maxf(6.0 * k, size.x - 6.0 * k - tw))
		lp.y = clampf(lp.y, fs * 1.05 + 4.0 * k, size.y - 8.0 * k)
		draw_string_outline(font, lp, "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(ceil(7.0 * k)), AsFitasMap.PAPER)
		draw_string(font, lp, "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, AsFitasMap.BLUE)

	func _draw_room_plan(b: Dictionary) -> void:
		var font := UiFonts.mono()
		var tf := _xform(b)
		var origin: Vector2 = tf["origin"]
		var scl: float = tf["cell"]
		var msize: Vector2 = tf["size"]
		var loc := str(b["loc"])
		var nm := str(Game.ROOM_NAMES.get(loc, loc.to_upper()))
		var nfs := int(roundf(28.0 * k))
		draw_string(font, Vector2(18.0 * k, 34.0 * k), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, nfs, AsFitasMap.INK)
		var nw := font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, nfs).x
		draw_string(font, Vector2(18.0 * k + nw + 18.0 * k, 34.0 * k), "PLANTA BAIXA  ·  SEM ESCALA", HORIZONTAL_ALIGNMENT_LEFT, -1, int(roundf(19.0 * k)), Color(AsFitasMap.INK, 0.62))
		# piso + contorno
		draw_rect(Rect2(origin, msize), AsFitasMap.PAPER, true)
		draw_rect(Rect2(origin, msize), AsFitasMap.INK, false, maxf(2.0, 2.2 * k))
		# paredes
		var minx := float(b["minx"])
		var minz := float(b["minz"])
		for wl in b["walls"]:
			var a: Array = wl
			var wx := float(a[0])
			var wz := float(a[1])
			var sw := maxf(float(a[2]) * scl, 4.0 * k)
			var sd := maxf(float(a[3]) * scl, 4.0 * k)
			var p0 := origin + Vector2((wx - minx) * scl - sw * 0.5, (wz - minz) * scl - sd * 0.5)
			draw_rect(Rect2(p0, Vector2(sw, sd)), AsFitasMap.INK, true)
		# elevador: caixa vermelha com o nome; se a sala é estreita, a etiqueta vai ao lado
		var elev: Array = b["elev"]
		var show_you: bool = paper.player_loc == loc and int(paper.player_floor) == int(paper.layer_floor) and paper.player_pos != Vector3.ZERO
		if elev.size() >= 2:
			var ep := origin + Vector2((float(elev[0]) - minx) * scl, (float(elev[1]) - minz) * scl)
			var efs := int(roundf(24.0 * k))
			var etxt := "ELEVADOR"
			var etw := font.get_string_size(etxt, HORIZONTAL_ALIGNMENT_LEFT, -1, efs).x
			var eh := maxf(0.9 * scl, 36.0 * k)
			var ew := maxf(1.8 * scl, etw + 18.0 * k)
			var er := Rect2(ep - Vector2(ew * 0.5, eh * 0.5), Vector2(ew, eh))
			var side_tag := ew > msize.x * 0.92 and size.x - (origin.x + msize.x) > ew + 26.0 * k
			if side_tag:
				er.position = Vector2(origin.x + msize.x + 26.0 * k, clampf(ep.y - eh * 0.5, 44.0 * k, maxf(44.0 * k, size.y - 8.0 * k - eh)))
				draw_line(ep, Vector2(er.position.x, er.position.y + eh * 0.5), AsFitasMap.RED, 2.4 * k)
				draw_circle(ep, 5.0 * k, AsFitasMap.RED)
			else:
				er.position.x = clampf(er.position.x, 6.0 * k, maxf(6.0 * k, size.x - 6.0 * k - ew))
				er.position.y = clampf(er.position.y, 44.0 * k, maxf(44.0 * k, size.y - 8.0 * k - eh))
			draw_rect(er, AsFitasMap.PAPER, true)
			draw_rect(er, AsFitasMap.RED, false, 2.8 * k)
			draw_string(font, Vector2(er.position.x, er.position.y + eh * 0.72), etxt, HORIZONTAL_ALIGNMENT_CENTER, ew, efs, AsFitasMap.RED)
			if _dest_is_elevator():
				var p := paper.dest_pulse()
				var dc := er.position + Vector2(-16.0 * k, eh * 0.5)
				if dc.x < 14.0 * k:
					dc.x = er.position.x + ew + 16.0 * k
				dc.y = clampf(dc.y, 14.0 * k, size.y - 14.0 * k)
				_diamond(dc, (10.0 + 3.0 * p) * k, Color(AsFitasMap.RED, 0.55 + 0.45 * p))
				draw_arc(dc, (15.0 + 5.0 * p) * k, 0.0, TAU, 26, Color(AsFitasMap.RED, 0.20 + 0.40 * (1.0 - p)), 2.4 * k, true)
		if show_you:
			var pp := origin + Vector2((paper.player_pos.x - minx) * scl, (paper.player_pos.z - minz) * scl)
			pp.x = clampf(pp.x, 10.0 * k, size.x - 10.0 * k)
			pp.y = clampf(pp.y, 44.0 * k, size.y - 10.0 * k)
			_draw_you(pp, paper.player_yaw)

	## Posições dos marcadores desenhados agora (coordenadas locais da vista) — QA.
	func markers() -> Dictionary:
		var out := {"player_on": false, "player_at": Vector2.INF, "dest_on": false, "dest_at": Vector2.INF,
			"elevator_at": Vector2.INF, "door_at": Vector2.INF, "path_len": 0, "kind": ""}
		if paper == null:
			return out
		var b := base_layout()
		if b.is_empty():
			return out
		out["kind"] = str(b.get("kind", ""))
		if bool(b.get("empty", false)):
			return out
		var tf := _xform(b)
		var origin: Vector2 = tf["origin"]
		var cell: float = tf["cell"]
		if str(b.get("kind", "")) == "maze":
			out["elevator_at"] = Vector2(origin.x + (float(int(b["ecol"])) + 0.5) * cell, origin.y + float(int(b["rows"])) * cell)
			if bool(b["has_room"]) and int(b["dcol"]) >= 0:
				out["door_at"] = Vector2(origin.x + (float(int(b["dcol"])) + 0.5) * cell, origin.y)
				if _has_dest_here():
					out["dest_on"] = true
					out["dest_at"] = out["door_at"]
			if paper.player_loc == "labirinto" and int(paper.player_floor) == int(paper.layer_floor) and paper.player_pos != Vector3.ZERO:
				out["player_on"] = true
				out["player_at"] = Vector2(
					origin.x + (paper.player_pos.x - MapPaper.MAZE_X0) / MapPaper.MAZE_CELL * cell,
					origin.y + (paper.player_pos.z - MapPaper.MAZE_Z0) / MapPaper.MAZE_CELL * cell)
				if bool(out["dest_on"]):
					out["path_len"] = _path_to_door(b["walls"], int(b["cols"]), int(b["rows"]), int(b["dcol"])).size()
		else:
			var elev: Array = b["elev"]
			if elev.size() >= 2:
				out["elevator_at"] = origin + Vector2((float(elev[0]) - float(b["minx"])) * cell, (float(elev[1]) - float(b["minz"])) * cell)
				if _dest_is_elevator():
					out["dest_on"] = true
					out["dest_at"] = out["elevator_at"]
			if paper.player_loc == str(b["loc"]) and int(paper.player_floor) == int(paper.layer_floor) and paper.player_pos != Vector3.ZERO:
				out["player_on"] = true
				out["player_at"] = origin + Vector2((paper.player_pos.x - float(b["minx"])) * cell, (paper.player_pos.z - float(b["minz"])) * cell)
		return out
