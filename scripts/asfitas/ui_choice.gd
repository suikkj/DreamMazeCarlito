class_name UiChoice
extends Control
## Seletor "‹ valor ›" do kit v6 (tipo "choice" das Opções; ex.: escala de OSD, objetivo na
## tela). O texto do valor é um Label filho (`value_label`) que o dono atualiza e que a
## QA lê; as setas são desenhadas e clicáveis (zonas de 34 px em cada ponta).

signal stepped(dir: int)

var value_label: Label
var _hover_l := false
var _hover_r := false
var _t := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(190, 40)
	value_label = Label.new()
	value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(value_label)


func _ready() -> void:
	value_label.item_rect_changed.connect(_layout)
	mouse_exited.connect(func() -> void:
		_hover_l = false
		_hover_r = false
		queue_redraw())
	set_process(true)
	_layout()


func set_text(t: String) -> void:
	value_label.text = t
	_layout()


func _layout() -> void:
	var ms := value_label.get_minimum_size()
	var need := maxf(ms.x + 72.0, 150.0)
	if not is_equal_approx(custom_minimum_size.x, need):
		custom_minimum_size.x = need
	value_label.position = Vector2(34.0, (size.y - ms.y) * 0.5) if size.y > 0.0 else Vector2(34.0, 0.0)
	value_label.size = Vector2(maxf(size.x - 68.0, ms.x), ms.y)
	queue_redraw()


func _process(delta: float) -> void:
	var target := 1.0 if (_hover_l or _hover_r) else 0.0
	if not is_equal_approx(_t, target):
		_t = move_toward(_t, target, delta / UiKit.DUR)
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var x := (event as InputEventMouseMotion).position.x
		_hover_l = x < 32.0
		_hover_r = x > size.x - 32.0
		queue_redraw()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			stepped.emit(-1 if mb.position.x < 32.0 else 1)
			accept_event()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 8.0 or h < 4.0:
		return
	var mid := h * 0.5
	var e := UiKit.ease_out(_t)
	# campo escuro com borda (stepper)
	draw_rect(Rect2(0.0, 0.0, w, h), Color(0.030, 0.029, 0.026, 0.62), true)
	draw_rect(Rect2(0.0, 0.0, w, h), Color(UiKit.INK, 0.16 + 0.34 * e), false, 1.0)
	draw_rect(Rect2(1.0, 1.0, w - 2.0, 1.0), Color(UiKit.INK, 0.08 + 0.10 * e), true)
	# setas
	var lcol := UiKit.BLOOD_HOT if _hover_l else Color(UiKit.INK, 0.62)
	var rcol := UiKit.BLOOD_HOT if _hover_r else Color(UiKit.INK, 0.62)
	draw_colored_polygon(PackedVector2Array([
		Vector2(11.0, mid), Vector2(21.0, mid - 8.0), Vector2(21.0, mid + 8.0)]), lcol)
	draw_colored_polygon(PackedVector2Array([
		Vector2(w - 11.0, mid), Vector2(w - 21.0, mid - 8.0), Vector2(w - 21.0, mid + 8.0)]), rcol)
	if _hover_l:
		draw_rect(Rect2(1.0, 1.0, 30.0, h - 2.0), Color(UiKit.BLOOD_HOT, 0.16), true)
	if _hover_r:
		draw_rect(Rect2(w - 31.0, 1.0, 30.0, h - 2.0), Color(UiKit.BLOOD_HOT, 0.16), true)
