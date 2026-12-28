extends Fita02Andar
## ANDAR 11 — Pátio coberto da creche (tutorial) e, depois do Jardim, a subida da torre até o
## alçapão no céu pintado. Salas: a1 sonecas, a2 cabides, a3 pátio, a4 depósito, a5 telefone,
## a6 barraca, a7 túneis do brinquedão, a8 embaixo do escorregador, a9 torre, a10 mural das mãos.
## Manual do kit: docs/fita02/KIT.md

const X0 := -30.0
const X1 := 30.0
const Z0 := -25.0
const Z1 := 25.0
const H := 16.0
const UI := "res://assets/fita02/ui/"
const CORES: Array[Color] = [Color("d8543e"), Color("e8b62e"), Color("3f7fb8"), Color("5a9a5c"), Color("f2ede0")]

var _luz_sol: Array[Light3D] = []
var _luz_emerg: Array[Light3D] = []
var _luz_sala: Array = []                          # [luz, energia com a força ligada]
var _luz_cam: OmniLight3D
var _mobile: Node3D
var _estrelas: Node3D                              # abajur que projeta estrelas no teto da soneca
var _cadeira: Node3D                               # a de balanço, que embala ninguém
var _assentos: Array[Node3D] = []
var _vai := 0.0
var _isopor: Array[StandardMaterial3D] = []
var _pinturas: Array = []                          # [ShaderMaterial, brilho quando o pátio acende]
var _sol: DirectionalLight3D
var _sol_cara: StandardMaterial3D
var _faixa: StandardMaterial3D
var _flick: OmniLight3D
var _tel_som: AudioStreamPlayer3D
var _tel_area: Area3D
var _atendendo := false
var _e1: Area3D
var _alcapao: Area3D
var _frames: Node3D
var _magrelo: Fita02Ameaca
var _t := 0.0
var _crawlando := false
var _sala_atual := ""
var _tampa_pronta := false
var _abrindo := false
var _tampa: Node3D
var _quantos := 0
var _molduras: Array[StandardMaterial3D] = []      # as dez fotos em volta do alçapão


# ================================================================= utilidades
## Quatro paredes + piso + teto. pular = paredes já feitas pelo vizinho ("n","e","s","w").
func _quarto(x0: float, z0: float, x1: float, z1: float, h: float, m: Material, o := {}, vaos := {}, pular := "") -> void:
	_quantos += 1                                         # nos vãos de porta os pisos de duas salas se cruzam: meio milímetro separa um do outro
	piso(x0 - 0.14, z0 - 0.14, x1 + 0.14, z1 + 0.14, -0.0005 * (_quantos % 4), o.get("piso", m), 0.4)
	teto(x0 - 0.14, z0 - 0.14, x1 + 0.14, z1 + 0.14, h, o.get("teto", m), 0.3)
	if not "n" in pular:
		parede(Vector3(x0, 0, z0), Vector3(x1, 0, z0), h, 0.3, m, vaos.get("n", []), o)
	if not "e" in pular:
		parede(Vector3(x1, 0, z0), Vector3(x1, 0, z1), h, 0.3, m, vaos.get("e", []), o)
	if not "s" in pular:
		parede(Vector3(x1, 0, z1), Vector3(x0, 0, z1), h, 0.3, m, vaos.get("s", []), o)
	if not "w" in pular:
		parede(Vector3(x0, 0, z1), Vector3(x0, 0, z0), h, 0.3, m, vaos.get("w", []), o)


## Porta de dobradiça centrada em c. eixo "x" = na parede que corre em X (z constante).
func _porta(c: Vector3, eixo: String, larg: float, o := {}) -> Fita02Porta:
	var oo: Dictionary = o.duplicate()
	oo["larg"] = larg
	if not oo.has("mat"):
		oo["mat"] = pbr("plywood", 1.2, Color("5f9088"), {"so_relevo": true})
	caixa(Vector3(larg, 0.014, 0.32) if eixo == "x" else Vector3(0.32, 0.014, larg), c + Vector3(0, 0.006, 0), pbr("wood_floor", 0.8, Color("8a6a4a")), false)       # soleira
	if eixo == "x":
		return porta(c, 0.0, oo)
	return porta(c, -PI * 0.5, oo)


## Retângulos de uma parede a→b (mesma ordem e mesmos vãos de parede()), com UV. y em metros.
static func _recortes(comp: float, y0: float, y1: float, vaos: Array, larg_uv: float, alt_uv: float, u0 := 0.0, folga := 0.0) -> Array:
	var out := []
	var junta := func(xa: float, xb: float, ya: float, yb: float) -> void:
		if xb - xa > 0.01 and yb - ya > 0.01:
			out.append([xa, xb, ya, yb, u0 + xa / larg_uv, u0 + xb / larg_uv, 1.0 - (ya - y0) / alt_uv, 1.0 - (yb - y0) / alt_uv])
	var x := 0.0
	for v: Dictionary in vaos:
		var i := float(v["em"]) - float(v["larg"]) * 0.5 - folga
		var f := float(v["em"]) + float(v["larg"]) * 0.5 + folga
		junta.call(x, i, y0, y1)
		junta.call(i, f, maxf(y0, float(v["alt"]) + folga), y1)
		x = f
	junta.call(x, comp, y0, y1)
	return out


## Folha pintada por dentro da parede a→b. rs = saída de _recortes().
func _painel(a: Vector3, b: Vector3, rs: Array, m: Material, fora := 0.158) -> MeshInstance3D:
	var d := (b - a).normalized()
	var n := Vector3(-d.z, 0, d.x)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q: Array in rs:
		for k: Vector2i in [Vector2i(0, 2), Vector2i(0, 3), Vector2i(1, 3), Vector2i(0, 2), Vector2i(1, 3), Vector2i(1, 2)]:
			st.set_normal(n)
			st.set_uv(Vector2(q[4 + k.x], q[4 + k.y]))
			st.add_vertex(a + d * float(q[k.x]) + Vector3(0, q[k.y], 0) + n * fora)
	st.generate_tangents()
	var mi := malha(st.commit(), Transform3D.IDENTITY, m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Tinta em cima de reboco (ou compensado) de verdade. acende = luz própria quando o quadro é ligado.
func _pintura(tex: String, massa: String, metros: float, acende := 0.0, grao := 0.75) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/pintura.gdshader")
	m.set_shader_parameter("pintura", load("res://assets/fita02/tex/%s.jpg" % tex))
	m.set_shader_parameter("massa", load(TEX + massa + "_diff.jpg"))
	m.set_shader_parameter("relevo", load(TEX + massa + "_nor.jpg"))
	m.set_shader_parameter("metros", metros)
	m.set_shader_parameter("grao", grao)
	if acende > 0.0:
		_pinturas.append([m, acende])
	return m


## Barrado de tinta lavável e a faixa de bichinhos, nas quatro paredes. vaos com as mesmas letras de _quarto().
func _barrado(x0: float, z0: float, x1: float, z1: float, alt: float, m: Material, vaos := {}) -> void:
	if _faixa == null:
		_faixa = imagem("res://assets/fita02/tex/pat_faixa.jpg")
	for q: Array in [["n", Vector3(x0, 0, z0), Vector3(x1, 0, z0)], ["e", Vector3(x1, 0, z0), Vector3(x1, 0, z1)], ["s", Vector3(x1, 0, z1), Vector3(x0, 0, z1)], ["w", Vector3(x0, 0, z1), Vector3(x0, 0, z0)]]:
		var c := (q[1] as Vector3).distance_to(q[2])
		var v: Array = vaos.get(q[0], [])
		_painel(q[1], q[2], _recortes(c, 0.0, alt, v, 1.0, 1.0, 0.0, 0.05), m, 0.156)
		_painel(q[1], q[2], _recortes(c, alt, alt + 0.30, v, 3.75, 0.30, 0.0, 0.05), _faixa, 0.159)


func _desenho(n: int, em: Vector3, yaw: float, torto := 0.0) -> void:
	cartaz(UI + "pat_desenho_%d.jpg" % n, em, yaw, 0.34, torto)
	for k: float in [-1.0, 1.0]:                     # fita crepe
		caixa(Vector3(0.07, 0.022, 0.002), em + Basis(Vector3.UP, yaw) * Vector3(k * 0.21, 0.165, 0.003), liso(Color("e8dcb0"), 0.8), false, Vector3(0, yaw, k * 0.7 + torto))


## Giz de cera e folha em cima de uma mesinha.
func _papelada(em: Vector3, yaw: float, n: int) -> void:
	var b := Basis(Vector3.UP, yaw)
	var q := QuadMesh.new()
	q.size = Vector2(0.30, 0.214)
	malha(q, Transform3D(b * Basis(Vector3.RIGHT, -PI * 0.5), em + Vector3(0, 0.003, 0)), imagem(UI + "pat_desenho_%d.jpg" % n))
	for k in 5:
		cilindro(0.0055, 0.085, em + b * Vector3(0.22 + 0.03 * (k % 2), 0.006, -0.08 + k * 0.035), liso(CORES[k], 0.6), false, Vector3(PI * 0.5, 0, 0.6 * sin(k * 2.1) + yaw), 0.004)


## Cordão de bandeirinhas entre dois pontos.
func _bandeirinhas(a: Vector3, b: Vector3, barriga: float) -> void:
	fio(a, b, barriga, 0.006, liso(Color("e8e2d0"), 0.8))
	var n := int(a.distance_to(b) / 0.42)
	var d := (b - a).normalized()
	for c in CORES.size():
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(1, n):
			if i % CORES.size() != c:
				continue
			var u := float(i) / n
			var p := a.lerp(b, u) - Vector3(0, barriga * 4.0 * u * (1.0 - u) + 0.01, 0)
			var t := Vector3(-d.z, 0, d.x) * 0.10 * sin(i * 1.9)
			for v: Vector3 in [p - d * 0.13, p + d * 0.13, p + Vector3(0, -0.34, 0) + t]:
				st.add_vertex(v)
		st.generate_normals()
		malha(st.commit(), Transform3D.IDENTITY, liso_duplo(CORES[c], 0.85))


## Árvore de cenário: pintura na frente, compensado cru atrás, com escora.
func _arvore_pano(em: Vector3, yaw: float, n: int, alt: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var q := QuadMesh.new()
	q.size = Vector2(alt * 0.75, alt)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/compensado.gdshader")
	m.set_shader_parameter("pintura", load("res://assets/fita02/tex/pat_arvore_%d.png" % n))
	m.set_shader_parameter("madeira", load(TEX + "plywood_diff.jpg"))
	malha(q, Transform3D(b, em + Vector3(0, alt * 0.5, 0)), m)
	var pau := pbr("plywood", 1.0, Color("d8b888"))
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.05, alt * 0.52, 0.05), em + b * Vector3(s * alt * 0.05, alt * 0.24, -0.27), pau, false, Vector3(0.5, yaw, 0))
	caixa(Vector3(alt * 0.22, 0.05, 0.62), em + b * Vector3(0, 0.025, -0.27), pau, false, Vector3(0, yaw, 0))
	bloqueio(Vector3(alt * 0.20, 1.8, 0.6), em + b * Vector3(0, 0.9, -0.25), Vector3(0, yaw, 0))


