extends Fita02Andar
## ANDAR 10 — Praia sem mar. Um cenário: ciclorama pintado, mar de cetim com ondas de compensado num trilho, lua pendurada num
## cabo, som do mar em corneta de poste. Terreno: tools/fita02/gerar_dunas.py. Projeto: C:/dm-work/f02/PRAIA.md.
## g1 Calçadão · g2 Dunas (onze corredores; o epitáfio diz quais) · g3 Farol (RAM-507, riscado por fora do vidro) · g4 Poça ·
## g5 Barco · g6 Quiosque · g7 Barraca 6 · g8 Marco de pedra (RAM-508) · g9 Degraus (E8) · g10 Horta (E11) · g11 Píer.
## Ameaça: o facho grava ORIBELANARCISO, uma letra por volta, só quando a luz chega nela. Depois do marco, é o lampião dele.

const TX := "res://assets/fita02/tex/"
const PH := "res://assets/fita02/ph/tex/"
const S5 := "res://assets/fita02/setor05/"
const F0 := Vector3(-12.0, 3.2, -54.0)         # pé do farol
const SERV := 18.1                             # piso da sala de serviço
const NF := 20.6                               # piso da lanterna e da galeria
const LAMP := Vector3(-12.0, 22.38, -54.0)
const CENTRO := Vector3(0.0, 2.0, 22.0)        # olho do pintor: dali o ciclorama fica certo
const RAIO := Vector2(114.0, 106.6)
const ALTO := 52.0
const FUNDO := -4.2                            # patamar da escada rolante
const MARCO := Vector3(-54.0, 0.9, -48.2)
const RALO := Vector3(-54.0, 0.9, -41.0)       # onde a areia escorre
const CORPO := 1 << 10                          # camada do corpo do Faroleiro: o lampião dele não o ilumina
const LADEIRA := 1.7
const QUEDA := 0.5
const COVA := Vector3(66.4, 2.0, -1.4)
const BARCO := Vector3(46.0, 0.0, 35.0)
const QUI := Vector3(36.0, 0.30, 15.0)
const HORTA := Vector3(-60.0, 0.0, 35.0)
const FLOR := Vector3(-56.3, 0.0, 36.8)
const LETRAS := "ORIBELANARCISO"
const ABRE := 0.079                            # meia abertura da lâmina de luz (tangente)
const ALTO_F := 0.84
const LASCAS_A := [6, 8, 3, 5]
const LASCAS_B := [4, 2, 7, 1]
const TRIGO := [Vector2(16.5, -50.6), Vector2(22, -52), Vector2(31, -50), Vector2(38, -46.9)]
const SEM_CEU := [Vector2(65.6, -28), Vector2(66, -25), Vector2(61, -17), Vector2(55, -15.6)]
const VOZES := [Vector2(43, -45.6), Vector2(48, -45), Vector2(56, -47), Vector2(63, -42), Vector2(64, -37)]
const RONDA := [Vector2(-12, -46), Vector2(-12, -40), Vector2(-17, -30), Vector2(-9, -19), Vector2(-19, -9), Vector2(-12, 0), Vector2(-12, 11), Vector2(20, 13), Vector2(62, 14), Vector2(62, 18), Vector2(10, 18), Vector2(0, 21), Vector2(0, 52), Vector2(1, 52), Vector2(0, 21), Vector2(-30, 18), Vector2(-57, 12), Vector2(-30, 13), Vector2(-12, 11), Vector2(-12, 0), Vector2(-19, -9), Vector2(-9, -19), Vector2(-17, -30), Vector2(-12, -40)]

var _dados: Dictionary
var _h: PackedFloat32Array
var _hx := 0
var _hz := 0
var _m_areia: ShaderMaterial
var _m_ceu: ShaderMaterial
var _m_capins: Array[ShaderMaterial] = []

var _pivo: Node3D
var _cunha: Node3D
var _feixe: SpotLight3D
var _m_lamina: ShaderMaterial
var _lente_no: Node3D
var _lente_area: Area3D
var _som_facho: AudioStreamPlayer3D
var _farol := true
var _forca := 1.0
var _corre := 0.0                    # o sino puxa o facho por alguns segundos
var _letra_n := 0
var _pedras: Array[Label3D] = []
var _pedra_luz: Array[OmniLight3D] = []
var _na_luz := 0.0
var _pronto := true
var _avisou := false

var _far: Node3D
var _far_anim: AnimationPlayer
var _far_luz: OmniLight3D
var _far_ang := PI * 0.5
var _far_i := 0
var _far_som := 0.0
var _far_letra := 0.0
var _gigante: Node3D

var _postes: Array = []              # [globo, luz, |x|]
var _lua: DirectionalLight3D
var _breu := 0.0
var _voz_t := 2.0
var _voz_i := 0
var _olha_t := 0.0
var _pegadas: MultiMesh
var _peg_i := 0
var _peg_em := Vector3.ZERO
var _peg_lado := 1.0
var _na_agua := false

var _m_sal: ShaderMaterial
var _epi_fora: Area3D
var _marco_no: Node3D
var _tampa: CollisionShape3D
var _ladeira: CollisionShape3D
var _pit_luz: OmniLight3D
var _pit_luz2: OmniLight3D
var _mao_tinta: MeshInstance3D
var _covas: Array[Node3D] = []
var _lascas_barco: Node3D
var _porteira: Node3D
var _porteira_bloq: CollisionShape3D
var _porteira_area: Area3D

var _flor_no: Node3D
var _flor_fech: Node3D
var _flor_abr: Node3D
var _flor_luz: OmniLight3D
var _flor_area: Area3D
var _flor_t := 0.0
var _flor_estado := -1


# ================================================================= utilidades
func alt(x: float, z: float) -> float:
	var fx := clampf(x + 116.0, 0.0, _hx - 1.001)
	var fz := clampf(z + 88.0, 0.0, _hz - 1.001)
	var i := int(fx)
	var j := int(fz)
	var u := fx - i
	var v := fz - j
	return lerpf(lerpf(_h[j * _hx + i], _h[j * _hx + i + 1], u), lerpf(_h[(j + 1) * _hx + i], _h[(j + 1) * _hx + i + 1], u), v)


func no_chao(x: float, z: float, y := 0.0) -> Vector3:
	return Vector3(x, _chao(x, z) + y, z)


func _py(z: float) -> float:
	return lerpf(0.30, 1.0, clampf((z - 22.3) / 7.7, 0.0, 1.0))


func _chao(x: float, z: float) -> float:
	if z > 22.2 and absf(x) < 4.1:
		return _py(z)
	return 0.30 if z > 7.3 and z < 22.2 else alt(x, z)


static func _ate_linha(p: Vector2, l: Array) -> float:
	var d := 1e9
	for i in l.size() - 1:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, l[i], l[i + 1])))
	return d


static func _camadas(n: Node, c: int) -> void:
	for m: Node in n.find_children("*", "GeometryInstance3D", true, false):
		(m as GeometryInstance3D).layers = c


static func _sem_sombra(n: Node) -> void:
	for m: Node in n.find_children("*", "GeometryInstance3D", true, false):
		(m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _pe(pai: Node3D, mesh: Mesh, onde: Transform3D, m: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = onde
	if m != null:
		mi.material_override = m
	pai.add_child(mi)
	return mi


func _tm(pos: Vector3, esc := Vector3.ONE, rot := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(rot).scaled_local(esc), pos)


func _canudo(r: float, h: float, topo := -1.0, lados := 18) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if topo < 0.0 else topo
	c.height = h
	c.radial_segments = lados
	c.rings = 1
	return c


func _aceso(tex: String, forca: float, alfa := true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = load(tex)
	m.albedo_color = Color(forca, forca, forca)
	m.disable_fog = true
	if alfa:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _face_lasca(i: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(S5 + "508/RAM-508_lasca_%d.jpg" % i)
	m.albedo_color = Color(0.84, 0.80, 0.73)
	m.roughness = 0.92
	m.metallic_specular = 0.25
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


## Reflexo do céu pintado na água (a cúpula é malha, então a sonda precisa enxergar longe).
func _reflexo(em: Vector3, tam: Vector3, forca := 1.0) -> void:
	var s := sonda(em, tam, forca)
	s.max_distance = 280.0
	s.box_projection = false


func _tab() -> StandardMaterial3D:
	return estampa("esc_lambri.jpg", 2.0, "weathered_planks", {"normal": 0.9, "tinta": Color("b8a890")})


func _livre() -> bool:
	return not main.trocando and main.livre()


# ================================================================= construir
func construir() -> void:
	musica = "mus_andar_2"
	_farol = not main.feito("marco")
	_forca = 1.0 if _farol else 0.0
	_terreno()
	_cercas()
	_capim()
	_ceu()
	_mar()
	_orla()
	_boca_e7()
	_pier()
	_farol_casca()
	var dentro := ala("farol", [area(-22.0, -62.0, -2.0, -40.0, 1.0, 34.0)], _farol_dentro)
	_camadas(dentro, CAMADA_SO_OLHO)
	_lanterna()
	_facho()
	_faroleiro()
	_corredores()
	_barraca_6()
	_marco()
	_poca()
	_barco()
	_quiosque()
	_horta()
	_praia_sul()
	_zonas()


# ================================================================= areia
func _terreno() -> void:
	_dados = JSON.parse_string(FileAccess.get_file_as_string("res://data/fita02/praia.json"))
	_h = Marshalls.base64_to_raw(_dados["alturas"]).to_float32_array()
	_hx = int(_dados["nx"])
	_hz = int(_dados["nz"])
	_m_areia = ShaderMaterial.new()
	_m_areia.shader = load("res://shaders/fita02/areia.gdshader")
	_m_areia.set_shader_parameter("areia", load(PH + "coast_sand_01_diff.jpg"))
	_m_areia.set_shader_parameter("relevo", load(PH + "coast_sand_01_nor.jpg"))
	_m_areia.set_shader_parameter("umida", load(PH + "damp_sand_diff.jpg"))
	_m_areia.set_shader_parameter("tinta", Color("eee8d8"))
	_m_areia.set_shader_parameter("funil", Vector4(RALO.x, RALO.z - 0.13, 1.30, 2.60))
	_m_areia.set_shader_parameter("ladeira", Vector2(LADEIRA, QUEDA))
	_m_areia.set_shader_parameter("escoa", 0.0 if _farol else 1.0)
	var n := cena("f02_dunas").instantiate() as Node3D
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = _m_areia
	add_child(n)
	# colisão de 1 em 1 m; os furos (escada rolante e degraus) e o miolo do calçadão ficam de fora
	var f := PackedVector3Array()
	for j in _hz - 1:
		var z := -88.0 + j
		if z >= 8.0 and z < 22.0:
			continue
		for i in _hx - 1:
			var x := -116.0 + i
			if x >= -57.0 and x < -51.0 and z >= -46.0 and z < -36.0:
				continue
			var a := Vector3(x, _h[j * _hx + i], z)
			var b := Vector3(x + 1.0, _h[j * _hx + i + 1], z)
			var c := Vector3(x + 1.0, _h[(j + 1) * _hx + i + 1], z + 1.0)
			var d := Vector3(x, _h[(j + 1) * _hx + i], z + 1.0)
			f.append_array([a, b, c, a, c, d])
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = true
	s.set_faces(f)
	solido(s, Transform3D.IDENTITY)
	# pegadas dela: quem se perde nas dunas reconhece por onde já passou
	_pegadas = MultiMesh.new()
	_pegadas.transform_format = MultiMesh.TRANSFORM_3D
	var q := QuadMesh.new()
	q.size = Vector2(0.17, 0.33)
	q.orientation = PlaneMesh.FACE_Y
	_pegadas.mesh = q
	_pegadas.instance_count = 700
	for i in 700:
		_pegadas.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), Vector3(0, -60, 0)))
	var mm := MultiMeshInstance3D.new()
	mm.multimesh = _pegadas
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(TX + "pra_pegada.png")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 1.0
	m.metallic_specular = 0.1
	mm.material_override = m
	mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mm.custom_aabb = AABB(Vector3(-116, -2, -88), Vector3(232, 12, 140))
	add_child(mm)


func _cercas() -> void:
	var faces := PackedVector3Array()
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 77
	for c: Array in _dados["cerca"]:
		var a := Vector3(c[0], c[1], c[2])
		var b := Vector3(c[3], c[4], c[5])
		var tipo := int(c[6])
		var d := b - a
		var comp := Vector2(d.x, d.z).length()
		var yaw := atan2(-d.z, d.x)
		var m := (a + b) * 0.5
		var bs := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, atan2(d.y, comp))
		var vista := 1.25
		match tipo:
			0, 1, 2:
				por_t("f02_cerca_%d" % (1 if tipo == 0 else 4 - tipo), Transform3D(bs.scaled_local(Vector3(comp / 1.25, rnd.randf_range(0.92, 1.06), 1.0)), m))
			3:
				por_t("f02_mureta", Transform3D(bs.scaled_local(Vector3(comp / 1.24, 1.0, 1.0)), m))
				vista = 0.3
			4:
				var k := rnd.randf_range(0.62, 1.15)
				por("f02_rocha_%d" % rnd.randi_range(1, 3), m + Vector3(0, -0.15, 0), rnd.randf() * TAU, Vector3(k * 1.15, k, k))
				vista = 0.6
			5:
				por_t("f02_tabuado_%d" % rnd.randi_range(1, 2), Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(comp / 1.25, 1.0, 1.0)), m))
				vista = 2.4
		bloqueio(Vector3(comp + 0.12, 4.4, 0.26), m + Vector3(0, 1.7, 0), Vector3(0, yaw, 0), true)      # segura o corpo, não a luz
		var baixo := Vector3(0, -0.4, 0)
		var cima := Vector3(0, vista, 0)
		faces.append_array([a + baixo, b + baixo, b + cima, a + baixo, b + cima, a + cima])
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = true
	s.set_faces(faces)
	solido(s, Transform3D.IDENTITY)


