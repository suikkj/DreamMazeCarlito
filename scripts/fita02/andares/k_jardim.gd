extends Fita02Andar
## JARDIM (bloco k): a outra ala do Andar 11, a florida. Ela só percebe no último portão que deu a volta.
## Estufa (k1) → canteiros em anel (k2) → praça dos quatro desenhos (k4, RAM-510) → alameda → canto do livro
## (k6, RAM-511) → portão de seis pinos → caixa de música do tamanho de um palco (k7, RAM-512) → portão do pátio (k9).
## Em volta: acampamentinho (k5), herbário (k3), coreto (k8) e o lago que reflete outro céu (k10).
## Bailarina: brinquedo de corda. Para e gira para olhar em volta; anda até a corda acabar; a caixinha a chama.
## Ângulos do jardim: graus a partir do norte (−Z), no sentido do relógio. Manual: docs/fita02/KIT.md

const CEU := 16.0
const RAIOS := [18.0, 22.4, 26.8, 31.2, 35.6, 40.0]
const SET := 11                                    # setores de 30°, de 15° a 345°; o do norte é a alameda
const ALT := 2.5
const LAGO := Rect2(-56, 50, 32, 22)
const CORETO := Vector3(44.5, 0, 25.5)
const PALCO := Vector3(0, 0, -57.5)
const PEDESTAL := Vector3(0, 1.07, -56.45)
const DESENHOS := [Vector3(-10.88, 0, -2.22), Vector3(-3.63, 0, -2.22), Vector3(3.63, 0, -2.22), Vector3(10.88, 0, -2.22)]
const FLOR_ANEL := [Color("c8382e"), Color("8a62c0"), Color("ec8ab0"), Color("f0c838"), Color("f6f2e6")]
const PINOS_CERTOS := [[false, true], [false, true], [true, true]]       # o sinal do relevo, visto pelo lado certo

var _abre := {}
var _areas := {}
var _bail: Bailarina
var _sol: DirectionalLight3D
var _dia := 0.0                                    # 0 = manhã pintada, 1 = fim de tarde
var _porteira: Array[Node3D] = []                  # sebe que fecha a alameda
var _porteira_col: Array[CollisionShape3D] = []
var _folhas_k7: Array[Node3D] = []                 # folhas do portão de pinos
var _k7_col: CollisionShape3D
var _k9_col: CollisionShape3D
var _k9_folhas: Array[Node3D] = []
var _pinos := [[false, false], [false, false], [false, false]]
var _pinos_no: Array[MeshInstance3D] = []
var _caixinhas: Array[Dictionary] = []             # {pos, som, t}
var _erros := 0
var _floradas := {}
var _rolo: Node3D
var _manivela: Node3D
var _pino_rolo: Node3D
var _som_chama: AudioStreamPlayer3D
var _som_dorme: AudioStreamPlayer3D
var _posicao := -1                                 # alavanca: -1 = no meio (as duas juntas, é a gravação do RAM-512), 0 = a que chama, 1 = a que faz dormir
var _som_duas: AudioStreamPlayer3D
var _corda := 0.0                                  # segundos de música que restam
var _sono := 0.0
var _foco_palco: SpotLight3D
var _folha_mat: Material
var _t := 0.0
var _pinturas: Array[StandardMaterial3D] = []


static func _pedra() -> Material:
	return pbr("stone_block_wall", 1.3, Color("8f866f"), {"so_relevo": true, "normal": 1.4})


func _pol(r: float, graus: float) -> Vector3:
	var a := deg_to_rad(graus)
	return Vector3(sin(a) * r, 0, -cos(a) * r)


func construir() -> void:
	musica = ""                        # a música deste andar são as caixinhas
	_folha_mat = pbr("leafy_grass", 0.9, Color("3c5628"))
	_chao()
	_muros()
	_luz_geral()
	_estufa()
	_aneis()
	_praca()
	_alameda()
	_acampamento()
	_herbario()
	_coreto()
	_lago()
	_canto_do_livro()
	_portao_de_pinos()
	_palco()
	_portao_do_patio()
	_arvores()
	_bail = Bailarina.new()
	_bail.j = self
	_bail.raio = 0.26
	_bail.som_passo = "passo_ponta"
	_bail.passo_m = 0.62
	_bail.frase = "“Só mais uma volta.”"
	_bail.depois = "Ela tem uma chave nas costas. Alguém dá corda. Não vou ser eu."
	_bail.montar(self, "cri_bailarina", _centro(2, 8) + Vector3(0, 0.03, 0), 0.0, 1.86)
	_bail.proxima()
	zona("k2", Vector3(0, 6, 0), Vector3(82, 14, 82), {"piso": "grass", "eco": [0.45, 0.6, 0.14, 0.7], "amb": "amb_jardim", "amb_db": -13.0})
	zona("k4", Vector3(0, 5, 0), Vector3(26, 12, 26), {"piso": "tile", "eco": [0.5, 0.5, 0.18, 0.8], "amb": "amb_jardim", "amb_db": -13.0})
	zona("k4", Vector3(0, 5, -30), Vector3(16, 12, 24), {"piso": "gravel", "eco": [0.45, 0.6, 0.14, 0.7], "amb": "amb_jardim", "amb_db": -13.0})
	zona("k1", Vector3(0, 6, 51.2), Vector3(30.4, 13, 20.8), {"piso": "tile", "eco": [0.35, 0.4, 0.22, 0.8], "amb": "amb_jardim", "amb_db": -18.0})
	zona("k10", Vector3(-39, 6, 61), Vector3(47, 13, 36), {"piso": "grass", "eco": [0.5, 0.5, 0.16, 0.8], "amb": "agua_lago", "amb_db": -13.0})
	zona("k5", Vector3(-51.8, 5, 0), Vector3(21.5, 11, 19), {"piso": "grass", "eco": [0.35, 0.7, 0.1, 0.5], "amb": "amb_jardim", "amb_db": -16.0})
	zona("k3", Vector3(53, 3, 0), Vector3(24, 6.4, 16), {"piso": "wood", "eco": [0.25, 0.75, 0.05, 0.3], "amb": "amb_jardim", "amb_db": -26.0})
	zona("k8", CORETO + Vector3(0, 4, 0), Vector3(20, 9.5, 20), {"piso": "wood", "eco": [0.4, 0.6, 0.12, 0.6], "amb": "amb_jardim", "amb_db": -14.0})
	zona("k6", Vector3(-22, 3.5, -49), Vector3(16, 8, 14), {"piso": "tile", "eco": [0.3, 0.7, 0.08, 0.4], "amb": "amb_jardim", "amb_db": -18.0})
	zona("k7", Vector3(0, 5, -54), Vector3(24, 11.5, 24), {"piso": "gravel", "eco": [0.5, 0.5, 0.18, 0.8], "amb": "amb_jardim", "amb_db": -20.0})
	zona("k9", Vector3(0, 4, -70.4), Vector3(14, 8, 8.6), {"piso": "rubber", "eco": [0.4, 0.6, 0.12, 0.6], "amb": "amb_patio", "amb_db": -16.0})
	ponto("inicio", Vector3(0, 0.05, 58.6), 0.0)
	ponto("patio", Vector3(0, 0.05, -72.4), PI)
	var fechos: Array[CollisionShape3D] = [_k7_col, _k9_col]
	fechos.append_array(_porteira_col)
	for c in fechos:                                        # a malha nasce com tudo aberto; quem barra é a física
		c.disabled = true
	assar_nav(0.35, 1.7, 0.2)
	for c in fechos:
		c.disabled = false


func ambiente(env: Environment) -> void:
	env.ambient_light_color = Color(0.70, 0.78, 0.86)
	env.fog_enabled = false


func ao_entrar() -> void:
	main.fill_luz(0.16)
	main.vinheta(0.26)
	if not main.marcado("viu_k5"):
		pontos.erase("barraca")                       # antes de achar a barraca, quem a pega devolve à estufa
	_dia = 1.0 if main.feito("melodia") else 0.0
	_aplicar_dia()
	_bail.recomecar()                                 # antes de _estado(): com a melodia feita, é ele que a põe para dormir
	_estado()
	_objetivo()


func ao_renascer() -> void:
	_bail.recomecar()
	_parar_musica()


const ONDE_MUDAS := {1: "que se olha (Piscinas, na piscina das crianças)", 2: "que abre com luz (Praia, na horta da areia)", 3: "que se pendura (Hotel, no saguão)", 4: "da minha mãe (Conjunto, no apartamento 34)"}


func _objetivo() -> void:
	if main.feito("melodia"):
		main.objetivo("Sair pelo portão atrás do palco.")
	elif main.feito("relevo"):
		main.objetivo("Abrir o portão de seis pinos." if not main.marcado("portao_k7") else "A caixa de música: fazer a Bailarina dormir.")
	elif main.feito("jardim"):
		main.objetivo("Seguir a alameda que se abriu." if main.feito("carbono") or not main.marcado("tocou_livro") else "Buscar o carbono no varal da Vila: tronco oco (E14), corda de lençóis do Hotel (E9), chuveiros das Piscinas (E2).")
	elif not main.marcado("viu_desenhos"):
		main.objetivo("Andar no jardim. (Só andar. Que saudade.)")
	else:
		var f: Array[String] = []
		if not main.feito("fichas"):
			f.append("achar o herbário")
		if not main.feito("enxada"):
			f.append("fazer uma enxada no acampamentinho" if main.feito("estaca") else "arrancar a estaca da barraca do Jericó (Ginásio, E13)")
		for n: int in ONDE_MUDAS:
			if not main.feito("muda_%d" % n):
				f.append("buscar a muda " + ONDE_MUDAS[n])
		main.objetivo("Plantar a muda certa em cada desenho." if f.is_empty() else "Plantar nos desenhos. Antes: %s." % " e ".join(f))


# ================================================================= chão, muros, céu e luz
func _chao() -> void:
	var m := pbr("leafy_grass", 2.6, Color("7da058"))
	var x0 := LAGO.position.x
	var z0 := LAGO.position.y
	var x1 := LAGO.end.x
	var z1 := LAGO.end.y
	piso(-63.3, -75.3, 66.3, z0, 0.0, m)
	piso(-63.3, z0, x0, z1, 0.0, m)
	piso(x1, z0, 66.3, z1, 0.0, m)
	piso(-63.3, z1, 66.3, 79.3, 0.0, m)


func _muros() -> void:
	var pts := [Vector3(-63, 0, -75), Vector3(66, 0, -75), Vector3(66, 0, 61.5), Vector3(-15, 0, 61.5), Vector3(-15, 0, 79), Vector3(-63, 0, 79)]
	var mural := _pintado("res://assets/fita02/tex/jar_mural.jpg")
	var u := 0.0
	for i in pts.size():
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[(i + 1) % pts.size()]
		var d := (b - a).normalized()
		var n := Vector3(-d.z, 0, d.x)
		var c := a.distance_to(b)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q: Array in [[a, 0.0, 1.0], [a + Vector3(0, CEU, 0), 0.0, 0.0], [b + Vector3(0, CEU, 0), c, 0.0], [a, 0.0, 1.0], [b + Vector3(0, CEU, 0), c, 0.0], [b, c, 1.0]]:
			st.set_normal(n)
			st.set_uv(Vector2((u + float(q[1])) / 128.0, q[2]))
			st.add_vertex(q[0])
		malha(st.commit(), Transform3D.IDENTITY, mural).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bloqueio(Vector3(c + 0.6, CEU, 0.3), (a + b) * 0.5 - n * 0.15 + Vector3(0, CEU * 0.5, 0), Vector3(0, atan2(-d.z, d.x), 0))
		u += c
	var p := PlaneMesh.new()
	p.size = Vector2(130, 155)
	malha(p, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(1.5, CEU, 2.0)), _pintado("res://assets/fita02/tex/jar_ceu.jpg")).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# trepadeira de verdade descendo pelas rachas do céu pintado (posições vindas do gerador da arte)
	var g := RandomNumberGenerator.new()
	g.seed = 5
	var rs := JSON.parse_string(FileAccess.get_file_as_string("res://data/fita02/jar_rachas.json")) as Dictionary
	var n := 0
	for r: Array in rs["rachas"]:
		n += 1
		var ts: Array[Transform3D] = []
		for i in r.size():
			var c := Vector3(1.5 + (float(r[i][0]) - 0.5) * 130.0, CEU, 2.0 - (float(r[i][1]) - 0.5) * 155.0)
			if absf(c.x) > 60.0 or absf(c.z) > 72.0:
				continue
			for k in 5:
				ts.append(Transform3D(Basis(Quaternion(Vector3.UP, Vector3(g.randf_range(-1, 1), -1.0, g.randf_range(-1, 1)).normalized())).scaled(Vector3.ONE * g.randf_range(0.5, 1.0)), c + Vector3(g.randf_range(-0.4, 0.4), -0.05, g.randf_range(-0.4, 0.4))))
			if i % 4 == n % 4:                                 # de vez em quando, um cipó
				var comp := g.randf_range(1.2, 4.6)
				for q in int(comp * 5.0):
					var y := comp * q / (comp * 5.0)
					ts.append(Transform3D(Basis(Quaternion(Vector3.UP, Vector3(g.randf_range(-1, 1), -0.7, g.randf_range(-1, 1)).normalized())).scaled(Vector3.ONE * lerpf(0.52, 0.26, y / comp)), c + Vector3(sin(y * 1.7 + i) * 0.12, -y, cos(y * 1.3) * 0.12)))
		if not ts.is_empty():
			folhagem(ts, {"cor": Color("2f5a22"), "cor2": Color("7fa648"), "flor": FLOR_ANEL[n % 5], "flores": 0.20, "vento": 0.08, "sombra": false})


func _pintado(arq: String) -> StandardMaterial3D:
	var m := (imagem(arq) as StandardMaterial3D).duplicate() as StandardMaterial3D
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_pinturas.append(m)
	return m


func _luz_geral() -> void:
	_sol = DirectionalLight3D.new()
	_sol.rotation = Vector3(deg_to_rad(-50.0), deg_to_rad(38.0), 0)
	_sol.shadow_enabled = true
	_sol.directional_shadow_max_distance = 72.0
	_sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	_sol.shadow_blur = 1.5
	add_child(_sol)
	for q: Array in [[SphereMesh.new(), Vector3(3.2, 1.1, 3.2), 0.2, liso(Color("fff0cc"), 0.4, 0.0, 2.4)], [CylinderMesh.new(), Vector3(7.0, 0.05, 7.0), -0.04, liso(Color("d8b050"), 0.4, 0.4)]]:
		var mi := malha(q[0], Transform3D(Basis.from_scale(q[1]), Vector3(13, CEU + float(q[2]), 17)), q[3])       # o sol pintado
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sonda(Vector3(0, 6, 0), Vector3(84, 14, 84), 0.5)


## Do meio-dia pintado ao fim de tarde (depois da canção).
func _aplicar_dia() -> void:
	_sol.light_color = Color("fff1d2").lerp(Color("ffb27a"), _dia)
	_sol.light_energy = lerpf(1.35, 0.85, _dia)
	for m in _pinturas:
		m.albedo_color = Color(0.74, 0.76, 0.78).lerp(Color(0.72, 0.52, 0.46), _dia)
	_sol.rotation.x = deg_to_rad(lerpf(-50.0, -24.0, _dia))
	main.base_ambiente(lerpf(0.86, 0.60, _dia), 1.04)
	main.cor_ambiente(Color(0.70, 0.78, 0.86).lerp(Color(0.62, 0.52, 0.66), _dia))


# ================================================================= k1: a estufa
func _vidraca(a: Vector3, b: Vector3, fer: Material, vid: Material, mur: Material, vao := -1.0, larg := 2.2) -> void:
	var v := b - a
	var comp := v.length()
	var d := v / comp
	var gr := Vector3(0, atan2(-d.z, d.x), 0)
	var n := int(round(comp / 1.7))
	var p := comp / n
	for i in n + 1:
		var x := i * p
		if vao < 0.0 or absf(x - vao) > larg * 0.5 - 0.1:
			caixa(Vector3(0.09, 5.0, 0.12), a + d * x + Vector3(0, 2.5, 0), fer, false, gr)
	for q: Array in ([[0.0, comp]] if vao < 0.0 else [[0.0, vao - larg * 0.5], [vao + larg * 0.5, comp]]):
		var l := float(q[1]) - float(q[0])
		var c := a + d * (float(q[0]) + l * 0.5)
		caixa(Vector3(l, 0.80, 0.24), c + Vector3(0, 0.40, 0), mur, true, gr)
		caixa(Vector3(l, 0.07, 0.32), c + Vector3(0, 0.83, 0), fer, false, gr)
		caixa(Vector3(l, 2.05, 0.015), c + Vector3(0, 1.90, 0), vid, false, gr, "vidro")
		bloqueio(Vector3(l, 2.4, 0.12), c + Vector3(0, 2.0, 0), gr, true)
	caixa(Vector3(comp, 2.0, 0.015), (a + b) * 0.5 + Vector3(0, 3.95, 0), vid, false, gr, "vidro")
	for y: float in [2.92, 4.98]:
		caixa(Vector3(comp, 0.08, 0.13), (a + b) * 0.5 + Vector3(0, y, 0), fer, false, gr)
	if vao >= 0.0:
		for s: float in [-1.0, 1.0]:
			caixa(Vector3(0.14, 2.95, 0.20), a + d * (vao + s * larg * 0.5) + Vector3(0, 1.47, 0), fer, true, gr)


