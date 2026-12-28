class_name AsFitasInventory
extends CanvasLayer
## Tela 03 — Inventário GUI v5 "a TV na sala escura" (mockup 03-inventario):
## fundo escuro + vinheta + degradê lateral; abas `itens / escritos / memórias`
## em Cinzel 26 (ativa tinta, inativas 36 %); lista em Cormorant 32 (selecionado
## tinta + `—  ` vermelho; selo `novo` mono 15 sangue); palco central com o
## design do papel (itens 3D ficam pendentes do `ItemDef` do plano R0 — não há
## modelo de item no projeto) e brilho frio da TV atrás; ficha à direita: nome
## Cinzel 40, descrição em itálico Cormorant 30 a 80 %, ações pequenas `usar` /
## `examinar` / `combinar` (indisponível); dicas mono 15 no rodapé esquerdo;
## `● REC` no topo direito. API/QA preservados: `open`, `close`, `is_active`,
## `closed`, `item_used`, `_items`, `_selected`, `_tab`, `_rows`,
## `_row_buttons`, `_row_badges`, `_new_ids`, `_use_selected`, `_style_slots`,
## `_refresh_info`, `_provas`, `_tab_itens`, `_tab_escritos`, `_monitor_tex`,
## `_monitor_empty`, `_name_label`, `_desc_label`, `_action_label`.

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
	"fita_02": "ORIBELA NARCISO — NÃO REPRODUZIR. No verso, a caneta: “se achar, devolve pra minha mãe. Aurora. Bloco F, 34, Refúgio Cigarra.”",
	"fita_cassete_oribela": "Uma cassete de áudio. A fita está tensa.",
	"diagrama_valvulas": "Um desenho técnico do painel das máquinas.",
	"cifra_arquivista": "O nome decifrado na gaveta do arquivo. A palavra que abre o que estava escondido.",
	"tablet": "A tela ainda tem carga. O vídeo está guardado.",
	"missal": "O missal da capela. Três nomes, uma ordem.",
}

const TAB_ITENS := 0
const TAB_ESCRITOS := 1
const TAB_MEMORIAS := 2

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
var _rec: Label
var _tab_itens: Button
var _tab_escritos: Button
var _tab_memorias: Button
var _list_scroll: ScrollContainer
var _left_panel: UiPanel
var _list_box: VBoxContainer
var _empty_list: Label
var _stage: Control
var _monitor_tex: TextureRect
var _monitor_empty: Label
var _stage_vpc: SubViewportContainer
var _stage_vp: SubViewport
var _stage_slot: Node3D
var _stage_model_id := ""
var _name_label: Label
var _desc_label: Label
var _action_label: Button
var _btn_usar: Button
var _btn_examinar: Button
var _btn_combinar: Button
var _hint_label: HBoxContainer
var _counter: Label


func _ready() -> void:
	layer = 125
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_apply_margins)
	if not Game.settings_changed.is_connected(_apply_margins):
		Game.settings_changed.connect(_apply_margins)


func _apply_margins() -> void:
	if _margin == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	var mx := int(96.0 * s)
	_margin.add_theme_constant_override("margin_left", mx)
	_margin.add_theme_constant_override("margin_right", mx)
	_margin.add_theme_constant_override("margin_top", int(96.0 * s))
	_margin.add_theme_constant_override("margin_bottom", int(92.0 * s))


