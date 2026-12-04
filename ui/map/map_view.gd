class_name MapView
extends Control
## Planta física do Arquivo: corredores, portas e posição do jogador.
## Abre com M; pausa o mundo enquanto está visível.

var maze: MazeBuilder
var player: PlayerCharacter
var is_open := false

var _paper: Texture2D
var _title_font: Font
var _mono: Font


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = ArchiveTheme.theme()
	_title_font = ArchiveTheme.theme().get_font("font", &"TitleLabel")
	_mono = ArchiveTheme.theme().get_font("font", &"HudLabel")
	if ResourceLoader.exists("res://assets/textures/map_paper.png"):
		_paper = load("res://assets/textures/map_paper.png")
	visible = false


func set_context(m: MazeBuilder, p: PlayerCharacter) -> void:
	maze = m
	player = p
	queue_redraw()


func open(m: MazeBuilder, p: PlayerCharacter) -> void:
	set_context(m, p)
	is_open = true
	visible = true
	queue_redraw()


func close() -> void:
	is_open = false
	visible = false


func _visible_doors() -> Array:
	var out: Array = []
	if maze == null:
		return out
	var full := bool(Game.get_flag("reached_office", false))
	for d: Dictionary in maze.doors:
		if full or int(d["room_id"]) == 0:
			out.append(d)
	return out


func _process(_delta: float) -> void:
	if is_open:
		queue_redraw()


func _draw() -> void:
	if not is_open or maze == null:
		return
	var vp := size
	draw_rect(Rect2(Vector2.ZERO, vp), Color(0.008, 0.010, 0.008, 0.94), true)

	var panel := Rect2(56, 44, vp.x - 112, vp.y - 88)
	if _paper != null:
		draw_texture_rect(_paper, panel, false, Color(0.96, 0.92, 0.80, 0.96))
	else:
		draw_rect(panel, Color(0.52, 0.47, 0.36, 0.98), true)
	draw_rect(panel, Color(0.67, 0.56, 0.34, 0.9), false, 2.0)
	draw_rect(panel.grow(-7), Color(0.22, 0.19, 0.13, 0.48), false, 1.0)
	# dobras do papel e carimbo de setor: o mapa é um objeto físico
	var fold := Color(0.28, 0.23, 0.15, 0.16)
	for fx: float in [0.33, 0.66]:
		draw_line(Vector2(panel.position.x + panel.size.x * fx, panel.position.y + 10),
			Vector2(panel.position.x + panel.size.x * fx, panel.end.y - 10), fold, 1.0)
	for fy: float in [0.38, 0.68]:
		draw_line(Vector2(panel.position.x + 10, panel.position.y + panel.size.y * fy),
			Vector2(panel.end.x - 10, panel.position.y + panel.size.y * fy), fold, 1.0)
	draw_rect(Rect2(panel.end.x - 222, panel.position.y + 30, 174, 28), Color(0.55, 0.12, 0.08, 0.14), true)
	draw_rect(Rect2(panel.end.x - 222, panel.position.y + 30, 174, 28), Color(0.46, 0.10, 0.07, 0.5), false, 1.0)
	draw_string(_mono, Vector2(panel.end.x - 214, panel.position.y + 49), "CONFIDENCIAL  //  SETOR 04", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.42, 0.09, 0.06, 0.72))

	draw_string(_title_font, panel.position + Vector2(34, 48), "PLANTA DO ARQUIVO", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color(0.10, 0.09, 0.07))
	draw_string(_mono, panel.position + Vector2(36, 70), "SETOR 04  //  FITA 04  //  MAPA DE CAMPO", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.25, 0.22, 0.16))

	var map_rect := Rect2(panel.position + Vector2(34, 88), Vector2(panel.size.x * 0.66, panel.size.y - 140))
	var legend_x := map_rect.end.x + 26
	var legend_w := panel.end.x - legend_x - 28
	var W := MazeBuilder.W
	var H := MazeBuilder.H
	var cell := minf(map_rect.size.x / float(W), map_rect.size.y / float(H))
	var origin := map_rect.position + (map_rect.size - Vector2(W, H) * cell) * 0.5
	var floor_col := Color(0.20, 0.17, 0.12, 0.82)
	var wall_col := Color(0.44, 0.39, 0.29, 0.30)

	# fundo do labirinto
	draw_rect(Rect2(origin, Vector2(W, H) * cell), Color(0.60, 0.55, 0.42, 0.18), true)
	for z in H:
		for x in W:
			var r := Rect2(origin + Vector2(x, z) * cell, Vector2(cell - 0.4, cell - 0.4))
			if int(maze.walk[z][x]) == 1:
				draw_rect(r, floor_col, true)
			elif x == 0 or z == 0 or x == W - 1 or z == H - 1:
				draw_rect(r, wall_col, true)

	# portas
	for door: Dictionary in _visible_doors():
		var c: Vector2i = door["cell"]
		var p := origin + Vector2(c.x + 0.5, c.y + 0.5) * cell
		var rad := maxf(5.0, cell * 0.42)
		draw_circle(p, rad + 2.0, Color(0.18, 0.10, 0.05, 0.9))
		draw_circle(p, rad, Color(0.82, 0.56, 0.18, 1.0))
		draw_string(_mono, p + Vector2(rad + 3, 4), str(door["id"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.12, 0.10, 0.07))

	# jogador
	if player != null and is_instance_valid(player):
		var pc := maze.world_to_cell(player.global_position)
		var pp := origin + Vector2(pc.x + 0.5, pc.y + 0.5) * cell
		var yaw := -player.rotation.y
		var fwd := Vector2(sin(yaw), -cos(yaw))
		var side := Vector2(-fwd.y, fwd.x)
		var tri := PackedVector2Array([
			pp + fwd * cell * 0.95,
			pp - fwd * cell * 0.45 + side * cell * 0.45,
			pp - fwd * cell * 0.45 - side * cell * 0.45,
		])
		draw_colored_polygon(tri, Color(0.74, 0.10, 0.07, 1.0))
		draw_circle(pp, 2.6, Color(0.92, 0.85, 0.66, 1.0))
		draw_string(_mono, pp + Vector2(7, -7), "VOCÊ", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.42, 0.08, 0.05))

	# legenda
	draw_string(_mono, Vector2(legend_x, map_rect.position.y + 6), "PORTAS", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.18, 0.15, 0.10))
	draw_line(Vector2(legend_x, map_rect.position.y + 13), Vector2(legend_x + legend_w, map_rect.position.y + 13), Color(0.30, 0.25, 0.17, 0.7), 1.0)
	var row_y := map_rect.position.y + 32
	for door: Dictionary in _visible_doors():
		var locked := bool(door.get("locked", false))
		var col := Color(0.38, 0.20, 0.10) if locked else Color(0.22, 0.19, 0.13)
		draw_string(_mono, Vector2(legend_x, row_y), "%s  %s" % [door["id"], str(door["title"])], HORIZONTAL_ALIGNMENT_LEFT, legend_w, 12, col)
		if locked:
			draw_circle(Vector2(legend_x + 3, row_y - 4), 2.5, Color(0.62, 0.35, 0.10))
		row_y += 24

	draw_string(_mono, Vector2(map_rect.position.x, map_rect.end.y - 4), "M  FECHAR   ·   A PLANTA NÃO MOSTRA O QUE SE MOVE", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.18, 0.15, 0.10))
