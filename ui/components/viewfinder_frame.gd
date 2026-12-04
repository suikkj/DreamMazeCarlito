class_name ViewfinderFrame
extends Control
## Moldura física do viewfinder: cantos de segurança, marcas de gate e
## parênteses de foco. Fica acima do 3D e abaixo dos textos do HUD.

var _blink := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _process(delta: float) -> void:
	_blink += delta
	queue_redraw()


func _draw() -> void:
	var s := size
	if s.x < 80.0 or s.y < 80.0:
		return
	var ink := Color(0.80, 0.78, 0.66, 0.46)
	var dim := Color(0.55, 0.56, 0.45, 0.30)
	var accent := Color(0.72, 0.27, 0.20, 0.50)
	var m := 20.0
	var arm := 20.0
	# cantos de enquadramento
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var p := Vector2(m + (s.x - m * 2.0) * (0.5 + corner.x * 0.5),
			m + (s.y - m * 2.0) * (0.5 + corner.y * 0.5))
		var dx := arm * corner.x
		var dy := arm * corner.y
		draw_line(p, p + Vector2(dx, 0), ink, 2.0)
		draw_line(p, p + Vector2(0, dy), ink, 2.0)
	# marcas de gate no topo e base, curtas
	for x: float in [0.30, 0.50, 0.70]:
		var px := s.x * x
		draw_line(Vector2(px, m + 2), Vector2(px, m + 10), dim, 1.0)
		draw_line(Vector2(px, s.y - m - 2), Vector2(px, s.y - m - 10), dim, 1.0)
	# parênteses de foco centrais
	var cx := s.x * 0.5
	var cy := s.y * 0.5
	var fw := 34.0
	var fh := 22.0
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var p := Vector2(cx + sx * fw, cy + sy * fh)
			draw_line(p, p + Vector2(-sx * 9.0, 0), dim, 1.0)
			draw_line(p, p + Vector2(0, -sy * 9.0), dim, 1.0)
	# marcador de gravação discreto no canto superior esquerdo da moldura
	if fmod(_blink, 1.2) < 0.78:
		draw_circle(Vector2(m + 8, m + 8), 2.0, accent)
