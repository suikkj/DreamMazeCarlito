class_name AsFitasInventory
extends CanvasLayer
## Tela 03 — Acervo / "Biblioteca de Fitas" found-footage v3
## (doc DIRECAO-ARTE-UI-FOUND-FOOTAGE §4.3 + PESQUISA §7).
##
## Uma tela, três zonas, lista-índice (não grade de cards):
##   cabeçalho OSD `ACERVO — FITA 01 · PROVAS 03/26 · ❚❚ PAUSA` + abas
##   `[F1] ITENS` / `[F2] ESCRITOS` (ativa em bloco invertido);
##   esquerda: linhas OSD (nº + nome + selo NOVO em vermelho em coluna própria,
##   seleção = bloco invertido + `>` + sombra dura);
##   centro: janela 4:3 do monitor com o design do papel selecionado
##   (AsFitasDocs.DESIGNS) ou `SEM REGISTRO` com ruído;
##   direita: ficha — etiqueta de papel (LABEL_PAPER + Special Elite) com o nome
##   + descrição (ITEM_DESCRIPTIONS / docs) + ação `[E] …` + `ESC FECHAR`.
## API preservada: `open(items)`, `close()`, `is_active()`, sinais `closed` /
## `item_used(id)`, `_items` (Array de ids), `_selected` (índice em `_items`),
## `_use_selected()`. O Main resolve o uso (papéis abrem o design via zoom etc.).
## Sem COMBINAR/DESCARTAR/drag (D11): não há regra de jogo para isso.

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

const TAB_ITENS := 0
const TAB_ESCRITOS := 1

var _active := false
var _items: Array = []
var _selected := 0
var _tab := TAB_ITENS
var _rows: Array[int] = []
var _row_buttons: Array[Button] = []
var _row_badges: Array[Label] = []
var _seen_ids: Dictionary = {}
var _new_ids: Dictionary = {}
var _t := 0.0

var _root: Control
var _margin: MarginContainer
var _provas: Label
var _pause_lbl: Label
var _tab_itens: Label
var _tab_escritos: Label
var _list_scroll: ScrollContainer
var _list_box: VBoxContainer
var _empty_list: Label
var _monitor_ratio: AspectRatioContainer
var _monitor_panel: PanelContainer
var _monitor_tex: TextureRect
var _monitor_empty: Label
var _noise: _Noise
var _tag_wrap: Control
var _tag_panel: PanelContainer
var _name_label: Label
var _desc_label: Label
var _action_label: Label
var _hint_label: Label
var _counter: Label


