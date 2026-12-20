class_name AsFitasChoice
extends CanvasLayer
## Tela 08/09 — escolhas diegéticas e SINAL PERDIDO na GUI v6 "fita de venda".
## Véu preto (1,0 na morte; 0,82 nas escolhas) + vinheta; título centralizado em
## **Cinzel 72** (minúsculas, tinta); faixa de estática de 3 px a ~43,5 % da altura;
## corpo em Cormorant itálico 28 a 62 % (só nas escolhas); as opções agora são BOTÕES
## DE VERDADE (UiButton "choice": painel/borda/acento/hover animado) dentro de uma
## moldura (UiPanel) — sem caixa em [1]/[2] e SEM o traço "—". Na morte, rodapé em
## mono 15 a 13 %: `a fita continuou gravando depois disso.`.
## API/QA preservados: sinal `chosen(index)`, `open(title, body, options, black,
## guard_ms)`, `_pick`, `is_active`, `_buttons`, `_rows`, `_title`, `_meta` (oculto),
## `_body`, `_eot` (oculto), `_dim`, `_content`, `_danger`, `_guard_until`,
## `TITLE_SIZE = 72`, `OPTION_COUNT = 2`.

signal chosen(index: int)

const TITLE_SIZE := 72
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
var _footer_note: Label
var _hints: HBoxContainer
var _band: Control
var _choice_panel: UiPanel
var _buttons: Array[Button] = []
var _rows: Array[HBoxContainer] = []
var _guard_until := 0
var _age := 0.0
var _hud: CanvasLayer
var _hud_was_visible := false


func _ready() -> void:
	layer = 130
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_apply_margins)
	if not Game.settings_changed.is_connected(_apply_margins):
		Game.settings_changed.connect(_apply_margins)


func _ign(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.focus_mode = Control.FOCUS_ALL
	add_child(_root)

	_dim = ColorRect.new()
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.color = Color(0.012, 0.011, 0.010, 0.82)
	_ign(_dim)
	_root.add_child(_dim)
	var vig := HorrorUI.vignette(Vector2(0.60, 0.50))
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(vig)

	# faixa de estática (3 px, traços de 3 px a cada 7 px, branco 35 % × 0,5)
	_band = _StaticBand.new()
	_band.anchor_left = 0.0
	_band.anchor_right = 1.0
	_band.anchor_top = 0.435
	_band.anchor_bottom = 0.435
	_band.offset_top = 0.0
	_band.offset_bottom = 3.0
	_ign(_band)
	_root.add_child(_band)

	_content = MarginContainer.new()
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ign(_content)
	_root.add_child(_content)
	_apply_margins()

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(col)

	var sp_top := Control.new()
	sp_top.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp_top.size_flags_stretch_ratio = 0.30
	_ign(sp_top)
	col.add_child(sp_top)

	# título centralizado (Cinzel 72; o metadado v3 fica oculto, só para QA/API)
	_title = HorrorUI.title("", TITLE_SIZE)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_title)
	_meta = HorrorUI.mono("", 15, HorrorUI.DIM)
	_meta.visible = false
	col.add_child(_meta)

	var gap_b := Control.new()
	gap_b.custom_minimum_size.y = 18
	_ign(gap_b)
	col.add_child(gap_b)

	# corpo (itálico Cormorant 28 a 62 %), só nas escolhas comuns
	_body = HorrorUI.italic("", 28, Color(HorrorUI.INK, 0.62))
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(_body)

	var gap_o := Control.new()
	gap_o.custom_minimum_size.y = 26
	_ign(gap_o)
	col.add_child(gap_o)
	var sp_mid := Control.new()
	sp_mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp_mid.size_flags_stretch_ratio = 0.10
	_ign(sp_mid)
	col.add_child(sp_mid)

	# opções: botões centralizados dentro de uma moldura (sem "—", sem [1]/[2])
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ign(center)
	col.add_child(center)
	_choice_panel = UiKit.panel({"bg": Color(0.040, 0.038, 0.034, 0.46), "border": Color(UiKit.INK, 0.22),
		"pad_x": 14, "pad_y": 12, "bracket_len": 14})
	center.add_child(_choice_panel)
	var block := VBoxContainer.new()
	block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	block.add_theme_constant_override("separation", 8)
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_choice_panel.add_child(block)
	for i in OPTION_COUNT:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 0)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		block.add_child(row)
		var b := UiKit.button("", "choice", 32)
		b.custom_minimum_size = Vector2(640, 56)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.focus_mode = Control.FOCUS_ALL
		b.pressed.connect(_pick.bind(i))
		b.visible = false
		row.add_child(b)
		_buttons.append(b)
		_rows.append(row)

	var sp_bot := Control.new()
	sp_bot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp_bot.size_flags_stretch_ratio = 0.26
	_ign(sp_bot)
	col.add_child(sp_bot)

	# rodapé: dicas (escolhas) e a frase da morte
	_hints = HorrorUI.key_hints(["↑↓", "escolher", "Enter", "confirmar"])
	_hints.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_hints)
	_footer_note = HorrorUI.mono("a fita continuou gravando depois disso.", 15, HorrorUI.FAINT)
	_footer_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_footer_note.visible = false
	col.add_child(_footer_note)
	_eot = HorrorUI.rec("END OF TAPE")
	_eot.visible = false
	col.add_child(_eot)


