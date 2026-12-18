class_name AsFitasChoice
extends CanvasLayer
## Escolha diegética v3 (doc DIRECAO-ARTE-UI-FOUND-FOOTAGE §4.8) — usada na
## Crisálida e na tela de morte ("SINAL PERDIDO"). Escolha normal: véu 0,82,
## título grande em VCR OSD Mono, corpo em Plex Mono 30, opções VCR com o foco
## em bloco invertido (`[1]`/`[2]` fora do botão — o texto do botão é a própria
## opção). Morte (`black`): preto cheio, título vermelho, `END OF TAPE` no rodapé
## e título piscando 1 Hz. `guard_ms` ignora cliques/Enter logo na abertura.
## API/QA: `open(title, body, options, black=false, guard_ms=0)`, `chosen(index)`,
## `is_active()`, `_buttons`, `_dim` (color.a), `_guard_until`, `_pick(i)`.

signal chosen(index: int)

const TITLE_SIZE := 64
const OPTION_COUNT := 2

var _active := false
var _danger := false
var _root: Control
var _dim: ColorRect
var _content: MarginContainer
var _title: Label
var _meta: Label
var _body: Label
var _eot: Label
var _buttons: Array[Button] = []
var _rows: Array[HBoxContainer] = []
var _guard_until := 0
var _age := 0.0
var _hud: CanvasLayer
var _hud_was_visible := false


func _ready() -> void:
	layer = 145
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

	# _dim é a base (o QA lê color.a): preto cheio na morte, cena ainda visível
	# nas escolhas normais.
	_dim = ColorRect.new()
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.color = Color(FoundFootageUI.TAPE_BLACK, 0.82)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_dim)

	_content = MarginContainer.new()
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_content)
	_apply_margins()

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(col)

	# ---- topo: título grande (esq.) … fita/data (dir.)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 24)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	_title = FoundFootageUI.osd_label("", TITLE_SIZE, FoundFootageUI.OSD_WHITE)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	_meta = FoundFootageUI.osd_label("FITA 01  ·  17/12/5912", 20, FoundFootageUI.LCD_OSD)
	_meta.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(_meta)

	var gap1 := Control.new()
	gap1.custom_minimum_size.y = 26
	gap1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap1)

	# ---- corpo (Plex Mono 30), sem painel: direto sobre o véu
	_body = Label.new()
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.add_theme_font_override("font", FoundFootageUI.font_mono())
	_body.add_theme_font_size_override("font_size", 30)
	_body.add_theme_color_override("font_color", FoundFootageUI.OSD_WHITE)
	_body.add_theme_color_override("font_shadow_color", FoundFootageUI.OSD_SHADOW)
	_body.add_theme_constant_override("shadow_offset_x", 1)
	_body.add_theme_constant_override("shadow_offset_y", 1)
	_body.add_theme_constant_override("line_spacing", 6)
	col.add_child(_body)

	var gap2 := Control.new()
	gap2.custom_minimum_size.y = 30
	gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap2)

	# ---- opções: [1]/[2] + botão VCR (texto do botão = a própria opção)
	var block := VBoxContainer.new()
	block.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	block.add_theme_constant_override("separation", 8)
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(block)
	for i in OPTION_COUNT:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 18)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		block.add_child(row)
		var key := FoundFootageUI.osd_label("[%d]" % (i + 1), 32, FoundFootageUI.LCD_OSD)
		key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(key)
		var b := Button.new()
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 32)
		FoundFootageUI.apply_vcr_row(b)
		b.visible = false
		b.pressed.connect(_pick.bind(i))
		row.add_child(b)
		_buttons.append(b)
		_rows.append(row)

	var gap3 := Control.new()
	gap3.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap3)

	# ---- rodapé: END OF TAPE (só na morte) e dicas
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 18)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	_eot = FoundFootageUI.osd_label("END OF TAPE", 26, FoundFootageUI.REC_RED)
	_eot.visible = false
	foot.add_child(_eot)
	var fsp := Control.new()
	fsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fsp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(fsp)
	var hint := FoundFootageUI.osd_label("↑↓ SELECIONAR   ENTER CONFIRMAR", 20, FoundFootageUI.LCD_OSD)
	hint.size_flags_vertical = Control.SIZE_SHRINK_END
	foot.add_child(hint)