func _pe(pai: Node3D, mesh: Mesh, onde: Transform3D, m: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = onde
	if m != null:
		mi.material_override = m
	pai.add_child(mi)
	return mi


func _tm(b: Basis, p: Vector3, esc: Vector3) -> Transform3D:
	return Transform3D(b.scaled_local(esc), p)


func _ver_cabide_015() -> void:
	main.anotar("vaga_a2", "Corredor dos cabides: catorze ganchos baixinhos, de 001 a 014, cada um com as coisas de uma criança. E mais um, na altura do meu ombro. Placa 015. Vazio, com a tinta fresca.")
	await main.ler("O cabide 015", "Os outros catorze batem na minha cintura. São de criança, e cada um tem o casaquinho dela.\n\nEste está na altura do meu ombro. Placa 015. Vazio.\n\nPassei o dedo no número e a tinta veio junto.", [], {"letra": "mao"})


func _ver_desenho_moco() -> void:
	main.anotar("desenho_moco", "Desenho no corredor: um homem comprido, da altura do sol, do lado de duas crianças. Ele não tem boca. “o moço que imita a voz”.")
	await main.ler("Desenho a giz de cera", "Duas crianças sorrindo. Do lado delas, um homem comprido, mais alto que tudo.\n\nEle tem olho, braço e perna. Boca, não tem.\n\nEmbaixo: “o moço que imita a voz”.", [UI + "pat_desenho_2.jpg"], {"letra": "mao"})


func _ver_desenho_portinha() -> void:
	main.anotar("desenho_portinha", "Desenho no corredor: uma escada que sobe até o céu e, no fim dela, um buraco redondo. “a portinha do céu”.")
	await main.ler("Desenho a giz de cera", "Uma escada que sobe, sobe, e encosta no céu. No fim dela tem um buraco redondo, pintado de preto.\n\n“a portinha do céu”.\n\nO sol é amarelo, a grama é verde. Só a portinha ele não soube de que cor fazer.", [UI + "pat_desenho_3.jpg"], {"letra": "mao"})


func _ver_janela() -> void:
	main.anotar("janela_a1", "Sala da soneca: a janela é uma tábua pintada. Noite, lua, morro. Atrás dela é parede.")
	main.falas([["Lua.", 1.4], ["…Peraí. É tábua. Pintaram uma janela.", 2.8], ["Quem põe cortina numa pintura?", 2.4]])


func _ver_rotina() -> void:
	main.anotar("rotina_a1", "Quadro da rotina: soneca ao meio-dia, ao meio-dia e um, ao meio-dia e dois. “A tia vem buscar” não tem hora.")
	await main.ler("A nossa rotina", "Acordar. Lavar a mão. Pátio. Almoço.\n\nMeio-dia, soneca. Meio-dia e um, soneca. Meio-dia e dois, soneca.\n\nNo fim, sem hora nenhuma: “a tia vem buscar”.", [UI + "pat_rotina.jpg"], {"letra": "mao"})


# ================================================================= construir
func construir() -> void:
	_sala_soneca()
	_corredor()
	_cantinho_barraca()
	_mural_maos()
	_deposito()
	_brinquedos()
	_patio()
	_tuneis()
	_embaixo()
	_torre()


# ================================================================= a1 · Sala da soneca
func _sala_soneca() -> void:
	var mp := pbr("painted_plaster_wall", 2.6, Color("f0e0c4"))
	var mf := pbr("laminate_floor_02", 2.2, Color("d6bd98"))
	var mt := pbr("white_plaster_rough_01", 2.5, Color("f4eedd"))
	var vaos := {"e": [{"em": 6.0, "larg": 1.1, "alt": 2.15}]}
	_quarto(-88, -6, -70, 6, 4.0, mp, {"piso": mf, "teto": mt, "rodape": liso(Color("8a5a3a"), 0.5), "alt_rodape": 0.14}, vaos)
	_porta(Vector3(-70, 0, 0), "z", 1.1, {"tranca": "camera", "id": "porta_a1", "nome": "PORTA",
		"aviso": "Trancada. Não vou sair sem a câmera. Ela tava... na cadeirinha?"})
	_barrado(-88, -6, -70, 6, 1.10, pbr("painted_plaster_wall", 2.0, Color("7fa8a4"), {"so_relevo": true}), vaos)
	# oito colchonetes com a cabeceira na parede e um par de sapatinhos ao pé de cada um
	caixa(Vector3(6.4, 0.014, 4.4), Vector3(-82.3, 0.008, 0.6), pbr("terry_cloth", 0.9, Color("5f8fa0"), {"so_relevo": true}), false)
	for i in 8:
		var x := -86.9 + i * 1.18
		modelo("f02_colchonete_%d" % (i % 3 + 1), Vector3(x, 0.0, -4.98), PI * 0.5 + 0.03 * sin(i * 2.3), {"colide": "", "bruto": true})
		if i != 5:
			modelo("f02_sapato", Vector3(x + 0.04 * sin(i * 3.1), 0.0, -4.10), 0.12 * sin(i * 1.7), {"esc": 0.62, "colide": ""})
	modelo("f02_urso", Vector3(-83.36, 0.10, -5.05), 0.2, {"esc": 0.8, "colide": ""})
	# o colchonete dela, o único desarrumado, com a câmera do Carlito apontada
	modelo("f02_colchonete_dela", Vector3(-82.4, 0.014, 0.35), PI, {"colide": "", "bruto": true})
	modelo("f02_cadeirinha_1", Vector3(-80.0, 0, 0.65), -PI * 0.5 + 0.08, {"bruto": true})
	var cam := Fita02Itens.visual("camera")
	cam.position = Vector3(-80.05, 0.312, 0.65)
	cam.rotation.y = PI * 0.5 + 0.1
	add_child(cam)
	_pe(cam, _esf(), _tm(Basis.IDENTITY, Vector3(0.0, 0.085, 0.03), Vector3(0.010, 0.010, 0.010)), liso(Color("ff4030"), 0.3, 0.0, 5.0))
	_luz_cam = luz(Vector3(-80.2, 0.56, 0.65), Color("9fc4ff"), 0.7, 2.6)
	pegar("camera", Vector3(-80.0, 0.44, 0.65), Vector3(0.50, 0.44, 0.50), cam, _pegou_camera)
	# abajur de estrelas: roda devagar no teto
	modelo("painted_wooden_stool", Vector3(-84.5, 0, -1.3), 0.3, {"alt": 0.40})
	modelo("f02_projetor", Vector3(-84.5, 0.40, -1.3), 0.0, {"colide": "", "bruto": true})
	_estrelas = Node3D.new()
	_estrelas.position = Vector3(-84.5, 0.70, -1.3)
	add_child(_estrelas)
	var sp := SpotLight3D.new()
	sp.rotation.x = PI * 0.5
	sp.light_color = Color("fff0c8")
	sp.light_energy = 16.0
	sp.spot_range = 11.0
	sp.spot_angle = 68.0
	sp.spot_angle_attenuation = 0.25
	sp.spot_attenuation = 0.5
	sp.light_projector = load("res://assets/fita02/tex/pat_estrelas.png")
	sp.shadow_enabled = true
	_estrelas.add_child(sp)
	luz(Vector3(-84.5, 0.80, -1.3), Color("ffe0a0"), 0.45, 3.4)
	_mobile = modelo("f02_mobile", Vector3(-82.9, 3.15, 0.45), 0.0, {"bruto": true, "colide": ""})
	cilindro(0.004, 0.86, Vector3(-82.9, 3.58, 0.45), liso(Color("d8c8a8"), 0.8), false)
	# luzinha de tomada
	caixa(Vector3(0.1, 0.15, 0.04), Vector3(-73.6, 0.5, 5.83), liso(Color("ffb066"), 0.4, 0.0, 3.2), false)
	luz(Vector3(-73.6, 0.5, 5.5), Color("ffa050"), 0.9, 5.5)
	modelo("f02_lamp_nuvem", Vector3(-77.0, 4.0, 0.2), 0.0, {"bruto": true, "colide": ""})
	luz(Vector3(-77.0, 3.2, 0.2), Color("ffe6c4"), 0.75, 9.0)
	# a janela que é pintura, com cortina de verdade
	var jw := Vector3(-82.6, 2.46, -5.835)
	var mold := liso(Color("f2ede0"), 0.5)
	var qj := QuadMesh.new()
	qj.size = Vector2(1.6, 1.26)
	malha(qj, Transform3D(Basis.IDENTITY, jw), _pintura("pat_janela", "plywood", 1.2, 0.0, 0.6)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k: float in [-1.0, 0.0, 1.0]:
		caixa(Vector3(0.07 if k != 0.0 else 0.045, 1.40, 0.06), jw + Vector3(k * 0.835, 0, 0.015), mold, false)
		caixa(Vector3(1.74, 0.07 if k != 0.0 else 0.045, 0.06), jw + Vector3(0, k * 0.665, 0.015), mold, false)
	caixa(Vector3(1.94, 0.04, 0.15), jw + Vector3(0, -0.72, 0.06), mold, false)
	cilindro(0.014, 2.6, jw + Vector3(0, 0.82, 0.11), liso(Color("b08a5a"), 0.5), false, Vector3(0, 0, PI * 0.5))
	for k: float in [-1.0, 1.0]:
		pano(Vector2(0.58, 1.78), jw + Vector3(k * 0.98, 0.81, 0.11), 0.0, null, {"cor": Color("d8907a"), "dobras": 0.035, "forca": 0.015, "atravessa": 0.15})
	interagir(jw + Vector3(0, -0.1, 0.24), Vector3(1.5, 1.3, 0.4), "JANELA — OLHAR", _ver_janela)
	# rotina, desenhos, estantes, mesinha
	cartaz(UI + "pat_rotina.jpg", Vector3(-70.163, 2.02, -2.9), -PI * 0.5, 0.96)
	interagir(Vector3(-70.32, 1.9, -2.9), Vector3(0.36, 1.1, 0.9), "QUADRO DA ROTINA — LER", _ver_rotina)
	_desenho(1, Vector3(-85.4, 1.80, 5.835), PI, 0.05)
	_desenho(4, Vector3(-84.7, 1.70, 5.835), PI, -0.04)
	_desenho(6, Vector3(-84.0, 1.83, 5.835), PI, 0.03)
	modelo("f02_nichos", Vector3(-77.6, 0, 5.58), PI)
	modelo("f02_nichos", Vector3(-70.44, 0, 3.5), -PI * 0.5)
	modelo("ceramic_pot", Vector3(-77.0, 1.23, 5.58), 0.4, {"alt": 0.18, "colide": ""})
	modelo("f02_urso", Vector3(-78.2, 1.23, 5.56), PI + 0.25, {"esc": 0.75, "colide": ""})
	modelo("f02_trenzinho", Vector3(-70.46, 1.23, 3.4), PI * 0.5, {"colide": ""})
	modelo("f02_mesinha", Vector3(-74.6, 0, -3.5), 0.10)
	modelo("f02_cadeirinha_2", Vector3(-74.9, 0, -4.22), 0.05)
	modelo("f02_cadeirinha_3", Vector3(-74.2, 0, -2.80), PI + 0.35)
	modelo("f02_cadeirinha_1", Vector3(-73.6, 0, -3.55), -PI * 0.5 + 0.3)
	_papelada(Vector3(-74.85, 0.523, -3.55), 0.2, 4)
	_papelada(Vector3(-74.3, 0.523, -3.35), PI - 0.3, 6)
	var ruas := QuadMesh.new()
	ruas.size = Vector2(3.2, 2.2)
	malha(ruas, Transform3D(Basis(Vector3.UP, 0.12) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-76.4, 0.012, 2.9)), imagem("res://assets/fita02/tex/pat_tapete.jpg")).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	modelo("f02_blocos", Vector3(-76.9, 0.012, 3.5), 0.7, {"colide": ""})
	modelo("f02_trenzinho", Vector3(-75.8, 0.012, 2.2), 0.4, {"colide": ""})
	modelo("rubber_duck_toy", Vector3(-79.0, 0, 3.2), 1.4, {"colide": ""})
	_cadeira = modelo("Rockingchair_01", Vector3(-86.5, 0, 3.6), 2.2, {"alt": 0.95})
	modelo("wicker_basket_01", Vector3(-71.0, 0, 5.4), 0.4, {"alt": 0.36})
	modelo("potted_plant_02", Vector3(-87.2, 0, -2.4), 0.0, {"alt": 0.9})
	zona("a1", Vector3(-79, 1.5, 0), Vector3(18, 4, 12), {"piso": "carpet", "eco": [0.42, 0.65, 0.06, 0.8], "amb": "amb_patio", "amb_db": -20.0})
	ponto("inicio", Vector3(-82.2, 0.05, 1.75), 0.35)


## O despertar: o olho abre três vezes. Teto de estrela que não é dela, dois nomes sem resposta, e uma câmera ligada, virada para cá.
func abertura() -> void:
	var j: PlayerCharacter = main.player
	j.set_travel_lock(true)
	main.hud.visible = false
	j.global_position = Vector3(-82.75, 0.05, 0.40)
	var o := Fita02Olho.criar(main)
	var teto := Vector3(-80.95, 3.0, 0.42)
	var camera_ := Vector3(-80.2, 0.50, 0.65)
	o.vai(Vector3(-82.75, 0.20, 0.40), 0.0)
	o.olha(teto, 0.0)
	o.tomba(13.0, 0.0)
	o.foco(1.0, 0.0)
	o.palpebra(0.0, 0.0)
	o.folego = 0.6
	main.trilha.cena("mus_abertura")                 # no preto: a primeira frase da canção, e o rolo que engasga
	await main.esperar(1.6)
	await main.escurecer(0.0, 0.1)
	o.palpebra(0.22, 0.9)                            # abre um dedo, e desiste
	await o.espera(1.1)
	o.palpebra(0.0, 0.45)
	await o.espera(0.8)
	o.palpebra(0.52, 0.8)
	o.foco(0.75, 1.2)
	await o.espera(1.3)
	o.palpebra(0.0, 0.22)
	await o.espera(0.45)
	o.palpebra(1.05, 0.9)
	o.foco(0.0, 2.2)
	o.tomba(7.0, 2.0)
	main.hud.visible = true
	main.legenda("Estrelinha.", 1.9)
	o.olha(teto + Vector3(0.55, 0, 0.45), 2.6)       # o olho vai atrás da estrela que passa
	await o.espera(2.4)
	await o.pisca(0.16)
	o.olha(teto + Vector3(-0.35, 0, -0.75), 0.35)    # acordou de verdade
	o.folego = 1.8
	main.legenda("…Eu não tenho estrelinha no teto.", 2.8)
	await o.espera(1.5)
	o.olha(teto + Vector3(0.5, -0.5, 0.7), 0.35)
	await o.espera(1.1)
	if not is_inside_tree() or main.andar != self:
		return
	# o cotovelo, com a cabeça pesando para um lado
	main.tocar("pano_mexe", -14.0, 0.9)
	o.olha(Vector3(-79.0, 0.75, -1.3), 1.0)
	o.vai(Vector3(-82.62, 0.60, 0.30), 0.95)
	o.tomba(17.0, 0.8)
	await o.espera(0.75)
	o.vai(Vector3(-82.60, 0.50, 0.27), 0.35)         # o braço cede
	await o.espera(0.35)
	o.vai(Vector3(-82.60, 0.74, 0.34), 1.0)
	o.tomba(3.0, 1.1)
	await o.espera(0.7)
	main.legenda("Jericó?", 1.4)
	o.olha(Vector3(-81.2, 0.25, -3.6), 0.55)         # colchonete vazio
	await o.espera(1.5)
	main.legenda("Sunny?", 1.4)
	o.olha(Vector3(-81.6, 0.25, 4.2), 0.65)
	await o.espera(1.5)
	if not is_inside_tree() or main.andar != self:
		return
	o.olha(camera_, 0.42)                            # e para
	o.folego = 0.0
	o.tomba(0.0, 0.7)
	await o.espera(0.8)
	main.legenda("Tem uma câmera ligada. Olhando pra MIM.", 2.8)
	o.fov(o.cam.fov * 0.86, 1.8)
	await o.pisca()
	await o.espera(1.5)
	o.folego = 1.6
	# um joelho, a mão no chão, e em pé
	main.tocar("pano_mexe", -12.0, 1.0)
	o.fov(j.camera.fov, 1.0)
	o.vai(Vector3(-82.44, 0.96, 0.80), 0.8)
	o.olha(Vector3(-80.9, 0.05, 1.1), 0.6)
	o.tomba(-8.0, 0.7)
	await o.espera(0.85)
	o.vai(Vector3(-82.20, 1.62, 1.55), 1.0)
	o.olha(Vector3(-78.6, 1.35, 0.9), 1.1)
	o.tomba(5.0, 0.7)
	await o.espera(0.8)
	o.vai(Vector3(-82.26, 1.55, 1.50), 0.7)          # um passo para se firmar
	o.tomba(-2.5, 0.8)
	main.tocar("passo_madeira", -20.0, 0.8)
	await o.espera(0.55)
	o.vai(Vector3(-82.20, 1.60, 1.55), 0.6)
	o.olha(Vector3(-79.0, 1.28, 1.55), 0.8)
	await o.entrega(0.8)
	j.set_travel_lock(false)
	main.dica([Game.teclas_andar(), "andar", "MOUSE", "olhar", Game.key_label("interact", "E"), "pegar / usar"])


func _pegou_camera() -> void:
	if _luz_cam != null:
		_luz_cam.visible = false
	main.ganhar("album", true)
	main.falas([
		["A câmera do Carlito. Ele deixou... pra mim?", 2.6],
		["Tem um álbum grudado na alça. Dez molduras vazias.", 2.4],
		["A lápis, na capa: “as que eu não consegui tirar”.", 2.8],
		["Tá. Então é isso que eu vou fazer. Uma foto por lugar.", 2.6],
	])
	main.dica([Game.key_label("foto", "Clique"), "foto com flash", "RODINHA", "zoom", Game.key_label("inventory", "TAB"), "mochila / álbum", Game.key_label("sprint", "Shift"), "correr"])
	_atualizar_objetivo()


# ================================================================= a2 · Corredor dos cabides
func _corredor() -> void:
	var mp := pbr("plastered_wall_04", 3.0, Color("e6dec8"))
	var mf := pbr("old_linoleum_flooring_01", 2.6, Color("a9c0a8"))
	var mt := pbr("white_plaster_rough_01", 3.0, Color("e6e0ce"))
	_quarto(-70, -2.5, -30, 2.5, 3.2, mp, {"piso": mf, "teto": mt, "rodape": liso(Color("4d6a59"), 0.55), "alt_rodape": 0.22, "moldura": liso(Color("4d6a59"), 0.5)},
		{"n": [{"em": 9.0, "larg": 1.0, "alt": 2.1}], "s": [{"em": 27.0, "larg": 1.4, "alt": 2.1}]}, "we")
	_porta(Vector3(-61, 0, -2.5), "x", 1.0, {"nome": "PORTA"})
	_porta(Vector3(-57, 0, 2.5), "x", 1.4, {"nome": "PORTA", "larg": 1.4, "alt": 2.05})
	# lâmpadas do teto: a primeira pisca, as outras estão mortas
	for i in 3:
		var em := Vector3(-64.0 + i * 10.0, 3.1, 0.0)
		caixa(Vector3(1.3, 0.06, 0.18), em + Vector3(0, 0.06, 0), liso(Color("22242a"), 0.6), false)
		var viva := i != 1
		caixa(Vector3(1.22, 0.03, 0.05), em, liso(Color("e8f0e0") if viva else Color("8a8f8c"), 0.4, 0.0, 3.2 if viva else 0.0), false)
		if i == 0:
			_flick = luz(em + Vector3(0, -0.3, 0), Color("eef2e0"), 2.6, 13.0)
			_flick.shadow_enabled = true
		elif viva:
			luz(em + Vector3(0, -0.3, 0), Color("eef2e0"), 2.4, 13.0)
	_barrado(-70, -2.5, -30, 2.5, 0.92, pbr("painted_plaster_wall", 2.0, Color("7d9c84"), {"so_relevo": true}),
		{"n": [{"em": 9.0, "larg": 1.0, "alt": 2.1}], "s": [{"em": 27.0, "larg": 1.4, "alt": 2.1}], "w": [{"em": 2.5, "larg": 1.1, "alt": 2.15}], "e": [{"em": 2.5, "larg": 2.6, "alt": 2.8}]})
	# catorze ganchos de criança, com código no lugar do nome: sete antes e sete depois da porta da barraca
	for i in 14:
		var x := -69.0 + i * 1.02 if i < 7 else -59.4 + (i - 7) * 1.02
		_cabide(x, 1.02, "%03d" % (i + 1), 0 if i == 8 else (i * 5) % 3 + 1, i % 3 != 1)
		modelo("f02_sapato", Vector3(x, 0, -2.16), 0.10 * sin(i * 2.7), {"esc": 0.42 if i == 8 else 0.62, "colide": ""})
	# o 015: na altura do ombro de gente grande, vazio
	_cabide(-51.6, 1.52, "015", 0, false)
	cilindro(0.03, 0.10, Vector3(-51.6, 3.14, -1.2), liso(Color("2a2a2c"), 0.5, 0.4), false)
	foco(Vector3(-51.6, 3.06, -1.2), Vector3(-51.6, 1.35, -2.35), Color("ffe6c0"), 7.0, 5.0, 26.0)          # a única lâmpada boa do trecho aponta para ele
	interagir(Vector3(-51.6, 1.52, -2.12), Vector3(0.76, 0.72, 0.42), "CABIDE 015 — OLHAR", _ver_cabide_015)
	# desenhos a giz de cera na parede de frente
	_desenho(1, Vector3(-67.6, 1.66, 2.335), PI, -0.03)
	_desenho(2, Vector3(-65.6, 1.70, 2.335), PI, 0.04)
	_desenho(4, Vector3(-53.4, 1.72, 2.335), PI, 0.03)
	_desenho(3, Vector3(-51.4, 1.68, 2.335), PI, -0.05)
	_desenho(6, Vector3(-38.8, 1.70, 2.335), PI, 0.04)
	interagir(Vector3(-65.6, 1.66, 2.16), Vector3(0.62, 0.60, 0.36), "DESENHO — OLHAR", _ver_desenho_moco)
	interagir(Vector3(-51.4, 1.66, 2.16), Vector3(0.62, 0.60, 0.36), "DESENHO DA ESCADA — OLHAR", _ver_desenho_portinha)
	# o maleiro corria pelo corredor inteiro, rente ao teto. Caiu e entalou: só passa por baixo
	modelo("f02_maleiro", Vector3(-46.5, 1.44, 0.0), 0.0, {"bruto": true, "colide": ""}).rotation.z = deg_to_rad(-7.0)
	bloqueio(Vector3(1.1, 0.62, 4.9), Vector3(-46.5, 1.44, 0.0), Vector3(0, 0, deg_to_rad(-7.0)))
	for k in 4:                                      # o que sobrou preso no teto
		cilindro(0.012, 0.30, Vector3(-46.2 + 0.1 * sin(k * 3.0), 3.06, -1.9 + k * 1.3), liso(Color("4a4e52"), 0.5, 0.5), false, Vector3(0.2 * sin(k * 2.0), 0, 0.25 * cos(k * 3.0)))
	foco(Vector3(-50.2, 3.0, 0.0), Vector3(-46.6, 1.0, 0.0), Color("fff0d8"), 9.0, 9.0, 52.0)          # a lâmpada que ainda acende deste lado
	luz(Vector3(-49.0, 2.4, 0.0), Color("fff0d8"), 0.9, 6.0)
	modelo("wooden_crate_01", Vector3(-47.7, 0, 1.75), 0.4, {"alt": 0.42})
	modelo("rubber_duck_toy", Vector3(-47.9, 0, -1.2), 2.4, {"esc": 0.9, "colide": ""})
	modelo("f02_bola_praia", Vector3(-48.6, 0, 1.9), 0.4, {"esc": 0.7, "colide": ""})
	modelo("f02_blocos", Vector3(-48.1, 0, -1.8), 0.9, {"colide": ""})
	modelo("f02_urso", Vector3(-47.6, 0, 0.75), -PI * 0.5 + 0.5, {"esc": 0.8, "colide": ""})
	interagir(Vector3(-47.28, 0.55, 0.0), Vector3(0.42, 1.0, 4.2), "ARMÁRIO CAÍDO — PASSAR POR BAIXO", func() -> void: _crawl(Vector3(-44.2, 0.05, 0.0), -PI * 0.5))
	interagir(Vector3(-45.72, 0.55, 0.0), Vector3(0.42, 1.0, 4.2), "ARMÁRIO CAÍDO — PASSAR POR BAIXO", func() -> void: _crawl(Vector3(-48.6, 0.05, 0.0), PI * 0.5))
	# quadrinhos da creche e uma placa de seta
	placa("PINTURA", Vector3(-57.0, 2.42, 2.32), PI, 0.16, Color("4a3a30"), "PatrickHand")
	placa("CANTINHO DO DESCANSO", Vector3(-61.0, 2.42, -2.32), 0.0, 0.15, Color("4a3a30"), "PatrickHand")
	zona("a2", Vector3(-50, 1.4, 0), Vector3(40, 3.2, 5), {"piso": "tile", "eco": [0.55, 0.5, 0.12, 0.85], "amb": "amb_patio", "amb_db": -22.0})
	ponto("a2", Vector3(-61, 0.05, 0), 0.0)


func _cabide(x: float, y: float, num: String, casaco: int, mochila: bool) -> void:
	modelo("f02_gancho", Vector3(x, y, -2.336), 0.0, {"bruto": true, "colide": ""})
	placa(num, Vector3(x, y + 0.052, -2.318), 0.0, 0.055, Color("3a342c"), "PatrickHand")
	if casaco > 0:
		modelo("f02_casaco_%d" % casaco, Vector3(x - 0.11, y - 0.02, -2.272), 0.06 * sin(x * 3.0), {"bruto": true, "colide": "", "esc": 0.92})
	if mochila:
		modelo("f02_mochila_infantil", Vector3(x + 0.13, y - 0.38, -2.235), 0.0, {"alt": 0.34, "colide": ""})


func _crawl(para: Vector3, yaw: float) -> void:
	if _crawlando or main.trocando or main.capturando:
		return
	_crawlando = true
	var j: PlayerCharacter = main.player
	j.set_wake_pose(0.8, 0.0)
	j.enter_hide(j.global_position, yaw, para, yaw)
	main.tocar("borracha_arrasta", -11.0, 0.7)
	await main.esperar(1.15)
	j.exit_hide()
	await main.esperar(0.8)
	_crawlando = false


# ================================================================= a6 · Cantinho da barraca
func _cantinho_barraca() -> void:
	var mp := pbr("plastered_wall_04", 3.0, Color("e8e0cc"))
	var mf := pbr("terry_cloth", 0.7, Color("4f8a3a"), {"so_relevo": true})
	_quarto(-66, -10.5, -56, -2.5, 4.0, mp, {"piso": mf, "rodape": liso(Color("6a5a44"), 0.6), "alt_rodape": 0.12}, {}, "s")
	_painel(Vector3(-66, 0, -10.5), Vector3(-56, 0, -10.5), _recortes(10.0, 0.0, 4.0, [], 30.0, 8.0, 0.36), _pintura("pat_mural", "painted_plaster_wall", 2.4), 0.157)
	caixa(Vector3(10.2, 0.84, 0.29), Vector3(-61.0, 3.58, -2.5), mp, false)
	turfa(-65.85, -10.35, -56.15, -2.65, 0.0, {"gasto": [[Vector2(-61.0, -3.6), 1.5, 0.6]]})
	barraca(Vector3(-61.0, 0, -6.9), 0.0)
	luz(Vector3(-61.0, 1.05, -6.1), Color("ffb765"), 2.0, 8.5)
	modelo("wicker_basket_02", Vector3(-63.4, 0, -3.4), 0.4, {"alt": 0.34})
	modelo("painted_wooden_stool", Vector3(-58.6, 0, -5.4), 0.2, {"alt": 0.4})
	modelo("tea_set_01", Vector3(-58.6, 0.4, -5.4), 0.6, {"alt": 0.14, "colide": ""})
	modelo("wooden_crate_01", Vector3(-64.8, 0, -8.6), 0.2, {"alt": 0.5})
	modelo("russian_food_cans_01", Vector3(-64.8, 0.5, -8.6), 0.6, {"alt": 0.12, "colide": ""})
	modelo("vintage_suitcase", Vector3(-57.4, 0, -9.4), 1.4, {"alt": 0.46})
	modelo("Lantern_01", Vector3(-59.4, 0, -7.6), 0.5, {"alt": 0.32, "colide": ""})
	zona("a6", Vector3(-61, 1.5, -6.5), Vector3(10, 4, 8), {"piso": "grass", "eco": [0.3, 0.8, 0.03, 0.5], "amb": "amb_patio", "amb_db": -24.0})


# ================================================================= a10 · Mural das mãos
func _mural_maos() -> void:
	var mp := pbr("painted_plaster_wall", 3.0, Color("e6e4c4"))
	var mf := pbr("old_linoleum_flooring_01", 2.8, Color("c9c2a2"))
	_quarto(-69.7, 2.5, -42, 10.5, 4.0, mp, {"piso": mf, "rodape": liso(Color("6a5a44"), 0.6), "alt_rodape": 0.12}, {}, "n")
	caixa(Vector3(28.0, 0.84, 0.29), Vector3(-55.85, 3.58, 2.5), mp, false)                  # o corredor é mais baixo: fecha a parede até o teto daqui
	_barrado(-69.7, 2.5, -42, 10.5, 0.92, pbr("painted_plaster_wall", 2.0, Color("c08a5c"), {"so_relevo": true}), {"n": [{"em": 12.7, "larg": 1.4, "alt": 2.1}], "s": [{"em": 15.0, "larg": 9.0, "alt": 3.8}]})
	# a árvore: a copa é feita de mão. Embaixo, a fila de 001 a 014 e o contorno a lápis da 015
	var sul := [Vector3(-42, 0, 10.5), Vector3(-69.7, 0, 10.5)]
	_painel(sul[0], sul[1], [[10.5, 19.5, 0.12, 3.72, 0.0, 1.0, 1.0, 0.0]], _pintura("pat_maos", "painted_plaster_wall", 2.2, 0.0, 0.55), 0.160)
	var fila := imagem("res://assets/fita02/tex/pat_fila.png", 0.0, true)
	_painel(sul[0], sul[1], [[12.31, 14.55, 0.86, 1.393, 0.0, 7.0 / 15.0, 1.0, 0.0], [15.45, 18.01, 0.86, 1.393, 7.0 / 15.0, 1.0, 1.0, 0.0]], fila, 0.166)
	interagir(Vector3(-58.9, 1.15, 10.18), Vector3(2.6, 0.9, 0.36), "FILA DAS MÃOS — OLHAR", _ver_fila)
	# varal com os desenhos secando
	for f in 2:
		var z := 5.0 + f * 1.7
		fio(Vector3(-69.5, 3.0, z), Vector3(-42.2, 3.0, z), 0.34, 0.006, liso(Color("e8e2d0"), 0.8))
		for k in 13:
			var x := -68.0 + k * 1.98 + 0.45 * sin(k * 2.3 + f)
			var u := (x + 69.5) / 27.3
			var y := 3.0 - 0.34 * 4.0 * u * (1.0 - u)
			pano(Vector2(0.44, 0.314), Vector3(x, y - 0.012, z), PI, load(UI + "pat_desenho_%d.jpg" % ((k * 5 + f * 2) % 6 + 1)), {"forca": 0.02, "atravessa": 0.25})
			for q: float in [-0.17, 0.17]:
				caixa(Vector3(0.014, 0.06, 0.018), Vector3(x + q, y - 0.012, z), liso(Color("c8a070"), 0.7), false)
	for k in 3:
		caixa(Vector3(0.5, 0.05, 0.16), Vector3(-66.0 + k * 9.6, 3.94, 7.0), liso(Color("22242a"), 0.6), false)
		caixa(Vector3(0.42, 0.03, 0.05), Vector3(-66.0 + k * 9.6, 3.9, 7.0), liso(Color("ffe0a8"), 0.4, 0.0, 3.0), false)
		_luz_sala.append([luz(Vector3(-66.0 + k * 9.6, 3.4, 7.0), Color("ffe2b8"), 2.4, 13.0), 2.4])
	for q: Array in [[-51.0, 7.4, 0.1], [-65.6, 7.8, -0.15]]:
		var c := Vector3(q[0], 0, q[1])
		modelo("f02_mesinha", c, q[2])
		modelo("f02_cadeirinha_2", c + Vector3(-0.3, 0, 0.72), PI + 0.2)
		modelo("f02_cadeirinha_3", c + Vector3(0.35, 0, 0.74), PI - 0.25)
		modelo("f02_cadeirinha_1", c + Vector3(0.1, 0, -0.76), 0.3)
		for k in 6:                                  # potes de guache
			var em := c + Vector3(-0.36 + (k % 3) * 0.12, 0.522, -0.10 + (k / 3) * 0.13)
			cilindro(0.040, 0.085, em + Vector3(0, 0.043, 0), liso(Color("eae4d4"), 0.4), false, Vector3.ZERO, 0.043)
			cilindro(0.037, 0.010, em + Vector3(0, 0.084, 0), liso([Color("c8483c"), Color("e0b33a"), Color("4f8fc0"), Color("5aa469"), Color("8a5ea8"), Color("e08a3a")][k], 0.25), false)
		_papelada(c + Vector3(0.22, 0.523, 0.02), 0.3, 1 + int(q[1]) % 6)
	modelo("f02_nichos", Vector3(-42.44, 0, 6.6), -PI * 0.5)
	modelo("f02_nichos", Vector3(-69.26, 0, 6.6), PI * 0.5)
	modelo("plastic_crate_01", Vector3(-46.0, 0, 3.1), 0.2, {"alt": 0.34})
	modelo("wicker_basket_01", Vector3(-68.6, 0, 3.2), 0.4, {"alt": 0.36})
	placa("CADA MÃOZINHA NO SEU LUGAR", Vector3(-57.0, 3.86, 10.32), PI, 0.17, Color("5a4030"), "PatrickHand")
	zona("a10", Vector3(-55.85, 1.5, 6.5), Vector3(27.7, 4, 8), {"piso": "tile", "eco": [0.6, 0.55, 0.1, 0.8], "amb": "amb_patio", "amb_db": -22.0})


func _foto_patio_feita() -> void:
	main.legenda("O céu inteiro, aceso, numa foto. O Carlito não conseguiu tirar essa. Por quê?", 5.0)
	_atualizar_objetivo()


func _ver_fila() -> void:
	main.anotar("fila_maos", "Mural das mãos: a copa da árvore é feita de mão de criança. São sempre as mesmas catorze. A 009 é a menor. Depois da 014 já tem um contorno a lápis, de adulto: 015.")
	await main.ler("A fila das mãos", "A copa da árvore é toda feita de mão. Centenas. São sempre as mesmas catorze.\n\nEmbaixo tem uma de cada, com o código no lugar do nome. A 009 é a menor de todas. Cabe inteira na palma da minha.\n\nDepois da 014, alguém riscou a lápis o contorno de mais uma. Grande. Do lado já está escrito: 015.\n\nNão encostei a mão pra ver se servia.", [UI + "pat_fila_perto.jpg"], {"letra": "mao"})


# ================================================================= a4 · Depósito de brinquedos
func _deposito() -> void:
	var mp := pbr("concrete_block_wall", 3.0, Color("cfc8b2"))
	var mf := pbr("concrete_floor_02", 2.4, Color("b8b09c"))
	var mt := pbr("concrete_panels", 3.0, Color("8a8378"))
	_quarto(-8, -37, 8, -25, 4.0, mp, {"piso": mf, "teto": mt}, {}, "s")
	# prateleiras e caixotes
	modelo("steel_frame_shelves_01", Vector3(4.48, 0, -36.58), 0.0, {"alt": 2.0})      # ao lado do caixote dela, sem atravessar
	modelo("steel_frame_shelves_02", Vector3(-6.4, 0, -35.8), 0.0, {"alt": 2.0})
	modelo("wooden_display_shelves_01", Vector3(-7.63, 0, -30.6), 0.0, {"alt": 1.5})
	modelo("worn_metal_rack", Vector3(3.2, 0, -36.3), 0.0, {"alt": 1.8})
	modelo("wooden_crate_01", Vector3(5.9, 0, -36.2), 0.05, {"alt": 0.5})
	modelo("plastic_crate_01", Vector3(-4.6, 0, -35.2), 0.2, {"alt": 0.34})
	modelo("plastic_crate_02", Vector3(-4.6, 0.34, -35.2), -0.15, {"alt": 0.34})
	modelo("plastic_crate_03", Vector3(-3.4, 0, -34.8), 0.5, {"alt": 0.34})
	modelo("wooden_crate_02", Vector3(1.6, 0, -34.6), 0.7, {"alt": 0.56})
	modelo("wicker_basket_01", Vector3(0.2, 0, -33.4), 0.1, {"alt": 0.4})
	modelo("football", Vector3(-1.4, 0, -31.2), 0.6, {"esc": 1.0, "colide": ""})
	modelo("dirty_football", Vector3(-2.1, 0, -30.2), 1.9, {"esc": 1.0, "colide": ""})
	modelo("baseball_bat", Vector3(0.6, 0, -36.4), 1.2, {"esc": 1.0, "colide": ""})
	modelo("wooden_bowl_01", Vector3(1.6, 0.56, -34.6), 0.3, {"alt": 0.14, "colide": ""})
	modelo("rubber_duck_toy", Vector3(4.4, 0, -34.2), 2.9, {"esc": 1.2, "colide": ""})
	modelo("painted_wooden_sofa", Vector3(-1.0, 0, -35.9), 0.0, {"alt": 0.62})
	modelo("trashbag", Vector3(-7.3, 0, -26.1), 0.4, {"alt": 0.7})
	modelo("old_tyre", Vector3(6.6, 0, -30.0), 0.4, {"alt": 0.7})
	# o desenho de criança: a casa laranja
	if ResourceLoader.exists("res://assets/fita02/tex/casa_laranja.png"):
		cartaz("res://assets/fita02/tex/casa_laranja.png", Vector3(-2.6, 2.0, -36.83), 0.0, 0.56)
	interagir(Vector3(-2.6, 2.0, -36.6), Vector3(0.8, 0.8, 0.35), "DESENHO — OLHAR", _ver_desenho)
	# seis ursos em roda, sentados, olhando para as coisas dela. Só o flash mostra
	for k in 6:
		var a := deg_to_rad(22.0 + k * 27.0)
		var em := Vector3(5.9, 0, -36.2) + Vector3(cos(a), 0, sin(a)) * 1.75
		modelo("f02_urso", em, atan2(5.9 - em.x, -36.2 - em.z), {"esc": 1.05, "colide": ""})
	for k in 5:
		modelo("f02_colchonete_%d" % (k % 3 + 1), Vector3(-6.9, k * 0.105, -33.0), PI * 0.5 + 0.06 * sin(k * 2.0), {"bruto": true, "colide": "" if k else "caixa"})
	# a mochila e o comunicador dela no fundo, em cima do caixote
	var vm := modelo("mrf_mil_field_pack", Vector3(5.62, 0.50, -36.2), 0.35, {"colide": "", "alt": 0.60})
	pegar("mochila", Vector3(5.62, 0.80, -36.15), Vector3(0.6, 0.62, 0.5), vm, _pegou_mochila)
	var vc := Fita02Itens.visual("comunicador")
	vc.position = Vector3(6.35, 0.51, -36.3)
	vc.rotation.y = -0.35
	add_child(vc)
	pegar("comunicador", Vector3(6.35, 0.6, -36.3), Vector3(0.34, 0.22, 0.3), vc, _pegou_comunicador)
	# quadro de luz na parede oeste, perto da porta
	caixa(Vector3(0.1, 0.72, 0.5), Vector3(-7.8, 1.45, -28.0), liso(Color("8f9498"), 0.5, 0.5), false)
	caixa(Vector3(0.08, 0.2, 0.07), Vector3(-7.72, 1.5, -28.0), liso(Color("c23a2a"), 0.45, 0.2), false)
	caixa(Vector3(0.02, 0.05, 0.05), Vector3(-7.7, 1.72, -27.82), liso(Color("ff5a3a"), 0.4, 0.0, 3.0), false)
	placa("GERAL", Vector3(-7.843, 1.90, -28.0), PI * 0.5, 0.075, Color("e8e4d8"), "SpecialElite-Regular")
	interagir(Vector3(-7.5, 1.45, -28.0), Vector3(0.42, 0.9, 0.8), "QUADRO DE LUZ — LIGAR", _puxar_quadro)
	# um resto de fita crepe no chão marcando onde ficava a caixa que sumiu
	zona("a4", Vector3(0, 2, -31), Vector3(16, 4, 12), {"piso": "concrete", "eco": [0.3, 0.75, 0.05, 0.5], "amb": "amb_patio", "amb_db": -26.0})


func _ver_desenho() -> void:
	main.anotar("casa_a4", "Desenho de criança no depósito: uma casa laranja, um sol, cinco bonecos. “a minha casa”.")
	await main.ler("Desenho a giz de cera", "Um céu azul, um sol amarelo com cara, uma casa laranja com a porta aberta. Cinco bonecos de mãos dadas em frente dela.\n\nEmbaixo, letra de criança: “a minha casa”.\n\nNão é um desenho meu. Eu teria desenhado uma padaria.", ["res://assets/fita02/tex/casa_laranja.png"], {"letra": "mao"})


func _pegou_mochila() -> void:
	main.falas([["Minha mochila! Tá tudo aqui.", 2.0], ["Menos o comunicador. Peraí, tá do lado do caixote.", 2.4]])
	_atualizar_objetivo()


func _pegou_comunicador() -> void:
	main.falas([
		["Meu comunicador. Grava, digitaliza, separa cor, mede.", 2.8],
		["Não faz ligação nenhuma. Obrigada, T.U.R.", 2.4],
		["Tá. Ele tem uma tela. Se eu precisar ver alguma coisa de outro jeito, é por aqui.", 3.0],
	])
	main.dica([Game.key_label("journal", "J"), "diário", Game.key_label("map", "M"), "mapa", "RODA", "no papel: chegar mais perto"])
	_atualizar_objetivo()


func _puxar_quadro() -> void:
	if main.marcado("luz_patio") or main.trocando:
		return
	main.marcar("luz_patio")
	main.tocar("disjuntor", -2.0)
	await main.esperar(0.45)
	main.tocar("shopping_acorda", -6.0, 1.12)
	await main.esperar(0.5)
	_estado_luz(true)
	main.falas([
		["Eita.", 1.2],
		["Olha só. O céu do pátio acendeu.", 2.2],
		["É pintado. É TINTA. Um céu de compensado, e eu tô embaixo dele.", 3.0],
		["Tá, Oribela, respira. Primeiro o álbum. Uma foto aqui já é uma foto.", 2.8],
	])
	_atualizar_objetivo()


# ================================================================= a5 · Telefone de brinquedo
func _brinquedos() -> void:
	var mp := pbr("painted_plaster_wall", 2.8, Color("f2e2b0"))
	var mf := pbr("terrazzo_tiles", 2.4, Color("d9cfb4"))
	var mt := pbr("white_plaster_rough_01", 2.8, Color("efe8d4"))
	_quarto(30, -6, 44, 6, 4.0, mp, {"piso": mf, "teto": mt, "rodape": liso(Color("b5523c"), 0.55), "alt_rodape": 0.16}, {"s": [{"em": 7.0, "larg": 1.1, "alt": 2.1}]}, "w")
	_porta(Vector3(37, 0, 6), "x", 1.1, {"nome": "PORTA", "tranca": _pode_abrir_a8, "id": "porta_a8",
		"aviso": "Não cede. Parece que eu ainda tenho coisa pra terminar aqui antes."})
	# luz: uma lâmpada fraca de teto
	caixa(Vector3(0.5, 0.05, 0.16), Vector3(37, 3.94, 0), liso(Color("22242a"), 0.6), false)
	caixa(Vector3(0.42, 0.03, 0.05), Vector3(37, 3.9, 0), liso(Color("ffe0a8"), 0.4, 0.0, 3.0), false)
	_luz_sala.append([luz(Vector3(37, 3.3, 0), Color("ffe2b8"), 2.8, 13.0, true), 2.8])
	_barrado(30, -6, 44, 6, 1.10, pbr("painted_plaster_wall", 2.0, Color("c8705a"), {"so_relevo": true}), {"s": [{"em": 7.0, "larg": 1.1, "alt": 2.1}], "w": [{"em": 6.0, "larg": 2.0, "alt": 2.5}]})
	# a mesinha e o telefone de brinquedo que toca de verdade
	caixa(Vector3(4.4, 0.014, 3.4), Vector3(37.0, 0.008, -0.1), pbr("terry_cloth", 0.9, Color("d8a848"), {"so_relevo": true}), false)
	modelo("f02_mesinha", Vector3(37.0, 0, 0.0), 0.0)
	modelo("f02_telefone_brinquedo", Vector3(37.0, 0.522, 0.0), 0.3, {"esc": 1.35, "colide": ""})
	modelo("f02_cadeirinha_2", Vector3(37.0, 0, -0.74), 0.0)
	_tel_som = som3d("tel_brinquedo", Vector3(37.0, 0.82, 0.0), -4.0, 22.0, true, true)
	if _tel_som != null:
		_tel_som.bus = &"SFX"
	_tel_area = interagir(Vector3(37.0, 0.72, 0.0), Vector3(0.9, 0.5, 0.9), "TELEFONE DE BRINQUEDO — ATENDER", _atender)
	# cartaz: como atender o telefone
	if ResourceLoader.exists("res://assets/fita02/tex/poster_telefone.png"):
		cartaz("res://assets/fita02/tex/poster_telefone.png", Vector3(40.4, 1.85, -5.84), 0.0, 1.15)
	interagir(Vector3(40.4, 1.6, -5.66), Vector3(1.0, 1.4, 0.4), "CARTAZ — LER", _ler_cartaz)
	# estantes de brinquedo e, em cima delas, os telefones calados
	modelo("f02_nichos", Vector3(43.56, 0, -2.9), -PI * 0.5)
	modelo("f02_nichos", Vector3(43.56, 0, 2.3), -PI * 0.5)
	modelo("f02_nichos", Vector3(33.2, 0, -5.56), 0.0)
	for k in 4:
		modelo("f02_telefone_brinquedo", Vector3(43.5, 1.23, [-3.7, -2.2, 1.6, 3.0][k]), -PI * 0.5 + 0.2 * sin(k * 2.0), {"esc": 1.1, "colide": ""})
	modelo("f02_urso", Vector3(32.6, 1.23, -5.55), 0.2, {"esc": 0.75, "colide": ""})
	modelo("f02_trenzinho", Vector3(33.9, 1.23, -5.5), 0.1, {"colide": ""})
	_desenho(5, Vector3(38.3, 1.74, -5.835), 0.0, -0.04)
	_desenho(1, Vector3(36.4, 1.80, -5.835), 0.0, 0.05)
	interagir(Vector3(38.3, 1.7, -5.66), Vector3(0.62, 0.60, 0.36), "DESENHO DO TELEFONE — OLHAR", _ver_desenho_tel)
	modelo("f02_cadeirinha_3", Vector3(41.8, 0, 4.6), 2.4)
	modelo("f02_cadeirinha_1", Vector3(31.0, 0, -3.4), 1.2)
	modelo("f02_bola_praia", Vector3(33.6, 0, 3.6), 0.3, {"colide": ""})
	modelo("f02_blocos", Vector3(39.3, 0.014, 3.2), 0.5, {"esc": 1.4, "colide": ""})
	modelo("wicker_basket_02", Vector3(31.2, 0, 4.7), 0.5, {"alt": 0.36})
	zona("a5", Vector3(37, 1.5, 0), Vector3(14, 4, 12), {"piso": "tile", "eco": [0.38, 0.7, 0.05, 0.6], "amb": "amb_patio", "amb_db": -24.0})


## Devolve true quando a porta PODE abrir (é o contrário de "trancada").
func _pode_abrir_a8() -> bool:
	return main.feito("ahoy") and main.feito("marca")


func _ler_cartaz() -> void:
	main.anotar("saudacao", "Cartaz do berçário: telefone tocou, atender é dizer AHOY HOY! (era assim que a tia Oribela atendia)")
	await main.ler("Como atender o telefone", "COMO ATENDER O TELEFONE\n\n1. Erga o fone devagarinho.\n2. Pergunte quem é.\n3. Se a voz for engraçada, responda do meu jeito de sempre:\n\n        AHOY HOY!\n\n4. Se a voz for MUITO engraçada, desligue.\n\n— Tia Oribela, sala 3", ["res://assets/fita02/tex/poster_telefone.png"], {"letra": "mao"})


func _ver_desenho_tel() -> void:
	main.anotar("desenho_tel", "Desenho na sala do telefone: um telefone vermelho com cara. “ele liga e fica respirando”.")
	await main.ler("Desenho a giz de cera", "Um telefone vermelho, com cara.\n\n“ele liga e fica respirando”.\n\nO telefone do desenho tem boca. É a única boca que eu vi nesses desenhos que não está sorrindo.", [UI + "pat_desenho_5.jpg"], {"letra": "mao"})


static func _limpo(t: String) -> String:
	var out := ""
	for ch in t.to_upper():
		if ch >= "A" and ch <= "Z":
			out += ch
	return out


func _atender() -> void:
	if main.trocando or main.capturando or _atendendo:
		return
	if main.feito("ahoy"):
		main.legenda("Já atendi. Ele não liga mais.")
		return
	_atendendo = true
	if _tel_som != null and is_instance_valid(_tel_som):
		_tel_som.stop()
	main.tocar("tel_atende", -8.0)
	await main.ligacao([
		["", "Alô? Oi?"],
		["voz", "Você não deveria estar aqui."],
		["voz", "Você não sente falta da sua mãe?"],
		["voz", "Eu sei que você preferia estar com ela agora."],
		["", "Peraí. Isso é gravação?"],
	], "voz")
	if _tel_som != null and is_instance_valid(_tel_som) and not main.feito("ahoy"):
		_tel_som.play()
	var r: String = await main.digitar("O telefone continua na linha. O que eu respondo?", "Como a tia Oribela atende (cartaz na parede / diário) — uma saudação só.", {"max": 24, "exemplo": "?"})
	if _limpo(r) == "AHOYHOY":
		main.marcar("ahoy")
		main.diario("501")
		if _tel_som != null and is_instance_valid(_tel_som):
			_tel_som.stop()
		Fita02Andar.prompt(_tel_area, "TELEFONE — MUDO", false)
		main.tocar("tel_desliga", -10.0)
		main.falas([
			["Ahoy hoy!", 1.6],
			["Pausa.", 1.0],
			["“Você não deveria estar aqui.” Pois é. Eu também acho.", 2.6],
			["Desligou. Quem ligou não era gente. Nem parece que tentou ser.", 3.0],
		])
	elif r == "":
		main.legenda("Deixei tocar. Ele não para.")
	else:
		main.falas([["Errado.", 1.2], ["Do outro lado, a mesma voz, a mesma frase, de novo.", 2.4]])
	_atendendo = false
	_atualizar_objetivo()


# ================================================================= a3 · Pátio do céu pintado
func _patio() -> void:
	var mp := pbr("plastered_wall_04", 3.4, Color("efe6cc"))
	var mf := pbr("terry_cloth", 0.7, Color("4f8a3a"), {"so_relevo": true})        # tapete de grama sintética
	var mb := pbr("blue_plaster_wall", 4.0, Color("d2e6ff"))
	var o := {"rodape": liso(Color("587d52"), 0.55), "alt_rodape": 0.3, "moldura": liso(Color("587d52"), 0.5)}
	piso(X0 - 0.3, Z0 - 0.3, X1 + 0.3, Z1 + 0.3, 0.0, mf, 0.4)
	for q: Array in [[Vector3(X0, 0, Z1), Vector3(X0, 0, Z0), 4.4, [{"em": 25.0, "larg": 2.6, "alt": 2.8}]], [Vector3(X0, 0, Z0), Vector3(X1, 0, Z0), 4.4, [{"em": 30.0, "larg": 2.0, "alt": 2.5}]],
			[Vector3(X1, 0, Z0), Vector3(X1, 0, Z1), 4.4, [{"em": 25.0, "larg": 2.0, "alt": 2.5}, {"em": 45.0, "larg": 3.0, "alt": 3.4}]], [Vector3(X1, 0, Z1), Vector3(X0, 0, Z1), 9.4, [{"em": 30.0, "larg": 2.4, "alt": 2.5}]]]:
		parede(q[0], q[1], q[2], 0.3, mp, q[3], o)
		var alto := H - float(q[2])                      # daqui para cima não projeta sombra no gramado
		var d: Vector3 = (q[1] as Vector3) - (q[0] as Vector3)
		caixa(Vector3(d.length() + 0.3, alto, 0.3), ((q[0] as Vector3) + (q[1] as Vector3)) * 0.5 + Vector3(0, float(q[2]) + alto * 0.5, 0), mp, true, Vector3(0, atan2(-d.z, d.x), 0), "alto")
	# as quatro paredes são um campo pintado que continua o céu do teto
	var mural := _pintura("pat_mural", "painted_plaster_wall", 3.2, 0.30)
	var u := 0.0
	for q: Array in [[Vector3(X0, 0, Z1), Vector3(X0, 0, Z0), [{"em": 25.0, "larg": 2.6, "alt": 2.8}]], [Vector3(X0, 0, Z0), Vector3(X1, 0, Z0), [{"em": 30.0, "larg": 2.0, "alt": 2.5}]],
			[Vector3(X1, 0, Z0), Vector3(X1, 0, Z1), [{"em": 25.0, "larg": 2.0, "alt": 2.5}, {"em": 45.0, "larg": 3.0, "alt": 3.4}]], [Vector3(X1, 0, Z1), Vector3(X0, 0, Z1), [{"em": 30.0, "larg": 2.4, "alt": 2.5}]]]:
		var c: float = (q[0] as Vector3).distance_to(q[1])
		_painel(q[0], q[1], _recortes(c, 0.0, H, q[2], 60.0, H, u, 0.04), mural, 0.160)
		u += c / 60.0
	# o céu: placas de compensado de 2 m, pintadas a rolo
	var ceu := PlaneMesh.new()
	ceu.size = Vector2(60.0, 50.0)
	var ceu_m := _pintura("pat_ceu", "plywood", 2.0, 0.42, 0.6)
	ceu_m.set_shader_parameter("furo", Vector3(8.75, -10.9, 2.0))
	malha(ceu, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, H - 0.03, 0)), ceu_m).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# grama sintética (curta, rígida, quase sem vento)
	turfa(X0 + 0.15, Z0 + 0.15, X1 - 0.15, Z1 - 0.15, 0.0, {"some": 8.0, "fora": [Rect2(-29.8, -1.12, 59.6, 2.24), Rect2(-1.12, -24.9, 2.24, 49.8)],
		"gasto": [[Vector2(-28.6, 0), 3.0, 0.7], [Vector2(28.6, 0), 2.8, 0.7], [Vector2(0, -23.6), 2.8, 0.7], [Vector2(0, 23.6), 2.8, 0.7], [Vector2(-15.5, 7.4), 3.6, 0.55], [Vector2(-22.0, 15.5), 2.4, 0.75],
			[Vector2(-9.0, 17.0), 2.2, 0.6], [Vector2(-20.5, -10.5), 2.6, 0.5], [Vector2(18.5, 17.0), 2.9, 0.6], [Vector2(21.0, -13.6), 2.2, 0.65], [Vector2(11.4, 16.6), 1.1, 0.8], [Vector2(14.0, 14.0), 1.1, 0.8],
			[Vector2(10.0, -7.6), 2.8, 0.7], [Vector2(5.0, -4.0), 1.8, 0.45], [Vector2(27.6, 20.0), 1.8, 0.35]]})
	# caminho de borracha
	var borracha := pbr("running_track", 1.6, Color("b0563c"), {"so_relevo": true})
	caixa(Vector3(59.0, 0.03, 2.2), Vector3(0, 0.016, 0.0), borracha, false)
	for z: float in [-13.0, 13.0]:
		caixa(Vector3(2.2, 0.03, 23.8), Vector3(0, 0.016, z), borracha, false)
	# portas do pátio
	_porta(Vector3(0, 0, Z0), "x", 2.0, {"nome": "DEPÓSITO", "larg": 2.0, "alt": 2.5, "liso": true, "mat": pbr("plywood", 1.2, Color("3f7fb8"), {"so_relevo": true})})
	_porta(Vector3(X1, 0, 0), "z", 2.0, {"nome": "BRINQUEDOS", "larg": 2.0, "alt": 2.5, "liso": true, "mat": pbr("plywood", 1.2, Color("e0a82c"), {"so_relevo": true})})
	_porta(Vector3(0, 0, Z1), "x", 2.4, {"nome": "BRINQUEDÃO", "larg": 2.4, "alt": 2.5, "liso": true, "abre": -1, "mat": pbr("plywood", 1.2, Color("c8503c"), {"so_relevo": true})})
	# portão do jardim, no canto leste
	modelo("large_iron_gate", Vector3(X1, 0, 20.0), -PI * 0.5, {"alt": 3.3})
	interagir(Vector3(X1 - 0.5, 1.4, 20.0), Vector3(0.6, 2.4, 2.8), "PORTÃO DO JARDIM — EMPURRAR", func() -> void:
		if main.feito("melodia"):
			main.descer_para("k", "patio", 0.8, 1.4)
			return
		main.tocar("trancado", -10.0)
		main.legenda("Trancado. Do outro lado tem cheiro de terra molhada e de flor. Depois eu vejo."))
	ponto("portao", Vector3(27.0, 0.05, 20.0), PI * 0.5)
	if ResourceLoader.exists(UI + "pat_jardim.jpg"):
		var qg := QuadMesh.new()                         # do outro lado da grade, o jardim (foto do próprio jogo), no escuro
		qg.size = Vector2(5.0, 3.9)
		var mg := (imagem(UI + "pat_jardim.jpg") as StandardMaterial3D).duplicate() as StandardMaterial3D
		mg.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mg.albedo_color = Color(0.40, 0.44, 0.46)
		malha(qg, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X1 + 0.9, 1.75, 20.0)), mg).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# o sol de compensado com cara, pendurado, e as lâmpadas em volta dele
	var em_sol := Vector3(0, 14.7, 1.0)
	_sol_cara = (imagem("res://assets/fita02/ui/gin_sol.png", 0.0, true) as StandardMaterial3D).duplicate() as StandardMaterial3D
	_sol_cara.emission_enabled = true
	_sol_cara.emission_texture = _sol_cara.albedo_texture
	_sol_cara.emission_energy_multiplier = 0.0
	var qs := QuadMesh.new()
	qs.size = Vector2(7.0, 7.0)
	malha(qs, Transform3D(Basis(Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN), em_sol), _sol_cara).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var disco := CylinderMesh.new()
	disco.top_radius = 1.98
	disco.bottom_radius = 1.98
	disco.height = 0.10
	malha(disco, Transform3D(Basis.IDENTITY, em_sol + Vector3(0, 0.06, 0)), pbr("plywood", 1.2, Color("c89a3c"))).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 26:
		var a := k * TAU / 26.0
		var b := em_sol + Vector3(cos(a) * 2.02, -0.04, sin(a) * 2.02)
		esfera(Vector3.ONE * 0.085, b, liso(Color("fff0c0"), 0.4, 0.0, 5.0), false, Vector3.ZERO, "luz_sol")
		esfera(Vector3.ONE * 0.083, b, liso(Color("a89a78"), 0.3), false)
		if k % 9 == 0:
			cilindro(0.012, 1.25, em_sol + Vector3(cos(a) * 1.7, 0.62, sin(a) * 1.7), liso(Color("d8d4c8"), 0.6), false)
	# a luz do dia que ele dá: sombra de sol de verdade embaixo de um céu de tábua
	_sol = DirectionalLight3D.new()
	_sol.rotation = Vector3(deg_to_rad(-55.0), deg_to_rad(-142.0), 0)          # vem do noroeste: do lado sul fica a sala alta
	_sol.light_color = Color("fff0d2")
	_sol.light_energy = 1.35
	_sol.shadow_enabled = true
	_sol.directional_shadow_max_distance = 70.0
	_sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	_sol.shadow_blur = 1.5
	_sol.visible = false
	add_child(_sol)
	_luz_sol.append(_sol)
	for k in 4:
		var l := luz(Vector3([-17.0, 17.0, -17.0, 17.0][k], 10.5, [-13.0, -13.0, 13.0, 13.0][k]), Color("dfeaff"), 1.5, 30.0)
		l.visible = false
		_luz_sol.append(l)
	# nuvens de isopor penduradas por cabo de aço
	for q: Array in [[-20.0, 12.4, -13.0, 1.5], [-10.0, 13.4, 9.0, 1.3], [7.5, 13.0, -21.0, 1.2], [21.0, 11.8, -7.0, 1.6], [-23.0, 13.0, 13.0, 1.4], [15.0, 13.5, 13.0, 1.5], [3.5, 12.2, 19.0, 1.1], [-6.5, 13.8, -9.0, 1.0], [25.0, 13.0, 19.0, 1.2]]:
		var n := int(absf(q[0])) % 3 + 1
		var giro := float(q[0]) * 0.37
		var nv := modelo("f02_nuvem_%d" % n, Vector3(q[0], q[1], q[2]), giro, {"bruto": true, "colide": "", "esc": q[3]})
		for mi: MeshInstance3D in nv.find_children("*", "MeshInstance3D", true, false):
			var mt := (mi.mesh.surface_get_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
			mt.emission_enabled = true
			mt.emission = Color("e8eef4")
			mt.emission_energy_multiplier = 0.0
			mi.material_override = mt
			_isopor.append(mt)
		for k: float in [-0.5, 0.5]:
			var alto := H - float(q[1])
			cilindro(0.008, alto, Vector3(q[0], float(q[1]) + alto * 0.5, q[2]) + Basis(Vector3.UP, giro) * Vector3(k * float(q[3]), 0, 0), liso(Color("c8ccd0"), 0.4, 0.5), false)
	# luz de emergência: placa de saída verde e luar azulado
	caixa(Vector3(0.06, 0.2, 0.6), Vector3(X0 + 0.22, 2.98, 0.0), liso(Color("4dff8a"), 0.4, 0.0, 4.0), false)
	_pe(self, _cubo(), _tm(Basis(Vector3.UP, PI * 0.5), Vector3(X0 + 0.3, 3.0, 0.0), Vector3(0.9, 0.3, 0.02)), liso(Color("0d3a1e"), 0.5))
	placa("SAÍDA", Vector3(X0 + 0.33, 2.97, 0.0), PI * 0.5, 0.16, Color("8affb0"), "Oswald", 2.2)
	_luz_emerg.append(luz(Vector3(X0 + 0.7, 2.9, 0.0), Color("58ff8e"), 0.9, 8.0))
	for k in 3:
		_luz_emerg.append(luz(Vector3(-14.0 + k * 14.0, 10.5, -6.0 + k * 6.0), Color("6f8ec4"), 0.8, 46.0))
	# refletores de emergência (luz fraca amarelada nos cantos, como num ginásio sem energia)
	for k in 4:
		var p := Vector3([-23.0, 23.0, -23.0, 23.0][k], 8.4, [-19.0, -19.0, 19.0, 19.0][k])
		caixa(Vector3(0.5, 0.16, 0.3), p + Vector3(0, 0.25, 0), liso(Color("2a2a2c"), 0.5, 0.4), false)
		caixa(Vector3(0.4, 0.1, 0.04), p + Vector3(0, 0.22, 0.16 if p.z < 0 else -0.16), liso(Color("ffc78a"), 0.4, 0.0, 3.0), false)
		_luz_emerg.append(luz(p + Vector3(0, -0.1, 0), Color("ffc78a"), 2.4, 26.0, k < 2))
	# o parquinho
	var em_b := Vector3(-15.5, 0, 7.4)
	modelo("f02_balanco", em_b, 0.0, {"bruto": true, "colide": "malha"})
	for k: float in [-0.71, 0.71]:
		_assentos.append(modelo("f02_assento", em_b + Vector3(k, 2.352, 0), 0.0, {"bruto": true, "colide": ""}))
	caixa(Vector3(4.6, 0.03, 3.6), em_b + Vector3(0, 0.02, 0), pbr("rubber_tiles", 1.0, Color("3f7fa8"), {"so_relevo": true}), false)
	modelo("f02_gangorra", Vector3(-9.0, 0.12, 17.0), 0.5, {"bruto": true, "colide": "malha"})
	modelo("f02_gira", Vector3(-22.0, 0, 15.5), 0.3, {"bruto": true, "colide": "malha"})
	modelo("f02_trepa", Vector3(-20.5, 0, -10.5), 0.2, {"bruto": true, "colide": "malha"})
	modelo("f02_areia", Vector3(18.5, 0, 17.0), 0.35, {"bruto": true, "colide": "malha"})
	modelo("f02_casinha", Vector3(21.5, 0.04, -14.5), -0.75, {"bruto": true, "colide": "malha"})
	modelo("f02_mola_1", Vector3(11.4, 0, 16.6), -2.3, {"bruto": true, "colide": "malha"})
	modelo("f02_mola_2", Vector3(14.0, 0, 14.0), -2.0, {"bruto": true, "colide": "malha"})
	modelo("f02_bola_praia", Vector3(-11.8, 0, 3.6), 0.9, {"colide": ""})
	modelo("f02_urso", Vector3(20.3, 0, -12.6), -0.6, {"esc": 0.9, "colide": ""})
	for q: Array in [[-26.6, -22.6, 0.25, 1, 3.8], [-19.0, -23.2, 0.05, 2, 4.4], [-12.6, -22.8, -0.1, 3, 3.6], [15.0, -23.0, 0.1, 3, 4.2], [20.6, -23.3, 0.0, 1, 4.6], [26.6, -22.4, -0.3, 2, 3.4],
			[-26.6, 22.6, PI - 0.25, 2, 3.8], [-17.0, 23.2, PI, 1, 4.4], [-11.5, 22.8, PI + 0.1, 3, 3.6], [7.0, 22.9, PI - 0.05, 2, 4.0], [13.0, 23.3, PI + 0.05, 1, 4.6],
			[-28.0, -16.0, PI * 0.5, 3, 4.0], [-28.2, -8.5, PI * 0.5 + 0.1, 1, 4.4], [-28.0, 10.0, PI * 0.5, 2, 3.8], [28.2, -16.5, -PI * 0.5, 2, 4.2], [28.0, -8.0, -PI * 0.5 - 0.1, 3, 3.6], [28.2, 9.0, -PI * 0.5, 1, 4.2]]:
		_arvore_pano(Vector3(q[0], 0, q[1]), q[2], q[3], q[4])
	for a: Vector3 in [Vector3(-29.8, 7.2, -9.0), Vector3(29.8, 7.6, 3.0), Vector3(-8.0, 7.6, 24.8), Vector3(29.8, 8.2, -20.0)]:
		_bandeirinhas(Vector3(10.0 + signf(a.x - 10.0) * 2.4, 11.9, -12.0 + signf(a.z + 12.0) * 2.4), a, 2.4)
	for q: Array in [[-24.0, 20.6], [-5.0, 21.6], [20.6, 21.8]]:
		modelo("painted_wooden_bench", Vector3(q[0], 0, q[1]), PI, {"alt": 0.45})
	modelo("metal_trash_can", Vector3(-27.5, 0, 5.0), 0.0, {"alt": 0.8})
	modelo("metal_trash_can", Vector3(27.0, 0, -4.6), 1.0, {"alt": 0.8})
	modelo("WetFloorSign_01", Vector3(-3.4, 0, -8.4), 0.6, {"alt": 0.62})
	for k in 4:
		modelo("planter_box_01", Vector3([-23.0, -6.0, 6.4, 24.0][k], 0, -23.6), 0.0, {"alt": 0.72})
	modelo("football", Vector3(-8.4, 0, 3.2), 0.9, {"colide": ""})
	# a foto do álbum: o céu inteiro aceso
	alvo_foto("foto_patio", Vector3(0.0, 15.35, 0.0), 36.0, func() -> bool: return main.marcado("luz_patio"), _foto_patio_feita, true)
	# o Magrelo no pátio (o susto do céu aceso)
	_magrelo = Fita02Ameaca.new()
	_magrelo.montar(self, "cri_magrelo", Vector3(4.6, 0.05, 6.4), PI, 2.35)
	_magrelo.ativa = false
	_magrelo.visible = false
	zona("a3", Vector3(0, 6, 0), Vector3(60, 12, 50), {"piso": "grass", "eco": [0.75, 0.45, 0.22, 0.9], "amb": "amb_patio", "amb_db": -15.0})


# ================================================================= a9 · Torre do parquinho e o alçapão no céu
func _torre() -> void:
	var cx := 10.0
	var cz := -12.0
	var m_post := liso(Color("c4a02e"), 0.5, 0.25)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			cilindro(0.1, 15.7, Vector3(cx + sx * 2.4, 7.85, cz + sz * 2.4), m_post)
	for k in 6:
		var y := 2.4 + k * 2.4
		for s: float in [-1.0, 1.0]:
			caixa(Vector3(4.8, 0.09, 0.09), Vector3(cx, y, cz + s * 2.4), liso(Color("b04a3a"), 0.5, 0.2), false)
			caixa(Vector3(0.09, 0.09, 4.8), Vector3(cx + s * 2.4, y, cz), liso(Color("b04a3a"), 0.5, 0.2), false)
	escada_caracol(Vector3(cx, 0, cz), 2.2, 13.8, 3.75, liso(Color("b8863a"), 0.6, 0.1), 0.3, 0.0)
	# painéis com janela de nuvem em volta da torre (a face sul fica aberta embaixo: é a entrada)
	var paineis := [[], [], []]
	for k in 6:
		for f in 4:
			var ang := f * PI * 0.5
			var n := Vector3(sin(ang), 0, cos(ang))
			for l: float in [-1.0, 1.0]:
				if (k == 0 and f == 0) or (k == 5 and f == 1):
					continue
				var em := Vector3(cx, k * 2.4 + 0.62, cz) + n * 2.42 + Vector3(n.z, 0, -n.x) * l * 1.13
				(paineis[(k + f + int(l > 0.0)) % 3] as Array).append(Transform3D(Basis(Vector3.UP, ang), em))
	for k in 3:
		var ts: Array[Transform3D] = []
		ts.assign(paineis[k])
		espalhar("f02_painel_%d" % (k + 1), ts, {"bruto": true, "colide": ""})
	for f in 4:
		if f != 0:
			var ang := f * PI * 0.5
			bloqueio(Vector3(4.8, 1.15, 0.08), Vector3(cx, 0.6, cz) + Vector3(sin(ang), 0, cos(ang)) * 2.42, Vector3(0, ang, 0))
	# patamar ao sul do ponto onde o caracol chega (oeste, z=-12): degrau final e o piso iguais
	var px := 8.75
	var pz := cz + 1.1
	var m_deck := liso(Color("8a6a4a"), 0.7)
	caixa(Vector3(2.6, 0.12, 2.0), Vector3(px, 13.74, pz), m_deck, true)
	var m_guarda := liso(Color("c4a02e"), 0.5, 0.25)
	guarda(Vector3(px - 1.3, 13.8, pz - 1.0), Vector3(px - 1.3, 13.8, pz + 1.0), m_guarda)
	guarda(Vector3(px - 1.3, 13.8, pz + 1.0), Vector3(px + 1.3, 13.8, pz + 1.0), m_guarda)
	guarda(Vector3(px + 1.3, 13.8, pz + 1.0), Vector3(px + 1.3, 13.8, pz - 1.0), m_guarda)
	# tobogã espiral (tubo amarelo) descendo da torre
	var m_tob := liso(Color("e8b62e"), 0.3, 0.0)
	var pts := PackedVector3Array()
	for i in 60:
		var t := i / 59.0
		var a := t * 3.25 * TAU
		var y := lerpf(13.35, 0.9, t)
		var r := lerpf(2.3, 4.4, smoothstep(0.0, 0.10, t))
		pts.append(Vector3(cx + cos(a) * r, y, cz + sin(a) * r))
	pts.append(Vector3(cx, 0.75, -6.8))
	pts.append(Vector3(cx, 0.62, -3.6))
	tubo(pts, 0.55, m_tob, true, true, 18)
	for i in range(6, 60, 4):                       # cintas nas emendas do tobogã
		var d := (pts[mini(i + 1, 61)] - pts[i - 1]).normalized()
		var aro := TorusMesh.new()
		aro.inner_radius = 0.545
		aro.outer_radius = 0.60
		aro.rings = 28
		aro.ring_segments = 8
		malha(aro, Transform3D(Basis(Quaternion(Vector3.UP, d)), pts[i]), liso(Color("c8402e"), 0.35))
	for i in [14, 27, 40, 52]:                      # e os braços que o prendem na torre
		var p: Vector3 = pts[i]
		var c := Vector3(cx, p.y, cz)
		fio(c + (p - c).normalized() * 2.5, p, 0.0, 0.05, m_post)
	# o alçapão no céu pintado, sobre o patamar
	var hx := px
	var hz := pz
	# o céu tem um buraco redondo em cima da torre: uma claraboia com o alçapão no fundo e as dez molduras em volta
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 56:
		for q: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
			var a := TAU * (k + q.x) / 56.0
			var d := Vector3(cos(a), 0, sin(a))
			st.set_normal(-d)
			st.set_uv(Vector2((k + q.x) / 56.0 * 0.215, 0.42 - q.y * 0.026))
			st.add_vertex(Vector3(hx, H - 0.05 if q.y == 0 else 17.32, hz) + d * 2.03)
	st.generate_tangents()
	malha(st.commit(), Transform3D.IDENTITY, _pintura("pat_ceu", "plywood", 1.2, 0.30, 0.6)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var beira := TorusMesh.new()
	beira.inner_radius = 1.96
	beira.outer_radius = 2.12
	beira.rings = 64
	malha(beira, Transform3D(Basis.IDENTITY, Vector3(hx, H - 0.04, hz)), pbr("wood_floor", 0.8, Color("a88658")))
	modelo("f02_alcapao_aro", Vector3(hx, 17.30, hz), 0.0, {"bruto": true, "colide": ""})
	_tampa = modelo("f02_alcapao_tampa", Vector3(hx, 17.29, hz), 0.0, {"bruto": true, "colide": ""})
	luz(Vector3(hx, 16.1, hz + 0.3), Color("ffe6bc"), 1.3, 3.8)
	# o que vaza em volta da tampa: luz de fora, fria, escorrendo pela torre. É o que se vê da entrada, com o pátio apagado
	foco(Vector3(hx, 16.6, hz), Vector3(hx, 0.0, hz), Color("bcd6ff"), 13.0, 21.0, 33.0, false)
	_alcapao = interagir(Vector3(hx, 16.5, hz), Vector3(1.7, 1.5, 1.7), "ALÇAPÃO — ABRIR", _abrir_alcapao)
	zona("a9", Vector3(px, 13.8, pz), Vector3(3.4, 2.0, 3.2), {"piso": "wood", "eco": [0.25, 0.8, 0.02, 0.4], "amb": "amb_patio", "amb_db": -22.0})


func _faltam_fotos() -> Array:
	var f := []
	for id: Variant in main.fotos_do_album():
		if not main.save.d["album"].has(str(id)):
			f.append(id)
	return f


func _desenhar_frames() -> void:
	if _frames != null and is_instance_valid(_frames):
		_frames.queue_free()
	_frames = Node3D.new()
	add_child(_frames)
	_molduras.clear()
	var i := 0
	for id: Variant in main.fotos_do_album():
		var a := TAU * i / 10.0
		var u := Vector3(cos(a), 0, -sin(a))                 # para fora; o alto da foto aponta para o centro
		var lado := u.cross(Vector3.UP)
		var p := Vector3(8.75, 17.234, -10.9) + u * 1.5
		var arq := str(main.save.d["album"].get(str(id), ""))
		var tx: Texture2D = Fita02Caderno.foto_do_album(arq) if arq != "" else null
		var corte := Vector2(1.0, 1.0)
		if tx != null:
			corte.x = minf(1.0, 1.19 * tx.get_height() / maxf(1.0, tx.get_width()))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 36:
			for q: Vector2 in [Vector2.ZERO, Vector2.from_angle(TAU * k / 36.0), Vector2.from_angle(TAU * (k + 1) / 36.0)]:
				st.set_normal(Vector3.DOWN)
				st.set_uv(Vector2(0.5 + q.x * 0.5 * corte.x, 0.5 - q.y * 0.5 * corte.y))
				st.add_vertex(p + lado * q.x * 0.203 - u * q.y * 0.173)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		if tx != null:
			m.albedo_texture = tx
			m.albedo_color = Color(0.86, 0.84, 0.80)
		else:
			m.albedo_color = Color("16202a")
		_pe(_frames, st.commit(), Transform3D.IDENTITY, m)
		_molduras.append(m)
		i += 1


func _abrir_alcapao() -> void:
	if main.trocando or main.capturando or _abrindo:
		return
	var faltam := _faltam_fotos()
	if not faltam.is_empty():
		main.tocar("trancado", -10.0)
		main.legenda("O alçapão não cede. Ainda faltam %d fotos no álbum do Carlito." % faltam.size())
		return
	if not main.tem("melodia"):
		main.tocar("trancado", -10.0)
		main.legenda("As dez molduras estão cheias. Mas a tranca é uma canção que ainda não voltou pra mim.")
		return
	# a tranca é a canção: ela cantarola, e as dez fotos acendem uma a uma
	_abrindo = true
	Fita02Andar.prompt(_alcapao, "", false)
	main.objetivo("")
	main.gravar()
	var rapido: bool = main.pressa
	var cx := som3d("caixinha_dorme", Vector3(8.75, 15.4, -10.9), -7.0, 26.0, false, false)
	cx.play()
	main.falas([["Devagar. Como quem nina.", 2.6]])
	for m in _molduras:
		await main.esperar(0.05 if rapido else 1.05)
		if not is_inside_tree() or main.andar != self:
			return
		m.albedo_color = Color(1.9, 1.75, 1.45)
		main.tocar("passo_ok", -20.0, 0.8 + 0.06 * _molduras.find(m))
	await main.esperar(0.05 if rapido else 1.2)
	if not is_inside_tree() or main.andar != self:
		return
	main.tocar("grade_abre", -6.0, 0.8)
	var ceu := MeshInstance3D.new()                          # o buraco: azul que ninguém pintou
	var disco := CylinderMesh.new()
	disco.top_radius = 0.69
	disco.bottom_radius = 0.69
	disco.height = 0.01
	ceu.mesh = disco
	ceu.material_override = liso(Color("bfe0ff"), 1.0, 0.0, 3.2)
	ceu.position = Vector3(8.75, 17.275, -10.9)
	add_child(ceu)
	create_tween().tween_property(_tampa, "position:y", _tampa.position.y + 0.6, 0.05 if rapido else 1.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	var raio := foco(Vector3(8.75, 17.1, -10.9), Vector3(8.75, 0, -10.9), Color("e6f2ff"), 24.0, 11.0, 30.0, true)
	raio.light_energy = 0.0
	create_tween().tween_property(raio, "light_energy", 24.0, 0.05 if rapido else 1.6)
	main.tocar("vento_alcapao", -3.0)
	main.falas([["Vento.", 1.4], ["Vento DE VERDADE.", 2.0]])
	await main.esperar(0.1 if rapido else 3.4)
	if not is_inside_tree() or main.andar != self:
		return
	main.descer_para("l", "inicio", 1.6, 2.4, "A tinta azul se abre por dentro.")


## A volta: ela saiu pelo jardim e empurrou o portão que estava trancado no começo.
## As flores passaram por baixo dele e fazem um rastro até a torre.
func _volta() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 1111
	var rota := [Vector3(29.0, 0, 20.0), Vector3(21.0, 0, 15.6), Vector3(12.6, 0, 7.0), Vector3(3.6, 0, -1.6), Vector3(3.0, 0, -7.4), Vector3(9.0, 0, -8.6)]
	var brancas: Array[Vector3] = []
	var rubras: Array[Vector3] = []
	for i in rota.size() - 1:
		var a: Vector3 = rota[i]
		var b: Vector3 = rota[i + 1]
		var lado := (b - a).normalized().cross(Vector3.UP)
		var n := int(a.distance_to(b) * (15.0 - i * 2.0))
		for k in n:
			var s := -1.0 if k % 2 else 1.0
			var p := a.lerp(b, (k + g.randf()) / n) + lado * s * g.randf_range(0.75, 2.3 - i * 0.22)
			(brancas if g.randf() < 0.62 else rubras).append(p)
	flores("margarida", brancas, [Color("f6f2e4"), Color("fffaf0"), Color("f4c8d8")], {"longe": 70.0, "sombra": true})
	flores("papoula", rubras, [Color("e8483c"), Color("f2a03a"), Color("ec8ab0")], {"longe": 70.0, "sombra": true})
	flores("dedaleira", no_ret(27.4, 14.0, 29.5, 17.6, 1.7) + no_ret(27.4, 22.4, 29.5, 24.6, 1.7), [Color("d868a8"), Color("f0b0d4"), Color("f8f0f4")], {"longe": 70.0, "sombra": true})
	hera(Vector3(X1 - 0.17, 0, 15.6), -PI * 0.5, Vector2(5.2, 7.0), {"cor": Color("2f5220"), "cor2": Color("86a848"), "flor": Color("f0a8c8"), "flores": 0.18, "dens": 18.0})
	hera(Vector3(X1 - 0.17, 0, 23.2), -PI * 0.5, Vector2(3.4, 6.0), {"cor": Color("2f5220"), "cor2": Color("86a848"), "flor": Color("f0a8c8"), "flores": 0.18, "dens": 18.0})
	# o Magrelo, no pé da torre. Não fala. Pela primeira vez aponta para o lugar certo.
	_magrelo.global_position = Vector3(5.4, 0.05, -10.6)
	_magrelo.rotation.y = atan2(10.0 - 5.4, -12.0 + 10.6)
	_magrelo.ativa = false
	_magrelo.visible = true
	_magrelo.animar("aponta", 0.0)
	if _magrelo.anim != null:
		_magrelo.anim.seek(1.6, true)
	if main.marcado("voltou_patio"):
		return
	main.marcar("voltou_patio")
	main.falas([["Sol de tinta. Escorregador. A cadeirinha onde eu achei a câmera.", 3.4], ["É o pátio. Dez andares e eu dei a VOLTA.", 3.0], ["…E as flores vieram junto.", 2.4]])
	main.anotar("voltou_patio", "O portão do Jardim dá no pátio do começo. As flores passaram por baixo dele e vão até a torre. O alçapão no céu está lá em cima.")


func _ver_magrelo() -> void:
	if not main.feito("melodia") or main.marcado("magrelo_fim") or _magrelo == null:
		return
	if main.player.global_position.distance_to(_magrelo.global_position) < 7.5:
		main.marcar("magrelo_fim")
		main.falas([["Você. Você me mandou pro lado errado o dia INTEIRO.", 3.0], ["…Agora tá certo, né? É pra cima.", 2.6], ["Tchau, moço que não é o Carlito.", 2.6]])


# ================================================================= a7 · Túneis do brinquedão
class Magrelo7 extends Fita02Ameaca:
	var vaiveis: Array[Vector3] = []
	var i := 0
	var pausa := 0.0
	var dito := 0

	func agir(delta: float) -> void:
		if vaiveis.is_empty():
			return
		if pausa > 0.0:
			pausa -= delta
			parar(delta)
			olhar_para(main.player.global_position, delta, 2.4)
			return
		animar("andar", 1.15)
		if ir_ate(vaiveis[i], 0.75, delta, 0.35):
			i = (i + 1) % vaiveis.size()
			pausa = 2.6 if i == 0 else 0.35
			animar("parado")
			if i == 0 and dito < 3:
				dito += 1
				falar("magrelo_%d" % dito, -3.0)


var _magrelo7: Magrelo7


func _tuneis() -> void:
	var mp := pbr("painted_plaster_wall", 3.0, Color("c9dce6"))
	var mf := pbr("running_track", 2.2, Color("e6d2bc"))
	var mt := pbr("concrete_panels", 3.2, Color("6a7078"))
	_quarto(-13, 25, 13, 45, 9.0, mp, {"piso": mf, "teto": mt, "rodape": liso(Color("3a6a8a"), 0.55), "alt_rodape": 0.25}, {}, "n")
	for k in 3:
		var em := Vector3(-8.0 + k * 8.0, 7.6, 35.0)
		cilindro(0.015, 1.4, em + Vector3(0, 0.7, 0), liso(Color("222222"), 0.6), false)
		cilindro(0.26, 0.14, em, liso(Color("2a2e33"), 0.5, 0.3), false, Vector3.ZERO, 0.1)
		caixa(Vector3(0.3, 0.05, 0.3), em + Vector3(0, -0.09, 0), liso(Color("ffe6b0"), 0.4, 0.0, 3.0), false)
		_luz_sala.append([luz(em + Vector3(0, -0.3, 0), Color("ffe6c0"), 3.2, 16.0, k == 1), 3.2])
	# os túneis: arco de plástico sobre o chão (yc = 1.02, raio 1.05)
	var yc := 1.02
	var m_am := liso_duplo(Color("e8b62e"), 0.32)
	var m_az := liso_duplo(Color("2f7fc4"), 0.32)
	var m_vm := liso_duplo(Color("c8402e"), 0.32)
	var a_pts := PackedVector3Array()
	for p: Vector2 in [Vector2(0, 26.9), Vector2(0, 29.2), Vector2(0.3, 31.0), Vector2(1.6, 32.3), Vector2(4.2, 33.1), Vector2(8.5, 33.3)]:
		a_pts.append(Vector3(p.x, yc, p.y))
	tubo(a_pts, 1.05, m_am, true, true, 36)
	var b_pts := PackedVector3Array()
	for p: Vector2 in [Vector2(8.5, 33.3), Vector2(10.0, 34.6), Vector2(10.2, 37.0), Vector2(10.2, 39.4), Vector2(9.2, 41.0), Vector2(7.2, 41.6), Vector2(5.2, 41.6)]:
		b_pts.append(Vector3(p.x, yc, p.y))
	tubo(b_pts, 1.05, m_az, true, true, 36)
	# túnel vermelho em duas partes, com uma janela de acrílico no meio (é por ela que se vê o Magrelo)
	tubo(PackedVector3Array([Vector3(5.2, yc, 41.6), Vector3(3.05, yc, 41.6)]), 1.05, m_vm, true, false, 36)
	tubo(PackedVector3Array([Vector3(1.4, yc, 41.6), Vector3(-1.0, yc, 41.6), Vector3(-4.5, yc, 41.6), Vector3(-6.6, yc, 41.6)]), 1.05, m_vm, true, true, 36)
	# a janela é um cilindro aberto (sem tampas): vidro fino, colide dos dois lados
	tubo(PackedVector3Array([Vector3(1.4, yc, 41.6), Vector3(3.05, yc, 41.6)]), 1.0, _vidro_tunel(), true, false, 36)
	for xx: float in [1.4, 3.05]:
		var aro := PackedVector3Array()
		for i in 21:
			var a := TAU * i / 20.0
			aro.append(Vector3(xx, yc + sin(a) * 1.07, 41.6 + cos(a) * 1.07))
		tubo(aro, 0.06, m_am, false, true, 8)
	for q: Array in [[a_pts, m_am], [b_pts, m_az]]:              # flanges nas emendas
		var pp: PackedVector3Array = q[0]
		for i in range(1, pp.size()):
			var d := (pp[mini(i + 1, pp.size() - 1)] - pp[i - 1]).normalized()
			_flange(pp[i], d, q[1])
	for x: float in [5.2, -0.8, -3.0, -5.2]:
		_flange(Vector3(x, yc, 41.6), Vector3.RIGHT, m_vm)
	_brinquedao()
	# parede do fundo do túnel vermelho
	cilindro(1.07, 0.08, Vector3(-6.62, yc, 41.6), m_vm, false, Vector3(0, 0, PI * 0.5))
	# a marca de giz que só a foto vê, na parede do fundo
	marca(Vector3(-6.57, 1.28, 41.6), PI * 0.5, "para_b", 0.95)
	alvo_foto("marca", Vector3(-6.57, 1.28, 41.6), 9.0, Callable(), _marca_feita)
	# luz dentro dos túneis
	luz(Vector3(-8.5, 1.5, 41.5), Color("ffd9b0"), 1.1, 9.0)
	luz(Vector3(6.0, 1.6, 36.0), Color("ffd9b0"), 0.9, 8.0)
	luz(Vector3(1.5, 1.6, 30.5), Color("ffd9b0"), 0.9, 8.0)
	# piscina de bolinhas a oeste
	var bp := Vector3(-7.5, 0, 29.0)
	for k in 4:
		var s: Vector3 = [Vector3(3.0, 0.4, 0.08), Vector3(3.0, 0.4, 0.08), Vector3(0.08, 0.4, 3.0), Vector3(0.08, 0.4, 3.0)][k]
		var p: Vector3 = bp + [Vector3(0, 0.2, -1.5), Vector3(0, 0.2, 1.5), Vector3(-1.5, 0.2, 0), Vector3(1.5, 0.2, 0)][k]
		caixa(s, p, liso(Color("4a7fc4"), 0.45), true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for cor: Color in [Color("e04a5a"), Color("e8c23a"), Color("3f9a6a"), Color("3f6fc0")]:
		var ts: Array[Transform3D] = []
		for k in 60:
			var bx := rng.randf_range(-1.3, 1.3)
			var bz := rng.randf_range(-1.3, 1.3)
			ts.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.055, 0.055, 0.055)), bp + Vector3(bx, 0.09 + rng.randf_range(0.0, 0.2), bz)))
		repetir(_esf(), ts, liso(cor, 0.5))
	#tapete de espuma colorido
	for k in 4:
		caixa(Vector3(1.0, 0.02, 1.0), Vector3(-10.0 + k * 1.0, 0.011, 26.6), liso([Color("c8483c"), Color("e0b33a"), Color("4f8fc0"), Color("5aa469")][k], 0.85), false)
	# o Magrelo passa do lado de fora dos túneis, atrás dos tubos
	_magrelo7 = Magrelo7.new()
	_magrelo7.montar(self, "cri_magrelo", Vector3(2.2, 0.05, 39.4), PI, 2.35)
	_magrelo7.vaiveis = [Vector3(2.2, 0.05, 39.4), Vector3(5.2, 0.05, 38.6), Vector3(8.0, 0.05, 37.3), Vector3(8.4, 0.05, 35.4)]
	zona("a7", Vector3(0, 3, 35), Vector3(26, 9, 20), {"piso": "carpet", "eco": [0.45, 0.6, 0.06, 0.8], "amb": "amb_patio", "amb_db": -22.0})
	ponto("a7", Vector3(0, 0.05, 26.2), PI)