## Lâminas curvas numa touceira só (UV.y = altura; UV.x = 2 na espiga).
func _touceira(n: int, h: float, raio: float, tomba: float, espiga: bool, sem: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = sem
	var k := 0
	for i in n:
		var a := r.randf() * TAU
		var p := Vector3(cos(a), 0, sin(a)) * raio * sqrt(r.randf())
		var g := r.randf() * TAU
		var dir := Vector3(cos(g), 0, sin(g))
		var lado := Vector3(-dir.z, 0, dir.x)
		var hh := h * r.randf_range(0.7, 1.1)
		var tb := tomba * r.randf_range(0.4, 1.3)
		var lg := 0.008 if espiga else r.randf_range(0.006, 0.011)
		for j in 5:
			var t := j / 4.0
			var c := p + dir * tb * t * t * hh + Vector3(0, hh * (t - 0.28 * tb * t * t), 0)
			var w := lg * (1.0 - t * (0.35 if espiga else 0.96))
			st.set_normal((Vector3.UP + dir * 0.4).normalized())
			for s: float in [-1.0, 1.0]:
				st.set_uv(Vector2(0.5 + s * 0.5, t))
				st.add_vertex(c + lado * w * s)
		for j in 4:
			for q: int in [0, 1, 2, 1, 3, 2]:
				st.add_index(k + j * 2 + q)
		k += 10
		if espiga:                                      # espiga fina, com barbas
			var topo := p + dir * tb * hh + Vector3(0, hh * (1.0 - 0.28 * tb), 0)
			var eixo := (Vector3.UP + dir * tb * 1.6).normalized()
			var pecas := []
			for giro: Vector3 in [lado, eixo.cross(lado)]:
				pecas.append([topo - eixo * 0.01, topo + eixo * 0.045 + giro * 0.0075, topo + eixo * 0.045 - giro * 0.0075, topo + eixo * 0.10])
			for b in 4:
				var g2 := b * 1.7 + i
				var fora := (lado * cos(g2) + eixo.cross(lado) * sin(g2)) * 0.035
				var raiz := topo + eixo * (0.03 + 0.018 * b)
				pecas.append([raiz, raiz + eixo * 0.05 + fora * 0.5 + lado * 0.0012, raiz + eixo * 0.05 + fora * 0.5 - lado * 0.0012, raiz + eixo * 0.115 + fora])
			for pc: Array in pecas:
				for v: Vector3 in pc:
					st.set_normal((Vector3.UP + dir * 0.4).normalized())
					st.set_uv(Vector2(2.0, 1.0))
					st.add_vertex(v)
				for q: int in [0, 1, 2, 2, 1, 3]:
					st.add_index(k + q)
				k += 4
	return st.commit()


func _capim() -> void:
	for q: Array in [["tufos", _touceira(26, 0.78, 0.16, 0.75, false, 5), Color("3a3a20"), Color("8a8a52"), 0.20], ["trigo", _touceira(11, 1.22, 0.17, 0.26, true, 9), Color("4a3e24"), Color("9c8450"), 0.13]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/fita02/capim.gdshader")
		m.set_shader_parameter("raiz", q[2])
		m.set_shader_parameter("ponta", q[3])
		m.set_shader_parameter("vento", q[4])
		_m_capins.append(m)
		var blocos := {}
		for t: Array in _dados[q[0]]:
			var p := Vector3(t[0], t[1], t[2])
			var c := Vector2i((Vector2(p.x, p.z) / 18.0).floor())
			if not blocos.has(c):
				blocos[c] = [] as Array[Transform3D]
			blocos[c].append(Transform3D(Basis(Vector3.UP, float(t[3])).scaled(Vector3.ONE * float(t[4])), p))
		for c: Vector2i in blocos:
			var r := repetir(q[1], blocos[c], m)
			r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if q[0] == "tufos" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			r.visibility_range_end = 74.0
			r.visibility_range_end_margin = 6.0


# ================================================================= céu e mar de mentira
static func _domo(a: float, e: float) -> Vector3:
	var raio := 1.0 / sqrt(pow(cos(a) / RAIO.x, 2.0) + pow(sin(a) / RAIO.y, 2.0))
	if e <= 0.0:
		return CENTRO + Vector3(cos(a) * raio, raio * tan(e), sin(a) * raio)
	var t := pow(pow(cos(e) / raio, 3.0) + pow(sin(e) / ALTO, 3.0), -1.0 / 3.0)
	return CENTRO + Vector3(cos(a) * t * cos(e), t * sin(e), sin(a) * t * cos(e))


func _ceu() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var els := PackedFloat32Array()
	for j in 8:
		els.append(-3.0 + j * 1.5)
	for j in 20:
		els.append(9.0 + j * 81.0 / 19.0)
	for e in els:
		for i in 121:
			st.set_uv(Vector2(i / 120.0, (90.0 - e) / 93.0))
			st.add_vertex(_domo(TAU * i / 120.0, deg_to_rad(minf(e, 89.99))))
	for j in els.size() - 1:
		for i in 120:
			var q := j * 121 + i
			for k: int in [q, q + 1, q + 121, q + 1, q + 122, q + 121]:
				st.add_index(k)
	_m_ceu = ShaderMaterial.new()
	_m_ceu.shader = load("res://shaders/fita02/ciclorama.gdshader")
	_m_ceu.set_shader_parameter("tinta", load(TX + "pra_ceu.jpg"))
	_m_ceu.set_shader_parameter("massa", load(PH + "worn_plaster_wall_diff.jpg"))
	_m_ceu.set_shader_parameter("forca", 1.15)
	var mi := malha(st.commit(), Transform3D.IDENTITY, _m_ceu)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# a lua: disco pintado na frente, caixa de compensado atrás, dois cabos
	var c := Vector3(3.2, 24.6, 92.0)
	var olha := Basis.looking_at(-(Vector3(0, 6, 10) - c), Vector3.UP)      # a frente (+Z local) para a praia
	var ql := QuadMesh.new()
	ql.size = Vector2(7.2, 7.2)
	var lua := malha(ql, Transform3D(olha, c), _aceso(TX + "pra_lua.png", 1.45))
	lua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var av := modelo("f02_lua_avesso", c, 0.0, {"bruto": true, "colide": "", "sombra": false, "esc": 0.80})
	av.basis = olha
	av.position = c - olha.z * 0.10
	luz(c + olha.z * -1.6, Color("ffe2b0"), 2.6, 9.0)


func _mar() -> void:
	var p := PlaneMesh.new()
	p.size = Vector2(228.0, 84.0)
	p.subdivide_width = 260
	p.subdivide_depth = 120
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/mar_cetim.gdshader")
	m.set_shader_parameter("trama", load(PH + "rough_linen_diff.jpg"))
	m.set_shader_parameter("beira", 46.2)
	var mi := malha(p, Transform3D(Basis.IDENTITY, Vector3(0, -0.24, 87.6)), m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 2.0
	_reflexo(Vector3(0, 5.0, 60.0), Vector3(228.0, 13.0, 44.0), 0.8)
	# ondas de compensado: oito trilhos, cada um partido pelo píer
	var trilho := liso(Color("15181a"), 0.6, 0.4)
	for i in 8:
		var z := 55.0 + i * 8.8
		var esc := 0.86 + 0.075 * i
		var meia := 112.0 * sqrt(maxf(0.02, 1.0 - pow((z - 22.0) / 106.6, 2.0))) - 1.5
		var comp := meia - 5.7
		for lado: float in [-1.0, 1.0]:
			var x0 := meia if lado > 0.0 else -5.7
			var t := Transform3D(Basis(Vector3.UP, PI), Vector3(x0, -0.72, z))
			var fase := i * 1.9 + (0.7 if lado > 0.0 else 0.0)
			var mo := ShaderMaterial.new()
			mo.shader = load("res://shaders/fita02/onda_tabua.gdshader")
			var ms := ShaderMaterial.new()
			ms.shader = mo.shader
			for k: ShaderMaterial in [mo, ms]:
				k.set_shader_parameter("pintura", load(TX + "pra_onda_%d.png" % (1 + i % 2)))
				k.set_shader_parameter("chapa", load(TX + "esc_compensado.jpg"))
				k.set_shader_parameter("fase", fase)
				k.set_shader_parameter("vai", 0.75 + 0.05 * (i % 3))
				k.set_shader_parameter("ritmo", 0.50 + 0.06 * (i % 3))
			ms.set_shader_parameter("madeira", true)
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var u := i * 0.37
			for v: Array in [[0.0, 0.0], [comp, 1.0], [comp, 0.0], [0.0, 0.0], [0.0, 1.0], [comp, 1.0]]:
				st.set_normal(Vector3.BACK)
				st.set_uv(Vector2((u + float(v[0]) / (8.0 * esc)) * (1.0 if i % 2 == 0 else -1.0), 1.0 - float(v[1])))
				st.add_vertex(Vector3(v[0], float(v[1]) * 2.0 * esc, 0.0))
			var on := malha(st.commit(), t, mo)
			on.extra_cull_margin = 1.5
			var sb := SurfaceTool.new()
			sb.begin(Mesh.PRIMITIVE_TRIANGLES)
			var cx := BoxMesh.new()
			for j in int(comp / 2.0) + 1:
				var x := 0.35 + j * 2.0
				sb.append_from(cx, 0, Transform3D(Basis.from_scale(Vector3(0.09, 0.95 * esc, 0.05)), Vector3(x, 0.50 * esc, -0.045)))
				sb.append_from(cx, 0, Transform3D(Basis(Vector3.RIGHT, 0.80).scaled_local(Vector3(0.07, 1.25 * esc, 0.05)), Vector3(x, 0.40 * esc, -0.42)))
			sb.append_from(cx, 0, Transform3D(Basis.from_scale(Vector3(comp, 0.09, 0.05)), Vector3(comp * 0.5, 0.42 * esc, -0.06)))
			var es := malha(sb.commit(), t, ms)
			es.extra_cull_margin = 1.5
			caixa(Vector3(comp, 0.10, 0.22), Vector3((meia + 5.7) * 0.5 * lado, -0.62, z - 0.25), trilho, false)
	# as máquinas que empurram as ondas, embaixo do píer, onde ninguém devia olhar
	for q: Array in [[Vector3(5.9, -0.25, 64.0), 1.0], [Vector3(-5.9, -0.25, 81.6), -1.0], [Vector3(5.9, -0.25, 99.2), 1.0]]:
		modelo("f02_motor_mar", q[0], PI * 0.5 * q[1], {"bruto": true, "colide": ""})
		caixa(Vector3(1.6, 0.16, 2.8), (q[0] as Vector3) + Vector3(0, -0.06, 0), _tab(), false)
		som3d("amb_maquinas", (q[0] as Vector3) + Vector3(0, 0.8, 0), -20.0, 13.0)


# ================================================================= g1 · calçadão
func _calcada() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(TX + "pra_calcada.jpg")
	m.normal_enabled = true
	m.normal_texture = load(TX + "pra_calcada_n.png")
	m.normal_scale = 0.75
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.25
	m.roughness = 0.72
	m.metallic_specular = 0.45
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


func _orla() -> void:
	var pp := _calcada()
	var gr := pbr("granite_tile", 1.6, Color("b8b4aa"), {"so_relevo": true})
	for q: Array in [[-112.0, 7.6, -27.75, 22.0], [-24.25, 7.6, 112.0, 22.0], [-27.75, 14.75, -24.25, 22.0], [-27.75, 7.6, -24.25, 8.0]]:
		piso(q[0], q[1], q[2], q[3], 0.30, pp, 0.5)
	caixa(Vector3(224.0, 0.44, 0.24), Vector3(0, 0.10, 22.1), gr)
	bloqueio(Vector3(184.0, 0.10, 1.3), Vector3(0, 0.27, 22.85), Vector3(0.10, 0, 0))                # da pedra para a areia sem degrau
	# muro de arrimo das dunas: abre na trilha, na porteira e na descida da poça
	var pe := pbr("coral_stone_wall", 1.9, Color("cfc8ba"))
	parede(Vector3(-112, -0.3, 7.35), Vector3(112, -0.3, 7.35), 1.42, 0.42, pe, [{"em": 55.0, "larg": 3.7, "alt": 1.42}, {"em": 100.0, "larg": 4.3, "alt": 1.42}])
	for q: Array in [[-112.0, -58.9], [-55.1, -14.2], [-9.8, 68.4], [73.6, 112.0]]:
		caixa(Vector3(float(q[1]) - float(q[0]), 0.10, 0.58), Vector3((float(q[0]) + float(q[1])) * 0.5, 1.15, 7.35), gr, false)
	caixa(Vector3(5.2, 2.28, 0.46), Vector3(71.0, 0.84, 7.36), pe)
	caixa(Vector3(5.4, 0.08, 0.60), Vector3(71.0, 1.96, 7.36), gr, false)
	bloqueio(Vector3(0.3, 3.0, 3.0), Vector3(68.9, 3.2, 6.0), Vector3.ZERO, true)
	bloqueio(Vector3(0.3, 3.0, 3.0), Vector3(73.1, 3.2, 6.0), Vector3.ZERO, true)
	for q: Array in [[-57.0, 3.3], [-11.95, 3.8]]:      # soleira: a areia acaba na pedra, sem degrau
		caixa(Vector3(q[1], 0.56, 1.30), Vector3(q[0], 0.022, 7.15), gr)
		bloqueio(Vector3(q[1], 0.10, 1.7), Vector3(q[0], 0.165, 5.80), Vector3(-0.112, 0, 0))
	for x: float in [-58.75, -55.25, -14.0, -9.9]:
		caixa(Vector3(0.46, 1.9, 0.56), Vector3(x, 0.62, 7.35), pe)
		caixa(Vector3(0.58, 0.10, 0.68), Vector3(x, 1.61, 7.35), gr, false)
	# postes
	for i in 10:
		var x := -99.0 + i * 22.0
		modelo("f02_poste_orla", Vector3(x, 0.30, 20.9), 0.0, {"bruto": true, "colide": ""})
		bloqueio(Vector3(0.42, 3.0, 0.42), Vector3(x, 1.8, 20.9))
		var g := modelo("f02_poste_globo", Vector3(x, 0.30, 20.9), 0.0, {"bruto": true, "colide": "", "sombra": false})
		var l := luz(Vector3(x, 6.5, 20.9), Color("ffd090"), 7.5, 17.0, absf(x) < 80.0)
		l.omni_attenuation = 1.0
		_postes.append([g, l, absf(x)])
		if not _farol:
			g.visible = false
			l.visible = false
	# coqueiros de mentira, um deles com a corneta
	for q: Array in [[-66.0, 23.6, 1], [-44.0, 23.4, 2], [-15.0, 23.6, 1], [17.0, 23.5, 2], [54.0, 23.7, 1], [72.0, 23.4, 2], [90.0, 23.8, 1], [-86.0, 23.5, 2]]:
		modelo("f02_coqueiro_%d" % q[2], no_chao(q[0], q[1], -0.05), float(q[0]) * 1.3, {"bruto": true, "colide": ""})
		bloqueio(Vector3(0.5, 3.0, 0.5), Vector3(q[0], 1.5, q[1]))
	for x: float in [-88.0, -62.0, -40.0, 22.0, 60.0, 84.0]:
		modelo("painted_wooden_bench", Vector3(x, 0.30, 20.6), 0.0, {"alt": 0.82, "tinta": Color("b0c4b8")})
	for x: float in [-48.0, -8.4, 27.0, 66.0]:
		modelo("f02_lixeira_orla", Vector3(x, 0.30, 21.2), PI, {"bruto": true})
	modelo("f02_luneta", Vector3(-5.8, 0.30, 21.3), 0.0, {"bruto": true})
	interagir(Vector3(-5.8, 1.55, 21.2), Vector3(0.7, 0.8, 0.9), "LUNETA DE MOEDA — OLHAR", _luneta)
	modelo("f02_chuveirao", no_chao(24.5, 24.4), PI, {"bruto": true, "colide": ""})
	bloqueio(Vector3(0.5, 2.4, 0.4), no_chao(24.5, 24.25, 1.2))
	modelo("f02_picole", Vector3(-20.4, 0.30, 17.6), 0.5, {"bruto": true})
	placa("PICOLÉ DE SAL", Vector3(-20.24, 1.04, 17.88), 0.5, 0.11, Color("f0e8d4"), "Oswald")
	# corneta: o som do mar
	modelo("f02_corneta", Vector3(7.4, 0.30, 21.2), PI, {"bruto": true, "colide": ""})
	bloqueio(Vector3(0.2, 2.6, 0.2), Vector3(7.4, 1.6, 21.2))
	som3d("amb_praia", Vector3(7.4, 3.4, 21.0), -5.0, 46.0)
	interagir(Vector3(7.4, 1.85, 21.05), Vector3(0.8, 0.9, 0.7), "CAIXA DE SOM — OUVIR", _ouvir_caixa)
	for q: Array in [[-74.0, 23.4], [64.0, 23.4]]:
		modelo("f02_corneta", no_chao(q[0], q[1]), PI, {"bruto": true, "colide": ""})
		som3d("amb_praia", no_chao(q[0], q[1], 3.2), -9.0, 40.0)
	# placas
	var pau := _tab()
	for q: Array in [["pra_proibido.jpg", Vector3(4.9, 0, 22.6), Vector2(0.95, 0.95), PI, 1.75], ["pra_condicoes.jpg", Vector3(-10.4, 0, 22.3), Vector2(1.7, 0.85), PI, 1.8]]:
		var pp3: Vector3 = q[1]
		var tm: Vector2 = q[2]
		for s: float in [-0.36, 0.36]:
			caixa(Vector3(0.07, 2.3, 0.07), pp3 + Vector3(s * tm.x, 1.15, 0.05), pau, false)
		quadro(q[0], pp3 + Vector3(0, q[4], 0), q[3], tm, {"macio": false})
		caixa(Vector3(tm.x + 0.04, tm.y + 0.04, 0.03), pp3 + Vector3(0, q[4], 0.022), pau, false)
	for lado: float in [-1.0, 1.0]:                    # fim da orla: cavaletes e a pintura continua
		var x := lado * 92.0
		quadro("pra_fim.jpg", Vector3(x - lado * 0.06, 1.35, 15.0), -lado * PI * 0.5, Vector2(2.6, 0.91), {})
		for z: float in [10.2, 15.0, 19.8]:
			for s: float in [-1.0, 1.0]:
				caixa(Vector3(0.07, 1.7, 0.07), Vector3(x + lado * 0.05, 1.05, z + s * 1.2), pau, false, Vector3(0, 0, 0.12 * lado * s))
			caixa(Vector3(0.05, 0.20, 3.4), Vector3(x, 1.05, z), liso(Color("c8402e"), 0.6), false)
			caixa(Vector3(0.05, 0.20, 3.4), Vector3(x, 0.70, z), liso(Color("e8e0cc"), 0.6), false)
		bloqueio(Vector3(0.4, 5.0, 40.0), Vector3(x + lado * 0.2, 2.4, 27.0))
	bloqueio(Vector3(88.0, 5.0, 0.4), Vector3(-48.1, 2.2, 46.5))
	bloqueio(Vector3(88.0, 5.0, 0.4), Vector3(48.1, 2.2, 46.5))
	# entrada das dunas
	for x: float in [-14.0, -9.9]:
		modelo("asy_lantern", Vector3(x, 1.66, 7.35), 0.4, {"alt": 0.42, "colide": ""})
	luz(Vector3(-12.0, 2.5, 7.9), Color("ffd09c"), 3.0, 8.5, true)
	caixa(Vector3(1.8, 0.42, 0.05), Vector3(-7.6, 1.55, 7.02 + 0.55), pau, false, Vector3(0, 0, 0.03))
	placa("FAROL", Vector3(-7.75, 1.56, 7.61), 0.0, 0.26, Color("f0e4c8"), "Oswald")
	_pedra(Vector3(-16.9, 0.30, 8.35), 0.35)
	_pedra(no_chao(44.8, 26.4), deg_to_rad(112.0))            # perto do barco: das dunas até aqui são uns quatro minutos de luz
	_pedra(no_chao(-53.4, 26.0), deg_to_rad(-122.0))          # perto da horta: a flor só abre com o facho, e ela espera junto
	# porteira do oeste
	_porteira = Node3D.new()
	_porteira.position = Vector3(-58.6, 0.30, 7.3)
	add_child(_porteira)
	for i in 3:
		var cc := cena("f02_cerca_1").instantiate() as Node3D
		cc.position = Vector3(0.62 + i * 1.10, -0.02, 0)
		cc.scale = Vector3(0.88, 1.0, 1.0)
		_porteira.add_child(cc)
	_porteira_bloq = bloqueio(Vector3(3.6, 3.4, 0.24), Vector3(-57.0, 1.8, 7.3))
	_porteira_area = interagir(Vector3(-57.0, 1.1, 7.3), Vector3(2.4, 1.2, 0.8), "PORTEIRA — ABRIR", _abrir_porteira)
	if main.marcado("porteira_g"):
		_porteira_aberta()


func _porteira_aberta() -> void:
	_porteira.rotation.y = 1.75
	_porteira_bloq.set_deferred("disabled", true)
	Fita02Andar.prompt(_porteira_area, "", false)


func _abrir_porteira() -> void:
	if not _livre():
		return
	if main.player.global_position.z > 7.3:
		main.tocar("trancado", -10.0)
		main.legenda("Amarrada por dentro. Do lado das dunas dá para soltar.", 3.0)
		return
	main.marcar("porteira_g")
	main.tocar("porta_abre", -8.0, 0.8)
	_porteira_bloq.set_deferred("disabled", true)
	Fita02Andar.prompt(_porteira_area, "", false)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_porteira, "rotation:y", 1.75, 1.3)


func _luneta() -> void:
	if not _livre():
		return
	main.tocar("ficha", -10.0)
	await main.ler("A luneta", "Custa uma ficha e cobra o susto.\n\nO horizonte chega perto e tem emenda. De doze em doze metros, uma chapa. Dá para contar os pregos.\n\nA espuma lá no fundo é branca de pincel. E tem um pedaço do céu, para o lado do oeste, onde ninguém pintou nada. Está escrito NUVEM AQUI.", [], {"papel": "papel_branco"})
	main.anotar("luneta_g1", "Luneta do calçadão: o horizonte é feito de chapas pintadas. No oeste o céu não foi terminado.")


func _ouvir_caixa() -> void:
	if not _livre():
		return
	main.tocar("orelhao_gancho", -14.0)
	main.marcar("caixa_som_g1")
	await main.ler("A caixa de som", "O barulho do mar sai dali. Duas cornetas de quermesse num poste, com um cabo grosso descendo pela areia até uma caixinha de botão.\n\nNão é o mar. É uma gravação do mar: onda, pausa, onda, pausa. Sempre na mesma ordem, sempre do mesmo tamanho.\n\nA praia inteira escuta uma fita.", [], {"papel": "papel_branco"})
	main.anotar("caixa_som_g1", "O barulho de ondas do calçadão sai de uma corneta de poste. É gravação, em loop.")
	_atualizar_objetivo()


# ================================================================= E7 · a escada rolante que sobe do chão
func _boca_e7() -> void:
	var az := pbr("long_white_tiles", 1.4, Color("d8dcd4"))
	var es := pbr("concrete_wall_006", 2.0, Color("8a8880"))
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.30, 5.0, 11.4), Vector3(-26.0 + s * 1.89, FUNDO + 2.15, 9.05), az)
	caixa(Vector3(4.1, 5.0, 0.30), Vector3(-26.0, FUNDO + 2.15, 3.25), az)
	caixa(Vector3(4.1, 0.34, 4.75), Vector3(-26.0, -0.72, 5.75), es)
	piso(-27.9, 3.3, -24.1, 6.9, FUNDO, pbr("rubber_tiles", 1.2, Color("5a5e60")), 0.3)
	caixa(Vector3(3.5, 0.32, 0.30), Vector3(-26.0, 0.14, 14.86), es)
	Fita02Rolante.new().montar(self, Vector3(-25.14, FUNDO, 6.6), Vector3(-25.14, 0.30, 14.6), {"sentido": 1})
	Fita02Rolante.new().montar(self, Vector3(-26.86, FUNDO, 6.6), Vector3(-26.86, 0.30, 14.6), {"sentido": -1, "muda": true})
	bloqueio(Vector3(1.6, 1.4, 0.2), Vector3(-26.86, 1.0, 15.1))
	bloqueio(Vector3(1.6, 1.4, 0.2), Vector3(-26.86, FUNDO + 0.7, 5.7))
	modelo("f02_boca_e7", Vector3(-26.0, 0.30, 11.4), 0.0, {"bruto": true, "colide": "", "sombra": false})
	placa("SAÍDA  ·  PRAIA", Vector3(-26.0, 2.93, 15.30), 0.0, 0.27, Color("f4ecd8"), "Oswald", 1.3)
	for s: float in [-1.0, 1.0]:
		bloqueio(Vector3(0.24, 2.6, 7.6), Vector3(-26.0 + s * 1.72, 1.6, 11.4), Vector3.ZERO, true)
	bloqueio(Vector3(3.6, 2.4, 0.24), Vector3(-26.0, 1.5, 7.72), Vector3.ZERO, true)
	caixa(Vector3(1.6, 0.05, 0.10), Vector3(-26.0, -0.92, 5.4), liso(Color("e8f4ec"), 0.4, 0.0, 3.4), false)
	luz(Vector3(-26.0, -1.3, 5.4), Color("d4ece4"), 3.6, 8.0, true)
	luz(Vector3(-26.0, 2.3, 13.4), Color("d4ece4"), 1.3, 6.0)
	for i in 9:                                        # a areia já desceu os degraus
		esfera(Vector3(0.30 + 0.05 * (i % 3), 0.07, 0.22), Vector3(-25.0 - 0.24 * i, FUNDO + 0.01, 6.1 - 0.12 * (i % 4)), _m_areia)
	placa("SHOPPING", Vector3(-26.0, FUNDO + 2.35, 3.43), 0.0, 0.30, Color("33484c"), "Oswald")
	passagem("E7", Vector3(-26.0, FUNDO + 1.2, 3.55), Vector3(2.6, 2.0, 0.5), "CORREDOR DO SHOPPING — VOLTAR", Vector3(-25.4, FUNDO + 0.05, 4.7), PI)