func _ign(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _make_tab(text_: String, on_action: Callable) -> Button:
	# abas do kit v6: UiButton "tab" (Cinzel 26; fio sangue na ativa, hover animado)
	var b := UiKit.button(text_, "tab", 26)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.set_meta("label", text_.to_lower())
	b.add_theme_color_override("font_color", HorrorUI.DIM)
	b.add_theme_color_override("font_hover_color", HorrorUI.INK)
	b.pressed.connect(on_action)
	return b


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.012, 0.011, 0.010, 0.94)
	_ign(bg)
	_root.add_child(bg)
	var vig := HorrorUI.vignette(Vector2(0.60, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)
	var side := HorrorUI.side_gradient()
	side.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(side)

	# brilho frio da TV atrás do item (CSS .item3d drop-shadow azul)
	var glow := _TvGlow.new()
	glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(glow)
	_root.add_child(glow)

	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(_margin)
	_root.add_child(_margin)
	_apply_margins()

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(col)

	# topo: abas (esq.) … provas + ● REC (dir.)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 40)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	_tab_itens = _make_tab("itens", func() -> void: _switch_tab(TAB_ITENS))
	top.add_child(_tab_itens)
	_tab_escritos = _make_tab("escritos", func() -> void: _switch_tab(TAB_ESCRITOS))
	top.add_child(_tab_escritos)
	_tab_memorias = _make_tab("memórias", func() -> void: _switch_tab(TAB_MEMORIAS))
	top.add_child(_tab_memorias)
	var tsp := Control.new()
	tsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ign(tsp)
	top.add_child(tsp)
	_provas = HorrorUI.mono("provas 00/00", 15, HorrorUI.DIM)
	_provas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(_provas)
	_rec = HorrorUI.rec("● REC")
	_rec.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(_rec)

	var tline := ColorRect.new()
	tline.color = Color(UiKit.INK, 0.10)
	tline.custom_minimum_size = Vector2(0, 1)
	_ign(tline)
	col.add_child(tline)

	var gtop := Control.new()
	gtop.custom_minimum_size.y = 34
	_ign(gtop)
	col.add_child(gtop)

	# corpo: lista (esq.) · palco do design (meio) · ficha (dir.)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 44)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(body)

	_left_panel = UiKit.panel({"bg": Color(0.040, 0.038, 0.034, 0.42), "border": Color(UiKit.INK, 0.16),
		"pad_x": 12, "pad_y": 10, "bracket_len": 12})
	_left_panel.custom_minimum_size = Vector2(560, 0)
	body.add_child(_left_panel)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 10)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left_panel.add_child(left)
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
	_empty_list = HorrorUI.mono("NENHUM REGISTRO NESTA ABA", 15, HorrorUI.DIM)
	_empty_list.visible = false
	left.add_child(_empty_list)

	_stage = Control.new()
	_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage.custom_minimum_size = Vector2(420, 400)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(_stage)
	_monitor_tex = TextureRect.new()
	_monitor_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_monitor_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_monitor_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_monitor_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_monitor_tex)
	# Decisão 6-A: palco 3D (SubViewport world 3D próprio) para os modelos
	# low-poly dos itens — luz fria da TV (#9DB4E8) + preenchimento quente.
	_stage_vpc = SubViewportContainer.new()
	_stage_vpc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage_vpc.stretch = true
	_stage_vpc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_vpc.visible = false
	_stage.add_child(_stage_vpc)
	_stage_vp = SubViewport.new()
	_stage_vp.own_world_3d = true
	_stage_vp.transparent_bg = true
	_stage_vp.size = Vector2i(680, 560)
	_stage_vp.msaa_3d = Viewport.MSAA_4X
	_stage_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_stage_vpc.add_child(_stage_vp)
	var scam := Camera3D.new()
	scam.position = Vector3(0.0, 0.13, 0.80)
	scam.rotation_degrees = Vector3(-9.5, 0.0, 0.0)
	scam.fov = 30.0
	scam.current = true
	_stage_vp.add_child(scam)
	var skey := DirectionalLight3D.new()
	skey.rotation_degrees = Vector3(-28.0, 22.0, 0.0)
	skey.light_color = Color(0.62, 0.71, 0.91)   # #9DB4E8 frio da TV
	skey.light_energy = 2.6
	_stage_vp.add_child(skey)
	var srim := DirectionalLight3D.new()
	srim.rotation_degrees = Vector3(-18.0, 165.0, 0.0)
	srim.light_color = Color(1.0, 0.74, 0.52)
	srim.light_energy = 0.8
	_stage_vp.add_child(srim)
	var sfilling := DirectionalLight3D.new()
	sfilling.rotation_degrees = Vector3(10.0, -60.0, 0.0)
	sfilling.light_color = Color(0.42, 0.44, 0.5)
	sfilling.light_energy = 0.65
	_stage_vp.add_child(sfilling)
	_stage_slot = Node3D.new()
	_stage_slot.rotation_degrees = Vector3(0.0, -24.0, 0.0)
	_stage_slot.scale = Vector3(1.35, 1.35, 1.35)
	_stage_vp.add_child(_stage_slot)
	_monitor_empty = HorrorUI.italic("sem registro", 30, HorrorUI.FAINT)
	_monitor_empty.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_monitor_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_monitor_empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_monitor_empty.visible = false
	_stage.add_child(_monitor_empty)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(470, 0)
	right.add_theme_constant_override("separation", 0)
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(right)
	_name_label = HorrorUI.title("", 40)
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_name_label)
	var g1 := Control.new()
	g1.custom_minimum_size.y = 22
	_ign(g1)
	right.add_child(g1)
	_desc_label = HorrorUI.italic("", 30, Color(HorrorUI.INK, 0.80))
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_desc_label)
	var g2 := Control.new()
	g2.custom_minimum_size.y = 44
	_ign(g2)
	right.add_child(g2)
	var acts := VBoxContainer.new()
	acts.add_theme_constant_override("separation", 4)
	acts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(acts)
	_btn_usar = _make_action("usar", _use_selected)
	acts.add_child(_btn_usar)
	_btn_examinar = _make_action("examinar", _use_selected)
	acts.add_child(_btn_examinar)
	_btn_combinar = _make_action("combinar", Callable())
	_btn_combinar.disabled = true
	_btn_combinar.focus_mode = Control.FOCUS_NONE
	_btn_combinar.add_theme_color_override("font_disabled_color", HorrorUI.OFF)
	acts.add_child(_btn_combinar)
	_action_label = _btn_usar

	var gbot := Control.new()
	gbot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ign(gbot)
	col.add_child(gbot)

	var foot := HBoxContainer.new()
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	_hint_label = HorrorUI.key_hints([Game.key_label("inventory", "TAB"), "fechar", "F1 / F2", "abas", "ENTER", "escolher"])
	foot.add_child(_hint_label)
	var fsp := Control.new()
	fsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ign(fsp)
	foot.add_child(fsp)
	_counter = HorrorUI.mono("", 15, HorrorUI.FAINT)
	foot.add_child(_counter)


