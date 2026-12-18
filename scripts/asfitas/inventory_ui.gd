class_name AsFitasInventory
extends CanvasLayer
## Inventário do Carlito (redesenhado): grade de itens à esquerda + ficha do
## item selecionado à direita, fundo escuro com granulação/scanlines (estilo
## found-footage), acento ciano-gelo na seleção. Todo item é INTERAGÍVEL:
## [E]/clique em "ABRIR / USAR" emite `item_used(id)` e o Main resolve o uso
## (papéis abrem o design via zoom, mapa abre a planta, tablet abre o vídeo…).
## I / ESC fecha. O jogador pode abrir o inventário a qualquer momento do jogo.

signal closed
signal item_used(id: String)

const ITEM_NAMES := {
	"mapa": "PLANTA DO LABIRINTO",
	"armario_key": "CHAVE DO ARMÁRIO",
	"fusivel_1": "FUSÍVEL DE PORCELANA I",
	"fusivel_2": "FUSÍVEL DE PORCELANA II",
	"fusivel_3": "FUSÍVEL DE PORCELANA III",
	"foto_polaroid": "POLAROID — A ÚLTIMA",
	"cartao_hino": "CARTÃO DE HINO",
	"fita_vhs_sem_etiqueta": "FITA VHS SEM ETIQUETA",
	"cabo_valvula": "CABO DE VÁLVULA",
	"chave_fenda": "CHAVE DE FENDA",
	"recibo_jerico": "RECIBO — JERICÓ",
	"caderno_achados": "CADERNO DE TRANSFERÊNCIAS",
	"grampo_oribela": "GRAMPO DE CABELO",
	"fita_02": "FITA 02 — O. NARCISO",
	"fita_cassete_oribela": "CASSETE — ORIBELA",
	"diagrama_valvulas": "DIAGRAMA DAS VÁLVULAS",
	"cifra_arquivista": "CIFRA — MINERVA",
	"tablet": "TABLET",
	"missal": "MISSAL DE AGALEON",
}

const ITEM_DESCRIPTIONS := {
	"mapa": "A planta que estava na parede do corredor. Sem rota.",
	"armario_key": "Chave pequena, fria, com a etiqueta do Dr. Linus.",
	"fusivel_1": "Porcelana, contatos escuros. Um dos três.",
	"fusivel_2": "Porcelana, contatos escuros. Um dos três.",
	"fusivel_3": "Porcelana, contatos escuros. Um dos três.",
	"foto_polaroid": "Cinco pessoas. Oribela no canto, sorrindo.",
	"cartao_hino": "AGALEON / PIEDADE / PERDIÇÃO. Acender nesta ordem.",
	"fita_vhs_sem_etiqueta": "A etiqueta foi arrancada. A fita ainda gira.",
	"cabo_valvula": "Cabo de ferro com rosca. Serve no painel.",
	"chave_fenda": "Ferramenta curta, gasta nas pontas.",
	"recibo_jerico": "Uma entrega antiga, com o nome de Jericó.",
	"caderno_achados": "Transferências de chaves e objetos.",
	"grampo_oribela": "Um grampo de cabelo. Ainda tem fio escuro.",
	"fita_02": "ORIBELA NARCISO — NÃO REPRODUZIR.",
	"fita_cassete_oribela": "Uma cassete de áudio. A fita está tensa.",
	"diagrama_valvulas": "Um desenho técnico do painel das máquinas.",
	"cifra_arquivista": "O nome decifrado na gaveta do arquivo. A palavra que abre o que estava escondido.",
	"tablet": "A tela ainda tem carga. O vídeo está guardado.",
	"missal": "O missal da capela. Três nomes, uma ordem.",
}

const C_BONE := Color(0.90, 0.88, 0.80)
const C_DIM := Color(0.56, 0.60, 0.52)
const C_COLD := Color(0.62, 0.86, 0.90)
const C_AMBER := Color(0.77, 0.57, 0.23)
const C_LINE := Color(0.32, 0.38, 0.34, 0.55)
const C_SLOT_BG := Color(0.02, 0.03, 0.028, 0.72)
const C_SLOT_HOVER := Color(0.06, 0.10, 0.09, 0.92)