# ================================================================= g11 · píer
func _pier() -> void:
	var tab := [pbr("weathered_planks", 1.6, Color("b8a890")), pbr("weathered_planks", 1.9, Color("a09078")), pbr("wood_planks_grey", 1.7, Color("c0b8a8"))]
	var est := pbr("bark_brown_02", 1.2, Color("8a7a66"))
	var corda := liso(Color("a89470"), 0.9)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 100
	var z := 22.36
	while z < 127.4:
		var l := 11.0 if z > 121.8 else 8.0
		caixa(Vector3(l + rnd.randf_range(-0.10, 0.10), 0.055, 0.186), Vector3(rnd.randf_range(-0.03, 0.03), _py(z) - 0.028 + rnd.randf_range(-0.004, 0.004), z), tab[rnd.randi() % 3], false, Vector3(-0.09 if z < 30.0 else 0.0, rnd.randf_range(-0.006, 0.006), 0))
		z += 0.2
	caixa(Vector3(7.9, 0.03, 97.6), Vector3(0, 0.925, 78.7), liso(Color("2c231b"), 0.95), false)      # fresta escura, não buraco: some o pontilhado de longe
	for x: float in [-3.3, 0.0, 3.3]:
		caixa(Vector3(0.20, 0.26, 97.4), Vector3(x, 0.82, 78.7), est, false)
	bloqueio(Vector3(8.0, 0.30, 7.85), Vector3(0, 0.49, 26.2), Vector3(-atan2(0.70, 7.7), 0, 0))
	bloqueio(Vector3(8.0, 0.30, 92.2), Vector3(0, 0.85, 76.0))
	bloqueio(Vector3(11.0, 0.30, 5.8), Vector3(0, 0.85, 124.7))
	# estacas, travessas em X e guarda-corpo de corda
	var linhas := {}
	for lado: float in [-1.0, 1.0]:
		for k in 13:
			var zz := 30.0 + k * 8.0
			cilindro(0.17, 3.2, Vector3(lado * 3.75, -0.62, zz), est, false, Vector3.ZERO, 0.15, "", 10)
		for q: float in [0.45, 0.86]:
			linhas["%s|%s" % [lado, q]] = PackedVector3Array()
		var n := 36
		for k in n + 1:
			var zz := 23.6 + k * (121.6 - 23.6) / n
			var y := _py(zz)
			cilindro(0.075, 1.30, Vector3(lado * 3.88, y + 0.45, zz), est, false, Vector3.ZERO, 0.065, "", 9)
			cilindro(0.088, 0.05, Vector3(lado * 3.88, y + 1.11, zz), est, false, Vector3.ZERO, 0.06, "", 9)
			for q: float in [0.45, 0.86]:
				var pts: PackedVector3Array = linhas["%s|%s" % [lado, q]]
				pts.append(Vector3(lado * 3.88, y + q + 0.05, zz))
				if k < n:
					for j in 3:
						var u := (j + 1) / 4.0
						pts.append(Vector3(lado * 3.88, lerpf(y, _py(zz + 2.72), u) + q + 0.05 - 0.13 * sin(PI * u), zz + u * 2.722))
				linhas["%s|%s" % [lado, q]] = pts
		for q: float in [0.45, 0.86]:
			tubo(linhas["%s|%s" % [lado, q]], 0.020, corda, false, false, 6)
		bloqueio(Vector3(0.18, 3.6, 98.4), Vector3(lado * 3.92, 1.2, 72.6))
		bloqueio(Vector3(0.18, 1.6, 5.9), Vector3(lado * 5.42, 1.7, 124.6))
		bloqueio(Vector3(1.6, 1.6, 0.18), Vector3(lado * 4.6, 1.7, 121.9))
		for zz: float in [122.0, 124.6, 127.0]:
			cilindro(0.075, 1.30, Vector3(lado * 5.38, 1.45, zz), est, false, Vector3.ZERO, 0.065, "", 9)
		for q: float in [0.50, 0.91]:
			tubo(PackedVector3Array([Vector3(lado * 3.88, 1.0 + q, 121.6), Vector3(lado * 5.38, 1.0 + q, 122.0), Vector3(lado * 5.38, 0.90 + q, 123.3), Vector3(lado * 5.38, 1.0 + q, 124.6), Vector3(lado * 5.38, 0.90 + q, 125.8), Vector3(lado * 5.38, 1.0 + q, 127.0)]), 0.020, corda, false, false, 6)
	# lampiões
	for q: Array in [[-1.0, 34.0], [1.0, 50.0], [-1.0, 66.0], [1.0, 82.0], [-1.0, 98.0], [1.0, 114.0]]:
		var lado: float = q[0]
		var zz: float = q[1]
		cilindro(0.06, 2.7, Vector3(lado * 3.70, 2.2, zz), est, false, Vector3.ZERO, -1.0, "", 9)
		caixa(Vector3(0.55, 0.07, 0.07), Vector3(lado * 3.45, 3.46, zz), est, false)
		modelo("wooden_lantern_01", Vector3(lado * 3.24, 2.98, zz), 0.3 * lado, {"alt": 0.44, "colide": "", "sombra": false})
		luz(Vector3(lado * 3.16, 3.05, zz), Color("ffcc96"), 3.6, 11.0, true)
	# alguém pescava no pano
	modelo("wooden_stool_01", Vector3(2.7, 1.0, 74.2), 0.3, {"alt": 0.42})
	modelo("wicker_basket_02", Vector3(3.2, 1.0, 75.2), 0.6, {"alt": 0.30, "colide": ""})
	tubo(PackedVector3Array([Vector3(3.2, 1.35, 74.0), Vector3(5.2, 2.5, 74.0), Vector3(6.6, 2.9, 74.1), Vector3(7.4, 2.85, 74.1)]), 0.014, liso(Color("5a4630"), 0.6), false, true, 6)
	fio(Vector3(7.4, 2.85, 74.1), Vector3(7.9, -0.12, 74.3), 0.05, 0.003)
	interagir(Vector3(2.9, 1.45, 74.6), Vector3(1.4, 0.9, 1.4), "CESTO DE PESCA — OLHAR", _cesto)
	for q: Array in [[Vector3(3.12, 1.33, 75.1), 0.4], [Vector3(3.28, 1.34, 75.25), 2.0]]:
		caixa(Vector3(0.24, 0.008, 0.08), q[0], liso(Color("9ab0b0"), 0.8), false, Vector3(0.2, q[1], 0.1))
	modelo("lifebuoy", Vector3(-3.572, 1.62, 66.0), PI * 0.5, {"alt": 0.72, "colide": ""})      # pendurada no poste do lampião
	caixa(Vector3(0.16, 0.025, 0.05), Vector3(-3.58, 2.245, 66.0), est, false)
	modelo("painted_wooden_bench", Vector3(-3.0, 1.0, 90.0), PI * 0.5, {"alt": 0.82, "tinta": Color("b0c4b8")})
	modelo("ocean_buoy", Vector3(4.4, 1.0, 123.6), 0.4, {"alt": 0.95})
	# a parede
	for q: Array in [[-3.4, "16304e"], [-2.9, "264a62"], [3.6, "8ea4a8"]]:
		cilindro(0.12, 0.24, Vector3(q[0], 1.12, 127.0), liso(Color("b4b8b4"), 0.35, 0.6), false)
		cilindro(0.105, 0.01, Vector3(q[0], 1.243, 127.0), liso(Color(str(q[1])), 0.25), false)
	luz(Vector3(0, 2.7, 124.4), Color("ffcc96"), 2.4, 8.0)
	modelo("asy_lantern", Vector3(-4.6, 1.0, 126.6), 0.5, {"alt": 0.42, "colide": ""})
	luz(Vector3(-4.5, 1.5, 126.3), Color("ffcc96"), 1.6, 6.0)
	interagir(Vector3(0.0, 2.2, 127.9), Vector3(5.0, 2.2, 1.0), "HORIZONTE — TOCAR A TINTA", _tocar_horizonte)
	var qm := QuadMesh.new()
	qm.size = Vector2(0.46, 0.46)
	_mao_tinta = malha(qm, Transform3D(Basis(Vector3.UP, PI), Vector3(0.15, 2.42, 128.50)), _aceso(TX + "pra_mao.png", 0.55))
	_mao_tinta.visible = main.marcado("tinta")
	bloqueio(Vector3(12.0, 5.0, 0.4), Vector3(0, 3.2, 127.75))
	alvo_foto("foto_praia", Vector3(-12.0, 11.0, -54.0), 190.0, func() -> bool: return main.feito("marco"), _foto_praia, true)


func _cesto() -> void:
	if not _livre():
		return
	await main.ler("O cesto", "Dois peixes. De papelão, pintados dos dois lados, com um olho só em cada lado para economizar.\n\nA linha desce reta até o pano azul e some numa dobra. O anzol está enganchado na costura.\n\nQuem estava sentado aqui sabia que não tinha mar. Pescava do mesmo jeito.", [], {"papel": "papel_velho"})
	main.anotar("cesto_g11", "No meio do píer, alguém pescava no pano. Os peixes são de papelão.")


func _tocar_horizonte() -> void:
	if not _livre():
		return
	if main.marcado("tinta"):
		main.legenda("Tinta azul, ainda fresca. O mar é uma parede.", 2.6)
		return
	main.marcar("tinta")
	_mao_tinta.visible = true
	main.tocar("borracha_arrasta", -12.0)
	main.anotar("tinta_horizonte", "O horizonte, no fim do píer, é tinta azul fresca numa parede. Por trás, as ondas são de compensado.")
	await main.ler("O horizonte", "Cem metros de madeira e eu encostei no fim do mundo.\n\nNão é água, não é névoa, não é longe. É uma parede pintada de azul, ainda úmida. A tinta sai no meu dedo: azul tão escuro que quase é preto.\n\nOlho para trás e vejo as ondas pelas costas. Compensado cru, sarrafo, prego. De lá elas são o mar. Daqui são só alguém segurando o mar em pé.", [], {"papel": "papel_velho"})
	_atualizar_objetivo()


func _foto_praia() -> void:
	main.falas([["Não tem farol na foto.", 3.0], ["Tem um homem no lugar dele. Do tamanho dele. Segurando a luz.", 4.2]])
	main.anotar("foto_g", "Foto 7: a praia sem farol. No lugar da torre, um homem do tamanho dela, com a luz na mão. O farol é um cargo.")
	_atualizar_objetivo()


# ================================================================= g3 · o farol
func _farol_casca() -> void:
	var n := modelo("f02_farol", F0, 0.0, {"bruto": true, "colide": "malha"})
	_camadas(n, CAMADA_SO_OLHO)
	var l := modelo("f02_farol_lanterna", F0 + Vector3(0, 17.4, 0), 0.0, {"bruto": true, "colide": "malha", "sombra": false})
	_camadas(l, CAMADA_SO_OLHO)
	var v := modelo("f02_farol_vidro", F0 + Vector3(0, 17.4, 0), 0.0, {"bruto": true, "colide": "", "sombra": false})
	_camadas(v, CAMADA_SO_OLHO)
	for k in 12:
		if k != 6:
			var a := k * PI / 6.0
			bloqueio(Vector3(1.32, 2.4, 0.08), F0 + Vector3(sin(a) * 2.434, 17.4 + 2.0, cos(a) * 2.434), Vector3(0, a, 0), true)
	# em volta da galeria
	for k in 24:
		var a := k * TAU / 24.0
		bloqueio(Vector3(1.20, 2.6, 0.10), F0 + Vector3(sin(a) * 4.32, 17.4 + 1.2, cos(a) * 4.32), Vector3(0, a, 0), true)
	placa("10", F0 + Vector3(0, 3.02, 4.62), 0.0, 0.42, Color("5a4a40"), "Oswald")
	modelo("asy_lantern", F0 + Vector3(1.0, 2.75, 4.66), 0.2, {"alt": 0.40, "colide": ""})
	luz(F0 + Vector3(0.6, 2.7, 5.1), Color("ffd09c"), 2.8, 9.0, true)
	_pedra(Vector3(-5.3, 3.12, -49.0), -0.95)


func _na_volta(u: float, r := 1.42) -> Vector3:
	var a := deg_to_rad(88.0 + 1170.0 * u)
	return F0 + Vector3(sin(a) * r, 14.9 * u + 0.05, cos(a) * r)


func _farol_dentro() -> void:
	var tab := _tab()
	var ferro := liso(Color("24282a"), 0.5, 0.5)
	piso(F0.x - 3.6, F0.z - 3.6, F0.x + 3.6, F0.z + 3.6, F0.y + 0.012, pbr("stone_block_wall", 1.8, Color("8a8478")), 0.012)
	escada_caracol(F0, 2.12, 14.9, 3.25, tab, 0.24, deg_to_rad(88.0))
	var pts := PackedVector3Array()
	for i in 181:
		var u := i / 180.0
		pts.append(_na_volta(u, 2.13) + Vector3(0, 0.92, 0))
	tubo(pts, 0.022, ferro, false, false, 7)
	for i in range(0, 181, 4):
		cilindro(0.010, 0.92, pts[i] - Vector3(0, 0.46, 0), ferro, false, Vector3.ZERO, -1.0, "", 6)
	for q: Array in [[0.08, 2.6], [0.33, 2.6], [0.58, 2.6]]:      # lâmpadas de parede
		var p := _na_volta(q[0], 3.05 - 0.35 * float(q[0])) + Vector3(0, 2.25, 0)
		esfera(Vector3(0.08, 0.11, 0.08), p, liso(Color("ffcf90"), 0.4, 0.0, 3.4))
		luz(p.lerp(Vector3(F0.x, p.y, F0.z), 0.30), Color("ffcf9a"), float(q[1]) * 0.62, 7.5, true)
	# térreo: caixotes, corda, latas de óleo
	modelo("wooden_crate_01", F0 + Vector3(-2.5, 0.01, 1.0), 0.3, {"alt": 0.46})
	modelo("wooden_crate_02", F0 + Vector3(-2.6, 0.01, 0.1), 0.1, {"alt": 0.40})
	modelo("barrel", F0 + Vector3(-1.7, 0.01, 2.3), 0.3, {"alt": 0.85})
	modelo("lifebuoy", F0 + Vector3(-3.35, 1.6, -0.6), PI * 0.5, {"alt": 0.7, "colide": ""})
	# sala de serviço
	var s := Vector3(F0.x, SERV, F0.z)
	escada_reta(s + Vector3(-1.55, 0, 1.75), 0.0, 0.80, 2.5, 2.85, tab)
	for k in 12:                                       # beirada do caracol: guarda de ferro onde não se passa
		var a0 := deg_to_rad(5.0 + k * 14.0)
		var a1 := deg_to_rad(5.0 + (k + 1) * 14.0)
		var p0 := s + Vector3(sin(a0) * 2.26, 0, cos(a0) * 2.26)
		var p1 := s + Vector3(sin(a1) * 2.26, 0, cos(a1) * 2.26)
		caixa(Vector3(p0.distance_to(p1) + 0.02, 0.04, 0.04), (p0 + p1) * 0.5 + Vector3(0, 0.95, 0), ferro, false, Vector3(0, (a0 + a1) * 0.5, 0))
		cilindro(0.016, 0.95, p0 + Vector3(0, 0.475, 0), ferro, false, Vector3.ZERO, -1.0, "", 6)
		bloqueio(Vector3(p0.distance_to(p1) + 0.05, 1.1, 0.06), (p0 + p1) * 0.5 + Vector3(0, 0.55, 0), Vector3(0, (a0 + a1) * 0.5, 0), true)
	guarda(s + Vector3(0.06, 0, 0.35), s + Vector3(0.18, 0, 2.2), ferro, null, 0.95, 0.9)
	modelo("f02_uni_faroleiro", s + Vector3(-2.62, 0.95, -0.95), PI * 0.5, {"alt": 1.35, "colide": "", "sombra": false})
	caixa(Vector3(1.05, 0.05, 0.42), s + Vector3(-0.35, 0.80, 2.42), tab, false, Vector3(0, 0.10, 0))
	for x: float in [-0.8, 0.1]:
		caixa(Vector3(0.05, 0.8, 0.36), s + Vector3(x, 0.40, 2.42), tab, false)
	bloqueio(Vector3(1.1, 0.9, 0.45), s + Vector3(-0.35, 0.45, 2.45))
	caixa(Vector3(0.40, 0.045, 0.30), s + Vector3(-0.42, 0.85, 2.38), liso(Color("d8cdb2"), 0.9), false, Vector3(0, 0.16, 0))
	caixa(Vector3(0.42, 0.012, 0.32), s + Vector3(-0.42, 0.83, 2.38), liso(Color("4a2a22"), 0.7), false, Vector3(0, 0.16, 0))
	modelo("asy_oil_lamp", s + Vector3(0.02, 0.825, 2.44), 0.0, {"alt": 0.34, "colide": ""})
	luz(s + Vector3(-0.30, 1.55, 1.55), Color("ffcf9a"), 1.25, 6.0, true)
	interagir(s + Vector3(-0.42, 0.95, 2.30), Vector3(0.8, 0.5, 0.6), "LIVRO DE PONTO — LER", _livro_ponto)


