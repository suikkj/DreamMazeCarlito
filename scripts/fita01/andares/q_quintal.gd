extends Fita01Andar
## O quintal da casa laranja, onde ele cresceu filmando. Por enquanto é só o cenário das quinze cenas da fita que ele vai gravando por
## cima (tools/fita01/quintal.sh fotografa); os andares 20 e 48 do fluxograma voltam a este lugar.
## Casa ao fundo (-Z), rua atrás de quem filma (+Z), muro à esquerda, cerca do vizinho à direita.

const LARANJA := Color("e0762c")
const PORTA := 1.58                          # centro da porta dos fundos
const JANELA := -1.80
const MESA := Vector3(2.3, 0, 0.9)
const VARAL := -1.3                          # z da corda

var _cam: Camera3D
var _sol: DirectionalLight3D
var _extra: Node3D                           # o que só existe na cena da vez
var _dentro: Array[Light3D] = []
var _folha: Node3D                           # porta dos fundos
var _portao: Node3D
var _vidro: MeshInstance3D
var _lencois: Array[MeshInstance3D] = []
var _cadeiras: Array[Node3D] = []


func ambiente(env: Environment) -> void:
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 1.0
	env.ssao_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.05
	env.tonemap_exposure = 1.0
	env.fog_enabled = false
	env.volumetric_fog_enabled = false


func construir() -> void:
	sem_gi = 1.0
	_chao()
	_casa()
	_muros()
	_rua()
	_moveis()
	_sol = DirectionalLight3D.new()
	_sol.shadow_enabled = true
	_sol.directional_shadow_max_distance = 40.0
	_sol.light_angular_distance = 0.6
	add_child(_sol)
	_cam = Camera3D.new()
	_cam.near = 0.03
	_cam.far = 400.0
	add_child(_cam)
	ponto("inicio", Vector3(0, 0.05, 4.0), 0.0)
	zona("q1", Vector3(0, 2, 1), Vector3(12.4, 6, 12), {"piso": "grass", "eco": [0.1, 0.9, 0.02]})
	main.fill_luz(0.0)


func ao_entrar() -> void:
	main.vinheta(0.0)
	_dia("tarde")


# ================================================================= o lugar
func _chao() -> void:
	caixa(Vector3(12.6, 0.3, 12.2), Vector3(0, -0.15, 1.0), pbr("leafy_grass", 2.4, Color("b9c08e")))
	caixa(Vector3(1.2, 0.02, 7.6), Vector3(-1.75, 0.004, 3.0), pbr("grass_path_2", 1.8, Color("c9b48e")), false)          # caminho gasto até o portão
	var g := RandomNumberGenerator.new()
	g.seed = 8
	var a: Array[Transform3D] = []
	var b: Array[Transform3D] = []
	for i in 190:
		var p := Vector3(g.randf_range(-6.0, 6.0), 0.0, g.randf_range(-2.6, 6.6))
		if absf(p.x + 1.75) < 0.7:
			continue
		var t := Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3.ONE * g.randf_range(0.55, 1.0)), p)
		if i % 3 == 0:
			a.append(t)
		else:
			b.append(t)
	espalhar("grass_medium_02", a, {"esc": 0.62, "colide": ""})
	espalhar("grass_bermuda_01", b, {"esc": 1.0, "colide": ""})