func _estufa() -> void:
	var fer := liso(Color("e2e8dc"), 0.45, 0.1)
	var mur := pbr("whitewashed_brick", 1.6, Color("e6dcc8"))
	var vid := vidro(Color(0.80, 0.93, 0.90, 0.09))
	piso(-15.1, 40.8, 15.1, 61.5, 0.02, pbr("concrete_pavers", 2.0, Color("d0c6b2")), 0.04)
	_vidraca(Vector3(-15, 0, 61.4), Vector3(-15, 0, 41), fer, vid, mur, 9.4)
	_vidraca(Vector3(15, 0, 41), Vector3(15, 0, 61.4), fer, vid, mur)
	_vidraca(Vector3(-15, 0, 41), Vector3(15, 0, 41), fer, vid, mur, 15.0)
	# abóbada
	var perfil: Array[Vector2] = []
	for i in 17:
		var a := PI * i / 16.0
		perfil.append(Vector2(-cos(a) * 15.0, 5.0 + sin(a) * 6.8))
	for k in 7:
		var z := 41.0 + k * 3.4
		var pts := PackedVector3Array()
		for q in perfil:
			pts.append(Vector3(q.x, q.y, z))
		tubo(pts, 0.075, fer, false, false, 7)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		var p := perfil[i]
		var q := perfil[i + 1]
		if i > 0:
			tubo(PackedVector3Array([Vector3(p.x, p.y, 41), Vector3(p.x, p.y, 61.4)]), 0.035 if i % 4 else 0.06, fer, false, false, 6)
		for v: Vector3 in [Vector3(p.x, p.y, 41), Vector3(q.x, q.y, 41), Vector3(q.x, q.y, 61.4), Vector3(p.x, p.y, 41), Vector3(q.x, q.y, 61.4), Vector3(p.x, p.y, 61.4)]:
			st.set_uv(Vector2(v.x, v.z))
			st.add_vertex(v)
		for v: Vector3 in [Vector3(0, 5.0, 41), Vector3(p.x, p.y, 41), Vector3(q.x, q.y, 41)]:
			st.set_uv(Vector2(v.x, v.y))
			st.add_vertex(v)
	st.generate_normals()
	malha(st.commit(), Transform3D.IDENTITY, vid).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(2, 15, 2):
		caixa(Vector3(0.06, perfil[i].y - 5.0, 0.08), Vector3(perfil[i].x, (perfil[i].y + 5.0) * 0.5, 41), fer, false)
	# quatro canteiros altos
	var ter := pbr("farm_soil", 1.6, Color("8a7460"))
	var esp := [["tulipa", [Color("e8483c"), Color("f6a83a"), Color("f8e8d8")], 11.0], ["hortensia", [Color("6a8ad8"), Color("a884d0"), Color("e8a0c8")], 2.0], ["rosa", [Color("e87a9a"), Color("f6d8dc"), Color("c02a3a")], 4.0], ["lavanda", [Color("8a6ac8"), Color("a890e0")], 6.5]]
	var i := 0
	for x: float in [-11.0, -5.2, 5.2, 11.0]:
		for z: float in [47.0, 55.0]:
			var a := Vector3(x, 0, z)
			for q: Array in [[Vector3(4.0, 0.5, 0.18), Vector3(0, 0.25, 3.2)], [Vector3(4.0, 0.5, 0.18), Vector3(0, 0.25, -3.2)], [Vector3(0.18, 0.5, 6.4), Vector3(1.91, 0.25, 0)], [Vector3(0.18, 0.5, 6.4), Vector3(-1.91, 0.25, 0)]]:
				caixa(q[0], a + q[1], mur, false)
			caixa(Vector3(3.7, 0.40, 6.3), a + Vector3(0, 0.22, 0), ter, false)
			bloqueio(Vector3(4.0, 1.1, 6.6), a + Vector3(0, 0.55, 0))
			var e: Array = esp[(i * 3 + i / 4) % 4]
			var f: Array = esp[(i * 3 + i / 4 + 1) % 4]
			flores(e[0], no_ret(x - 1.7, z - 3.0, x + 1.7, z - 0.1, e[2], 0.42), e[1], {"sombra": true})
			flores(f[0], no_ret(x - 1.7, z + 0.1, x + 1.7, z + 3.0, f[2], 0.42), f[1], {"sombra": true})
			i += 1
	for q: Array in [[-7.5, 44.4], [7.5, 44.4], [-7.5, 51.0], [7.5, 51.0], [-7.5, 57.8], [7.5, 57.8], [0.0, 47.6], [0.0, 54.6]]:
		fio(Vector3(q[0], 10.6, q[1]), Vector3(q[0], 4.55, q[1]), 0.0, 0.008)
		modelo("f02_samambaia", Vector3(q[0], 3.60, q[1]), q[1], {"colide": "", "esc": 1.25})
	for z: float in [44.0, 51.0, 58.0]:
		luz(Vector3(0, 4.6, z), Color("fff2d8"), 1.0, 11.0)
	modelo("f02_regador", Vector3(2.3, 0.02, 50.9), 0.8, {"colide": ""})
	modelo("planter_pot_clay", Vector3(-2.2, 0.02, 51.3), 0.3, {"colide": "", "esc": 1.4})
	modelo("planter_pot_clay", Vector3(-2.6, 0.02, 50.9), 1.3, {"colide": ""})
	# muro do fundo: azul do pátio, rachado, com planta de verdade saindo
	var g := RandomNumberGenerator.new()
	g.seed = 21
	var q_r := QuadMesh.new()
	q_r.size = Vector2(4.2, 8.4)
	malha(q_r, Transform3D(Basis(Vector3.UP, PI), Vector3(-7.0, 4.2, 61.43)), imagem("res://assets/fita02/tex/jar_racha.png", 0.0, true)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hera(Vector3(-7.0, 0, 61.40), PI, Vector2(6.0, 2.6), {"cor": Color("2f5220"), "cor2": Color("86a848"), "flor": Color("f0a8c8"), "flores": 0.30, "dens": 11.0})
	var saindo: Array[Vector3] = []
	for k in 26:
		saindo.append(Vector3(-7.0 + g.randf_range(-1.6, 1.6), 0.02, 61.1 - g.randf_range(0.0, 1.0)))
	flores("margarida", saindo, [Color("f6f2e4"), Color("fffaf0"), Color("f4c8d8")])
	# a porta de vidro por onde ela chega
	var pf := liso(Color("3f5a48"), 0.5)
	caixa(Vector3(1.6, 2.6, 0.10), Vector3(0, 1.30, 61.42), pf, false)
	caixa(Vector3(1.30, 2.30, 0.06), Vector3(0, 1.20, 61.35), liso(Color("a8b09a"), 0.3, 0.0, 0.25), false)
	for x: float in [-0.33, 0.33]:
		caixa(Vector3(0.05, 2.3, 0.08), Vector3(x, 1.20, 61.32), pf, false)
	for y: float in [0.65, 1.25, 1.85]:
		caixa(Vector3(1.30, 0.05, 0.08), Vector3(0, y, 61.32), pf, false)
	passagem("E13", Vector3(0, 1.15, 61.1), Vector3(1.6, 2.3, 0.9), "PORTA DE VIDRO — DESCER A ARQUIBANCADA", Vector3(0, 0.05, 58.6), 0.0, Vector3(2.6, 1.5, 61.44), PI)
	# telefone enterrado, flor saindo do fone
	modelo("f02_telefone_brinquedo", Vector3(3.55, 0.40, 45.2), -0.6, {"colide": "", "esc": 1.5}).rotation.x = -0.35
	flores("margarida", [Vector3(3.40, 0.52, 45.02), Vector3(3.62, 0.50, 45.12)] as Array[Vector3], [Color("fff4d0"), Color("fffaf0")], {"esc": 0.8})
	interagir(Vector3(3.4, 0.85, 45.2), Vector3(1.1, 1.1, 1.3), "TELEFONE ENTERRADO — OLHAR", func() -> void:
		main.falas([["Alguém enterrou o telefone.", 2.2], ["Nasceu flor no fone.", 2.2], ["Melhor coisa que já saiu daí.", 2.4]])
		main.anotar("telefone_k1", "Estufa: um telefone enterrado no canteiro, com flor saindo do fone. Não toca mais."))


# ================================================================= k2: canteiros em anel
func _centro(a: int, s: int) -> Vector3:
	return _pol((RAIOS[a] + RAIOS[a + 1]) * 0.5, 30.0 * (s + 1))


func _borda(a: Vector2i, b: Vector2i) -> Vector3i:
	return Vector3i(mini(a.x, b.x), a.y, 0) if a.x != b.x else Vector3i(a.x, mini(a.y, b.y), 1)


func _vizinhas(c: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
		var v := c + d
		if v.x >= 0 and v.x < 5 and v.y >= 0 and v.y < SET:
			r.append(v)
	return r


func _ligadas(c: Vector2i) -> Array[Vector2i]:
	return _vizinhas(c).filter(func(v: Vector2i) -> bool: return _abre.has(_borda(c, v)))


## Arco de sebe no raio r, de g0 a g1 graus.
func _arco(r: float, g0: float, g1: float, o: Dictionary) -> void:
	var n := maxi(1, int(ceil(r * deg_to_rad(g1 - g0) / 4.6)))
	for i in n:
		var a := _pol(r, lerpf(g0, g1, float(i) / n))
		var b := _pol(r, lerpf(g0, g1, float(i + 1) / n))
		var d := (b - a).normalized() * 0.18
		sebe(a - d, b + d, ALT, 0.95, o)


func _op_sebe(flor: Color, junta: Array[Transform3D]) -> Dictionary:
	var fino: bool = int(Game.get_setting("quality_preset", 2)) != 0
	return {"miolo": _folha_mat, "junta": junta, "tam": 0.42, "dens": 19.0 if fino else 9.0, "cor": Color("27481b"), "cor2": Color("6d8f3e"), "flor": flor, "flores": 0.13, "vento": 0.03, "longe": 40.0}


func _aneis() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 510
	var ini := Vector2i(4, 5)
	var pilha: Array[Vector2i] = [ini]
	var vista := {ini: true}
	while not pilha.is_empty():
		var c: Vector2i = pilha.back()
		var livres := _vizinhas(c).filter(func(v: Vector2i) -> bool: return not vista.has(v)) as Array[Vector2i]
		if livres.is_empty():
			pilha.pop_back()
			continue
		var b: Vector2i = livres[g.randi() % livres.size()]
		_abre[_borda(c, b)] = true
		vista[b] = true
		pilha.append(b)
	for a in 5:
		for s in SET:
			var c := Vector2i(a, s)
			if _ligadas(c).size() <= 1:
				var f := _vizinhas(c).filter(func(v: Vector2i) -> bool: return not _abre.has(_borda(c, v))) as Array[Vector2i]
				if not f.is_empty():
					_abre[_borda(c, f[g.randi() % f.size()])] = true
	# muros de sebe: seis anéis. A cor da flor diz em que anel se está (branca fora, vermelha perto do meio).
	var portas := {5: [2, 3, 5, 8], 0: [1, 5, 9]}
	var pedra := _pedra()
	for i in 6:
		for s in SET:
			var c := 30.0 * (s + 1)
			var vao: bool = s in portas[i] if portas.has(i) else _abre.has(Vector3i(i - 1, s, 0))
			var junta: Array[Transform3D] = []
			var o := _op_sebe(FLOR_ANEL[mini(i, 4)] if i > 0 else FLOR_ANEL[0], junta)
			if vao:
				var h := rad_to_deg(1.35 / RAIOS[i])
				_arco(RAIOS[i], c - 15.0, c - h, o)
				_arco(RAIOS[i], c + h, c + 15.0, o)
				for q: float in [-1.0, 1.0]:
					var p := _pol(RAIOS[i], c + q * h)
					caixa(Vector3(0.40, 2.30, 1.05), p + Vector3(0, 1.15, 0), pedra, true, Vector3(0, deg_to_rad(-c), 0))
					caixa(Vector3(0.54, 0.12, 1.20), p + Vector3(0, 2.36, 0), pedra, false, Vector3(0, deg_to_rad(-c), 0))
					esfera(Vector3.ONE * 0.24, p + Vector3(0, 2.66, 0), pedra, false)
			else:
				_arco(RAIOS[i], c - 15.0, c + 15.0, o)
			if i < 5 and s < SET - 1 and not _abre.has(Vector3i(i, s, 1)):
				sebe(_pol(RAIOS[i], c + 15.0), _pol(RAIOS[i + 1], c + 15.0), ALT, 0.95, o)
			folhagem(junta, o)
	for q: float in [15.0, 345.0]:                      # as duas bordas da alameda
		var junta: Array[Transform3D] = []
		var o := _op_sebe(Color("f4c8dc"), junta)
		for i in 5:
			sebe(_pol(RAIOS[i], q), _pol(RAIOS[i + 1], q), ALT, 0.95, o)
		folhagem(junta, o)
	grama(-40, -40, 40, 41, 0.0, {"dens": 62.0, "alt": 0.12, "larg": 0.010, "longe": 36.0, "raiz": Color("2c5220"), "ponta": Color("7aa648"), "quanto_seca": 0.06, "vento": 0.5, "fora": [Rect2(-15.8, -7.8, 31.6, 16.8), Rect2(-1.7, -40, 3.4, 26)]})
	# flores soltas na grama, na cor do anel
	for a in 5:
		var pos: Array[Vector3] = []
		for s in SET:
			for k in 7:
				var r := lerpf(RAIOS[a] + 0.75, RAIOS[a] + 1.15, g.randf()) if g.randf() < 0.5 else lerpf(RAIOS[a + 1] - 1.15, RAIOS[a + 1] - 0.75, g.randf())
				pos.append(_pol(r, 30.0 * (s + 1) + g.randf_range(-14, 14)))
		flores("margarida" if a % 2 == 0 else "papoula", pos, [FLOR_ANEL[a], (FLOR_ANEL[a] as Color).lightened(0.25)], {"longe": 34.0})
	# caixinhas de música em pedestais: dão corda, tocam, e a Bailarina vai até elas
	for c: Vector2i in [Vector2i(4, 6), Vector2i(3, 3), Vector2i(2, 9), Vector2i(1, 1), Vector2i(0, 6)]:
		var p := _pol(RAIOS[c.x + 1] - 1.05, 30.0 * (c.y + 1) + 7.0)
		var yaw := deg_to_rad(-(30.0 * (c.y + 1) + 7.0))
		cilindro(0.24, 0.92, p + Vector3(0, 0.46, 0), pedra, true, Vector3.ZERO, 0.19, "", 20)
		cilindro(0.31, 0.07, p + Vector3(0, 0.955, 0), pedra, false, Vector3.ZERO, -1.0, "", 20)
		modelo("f02_caixa_musica", p + Vector3(0, 0.99, 0), yaw, {"esc": 0.27, "colide": ""})
		var d := {"pos": p, "t": 0.0, "som": som3d("caixinha_chama", p + Vector3(0, 1.1, 0), -5.0, 34.0, false, false)}
		_caixinhas.append(d)
		interagir(p + Vector3(0, 1.10, 0), Vector3(0.75, 0.55, 0.75), "CAIXINHA — DAR CORDA", _da_corda.bind(d))
	for c: Vector2i in [Vector2i(3, 7), Vector2i(1, 4), Vector2i(4, 1)]:
		var p := _pol(RAIOS[c.x] + 0.95, 30.0 * (c.y + 1) - 8.0)
		modelo("painted_wooden_bench", p, deg_to_rad(-(30.0 * (c.y + 1) - 8.0)) + PI, {"alt": 0.85})


func _da_corda(d: Dictionary) -> void:
	main.tocar("rolo_gira", -9.0)
	d["t"] = 15.0
	(d["som"] as AudioStreamPlayer3D).play()
	_bail.chamar(d["pos"], 15.0)
	if not main.marcado("caixinha_usada"):
		main.marcar("caixinha_usada")
		main.diario("512")
		main.falas([["Caixinha de música. Que fofo.", 2.0], ["…Ela parou de girar. Ela tá VINDO.", 2.6], ["Tá. Essa música chama. Anotado.", 2.4]])
		main.anotar("caixinha", "Caixinhas nos pedestais: essa música chama a Bailarina até a caixinha. Serve para tirar ela do caminho.")


# ================================================================= k4: a praça dos quatro desenhos
func _praca() -> void:
	var pedra := _pedra()
	# o piso é o próprio desenho do RAM-510: 30 x 15,6 m
	var p := PlaneMesh.new()
	p.size = Vector2(30.0, 15.625)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/calcada.gdshader")
	m.set_shader_parameter("desenho", load("res://assets/fita02/setor05/510/RAM-510_andar11_chao.png"))
	m.set_shader_parameter("pedra", load(TEX + "cobblestone_pavement_diff.jpg"))
	malha(p, Transform3D(Basis.IDENTITY, Vector3(0, 0.035, 0.6)), m)
	for q: Array in [[Vector3(30.9, 0.10, 0.45), Vector3(0, 0.04, -7.42)], [Vector3(30.9, 0.10, 0.45), Vector3(0, 0.04, 8.62)], [Vector3(0.45, 0.10, 16.4), Vector3(-15.22, 0.04, 0.6)], [Vector3(0.45, 0.10, 16.4), Vector3(15.22, 0.04, 0.6)]]:
		caixa(q[0], q[1], pedra, false)
	var ter := pbr("farm_soil", 1.0, Color("7a6450"))
	for i in 4:
		cilindro(0.64, 0.10, DESENHOS[i] + Vector3(0, 0.03, 0), ter, false, Vector3.ZERO, 0.52, "", 28)
		var a := interagir(DESENHOS[i] + Vector3(0, 0.45, 0), Vector3(1.7, 1.0, 1.7), "%dº DESENHO — PLANTAR" % (i + 1), _plantar.bind(i))
		_areas["desenho_%d" % i] = a
	# bordadura da praça
	flores("lavanda", no_anel(Vector3.ZERO, 16.4, 17.3, 95, 172, 3.4) + no_anel(Vector3.ZERO, 16.4, 17.3, 188, 265, 3.4), [Color("7a5ac0"), Color("a48ae0")], {"sombra": true})
	flores("hortensia", no_anel(Vector3.ZERO, 16.2, 17.2, 20, 52, 0.9) + no_anel(Vector3.ZERO, 16.2, 17.2, 308, 340, 0.9), [Color("6f8fdc"), Color("b48ad4"), Color("f0b0d0")], {"sombra": true})
	for g: float in [72.0, 110.0, 250.0, 288.0]:
		var q := _pol(15.9 if absf(cos(deg_to_rad(g))) < 0.5 else 13.0, g)
		modelo("painted_wooden_bench", q * 0.985, deg_to_rad(-g) + PI, {"alt": 0.85})


func _plantar(i: int) -> void:
	if main.marcado("plantou_%d" % i):
		return
	main.marcar("viu_desenhos")
	if not main.feito("fichas"):
		main.falas([["Quatro desenhos no chão. Flor vista de cima, folha vista de lado.", 3.2], ["Deve ter livro disso em algum canto daqui.", 2.6]])
		_objetivo()
		return
	if not main.feito("enxada"):
		main.legenda("Com a mão não vai, a terra é dura. Preciso de uma enxada.", 3.0)
		_objetivo()
		return
	var tenho: Array[int] = []
	var ops := []
	for k in 4:
		if main.tem("muda_%d" % (k + 1)):
			tenho.append(k)
			ops.append(str(Fita02Dados.item("muda_%d" % (k + 1))["nome"]).trim_prefix("Muda: "))
	if ops.is_empty():
		main.legenda("Não tenho muda nenhuma comigo. Eram para ser quatro, uma de cada andar.", 3.4)
		_objetivo()
		return
	ops.append("Nenhuma, por enquanto")
	var r: int = await main.escolher("Qual muda vai no %dº desenho?" % (i + 1), ops)
	if r < 0 or r >= tenho.size():
		return
	main.tocar("cava", -8.0)
	if tenho[r] != i:
		_erros += 1
		main.legenda(["Não. A folha não bate com o desenho.", "Também não. Olhar o risco de baixo: ali é a folha, de lado.", "Errado de novo. O desenho de cima é a flor. O de baixo é como a planta cresce."][mini(_erros - 1, 2)], 3.6)
		_alarme()
		return
	main.gastar("muda_%d" % (i + 1))
	main.marcar("plantou_%d" % i)
	main.tocar("flor_abre", -6.0)
	_florada(i, true)
	_estado()
	main.legenda(["Pegou. Já tá olhando pra poça.", "Pegou. Abriu assim que o sol bateu. Vaidosa.", "Pegou. Um pedaço nasceu do outro na minha frente.", "Pegou. Agora ela tem um galho. Desculpa, mãe. Ficou bonita aqui."][i], 3.4)
	var n := 0
	for k in 4:
		n += int(main.marcado("plantou_%d" % k))
	if n < 4:
		return
	main.marcar("jardim")
	main.gravar()
	await main.esperar(0.1 if main.pressa else 3.6)
	if not is_inside_tree():
		return
	_abrir_alameda(true)
	main.falas([["AI QUE DIA BOM.", 2.2], ["A sebe abriu. Tem uma alameda ali atrás.", 2.6]])
	main.anotar("jardim", "Praça: plantei a muda certa em cada um dos quatro desenhos. A sebe do norte se abriu.")
	_objetivo()


## Errar dá corda na caixinha mais perto: ela vem.
func _alarme() -> void:
	var melhor: Dictionary = _caixinhas[4]
	melhor["t"] = 8.0
	(melhor["som"] as AudioStreamPlayer3D).play()
	_bail.chamar(melhor["pos"], 8.0)


## O desenho nasce: as plantas da muda no miolo e a flor desenhada em volta, na cor dela.
func _florada(i: int, anima := false) -> void:
	if _floradas.has(i):
		return
	var c: Vector3 = DESENHOS[i]
	var antes := get_child_count()
	var ts: Array[Transform3D] = []
	var g := RandomNumberGenerator.new()
	g.seed = 40 + i
	for k in 7:
		var a := k * 2.4
		ts.append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3.ONE * [2.7, 3.4, 2.6, 2.5][i] * g.randf_range(0.85, 1.15)), c + Vector3(cos(a), 0, sin(a)) * 0.085 * k + Vector3(0, 0.07, 0)))
	espalhar("f02_flor_%d" % (i + 1), ts, {"colide": ""})
	var esp: Array = [["tulipa", [Color("f6d23c"), Color("f8e27a")]], ["papoula", [Color("e8527e"), Color("f2a03a"), Color("f6d84a")]], ["rosa", [Color("e23a78"), Color("f080ac")]], ["margarida", [Color("fbf4f6"), Color("f4e4ec"), Color("d86aa0")]]][i]
	var pos: Array[Vector3] = []
	# pétalas do diagrama: n arcos por volta, em dois anéis alternados
	var n: int = [3, 2, 5, 3][i]
	for anel in 2:
		for k in n:
			var meio := 360.0 / n * (k + 0.5 * anel) + (60.0 if i == 0 else 0.0)
			pos.append_array(no_anel(c, 2.45 - anel * 0.65, 2.95 - anel * 0.65, meio - 140.0 / n, meio + 140.0 / n, 9.0))
	flores(esp[0], pos, esp[1], {"sombra": true, "esc": 0.9, "longe": 70.0})
	var nos: Array[Node3D] = []
	for k in range(antes, get_child_count()):
		if get_child(k) is GeometryInstance3D:
			nos.append(get_child(k))
	_floradas[i] = nos
	if not anima:
		return
	var f := func(v: float) -> void:
		for q in nos:
			if is_instance_valid(q):
				q.transform = Transform3D(Basis.from_scale(Vector3(v, v, v)), c - c * v)
	f.call(0.01)
	var tw := create_tween()
	tw.tween_method(f, 0.01, 1.0, 0.05 if main.pressa else 3.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ================================================================= alameda e antepátio
func _alameda() -> void:
	# sebe que fecha a alameda (afunda quando os quatro desenhos florescem)
	for q: Array in [[-15.0, -5.0], [-5.0, 5.0], [5.0, 15.0]]:
		var a := _pol(RAIOS[0], q[0])
		var b := _pol(RAIOS[0], q[1])
		var v := b - a
		var gr := Vector3(0, atan2(-v.z, v.x), 0)
		var caixa_ := BoxMesh.new()
		caixa_.size = Vector3(v.length() + 0.3, ALT - 0.08, 0.83)
		_porteira.append(malha(caixa_, Transform3D(Basis.from_euler(gr), (a + b) * 0.5 + Vector3(0, ALT * 0.5, 0)), _folha_mat))
		_porteira_col.append(bloqueio(Vector3(v.length() + 0.3, ALT + 0.6, 0.95), (a + b) * 0.5 + Vector3(0, ALT * 0.5, 0), gr))
		var ts: Array[Transform3D] = []
		var g := RandomNumberGenerator.new()
		g.seed = int(q[0] * 3.0) + 90
		for k in 260:
			var lado := -1.0 if k % 2 else 1.0
			var n := Vector3(g.randf_range(-0.5, 0.5), g.randf_range(-0.1, 0.6), lado).normalized() if k % 7 else Vector3(g.randf_range(-0.4, 0.4), 1, g.randf_range(-0.4, 0.4)).normalized()
			var pl := Vector3(g.randf_range(-0.5, 0.5) * v.length(), g.randf() * ALT, lado * 0.42) if k % 7 else Vector3(g.randf_range(-0.5, 0.5) * v.length(), ALT - 0.05, g.randf_range(-0.45, 0.45))
			ts.append(Transform3D(Basis.from_euler(gr) * Basis(Quaternion(Vector3.UP, n)).scaled(Vector3.ONE * g.randf_range(0.30, 0.48)), (a + b) * 0.5 + Basis.from_euler(gr) * pl))
		_porteira.append(folhagem(ts, {"cor": Color("27481b"), "cor2": Color("6d8f3e"), "flor": Color("f4c8dc"), "flores": 0.16, "vento": 0.03}))
	# caminho e canteiros em faixas
	caixa(Vector3(3.2, 0.04, 24.4), Vector3(0, 0.02, -29.8), pbr("gravel_floor", 1.8, Color("d8ccb0")), false)
	var bei := _pedra()
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.18, 0.14, 21.4), Vector3(1.72 * s, 0.06, -29.2), bei, false)
	var faixas := [["tulipa", [Color("e8483c"), Color("f07a5a")], 9.0], ["tulipa", [Color("f8c83a"), Color("f8e48a")], 9.0], ["lavanda", [Color("7a5ac0"), Color("a48ae0")], 6.0], ["papoula", [Color("e23a30"), Color("f06a4a")], 7.0], ["margarida", [Color("f6f2e4"), Color("fffaf0")], 8.0], ["dedaleira", [Color("d868a8"), Color("f0b0d4"), Color("f8f0f4")], 3.4], ["girassol", [Color("f0b41c"), Color("f8cc3a")], 1.5]]
	for s: float in [-1.0, 1.0]:
		var i := 0
		for z: float in [-19.6, -22.4, -25.2, -28.0, -30.8, -33.6, -36.4]:
			var borda := -z * tan(deg_to_rad(15.0)) - 1.1
			var f: Array = faixas[i]
			var x0 := 1.95 if s > 0.0 else -borda
			var x1 := borda if s > 0.0 else -1.95
			if x1 - x0 > 0.6:
				flores(f[0], no_ret(x0, z - 1.15, x1, z + 1.15, f[2]), f[1], {"sombra": i >= 5})
			i += 1
	# antepátio
	piso(-30.2, -42.2, 12.3, -38.4, 0.03, pbr("gravel_floor", 1.8, Color("d8ccb0")), 0.04)
	var junta: Array[Transform3D] = []
	var o := _op_sebe(Color("f4c8dc"), junta)
	for q: Array in [[Vector3(-30.3, 0, -38.4), Vector3(-20.4, 0, -38.4)], [Vector3(-20.4, 0, -38.4), Vector3(-10.6, 0, -38.5)], [Vector3(10.4, 0, -38.5), Vector3(12.4, 0, -42.0)], [Vector3(-30.3, 0, -42.0), Vector3(-30.3, 0, -38.4)], [Vector3(-30.3, 0, -42.0), Vector3(-23.4, 0, -42.0)], [Vector3(-20.6, 0, -42.0), Vector3(-12.0, 0, -42.0)]]:
		sebe(q[0], q[1], 3.0, 0.95, o)
	folhagem(junta, o)
	placa("CANTO DO LIVRO", Vector3(-20.2, 1.7, -41.42), 0.0, 0.17, Color("f0ead8"), "PatrickHand")
	caixa(Vector3(1.25, 0.32, 0.04), Vector3(-20.2, 1.7, -41.46), pbr("dark_wood", 0.8), false)