func _ready() -> void:
	layer = 145
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	if not Game.settings_changed.is_connected(_apply_margins):
		Game.settings_changed.connect(_apply_margins)
	get_viewport().size_changed.connect(_apply_margins)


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


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(FoundFootageUI.TAPE_BLACK, 0.94)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_margin)
	_apply_margins()

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 10)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(col)

	# ---- cabeçalho OSD
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 22)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(head)
	head.add_child(FoundFootageUI.osd_label("ACERVO — FITA 01", 30, FoundFootageUI.OSD_WHITE))
	_provas = FoundFootageUI.osd_label("PROVAS 00/00", 22, FoundFootageUI.LCD_OSD)
	_provas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(_provas)
	var head_space := Control.new()
	head_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(head_space)
	_pause_lbl = FoundFootageUI.osd_label("❚❚ PAUSA", 26, FoundFootageUI.DATE_AMBER)
	head.add_child(_pause_lbl)

	# ---- abas em texto OSD; ativa = bloco invertido
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 16)
	tabs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(tabs)
	_tab_itens = FoundFootageUI.osd_label("[F1] ITENS", 24, FoundFootageUI.LCD_OSD)
	tabs.add_child(_tab_itens)
	_tab_escritos = FoundFootageUI.osd_label("[F2] ESCRITOS", 24, FoundFootageUI.LCD_OSD)
	tabs.add_child(_tab_escritos)

	# ---- corpo: lista | monitor 4:3 | ficha
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 30)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(body)

	# esquerda: lista-índice
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 450
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(left)
	_list_scroll = ScrollContainer.new()
	_list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	left.add_child(_list_scroll)
	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 4)
	_list_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list_scroll.add_child(_list_box)
	_empty_list = FoundFootageUI.osd_label("NENHUM REGISTRO NESTA ABA", 24, FoundFootageUI.LCD_OSD)
	_empty_list.visible = false
	left.add_child(_empty_list)

	# centro: monitor 4:3
	var center := VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("separation", 8)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(center)
	_monitor_ratio = AspectRatioContainer.new()
	_monitor_ratio.ratio = 4.0 / 3.0
	_monitor_ratio.stretch_mode = AspectRatioContainer.STRETCH_WIDTH_CONTROLS_HEIGHT
	_monitor_ratio.custom_minimum_size = Vector2(360, 270)
	_monitor_ratio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_monitor_ratio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_monitor_ratio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_monitor_ratio)
	_monitor_panel = PanelContainer.new()
	var msb := StyleBoxFlat.new()
	msb.bg_color = Color(0.015, 0.017, 0.015, 1.0)
	msb.border_color = Color(FoundFootageUI.OSD_WHITE, 0.45)
	msb.set_border_width_all(2)
	msb.set_corner_radius_all(0)
	# respiro interno: o design do papel não encosta na moldura do monitor
	msb.content_margin_left = 12
	msb.content_margin_right = 12
	msb.content_margin_top = 12
	msb.content_margin_bottom = 12
	_monitor_panel.add_theme_stylebox_override("panel", msb)
	_monitor_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_monitor_ratio.add_child(_monitor_panel)
	_monitor_tex = TextureRect.new()
	_monitor_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_monitor_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_monitor_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_monitor_panel.add_child(_monitor_tex)
	_noise = _Noise.new()
	_noise.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_noise.visible = false
	_monitor_panel.add_child(_noise)
	_monitor_empty = FoundFootageUI.osd_label("SEM REGISTRO", 30, FoundFootageUI.LCD_OSD)
	_monitor_empty.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_monitor_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_monitor_empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_monitor_empty.visible = false
	_monitor_panel.add_child(_monitor_empty)

	# direita: ficha (etiqueta de papel + descrição + ação)
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 420
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 14)
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(right)

	_tag_wrap = Control.new()
	_tag_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag_wrap.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	right.add_child(_tag_wrap)
	_tag_panel = PanelContainer.new()
	_tag_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = FoundFootageUI.LABEL_PAPER
	tsb.border_color = FoundFootageUI.LABEL_INK
	tsb.set_border_width_all(0)
	tsb.set_corner_radius_all(0)
	tsb.content_margin_left = 22
	tsb.content_margin_right = 22
	tsb.content_margin_top = 12
	tsb.content_margin_bottom = 14
	tsb.shadow_color = Color(0, 0, 0, 0)
	_tag_panel.add_theme_stylebox_override("panel", tsb)
	_tag_wrap.add_child(_tag_panel)
	_name_label = Label.new()
	_name_label.text = "—"
	_name_label.add_theme_font_override("font", FoundFootageUI.font_label())
	_name_label.add_theme_font_size_override("font_size", 32)
	_name_label.add_theme_color_override("font_color", FoundFootageUI.LABEL_INK)
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name_label.custom_minimum_size.x = 360
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag_panel.add_child(_name_label)
	_layout_tag()

	_desc_label = Label.new()
	_desc_label.text = ""
	_desc_label.add_theme_font_override("font", FoundFootageUI.font_mono())
	_desc_label.add_theme_font_size_override("font_size", 26)
	_desc_label.add_theme_color_override("font_color", Color(0.86, 0.88, 0.84))
	_desc_label.add_theme_constant_override("line_spacing", 4)
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.custom_minimum_size.x = 400
	_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(_desc_label)

	var r_gap := Control.new()
	r_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(r_gap)

	_action_label = FoundFootageUI.osd_label("", 26, FoundFootageUI.OSD_WHITE)
	_action_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_action_label.custom_minimum_size.x = 400
	right.add_child(_action_label)
	_hint_label = FoundFootageUI.osd_label("ESC FECHAR", 20, FoundFootageUI.LCD_OSD)
	right.add_child(_hint_label)

	# ---- rodapé
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 18)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	foot.add_child(FoundFootageUI.osd_label("▲▼ SELECIONAR   E ABRIR / USAR   F1/F2 TROCAR   I / ESC FECHAR", 20, FoundFootageUI.OSD_WHITE))
	var foot_space := Control.new()
	foot_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(foot_space)
	_counter = FoundFootageUI.osd_label("0 REGISTROS", 20, FoundFootageUI.LCD_OSD)
	foot.add_child(_counter)


## Recalcula o tamanho da etiqueta (texto muda por seleção) e mantém a leve
## rotação no PanelContainer — o pai é um Control neutro, não um Container.
func _layout_tag() -> void:
	if _tag_panel == null or _tag_wrap == null:
		return
	var ms: Vector2 = _tag_panel.get_combined_minimum_size()
	ms.x = maxf(ms.x, 240.0)
	_tag_wrap.custom_minimum_size = ms + Vector2(16, 16)
	_tag_panel.position = Vector2(8, 8)
	_tag_panel.size = ms
	_tag_panel.pivot_offset = ms * 0.5
	_tag_panel.rotation_degrees = -1.4


