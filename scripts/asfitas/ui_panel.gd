class_name UiPanel
extends PanelContainer
## Moldura do kit v6: painel escuro translúcido, borda de 1 px, fio de bisel no topo e
## colchetes de foco da câmera nos 4 cantos (desenhados em `_draw`, por cima do StyleBox).
## Usada como casca de menu (título, pausa, opções, modal, escolha). Nada de gradiente
## aqui (static_checks `ui_tokens`).

var accent := Color(0.86, 0.84, 0.78, 0.55)
var brackets := true
var bracket_len := 14.0


func configure(opts: Dictionary = {}) -> void:
	var pad_x := int(opts.get("pad_x", opts.get("pad", 28)))
	var pad_y := int(opts.get("pad_y", opts.get("pad", 22)))
	var bg: Color = opts.get("bg", Color(0.050, 0.048, 0.043, 0.90))
	var border: Color = opts.get("border", Color(0.86, 0.84, 0.78, 0.24))
	brackets = bool(opts.get("brackets", true))
	accent = opts.get("accent", Color(0.86, 0.84, 0.78, 0.55))
	bracket_len = float(opts.get("bracket_len", 14.0))
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(0)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	sb.shadow_color = Color(0, 0, 0, 0)
	add_theme_stylebox_override("panel", sb)
	queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 8.0 or h < 8.0:
		return
	# fio de bisel claro no topo e sombra dura embaixo
	draw_rect(Rect2(1.0, 1.0, w - 2.0, 1.0), Color(0.86, 0.84, 0.78, 0.14), true)
	draw_rect(Rect2(1.0, h - 2.0, w - 2.0, 1.0), Color(0, 0, 0, 0.45), true)
	if not brackets:
		return
	# colchetes de foco nos cantos (para fora da borda, 2 px)
	var g := 5.0
	var arm := bracket_len
	var col := Color(accent, accent.a)
	for cxs in [0.0, 1.0]:
		for cys in [0.0, 1.0]:
			var cx: float = -g if cxs < 0.5 else w + g
			var cy: float = -g if cys < 0.5 else h + g
			var dx: float = arm if cxs < 0.5 else -arm
			var dy: float = arm if cys < 0.5 else -arm
			draw_line(Vector2(cx, cy), Vector2(cx + dx, cy), col, 2.0)
			draw_line(Vector2(cx, cy), Vector2(cx, cy + dy), col, 2.0)