var _active := false
var _items: Array = []
var _selected := 0
var _root: Control
var _grid: GridContainer
var _slots: Array[Button] = []
var _empty_label: Label
var _name_label: Label
var _desc_label: Label
var _hint_label: Label
var _counter: Label
var _use_btn: Button


func _ready() -> void:
	layer = 145
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


## Fundo procedural: gradiente escuro + scanlines discretas (lingugem VHS).
class Backdrop:
	extends Control

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var bands := 18
		for i in range(bands):
			var t0 := float(i) / float(bands)
			var a := lerpf(0.93, 0.80, t0)
			draw_rect(Rect2(0.0, h * t0, w, h / float(bands) + 1.0), Color(0.012, 0.016, 0.015, a))
		# scanlines finas
		var y := 0.0
		while y < h:
			draw_line(Vector2(0.0, y), Vector2(w, y), Color(1.0, 1.0, 1.0, 0.022), 1.0)
			y += 4.0
		# vinheta nas bordas
		draw_rect(Rect2(0.0, 0.0, w, 48.0), Color(0.0, 0.0, 0.0, 0.55))
		draw_rect(Rect2(0.0, h - 54.0, w, 54.0), Color(0.0, 0.0, 0.0, 0.62))


func _mk_label(text_value: String, font: Font, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text_value
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _flat(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.corner_radius_top_left = 0
	sb.corner_radius_top_right = 0
	sb.corner_radius_bottom_left = 0
	sb.corner_radius_bottom_right = 0
	return sb


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var backdrop := Backdrop.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 84)
	margin.add_theme_constant_override("margin_right", 84)
	margin.add_theme_constant_override("margin_top", 56)
	margin.add_theme_constant_override("margin_bottom", 48)
	_root.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	margin.add_child(col)

	# ---- cabeçalho
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 18)
	col.add_child(head)
	var title := _mk_label("INVENTÁRIO", UiFonts.display(), 40, C_BONE)
	head.add_child(title)
	var tag := _mk_label("FITA 01  ·  CARLITO PASCOAL", UiFonts.mono(), 13, C_DIM)
	tag.size_flags_vertical = Control.SIZE_SHRINK_END
	head.add_child(tag)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(spacer)
	_counter = _mk_label("0 ITENS", UiFonts.mono(), 14, C_DIM)
	_counter.size_flags_vertical = Control.SIZE_SHRINK_END
	head.add_child(_counter)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = C_LINE
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)

	# ---- corpo: grade | ficha do item
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 40)
	col.add_child(body)

	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 560
	left.add_theme_constant_override("separation", 10)
	body.add_child(left)

	_empty_label = _mk_label("VOCÊ NÃO CARREGA NADA.", UiFonts.mono(), 18, C_DIM)
	_empty_label.visible = false
	left.add_child(_empty_label)

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	left.add_child(_grid)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 12)
	body.add_child(right)

	var right_rule := ColorRect.new()
	right_rule.custom_minimum_size.y = 1
	right_rule.color = C_LINE
	right_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(right_rule)

	_name_label = _mk_label("", UiFonts.serif(), 30, C_BONE)
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_name_label)

	_desc_label = _mk_label("", UiFonts.mono(), 15, C_DIM)
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.custom_minimum_size.x = 320
	right.add_child(_desc_label)

	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(gap)

	_hint_label = _mk_label("", UiFonts.mono(), 14, C_COLD)
	right.add_child(_hint_label)

	_use_btn = Button.new()
	_use_btn.text = "  ABRIR / USAR"
	_use_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_use_btn.custom_minimum_size = Vector2(300, 44)
	_use_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_use_btn.add_theme_font_override("font", UiFonts.mono())
	_use_btn.add_theme_font_size_override("font_size", 15)
	_use_btn.add_theme_color_override("font_color", C_BONE)
	_use_btn.add_theme_color_override("font_hover_color", C_COLD)
	_use_btn.add_theme_color_override("font_focus_color", C_COLD)
	_use_btn.add_theme_stylebox_override("normal", _flat(Color(0.05, 0.08, 0.07, 0.7), C_LINE, 1))
	_use_btn.add_theme_stylebox_override("hover", _flat(C_SLOT_HOVER, C_COLD, 1))
	_use_btn.add_theme_stylebox_override("focus", _flat(C_SLOT_HOVER, C_COLD, 1))
	_use_btn.add_theme_stylebox_override("pressed", _flat(Color(0.10, 0.16, 0.14, 0.95), C_COLD, 1))
	_use_btn.pressed.connect(_use_selected)
	right.add_child(_use_btn)

	# ---- rodapé
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 22)
	col.add_child(foot)
	foot.add_child(_mk_label("[↑↓←→] SELECIONAR", UiFonts.mono(), 12, C_DIM))
	foot.add_child(_mk_label("[E] ABRIR / USAR", UiFonts.mono(), 12, C_COLD))
	foot.add_child(_mk_label("[I] / [ESC] FECHAR", UiFonts.mono(), 12, C_DIM))


