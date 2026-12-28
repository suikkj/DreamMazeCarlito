extends Fita02Andar
## CAMPO ABERTO (o fim). l1 Alçapão no céu, l2 O campo, l3 A Crisálida, l4 Final · Maculada, l5 Final · Sozinha.
## Só se anda. Sem ameaça, sem enigma, sem mapa. É o único céu de verdade da fita: as nuvens andam e venta.
## A última pose decide: para a Crisálida (Maculada) ou para ela mesma (Sozinha).

const SH := "res://shaders/fita02/"
const TX := "res://assets/fita02/tex/"
const H := 5.2                                   # altura do morro
const R := 75.0                                  # parede invisível em volta da Crisálida
const ALC := Vector2(0.0, 66.0)                  # alçapão
const LADO := 220.0                              # quadrado coberto pelo mapa de altura
const PLACAS := [[Vector2(-3.95, 2.55), 0.62], [Vector2(-2.70, 3.30), 0.42], [Vector2(-1.38, 3.72), 0.20]]      # Carlito, Oribela, Kali
const PALMA := Vector2(-0.42, 0.20)              # onde a mão da Oribela para na tela. A da Eris encosta no mesmo lugar
const LAMA := 1 << 15                            # camada da sala da Eris: o sol não entra lá

var _ru := FastNoiseLite.new()
var _ru2 := FastNoiseLite.new()
var _do_vento: Array[ShaderMaterial] = []            # tudo que obedece ao vento
var _vento := 1.0
var _vento_alvo := 1.0
var _sol: DirectionalLight3D
var _cris: Node3D
var _folha_e: Node3D
var _folha_d: Node3D
var _luz_c: OmniLight3D
var _brilho: ShaderMaterial
var _fios_m: ImmediateMesh
var _fios_de := -1.0
var _escala := 0.0                               # resolução da imagem de fita
var _abre := 0.0                                 # 0 fechada (respira), 1 aberta
var _apagada := false
var _t := 0.0
var _borbs: Array = []                           # [nó, centro, raio, fase]
var _fita := {}                                  # valores do efeito de fita, para apagar no caminho
var _osd: Array[CanvasItem] = []
var _limpo := 0.0
var _estado := ""                                # "" andando | "fala" | "pergunta" | "final"
var _disse := {}
var _cine: Camera3D
var _ela: Fita02Atriz
var _na_mao := false                             # a imagem vem da câmera que está na mão dela
var _mao_fov := 48.0
var _mao_tomba := 0.0
var _mao_mira := Quaternion.IDENTITY
var _quadro := Vector2(0.36, 0.04)               # onde o rosto fica na imagem (-1 a 1)
var _ct := 0.0                                   # segundos desde que a música do final começou
var _ouro: OmniLight3D                           # rebate do gramado no rosto
var _bafo: ShaderMaterial                        # o vidro que não se vê
var _osd_zoom: Label
var _zoom_id := 0
var _exp0 := 1.0
var _rebate := 0.0
var _miolo := 1.0                                # quanto o miolo brilha
var _sv: SubViewport
var _caixinha: AudioStreamPlayer3D
var _eris: Fita02Atriz
var _luz_tela: SpotLight3D
var _cam_tela: CanvasLayer
var _acabou := false


# ================================================================= terreno
func alt(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var m := Vector2(x / 47.0, z / 25.0).length()
	var longe := smoothstep(78.0, 230.0, r)
	var h := H * exp(-m * m)
	h += _ru.get_noise_2d(x, z) * 0.9 * smoothstep(10.0, 34.0, r) * (1.0 - longe) * smoothstep(3.0, 16.0, Vector2(x, z).distance_to(ALC))
	return h + (_ru2.get_noise_2d(x, z) * 15.0 + 1.0) * longe


func no_chao(p: Vector2, sobe := 0.0) -> Vector3:
	return Vector3(p.x, alt(p.x, p.y) + sobe, p.y)


func construir() -> void:
	musica = ""                        # só a caixinha da Crisálida; o final pede a faixa dele
	_ru.seed = 7
	_ru.frequency = 0.018
	_ru2.seed = 21
	_ru2.frequency = 0.0042
	_ru2.fractal_octaves = 3
	_terreno()
	_alcapao()
	_morro()
	_borboletas()
	_sala_da_eris()
	var n := 32
	for i in n:                                  # parede invisível: encostar não faz barulho nem mostra aviso
		var a := TAU * i / n
		bloqueio(Vector3(TAU * R / n + 0.6, 16.0, 0.6), Vector3(cos(a) * R, 4.0, sin(a) * R), Vector3(0, -a + PI * 0.5, 0))
	ponto("inicio", no_chao(ALC + Vector2(0, -1.5), 0.05), 0.0)
	zona("l1", no_chao(ALC, 2.0), Vector3(5, 7, 5), {"piso": "grass", "eco": [0.05, 1.0, 0.0, 0.2], "amb": "amb_campo", "amb_db": -11.0})
	zona("l2", Vector3(0, 5, 0), Vector3(170, 30, 170), {"piso": "grass", "eco": [0.05, 1.0, 0.0, 0.2], "amb": "amb_campo", "amb_db": -11.0})
	zona("l3", Vector3(0, H + 1.5, 0), Vector3(15, 7, 15), {"piso": "grass", "eco": [0.06, 0.95, 0.0, 0.3], "amb": "amb_campo", "amb_db": -15.0})


func _campo_mat(sh: String, o := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SH + sh)
	m.set_shader_parameter("relevo", _mapa_alt())
	m.set_shader_parameter("relevo_lado", LADO)
	var p: Array = PLACAS
	m.set_shader_parameter("buracos", PackedVector4Array([Vector4(ALC.x, ALC.y, 0.90, 0.0), Vector4(0, 0, 1.45, 0.12), Vector4(ALC.x + 1.72, ALC.y + 0.30, 0.74, 0.25),
		Vector4(p[0][0].x + 0.30, p[0][0].y + 0.62, 0.20, 0.10), Vector4(p[2][0].x, p[2][0].y, 0.24, 0.0)]))
	for k: String in o:
		m.set_shader_parameter(k, o[k])
	_do_vento.append(m)
	return m


var _alt_tx: ImageTexture

func _mapa_alt() -> ImageTexture:
	if _alt_tx == null:
		const N := 256
		var b := PackedFloat32Array()
		b.resize(N * N)
		for j in N:
			for i in N:
				b[j * N + i] = alt(((i + 0.5) / N - 0.5) * LADO, ((j + 0.5) / N - 0.5) * LADO)
		_alt_tx = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RF, b.to_byte_array()))
	return _alt_tx


func _terreno() -> void:
	# visual: disco de anéis, fino no meio e largo no horizonte
	const SEG := 144
	var raios := PackedFloat32Array([0.0])
	var r := 1.4
	while r < 1700.0:
		raios.append(r)
		r += 1.4 if r < 84.0 else (r - 70.0) * 0.12
	var vs := PackedVector3Array()
	var ns := PackedVector3Array()
	var ix := PackedInt32Array()
	for q in raios:
		for j in SEG + 1:
			var a := TAU * j / SEG
			var x := cos(a) * q
			var z := sin(a) * q
			vs.append(Vector3(x, alt(x, z), z))
			var e := maxf(0.4, q * 0.01)
			ns.append(Vector3(alt(x - e, z) - alt(x + e, z), 2.0 * e, alt(x, z - e) - alt(x, z + e)).normalized())
	for i in raios.size() - 1:
		for j in SEG:
			var k := i * (SEG + 1) + j
			ix.append_array([k, k + SEG + 1, k + 1, k + 1, k + SEG + 1, k + SEG + 2])
	var ar := []
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = vs
	ar[Mesh.ARRAY_NORMAL] = ns
	ar[Mesh.ARRAY_INDEX] = ix
	var me := ArrayMesh.new()
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	var mi := malha(me, Transform3D.IDENTITY, _campo_mat("campo_chao.gdshader", {"furo": Vector4(ALC.x, ALC.y, 0.70, 0)}))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# colisão: a mesma função numa grade
	const P := 2.0
	const M := 78
	var fs := PackedVector3Array()
	for j in M:
		for i in M:
			var x0 := (i - M * 0.5) * P
			var z0 := (j - M * 0.5) * P
			var a := no_chao(Vector2(x0, z0))
			var b := no_chao(Vector2(x0 + P, z0))
			var c := no_chao(Vector2(x0 + P, z0 + P))
			var d := no_chao(Vector2(x0, z0 + P))
			fs.append_array([a, b, c, a, c, d])
	var fo := ConcavePolygonShape3D.new()
	fo.backface_collision = true
	fo.set_faces(fs)
	solido(fo, Transform3D.IDENTITY)
	# três distâncias de tufo, todas em volta de quem olha
	var qp := int(Game.get_setting("quality_preset", 2))
	var fator: float = [0.55, 0.78, 1.0][clampi(qp, 0, 2)] if qp >= 0 else 1.0
	for q: Array in [[15.0, 270, Vector4(-1.0, 0.0, 5.0, 7.2), 1.0, 7, 2], [46.0, 330, Vector4(4.4, 7.0, 16.5, 22.5), 2.2, 6, 1], [154.0, 390, Vector4(15.5, 22.0, 62.0, 76.0), 6.0, 5, 1]]:
		var lado := int(q[1] * fator)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _tufo_malha(q[4], q[5])
		mm.instance_count = lado * lado
		var g := MultiMeshInstance3D.new()
		g.multimesh = mm
		g.material_override = _campo_mat("campo_fio.gdshader", {"por_lado": lado, "lado": q[0], "faixa": q[2], "engrossa": q[3] / fator, "comp": 0.105})
		g.custom_aabb = AABB(Vector3(-300, -40, -300), Vector3(600, 90, 600))
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(g)


