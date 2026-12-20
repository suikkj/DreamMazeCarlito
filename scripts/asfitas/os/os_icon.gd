extends Control
## Ícones vetoriais do KALI-OS v6. Desenhados em código: a fonte do jogo não
## tem ●, ▶, □ nem ⚙, e o fallback de fonte do sistema muda de máquina para máquina.

const BASE := 64.0
const GREEN := Color(0.50, 0.70, 0.55)
const RED := Color(0.72, 0.08, 0.06)

var kind: String = "folder"
var accent: Color = Color(0.616, 0.706, 0.910)
var tint: Color = Color(0.86, 0.84, 0.78)
var locked := false
var rec := false
var _u := 1.0
var _o := Vector2.ZERO
var _t := 0.0


func setup(k: String, px: float = 32.0, acc: Color = Color(0.616, 0.706, 0.910)) -> Control:
	kind = k
	accent = acc
	custom_minimum_size = Vector2(px, px)
	size = Vector2(px, px)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	return self


func set_kind(k: String) -> void:
	kind = k
	queue_redraw()


func set_rec(on: bool) -> void:
	rec = on
	set_process(on)
	queue_redraw()


func set_locked(on: bool) -> void:
	locked = on
	queue_redraw()


func _process(delta: float) -> void:
	if rec:
		_t += delta
		queue_redraw()


func _p(x: float, y: float) -> Vector2:
	return _o + Vector2(x, y) * _u


func _r(x: float, y: float, w: float, h: float) -> Rect2:
	return Rect2(_o + Vector2(x, y) * _u, Vector2(w, h) * _u)


func _line(pts: Array, col: Color, w: float, closed: bool = false) -> void:
	var arr := PackedVector2Array()
	for p: Vector2 in pts:
		arr.append(_p(p.x, p.y))
	if closed and pts.size() > 0:
		var p0: Vector2 = pts[0]
		arr.append(_p(p0.x, p0.y))
	draw_polyline(arr, col, w * _u, true)


func _poly(pts: Array, col: Color) -> void:
	var arr := PackedVector2Array()
	for p: Vector2 in pts:
		arr.append(_p(p.x, p.y))
	draw_colored_polygon(arr, col)