func _abrir_alameda(anima := false) -> void:
	for c in _porteira_col:
		c.set_deferred("disabled", true)
	if not anima or main.pressa:
		for n in _porteira:
			n.visible = false
		return
	main.tocar("portao_ferro", -14.0, 0.7)
	var tw := create_tween().set_parallel(true)
	for n in _porteira:
		tw.tween_property(n, "position:y", n.position.y - ALT - 0.8, 4.0).set_trans(Tween.TRANS_SINE)
	tw.chain().tween_callback(func() -> void:
		for n in _porteira:
			n.visible = false)


# ================================================================= k5: acampamentinho
func _acampamento() -> void:
	var junta: Array[Transform3D] = []
	var o := _op_sebe(Color("f6f2e6"), junta)
	for z: float in [-9.6, 9.6]:
		for i in 4:
			sebe(Vector3(-62.8 + i * 5.6, 0, z), Vector3(-57.2 + i * 5.6, 0, z), 2.6, 1.0, o)
	for z: float in [-1.0, 1.0]:
		sebe(Vector3(-40.5, 0, 9.6 * z), Vector3(-39.4, 0, 6.6 * z), 2.6, 1.0, o)
	folhagem(junta, o)
	grama(-62.8, -9.4, -40.0, 9.4, 0.0, {"dens": 80.0, "alt": 0.20, "longe": 34.0, "raiz": Color("2c5220"), "ponta": Color("86ae50"), "quanto_seca": 0.08, "vento": 0.6, "fora": [Rect2(-51.2, 3.0, 7.0, 5.0), Rect2(-54.0, -5.6, 4.6, 4.2)]})
	barraca(Vector3(-52.0, 0, -3.6), PI * 0.5)
	modelo("f02_lampiao", Vector3(-49.4, 0, -2.0), 0.4, {"colide": ""})
	luz(Vector3(-49.4, 0.5, -2.0), Color("ffc070"), 0.8, 4.0)
	modelo("f02_mochila_infantil", Vector3(-50.6, 0, -5.4), 1.1, {"colide": ""})
	# toco: a estaca vira enxada
	var toco := Vector3(-46.4, 0, -5.8)
	modelo("tree_stump_01", toco, 0.7)
	_areas["cabo_no"] = modelo("f02_enxada", toco + Vector3(-0.1, 0.55, 0.0), 0.4, {"colide": "", "bruto": true})
	(_areas["cabo_no"] as Node3D).rotation = Vector3(PI * 0.5, 0.5, 0)
	_areas["toco"] = interagir(toco + Vector3(0, 0.65, 0), Vector3(1.5, 0.9, 1.6), "TOCO — AMARRAR A ESTACA NO CABO", func() -> void:
		if not main.tem("estaca"):
			main.legenda("Um cabo de vassoura e barbante. Falta a parte que cava. A estaca da barraca do Jericó servia, e ficou no ginásio.", 3.8)
			return
		main.gastar("estaca")
		main.tocar("inv_baque", -14.0, 1.3)
		main.ganhar("enxada")
		_estado()
		_objetivo()
		main.falas([["Estaca do Jericó, cabo de vassoura, barbante. Enxada.", 3.0], ["Ele ia dizer que tá torta.", 2.2], ["Tá torta.", 1.6]]))
	# horta
	var ter := pbr("farm_soil", 1.4, Color("8a705a"))
	caixa(Vector3(6.6, 0.06, 4.6), Vector3(-47.7, 0.02, 5.5), ter, false)
	var cen: Array[Transform3D] = []
	for i in 4:
		tubo(PackedVector3Array([Vector3(-50.8, 0.03, 3.85 + i * 1.1), Vector3(-47.7, 0.05, 3.85 + i * 1.1), Vector3(-44.6, 0.03, 3.85 + i * 1.1)]), 0.20, ter, false, true, 10)
		if i > 0:
			for k in 12:
				cen.append(Transform3D(Basis(Vector3.UP, k * 1.9).scaled(Vector3.ONE * 1.5), Vector3(-50.4 + k * 0.5, 0.02, 3.85 + i * 1.1)))
	espalhar("f02_cenoura", cen, {"colide": ""})
	caixa(Vector3(0.05, 0.9, 0.05), Vector3(-44.1, 0.45, 5.5), pbr("weathered_planks", 0.5), false)
	caixa(Vector3(0.04, 0.34, 1.05), Vector3(-44.06, 0.86, 5.5), pbr("weathered_planks", 0.8, Color("d8c8a8")), false)
	placa("CENOURA DOURADA\n(DE NOVO)", Vector3(-44.03, 0.87, 5.5), PI * 0.5, 0.12, Color("4a2a18"), "PatrickHand")
	_areas["horta"] = interagir(Vector3(-47.7, 0.4, 3.9), Vector3(6.4, 0.9, 1.1), "HORTA — PLANTAR A SOBRA DO PÃO", func() -> void:
		main.marcar("horta")
		main.tocar("cava", -10.0, 1.1)
		_estado()
		main.falas([["Esfarelei a sobra do pão da minha mãe na terra.", 2.8], ["Vai que nasce padaria.", 2.4]])
		main.anotar("horta", "Acampamentinho: plantei a sobra do pão da minha mãe na horta. Vai que nasce padaria."))
	modelo("f02_regador", Vector3(-51.6, 0, 6.4), 2.0, {"colide": ""})
	# tronco oco: atalho para o hotel
	modelo("f02_tronco_oco", Vector3(-59.0, 0, 4.4), PI * 0.5, {"colide": "malha"})
	cilindro(1.0, 0.05, Vector3(-59.0, 0.03, 4.4), liso(Color("0a0806"), 1.0), false)
	passagem("E14", Vector3(-57.4, 1.0, 4.4), Vector3(1.2, 2.0, 1.6), "TRONCO OCO — DESCER", Vector3(-55.6, 0.05, 4.4), -PI * 0.5, Vector3(-62.84, 1.8, 0.4), PI * 0.5)
	flores("dedaleira", no_ret(-62.2, -8.6, -56.0, -7.4, 1.6), [Color("d868a8"), Color("f0b0d4"), Color("f8f0f4")], {"sombra": true})
	flores("margarida", no_ret(-60.0, -6.0, -42.0, 2.4, 0.42), [Color("f6f2e4"), Color("fffaf0"), Color("f4c8d8")])