## Tufo: y vai de 0 (raiz) a 1 (ponta); a altura de verdade é do shader.
func _tufo_malha(laminas: int, partes: int) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = laminas * 10 + partes
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in laminas:
		var o := Vector2.from_angle(g.randf() * TAU) * 0.030 * sqrt(g.randf())
		var cai := Vector2.from_angle(g.randf() * TAU) * g.randf_range(0.010, 0.046)
		var lado := Vector2.from_angle(cai.angle() + PI * 0.5 + g.randf_range(-0.5, 0.5)) * g.randf_range(0.0017, 0.0027)
		var topo := g.randf_range(0.62, 1.0)
		st.set_normal(Vector3(cai.x, 0.4, cai.y).normalized())
		var ks := [0.0, 0.52, 1.0] if partes == 2 else [0.0, 1.0]
		for s in partes:
			var k0: float = ks[s]
			var k1: float = ks[s + 1]
			var c0 := o + cai * k0 * k0
			var c1 := o + cai * k1 * k1
			var w0 := lado * (1.0 - pow(k0, 2.2))
			var w1 := lado * (1.0 - pow(k1, 2.2))
			var a := Vector3(c0.x - w0.x, k0 * topo, c0.y - w0.y)
			var b := Vector3(c0.x + w0.x, k0 * topo, c0.y + w0.y)
			var c := Vector3(c1.x + w1.x, k1 * topo, c1.y + w1.y)
			var d := Vector3(c1.x - w1.x, k1 * topo, c1.y - w1.y)
			for v: Vector3 in ([a, b, c] if k1 >= 1.0 else [a, b, c, a, c, d]):
				st.add_vertex(v)
	return st.commit()


# ================================================================= l1 · o alçapão no gramado
func _alcapao() -> void:
	var p := no_chao(ALC)
	modelo("f02_alcapao_campo", p, 0.0, {"bruto": true, "colide": ""})
	bloqueio(Vector3(1.5, 0.9, 1.5), p + Vector3(0, 0.2, 0))
	# lá embaixo, o caracol da torre: a foto foi tirada do próprio buraco
	var q := QuadMesh.new()
	q.size = Vector2(1.36, 1.36)
	q.orientation = PlaneMesh.FACE_Y
	malha(q, Transform3D(Basis.IDENTITY, p - Vector3(0, 1.93, 0)), com_shader(SH + "poco.gdshader", {"foto": load(TX + "campo_poco.jpg"), "fundo": 3.0, "meia": 3.6}))
	luz(p - Vector3(0, 1.3, 0), Color("ffe0b0"), 0.8, 2.4)
	interagir(p + Vector3(0, 0.5, 0), Vector3(1.6, 1.3, 1.6), "ALÇAPÃO — OLHAR", func() -> void:
		if _estado == "":
			main.falas([["Lá embaixo ainda é o parquinho.", 2.4], ["Não. Eu não desço mais.", 2.4]]))
	interagir(p + Vector3(1.72, 0.2, 0.30), Vector3(1.3, 0.7, 1.3), "TAMPA — OLHAR", func() -> void:
		if _estado == "":
			main.falas([["O céu de lá cabe numa tampa de um metro e quarenta.", 3.0]]))


# ================================================================= l3 · a Crisálida e as três placas
func _morro() -> void:
	_sol = DirectionalLight3D.new()
	add_child(_sol)
	_sol.look_at_from_position(Vector3(5.2, 8.6, 6.4), Vector3.ZERO)          # atrás de quem chega: o morro inteiro aceso
	_sol.light_color = Color("fff4e2")
	_sol.light_energy = 1.75
	_sol.light_angular_distance = 0.6
	_sol.shadow_enabled = true
	_sol.shadow_blur = 1.4
	_sol.directional_shadow_max_distance = 70.0
	_sol.light_cull_mask &= ~LAMA
	_cris = modelo("f02_crisalida", Vector3(0, H - 0.05, 0), 0.0, {"alt": 3.6, "colide": "malha"})
	_folha_e = _cris.find_child("casca_e", true, false) as Node3D
	_folha_d = _cris.find_child("casca_d", true, false) as Node3D
	_brilho = com_shader(SH + "molde.gdshader", {"contorno": load(TX + "campo_molde.png")}) as ShaderMaterial
	for mi: MeshInstance3D in _cris.find_children("miolo*", "MeshInstance3D", true, false):
		mi.material_override = _brilho
	_fios_m = ImmediateMesh.new()                     # fios de casulo entre as cascas e o corpo
	var fm := MeshInstance3D.new()
	fm.mesh = _fios_m
	fm.material_override = liso(Color("2a1408"), 0.28, 0.0, 0.0)
	fm.custom_aabb = AABB(Vector3(-2, 0, -2), Vector3(4, 4, 4))
	_folha_e.get_parent().add_child(fm)
	_luz_c = luz(Vector3(0, H + 1.55, 0.12), Color("ffb65a"), 0.0, 9.0, true)
	_luz_c.light_cull_mask &= ~(1 << 14)                 # a parede de dentro fica no escuro: quem brilha é o miolo
	for mi: MeshInstance3D in _cris.find_children("corpo*", "MeshInstance3D", true, false):
		mi.layers = 1 << 14
	var cm := CylinderMesh.new()                         # chão de dentro
	cm.top_radius = 0.53
	cm.bottom_radius = 0.53
	cm.height = 0.03
	var fd := MeshInstance3D.new()
	fd.mesh = cm
	fd.material_override = liso(Color("1c0c04"), 0.35)
	fd.position = Vector3(0, 0.53, -0.10)
	fm.get_parent().add_child(fd)
	_caixinha = som3d("caixinha_dorme", Vector3(0, H + 1.4, 0.6), -15.0, 9.0, true, true)
	alvo_foto("foto_campo", Vector3(0, H + 1.8, 1.55), 34.0, func() -> bool: return _estado == "pergunta", _maculada, false)
	for k in 3:
		var p := no_chao(PLACAS[k][0])
		var yaw: float = PLACAS[k][1]
		modelo("f02_placa_morro", p, yaw, {"bruto": true, "colide": ""})
		bloqueio(Vector3(0.5, 1.1, 0.16), p + Vector3(0, 0.5, 0), Vector3(0, yaw, 0))
		var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -deg_to_rad(14.0))
		var q := QuadMesh.new()
		q.size = Vector2(0.472, 0.216)
		malha(q, Transform3D(b, p + Vector3(0, 0.86, 0) + Basis(Vector3.UP, yaw) * Vector3(0, 0, 0.042) + b.z * 0.0068), imagem(TX + "campo_placa_%d.jpg" % k)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pl := [["PLACA — CARLITO", [["Carlito.", 1.6], ["A grama morreu num quadradinho, do tamanho de uma câmera.", 3.2], ["Então foi daqui.", 2.0]]],
		["PLACA — ORIBELA", [["Oribela.", 1.8], ["Essa tá limpa. Alguém passou pano.", 2.6]]], ["PLACA — KALI", [["Kali.", 1.6], ["Ainda tem o plástico.", 2.2]]]]
	for k in 3:
		interagir(no_chao(PLACAS[k][0], 0.8), Vector3(0.62, 0.9, 0.5), pl[k][0], func() -> void:
			if _estado in ["", "pergunta"]:
				main.falas(pl[k][1]))
	var flor := no_chao(PLACAS[1][0] + Vector2(0.30, 0.16))                        # um narciso, só um, só na dela
	modelo("f02_flor_1", flor, 0.6, {"colide": "", "alt": 0.34})
	_cine = Camera3D.new()
	_cine.far = 1800.0
	_cine.near = 0.03
	add_child(_cine)
	_ela = Fita02Atriz.criar("oribela", {"pele": Color(0.98, 0.93, 0.94), "roupa": Color(0.84, 0.82, 0.85)})      # sol de verdade: a pele pede menos claro, o preto dela continua preto
	add_child(_ela)
	_ela.sem_camera()
	_ela.pele.set_shader_parameter("macia", 0.55)
	_ela.pele.set_shader_parameter("franja_leve", 0.55)
	_ela.pele.set_shader_parameter("tinta", Color(0.90, 0.79, 0.82))      # o verde do campo sobe no rosto: a pele devolve
	_ela.chao = no_chao
	_ela.pisou.connect(_passo_dela)
	_ela.visible = false


func _borboletas() -> void:
	for q: Array in [["clara", Vector2(3.0, 44.0), 5.0, 0.0], ["clara", Vector2(-6.0, 27.0), 7.0, 2.1], ["clara", Vector2(5.0, 13.0), 4.0, 4.0], ["preta", Vector2(0, 0), 0.0, 1.0]]:
		var n := Node3D.new()
		add_child(n)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var w := 0.046 if q[0] == "clara" else 0.058
		for s: float in [-1.0, 1.0]:
			for v: Vector2 in [Vector2(0, 0), Vector2(0, 1), Vector2(0.5, 0), Vector2(0.5, 0), Vector2(0, 1), Vector2(0.5, 1), Vector2(0.5, 0), Vector2(0.5, 1), Vector2(1, 0), Vector2(1, 0), Vector2(0.5, 1), Vector2(1, 1)]:
				st.set_uv(v)
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(s * v.x * w, 0, (v.y - 0.5) * w * 1.05))
		var asa := MeshInstance3D.new()
		asa.mesh = st.commit()
		asa.material_override = com_shader(SH + "borboleta.gdshader", {"asa": load(TX + "campo_borboleta_%s.png" % q[0]), "fase": q[3] * 3.0, "bate": 26.0 if q[0] == "clara" else 15.0})
		asa.custom_aabb = AABB(Vector3.ONE * -0.1, Vector3.ONE * 0.2)
		n.add_child(asa)
		_bicho(n, w, q[0] == "preta")
		n.visible = q[0] == "clara"
		_borbs.append([n, q[1], q[2], q[3], asa.material_override])