func _livro_ponto() -> void:
	if not _livre():
		return
	var fim := "\n\nNa última linha, a data de amanhã já está preenchida. E a de depois de amanhã também. E a outra, também."
	if main.feito("marco"):
		fim = "\n\nA linha de hoje mudou. A letra é a mesma, inclinada para a direita. O nome é o meu."
	await main.ler("Livro de ponto do farol", "Um caderno grosso aberto na bancada, com o lápis preso por um barbante.\n\nQuarenta anos de páginas, todas com a mesma letra. Entrada ao anoitecer, saída nunca." + fim, [], {"letra": "mao", "papel": "papel_velho"})
	main.anotar("livro_ponto", "Livro de ponto do farol: quarenta anos na mesma letra, e os próximos dias já preenchidos.")


func _lanterna() -> void:
	# o vidro do mar (lado sul): riscado por fora, com sal por cima
	var c := F0 + Vector3(0, 17.4 + 1.60, 2.434)
	var q := QuadMesh.new()
	q.size = Vector2(1.24, 1.30)
	var limpo := QuadMesh.new()
	limpo.size = Vector2(1.24, 2.26)
	malha(limpo, Transform3D(Basis.IDENTITY, F0 + Vector3(0, 17.4 + 2.04, 2.436)), vidro()).layers = CAMADA_SO_OLHO
	var mr := StandardMaterial3D.new()
	mr.albedo_texture = load(TX + "pra_risco.png")
	mr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mr.cull_mode = BaseMaterial3D.CULL_DISABLED
	mr.roughness = 0.9
	mr.emission_enabled = true
	mr.emission_texture = mr.albedo_texture
	mr.emission_energy_multiplier = 0.55
	malha(q, Transform3D(Basis(Vector3.UP, PI), c + Vector3(0, 0, 0.012)), mr)
	_m_sal = ShaderMaterial.new()
	_m_sal.shader = load("res://shaders/fita02/sal.gdshader")
	_m_sal.set_shader_parameter("crosta", load(TX + "pra_sal.png"))
	_m_sal.set_shader_parameter("limpo", 1.0 if main.marcado("epitafio") else 0.0)
	malha(q, Transform3D(Basis.from_scale(Vector3(1.06, 1.06, 1)), c + Vector3(0, 0, 0.035)), _m_sal)
	for k: int in [1, 2, 11, 10, 3]:                   # sal também nos vizinhos, sem nada por baixo
		var a := k * PI / 6.0
		var ms := _m_sal.duplicate() as ShaderMaterial
		ms.set_shader_parameter("limpo", 0.22 + 0.07 * k if k < 6 else 0.30)
		var s := malha(q, Transform3D(Basis(Vector3.UP, a), F0 + Vector3(sin(a) * 2.47, 17.4 + 1.6, cos(a) * 2.47)), ms)
		s.layers = CAMADA_SO_OLHO
	_epi_fora = interagir(c + Vector3(0, -0.05, 0.30), Vector3(1.3, 1.5, 0.45), "VIDRO DO FAROL — LIMPAR O SAL", _vidro_fora)
	if main.marcado("epitafio"):
		Fita02Andar.prompt(_epi_fora, "VIDRO DO FAROL — LER O EPITÁFIO", true)
	interagir(c + Vector3(0, -0.05, -0.22), Vector3(1.2, 1.4, 0.30), "VIDRO — OLHAR", _vidro_dentro)
	var f := CylinderShape3D.new()
	f.radius = 0.86
	f.height = 3.0
	solido(f, Transform3D(Basis.IDENTITY, F0 + Vector3(0, 17.4 + 1.5, 0)), true)
	luz(Vector3(F0.x, NF + 2.7, F0.z - 1.2), Color("ffe0a8"), 1.5, 6.0)


func _vidro_dentro() -> void:
	if not _livre():
		return
	if not main.marcado("epitafio"):
		main.falas([["Tem coisa riscada neste vidro. Por fora, embaixo do sal.", 3.0], ["Daqui sai tudo ao contrário. E o sal só sai do lado de lá.", 3.2]])
		return
	await main.ler("Por dentro", "Daqui as letras andam para trás. Quem riscou estava na galeria, com o mar nas costas, e escreveu para quem viesse de fora.", [S5 + "507/RAM-507_garrancho.png"], {"letra": "mao", "papel": "papel_velho"})


func _vidro_fora() -> void:
	if not _livre():
		return
	if main.marcado("epitafio"):
		await _ler_epitafio()
		return
	if not main.tem("solvente"):
		main.tocar("erro", -10.0)
		main.falas([["Uma crosta de sal, dura como gesso. Tem coisa escrita embaixo.", 3.2], ["O solvente da farmácia tira isso. Era para eu ter trazido.", 3.2]])
		return
	main.gastar("solvente")
	main.marcar("epitafio")
	main.tocar("esfrega", -6.0)
	main.trocando = true
	main.player.set_travel_lock(true)
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: _m_sal.set_shader_parameter("limpo", v), 0.0, 1.0, 2.6)
	await tw.finished
	main.player.set_travel_lock(false)
	main.trocando = false
	Fita02Andar.prompt(_epi_fora, "VIDRO DO FAROL — LER O EPITÁFIO", true)
	await _ler_epitafio()
	main.pista("g3", "g4")
	main.pista("g3", "h13")
	main.diario("507")
	_atualizar_objetivo()


const CORREDORES := "corredor do sino, sem saída\ncorredor da água, volta ao começo\ncorredor das três portas, fechadas\ncorredor do espelho, não olhar\ncorredor frio, dois dias a pé\ncorredor da escada partida\ncorredor do trigo seco\ncorredor sem teto, sem céu\ncorredor das vozes, tapar os ouvidos\ncorredor do poço, sem fundo\ncorredor estreito, passar de lado"

func _ler_epitafio() -> void:
	await main.ler("Riscado por fora", "Ponta de faca no vidro. É o recado de alguém que andou por todos os corredores, contou as pedras uma por uma e parou. Pede para não ser chamado por outro nome.\n\nNas beiradas, de lado, tem mais.", [TX + "pra_garrancho_fora.jpg"], {"letra": "mao", "papel": "papel_velho"})
	await main.ler("As beiradas", CORREDORES + "\n\nOnze. Lá embaixo, a leste do farol, as cercas fazem onze corredores.", [], {"letra": "mao", "papel": "papel_velho"})
	main.anotar("epitafio_g3", "Epitáfio no vidro do farol: ele contou as pedras uma por uma e parou. Onze corredores nas dunas a leste: sino (sem saída), água (volta ao começo), três portas (fechadas), espelho (não olhar), frio (dois dias a pé), escada partida, trigo seco, sem teto e sem céu, vozes (tapar os ouvidos), poço (sem fundo), estreito (passar de lado).")


