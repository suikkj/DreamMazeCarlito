class_name BatteryGauge
extends Control
## Bateria desenhada: 5 segmentos, sem ProgressBar e sem arredondamento.

@export_range(0.0, 1.0, 0.01) var ratio := 1.0:
	set(value):
		ratio = clampf(value, 0.0, 1.0)
		queue_redraw()

@export var segments := 5
@export_range(0.0, 1.0, 0.01) var low_threshold := 0.2


func _ready() -> void:
	custom_minimum_size = Vector2(76, 14)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var n := maxi(segments, 1)
	var gap := 2.0
	var seg_w := maxf((size.x - gap * (n - 1)) / n, 1.0)
	var h := maxf(size.y, 4.0)
	var low := ratio <= low_threshold
	var col := ArchiveTokens.RECORD if low else ArchiveTokens.BONE
	for i in n:
		var x := i * (seg_w + gap)
		var frame := Rect2(x, 0, seg_w, h)
		draw_rect(frame, Color(col.r, col.g, col.b, 0.20), true)
		draw_rect(frame, Color(col.r, col.g, col.b, 0.62), false, 1.0)
		var fill := clampf(ratio * n - i, 0.0, 1.0)
		if fill > 0.0:
			draw_rect(Rect2(x + 1.0, 1.0, (seg_w - 2.0) * fill, h - 2.0), col, true)