## Corpo da borboleta: cabeça, tórax peludo, abdome em anéis, antenas e as seis pernas.
func _bicho(n: Node3D, w: float, preta: bool) -> void:
	var pelo := liso(Color("15110e") if preta else Color("4a443c"), 0.95)
	var anel := liso(Color("a87c2c") if preta else Color("8a8272"), 0.6)
	var peca_ := func(me: Mesh, em: Vector3, esc: Vector3, giro: Vector3, m: Material) -> void:
		var mi := MeshInstance3D.new()
		mi.mesh = me
		mi.position = em * w
		mi.scale = esc * w
		mi.rotation = giro
		mi.material_override = m
		n.add_child(mi)
	var bola := SphereMesh.new()                       # diâmetro 1
	bola.radial_segments = 20
	bola.rings = 10
	var haste := CylinderMesh.new()
	haste.top_radius = 0.5
	haste.bottom_radius = 0.5
	haste.height = 1.0
	haste.radial_segments = 6
	peca_.call(bola, Vector3(0, 0, 0.30), Vector3(0.085, 0.080, 0.085), Vector3.ZERO, pelo)
	peca_.call(bola, Vector3(0, 0, 0.16), Vector3(0.120, 0.115, 0.230), Vector3.ZERO, pelo)
	for i in 7:
		var k := i / 6.0
		var d := lerpf(0.092, 0.040, k * k)
		peca_.call(bola, Vector3(0, -0.010 * sin(k * PI), 0.02 - 0.44 * k), Vector3(d, d, 0.098), Vector3.ZERO, anel if i % 2 == 1 else pelo)
	for l: float in [-1.0, 1.0]:
		peca_.call(bola, Vector3(l * 0.034, 0.010, 0.325), Vector3(0.042, 0.046, 0.046), Vector3.ZERO, liso(Color("5a0c0c") if preta else Color("1a1614"), 0.15))
		peca_.call(haste, Vector3(l * 0.115, 0.04, 0.47), Vector3(0.008, 0.34, 0.008), Vector3(PI * 0.5 - 0.15, 0, -l * 0.50), pelo)
		peca_.call(bola, Vector3(l * 0.195, 0.065, 0.618), Vector3(0.024, 0.024, 0.044), Vector3(0, l * 0.5, 0), pelo)
		for i in 3:
			var z := 0.22 - i * 0.07
			var ab := l * (0.95 + 0.35 * i)
			peca_.call(haste, Vector3(l * 0.115, -0.055, z + 0.05 - i * 0.05), Vector3(0.011, 0.20, 0.011), Vector3(0, 0, ab), pelo)
			peca_.call(haste, Vector3(l * 0.235, -0.085, z + 0.09 - i * 0.10), Vector3(0.008, 0.16, 0.008), Vector3(0.5 - i * 0.5, 0, l * 0.75), pelo)


# ================================================================= a sala do outro lado da tela
func _sala_da_eris() -> void:
	var o := Vector3(0, -140, 0)
	var por_ := func(tam: Vector3, em: Vector3, m: Material, giro := Vector3.ZERO) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = tam
		mi.mesh = bm
		mi.material_override = m
		mi.layers = LAMA
		mi.position = o + em
		mi.rotation = giro
		add_child(mi)
		return mi
	var par := pbr("painted_plaster_wall", 1.6, Color("5a626c"))
	por_.call(Vector3(6, 3.2, 0.1), Vector3(0, 1.6, -3.3), par)
	por_.call(Vector3(0.1, 3.2, 5), Vector3(-2.6, 1.6, -1.2), par)
	por_.call(Vector3(0.1, 3.2, 5), Vector3(2.6, 1.6, -1.2), par)
	por_.call(Vector3(6, 0.1, 5), Vector3(0, 2.75, -1.2), par)
	por_.call(Vector3(2.4, 0.05, 0.80), Vector3(0, 0.74, -0.22), pbr("dark_wood", 1.2, Color("8a7058")))
	por_.call(Vector3(0.52, 0.62, 0.07), Vector3(0.02, 0.96, -1.22), liso(Color("16171b"), 0.8))      # encosto
	por_.call(Vector3(0.022, 2.1, 0.12), Vector3(1.62, 1.05, -3.24), liso(Color("ffb870"), 0.9, 0.0, 0.18))      # fresta da porta
	por_.call(Vector3(0.9, 2.1, 0.05), Vector3(2.10, 1.05, -3.22), liso(Color("2a2c30"), 0.7))
	var g := RandomNumberGenerator.new()                              # estante de fitas
	g.seed = 9
	var caps := [liso(Color("0d0e10"), 0.5), liso(Color("1a1c22"), 0.5), liso(Color("2a1a1a"), 0.5)]
	var etq := liso(Color("b8b0a0"), 0.9)
	for l in 5:
		por_.call(Vector3(1.9, 0.03, 0.30), Vector3(-1.35, 0.55 + l * 0.42, -3.08), liso(Color("3a3630"), 0.8))
		var x := -2.25
		while x < -0.46:
			var w := g.randf_range(0.026, 0.032)
			if g.randf() < 0.86:
				var ti := g.randf_range(-0.06, 0.06) if g.randf() < 0.2 else 0.0
				por_.call(Vector3(w * 0.94, 0.19, 0.105), Vector3(x, 0.665 + l * 0.42, -3.02), caps[g.randi() % 3], Vector3(0, 0, ti))
				if g.randf() < 0.7:
					por_.call(Vector3(w * 0.70, 0.12, 0.002), Vector3(x, 0.672 + l * 0.42, -2.966), etq, Vector3(0, 0, ti))
			x += w
	_eris = Fita02Atriz.criar("eris")
	_eris.position = o + Vector3(0.0, -0.545, -0.92)
	add_child(_eris)
	for mi: VisualInstance3D in _eris.find_children("*", "VisualInstance3D", true, false):
		mi.layers = LAMA
	if _eris.pele != null:
		_eris.pele.set_shader_parameter("macia", 0.30)
	_eris.pisca_cada = Vector2(3.0, 6.5)
	_eris.process_mode = Node.PROCESS_MODE_DISABLED      # só vive quando a tela apaga
	_luz_tela = SpotLight3D.new()
	add_child(_luz_tela)
	_luz_tela.position = o + Vector3(0.10, 0.80, -0.06)
	_luz_tela.rotation_degrees.x = 22.0                                 # a tela fica mais baixa que o rosto
	_luz_tela.light_color = Color("c4d4f0")
	_luz_tela.light_energy = 0.75
	_luz_tela.spot_range = 5.0
	_luz_tela.spot_angle = 58.0
	_luz_tela.shadow_enabled = true
	_luz_tela.light_cull_mask = LAMA
	_luz_tela.layers = LAMA                           # a câmera da sala só enxerga luz desta camada
	var fr := OmniLight3D.new()
	add_child(fr)
	fr.position = o + Vector3(1.45, 1.5, -2.7)
	fr.light_color = Color("ffc88a")
	fr.light_energy = 0.9
	fr.omni_range = 3.4
	fr.light_cull_mask = LAMA
	fr.layers = LAMA
	for q: Array in [[Vector3(0.75, 1.75, -1.75), Color("ffb070"), 1.3], [Vector3(-0.85, 1.95, -1.70), Color("8ab0ff"), 0.8]]:      # recortam cabelo e ombro
		var rl := OmniLight3D.new()
		add_child(rl)
		rl.position = o + q[0]
		rl.light_color = q[1]
		rl.light_energy = q[2]
		rl.omni_range = 1.7
		rl.light_cull_mask = LAMA
		rl.layers = LAMA
	_sv = SubViewport.new()
	_sv.size = Vector2i(1280, 720)
	_sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_sv.msaa_3d = Viewport.MSAA_4X
	add_child(_sv)
	var cam := Camera3D.new()
	cam.cull_mask = LAMA
	cam.fov = 46.0
	cam.near = 0.05
	cam.far = 12.0
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color.BLACK
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color("6a7a9a")
	en.ambient_light_energy = 0.10
	en.tonemap_mode = Environment.TONE_MAPPER_ACES
	cam.environment = en
	_sv.add_child(cam)
	cam.position = o + Vector3(0, 1.16, 0.10)
	cam.rotation_degrees = Vector3(-1.5, 0, 0)
	cam.current = true


# ================================================================= ambiente: céu de verdade
func ambiente(env: Environment) -> void:
	var ceu := Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = load(SH + "ceu_sonho.gdshader")
	ceu.sky_material = sm
	ceu.radiance_size = Sky.RADIANCE_SIZE_128
	env.background_mode = Environment.BG_SKY
	env.sky = ceu
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.glow_enabled = true
	env.glow_intensity = 0.30
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.3
	env.adjustment_contrast = 1.02
	env.adjustment_saturation = 1.12
	env.ssao_enabled = false
	env.volumetric_fog_enabled = false
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.62, 0.86, 0.97)
	env.fog_light_energy = 1.0
	env.fog_density = 0.0011
	env.fog_sky_affect = 0.0
	env.fog_aerial_perspective = 0.55


