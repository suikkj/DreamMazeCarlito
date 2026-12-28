extends Node
## Provas do gabinete, do Passo Certo e da Rota 13.
##   sem janela (PASS/FAIL):  godot --headless --path . scenes/test/fita02_jogos_a.tscn
##   com janela (capturas):   godot --path . --resolution 1920x1080 scenes/test/fita02_jogos_a.tscn -- --shots=C:/pasta [--so=gabinete,passo,rota]

const FONTE := preload("res://assets/fonts/PressStart2P.ttf")
const MODELOS := {
	"arc_cab_cryptcrawler": Vector2i(228, 288), "arc_cab_stepfever": Vector2i(320, 240), "arc_cab_turbohighway": Vector2i(320, 240),
	"arc_cab_starlancer": Vector2i(240, 320), "arc_cab_stackfall": Vector2i(320, 240), "arc_cab_brickblaster": Vector2i(240, 320),
}

var _falhas := 0
var _dir := ""
var _so := []
var _palco: Node3D
var _cam: Camera3D


## Cartão de ajuste: se o círculo é redondo e a borda aparece inteira, a tela do modelo está certa.
class Cartao extends Fita02Minijogo:
	func _init(t: Vector2i) -> void:
		tela = t

	func _draw() -> void:
		var s := Vector2(tela)
		draw_rect(Rect2(Vector2.ZERO, s), Color("20303c"))
		for x in range(0, tela.x + 1, 16):
			draw_rect(Rect2(x, 0, 1, s.y), Color("4a6a7a"))
		for y in range(0, tela.y + 1, 16):
			draw_rect(Rect2(0, y, s.x, 1), Color("4a6a7a"))
		for i in 4:
			draw_rect(Rect2(Vector2.ONE * (i * 2), s - Vector2.ONE * (i * 4)), Color("f2ead6") if i % 2 == 0 else Color("d8443a"), false, 1.0)
		draw_arc(s * 0.5, minf(s.x, s.y) * 0.40, 0, TAU, 64, Color("f0c040"), 2.0)
		for i in 8:
			draw_rect(Rect2(s.x * 0.5 - 64 + i * 16, s.y * 0.5 - 24, 16, 16), [Color.WHITE, Color.YELLOW, Color.CYAN, Color.GREEN, Color.MAGENTA, Color.RED, Color.BLUE, Color.BLACK][i])
		draw_string(FONTE, Vector2(0, s.y * 0.5 + 16), "%dx%d" % [tela.x, tela.y], HORIZONTAL_ALIGNMENT_CENTER, s.x, 8, Color.WHITE)
		draw_string(FONTE, Vector2(0, s.y * 0.5 + 32), "MÁQUINA DE AJUSTE", HORIZONTAL_ALIGNMENT_CENTER, s.x, 8, Color("7fd0c4"))


func _ok(oque: String, v: bool, info := "") -> void:
	print("[F02] %s %s %s" % ["PASS" if v else "FAIL", oque, info])
	_falhas += int(not v)


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			_dir = a.get_slice("=", 1)
		elif a.begins_with("--so="):
			_so = Array(a.get_slice("=", 1).split(","))
	if _dir != "":
		await _capturas()
	print("[F02] JOGOS_A falhas=%d" % _falhas)
	get_tree().quit(_falhas)


func _quer(parte: String) -> bool:
	return _so.is_empty() or parte in _so


# ---------------------------------------------------------------- capturas
func _q(n := 1) -> void:
	for i in n:
		await get_tree().process_frame


func _foto(arq: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, arq])


func _sala() -> void:
	Game.qa_no_capture = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	_palco = Node3D.new()
	add_child(_palco)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8fa0ab")
	env.ambient_light_energy = 0.12
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	_palco.add_child(we)
	for l: Array in [[Vector3(-3, 3.2, 3), "e04c8a", 1.4], [Vector3(3.4, 3.2, 2.4), "3fb6c9", 1.3], [Vector3(0, 3.6, 5), "ffd9a8", 0.5]]:
		var o := OmniLight3D.new()
		o.position = l[0]
		o.light_color = Color(l[1])
		o.light_energy = l[2]
		o.omni_range = 9.0
		_palco.add_child(o)
	for p: Array in [[Vector3(14, 0.2, 14), Vector3(0, -0.1, 0), "4a2c44"], [Vector3(14, 5, 0.2), Vector3(0, 2.5, -1.6), "2c2540"], [Vector3(14, 5, 0.2), Vector3(0, 2.5, 7), "2c2540"]]:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = p[0]
		b.mesh = bm
		b.position = p[1]
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(p[2])
		m.roughness = 0.9
		b.material_override = m
		_palco.add_child(b)
	_cam = Camera3D.new()
	_cam.fov = Fita02Gabinete.FOV
	_cam.near = 0.03
	_palco.add_child(_cam)
	_cam.make_current()


func _capturas() -> void:
	DirAccess.make_dir_recursive_absolute(_dir)
	_sala()
	if _quer("gabinete"):
		for m: String in MODELOS:
			var g := Fita02Gabinete.new()
			_palco.add_child(g)
			g.montar("teste", m, Cartao.new(MODELOS[m]))
			_cam.global_transform = g.olhar()
			await _q(6)
			await _foto("gab_%s" % m.trim_prefix("arc_cab_"))
			var c: Vector3 = g.medida["centro"]
			_cam.global_transform = Transform3D(Basis.IDENTITY, Vector3(1.3, 1.65, 2.4)).looking_at(c - Vector3(0, 0.25, 0), Vector3.UP)
			await _q(6)
			await _foto("gab_%s_longe" % m.trim_prefix("arc_cab_"))
			print("[F02] %s %s" % [m, g.medida])
			g.free()