# ================================================================= k3: herbário
func _herbario() -> void:
	var par := pbr("weathered_planks", 2.0, Color("cfc4a6"), {"so_relevo": true})
	var esc := pbr("wood_floor", 1.0, Color("a88a68"))
	var tel := pbr("wood_planks_grey", 1.6, Color("7a8a82"))
	piso(41, -8, 65, 8, 0.03, pbr("old_wood_floor", 2.2, Color("d8b890")), 0.05)
	var o := {"rodape": esc, "moldura": esc}
	parede(Vector3(41, 0, 8), Vector3(41, 0, -8), 4.4, 0.18, par, [{"em": 8.0, "larg": 1.8, "alt": 2.3}, {"em": 3.4, "larg": 2.4, "alt": 1.6, "base": 0.95}, {"em": 12.6, "larg": 2.4, "alt": 1.6, "base": 0.95}], o)
	parede(Vector3(41, 0, -8), Vector3(65, 0, -8), 4.4, 0.18, par, [], o)
	parede(Vector3(65, 0, -8), Vector3(65, 0, 8), 4.4, 0.18, par, [], o)
	parede(Vector3(65, 0, 8), Vector3(41, 0, 8), 4.4, 0.18, par, [], o)
	for z: float in [-4.6, 4.6]:
		caixa(Vector3(0.02, 1.6, 2.4), Vector3(41, 1.75, z), vidro(Color(0.85, 0.93, 0.90, 0.10)), false, Vector3.ZERO, "vidro")
		bloqueio(Vector3(0.1, 1.7, 2.5), Vector3(41, 1.75, z), Vector3.ZERO, true)
		caixa(Vector3(0.06, 1.6, 0.06), Vector3(41, 1.75, z), esc, false)
	# telhado de duas águas
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(25.4, 0.12, 9.5), Vector3(53, 6.05, 4.35 * s), tel, false, Vector3(0.376 * s, 0, 0))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x: float in [41.0, 65.0]:
		for v: Vector3 in [Vector3(x, 4.36, -8.1), Vector3(x, 7.72, 0), Vector3(x, 4.36, 8.1)]:
			st.set_uv(Vector2(v.z, v.y))
			st.add_vertex(v)
	st.generate_normals()
	var pm := (par as StandardMaterial3D).duplicate() as StandardMaterial3D
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	malha(st.commit(), Transform3D.IDENTITY, pm)
	for i in 6:
		caixa(Vector3(0.16, 0.22, 16), Vector3(43.2 + i * 3.9, 4.32, 0), esc, false)
	letras("HERBÁRIO", Vector3(40.86, 3.35, 0), -PI * 0.5, 0.52, liso(Color("2f4a34"), 0.6), 0.06, "AlfaSlabOne")
	# mesa comprida com as dez fichas
	_mesa(Vector3(53.0, 0.03, 0), 7.6, 1.15)
	var fic := Node3D.new()
	add_child(fic)
	_areas["fichas_no"] = fic
	for i in 10:
		var q := QuadMesh.new()
		q.size = Vector2(0.46, 0.46 * 560.0 / 1000.0)
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.material_override = _papel_na_sombra("res://assets/fita02/setor05/510/RAM-510_ficha_%02d.png" % (i + 1))
		mi.transform = Transform3D(Basis(Vector3.UP, 0.07 * sin(i * 2.7)) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(50.0 + i * 0.66, 0.838, 0.20 * cos(i * 1.7)))
		fic.add_child(mi)
	_areas["fichas"] = interagir(Vector3(53.0, 1.1, 0), Vector3(7.0, 0.7, 1.1), "FICHAS — JUNTAR", _pegar_fichas)
	for i in 4:
		modelo("asy_apothecary_cabinet", Vector3(44.6 + i * 1.15, 0.03, -7.6), 0.0)
	modelo("drawer_cabinet", Vector3(50.6, 0.03, -7.6), 0.0)
	modelo("asy_bookcase_glazed", Vector3(52.6, 0.03, -7.6), 0.0)
	modelo("asy_bookcase_glazed", Vector3(54.1, 0.03, -7.6), 0.0)
	modelo("ash_writing_desk", Vector3(63.8, 0.03, -4.6), -PI * 0.5)
	modelo("asy_microscope_brass", Vector3(56.4, 0.83, 0.1), 2.6, {"colide": ""})
	modelo("ap_side_table", Vector3(63.6, 0.03, 5.8), 0.0)
	modelo("potted_plant_04", Vector3(63.6, 0.58, 5.8), 0.0, {"colide": "", "esc": 1.5})
	caixa(Vector3(9.0, 0.02, 3.6), Vector3(53, 0.045, 0), pbr("floral_jacquard", 2.2, Color("8a5a52")), false)
	for x: float in [56.4, 57.9, 59.4, 60.9]:
		modelo("asy_specimen_shelf" if x < 58.0 else "wooden_bookshelf_worn", Vector3(x, 0.03, -7.6), 0.0)
	modelo("asy_longcase_clock", Vector3(64.7, 0.03, 0.0), -PI * 0.5)
	modelo("ladder_leaning", Vector3(48.9, 0.03, -7.2), 0.0, {"colide": ""})
	# bancadas de vaso no meio do salão: o que ficou vivo
	for q: Array in [[47.0, 4.4], [50.2, 4.4], [56.6, 4.4], [59.8, 4.4], [60.2, -3.2]]:
		_mesa(Vector3(q[0], 0.03, q[1]), 2.5, 0.85)
		for k in 4:
			if q[1] < 0.0 and k in [0, 3]:
				continue                                                   # ali ficam as duas prensas
			var nome: String = ["ap_plant_small", "ap_plant_cactus", "potted_plant_04", "planter_pot_clay"][(k + int(q[0])) % 4]
			modelo(nome, Vector3(float(q[0]) - 0.85 + k * 0.55, 0.83, float(q[1]) + 0.12 * sin(k * 2.0)), k * 1.3, {"colide": "", "esc": 1.25})
		if q[0] < 58.0:
			modelo("wooden_stool_01", Vector3(q[0], 0.03, float(q[1]) - 1.0), 0.4, {"colide": ""})
	for k in 5:                                                        # quatro na estante e um em cima do armário de vidro
		modelo("asy_specimen_jar_large", Vector3(50.225 + k * 0.25, 1.788, -7.62) if k < 4 else Vector3(52.42, 2.231, -7.62), k * 0.7, {"colide": "", "esc": 0.42})
	modelo("asy_oil_lamp", Vector3(63.7, 0.80, -5.0), 0.0, {"colide": "", "esc": 0.6})
	_terrario(Vector3(47.2, 0.03, -3.5), 0.0, "fern_02", 0.42)
	_terrario(Vector3(50.6, 0.03, -3.9), 0.0, "calathea_orbifolia_01", 0.46)
	_terrario(Vector3(55.8, 0.03, -3.9), 0.0, "anthurium_botany_01", 0.48)
	_prensa(Vector3(59.5, 0.832, -3.2), 0.2)
	_prensa(Vector3(61.0, 0.832, -3.1), -0.3)
	interagir(Vector3(50.6, 1.2, -3.4), Vector3(1.5, 1.0, 0.9), "CAIXA DE VIDRO — OLHAR", func() -> void:
		main.falas([["Tá embaçada por dentro. Só ela respira aqui.", 2.8]]))
	for q: Array in [["pachira_aquatica_01", 42.6, -6.6, 2.5], ["pachira_aquatica_01", 63.4, 7.0, 2.7], ["calathea_orbifolia_01", 42.5, 6.8, 1.1], ["anthurium_botany_01", 62.3, -7.0, 1.2], ["fern_02", 48.8, 1.9, 0.9], ["fern_02", 57.3, -1.9, 0.9]]:
		cilindro(0.30 if float(q[3]) > 2.0 else 0.23, 0.42, Vector3(q[1], 0.24, q[2]), pbr("terracotta_floor_tiles", 0.8, Color("c87850"), {"so_relevo": true}), true, Vector3.ZERO, 0.20 if float(q[3]) < 2.0 else 0.24)
		modelo(q[0], Vector3(q[1], 0.42, q[2]), float(q[1]), {"colide": "", "alt": q[3]})
	modelo("asy_medicine_bottles", Vector3(49.5, 0.83, 0.18), 0.2, {"colide": ""})
	modelo("asy_chair_windsor", Vector3(62.7, 0.03, -4.6), PI * 0.5, {"colide": ""})
	for i in 6:
		var p := Vector3(45.0 + i * 3.0, 2.35, 7.88)
		caixa(Vector3(0.74, 0.98, 0.04), p + Vector3(0, 0, 0.0), esc, false)
		cartaz("res://assets/fita02/ui/jar_exsicata_%d.jpg" % (i + 1), p + Vector3(0, 0, -0.03), PI, 0.88)
	# maços secando nas vigas, de cabeça para baixo
	for i in 6:
		for k in 5:
			var ts: Array[Transform3D] = []
			for w_ in 3:
				ts.append(Transform3D(Basis(Vector3.RIGHT, PI) * Basis(Vector3.UP, w_ * 1.3), Vector3(43.2 + i * 3.9, 4.18, -5.6 + k * 2.8)))
			folhagem(ts, {"malha": Fita02Flora.malha(["lavanda", "papoula", "capim"][(i + k) % 3]), "usa_cor": 1.0, "cor": [Color("8a7aa8"), Color("a8584a"), Color("c8b070")][(i + k) % 3], "cor2": [Color("a898b8"), Color("b87860"), Color("d8c898")][(i + k) % 3], "vento": 0.006, "sombra": false})
	for x: float in [47.0, 53.0, 59.0]:
		cilindro(0.20, 0.16, Vector3(x, 3.40, 0), liso(Color("3c5a48"), 0.4, 0.3), false, Vector3.ZERO, 0.06)
		fio(Vector3(x, 3.48, 0), Vector3(x, 4.3, 0), 0.0, 0.008)
		luz(Vector3(x, 2.95, 0), Color("ffe2b4"), 1.5, 9.0, x == 53.0)
	for x: float in [46.0, 53.0, 60.0]:
		for z: float in [-5.2, 5.2]:
			luz(Vector3(x, 2.7, z), Color("fff0dc"), 1.15, 7.5)
	for z: float in [-4.6, 4.6]:                          # o dia entrando pelas janelas
		foco(Vector3(40.2, 3.4, z), Vector3(46.4, 0, z), Color("fff4d8"), 7.0, 34.0, 10.0)
	luz(Vector3(42.6, 2.6, 0), Color("fff0d8"), 1.2, 7.0)


