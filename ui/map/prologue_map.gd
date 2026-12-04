class_name PrologueMapView
extends Control
## Mapa encontrado no corredor: só o Escritório está marcado.

var player: PlayerCharacter
var is_open := false
var _paper: Texture2D
var _title_font: Font
var _mono: Font


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_font = ArchiveTheme.theme().get_font("font", &"TitleLabel")
	_mono = ArchiveTheme.theme().get_font("font", &"HudLabel")
	if ResourceLoader.exists("res://assets/textures/map_paper.png"):
		_paper = load("res://assets/textures/map_paper.png")
	visible = false


func set_context(p: PlayerCharacter) -> void:
	player = p
	queue_redraw()


func open(p: PlayerCharacter) -> void:
	set_context(p)
	is_open = true
	visible = true
	queue_redraw()


func close() -> void:
	is_open = false
	visible = false


func _process(_delta: float) -> void:
	if is_open:
		queue_redraw()


func _draw() -> void:
	if not is_open:
		return
	var vp := size
	draw_rect(Rect2(Vector2.ZERO, vp), Color(0.008, 0.010, 0.008, 0.95), true)
	var panel := Rect2(90, 48, vp.x - 180, vp.y - 96)
	if _paper != null:
		draw_texture_rect(_paper, panel, false, Color(0.96, 0.92, 0.80, 0.97))
	else:
		draw_rect(panel, Color(0.58, 0.52, 0.40, 1), true)
	draw_rect(panel, Color(0.67, 0.56, 0.34, 0.9), false, 2)
	draw_rect(panel.grow(-7), Color(0.22, 0.19, 0.13, 0.45), false, 1)

	draw_string(_title_font, panel.position + Vector2(36, 48), "MAPA DO ARQUIVO", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.10, 0.09, 0.07))
	draw_string(_mono, panel.position + Vector2(38, 69), "SETOR 04  //  CAPÍTULO 1  //  ESCRITÓRIO", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.24, 0.21, 0.15))

	# corredor desenhado na vertical
	var map := Rect2(panel.position + Vector2(46, 104), Vector2(panel.size.x * 0.48, panel.size.y - 154))
	var corridor := Rect2(map.position + Vector2(map.size.x * 0.34, 0), Vector2(map.size.x * 0.32, map.size.y))
	draw_rect(corridor, Color(0.20, 0.17, 0.12, 0.82), true)
	draw_rect(corridor, Color(0.28, 0.24, 0.16, 0.72), false, 2)
	# fim do corredor
	var end_y := corridor.position.y
	draw_line(Vector2(corridor.position.x, end_y + 10), Vector2(corridor.end.x, end_y + 10), Color(0.35, 0.28, 0.18, 0.7), 2)
	# porta do escritório
	var office_z := 3.0
	var office_y := corridor.position.y + ((office_z + 17.0) / 34.0) * corridor.size.y
	var office := Vector2(corridor.position.x + 2, office_y)
	draw_rect(Rect2(office - Vector2(16, 10), Vector2(32, 20)), Color(0.70, 0.42, 0.16, 1))
	draw_string(_mono, office + Vector2(24, 5), "ESCRITÓRIO", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.16, 0.12, 0.08))
	# rota do mapa até a porta
	draw_line(Vector2(corridor.position.x + corridor.size.x * 0.5, corridor.position.y + 28), Vector2(office.x + 16, office.y - 10), Color(0.72, 0.12, 0.06, 0.95), 2)
	draw_string(_mono, office + Vector2(24, 22), "VOLTE ATÉ A PORTA", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.58, 0.10, 0.06))
	# jogador
	if player != null and is_instance_valid(player):
		var z01 := clampf((player.global_position.z - (-17.0)) / 34.0, 0.0, 1.0)
		var x01 := clampf((player.global_position.x + 2.2) / 4.4, 0.0, 1.0)
		var pp := corridor.position + Vector2(corridor.size.x * x01, corridor.size.y * (1.0 - z01))
		var yaw := -player.rotation.y
		var fwd := Vector2(sin(yaw), -cos(yaw))
		var side := Vector2(-fwd.y, fwd.x)
		var tri := PackedVector2Array([
			pp + fwd * 12,
			pp - fwd * 7 + side * 7,
			pp - fwd * 7 - side * 7,
		])
		draw_colored_polygon(tri, Color(0.74, 0.10, 0.07, 1))
		draw_string(_mono, pp + Vector2(10, -8), "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.40, 0.07, 0.04))

	# legenda à direita
	var lx := panel.position.x + panel.size.x * 0.62
	var ly := panel.position.y + 128
	draw_string(_mono, Vector2(lx, ly), "PORTAS MARCADAS", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.18, 0.15, 0.10))
	draw_line(Vector2(lx, ly + 10), Vector2(panel.end.x - 42, ly + 10), Color(0.30, 0.25, 0.17, 0.7), 1)
	draw_circle(Vector2(lx + 6, ly + 42), 5, Color(0.82, 0.56, 0.18))
	draw_string(_mono, Vector2(lx + 20, ly + 46), "D01  ESCRITÓRIO", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.25, 0.19, 0.12))
	draw_string(_mono, Vector2(lx, ly + 86), "OUTRAS PORTAS AINDA NÃO MARCADAS", HORIZONTAL_ALIGNMENT_LEFT, panel.end.x - lx - 30, 10, Color(0.32, 0.27, 0.19))
	draw_string(_mono, Vector2(lx, ly + 128), "O ARQUIVO NÃO MOSTRA O QUE SE MOVE.", HORIZONTAL_ALIGNMENT_LEFT, panel.end.x - lx - 30, 10, Color(0.32, 0.27, 0.19))

	draw_string(_mono, Vector2(panel.position.x + 46, panel.end.y - 28), "M  FECHAR   ·   SIGA O CORREDOR ATÉ O ESCRITÓRIO", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.18, 0.15, 0.10))