func _flange(em: Vector3, d: Vector3, m: Material) -> void:
	var t := TorusMesh.new()
	t.inner_radius = 1.03
	t.outer_radius = 1.13
	t.rings = 40
	t.ring_segments = 8
	malha(t, Transform3D(Basis(Quaternion(Vector3.UP, d)), em), m)


## Gaiola de três andares com rede, plataforma acolchoada, rolo de espuma e dois tobogãs. Só para ver.
func _brinquedao() -> void:
	const L := 2.3
	var o := Vector3(-12.0, 0, 31.2)
	var espuma: Array[Material] = []
	for c in CORES:
		espuma.append(pbr("denim_fabric", 0.5, c, {"so_relevo": true, "normal": 0.5}))
	for i in 5:
		for j in 4:
			cilindro(0.085, 7.4, o + Vector3(i * L, 3.7, j * L), espuma[(i + j) % 4], false, Vector3.ZERO, -1.0, "", 18)
	for y: float in [2.45, 4.9, 7.35]:
		for i in 5:
			caixa(Vector3(0.09, 0.09, 3 * L), o + Vector3(i * L, y, 1.5 * L), espuma[(i + int(y)) % 4], false)
		for j in 4:
			caixa(Vector3(4 * L, 0.09, 0.09), o + Vector3(2 * L, y, j * L), espuma[(j + int(y) + 1) % 4], false)
	for q: Array in [[0, 0, 1], [1, 0, 1], [1, 1, 1], [2, 1, 1], [3, 1, 1], [3, 2, 1], [0, 2, 1], [1, 2, 2], [2, 2, 2], [2, 1, 2], [0, 1, 2], [3, 0, 2]]:
		caixa(Vector3(L - 0.1, 0.14, L - 0.1), o + Vector3((q[0] + 0.5) * L, float(q[2]) * 2.45 + 0.02, (q[1] + 0.5) * L), espuma[(int(q[0]) * 2 + int(q[1]) + int(q[2])) % 4], false)
	var rede := (imagem("res://assets/fita02/tex/pat_rede.png", 0.0, true) as StandardMaterial3D).duplicate() as StandardMaterial3D
	rede.cull_mode = BaseMaterial3D.CULL_DISABLED
	rede.uv1_scale = Vector3(L / 0.6, 2.45 / 0.6, 1)
	var qr := QuadMesh.new()
	qr.size = Vector2(L, 2.45)
	var ts: Array[Transform3D] = []
	for y in 3:
		for i in 4:
			for z: float in [0.0, 3 * L]:
				if not (y == 0 and i == 3 and z == 0.0):
					ts.append(Transform3D(Basis.IDENTITY, o + Vector3((i + 0.5) * L, (y + 0.5) * 2.45, z)))
		for j in 3:
			for x: float in [0.0, 4 * L]:
				ts.append(Transform3D(Basis(Vector3.UP, PI * 0.5), o + Vector3(x, (y + 0.5) * 2.45, (j + 0.5) * L)))
	repetir(qr, ts, rede).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 5:                                      # rolos de espuma pendurados
		cilindro(0.17, 1.5, o + Vector3(2.4 + k * 0.52, 1.35, 1.6 * L), espuma[k % 4], false)
	tubo(PackedVector3Array([o + Vector3(4 * L, 5.6, 0.5 * L), o + Vector3(4 * L + 1.4, 5.2, 0.4 * L), o + Vector3(4 * L + 2.0, 4.1, 1.3 * L), o + Vector3(4 * L + 0.9, 3.0, 2.0 * L), o + Vector3(4 * L - 0.1, 2.2, 1.4 * L), o + Vector3(4 * L + 0.4, 1.2, 0.5 * L), o + Vector3(4 * L + 0.9, 0.62, -0.5)]), 0.50, liso_duplo(CORES[1], 0.32), false, true, 28)
	tubo(PackedVector3Array([o + Vector3(0.5 * L, 5.7, 3 * L), o + Vector3(0.5 * L, 5.0, 3 * L + 1.3), o + Vector3(1.6 * L, 3.6, 3 * L + 1.7), o + Vector3(2.8 * L, 2.1, 3 * L + 1.5), o + Vector3(3.6 * L, 1.0, 3 * L + 1.3)]), 0.50, liso_duplo(CORES[2], 0.32), false, true, 28)
	bloqueio(Vector3(4 * L + 0.2, 2.4, 3 * L + 0.2), o + Vector3(2 * L, 1.2, 1.5 * L))
	luz(o + Vector3(2 * L, 3.9, 1.5 * L), Color("ffd8a8"), 1.2, 7.0)
	bloqueio(Vector3(1.4, 1.4, 1.6), o + Vector3(4 * L + 0.8, 0.7, -0.2))