func open(items: Array) -> void:
	_items = []
	for raw in items:
		var id := str(raw)
		if id != "":
			_items.append(id)
	_selected = 0
	_tab = TAB_ITENS
	# Selo NOVO: tudo o que aparece pela primeira vez nesta sessão.
	for id2: String in _items:
		if not _seen_ids.has(id2):
			_new_ids[id2] = true
			_seen_ids[id2] = true
	visible = true
	_active = true
	_rebuild()
	# Foco de UI no próprio Acervo (navegação é manual em _input, mas o dono do
	# foco fica não-nulo para teclado/acessibilidade — exigência do QA ui_found).
	_root.focus_mode = Control.FOCUS_ALL
	_root.grab_focus()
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


func _rows_for_tab() -> Array[int]:
	var out: Array[int] = []
	for i in range(_items.size()):
		var id := str(_items[i])
		if _tab == TAB_ESCRITOS and not id.begins_with("doc_"):
			continue
		out.append(i)
	return out


func _rebuild() -> void:
	for b in _row_buttons:
		if is_instance_valid(b):
			b.get_parent().queue_free()
	_row_buttons.clear()
	_row_badges.clear()
	_rows = _rows_for_tab()
	_empty_list.visible = _rows.is_empty()
	_list_scroll.visible = not _rows.is_empty()
	if _rows.is_empty():
		_refresh_tabs()
		_refresh_info()
		return
	if not _rows.has(_selected):
		_selected = _rows[0]
	for real_idx in _rows:
		var id := str(_items[real_idx])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_list_box.add_child(row)
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(380, 46)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_override("font", FoundFootageUI.font_osd())
		b.add_theme_font_size_override("font_size", 24)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(_on_row_pressed.bind(int(real_idx)))
		row.add_child(b)
		var badge := FoundFootageUI.osd_label("NOVO", 18, FoundFootageUI.REC_RED)
		badge.custom_minimum_size.x = 74
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(badge)
		_row_buttons.append(b)
		_row_badges.append(badge)
		b.set_meta("idx", int(real_idx))
		b.set_meta("name", _display_name(id))
	_style_slots()
	_refresh_tabs()
	_refresh_info()


func _refresh_tabs() -> void:
	for pair in [[_tab_itens, TAB_ITENS], [_tab_escritos, TAB_ESCRITOS]]:
		var l: Label = pair[0]
		var t: int = pair[1]
		if t == _tab:
			l.add_theme_stylebox_override("normal", FoundFootageUI.invert_stylebox(10, 1))
			l.add_theme_color_override("font_color", FoundFootageUI.TAPE_BLACK)
			l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		else:
			l.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
			l.add_theme_color_override("font_color", FoundFootageUI.LCD_OSD)
			l.add_theme_color_override("font_shadow_color", FoundFootageUI.OSD_SHADOW)


func _style_slots() -> void:
	for i in range(_row_buttons.size()):
		var b: Button = _row_buttons[i]
		if not is_instance_valid(b):
			continue
		var real_idx := int(b.get_meta("idx", -1))
		var sel := real_idx == _selected
		var nm := str(b.get_meta("name", ""))
		b.text = ("> %02d  %s" % [real_idx + 1, nm]) if sel else ("  %02d  %s" % [real_idx + 1, nm])
		if sel:
			b.add_theme_stylebox_override("normal", FoundFootageUI.invert_stylebox(8, 1))
			b.add_theme_color_override("font_color", FoundFootageUI.TAPE_BLACK)
			b.add_theme_color_override("font_hover_color", FoundFootageUI.TAPE_BLACK)
			b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		else:
			b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
			b.add_theme_color_override("font_color", FoundFootageUI.OSD_WHITE)
			b.add_theme_color_override("font_hover_color", FoundFootageUI.OSD_WHITE)
			b.add_theme_color_override("font_shadow_color", FoundFootageUI.OSD_SHADOW)
		if i < _row_badges.size():
			var badge: Label = _row_badges[i]
			var id := str(_items[real_idx])
			badge.visible = _new_ids.has(id)


