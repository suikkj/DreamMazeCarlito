extends Node
## Filma a van entrando no túnel, vista por uma câmera de segurança, em 48 quadros (8 x 6) para os monitores do Controle.
## Precisa de janela:  bash C:/dm-work/f02/g.sh 200 --resolution 640x480 scenes/test/f01_entrada.tscn   -> assets/fita01/tex/entrada.jpg
const N := 48
const Q := Vector2i(320, 240)

var _sv: SubViewport
var _van: Node3D
var _cam: Camera3D
var _luzes: Array[Light3D] = []


func _ready() -> void:
	_rodar.call_deferred()


func _mat(cor: Color, rug := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = rug
	return m


func _cx(tam: Vector3, em: Vector3, m: Material, giro := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	mi.mesh = b
	mi.material_override = m
	mi.position = em
	mi.rotation = giro
	_sv.add_child(mi)
	return mi


func _rodar() -> void:
	for i in 3:
		await get_tree().process_frame
	_sv = SubViewport.new()
	_sv.size = Q
	_sv.own_world_3d = true
	_sv.msaa_3d = Viewport.MSAA_4X
	_sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_sv)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.012, 0.014, 0.020)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.5, 0.55, 0.65)
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.glow_enabled = true
	e.glow_intensity = 0.6
	e.fog_enabled = true
	e.fog_light_color = Color(0.05, 0.05, 0.06)
	e.fog_density = 0.012
	we.environment = e
	_sv.add_child(we)
	# estrada, morro com a boca do túnel (arco) e placa
	_cx(Vector3(14, 0.2, 160), Vector3(0, -0.1, 40), _mat(Color(0.10, 0.10, 0.105)))
	for z in range(0, 30):
		_cx(Vector3(0.16, 0.01, 2.0), Vector3(0, 0.01, 2 + z * 4.0), _mat(Color(0.75, 0.62, 0.2)))
	for s: float in [-1.0, 1.0]:
		_cx(Vector3(0.14, 0.01, 160), Vector3(s * 5.4, 0.01, 40), _mat(Color(0.7, 0.7, 0.66)))
		_cx(Vector3(40, 0.3, 160), Vector3(s * 27, -0.12, 40), _mat(Color(0.045, 0.055, 0.035)))
		_cx(Vector3(0.10, 0.7, 60), Vector3(s * 6.6, 0.5, 34), _mat(Color(0.45, 0.46, 0.46), 0.5))
	var arco := CSGCombiner3D.new()
	_sv.add_child(arco)
	var parede := CSGBox3D.new()
	parede.size = Vector3(26, 11, 2)
	parede.position = Vector3(0, 5.4, -1)
	parede.material = _mat(Color(0.42, 0.40, 0.37))
	arco.add_child(parede)
	var furo := CSGCylinder3D.new()
	furo.radius = 6.4
	furo.height = 6.0
	furo.sides = 40
	furo.operation = CSGShape3D.OPERATION_SUBTRACTION
	furo.rotation.x = PI * 0.5
	furo.position = Vector3(0, 1.4, -1)
	arco.add_child(furo)
	_cx(Vector3(60, 26, 6), Vector3(0, 21, -7), _mat(Color(0.03, 0.035, 0.025)), Vector3(-0.5, 0, 0))
	var dentro := MeshInstance3D.new()
	var tb := CylinderMesh.new()
	tb.top_radius = 6.6
	tb.bottom_radius = 6.6
	tb.height = 60
	tb.cap_top = false
	tb.cap_bottom = false
	tb.flip_faces = true
	dentro.mesh = tb
	dentro.material_override = _mat(Color(0.30, 0.27, 0.22))
	dentro.rotation.x = PI * 0.5
	dentro.position = Vector3(0, 1.4, -31)
	_sv.add_child(dentro)
	for i in 5:
		var l := OmniLight3D.new()
		l.position = Vector3(0, 6.6, -5 - i * 10)
		l.light_color = Color("ff9a3f")
		l.light_energy = 2.2
		l.omni_range = 13
		_sv.add_child(l)
	for s: float in [-1.0, 1.0]:
		var p := OmniLight3D.new()
		p.position = Vector3(s * 8.0, 7.5, 5.0)
		p.light_color = Color("dfe6ff")
		p.light_energy = 2.6
		p.omni_range = 18
		p.shadow_enabled = true
		_sv.add_child(p)
	var t := Label3D.new()
	t.text = "TÚNEL VIÁRIO"
	t.font = load("res://assets/fonts/Oswald.ttf")
	t.font_size = 96
	t.pixel_size = 0.0125
	t.shaded = true
	t.position = Vector3(0, 9.1, 0.06)
	_sv.add_child(t)
	_cam = Camera3D.new()
	_cam.fov = 47
	_cam.position = Vector3(7.4, 4.9, 14.5)
	_sv.add_child(_cam)
	_cam.look_at(Vector3(-0.3, 1.9, 1.5))
	_van = (load("res://assets/fita01/mod/f01_van.glb") as PackedScene).instantiate()
	Fita02Andar._vestir(load("res://assets/fita01/mod/f01_van.glb"), "f01_van")
	_sv.add_child(_van)
	for n: Array in [["farol", Color("ffe9bd"), 9.0], ["lanterna", Color("ff2a18"), 4.0], ["milha", Color("ffe9bd"), 0.0]]:
		var mi := _van.find_child(str(n[0]) + "*", true, false) as MeshInstance3D
		if mi != null and float(n[2]) > 0.0:
			var m := _mat(n[1])
			m.emission_enabled = true
			m.emission = n[1]
			m.emission_energy_multiplier = n[2]
			mi.material_override = m
	for s: float in [-1.0, 1.0]:
		var f := SpotLight3D.new()
		f.position = Vector3(s * 0.69, 0.8, -3.0)
		f.rotation.x = -0.06
		f.light_color = Color("ffe6b4")
		f.light_energy = 14
		f.spot_range = 40
		f.spot_angle = 24
		f.shadow_enabled = true
		_van.add_child(f)
	var o := Image.create(Q.x * 8, Q.y * 6, false, Image.FORMAT_RGB8)
	for i in N:
		var u := i / 8.0                               # segundos
		_van.visible = u >= 0.6 and u < 5.6
		_van.position = Vector3(0.9, 0, 62.0 - (u - 0.6) * 17.0)
		for k in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var im := _sv.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		o.blit_rect(im, Rect2i(Vector2i.ZERO, Q), Vector2i((i % 8) * Q.x, (i / 8) * Q.y))
	o.save_jpg("res://assets/fita01/tex/entrada.jpg", 0.90)
	print("[ENTRADA] 48 quadros de ", Q)
	get_tree().quit()