func _casa() -> void:
	var cor := gesso(Color("f58a35"))
	var z := -5.0
	for s: Array in [[-6.2, JANELA - 0.65, 0.0, 3.1], [JANELA + 0.65, PORTA - 0.50, 0.0, 3.1], [PORTA + 0.50, 6.2, 0.0, 3.1], [JANELA - 0.65, JANELA + 0.65, 0.0, 1.0], [JANELA - 0.65, JANELA + 0.65, 2.2, 3.1], [PORTA - 0.50, PORTA + 0.50, 2.14, 3.1]]:
		caixa(Vector3(s[1] - s[0], s[3] - s[2], 0.24), Vector3((s[0] + s[1]) * 0.5, (s[2] + s[3]) * 0.5, z - 0.12), cor)
	caixa(Vector3(12.4, 0.42, 0.27), Vector3(0, 0.21, z - 0.115), pbr("concrete_wall_008", 2.0, Color("8e8378")), false)          # barrado de cimento
	var branco := liso(Color("ece4d2"), 0.7)
	for s: float in [-1.0, 1.0]:                                             # caixilhos
		caixa(Vector3(0.09, 1.30, 0.30), Vector3(JANELA + s * 0.66, 1.6, z - 0.10), branco, false)
		caixa(Vector3(0.10, 2.20, 0.30), Vector3(PORTA + s * 0.51, 1.07, z - 0.10), branco, false)
	for y: float in [0.97, 2.23]:
		caixa(Vector3(1.42, 0.08, 0.34), Vector3(JANELA, y, z - 0.08), branco, false)
	caixa(Vector3(0.05, 1.20, 0.06), Vector3(JANELA, 1.6, z - 0.10), branco, false)
	caixa(Vector3(1.24, 0.05, 0.06), Vector3(JANELA, 1.72, z - 0.10), branco, false)
	caixa(Vector3(1.12, 0.10, 0.30), Vector3(PORTA, 2.17, z - 0.10), branco, false)
	var q := QuadMesh.new()
	q.size = Vector2(1.24, 1.2)
	_vidro = malha(q, Transform3D(Basis.IDENTITY, Vector3(JANELA, 1.6, z - 0.13)), liso(Color(0.10, 0.12, 0.13), 0.08))
	# a cozinha, que só se vê acesa
	var creme := gesso(Color("e8cfa0"))
	caixa(Vector3(7.0, 3.0, 0.1), Vector3(-0.2, 1.5, z - 3.2), creme, false)
	caixa(Vector3(7.0, 0.1, 3.2), Vector3(-0.2, 3.02, z - 1.7), creme, false)
	caixa(Vector3(7.0, 0.1, 3.2), Vector3(-0.2, 0.05, z - 1.7), pbr("checkered_pavement_tiles", 1.6, Color("c9b79a")), false)
	for x: float in [-3.7, 3.3]:
		caixa(Vector3(0.1, 3.0, 3.2), Vector3(x, 1.5, z - 1.7), creme, false)
	modelo("f02_mesa_posta", Vector3(-1.6, 0.1, z - 1.9), 0.0, {"colide": ""})
	for x: float in [-1.7, 1.5]:
		var l := luz(Vector3(x, 2.3, z - 1.6), Color("ffca7e"), 0.0, 6.5, true)
		l.distance_fade_enabled = false
		_dentro.append(l)
	# a porta, de madeira verde, abre para dentro
	_folha = Node3D.new()
	_folha.position = Vector3(PORTA - 0.46, 0.0, z - 0.16)
	add_child(_folha)
	var verde := pbr("painted_worn_brick", 9.0, Color("5f8064"))
	for c: Array in [[Vector3(0.92, 2.10, 0.045), Vector3(0.46, 1.07, 0)], [Vector3(0.66, 0.70, 0.06), Vector3(0.46, 0.58, 0)], [Vector3(0.66, 0.74, 0.06), Vector3(0.46, 1.52, 0)]]:
		var mi := MeshInstance3D.new()
		var bx := BoxMesh.new()
		bx.size = c[0]
		mi.mesh = bx
		mi.position = c[1]
		mi.material_override = liso(Color("5b7d5f"), 0.6)
		_folha.add_child(mi)
	# varandinha e beiral
	caixa(Vector3(12.4, 0.10, 2.1), Vector3(0, 0.0, z + 1.05), pbr("terracotta_floor_tiles", 1.5, Color("d59a7a")))          # escuro: aqui o sol é forte
	var telha := pbr("roof_slates_02", 1.6, Color("c8683e"))
	caixa(Vector3(12.9, 0.09, 1.9), Vector3(0, 3.12, z + 0.55), telha, false, Vector3(0.20, 0, 0))
	for i in 11:
		caixa(Vector3(0.07, 0.10, 1.75), Vector3(-5.9 + i * 1.18, 3.02, z + 0.55), liso(Color("6e4a30"), 0.8), false, Vector3(0.20, 0, 0))
	caixa(Vector3(12.9, 2.4, 0.1), Vector3(0, 4.3, z - 1.4), telha, false, Vector3(-0.95, 0, 0))