func ao_entrar() -> void:
	main.vinheta(0.0)
	main.base_ambiente(1.0, 1.0)
	main.fill_luz(0.0)
	main.player.camera.far = 1800.0
	main.objetivo("")
	main.save.d["poses"] = 1                       # dez no álbum, uma no rolo
	main.foto.mostrar_poses(1)
	_guardar_fita()
	_estado = ""
	if not main.robo:
		await main.esperar(3.2)
		if _estado == "" and main.andar == self:
			main.falas([["Esse não é pintado.", 2.6], ["A nuvem andou.", 2.2]])


func _guardar_fita() -> void:
	if main.vhs != null and main.vhs.mat != null and _fita.is_empty():
		for k: String in ["grain", "scanlines", "vignette", "chroma_px", "wobble_px", "head_switch_h"]:
			_fita[k] = float(main.vhs.mat.get_shader_parameter(k)) if main.vhs.mat.get_shader_parameter(k) != null else 0.0
	_osd.clear()
	for k: String in ["_rec_text", "_rec_dot", "_timecode", "_battery", "_date", "_floor", "_archive", "_objective"]:
		var c: Variant = main.hud.get(k)
		if c is CanvasItem:
			_osd.append(c)


## 1 = a imagem é da fita; 0 = é o olho dela.
func _forca_fita(k: float) -> void:
	var v := get_viewport()
	if _escala == 0.0:
		_escala = v.scaling_3d_scale
	var qp := int(Game.get_setting("quality_preset", 2))
	var limpa := k < 0.5
	var e := (1.0 if qp != 0 else 0.8) if limpa else _escala
	if not is_equal_approx(v.scaling_3d_scale, e):
		v.scaling_3d_scale = e
		v.msaa_3d = Viewport.MSAA_4X if limpa and (qp >= 2 or qp < 0) else (Viewport.MSAA_2X if limpa and qp == 1 else Viewport.MSAA_DISABLED)
	for n: String in _fita:
		main.vhs.mat.set_shader_parameter(n, _fita[n] * k)
	for c in _osd:
		if is_instance_valid(c):
			c.modulate.a = k


func ao_renascer() -> void:
	pass


func _exit_tree() -> void:
	if _escala > 0.0:
		get_viewport().scaling_3d_scale = _escala
		get_viewport().msaa_3d = int(Game.get_setting("msaa_3d", 0)) as Viewport.MSAA


# ================================================================= a caminhada
func _process(delta: float) -> void:
	_t += delta
	_vento = move_toward(_vento, _vento_alvo, delta * 0.45)
	for m in _do_vento:
		m.set_shader_parameter("vento", _vento)
	# ela respira: a fenda abre dois graus e a luz escapa
	var resp := 0.5 + 0.5 * sin(_t * 0.9)
	var ab := 0.0 if _apagada else maxf(_abre, 0.012 + 0.020 * resp)
	if _folha_e != null:
		_folhas(ab)
	_luz_c.light_energy = 0.0 if _apagada else 0.4 + 0.6 * resp + _abre * 1.5
	_brilho.set_shader_parameter("luz", 0.0 if _apagada else (1.15 + 0.65 * resp) * _miolo)
	_brilho.set_shader_parameter("aberta", _abre)
	for q: Array in _borbs:
		var n: Node3D = q[0]
		if not n.visible or q[2] <= 0.0:
			continue
		var a := _t * 0.42 + float(q[3]) * 2.0
		var c: Vector2 = q[1]
		var p2 := c + Vector2(cos(a) + 0.4 * sin(a * 2.3), sin(a * 0.8) + 0.3 * cos(a * 1.9)) * float(q[2])
		var p := no_chao(p2, 0.75 + 0.35 * sin(a * 3.1) + 0.10 * sin(_t * 5.0 + float(q[3])))
		var v := p - n.position
		if v.length() > 0.0005:
			n.rotation.y = lerp_angle(n.rotation.y, atan2(v.x, v.z), minf(1.0, delta * 4.0))
		n.position = p
	if _estado == "final":
		_ct += delta
		_ela.vento = Vector3(0.9, 0.0, -0.35) * _vento
		if _na_mao:
			_da_mao(delta)
		if _ouro != null:                            # o rebate fica sempre na frente do rosto, vindo de baixo
			var r := _ela.osso("cabeca")
			var f := _ela.frente_do_rosto()
			_ouro.global_position = r + f * 0.75 + (_cine.global_position - r).normalized() * 0.25 + Vector3(0, -0.45, 0)
			_ouro.light_energy = move_toward(_ouro.light_energy, _rebate, delta * 1.4)
	if main == null or main.player == null or main.andar != self or _estado in ["final", "fala"]:
		return
	var pe := Vector2(main.player.global_position.x, main.player.global_position.z)
	var d := pe.length()
	_limpo = maxf(_limpo, smoothstep(58.0, 14.0, d))
	_forca_fita(1.0 - _limpo)
	if _estado != "" or main.robo and _disse.has("espera"):
		return
	if d < 43.0 and not _disse.has("pose"):
		_disse["pose"] = true
		main.falas([["Dez fotos no álbum. Sobrou uma pose.", 3.0]])
	elif d < 21.0 and not _disse.has("parquinho"):
		_disse["parquinho"] = true
		main.falas([["Aí era pra ter um parquinho.", 2.6]])
	elif d > R - 1.6 and not _disse.has("limite") and pe.distance_to(ALC) > 9.0:
		_disse["limite"] = true
		main.falas([["Dá pra ver longe.", 1.8], ["Não dá pra ir.", 2.0]])
	elif d < 5.6 and main.livre():
		_perguntar()


## As cascas giram na própria dobradiça (não no centro do casulo) e puxam os fios atrás.
func _folhas(ab: float) -> void:
	for q: Array in [[_folha_e, -1.0], [_folha_d, 1.0]]:
		var n: Node3D = q[0]
		var l: float = q[1]
		var b := Basis(Vector3.UP, l * ab * 1.62) * Basis(Vector3.BACK, -l * ab * 0.10)
		var p := Vector3(l * 0.655, 0.45, 0.46)
		n.transform = Transform3D(b, p + b * (Vector3(l * 0.74, 0, 0.20) - p))
	if is_equal_approx(ab, _fios_de) or absf(ab - _fios_de) < 0.002 and ab < 0.05:
		return
	_fios_de = ab
	_fios_m.clear_surfaces()
	if ab < 0.02:
		return
	_fios_m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var g := RandomNumberGenerator.new()
	g.seed = 31
	for q: Array in [[_folha_e, -1.0], [_folha_d, 1.0]]:       # dobradiça: esticam e ficam
		for i in 15:
			var y := lerpf(0.62, 2.62, (i + g.randf_range(-0.3, 0.3)) / 14.0)
			var k := absf(y - 1.68) / 1.24
			var xd := 0.075 + 0.42 * pow(k, 2.4)                   # borda da casca nessa altura, a partir do eixo dela
			var a := Vector3(q[1] * (0.74 - xd), y + g.randf_range(-0.05, 0.05), 0.24 + 0.06 * sin(y))
			var c := Vector3(-q[1] * lerpf(xd, 0.80, g.randf_range(0.10, 0.55)), y, lerpf(0.30, 0.44, g.randf()))
			_fio_c(a, (q[0] as Node3D).transform * c, g.randf_range(0.004, 0.012), 0.10)
	for i in 13:                                               # fenda: esticam e arrebentam
		var y := lerpf(0.75, 2.50, (i + g.randf_range(-0.3, 0.3)) / 12.0)
		var a := _folha_e.transform * Vector3(0.78, y, 0.45)
		var b := _folha_d.transform * Vector3(-0.78, y + g.randf_range(-0.10, 0.10), 0.45)
		var rompe := g.randf_range(0.10, 0.30)
		var grosso := g.randf_range(0.003, 0.009)
		if ab < rompe:
			_fio_c(a, b, grosso * (1.0 - 0.6 * ab / rompe), 0.04)
		else:
			var solto := clampf(1.0 - (ab - rompe) * 5.0, 0.35, 1.0)
			for w: Array in [[a, b], [b, a]]:
				_fio_c(w[0], (w[0] as Vector3).lerp(w[1], 0.10 * solto) + Vector3(0, -0.16 - 0.10 * (1.0 - solto), 0.02), grosso * 0.8, 0.02)
	_fios_m.surface_end()


func _fio_c(a: Vector3, b: Vector3, raio: float, cai: float) -> void:
	const N := 7
	var eixo := (b - a).normalized()
	var u := eixo.cross(Vector3(0.3, 0.2, 1.0)).normalized()
	var v := eixo.cross(u)
	var barriga := a.distance_to(b) * cai
	var an: Array[Vector3] = []
	for i in N + 1:
		var k := float(i) / N
		var c := a.lerp(b, k) + Vector3(0, -barriga * 4.0 * k * (1.0 - k), 0)
		var r := raio * (1.0 - 0.68 * sin(k * PI))
		for j in 4:
			an.append(c)
			an.append((u * cos(j * TAU / 4.0) + v * sin(j * TAU / 4.0)) * r)
	for i in N:
		for j in 4:
			var j2 := (j + 1) % 4
			for w: int in [i * 4 + j, (i + 1) * 4 + j, i * 4 + j2, i * 4 + j2, (i + 1) * 4 + j, (i + 1) * 4 + j2]:
				_fios_m.surface_set_normal(an[w * 2 + 1].normalized())
				_fios_m.surface_add_vertex(an[w * 2] + an[w * 2 + 1])