static func _vidro_tunel() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.62, 0.86, 0.94, 0.2)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.06
	m.metallic_specular = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _marca_feita() -> void:
	if main.marcado("marca"):
		return
	main.marcar("marca")
	main.pista("a7", "a8")
	main.falas([
		["Apareceu na foto. O olho não vê, mas a foto vê.", 2.4],
		["Um desenho a giz: uma casa, e um sino do lado de fora.", 2.8],
		["Toda escada tem uma marca que só a foto mostra. Então é isso: uma escada pra uma vila, sei lá.", 3.2],
	])
	_atualizar_objetivo()


# ================================================================= a8 · Embaixo do escorregador
func _embaixo() -> void:
	var mp := pbr("painted_plaster_wall", 2.6, Color("e8dcc0"))
	var mf := StandardMaterial3D.new()                       # tatame de EVA, um metro a peça
	mf.albedo_texture = load("res://assets/fita02/tex/pat_eva.jpg")
	mf.normal_enabled = true
	mf.normal_texture = load(TEX + "rubber_tiles_nor.jpg")
	mf.normal_scale = 0.25
	mf.uv1_triplanar = true
	mf.uv1_world_triplanar = true
	mf.uv1_scale = Vector3.ONE * 0.25
	mf.roughness = 0.82
	var mt := pbr("white_plaster_rough_01", 2.4, Color("e8e0cc"))
	var hx0 := 36.4
	var hx1 := 38.0
	var hz0 := 9.0
	var hz1 := 11.6
	var mx := (hx0 + hx1) * 0.5
	var mz := (hz0 + hz1) * 0.5
	var o := {"rodape": liso(Color("3a4a5a"), 0.5), "alt_rodape": 0.16}
	teto(32.7, 5.7, 41.3, 14.3, 4.0, mt, 0.3)
	piso(32.7, 5.7, 41.3, hz0, 0.0, mf, 0.4)
	piso(32.7, hz1, 41.3, 14.3, 0.0, mf, 0.4)
	piso(32.7, hz0, hx0, hz1, 0.0, mf, 0.4)
	piso(hx1, hz0, 41.3, hz1, 0.0, mf, 0.4)
	parede(Vector3(33, 0, 14), Vector3(33, 0, 6), 4.0, 0.3, mp, [], o)
	parede(Vector3(41, 0, 6), Vector3(41, 0, 14), 4.0, 0.3, mp, [], o)
	parede(Vector3(41, 0, 14), Vector3(33, 0, 14), 4.0, 0.3, mp, [], o)
	# o poço da escada, embaixo do piso
	var m_poco := liso(Color("2a3038"), 0.9)
	for sx: float in [-0.86, 0.86]:
		caixa(Vector3(0.06, 3.9, 2.7), Vector3(mx + sx, -1.95, mz), m_poco, false)
	caixa(Vector3(1.8, 0.06, 2.7), Vector3(mx, -3.9, mz), liso(Color("0c1014"), 0.95), false)
	caixa(Vector3(1.8, 3.9, 0.06), Vector3(mx, -1.95, hz0 - 0.03), m_poco, false)
	caixa(Vector3(1.8, 3.9, 0.06), Vector3(mx, -1.95, hz1 + 0.03), m_poco, false)
	for i in 15:
		caixa(Vector3(1.5, 0.05, 0.22), Vector3(mx, -0.18 - i * 0.24, hz0 + 0.12 + i * 0.165), liso(Color("3a4048"), 0.6, 0.25), false)
	# o pedaço solto do tatame que cobre tudo: um tico mais alto e torto. Visual no lote (some quando puxado), colisão rente ao piso e que fica
	var solto := Basis(Vector3.UP, 0.022)
	peca(_cubo(), Transform3D(solto * Basis.from_scale(Vector3(2.0, 0.045, 3.0)), Vector3(mx, 0.026, mz)), liso(Color("26282c"), 0.85), "tampa_e1")
	var q_t := PlaneMesh.new()
	q_t.size = Vector2(2.0, 3.0)
	var m_t := StandardMaterial3D.new()
	m_t.albedo_texture = load("res://assets/fita02/tex/pat_eva_solta.jpg")
	m_t.roughness = 0.82
	peca(q_t, Transform3D(solto * Basis(Vector3.UP, PI), Vector3(mx, 0.0495, mz)), m_t, "tampa_e1")
	bloqueio(Vector3(1.9, 0.12, 2.9), Vector3(mx, -0.06, mz))
	interagir(Vector3(mx, 0.3, mz), Vector3(1.9, 0.56, 2.9), "PISO DE BORRACHA — PUXAR", _puxar_tampa)
	_e1 = passagem("E1", Vector3(mx, 0.75, mz), Vector3(1.8, 1.4, 2.6), "ESCADA — DESCER", Vector3(mx, 0.05, 12.9), 0.0)
	Fita02Andar.prompt(_e1, "", false)
	# o escorregador que sai do teto e acaba aqui
	var esc_pts := PackedVector3Array([Vector3(39.4, 3.6, 6.6), Vector3(39.2, 2.8, 8.8), Vector3(38.4, 2.0, 10.8), Vector3(37.6, 1.35, 12.4), Vector3(37.4, 1.12, 13.0)])
	tubo(esc_pts, 0.55, liso_duplo(Color("e8b62e"), 0.32), false, true, 32)
	_barrado(33, 6, 41, 14, 1.10, pbr("painted_plaster_wall", 2.0, Color("d8a040"), {"so_relevo": true}), {"n": [{"em": 4.0, "larg": 1.1, "alt": 2.1}]})
	_painel(Vector3(41, 0, 14), Vector3(33, 0, 14), _recortes(8.0, 1.42, 4.0, [], 14.0, 3.4, 0.62), _pintura("pat_mural", "painted_plaster_wall", 2.4), 0.164)
	modelo("f02_lamp_nuvem", Vector3(35.4, 4.0, 8.6), 0.4, {"bruto": true, "colide": ""})
	_luz_sala.append([luz(Vector3(35.4, 3.1, 8.6), Color("ffe6c4"), 2.2, 11.0, true), 2.2])
	luz(Vector3(39.4, 2.6, 11.8), Color("ffc890"), 0.8, 6.0)
	caixa(Vector3(1.5, 0.12, 0.9), Vector3(37.2, 0.07, 13.35), pbr("denim_fabric", 0.5, CORES[2], {"so_relevo": true}))         # almofadão na boca do escorregador
	modelo("f02_urso", Vector3(34.3, 0, 12.9), 2.5, {"esc": 0.95, "colide": ""})
	modelo("f02_bola_praia", Vector3(40.1, 0, 7.4), 0.4, {"colide": ""})
	modelo("wicker_basket_01", Vector3(34.0, 0, 7.0), 0.4, {"alt": 0.34})
	modelo("painted_wooden_stool", Vector3(40.2, 0, 12.6), 0.5, {"alt": 0.4})
	_desenho(3, Vector3(33.165, 1.86, 10.4), PI * 0.5, 0.05)
	zona("a8", Vector3(37, 1.5, 10), Vector3(8, 4, 8), {"piso": "rubber", "eco": [0.25, 0.8, 0.02, 0.4], "amb": "amb_patio", "amb_db": -26.0})


