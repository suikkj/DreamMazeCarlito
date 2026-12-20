extends RefCounted
## Widgets próprios do KALI-OS: slider e interruptor desenhados em código, para
## não depender do tema de Slider/CheckButton do projeto.


class OsSlider extends Control:
	signal changed(value: float)
	var value := 0.5
	var _drag := false

	func _init() -> void:
		custom_minimum_size = Vector2(240, 28)
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func set_value_silent(v: float) -> void:
		value = clampf(v, 0.0, 1.0)
		queue_redraw()

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_drag = mb.pressed
				if mb.pressed:
					grab_focus()
					_from_x(mb.position.x)
				accept_event()
		elif ev is InputEventMouseMotion and _drag:
			_from_x((ev as InputEventMouseMotion).position.x)
			accept_event()
		elif ev is InputEventKey and ev.pressed:
			var k := (ev as InputEventKey).keycode
			if k == KEY_LEFT:
				_apply_value(value - 0.05)
				accept_event()
			elif k == KEY_RIGHT:
				_apply_value(value + 0.05)
				accept_event()

	func _from_x(x: float) -> void:
		_apply_value((x - 8.0) / maxf(1.0, size.x - 16.0))

	func _apply_value(v: float) -> void:
		var nv := snappedf(clampf(v, 0.0, 1.0), 0.01)
		if is_equal_approx(nv, value):
			return
		value = nv
		queue_redraw()
		changed.emit(value)
		Audio.ui("tick")

	func _draw() -> void:
		var cy := size.y * 0.5
		var x0 := 8.0
		var w := maxf(1.0, size.x - 16.0)
		draw_rect(Rect2(x0, cy - 2.0, w, 4.0), Color(0.86, 0.84, 0.78, 0.16))
		draw_rect(Rect2(x0, cy - 2.0, w * value, 4.0), Color(0.616, 0.706, 0.910, 0.62))
		var kx := x0 + w * value
		draw_circle(Vector2(kx, cy), 8.0, Color(0.86, 0.84, 0.78))
		draw_arc(Vector2(kx, cy), 8.0, 0.0, TAU, 20, Color(0.616, 0.706, 0.910, 0.9), 1.6, true)
		if has_focus():
			draw_arc(Vector2(kx, cy), 12.0, 0.0, TAU, 24, Color(0.616, 0.706, 0.910, 0.55), 1.6, true)


class OsSwitch extends Control:
	signal toggled_to(on: bool)
	var on := false

	func _init() -> void:
		custom_minimum_size = Vector2(48, 26)
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func set_on_silent(v: bool) -> void:
		on = v
		queue_redraw()

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				grab_focus()
				_toggle()
				accept_event()
		elif ev is InputEventKey and ev.pressed and not (ev as InputEventKey).echo:
			var k := (ev as InputEventKey).keycode
			if k == KEY_ENTER or k == KEY_SPACE or k == KEY_KP_ENTER:
				_toggle()
				accept_event()

	func _toggle() -> void:
		on = not on
		queue_redraw()
		toggled_to.emit(on)
		Audio.ui("click")

	func _draw() -> void:
		var track := StyleBoxFlat.new()
		track.bg_color = Color(0.616, 0.706, 0.910, 0.45) if on else Color(0.86, 0.84, 0.78, 0.16)
		track.set_corner_radius_all(12)
		draw_style_box(track, Rect2(Vector2(0, 1), Vector2(size.x, size.y - 2.0)))
		var kx := size.x - 13.0 if on else 13.0
		draw_circle(Vector2(kx, size.y * 0.5), 9.0, Color(0.86, 0.84, 0.78))
		if has_focus():
			var ring := StyleBoxFlat.new()
			ring.bg_color = Color(0, 0, 0, 0)
			ring.border_color = Color(0.616, 0.706, 0.910, 0.6)
			ring.set_border_width_all(2)
			ring.set_corner_radius_all(13)
			draw_style_box(ring, Rect2(Vector2.ZERO, size))