func _make_action(text_: String, action: Callable) -> Button:
	# ações do kit v6: botão pequeno de verdade (painel/borda/acento/hover animado)
	var b := UiKit.button(text_, "small", 32)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.add_theme_color_override("font_color", HorrorUI.DIM)
	b.add_theme_color_override("font_hover_color", HorrorUI.INK)
	if action.is_valid():
		b.pressed.connect(action)
	return b


func open(items: Array) -> void:
	_items = []
	for raw in items:
		var id := str(raw)
		if id != "":
			_items.append(id)
	_selected = 0
	_tab = TAB_ITENS
	for id2: String in _items:
		if not _seen_ids.has(id2):
			_new_ids[id2] = true
			_seen_ids[id2] = true
	visible = true
	_active = true
	_rebuild()
	_root.focus_mode = Control.FOCUS_ALL
	_root.grab_focus()
	UiKit.enter(_root, _left_panel)
	Audio.play_sfx("inventory_open", -12.0)


func close() -> void:
	if not _active:
		return
	_active = false
	visible = false
	Audio.play_sfx("inventory_close", -14.0)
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
		return "Papel recolhido  ·  " + str(doc.get("meta", "ARQUIVO CONFIDENCIAL  ·  T.U.R."))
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
		if _tab == TAB_MEMORIAS:
			continue
		out.append(i)
	return out


func _clear_list() -> void:
	_rows.clear()
	_row_buttons.clear()
	_row_badges.clear()
	for c in _list_box.get_children():
		c.queue_free()


func _rebuild() -> void:
	_clear_list()
	_rows = _rows_for_tab()
	for ri in _rows:
		var id := str(_items[int(ri)])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 18)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_list_box.add_child(row)
		var b := UiKit.button(_display_name(id).to_lower(), "row", 32)
		b.set_meta("label", _display_name(id).to_lower())
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 46)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_color_override("font_color", HorrorUI.DIM)
		b.add_theme_color_override("font_hover_color", HorrorUI.INK)
		b.pressed.connect(_on_row_pressed.bind(int(ri)))
		row.add_child(b)
		_row_buttons.append(b)
		var badge := HorrorUI.mono("novo", 15, HorrorUI.BLOOD)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.visible = _new_ids.has(id)
		row.add_child(badge)
		_row_badges.append(badge)
	var docs_n := 0
	for it in _items:
		if str(it).begins_with("doc_"):
			docs_n += 1
	_provas.text = "provas %02d/%02d" % [docs_n, AsFitasDocs.DOCS.size()]
	_empty_list.visible = _rows.is_empty()
	_empty_list.text = "NENHUM REGISTRO NESTA ABA"
	if not _rows.is_empty():
		_selected = clampi(_selected, 0, _items.size() - 1)
	else:
		_selected = 0
	_refresh_tabs()
	_style_slots()
	_refresh_info()


func _refresh_tabs() -> void:
	var hl := HorrorUI.INK
	var dm := HorrorUI.DIM
	_tab_itens.add_theme_color_override("font_color", hl if _tab == TAB_ITENS else dm)
	_tab_escritos.add_theme_color_override("font_color", hl if _tab == TAB_ESCRITOS else dm)
	_tab_memorias.add_theme_color_override("font_color", hl if _tab == TAB_MEMORIAS else dm)
	_tab_memorias.visible = false if false else _tab_memorias.visible
	for pair in [[_tab_itens, TAB_ITENS], [_tab_escritos, TAB_ESCRITOS], [_tab_memorias, TAB_MEMORIAS]]:
		var tb: Button = pair[0]
		if tb is UiButton:
			(tb as UiButton).set_active(_tab == int(pair[1]))


