class_name UiModal
extends Control
## Modal do kit v6 (confirmações do título: novo jogo, créditos, sair). Véu preto quase
## opaco + painel com moldura e colchetes + título Cinzel + corpo em itálico + dois
## botões de verdade (primário em sangue, secundário fantasma) + dicas de teclado.
## O dono da tela trata Esc (chamando `close()`); aqui ficam foco e botões.
## API: `open(title, body, primary_text, secondary_text, on_primary, on_secondary, eyebrow)`,
## `close()`, `is_open()`, `title_label`, `body_label`, `primary_button`, `secondary_button`,
## sinais `primary_pressed`, `secondary_pressed`, `closed`.

signal primary_pressed
signal secondary_pressed
signal closed

var title_label: Label
var body_label: Label
var primary_button: UiButton
var secondary_button: UiButton
var _dim: ColorRect
var _panel: UiPanel
var _eyebrow: Label
var _hints: HBoxContainer
var _open := false
var _on_primary := Callable()
var _on_secondary := Callable()
var _built := false


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	_dim = ColorRect.new()
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.color = Color(UiKit.TAPE, 0.94)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_panel = UiKit.panel({"bg": Color(0.045, 0.043, 0.038, 0.98), "border": Color(UiKit.INK, 0.30),
		"pad_x": 46, "pad_y": 34, "bracket_len": 18})
	_panel.custom_minimum_size = Vector2(720, 0)
	center.add_child(_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(vb)

	_eyebrow = HorrorUI.mono("fita 01  ·  confirmação", 15, UiKit.AMBER)
	_eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_eyebrow)

	var g0 := Control.new()
	g0.custom_minimum_size.y = 10
	g0.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(g0)

	title_label = HorrorUI.title("", 44)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.custom_minimum_size = Vector2(624, 0)
	vb.add_child(title_label)

	var g1 := Control.new()
	g1.custom_minimum_size.y = 14
	g1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(g1)

	var rule := ColorRect.new()
	rule.color = Color(UiKit.INK, 0.14)
	rule.custom_minimum_size = Vector2(0, 1)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(rule)

	var g2 := Control.new()
	g2.custom_minimum_size.y = 18
	g2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(g2)

	body_label = HorrorUI.italic("", 26, Color(UiKit.INK, 0.74))
	body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.custom_minimum_size = Vector2(624, 0)
	body_label.add_theme_constant_override("line_spacing", 6)
	vb.add_child(body_label)

	var g3 := Control.new()
	g3.custom_minimum_size.y = 28
	g3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(g3)

	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	btns.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btns.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(btns)

	primary_button = UiKit.button("", "primary", 32)
	primary_button.custom_minimum_size = Vector2(430, 56)
	primary_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	primary_button.pressed.connect(_fire_primary)
	btns.add_child(primary_button)

	secondary_button = UiKit.button("", "ghost", 32)
	secondary_button.custom_minimum_size = Vector2(430, 50)
	secondary_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	secondary_button.pressed.connect(_fire_secondary)
	btns.add_child(secondary_button)

	var g4 := Control.new()
	g4.custom_minimum_size.y = 24
	g4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(g4)

	_hints = HorrorUI.key_hints(["↑↓", "escolher", "Enter", "confirmar", "Esc", "voltar"])
	_hints.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(_hints)

	# foco circular entre os dois botões
	primary_button.focus_neighbor_top = primary_button.get_path_to(secondary_button)
	primary_button.focus_neighbor_bottom = primary_button.get_path_to(secondary_button)
	primary_button.focus_next = primary_button.focus_neighbor_bottom
	primary_button.focus_previous = primary_button.focus_neighbor_top
	secondary_button.focus_neighbor_top = secondary_button.get_path_to(primary_button)
	secondary_button.focus_neighbor_bottom = secondary_button.get_path_to(primary_button)
	secondary_button.focus_next = secondary_button.focus_neighbor_bottom
	secondary_button.focus_previous = secondary_button.focus_neighbor_top


func open(title_text: String, body_text: String, primary_text: String, secondary_text: String,
		on_primary := Callable(), on_secondary := Callable(), eyebrow := "") -> void:
	title_label.text = title_text.to_upper()
	body_label.text = body_text
	primary_button.set_meta("label", primary_text.to_lower())
	primary_button.text = UiKit.sentence(primary_text)
	secondary_button.set_meta("label", secondary_text.to_lower())
	secondary_button.text = UiKit.sentence(secondary_text)
	if eyebrow != "":
		_eyebrow.text = eyebrow
	_on_primary = on_primary
	_on_secondary = on_secondary
	visible = true
	_open = true
	_dim.color.a = 0.0
	_panel.modulate.a = 0.0
	_panel.scale = Vector2(0.975, 0.975)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "color:a", 0.94, 0.16)
	tw.tween_property(_panel, "modulate:a", 1.0, 0.16)
	tw.tween_property(_panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# Ação segura sempre em foco: Enter nunca confirma SAIR/SOBRESCREVER por engano.
	secondary_button.grab_focus()


func close() -> void:
	if not _open:
		return
	_open = false
	visible = false
	closed.emit()


func is_open() -> bool:
	return _open


func _fire_primary() -> void:
	primary_pressed.emit()
	if _on_primary.is_valid():
		_on_primary.call()


func _fire_secondary() -> void:
	secondary_pressed.emit()
	if _on_secondary.is_valid():
		_on_secondary.call()
	else:
		close()