func _perguntar() -> void:
	_estado = "fala"
	_vento_alvo = 0.0                                # o vento para
	main.ambiencia("", 0.0)
	await main.esperar(2.6)
	main.tocar("voz_4", -7.0, 0.94)
	main.legenda("O que você gostaria de se tornar agora, Oribela?", 4.6, "VOZ")
	await main.esperar(4.9)
	main.legenda("Dessa vez nem telefone tem.", 2.6)
	await main.esperar(2.9)
	if _estado != "fala":
		return
	_estado = "pergunta"
	main.dica(["CLIQUE", "a última pose é dela", Game.key_label("interact", "E"), "a última pose é minha"], 9000.0)


## A câmera pergunta aqui antes de gastar filme.
func pode_foto() -> bool:
	if _estado == "pergunta":
		var c: Camera3D = main.player.camera
		var v := _cris.global_position + Vector3(0, 1.8, 0) - c.global_position
		if (-c.global_basis.z).angle_to(v) < deg_to_rad(16.0):
			return true
		main.legenda("Não disso.", 1.6)
	elif _estado == "":
		main.legenda("Não. É a última.", 2.0)
	return false


func _unhandled_input(ev: InputEvent) -> void:
	if _estado == "pergunta" and ev.is_action_pressed("interact") and not ev.is_echo() and main.livre() and str(main.player.current_prompt) == "":
		get_viewport().set_input_as_handled()
		_sozinha()


# ================================================================= os finais
func _comecar_final(id: String) -> void:
	_estado = "final"
	_ct = 0.0
	main.save.d["final"] = id
	main.marcar("escolha", "entrar" if id == "maculada" else "recusar")
	main.trocando = true
	main.player.set_travel_lock(true)
	main.player.set_cinematic(true)
	if main._dica != null and is_instance_valid(main._dica):
		main._dica.queue_free()
	main.gravar()
	create_tween().tween_property(_caixinha, "volume_db", -60.0, 1.2)
	main.trilha.cena("mus_campo")                    # a canção inteira. Em Maculada ela chega ao fim; em Sozinha a fita acaba antes


func _camera(em: Vector3, olhar: Vector3, tomba := 0.0, fov := 56.0, seg := 0.0) -> void:
	var b := Basis.looking_at(olhar - em) * Basis(Vector3.BACK, deg_to_rad(tomba))
	if seg <= 0.0:
		_cine.global_transform = Transform3D(b, em)
		_cine.fov = fov
	else:
		if not _cine.current:
			_cine.global_transform = main.player.camera.global_transform
			_cine.fov = main.player.camera.fov
		var de := _cine.global_transform
		var f0 := _cine.fov
		var tw := create_tween()
		tw.tween_method(func(k: float) -> void:
			_cine.global_transform = Transform3D(Basis(de.basis.get_rotation_quaternion().slerp(b.get_rotation_quaternion(), k)), de.origin.lerp(em, k))
			_cine.fov = lerpf(f0, fov, k), 0.0, 1.0, seg).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cine.current = true


## Câmera largada na grama: fio desfocado na frente, imagem de fita outra vez.
func _no_gramado(p: Vector2, olhar: Vector3, tomba: float, fov: float, seg: float) -> void:
	_camera(no_chao(p, 0.15), olhar, tomba, fov, seg)
	var at := CameraAttributesPractical.new()
	at.dof_blur_near_enabled = true
	at.dof_blur_near_distance = 1.5
	at.dof_blur_near_transition = 1.1
	at.dof_blur_amount = 0.07
	_cine.attributes = at


# ----------------------------------------------------------------- direção
## Espera a música chegar neste segundo. A cena é casada com ela: violoncelo aos 20, violino aos 40, último acorde aos 80.
func _aos(seg: float) -> void:
	while _ct < seg and is_inside_tree():
		await get_tree().process_frame


func _passo_dela(_pe: String) -> void:
	var d := _ela.global_position.distance_to(_cine.global_position)
	main.tocar("passo_mato_%d" % randi_range(1, 4), -11.0 - 1.1 * d, randf_range(0.94, 1.05))


## A lente é um ponto do esqueleto: a imagem balança porque o braço dela balança. Quem segura procura o próprio rosto.
func _da_mao(delta := 0.0) -> void:
	var o := _ela.osso("lente")
	var r := _ela.osso("cabeca") + Vector3(0, 0.035, 0) + _ela.global_basis.z * 0.05
	var th := tan(deg_to_rad(_mao_fov) * 0.5)
	var tela := get_viewport().get_visible_rect().size
	var q := Vector3(_quadro.x * th * tela.x / tela.y, _quadro.y * th, -1.0).normalized()
	var b := Basis.looking_at(r - o).get_rotation_quaternion() * Quaternion(Vector3(0, 0, -1), q).inverse()
	_mao_mira = b if delta <= 0.0 else _mao_mira.slerp(b, 1.0 - exp(-delta * 6.0))
	var tr := Vector3(sin(_t * 1.3 + 2.0) + 0.5 * sin(_t * 2.9), sin(_t * 1.7) + 0.6 * sin(_t * 3.1 + 1.0), 0.0) * 0.006
	_cine.global_transform = Transform3D(Basis(_mao_mira) * Basis.from_euler(tr) * Basis(Vector3.BACK, deg_to_rad(_mao_tomba + 0.9 * sin(_t * 0.9))), o)
	_cine.fov = _mao_fov


## Ninguém encosta na câmera e o zoom anda: motorzinho, barra na tela. olhar: ponto do mundo, ou função que dá o ponto (a lente segue).
func _zoom_sozinho(olhar: Variant, fov: float, seg: float) -> void:
	main.tocar("zoom_motor", -15.0, clampf(3.2 / seg, 0.8, 1.25))
	_zoom_id += 1
	var eu := _zoom_id
	var f0 := _cine.fov
	var q0 := _cine.global_transform.basis.get_rotation_quaternion()
	if _osd_zoom == null:
		_osd_zoom = Label.new()
		_osd_zoom.add_theme_font_override("font", load("res://assets/fonts/VCR_OSD_MONO_1.001.ttf"))
		_osd_zoom.add_theme_font_size_override("font_size", 30)
		_osd_zoom.add_theme_color_override("font_color", Color("e8e4d8"))
		_osd_zoom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_osd_zoom.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		_osd_zoom.offset_top = 58.0
		main.hud.add_child(_osd_zoom)
	_osd_zoom.visible = true
	var k := 0.0
	while eu == _zoom_id and is_inside_tree() and (k < 1.0 or olhar is Callable):
		var d := get_process_delta_time()
		k = minf(1.0, k + d / seg)
		var e := k * k * (3.0 - 2.0 * k)
		var p: Vector3 = (olhar as Callable).call() if olhar is Callable else olhar
		var ate := (Basis.looking_at(p - _cine.global_position) * Basis(Vector3.BACK, deg_to_rad(-1.5))).get_rotation_quaternion()
		var atual := _cine.global_transform.basis.get_rotation_quaternion()
		_cine.global_transform.basis = Basis(q0.slerp(ate, e) if k < 1.0 else atual.slerp(ate, 1.0 - exp(-d * 1.6)))
		_cine.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(f0) * 0.5) * pow(tan(deg_to_rad(fov) * 0.5) / tan(deg_to_rad(f0) * 0.5), e)))
		var n := int(round(remap(clampf(_cine.fov, 5.0, 40.0), 40.0, 5.0, 0.0, 14.0)))
		_osd_zoom.text = "W " + "-".repeat(n) + "|" + "-".repeat(14 - n) + " T"
		_osd_zoom.visible = k < 1.0
		await get_tree().process_frame


## No rosto: sombra de mapa fino e leve (a franja não pode apagar os olhos) e o claro que volta do gramado.
func _luz_no_rosto(sim: bool, forca := 0.55) -> void:
	_sol_de_perto(sim)
	if _ouro == null:
		_exp0 = main.ambiente.tonemap_exposure
		_ouro = OmniLight3D.new()
		_ouro.light_color = Color("fff2e6")
		_ouro.omni_range = 2.6
		_ouro.light_specular = 0.0
		add_child(_ouro)
	_rebate = forca if sim else 0.0
	main.ambiente.tonemap_exposure = _exp0 * (0.80 if sim else 1.0)