func _refresh_info() -> void:
	var docs_have := 0
	for id: String in _items:
		if id.begins_with("doc_"):
			docs_have += 1
	_provas.text = "PROVAS %02d/%02d" % [docs_have, AsFitasDocs.DOCS.size()]
	_counter.text = "%d %s" % [_items.size(), "REGISTRO" if _items.size() == 1 else "REGISTROS"]
	if _items.is_empty() or _rows.is_empty() or _selected < 0 or _selected >= _items.size():
		_name_label.text = "—"
		_desc_label.text = "Nada aqui. O que você achar fica registrado neste acervo: papéis recolhidos, chaves e fitas."
		_action_label.text = ""
		_monitor_tex.texture = null
		_monitor_tex.visible = false
		_noise.visible = true
		_monitor_empty.visible = true
		_monitor_empty.text = "NENHUM REGISTRO NESTA ABA"
		return
	var id2 := str(_items[_selected])
	_name_label.text = _display_name(id2)
	call_deferred("_layout_tag")
	_desc_label.text = _display_desc(id2)
	_action_label.text = "> [E] " + _hint_for(id2)
	# Monitor: papel → design; item sem arte → SEM REGISTRO com ruído.
	var tex_path := ""
	if id2.begins_with("doc_"):
		var doc: Dictionary = AsFitasDocs.get_doc(id2.trim_prefix("doc_"))
		tex_path = AsFitasDocs.design_for_title(str(doc.get("title", "")))
	if tex_path != "" and ResourceLoader.exists(tex_path):
		_monitor_tex.texture = load(tex_path)
		_monitor_tex.visible = true
		_noise.visible = false
		_monitor_empty.visible = false
	else:
		_monitor_tex.texture = null
		_monitor_tex.visible = false
		_noise.visible = true
		_monitor_empty.visible = true
		_monitor_empty.text = "SEM REGISTRO"


func _on_row_pressed(real_idx: int) -> void:
	if real_idx < 0 or real_idx >= _items.size():
		return
	if _selected == real_idx:
		_use_selected()
		return
	_selected = real_idx
	_style_slots()
	_refresh_info()


func _move_selection(dy: int) -> void:
	if _rows.is_empty():
		return
	var pos := _rows.find(_selected)
	if pos < 0:
		pos = 0
	var npos := clampi(pos + dy, 0, _rows.size() - 1)
	if npos == pos:
		return
	_selected = _rows[npos]
	_style_slots()
	_refresh_info()
	Audio.play_sfx("paper", -24.0)
	# rola a lista para manter o selecionado visível
	for i in range(_row_buttons.size()):
		var b: Button = _row_buttons[i]
		if is_instance_valid(b) and int(b.get_meta("idx", -1)) == _selected:
			call_deferred("_ensure_row_visible", b)
			break


func _ensure_row_visible(b: Button) -> void:
	if is_instance_valid(b) and _list_scroll != null:
		_list_scroll.ensure_control_visible(b)


func _use_selected() -> void:
	if _items.is_empty() or _selected < 0 or _selected >= _items.size():
		return
	var id := str(_items[_selected])
	_new_ids.erase(id)
	_style_slots()
	Audio.play_sfx("switch", -14.0)
	item_used.emit(id)


func _switch_tab(t: int) -> void:
	if _tab == t:
		return
	_tab = t
	_selected = 0
	_rebuild()
	Audio.play_sfx("paper", -24.0)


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
				_move_selection(-1)
				get_viewport().set_input_as_handled()
			KEY_DOWN, KEY_S:
				_move_selection(1)
				get_viewport().set_input_as_handled()
			KEY_F1:
				_switch_tab(TAB_ITENS)
				get_viewport().set_input_as_handled()
			KEY_F2:
				_switch_tab(TAB_ESCRITOS)
				get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _pause_lbl != null:
		_pause_lbl.modulate.a = 1.0 if fmod(_t * 0.7, 1.0) < 0.58 else 0.12
	if _noise != null and _noise.visible:
		_noise.queue_redraw()


## Ruído do monitor quando não há arte ("SEM REGISTRO").
class _Noise extends Control:
	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w <= 0.0 or h <= 0.0:
			return
		var rng := RandomNumberGenerator.new()
		rng.seed = 7700 + int(Time.get_ticks_msec() / 90)
		for i in 46:
			var x := rng.randf() * w
			var y := rng.randf() * h
			var lw := 10.0 + rng.randf() * 90.0
			var a := 0.03 + rng.randf() * 0.08
			draw_rect(Rect2(x, y, lw, 1.0 + rng.randf() * 2.0), Color(0.85, 0.88, 0.84, a))
		for i in 3:
			var y2 := rng.randf() * h
			draw_rect(Rect2(0.0, y2, w, 2.0), Color(1, 1, 1, 0.10))