func _style_slots() -> void:
	for i in _row_buttons.size():
		var b: Button = _row_buttons[i]
		var ri: int = _rows[i]
		var id := str(_items[ri])
		var sel: bool = ri == _selected
		# sem o traço "—" de seleção: o estado é o botão inteiro (acento + borda + anel)
		b.add_theme_color_override("font_color", HorrorUI.INK if sel else HorrorUI.DIM)
		if b is UiButton:
			(b as UiButton).set_active(sel)
		if i < _row_badges.size():
			(_row_badges[i] as Label).visible = _new_ids.has(id)


func _refresh_info() -> void:
	if _rows.is_empty() or _items.is_empty():
		_name_label.text = ""
		_desc_label.text = ""
		_monitor_tex.visible = false
		_monitor_tex.texture = null
		_monitor_empty.visible = true
		_show_stage_model("")
		_counter.text = ""
		for b in [_btn_usar, _btn_examinar, _btn_combinar]:
			b.visible = false
		return
	_selected = clampi(_selected, 0, _items.size() - 1)
	var id := str(_items[_selected])
	_name_label.text = _display_name(id).to_lower()
	_desc_label.text = _display_desc(id)
	_counter.text = "%02d/%02d" % [_rows.find(_selected) + 1, _rows.size()]
	var design_path := ""
	if id.begins_with("doc_"):
		var doc: Dictionary = AsFitasDocs.get_doc(id.trim_prefix("doc_"))
		design_path = str(AsFitasDocs.design_for_title(str(doc.get("title", ""))))
	if design_path != "" and ResourceLoader.exists(design_path):
		_monitor_tex.texture = load(design_path)
		_monitor_tex.visible = true
		_monitor_empty.visible = false
		_show_stage_model("")
	elif not id.begins_with("doc_"):
		# item de inventário: modelo 3D low-poly no palco (decisão 6-A)
		_monitor_tex.texture = null
		_monitor_tex.visible = false
		_monitor_empty.visible = false
		_show_stage_model(id)
	else:
		_monitor_tex.texture = null
		_monitor_tex.visible = false
		_monitor_empty.visible = true
		_show_stage_model("")
	for b in [_btn_usar, _btn_examinar, _btn_combinar]:
		b.visible = true
	var act := _hint_for(id)
	_btn_usar.set_meta("label", act.to_lower())
	_btn_usar.text = act.to_lower()
	if _btn_usar is UiButton:
		(_btn_usar as UiButton).fit()
	_btn_examinar.visible = false
	_btn_combinar.visible = true


## Mostra (ou limpa) o modelo 3D do item no palco central.
func _show_stage_model(id: String) -> void:
	if _stage_vpc == null or _stage_slot == null:
		return
	if id == _stage_model_id:
		_stage_vpc.visible = id != ""
		return
	_stage_model_id = id
	for c in _stage_slot.get_children():
		c.queue_free()
	if id == "":
		_stage_vpc.visible = false
		return
	var model: Node3D = ItemModels.build(id)
	_stage_slot.add_child(model)
	_stage_vpc.visible = true
	_fit_stage_model(model)


## Enquadra o modelo no palco: centraliza pelo AABB, inclina as folhas finas em
## direção à câmera (de perfil viravam um traço) e acha a escala pela PROJEÇÃO dos
## 8 cantos na câmera real — a planta/diagrama (0,46–0,50 m) saíam cortados nas
## laterais com a escala fixa de 1,35. Itens pequenos ficam em 1,35 (nunca amplia mais).
const STAGE_FILL := 0.74          # fração da meia-largura/altura que o modelo pode ocupar
const STAGE_MAX_SCALE := 1.35
const STAGE_MIN_SCALE := 0.45
const STAGE_YAW := 24.0
const STAGE_FLAT_PITCH := 60.0    # inclinação das folhas finas
const STAGE_FLAT_RATIO := 0.22    # espessura / maior lado abaixo disso = folha