## Lençol na corda: um pano de verdade, com barriga e dobras.
func _pano(x: float, larg: float, alt: float, fase: float, cor: Color) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 40
	var ny := 24
	for j in ny + 1:
		for i in nx + 1:
			var u := float(i) / nx
			var v := float(j) / ny
			var d := 0.045 * sin(u * 17.0 + fase) * (0.35 + 0.65 * v) + 0.16 * sin(u * PI) * v * v * sin(fase * 1.7 + 0.6) + 0.03 * sin(v * 7.0 + u * 4.0 + fase)
			st.set_uv(Vector2(u, v) * 2.0)
			st.add_vertex(Vector3((u - 0.5) * larg, 2.02 - v * alt - 0.03 * sin(u * PI), d))
	for j in ny:
		for i in nx:
			var k := j * (nx + 1) + i
			for q: int in [k, k + 1, k + nx + 1, k + 1, k + nx + 2, k + nx + 1]:
				st.add_index(q)
	st.generate_normals()
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.backlight_enabled = true
	m.backlight = Color(0.62, 0.55, 0.42)
	return malha(st.commit(), Transform3D(Basis.IDENTITY, Vector3(x, 0, VARAL)), m)


func _muros() -> void:
	caixa(Vector3(0.18, 2.0, 12.0), Vector3(-6.2, 1.0, 1.0), pbr("whitewashed_brick", 2.0, Color("d8cdb8")))
	caixa(Vector3(0.26, 0.07, 12.0), Vector3(-6.2, 2.03, 1.0), pbr("concrete_wall_008", 1.5, Color("a59c8e")), false)
	var ripa := pbr("weathered_planks", 1.4, Color("b79e80"))          # escuro: aqui o sol é forte
	var g := RandomNumberGenerator.new()
	g.seed = 3
	for i in 74:                                                              # cerca do vizinho: ripas com fresta, e duas que caíram
		if i == 42 or i == 43:
			continue
		caixa(Vector3(0.022, 1.66 + g.randf_range(-0.03, 0.04), 0.125), Vector3(6.2, 0.86, -4.9 + i * 0.160), ripa, false, Vector3(g.randf_range(-0.012, 0.012), 0, 0))
	for y: float in [0.42, 1.34]:
		caixa(Vector3(0.05, 0.08, 12.0), Vector3(6.24, y, 1.0), ripa, false)
	bloqueio(Vector3(0.2, 2.0, 12.0), Vector3(6.2, 1.0, 1.0))
	# frente: mureta e portão de ferro
	var mur := pbr("painted_plaster_wall", 2.4, Color("e6d5b4"))
	for s: Array in [[-6.2, -2.36], [-1.14, 6.2]]:
		caixa(Vector3(s[1] - s[0], 1.35, 0.18), Vector3((s[0] + s[1]) * 0.5, 0.675, 7.0), mur)
	for x: float in [-2.42, -1.08]:
		caixa(Vector3(0.24, 1.75, 0.26), Vector3(x, 0.875, 7.0), mur, false)
	_portao = Node3D.new()
	_portao.position = Vector3(-2.28, 0, 7.0)
	add_child(_portao)
	var ferro := liso(Color("3f5a50"), 0.55, 0.3)
	for y: float in [0.12, 0.80, 1.52]:
		_no_portao(Vector3(1.08, 0.045, 0.03), Vector3(0.54, y, 0), ferro)
	for i in 9:
		_no_portao(Vector3(0.022, 1.42 if i % 2 == 0 else 1.54, 0.022), Vector3(0.03 + i * 0.1275, 0.83, 0), ferro)


func _no_portao(tam: Vector3, em: Vector3, m: Material) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	mi.mesh = b
	mi.position = em
	mi.material_override = m
	_portao.add_child(mi)


func _rua() -> void:
	caixa(Vector3(40, 0.2, 2.0), Vector3(0, -0.12, 8.2), pbr("concrete_pavement_02", 2.0, Color("b5ac9c")), false)
	caixa(Vector3(40, 0.2, 7.0), Vector3(0, -0.20, 12.6), pbr("worn_asphalt", 3.0, Color("9c958c")), false)          # escuro: aqui o sol é forte
	for q: Array in [["f02_casa_b", -9.0], ["f02_casa_c", 2.6], ["f02_casa_d", 14.0]]:
		modelo(q[0], Vector3(q[1], -0.2, 19.0), PI, {"colide": ""})
	modelo("f02_poste_fio", Vector3(4.4, -0.1, 8.6), 0.0, {"colide": ""})
	modelo("f02_poste_fio", Vector3(-15.0, -0.1, 8.6), 0.0, {"colide": ""})
	var fio := liso(Color("17181a"), 0.7)
	for k: float in [-0.8, 0.0, 0.8]:
		var pts := PackedVector3Array()
		for i in 13:
			var u := i / 12.0
			pts.append(Vector3(lerpf(-15.0, 4.4, u), 7.4 - 1.1 * 4.0 * u * (1.0 - u) + 0.10 * k, 8.6 + k * 0.5))
		tubo(pts, 0.012, fio, false, true, 5)
	# o quintal do vizinho
	caixa(Vector3(8, 0.2, 12.0), Vector3(10.4, -0.10, 1.0), pbr("sparse_grass", 2.4, Color("b8ab86")), false)          # escuro: aqui o sol é forte
	caixa(Vector3(0.2, 3.0, 12.0), Vector3(14.0, 1.5, 1.0), pbr("blue_plaster_wall", 2.6, Color("b9c7c9")), false)