func _apply_margins() -> void:
	if _content == null:
		return
	var s := clampf(float(Game.get_setting("osd_scale", 1.0)), 0.75, 2.0)
	_content.add_theme_constant_override("margin_left", int(240.0 * s))
	_content.add_theme_constant_override("margin_right", int(240.0 * s))
	_content.add_theme_constant_override("margin_top", int(84.0 * s))
	_content.add_theme_constant_override("margin_bottom", int(80.0 * s))


func _wire_focus(count: int) -> void:
	for i in _buttons.size():
		var b: Button = _buttons[i]
		if i >= count:
			continue
		b.focus_mode = Control.FOCUS_ALL
		if count > 1:
			var prev: Button = _buttons[(i - 1 + count) % count]
			var nxt: Button = _buttons[(i + 1) % count]
			if b.is_inside_tree() and prev.is_inside_tree() and nxt.is_inside_tree():
				b.focus_neighbor_top = b.get_path_to(prev)
				b.focus_neighbor_bottom = b.get_path_to(nxt)
				b.focus_neighbor_left = b.get_path_to(prev)
				b.focus_neighbor_right = b.get_path_to(nxt)


func _grab_first_visible() -> void:
	if not visible:
		return
	for b in _buttons:
		if b.visible and b.is_inside_tree():
			b.grab_focus()
			return
	_root.grab_focus()


func open(title_text: String, body_text: String, options: Array[String], black := false, guard_ms := 0) -> void:
	_danger = black
	if _hud == null and get_parent() != null:
		var h: Variant = get_parent().get("hud")
		if h is CanvasLayer:
			_hud = h as CanvasLayer
	if _hud != null:
		_hud_was_visible = _hud.visible
		_hud.visible = false
	_title.text = title_text.to_lower()
	_title.add_theme_color_override("font_color", HorrorUI.INK)
	_meta.text = "fita 01  ·  17/12/5912" + ("  ·  pausa" if black else "")
	_body.text = body_text
	_body.visible = not black
	_footer_note.visible = black
	_hints.visible = not black
	_eot.visible = false
	_dim.color = Color(0.012, 0.011, 0.010, 1.0) if black else Color(0.012, 0.011, 0.010, 0.82)
	_age = 0.0
	_guard_until = Time.get_ticks_msec() + guard_ms
	var visible_count := 0
	for i in _buttons.size():
		var b: Button = _buttons[i]
		var row: HBoxContainer = _rows[i]
		var on: bool = i < options.size()
		row.visible = on
		b.visible = on
		if on:
			b.set_meta("label", options[i].to_lower())
			b.text = UiKit.sentence(options[i])
			visible_count += 1
	_wire_focus(visible_count)
	visible = true
	_active = true
	UiKit.enter(_content, _choice_panel)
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


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_1 or k == KEY_KP_1:
			_pick(0)
			get_viewport().set_input_as_handled()
		elif k == KEY_2 or k == KEY_KP_2:
			_pick(1)
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	_age += delta


class _StaticBand extends Control:
	func _draw() -> void:
		var x := 0.0
		while x < size.x:
			draw_rect(Rect2(x, 0.0, 3.0, 3.0), Color(1, 1, 1, 0.175))
			x += 7.0