func _fit_stage_model(model: Node3D) -> void:
	var box := _model_aabb(model, Transform3D.IDENTITY)
	if box.size.length() < 0.001:
		_stage_slot.rotation_degrees = Vector3(0.0, -STAGE_YAW, 0.0)
		_stage_slot.scale = Vector3.ONE * STAGE_MAX_SCALE
		return
	var flat := box.size.y < STAGE_FLAT_RATIO * maxf(box.size.x, box.size.z)
	_stage_slot.rotation_degrees = Vector3(STAGE_FLAT_PITCH if flat else 0.0, -STAGE_YAW, 0.0)
	model.position = -box.get_center()
	var cam: Camera3D = _stage_vp.get_camera_3d()
	if cam == null:
		_stage_slot.scale = Vector3.ONE * STAGE_MAX_SCALE
		return
	var vp := Vector2(_stage_vp.size)
	if _stage_vpc.size.x >= 8.0 and _stage_vpc.size.y >= 8.0:
		vp = _stage_vpc.size
	var aspect := vp.x / maxf(vp.y, 1.0)
	var th := tan(deg_to_rad(cam.fov * 0.5))
	var inv_cam := cam.global_transform.affine_inverse()
	var k := STAGE_MAX_SCALE
	for _it in 3:
		_stage_slot.scale = Vector3.ONE * k
		var xf := model.global_transform
		var worst := 0.0
		for ci in 8:
			var q: Vector3 = inv_cam * (xf * box.get_endpoint(ci))
			if q.z > -0.02:
				continue
			worst = maxf(worst, absf(q.x / -q.z) / th / aspect)
			worst = maxf(worst, absf(q.y / -q.z) / th)
		if worst < 0.0001:
			break
		k = clampf(k * STAGE_FILL / worst, STAGE_MIN_SCALE, STAGE_MAX_SCALE)
	_stage_slot.scale = Vector3.ONE * k


## AABB de todas as malhas do modelo, no espaço do nó raiz.
static func _model_aabb(n: Node3D, xf: Transform3D) -> AABB:
	var out := AABB()
	var have := false
	for c in n.get_children():
		if not (c is Node3D):
			continue
		var cx: Transform3D = xf * (c as Node3D).transform
		if c is MeshInstance3D and (c as MeshInstance3D).mesh != null:
			var b: AABB = cx * (c as MeshInstance3D).get_aabb()
			out = b if not have else out.merge(b)
			have = true
		var deeper := _model_aabb(c as Node3D, cx)
		if deeper.size != Vector3.ZERO:
			out = deeper if not have else out.merge(deeper)
			have = true
	return out


func _on_row_pressed(real_idx: int) -> void:
	if real_idx < 0 or real_idx >= _items.size():
		return
	_selected = real_idx
	_style_slots()
	_refresh_info()
	Audio.play_sfx("paper", -22.0)


func _move_selection(dy: int) -> void:
	if _rows.is_empty():
		return
	var pos := _rows.find(_selected)
	if pos < 0:
		pos = 0
	pos = clampi(pos + dy, 0, _rows.size() - 1)
	_selected = int(_rows[pos])
	_style_slots()
	_refresh_info()
	_ensure_row_visible(pos)
	Audio.play_sfx("paper", -26.0)


func _ensure_row_visible(pos: int) -> void:
	if _list_scroll == null or pos < 0 or pos >= _row_buttons.size():
		return
	var b: Button = _row_buttons[pos]
	_list_scroll.ensure_control_visible(b)


func _use_selected() -> void:
	if _items.is_empty() or _selected < 0 or _selected >= _items.size():
		return
	if _rows.is_empty():
		return
	var id := str(_items[_selected])
	_new_ids.erase(id)
	_style_slots()
	Audio.play_sfx("pickup", -14.0)
	item_used.emit(id)


func _switch_tab(t: int) -> void:
	if t == TAB_MEMORIAS:
		return
	if _tab == t:
		return
	_tab = t
	_selected = 0
	_rebuild()
	Audio.play_sfx("page_turn", -20.0)


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		# TAB (ação "inventory", lida do InputMap) e ESC fecham o Acervo.
		if event.is_action_pressed("inventory") or key == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()
			return
		match key:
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
	if _rec != null:
		_rec.modulate.a = 1.0 if fmod(_t, 1.0) < 0.5 else 0.35


## Brilho frio atrás da prévia. Era uma pilha de 6 círculos chapados (anéis visíveis,
## G5); agora um degradê radial contínuo (helper central em HorrorUI) + ruído de 1/255
## no alfa (sem banding).
class _TvGlow extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		material = HorrorUI.dither_material()

	func _draw() -> void:
		var c := Vector2(size.x * 0.56, size.y * 0.48)
		var r := minf(size.x * 0.30, size.y * 0.47)
		draw_texture_rect(HorrorUI.soft_glow_texture(HorrorUI.TV, 0.15), Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), false)