func _apply_margins() -> void:
	if _content == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	_content.add_theme_constant_override("margin_left", int(110.0 * s))
	_content.add_theme_constant_override("margin_right", int(110.0 * s))
	_content.add_theme_constant_override("margin_top", int(64.0 * s))
	_content.add_theme_constant_override("margin_bottom", int(48.0 * s))


func _wire_focus(count: int) -> void:
	var vis: Array[Button] = []
	for i in mini(count, _buttons.size()):
		if _buttons[i].visible:
			vis.append(_buttons[i])
	var n := vis.size()
	for i in n:
		var b: Button = vis[i]
		var up: Button = vis[(i - 1 + n) % n]
		var down: Button = vis[(i + 1) % n]
		b.focus_neighbor_top = b.get_path_to(up)
		b.focus_neighbor_bottom = b.get_path_to(down)
		b.focus_neighbor_left = b.focus_neighbor_bottom
		b.focus_neighbor_right = b.focus_neighbor_bottom
		b.focus_next = b.focus_neighbor_bottom
		b.focus_previous = b.focus_neighbor_top


func _grab_first_visible() -> void:
	for b in _buttons:
		if b.visible:
			b.grab_focus()
			return


func open(title_text: String, body_text: String, options: Array[String], black := false, guard_ms := 0) -> void:
	_danger = black
	# Escolha é sem HUD: esconde o camcorder enquanto a decisão está aberta e
	# devolve o estado anterior ao escolher (fluxos que já esconderam o HUD
	# continuam com ele escondido até o Main reexibir — ex.: rebobinar).
	if _hud == null and get_parent() != null:
		var h: Variant = get_parent().get("hud")
		if h is CanvasLayer:
			_hud = h as CanvasLayer
	if _hud != null:
		_hud_was_visible = _hud.visible
		_hud.visible = false
	_title.text = title_text
	_title.add_theme_color_override("font_color", FoundFootageUI.REC_RED if black else FoundFootageUI.OSD_WHITE)
	_meta.text = "FITA 01  ·  17/12/5912" + ("  ·  ❚❚ PAUSA" if black else "")
	_meta.add_theme_color_override("font_color", FoundFootageUI.REC_RED if black else FoundFootageUI.LCD_OSD)
	_body.text = body_text
	_eot.visible = black
	_dim.color = Color(FoundFootageUI.TAPE_BLACK, 1.0) if black else Color(FoundFootageUI.TAPE_BLACK, 0.82)
	_age = 0.0
	_content.modulate.a = 0.0
	_guard_until = Time.get_ticks_msec() + guard_ms
	var visible_count := 0
	for i in _buttons.size():
		var b: Button = _buttons[i]
		var row: HBoxContainer = _rows[i]
		var on: bool = i < options.size()
		row.visible = on
		b.visible = on
		if on:
			b.text = options[i]
			visible_count += 1
	_wire_focus(visible_count)
	visible = true
	_active = true
	_grab_first_visible()
	call_deferred("_grab_first_visible")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _pick(index: int) -> void:
	if not _active or not visible:
		return
	if Time.get_ticks_msec() < _guard_until:
		return
	if index < 0 or index >= _buttons.size() or not _buttons[index].visible:
		return
	_active = false
	visible = false
	if _hud != null:
		_hud.visible = _hud_was_visible
	chosen.emit(index)


func is_active() -> bool:
	return _active


func _process(delta: float) -> void:
	if not visible:
		return
	_age += delta
	_content.modulate.a = minf(1.0, _content.modulate.a + delta / 0.22)
	if _danger and _title != null:
		_title.modulate.a = 1.0 if FoundFootageUI.blink() else 0.40
	elif _title != null:
		_title.modulate.a = 1.0