func _moveis() -> void:
	modelo("f02_mesa_plast", MESA, 0.0, {"colide": ""})
	caixa(Vector3(1.02, 0.008, 1.02), MESA + Vector3(0, 0.765, 0), pbr("gingham_check", 0.55, Color("e6a19a")), false)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(1.02, 0.20, 0.006), MESA + Vector3(0, 0.665, s * 0.512), pbr("gingham_check", 0.55, Color("e6a19a")), false)
		caixa(Vector3(0.006, 0.20, 1.02), MESA + Vector3(s * 0.512, 0.665, 0), pbr("gingham_check", 0.55, Color("e6a19a")), false)
	for q: Array in [[Vector3(0, 0, -0.95), 0.0], [Vector3(0.95, 0, 0.05), -PI * 0.5], [Vector3(-0.98, 0, 0.0), PI * 0.5]]:
		_cadeiras.append(modelo("f02_cadeira_plast", MESA + (q[0] as Vector3), float(q[1]), {"colide": ""}))
	# varal
	for x: float in [-5.4, 0.9]:
		cilindro(0.035, 2.15, Vector3(x, 1.07, VARAL), pbr("raw_plank_wall", 0.8, Color("a58f72")), false)
	var pts := PackedVector3Array([Vector3(-5.4, 2.08, VARAL), Vector3(-2.2, 2.01, VARAL), Vector3(0.9, 2.08, VARAL)])
	tubo(pts, 0.006, liso(Color("d8d2c0"), 0.8), false, true, 5)
	for q: Array in [[-4.35, 1.55, 1.52, 0.4, Color("f4efe2")], [-2.55, 1.70, 1.62, 2.1, Color("f7f3ea")], [-0.70, 1.60, 1.48, 3.9, Color("efe6cf")]]:
		var l := _pano(q[0], q[1], q[2], q[3], q[4])
		_lencois.append(l)
		for s: float in [-0.42, 0.42]:
			caixa(Vector3(0.016, 0.07, 0.022), Vector3(float(q[0]) + s * float(q[1]), 2.03, VARAL), liso(Color("b98a52"), 0.8), false)
	modelo("f02_bicicleta", Vector3(-5.75, 0, 2.6), 0.06, {"colide": ""})
	modelo("f02_bola", Vector3(-0.5, 0, 2.4), 0.0, {"colide": ""})
	modelo("watering_can_metal_01", Vector3(3.3, 0.05, -4.2), 0.7, {"colide": "", "alt": 0.30})
	modelo("garden_hose_wall_mounted_01", Vector3(4.4, 0.85, -4.86), 0.0, {"colide": ""})
	for q: Array in [[-3.6, 0.9], [-0.6, 1.15], [0.25, 0.8], [5.2, 1.2]]:
		modelo("planter_pot_clay", Vector3(q[0], 0.05, -4.55), q[0], {"colide": "", "alt": 0.26 * float(q[1])})
		modelo("f02_flor_%d" % (1 + int(absf(q[0]) * 2.0) % 4), Vector3(q[0], 0.05 + 0.20 * float(q[1]), -4.55), q[0], {"colide": "", "alt": 0.42 * float(q[1])})
	for q: Array in [[-5.7, 5.9, 0.9], [5.6, 6.2, 1.1], [5.7, -2.2, 0.8]]:
		modelo("mrf_ex_bush", Vector3(q[0], 0, q[1]), q[0], {"colide": "", "alt": 1.1 * float(q[2])})