## Caixa de Ward: uma estufa do tamanho de uma cômoda. O vidro está embaçado por dentro.
func _terrario(em: Vector3, yaw: float, planta: String, alt: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var gr := Vector3(0, yaw, 0)
	var mad := pbr("dark_wood", 0.9, Color("b08a68"))
	var lat := liso(Color("b8923e"), 0.30, 0.75)
	var w := 1.30
	var p := 0.72
	var h0 := 0.62
	var h1 := 1.52
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			caixa(Vector3(0.07, h0, 0.07), em + b * Vector3(x * (w * 0.5 - 0.05), h0 * 0.5, z * (p * 0.5 - 0.05)), mad, false, gr)
			caixa(Vector3(0.022, h1 - h0 - 0.2, 0.022), em + b * Vector3(x * (w * 0.5 - 0.012), (h0 + 0.2 + h1) * 0.5, z * (p * 0.5 - 0.012)), lat, false, gr)
	caixa(Vector3(w + 0.04, 0.20, p + 0.04), em + b * Vector3(0, h0 + 0.10, 0), mad, false, gr)
	caixa(Vector3(w - 0.05, 0.04, p - 0.05), em + b * Vector3(0, h0 + 0.20, 0), pbr("farm_soil", 0.8, Color("8a7058")), false, gr)
	var vd := vidro(Color(0.86, 0.95, 0.90, 0.13))
	for z: float in [-1.0, 1.0]:
		caixa(Vector3(w - 0.03, h1 - h0 - 0.2, 0.006), em + b * Vector3(0, (h0 + 0.2 + h1) * 0.5, z * (p * 0.5 - 0.012)), vd, false, gr, "vidro")
		caixa(Vector3(w + 0.02, 0.022, 0.022), em + b * Vector3(0, h1, z * (p * 0.5 - 0.012)), lat, false, gr)
		caixa(Vector3(w, 0.006, 0.44), em + b * Vector3(0, h1 + 0.115, z * 0.178), vd, false, Vector3(0.60 * z, yaw, 0), "vidro")
	for x: float in [-1.0, 1.0]:
		caixa(Vector3(0.006, h1 - h0 - 0.2, p - 0.03), em + b * Vector3(x * (w * 0.5 - 0.012), (h0 + 0.2 + h1) * 0.5, 0), vd, false, gr, "vidro")
	caixa(Vector3(w + 0.03, 0.026, 0.026), em + b * Vector3(0, h1 + 0.235, 0), lat, false, gr)
	for k in 3:
		modelo(planta, em + b * Vector3(-0.38 + k * 0.38, h0 + 0.21, 0.08 * sin(k * 2.6)), yaw + k * 2.1, {"colide": "", "alt": alt * (1.0 - 0.18 * (k % 2))})
	modelo("rock_moss_set_01", em + b * Vector3(0.12, h0 + 0.20, 0.16), yaw, {"colide": "", "alt": 0.10})
	bloqueio(Vector3(w + 0.05, 1.7, p + 0.05), em + Vector3(0, 0.85, 0), gr)


## Prensa de planta: duas tábuas, papelão no meio e quatro borboletas.
func _prensa(em: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var gr := Vector3(0, yaw, 0)
	var mad := pbr("wood_floor", 0.5, Color("c8a67e"))
	for y: float in [0.014, 0.212]:
		caixa(Vector3(0.52, 0.028, 0.38), em + b * Vector3(0, y, 0), mad, false, gr)
	for i in 15:
		caixa(Vector3(0.47 - 0.012 * (i % 3), 0.0085, 0.33 - 0.010 * (i % 2)), em + b * Vector3(0.004 * sin(i * 2.1), 0.036 + i * 0.0112, 0.004 * cos(i * 1.7)), liso([Color("b89a6e"), Color("ece2c8"), Color("d8cdb0")][i % 3], 0.95), false, gr)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			cilindro(0.006, 0.29, em + b * Vector3(x * 0.225, 0.145, z * 0.155), liso(Color("b0b4b8"), 0.3, 0.8), false)
			caixa(Vector3(0.062, 0.018, 0.008), em + b * Vector3(x * 0.225, 0.252, z * 0.155), liso(Color("b8923e"), 0.3, 0.75), false, Vector3(0, yaw + x + z, 0))


## Mesa comprida de fazenda: tampo a 0,80 m.
func _mesa(c: Vector3, comp: float, larg := 0.95) -> void:
	var m := pbr("wood_floor", 0.9, Color("c8a67e"))
	var pe := pbr("wood_floor", 0.5, Color("8a6a48"))
	for i in 4:
		caixa(Vector3(comp, 0.045, larg / 4.0 - 0.006), c + Vector3(0, 0.777, (i - 1.5) * larg / 4.0), m, false)
	caixa(Vector3(comp - 0.24, 0.10, larg - 0.22), c + Vector3(0, 0.70, 0), pe, false)
	for x: float in [-1.0, 0.0, 1.0] if comp > 3.4 else [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			caixa(Vector3(0.085, 0.75, 0.085), c + Vector3(x * (comp * 0.5 - 0.20), 0.375, z * (larg * 0.5 - 0.12)), pe, false)
	bloqueio(Vector3(comp, 0.80, larg), c + Vector3(0, 0.40, 0))


func _pegar_fichas() -> void:
	var fs := []
	for i in 10:
		fs.append("res://assets/fita02/setor05/510/RAM-510_ficha_%02d.png" % (i + 1))
	await main.ler("Fichas do herbário", "", fs)
	if main.feito("fichas"):
		return
	main.ganhar("fichas")
	_estado()
	_objetivo()
	main.pista("i6", "k3")
	main.falas([["Dez fichas. Nome antigo, de outro século.", 2.8], ["É igual às etiquetas dos vasos da minha mãe.", 2.8]])


# ================================================================= k8: coreto
func _coreto() -> void:
	var fr := Vector3(-0.874, 0, -0.486)                    # para onde olham os degraus: a saída do labirinto
	var yaw := atan2(fr.x, fr.z)
	var b := Basis(Vector3.UP, yaw)
	modelo("f02_coreto", CORETO, yaw, {"colide": "", "bruto": true})
	var f := CylinderShape3D.new()
	f.radius = 5.05
	f.height = 0.752
	solido(f, Transform3D(Basis.IDENTITY, CORETO + Vector3(0, 0.376, 0)))
	bloqueio(Vector3(2.6, 0.12, 1.633), CORETO + b * Vector3(0, 0.323, 5.747), Vector3(0.478, yaw, 0))   # rampa rente ao piso
	for k in 8:
		var a := PI / 8.0 + k * TAU / 8.0
		solido(_coluna(), Transform3D(Basis.IDENTITY, CORETO + b * Vector3(cos(a) * 4.95, 2.2, sin(a) * 4.95)))
		var m := k * TAU / 8.0 + PI / 4.0
		var d := Vector3(cos(m), 0, sin(m))
		if d.z < 0.9:
			bloqueio(Vector3(3.8, 1.2, 0.12), CORETO + b * (d * 4.58 + Vector3(0, 1.3, 0)), Vector3(0, yaw + atan2(d.x, d.z), 0), true)
	# cinco bancos, um para cada pessoa da expedição
	var nomes := ["ALBERT  (JERICÓ)", "SUNNY DANTAS", "", "DOTTIR CANVAS", "KEVIN CARBALLO"]
	for i in 5:
		var a := deg_to_rad(180.0 + (i - 2) * 46.0)
		var d := b * Vector3(sin(a), 0, cos(a))
		var p := CORETO + d * 3.45 + Vector3(0, 0.755, 0)
		var y := atan2(-d.x, -d.z)
		modelo("painted_wooden_bench", p, y, {"alt": 0.90, "tinta": Color(0.95, 0.86, 0.80) if i == 2 else Color.WHITE})
		var bb := Basis(Vector3.UP, y)
		caixa(Vector3(0.80, 0.13, 0.015), p + bb * Vector3(0, 0.83, -0.10), liso(Color("c8a24c"), 0.35, 0.5), false, Vector3(0, y, 0))
		if i != 2:
			placa(nomes[i], p + bb * Vector3(0, 0.83, -0.088), y, 0.075, Color("2a1c10"))
			interagir(p + Vector3(0, 0.6, 0), Vector3(1.2, 1.0, 1.0), "BANCO: %s — LER" % nomes[i], func() -> void:
				main.legenda({0: "Do Albert. Ele ia odiar o nome dele numa plaquinha.", 1: "Do Sunny. Tem um nó de marinheiro no braço do banco.", 3: "Da Dottir. Cinco risquinhos embaixo do assento. Um, dois, três, quatro, cinco.", 4: "Do Kevin. Alguém escreveu “SINISTRO” com canivete."}[i], 3.4))
		else:
			modelo("f02_uniforme", p + bb * Vector3(0, 0.663, 0.02), y, {"colide": ""})
			_areas["uniforme"] = interagir(p + Vector3(0, 0.6, 0), Vector3(1.3, 1.0, 1.1), "BANCO SEM NOME — OLHAR", _uniforme)
	# estante de partitura
	caixa(Vector3(0.04, 1.05, 0.04), CORETO + Vector3(0, 1.28, 0), liso(Color("2a2c30"), 0.4, 0.5), false)
	caixa(Vector3(0.62, 0.42, 0.02), CORETO + b * Vector3(0, 1.92, 0) , pbr("dark_wood", 0.6), false, Vector3(-0.35, yaw, 0))
	caixa(Vector3(0.24, 0.33, 0.006), CORETO + b * Vector3(-0.135, 1.93, 0.020), liso(Color("f4eedc"), 0.9), false, Vector3(-0.35, yaw, 0.03))
	caixa(Vector3(0.24, 0.33, 0.006), CORETO + b * Vector3(0.135, 1.93, 0.020), liso(Color("efe6cc"), 0.9), false, Vector3(-0.35, yaw, -0.03))
	interagir(CORETO + Vector3(0, 1.75, 0), Vector3(0.9, 0.9, 0.9), "PARTITURA — LER", func() -> void:
		await main.ler("Duas folhas na mesma estante", "A da esquerda diz, no alto: DEVAGAR, COMO QUEM NINA.\nA da direita diz: DEPRESSA, COMO QUEM CHAMA.\n\nAs duas contam de três em três. As duas são do mesmo rolo.\n\nNo rodapé, a lápis: “mão esquerda no hotel, mão direita em casa. Juntar.”")
		main.anotar("partitura", "Coreto: duas músicas no mesmo rolo. Uma é devagar, como quem nina. A outra é depressa, como quem chama."))
	# clareira
	var junta: Array[Transform3D] = []
	var o := _op_sebe(Color("ec8ab0"), junta)
	for i in 21:
		var a0 := yaw + deg_to_rad(11.0 + i * (338.0 / 21.0))
		var a1 := yaw + deg_to_rad(11.0 + (i + 1) * (338.0 / 21.0))
		sebe(CORETO + Vector3(sin(a0), 0, cos(a0)) * 10.6, CORETO + Vector3(sin(a1), 0, cos(a1)) * 10.6, 2.6, 0.95, o)
	folhagem(junta, o)
	grama(CORETO.x - 10.4, CORETO.z - 10.4, CORETO.x + 10.4, CORETO.z + 10.4, 0.0, {"dens": 60.0, "alt": 0.12, "longe": 30.0, "raiz": Color("2c5220"), "ponta": Color("7aa648"), "quanto_seca": 0.05, "vento": 0.5, "fora": [Rect2(CORETO.x - 4.4, CORETO.z - 4.4, 8.8, 8.8)]})
	var pos: Array[Vector3] = []
	for p in no_anel(CORETO, 6.0, 6.9, 0, 360, 2.0):
		if (p - CORETO).normalized().dot(fr) < 0.93:
			pos.append(p)
	flores("hortensia", pos, [Color("e88ab4"), Color("f4c4d8"), Color("8aa0e0")], {"sombra": true})
	luz(CORETO + Vector3(0, 3.3, 0), Color("ffe2b0"), 1.2, 8.0)


static func _coluna() -> CylinderShape3D:
	var c := CylinderShape3D.new()
	c.radius = 0.16
	c.height = 3.0
	return c


func _uniforme() -> void:
	await main.ler("No bolso do uniforme", "", ["res://assets/fita02/ui/jar_ficha.jpg"], {"papel": "papel_branco"})
	if main.marcado("uniforme"):
		return
	main.marcar("uniforme")
	main.falas([["O nome do banco tá gasto. De tanto sentarem.", 2.8], ["O uniforme é do meu tamanho.", 2.4], ["Eu não sou a substituta de ninguém.", 2.8]])
	main.anotar("uniforme", "Coreto: um banco para cada um. No meu, o nome está gasto de tanto sentarem, e tem um uniforme de Bailarina dobrado, do meu tamanho. A vaga já tem o meu nome.")


# ================================================================= k10: o lago
func _lago() -> void:
	var lodo := pbr("damp_sand", 2.4, Color("5a6048"))
	var x0 := LAGO.position.x
	var z0 := LAGO.position.y
	var x1 := LAGO.end.x
	var z1 := LAGO.end.y
	piso(x0 - 0.2, z0 - 0.2, x1 + 0.2, z1 + 0.2, -1.7, lodo)
	for q: Array in [[Vector3(x1 - x0, 1.8, 0.4), Vector3((x0 + x1) * 0.5, -0.95, z0 - 0.1)], [Vector3(x1 - x0, 1.8, 0.4), Vector3((x0 + x1) * 0.5, -0.95, z1 + 0.1)], [Vector3(0.4, 1.8, z1 - z0), Vector3(x0 - 0.1, -0.95, (z0 + z1) * 0.5)], [Vector3(0.4, 1.8, z1 - z0), Vector3(x1 + 0.1, -0.95, (z0 + z1) * 0.5)]]:
		caixa(q[0], q[1], lodo, false)
	var ag := agua(x0, z0, x1, z1, -0.16, {})
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/lago.gdshader")
	for k: Array in [["cor", Color("4a7a72")], ["funda", Color("0c2a2c")], ["turva", 0.9], ["onda", 0.22], ["caustica", 0.1], ["rumo_morro", PI], ["pingos", _pingos]]:
		m.set_shader_parameter(k[0], k[1])
	ag.material_override = m
	_aguas.append(m)
	# margem de pedra irregular
	var g := RandomNumberGenerator.new()
	g.seed = 77
	var ped := [pbr("rock_boulder_dry", 1.2, Color("b8b4a4")), pbr("rock_boulder_dry", 1.2, Color("9aa090")), pbr("rock_boulder_dry", 1.2, Color("c8c0a8"))]
	var peri: Array[Vector3] = []
	var x := x0
	while x < x1:
		peri.append(Vector3(x, 0, z0))
		peri.append(Vector3(x, 0, z1))
		x += 0.85
	var z := z0
	while z < z1:
		peri.append(Vector3(x0, 0, z))
		peri.append(Vector3(x1, 0, z))
		z += 0.85
	for i in peri.size():
		var p := peri[i]
		if absf(p.x + 30.0) < 1.5 and p.z < z0 + 0.1:
			continue
		esfera(Vector3(g.randf_range(0.42, 0.72), g.randf_range(0.18, 0.36), g.randf_range(0.38, 0.62)), p + Vector3(g.randf_range(-0.2, 0.2), -0.04, g.randf_range(-0.2, 0.2)), ped[i % 3], false, Vector3(0, g.randf() * TAU, g.randf_range(-0.15, 0.15)))
	for q: Array in [[Vector3(x0 - 0.2, 0, z0 - 0.35), Vector3(-31.2, 0, z0 - 0.35)], [Vector3(-28.8, 0, z0 - 0.35), Vector3(x1 + 0.2, 0, z0 - 0.35)], [Vector3(x0 - 0.35, 0, z1 + 0.35), Vector3(x1 + 0.35, 0, z1 + 0.35)], [Vector3(x0 - 0.35, 0, z0), Vector3(x0 - 0.35, 0, z1)], [Vector3(x1 + 0.35, 0, z0), Vector3(x1 + 0.35, 0, z1)]]:
		var v: Vector3 = q[1] - q[0]
		bloqueio(Vector3(v.length(), 1.2, 0.2), (q[0] + q[1]) * 0.5 + Vector3(0, 0.5, 0), Vector3(0, atan2(-v.z, v.x), 0), true)
	# píer
	var tab := pbr("wood_planks_grey", 1.0, Color("c8b69c"))
	for i in 30:
		caixa(Vector3(2.3, 0.05, 0.27), Vector3(-30, 0.05, 49.4 + i * 0.30), tab, false, Vector3(0, 0.012 * sin(i * 2.1), 0))
	bloqueio(Vector3(2.4, 0.3, 9.4), Vector3(-30, -0.09, 53.8))
	for i in 4:
		for s: float in [-1.0, 1.0]:
			cilindro(0.09, 2.6, Vector3(-30 + 1.12 * s, -0.55, 50.6 + i * 2.5), pbr("bark_brown_02", 0.6, Color("9a8a78")), false)
	for q: Array in [[Vector3(0.12, 1.2, 8.4), Vector3(-31.25, 0.6, 54.4)], [Vector3(0.12, 1.2, 8.4), Vector3(-28.75, 0.6, 54.4)], [Vector3(2.4, 1.2, 0.12), Vector3(-30, 0.6, 58.55)]]:
		bloqueio(q[0], q[1], Vector3.ZERO, true)
	for q: Array in [[-38.0, 55.0, 1.6], [-41.5, 58.0, 1.3], [-36.0, 60.5, 1.8], [-46.0, 66.0, 1.5], [-49.0, 54.5, 1.7], [-26.8, 66.0, 1.4], [-40.0, 68.2, 1.6], [-52.0, 62.0, 1.4], [-33.6, 53.0, 1.2], [-26.4, 54.6, 1.5], [-27.2, 60.4, 1.2], [-43.6, 53.4, 1.4], [-47.6, 59.6, 1.6], [-38.8, 64.4, 1.3], [-53.6, 68.0, 1.5], [-23.6, 69.6, 1.5]]:
		modelo("f02_ninfeia", Vector3(q[0], -0.15, q[1]), q[0], {"colide": "", "esc": q[2]})
	var juncos: Array[Vector3] = []
	for i in 90:
		var p: Vector3 = peri[g.randi() % peri.size()]
		if p.distance_to(Vector3(-30, 0, z0)) > 4.0:
			juncos.append(p + Vector3(g.randf_range(-0.8, 0.8), 0.0, g.randf_range(-0.8, 0.8)))
	flores("capim", juncos, [Color("c8b478"), Color("d8c898")], {"esc": 1.7, "sombra": true})
	flores("papoula", no_ret(-62.0, 44.5, -58.0, 77.0, 0.9) + no_ret(-22.0, 60.0, -16.5, 77.0, 0.9), [Color("e23a30"), Color("f06a4a"), Color("f8f0e0")])
	flores("margarida", no_ret(-58.0, 44.0, -17.0, 48.6, 1.1) + no_ret(-58.0, 73.4, -17.0, 78.0, 0.9), [Color("f6f2e4"), Color("fffaf0"), Color("f4d878")])
	grama(-62.8, 42.4, -15.4, 78.8, 0.0, {"dens": 74.0, "alt": 0.26, "longe": 44.0, "raiz": Color("2c5220"), "ponta": Color("8ab054"), "quanto_seca": 0.14, "vento": 0.8, "fora": [Rect2(LAGO.position - Vector2(0.4, 0.4), LAGO.size + Vector2(0.8, 0.8))]})
	modelo("painted_wooden_bench", Vector3(-36.5, 0, 47.4), 0.0, {"alt": 0.88})
	var junta: Array[Transform3D] = []
	var o := _op_sebe(Color("f6f2e6"), junta)
	for i in 8:
		sebe(Vector3(-62.8 + i * 5.95, 0, 42.6), Vector3(-56.8 + i * 5.95, 0, 42.6), 2.6, 1.0, o)
	folhagem(junta, o)
	interagir(Vector3(-30, 0.7, 58.0), Vector3(2.4, 1.4, 1.2), "ÁGUA — OLHAR", func() -> void:
		main.falas([["No teto não tem passarinho.", 2.4], ["Na água tem.", 2.0], ["E tem um morro. Com alguma coisa pendurada em cima.", 3.0], ["Olhei pra cima de novo. Tinta.", 2.6]])
		main.anotar("lago", "Lago das ninfeias: o reflexo não é o do teto. Na água as nuvens andam, passa passarinho, e tem um morro com alguma coisa pendurada em cima."))


# ================================================================= k6: canto do livro
func _canto_do_livro() -> void:
	piso(-30, -56, -14, -42, 0.03, pbr("cobblestone_pavement", 2.2, Color("d0c8b8")), 0.05)
	var junta: Array[Transform3D] = []
	var o := _op_sebe(Color("8a62c0"), junta)
	for q: Array in [[Vector3(-30.3, 0, -56.2), Vector3(-30.3, 0, -49.0)], [Vector3(-30.3, 0, -49.0), Vector3(-30.3, 0, -42.0)], [Vector3(-30.3, 0, -56.2), Vector3(-22.0, 0, -56.2)], [Vector3(-22.0, 0, -56.2), Vector3(-13.5, 0, -56.2)], [Vector3(-13.4, 0, -56.2), Vector3(-13.4, 0, -49.0)], [Vector3(-13.4, 0, -49.0), Vector3(-13.4, 0, -42.0)]]:
		sebe(q[0], q[1], 3.4, 0.95, o)
	folhagem(junta, o)
	# caramanchão com glicínia
	var mad := pbr("weathered_planks", 1.0, Color("f0e4d0"))
	var g := RandomNumberGenerator.new()
	g.seed = 511
	for x: float in [-27.0, -24.2, -19.8, -17.0]:           # o meio fica livre: é a entrada
		for z: float in [-53.4, -45.0]:
			caixa(Vector3(0.20, 3.1, 0.20), Vector3(x, 1.55, z), mad)
	for z: float in [-53.4, -45.0]:
		caixa(Vector3(12.0, 0.20, 0.12), Vector3(-22, 3.18, z), mad, false)
	for i in 14:
		caixa(Vector3(0.10, 0.16, 10.2), Vector3(-27.6 + i * 0.86, 3.34, -49.2), mad, false)
	var fo: Array[Transform3D] = []
	var ca: Array[Transform3D] = []
	for i in 620:
		fo.append(Transform3D(Basis(Quaternion(Vector3.UP, Vector3(g.randf_range(-1, 1), g.randf_range(0.1, 1), g.randf_range(-1, 1)).normalized())).scaled(Vector3.ONE * g.randf_range(0.26, 0.46)), Vector3(g.randf_range(-28, -16), 3.42 + g.randf() * 0.18, g.randf_range(-54.4, -44.2))))
	for i in 130:
		var p := Vector3(g.randf_range(-27.6, -16.4), 3.30, g.randf_range(-54.0, -44.6))
		var comp := g.randf_range(0.35, 0.95)
		for k in 9:
			ca.append(Transform3D(Basis(Quaternion(Vector3.UP, Vector3(cos(k * 2.4), -0.7, sin(k * 2.4)).normalized())).scaled(Vector3.ONE * lerpf(0.22, 0.07, k / 8.0)), p - Vector3(0, comp * k / 8.0, 0)))
	folhagem(fo, {"cor": Color("3f6a2c"), "cor2": Color("8ab054"), "vento": 0.05})
	folhagem(ca, {"cor": Color("8a6ad0"), "cor2": Color("c8b0f0"), "vento": 0.09, "sombra": false, "luz_atravessa": 0.7})
	# leitoril de pedra com o livro
	var pedra := _pedra()
	var c := Vector3(-22, 0, -50.4)
	caixa(Vector3(0.9, 0.14, 0.7), c + Vector3(0, 0.10, 0), pedra)
	cilindro(0.26, 0.92, c + Vector3(0, 0.62, 0), pedra, true, Vector3.ZERO, 0.20)
	caixa(Vector3(1.34, 0.08, 0.62), c + Vector3(0, 1.12, 0), pedra, true, Vector3(0.30, 0, 0))
	caixa(Vector3(1.20, 0.07, 0.42), c + Vector3(0, 1.20, 0.01), liso(Color("5a3a2a"), 0.7), false, Vector3(0.30, 0, 0))
	caixa(Vector3(1.14, 0.05, 0.36), c + Vector3(0, 1.245, 0.02), liso(Color("e6dcc0"), 0.95), false, Vector3(0.30, 0, 0))
	for q: Array in [["pag_lisa", "res://assets/fita02/setor05/511/RAM-511_livro_tatil.png"], ["pag_riscada", "res://assets/fita02/ui/jar_pagina_riscada.jpg"]]:
		var qm := QuadMesh.new()
		qm.size = Vector2(1.10, 1.10 * 540.0 / 1930.0)
		_areas[q[0]] = malha(qm, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.30), c + Vector3(0, 1.275, 0.028)), _papel_na_sombra(q[1]))
	_areas["livro"] = interagir(c + Vector3(0, 1.30, 0.05), Vector3(1.5, 0.7, 0.9), "LIVRO — PASSAR O DEDO", _livro)
	luz(c + Vector3(0, 2.5, 0.9), Color("f0e8ff"), 1.3, 6.0)
	modelo("painted_wooden_bench", Vector3(-27.4, 0.03, -49.0), PI * 0.5, {"alt": 0.88})
	modelo("wooden_bookshelf_worn", Vector3(-24.6, 0.03, -55.2), 0.0)
	modelo("wooden_bookshelf_worn", Vector3(-19.4, 0.03, -55.2), 0.0)
	hera(Vector3(-24.6, 0, -54.95), 0.0, Vector2(1.6, 2.4), {"cor": Color("2f5220"), "cor2": Color("7fa648"), "dens": 18.0, "de_cima": true})
	hera(Vector3(-19.4, 0, -54.95), 0.0, Vector2(1.6, 2.4), {"cor": Color("2f5220"), "cor2": Color("7fa648"), "dens": 18.0, "de_cima": true})
	flores("lavanda", no_ret(-29.4, -55.4, -26.2, -54.6, 5.0) + no_ret(-17.8, -55.4, -14.4, -54.6, 5.0), [Color("7a5ac0"), Color("a48ae0")], {"sombra": true})


func _papel_na_sombra(arq: String) -> StandardMaterial3D:
	var m := (imagem(arq) as StandardMaterial3D).duplicate() as StandardMaterial3D
	m.albedo_color = Color(0.72, 0.70, 0.66)
	return m


func _livro() -> void:
	if main.feito("relevo"):
		main.ler("Página riscada", "", ["res://assets/fita02/ui/jar_pagina_riscada.jpg"])
		return
	if not main.marcado("tocou_livro"):
		main.marcar("tocou_livro")
		main.diario("511")
		await main.ligacao([["", "Tem que fechar os olhos pra ler esse."], ["", "Parece vazio. O dedo diz que não é."], ["", "Valeu, Fabiby. Aquela tarde inteira de ditado serviu."]], "")
	if not main.tem("carbono"):
		main.legenda("Queria guardar isso num papel. Carbono copiava. Tinha um pendurado no varal, lá na vila.", 3.8)
		_objetivo()
		return
	var c := Fita02Esfrega.new()
	c.main = main
	var v: Variant = await main.janela(c)
	if v != true and not main.robo:
		return
	main.gastar("carbono")
	main.ganhar("relevo")
	_estado()
	_objetivo()
	main.falas([["Li. Li de novo.", 2.0], ["Não vou falar em voz alta. Não aqui.", 2.6], ["Um sinal se repete na página inteira. Sempre o mesmo.", 3.0]])
	main.anotar("relevo", "Canto do livro: esfreguei o carbono na página e o relevo apareceu, pelo avesso. Um dos sinais se repete o tempo todo.")


# ================================================================= o portão de seis pinos
func _portao_de_pinos() -> void:
	var tij := pbr("red_brick_03", 2.0, Color("d8b0a0"))
	var pedra := _pedra()
	var fer := liso(Color("2c3a34"), 0.45, 0.5)
	parede(Vector3(-12, 0, -42), Vector3(12, 0, -42), 3.6, 0.34, tij, [{"em": 12.0, "larg": 3.4, "alt": 3.6}])
	parede(Vector3(12, 0, -42), Vector3(12, 0, -66), 3.6, 0.34, tij)
	parede(Vector3(12, 0, -66), Vector3(-12, 0, -66), 3.6, 0.34, tij, [{"em": 12.0, "larg": 2.6, "alt": 3.6}])
	parede(Vector3(-12, 0, -66), Vector3(-12, 0, -42), 3.6, 0.34, tij)
	for q: Array in [[Vector3(-6.9, 3.66, -42), 10.4, 0.0], [Vector3(6.9, 3.66, -42), 10.4, 0.0], [Vector3(-6.7, 3.66, -66), 10.8, 0.0], [Vector3(6.7, 3.66, -66), 10.8, 0.0], [Vector3(-12, 3.66, -54), 24.4, PI * 0.5], [Vector3(12, 3.66, -54), 24.4, PI * 0.5]]:
		caixa(Vector3(q[1], 0.12, 0.5), q[0], pedra, false, Vector3(0, q[2], 0))
	for x: float in [-2.05, 2.05]:
		caixa(Vector3(0.80, 3.9, 0.80), Vector3(x, 1.95, -42), pedra)
		caixa(Vector3(0.98, 0.16, 0.98), Vector3(x, 3.96, -42), pedra, false)
		esfera(Vector3.ONE * 0.34, Vector3(x, 4.36, -42), pedra, false)
	# folhas de ferro
	for s: float in [-1.0, 1.0]:
		_folhas_k7.append(_folha_ferro(Vector3(1.64 * s, 0, -42), 1.60, 3.0, s, fer))
	_k7_col = bloqueio(Vector3(3.3, 3.2, 0.16), Vector3(0, 1.6, -42), Vector3.ZERO, true)
	# a placa com a cela de seis pinos, no pilar da direita
	var lat := liso(Color("c8a24c"), 0.32, 0.6)
	caixa(Vector3(0.66, 1.02, 0.04), Vector3(2.05, 1.42, -41.58), lat, false)
	placa("O SINAL QUE MAIS SE REPETE", Vector3(2.05, 1.855, -41.555), 0.0, 0.062, Color("2a1c10"))
	for i in 3:
		for k in 2:
			var p := Vector3(1.935 + k * 0.23, 1.68 - i * 0.23, -41.55)
			cilindro(0.078, 0.02, p, liso(Color("5a4420"), 0.6, 0.3), false, Vector3(PI * 0.5, 0, 0), -1.0, "", 18)
			var e := SphereMesh.new()
			e.radius = 0.060
			e.height = 0.120
			e.radial_segments = 16
			e.rings = 8
			_pinos_no.append(malha(e, Transform3D(Basis.IDENTITY, p), liso(Color("e8d8a8"), 0.25, 0.5)))
			_areas["pino_%d_%d" % [i, k]] = interagir(p + Vector3(0, 0, 0.05), Vector3(0.215, 0.215, 0.22), "", _aperta.bind(i, k))
	cilindro(0.018, 0.26, Vector3(2.05, 0.93, -41.48), lat, false, Vector3(0.6, 0, 0))
	esfera(Vector3.ONE * 0.042, Vector3(2.05, 0.825, -41.405), liso(Color("7a2430"), 0.35), false)
	_areas["alavanca_k7"] = interagir(Vector3(2.05, 0.89, -41.45), Vector3(0.44, 0.34, 0.34), "ALAVANCA DO PORTÃO — BAIXAR", _tenta_portao)
	hera(Vector3(-7.4, 0, -41.80), 0.0, Vector2(8.6, 3.6), {"cor": Color("2f5220"), "cor2": Color("6f9140"), "flor": Color("d83a4a"), "flores": 0.20, "dens": 20.0})
	hera(Vector3(7.8, 0, -41.80), 0.0, Vector2(7.6, 3.6), {"cor": Color("2f5220"), "cor2": Color("6f9140"), "flor": Color("d83a4a"), "flores": 0.20, "dens": 20.0})
	for q: Array in [[Vector3(-11.80, 0, -54), PI * 0.5, 23.0], [Vector3(11.80, 0, -54), -PI * 0.5, 23.0], [Vector3(-7.0, 0, -65.80), 0.0, 9.0], [Vector3(7.0, 0, -65.80), 0.0, 9.0]]:
		hera(q[0], q[1], Vector2(q[2], 3.6), {"cor": Color("2f5220"), "cor2": Color("6f9140"), "flor": Color("f0a8b8"), "flores": 0.16, "dens": 14.0})


func _folha_ferro(em: Vector3, larg: float, alt: float, s: float, m: Material) -> Node3D:
	var n := Node3D.new()
	n.position = em
	add_child(n)
	var pec := func(t: Vector3, p: Vector3) -> void:
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = t
		mi.mesh = b
		mi.material_override = m
		mi.position = p
		n.add_child(mi)
	for y: float in [0.16, 1.15, alt - 0.35]:
		pec.call(Vector3(larg, 0.05, 0.05), Vector3(-s * larg * 0.5, y, 0))
	for i in 10:
		var x := -s * larg * (i + 0.5) / 10.0
		var h := alt - 0.30 + 0.34 * sin(PI * 0.5 * (i + 0.5) / 10.0)
		pec.call(Vector3(0.028, h - 0.08, 0.028), Vector3(x, h * 0.5 + 0.04, 0))
		var c := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.034
		cm.height = 0.13
		cm.radial_segments = 6
		c.mesh = cm
		c.material_override = m
		c.position = Vector3(x, h + 0.06, 0)
		n.add_child(c)
	return n


func _aperta(i: int, k: int) -> void:
	_pinos[i][k] = not _pinos[i][k]
	main.tocar("tecla", -12.0, 1.0 if _pinos[i][k] else 0.84)
	_mostra_pinos()
	if not main.marcado("viu_cela"):
		main.marcar("viu_cela")
		main.falas([["Seis pinos. Chama cela. Cela Braille.", 2.6], ["Aqui até letra mora em cela.", 2.4]])


func _mostra_pinos() -> void:
	for i in 3:
		for k in 2:
			_pinos_no[i * 2 + k].position.z = -41.535 if _pinos[i][k] else -41.578
			prompt(_areas["pino_%d_%d" % [i, k]], "PINO %s, %s — %s" % [["DE CIMA", "DO MEIO", "DE BAIXO"][i], ["ESQUERDA", "DIREITA"][k], "SOLTAR" if _pinos[i][k] else "LEVANTAR"], not main.marcado("portao_k7"))


func _tenta_portao() -> void:
	if _pinos == PINOS_CERTOS:
		main.marcar("portao_k7")
		main.tocar("portao_ferro", -5.0)
		_estado()
		_objetivo()
		main.legenda("Abriu.")
		return
	main.tocar("trancado", -9.0)
	if not main.feito("relevo"):
		main.legenda("O sinal que mais se repete. Onde? Preciso achar onde ele está escrito.", 3.2)
	elif _pinos == [[true, false], [true, false], [true, true]]:
		main.legenda("Igualzinho ao carbono, e não vai. O carbono pega a página por trás.", 3.6)
	else:
		main.legenda("Não. O que mais se repete na página.", 2.6)


# ================================================================= k7: a caixa de música
func _palco() -> void:
	piso(-11.9, -65.9, 11.9, -42.0, 0.03, pbr("gravel_floor", 1.8, Color("dcd0b4")), 0.05)
	modelo("f02_palco", PALCO, 0.0, {"colide": "", "bruto": true})
	bloqueio(Vector3(6.2, 1.02, 3.6), PALCO + Vector3(0, 0.51, 0))
	bloqueio(Vector3(6.1, 5.0, 0.8), PALCO + Vector3(0, 2.6, -2.1))
	bloqueio(Vector3(1.5, 0.9, 0.9), PALCO + Vector3(0, 0.45, 2.1))
	bloqueio(Vector3(4.2, 1.2, 1.5), PALCO + Vector3(0, 1.5, -0.55))
	# o rolo: mesma folha e mesmos pinos do RAM-512
	_rolo = Node3D.new()
	_rolo.position = PALCO + Vector3(0, 1.20, -0.55)
	add_child(_rolo)
	_pino_rolo = Node3D.new()
	_rolo.add_child(_pino_rolo)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 56
	for i in N:
		var a0 := TAU * i / N
		var a1 := TAU * (i + 1) / N
		for q: Array in [[-1.7, a0, 0.0], [1.7, a0, 1.0], [1.7, a1, 1.0], [-1.7, a0, 0.0], [1.7, a1, 1.0], [-1.7, a1, 0.0]]:
			st.set_normal(Vector3(0, cos(q[1]), sin(q[1])))
			st.set_uv(Vector2(float(q[1]) / TAU, q[2]))
			st.add_vertex(Vector3(q[0], cos(q[1]) * 0.70, sin(q[1]) * 0.70))
	var mr := (imagem("res://assets/fita02/tex/jar_rolo.jpg") as StandardMaterial3D).duplicate() as StandardMaterial3D
	mr.metallic = 0.45
	mr.roughness = 0.34
	mr.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cil := MeshInstance3D.new()
	cil.mesh = st.commit()
	cil.material_override = mr
	_pino_rolo.add_child(cil)
	var ouro := liso(Color("cfa24c"), 0.28, 0.6)
	for x: float in [-1.7, 1.7]:
		var t := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = 0.735
		tm.bottom_radius = 0.735
		tm.height = 0.07
		tm.radial_segments = 56
		t.mesh = tm
		t.material_override = ouro
		t.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x, 0, 0))
		_pino_rolo.add_child(t)
	var d := JSON.parse_string(FileAccess.get_file_as_string("res://data/fita02/rolo.json")) as Dictionary
	var ts: Array[Transform3D] = []
	for p: Array in d["pinos"]:
		var a := float(p[0]) * TAU
		ts.append(Transform3D(Basis(Vector3.RIGHT, a), Vector3(-1.7 + 3.4 * float(p[1]), cos(a) * 0.72, sin(a) * 0.72)))
	# a segunda canção: pinos menores entre as fileiras (as notas da canção de ninar)
	var can := JSON.parse_string(FileAccess.get_file_as_string("res://data/fita02/cancao.json")) as Dictionary
	var finos: Array[Transform3D] = []
	for mao: String in ["direita", "esquerda"]:
		for n: Array in can["dorme"][mao]:
			var a := float(n[0]) / 48.0 * TAU * 0.96
			finos.append(Transform3D(Basis(Vector3.RIGHT, a), Vector3(-1.60 + 3.2 * float(absi(hash(n[2])) % 29) / 28.0, cos(a) * 0.715, sin(a) * 0.715)))
	for q: Array in [[ts, 0.022, 0.075, liso(Color("3a2a14"), 0.35, 0.5)], [finos, 0.009, 0.05, liso(Color("c4c8cc"), 0.25, 0.7)]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var pm := CylinderMesh.new()
		pm.top_radius = float(q[1]) * 0.7
		pm.bottom_radius = q[1]
		pm.height = q[2]
		pm.radial_segments = 8
		mm.mesh = pm
		mm.instance_count = (q[0] as Array).size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, q[0][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = q[3]
		_pino_rolo.add_child(mi)
	_manivela = modelo("f02_manivela", PALCO + Vector3(3.22, 1.20, -0.55), 0.0, {"colide": "", "bruto": true})
	_areas["manivela"] = interagir(PALCO + Vector3(3.35, 1.20, -0.55), Vector3(0.8, 1.1, 1.1), "MANIVELA — DAR CORDA", _corda_palco)
	# alavanca que empurra o rolo de lado: começa no meio, tem dois lados, sem legenda
	var al := Node3D.new()
	al.position = PALCO + Vector3(3.12, 1.02, 0.95)
	add_child(al)
	_areas["alavanca_no"] = al
	for q: Array in [[Vector3(0.035, 0.42, 0.035), Vector3(0, 0.21, 0), ouro], [Vector3(0.10, 0.10, 0.10), Vector3(0, 0.45, 0), liso(Color("7a2430"), 0.35)]]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = q[0]
		mi.mesh = bm
		mi.material_override = q[2]
		mi.position = q[1]
		al.add_child(mi)
	caixa(Vector3(0.16, 0.05, 0.60), PALCO + Vector3(3.12, 1.01, 0.95), ouro, false)
	_areas["alavanca"] = interagir(PALCO + Vector3(3.2, 1.25, 0.95), Vector3(0.7, 0.75, 0.7), "ALAVANCA DO ROLO — PASSAR PARA O LADO", _passa_rolo)
	interagir(PALCO + Vector3(0, 0.75, 1.95), Vector3(3.6, 1.0, 0.5), "CAIXA DE MÚSICA — OLHAR", func() -> void:
		main.ler("O rolo da caixa", "Um rolo, duas canções. Os pinos grossos são de uma. Os finos, no meio deles, são de outra. A alavanca empurra o rolo de lado e troca.", ["res://assets/fita02/setor05/512/RAM-512_caixa_cilindro.jpg"]))
	if main.marcado("tocou_palco"):
		_posicao = 0
	_som_duas = som3d("ram512_caixa", PALCO + Vector3(0, 2.0, 0), -80.0, 70.0, true, false)
	_som_chama = som3d("caixinha_chama", PALCO + Vector3(0, 2.0, 0), -80.0, 70.0, true, false)
	_som_dorme = som3d("caixinha_dorme", PALCO + Vector3(0, 2.0, 0), -80.0, 70.0, true, false)
	_foco_palco = foco(Vector3(0, 11.0, -46.0), PEDESTAL + Vector3(0, 0.9, 0), Color("fff0d8"), 60.0, 22.0, 13.0, true)
	luz(PALCO + Vector3(0, 3.4, 0.8), Color("ffe0b0"), 0.7, 7.0)
	caixa(Vector3(2.0, 0.03, 10.6), Vector3(0, 0.045, -49.8), pbr("velour_velvet", 0.8, Color("a83038")), false)
	var fer := liso(Color("2c3a34"), 0.45, 0.5)
	var postes := [Vector3(-7.6, 0, -45.0), Vector3(7.6, 0, -45.0), Vector3(-7.6, 0, -53.0), Vector3(7.6, 0, -53.0), Vector3(-7.6, 0, -61.0), Vector3(7.6, 0, -61.0)]
	for i in postes.size():
		var p: Vector3 = postes[i]
		cilindro(0.055, 4.2, p + Vector3(0, 2.1, 0), fer, true, Vector3.ZERO, 0.04)
		cilindro(0.13, 0.12, p + Vector3(0, 0.08, 0), fer, false)
		esfera(Vector3.ONE * 0.12, p + Vector3(0, 4.26, 0), ouro, false)
	var bulbo := liso(Color("ffe2a0"), 0.4, 0.0, 2.6)
	for q: Array in [[0, 1], [2, 3], [0, 2], [1, 3], [2, 4], [3, 5], [0, 3], [1, 2]]:
		var a: Vector3 = postes[q[0]] + Vector3(0, 4.15, 0)
		var b: Vector3 = postes[q[1]] + Vector3(0, 4.15, 0)
		fio(a, b, 0.55, 0.007)
		var n := int(a.distance_to(b) / 0.85)
		for k in range(1, n):
			var u := float(k) / n
			esfera(Vector3.ONE * 0.055, a.lerp(b, u) - Vector3(0, 0.55 * 4.0 * u * (1.0 - u) + 0.06, 0), bulbo, false)
	for p: Vector3 in [Vector3(0, 3.4, -45.6), Vector3(-4.0, 3.4, -53.0), Vector3(4.0, 3.4, -53.0)]:
		luz(p, Color("ffd890"), 0.9, 8.0)
	flores("tulipa", no_ret(-3.7, -55.0, -1.2, -54.0, 9.0) + no_ret(1.2, -55.0, 3.7, -54.0, 9.0), [Color("e8483c"), Color("f6a83a"), Color("f8e8d8")], {"sombra": true})
	# plateia: dez cadeiras, uma flor em cada
	var fl: Array = [[], [], [], []]
	for i in 10:
		var x: float = [-5.6, -4.2, -2.8, 2.8, 4.2][i % 5]
		var z := -47.4 - 1.7 * (i / 5)
		modelo("painted_wooden_chair_01", Vector3(x, 0.03, z), PI + 0.06 * sin(i * 3.0), {})
		(fl[i % 4] as Array).append(Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3.ONE * 0.9), Vector3(x, 0.50, z)))
	for i in 4:
		var tf: Array[Transform3D] = []
		tf.assign(fl[i])
		espalhar("f02_muda_%d" % (i + 1), tf, {"colide": ""})
	flores("rosa", no_ret(-11.3, -65.3, -4.4, -63.9, 2.6) + no_ret(4.4, -65.3, 11.3, -63.9, 2.6), [Color("d8364a"), Color("f08a9a"), Color("f8e4e4")], {"sombra": true})
	flores("hortensia", no_ret(-11.4, -62.0, -10.4, -44.0, 0.9) + no_ret(10.4, -62.0, 11.4, -44.0, 0.9), [Color("7a92dc"), Color("b89adc"), Color("f0c0d8")], {"sombra": true})