## Tela preta com o nome do final, no meio, como cartela de fita.
func _cartao(nome: String) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 112                                    # por cima do véu preto
	add_child(cl)
	var cx := VBoxContainer.new()
	cx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cx.alignment = BoxContainer.ALIGNMENT_CENTER
	cx.add_theme_constant_override("separation", 14)
	cx.modulate.a = 0.0
	cl.add_child(cx)
	for q: Array in [["FITA 02  ·  ORIBELA NARCISO", 26, Color("8f8a80"), "SpecialElite-Regular"], [nome, 76, Color("ece6d8"), "SpecialElite-Regular"], ["FIM DO ARQUIVO", 24, Color("a8382c"), "SpecialElite-Regular"]]:
		var l := Label.new()
		l.text = q[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", load("res://assets/fonts/%s.ttf" % q[3]))
		l.add_theme_font_size_override("font_size", q[1])
		l.add_theme_color_override("font_color", q[2])
		cx.add_child(l)
	create_tween().tween_property(cx, "modulate:a", 1.0, 1.2)
	await main.esperar(6.0)
	var resto := 0.0
	while main.trilha.em_cena() and resto < 16.0 and not main.pressa:      # o último acorde toca em cima do cartão
		await main.esperar(0.25)
		resto += 0.25
	create_tween().tween_property(cx, "modulate:a", 0.0, 1.0)
	await main.esperar(1.3)
	cl.queue_free()
	_fim_da_fita()


func _fim_da_fita() -> void:
	main.gravar()
	_acabou = true
	if main.robo or main.save.d.get("_sem_disco", false):
		print("[FIM] ", main.save.d["final"])
		return
	main.sair()


## A última pose é dela: vira a câmera, se despede, larga na grama e entra.
## Do chão em diante é uma tomada só. Ninguém está filmando, e mesmo assim o zoom anda.
func _maculada() -> void:
	if _estado == "final":
		return
	_comecar_final("maculada")
	if main.foto.ultima != null:
		main.foto._guardar("foto_campo")
	await _aos(3.4)
	main.legenda("Pronto. Acabou o filme.", 2.4)
	await _aos(6.0)
	# --- a câmera vira para ela
	var a := Vector2(-0.35, 6.1)
	var a2 := Vector2(0.10, 3.55)
	var b := Vector2(0.38, 2.65)
	var c := Vector2(0.0, 1.0)
	_ela.position = no_chao(a)
	_ela.rotation.y = 0.0
	_ela.visible = true
	_ela.humor("triste_1", "triste_1", 0.01)
	_ela.fazer("selfie", 0.0)
	_na_mao = true
	_da_mao()
	_cine.current = true
	_forca_fita(1.0)                                 # daqui em diante só a câmera está vendo
	_luz_no_rosto(true)
	main.vhs.pulse("tracking")
	main.tocar("pano_mexe", -14.0)
	await _aos(7.4)
	_ela.humor("triste", "triste", 1.4)
	await _aos(8.7)
	main.tocar("suspiro", -13.0)
	await _aos(9.2)
	main.tocar("pano_mexe", -12.0, 0.9)
	_ela.fazer("selfie_agacha", 0.25)
	await _aos(11.8)
	_ela.fazer("agachada", 0.2)
	await _aos(13.2)
	_ela.fazer("agachada_baixa", 0.2)
	_ela.humor("baixo", "", 0.8)                     # não aguenta olhar para a lente
	await _aos(15.2)
	_ela.fazer("larga", 0.0)
	await _aos(16.1)
	# --- no chão: a lente assenta e fica
	_na_mao = false
	main.tocar("passo_mato_2", -8.0, 0.8)
	main.vhs.pulse("tracking")
	_assenta(Vector3(0.45, H + 1.30, 0.0), -3.5, 37.0)
	await _aos(16.7)
	main.tocar("pano_mexe", -14.0)
	_ela.fazer("levanta", 0.0)
	_ela.humor("triste", "triste", 1.0)
	await _aos(18.4)
	await _aos(18.8)
	_ela.recua(a2)                                   # anda de costas até caber no quadro, como quem confere a imagem
	await _ela.chegou
	_ela.fazer("maos_vazias", 0.4)                   # filma sem câmera. O dedo ainda aperta o botão
	_zoom_sozinho(func() -> Vector3: return _ela.osso("peito") + Vector3(0, 0.02, 0), 17.0, 3.4)
	await _ela.espera(2.1)
	main.tocar("dedo_seco", -14.0)
	await _ela.espera(1.4)
	_ela.humor("baixo", "triste", 0.7)
	await _ela.espera(2.7)
	_ela.fazer("vira_180", 0.2)
	_zoom_sozinho(Vector3(0.45, H + 1.45, 0.0), 34.0, 3.0)
	_luz_no_rosto(false)
	await _ela.espera(1.8)
	_ela.humor("triste_1", "neutro", 1.0)
	_ela.anda(b, "andar_triste", -1.0, PI)
	await _ela.chegou
	_ela.fazer("suspira", 0.45)
	await _aos(34.6)
	main.tocar("suspiro", -16.0, 1.04)
	await _aos(35.4)
	main.legenda("Cheira a pão.", 3.0)               # o domingo da mãe: é para lá que ela quer voltar
	await _aos(37.6)
	_ela.fazer("parado_triste", 0.6)
	_vento_alvo = 0.35
	_zoom_sozinho(Vector3(0.22, H + 1.72, 0.0), 25.0, 7.0)
	# --- o violino: a Crisálida abre
	await _aos(40.2)
	main.tocar("cris_abre", -2.0)
	main.tremer(0.25, 2.4)
	create_tween().tween_property(self, "_abre", 1.0, 3.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _aos(41.0)
	_ela.fazer("protege", 0.25)
	main.tocar("passo_mato_4", -13.0)
	_ela.humor("susto", "susto", 0.25)
	await _aos(43.2)
	_ela.humor("triste_1", "triste_1", 1.6)
	await _aos(45.6)
	_ela.fazer("olha_luz", 0.35)
	_ela.humor("chora", "triste", 1.8)
	await _aos(47.6)
	# --- olha para trás, para quem ficou com a fita
	_ela.fazer("olha_tras", 0.35)
	await _aos(48.3)
	_zoom_sozinho(func() -> Vector3: return _ela.osso("cabeca") + Vector3(0, 0.0, 0), 6.0, 2.4)
	_luz_no_rosto(true, 1.3)
	await _aos(48.9)
	_ela.olha(_cine.global_position + Vector3(0, 0.40, 0), 1.0, 0.9)
	_ela.lagrima(2.6)
	await _aos(51.4)
	_ela.piscar(0.10)
	_ela.humor("", "chora", 0.8)
	await _aos(52.9)
	_ela.solta_olhar(1.0)
	_ela.humor("triste", "triste", 0.8)
	_zoom_sozinho(Vector3(0.25, H + 1.55, 0.0), 32.0, 2.0)
	await _aos(54.8)
	_luz_no_rosto(false)
	_ela.anda(c, "andar_triste", -1.0, PI)
	await _ela.chegou
	create_tween().tween_property(_luz_c, "position", Vector3(0.0, H + 2.62, 0.70), 3.0)      # a luz desce no rosto de quem entra
	_ela.fazer("sobe", 0.30)
	await _ela.espera(0.95)
	main.tocar("casca_range", -8.0)
	await _ela.espera(1.15)
	main.tocar("bota_casca", -7.0)
	await _ela.espera(1.70)
	main.tocar("bota_casca", -9.0, 0.92)
	await _ela.espera(1.05)
	_ela.fazer("vira_dentro", 0.0)
	_ela.humor("triste", "triste_1", 1.0)
	main.tocar("casca_range", -13.0, 1.2)
	await _ela.espera(2.0)
	_zoom_sozinho(func() -> Vector3: return _ela.osso("cabeca") + Vector3(0, -0.07, 0), 6.2, 3.6)
	_luz_no_rosto(true, 1.7)
	create_tween().tween_property(self, "_miolo", 0.42, 3.6)
	await _ela.espera(1.4)
	_ela.fazer("abraca", 0.0)
	_ela.humor("chora", "chora", 1.4)
	_ela.sem_lagrima()
	_ela.lagrima(3.6)
	await _ela.espera(1.3)
	main.tocar("soluco", -15.0)
	_ela.fazer("encaixa", 0.35)                      # solta o braço. A forma já era a dela
	await _ela.espera(2.0)
	_ela.olha(_cine.global_position, 0.85, 1.2)
	await _ela.espera(1.6)
	_ela.fazer("molde", 0.0)
	# --- fecha. Os olhos antes da casca
	main.tocar("cris_abre", -4.0, 0.80)
	create_tween().tween_property(self, "_abre", 0.0, 4.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await _ela.espera(1.1)
	_ela.solta_olhar(2.0)
	_ela.humor("", "triste", 1.4)
	_ela.fechar_olhos(1.2)
	await _ela.espera(3.5)
	_luz_no_rosto(false)
	_ela.visible = false
	_apagada = true
	main.tocar("disjuntor", -18.0, 0.7)
	_zoom_sozinho(Vector3(0.25, H + 1.50, 0.0), 34.0, 2.4)
	await _aos(76.6)
	main.tocar("voz_2", -9.0, 0.9)
	main.legenda("Vaga preenchida.", 2.8, "VOZ")
	# --- o último acorde: o campo sem ela e sem a Crisálida
	await _aos(80.4)
	main.vhs.pulse("burst")
	main.tocar("disjuntor", -14.0, 1.3)
	_cris.visible = false
	_vento_alvo = 0.7
	main.ambiencia("amb_campo", -16.0)
	await _aos(84.6)
	main.legenda("Obrigada, Carlito.", 3.4)
	await _aos(87.4)
	await _borboleta_na_lente()
	await main.escurecer(1.0, 0.05)
	main.ambiencia("", 0.0)
	await main.esperar(1.6)
	_cartao("Final: Maculada")


## A lente cai de lado, balança uma vez e para onde vai ficar.
func _assenta(olhar: Vector3, tomba: float, fov: float) -> void:
	var de := _cine.global_transform
	var em := no_chao(Vector2(de.origin.x, de.origin.z), 0.15)
	var b := (Basis.looking_at(olhar - em) * Basis(Vector3.BACK, deg_to_rad(tomba))).get_rotation_quaternion()
	var f0 := _cine.fov
	var at := CameraAttributesPractical.new()          # fio de grama desfocado na frente
	at.dof_blur_near_enabled = true
	at.dof_blur_near_distance = 1.1
	at.dof_blur_near_transition = 0.8
	at.dof_blur_amount = 0.07
	_cine.attributes = at
	create_tween().tween_method(func(k: float) -> void:
		var e := 1.0 - pow(1.0 - k, 3.0)
		var q := Quaternion(Vector3.BACK, deg_to_rad(5.5) * sin(k * 13.0) * exp(-k * 4.5))
		_cine.global_transform = Transform3D(Basis(de.basis.get_rotation_quaternion().slerp(b, e) * q), de.origin.lerp(em, e))
		_cine.fov = lerpf(f0, fov, e), 0.0, 1.0, 1.1)


## O que sai aprendeu a voar com o que entrou.
func _borboleta_na_lente() -> void:
	var bo: Node3D = _borbs[3][0]
	var m: ShaderMaterial = _borbs[3][4]
	bo.visible = true
	var ini := Vector3(0, H + 1.3, 0.2)
	var fim := _cine.global_position - _cine.global_basis.z * 0.094 + _cine.global_basis.y * 0.004 + _cine.global_basis.x * 0.012
	create_tween().tween_method(func(k: float) -> void:
		var e := k * k * (3.0 - 2.0 * k)
		var o := 1.0 - smoothstep(0.72, 1.0, k)
		var p := ini.lerp(fim, e) + Vector3(sin(k * 17.0) * 0.42, sin(k * 23.0) * 0.26 + sin(k * PI) * 0.45, 0) * o
		bo.look_at_from_position(p, p + (ini - fim).normalized() + Vector3(0.0, 0.001, 0.0))
		if k > 0.86:
			bo.global_basis = Basis(bo.global_basis.get_rotation_quaternion().slerp((_cine.global_basis * Basis(Vector3.BACK, 0.22) * Basis(Vector3.RIGHT, PI * 0.5)).get_rotation_quaternion(), smoothstep(0.86, 1.0, k)))
		m.set_shader_parameter("abre", 1.0), 0.0, 1.0, 5.6)
	await main.esperar(5.5)
	main.tocar("asas_lente", -4.0)
	m.set_shader_parameter("bate", 2.2)
	await main.esperar(1.7)


## A última pose é minha: vira a câmera, diz o nome, vai embora. O campo termina num vidro, e do outro lado tem alguém.
func _sozinha() -> void:
	if _estado == "final":
		return
	_comecar_final("sozinha")
	var pe := Vector2(main.player.global_position.x, main.player.global_position.z)
	var fora := pe.normalized() if pe.length() > 0.5 else Vector2(0, 1)
	pe = fora * (maxf(pe.length(), 4.6) + 0.4)
	_ela.position = no_chao(pe)
	_ela.rotation.y = atan2(fora.x, fora.y)          # de costas para a Crisálida, de frente para a lente
	_ela.humor("neutro", "neutro", 0.01)
	_ela.fazer("selfie", 0.0)
	var olho: Transform3D = main.player.camera.global_transform
	_camera(olho.origin, olho.origin - olho.basis.z, 0.0, main.player.camera.fov)
	main.tocar("pano_mexe", -12.0)
	create_tween().tween_method(func(k: float) -> void:                       # o braço vira a câmera
		_cine.global_transform = Transform3D(Basis(Vector3.UP, k * 1.9) * olho.basis * Basis(Vector3.RIGHT, -0.5 * sin(k * PI)), olho.origin), 0.0, 1.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await _aos(0.44)
	_forca_fita(1.0)                                 # agora é a câmera que está vendo, e ela está na frente
	main.vhs.pulse("tracking")
	_ela.visible = true
	_luz_no_rosto(true)
	_na_mao = true
	_mao_tomba = 9.0
	create_tween().tween_property(self, "_mao_tomba", 0.0, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _aos(1.6)
	_ela.humor("firme", "neutro", 0.8)
	await _aos(3.0)
	await main.foto.retrato(_cine, "eu")
	await _aos(6.6)
	_ela.fazer("selfie_tras", 0.2)                   # confere se a Crisálida ainda está lá. Está
	_ela.humor("triste_1", "triste_1", 0.9)
	await _aos(8.9)
	_ela.humor("firme", "neutro", 0.6)
	await _aos(10.7)
	_ela.fazer("selfie", 0.35)
	main.legenda("Não.", 1.8)
	_ela.diz("Não.")
	await _aos(13.3)
	main.legenda("Eu já sou a Oribela.", 2.8)
	_ela.diz("Eu já sou a Oribela.")
	await _aos(14.7)
	_ela.humor("triste", "sorriso_1", 1.3)
	await _aos(17.0)
	main.tocar("voz_6", -8.0, 0.92)
	main.legenda("A vaga continua aberta.", 3.0, "VOZ")
	_ela.humor("firme", "neutro", 0.35)
	await _aos(17.9)
	# --- a câmera procura a placa da Kali
	_na_mao = false
	_luz_no_rosto(false)
	var k := no_chao(PLACAS[2][0], 0.86)
	main.vhs.pulse("tracking")
	_camera(k + Vector3(0.95, 0.42, 1.9), k + Vector3(0.75, 0.30, 0), 5.0, 50.0)
	_camera(k + Vector3(0.42, 0.10, 1.25), k, 0.0, 44.0, 0.7)
	await _aos(20.5)
	# --- o violoncelo: ela larga a câmera do Carlito e vai
	_vento_alvo = 0.8
	main.ambiencia("amb_campo", -13.0)
	main.vhs.pulse("tracking")
	main.tocar("passo_mato_2", -7.0, 0.8)
	var rumo := Vector2.from_angle(deg_to_rad(110.0))      # de frente para o sol, longe do alçapão
	var chao_ := rumo * 7.6
	_ela.position = no_chao(chao_ + rumo * 1.1)
	_ela.rotation.y = atan2(rumo.x, rumo.y)
	_no_gramado(chao_ + rumo.orthogonal() * 0.42, no_chao(chao_ + rumo * 16.0, 1.9), 3.5, 48.0, 0.0)
	_borbs[1][1] = chao_ + rumo * 7.0 + rumo.orthogonal() * 1.8
	_borbs[1][2] = 0.9
	_ela.humor("neutro", "neutro", 0.01)
	_ela.fazer("parado", 0.0)
	await _aos(21.6)
	_ela.anda(chao_ + rumo * 60.0, "andar")
	await _aos(30.4)
	main.vhs.pulse("tracking")                       # a fita pula: ela já está longe
	_ela.pula(26.0)
	await _aos(31.2)
	_zoom_sozinho(func() -> Vector3: return _ela.osso("peito"), 9.0, 3.2)
	await _aos(35.6)
	# --- o outro lado do vidro
	var gi := atan2(rumo.x, rumo.y) + deg_to_rad(18.0)      # um pouco de lado: a Crisálida aparece longe, por cima do ombro dela
	var para_la := Vector2(sin(gi), cos(gi))
	var dentro := rumo * (R - 0.6) - para_la * 0.43
	var fr := Vector3(para_la.x, 0, para_la.y)
	var lat := Vector3(cos(gi), 0, -sin(gi))             # a esquerda dela, a direita de quem vê
	_ela.para()
	_zoom_id += 1
	main.vhs.pulse("burst")
	main.ambiencia("amb_tubo", -20.0)                # o mundo dela fica abafado: quem ouve está na sala
	_ela.position = no_chao(dentro - para_la * 5.6)
	_ela.rotation.y = gi
	_ela.anda(dentro, "andar", 1.27)
	var base := no_chao(dentro)
	_cine.attributes = null
	var do_vidro := func(longe: float, seg: float) -> void:      # a palma dela fica sempre em PALMA na tela
		var h := tan(deg_to_rad(20.0)) * longe
		var em := base + fr * (0.395 + longe) + lat * (-0.165 - PALMA.x * h * 16.0 / 9.0) + Vector3(0, 1.55 - PALMA.y * h, 0)
		_camera(em, em - fr, 0.0, 40.0, seg)
	do_vidro.call(0.92, 0.0)
	_luz_no_rosto(true, 1.0)
	_vidro(base + fr * 0.415, fr)
	_ela.humor("neutro", "sorriso_1", 0.4)
	await _ela.chegou
	main.tocar("vidro_surdo", -5.0)
	main.vhs.pulse("tracking")
	_ela.humor("susto", "susto", 0.10)
	_ela.fazer("esbarra", 0.06)
	_vento_alvo = 0.15
	await _aos(43.0)
	_ela.humor("triste_1", "neutro", 1.0)
	_ela.fazer("palma", 0.25)
	await _ela.espera(1.9)
	main.tocar("palma_vidro", -14.0)
	create_tween().tween_method(func(v: float) -> void: _bafo.set_shader_parameter("mao", v), 0.0, 1.0, 1.2)
	await _ela.espera(1.5)
	_ela.fazer("palma_fica", 0.3)
	await _aos(48.4)
	_ela.olha(_cine.global_position, 1.0, 1.0)       # do lado de lá tem alguém
	_ela.humor("susto", "neutro", 0.6)
	await _aos(50.2)
	_ela.humor("triste", "sorriso_1", 1.8)
	_ela.lagrima(5.0)
	await _aos(52.4)
	main.legenda("Obrigada, Carlito.", 3.6)
	_ela.diz("Obrigada, Carlito.")
	await _aos(56.6)
	_ela.solta_olhar(1.6)
	_ela.fazer("testa", 0.35)
	do_vidro.call(0.70, 9.0)
	await _aos(58.2)
	_ela.fechar_olhos(1.3)
	_ela.humor("", "triste_1", 2.0)
	await _ela.espera(1.6)
	_ela.fazer("testa_fica", 0.4)
	var boca := _ela.osso("cabeca") + _ela.frente_do_rosto() * 0.10 + Vector3(0, -0.035, 0) - (base + Vector3(0, 1.45, 0))
	_bafo.set_shader_parameter("onde_boca", Vector2(boca.dot(lat), boca.y))
	for i in 2:
		main.tocar("suspiro", -17.0, 0.94)
		create_tween().tween_method(func(v: float) -> void: _bafo.set_shader_parameter("sopro", v), 0.0, 1.0, 1.6)
		await _aos(63.6 + i * 3.2)
		if i == 0:
			create_tween().tween_method(func(v: float) -> void: _bafo.set_shader_parameter("sopro", v), 1.0, 0.25, 1.4)
			await _aos(65.2)
	await _acaba_a_fita()


## O que ela não vê: um vidro em pé no fim do campo. Só aparece onde a mão e a respiração encostam.
func _vidro(em: Vector3, fora: Vector3) -> void:
	_bafo = com_shader(SH + "bafo.gdshader", {"mao": 0.0, "sopro": 0.0}) as ShaderMaterial
	var q := QuadMesh.new()
	q.size = Vector2(1.6, 1.6)
	var mi := malha(q, Transform3D(Basis(Vector3.UP, atan2(fora.x, fora.z)), em + Vector3(0, 1.45, 0)), _bafo)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## No rosto, a sombra precisa de mapa fino e leve: a franja não pode apagar os olhos.
func _sol_de_perto(sim: bool) -> void:
	_sol.directional_shadow_max_distance = 9.0 if sim else 70.0
	_sol.light_angular_distance = 0.0 if sim else 0.6
	_sol.shadow_blur = 1.0 if sim else 1.4
	_sol.shadow_opacity = 0.50 if sim else 1.0


## A imagem trava, a tela apaga, e o vidro devolve quem estava vendo.
func _acaba_a_fita() -> void:
	_cam_tela = CanvasLayer.new()
	_cam_tela.layer = 106
	add_child(_cam_tela)
	var quadro_ := TextureRect.new()
	quadro_.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	quadro_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	quadro_.stretch_mode = TextureRect.STRETCH_SCALE
	_cam_tela.add_child(quadro_)
	if DisplayServer.get_name() != "headless":
		main.vhs.pulse("tracking")
		await RenderingServer.frame_post_draw
		quadro_.texture = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	main.trilha.corta()                              # a canção para no meio, junto com a fita
	main.tocar("fita_acaba", -4.0)
	main.ambiencia("", 0.0)
	await main.esperar(2.0)
	var vidro := ColorRect.new()
	vidro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = load(SH + "vidro_tv.gdshader")
	m.set_shader_parameter("sala", _sv.get_texture())
	m.set_shader_parameter("resto", 1.0)
	vidro.material = m
	_cam_tela.add_child(vidro)
	m.set_shader_parameter("onde_mao", Vector2(0.5 + PALMA.x * 0.5, 0.5 - PALMA.y * 0.5))
	m.set_shader_parameter("marca", 1.0)              # o calor da mão dela passou para o lado de cá
	_sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_eris.process_mode = Node.PROCESS_MODE_INHERIT
	_eris.fazer("parado", 0.0)
	_eris.humor("neutro", "neutro", 0.01)
	main.ambiencia("amb_tubo", -15.0)
	var tw := create_tween().set_parallel()
	tw.tween_method(func(k: float) -> void: m.set_shader_parameter("resto", k), 1.0, 0.0, 1.5)
	tw.tween_method(func(k: float) -> void: m.set_shader_parameter("forca", k), 0.0, 0.85, 5.0).set_delay(0.8)
	await main.esperar(5.0)
	_eris.humor("triste_1", "neutro", 1.2)
	await main.esperar(0.6)
	_eris.fazer("olha", 0.4)                          # a fita acabou. Quem está no vidro agora é ela
	main.tocar("pano_mexe", -22.0, 0.9)
	await main.esperar(3.4)
	_eris.fazer("olha_fica", 0.3)
	await main.esperar(1.5)
	_eris.piscar(0.12)
	await main.esperar(1.0)
	_eris.humor("triste", "triste_1", 1.6)
	_eris.fazer("toca", 0.3)
	await main.esperar(2.35)
	main.tocar("palma_vidro", -13.0, 0.92)
	await main.esperar(0.45)
	_eris.fazer("toca_fica", 0.2)
	await main.esperar(1.2)
	_eris.lagrima(4.0)
	create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter("marca", v), 1.0, 0.0, 3.6)      # a marca seca debaixo da mão
	await main.esperar(4.0)
	main.tocar("trancado", -12.0, 1.4)
	main.ambiencia("", 0.0)
	await main.escurecer(1.0, 0.04)
	_sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_eris.process_mode = Node.PROCESS_MODE_DISABLED
	_cam_tela.queue_free()
	await main.esperar(1.4)
	_cartao("Final: Sozinha")


# ================================================================= teste e revisão
## Só para o robô: volta para antes da escolha.
func _reabrir() -> void:
	_acabou = false
	_apagada = false
	_abre = 0.0
	_cris.visible = true
	_ela.visible = false
	_ela.para()
	_ela.solta_olhar()
	_ela.abrir_olhos("neutro", 0.01)
	_na_mao = false
	_miolo = 1.0
	_zoom_id += 1
	_luz_c.position = Vector3(0, H + 1.55, 0.12)
	_vento_alvo = 1.0
	main.trilha.corta()
	_caixinha.volume_db = -15.0
	main.save.d["final"] = ""
	main.save.d["poses"] = 1
	main.trocando = false
	main.player.set_travel_lock(false)
	main.player.set_cinematic(false)
	main.player.camera.current = true
	main.escurecer(0.0, 0.05)
	main.player.teleport(no_chao(Vector2(0, 16), 0.05), 0.0)
	_estado = ""


## Para filmar os finais: --seq=_filme_sozinha:1.0:60
func _filme_sozinha() -> void:
	await _filme()
	_sozinha()


func _filme_maculada() -> void:
	await _filme()
	main.player.camera.look_at(Vector3(0, H + 1.8, 0))
	main.foto.tirar()


func _filme_sala() -> void:                       # a sala da Eris direto da câmera dela
	_sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_eris.process_mode = Node.PROCESS_MODE_INHERIT
	for a: String in ["parado", "olha", "toca"]:
		var d := _eris.fazer(a, 0.0)
		_eris.humor("triste" if a == "toca" else "neutro", "triste_1" if a == "toca" else "neutro", 0.05)
		if a != "parado":
			_eris.anim.seek(d - 0.02, true)
		for i in 60:
			await get_tree().process_frame
		_sv.get_texture().get_image().save_jpg("C:/dm-work/f02/ref/sala_%s.jpg" % a, 0.93)


func _filme() -> void:
	main.robo = false
	main.player.set_travel_lock(false)
	main.player.teleport(no_chao(Vector2(0.4, 5.3), 0.05), 0.0)
	for i in 160:
		await get_tree().process_frame
	_disse["espera"] = true
	_limpo = 1.0
	_estado = "pergunta"


func roteiro() -> Array:
	var cam := func(z: float) -> Vector3: return no_chao(Vector2(0, z), 0.05)
	return [
		["conferir", "uma pose só", func() -> bool: return int(main.save.d["poses"]) == 1],
		["fazer", func() -> void: await main.foto.tirar()],
		["conferir", "ela não gasta a última à toa", func() -> bool: return int(main.save.d["poses"]) == 1 and _estado == ""],
		["reto", [cam.call(58.0), cam.call(46.0), cam.call(34.0), cam.call(22.0), cam.call(13.0), cam.call(5.2)], 0.5],
		["esperar", func() -> bool: return _estado == "pergunta", 20.0, "a pergunta"],
		["fazer", func() -> void: _sozinha()],
		["esperar", func() -> bool: return _acabou, 220.0, "final Sozinha até o cartão"],
		["conferir", "final sozinha", func() -> bool: return str(main.save.d["final"]) == "sozinha"],
		["fazer", func() -> void: _reabrir()],
		["reto", [cam.call(12.0), cam.call(4.8)], 0.5],
		["esperar", func() -> bool: return _estado == "pergunta", 20.0, "a pergunta de novo"],
		["foto", "foto_campo", cam.call(6.8)],
		["esperar", func() -> bool: return _acabou, 220.0, "final Maculada até o cartão"],
		["conferir", "final maculada", func() -> bool: return str(main.save.d["final"]) == "maculada"],
	]


func vistas() -> Array:
	var p := func(x: float, z: float) -> Vector3: return no_chao(Vector2(x, z), 0.05)
	return [
		["l1_alcapao", p.call(-2.4, 68.6), -42.0, -26.0],
		["l1_poco", p.call(-0.1, 67.15), 0.0, -58.0],
		["l2_chegada", p.call(0.0, 64.5), 0.0, 3.0],
		["l2_meio", p.call(0.0, 36.0), 0.0, 6.0],
		["l2_perto", p.call(3.0, 15.0), 11.0, 10.0],
		["l2_lado", p.call(-44.0, 22.0), -62.0, 4.0],
		["l2_horizonte", p.call(0.0, 6.0), 180.0, -2.0],
		["l2_chao", p.call(6.0, 40.0), 8.0, -34.0],
		["l3_placas", p.call(-1.6, 6.6), 17.0, -4.0],
		["l3_crisalida", p.call(0.4, 5.6), 4.0, 6.0],
		["l3_aberta", p.call(1.2, 5.0), 13.0, 4.0, func() -> void: _abre = 1.0],
		["l3_molde", p.call(0.0, 3.3), 0.0, 3.0, func() -> void: _abre = 1.0],
		["l3_meio", p.call(0.3, 3.3), 4.0, 6.0, func() -> void: _abre = 0.16],
	]