# ================================================================= as quinze cenas
func _dia(modo: String) -> void:
	var env: Environment = main.ambiente
	var s := ProceduralSkyMaterial.new()
	s.sun_angle_max = 6.0
	s.sun_curve = 0.08
	var dir := Vector3(0.75, -0.62, -0.42)
	var cor := Color("ffe0b0")
	var forca := 2.1
	var amb := 0.75
	match modo:
		"tarde":
			s.sky_top_color = Color("4f8fc9")
			s.sky_horizon_color = Color("d5dcd6")
			s.ground_horizon_color = Color("c9c2ac")
			s.ground_bottom_color = Color("7d7658")
		"contraluz":                                       # sol baixo atrás do que se filma
			dir = Vector3(0.10, -0.70, 0.70)
			cor = Color("ffd18a")
			forca = 2.6
			s.sky_top_color = Color("6a9cc4")
			s.sky_horizon_color = Color("f1dcae")
			s.ground_horizon_color = Color("c7ad7c")
			s.ground_bottom_color = Color("6d5c40")
		"fim":
			dir = Vector3(0.86, -0.22, -0.32)
			cor = Color("ff9f56")
			forca = 1.5
			amb = 0.55
			s.sky_top_color = Color("41517f")
			s.sky_horizon_color = Color("f0a469")
			s.ground_horizon_color = Color("8a6552")
			s.ground_bottom_color = Color("3b3038")
		"nublado":
			dir = Vector3(0.3, -0.9, -0.2)
			cor = Color("cfd8de")
			forca = 0.25
			amb = 0.85
			s.sky_top_color = Color("8f9aa2")
			s.sky_horizon_color = Color("b9c0c2")
			s.ground_horizon_color = Color("8f9490")
			s.ground_bottom_color = Color("565a52")
		"noite":
			dir = Vector3(-0.4, -0.8, -0.4)
			cor = Color("8fa6d8")
			forca = 0.10
			amb = 0.10
			s.sky_top_color = Color("0a1024")
			s.sky_horizon_color = Color("1b2440")
			s.ground_horizon_color = Color("0c1020")
			s.ground_bottom_color = Color("05070c")
	env.sky.sky_material = s
	env.ambient_light_energy = amb
	_sol.light_color = cor
	_sol.light_energy = forca
	_sol.rotation = Vector3.ZERO
	_sol.look_at_from_position(Vector3.ZERO, dir, Vector3.UP)
	var aceso := modo in ["noite", "fim"]
	for l in _dentro:
		l.light_energy = (2.6 if modo == "noite" else 2.0) if aceso else 0.0
	_vidro.visible = not aceso


func _boneco(nome: String, em: Vector3, yaw: float, esc: float, gesto := "solto", so_sombra := false) -> Node3D:
	var n := cena("cri_" + nome).instantiate() as Node3D
	n.scale = Vector3.ONE * esc
	n.position = em
	n.rotation.y = yaw
	_extra.add_child(n)
	var ap := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
	for q: Array in [["jerico", "parado", "solto"], ["aurora", "acena", "acena"]]:
		_emprestar(ap, q[0], q[1], q[2])
	if ap.has_animation(gesto):
		ap.play(gesto)
		ap.seek(0.6, true)
	if so_sombra:
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	return n


func _peca(nome: String, em: Vector3, yaw := 0.0, o := {}) -> Node3D:
	o["colide"] = ""
	var n := modelo(nome, em, yaw, o)
	n.reparent(_extra)
	return n


