class_name AsFitasInventory
extends CanvasLayer
## Carteira de papel do Carlito. Lista o que o jogador carrega, sem ids crus.
## É um modal de leitura: I ou ESC fecha, o HUD some e o mundo pausa.

signal closed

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
	"cifra_arquivista": "CIFRA — ARQUIVISTA",
	"tablet": "TABLET",
}

const ITEM_DESCRIPTIONS := {
	"mapa": "A planta que estava na parede do corredor. Sem rota.",
	"armario_key": "Chave pequena, fria, com a etiqueta do Dr. Linus.",
	"fusivel_1": "Porcelana, contatos escuros. Um dos três.",
	"fusivel_2": "Porcelana, contatos escuros. Um dos três.",
	"fusivel_3": "Porcelana, contatos escuros. Um dos três.",
	"foto_polaroid": "Cinco pessoas. Oribela no canto, sorrindo.",
	"cartao_hino": "AGALEON → PIEDADE → PERDIÇÃO.",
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
}

var _active := false
var _root: Control
var _list: VBoxContainer
var _counter: Label


func _ready() -> void:
	layer = 145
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
	dim.color = Color(0, 0, 0, 0.76)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 600)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.73, 0.67, 0.51)
	style.border_color = Color(0.28, 0.22, 0.13, 0.9)
	style.set_border_width_all(2)
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 24
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 22)
	panel.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	margin.add_child(col)

	var title := Label.new()
	title.text = "PERTENCES"
	title.add_theme_font_override("font", UiFonts.mono())
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(0.12, 0.10, 0.06))
	col.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "O QUE VOCÊ CARREGA  ·  I / ESC FECHA"
	subtitle.add_theme_font_override("font", UiFonts.mono())
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.28, 0.22, 0.13))
	col.add_child(subtitle)

	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color(0.28, 0.22, 0.13, 0.6)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 6)
	scroll.add_child(_list)

	_counter = Label.new()
	_counter.add_theme_font_override("font", UiFonts.mono())
	_counter.add_theme_font_size_override("font_size", 12)
	_counter.add_theme_color_override("font_color", Color(0.28, 0.22, 0.13))
	col.add_child(_counter)


func open(items: Array) -> void:
	visible = true
	_active = true
	_rebuild(items)
	Audio.play_sfx("map_paper", -12.0)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	closed.emit()


func _rebuild(items: Array) -> void:
	for child in _list.get_children():
		child.queue_free()
	if items.is_empty():
		_add_empty("VOCÊ NÃO CARREGA NADA.")
		_counter.text = "0 ITENS"
		return
	for raw_id in items:
		var item_id := str(raw_id)
		_add_item(item_id)
	_counter.text = "%d %s" % [items.size(), "ITEM" if items.size() == 1 else "ITENS"]


func _add_empty(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", UiFonts.mono())
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(0.28, 0.22, 0.13))
	_list.add_child(label)


func _add_item(item_id: String) -> void:
	var row := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.10, 0.06, 0.08)
	style.border_color = Color(0.28, 0.22, 0.13, 0.35)
	style.set_border_width_all(1)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	row.add_theme_stylebox_override("panel", style)
	_list.add_child(row)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	row.add_child(col)

	var name_label := Label.new()
	name_label.text = str(ITEM_NAMES.get(item_id, item_id.replace("_", " ").to_upper()))
	name_label.add_theme_font_override("font", UiFonts.mono())
	name_label.add_theme_font_size_override("font_size", 17)
	name_label.add_theme_color_override("font_color", Color(0.12, 0.10, 0.06))
	col.add_child(name_label)

	var desc := Label.new()
	desc.text = str(ITEM_DESCRIPTIONS.get(item_id, "Sem descrição registrada."))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_override("font", UiFonts.mono())
	desc.add_theme_font_size_override("font_size", 12)
	desc.add_theme_color_override("font_color", Color(0.28, 0.22, 0.13))
	col.add_child(desc)


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		if key == KEY_I or key == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()