func _corda_palco() -> void:
	if main.feito("melodia"):
		main.legenda("Deixa. Ela tá dormindo.")
		return
	main.tocar("rolo_gira", -6.0)
	_corda = 34.0
	_toca_palco()
	if not main.marcado("tocou_palco"):
		main.marcar("tocou_palco")
		main.diario("512")
		main.falas([["Duas músicas, uma por cima da outra. Vou gravar.", 3.0], ["De longe.", 1.4], ["…Ela vem. ELA VEM.", 2.2]])


func _passa_rolo() -> void:
	if main.feito("melodia"):
		return
	_posicao = 1 if _posicao == 0 else 0
	main.tocar("rolo_gira", -10.0, 1.4)
	_sono = 0.0
	if _corda <= 0.0:
		return
	_toca_palco()
	var ja := "ouviu_dorme" if _posicao == 1 else "ouviu_chama"
	if not main.marcado(ja):
		main.marcar(ja)
		main.legenda("Essa eu conheço. Minha mãe canta. Errando a letra." if _posicao == 1 else "Só uma agora. É a das caixinhas. A que chama.", 3.0)


func _toca_palco() -> void:
	var sons: Array[AudioStreamPlayer3D] = [_som_duas, _som_chama, _som_dorme]
	var certo := sons[_posicao + 1]
	for s in sons:
		if s == certo:
			if not s.playing:
				s.play()
			create_tween().tween_property(s, "volume_db", -3.0, 0.5)
		elif s.playing:
			var tw := create_tween()
			tw.tween_property(s, "volume_db", -60.0, 0.4)
			tw.tween_callback(s.stop)
	if _posicao == 1:
		_bail.ninar()
	else:
		_bail.chamar_palco()