# ================================================================= o facho e o Faroleiro
func _facho() -> void:
	_pivo = Node3D.new()
	_pivo.position = LAMP
	_pivo.rotation.y = 2.6
	add_child(_pivo)
	_cunha = Node3D.new()
	_cunha.rotation.x = deg_to_rad(-38.0)
	_pivo.add_child(_cunha)
	_feixe = SpotLight3D.new()
	_feixe.light_color = Color("fff0c8")
	_feixe.light_energy = 95.0
	_feixe.spot_range = 170.0
	_feixe.spot_angle = 41.0
	_feixe.spot_angle_attenuation = 0.12
	_feixe.spot_attenuation = 0.72
	_feixe.shadow_enabled = true
	_feixe.shadow_blur = 0.6
	_feixe.shadow_bias = 0.08
	_feixe.shadow_caster_mask = 0xFFFFFFFF & ~CAMADA_SO_OLHO
	_feixe.light_cull_mask = 0xFFFFF & ~CAMADA_SO_OLHO      # não acende a própria torre por dentro
	var im := Image.create(512, 512, false, Image.FORMAT_RGB8)
	for x in 512:
		var u := absf((x + 0.5) / 256.0 - 1.0) * tan(deg_to_rad(41.0))
		var v := 1.0 - smoothstep(ABRE * 0.62, ABRE * 1.06, u)
		if v > 0.0:
			im.fill_rect(Rect2i(x, 0, 1, 512), Color(v, v, v))
	_feixe.light_projector = ImageTexture.create_from_image(im)
	_cunha.add_child(_feixe)
	_m_lamina = ShaderMaterial.new()
	_m_lamina.shader = load("res://shaders/fita02/farol.gdshader")
	_m_lamina.set_shader_parameter("abre", ABRE)
	_m_lamina.set_shader_parameter("alto", ALTO_F)
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var mi := _pe(_cunha, q, Transform3D.IDENTITY, _m_lamina)
	mi.custom_aabb = AABB(Vector3.ONE * -600.0, Vector3.ONE * 1200.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# o aparelho gira junto (a frente dele é o olho-de-boi)
	_lente_no = Node3D.new()
	_lente_no.rotation.y = PI
	_pivo.add_child(_lente_no)
	var ap := cena("f02_farol_lente").instantiate() as Node3D
	ap.position.y = NF - LAMP.y
	_lente_no.add_child(ap)
	_sem_sombra(ap)
	var olho: Node3D = null
	if not main.tem("lente"):
		olho = Node3D.new()
		var le := cena("f02_lente").instantiate() as Node3D
		var cx := caixa_de(le)
		var k := 0.80 / maxf(cx.size.x, cx.size.y)
		le.scale = Vector3.ONE * k
		le.position = -cx.get_center() * k
		olho.add_child(le)
		olho.position = Vector3(0, 0, 0.78)
		_lente_no.add_child(olho)
		_sem_sombra(olho)
	_camadas(_lente_no, CAMADA_SO_OLHO)
	_lente_area = pegar("lente", LAMP, Vector3(2.0, 1.4, 2.0), olho, _pegou_lente)
	if _lente_area != null:
		Fita02Andar.prompt(_lente_area, "LENTE DO FAROL — PEGAR", not _farol)
	_som_facho = som3d("facho", LAMP, -8.0, 90.0, true, _farol)
	som3d("amb_farol", LAMP + Vector3(0, -1.5, 0), -16.0, 12.0)
	_aplica_farol()


func _aplica_farol() -> void:
	_feixe.light_energy = 95.0 * _forca
	_feixe.visible = _forca > 0.01
	_m_lamina.set_shader_parameter("forca", 0.115 * _forca)
	for m: Node in _cunha.get_children():
		if m is MeshInstance3D:
			(m as MeshInstance3D).visible = _forca > 0.01
	_m_ceu.set_shader_parameter("farol", _forca)


func _pegou_lente() -> void:
	main.falas([["A lente do farol. Pesada, fria, parte a luz da lua em três.", 3.0], ["Seis quilos de coisa que deixa tudo do tamanho que devia ser.", 2.8]])
	_atualizar_objetivo()


## Pedra em pé onde o facho escreve. Todas mostram a mesma coisa.
func _pedra(em: Vector3, yaw: float) -> void:
	modelo("f02_menir", em, yaw, {"bruto": true, "colide": ""})
	var b := Basis(Vector3.UP, yaw)
	bloqueio(Vector3(1.0, 2.4, 0.6), em + Vector3(0, 1.1, 0), Vector3(0, yaw, 0))
	var l := placa("", em + b * Vector3(0, 1.36, 0.325), yaw, 0.21, Color("fff2d2"), "PatrickHand", 0.75)
	l.line_spacing = 6.0
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pedras.append(l)
	_pedra_luz.append(luz(em + b * Vector3(0, 1.5, 0.9), Color("ffe0a0"), 0.35, 4.0))
	interagir(em + b * Vector3(0, 1.3, 0.48), Vector3(1.1, 1.5, 0.6) if absf(sin(yaw)) < 0.7 else Vector3(0.6, 1.5, 1.1), "PEDRA — PASSAR A MÃO", _raspar)


func _escreve_pedra() -> void:
	var s := LETRAS.substr(0, _letra_n)
	for l in _pedras:
		l.text = s if s.length() <= 7 else s.substr(0, 7) + "\n" + s.substr(7)


func _gravar() -> void:
	_letra_n += 1
	_escreve_pedra()
	main.tocar("grava_letra", -5.0, 0.85 + 0.02 * _letra_n)
	main.tremer(0.10, 0.25)
	for l in _pedra_luz:
		l.light_energy = 3.0
	if not _avisou:
		_avisou = true
		main.falas([["A luz passou por cima de mim. E alguém riscou uma pedra.", 3.4], ["Uma letra só. A minha primeira.", 2.8]])
		main.anotar("facho_g", "Quando a luz do farol me pega, uma pedra ganha uma letra do meu nome. Atrás de duna, cerca ou parede ela não me acha. Passar a mão na pedra apaga.")
	elif _letra_n == 9:
		main.legenda("Já dá para ler o meu nome quase inteiro. Preciso achar uma pedra e apagar.", 4.0)
	if _letra_n >= LETRAS.length():
		_letra_n = 0
		_escreve_pedra()
		main.capturar("O NOME INTEIRO NA PEDRA. ELE DESCEU PARA BUSCAR.", "", _far)


func _raspar() -> void:
	if not _livre():
		return
	if _letra_n == 0:
		main.legenda("Uma pedra em pé, com uma face lisa. Lisa demais. Está esperando.", 3.2)
		return
	_letra_n = 0
	_escreve_pedra()
	main.tocar("borracha_arrasta", -8.0)
	main.falas([["Passei a mão. As letras saíram como pó.", 2.6], ["Agora ele vai ter que começar do O.", 2.6]])


func _faroleiro() -> void:
	_far = Node3D.new()
	add_child(_far)
	var c := cena("cri_faroleiro").instantiate() as Node3D
	_far.add_child(c)
	_far_anim = c.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _far_anim != null:
		_far_anim.get_animation("andar").loop_mode = Animation.LOOP_LINEAR
		_far_anim.play("andar", -1, 0.9)
	_far_luz = OmniLight3D.new()      # a luz do lampião que ele leva na mão esquerda
	_far_luz.position = Vector3(0.42, 1.0, 0.42)
	_far_luz.light_color = Color("ffbe70")
	_far_luz.light_energy = 1.6
	_far_luz.omni_range = 6.0
	_far_luz.shadow_enabled = true
	_far_luz.light_cull_mask = 0xFFFFF & ~CORPO
	_far.add_child(_far_luz)
	_camadas(_far, CORPO)
	var bri := OmniLight3D.new()
	bri.position = Vector3(0.55, 1.25, 0.95)
	bri.light_color = Color("ffbe70")
	bri.light_energy = 0.55
	bri.omni_range = 2.6
	bri.light_cull_mask = CORPO
	_far.add_child(bri)
	if not _farol:
		_far_i = 6
		_far.position = Vector3(RONDA[6].x, 0.3, RONDA[6].y)
		_far_luz.light_energy = 6.0
		_far_luz.omni_range = 11.0
	# o que a foto mostra no lugar da torre
	_gigante = Node3D.new()
	_gigante.position = F0 + Vector3(0, -0.4, 0)
	_gigante.scale = Vector3.ONE * 13.0
	add_child(_gigante)
	var gg := cena("cri_faroleiro").instantiate() as Node3D
	_gigante.add_child(gg)
	var an := gg.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if an != null:
		an.play("parado")
		an.seek(0.4, true)
		an.stop(true)
	var es := gg.find_child("*keleton*", true, false) as Skeleton3D
	if es == null:
		for s: Node in gg.find_children("*", "Skeleton3D", true, false):
			es = s as Skeleton3D
	if es != null:
		var o := es.find_bone("braco_D")
		var pai := es.get_bone_parent(o)
		var g := es.get_bone_global_pose(o)
		var alvo := Basis(Vector3.BACK, 2.55) * g.basis            # braço direito para cima, segurando a luz
		es.set_bone_pose_rotation(o, (es.get_bone_global_pose(pai).basis.inverse() * alvo).get_rotation_quaternion())
		es.force_update_all_bone_transforms()
		var mao := es.get_bone_global_pose(es.find_bone("mao_D")).origin
		var esf := SphereMesh.new()
		esf.radius = 0.10
		esf.height = 0.22
		_pe(_gigante, esf, _tm(es.transform * mao + Vector3(0, 0.10, 0.05)), liso(Color("fff0c0"), 0.4, 0.0, 9.0))
	for mi: Node in gg.find_children("*", "MeshInstance3D", true, false):
		var m3 := mi as MeshInstance3D
		for i in m3.mesh.get_surface_count():
			var mt := m3.mesh.surface_get_material(i)
			if mt is BaseMaterial3D:
				var t := mt.duplicate() as BaseMaterial3D
				t.rim_enabled = true
				t.rim = 1.0
				t.rim_tint = 0.3
				t.emission_enabled = true
				t.emission = Color(0.055, 0.065, 0.085)
				m3.set_surface_override_material(i, t)
	_camadas(_gigante, CAMADA_FOTO)
	_sem_sombra(_gigante)
	_gigante.visible = not _farol


# ================================================================= g2 · os onze corredores
func _pilha(em: Vector3, n: int) -> void:
	for i in n:
		var a := i * 2.4
		var r := 0.0 if n == 1 else 0.23
		var k := 1.45 * (1.0 + 0.12 * sin(i * 5.0))
		if n > 3 and i == n - 1:
			por("f02_seixo", em + Vector3(0, 0.19, 0), a, Vector3.ONE * k, "", Color("b4ada0"))
		else:
			por("f02_seixo", em + Vector3(cos(a) * r, 0, sin(a) * r), a, Vector3.ONE * k, "", Color("b4ada0"))


func _corredores() -> void:
	# contagem de pedras no caminho certo: 1, 2, 3, 4 (e 5 na cova)
	for q: Array in [[15.6, -49.0, 1], [43.0, -44.7, 2], [65.7, -31.6, 3], [52.3, -12.8, 4]]:
		_pilha(no_chao(q[0], q[1]), q[2])
	# sino: sem saída
	modelo("f02_sino", no_chao(31.6, -65.2, -0.05), PI * 0.5 - 0.1, {"bruto": true, "colide": ""})
	bloqueio(Vector3(0.6, 2.4, 2.2), no_chao(31.8, -65.2, 1.2))
	interagir(no_chao(31.3, -65.1, 1.5), Vector3(1.2, 1.3, 1.6), "SINO — TOCAR", _tocar_sino)
	# três portas: fechadas
	for i in 3:
		var p := no_chao(18.1 + i * 1.75, -35.3 + (0.35 if i == 1 else 0.0), -0.04)
		modelo("f02_cabine_%d" % (i + 1), p, PI + (i - 1) * 0.10, {"bruto": true})
		placa(["1", "2", "3"][i], p + Vector3(0, 2.02, -0.66), PI, 0.16, Color("3a2a24"), "Oswald")
		interagir(p + Vector3(0, 1.15, -0.72), Vector3(1.0, 1.7, 0.5), "CABINE %d — BATER" % (i + 1), _bater.bind(i))
	# água: volta ao começo
	agua(12.0, -39.6, 41.0, -24.5, 1.115, {"cor": Color(0.08, 0.15, 0.16), "funda": Color(0.03, 0.07, 0.08), "turva": 1.0, "onda": 0.35, "brilho": 0.0, "caustica": 0.10, "refracao": 0.02, "beirada": 0.03})
	_reflexo(Vector3(26.5, 3.2, -32.0), Vector3(30.0, 5.0, 16.0))
	som3d("agua_lago", Vector3(25.0, 1.3, -28.2), -14.0, 16.0)
	# espelho: não olhar
	var pm := no_chao(57.6, -63.7, -0.02)
	modelo("f02_moldura", pm, -PI * 0.5 - 0.15, {"bruto": true, "colide": ""})
	bloqueio(Vector3(0.4, 2.4, 1.6), pm + Vector3(0.1, 1.2, 0))
	var espe := Fita02Espelhos.new()
	add_child(espe)
	var by := Basis(Vector3.UP, -PI * 0.5 - 0.15)
	espe.por(pm + by * Vector3(0, 1.075, 0.02) + Vector3(0, 0.0, 0), -PI * 0.5 - 0.15, Vector2(1.20, 2.10))
	espe.oribela()
	var atras := cena("cri_faroleiro").instantiate() as Node3D
	atras.position = no_chao(53.0, -62.0)
	atras.rotation.y = PI * 0.5 + 0.2
	add_child(atras)
	var aa := atras.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if aa != null:
		aa.play("parado")
	_camadas(atras, Fita02Espelhos.CAMADA_ESPELHO)
	_sem_sombra(atras)
	# vozes: tapar os ouvidos
	for q: Array in [[47.6, -43.9, 2.6], [52.4, -47.6, 0.2], [57.4, -46.1, 2.9], [62.2, -43.4, 4.0], [65.1, -39.0, 4.7]]:
		modelo("f02_corneta", no_chao(q[0], q[1], -0.3), q[2], {"bruto": true, "colide": "", "esc": 0.86})
	som3d("amb_ruido", no_chao(56.0, -46.5, 2.4), -22.0, 14.0)
	# poço: sem fundo
	modelo("f02_poco", no_chao(78.9, -43.9), 0.8, {"bruto": true, "colide": ""})
	bloqueio(Vector3(2.0, 1.2, 2.0), no_chao(78.9, -43.9, 0.5), Vector3(0, 0.8, 0))
	interagir(no_chao(78.4, -43.4, 1.0), Vector3(1.9, 1.0, 1.9), "POÇO — OLHAR", _olhar_poco)
	# escada partida
	modelo("f02_escada_partida", no_chao(51.4, -31.9, -0.05), -PI * 0.5, {"bruto": true, "colide": ""})
	bloqueio(Vector3(2.6, 2.6, 1.6), no_chao(49.5, -31.9, 1.2))
	# corredor frio: dois dias a pé
	particulas("garoa", Vector3(27.0, 3.4, -17.0), Vector3(28.0, 4.0, 3.0), 260)
	luz(Vector3(20.0, 2.4, -17.0), Color("9cc4f0"), 1.6, 9.0)
	luz(Vector3(34.0, 2.4, -17.0), Color("9cc4f0"), 1.3, 9.0)
	som3d("vento_alcapao", Vector3(24.0, 2.0, -17.0), -13.0, 17.0)
	for i in 7:
		cilindro(0.035, 0.7, no_chao(13.4, -17.0, 0.07) + Vector3(cos(i * 0.9) * 0.10, 0, sin(i * 0.9) * 0.10), liso(Color("1c1814"), 0.95), false, Vector3(1.3, i * 0.9, 0))
	caixa(Vector3(0.75, 0.05, 1.8), no_chao(14.6, -17.7, 0.04), pbr("rough_linen", 0.8, Color("5a6470")), false, Vector3(0, 0.3, 0))
	interagir(no_chao(13.6, -17.0, 0.5), Vector3(1.6, 1.0, 2.2), "ACAMPAMENTO — OLHAR", _acampamento)
	# iluminação de caminho: lampiões baixos nas bifurcações
	for q: Array in [[12.6, -52.2], [41.9, -48.0], [61.9, -35.6], [54.1, -13.2], [-19.3, -29.4], [-10.6, -39.0], [-7.4, -18.0], [-20.6, -8.6]]:
		var p := no_chao(q[0], q[1])
		cilindro(0.045, 1.35, p + Vector3(0, 0.62, 0), _tab(), false, Vector3(0.04, 0, 0.03), -1.0, "", 8)
		modelo("asy_lantern", p + Vector3(0, 1.27, 0), q[0], {"alt": 0.36, "colide": ""})
		luz(p + Vector3(0, 1.55, 0), Color("ffcb94"), 2.3, 7.5, true)


func _tocar_sino() -> void:
	if not _livre():
		return
	main.tocar("sino_badala", -3.0)
	if _farol:
		_corre = 5.0
		main.legenda("O facho virou para cá.", 2.6)
	else:
		main.legenda("Ninguém. O sino termina sozinho.", 2.6)


func _bater(i: int) -> void:
	if not _livre():
		return
	main.tocar("porta_bate", -14.0, 1.3)
	await main.esperar(1.1)
	match i:
		0:
			main.legenda("Nada.", 1.8)
		1:
			main.tocar("porta_bate", -18.0, 1.1)
			main.legenda("Bateram de volta. O mesmo tanto de vezes.", 3.0)
		2:
			main.legenda("Ocupado.", 2.4, "Dentro da cabine")


func _olhar_poco() -> void:
	if not _livre():
		return
	main.tocar("agua_lago", -26.0, 0.6)
	main.falas([["Joguei uma pedrinha.", 1.8], ["...", 2.4], ["Ainda não chegou.", 2.8]])


func _acampamento() -> void:
	if not _livre():
		return
	await main.ler("No fim do corredor frio", "Uma fogueira apagada, um pano no chão, uma lata aberta com faca. Na cerca, dois riscos.\n\nDois dias a pé, ele escreveu. Eu levei um minuto.\n\nOu o corredor encolheu, ou ele veio muito devagar.", [], {"letra": "mao", "papel": "papel_velho"})
	main.anotar("frio_g2", "Fim do corredor frio: um acampamento velho e dois riscos na cerca. Não tem passagem.")


# ================================================================= g7 · barraca
func _barraca_6() -> void:
	barraca(no_chao(-37.6, -16.9), deg_to_rad(162.0))
	modelo("wooden_crate_01", no_chao(-34.4, -16.7), 0.5, {"alt": 0.44})
	modelo("f02_lampiao", no_chao(-34.4, -16.7, 0.44), 0.2, {"alt": 0.34, "colide": ""})
	luz(no_chao(-34.7, -17.2, 1.1), Color("ffc68c"), 2.2, 7.0, true)
	modelo("dry_branches_medium_01", no_chao(-39.6, -21.4), 0.4, {"alt": 0.4, "colide": ""})


# ================================================================= g8 e g9 · marco de pedra e degraus da ressaca
func _marco() -> void:
	var pe := pbr("rock_boulder_dry", 1.3, Color("b0a898"))
	for q: Array in [[Vector3(0, 0.10, 0), Vector3(1.9, 0.44, 1.5)], [Vector3(0, 0.36, 0), Vector3(1.3, 0.36, 1.0)]]:
		caixa(q[1], MARCO + (q[0] as Vector3), pe)
	for i in 6:
		var a := deg_to_rad(110.0 + i * 28.0)
		por("f02_rocha_%d" % (1 + i % 3), MARCO + Vector3(cos(a) * 2.5, -0.1, -sin(a) * 1.6), a * 3.0, Vector3.ONE * (0.55 + 0.12 * (i % 3)))
	_marco_no = Node3D.new()
	_marco_no.position = MARCO + Vector3(0, 0.50, 0)
	add_child(_marco_no)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/fita02/marco.json"))
	var n := cena("f02_marco").instantiate() as Node3D
	var y := 0.0
	for k in range(7, -1, -1):
		var i := int(d["ordem"][k])
		var h := float(d["alt"][i - 1])
		var l := n.find_child("l%d" % i, true, false) as MeshInstance3D
		l.owner = null
		l.get_parent().remove_child(l)
		l.set_surface_override_material(0, _face_lasca(i))
		l.transform = Transform3D(Basis(Vector3.BACK, PI if d["vira"][k] else 0.0), Vector3(0, y + h * 0.5, 0))
		_marco_no.add_child(l)
		y += h + 0.004
	n.free()
	_marco_no.visible = not _farol
	interagir(MARCO + Vector3(0, 0.75, 0.85), Vector3(1.7, 1.3, 0.8), "BASE DE PEDRA — OLHAR", _montar)
	luz(MARCO + Vector3(1.9, 1.5, 1.6), Color("ffcb94"), 3.0, 9.0, true)
	cilindro(0.045, 1.35, MARCO + Vector3(1.95, 0.6, 1.5), _tab(), false, Vector3.ZERO, -1.0, "", 8)
	modelo("asy_lantern", MARCO + Vector3(1.95, 1.26, 1.5), 0.0, {"alt": 0.36, "colide": ""})
	_pedra(no_chao(-46.9, -38.6), -1.0)
	# o ralo: a própria duna afunda e abre a boca (areia.gdshader); aqui embaixo, a escada
	var plano := PackedVector3Array()
	var ladeira := PackedVector3Array()
	for i in 24:
		for j in 40:
			var x := -57.0 + i * 0.25
			var z := -46.0 + j * 0.25
			var c := [Vector2(x, z), Vector2(x + 0.25, z), Vector2(x + 0.25, z + 0.25), Vector2(x, z + 0.25)]
			for k: int in [0, 1, 2, 0, 2, 3]:
				var p: Vector2 = c[k]
				plano.append(Vector3(p.x, alt(p.x, p.y), p.y))
				var f := Vector2(maxf(absf(p.x - RALO.x) - 1.30, 0.0), maxf(absf(p.y - RALO.z + 0.13) - 2.60, 0.0)).length() / LADEIRA
				var s := maxf(0.0, 1.0 - f)
				ladeira.append(Vector3(p.x, alt(p.x, p.y) - QUEDA * s * s * (3.0 - 2.0 * s), p.y))
	var sp := ConcavePolygonShape3D.new()
	sp.backface_collision = true
	sp.set_faces(plano)
	_tampa = solido(sp, Transform3D.IDENTITY)
	var sl := ConcavePolygonShape3D.new()
	sl.backface_collision = true
	sl.set_faces(ladeira)
	_ladeira = solido(sl, Transform3D.IDENTITY)
	var pp := pbr("rock_wall_08", 1.6, Color(1.5, 1.45, 1.35))
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.34, 3.6, 5.6), RALO + Vector3(s * 1.36, -2.32, -0.12), pp)
		caixa(Vector3(0.40, 0.13, 5.6), RALO + Vector3(s * 1.38, -0.49, -0.12), pe, false)
	caixa(Vector3(3.0, 3.6, 0.34), RALO + Vector3(0, -2.32, -2.72), pp)
	caixa(Vector3(3.16, 0.13, 0.40), RALO + Vector3(0, -0.49, -2.74), pe, false)
	caixa(Vector3(3.0, 3.6, 0.34), RALO + Vector3(0, -2.52, 2.46), pp)
	for i in 14:
		caixa(Vector3(2.42, 0.24, 0.40), RALO + Vector3(0, -0.72 - i * 0.215, 2.10 - i * 0.34), pe, false)
	modelo("asy_lantern", RALO + Vector3(0.95, -1.03, 1.42), 0.4, {"alt": 0.36, "colide": ""})
	_pit_luz2 = luz(RALO + Vector3(0.75, -0.42, 1.25), Color("ffcf9a"), 0.0 if _farol else 1.7, 5.0)
	piso(RALO.x - 1.4, RALO.z - 2.7, RALO.x + 1.4, RALO.z + 2.5, -3.0, liso(Color("0c0d0f"), 0.9), 0.2)
	bloqueio(Vector3(2.4, 3.0, 4.7), RALO + Vector3(0, -1.0, -0.15), Vector3.ZERO, true)
	_pit_luz = luz(RALO + Vector3(0, -2.0, -1.4), Color("9ab8e0"), 0.0 if _farol else 2.6, 6.0)
	_tampa.disabled = not _farol
	_ladeira.disabled = _farol
	var e8 := passagem("E8", RALO + Vector3(0, -0.15, 0.9), Vector3(2.4, 1.3, 2.4), "DEGRAUS DE PEDRA — DESCER", RALO + Vector3(0, 0.05, 4.6), PI, RALO + Vector3(1.17, -1.5, 0.4), -PI * 0.5)
	e8.set_meta("quando_aberto", true)
	if _farol:
		e8.collision_layer = 0
	_e8 = e8


var _e8: Area3D


func _montar() -> void:
	if not _livre():
		return
	if main.feito("marco"):
		main.legenda("A pedra está inteira. Quem devia ficar de pé era ela, não o farol.", 3.6)
		return
	var tem := []
	if main.tem("lascas_a"):
		tem += LASCAS_A
	if main.tem("lascas_b"):
		tem += LASCAS_B
	if tem.is_empty():
		await main.ler("A base de pedra", "Um encaixe vazio, do tamanho de uma pedra em pé. Quebrada rente: os cacos não estão aqui.\n\nEm volta, a areia é lisa demais. Nem vento passou.", [], {"papel": "papel_branco"})
		main.anotar("base_g8", "Oeste das dunas: uma base de pedra com o encaixe vazio. A pedra que ficava ali foi quebrada e levada.")
		return
	var c := Fita02Lascas.new()
	c.main = main
	c.tem = tem
	c.set_meta("robo_espera", true)
	var ok: Variant = await main.janela(c)
	if ok == true:
		await _erguer()
	elif tem.size() == 4:
		main.legenda("Quatro pedaços não param em pé. Falta a outra metade.", 3.2)


func _erguer() -> void:
	main.marcar("marco")
	main.trocando = true
	main.player.set_travel_lock(true)
	_marco_no.visible = true
	_marco_no.rotation.x = PI * 0.5 * 0.97
	main.tocar("qce_racha", -4.0, 0.5)
	main.tremer(0.35, 3.0)
	var tw := create_tween()
	tw.tween_property(_marco_no, "rotation:x", 0.0, 3.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	main.tremer(0.7, 0.6)
	main.tocar("qce_bate", -3.0, 0.45)
	main.player.set_travel_lock(false)
	main.trocando = false
	_apagar()
	_escorrer()
	main.diario("508")
	main.anotar("marco_g8", "Marco de pedra: as oito lascas fecharam pela fratura, quatro estavam de cabeça para baixo. A pedra ficou de pé, o farol apagou e a areia abriu uma escada. Acho que ela é quem escreveu no vidro: quem aceita a vaga ganha uniforme, e ele disse não.")
	await main.ler("A pedra de pé", "Encostei a última lasca e a pedra se levantou, devagar, do jeito que gente velha levanta.\n\nNão tem palavra nela. Tem uma linha de cima a baixo e risquinhos dos lados, como quem conta dias.\n\nAcho que é o moço do vidro, o que pediu para não ser chamado por outro nome. Aqui, quem aceita ganha uniforme. Quem diz não ganha isso.\n\nEntão o farol apagou. Quarenta anos girando, e apagou sem barulho.", [], {"letra": "mao"})
	main.falas([["Escureceu tudo. Dá para fotografar a praia inteira, lá do fim do píer.", 3.8], ["E tem uma luzinha andando perto do farol. Na mão de alguém.", 3.8]])
	_atualizar_objetivo()


func _apagar() -> void:
	_farol = false
	_letra_n = 0
	_escreve_pedra()
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		_forca = v
		_aplica_farol(), 1.0, 0.0, 2.2)
	_som_facho.stop()
	if _lente_area != null and is_instance_valid(_lente_area):
		Fita02Andar.prompt(_lente_area, "LENTE DO FAROL — PEGAR", true)
	_gigante.visible = true
	_flor_estado = -1
	_far_i = 0
	_far.position = no_chao(RONDA[0].x, RONDA[0].y)
	_far_luz.light_energy = 6.0
	_far_luz.omni_range = 11.0
	var ordem := _postes.duplicate()
	ordem.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2])
	for i in ordem.size():
		var p: Array = ordem[i]
		get_tree().create_timer(1.2 + 0.55 * i).timeout.connect(func() -> void:
			if is_instance_valid(p[0]):
				(p[0] as Node3D).visible = false
				(p[1] as OmniLight3D).visible = false
				main.tocar("disjuntor", -22.0, 1.2))