func _revelar_tampa() -> void:
	if main.marcado("tampa_e1"):
		_tampa_pronta = true
		lote("tampa_e1", false)
		if _e1 != null:
			Fita02Andar.prompt(_e1, "", true)


func _puxar_tampa() -> void:
	if _tampa_pronta or main.trocando:
		return
	_tampa_pronta = true
	main.marcar("tampa_e1")
	main.tocar("borracha_arrasta", -9.0, 0.85)
	lote("tampa_e1", false)
	Fita02Andar.prompt(_e1, "", true)
	main.falas([["Puxei. É um piso de borracha solto em cima de um buraco.", 2.6], ["Tem degraus. Escuros. Ninguém ia achar isso sem a marca.", 2.8]])


# ================================================================= ambiente, luz e estado
func ambiente(env: Environment) -> void:
	sem_gi = 0.3
	env.ambient_light_color = Color(0.46, 0.52, 0.64)
	env.ambient_light_energy = 0.42
	env.tonemap_exposure = 1.06
	env.glow_intensity = 0.3
	env.glow_bloom = 0.12
	env.glow_hdr_threshold = 1.15
	env.ssao_enabled = true
	env.ssr_enabled = true
	env.volumetric_fog_enabled = false
	env.sdfgi_enabled = true
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = 0.25
	env.sdfgi_bounce_feedback = 0.45


