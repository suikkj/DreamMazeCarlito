class_name UiSlider
extends Control
## Controle deslizante do kit v6 (tipos "bar" e "range" das Opções).
## kind "bar": medidor de 12 células (volume); kind "range": trilho contínuo + cursor.
## Mouse: clicar/arrastar define o valor; roda do mouse sobe/desce um passo.
## Teclado: ←→ pelo dono da tela (Opções); o foco desenha o colchete da câmera.

signal value_changed(value: float)

var min_value := 0.0
var max_value := 1.0
var step := 0.1
var value := 0.5
var kind := "bar"
var cells := 12

var _hovered := false
var _dragging := false
var _t := 0.0


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(260, 40)


func _ready() -> void:
	mouse_entered.connect(func() -> void:
		_hovered = true
		queue_redraw())
	mouse_exited.connect(func() -> void:
		_hovered = false
		queue_redraw())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	set_process(true)


func setup(p_kind: String, p_min: float, p_max: float, p_step: float, p_value: float) -> void:
	kind = p_kind
	min_value = p_min
	max_value = p_max
	step = maxf(p_step, 0.0001)
	set_value(p_value, false)


func set_value(v: float, emit := false) -> void:
	var snapped := snappedf(clampf(v, min_value, max_value), step)
	if not is_equal_approx(snapped, value):
		value = snapped
		if emit:
			value_changed.emit(value)
	queue_redraw()


func _is_hot() -> bool:
	return _hovered or _dragging or has_focus()


func _process(delta: float) -> void:
	var target := 1.0 if _is_hot() else 0.0
	if not is_equal_approx(_t, target):
		_t = move_toward(_t, target, delta / UiKit.DUR)
		queue_redraw()


func _ratio() -> float:
	return clampf((value - min_value) / maxf(max_value - min_value, 0.0001), 0.0, 1.0)


func _from_x(x: float) -> void:
	var x0 := 6.0
	var x1 := maxf(size.x - 6.0, x0 + 1.0)
	var r := clampf((x - x0) / (x1 - x0), 0.0, 1.0)
	var prev := value
	var v := min_value + r * (max_value - min_value)
	set_value(v, true)
	if not is_equal_approx(prev, value):
		Audio.ui("tick")


func nudge(dir: int) -> void:
	var v := snappedf(value + float(dir) * step, step)
	if not is_equal_approx(v, value):
		set_value(v, true)
		Audio.ui("tick")


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				if focus_mode != Control.FOCUS_NONE:
					grab_focus()
				_from_x(mb.position.x)
			else:
				_dragging = false
			accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			nudge(1)
			accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			nudge(-1)
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_from_x((event as InputEventMouseMotion).position.x)
		accept_event()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var e := UiKit.ease_out(_t)
	var hot := _is_hot()
	var mid := h * 0.5
	var r := _ratio()
	if kind == "bar":
		var gap := 3.0
		var n := cells
		var cw := (w - gap * float(n - 1)) / float(n)
		var ch := 12.0
		var filled := int(round(r * float(n)))
		for i in n:
			var cell := Rect2(float(i) * (cw + gap), mid - ch * 0.5, cw, ch)
			if i < filled:
				var col := UiKit.INK.lerp(Color(1.0, 0.98, 0.94), e)
				if i == filled - 1:
					col = col.lerp(UiKit.BLOOD_HOT, 0.55 + 0.45 * e)
				draw_rect(cell, Color(col, 0.92), true)
				draw_rect(cell, Color(0, 0, 0, 0.35), false, 1.0)
			else:
				draw_rect(cell, Color(UiKit.INK, 0.07 + 0.03 * e), true)
				draw_rect(cell, Color(UiKit.INK, 0.16 + 0.10 * e), false, 1.0)
	else:
		var x0 := 6.0
		var x1 := w - 6.0
		var track := Rect2(x0, mid - 4.0, x1 - x0, 8.0)
		draw_rect(track, Color(0.03, 0.03, 0.027, 0.85), true)
		draw_rect(track, Color(UiKit.INK, 0.20 + 0.30 * e), false, 1.0)
		var fx := x0 + r * (x1 - x0)
		draw_rect(Rect2(x0, mid - 4.0, fx - x0, 8.0), Color(UiKit.INK, 0.72 + 0.2 * e), true)
		# marcações a cada 25 %
		for k in 5:
			var tx := x0 + (x1 - x0) * float(k) / 4.0
			draw_rect(Rect2(tx - 1.0, mid + 8.0, 2.0, 4.0), Color(UiKit.INK, 0.30), true)
		# cursor
		var kw := 10.0
		var kh := 26.0
		var knob := Rect2(fx - kw * 0.5, mid - kh * 0.5, kw, kh)
		draw_rect(Rect2(knob.position + Vector2(2, 2), knob.size), Color(0, 0, 0, 0.45), true)
		draw_rect(knob, UiKit.INK.lerp(Color.WHITE, e), true)
		draw_rect(Rect2(fx - 1.0, mid - kh * 0.5 + 3.0, 2.0, kh - 6.0), UiKit.BLOOD_HOT if hot else UiKit.BLOOD, true)
		draw_rect(knob, Color(0, 0, 0, 0.65), false, 1.0)
	# anel de foco (colchetes da câmera)
	if has_focus():
		var g := 3.0
		var arm := 8.0
		var rr := Rect2(-g, -g, w + g * 2.0, h + g * 2.0)
		draw_rect(rr, Color(UiKit.INK, 0.30), false, 1.0)
		var col := Color(UiKit.INK, 0.95)
		for cxs in [0.0, 1.0]:
			for cys in [0.0, 1.0]:
				var cx: float = rr.position.x if cxs < 0.5 else rr.position.x + rr.size.x
				var cy: float = rr.position.y if cys < 0.5 else rr.position.y + rr.size.y
				var dx: float = arm if cxs < 0.5 else -arm
				var dy: float = arm if cys < 0.5 else -arm
				draw_line(Vector2(cx, cy), Vector2(cx + dx, cy), col, 2.0)
				draw_line(Vector2(cx, cy), Vector2(cx, cy + dy), col, 2.0)
