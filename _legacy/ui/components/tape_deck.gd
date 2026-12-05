class_name TapeDeck
extends Control
## Cassete de arquivo desenhada em código: dois carretéis, janela e etiqueta.
## É o suporte físico do menu — não um painel de estatísticas.

var _spin := 0.0
var _font: Font
var _font_small: Font

func _ready() -> void:
	custom_minimum_size = Vector2(328, 164)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = ArchiveTheme.theme().get_font("font", &"HudLabel")
	_font_small = ArchiveTheme.theme().get_font("font", &"HudDim")


func _process(delta: float) -> void:
	_spin += delta * 0.44
	queue_redraw()


func _draw() -> void:
	if _font == null:
		return
	var s := size
	var body := Rect2(Vector2(0, 0), s)
	draw_rect(body, Color(0.026, 0.030, 0.024, 0.94), true)
	draw_rect(body, ArchiveTokens.LINE, false, 1.0)
	draw_rect(body.grow(-5), Color(0.014, 0.017, 0.013, 0.9), false, 1.0)
	# parafusos de canto
	for x: float in [8.0, s.x - 8.0]:
		for y: float in [8.0, s.y - 8.0]:
			draw_circle(Vector2(x, y), 2.0, ArchiveTokens.MUTED)
	# janela central
	var win := Rect2(s.x * 0.30, s.y * 0.18, s.x * 0.40, s.y * 0.36)
	draw_rect(win, Color(0.025, 0.060, 0.050, 0.92), true)
	draw_rect(win, Color(0.30, 0.42, 0.34, 0.55), false, 1.0)
	# carretéis
	for i in 2:
		var c := Vector2(s.x * (0.20 + i * 0.60), s.y * 0.36)
		var rad := s.y * 0.21
		draw_circle(c, rad + 3.0, Color(0.012, 0.014, 0.012, 1.0))
		draw_circle(c, rad, Color(0.18, 0.19, 0.15, 1.0))
		draw_circle(c, rad * 0.48, Color(0.07, 0.08, 0.06, 1.0))
		draw_circle(c, rad * 0.12, ArchiveTokens.AMBER)
		for spoke in 4:
			var a := _spin + (TAU * spoke / 4.0) + i * 0.7
			draw_line(c, c + Vector2(cos(a), sin(a)) * rad * 0.80, Color(0.38, 0.38, 0.29, 0.7), 1.0)
	# etiqueta
	var label_rect := Rect2(10.0, s.y - 42.0, s.x - 20.0, 28.0)
	draw_rect(label_rect, Color(0.46, 0.39, 0.24, 0.28), true)
	draw_string(_font, Vector2(18, s.y - 24), "FITA 01  //  ARQUIVO", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ArchiveTokens.AMBER)
	if _font_small != null:
		draw_string(_font_small, Vector2(18, s.y - 47), "SETOR 04  ·  PROJETO RAM", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.70, 0.72, 0.60))