func _escorrer() -> void:
	main.tocar("cava", -4.0, 0.6)
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: _m_areia.set_shader_parameter("escoa", v), 0.0, 1.0, 4.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_pit_luz, "light_energy", 2.6, 4.5)
	tw.parallel().tween_property(_pit_luz2, "light_energy", 1.7, 4.5)
	_tampa.set_deferred("disabled", true)
	_ladeira.set_deferred("disabled", false)
	_e8.collision_layer = 4


# ================================================================= g4 · poça da maré
func _poca() -> void:
	agua(65.5, -12.0, 80.5, 1.6, 1.70, {"cor": Color(0.06, 0.17, 0.19), "funda": Color(0.012, 0.045, 0.06), "turva": 0.9, "onda": 0.30, "brilho": 0.0, "caustica": 0.25, "refracao": 0.03, "beirada": 0.03})
	_reflexo(Vector3(73.0, 4.0, -5.2), Vector3(15.0, 6.0, 13.4))
	som3d("agua_lago", Vector3(73.0, 1.8, -5.0), -12.0, 18.0)
	for i in 11:
		var a := TAU * i / 11.0 + 0.2
		if a > 1.1 and a < 2.3:
			continue
		por("f02_rocha_%d" % (1 + i % 3), Vector3(73.0 + cos(a) * 5.7, 1.62, -5.2 + sin(a) * 4.7), a * 2.7, Vector3.ONE * (0.42 + 0.16 * (i % 4)))
	for q: Array in [[Vector3(65.0, 2.0, -7.2), 1.0], [Vector3(75.6, 2.0, 1.4), 2.0]]:
		cilindro(0.055, 2.3, (q[0] as Vector3) + Vector3(0, 1.0, 0), _tab(), false, Vector3(0.05, 0, 0.04), -1.0, "", 8)
		modelo("wooden_lantern_01", (q[0] as Vector3) + Vector3(-0.046, 2.145, 0.057), q[1], {"alt": 0.40, "colide": ""})
		luz((q[0] as Vector3) + Vector3(0.1, 2.2, 0.1), Color("ffcc96"), 3.4, 11.0, true)
	for q: Array in [["lambis_shell", 68.4, 0.8, 0.10], ["lambis_shell", 70.6, 1.9, 0.07]]:
		modelo(q[0], no_chao(q[1], q[2]), q[1], {"alt": q[3], "colide": "", "tinta": Color("e8d8c0")})
	# os montes: só um continua a conta
	var _m_monte := _m_areia.duplicate() as ShaderMaterial
	_m_monte.set_shader_parameter("cor_vertice", false)
	for q: Array in [[COVA.x, COVA.z, 5], [66.9, -9.4, 3], [69.6, 2.3, 6], [77.6, 0.6, 2]]:
		var p := no_chao(q[0], q[1])
		var m := Node3D.new()
		m.position = p
		add_child(m)
		_pe(m, _monticulo(p, float(q[0])), Transform3D.IDENTITY, _m_monte)
		_covas.append(m)
		_pilha(p + Vector3(-0.62, 0.02, -0.45), q[2])
		interagir(p + Vector3(0, 0.35, 0), Vector3(1.7, 0.8, 1.3), "MONTE DE AREIA — CAVAR", _cavar.bind(int(q[2])))
	if main.tem("lascas_a"):
		_covas[0].scale = Vector3(1, 0.25, 1)


func _monticulo(p: Vector3, sem: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 13:
		for j in 33:
			var a := TAU * j / 32.0
			var r := i / 12.0
			var q := Vector2(cos(a) * r * 1.05, sin(a) * r * 0.72)
			var gr := 1.0 + 0.16 * sin(q.x * 7.0 + sem) * sin(q.y * 9.0 + sem * 2.0) + 0.10 * sin(a * 5.0 + sem) * r
			st.add_vertex(Vector3(q.x, alt(p.x + q.x, p.z + q.y) - p.y + 0.30 * pow(1.0 - r * r, 1.4) * gr - (0.03 if i == 12 else 0.0), q.y))
	for i in 12:
		for j in 32:
			var k := i * 33 + j
			for t: int in [k, k + 33, k + 34, k, k + 34, k + 1]:
				st.add_index(t)
	st.generate_normals()
	return st.commit()


func _cavar(n: int) -> void:
	if not _livre():
		return
	if main.tem("lascas_a"):
		main.legenda("Já tirei o que tinha aqui.", 2.0)
		return
	if not main.marcado("epitafio"):
		main.falas([["Quatro montes, cada um com o seu punhado de pedras. Parece cemitério de brinquedo.", 3.6], ["Não vou cavar sem saber qual.", 2.4]])
		return
	main.tocar("cava", -6.0)
	main.tremer(0.12, 0.5)
	if n != 5:
		main.falas([["Só areia. %s pedras." % {2: "Duas", 3: "Três", 6: "Seis"}[n], 2.4], ["Ele contou uma por uma. A conta vinha subindo pelo caminho.", 3.2]])
		return
	create_tween().tween_property(_covas[0], "scale", Vector3(1, 0.25, 1), 0.7)
	main.ganhar("lascas_a")
	main.falas([["Uma, duas, três, quatro. E aqui, cinco.", 2.8], ["Lascas de pedra riscada. Quatro, embrulhadas num pano de vela de barco.", 3.6], ["Faltam pedaços. O resto da vela deve saber onde.", 3.0]])
	main.anotar("cova_g4", "Poça da maré, monte de cinco pedras: quatro lascas de pedra riscada, embrulhadas num pedaço de vela de barco.")
	_atualizar_objetivo()


# ================================================================= g5 · barco virado
func _barco() -> void:
	var y := _chao(BARCO.x, BARCO.z)
	var p := Node3D.new()
	p.position = Vector3(BARCO.x, y, BARCO.z)
	p.rotation.y = 0.5
	add_child(p)
	var n := modelo("f02_barco", Vector3.ZERO, 0.0, {"bruto": true, "colide": ""})
	n.reparent(p, false)
	n.transform = Transform3D(Basis(Vector3.BACK, PI + 0.22), Vector3(0.12, 1.50, 0))
	for mi: Node in n.find_children("*", "MeshInstance3D", true, false):
		solido((mi as MeshInstance3D).mesh.create_trimesh_shape(), p.transform * n.transform * _ate(mi, n))
	var b := p.transform
	for z: float in [-2.2, 1.9]:                       # duas forquilhas seguram a borda
		cilindro(0.05, 1.12, b * Vector3(1.15, 0.52, z), _tab(), false, Vector3(0, 0, 0.10), -1.0, "", 8)
	placa("TEIMOSA", b * (Vector3(-0.02, 1.02, -3.90)), 0.5 + PI, 0.27, Color("efe6d0"), "Oswald").rotation.z = PI
	# embaixo do casco alguém morou
	caixa(Vector3(0.75, 0.06, 1.9), b * Vector3(-0.15, 0.05, -0.9), pbr("rough_linen", 0.8, Color("6a7480")), false, Vector3(0, 0.45, 0))
	modelo("asy_lantern", b * Vector3(0.25, 0.02, 1.1), 0.3, {"alt": 0.34, "colide": ""})
	luz(b * Vector3(0.25, 0.42, 1.0), Color("ffc68c"), 2.8, 5.5, true)
	luz(b * Vector3(2.6, 1.2, 0.4), Color("ffc68c"), 1.0, 5.0)
	caixa(Vector3(1.3, 0.02, 0.9), b * Vector3(0.45, 0.03, 0.1), pbr("rough_linen", 0.6, Color("d8d0bc")), false, Vector3(0, 0.9, 0))
	_lascas_barco = Node3D.new()
	add_child(_lascas_barco)
	var mk := cena("f02_marco").instantiate() as Node3D
	for i in 4:
		var l := (mk.find_child("l%d" % LASCAS_B[i], true, false) as MeshInstance3D).duplicate() as MeshInstance3D
		l.set_surface_override_material(0, _face_lasca(LASCAS_B[i]))
		l.transform = Transform3D(Basis(Vector3.UP, 0.5 + i * 1.3) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.08).scaled(Vector3.ONE * 0.55), b * Vector3(0.25 + 0.42 * (i % 2), 0.10 + 0.02 * i, -0.25 + 0.55 * (i / 2)))
		_lascas_barco.add_child(l)
	mk.free()
	_lascas_barco.visible = not main.tem("lascas_b")
	interagir(b * Vector3(0.75, 0.55, 0.05), Vector3(1.7, 1.0, 2.0), "EMBAIXO DO CASCO — PROCURAR", _cavar_barco)
	modelo("barrel", b * Vector3(-2.3, 0, 2.6), 0.4, {"alt": 0.86})
	modelo("wooden_crate_02", b * Vector3(-2.2, 0, 1.4), 0.3, {"alt": 0.5})
	tubo(PackedVector3Array([b * Vector3(1.0, 0.03, 3.4), b * Vector3(1.9, 0.03, 3.0), b * Vector3(2.2, 0.03, 3.8), b * Vector3(1.4, 0.03, 4.3), b * Vector3(1.8, 0.03, 5.2)]), 0.022, liso(Color("a08c66"), 0.95), false, true, 6)


func _cavar_barco() -> void:
	if not _livre():
		return
	if main.tem("lascas_b"):
		main.legenda("Já tirei o que estava embaixo do casco.", 2.2)
		return
	main.tocar("cava", -8.0)
	_lascas_barco.visible = false
	main.ganhar("lascas_b")
	main.falas([["Um pano no chão, um lampião, a vela cortada em tiras. Alguém morou aqui embaixo.", 3.6], ["E mais quatro lascas da mesma pedra. Metade delas eu nem sei qual lado é para cima.", 3.8]])
	main.anotar("barco_g5", "Embaixo do barco virado: a vela cortada e outras quatro lascas da pedra. Agora procurar onde elas ficavam em pé.")
	_atualizar_objetivo()


# ================================================================= g6 · quiosque
func _quiosque() -> void:
	modelo("f02_quiosque", QUI, 0.0, {"bruto": true, "colide": ""})
	for q: Array in [[Vector3(0, 0.55, 1.65), Vector3(5.1, 1.12, 0.66)], [Vector3(-2.35, 0.55, -0.15), Vector3(0.66, 1.12, 2.9)], [Vector3(0, 1.35, -1.62), Vector3(5.2, 2.7, 0.62)]]:
		bloqueio(q[1], QUI + (q[0] as Vector3))
	for sx: float in [-2.6, 0.0, 2.6]:
		bloqueio(Vector3(0.2, 2.7, 0.2), QUI + Vector3(sx, 1.35, 1.9))
	quadro("pra_cardapio.jpg", QUI + Vector3(1.55, 1.95, -1.755), 0.0, Vector2(0.80, 1.09), {})
	modelo("f02_cocos", QUI + Vector3(-1.6, 1.09, 1.62), 0.3, {"bruto": true, "colide": "", "esc": 0.80})
	# rádio do mar e bancada de medir
	modelo("vintage_radio_transceiver", QUI + Vector3(0.55, 1.09, 1.62), PI, {"alt": 0.30, "colide": ""})
	som3d("amb_praia", QUI + Vector3(0.55, 1.3, 1.6), -14.0, 7.0)
	interagir(QUI + Vector3(0.55, 1.30, 1.72), Vector3(0.9, 0.6, 0.8), "RÁDIO DO QUIOSQUE — OUVIR", _ouvir_radio)
	for q: Array in [[-0.45, 0.10], [-0.10, 0.075], [0.25, 0.06]]:
		cilindro(q[1], q[1] * 2.2, QUI + Vector3(-2.38, 1.09 + float(q[1]) * 1.1, q[0]), vidro(), false)
		cilindro(float(q[1]) * 0.9, q[1], QUI + Vector3(-2.38, 1.10 + float(q[1]) * 0.5, q[0]), liso(Color("7ab0a0"), 0.2), false)
	interagir(QUI + Vector3(-2.38, 1.30, 0.0), Vector3(0.9, 0.7, 1.5), "BANCADA DO QUIOSQUE — CARBONO 14", _teste_carbono)
	# varal de lâmpadas e mesas
	var pts := PackedVector3Array()
	for i in 13:
		var x := -4.2 + i * 0.7
		var p := QUI + Vector3(x, 2.55 - 0.18 * sin(PI * fmod(i / 4.0, 1.0)), 2.75)
		pts.append(p)
		if i % 2 == 0:
			esfera(Vector3(0.045, 0.06, 0.045), p - Vector3(0, 0.07, 0), liso(Color("ffcf88"), 0.4, 0.0, 4.0))
	tubo(pts, 0.008, liso(Color("16181a"), 0.7), false, false, 5)
	luz(QUI + Vector3(0, 2.35, 0.2), Color("ffc682"), 4.2, 9.0, true)
	luz(QUI + Vector3(0, 2.3, 3.0), Color("ffc682"), 2.6, 8.0)
	for q: Array in [[-3.6, 5.0, 1], [0.6, 5.3, 2], [4.4, 4.8, 3]]:
		var c := QUI + Vector3(q[0], 0, q[1])
		modelo("f02_mesa_plast", c, 0.3, {"bruto": true})
		modelo("f02_guardasol_%d" % q[2], c, float(q[0]), {"bruto": true, "colide": ""})
		for k in 3:
			var a := k * TAU / 3.0 + float(q[0])
			modelo("f02_cadeira_plast", c + Vector3(sin(a), 0, cos(a)) * 0.78, a + (0.0 if k != 1 else 0.5), {"bruto": true})
	placa("QUIOSQUE DO MAR", QUI + Vector3(0, 2.62, 2.60), 0.0, 0.26, Color("f0e4c4"), "Pacifico")


func _ouvir_radio() -> void:
	if not _livre():
		return
	main.tocar("orelhao_gancho", -14.0)
	main.marcar("radio_quiosque")
	await main.ler("O rádio do quiosque", "Um rádio velho no balcão, ligado, sem ninguém para ouvir.\n\nSó passa uma coisa: o som do mar. Onda, pausa, onda, pausa. Quando a fita acaba, o rádio estala, fica mudo por dois segundos e recomeça do princípio.\n\nAté o mar do rádio é gravado.", [], {"papel": "papel_branco"})
	main.anotar("radio_quiosque", "Quiosque: o som do mar é uma fita em loop. Estala e recomeça.")
	_atualizar_objetivo()


func _teste_carbono() -> void:
	if not _livre():
		return
	if main.marcado("teste_c14"):
		main.legenda("Já medi o que dava. A pedra é antiga.", 2.4)
		return
	if not (main.tem("lascas_a") or main.tem("lascas_b")):
		main.falas([["Vidrinhos, funil, uma balança de peixe. Dava para medir idade de pedra com isso.", 3.4], ["Se eu tivesse uma pedra.", 2.0]])
		return
	main.marcar("teste_c14")
	await main.ler("Teste de carbono 14", "Montei o teste no balcão, com o que tinha na mochila: a lasca moída, o frasco, a lente.\n\nO carbono não disse nada. Quer dizer que é velho demais para ele: carbono só conta até uns cinquenta mil anos e depois desiste.\n\nPara mais que isso eu ia precisar de urânio e chumbo. Mas a lasca é a coisa mais velha que eu já segurei.", [], {"letra": "mao", "papel": "papel_pautado"})
	main.anotar("teste_c14", "Quiosque: o carbono 14 não alcança a idade da lasca. A pedra é muito mais velha que a praia pintada.")
	_atualizar_objetivo()