func _parar_musica() -> void:
	_corda = 0.0
	_sono = 0.0
	for s: AudioStreamPlayer3D in [_som_duas, _som_chama, _som_dorme]:
		if s != null and s.playing:
			var tw := create_tween()
			tw.tween_property(s, "volume_db", -60.0, 0.6)
			tw.tween_callback(s.stop)


## Ela dorme no pedestal: a canção é dela agora.
func _adormeceu() -> void:
	_corda = 0.0
	main.marcar("bailarina_dorme")
	main.ganhar("melodia", true)
	main.hud.toast("A CANÇÃO")
	var tw := create_tween()
	tw.tween_property(_som_dorme, "pitch_scale", 0.55, 0.05 if main.pressa else 5.0)
	tw.parallel().tween_property(_som_dorme, "volume_db", -40.0, 0.05 if main.pressa else 5.5)
	tw.tween_callback(_som_dorme.stop)
	_estado()
	_objetivo()
	main.falas([["Dorme.", 2.0], ["Boa noite, moça. Ninguém vai te dar corda.", 3.2], ["A mão esquerda era do hotel. A direita, da minha mãe. Era uma música só.", 3.8]])
	main.anotar("melodia", "Caixa de música: a canção rápida chama a Bailarina, a lenta faz ela dormir. É a mesma que a minha mãe canta. As duas mãos juntas.")
	create_tween().tween_method(func(v: float) -> void:
		_dia = v
		_aplicar_dia(), 0.0, 1.0, 0.05 if main.pressa else 14.0)


# ================================================================= k9: portão do pátio
func _portao_do_patio() -> void:
	# mesmas paredes, mesmo rodapé e mesma borracha do pátio do começo
	var mp := pbr("plastered_wall_04", 3.4, Color("efe6cc"))
	var ver := liso(Color("587d52"), 0.55)
	var o := {"rodape": ver, "alt_rodape": 0.3}
	piso(-7, -75, 7, -66.0, 0.03, pbr("running_track", 1.6, Color("c8b8a8")), 0.05)
	parede(Vector3(-7, 0, -75), Vector3(-7, 0, -66.2), 5.0, 0.3, mp, [], o)
	parede(Vector3(7, 0, -66.2), Vector3(7, 0, -75), 5.0, 0.3, mp, [], o)
	parede(Vector3(-7, 0, -74.8), Vector3(7, 0, -74.8), 5.0, 0.3, mp, [{"em": 7.0, "larg": 3.0, "alt": 3.4}], o)
	var fer := liso(Color("2c3a34"), 0.45, 0.5)
	for s: float in [-1.0, 1.0]:
		_k9_folhas.append(_folha_ferro(Vector3(1.28 * s, 0, -66), 1.25, 2.9, s, fer))
	_k9_col = bloqueio(Vector3(2.7, 3.2, 0.16), Vector3(0, 1.6, -66), Vector3.ZERO, true)
	modelo("large_iron_gate", Vector3(0, 0, -74.75), 0.0, {"alt": 3.3})
	var q := QuadMesh.new()                        # atrás do portão, o pátio do começo (foto do próprio jogo)
	q.size = Vector2(4.4, 3.4)
	var mq := (imagem("res://assets/fita02/ui/jar_patio.jpg") as StandardMaterial3D).duplicate() as StandardMaterial3D
	mq.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	malha(q, Transform3D(Basis.IDENTITY, Vector3(0, 1.7, -74.97)), mq).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	luz(Vector3(0, 3.0, -73.4), Color("e0f0ff"), 1.4, 7.0)
	modelo("football", Vector3(3.6, 0.03, -72.6), 0.4, {"colide": ""})
	modelo("WetFloorSign_01", Vector3(-3.9, 0.03, -71.0), 0.7, {"alt": 0.62, "colide": ""})
	for k in 3:
		cilindro(0.028, 0.08, Vector3(-6.78, 1.05, -72.6 + k * 0.9), ver, false, Vector3(0, 0, PI * 0.5))
	flores("margarida", no_ret(-6.6, -74.2, -2.2, -66.6, 1.6, 0.03) + no_ret(2.2, -74.2, 6.6, -66.6, 1.6, 0.03), [Color("f6f2e4"), Color("fffaf0"), Color("f4c8d8")])
	hera(Vector3(-6.82, 0, -70.6), PI * 0.5, Vector2(7.6, 4.8), {"cor": Color("2f5220"), "cor2": Color("7fa648"), "flor": Color("f0a8c8"), "flores": 0.16, "dens": 15.0, "de_cima": true})
	hera(Vector3(6.82, 0, -70.6), -PI * 0.5, Vector2(7.6, 4.8), {"cor": Color("2f5220"), "cor2": Color("7fa648"), "flor": Color("f0a8c8"), "flores": 0.16, "dens": 15.0, "de_cima": true})
	_areas["portao_patio"] = interagir(Vector3(0, 1.5, -74.3), Vector3(3.0, 2.8, 0.9), "PORTÃO — EMPURRAR", func() -> void: main.descer_para("a", "portao", 1.0, 1.8, "Andar 11"))


func _arvores() -> void:
	var casca := pbr("bark_brown_02", 0.8, Color("8a745c"), {"uv": true, "so_relevo": true, "rug": 0.95})
	var cereja := pbr("bark_brown_02", 0.6, Color("8f6e64"), {"uv": true, "so_relevo": true, "rug": 0.85})
	for q: Array in [[-34.5, -31.5, 8.6], [-31.0, 34.5, 9.2], [33.0, 35.8, 8.8], [35.5, -31.0, 9.4], [24.0, -41.5, 8.4], [40.0, -20.5, 8.0], [-44.0, -16.0, 9.0], [-52.0, -24.0, 8.6], [-46.0, 20.5, 8.4], [-55.5, 30.0, 9.0], [52.0, -20.0, 8.8], [58.5, 40.0, 9.0], [26.0, 48.0, 8.6], [44.0, -44.0, 9.2], [22.0, -58.0, 8.6]]:
		arvore(Vector3(q[0], 0, q[1]), q[2], {"cor": Color("2f5a24"), "cor2": Color("7aa044"), "folhas": 1100, "tam": 0.70, "vento": 0.06, "tronco": casca})
	for q: Array in [[-59.4, 47.6, 7.6], [-20.4, 75.0, 7.2], [-59.0, 75.2, 7.8]]:            # salgueiros na beira do lago
		arvore(Vector3(q[0], 0, q[1]), q[2], {"cor": Color("5a7a30"), "cor2": Color("a8bc60"), "tronco": casca, "folhas": 2000, "tam": 0.46, "cai": 0.9, "copa": 3.4, "vento": 0.12})
	for s: float in [-1.0, 1.0]:                        # alameda de cerejeiras
		for i in 4:
			var z := -21.4 - i * 5.0
			arvore(Vector3(s * (3.3 + i * 0.75), 0, z), 5.4, {"cor": Color("f0b0c8"), "cor2": Color("fbe0ea"), "flor": Color("ffffff"), "flores": 0.12, "tronco": cereja, "folhas": 1250, "tam": 0.42, "copa": 2.3, "vento": 0.07, "luz_atravessa": 0.7})
	particulas("poeira", Vector3(0, 3, -30), Vector3(16, 6, 24), 90)


# ================================================================= Bailarina
class Bailarina extends Fita02Ameaca:
	var j: Fita02Andar
	var estado := "ronda"
	var t := 0.0
	var corda := 44.0
	var folego := true          # ainda não correu com esta corda
	var cel := Vector2i(2, 8)
	var ant := Vector2i(-1, -1)
	var alvo := Vector3.ZERO
	var visto := Vector3.ZERO
	var _avisou := false

	func mudar(e: String, tempo := 0.0) -> void:
		estado = e
		t = tempo

	## Recomeça a ronda. A casa dela fica a onze metros da saída da barraca: quem acordava ali era pega de novo na
	## primeira curva. Perto demais de quem chega, ela recomeça do outro lado do jardim.
	func recomecar() -> void:
		cel = Vector2i(2, 8)
		if (j._centro(cel.x, cel.y) as Vector3).distance_to(main.player.global_position) < 40.0:
			cel = Vector2i(2, 2)
		ant = Vector2i(-1, -1)
		casa = j._centro(cel.x, cel.y) + Vector3(0, 0.03, 0)
		voltar_para_casa()
		corda = 44.0
		folego = true
		mudar("gira", 2.0)

	func proxima() -> void:
		var v: Array[Vector2i] = j._ligadas(cel)
		var n := v.filter(func(c: Vector2i) -> bool: return c != ant) as Array[Vector2i]
		if n.is_empty():
			n = v
		ant = cel
		cel = n[randi() % n.size()]
		alvo = j._centro(cel.x, cel.y)
		mudar("ronda")

	func chamar(p: Vector3, tempo: float) -> void:
		if estado in ["palco", "ninada", "dorme"]:
			return
		alvo = p
		corda = maxf(corda, tempo + 6.0)
		mudar("chamada", tempo + 3.0)

	## A música grande chama de qualquer lugar: ela entra pelo portão de pinos.
	func chamar_palco() -> void:
		if estado == "dorme":
			return
		if global_position.z > -40.0 or absf(global_position.x) > 12.0:
			global_position = Vector3(0, 0.05, -40.4)
			_rota = PackedVector3Array()
		flutua = false
		mudar("palco", 99.0)

	func ninar() -> void:
		if estado == "palco" or estado == "ninada":
			mudar("ninada", 99.0)

	func no_palco() -> bool:
		return global_position.z < -43.0 and absf(global_position.x) < 12.0 and global_position.z > -66.0

	func _achou() -> void:
		visto = main.player.global_position
		if folego:                                    # a primeira corrida de cada corda dura pelo menos oito segundos. Garantir isso em
			folego = false                              # todas deixava a corda sem fim para quem fugia e voltava
			corda = maxf(corda, 20.0)
		falar("bailarina_gira", -2.0, 1.25)
		mudar("persegue", 4.0)

	func agir(delta: float) -> void:
		t -= delta
		var conhece: bool = main.marcado("viu_bailarina")      # antes de ser vista ela não caça: ninguém é pego por regra que não viu
		match estado:
			"dorme":
				animar("dormir", 0.7)
				return
			"danca":                                    # a primeira vez é para olhar
				parar(delta)
				animar("girar", 0.8)
				if t <= 0.0:
					falar("bailarina_gira", -8.0)
					mudar("gira", 2.8)
				return
			"sem_corda":                                # parou: é a hora de passar
				parar(delta)
				animar("dormir", 0.35)
				if t <= 0.0:
					corda = randf_range(34.0, 56.0)
					folego = true
					falar("rolo_gira", -4.0)
					mudar("gira", 2.8)
				return
			"gira":
				parar(delta)
				animar("girar", 1.0)
				if t < 1.8 and conhece and ve_jogador(15.0, 180.0) and _no_jardim():
					_achou()
				elif t <= 0.0:
					proxima()
			"ronda":
				animar("andar", 0.85)
				corda -= delta
				if conhece and ve_jogador(12.0, 40.0) and _no_jardim():
					_achou()
				elif ir_ate(alvo, 1.15, delta, 0.6):
					if corda <= 0.0:
						falar("bailarina_gira", -10.0, 0.6)
						mudar("sem_corda", 7.0)
					else:
						falar("bailarina_gira", -8.0)
						mudar("gira", 2.6)
			"persegue":
				main.caca()
				if (ve_jogador(26.0, 130.0) or distancia() < 2.6) and _no_jardim():
					visto = main.player.global_position
					t = 3.4
				if ir_ate(visto, 3.15, delta, 0.5):
					animar("girar", 0.7)                 # chegou aonde a viu por último: procura, em vez de marchar no lugar
				else:
					animar("andar", 1.8)
				corda -= delta * 2.4                     # correr gasta a corda: no máximo 23 s de corrida, e ela para onde estiver
				if corda <= 0.0 or t <= 0.0 or not _no_jardim():
					cel = _celula_perto()
					ant = Vector2i(-1, -1)
					if corda <= 0.0:
						falar("bailarina_gira", -5.0, 0.6)
						mudar("sem_corda", 7.0)
					else:
						mudar("gira", 3.0)
			"chamada":
				if ir_ate(alvo, 2.5, delta, 1.2):
					animar("girar", 1.0)
				else:
					animar("andar", 1.4)
				if t <= 0.0:
					cel = _celula_perto()
					ant = Vector2i(-1, -1)
					mudar("gira", 2.4)
			"palco":                                    # atraída: vai para quem deu corda
				animar("andar", 1.25)
				ir_ate(main.player.global_position, 1.95, delta, 0.4)
			"ninada":
				if not no_palco():
					parar(delta)
					animar("girar", 0.35)
				elif ir_ate(j.PALCO + Vector3(0, 0, 3.4), 0.85, delta, 0.7):
					animar("girar", 0.45)
				else:
					animar("andar", 0.6)
		# O giro começa de olhos fechados. Na sebe só dá para passar a 1,13 m dela, dentro do alcance: quem passava com ela parada,
		# como a dica manda, era pego no mesmo quadro em que ela acordava. Agora tem 1 s, com som, para sair de perto.
		if not conhece or (estado == "gira" and t >= 1.8):
			if distancia() < 9.0:
				main.ameaca(1.0 - distancia() / 9.0)
		elif estado in ["ronda", "gira", "persegue", "chamada", "palco"]:
			pegar_se_perto(9.0)
		if not _avisou and distancia() < 20.0 and sendo_vista(20.0):
			_avisou = true
			if not main.marcado("viu_bailarina"):
				main.marcar("viu_bailarina")
				main.falas([["Tem uma moça dançando na sebe.", 2.4], ["Com uma chave nas costas. De dar corda.", 2.6]])
				main.dica(["ELA GIRA", "olha em volta: esconder", "CORDA ACABA", "ela para: passar"], 9.0)
				if estado in ["ronda", "gira"]:
					mudar("danca", 6.0)

	func _no_jardim() -> bool:
		return main.sala in ["k2", "k4", "k7"]

	func _celula_perto() -> Vector2i:
		var m := Vector2i.ZERO
		var d := INF
		for a in 5:
			for s in j.SET:
				var q: float = j._centro(a, s).distance_to(global_position)
				if q < d:
					d = q
					m = Vector2i(a, s)
		return m