func ao_entrar() -> void:
	main.vinheta(0.34)
	for n: Node in get_tree().get_nodes_in_group("lote_alto"):
		if is_ancestor_of(n):
			(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	main.marcou.connect(_ao_mudar)
	main.entrou_na_sala.connect(_ao_sala)
	_sala_atual = str(main.sala)
	_estado_luz(main.marcado("luz_patio"))
	_revelar_tampa()
	_desenhar_frames()
	if main.feito("melodia"):
		_volta()
	_atualizar_objetivo()


func _ao_mudar(_id: String) -> void:
	_atualizar_objetivo()
	if _alcapao != null and is_instance_valid(_alcapao):
		var n := _faltam_fotos().size()
		Fita02Andar.prompt(_alcapao, "ALÇAPÃO — %s" % ("ABRIR" if n == 0 else "FALTAM %d FOTOS" % n), true)


func _ao_sala(id: String) -> void:
	_sala_atual = id
	_ajustar_luz()
	if id == "a3" and main.marcado("luz_patio") and not main.marcado("visto_magrelo_patio") and not main.robo:
		main.marcar("visto_magrelo_patio")
		_encontro_magrelo()


func _estado_luz(on: bool) -> void:
	for l in _luz_sol:
		l.visible = on
	for l in _luz_emerg:
		l.visible = not on
	for q: Array in _luz_sala:
		(q[0] as Light3D).light_energy = float(q[1]) * (1.0 if on else 0.62)
	for m in _isopor:
		m.emission_energy_multiplier = 0.42 if on else 0.0
	for q: Array in _pinturas:
		(q[0] as ShaderMaterial).set_shader_parameter("brilho", q[1] if on else 0.0)
	if _sol_cara != null:
		_sol_cara.emission_energy_multiplier = 0.9 if on else 0.0
	lote("luz_sol", on)
	_ajustar_luz()


func _ajustar_luz() -> void:
	if main.ambiente == null:
		return
	if _sala_atual == "a4":
		main.cor_ambiente(Color(0.5, 0.5, 0.52))
		main.base_ambiente(0.02, 0.85)
		main.fill_luz(0.02)
	elif main.marcado("luz_patio"):
		main.cor_ambiente(Color(0.62, 0.64, 0.62))
		main.base_ambiente(0.62, 1.04)
		main.fill_luz(0.14)
	else:
		main.cor_ambiente(Color(0.50, 0.56, 0.68))
		main.base_ambiente(0.60, 1.02)
		main.fill_luz(0.40)


func _encontro_magrelo() -> void:
	var m := _magrelo
	var tem_modelo: bool = cena("cri_magrelo") != null
	if tem_modelo and m != null:
		m.global_position = Vector3(4.6, 0.05, 6.4)
		m.look_at(Vector3(0, 0.05, -20.0), Vector3.UP)
		m.visible = true
		m.ativa = false
		if m.anim != null:
			m.animar("parado")
	main.tocar("susto_2", -15.0, 0.8)
	await main.esperar(0.9)
	if not is_instance_valid(self) or main.andar != self:
		return
	main.falas([["Tem alguém ali. Branco. Magro. Parado.", 2.6], ["Ó... Carlito? É você?", 2.2]])
	if m != null and tem_modelo:
		m.falar("magrelo_1", -4.0)
	await main.esperar(1.6)
	if not is_instance_valid(self) or main.andar != self:
		return
	if m != null:
		m.visible = false
	main.legenda("Sumiu. Não andou. Só não estava mais lá.", 4.0)


func _atualizar_objetivo() -> void:
	if main.trocando and not main.feito("melodia"):
		return
	if main.feito("melodia"):
		main.objetivo("Subir a torre do parquinho. O alçapão no céu.")
	elif not main.tem("camera"):
		main.objetivo("Pegar a câmera na cadeirinha")
	elif not main.tem("mochila") or not main.tem("comunicador"):
		main.objetivo("Achar minha mochila e meu comunicador no depósito")
	elif not main.marcado("luz_patio"):
		main.objetivo("Ligar a luz no quadro do depósito")
	elif not main.feito("foto_patio"):
		main.objetivo("Fotografar o céu pintado")
	elif not main.feito("ahoy"):
		main.objetivo("Ver quem está ligando no telefone de brinquedo")
	elif not main.feito("marca"):
		main.objetivo("Achar a marca da escada nos túneis do brinquedão")
	else:
		main.objetivo("Descer a escada embaixo do escorregador")


func _process(delta: float) -> void:
	_t += delta
	if _mobile != null:
		_mobile.rotation.y = _t * 0.35
	if _estrelas != null:
		_estrelas.rotation.y = _t * 0.05
	if _flick != null and is_instance_valid(_flick):
		var s := sin(_t * 13.0) * 0.5 + sin(_t * 7.3 + 1.0) * 0.5
		_flick.light_energy = 0.5 if s > 0.82 and not main.calmo else 2.4
	if main == null or main.andar != self:
		return
	if not main.trocando:
		_ver_magrelo()
	if _cadeira != null:                               # embala sozinha até ela pegar a câmera
		var alvo := 0.0 if main.tem("camera") else sin(_t * 1.35) * 0.075
		_cadeira.rotation.x = lerpf(_cadeira.rotation.x, alvo, minf(1.0, delta * 3.0))
	if _assentos.size() == 2:                          # o balanço vai e vem sozinho e para quando ela chega perto
		var perto: bool = main.player.global_position.distance_to(_assentos[0].global_position) < 7.0
		_vai = lerpf(_vai, 0.0 if perto else 0.32, minf(1.0, delta * 0.55))
		_assentos[0].rotation.x = sin(_t * TAU / 2.85) * _vai
		_assentos[1].rotation.x = sin(_t * 0.8) * 0.014


# ================================================================= robô de teste e vistas
func roteiro() -> Array:
	return [
		["fazer", func() -> void: await abertura()],
		["conferir", "acordou de pé e com o controle", func() -> bool: return not main.player.travel_lock and absf(main.player.head.position.y - 1.58) < 0.02 and main.player.global_position.distance_to(Vector3(-82.2, 0.05, 1.55)) < 0.5],
		["usar", "CÂMERA DO CARLITO"],
		["conferir", "pegou a câmera e o álbum", func() -> bool: return main.tem("camera") and main.tem("album")],
		["reto", [Vector3(-81.4, 0.05, 2.4), Vector3(-81.0, 0.05, -1.2), Vector3(-82.4, 0.05, -3.6)]],
		["usar", "JANELA"],
		["conferir", "olhou a janela pintada", func() -> bool: return _anotou("janela_a1")],
		["reto", [Vector3(-81.0, 0.05, -1.6), Vector3(-76.4, 0.05, -1.2), Vector3(-72.0, 0.05, -1.9)]],
		["usar", "QUADRO DA ROTINA"],
		["reto", [Vector3(-72.4, 0.05, -1.0), Vector3(-71.2, 0.05, 0.0)]],
		["usar", "PORTA"],
		["esperar", func() -> bool: return not _porta_trancada_a1(), 3.0, "porta da soneca destrancou"],
		["reto", [Vector3(-71.2, 0.05, 0.0), Vector3(-68.6, 0.05, 0.0), Vector3(-65.6, 0.05, 0.8)]],
		["usar", "DESENHO — OLHAR"],
		["reto", [Vector3(-60.0, 0.05, 0.2), Vector3(-57.2, 0.05, 0.6)]],
		["usar", "PORTA"],
		["reto", [Vector3(-57.2, 0.05, 0.8), Vector3(-57.2, 0.05, 4.2), Vector3(-58.9, 0.05, 6.2), Vector3(-58.9, 0.05, 8.7)]],
		["usar", "FILA DAS MÃOS"],
		["reto", [Vector3(-58.9, 0.05, 6.2), Vector3(-57.2, 0.05, 4.2), Vector3(-57.2, 0.05, 0.6), Vector3(-51.6, 0.05, -0.8)]],
		["usar", "CABIDE 015"],
		["reto", [Vector3(-51.4, 0.05, 0.7)]],
		["usar", "DESENHO DA ESCADA"],
		["conferir", "anotou o que viu na creche", func() -> bool: return ["rotina_a1", "desenho_moco", "fila_maos", "vaga_a2", "desenho_portinha"].all(func(k: String) -> bool: return _anotou(k))],
		["reto", [Vector3(-48.6, 0.05, 0.0)]],
		["usar", "ARMÁRIO CAÍDO", Vector3(-47.28, 0.55, 0.0)],
		["esperar", func() -> bool: return not _crawlando and main.player.global_position.x > -45.0, 6.0, "passou por baixo do armário"],
		["reto", [Vector3(-44.2, 0.05, 0.0), Vector3(-31.8, 0.05, 0.0), Vector3(-18.0, 0.05, 0.0), Vector3(-1.0, 0.05, -12.0), Vector3(0.0, 0.05, -23.3)]],
		["usar", "DEPÓSITO"],
		["reto", [Vector3(0.0, 0.05, -23.3), Vector3(0.0, 0.05, -27.2), Vector3(3.6, 0.05, -32.9), Vector3(4.8, 0.05, -35.2)]],
		["usar", "DESENHO — OLHAR"],
		["usar", "MOCHILA"],
		["usar", "COMUNICADOR"],
		["conferir", "mochila e comunicador", func() -> bool: return main.tem("mochila") and main.tem("comunicador")],
		["reto", [Vector3(4.8, 0.05, -35.2), Vector3(0.0, 0.05, -32.4), Vector3(-5.7, 0.05, -28.0)]],
		["usar", "QUADRO DE LUZ"],
		["esperar", func() -> bool: return main.marcado("luz_patio"), 8.0, "luz do pátio acesa"],
		["reto", [Vector3(-5.7, 0.05, -28.0), Vector3(-4.4, 0.05, -27.9), Vector3(-0.3, 0.05, -27.8), Vector3(0.0, 0.05, -25.0), Vector3(0.0, 0.05, -17.4)]],
		["foto", "foto_patio", Vector3(0.0, 0.05, -17.0)],
		["conferir", "foto do céu no álbum", func() -> bool: return main.feito("foto_patio")],
		["reto", [Vector3(0.0, 0.05, -17.0), Vector3(0.0, 0.05, -6.0), Vector3(0.0, 0.05, 0.3), Vector3(20.0, 0.05, 0.3), Vector3(27.6, 0.05, 0.2)]],
		["usar", "BRINQUEDOS"],
		["reto", [Vector3(27.6, 0.05, 0.2), Vector3(31.6, 0.05, 0.3), Vector3(34.6, 0.05, 0.3), Vector3(40.3, 0.05, -4.3)]],
		["usar", "CARTAZ"],
		["reto", [Vector3(38.7, 0.05, -4.2)]],
		["usar", "DESENHO DO TELEFONE"],
		["reto", [Vector3(39.4, 0.05, -1.6), Vector3(37.8, 0.05, 1.0)]],
		["responder", "AHOY HOY"],
		["usar", "TELEFONE DE BRINQUEDO"],
		["esperar", func() -> bool: return main.feito("ahoy"), 10.0, "telefone atendido"],
		["conferir", "diário ganhou a página 501", func() -> bool: return "501" in main.save.d["diario"]],
		["reto", [Vector3(37.8, 0.05, 1.0), Vector3(34.4, 0.05, 0.3), Vector3(31.6, 0.05, 0.2), Vector3(28.2, 0.05, 0.3), Vector3(19.0, 0.05, 0.3), Vector3(0.0, 0.05, 0.3), Vector3(0.0, 0.05, 21.8)]],
		["usar", "BRINQUEDÃO"],
		["reto", [Vector3(0.0, 0.05, 21.8), Vector3(0.0, 0.05, 25.3), Vector3(0.0, 0.05, 29.0), Vector3(0.3, 0.05, 31.0), Vector3(1.6, 0.05, 32.3), Vector3(4.2, 0.05, 33.1),
			Vector3(8.5, 0.05, 33.3), Vector3(10.0, 0.05, 34.6), Vector3(10.2, 0.05, 37.0), Vector3(10.2, 0.05, 39.4), Vector3(9.2, 0.05, 41.0), Vector3(7.2, 0.05, 41.6),
			Vector3(5.2, 0.05, 41.6), Vector3(2.2, 0.05, 41.6), Vector3(-1.0, 0.05, 41.6), Vector3(-4.5, 0.05, 41.6), Vector3(-5.6, 0.05, 41.6)], 0.32],
		["foto", "marca", Vector3(-5.6, 0.05, 41.6)],
		["conferir", "marca da escada fotografada", func() -> bool: return main.marcado("marca")],
		["reto", [Vector3(-5.6, 0.05, 41.6), Vector3(-1.0, 0.05, 41.6), Vector3(2.2, 0.05, 41.6), Vector3(5.2, 0.05, 41.6), Vector3(7.2, 0.05, 41.6), Vector3(9.2, 0.05, 41.0),
			Vector3(10.2, 0.05, 39.4), Vector3(10.2, 0.05, 37.0), Vector3(10.0, 0.05, 34.6), Vector3(8.5, 0.05, 33.3), Vector3(4.2, 0.05, 33.1), Vector3(1.6, 0.05, 32.3),
			Vector3(0.3, 0.05, 31.0), Vector3(0.0, 0.05, 29.0), Vector3(0.0, 0.05, 25.4), Vector3(0.0, 0.05, 22.6)], 0.32],
		["reto", [Vector3(0.0, 0.05, 22.6), Vector3(12.0, 0.05, 8.0), Vector3(22.0, 0.05, 2.0), Vector3(28.8, 0.05, 0.3), Vector3(33.4, 0.05, 0.3), Vector3(35.4, 0.05, 2.6), Vector3(36.9, 0.05, 4.4)]],
		["usar", "PORTA"],
		["reto", [Vector3(36.9, 0.05, 4.4), Vector3(37.0, 0.05, 6.6), Vector3(37.2, 0.05, 8.6), Vector3(37.2, 0.05, 9.15)]],
		["usar", "PISO DE BORRACHA"],
		["esperar", func() -> bool: return main.marcado("tampa_e1"), 4.0, "piso de borracha puxado"],
		["passagem", "E1"],
	]


func _anotou(chave: String) -> bool:
	return main.save.d["notas"].any(func(n: Array) -> bool: return n[0] == chave)


func _porta_trancada_a1() -> bool:
	return not main.tem("camera")


## Depois do Jardim: do portão até o alçapão, subindo o caracol da torre de verdade.
func roteiro_final() -> Array:
	var sobe: Array = [Vector3(27.0, 0.05, 19.0), Vector3(12.6, 0.05, 7.0), Vector3(3.6, 0.05, -1.6), Vector3(3.0, 0.05, -7.4), Vector3(7.4, 0.05, -8.3), Vector3(9.4, 0.05, -8.9), Vector3(9.8, 0.05, -10.0)]
	for i in 91:
		var a := TAU * 3.75 * i / 90.0
		sobe.append(Vector3(10.0 + sin(a) * 1.35, 13.8 * i / 90.0 + 0.05, -12.0 + cos(a) * 1.35))
	sobe.append(Vector3(8.75, 13.85, -11.1))
	return [
		["conferir", "voltou ao pátio pelo portão do jardim", func() -> bool: return main.marcado("voltou_patio") and main.player.global_position.distance_to(Vector3(27.0, 0.0, 20.0)) < 2.0],
		["conferir", "as dez fotos estão no álbum", func() -> bool: return _faltam_fotos().is_empty()],
		["reto", sobe, 0.42],
		["conferir", "chegou ao patamar do céu", func() -> bool: return main.player.global_position.y > 13.6],
		["portao", "ALÇAPÃO", "l"],
	]


func vistas() -> Array:
	return [
		["a1_acorda", Vector3(-82.75, 0.05, 0.40), -90.0, 54.0, func() -> void: main.player.set_wake_pose(0.34, 0.95)],
		["a1_cama", Vector3(-81.0, 0.05, 2.6), 40.0, -14.0, func() -> void: main.player.set_wake_pose(1.58, 0.0)],
		["a1_colchonetes", Vector3(-78.0, 0.05, -1.4), 68.0, -10.0],
		["a1_porta", Vector3(-80.0, 0.05, 0.0), -98.0, -4.0],
		["a1_camera", Vector3(-81.3, 0.05, 1.1), -70.0, -34.0],
		["a2_oeste", Vector3(-69.2, 0.05, 0.6), -84.0, -4.0],
		["a2_cabides", Vector3(-66.0, 0.05, 0.9), 8.0, -12.0],
		["a2_015", Vector3(-52.6, 0.05, 0.6), -18.0, -4.0],
		["a2_armario", Vector3(-50.6, 0.05, -0.2), -90.0, -8.0],
		["a6_barraca", Vector3(-61.0, 0.05, -3.3), 0.0, -3.0],
		["a10_mural", Vector3(-57.0, 0.05, 3.6), 180.0, 2.0],
		["a10_fila", Vector3(-59.4, 0.05, 8.7), 180.0, -14.0],
		["a10_lado", Vector3(-46.0, 0.05, 4.0), 130.0, 2.0],
		["a3_entrada", Vector3(-28.6, 0.05, 0.4), -90.0, 8.0],
		["a3_oeste", Vector3(-27.0, 0.05, 3.0), -104.0, 10.0],
		["a3_torre", Vector3(-2.0, 0.05, 8.0), -28.0, 20.0],
		["a3_sol", Vector3(0.0, 0.05, -17.0), 180.0, 38.0],
		["a3_balanco", Vector3(-20.5, 0.05, 2.6), 222.0, 0.0],
		["a3_areia", Vector3(12.0, 0.05, 10.6), 220.0, -2.0],
		["a3_casinha", Vector3(15.6, 0.05, -5.4), -28.0, 2.0],
		["a4_escuro", Vector3(0.0, 0.05, -27.0), 180.0, -4.0],
		["a5_telefone", Vector3(31.0, 0.05, 0.0), -90.0, -8.0],
		["a5_cartaz", Vector3(40.4, 0.05, -3.6), 0.0, 6.0],
		["a7_sala", Vector3(-1.2, 0.05, 26.0), 160.0, 8.0],
		["a7_tunel", Vector3(-2.2, 0.05, 28.0), -140.0, 0.0],
		["a7_dentro", Vector3(4.2, 0.05, 33.1), -93.0, 0.0],
		["a7_janela", Vector3(-5.4, 0.05, 41.6), 90.0, 0.0],
		["a8_buraco", Vector3(37.0, 0.05, 7.6), 180.0, -24.0],
		["a4_claro", Vector3(1.2, 0.05, -31.0), -46.0, -10.0, func() -> void: luz(Vector3(0.4, 2.4, -31.4), Color("fff4e0"), 3.0, 14.0)],
		["a9_patamar", Vector3(8.75, 13.85, -11.55), 180.0, 54.0],
		["a3_do_portao", Vector3(29.2, 0.05, 20.0), 90.0, 0.0],
		["a3_volta", Vector3(27.6, 0.05, 20.6), 62.0, 4.0, func() -> void:
			main.ganhar("melodia", true)
			_volta()],
		["a3_rastro", Vector3(2.0, 0.05, 2.4), -24.0, 6.0],
		["a9_subida", Vector3(4.2, 0.05, -5.6), -44.0, 16.0],
	]