func open(items: Array) -> void:
	_items = []
	for raw in items:
		var id := str(raw)
		if id != "":
			_items.append(id)
	_selected = 0
	visible = true
	_active = true
	_rebuild()
	Audio.play_sfx("map_paper", -12.0)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	closed.emit()


func is_active() -> bool:
	return _active


func _display_name(item_id: String) -> String:
	if ITEM_NAMES.has(item_id):
		return str(ITEM_NAMES[item_id])
	if item_id.begins_with("doc_"):
		var doc: Dictionary = AsFitasDocs.get_doc(item_id.trim_prefix("doc_"))
		return str(doc.get("title", "PAPEL RECOLHIDO"))
	return item_id.replace("_", " ").to_upper()


func _display_desc(item_id: String) -> String:
	if ITEM_DESCRIPTIONS.has(item_id):
		return str(ITEM_DESCRIPTIONS[item_id])
	if item_id.begins_with("doc_"):
		var doc: Dictionary = AsFitasDocs.get_doc(item_id.trim_prefix("doc_"))
		return "PAPEL RECOLHIDO  ·  " + str(doc.get("meta", "ARQUIVO CONFIDENCIAL  ·  T.U.R."))
	return "Sem descrição registrada."


func _glyph_for(item_id: String) -> String:
	if item_id.begins_with("doc_"):
		return "▤"
	match item_id:
		"mapa":
			return "▦"
		"tablet":
			return "▣"
		"fita_02", "fita_vhs_sem_etiqueta", "fita_cassete_oribela":
			return "⏵"
		"armario_key":
			return "⚿"
		"fusivel_1", "fusivel_2", "fusivel_3":
			return "⌁"
		"chave_fenda":
			return "⚒"
		"cartao_hino", "missal":
			return "✝"
		"cabo_valvula":
			return "⌇"
		"diagrama_valvulas":
			return "⌸"
		"cifra_arquivista":
			return "✎"
		"foto_polaroid":
			return "▣"
	return "◆"


func _rebuild() -> void:
	for b in _slots:
		if is_instance_valid(b):
			b.queue_free()
	_slots.clear()
	_items = _items.filter(func(id: Variant) -> bool: return str(id) != "")
	if _items.is_empty():
		_empty_label.visible = true
		_grid.visible = false
		_counter.text = "0 ITENS"
		_selected = 0
		_refresh_info()
		return
	_empty_label.visible = false
	_grid.visible = true
	_selected = clampi(_selected, 0, _items.size() - 1)
	for i in range(_items.size()):
		var id := str(_items[i])
		var b := Button.new()
		b.custom_minimum_size = Vector2(100, 92)
		b.focus_mode = Control.FOCUS_NONE
		b.text = "%s\n%s" % [_glyph_for(id), id.substr(0, 1).to_upper() if not id.begins_with("doc_") else "DOC"]
		b.add_theme_font_override("font", UiFonts.mono())
		b.add_theme_font_size_override("font_size", 15)
		b.add_theme_color_override("font_color", C_BONE)
		b.add_theme_color_override("font_hover_color", C_COLD)
		b.add_theme_stylebox_override("normal", _flat(C_SLOT_BG, C_LINE, 1))
		b.add_theme_stylebox_override("hover", _flat(C_SLOT_HOVER, C_COLD, 1))
		b.add_theme_stylebox_override("pressed", _flat(Color(0.10, 0.16, 0.14, 0.95), C_COLD, 2))
		b.pressed.connect(_on_slot_pressed.bind(i))
		_grid.add_child(b)
		_slots.append(b)
	_counter.text = "%d %s" % [_items.size(), "ITEM" if _items.size() == 1 else "ITENS"]
	_style_slots()
	_refresh_info()