# ================================================================= estado
func _estado() -> void:
	for i in 4:
		var ok: bool = main.marcado("plantou_%d" % i)
		if ok:
			_florada(i)
		prompt(_areas["desenho_%d" % i], "", not ok)
	if main.feito("jardim") and main.trocando:
		_abrir_alameda()
	(_areas["fichas_no"] as Node3D).visible = not main.feito("fichas")
	prompt(_areas["fichas"], "FICHAS — LER DE NOVO" if main.feito("fichas") else "FICHAS — JUNTAR", true)
	(_areas["cabo_no"] as Node3D).visible = not main.feito("enxada")
	prompt(_areas["toco"], "", not main.feito("enxada"))
	prompt(_areas["horta"], "", not main.marcado("horta"))
	var rel: bool = main.feito("relevo")
	(_areas["pag_lisa"] as Node3D).visible = not rel
	(_areas["pag_riscada"] as Node3D).visible = rel
	prompt(_areas["livro"], "LIVRO — LER DE NOVO" if rel else "LIVRO — PASSAR O DEDO", true)
	var k7: bool = main.marcado("portao_k7")
	if k7:
		_pinos = PINOS_CERTOS.duplicate(true)
	_k7_col.set_deferred("disabled", k7)
	for i in 2:
		_gira_folha(_folhas_k7[i], (1.0 if i == 0 else -1.0) * (1.75 if k7 else 0.0))
	_mostra_pinos()
	prompt(_areas["alavanca_k7"], "", not k7)
	var fim: bool = main.feito("melodia")
	_k9_col.set_deferred("disabled", fim)
	for i in 2:
		_gira_folha(_k9_folhas[i], (1.0 if i == 0 else -1.0) * (1.75 if fim else 0.0))
	prompt(_areas["alavanca"], "", not fim)
	if fim:
		_bail.mudar("dorme")
		_bail.flutua = true
		_bail.global_position = PEDESTAL
		_bail.rotation.y = 0.0
		_bail.collision_layer = 0
		_bail.animar("dormir", 0.7)
	_foco_palco.visible = fim


func _gira_folha(n: Node3D, ang: float) -> void:
	if main.trocando or main.robo:
		n.rotation.y = ang
	elif not is_equal_approx(n.rotation.y, ang):
		create_tween().tween_property(n, "rotation:y", ang, 1.6).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	_t += delta
	if main == null or main.andar != self or main.player == null or main.trocando:
		return
	for d in _caixinhas:
		if d["t"] > 0.0:
			d["t"] -= delta
			if d["t"] <= 0.0:
				var s: AudioStreamPlayer3D = d["som"]
				var tw := create_tween()
				tw.tween_property(s, "volume_db", -50.0, 0.8)
				tw.tween_callback(s.stop)
				tw.tween_callback(s.set_volume_db.bind(-5.0))
	(_areas["alavanca_no"] as Node3D).rotation.x = lerp_angle((_areas["alavanca_no"] as Node3D).rotation.x, float([0.0, 0.42, -0.42][_posicao + 1]), minf(1.0, delta * 8.0))
	_pino_rolo.position.x = lerpf(_pino_rolo.position.x, float([0.025, 0.0, 0.05][_posicao + 1]), minf(1.0, delta * 6.0))
	if _corda > 0.0 and main.livre():
		_corda -= delta
		_pino_rolo.rotate_x(-delta * (0.24 if _posicao == 1 else 0.34))
		_manivela.rotation.x += delta * (1.7 if _posicao == 1 else 2.4)
		_foco_palco.visible = true
		if main.sem_ameacas:                             # robô: a criatura não anda sozinha
			_bail.global_position = Vector3(0, 0.05, -54.0)
		if _posicao == 1 and (main.sem_ameacas or (_bail.no_palco() and _bail.global_position.distance_to(PALCO + Vector3(0, 0, 3.4)) < 1.2)):
			_sono += delta
			if _sono > (0.4 if main.sem_ameacas else 3.2):
				_adormeceu()
		elif _corda <= 0.0:
			_parar_musica()
			_foco_palco.visible = false
			_bail.cel = Vector2i(0, 0)
			_bail.ant = Vector2i(-1, -1)
			_bail.mudar("gira", 2.5)
			main.legenda("Acabou a corda. Ela acordou." if _posicao == 1 else "Acabou a corda.", 2.4)
	_ver_salas()


func _ver_salas() -> void:
	var s: String = main.sala
	if s == "k1" and not main.marcado("viu_k1"):
		main.marcar("viu_k1")
		main.diario("510")
		main.falas([["FLOR. TEM FLOR.", 1.8], ["É de verdade. Eu cheirei. Eu mordi uma. É DE VERDADE.", 3.0], ["Não tem pedra em lugar nenhum. Amém, Agaleon.", 2.8]])
	elif s == "k2" and not main.marcado("viu_k2"):
		main.marcar("viu_k2")
		main.falas([["Grama. Grama mesmo, com barulhinho.", 2.4], ["A flor da sebe muda de cor. Branca aqui fora.", 2.8]])
	elif s == "k5" and not main.marcado("viu_k5"):
		main.marcar("viu_k5")
		pontos["barraca"] = [Vector3(-49.7, 0.05, -3.6), PI * 0.5]
		main.falas([["Acampamentinho. Este lugar deixa. Este lugar é bom.", 2.8], ["Dez molduras, dez fotos. Contei as poses: sobra uma.", 3.0], ["Uma só. Vou guardar.", 2.2]])
		main.anotar("pose_extra", "O álbum do Carlito fechou com dez fotos. Na câmera sobra uma pose. Uma só. Vou guardar.")
	elif s == "k4" and not main.marcado("viu_desenhos"):
		main.marcar("viu_desenhos")
		main.falas([["Desenho no chão. Flor vista de cima. Quatro.", 2.8], ["E eu com quatro mudas na mochila. Coincidência nada.", 2.8]])
		_objetivo()
	elif s == "k7" and not main.marcado("viu_k7"):
		main.marcar("viu_k7")
		main.falas([["É a caixinha. Do tamanho de um palco.", 2.6], ["Falta a bailarina.", 2.2], ["Ah, não.", 1.6]])
		main.dica(["MANIVELA", "dá corda", "ALAVANCA", "troca a canção", "OUVIDO", "uma chama, a outra nina"], 9.0)
	elif s == "k9" and not main.marcado("viu_k9"):
		main.marcar("viu_k9")
		main.pista("h15", "k9")
		main.falas([["Chão de borracha. Rodapé verde. Bola murcha.", 2.8], ["Eu conheço esse portão. Eu já empurrei ele do outro lado.", 3.0]])


# ================================================================= teste e revisão
func _rota_cel(a: Vector2i, b: Vector2i) -> Array:
	var de := {a: a}
	var fila: Array[Vector2i] = [a]
	while not fila.is_empty():
		var x: Vector2i = fila.pop_front()
		if x == b:
			break
		for v in _ligadas(x):
			if not de.has(v):
				de[v] = x
				fila.append(v)
	var r := [b]
	while r[0] != a:
		r.push_front(de[r[0]])
	return r.map(func(c: Vector2i) -> Vector3: return _centro(c.x, c.y) + Vector3(0, 0.05, 0))


func roteiro() -> Array:
	var fr := Vector3(-0.874, 0, -0.486)
	return [
		["conferir", "chegou à estufa", func() -> bool: return main.andar == self],
		["ir", Vector3(1.6, 0.05, 45.2)],
		["usar", "TELEFONE ENTERRADO"],
		["ir", Vector3(-17.4, 0.05, 52.0)],
		["ir", Vector3(-30.0, 0.05, 48.2)],
		["reto", [Vector3(-30.0, 0.05, 48.2), Vector3(-30.0, 0.05, 57.2)], 0.5],
		["usar", "ÁGUA — OLHAR"],
		["reto", [Vector3(-30.0, 0.05, 48.2)], 0.5],
		["ir", Vector3(0, 0.05, 38.0)],
		["conferir", "todo canteiro tem saída", func() -> bool:
			for a in 5:
				for s in SET:
					if _ligadas(Vector2i(a, s)).size() < 2 or _rota_cel(Vector2i(4, 5), Vector2i(a, s)).is_empty():
						return false
			return true],
		["ir", Vector3(-43.0, 0.05, 0.0)],
		["conferir", "achou o acampamentinho", func() -> bool: return main.sala == "k5" or main.marcado("viu_k5")],
		["ir", Vector3(-46.4, 0.05, -4.2)],
		["usar", "TOCO"],
		["item", "enxada"],
		["ir", Vector3(-47.7, 0.05, 2.4)],
		["usar", "HORTA"],
		["usar", "BARRACA — DESCANSAR"],
		["esperar", func() -> bool: return main.livre(), 6.0, "descansou"],
		["ir", Vector3(0.0, 0.05, 10.6)],
		["ir", Vector3(-10.9, 0.05, -0.6)],
		["usar", "1º DESENHO"],
		["conferir", "sem as fichas não planta", func() -> bool: return not main.marcado("plantou_0")],
		["ir", Vector3(42.6, 0.05, 0.0)],
		["ir", Vector3(53.0, 0.05, 1.4)],
		["usar", "FICHAS"],
		["item", "fichas"],
		["ir", CORETO + fr * 7.6],
		["reto", [CORETO + fr * 7.6, CORETO + fr * 4.4 + Vector3(0, 0.8, 0), CORETO + fr * 1.3 + Vector3(0, 0.8, 0)], 0.5],
		["usar", "PARTITURA"],
		["reto", [CORETO + Vector3(-1.0, 0.8, 0.8), CORETO - fr * 2.0 + Vector3(0, 0.8, 0)], 0.6],
		["usar", "BANCO SEM NOME"],
		["conferir", "leu a ficha do uniforme", func() -> bool: return main.marcado("uniforme")],
		["reto", [CORETO + Vector3(1.0, 0.8, -0.8), CORETO + fr * 4.2 + Vector3(0, 0.8, 0), CORETO + fr * 7.8], 0.6],
		["ir", Vector3(-10.9, 0.05, -0.6)],
		["responder", "da minha mãe"],
		["usar", "1º DESENHO"],
		["conferir", "muda errada não pega", func() -> bool: return not main.marcado("plantou_0") and main.tem("muda_4")],
		["responder", "se olha"],
		["usar", "1º DESENHO"],
		["ir", Vector3(-3.6, 0.05, -0.6)],
		["responder", "abre com luz"],
		["usar", "2º DESENHO"],
		["ir", Vector3(3.6, 0.05, -0.6)],
		["responder", "se pendura"],
		["usar", "3º DESENHO"],
		["ir", Vector3(10.9, 0.05, -0.6)],
		["responder", "da minha mãe"],
		["usar", "4º DESENHO"],
		["esperar", func() -> bool: return main.feito("jardim") and _porteira[0].visible == false, 8.0, "a sebe do norte abriu"],
		["ir", Vector3(0.0, 0.05, -12.0)],
		["reto", [Vector3(0, 0.05, -12.0), Vector3(0, 0.05, -40.2), Vector3(-22.0, 0.05, -40.2), Vector3(-22.0, 0.05, -48.8)], 0.5],
		["usar", "LIVRO"],
		["item", "relevo"],
		["reto", [Vector3(-22.0, 0.05, -40.2), Vector3(2.05, 0.05, -40.2), Vector3(2.05, 0.05, -40.5)], 0.25],
		["usar", "PINO DE CIMA, ESQUERDA", Vector3(2.05, 1.6, -41.0)],
		["usar", "PINO DO MEIO, ESQUERDA"],
		["usar", "PINO DE BAIXO, ESQUERDA"],
		["usar", "PINO DE BAIXO, DIREITA"],
		["usar", "ALAVANCA DO PORTÃO"],
		["conferir", "o sinal pelo avesso não abre", func() -> bool: return not main.marcado("portao_k7")],
		["usar", "PINO DE CIMA, ESQUERDA", Vector3(2.05, 1.6, -41.0)],
		["usar", "PINO DO MEIO, ESQUERDA"],
		["usar", "PINO DE CIMA, DIREITA"],
		["usar", "PINO DO MEIO, DIREITA"],
		["usar", "ALAVANCA DO PORTÃO"],
		["conferir", "portão de pinos aberto", func() -> bool: return main.marcado("portao_k7")],
		["reto", [Vector3(0.0, 0.05, -40.2), Vector3(0.0, 0.05, -45.0), Vector3(1.4, 0.05, -50.6), Vector3(4.6, 0.05, -53.4), Vector3(4.4, 0.05, -57.0)], 0.5],
		["usar", "MANIVELA"],
		["conferir", "as duas canções juntas", func() -> bool: return _corda > 0.0 and _posicao == -1 and "512" in main.save.d["diario"]],
		["usar", "ALAVANCA DO ROLO"],
		["conferir", "a que chama está tocando", func() -> bool: return _corda > 0.0 and _posicao == 0],
		["esperar", func() -> bool: return main.sem_ameacas or _bail.global_position.z < -47.0, 24.0, "a Bailarina subiu no palco"],
		["usar", "ALAVANCA DO ROLO"],
		["esperar", func() -> bool: return main.tem("melodia"), 24.0, "a Bailarina dormiu"],
		["recarregar"],
	]


## Depois de recarregar o andar, os passos que faltam são do andar novo.
func roteiro_saida() -> Array:
	return [
		["conferir", "depois de recarregar, ela dorme no pedestal", func() -> bool: return _bail.global_position.distance_to(PEDESTAL) < 0.2],
		["conferir", "os quatro desenhos continuam floridos", func() -> bool: return _floradas.size() == 4],
		["ir", Vector3(0.0, 0.05, -45.4)],
		["reto", [Vector3(1.4, 0.05, -50.6), Vector3(4.6, 0.05, -53.4), Vector3(4.6, 0.05, -61.5), Vector3(0.0, 0.05, -63.6), Vector3(0.0, 0.05, -72.6)], 0.5],
		["conferir", "reconheceu o portão", func() -> bool: return main.marcado("viu_k9") or main.sala == "k9"],
		["portao", "PORTÃO — EMPURRAR", "a"],
	]


func vistas() -> Array:
	return [
		["k1_estufa", Vector3(0, 0.05, 59.6), 0.0, 6.0],
		["k1_racha", Vector3(-3.2, 0.05, 56.6), 146.0, 8.0],
		["k1_telefone", Vector3(1.6, 0.05, 46.4), -58.0, -18.0],
		["k2_entrada", Vector3(0, 0.05, 41.6), 0.0, 4.0],
		["k2_corredor", _centro(4, 5), 86.0, 0.0],
		["k2_caixinha", _pol(RAIOS[4] + 1.0, 214.6), -217.0, -10.0],
		["k2_bailarina", _centro(2, 8) + Vector3(0, 0.05, 3.0), 0.0, 2.0, func() -> void:
			_bail.global_position = _centro(2, 8) + Vector3(0, 0.03, 0)
			_bail.rotation.y = 0.5
			_bail.animar("girar")],
		["k4_praca", Vector3(0, 0.05, 13.6), 0.0, -6.0],
		["k4_desenho", Vector3(-10.9, 0.05, 3.4), 0.0, -26.0],
		["k4_florada", Vector3(0, 0.05, 11.6), 0.0, -8.0, func() -> void:
			for i in 4:
				main.marcar("plantou_%d" % i)
			main.marcar("jardim")
			_estado()
			_abrir_alameda()],
		["k4_flor_perto", Vector3(10.9, 0.05, 0.6), 0.0, -14.0],
		["k4_alameda", Vector3(0, 0.05, -17.0), 0.0, 3.0],
		["k5_camp", Vector3(-42.0, 0.05, 2.2), 84.0, 0.0],
		["k5_horta", Vector3(-46.0, 0.05, 1.4), 158.0, -16.0],
		["k5_tronco", Vector3(-53.4, 0.05, 2.2), 112.0, 4.0],
		["k3_fora", _pol(33.4, 90.0) + Vector3(0.6, 0.05, 0), -90.0, 6.0],
		["k3_dentro", Vector3(43.0, 0.05, 2.6), -72.0, -4.0],
		["k3_fichas", Vector3(53.0, 0.05, 1.5), 0.0, -32.0],
		["k8_coreto", CORETO + Vector3(-0.874, 0, -0.486) * 9.8, 240.9 - 180.0 + 180.0, 6.0],
		["k8_bancos", CORETO + Vector3(-2.6, 0.80, -1.4), 240.9, -8.0],
		["k10_lago", Vector3(-30, 0.05, 46.6), 180.0, -4.0],
		["k10_reflexo", Vector3(-30, 0.10, 57.4), 180.0, -14.0],
		["k6_livro", Vector3(-22, 0.05, -43.2), 0.0, 0.0],
		["k6_pagina", Vector3(-22, 0.05, -49.2), 0.0, -30.0],
		["k7_portao", Vector3(0.4, 0.05, -38.6), -6.0, 2.0],
		["k7_pinos", Vector3(2.05, 0.05, -40.5), 0.0, -9.0],
		["k7_palco", Vector3(0.6, 0.05, -45.4), 2.0, 3.0, func() -> void:
			main.marcar("portao_k7")
			_estado()],
		["k7_rolo", Vector3(4.4, 0.05, -54.6), 40.0, -4.0],
		["k7_dorme", Vector3(1.8, 0.05, -51.6), 20.0, 4.0, func() -> void:
			main.ganhar("melodia", true)
			_estado()
			_dia = 1.0
			_aplicar_dia()],
		["k9_portao", Vector3(0, 0.05, -66.8), 0.0, 2.0],
		["k9_de_fora", Vector3(0, 0.05, -73.2), 180.0, 1.0],
	]