func _solta(mesh: Mesh, t: Transform3D, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = t
	mi.material_override = m
	_extra.add_child(mi)
	return mi


func _bola(raios: Vector3, em: Vector3, m: Material, giro := Vector3.ZERO) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = 0.5
	s.height = 1.0
	return _solta(s, Transform3D(Basis.from_euler(giro) * Basis.from_scale(raios * 2.0), em), m)


func _filma(de: Vector3, para: Vector3, fov: float, tomba := 0.0) -> void:
	_cam.fov = fov
	_cam.global_transform = Transform3D(Basis.looking_at((para - de).normalized()) * Basis(Vector3.BACK, deg_to_rad(tomba)), de)
	_cam.make_current()


## Onde cai um rosto na foto (o vídeo de casa estraga justamente os rostos): lido pela ferramenta.
func _rosto(i: int, p: Vector3, raio: float) -> void:
	var tam := get_viewport().get_visible_rect().size
	var a := _cam.unproject_position(p) / tam
	var b := _cam.unproject_position(p + _cam.global_basis.x * raio) / tam
	print("[QUINTAL] rosto %d %.4f %.4f %.4f" % [i, a.x, a.y, a.distance_to(b)])


func _caneco(em: Vector3, cor: Color) -> void:
	var c := CylinderMesh.new()
	c.top_radius = 0.034
	c.bottom_radius = 0.028
	c.height = 0.10
	_solta(c, Transform3D(Basis.IDENTITY, em + Vector3(0, 0.05, 0)), liso(cor, 0.4))


func _montar(i: int) -> void:
	main.hud.offset = Vector2(9000, 0)                      # a fita de casa não tem o visor da câmera nova
	if _extra != null:
		_extra.queue_free()
	_extra = Node3D.new()
	add_child(_extra)
	for l in _lencois:
		l.visible = true
	for c in _cadeiras:
		c.visible = true
	_folha.rotation.y = 0.0
	_portao.rotation.y = 0.0
	_dia("tarde")
	var topo := MESA + Vector3(0, 0.77, 0)
	match i:
		0:                                                                     # a câmera caindo na grama
			_filma(Vector3(0.6, 0.20, 4.6), Vector3(-0.6, 0.75, -4.0), 66.0, 58.0)
		1:                                                                     # o bolo que não cresceu
			_peca("carrot_cake", topo + Vector3(-0.02, 0.012, 0.05), 0.4, {"esc": 1.35}).scale = Vector3(1, 0.42, 1)
			var pr := CylinderMesh.new()
			pr.top_radius = 0.21
			pr.bottom_radius = 0.15
			pr.height = 0.016
			_solta(pr, Transform3D(Basis.IDENTITY, topo + Vector3(-0.02, 0.008, 0.05)), liso(Color("f2eee2"), 0.25))
			for q: Array in [[-0.32, -0.22, "d8543a"], [0.30, -0.25, "3f79b5"], [0.34, 0.22, "e0b13a"]]:
				_caneco(topo + Vector3(q[0], 0, q[1]), Color(q[2]))
			_boneco("estatua_1", MESA + Vector3(0.05, 0, -0.86), 0.0, 0.94, "solto")
			_cadeiras[0].visible = false
			_filma(MESA + Vector3(-0.35, 1.42, 1.15), topo + Vector3(0.02, 0.10, -0.12), 46.0, -3.0)
		2:                                                                     # chuva na lente
			_dia("nublado")
			_filma(Vector3(2.6, 1.35, 4.6), Vector3(-1.4, 1.0, -4.0), 62.0, 2.0)
		3:                                                                     # o cachorro do vizinho
			_cachorro(Vector3(6.52, 0, 1.90), PI * 0.5)
			_filma(Vector3(4.55, 0.98, 1.25), Vector3(6.05, 0.62, 1.92), 46.0, 4.0)
		4:                                                                     # a cadeira quebrada
			var c := _peca("f02_cadeira_plast", Vector3(-0.2, 0.30, 3.3), 0.5)
			c.rotation = Vector3(-1.45, 0.6, 0.25)
			var pe := BoxMesh.new()
			pe.size = Vector3(0.045, 0.42, 0.04)
			_solta(pe, Transform3D(Basis.from_euler(Vector3(1.5, 0.9, 0.1)), Vector3(0.55, 0.05, 3.75)), liso(Color("e9e6da"), 0.5))
			_filma(Vector3(0.9, 1.25, 5.3), Vector3(0.02, 0.18, 3.35), 48.0, -5.0)
		5:                                                                     # ensinando a rebobinar
			_peca("camcorder", topo + Vector3(-0.10, 0, 0.02), 2.5, {"alt": 0.17})
			_peca("px_vhs_tape", topo + Vector3(0.20, 0.0, 0.18), 0.5, {"esc": 0.8})
			var h := _boneco("estatua_3", MESA + Vector3(0.35, 0, -0.74), -0.35, 0.93, "alcanca_2")
			h.rotation.x = 0.16
			_cadeiras[0].visible = false
			_filma(MESA + Vector3(-0.42, 1.34, 0.98), topo + Vector3(0.06, 0.14, -0.10), 48.0, 2.0)
		6:                                                                     # o varal com lençóis
			_dia("contraluz")
			for l in _lencois:                                                 # sem sombra própria, a luz atravessa o pano e o menino aparece nele
				l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_boneco("aluno_1", Vector3(-2.75, 0, VARAL - 0.34), 0.0, 0.92, "solto")
			_filma(Vector3(-1.7, 0.95, 2.2), Vector3(-2.7, 1.12, VARAL), 58.0, -2.0)
		7:                                                                     # a piada que ninguém entendeu
			for l in _lencois:
				l.visible = false
			var gente := [["estatua_1", Vector3(1.0, 0, -0.55), 0.10, 0.93], ["estatua_3", Vector3(1.85, 0, -0.75), 0.02, 0.93], ["estatua_2", Vector3(2.75, 0, -0.60), -0.12, 0.90]]
			for c in _cadeiras:
				c.visible = false
			_filma(Vector3(1.55, 1.30, 3.4), Vector3(1.85, 1.10, -0.7), 47.0, 1.5)
			for g: Array in gente:
				_boneco(g[0], g[1], g[2], g[3], "solto")
				_rosto(i, (g[1] as Vector3) + Vector3(0, (1.74 if g[0] == "estatua_3" else 1.63) * float(g[3]), 0.05), 0.125)
		8:                                                                     # o aniversário sem data
			for l in _lencois:
				l.visible = false
			_peca("strawberry_chocolate_cake", topo + Vector3(0, 0, 0), 0.0, {"esc": 1.45})
			for q: Array in [["d8443a", -0.62], ["e9b93a", 0.0], ["3f79b5", 0.62]]:
				var b := MESA + Vector3(float(q[1]) * 1.5, 1.85 + 0.16 * absf(float(q[1])), -1.15)
				_bola(Vector3(0.15, 0.185, 0.15), b, liso(Color(q[0]), 0.25))
				var cd := CylinderMesh.new()
				cd.top_radius = 0.003
				cd.bottom_radius = 0.003
				cd.height = 1.0
				_solta(cd, Transform3D(Basis.IDENTITY, b - Vector3(0, 0.66, 0)), liso(Color("efe9da"), 0.8))
			for k in 11:                                                       # bandeirinhas; a do número foi arrancada
				if k == 6:
					continue
				var t := "PARABÉNS 9 "[k] if k < 9 else ""
				var em := Vector3(0.75 + k * 0.29, 2.22 - 0.16 * sin(k / 10.0 * PI), -0.75)
				var bn := BoxMesh.new()
				bn.size = Vector3(0.225, 0.27, 0.004)
				_solta(bn, Transform3D(Basis(Vector3.BACK, 0.05 * sin(k * 2.0)), em), liso([Color("d8443a"), Color("e9b93a"), Color("3f79b5"), Color("4c9a5b")][k % 4], 0.8))
				if t.strip_edges() != "" and t != "9":
					var lb := Label3D.new()
					lb.text = t
					lb.font = load("res://assets/fonts/Oswald.ttf")
					lb.font_size = 120
					lb.pixel_size = 0.0016
					lb.modulate = Color("fbf5e6")
					lb.outline_size = 0
					lb.position = em + Vector3(0, 0, 0.006)
					_extra.add_child(lb)
			for k in 7:
				var v := CylinderMesh.new()
				v.top_radius = 0.0045
				v.bottom_radius = 0.0045
				v.height = 0.075
				var a := k / 7.0 * TAU
				var em := topo + Vector3(cos(a) * 0.085, 0.150, sin(a) * 0.085)
				_solta(v, Transform3D(Basis.IDENTITY, em), liso(Color("f3d9e2") if k % 2 == 0 else Color("cfe0f0"), 0.6))
				_bola(Vector3(0.006, 0.013, 0.006), em + Vector3(0, 0.052, 0), liso(Color("ffd27a"), 0.5, 0.0, 9.0))
			_filma(MESA + Vector3(-0.30, 1.30, 2.05), topo + Vector3(-0.02, 0.42, -0.4), 55.0, -2.0)
		9:                                                                     # a janela à noite
			_dia("noite")
			var ct := _boneco("estatua_2", Vector3(JANELA + 0.18, 0.1, -5.95), 0.35, 0.94, "solto")
			ct.rotation.y = 0.5
			_filma(Vector3(-0.2, 1.15, 0.9), Vector3(JANELA + 0.1, 1.52, -5.0), 44.0, 3.0)
			for l in _lencois:
				l.visible = false
		10:                                                                    # o portão rangendo
			_dia("fim")
			_sol.look_at_from_position(Vector3.ZERO, Vector3(0.10, -0.52, -0.85), Vector3.UP)
			_sol.light_energy = 2.6
			main.ambiente.ambient_light_energy = 0.95
			_portao.rotation.y = -0.80
			_filma(Vector3(-1.15, 1.12, 3.7), Vector3(-1.72, 0.80, 7.0), 46.0, -3.0)
		11:                                                                    # alguém chamando ele para jantar
			_dia("fim")
			_folha.rotation.y = 1.75
			_boneco("estatua_1", Vector3(PORTA + 0.05, 0.05, -5.02), -0.25, 0.94, "acena")
			_filma(Vector3(-0.3, 1.05, 1.6), Vector3(PORTA - 0.25, 1.25, -5.0), 46.0, 2.0)
			for l in _lencois:
				l.visible = false
			_rosto(i, Vector3(PORTA + 0.05, 1.60, -4.95), 0.13)
		12:                                                                    # a primeira gravação
			_filma(Vector3(-4.1, 0.62, 3.9), Vector3(-5.7, 0.40, 2.45), 62.0, 13.0)
		13:                                                                    # a lente suja de tinta laranja
			var bd := CylinderMesh.new()
			bd.top_radius = 0.15
			bd.bottom_radius = 0.13
			bd.height = 0.26
			_solta(bd, Transform3D(Basis.IDENTITY, Vector3(3.15, 0.18, -3.9)), liso(Color("c9c6bd"), 0.4, 0.4))
			var tn := CylinderMesh.new()
			tn.top_radius = 0.138
			tn.bottom_radius = 0.138
			tn.height = 0.01
			_solta(tn, Transform3D(Basis.IDENTITY, Vector3(3.15, 0.295, -3.9)), liso(LARANJA, 0.2))
			_peca("ladder_leaning", Vector3(4.0, 0.05, -4.55), 0.0, {"alt": 2.9})
			_boneco("estatua_3", Vector3(3.35, 0.05, -4.45), PI * 0.9, 0.93, "alcanca_1")
			_filma(Vector3(1.4, 1.35, -0.2), Vector3(3.35, 1.25, -4.8), 52.0, -4.0)
			for l in _lencois:
				l.visible = false
		14:                                                                    # quarenta segundos de céu
			_filma(Vector3(-2.0, 1.2, 4.6), Vector3(-3.6, 8.4, 11.5), 60.0, 6.0)
			var sm := ShaderMaterial.new()
			sm.shader = load("res://shaders/fita02/ceu_sonho.gdshader")
			main.ambiente.sky.sky_material = sm


func _cachorro(em: Vector3, yaw: float) -> void:
	var pelo := liso(Color("8a5a34"), 0.95)
	var claro := liso(Color("d9c09a"), 0.95)
	var preto := liso(Color("171210"), 0.4)
	var b := Basis(Vector3.UP, yaw)
	var p := func(raios: Vector3, l: Vector3, m: Material, giro := Vector3.ZERO) -> void:
		var mi := _bola(raios, em + b * l, m)
		mi.basis = b * Basis.from_euler(giro) * Basis.from_scale(raios * 2.0)
	p.call(Vector3(0.135, 0.150, 0.30), Vector3(0, 0.44, 0.02), pelo)
	p.call(Vector3(0.130, 0.165, 0.16), Vector3(0, 0.45, -0.22), pelo)
	p.call(Vector3(0.080, 0.130, 0.085), Vector3(0, 0.58, -0.36), pelo, Vector3(0.7, 0, 0))
	p.call(Vector3(0.095, 0.092, 0.115), Vector3(0, 0.71, -0.45), pelo)
	p.call(Vector3(0.048, 0.044, 0.085), Vector3(0, 0.68, -0.58), claro)
	p.call(Vector3(0.020, 0.017, 0.016), Vector3(0, 0.70, -0.665), preto)
	p.call(Vector3(0.10, 0.08, 0.06), Vector3(0, 0.42, -0.33), claro)
	for s: float in [-1.0, 1.0]:
		p.call(Vector3(0.018, 0.075, 0.042), Vector3(s * 0.085, 0.70, -0.42), pelo, Vector3(0, 0, s * 0.35))
		p.call(Vector3(0.014, 0.014, 0.010), Vector3(s * 0.042, 0.735, -0.545), preto)
		p.call(Vector3(0.040, 0.21, 0.045), Vector3(s * 0.075, 0.20, -0.24), pelo)
		p.call(Vector3(0.050, 0.21, 0.060), Vector3(s * 0.080, 0.20, 0.24), pelo)
		p.call(Vector3(0.042, 0.028, 0.060), Vector3(s * 0.075, 0.03, -0.27), claro)
	p.call(Vector3(0.022, 0.022, 0.16), Vector3(0, 0.60, 0.36), pelo, Vector3(-0.9, 0, 0))


func vistas() -> Array:
	var l := []
	for i in 15:
		l.append(["%02d" % i, Vector3(0, 0.05, 5.5), 0.0, 0.0, _montar.bind(i)])
	return l