func _style_slots() -> void:
	for i in range(_slots.size()):
		var b := _slots[i]
		if not is_instance_valid(b):
			continue
		var sel := i == _selected
		b.add_theme_stylebox_override("normal", _flat(C_SLOT_HOVER if sel else C_SLOT_BG, C_COLD if sel else C_LINE, 2 if sel else 1))
		b.add_theme_color_override("font_color", C_COLD if sel else C_BONE)


func _refresh_info() -> void:
	if _items.is_empty():
		_name_label.text = "—"
		_desc_label.text = "Nada nos bolsos. O que você achar fica aqui: papéis recolhidos somem da mesa e viram itens."
		_hint_label.text = ""
		_use_btn.disabled = true
		_use_btn.visible = false
		return
	var id := str(_items[clampi(_selected, 0, _items.size() - 1)])
	_name_label.text = _display_name(id)
	_desc_label.text = _display_desc(id)
	_hint_label.text = "[E] ABRIR / USAR  ·  " + _hint_for(id)
	_use_btn.disabled = false
	_use_btn.visible = true
	_use_btn.text = "  " + _hint_for(id)


func _hint_for(item_id: String) -> String:
	if item_id.begins_with("doc_"):
		return "LER O DOCUMENTO"
	match item_id:
		"mapa":
			return "ABRIR A PLANTA"
		"tablet":
			return "ASSISTIR AO VÍDEO"
		"cartao_hino":
			return "LER O CARTÃO"
		"diagrama_valvulas":
			return "VER O DIAGRAMA"
		"cifra_arquivista":
			return "LER A CIFRA"
		"recibo_jerico":
			return "LER O RECIBO"
		"caderno_achados":
			return "LER O CADERNO"
		"missal":
			return "ABRIR O MISSAL"
		"fita_02", "fita_vhs_sem_etiqueta", "fita_cassete_oribela":
			return "EXAMINAR A FITA"
	return "EXAMINAR"


func _on_slot_pressed(index: int) -> void:
	if index < 0 or index >= _items.size():
		return
	if _selected == index:
		_use_selected()
		return
	_selected = index
	_style_slots()
	_refresh_info()


func _move_selection(dx: int, dy: int) -> void:
	if _items.is_empty():
		return
	var cols := 5
	var n := _items.size()
	var idx := _selected
	# anda no eixo mantendo linha/coluna
	if dy != 0:
		var nxt := idx + dy * cols
		if nxt >= 0 and nxt < n:
			idx = nxt
	elif dx != 0:
		var col := idx % cols
		var row := idx / cols
		var nc := clampi(col + dx, 0, cols - 1)
		var ni := row * cols + nc
		if ni < 0:
			ni = 0
		if ni >= n:
			ni = n - 1
		idx = ni
	if idx != _selected:
		_selected = idx
		_style_slots()
		_refresh_info()


func _use_selected() -> void:
	if _items.is_empty() or _selected < 0 or _selected >= _items.size():
		return
	var id := str(_items[_selected])
	Audio.play_sfx("switch", -14.0)
	item_used.emit(id)


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		match key:
			KEY_I, KEY_ESCAPE:
				close()
				get_viewport().set_input_as_handled()
			KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_use_selected()
				get_viewport().set_input_as_handled()
			KEY_UP, KEY_W:
				_move_selection(0, -1)
				get_viewport().set_input_as_handled()
			KEY_DOWN, KEY_S:
				_move_selection(0, 1)
				get_viewport().set_input_as_handled()
			KEY_LEFT, KEY_A:
				_move_selection(-1, 0)
				get_viewport().set_input_as_handled()
			KEY_RIGHT, KEY_D:
				_move_selection(1, 0)
				get_viewport().set_input_as_handled()