func _draw() -> void:
	var s := minf(size.x, size.y)
	_u = s / BASE
	_o = (size - Vector2(BASE, BASE) * _u) * 0.5
	var edge := Color(accent.r, accent.g, accent.b, 0.72)
	match kind:
		"folder":
			draw_rect(_r(4, 12, 24, 10), Color(0.12, 0.19, 0.32))
			draw_rect(_r(4, 18, 56, 36), Color(0.15, 0.23, 0.38))
			draw_rect(_r(4, 26, 56, 28), Color(0.19, 0.29, 0.47))
			draw_rect(_r(4, 18, 56, 36), edge, false, 1.5 * _u)
		"tape":
			draw_rect(_r(3, 8, 58, 48), Color(0.075, 0.098, 0.145))
			draw_rect(_r(3, 8, 58, 48), edge, false, 1.8 * _u)
			draw_rect(_r(10, 14, 44, 22), Color(0.035, 0.047, 0.075))
			draw_rect(_r(10, 14, 44, 22), Color(accent.r, accent.g, accent.b, 0.35), false, 1.2 * _u)
			draw_arc(_p(24, 25), 6.0 * _u, 0.0, TAU, 22, edge, 1.8 * _u, true)
			draw_arc(_p(40, 25), 6.0 * _u, 0.0, TAU, 22, edge, 1.8 * _u, true)
			draw_rect(_r(18, 42, 28, 11), Color(0.11, 0.14, 0.21))
			if locked:
				draw_rect(_r(27, 43, 10, 9), RED)
				draw_arc(_p(32, 43), 4.0 * _u, PI, TAU, 12, tint, 1.7 * _u, true)
			if rec:
				var a := 1.0 if fmod(_t, 1.0) < 0.6 else 0.25
				draw_circle(_p(32, 47.5), 4.2 * _u, Color(RED.r, RED.g, RED.b, a))
		"doc":
			var page := [Vector2(10, 4), Vector2(40, 4), Vector2(54, 18), Vector2(54, 60), Vector2(10, 60)]
			_poly(page, Color(0.10, 0.13, 0.20))
			_line(page, Color(tint.r, tint.g, tint.b, 0.5), 1.6, true)
			_poly([Vector2(40, 4), Vector2(40, 18), Vector2(54, 18)], Color(0.17, 0.21, 0.31))
			for y in [28.0, 36.0, 44.0]:
				var x2 := 47.0 if y < 44.0 else 38.0
				draw_line(_p(17, y), _p(x2, y), Color(tint.r, tint.g, tint.b, 0.5), 2.0 * _u)
		"term":
			draw_rect(_r(3, 8, 58, 48), Color(0.02, 0.027, 0.04))
			draw_rect(_r(3, 8, 58, 48), Color(GREEN.r, GREEN.g, GREEN.b, 0.7), false, 1.6 * _u)
			_line([Vector2(14, 22), Vector2(24, 30), Vector2(14, 38)], GREEN, 3.0)
			_line([Vector2(30, 40), Vector2(46, 40)], tint, 3.0)
		"trash":
			_poly([Vector2(14, 18), Vector2(50, 18), Vector2(46, 56), Vector2(18, 56)], Color(0.08, 0.11, 0.17))
			_line([Vector2(14, 18), Vector2(18, 56), Vector2(46, 56), Vector2(50, 18)], Color(tint.r, tint.g, tint.b, 0.45), 1.6)
			_line([Vector2(10, 16), Vector2(54, 16)], Color(tint.r, tint.g, tint.b, 0.6), 2.4)
			_line([Vector2(26, 16), Vector2(26, 9), Vector2(38, 9), Vector2(38, 16)], Color(tint.r, tint.g, tint.b, 0.6), 2.0)
		"restore":
			draw_arc(_p(32, 34), 20.0 * _u, deg_to_rad(-60.0), deg_to_rad(250.0), 36, edge, 3.0 * _u, true)
			_line([Vector2(32, 34), Vector2(32, 22)], tint, 2.6)
			_line([Vector2(32, 34), Vector2(41, 39)], tint, 2.6)
			_poly([Vector2(14, 12), Vector2(28, 8), Vector2(25, 22)], accent)
		"gear":
			draw_arc(_p(32, 32), 13.0 * _u, 0.0, TAU, 28, edge, 5.0 * _u, true)
			for i in 8:
				var a := float(i) * TAU / 8.0
				draw_line(_p(32.0 + cos(a) * 17.0, 32.0 + sin(a) * 17.0), _p(32.0 + cos(a) * 24.0, 32.0 + sin(a) * 24.0), edge, 5.0 * _u)
		"power":
			draw_arc(_p(32, 34), 17.0 * _u, -PI * 0.5 + 0.7, -PI * 0.5 + TAU - 0.7, 26, tint, 3.5 * _u, true)
			draw_line(_p(32, 10), _p(32, 32), tint, 3.5 * _u)
		"play":
			_poly([Vector2(20, 12), Vector2(54, 32), Vector2(20, 52)], tint)
		"chev_down":
			_line([Vector2(16, 24), Vector2(32, 42), Vector2(48, 24)], tint, 5.0)
		"back":
			_line([Vector2(40, 12), Vector2(20, 32), Vector2(40, 52)], tint, 5.0)
		"forward":
			_line([Vector2(24, 12), Vector2(44, 32), Vector2(24, 52)], tint, 5.0)
		"up":
			_line([Vector2(12, 42), Vector2(32, 22), Vector2(52, 42)], tint, 5.0)
		"min":
			draw_line(_p(18, 42), _p(46, 42), tint, 4.0 * _u)
		"max":
			draw_rect(_r(18, 18, 28, 28), tint, false, 3.6 * _u)
		"restore_win":
			draw_rect(_r(14, 24, 24, 24), tint, false, 3.2 * _u)
			_line([Vector2(26, 24), Vector2(26, 16), Vector2(50, 16), Vector2(50, 40), Vector2(38, 40)], tint, 3.2)
		"close":
			draw_line(_p(18, 18), _p(46, 46), tint, 4.0 * _u)
			draw_line(_p(46, 18), _p(18, 46), tint, 4.0 * _u)
		"lock":
			draw_rect(_r(14, 28, 36, 28), Color(0.12, 0.18, 0.29))
			draw_rect(_r(14, 28, 36, 28), edge, false, 2.0 * _u)
			draw_arc(_p(32, 28), 11.0 * _u, PI, TAU, 18, tint, 3.4 * _u, true)
			draw_circle(_p(32, 42), 3.6 * _u, tint)
		"home":
			_poly([Vector2(8, 32), Vector2(32, 10), Vector2(56, 32), Vector2(50, 32), Vector2(50, 54), Vector2(14, 54), Vector2(14, 32)], Color(0.14, 0.21, 0.35))
			_line([Vector2(8, 32), Vector2(32, 10), Vector2(56, 32)], edge, 2.4)
		"dot":
			draw_circle(_p(32, 32), 12.0 * _u, tint)
		"user":
			draw_circle(_p(32, 24), 12.0 * _u, Color(0.16, 0.22, 0.35))
			draw_arc(_p(32, 24), 12.0 * _u, 0.0, TAU, 24, edge, 2.0 * _u, true)
			draw_arc(_p(32, 62), 24.0 * _u, PI + 0.35, TAU - 0.35, 24, edge, 2.4 * _u, true)
		"device":
			draw_rect(_r(6, 14, 52, 36), Color(0.07, 0.10, 0.16))
			draw_rect(_r(6, 14, 52, 36), edge, false, 1.8 * _u)
			draw_circle(_p(48, 40), 2.6 * _u, GREEN)
			draw_line(_p(14, 40), _p(34, 40), Color(tint.r, tint.g, tint.b, 0.4), 2.0 * _u)