# ================================================================= g10 · horta na areia
func _horta() -> void:
	var y := _chao(HORTA.x, HORTA.z)
	var solo := pbr("farm_soil", 1.4, Color("7a6450"))
	var tab := _tab()
	for k in 3:
		var cx := HORTA.x - 4.6 + k * 4.6
		caixa(Vector3(3.0, 0.24, 6.6), Vector3(cx, y + 0.02, HORTA.z + 2.6), solo, false)
		for s: float in [-1.0, 1.0]:
			caixa(Vector3(0.07, 0.34, 6.8), Vector3(cx + s * 1.53, y + 0.06, HORTA.z + 2.6), tab)
			caixa(Vector3(3.1, 0.34, 0.07), Vector3(cx, y + 0.06, HORTA.z + 2.6 + s * 3.38), tab)
		for i in 5:
			for j in 3:
				var fx := cx - 0.95 + j * 0.95
				var fz := HORTA.z - 0.1 + i * 1.32
				if Vector2(fx - FLOR.x, fz - FLOR.z).length() < 0.7:
					continue
				var mods := ["flower_gazania", "flower_ursinia", "flower_empodium"]
				modelo(mods[(i + j + k) % 3], Vector3(fx + 0.12 * sin(i * 3.0 + j), y + 0.13, fz), i * 1.3 + j, {"alt": 0.22, "colide": "", "sombra": false})
	modelo("watering_can_metal_01", Vector3(HORTA.x - 2.3, y, HORTA.z - 2.2), 0.6, {"alt": 0.26, "colide": ""})
	var pa := modelo("rusted_spade_01", Vector3(HORTA.x + 3.32, y - 0.05, HORTA.z + 0.56), 1.2, {"alt": 1.05, "colide": ""})
	pa.basis = Basis(Vector3(1, 0, 0.4).normalized(), 0.16) * pa.basis      # fincada na terra do canteiro, como quem volta já
	for q: Array in [[-6.8, -1.6], [6.9, 6.4]]:
		var p := Vector3(HORTA.x + q[0], y, HORTA.z + q[1])
		cilindro(0.05, 1.7, p + Vector3(0, 0.8, 0), tab, false, Vector3.ZERO, -1.0, "", 8)
		modelo("asy_lantern", p + Vector3(0, 1.62, 0), 0.4, {"alt": 0.38, "colide": ""})
		luz(p + Vector3(0, 1.95, 0), Color("ffcc96"), 3.2, 10.0, true)
	# a escada de mão que desce do céu
	var base := Vector3(HORTA.x, y, HORTA.z - 3.6)
	var topo := _domo(atan2(base.z - CENTRO.z, base.x - CENTRO.x), 0.0)
	var h := 0.0
	for e in range(200, 900):
		topo = _domo(atan2(base.z - CENTRO.z, base.x - CENTRO.x), deg_to_rad(e * 0.1))
		if Vector2(topo.x, topo.z).distance_to(Vector2(CENTRO.x, CENTRO.z)) < Vector2(base.x, base.z).distance_to(Vector2(CENTRO.x, CENTRO.z)):
			h = topo.y
			break
	for i in int((h - y) / 3.0) + 1:
		por("f02_escada_ceu", base + Vector3(0, i * 3.0, 0), PI)
	var al := modelo("f02_alcapao_ceu", Vector3(base.x, h - 0.3, base.z + 0.4), PI, {"bruto": true, "colide": "", "sombra": false, "esc": 1.7})
	al.rotation.x = -0.35
	luz(Vector3(base.x, h - 2.6, base.z + 0.4), Color("ffd090"), 6.0, 14.0)
	luz(base + Vector3(0, 2.6, 1.1), Color("ffd090"), 1.6, 6.0)
	bloqueio(Vector3(0.8, 3.2, 0.3), base + Vector3(0, 1.6, -0.05))
	passagem("E11", base + Vector3(0, 1.6, 0.45), Vector3(1.3, 2.6, 0.9), "ESCADA DO CÉU — SUBIR", base + Vector3(0, 0.05, 1.7), PI)
	# o pintor parou no meio
	modelo("f02_andaime", no_chao(-100.5, 42.0), PI * 0.5, {"bruto": true, "colide": ""})
	luz(no_chao(-99.0, 42.0, 5.2), Color("fff0d0"), 5.0, 14.0)
	# a flor
	_flor_no = Node3D.new()
	_flor_no.position = Vector3(FLOR.x, y + 0.13, FLOR.z)
	add_child(_flor_no)
	_flor_fech = Node3D.new()
	_flor_no.add_child(_flor_fech)
	_flor_abr = Node3D.new()
	_flor_no.add_child(_flor_abr)
	var caule := liso(Color("5e7a44"), 0.7)
	var folha := liso(Color("6f8c4c"), 0.6)
	var esf := SphereMesh.new()
	esf.radius = 1.0
	esf.height = 2.0
	for no: Node3D in [_flor_fech, _flor_abr]:
		for k in 9:                                    # rasteira, folha gordinha
			var a := TAU * k / 9.0 + 0.2
			_pe(no, _canudo(0.012, 0.22, 0.008, 6), _tm(Vector3(sin(a) * 0.09, 0.06, cos(a) * 0.09), Vector3.ONE, Vector3(cos(a) * 1.1, 0, -sin(a) * 1.1)), caule)
			_pe(no, esf, _tm(Vector3(sin(a) * 0.19, 0.10 + 0.02 * (k % 2), cos(a) * 0.19), Vector3(0.016, 0.016, 0.040), Vector3(-0.4, a, 0)), folha)
			_pe(no, esf, _tm(Vector3(sin(a + 0.3) * 0.14, 0.09, cos(a + 0.3) * 0.14), Vector3(0.014, 0.014, 0.034), Vector3(-0.5, a + 0.5, 0)), folha)
	_pe(_flor_fech, _canudo(0.016, 0.16, -1.0, 8), _tm(Vector3(0, 0.09, 0)), caule)
	_pe(_flor_fech, esf, _tm(Vector3(0, 0.20, 0), Vector3(0.036, 0.060, 0.036)), liso(Color("a8406a"), 0.6))
	_pe(_flor_abr, _canudo(0.016, 0.18, -1.0, 8), _tm(Vector3(0, 0.10, 0)), caule)
	_pe(_flor_abr, esf, _tm(Vector3(0, 0.215, 0), Vector3(0.026, 0.020, 0.026)), liso(Color("f0c040"), 0.5, 0.0, 0.7))
	for vs in 2:
		for k in 8:
			var a := TAU * (k + 0.5 * vs) / 8.0
			var rr := 0.085 - 0.022 * vs
			_pe(_flor_abr, esf, _tm(Vector3(sin(a) * rr, 0.205 + 0.018 * vs, cos(a) * rr), Vector3(0.036, 0.006, 0.055), Vector3(-0.30 - 0.25 * vs, a, 0)), liso(Color("f0608c") if vs == 0 else Color("ff8cae"), 0.5, 0.0, 0.18))
	_flor_luz = luz(_flor_no.position + Vector3(0, 0.6, 0), Color("ffc0d4"), 0.0, 3.6)
	_flor_area = interagir(_flor_no.position + Vector3(0, 0.25, 0), Vector3(0.9, 0.7, 0.9), "FLOR FECHADA — OLHAR", _colher)
	if main.feito("muda_2"):
		_flor_no.queue_free()
		_flor_area.queue_free()


func flor_pronta() -> bool:
	return not main.feito("muda_2") and (not _farol or _flor_t > 0.0)


func _colher() -> void:
	if not _livre() or main.feito("muda_2"):
		return
	if not flor_pronta():
		main.falas([["Fechada. Gordinha, rasteira, folha de quem guarda água.", 2.8], ["Essa abre com o sol. Aqui o sol dá a volta e vem do farol.", 3.2]])
		return
	main.tocar("papel", -10.0)
	main.ganhar("muda_2")
	_flor_no.queue_free()
	_flor_area.queue_free()
	main.falas([["Abriu para a luz errada e nem ligou.", 2.6], ["Tirei com a raiz e um punhado de terra. Vai comigo.", 2.8]])
	_atualizar_objetivo()


# ================================================================= areia do sul
func _praia_sul() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 31
	for q: Array in [[-40.0, 33.0], [-30.0, 38.5], [-19.0, 32.0], [-11.5, 39.0], [13.0, 40.5], [24.0, 34.5], [30.0, 41.0], [62.0, 32.0], [70.0, 39.0], [82.0, 34.0], [-78.0, 37.0]]:
		var k := rnd.randi_range(1, 3)
		var fechado := rnd.randf() < 0.42
		var c := no_chao(q[0], q[1])
		modelo("f02_guardasol_f" if fechado else "f02_guardasol_%d" % k, c, rnd.randf() * TAU, {"bruto": true, "colide": ""}).rotation.x = rnd.randf_range(-0.10, 0.10)
		bloqueio(Vector3(0.14, 2.0, 0.14), c + Vector3(0, 1, 0))
		for s in rnd.randi_range(1, 3):
			var d := no_chao(float(q[0]) + 1.0 + s * 0.85 - 1.6, float(q[1]) + rnd.randf_range(0.2, 0.9))
			modelo("f02_cadeira_praia_%d" % rnd.randi_range(1, 3), d, rnd.randf_range(-0.25, 0.25), {"bruto": true})
	for q: Array in [[-24.0, 42.0, 0.1], [-26.6, 42.3, -0.05], [55.0, 42.6, 0.08], [76.0, 28.0, 0.5]]:
		modelo("f02_espreguicadeira", no_chao(q[0], q[1]), float(q[2]) + PI, {"bruto": true})
	# rede de vôlei
	var a := no_chao(-52.0, 40.0)
	var b := no_chao(-43.6, 37.0)
	for p: Vector3 in [a, b]:
		cilindro(0.045, 2.6, p + Vector3(0, 1.25, 0), _tab(), false, Vector3.ZERO, -1.0, "", 9)
		bloqueio(Vector3(0.14, 2.4, 0.14), p + Vector3(0, 1.2, 0))
	var fr := liso(Color("d8d4c4"), 0.8)
	for j in 6:
		fio(a + Vector3(0, 1.50 + j * 0.18, 0), b + Vector3(0, 1.50 + j * 0.18, 0), 0.16, 0.006 if j % 5 else 0.018, fr)
	for i in 30:
		var u := (i + 0.5) / 30.0
		var g := 0.16 * 4.0 * u * (1.0 - u)
		cilindro(0.004, 0.90, a.lerp(b, u) + Vector3(0, 1.95 - g, 0), fr, false, Vector3.ZERO, -1.0, "", 4)
	# castelo de areia: o prédio inteiro, com uma janela acesa no décimo
	modelo("f02_castelo", no_chao(9.4, 31.5), PI + 0.2, {"bruto": true, "colide": ""})
	bloqueio(Vector3(1.3, 1.4, 1.1), no_chao(9.4, 31.5, 0.7))
	luz(no_chao(9.3, 30.7, 1.1), Color("ffc68c"), 0.5, 1.6)
	interagir(no_chao(9.4, 31.3, 0.9), Vector3(1.5, 1.6, 1.3), "CASTELO DE AREIA — OLHAR", _castelo)
	# bandeira vermelha
	var m := no_chao(-7.6, 40.0)
	cilindro(0.04, 4.6, m + Vector3(0, 2.2, 0), _tab(), false, Vector3.ZERO, 0.025, "", 9)
	pano(Vector2(1.3, 0.85), m + Vector3(0.68, 3.95, 0), 0.0, null, {"cor": Color("b8302a"), "forca": 0.16, "ritmo": 1.4, "atravessa": 0.2, "dobras": 0.05})


func _castelo() -> void:
	if not _livre():
		return
	await main.ler("Castelo de areia", "Treze andares. Contei duas vezes.\n\nAlguém fez o prédio inteiro com areia e um palito, janela por janela, e enfiou um vaga-lume no décimo.\n\nO décimo é aqui.", [], {"letra": "mao", "papel": "papel_velho"})
	main.anotar("castelo_g1", "Castelo de areia no pé do píer: é o prédio. Treze andares, com luz só no décimo.")


# ================================================================= zonas, luz, estado
func _zonas() -> void:
	var fora := [0.10, 0.92, 0.0, 0.30]
	zona("g3", Vector3(-12, 14.0, -54), Vector3(9.4, 21.6, 9.4), {"piso": "wood", "eco": [0.55, 0.5, 0.03, 0.6], "amb": "amb_farol", "amb_db": -20.0})
	zona("g9", RALO + Vector3(0, -2.2, 0), Vector3(5.0, 4.0, 6.0), {"piso": "concrete", "eco": [0.3, 0.8, 0.0, 0.4], "amb": "amb_praia", "amb_db": -34.0})
	zona("g8", Vector3(-54, 6.0, -42), Vector3(21, 14, 21), {"piso": "sand", "eco": fora, "amb": "amb_praia", "amb_db": -32.0})
	zona("g7", Vector3(-36, 5.0, -20), Vector3(11, 12, 11), {"piso": "sand", "eco": fora, "amb": "amb_praia", "amb_db": -34.0})
	zona("g4", Vector3(71, 6.0, -3.6), Vector3(19, 12, 20), {"piso": "sand", "eco": fora, "amb": "amb_praia", "amb_db": -32.0})
	zona("g5", Vector3(46, 4.0, 35), Vector3(13, 10, 11), {"piso": "sand", "eco": fora, "amb": "amb_praia", "amb_db": -26.0})
	zona("g6", QUI + Vector3(0, 2.0, 0.6), Vector3(8.4, 5.0, 7.0), {"piso": "wood", "eco": [0.2, 0.85, 0.02, 0.4], "amb": "amb_praia", "amb_db": -28.0})
	zona("g10", Vector3(HORTA.x, 4.0, HORTA.z + 1.4), Vector3(18, 10, 14), {"piso": "sand", "eco": fora, "amb": "amb_praia", "amb_db": -28.0})
	zona("g11", Vector3(0, 8.0, 76.0), Vector3(12, 18, 107), {"piso": "wood", "eco": fora, "amb": "amb_praia", "amb_db": -25.0})
	zona("g2", Vector3(0, 12.0, -39.0), Vector3(232, 32, 92.6), {"piso": "sand", "eco": fora, "amb": "amb_praia", "amb_db": -30.0})
	zona("g1", Vector3(0, 4.0, 14.7), Vector3(232, 20, 14.8), {"piso": "concrete", "eco": fora, "amb": "amb_praia", "amb_db": -26.0})
	zona("g1", Vector3(0, 4.0, 34.6), Vector3(232, 20, 25.0), {"piso": "sand", "eco": fora, "amb": "amb_praia", "amb_db": -24.0})


func ambiente(env: Environment) -> void:
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.018, 0.035)
	env.ambient_light_color = Color(0.40, 0.55, 0.86)
	env.ambient_light_energy = 0.42
	env.tonemap_exposure = 1.10
	env.glow_intensity = 0.42
	env.glow_bloom = 0.10
	env.glow_hdr_threshold = 1.1
	env.ssao_enabled = true
	env.ssao_radius = 1.4
	env.ssao_intensity = 1.8
	env.ssr_enabled = false
	env.volumetric_fog_enabled = false
	env.sdfgi_enabled = false
	env.fog_enabled = true
	env.fog_light_color = Color(0.09, 0.16, 0.27)
	env.fog_light_energy = 0.55
	env.fog_density = 0.0034
	env.fog_sky_affect = 0.0
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 1.04
	_lua = DirectionalLight3D.new()
	_lua.look_at_from_position(Vector3(3.2, 40.0, 92.0), Vector3(0.0, 0.0, -10.0))
	_lua.light_color = Color(0.66, 0.80, 1.0)
	_lua.light_energy = 1.05
	_lua.light_specular = 0.35
	_lua.shadow_enabled = true
	_lua.directional_shadow_max_distance = 105.0
	_lua.directional_shadow_split_1 = 0.08
	_lua.directional_shadow_split_2 = 0.22
	_lua.directional_shadow_split_3 = 0.5
	_lua.shadow_blur = 1.3
	add_child(_lua)


func ao_entrar() -> void:
	main.vinheta(0.32)
	main.cor_ambiente(Color(0.40, 0.55, 0.86))
	main.base_ambiente(0.42, 1.10)
	main.fill_luz(0.20)
	_flor_estado = -1
	_escreve_pedra()
	_peg_em = main.player.global_position
	_atualizar_objetivo()


func ao_renascer() -> void:
	_letra_n = 0
	_na_luz = 0.0
	_pronto = true
	_escreve_pedra()
	_atualizar_objetivo()


func _atualizar_objetivo() -> void:
	var t := ""
	if not main.marcado("epitafio"):
		t = "Farol: subir até a lanterna e ler o que riscaram no vidro."
	elif not main.tem("lascas_a"):
		t = "Dunas a leste do farol: seguir os corredores que o epitáfio deixa passar, contando as pedras."
	elif not main.tem("lascas_b"):
		t = "O pano era de vela. Procurar um barco na areia, perto do calçadão."
	elif not main.feito("marco"):
		t = "Oito lascas de uma pedra só. Achar de onde elas saíram, a oeste da trilha do farol."
	elif not main.feito("foto_praia"):
		t = "Fotografar a praia escura do fim do píer."
	elif not main.tem("lente"):
		t = "A lente do farol parou de girar. Dá para levar."
	else:
		t = "Descer pelos degraus que a areia abriu, na frente da pedra."
	main.objetivo(t)


# ================================================================= a cada quadro
func _na_lamina(p: Vector3) -> bool:
	var l := _cunha.global_transform.affine_inverse() * p
	return l.z < -3.0 and absf(l.x) < -l.z * ABRE * 1.05 and absf(l.y) < -l.z * ALTO_F


