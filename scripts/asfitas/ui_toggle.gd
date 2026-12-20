class_name UiToggle
extends Control
## Interruptor do kit v6 ("ligado / desligado" das Opções): trilho retangular com cursor
## que desliza em 120 ms; trilho fica vermelho-sangue quando ligado; hover/foco acendem a
## borda e desenham o colchete da câmera. Clique, Enter/Espaço (via dono) alternam.

signal toggled(on: bool)

var on := false
var _hovered := false
var _t := 0.0
var _anim := 0.0


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(76, 34)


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


func set_on(v: bool, emit := false) -> void:
	if on == v:
		return
	on = v
	if emit:
		toggled.emit(on)
	queue_redraw()


func set_instant(v: bool) -> void:
	on = v
	_anim = 1.0 if on else 0.0
	queue_redraw()


func toggle() -> void:
	on = not on
	toggled.emit(on)
	Audio.ui("click")
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if focus_mode != Control.FOCUS_NONE:
				grab_focus()
			toggle()
			accept_event()


func _process(delta: float) -> void:
	var hot := _hovered or has_focus()
	var target := 1.0 if hot else 0.0
	var anim_target := 1.0 if on else 0.0
	var changed := false
	if not is_equal_approx(_t, target):
		_t = move_toward(_t, target, delta / UiKit.DUR)
		changed = true
	if not is_equal_approx(_anim, anim_target):
		_anim = move_toward(_anim, anim_target, delta / UiKit.DUR)
		changed = true
	if changed:
		queue_redraw()


func _draw() -> void:
	var e := UiKit.ease_out(_t)
	var a := UiKit.ease_out(_anim)
	var tw := 64.0
	var th := 26.0
	var tx := (size.x - tw) * 0.5
	var ty := (size.y - th) * 0.5
	var track := Rect2(tx, ty, tw, th)
	var bg := Color(0.035, 0.033, 0.030, 0.90).lerp(Color(0.36, 0.060, 0.042, 0.92), a)
	draw_rect(track, bg, true)
	var bc := Color(UiKit.INK, 0.30 + 0.45 * e).lerp(UiKit.BLOOD_HOT, a * (0.55 + 0.45 * e))
	draw_rect(track, bc, false, 1.0)
	if e > 0.01:
		draw_rect(Rect2(tx + 1.0, ty + 1.0, tw - 2.0, 1.0), Color(UiKit.INK, 0.22 * e), true)
	# cursor
	var kw := 26.0
	var kh := 20.0
	var kx := tx + 3.0 + a * (tw - 6.0 - kw)
	var ky := ty + (th - kh) * 0.5
	var knob := Rect2(kx, ky, kw, kh)
	draw_rect(Rect2(knob.position + Vector2(2, 2), knob.size), Color(0, 0, 0, 0.5), true)
	var kc := Color(UiKit.INK, 0.74).lerp(Color(1.0, 0.98, 0.94), e)
	draw_rect(knob, kc, true)
	draw_rect(Rect2(kx + kw * 0.5 - 1.0, ky + 4.0, 2.0, kh - 8.0), UiKit.TAPE, true)
	draw_rect(knob, Color(0, 0, 0, 0.65), false, 1.0)
	# foco
	if has_focus():
		var g := 3.0
		var arm := 8.0
		var rr := Rect2(tx - g, ty - g, tw + g * 2.0, th + g * 2.0)
		draw_rect(rr, Color(UiKit.INK, 0.32), false, 1.0)
		var col := Color(UiKit.INK, 0.95)
		for cxs in [0.0, 1.0]:
			for cys in [0.0, 1.0]:
				var cx: float = rr.position.x if cxs < 0.5 else rr.position.x + rr.size.x
				var cy: float = rr.position.y if cys < 0.5 else rr.position.y + rr.size.y
				var dx: float = arm if cxs < 0.5 else -arm
				var dy: float = arm if cys < 0.5 else -arm
				draw_line(Vector2(cx, cy), Vector2(cx + dx, cy), col, 2.0)
				draw_line(Vector2(cx, cy), Vector2(cx, cy + dy), col, 2.0)