func _luz_chega(p: Vector3) -> bool:
	var d := Vector2(p.x - F0.x, p.z - F0.z).length()
	if d < 6.4:
		return false
	var q := p + (LAMP - p) * (1.0 - 5.6 / d)
	var r := PhysicsRayQueryParameters3D.create(p, q, 1, [main.player.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(r).is_empty()


func _escondida_no_trigo(p: Vector3) -> bool:
	return main.player._corpo_baixo and _ate_linha(Vector2(p.x, p.z), TRIGO) < 2.6


func _physics_process(delta: float) -> void:
	if main == null or _pivo == null or main.trocando or not main.livre():
		return
	var p: Vector3 = main.player.global_position
	if _farol:
		var pega := _na_lamina(p + Vector3(0, 1.2, 0)) and p.y < 12.0 and p.y > -0.6 and not _escondida_no_trigo(p) and (_luz_chega(p + Vector3(0, 1.45, 0)) or _luz_chega(p + Vector3(0, 0.9, 0)))
		if pega:
			_na_luz += delta
			main.ameaca(minf(0.7, 0.25 + _na_luz))
			if _na_luz > 0.10 and _pronto and not main.sem_ameacas:
				_pronto = false
				_gravar()
		else:
			_na_luz = 0.0
			if not _pronto and not _na_lamina(p + Vector3(0, 1.2, 0)):
				_pronto = true
	else:
		var f := _far.global_position
		var d := p.distance_to(f)
		if d < 7.5 and not main.sem_ameacas:
			var r := PhysicsRayQueryParameters3D.create(f + Vector3(0, 1.6, 0), p + Vector3(0, 1.3, 0), 1, [main.player.get_rid()])
			if get_world_3d().direct_space_state.intersect_ray(r).is_empty():
				main.ameaca(clampf(1.0 - d / 9.0, 0.2, 0.9))
				_far_letra += delta
				if _far_letra > 0.8:
					_far_letra = 0.0
					_gravar()
				if d < 1.25:
					main.capturar("A LUZ ESTAVA NA MÃO DELE.", "", _far)


func _anda_faroleiro(delta: float) -> void:
	if not _livre():                                   # quem está lendo não é pego
		return
	if _farol:
		# na galeria, meia volta atrás do facho
		var alvo := _pivo.rotation.y + PI * 0.5
		_far_ang = lerp_angle(_far_ang, alvo, minf(1.0, delta * 2.0))
		var e := F0 + Vector3(sin(_far_ang) * 3.62, 17.42, cos(_far_ang) * 3.62)
		_far.position = e
		_far.rotation.y = _far_ang + PI * 0.5
		var p: Vector3 = main.player.global_position
		if p.y > NF - 0.6 and Vector2(p.x - F0.x, p.z - F0.z).length() > 2.6:
			if p.distance_to(e) < 1.15 and not main.sem_ameacas:
				main.capturar("ELE DÁ A VOLTA. NUNCA PAROU PARA NINGUÉM.", "", _far)
			elif not main.marcado("viu_faroleiro"):
				main.marcar("viu_faroleiro")
				main.falas([["Tem alguém dando a volta na galeria. No passo da luz.", 3.2], ["Ele não vai parar. Eu que saia da frente.", 2.8]])
		return
	var a := Vector2(_far.position.x, _far.position.z)
	var b: Vector2 = RONDA[_far_i]
	var passo := 1.15 * delta
	if a.distance_to(b) < passo + 0.05:
		_far_i = (_far_i + 1) % RONDA.size()
	else:
		var d := (b - a).normalized()
		a += d * passo
		_far.rotation.y = lerp_angle(_far.rotation.y, atan2(d.x, d.y), minf(1.0, delta * 4.0))
	_far.position = Vector3(a.x, lerpf(_far.position.y, _chao(a.x, a.y), minf(1.0, delta * 8.0)), a.y)
	_far_som -= delta
	if _far_som <= 0.0:
		_far_som = 0.78
		var perto: float = main.player.global_position.distance_to(_far.position)
		if perto < 26.0:
			main.tocar("passo_bota_%d" % randi_range(1, 3), -10.0 - perto * 0.8, 0.9)


func _pisar(p: Vector3) -> void:
	var areia := (p.z < 7.2 or p.z > 22.3) and p.y < 6.0 and p.y > -0.7 and not (absf(p.x) < 4.2 and p.z > 22.0) and Vector2(p.x - F0.x, p.z - F0.z).length() > 4.6
	var d := Vector2(p.x - _peg_em.x, p.z - _peg_em.z)
	if d.length() < 0.62:
		return
	if d.length() < 2.0 and areia:
		var f := d.normalized()
		var lado := Vector3(-f.y, 0, f.x) * 0.11 * _peg_lado
		var q := p + lado
		var y := alt(q.x, q.z)
		var n := Vector3(alt(q.x - 0.4, q.z) - alt(q.x + 0.4, q.z), 0.8, alt(q.x, q.z - 0.4) - alt(q.x, q.z + 0.4)).normalized()
		var x := Vector3(f.x, 0, f.y).cross(n).normalized()
		_pegadas.set_instance_transform(_peg_i, Transform3D(Basis(x, n, x.cross(n)), Vector3(q.x, y + 0.035, q.z)))
		_peg_i = (_peg_i + 1) % 700
		_peg_lado = -_peg_lado
	_peg_em = p


func _process(delta: float) -> void:
	if main == null or _pivo == null:
		return
	var p: Vector3 = main.player.global_position
	if _farol and _livre():
		var w := TAU / lerpf(17.0, 10.5, clampf(_letra_n / 12.0, 0.0, 1.0))
		if _corre > 0.0:                               # o sino chama
			_corre -= delta
			var al := atan2(-(31.0 - F0.x), -(-65.0 - F0.z))
			_pivo.rotation.y = rotate_toward(_pivo.rotation.y, al, delta * 1.5)
		else:
			_pivo.rotation.y = wrapf(_pivo.rotation.y + delta * w, 0.0, TAU)
		_m_ceu.set_shader_parameter("farol_inv", _cunha.global_transform.affine_inverse())
	_anda_faroleiro(delta)
	_pisar(p)
	for m in _m_capins:
		m.set_shader_parameter("quem", p)
	for l in _pedra_luz:
		l.light_energy = move_toward(l.light_energy, 0.35, delta * 1.4)
	# sem teto, sem céu
	var alvo := 1.0 if _ate_linha(Vector2(p.x, p.z), SEM_CEU) < 2.6 and p.z < 0.0 else 0.0
	if not is_equal_approx(_breu, alvo):
		_breu = move_toward(_breu, alvo, delta * 0.9)
		_m_ceu.set_shader_parameter("apaga", _breu)
		_lua.light_energy = 1.05 * (1.0 - _breu)
		main.base_ambiente(lerpf(0.42, 0.10, _breu), 1.10)
	# vozes nas cornetas
	if _ate_linha(Vector2(p.x, p.z), VOZES) < 3.0 and p.z < 0.0 and _livre():
		_voz_t -= delta
		if _voz_t <= 0.0:
			_voz_t = randf_range(1.6, 3.4)
			_voz_i = _voz_i % 8 + 1
			main.tocar("voz_%d" % _voz_i, -15.0, randf_range(0.82, 1.1))
			main.legenda(["Oribela.", "Bela.", "Volta.", "A janta está na mesa.", "É por aqui.", "Você esqueceu a lista.", "Oribela, sou eu.", "Assina aqui."][_voz_i - 1], 1.4, "Nas cornetas")
	# água rasa no corredor
	var molha := p.z < -24.0 and p.z > -40.0 and p.x > 5.0 and p.x < 41.0 and p.y < 1.12
	if molha != _na_agua:
		_na_agua = molha
		main.player.set_surface("water" if molha else "sand")
	# espelho: olhar custa uma letra
	var em := Vector2(p.x - 57.6, p.z + 63.7)
	if em.length() < 5.5 and _farol and _livre() and not main.sem_ameacas:
		var olha: Vector3 = -main.player.camera.global_basis.z
		if Vector2(olha.x, olha.z).normalized().dot(-em.normalized()) > 0.86:
			_olha_t += delta
			main.ameaca(minf(0.8, _olha_t * 0.5))
			if _olha_t > 1.3:
				_olha_t = 0.0
				_gravar()
		else:
			_olha_t = 0.0
	# a flor da horta segue o facho
	if _flor_no != null and is_instance_valid(_flor_no) and not main.feito("muda_2"):
		if _farol and _na_lamina(_flor_no.position + Vector3(0, 0.3, 0)):
			_flor_t = 9.0
		_flor_t = maxf(0.0, _flor_t - delta)
		var ab := 1 if flor_pronta() else 0
		if ab != _flor_estado:
			if _flor_estado == 0 and ab == 1 and p.distance_to(_flor_no.position) < 14.0:
				main.tocar("flor_abre", -10.0)
			_flor_estado = ab
			_flor_fech.visible = ab == 0
			_flor_abr.visible = ab == 1
			_flor_luz.light_energy = 0.9 if ab == 1 else 0.0
			Fita02Andar.prompt(_flor_area, "FLOR DA HORTA — COLHER" if ab == 1 else "FLOR FECHADA — OLHAR", true)


# ================================================================= robô
func _caracol(sobe: bool) -> Array:
	var l := []
	for i in 52:
		l.append(_na_volta(i / 51.0))
	l.push_front(F0 + Vector3(1.55, 0.05, 1.1))
	l.push_front(F0 + Vector3(0.6, 0.05, 2.6))
	l.push_front(F0 + Vector3(0, 0.05, 6.2))
	var s := Vector3(F0.x, SERV + 0.05, F0.z)
	l += [s + Vector3(-0.6, 0, -1.3), s + Vector3(-0.75, 0, 0.4), s + Vector3(-0.85, 0, 1.75), s + Vector3(-1.5, 0, 2.0), s + Vector3(-1.6, 0.3, 1.4), s + Vector3(-1.6, 1.4, 0.2), s + Vector3(-1.62, 2.5, -1.15), Vector3(F0.x - 1.0, NF + 0.05, F0.z - 1.72), Vector3(F0.x, NF + 0.05, F0.z - 1.95)]
	if not sobe:
		l.reverse()
	return l


func _galeria(ida: bool) -> Array:
	var l := [Vector3(F0.x, NF + 0.05, F0.z - 3.0)]
	for k in 9:
		var a := PI - k * PI / 8.0
		l.append(F0 + Vector3(sin(a) * 3.35, 17.45, cos(a) * 3.35))
	if not ida:
		l.reverse()
	return l


## Na galeria ele anda no passo da luz, sempre para o mesmo lado: sair logo depois que ele passa e ir pelo outro.
func _ele_passou() -> bool:
	var a := wrapf(_far_ang - PI, 0.0, TAU)
	return a > 0.5 and a < 1.6


func _pts(l: Array) -> Array:
	var r := []
	for q: Array in l:
		r.append(no_chao(q[0], q[1], 0.05))
	return r


func roteiro() -> Array:
	var trilha := [[-12, 12], [-12, 7.4], [-12, 0], [-19, -9], [-9, -19], [-17, -30]]
	var ao_farol := trilha + [[-12, -40], [-12, -46.5]]
	var do_farol := ao_farol.duplicate()
	do_farol.reverse()
	var ao_marco := [[-17, -30], [-26, -27], [-36.6, -21.8], [-44, -30], [-51.5, -38.5]]
	return [
		["usar", "ESCADA ROLANTE — SUBIR"],
		["esperar", func() -> bool: return main.player.global_position.y > 0.2, 14.0, "saiu da escada rolante"],
		["reto", _pts([[-25.1, 17.6], [0, 18], [7.2, 19.4]])],
		["usar", "CAIXA DE SOM — OUVIR"],
		["conferir", "ouviu a caixa de som", func() -> bool: return main.marcado("caixa_som_g1")],
		["reto", _pts([[-4.6, 19.6], [-5.8, 19.6]])],
		["usar", "LUNETA DE MOEDA — OLHAR"],
		["reto", _pts([[-8, 14]] + ao_farol) + _caracol(true)],
		["conferir", "chegou à lanterna", func() -> bool: return main.player.global_position.y > NF - 0.4],
		["reto", [Vector3(F0.x + 1.55, NF + 0.05, F0.z - 1.2), Vector3(F0.x + 1.9, NF + 0.05, F0.z + 0.2), Vector3(F0.x + 1.0, NF + 0.05, F0.z + 1.5)]],
		["usar", "VIDRO — OLHAR"],
		["reto", [Vector3(F0.x + 1.9, NF + 0.05, F0.z + 0.2), Vector3(F0.x + 1.55, NF + 0.05, F0.z - 1.2), Vector3(F0.x, NF + 0.05, F0.z - 1.95)]],
		["esperar", func() -> bool: return main.sem_ameacas or _ele_passou(), 24.0, "o Faroleiro passou pela porta da galeria"],
		["reto", _galeria(true)],
		["usar", "VIDRO DO FAROL — LIMPAR O SAL"],
		["esperar", func() -> bool: return main.marcado("epitafio") and not main.trocando, 14.0, "leu o epitáfio por fora"],
		["reto", _galeria(false) + _caracol(false).slice(1, 6)],
		["reto", [Vector3(F0.x - 0.75, SERV + 0.05, F0.z + 1.75)]],
		["usar", "LIVRO DE PONTO — LER"],
		["reto", [Vector3(F0.x - 0.75, SERV + 0.05, F0.z + 0.4), Vector3(F0.x - 0.6, SERV + 0.05, F0.z - 1.3)] + _caracol(false).slice(9)],
		# os corredores: trigo, vozes, sem céu, estreito
		["reto", _pts([[-7.0, -49.4], [-5.2, -53.4], [4, -52], [14, -50], [22, -52], [31, -50], [40, -46], [48, -45], [56, -47], [63, -42], [64, -34], [66, -25], [61, -17], [52, -15], [55, -8], [61, -4.6], [64.9, -3.2]])],
		["usar", "MONTE DE AREIA — CAVAR", COVA + Vector3(0, 0.3, 0)],
		["conferir", "lascas da poça", func() -> bool: return main.tem("lascas_a")],
		["reto", [no_chao(70.8, 1.2, 0.05), no_chao(71, 5.4, 0.05), Vector3(71, 0.35, 9.6)]],
		["conferir", "desceu para o calçadão", func() -> bool: return main.player.global_position.y < 0.6],
		["reto", _pts([[60, 15], [52, 19.6], [50, 24], [49.2, 33.6]])],
		["usar", "EMBAIXO DO CASCO — PROCURAR"],
		["conferir", "lascas do barco", func() -> bool: return main.tem("lascas_b")],
		["reto", _pts([[50, 25], [46, 18.0], [39, 17.6], [36.7, 17.7]])],
		["usar", "RÁDIO DO QUIOSQUE — OUVIR"],
		["conferir", "ouviu o rádio", func() -> bool: return main.marcado("radio_quiosque")],
		["reto", _pts([[34.4, 17.9], [32.2, 17.2], [32.2, 15.0]])],
		["usar", "BANCADA DO QUIOSQUE — CARBONO 14"],
		["conferir", "teste de carbono 14", func() -> bool: return main.marcado("teste_c14")],
		["reto", _pts([[30, 18.5], [0, 18.4], [-40, 18.4], [-56, 18.6], [-57.6, 24], [-57.6, 30.4], [-57.7, 33.2], [-57.7, 36.4]])],
		["esperar", func() -> bool: return main.andar.flor_pronta() and (not main.andar._farol or main.andar._flor_t > 4.0), 24.0, "a flor abriu com o facho"],
		["usar", "FLOR DA HORTA — COLHER"],
		["conferir", "colheu a muda 2", func() -> bool: return main.tem("muda_2")],
		["reto", _pts([[-57.7, 32.0], [-57.4, 25], [-50, 18.4], [-26, 19.4], [-17.5, 18.6], [-14, 14]] + trilha + [[-26, -27], [-35.0, -21.4], [-37.0, -19.9]])],
		["usar", "BARRACA — DESCANSAR"],
		["esperar", func() -> bool: return main.save.d["ponto"] == "barraca", 8.0, "descansou na barraca"],
		["reto", _pts([[-38.0, -22.4], [-44, -30], [-51.0, -38.5], [-53.6, -46.2]])],
		["usar", "BASE DE PEDRA — OLHAR"],
		["esperar", func() -> bool: return main.feito("marco") and not main.trocando, 30.0, "montou a pedra e ela se levantou"],
		["conferir", "o farol apagou", func() -> bool: return not main.andar._farol],
		# a lente e a foto, no escuro
		["reto", _pts([[-50.2, -43.5], [-50.4, -38.5]] + [[-44, -30], [-37.4, -22.6], [-26, -27], [-17, -30], [-12, -40], [-12, -46.5]]) + _caracol(true)],
		["usar", "LENTE DO FAROL — PEGAR"],
		["conferir", "pegou a lente", func() -> bool: return main.tem("lente")],
		["reto", _caracol(false) + _pts(do_farol + [[0, 14], [0, 21.5]]) + [Vector3(0, 1.05, 31), Vector3(0, 1.05, 72), Vector3(1.6, 1.05, 74.4)]],
		["usar", "CESTO DE PESCA — OLHAR"],
		["reto", [Vector3(0, 1.05, 78), Vector3(0, 1.05, 126.2)]],
		["usar", "HORIZONTE — TOCAR A TINTA"],
		["conferir", "tocou o horizonte", func() -> bool: return main.marcado("tinta")],
		["foto", "foto_praia", Vector3(0.0, 1.05, 124.6)],
		["conferir", "foto da praia no álbum", func() -> bool: return main.feito("foto_praia")],
		["reto", [Vector3(0, 1.05, 60), Vector3(0, 1.05, 31)] + _pts([[0, 21.5], [-10, 15]] + trilha + ao_marco + [[-50.4, -37.6], [-54, -36.8]])],
		["passagem", "E8"],
	]


func vistas() -> Array:
	var breu := func() -> void: _vista_escura()
	return [
		["g1_chegada", Vector3(-25.2, 0.30, 16.6), 180.0, 4.0],
		["g1_calcadao", Vector3(24.0, 0.30, 12.4), 84.0, 3.0],
		["g1_quiosque", Vector3(43.5, 0.30, 20.4), 58.0, 2.0],
		["g1_boca", Vector3(-20.0, 0.30, 19.5), 38.0, 0.0],
		["g1_pedra_barco", no_chao(48.6, 23.8), 124.0, 0.0, func() -> void:
			_letra_n = 9
			_escreve_pedra()],
		["g1_pedra_horta", no_chao(-56.4, 23.2), -133.0, 0.0, func() -> void:
			_letra_n = 6
			_escreve_pedra()],
		["g2_trilha", no_chao(-12.0, 5.0), 0.0, 9.0],
		["g2_farol", no_chao(-14.5, -34.0), -6.0, 20.0],
		["g2_facho", no_chao(-17.0, -28.6), 100.0, 6.0, func() -> void: _vista_facho(Vector3(-60, 0, -34))],
		["g2_trigo", no_chao(16.0, -50.4), -84.0, 0.0],
		["g2_espelho", no_chao(52.6, -61.6), -105.0, 0.0],
		["g2_vozes", no_chao(45.0, -45.4), -92.0, 6.0],
		["g2_poco", no_chao(75.6, -40.8), -47.0, -8.0],
		["g2_portas", no_chao(17.2, -41.0), -152.0, 0.0],
		["g2_sino", no_chao(26.4, -64.4), -98.0, 4.0],
		["g2_estreito", no_chao(53.0, -13.0), -155.0, 2.0],
		["g2_agua", no_chao(36.4, -34.6), 140.0, -6.0],
		["g3_caracol", F0 + Vector3(0.2, 0.05, 2.9), 10.0, 38.0],
		["g3_servico", Vector3(F0.x - 0.3, SERV + 0.05, F0.z - 1.6), 172.0, -4.0],
		["g3_lente", Vector3(F0.x + 1.75, NF + 0.05, F0.z - 1.25), 125.0, 4.0],
		["g3_galeria", F0 + Vector3(1.1, 17.45, 3.6), 178.0, -14.0],
		["g3_vidro", F0 + Vector3(0.0, 17.45, 3.95), 0.0, 2.0, func() -> void: _m_sal.set_shader_parameter("limpo", 0.42)],
		["g3_dentro", F0 + Vector3(0.5, 17.45, 1.0), 172.0, 2.0, func() -> void: _m_sal.set_shader_parameter("limpo", 1.0)],
		["g4_poca", no_chao(63.4, -3.6), -105.0, -8.0],
		["g5_barco", no_chao(51.8, 32.0), 128.0, -4.0],
		["g7_barraca", no_chao(-33.4, -22.4), 144.0, -2.0],
		["g8_marco", no_chao(-51.4, -36.8), 14.0, 8.0],
		["g10_horta", no_chao(-51.4, 31.0), 104.0, 10.0],
		["g11_pier", Vector3(0.6, 1.0, 40.0), 180.0, 5.0],
		["g11_avesso", Vector3(-3.2, 1.0, 106.0), -24.0, -2.0],
		["g11_fim", Vector3(1.6, 1.0, 121.0), 172.0, 6.0],
		["g8_de_pe", no_chao(-50.6, -36.4), 18.0, 9.0, breu],
		["g9_degraus", no_chao(-53.2, -37.4), 8.0, -40.0, breu],
		["g1_escuro", Vector3(-6.0, 0.30, 14.0), 62.0, 2.0, func() -> void: _vista_ronda()],
		["g11_praia", Vector3(0.0, 1.0, 124.6), 4.0, 3.0, breu, "foto"],
	]


func _vista_facho(alvo: Vector3) -> void:
	_pivo.rotation.y = atan2(-(alvo.x - F0.x), -(alvo.z - F0.z))


func _vista_escura() -> void:
	if not _farol:
		return
	main.marcar("marco")
	_farol = false
	_forca = 0.0
	_aplica_farol()
	_marco_no.visible = true
	_gigante.visible = true
	_m_areia.set_shader_parameter("escoa", 1.0)
	_pit_luz.light_energy = 2.6
	_pit_luz2.light_energy = 1.7
	_tampa.disabled = true
	_ladeira.disabled = false
	_far_luz.light_energy = 6.0
	_far_luz.omni_range = 11.0
	_far.position = Vector3(-60, 0.3, 14)
	for p: Array in _postes:
		(p[0] as Node3D).visible = false
		(p[1] as OmniLight3D).visible = false


func _vista_ronda() -> void:
	_vista_escura()
	_far_i = 7
	_far.position = Vector3(-14.0, 0.3, 11.4)
