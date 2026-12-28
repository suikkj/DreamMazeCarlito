extends Fita02Andar
## ANDAR 13 — Conjunto habitacional (bloco i). Domingo de manhã, sempre 10h40.
## Portaria (i1) → hall → escada → o corredor do 3º andar, que se repete de BLOCO A a BLOCO F (i2) → apartamento 34 (i3),
## quarto dela (i5), varanda (i6). No térreo: padaria (i4) e correio (i7). Fora: a praça dos seis blocos (i9). No telhado: a
## caixa-d'água (i8). Regra dita pela mãe no interfone: se algo está fora do lugar, volte; se está tudo certo, siga até o fim.
## Aurora não corre nem ameaça: aceitar comer recomeça o domingo. É preciso dizer não.
## Entrada: E10 (portaria). Atalho: E11 (varanda). Saída: E12 (caixa-d'água). Manual: docs/fita02/KIT.md

const Y3 := 10.5                                  # piso do 3º andar
const TELHADO := 28.5
const CEU := 40.0
const ZC := -45.1                                 # eixo do corredor
const LETRAS := ["A", "B", "C", "D", "E", "F"]
var _cantarola: AudioStreamPlayer3D
const MAE_CASA := Vector3(4.5, Y3 + 0.02, -41.2)
const MAE_PAD := Vector3(21.6, 0.02, -37.6)
const MAE_JANELA := Vector3(-0.45, Y3 + 0.02, -32.70)   # encostada na grade: de baixo, a grade tapa quem fica para trás
const ANOMALIAS := ["numero", "samambaia", "bicicleta", "relogio", "quadro", "extintor", "capacho", "porta_a_mais", "luz", "vulto", "olho", "leite", "placa", "pegadas"]
const DEDUROU := {
	"numero": "Dois 34 no mesmo corredor. Minha mãe já é bastante.", "samambaia": "Samambaia que cresce pra cima do teto. Não é aqui.",
	"bicicleta": "Minha bicicleta nunca subiu no teto. Eu tentei.", "relogio": "Lá em casa o relógio atrasa. Não volta.",
	"quadro": "O quadro tava de cabeça pra baixo. Minha mãe não deixava.", "extintor": "Extintor é vermelho. Até aqui.",
	"capacho": "Capacho da minha mãe não manda ninguém embora.", "porta_a_mais": "São oito portas. Contei a vida inteira.",
	"luz": "Luz vermelha em corredor de família. Tá bom.", "vulto": "Ela nunca me esperou de costas.",
	"olho": "Olho mágico não acende. Alguém tava olhando.", "leite": "Ninguém bebe tanto leite.",
	"placa": "A placa tava ao contrário. Eu também, quase.", "pegadas": "Pegada molhada que sai da parede. Não, obrigada.",
}

var mae: Mae
var _caixas := {}                                 # nome -> Transform3D (centro do patamar do piso)
var _placas := {}                                 # placas dos patamares: real e falsas
var predio := 0
var anom := ""
var _entrou := false
var _volta := []                                  # de onde veio: [caixa, meio(+1/-1), predio, anom]
var _lado := 0.0
var _lado_em := ""
var _saco: Array = []
var _g := RandomNumberGenerator.new()
var _an := {}                                     # nós que mudam no corredor
var _sol: DirectionalLight3D
var _ponteiros: Node3D
var _porta34: Fita02Porta
var _forno_luz: OmniLight3D
var _forno: Area3D
var _massa: Area3D
var _assando := 0.0
var _amassando := false
var _pratos: Array[Node3D] = []
var _balanco: Node3D
var _t := 0.0
var _emendas: Array[Node3D] = []


func construir() -> void:
	musica = ""                        # aqui quem canta é a mãe
	_g.randomize()
	if main.robo:
		_g.seed = 13
	_caixas = {
		"A": Transform3D(Basis.IDENTITY, Vector3(-15.4, Y3, ZC)), "B": Transform3D(Basis(Vector3.UP, PI), Vector3(15.4, Y3, ZC)),
		"H": Transform3D(Basis.IDENTITY, Vector3(-15.4, 0.0, ZC)), "T": Transform3D(Basis.IDENTITY, Vector3(-15.4, TELHADO, ZC)),
	}
	_praca()
	_predios()
	_portaria()
	_hall()
	_correio()
	_padaria()
	for c: String in _caixas:
		_caixa_escada(c)
	_corredor()
	_apartamento()
	_quarto()
	_varanda()
	_telhado()
	mae = Mae.new()
	mae.d = self
	mae.altura = 1.6
	mae.montar(self, "cri_aurora", MAE_CASA, PI * 0.5, 1.64)
	mae.vestir()
	mae.collision_layer = 0
	for mi: VisualInstance3D in mae.corpo.find_children("*", "VisualInstance3D", true, false):
		mi.layers = CAMADA_SO_OLHO                 # o olho vê, a foto não
	# reservas de som: portaria aberta, corredor abafado, praça aberta
	zona("i1", Vector3(0, 2.5, -34.4), Vector3(24, 5, 12.8), {"piso": "tile", "eco": [0.5, 0.5, 0.14, 0.7], "amb": "amb_domingo", "amb_db": -20.0})
	zona("i4", Vector3(22.1, 2.5, -39.1), Vector3(18, 5, 14.2), {"piso": "tile", "eco": [0.3, 0.6, 0.08, 0.5], "amb": "amb_apto", "amb_db": -18.0})
	zona("i7", Vector3(-4, 2, -50.4), Vector3(16, 4, 8), {"piso": "tile", "eco": [0.5, 0.4, 0.16, 0.7], "amb": "amb_apto", "amb_db": -26.0})
	zona("i5", Vector3(-6.6, Y3 + 1.4, -37.0), Vector3(5.1, 3.2, 4.2), {"piso": "wood", "eco": [0.2, 0.8, 0.03, 0.3], "amb": "amb_domingo", "amb_db": -28.0})
	zona("i6", Vector3(0.6, Y3 + 1.6, -33.5), Vector3(6.4, 3.6, 3.0), {"piso": "tile", "amb": "amb_domingo", "amb_db": -13.0})
	zona("i3", Vector3(1.5, Y3 + 1.4, -39.5), Vector3(11.2, 3.2, 9.0), {"piso": "wood", "eco": [0.25, 0.7, 0.05, 0.4], "amb": "amb_apto", "amb_db": -15.0})
	zona("i2", Vector3(0, Y3 + 0.4, -46.0), Vector3(36, 8.0, 12), {"piso": "tile", "eco": [0.6, 0.3, 0.2, 0.8], "amb": "amb_apto", "amb_db": -24.0})
	zona("i2", Vector3(-1.5, 1.6, -44.5), Vector3(31, 4.4, 10), {"piso": "tile", "eco": [0.5, 0.4, 0.15, 0.7], "amb": "amb_apto", "amb_db": -26.0})
	zona("i8", Vector3(0, TELHADO + 5.0, -42.5), Vector3(42, 13, 18), {"piso": "concrete", "amb": "amb_domingo", "amb_db": -17.0})
	zona("i9", Vector3(0, 18, 0), Vector3(116, 42, 110), {"piso": "concrete", "eco": [0.9, 0.5, 0.2, 1.0], "amb": "amb_domingo", "amb_db": -12.0})
	ponto("inicio", Vector3(-10.0, 0.05, -31.0), -PI * 0.5)
	_sortear(true)
	assar_nav()


func ambiente(env: Environment) -> void:
	env.ambient_light_color = Color(0.74, 0.76, 0.78)
	env.fog_enabled = false
	env.ssr_enabled = true
	env.ssr_max_steps = 40
	env.ssr_fade_out = 1.4


func ao_entrar() -> void:
	main.vinheta(0.4)
	_hora()
	_objetivo()
	if main.marcado("casa_achada"):
		predio = 5
		anom = ""
		_aplicar()
	_por_mae()


## A hora do domingo: 10h40 até ela dizer não. Depois o dia anda, pela primeira vez.
func _hora() -> void:
	var tarde: bool = main.marcado("recusa")
	main.base_ambiente(0.80 if not tarde else 0.62, 1.02)
	main.cor_ambiente(Color(0.74, 0.77, 0.80) if not tarde else Color(0.70, 0.56, 0.56))
	main.fill_luz(0.22)
	_sol.light_color = Color("ffe9c4") if not tarde else Color("ff9a5a")
	_sol.light_energy = 1.7 if not tarde else 1.5
	_sol.rotation = Vector3(deg_to_rad(-40.0 if not tarde else -19.0), deg_to_rad(28.0 if not tarde else 44.0), 0)


func _objetivo() -> void:
	if not main.marcado("casa_achada"):
		main.objetivo("Subir até em casa. BLOCO F, apartamento 34." if main.marcado("interfone") else "Atender o interfone da portaria.")
	elif not main.feito("chave_casa"):
		main.objetivo("A chave de casa ficou no criado-mudo do quarto sem número. Voltar ao Hotel pela escada de incêndio (E10).")
	elif not main.marcado("falou_mae"):
		main.objetivo("Falar com a mãe.")
	elif not main.feito("fornada"):
		main.objetivo("Ajudar na fornada: padaria do térreo.")
	elif not main.marcado("foto_de_casa"):
		main.objetivo("Fotografar a mãe na cozinha, lá do quarto.")
	elif not main.marcado("recusa"):
		main.objetivo("Falar com a mãe.")
	elif not main.feito("foto_conjunto"):
		main.objetivo("Descer até a praça e olhar para a varanda.")
	else:
		main.objetivo("Subir ao telhado. A caixa-d'água está vazia.")


# ================================================================= i9: a praça e o céu
func _ceu() -> void:
	var m := imagem("res://assets/fita02/tex/ceu_domingo.jpg", 0.55).duplicate() as StandardMaterial3D
	m.uv1_scale = Vector3(2, 2, 1)
	m.albedo_color = Color(0.45, 0.45, 0.45)
	var pl := PlaneMesh.new()
	pl.size = Vector2(130, 124)
	malha(pl, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, CEU, -1)), m).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var h := imagem("res://assets/fita02/tex/horizonte_conjunto.jpg", 0.50).duplicate() as StandardMaterial3D
	h.albedo_color = Color(0.5, 0.5, 0.5)
	for q: Array in [[Vector3(0, CEU * 0.5, 60.0), PI, 130.0], [Vector3(0, CEU * 0.5, -62.0), 0.0, 130.0], [Vector3(64.0, CEU * 0.5, -1), -PI * 0.5, 124.0], [Vector3(-64.0, CEU * 0.5, -1), PI * 0.5, 124.0]]:
		var qm := QuadMesh.new()
		qm.size = Vector2(q[2], CEU)
		malha(qm, Transform3D(Basis(Vector3.UP, q[1]), q[0]), h).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sol = DirectionalLight3D.new()
	_sol.shadow_enabled = true
	_sol.directional_shadow_max_distance = 95.0
	_sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	_sol.shadow_blur = 1.3
	add_child(_sol)


func _praca() -> void:
	_ceu()
	piso(-66, -28.0, 66, 62, -0.02, pbr("concrete_pavers", 2.6, Color("9d9078"), {"so_relevo": true, "rug": 0.9}))
	piso(-66, -64, -12.3, -28.0, -0.02, pbr("concrete_pavers", 2.6, Color("9d9078"), {"so_relevo": true, "rug": 0.9}))
	piso(31.3, -64, 66, -28.0, -0.02, pbr("concrete_pavers", 2.6, Color("9d9078"), {"so_relevo": true, "rug": 0.9}))
	piso(12.3, -31.8, 31.3, -28.0, -0.02, pbr("concrete_pavers", 2.6, Color("9d9078"), {"so_relevo": true, "rug": 0.9}))
	# calçada portuguesa em onda, da portaria até o canteiro
	var onda := _estampado("cj_calcada.jpg", 3.0, 0.62, "cj_calcada_n.png")
	piso(-12.3, -27.9, 12.3, -19.0, -0.012, onda, 0.01)
	piso(-3.6, -19.0, 3.6, -3.4, -0.012, onda, 0.01)
	_orelhao()
	# canteiro central: anel de pedra, grama e a árvore grande
	var pedra := pbr("concrete_wall_006", 1.6, Color("c8c0b0"))
	for r: Array in [[Vector3(0, 0, 6), 9.0]]:
		for i in 36:
			var a := TAU * i / 36
			caixa(Vector3(0.42, 0.46, 1.60), r[0] + Vector3(cos(a) * r[1], 0.23, sin(a) * r[1]), pedra, true, Vector3(0, -a, 0))
		cilindro(float(r[1]) - 0.1, 0.30, r[0] + Vector3(0, 0.15, 0), pbr("leafy_grass", 2.0, Color("b0c090")), true, Vector3.ZERO, -1.0, "", 48)
	arvore(Vector3(0, 0.28, 6), 13.0, {"copa": 6.2, "folhas": 5200, "galhos": 13, "tam": 0.75, "cor": Color("355a22"), "cor2": Color("8aa03c"), "raio": 0.42, "sem": 11})
	for q: Array in [[Vector3(-27, 0, -14), 7.0, 21], [Vector3(27, 0, -14), 7.4, 22], [Vector3(-28, 0, 22), 7.2, 23], [Vector3(27, 0, 25), 6.6, 24], [Vector3(-14, 0, 27), 6.4, 25], [Vector3(15, 0, 28), 7.0, 26]]:
		arvore(q[0], q[1], {"copa": 2.9, "folhas": 1700, "sem": q[2], "cor": Color("3d5f28"), "cor2": Color("93a64a"), "flor": Color("f0c8d8"), "flores": 0.12 if int(q[2]) % 2 == 0 else 0.0})
		for s: Array in [[0.0, 1.1], [PI * 0.5, 1.1], [PI, 1.1], [-PI * 0.5, 1.1]]:
			caixa(Vector3(2.4, 0.22, 0.16), q[0] + Basis(Vector3.UP, s[0]) * Vector3(0, 0.11, s[1]), pedra, true, Vector3(0, s[0], 0))
		piso(q[0].x - 1.05, q[0].z - 1.05, q[0].x + 1.05, q[0].z + 1.05, 0.06, pbr("farm_soil", 1.2))
	for q: Array in [[-38.6, -27.0, -31.0, -6.0], [31.0, -27.0, 38.6, -6.0], [-38.6, 8.0, -31.0, 33.0], [31.0, 8.0, 38.6, 33.0]]:
		piso(q[0], q[1], q[2], q[3], 0.04, pbr("leafy_grass", 2.2, Color("b4c49a")))
		grama(q[0] + 0.2, q[1] + 0.2, q[2] - 0.2, q[3] - 0.2, 0.04, {"dens": 60, "alt": 0.16, "longe": 30.0})
	# bancos, lixeira, mesa de dominó
	for i in 6:
		var a := TAU * (i + 0.5) / 6
		modelo("lab_park_bench", Vector3(cos(a) * 11.4, 0, 6 + sin(a) * 11.4), -a + PI * 0.5 + PI)
	modelo("wooden_picnic_table", Vector3(-19.5, 0, 4.0), 0.3)
	modelo("picnic_bench", Vector3(-20.5, 0, 10.5), 1.2)
	for p: Array in [["metal_trash_can", Vector3(13.2, 0, 14.6), 0.2], ["street_lamp_01", Vector3(-13.0, 0, -12.0), 0.0], ["street_lamp_01", Vector3(13.0, 0, -12.0), 0.0], ["street_lamp_01", Vector3(-13.0, 0, 22.0), PI], ["street_lamp_01", Vector3(13.0, 0, 22.0), PI], ["covered_car", Vector3(35.0, 0, -1.0), 0.0], ["dirty_football", Vector3(-9.6, 0.0, 19.6), 0.0]]:
		modelo(p[0], p[1], p[2])
	modelo("f02_bicicleta", Vector3(12.8, 0, 3.4), 0.4, {"colide": "", "tinta": Color(1.3, 0.55, 0.45)})
	# parquinho: areia, balanço que anda sozinho, amarelinha até 13
	piso(17.0, 6.0, 29.0, 18.0, 0.03, pbr("playground_sand", 2.4))
	var ferro := liso(Color("c8453a"), 0.4, 0.3)
	for x: float in [19.4, 26.6]:
		for s: float in [-1.0, 1.0]:
			tubo(PackedVector3Array([Vector3(x, 0, 12 + s * 1.3), Vector3(x, 2.5, 12)]), 0.045, ferro, false, false)
		bloqueio(Vector3(0.2, 2.4, 1.6), Vector3(x, 1.2, 12))
	tubo(PackedVector3Array([Vector3(19.4, 2.5, 12), Vector3(26.6, 2.5, 12)]), 0.05, ferro, false, false)
	for i in 3:
		var n := Node3D.new()
		n.position = Vector3(21.0 + i * 2.0, 2.46, 12)
		add_child(n)
		for s: float in [-0.22, 0.22]:
			var c := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.008
			cm.bottom_radius = 0.008
			cm.height = 1.95
			c.mesh = cm
			c.material_override = liso(Color("9a9a94"), 0.4, 0.7)
			c.position = Vector3(s, -0.975, 0)
			n.add_child(c)
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.5, 0.04, 0.2)
		b.mesh = bm
		b.material_override = liso([Color("2f7fb8"), Color("e0b03a"), Color("3a9a58")][i], 0.6)
		b.position.y = -1.95
		n.add_child(b)
		if i == 1:
			_balanco = n
	for i in 13:
		var larg := 0.62
		var dx := 0.0 if i % 3 != 2 else (-0.33 if i % 2 == 0 else 0.33)
		var p := Vector3(-21.0 + dx, 0.0, 17.0 + i * 0.66)
		for e: Array in [[Vector3(larg, 0.006, 0.03), Vector3(0, 0, -0.31)], [Vector3(larg, 0.006, 0.03), Vector3(0, 0, 0.31)], [Vector3(0.03, 0.006, 0.62), Vector3(-0.31, 0, 0)], [Vector3(0.03, 0.006, 0.62), Vector3(0.31, 0, 0)]]:
			caixa(e[0], p + e[1] + Vector3(0, 0.004, 0), liso(Color("f4f0e4"), 1.0), false)
		var l := placa(str(i + 1), p + Vector3(0, 0.02, 0), 0.0, 0.34, Color("f4f0e4"), "PatrickHand")
		l.rotation.x = -PI * 0.5
	interagir(Vector3(-21, 0.4, 24.6), Vector3(1.6, 0.9, 1.4), "AMARELINHA — OLHAR", func() -> void:
		main.falas([["Vai até o treze. O céu é no treze.", 2.6], ["Aqui em cima tá escrito CÉU. Riscaram e escreveram TETO.", 3.0]]))
	placa("CÉU", Vector3(-21.0, 0.02, 25.9), 0.0, 0.42, Color("9ad0f0"), "PatrickHand").rotation.x = -PI * 0.5
	placa("TETO", Vector3(-20.0, 0.02, 26.1), 0.2, 0.30, Color("f0a0a0"), "PatrickHand").rotation.x = -PI * 0.5
	# placa do conjunto
	caixa(Vector3(4.6, 1.5, 0.14), Vector3(-20.0, 1.9, -20.0), liso(Color("2f6a78"), 0.5), false, Vector3(0, 0.35, 0))
	for x: float in [-1.8, 1.8]:
		caixa(Vector3(0.12, 1.9, 0.12), Vector3(-20.0, 0.95, -20.0) + Basis(Vector3.UP, 0.35) * Vector3(x, 0, 0), liso(Color("d8d2c0"), 0.6))
	placa("CONJUNTO CIGARRA\nseis blocos · uma família", Vector3(-20.0, 1.9, -20.0) + Basis(Vector3.UP, 0.35) * Vector3(0, 0, 0.085), 0.35, 0.36, Color("f6efdc"), "Oswald")
	# o resto da cidade é tinta
	for q: Array in [[Vector3(56.0, 1.2, 0.0), Vector3(2.4, 2.4, 6.0)], [Vector3(-56.0, 1.2, 0.0), Vector3(2.4, 2.4, 6.0)]]:
		interagir(q[0], q[1], "HORIZONTE — TOCAR", func() -> void:
			main.falas([["Tinta. Dá pra sentir a marca do rolo.", 2.4], ["Pintaram o resto da cidade.", 2.2]])
			main.anotar("horizonte_i9", "Conjunto: a cidade atrás dos seis blocos é pintada na parede. O céu também."))
	bloqueio(Vector3(0.5, 6, 120), Vector3(58.0, 3, 0))
	bloqueio(Vector3(0.5, 6, 120), Vector3(-58.0, 3, 0))
	bloqueio(Vector3(120, 6, 0.5), Vector3(0, 3, 56.0))
	_cantarola = som3d("cantarola_aurora", Vector3(0.6, Y3 + 1.6, -34.0), -14.0, 40.0, true, true)
	alvo_foto("foto_conjunto", MAE_JANELA + Vector3(0, 1.25, 0), 52.0, func() -> bool: return main.marcado("recusa"), func() -> void:
		main.falas([["Essa saiu.", 1.6], ["Ela saiu na foto.", 2.2], ["Tchau, mãe.", 2.6]])
		_objetivo(), true)


## O telefone toca quando ela sai do prédio. A vaga deste andar é a de filha.
func _orelhao() -> void:
	modelo("f02_orelhao", Vector3(-9.6, 0, -21.6), PI * 0.5, {"colide": "caixa"})
	interagir(Vector3(-9.0, 1.45, -21.6), Vector3(0.9, 1.3, 1.1), "ORELHÃO — ATENDER", func() -> void:
		main.tocar("orelhao_gancho", -8.0)
		if main.marcado("vaga_filha"):
			main.legenda("Só o chiado. E, atrás do chiado, uma panela de pressão.", 3.2)
			return
		main.marcar("vaga_filha")
		await main.ligacao([["voz", "Bom dia, Oribela. Abriu uma vaga no trinta e quatro."], ["", "Vaga de quê?"], ["voz", "Filha. Domingo integral. Refeição no local."],
			["", "Essa vaga é minha."], ["voz", "Era. A titular saiu cedo e não voltou."], ["", "…"], ["voz", "A mesa já está posta. É só sentar."]])
		main.falas([["Eles sabem até o que tem pra comer.", 2.6]])
		main.anotar("vaga_filha", "Orelhão da praça: a voz ofereceu a vaga de filha no 34. Domingo integral, refeição no local. “É só sentar.”"))


# ================================================================= os seis blocos
func _predios() -> void:
	# [centro da face da praça, yaw da face, largura, letra]
	for q: Array in [[Vector3(-40, 0, -18.0), PI * 0.5, 30.0, "A"], [Vector3(-40, 0, 18.0), PI * 0.5, 30.0, "B"], [Vector3(-0.0, 0, 35.0), PI, 40.0, "C"], [Vector3(40, 0, 18.0), -PI * 0.5, 30.0, "D"], [Vector3(40, 0, -18.0), -PI * 0.5, 30.0, "E"]]:
		_bloco(q[0], q[1], q[2], q[3])
	_nosso_bloco()


## Cal e azulejo limpos: só o relevo da textura, com a cor daqui. É domingo.
func _cal() -> Material:
	return pbr("plastered_wall_04", 3.0, Color("ece4d4"), {"so_relevo": true})


func _barrado() -> Material:
	return pbr("square_tiles_03", 1.1, Color("94c0b2"), {"so_relevo": true, "rug": 0.4})


func _reboco() -> Material:
	return pbr("plastered_wall_04", 3.4, Color("e8d7b0"), {"so_relevo": true, "rug": 0.95})


## Parede de dentro: cal creme, limpa. Alguém passou pano ontem, e ontem também era domingo.
func _par() -> Material:
	return pbr("plastered_wall_04", 2.6, Color("eedfbe"), {"so_relevo": true, "rug": 0.92})


## Granilite encerado com junta de latão.
func _granilite() -> Material:
	return Fita02Azulejo.mat({"peca": Vector2(0.80, 0.80), "junta": 0.006, "desenho": 1, "cor": Color("d9ccb0"), "cor2": Color("cbbc9c"), "rejunte": Color("9a7838"), "rug": 0.16, "varia": 0.03, "inclina": 0.003, "suja": 0.22})


## Textura própria repetida por metro no mundo (azulejo, papel de parede, calçada, cobogó de fachada).
func _estampado(arq: String, metros: float, rug := 0.9, normal := "", tinta := Color.WHITE) -> StandardMaterial3D:
	var k := "cj|%s|%s|%s" % [arq, metros, tinta]
	if not _ja(0, k):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/fita02/tex/" + arq)
		m.albedo_color = tinta
		m.roughness = rug
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if normal != "":
			m.normal_enabled = true
			m.normal_texture = load("res://assets/fita02/tex/" + normal)
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_triplanar_sharpness = 12.0
		m.uv1_scale = Vector3.ONE / metros
		_mats[k] = m
	return _mats[k]


## Cobogó com o domingo atrás: painel de blocos, claridade no fundo e o desenho projetado no chão.
## t: centro da base, +Z para dentro da sala. n: blocos de 1 m (colunas, linhas), e: escala de cada um.
func _cobogo_aceso(t: Transform3D, n: Vector2i, e: Vector2, mira: Vector3, forca := 5.0) -> void:
	var ts: Array[Transform3D] = []
	for i in n.x:
		for j in n.y:
			ts.append(t * Transform3D(Basis.from_scale(Vector3(e.x, e.y, 1.0)), Vector3((i - (n.x - 1) * 0.5) * e.x, j * e.y, 0.066)))
	espalhar("f02_cobogo", ts, {"sombra": false})
	var q := QuadMesh.new()
	q.size = Vector2(n.x * e.x, n.y * e.y)
	malha(q, t * Transform3D(Basis.IDENTITY, Vector3(0, q.size.y * 0.5, 0.004)), liso(Color("fff0cc"), 1.0, 0.0, 1.5)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mol := liso(Color("f4ecd8"), 0.6)
	var gr := t.basis.get_euler()
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.07, q.size.y + 0.14, 0.15), t * Vector3(s * (q.size.x * 0.5 + 0.035), q.size.y * 0.5, 0.075), mol, false, gr)
	for y: float in [-0.035, q.size.y + 0.035]:
		caixa(Vector3(q.size.x + 0.14, 0.07, 0.17), t * Vector3(0, y, 0.085), mol, false, gr)
	var f := foco(t * Vector3(q.size.x * 0.22, q.size.y * 0.94, 0.17), t * mira, Color("ffdc9c"), forca, 8.5, 52.0, true)      # o projetor do Godot pede sombra ligada: por isso nasce na frente da parede
	f.light_projector = load("res://assets/fita02/tex/cj_sombra.png")
	f.light_specular = 0.2


func _bloco(p: Vector3, yaw: float, larg: float, letra: String) -> void:
	var b := Basis(Vector3.UP, yaw)
	caixa(Vector3(larg, TELHADO, 13.0), p + b * Vector3(0, TELHADO * 0.5, -6.5), _reboco(), true, Vector3(0, yaw, 0))
	caixa(Vector3(larg + 0.3, 0.5, 13.3), p + b * Vector3(0, TELHADO + 0.25, -6.5), pbr("concrete_wall_006", 2.0, Color("b8b0a0")), false, Vector3(0, yaw, 0))
	_fachada(p, yaw, larg, 0, [])
	# térreo: portaria fechada e portões de enrolar
	var ferro := pbr("painted_metal_shutter", 1.6, Color("9ab0b4"))
	caixa(Vector3(larg, 4.4, 0.10), p + b * Vector3(0, 2.2, 0.04), pbr("plastered_wall_04", 3.0, Color("7fa8b0"), {"so_relevo": true}), false, Vector3(0, yaw, 0))
	for x: float in [-larg * 0.32, larg * 0.32]:
		caixa(Vector3(5.0, 2.7, 0.08), p + b * Vector3(x, 1.35, 0.10), ferro, false, Vector3(0, yaw, 0))
	caixa(Vector3(3.2, 2.7, 0.10), p + b * Vector3(0, 1.35, 0.10), liso(Color("2c3a40"), 0.12, 0.2), false, Vector3(0, yaw, 0))
	caixa(Vector3(4.6, 0.18, 1.8), p + b * Vector3(0, 3.0, 0.9), pbr("concrete_wall_006", 1.6), false, Vector3(0, yaw, 0))
	placa("BLOCO " + letra, p + b * Vector3(0, 3.55, 0.12), yaw, 0.60, Color("f6efdc"), "Oswald")
	_letreiro(p + b * Vector3(larg * 0.5 - 4.0, TELHADO + 0.5, -1.2), yaw, letra)
	interagir(p + b * Vector3(0, 1.4, 0.5), Vector3(3.0, 2.2, 0.9).abs() if absf(sin(yaw)) < 0.5 else Vector3(0.9, 2.2, 3.0), "PORTARIA DO BLOCO %s — ABRIR" % letra, func() -> void:
		main.tocar("trancado", -10.0)
		main.legenda("Pintada. A porta, a maçaneta, a correspondência embaixo da porta. Pintadas."))


## A letra do bloco no telhado, recortada contra o céu de tinta.
func _letreiro(p: Vector3, yaw: float, letra: String) -> void:
	var b := Basis(Vector3.UP, yaw)
	var fer := liso(Color("6a6a64"), 0.6, 0.4)
	for x: float in [-1.3, 1.3]:
		caixa(Vector3(0.14, 1.6, 0.14), p + b * Vector3(x, 0.8, -0.25), fer, false, Vector3(0, yaw, 0))
		caixa(Vector3(0.10, 0.10, 1.9), p + b * Vector3(x, 0.9, -1.0), fer, false, Vector3(0.75, yaw, 0))
	caixa(Vector3(3.4, 0.14, 0.14), p + b * Vector3(0, 1.45, -0.25), fer, false, Vector3(0, yaw, 0))
	letras(letra, p + b * Vector3(0, 3.6, 0), yaw, 4.6, liso(Color("d8573c"), 0.5), 0.35, "AlfaSlabOne")


## Varandas, janelas e a vida de cada um. fora: retângulos (Rect2 em x, y do prédio) sem enfeite.
## A coluna da escada é de cobogó.
func _fachada(p: Vector3, yaw: float, larg: float, desde := 0, fora := []) -> void:
	var b := Basis(Vector3.UP, yaw)
	var gr := Vector3(0, yaw, 0)
	var g := RandomNumberGenerator.new()
	g.seed = absi(int(p.x * 3.0 + p.z * 7.0)) + 77
	var laje := liso(Color("cdbd98"), 0.9)
	var cob := _estampado("cj_cobogo.jpg", 1.0, 0.85)
	var n := int(larg / 4.0)
	var torre := [3] if n % 2 == 1 else [1, n - 2]
	var ts := {}
	for f in range(desde, 8):
		var y := 4.5 + f * 3.0
		caixa(Vector3(larg, 0.16, 0.12), p + b * Vector3(0, y - 0.07, 0.05), laje, false, gr)
		for k in n:
			var x := (k - (n - 1) * 0.5) * (larg / n)
			if k in torre:
				caixa(Vector3(2.4, 2.84, 0.10), p + b * Vector3(x, y + 1.43, 0.03), cob, false, gr)
				continue
			var pula := false
			for r: Rect2 in fora:
				pula = pula or r.has_point(Vector2(x, y + 1.0))
			if pula:
				continue
			var var_ := k % 2 == 0
			var nome := "f02_cj_%s_%d" % ["varanda" if var_ else "janela", 1 + g.randi() % 4]
			if not ts.has(nome):
				var vazio: Array[Transform3D] = []
				ts[nome] = vazio
			(ts[nome] as Array[Transform3D]).append(Transform3D(b, p + b * Vector3(x, y + (0.0 if var_ else 0.92), 0.0)))
			# gente recortada em papelão atrás de alguns vidros
			if (f * 5 + k * 3 + int(larg)) % 11 == 0:
				esfera(Vector3(0.13, 0.17, 0.01), p + b * Vector3(x + 0.35, y + 1.72, 0.035), liso(Color("6a5442"), 1.0), false, gr)
				caixa(Vector3(0.44, 0.42, 0.012), p + b * Vector3(x + 0.35, y + 1.36, 0.035), liso(Color("6a5442"), 1.0), false, gr)
	for x: float in [-larg * 0.5 + 0.35, larg * 0.5 - 0.35]:           # calhas
		tubo(PackedVector3Array([p + b * Vector3(x, 4.4, 0.10), p + b * Vector3(x, TELHADO, 0.10)]), 0.055, liso(Color("c8bca0"), 0.6), false, false, 8)
	for nome: String in ts:
		espalhar(nome, ts[nome], {"bruto": true})


## O BLOCO F de verdade: oco, com a portaria, o corredor e a casa dela dentro.
func _nosso_bloco() -> void:
	var m := _reboco()
	var z := -35.0
	parede(Vector3(-20, 0, z), Vector3(-12.2, 0, z), 5.3, 0.24, pbr("plastered_wall_04", 3.0, Color("7fa8b0"), {"so_relevo": true}))
	parede(Vector3(-20, 5.3, z), Vector3(20, 5.3, z), Y3 - 5.3, 0.24, m)
	# 3º andar: porta-balcão, janela da sala e janela do quarto
	parede(Vector3(-20, Y3, z), Vector3(20, Y3, z), 3.0, 0.24, m, [{"em": 20.6, "larg": 2.2, "alt": 2.25}, {"em": 24.6, "larg": 1.9, "alt": 1.3, "base": 0.95}, {"em": 13.4, "larg": 1.6, "alt": 1.2, "base": 1.0}], {"moldura": liso(Color("f0ebdc"), 0.5), "larg_moldura": 0.09})
	parede(Vector3(-20, Y3 + 3.0, z), Vector3(20, Y3 + 3.0, z), TELHADO - Y3 - 3.0, 0.24, m)
	for x: float in [-20.0, 20.0]:
		parede(Vector3(x, 5.3 if x > 0.0 else 0.0, -49), Vector3(x, 5.3 if x > 0.0 else 0.0, -35), TELHADO - (5.3 if x > 0.0 else 0.0), 0.24, m)
	parede(Vector3(20, 5.3, -51.2), Vector3(-20, 5.3, -51.2), TELHADO - 5.3, 0.24, m)
	_fachada(Vector3(0, 0, z + 0.12), 0.0, 40.0, 1, [Rect2(-9.6, 10.0, 17.4, 3.4)])
	_letreiro(Vector3(16.0, TELHADO + 0.9, z - 1.2), 0.0, "F")
	for k: float in [-1.0, 1.0]:                                       # a cigarra pintada nas empenas
		quadro("cj_empena.jpg", Vector3(k * 20.135, 17.0, -43.1), k * PI * 0.5, Vector2(10.4, 22.4))
		quadro("cj_empena.jpg", Vector3(k * 20.02, 15.0, 41.5), k * PI * 0.5, Vector2(12.0, 25.8))
	# teto da portaria e da padaria (visto da varanda)
	piso(-12.3, -35.1, 12.3, -27.6, 5.35, pbr("concrete_floor_worn_001", 2.4, Color("b0a898")), 0.3)
	piso(12.3, -35.1, 31.3, -31.6, 5.35, pbr("concrete_floor_worn_001", 2.4, Color("b0a898")), 0.3)
	piso(20.0, -46.4, 31.3, -35.0, 5.35, pbr("concrete_floor_worn_001", 2.4, Color("b0a898")), 0.3)


# ================================================================= i1: portaria
func _portaria() -> void:
	var par := _par()
	var bar := _barrado()
	piso(-12.3, -41.0, 12.3, -27.9, 0.0, _granilite())
	teto(-12.0, -40.8, 12.0, -28.0, 5.0, _cal(), 0.2)
	var o := {"rodape": bar, "alt_rodape": 1.35}
	parede(Vector3(-12, 0, -28), Vector3(-12, 0, -40.8), 5.0, 0.24, par, [], o)
	parede(Vector3(12, 0, -40.8), Vector3(12, 0, -28), 5.0, 0.24, par, [], o)
	parede(Vector3(-12, 0, -40.8), Vector3(12, 0, -40.8), 5.0, 0.24, par, [{"em": 10.0, "larg": 3.0, "alt": 2.7}], o)
	# frente de vidro com a porta aberta
	parede(Vector3(12, 0, -28), Vector3(-12, 0, -28), 5.0, 0.24, par, [{"em": 12.0, "larg": 3.2, "alt": 3.0}, {"em": 5.2, "larg": 6.4, "alt": 3.0, "base": 0.6}, {"em": 18.8, "larg": 6.4, "alt": 3.0, "base": 0.6}], {"moldura": liso(Color("5f93a2"), 0.5, 0.2), "larg_moldura": 0.10})
	for x: float in [-6.8, 6.8]:
		caixa(Vector3(6.4, 3.0, 0.02), Vector3(x, 2.1, -28.0), vidro(Color(0.72, 0.82, 0.82, 0.10)), false, Vector3.ZERO, "vidro")
		bloqueio(Vector3(6.4, 4.0, 0.1), Vector3(x, 2.0, -28.0), Vector3.ZERO, true)
		for i in 3:
			caixa(Vector3(0.06, 3.0, 0.08), Vector3(x - 1.6 + i * 1.6, 2.1, -28.0), liso(Color("5f93a2"), 0.5, 0.2), false)
	caixa(Vector3(7.0, 0.22, 3.4), Vector3(0, 3.5, -26.4), pbr("concrete_wall_006", 1.6))
	for x: float in [-3.2, 3.2]:
		cilindro(0.11, 3.4, Vector3(x, 1.7, -25.0), liso(Color("5f93a2"), 0.45, 0.2))
	placa("BLOCO F", Vector3(0, 4.25, -27.85), 0.0, 0.62, Color("5a7a80"), "Oswald")
	# balcão do porteiro
	var mad := pbr("dark_wood", 1.8, Color("b89878"))
	caixa(Vector3(3.6, 1.05, 0.55), Vector3(7.4, 0.525, -36.4), mad)
	caixa(Vector3(3.8, 0.06, 0.70), Vector3(7.4, 1.08, -36.4), pbr("marble_01", 1.4))
	caixa(Vector3(0.55, 1.05, 2.4), Vector3(9.0, 0.525, -37.6), mad)
	modelo("wooden_chair", Vector3(7.4, 0, -38.2), PI, {"alt": 1.0, "colide": ""})
	modelo("ash_pocket_radio", Vector3(6.4, 1.11, -36.4), 0.3, {"colide": "", "alt": 0.24})
	modelo("ap_mug", Vector3(8.1, 1.11, -36.3), 0.8, {"colide": ""})
	for i in 24:
		caixa(Vector3(0.20, 0.16, 0.02), Vector3(6.0 + (i % 8) * 0.34, 1.9 + floorf(i / 8.0) * 0.32, -40.66), liso(Color("c8a868"), 0.6), false)
	placa("CHAVES", Vector3(7.2, 2.95, -40.66), 0.0, 0.16, Color("4a5a58"))
	interagir(Vector3(7.4, 1.3, -36.2), Vector3(3.4, 0.8, 0.8), "BALCÃO — OLHAR", func() -> void:
		main.falas([["O café tá quente. O porteiro não tá.", 2.6], ["Nunca tá, no domingo.", 2.0]]))
	# sofá, plantas, mural
	modelo("painted_wooden_sofa", Vector3(-8.6, 0, -39.8), 0.0)
	modelo("ap_coffee_table", Vector3(-8.6, 0, -38.0), 0.0)
	for p: Array in [[Vector3(-11.0, 0, -28.9), 1.5], [Vector3(11.0, 0, -28.9), 1.35], [Vector3(-5.6, 0, -40.1), 1.2], [Vector3(4.0, 0, -40.1), 1.3]]:
		modelo("potted_plant_01", p[0], p[1], {"alt": p[1]})
	for p: Vector3 in [Vector3(-4.0, 3.1, -30.0), Vector3(4.0, 3.1, -30.0), Vector3(-9.4, 3.0, -33.6)]:
		modelo("f02_samambaia", p, p.x, {"colide": ""})
		caixa(Vector3(0.01, 0.9, 0.01), p + Vector3(0, 1.45, 0), liso(Color("d8c8a0")), false)
	modelo("f02_bicicleta", Vector3(-11.3, 0, -37.4), 0.12, {"colide": "", "tinta": Color(0.9, 1.2, 0.6)})
	# painel de azulejo: os quartos de círculo giram ao acaso, menos no meio
	var az := StandardMaterial3D.new()
	az.albedo_texture = load("res://assets/fita02/tex/cj_azulejo.jpg")
	az.normal_enabled = true
	az.normal_texture = load("res://assets/fita02/tex/cj_azulejo_n.png")
	az.roughness = 0.22
	var qa := QuadMesh.new()
	qa.size = Vector2(8.24, 3.60)
	malha(qa, Transform3D(Basis.IDENTITY, Vector3(-7.8, 3.17, -40.655)), az)
	interagir(Vector3(-7.8, 2.0, -40.4), Vector3(6.0, 1.4, 0.7), "PAINEL DE AZULEJO — OLHAR", func() -> void:
		main.falas([["De perto é quarto de círculo. De longe é uma cigarra.", 3.0], ["Faltam três peças. Lá em casa também faltavam.", 2.6]]))
	# elevador parado no treze
	modelo("f02_elevador", Vector3(-11.87, 0, -34.2), PI * 0.5, {"bruto": true, "colide": "caixa"})
	caixa(Vector3(0.012, 0.30, 0.62), Vector3(-11.72, 1.55, -34.2), liso(Color("f4eede"), 0.9), false)
	placa("PARADO\nDESDE DOMINGO", Vector3(-11.71, 1.55, -34.2), PI * 0.5, 0.17, Color("a8382c"), "SpecialElite-Regular")
	interagir(Vector3(-11.5, 1.4, -34.2), Vector3(0.6, 1.6, 1.3), "ELEVADOR — CHAMAR", func() -> void:
		main.tocar("trancado", -14.0, 1.3)
		main.legenda("O ponteiro tá no treze. O prédio tem oito andares.", 3.0))
	for x: float in [-4.7, 4.7]:                                       # pilares de pastilha
		cilindro(0.34, 5.0, Vector3(x, 2.5, -34.0), Fita02Azulejo.mat({"peca": Vector2(0.034, 0.034), "junta": 0.003, "desenho": 3, "cor": Color("8fbcae"), "cor2": Color("5f98a0"), "rejunte": Color("d8d0bc"), "varia": 0.12, "rug": 0.22}))
	caixa(Vector3(0.05, 1.3, 2.2), Vector3(11.84, 1.9, -33.0), pbr("plywood", 1.2, Color("c8a880")), false)
	for t: Array in [["MISSA DAS 11\n(SEMPRE)", 0.6, 2.2], ["PROIBIDO MUDAR\nAOS DOMINGOS", 0.0, 1.75], ["PERDEU-SE UMA FILHA.\nQUEM ACHAR, ALIMENTE.", -0.62, 2.05]]:
		caixa(Vector3(0.012, 0.38, 0.52), Vector3(11.80, t[2], -33.0 + float(t[1])), liso(Color("f4efe0"), 0.95), false)
		placa(t[0], Vector3(11.785, t[2], -33.0 + float(t[1])), -PI * 0.5, 0.10, Color("3a3a34"), "SpecialElite-Regular")
	interagir(Vector3(11.7, 1.9, -33.0), Vector3(0.4, 1.3, 2.2), "MURAL — LER", func() -> void:
		main.falas([["“Perdeu-se uma filha. Quem achar, alimente.”", 3.0], ["É a letra dela.", 2.2]])
		main.anotar("mural_i1", "Portaria do BLOCO F: “Perdeu-se uma filha. Quem achar, alimente.” A letra é da minha mãe."))
	# vinte e um pares de sapato apontando para dentro
	caixa(Vector3(5.2, 0.014, 2.2), Vector3(-3.8, 0.008, -38.7), pbr("rubber_tiles", 1.2, Color("9a8a78"), {"so_relevo": true}), false)
	var cs := [Color("7a4a30"), Color("2a2a2e"), Color("e8e0d0"), Color("a83a3a"), Color("3a5a8a"), Color("c8a050"), Color("5a6a4a")]
	for i in 21:
		modelo("f02_sapato", Vector3(-6.0 + (i % 7) * 0.72 + 0.06 * sin(i * 3.7), 0.016, -39.4 + floorf(i / 7.0) * 0.62), 0.10 * sin(i * 2.3), {"colide": "", "tinta": cs[(i * 5) % 7], "esc": 0.74 + 0.09 * ((i * 3) % 5)})
	interagir(Vector3(-3.8, 0.3, -38.7), Vector3(5.2, 0.6, 2.2), "SAPATOS — OLHAR", func() -> void:
		main.falas([["Vinte e um pares. Todos apontando pra dentro.", 3.0], ["Ninguém calçou pra sair.", 2.4]])
		main.anotar("sapatos_i1", "Portaria: vinte e um pares de sapato no tapete, todos virados para dentro. Ninguém saiu."))
	# interfone
	caixa(Vector3(0.34, 0.52, 0.06), Vector3(1.0, 1.50, -40.66), liso(Color("c8ccca"), 0.35, 0.6), false)
	for i in 8:
		caixa(Vector3(0.05, 0.03, 0.012), Vector3(0.92 + (i % 2) * 0.16, 1.62 - floorf(i / 2.0) * 0.065, -40.62), liso(Color("2a2c2c")), false)
	placa("INTERFONE", Vector3(1.0, 1.84, -40.66), 0.0, 0.10, Color("4a5a58"))
	interagir(Vector3(1.0, 1.50, -40.5), Vector3(0.6, 0.8, 0.4), "INTERFONE — CHAMAR O 34", _interfone)
	# E10: a escada de incêndio do hotel
	porta_falsa(Vector3(-11.87, 0, -31.0), PI * 0.5, Color("a83a30"), "SAÍDA DE INCÊNDIO")
	passagem("E10", Vector3(-11.6, 1.05, -31.0), Vector3(0.7, 2.1, 1.2), "ESCADA DE INCÊNDIO — VOLTAR AO HOTEL", Vector3(-10.0, 0.05, -31.0), -PI * 0.5, Vector3(-11.86, 1.6, -29.6), PI * 0.5)
	for p: Vector3 in [Vector3(-8, 4.2, -36), Vector3(0, 4.2, -31.4), Vector3(8, 4.2, -36)]:
		modelo("f02_globo_teto", p + Vector3(0, 0.80, 0), 0.0, {"bruto": true, "colide": "", "esc": 1.7})
		luz(p, Color("ffe2b4"), 1.0, 8.5)


func porta_falsa(em: Vector3, yaw: float, cor: Color, nome := "") -> void:
	var b := Basis(Vector3.UP, yaw)
	var gr := Vector3(0, yaw, 0)
	caixa(Vector3(0.96, 2.10, 0.05), em + b * Vector3(0, 1.05, 0.01), liso(cor, 0.5), false, gr)
	for x: float in [-0.53, 0.53]:
		caixa(Vector3(0.10, 2.20, 0.10), em + b * Vector3(x, 1.10, 0.01), liso(Color("efe8d6"), 0.5), false, gr)
	caixa(Vector3(1.16, 0.10, 0.10), em + b * Vector3(0, 2.15, 0.01), liso(Color("efe8d6"), 0.5), false, gr)
	caixa(Vector3(0.34, 0.05, 0.05), em + b * Vector3(0.18, 1.02, 0.06), liso(Color("c0c4c4"), 0.3, 0.8), false, gr)
	if nome != "":
		caixa(Vector3(1.16, 0.20, 0.03), em + b * Vector3(0, 2.34, 0.0), liso(Color("9a2f26"), 0.5), false, gr)
		placa(nome, em + b * Vector3(0, 2.34, 0.018), yaw, 0.13, Color("f0e8d4"))


func _interfone() -> void:
	main.tocar("interfone", -6.0)
	if main.marcado("interfone"):
		await main.ligacao([["aurora", "Tá subindo? A mesa tá posta."]], "aurora")
		return
	await main.ligacao([
		["", "…Alô? Mãe?"], ["aurora", "Filha! Até que enfim. Sobe, tá esfriando."], ["", "Mãe. Que andar é esse? A gente não mora no treze."],
		["aurora", "BLOCO F, trinta e quatro. Terceiro andar. Tu esqueceu até o endereço?"], ["", "Aqui embaixo todos os blocos são iguais."],
		["aurora", "São. Então presta atenção: se tiver qualquer coisa fora do lugar, não é a nossa casa. Volta por onde veio."], ["", "E se tiver tudo certo?"], ["aurora", "Aí segue até o fim do corredor. Lava a mão antes de sentar."]], "aurora")
	main.marcar("interfone")
	main.anotar("regra_blocos", "Minha mãe, no interfone: BLOCO F, 34. Se tiver qualquer coisa fora do lugar no corredor, não é a nossa casa: voltar por onde vim. Se estiver tudo certo, seguir até o fim.")
	main.falas([["É a voz dela.", 2.0], ["É a voz dela e ela me mandou lavar a mão. Fita, eu tô em apuros.", 3.4]])
	_objetivo()


# ================================================================= hall e escadas
func _hall() -> void:
	var par := _par()
	var o := {"rodape": _barrado(), "alt_rodape": 1.35}
	piso(-14.0, -46.3, 13.2, -40.7, 0.0, _granilite())
	teto(-14.0, -46.2, 13.0, -40.9, 2.8, _cal(), 0.2)
	parede(Vector3(-14, 0, -46.2), Vector3(13, 0, -46.2), 2.8, 0.2, par, [{"em": 10.0, "larg": 1.8, "alt": 2.3}], o)
	parede(Vector3(13, 0, -40.9), Vector3(13, 0, -46.2), 2.8, 0.2, par, [{"em": 2.7, "larg": 1.7, "alt": 2.3}], o)
	parede(Vector3(-14, 0, -44.0), Vector3(-14, 0, -40.9), 2.8, 0.2, par, [], o)
	parede(Vector3(-14, 0, -40.92), Vector3(-12, 0, -40.92), 2.8, 0.2, par, [], o)
	placa("PADARIA  ›", Vector3(12.88, 2.48, -43.6), -PI * 0.5, 0.20, Color("9a4a30"))
	placa("CORRESPONDÊNCIA", Vector3(-4.0, 2.48, -46.08), 0.0, 0.18, Color("4a5a58"))
	placa("‹  ESCADA · ANDARES", Vector3(-12.2, 2.35, -46.08), 0.0, 0.18, Color("4a5a58"))
	for x: float in [-9.0, 0.0, 9.0]:
		modelo("f02_globo_teto", Vector3(x, 2.80, -43.6), 0.0, {"bruto": true, "colide": ""})
		luz(Vector3(x, 2.35, -43.6), Color("ffe2b4"), 0.8, 6.5)
	_cobogo_aceso(Transform3D(Basis.IDENTITY, Vector3(7.4, 0.62, -46.09)), Vector2i(8, 2), Vector2(0.78, 0.82), Vector3(0, -0.5, 3.4), 7.0)
	modelo("potted_plant_02", Vector3(12.0, 0, -45.6), 0.4)
	modelo("korean_fire_extinguisher_01", Vector3(3.2, 0, -45.9), 0.0, {"colide": ""})
	modelo("hand_truck", Vector3(1.6, 0, -41.5), 2.9)
	modelo("ash_bench", Vector3(-9.4, 0, -41.5), 0.0)


## Uma caixa de escada completa: piso no meio, um lance que sobe e outro que desce, com meio patamar e pisos falsos.
## Todas são iguais por transformação rígida: é isso que permite a emenda.
func _caixa_escada(c: String) -> void:
	var t: Transform3D = _caixas[c]
	var yaw := t.basis.get_euler().y
	var gr := Vector3(0, yaw, 0)
	var p := func(v: Vector3) -> Vector3: return t * v
	var par := _par()
	var deg := pbr("marble_mosaic_tiles", 0.8, Color("cfc0a8"), {"so_relevo": true, "rug": 0.6})
	var cima := c != "T"
	var baixo := c != "H"
	var y0 := -3.15 if baixo else 0.0
	var y1 := 5.8 if cima else 2.8
	var h := y1 - y0
	var ym := (y0 + y1) * 0.5
	# casca: fundo, lados (o lado +x abre para o corredor em cada piso) e miolo
	caixa(Vector3(3.0, h, 0.2), p.call(Vector3(0, ym, 5.6)), par, true, gr)
	caixa(Vector3(3.0, h, 0.2), p.call(Vector3(0, ym, -1.2)), par, true, gr)
	caixa(Vector3(0.2, h, 7.0), p.call(Vector3(-1.5, ym, 2.2)), par, true, gr)
	caixa(Vector3(0.2, h, 4.5), p.call(Vector3(1.5, ym, 3.35)), par, true, gr)
	caixa(Vector3(0.14, h, 3.0), p.call(Vector3(0, ym, 2.6)), par, true, gr)
	if c != "T":
		caixa(Vector3(3.2, 0.2, 7.0), p.call(Vector3(0, y1 + 0.1, 2.2)), par, true, gr)
	var pisos := [0.0]
	if cima:
		pisos.append(3.0)
	if baixo:
		pisos.append(-3.0)
	for y: float in pisos:
		caixa(Vector3(3.0, 0.15, 2.3), p.call(Vector3(0, y - 0.075, -0.05)), deg, true, gr)
		# verga e o começo de corredor (falso nos pisos ±3)
		if y1 - y > 2.35:
			caixa(Vector3(0.2, minf(y1 - y, 3.0) - 2.3, 2.3), p.call(Vector3(1.5, y + 2.3 + (minf(y1 - y, 3.0) - 2.3) * 0.5, 0)), par, false, gr)
		if y != 0.0:
			caixa(Vector3(2.6, 0.15, 2.3), p.call(Vector3(2.8, y - 0.075, 0)), deg, true, gr)
			caixa(Vector3(0.1, 2.8, 2.3), p.call(Vector3(4.0, y + 1.4, 0)), par, true, gr)
			for z: float in [-1.15, 1.15]:
				caixa(Vector3(2.6, 2.8, 0.1), p.call(Vector3(2.8, y + 1.4, z)), par, true, gr)
			caixa(Vector3(2.6, 0.1, 2.3), p.call(Vector3(2.8, y + 2.85, 0)), par, false, gr)
		luz(p.call(Vector3(0.3, y + 2.3, 0)), Color("ffe6bc"), 1.0, 4.6)
		var tx := {"H": "TÉRREO", "T": "TELHADO"}.get(c, "") as String
		var pl := placa(tx, p.call(Vector3(0, y + 1.75, -1.08)), yaw, 0.26, Color("4a6a70"))
		pl.set_meta("falso", y != 0.0)
		if not _placas.has(c):
			_placas[c] = []
		_placas[c].append(pl)
	for m: float in ([1.5] if cima else []) + ([-1.5] if baixo else []):
		caixa(Vector3(3.0, 0.15, 1.5), p.call(Vector3(0, m - 0.075, 4.85)), deg, true, gr)
		luz(p.call(Vector3(0, m + 2.1, 4.9)), Color("ffe6bc"), 0.6, 4.6)
		_cobogo_aceso(t * Transform3D(Basis(Vector3.UP, PI), Vector3(0, m + 0.52, 5.5)), Vector2i(3, 2), Vector2(0.88, 0.78), Vector3(0, -0.9, 2.4), 6.0)
		cilindro(0.13, 0.05, p.call(Vector3(0, m + 2.35, 5.47)), liso(Color("fff2d8"), 0.5, 0.0, 2.0), false, Vector3(PI * 0.5, yaw, 0))
	# lances: o de -x vai de um piso ao meio patamar; o de +x, do meio patamar ao piso de cima
	if cima:
		escada_reta(p.call(Vector3(-0.72, 0.0, 1.1)), yaw + PI, 1.36, 1.5, 3.0, deg)
		escada_reta(p.call(Vector3(0.72, 1.5, 4.1)), yaw, 1.36, 1.5, 3.0, deg)
	if baixo:
		escada_reta(p.call(Vector3(0.72, -1.5, 4.1)), yaw, 1.36, 1.5, 3.0, deg)
		escada_reta(p.call(Vector3(-0.72, -3.0, 1.1)), yaw + PI, 1.36, 1.5, 3.0, deg)
	# corrimão
	var fer := liso(Color("5f93a2"), 0.4, 0.3)
	for q: Array in ([[-0.12, 0.0, 1.5], [0.12, 3.0, 1.5]] if cima else []) + ([[0.12, 0.0, -1.5], [-0.12, -3.0, -1.5]] if baixo else []):
		tubo(PackedVector3Array([p.call(Vector3(q[0], float(q[1]) + 0.92, 1.1)), p.call(Vector3(q[0], float(q[2]) + 0.92, 4.1))]), 0.022, fer, false, false, 8)
	if c == "T":
		_casinha(t)


## Onde ela está na escada: [caixa, meio patamar (+1/-1), x local].
func _onde() -> Array:
	var j: Vector3 = main.player.global_position
	for c: String in _caixas:
		var l: Vector3 = (_caixas[c] as Transform3D).affine_inverse() * j
		if absf(l.x) < 1.5 and l.z > 3.9 and l.z < 5.7:
			for m: int in [1, -1]:
				if absf(l.y - 1.5 * m) < 0.6:
					return [c, m, l.x]
	return []


func _physics_process(_delta: float) -> void:
	if main == null or main.andar != self or main.player == null or main.trocando:
		return
	var p: Vector3 = main.player.global_position
	if p.y > Y3 - 1.0 and p.y < Y3 + 2.0 and absf(p.x) < 12.6 and absf(p.z - ZC) < 1.3 and not _entrou:
		_entrou = true
		if predio == 5 and not main.marcado("casa_achada"):
			main.marcar("casa_achada")
			main.falas([["BLOCO F.", 1.6], ["Tudo no lugar. Até a samambaia torta.", 2.6]])
			_objetivo()
		elif not main.marcado("viu_corredor"):
			main.marcar("viu_corredor")
			main.falas([["Oito portas, samambaia, minha bicicleta, o quadro feio, o relógio que não anda.", 4.2], ["Decora, Oribela.", 1.8]])
	var o := _onde()
	if o.is_empty():
		_lado_em = ""
		return
	var k := "%s%d" % [o[0], o[1]]
	if k != _lado_em:
		_antecipar(o[0])
		_lado = 0.0
	_lado_em = k
	if absf(float(o[2])) < 0.03:
		return                                     # em cima da linha: vale o último lado
	var agora := signf(float(o[2]))
	var antes := _lado
	_lado = agora
	if antes < 0.0 and agora > 0.0 and int(o[1]) == 1:
		_cruzou(o[0], true)
	elif antes > 0.0 and agora < 0.0 and int(o[1]) == -1:
		_cruzou(o[0], false)


## O bloco em que ela vai sair, se deixar o corredor por esta ponta (a chegada é sempre pela ponta A).
func _proximo(c: String) -> int:
	if predio == 5:
		return 5
	return predio + 1 if (c != "A") == (anom == "") else 0


## Põe nas placas falsas o que ela vai ler depois da emenda.
func _antecipar(c: String) -> void:
	if not _placas.has(c):
		return
	var t := "3º ANDAR\nBLOCO %s" % LETRAS[_proximo(c)]
	if c == "H":
		t = "3º ANDAR\nBLOCO %s" % ("F" if main.marcado("casa_achada") else "A")
	for pl: Label3D in _placas[c]:
		if pl.get_meta("falso"):
			pl.text = t


func _leva(de: String, m_de: int, para: String, m_para: int) -> void:
	emendar((_caixas[de] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(0, 1.5 * m_de, 0)), (_caixas[para] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(0, 1.5 * m_para, 0)))
	_lado_em = ""
	_entrou = false


func _cruzou(c: String, subindo: bool) -> void:
	var m := 1 if subindo else -1
	if c == "H":
		_volta = ["H", 1, predio, anom]
		predio = 5 if main.marcado("casa_achada") else 0
		_sortear()
		_leva("H", 1, "A", -1)
		return
	if c == "T":
		_volta = ["T", -1, 5, ""]
		predio = 5
		_sortear()
		_leva("T", -1, "A", 1)
		return
	if not _entrou and not _volta.is_empty() and c == "A":
		# deu meia-volta na escada sem ver o corredor: volta para onde estava
		var v := _volta
		_volta = []
		predio = v[2]
		anom = v[3]
		_aplicar()
		_leva("A", m, v[0], v[1])
		return
	if predio == 5:
		if not subindo:
			_leva(c, m, "H", 1)
		elif main.marcado("recusa"):
			_leva(c, m, "T", -1)
		else:
			_leva(c, m, "A", -1)
			main.legenda("Subi e saí no mesmo corredor. Entendi, mãe. Já vou.")
		return
	if predio == 0 and c == "A" and not subindo:
		_leva("A", -1, "H", 1)
		return
	_volta = [c, m, predio, anom]
	var certo := (c != "A") == (anom == "")
	var tinha := anom
	predio = _proximo(c)
	if certo:
		if tinha != "" and not main.marcado("dedo_" + tinha):
			main.marcar("dedo_" + tinha)
			main.legenda(DEDUROU[tinha], 3.4)
	else:
		main.tocar("susto_2", -20.0, 0.7)
		main.legenda("BLOCO A de novo. %s" % ("Tinha alguma coisa errada e eu passei reto." if tinha != "" else "Tava tudo certo. Voltei à toa."), 3.6)
	_sortear()
	_leva(c, m, "A", -m)


## Escolhe o que está fora do lugar neste bloco. No A nunca há nada: é onde se decora o corredor.
func _sortear(primeira := false) -> void:
	anom = ""
	if not primeira and predio > 0 and predio < 5 and _g.randf() < 0.68:
		if _saco.is_empty():
			_saco = ANOMALIAS.duplicate()
			for i in range(_saco.size() - 1, 0, -1):
				var j := _g.randi_range(0, i)
				var x: String = _saco[i]
				_saco[i] = _saco[j]
				_saco[j] = x
		anom = _saco.pop_back()
	_aplicar()


# ================================================================= i2: o corredor que se repete
func _no(malha_: Mesh, em: Vector3, m: Material, giro := Vector3.ZERO, pai: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malha_
	mi.material_override = m
	mi.position = em
	mi.rotation = giro
	(pai if pai != null else self as Node3D).add_child(mi)
	return mi


func _bx(t: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = t
	return b


func _corredor() -> void:
	var par := _par()
	var o := {"rodape": _barrado(), "alt_rodape": 1.35}
	piso(-14.0, -46.3, 14.0, -43.9, Y3, pbr("checkered_pavement_tiles", 1.5, Color("d8c8b0"), {"rug": 0.55}), 0.2)
	teto(-14.0, -46.3, 14.0, -43.9, Y3 + 2.8, _cal(), 0.2)
	parede(Vector3(-14, Y3, -46.3), Vector3(14, Y3, -46.3), 2.8, 0.2, par, [], o)
	parede(Vector3(14, Y3, -43.9), Vector3(-14, Y3, -43.9), 2.8, 0.2, par, [{"em": 15.0, "larg": 1.0, "alt": 2.12}], o)
	var cor := Color("7a4a34")
	var nums := {}
	for i in 8:
		var norte := i % 2 == 0
		var x: float = [-10.5, -10.5, -3.6, -1.0, 3.6, 5.6, 10.5, 10.5][i]
		var em := Vector3(x, Y3, -46.18 if norte else -44.02)
		var yaw := 0.0 if norte else PI
		var b := Basis(Vector3.UP, yaw)
		modelo("f02_batente_ap", em - b * Vector3(0, 0, 0.02), yaw, {"bruto": true, "colide": ""})
		if i != 3:
			modelo("f02_folha_ap", em - b * Vector3(0, 0, 0.004), yaw, {"bruto": true, "colide": ""})
		nums[31 + i] = placa(str(31 + i), em + b * Vector3(0, 1.72, 0.052 if i != 3 else 0.12), yaw, 0.15, Color("e8c878"), "Oswald")
		var olho := _no(_esf_malha(0.022), em + b * Vector3(0, 1.52, 0.048), liso(Color("1a1a1a"), 0.1, 0.5))
		olho.set_meta("olho", true)
		var cap := _no(_bx(Vector3(0.74, 0.02, 0.44)), em + b * Vector3(0, 0.012, 0.36), pbr("curly_teddy_natural", 0.5, Color("6a5038")))
		if i == 3:
			_an["capacho"] = placa("BEM-VINDA", em + b * Vector3(0, 0.026, 0.36), yaw, 0.11, Color("e8dcc0"), "Oswald")
			(_an["capacho"] as Label3D).rotation = Vector3(-PI * 0.5, yaw + PI, 0)
			cap.position.y = Y3 + 0.012
	_an["num36"] = nums[36]
	# as coisas que ela decora
	_an["samambaia"] = modelo("f02_samambaia", Vector3(1.4, Y3 + 1.55, -44.5), 0.6, {"colide": ""})
	_an["bicicleta"] = modelo("f02_bicicleta", Vector3(0.6, Y3, -45.92), PI * 0.5, {"colide": ""})
	var q := Node3D.new()
	q.position = Vector3(-7.0, Y3 + 1.62, -46.17)
	add_child(q)
	_no(_bx(Vector3(0.98, 0.76, 0.03)), Vector3.ZERO, pbr("dark_wood", 0.8), Vector3.ZERO, q)
	var qm := QuadMesh.new()
	qm.size = Vector2(0.86, 0.645)
	_no(qm, Vector3(0, 0, 0.02), imagem("res://assets/fita02/ui/con_quadro.jpg", 0.12), Vector3.ZERO, q)
	_an["quadro"] = q
	var rl := Node3D.new()
	rl.position = Vector3(7.0, Y3 + 2.0, -46.17)
	add_child(rl)
	var disco := CylinderMesh.new()
	disco.top_radius = 0.19
	disco.bottom_radius = 0.19
	disco.height = 0.05
	_no(disco, Vector3.ZERO, liso(Color("a83a30"), 0.4), Vector3(PI * 0.5, 0, 0), rl)
	var mostr := disco.duplicate() as CylinderMesh
	mostr.top_radius = 0.165
	mostr.bottom_radius = 0.165
	_no(mostr, Vector3(0, 0, 0.004), liso(Color("f4eede"), 0.6), Vector3(PI * 0.5, 0, 0), rl)
	for i in 12:
		var a := TAU * i / 12
		_no(_bx(Vector3(0.010, 0.028 if i % 3 else 0.042, 0.004)), Vector3(sin(a) * 0.14, cos(a) * 0.14, 0.032), liso(Color("2a2a28")), Vector3(0, 0, -a), rl)
	_ponteiros = Node3D.new()
	_ponteiros.position.z = 0.036
	rl.add_child(_ponteiros)
	for w_: Array in [[0.085, 0.014, deg_to_rad(320.0)], [0.125, 0.009, deg_to_rad(240.0)]]:      # 10h40
		var n := Node3D.new()
		n.rotation.z = -float(w_[2])
		_ponteiros.add_child(n)
		_no(_bx(Vector3(w_[1], w_[0], 0.004)), Vector3(0, float(w_[0]) * 0.45, 0), liso(Color("1c1c1a")), Vector3.ZERO, n)
	_an["extintor"] = modelo("korean_fire_extinguisher_01", Vector3(12.6, Y3, -45.95), 0.0, {"colide": ""})
	_an["extintor_azul"] = modelo("korean_fire_extinguisher_01", Vector3(12.6, Y3, -45.95), 0.0, {"colide": "", "tinta": Color(0.12, 0.45, 1.9)})
	for i in 2:
		_garrafa(Vector3(-9.75 + i * 0.13, Y3, -44.22), self)
	var fila := Node3D.new()
	add_child(fila)
	for i in 9:
		_garrafa(Vector3(-8.6 + i * 1.35, Y3, -45.2 + 0.1 * (i % 2)), fila)
	_an["leite"] = fila
	# porta a mais, pegadas, vulto
	var pm := Node3D.new()
	pm.position = Vector3(7.8, Y3, -44.02)
	pm.rotation.y = PI
	add_child(pm)
	for nome: String in ["f02_batente_ap", "f02_folha_ap"]:
		var fa := cena(nome).instantiate() as Node3D
		fa.position.z = -0.02 if nome == "f02_batente_ap" else -0.004
		pm.add_child(fa)
	_an["porta_a_mais"] = pm
	var pg := Node3D.new()
	add_child(pg)
	for i in 13:
		var s := 1.0 if i % 2 == 0 else -1.0
		var pe := _no(_esf_malha(0.5), Vector3(-6.0 + i * 0.62, Y3 + 0.004, -45.1 + s * 0.13), liso(Color(0.10, 0.12, 0.13), 0.04, 0.1), Vector3(0, 0, 0), pg)
		pe.scale = Vector3(0.27, 0.006, 0.10)
	_an["pegadas"] = pg
	var vt := Node3D.new()
	vt.position = Vector3(12.9, Y3, -45.1)
	add_child(vt)
	var pc := cena("cri_aurora")
	if pc != null:
		var n := pc.instantiate() as Node3D
		vt.add_child(n)
		vt.rotation.y = PI * 0.5              # de costas para quem chega
		var ap := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap != null:
			ap.play("parado")
	_an["vulto"] = vt
	# luzes
	_an["luzes"] = []
	for i in 4:
		var x := -10.0 + i * 6.7
		cilindro(0.125, 0.03, Vector3(x, Y3 + 2.785, ZC), liso(Color("c89a48"), 0.3, 0.75), false)
		var pf := _no(_esf_malha(0.165), Vector3(x, Y3 + 2.70, ZC), liso(Color("fff2d8"), 0.5, 0.0, 2.2))
		pf.scale.y = 0.72
		var l := luz(Vector3(x, Y3 + 2.2, ZC), Color("ffd8a0"), 0.72, 7.0)
		_an["luzes"].append([pf, l])
	som3d("mus_andar", Vector3(10.5, Y3 + 1.2, -47.4), -22.0, 9.0, true, true)
	# a porta de casa
	_porta34 = porta(Vector3(-1.0, Y3, -43.9), PI, {"nome": "APARTAMENTO 34", "larg": 0.95, "alt": 2.1, "folha": "f02_folha_ap", "id": "porta_34", "aberta": main.marcado("porta_34"), "tranca": func() -> bool: return predio == 5 and main.feito("chave_casa"), "aviso": func() -> String: return "É a nossa porta, e eu sem a chave. Ficou no criado-mudo, naquele quarto sem número do hotel." if predio == 5 else "Não abre. A nossa é a do BLOCO F."})
	luz(Vector3(-1.0, Y3 + 2.2, -45.4), Color("ffdca8"), 0.6, 3.0)
	modelo("f02_batente_ap", Vector3(-1.0, Y3, -43.8), 0.0, {"bruto": true, "colide": ""})      # lado de dentro


func _esf_malha(raio: float) -> SphereMesh:
	var e := SphereMesh.new()
	e.radius = raio
	e.height = raio * 2.0
	e.radial_segments = 14
	e.rings = 8
	return e


func _garrafa(em: Vector3, pai: Node3D) -> void:
	var c := CylinderMesh.new()
	c.top_radius = 0.042
	c.bottom_radius = 0.042
	c.height = 0.17
	c.radial_segments = 14
	_no(c, em + Vector3(0, 0.085, 0), liso(Color("f4f2ea"), 0.12), Vector3.ZERO, pai)
	var g := c.duplicate() as CylinderMesh
	g.top_radius = 0.020
	g.height = 0.07
	_no(g, em + Vector3(0, 0.205, 0), liso(Color("f4f2ea"), 0.12), Vector3.ZERO, pai)
	var t := c.duplicate() as CylinderMesh
	t.top_radius = 0.024
	t.bottom_radius = 0.024
	t.height = 0.014
	_no(t, em + Vector3(0, 0.247, 0), liso(Color("c8b060"), 0.3, 0.7), Vector3.ZERO, pai)


## Arruma o corredor deste bloco: tudo no lugar, menos `anom`.
func _aplicar() -> void:
	if not _an.has("luzes"):
		return
	for c: String in ["A", "B"]:
		for pl: Label3D in _placas.get(c, []):
			pl.text = "3º ANDAR\nBLOCO %s" % LETRAS[predio]
			pl.scale.x = -1.0 if anom == "placa" else 1.0
	(_an["num36"] as Label3D).text = "34" if anom == "numero" else "36"
	var sm := _an["samambaia"] as Node3D
	sm.rotation.z = PI if anom == "samambaia" else 0.0
	sm.position.y = Y3 + (1.25 if anom == "samambaia" else 1.55)
	var bi := _an["bicicleta"] as Node3D
	bi.rotation.z = PI if anom == "bicicleta" else 0.0
	bi.position.y = Y3 + (2.76 if anom == "bicicleta" else 0.0)
	(_an["quadro"] as Node3D).rotation.z = PI if anom == "quadro" else 0.0
	(_an["extintor"] as Node3D).visible = anom != "extintor"
	(_an["extintor_azul"] as Node3D).visible = anom == "extintor"
	(_an["capacho"] as Label3D).text = "VÁ EMBORA" if anom == "capacho" else "BEM-VINDA"
	(_an["porta_a_mais"] as Node3D).visible = anom == "porta_a_mais"
	(_an["leite"] as Node3D).visible = anom == "leite"
	(_an["pegadas"] as Node3D).visible = anom == "pegadas"
	(_an["vulto"] as Node3D).visible = anom == "vulto"
	for i in 4:
		var q: Array = _an["luzes"][i]
		var verm := anom == "luz" and i == 2
		(q[0] as MeshInstance3D).material_override = liso(Color("ff5a40") if verm else Color("fff2d8"), 0.5, 0.0, 2.2)
		(q[1] as OmniLight3D).light_color = Color("ff4a34") if verm else Color("ffe6bc")
	for n in get_children():
		if n is MeshInstance3D and n.has_meta("olho"):
			(n as MeshInstance3D).material_override = liso(Color("ffe08a"), 0.3, 0.0, 5.0) if anom == "olho" else liso(Color("1a1a1a"), 0.1, 0.5)


# ================================================================= i3: a casa
func _apartamento() -> void:
	var par := _estampado("cj_papel.jpg", 1.5, 0.95)                    # o papel de parede que ela nunca trocou
	var taco := pbr("herringbone_parquet", 1.6, Color("d8a878"), {"rug": 0.55})
	piso(-9.3, -43.9, 7.2, -34.9, Y3, taco, 0.2)
	teto(-9.3, -43.8, 7.2, -35.1, Y3 + 2.8, _cal(), 0.2)
	var o := {"rodape": pbr("dark_wood", 1.4, Color("c0a080")), "alt_rodape": 0.14}
	parede(Vector3(7.1, Y3, -43.8), Vector3(7.1, Y3, -35.1), 2.8, 0.2, par, [], o)
	parede(Vector3(-4.0, Y3, -35.1), Vector3(-4.0, Y3, -43.8), 2.8, 0.2, par, [{"em": 2.4, "larg": 1.25, "alt": 2.15}], o)
	# cozinha: parede leste
	var azul := pbr("long_white_tiles", 1.0, Color("d8e8e4"))
	caixa(Vector3(0.03, 1.5, 5.4), Vector3(6.98, Y3 + 1.55, -40.9), azul, false)
	piso(3.0, -43.75, 7.0, -38.4, Y3 + 0.012, pbr("floor_tiles_06", 1.2, Color("e0d8c8")), 0.012)
	modelo("f02_fogao", Vector3(6.66, Y3, -41.2), -PI * 0.5, {"bruto": true, "colide": "caixa"})
	modelo("f02_geladeira_an", Vector3(6.62, Y3, -43.1), -PI * 0.5, {"bruto": true, "colide": "caixa"})
	modelo("f02_pinguim", Vector3(6.60, Y3 + 1.545, -43.0), -PI * 0.5 + 0.3, {"bruto": true, "colide": ""})
	quadro("cj_croche.png", Vector3(6.60, Y3 + 1.538, -43.06), 0.0, Vector2(0.46, 0.46), {"alfa": true, "deitada": true})
	modelo("f02_filtro_barro", Vector3(6.62, Y3, -37.95), -PI * 0.5, {"bruto": true, "colide": "caixa"})
	interagir(Vector3(6.5, Y3 + 0.9, -37.95), Vector3(0.7, 1.0, 0.6), "FILTRO DE BARRO — BEBER", func() -> void:
		main.legenda("Gelada. Tem gosto de barro e de férias.", 2.8))
	cartaz("res://assets/fita02/tex/cj_calendario.jpg", Vector3(6.965, Y3 + 1.70, -38.0), -PI * 0.5, 0.62)
	interagir(Vector3(6.8, Y3 + 1.75, -38.0), Vector3(0.4, 0.7, 0.6), "CALENDÁRIO — OLHAR", func() -> void:
		main.falas([["Trinta e cinco domingos. Todos dia treze.", 2.8], ["Ela riscou vinte e um. Vinte e um pares de sapato.", 3.0]])
		main.anotar("calendario", "Calendário da cozinha: só tem domingo, todos dia 13. Vinte e um já foram riscados."))
	var arm := liso(Color("8fb0a4"), 0.45)
	for z: Array in [[-42.1, 0.9], [-39.6, 2.4]]:
		caixa(Vector3(0.6, 0.86, z[1]), Vector3(6.68, Y3 + 0.43, z[0]), arm)
		caixa(Vector3(0.66, 0.05, float(z[1]) + 0.04), Vector3(6.66, Y3 + 0.885, z[0]), pbr("marble_01", 1.0), false)
	caixa(Vector3(0.36, 0.62, 3.4), Vector3(6.80, Y3 + 2.05, -40.1), arm, false)
	for i in 6:
		esfera(Vector3.ONE * 0.016, Vector3(6.60, Y3 + 1.86, -41.6 + i * 0.6), liso(Color("d0b070"), 0.3, 0.7), false)
	modelo("ap_kettle", Vector3(6.54, Y3 + 0.905, -41.39), 0.6, {"colide": ""})
	modelo("brass_pan_01", Vector3(6.54, Y3 + 0.905, -41.02), 1.2, {"colide": ""})
	modelo("f02_termica", Vector3(6.56, Y3 + 0.91, -40.55), 0.6, {"bruto": true, "colide": ""})
	for i in 3:
		modelo("ap_mug", Vector3(6.50 + 0.03 * i, Y3 + 0.91, -40.30 + 0.15 * i), i * 1.3, {"colide": ""})
	modelo("wicker_basket_01", Vector3(6.6, Y3 + 0.92, -39.2), 0.2, {"colide": ""})
	for i in 3:
		modelo("f02_pao", Vector3(6.52 + i * 0.08, Y3 + 0.97, -39.32 + i * 0.13), i * 1.1, {"colide": ""})
	# ímãs e o bilhete dos 40 minutos
	caixa(Vector3(0.012, 0.20, 0.16), Vector3(6.14, Y3 + 1.35, -43.0), liso(Color("f6f0c8"), 0.9), false)
	placa("a massa: 40 min.\no resto: a vida toda", Vector3(6.13, Y3 + 1.35, -43.0), -PI * 0.5, 0.048, Color("2b3c7a"), "Caveat")
	for i in 5:
		esfera(Vector3(0.012, 0.025, 0.025), Vector3(6.14, Y3 + 1.2 + (i * 7 % 5) * 0.09, -43.25 + i * 0.11), liso([Color("d8453a"), Color("3a7ab8"), Color("e8b83a"), Color("4a9a5a"), Color("c86aa0")][i], 0.4), false)
	interagir(Vector3(6.1, Y3 + 1.3, -43.1), Vector3(0.4, 0.9, 0.8), "GELADEIRA — BILHETE", func() -> void:
		main.falas([["“A massa: 40 minutos. O resto: a vida toda.”", 3.0], ["Ela escreve isso pra mim desde que eu alcanço a geladeira.", 3.0]])
		main.anotar("bilhete_massa", "Geladeira da mãe: “a massa: 40 min. o resto: a vida toda.”"))
	# mesa posta
	modelo("dining_table", Vector3(2.6, Y3, -39.3), 0.0, {"alt": 0.76})
	for q: Array in [[Vector3(1.9, Y3, -38.2), PI], [Vector3(3.3, Y3, -38.2), PI], [Vector3(1.9, Y3, -40.4), 0.0], [Vector3(3.3, Y3, -40.4), 0.0]]:
		modelo("painted_wooden_chair_01", q[0], q[1], {"colide": ""})
	caixa(Vector3(2.0, 0.012, 1.15), Vector3(2.6, Y3 + 0.775, -39.3), pbr("gingham_check", 0.7, Color("e8a0a0")), false)
	for i in 6:
		var n := Node3D.new()
		n.position = Vector3(1.85 + (i % 3) * 0.75, Y3 + 0.785, -38.98 if i < 3 else -39.62)
		add_child(n)
		var pr := CylinderMesh.new()
		pr.top_radius = 0.125
		pr.bottom_radius = 0.08
		pr.height = 0.016
		_no(pr, Vector3(0, 0.008, 0), liso(Color("f8f4ea"), 0.15), Vector3.ZERO, n)
		for s: float in [-0.17, 0.17]:
			_no(_bx(Vector3(0.014, 0.004, 0.18)), Vector3(s, 0.004, 0), liso(Color("c4c8ca"), 0.25, 0.85), Vector3.ZERO, n)
		n.visible = i < 2
		_pratos.append(n)
	modelo("wooden_bowl_01", Vector3(2.6, Y3 + 0.785, -39.3), 0.0, {"colide": ""})
	modelo("ap_vase", Vector3(3.35, Y3 + 0.785, -39.3), 0.0, {"colide": "", "alt": 0.26})
	quadro("cj_croche.png", Vector3(2.6, Y3 + 0.786, -39.3), 0.0, Vector2(0.62, 0.62), {"alfa": true, "deitada": true})
	modelo("f02_pendente_prega", Vector3(2.6, Y3 + 1.66, -39.3), 0.0, {"bruto": true, "colide": ""})
	luz(Vector3(2.6, Y3 + 1.56, -39.3), Color("ffc888"), 1.5, 4.2, true)
	# sala
	modelo("sofa_02", Vector3(-2.7, Y3, -40.9), PI * 0.5, {"alt": 0.85})
	modelo("Rockingchair_01", Vector3(-1.9, Y3, -36.3), 2.2)
	modelo("ap_floor_lamp", Vector3(-3.4, Y3, -42.9), 0.0, {"colide": ""})
	modelo("drawer_cabinet", Vector3(1.4, Y3, -43.45), 0.0, {"alt": 1.15})
	modelo("Television_01", Vector3(1.4, Y3 + 1.15, -43.40), 0.0, {"colide": "", "alt": 0.52})
	modelo("f02_maquina_costura", Vector3(5.1, Y3, -35.65), PI, {"bruto": true, "colide": "caixa"})
	interagir(Vector3(5.1, Y3 + 0.95, -35.9), Vector3(1.0, 0.7, 0.8), "MÁQUINA DE COSTURA — OLHAR", func() -> void:
		main.falas([["Um uniforme de escola. Do meu tamanho de agora.", 3.0], ["Ela tá alargando.", 2.0]])
		main.anotar("costura", "Máquina de costura da mãe: ela está alargando o meu uniforme da escola. Para o tamanho de agora."))
	modelo("f02_gaiola", Vector3(0.6, Y3 + 1.85, -42.4), 0.4, {"bruto": true, "colide": ""})
	interagir(Vector3(0.6, Y3 + 2.0, -42.4), Vector3(0.6, 0.8, 0.6), "GAIOLA — OLHAR", func() -> void:
		main.falas([["A portinha tá aberta. Sempre esteve.", 2.4], ["O canário é que não ia.", 2.2]]))
	modelo("wooden_bookshelf_worn", Vector3(-2.6, Y3, -43.5), 0.0, {"alt": 1.9})
	modelo("potted_plant_01", Vector3(2.7, Y3, -35.7), 0.8, {"alt": 1.25, "colide": ""})
	modelo("ap_side_table", Vector3(-3.4, Y3, -39.2), 0.0, {"alt": 0.55, "colide": ""})
	modelo("vintage_telephone_wall_clock", Vector3(-3.86, Y3 + 1.75, -40.4), PI * 0.5, {"colide": ""})
	caixa(Vector3(2.4, 0.012, 1.7), Vector3(-0.9, Y3 + 0.008, -40.4), pbr("floral_jacquard", 1.4, Color("b4544a"), {"so_relevo": true}), false)
	for q: Array in [["fancy_picture_frame_02", Vector3(-3.87, Y3 + 1.6, -41.2), PI * 0.5], ["hanging_picture_frame_01", Vector3(-3.87, Y3 + 1.6, -39.6), PI * 0.5]]:
		modelo(q[0], q[1], q[2], {"colide": ""})
	var cort := Color("f8f0dc")
	for q: Array in [[Vector3(-0.75, Y3 + 2.45, -35.28), 0.85], [Vector3(1.95, Y3 + 2.45, -35.28), 0.85], [Vector3(3.45, Y3 + 2.45, -35.28), 0.6], [Vector3(5.75, Y3 + 2.45, -35.28), 0.6]]:
		pano(Vector2(q[1], 2.2 if float(q[1]) > 0.8 else 1.6), q[0], 0.0, null, {"cor": cort, "forca": 0.10, "atravessa": 0.9, "dobras": 0.055})
	modelo("f02_globo_teto", Vector3(5.0, Y3 + 2.80, -41.0), 0.0, {"bruto": true, "colide": ""})
	luz(Vector3(5.0, Y3 + 2.3, -41.0), Color("ffdca0"), 1.2, 6.0)
	luz(Vector3(-3.2, Y3 + 1.6, -42.6), Color("ffc888"), 1.0, 4.5)
	luz(Vector3(-1.2, Y3 + 2.2, -38.5), Color("ffe0b0"), 0.6, 6.0)
	particulas("poeira", Vector3(1.5, Y3 + 1.4, -38.0), Vector3(9, 2.4, 6), 60)
	particulas("vapor", Vector3(6.6, Y3 + 1.2, -41.1), Vector3(0.3, 0.6, 0.3))
	alvo_foto("foto_de_casa", MAE_CASA + Vector3(0, 1.2, 0), 16.0, func() -> bool: return main.feito("fornada") and main.sala == "i5", _foto_de_casa)
	interagir(MAE_CASA + Vector3(0, 0.95, 0), Vector3(0.9, 1.7, 0.9), "MÃE — FALAR", _falar).set_meta("mae", "casa")
	interagir(MAE_PAD + Vector3(0, 1.1, 0), Vector3(1.0, 1.5, 1.0), "MÃE — FALAR", _falar_padaria).set_meta("mae", "padaria")


func _foto_de_casa() -> void:
	if main.marcado("foto_de_casa"):
		return
	main.marcar("foto_de_casa")
	main.falas([["Cozinha. Mesa posta. Panela no fogo.", 2.4], ["Cadê ela?", 1.6], ["Ela tá ALI. Eu tô olhando pra ela.", 2.4], ["Na foto não tem ninguém.", 2.8]])
	main.anotar("foto_de_casa", "Fotografei minha mãe na cozinha, do meu quarto. Na foto só tem a cozinha.")
	_objetivo()


func _falar() -> void:
	if main.marcado("recusa"):
		return
	mae.vira = true
	var forn: bool = main.feito("fornada")
	var foto_: bool = main.marcado("foto_de_casa")
	if not main.marcado("falou_mae"):
		await main.ligacao([["aurora", "Filha! Olha a hora. Já comeu?"], ["", "…Oi, mãe."], ["aurora", "Tá magrinha. Senta, que eu sirvo."]], "aurora")
	elif forn and foto_:
		await main.ligacao([["aurora", "Ficou boa a foto? Eu pisquei?"], ["", "Você nem apareceu, mãe."], ["aurora", "É a luz. Senta. O pão é o teu."]], "aurora")
	elif forn:
		await main.ligacao([["aurora", "Sentiu o cheiro? Foi tu que fez."], ["aurora", "Agora senta."]], "aurora")
	else:
		await main.ligacao([["aurora", "A fornada, filha. Hoje faltou gente."], ["aurora", "Ou senta e come do de ontem."]], "aurora")
	var ops := ["Comer.", "Agora não, mãe."]
	if forn and foto_:
		ops = ["Comer.", "Não, mãe."]
	var r: int = await main.escolher("MÃE", ops, {"texto": "A mesa está posta.", "pode_sair": true})
	if r == 0:
		_comer()
		return
	if forn and foto_ and r == 1:
		_recusar()
		return
	if not main.marcado("falou_mae"):
		main.marcar("falou_mae")
		await main.ligacao([["aurora", "Então faz uma coisa pra mim. Desce na padaria e vê essa fornada."], ["aurora", "Hoje faltou gente."], ["", "Tá bom. Já volto."], ["aurora", "Eu sei que volta."]], "aurora")
	elif forn and not foto_:
		main.falas([["Só um minuto, mãe. Quero uma foto antes.", 2.6], ["Do meu quarto pega a cozinha inteira.", 2.4]])
	_objetivo()


## Aceitar comer: o domingo recomeça. Ela não perde nada, só o tempo.
func _comer() -> void:
	var n: int = int(main.valor("domingos", 0)) + 1
	main.marcar("domingos", n)
	main.marcar("falou_mae")
	main.tocar("cantarola_aurora", -10.0)
	main.player.set_travel_lock(true)
	await main.escurecer(1.0, 0.1 if main.pressa else 1.6)
	await main.esperar(0.1 if main.pressa else 1.6)
	if not is_inside_tree():
		return
	main.player.teleport(Vector3(-6.6, Y3 + 0.05, -37.2), -PI * 0.5)
	predio = 5
	anom = ""
	_aplicar()
	_por_mae()
	for i in _pratos.size():
		_pratos[i].visible = i < 2 + n
	main.gravar()
	main.player.set_travel_lock(false)
	await main.escurecer(0.0, 0.1 if main.pressa else 2.0)
	main.legenda(["Eu sentei à mesa e… acordei. É domingo. 10h40.", "De novo. O mesmo sol no mesmo taco.", "Três domingos. Tem mais um prato na mesa.", "Mãe, isso não é almoço. É coleira."][mini(n - 1, 3)], 4.0)
	_objetivo()


func _recusar() -> void:
	if not main.pressa and not main.robo:
		await _cena_recusa()
		if not is_inside_tree() or main.andar != self:
			return
	else: await main.ligacao([
		["", "Não, mãe. Eu não vou sentar."], ["aurora", "É a comida?"], ["", "A comida tá ótima. Por isso."],
		["aurora", "Aqui é sempre domingo, filha. Tem pão. Tem sol."], ["", "Minha mãe nunca me pediu pra ficar. Ela que me ensinou a arrumar mochila."],
		["aurora", "…"], ["aurora", "Então leva um casaco. Lá fora esfria."]], "aurora")
	main.marcar("recusa")
	main.tocar("sino_badala", -12.0, 1.2)
	_hora()
	_por_mae()
	main.falas([["Essa parte foi igualzinha a ela.", 3.0], ["O relógio andou.", 2.2]])
	main.dica(["RODINHA", "zoom da câmera", Game.key_label("foto", "Clique"), "foto"], 9.0)
	main.anotar("recusa", "Eu disse não. Ela mandou eu levar um casaco. O relógio do corredor voltou a andar.")
	_objetivo()


## "Não, mãe." O rosto dela muda sete vezes. No fim o gesto é o de sempre: arrumar a gola de quem vai sair.
func _cena_recusa() -> void:
	main.trocando = true
	main.player.set_travel_lock(true)
	main.hud.set_prompt("")
	var a := mae.atriz
	mae.em_cena = true
	var o := Fita02Olho.criar(main)
	var m := mae.global_position
	var d: Vector3 = main.player.global_position - m
	d.y = 0.0
	d = d.normalized() if d.length() > 0.3 else Vector3(-1, 0, 0)
	var lado := Vector3(-d.z, 0, d.x)
	var eu := func(longe: float) -> Vector3: return Vector3(m.x, Y3 + 1.56, m.z) + d * longe
	var rosto := func() -> Vector3: return a.osso("cabeca") + Vector3(0, 0.05, 0)
	mae.global_rotation.y = atan2(d.x, d.z)
	a.humor("neutro", "sorriso", 0.3)
	a.fazer("enxuga", 0.4)
	o.vai(eu.call(1.30), 1.4)
	o.olha(rosto.call() + Vector3(0, -0.13, 0), 1.0)
	o.fov(40.0, 2.6)
	await o.espera(1.3)
	main.legenda("Não, mãe.", 1.6)
	await o.espera(1.3)
	main.legenda("Eu não vou sentar.", 2.2)
	a.humor("neutro", "sorriso_1", 1.0)
	await o.espera(2.3)
	_diz_mae(a, "É a comida?", 2.0, 1)
	a.humor("triste_1", "", 0.6)
	await o.espera(2.5)
	main.legenda("A comida tá ótima.", 1.9)
	await o.espera(1.9)
	main.legenda("Por isso.", 1.8)
	a.humor("neutro", "neutro", 0.5)                 # o pano para na mão
	a.fazer("para_mao", 0.3)
	await o.espera(2.4)
	a.humor("riso", "sorriso", 0.9)                  # tenta de novo
	o.fov(50.0, 1.6)
	a.fazer("oferece", 0.35)
	_diz_mae(a, "Aqui é sempre domingo, filha.", 2.6, 3)
	await o.espera(2.7)
	_diz_mae(a, "Tem pão. Tem sol.", 2.4, 2)
	await o.espera(2.6)
	o.olha(m + d * 0.25 + lado * 0.16 + Vector3(0, 0.95, 0), 0.9)      # ela não consegue dizer isto olhando: fala para as mãos da mãe
	o.tomba(1.5, 1.2)
	main.legenda("Minha mãe nunca me pediu pra ficar.", 3.0)
	await o.espera(1.5)
	a.humor("susto", "neutro", 0.4)
	a.fazer("escuta", 0.5)
	await o.espera(1.7)
	o.olha(rosto.call() + Vector3(0, -0.06, 0), 0.8)
	o.fov(31.0, 3.0)
	main.legenda("Ela que me ensinou a arrumar mochila.", 3.4)
	await o.espera(3.5)
	main.ambiencia("", 0.0)                          # a cantarola, a geladeira, o domingo: tudo para
	_cantarola.stream_paused = true
	a.humor("baixo", "triste", 1.2)
	a.fazer("desmonta", 0.4)
	o.folego = 0.0
	await o.espera(3.6)
	a.humor("triste", "sorriso_1", 1.6)              # aqui ela fica igual
	a.olha(o.cam.global_position, 0.9, 1.0)
	await o.espera(1.9)
	_diz_mae(a, "Então leva um casaco.", 2.6, 4)
	a.solta_olhar(0.8)
	a.fazer("gola", 0.35)
	o.vai(eu.call(0.72), 1.3)
	o.olha(rosto.call() + Vector3(0, -0.10, 0), 1.0)
	o.fov(56.0, 1.3)
	o.folego = 0.6
	await o.espera(1.15)
	main.tocar("pano_mexe", -10.0, 1.1)
	await o.espera(1.25)
	o.olha(rosto.call() + Vector3(0, -0.05, 0), 0.8)
	o.palpebra(0.0, 0.9)                             # as mãos na gola. Ela fecha os olhos
	await o.espera(0.7)
	main.tocar("pano_mexe", -13.0, 0.95)
	_diz_mae(a, "Lá fora esfria.", 2.6, 1)
	await o.espera(3.0)
	mae.em_cena = false
	mae.onde = ""
	mae.visible = false                              # a janela é o próximo lugar dela
	main.tocar("sino_badala", -12.0, 1.2)
	await o.espera(1.5)
	o.olha(m + Vector3(0, 1.35, 0) - d * 0.6, 0.0)
	o.vai(eu.call(0.95), 0.0)
	o.palpebra(1.05, 0.7)
	o.folego = 1.4
	_cantarola.stream_paused = false
	await o.espera(1.6)
	o.olha(m - d * 0.4 + lado * 1.6 + Vector3(0, 1.3, 0), 0.8)
	await o.espera(1.0)
	await o.entrega(0.7)
	main.player.set_travel_lock(false)
	main.trocando = false


func _diz_mae(a: Fita02Atriz, texto: String, seg: float, voz: int) -> void:
	main.legenda(texto, seg, "MÃE")
	main.tocar("aurora_%d" % voz, -8.0, randf_range(0.97, 1.03))
	a.diz(texto)


func _filme_recusa() -> void:
	main.pressa = false
	for q: String in ["falou_mae", "fornada", "foto_de_casa"]:
		main.save.d["marcas"][q] = true
	main.player.teleport(MAE_CASA + Vector3(-1.5, 0.05, 0.9), 0.0)
	await main.esperar(0.6)
	main.robo = false
	_recusar()


## Põe a mãe onde ela deve estar agora.
func _por_mae() -> void:
	var onde := "casa"
	if main.marcado("recusa"):
		onde = "janela"
	elif main.player != null and main.player.global_position.y < 6.0:
		onde = "padaria"
	mae.por(onde)
	for a in get_children():
		if a is Area3D and a.has_meta("mae"):
			prompt(a, "", str(a.get_meta("mae")) == onde)


# ================================================================= i5: o quarto dela
func _quarto() -> void:
	var par := pbr("blue_plaster_wall", 2.4, Color("f0f4fa"))
	parede(Vector3(-9.2, Y3, -39.2), Vector3(-4.0, Y3, -39.2), 2.8, 0.16, par)
	parede(Vector3(-9.2, Y3, -35.1), Vector3(-9.2, Y3, -39.2), 2.8, 0.2, par)
	modelo("asy_bed_iron", Vector3(-8.4, Y3, -37.9), 0.0, {"alt": 1.05, "colide": "caixa"})
	caixa(Vector3(0.94, 0.10, 1.35), Vector3(-8.4, Y3 + 0.62, -37.5), pbr("gingham_check", 0.6, Color("9ac0d8")), false)
	modelo("asy_bedside_cabinet", Vector3(-7.5, Y3, -38.85), 0.0, {"alt": 0.6})
	modelo("ap_table_lamp", Vector3(-7.5, Y3 + 0.6, -38.85), 0.0, {"colide": "", "alt": 0.4})
	modelo("asy_toy_theatre", Vector3(-4.6, Y3, -38.75), 0.0, {"alt": 1.1})
	modelo("arc_plush_bear", Vector3(-8.5, Y3 + 0.66, -38.5), 0.4, {"colide": "", "alt": 0.34})
	modelo("ap_book_stack", Vector3(-6.4, Y3, -38.9), 0.3, {"colide": ""})
	modelo("f02_mochila_infantil", Vector3(-5.6, Y3, -35.6), 2.6, {"colide": ""})
	caixa(Vector3(1.5, 0.012, 1.2), Vector3(-6.5, Y3 + 0.008, -37.2), pbr("wool_boucle", 1.0, Color("d8a0a8")), false)
	cartaz("res://assets/fita02/ui/con_foto.jpg", Vector3(-6.4, Y3 + 1.6, -39.10), 0.0, 0.62)
	cartaz("res://assets/fita02/tex/casa_laranja.png", Vector3(-5.3, Y3 + 1.55, -39.10), 0.0, 0.42, 0.05)
	pano(Vector2(0.75, 1.7), Vector3(-7.45, Y3 + 2.45, -35.28), 0.0, null, {"cor": Color("b8d4e8"), "forca": 0.08, "atravessa": 0.9, "dobras": 0.050})
	pano(Vector2(0.75, 1.7), Vector3(-5.75, Y3 + 2.45, -35.28), 0.0, null, {"cor": Color("b8d4e8"), "forca": 0.08, "atravessa": 0.9, "dobras": 0.050})
	luz(Vector3(-6.6, Y3 + 2.2, -37.0), Color("ffe4c0"), 0.9, 4.5)
	modelo("ash_writing_desk", Vector3(-4.7, Y3, -36.6), -PI * 0.5, {"alt": 0.78, "colide": ""})
	modelo("painted_wooden_chair_01", Vector3(-5.5, Y3, -36.7), PI * 0.5 + 0.3, {"colide": "", "alt": 0.8})
	modelo("painted_wooden_cabinet", Vector3(-8.86, Y3, -35.85), PI * 0.5, {"alt": 1.75})
	var ge := RandomNumberGenerator.new()                              # estrelas de colar no teto, ainda acesas
	ge.seed = 24
	for i in 46:
		esfera(Vector3(0.022, 0.003, 0.022) * ge.randf_range(0.6, 1.3), Vector3(ge.randf_range(-9.0, -4.3), Y3 + 2.797, ge.randf_range(-39.0, -35.4)), liso(Color("c8f0a0"), 0.6, 0.0, 1.6), false, Vector3.ZERO, "estrelas")
	ponto("cama", Vector3(-6.9, Y3 + 0.05, -37.4), -PI * 0.5)
	interagir(Vector3(-8.2, Y3 + 0.7, -37.4), Vector3(1.3, 0.8, 1.9), "MINHA CAMA — DEITAR", func() -> void:
		pontos["barraca"] = pontos["cama"]
		main.descansar("cama"))
	interagir(Vector3(-6.0, Y3 + 1.6, -39.0), Vector3(1.9, 0.9, 0.3), "FOTO DA EXPEDIÇÃO — OLHAR", func() -> void:
		await main.ler("Foto na parede", "", ["res://assets/fita02/ui/con_foto.jpg"], {"papel": "papel_branco"})
		main.falas([["Eu, o Jericó, o Sunny e mais dois.", 2.6], ["Na minha parede de verdade essa foto não existe. A gente ia tirar na volta.", 3.6]])
		main.anotar("foto_expedicao", "No quarto copiado tem uma foto da expedição inteira. Ela nunca foi tirada: a gente ia tirar na volta."))


# ================================================================= i6: a varanda
func _varanda() -> void:
	var laje := pbr("terracotta_floor_tiles", 1.4, Color("d8a888"))
	piso(-2.4, -35.0, 3.6, -32.3, Y3, laje, 0.2)
	var gr := liso(Color("5f93a2"), 0.45, 0.2)
	for q: Array in [[Vector3(-2.35, Y3, -34.9), Vector3(-2.35, Y3, -32.35)], [Vector3(-2.35, Y3, -32.35), Vector3(3.55, Y3, -32.35)], [Vector3(3.55, Y3, -32.35), Vector3(3.55, Y3, -34.9)]]:
		guarda(q[0], q[1], gr, null, 1.05, 0.14)
	for q: Array in [["planter_box_01", Vector3(-1.6, Y3, -32.75), 0.0, 0.0], ["planter_box_02", Vector3(2.6, Y3, -32.75), 0.0, 0.0], ["potted_plant_04", Vector3(-2.0, Y3, -34.3), 0.4, 0.5], ["potted_plant_02", Vector3(3.1, Y3, -34.3), 0.0, 0.7], ["planter_pot_clay", Vector3(-1.4, Y3, -34.6), 0.0, 0.0]]:
		modelo(q[0], q[1], q[2], {"colide": ""} if float(q[3]) == 0.0 else {"colide": "", "alt": q[3]})
	for q: Array in [[-1.6, 0.83, 0.34], [2.6, 1.16, 0.38]]:              # a terra das duas jardineiras
		caixa(Vector3(q[1], 0.05, q[2]), Vector3(q[0], Y3 + 0.317, -32.75), pbr("farm_soil", 0.8, Color("8a7466")), false)
	for x: float in [-1.9, -1.3, 2.2, 3.0]:
		modelo("f02_muda_%d" % (1 + int(absf(x * 10.0)) % 3), Vector3(x, Y3 + 0.34, -32.75), x, {"colide": ""})
	for q: Array in [["narciso", -1.6], ["onze-horas", 2.2], ["flor-de-maio", 3.0]]:
		caixa(Vector3(0.26, 0.07, 0.006), Vector3(q[1], Y3 + 0.20, -32.98), liso(Color("f4ecd8"), 0.9), false)
		placa(q[0], Vector3(q[1], Y3 + 0.20, -32.99), PI, 0.045, Color("2b3c7a"), "Caveat")
	interagir(Vector3(-1.6, Y3 + 0.4, -32.9), Vector3(1.4, 0.7, 0.6), "VASOS — ETIQUETAS", func() -> void:
		main.falas([["Narciso. Onze-horas. Flor-de-maio. Ela põe etiqueta em tudo.", 3.4], ["Atrás tem o nome antigo, em latim, com a letra da minha avó.", 3.0]])
		main.pista("i6", "k3"))
	var mu := Fita02Itens.visual("muda_4")
	mu.position = Vector3(0.6, Y3 + 0.40, -32.7)
	add_child(mu)
	pegar("muda_4", Vector3(0.6, Y3 + 0.45, -32.7), Vector3(0.5, 0.7, 0.5), mu, func() -> void:
		main.falas([["Ela fala com essa toda manhã. Floresce quando quer.", 2.8], ["Desculpa, mãe. Eu devolvo.", 2.2]]))
	caixa(Vector3(0.5, 0.42, 0.34), Vector3(0.6, Y3 + 0.21, -32.7), pbr("terracotta_floor_tiles", 0.6, Color("c87a58")))
	# E11: a escada de mão até o céu
	var fer := liso(Color("c8b48a"), 0.5, 0.2)
	for s: float in [-0.24, 0.24]:
		tubo(PackedVector3Array([Vector3(3.2 + 0.0, Y3, -33.3 + s), Vector3(3.2, CEU, -33.3 + s)]), 0.024, fer, false, false, 6)
	for i in 98:
		caixa(Vector3(0.026, 0.026, 0.48), Vector3(3.2, Y3 + 0.3 + i * 0.3, -33.3), fer, false)
	caixa(Vector3(1.4, 0.06, 1.4), Vector3(3.2, CEU - 0.03, -33.3), liso(Color("12202a"), 1.0), false)
	passagem("E11", Vector3(3.15, Y3 + 1.1, -33.3), Vector3(0.7, 1.9, 0.9), "ESCADA DE MÃO — SUBIR ATÉ O CÉU", Vector3(1.8, Y3 + 0.05, -33.6), PI * 0.5, Vector3(-3.0, Y3 + 1.6, -34.86), 0.0)


# ================================================================= i7: correio
func _correio() -> void:
	var par := pbr("plastered_wall_04", 2.6, Color("cfd6c2"), {"so_relevo": true})
	piso(-12.1, -54.5, 4.1, -46.3, 0.0, pbr("interior_tiles", 1.8, Color("e8e4dc"), {"rug": 0.5}))
	teto(-12.1, -54.5, 4.1, -46.2, 4.0, _cal(), 0.2)
	parede(Vector3(-12, 0, -46.2), Vector3(-12, 0, -54.4), 4.0, 0.2, par)
	parede(Vector3(-12, 0, -54.4), Vector3(4, 0, -54.4), 4.0, 0.2, par)
	parede(Vector3(4, 0, -54.4), Vector3(4, 0, -46.2), 4.0, 0.2, par)
	caixa(Vector3(16.0, 1.2, 0.2), Vector3(-4, 3.4, -46.25), par, false)
	# 192 caixinhas: seis blocos de trinta e duas
	var cx := liso(Color("9fb4a4"), 0.42, 0.35)
	var bat := liso(Color("d8b868"), 0.3, 0.7)
	for b in 6:
		var x0 := -10.9 + b * 2.42
		placa("BLOCO " + LETRAS[b], Vector3(x0 + 0.95, 2.62, -54.294), 0.0, 0.17, Color("4a5a58"))
		for i in 32:
			var p := Vector3(x0 + (i % 8) * 0.27, 2.25 - floorf(i / 8.0) * 0.42, -54.22)
			caixa(Vector3(0.25, 0.38, 0.16), p, cx, false)
			caixa(Vector3(0.14, 0.018, 0.01), p + Vector3(0, 0.12, 0.085), liso(Color("16181a")), false)
			esfera(Vector3.ONE * 0.012, p + Vector3(0.08, -0.06, 0.085), bat, false)
			placa(str(1 + i + 0), p + Vector3(-0.02, 0.0, 0.084), 0.0, 0.075, Color("3a4a48"), "Oswald")
			if (i * 7 + b * 5) % 9 == 0:
				caixa(Vector3(0.13, 0.10, 0.05), p + Vector3(0, 0.15, 0.10), liso(Color("f4eede"), 0.9), false, Vector3(0.5, 0, 0.1))
	bloqueio(Vector3(16, 2.8, 0.3), Vector3(-4, 1.4, -54.2))
	var p34 := Vector3(-10.9 + 5 * 2.42 + 1 * 0.27, 0.99, -54.05)
	caixa(Vector3(0.24, 0.30, 0.012), Vector3(2.0, 1.15, -54.10), liso(Color("f1eee2"), 0.9), false)
	luz(Vector3(-4, 3.3, -49.5), Color("fff0d0"), 1.0, 9.5)
	for x: float in [-8.6, -4.0, 0.6]:
		modelo("f02_globo_teto", Vector3(x, 4.0, -49.4), 0.0, {"bruto": true, "colide": "", "esc": 1.4})
	luz(Vector3(1.6, 2.6, -52.6), Color("ffe6bc"), 1.0, 4.0)
	modelo("f02_triagem", Vector3(-9.2, 0, -50.2), PI * 0.5, {"bruto": true, "colide": "caixa"})
	_montanha(Vector3(-2.9, 0, -53.0))
	modelo("cardboard_box_01", Vector3(3.2, 0, -47.2), 0.4)
	modelo("cardboard_box_01", Vector3(3.3, 0.27, -47.3), 1.1, {"colide": ""})
	interagir(Vector3(1.9, 1.2, -53.9), Vector3(1.4, 1.2, 0.5), "CAIXA DO F-34 — ABRIR", func() -> void:
		main.tocar("papel", -10.0)
		await main.ler("Caixa do F-34", "", ["res://assets/fita02/ui/con_apolice.jpg"], {"papel": "papel_branco"})
		if not main.marcado("apolice"):
			main.marcar("apolice")
			main.falas([["“Segurada: Oribela Narciso.”", 2.4], ["“Sinistro: confirmado.” Pago.", 2.6], ["Pagaram minha mãe por mim. E eu tô aqui, em pé, no correio.", 3.6]])
			main.anotar("apolice", "Correio, caixa do F-34: seguro de vida em meu nome. Beneficiária: Aurora Narciso. Sinistro confirmado. Já pago. Então, pra eles, eu já não volto."))
	interagir(Vector3(-6.4, 1.6, -53.9), Vector3(8.6, 1.8, 0.5), "CAIXAS — OLHAR", func() -> void:
		main.legenda("Seis blocos, trinta e duas caixas cada. Os mesmos trinta e dois nomes, seis vezes.", 3.6))


## A montanha: tudo o que chegou para ela e ninguém abriu. Continua chegando pela fresta do teto.
func _montanha(c: Vector3) -> void:
	var alt := func(x: float, z: float) -> float: return 1.12 * exp(-(x * x / 2.3 + z * z / 0.80)) + 0.10 * exp(-((x - 1.9) * (x - 1.9) + (z - 0.9) * (z - 0.9)) / 0.5)
	var st := SurfaceTool.new()                                        # miolo
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 26
	for i in n:
		for j in n:
			var ps: Array[Vector3] = []
			for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
				var x := ((i + q.x) / n - 0.5) * 6.4
				var z := ((j + q.y) / n - 0.5) * 2.9
				ps.append(Vector3(x, maxf(float(alt.call(x, z)) - 0.055, -0.02), z))
			for v in ps:
				st.add_vertex(v)
	st.generate_normals()
	malha(st.commit(), Transform3D(Basis.IDENTITY, c), liso(Color("cbbd9c"), 0.95))
	bloqueio(Vector3(2.6, 0.9, 1.4), c + Vector3(0, 0.45, 0))
	var g := RandomNumberGenerator.new()
	g.seed = 34
	for tipo in 4:
		var env := _envelope(tipo)
		var ts: Array[Transform3D] = []
		for i in 330:
			var a := g.randf() * TAU
			var r := sqrt(g.randf())
			var x := cos(a) * r * (2.7 if i > 60 else 4.6)
			var z := sin(a) * r * (1.25 if i > 60 else 1.45) + (0.0 if i > 60 else 0.55)
			var y := float(alt.call(x, z))
			var nm := Vector3(float(alt.call(x - 0.08, z)) - float(alt.call(x + 0.08, z)), 0.16, float(alt.call(x, z - 0.08)) - float(alt.call(x, z + 0.08))).normalized()
			nm = (nm + Vector3(g.randfn(0.0, 0.16), 0, g.randfn(0.0, 0.16)) * clampf(y * 3.0, 0.05, 1.0)).normalized()
			var bz := Basis(Quaternion(Vector3.UP, nm)) * Basis(Vector3.UP, g.randf() * TAU)
			ts.append(Transform3D(bz, c + Vector3(x, y + g.randf_range(0.004, 0.018), z)))
		repetir(env, ts, _papel_carta())
	# a fresta por onde elas caem
	caixa(Vector3(1.0, 0.05, 0.34), c + Vector3(0, 3.96, 0), liso(Color("8a8f8a"), 0.4, 0.5), false)
	caixa(Vector3(0.78, 0.06, 0.14), c + Vector3(0, 3.95, 0), liso(Color("050505"), 1.0), false)
	for i in 3:
		var mi := MeshInstance3D.new()
		mi.mesh = _envelope(i)
		mi.material_override = _papel_carta()
		mi.position = c + Vector3(0, 3.9, 0)
		add_child(mi)
		_caindo.append([mi, i * 1.7, c])
	foco(c + Vector3(1.6, 3.8, 1.8), c + Vector3(0, 0.4, 0), Color("ffe0b0"), 1.7, 6.5, 40.0, true)
	interagir(c + Vector3(0, 0.8, 0.95), Vector3(3.0, 1.0, 0.8), "CARTAS — PEGAR UMA", func() -> void:
		main.tocar("papel", -10.0)
		main.falas([["“Oribela Narciso. Bloco F, 34.”", 2.4], ["Essa também. E essa.", 2.0], ["Todas pra mim. Nenhuma aberta.", 2.6]])
		main.anotar("cartas_i7", "Correio do conjunto: uma montanha de cartas, todas no meu nome, nenhuma aberta. Continua caindo mais."))


var _caindo: Array = []


func _papel_carta() -> StandardMaterial3D:
	var m := imagem("res://assets/fita02/tex/cj_cartas.jpg")
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(0.80, 0.77, 0.72)
	return m


## Envelope de 23 x 11,5 cm deitado, levemente empenado; tipo = quadrante do atlas.
func _envelope(tipo: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var o := Vector2(tipo % 2, tipo / 2) * 0.5
	for i in 4:
		for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			var u := (i + q.x) / 4.0
			st.set_uv(o + Vector2(u, q.y) * 0.5)
			st.set_normal(Vector3(0.10 * (u - 0.5), 1, 0).normalized())
			st.add_vertex(Vector3((u - 0.5) * 0.30, 0.009 * (1.0 - pow(absf(u - 0.5) * 2.0, 2.0)), (q.y - 0.5) * 0.15))
	return st.commit()


# ================================================================= i4: padaria
func _padaria() -> void:
	var par := pbr("long_white_tiles", 1.2, Color("f0ead8"))
	var alto := pbr("plastered_wall_04", 2.6, Color("f0cf92"), {"so_relevo": true})
	piso(12.9, -46.4, 31.3, -31.7, 0.0, Fita02Azulejo.mat({"peca": Vector2(0.30, 0.30), "desenho": 1, "cor": Color("efe2c6"), "cor2": Color("b0583e"), "rejunte": Color("8a7a66"), "rug": 0.24, "varia": 0.07}))
	teto(13.1, -46.2, 31.0, -32.0, 5.0, _cal(), 0.2)
	parede(Vector3(13.1, 0, -46.2), Vector3(31, 0, -46.2), 5.0, 0.2, alto, [], {"rodape": par, "alt_rodape": 1.9})
	parede(Vector3(31, 0, -46.2), Vector3(31, 0, -32), 5.0, 0.2, alto, [], {"rodape": par, "alt_rodape": 1.9})
	parede(Vector3(31, 0, -32), Vector3(13.1, 0, -32), 5.0, 0.2, alto, [{"em": 8.95, "larg": 14.0, "alt": 2.3, "base": 0.95}], {"moldura": liso(Color("a84a34"), 0.5), "larg_moldura": 0.12})
	parede(Vector3(13.12, 0, -32), Vector3(13.12, 0, -40.9), 5.0, 0.2, alto, [], {"rodape": par, "alt_rodape": 1.9})
	parede(Vector3(13.12, 2.8, -40.9), Vector3(13.12, 2.8, -46.2), 2.2, 0.2, alto)
	caixa(Vector3(14.0, 2.3, 0.02), Vector3(22.05, 2.1, -32.0), vidro(Color(0.75, 0.82, 0.80, 0.10)), false, Vector3.ZERO, "vidro")
	bloqueio(Vector3(14.0, 3.0, 0.1), Vector3(22.05, 2.0, -32.0), Vector3.ZERO, true)
	letras("PADARIA", Vector3(22.05, 4.35, -31.86), 0.0, 0.85, liso(Color("a84a34"), 0.5), 0.08, "Pacifico")
	for i in 14:      # toldo listrado
		caixa(Vector3(1.0, 0.04, 2.0), Vector3(15.55 + i, 3.62, -30.95), liso([Color("c8483a"), Color("f4ecd8")][i % 2], 0.8), false, Vector3(0.32, 0, 0))
	# produção: forno, masseira, mesa
	modelo("f02_forno", Vector3(24.0, 0, -45.4), 0.0)
	modelo("f02_forno", Vector3(26.4, 0, -45.4), 0.0)
	modelo("f02_masseira", Vector3(17.4, 0, -45.2), 0.0)
	var mad := pbr("wood_table_001", 1.6, Color("d8b890"))
	caixa(Vector3(3.6, 0.10, 1.3), Vector3(20.6, 0.90, -42.4), mad)
	for x: float in [-1.6, 1.6]:
		for z: float in [-0.5, 0.5]:
			caixa(Vector3(0.12, 0.86, 0.12), Vector3(20.6 + x, 0.43, -42.4 + z), mad)
	bloqueio(Vector3(3.6, 0.9, 1.3), Vector3(20.6, 0.45, -42.4))
	modelo("f02_balanca", Vector3(19.4, 0.95, -42.5), 0.0, {"colide": ""})
	modelo("wooden_bowl_01", Vector3(20.3, 0.95, -42.5), 0.0, {"colide": ""})
	esfera(Vector3(0.24, 0.10, 0.20), Vector3(21.0, 1.03, -42.4), liso(Color("efe0c0"), 0.8))
	for i in 5:
		esfera(Vector3(0.07, 0.04, 0.06), Vector3(21.6 + (i % 3) * 0.17, 0.98, -42.6 + floorf(i / 3.0) * 0.2), liso(Color("efe0c0"), 0.8))
	cilindro(0.035, 0.42, Vector3(20.6, 0.99, -41.95), mad, false, Vector3(0, 0.4, PI * 0.5))
	for q: Array in [[14.0, -45.6, 0.1], [14.7, -45.7, -0.2], [15.4, -45.6, 0.15], [14.3, -45.0, 0.5], [15.1, -45.05, -0.35], [18.9, -45.6, 0.1]]:
		modelo("f02_saco_farinha_1", Vector3(q[0], 0, q[1]), q[2], {"bruto": true, "colide": "caixa"})
	modelo("f02_saco_farinha_2", Vector3(18.4, 0, -43.0), 0.5, {"bruto": true, "colide": "caixa"})
	modelo("f02_carrinho_pao", Vector3(21.9, 0, -45.6), 0.0, {"bruto": true, "colide": "caixa"})
	modelo("f02_carrinho_pao", Vector3(28.5, 0, -45.5), 0.12, {"bruto": true, "colide": "caixa"})
	for q: Array in [[Vector3(30.6, 0, -43.6), -PI * 0.5, 1], [Vector3(30.6, 0, -41.2), -PI * 0.5, 2], [Vector3(30.6, 0, -38.8), -PI * 0.5, 1], [Vector3(13.52, 0, -34.6), PI * 0.5, 2]]:
		modelo("f02_estante_pao_%d" % q[2], q[0], q[1], {"bruto": true, "colide": "caixa"})
	for q: Vector3 in [Vector3(13.6, 0, -36.2), Vector3(16.5, 0, -35.3), Vector3(30.4, 0, -36.9)]:
		modelo("f02_cesto_baguete", q, q.x, {"bruto": true, "colide": "caixa"})
	quadro("cj_lousa.jpg", Vector3(17.2, 3.28, -46.07), 0.0, Vector2(2.7, 1.74), {"brilho": 0.05})
	for k: float in [-1.0, 1.0]:
		caixa(Vector3(0.07, 1.86, 0.05), Vector3(17.2 + k * 1.385, 3.28, -46.07), mad, false)
		caixa(Vector3(2.84, 0.07, 0.05), Vector3(17.2, 3.28 + k * 0.905, -46.07), mad, false)
	interagir(Vector3(17.2, 2.4, -45.6), Vector3(2.4, 1.6, 0.8), "LOUSA — LER", func() -> void:
		main.falas([["Tudo custa um domingo.", 2.2], ["Menos o meu. O meu já tá pago.", 2.4]]))
	var pao: Array[Transform3D] = []
	# balcão e vitrine
	caixa(Vector3(5.2, 1.05, 0.7), Vector3(19.7, 0.525, -35.6), pbr("long_white_tiles", 0.9, Color("e8b8a0")))
	caixa(Vector3(5.4, 0.05, 0.84), Vector3(19.7, 1.07, -35.6), pbr("marble_01", 1.4), false)
	for i in 3:
		modelo("f02_vitrine_doce", Vector3(23.42 + i * 2.06, 0, -35.6), 0.0, {"bruto": true, "colide": "caixa"})
		luz(Vector3(23.42 + i * 2.06, 1.15, -35.3), Color("ffe8c8"), 0.35, 1.6)
	for i in 5:
		pao.append(Transform3D(Basis(Vector3.UP, 0.1 * i), Vector3(16.6 + i * 2.4, 0.903, -33.0)))
	espalhar("f02_bandeja_forno", pao)
	caixa(Vector3(13.0, 0.9, 0.7), Vector3(21.6, 0.45, -33.0), mad)
	modelo("arc_cash_register", Vector3(18.6, 1.09, -35.6), PI, {"colide": ""})
	placa("PÃO DE TODO DIA", Vector3(22.0, 3.6, -46.08), 0.0, 0.5, Color("a84a34"), "Pacifico")
	# caderno e panfleto
	caixa(Vector3(0.26, 0.02, 0.34), Vector3(19.9, 0.965, -42.0), liso(Color("f4ecd2"), 0.95), false, Vector3(0, 0.2, 0))
	interagir(Vector3(19.7, 1.05, -41.9), Vector3(0.9, 0.35, 0.5), "CADERNO DE RECEITA — LER", func() -> void:
		await main.ler("Caderno da mãe", "", ["res://assets/fita02/ui/con_receita.jpg"], {"papel": "papel_pautado"})
		main.anotar("receita", "Caderno da mãe: 250 g de farinha, 1 copo de leite, 1 colher de sal, deixa descansar 4… e uma mancha de manteiga em cima do resto."))
	cartaz("res://assets/fita02/ui/con_panfleto.jpg", Vector3(13.24, 1.75, -38.0), PI * 0.5, 0.95)
	interagir(Vector3(13.4, 1.75, -38.0), Vector3(0.4, 1.1, 0.9), "PANFLETO — LER", func() -> void:
		await main.ler("Panfleto do mercado", "", ["res://assets/fita02/ui/con_panfleto.jpg"], {"papel": "papel_branco"})
		main.legenda("Quatro HORAS. Quem copiou isso nunca viu uma massa na vida.", 3.4))
	_massa = interagir(Vector3(21.2, 1.1, -42.3), Vector3(1.4, 0.6, 1.2), "MASSA — PREPARAR", _preparar, not main.feito("fornada"))
	_forno = interagir(Vector3(24.0, 1.15, -44.7), Vector3(1.9, 1.7, 0.5), "FORNO — TIRAR O PÃO", _tirar, false)
	_forno_luz = luz(Vector3(24.0, 1.1, -44.0), Color("ff9a40"), 0.7, 4.0)
	for p: Vector3 in [Vector3(17.6, 3.2, -42), Vector3(21.4, 3.2, -42), Vector3(26.4, 3.2, -42), Vector3(18.8, 3.0, -35.7), Vector3(25.4, 3.0, -35.7), Vector3(28.6, 3.1, -39.6), Vector3(28.6, 3.1, -43.4)]:
		cilindro(0.30, 0.20, p + Vector3(0, 0.16, 0), liso(Color("a84a34"), 0.35, 0.2), false, Vector3.ZERO, 0.07)
		esfera(Vector3.ONE * 0.055, p + Vector3(0, 0.08, 0), liso(Color("ffe6b8"), 0.4, 0.0, 6.0), false)
		fio(p + Vector3(0, 0.26, 0), Vector3(p.x, 4.98, p.z), 0.0)
		luz(p, Color("ffd49a"), 1.25, 6.5)
	particulas("vapor", Vector3(25.2, 2.3, -45.0), Vector3(3.0, 0.6, 0.6))
	particulas("poeira", Vector3(21, 2, -42), Vector3(12, 3, 6), 60)


func _preparar() -> void:
	if main.feito("fornada") or _assando > 0.0 or _amassando:
		return
	_amassando = true
	await _receita()
	_amassando = false


func _receita() -> void:
	var ped := [["FARINHA", ["100 g", "250 g", "1 kg"], 1], ["LEITE", ["1 copo", "2 copos", "Sem leite"], 0], ["SAL", ["1 pitada", "1 colher", "1 copo"], 1], ["DESCANSO", ["4 minutos", "40 minutos", "4 horas"], 1]]
	var erro := ""
	for q: Array in ped:
		var r: int = await main.escolher("MASSA · " + str(q[0]), q[1], {"pode_sair": true})
		if r < 0:
			return
		main.tocar("inv_baque", -18.0, 0.8)
		if r != int(q[2]) and erro == "":
			erro = q[0] + str(r)
	if erro != "":
		main.tocar("erro", -12.0)
		main.legenda({"FARINHA0": "Isso é sopa.", "FARINHA2": "Isso é tijolo.", "LEITE1": "Escorreu pela mesa inteira.", "LEITE2": "Farofa. Fiz farofa.", "SAL0": "Tem gosto de nada.", "SAL2": "Isso é mar.", "DESCANSO0": "Não cresceu nada. Nem começou.", "DESCANSO2": "Quatro horas depois a massa engoliu a bacia."}.get(erro, "Não deu ponto."), 3.0)
		return
	main.tocar("forno", -8.0)
	prompt(_massa, "", false)
	_assando = 0.6 if main.pressa else 9.0
	main.falas([["Quarenta minutos. É o tempo de arrumar o meu quarto, ela dizia.", 3.4]])


func _tirar() -> void:
	prompt(_forno, "", false)
	main.tocar("cabinet_open", -8.0)
	main.marcar("fornada")
	main.ganhar("pao", true)                         # já na mochila: quem fecha o jogo no meio da conversa não perde o pão
	await main.ligacao([["aurora", "Olha só. Cresceu igual a tu."], ["", "É o cheiro da casa inteira."], ["aurora", "Embrulhei um pra viagem. Ninguém pega estrada de barriga vazia."], ["", "…Que viagem, mãe?"], ["aurora", "Sobe. Vamos comer."]], "aurora")
	main.tocar("item_pega", -9.0)
	main.hud.toast("+ %s   ·   %s" % [str(Fita02Dados.item("pao").get("nome", "Pão")), Game.key_label("inventory", "TAB")])
	_objetivo()


func _falar_padaria() -> void:
	if not main.feito("fornada"):
		await main.ligacao([["aurora", "Lava a mão e me ajuda aqui."], ["aurora", "A receita tá no caderno. Se caiu manteiga em cima, tu lembra."]], "aurora")
	else:
		await main.ligacao([["aurora", "Sobe, filha. Eu já tô indo."]], "aurora")


# ================================================================= i8: telhado e caixa-d'água
func _casinha(t: Transform3D) -> void:
	var m := _reboco()
	var o := t.origin
	caixa(Vector3(3.4, 0.2, 7.4), o + Vector3(0, 2.9, 2.2), pbr("concrete_wall_006", 1.6))
	for q: Array in [[Vector3(0.10, 2.9, 4.7), Vector3(1.66, 1.45, 3.35)], [Vector3(3.4, 2.9, 0.10), Vector3(0, 1.45, 5.76)], [Vector3(0.10, 2.9, 7.2), Vector3(-1.66, 1.45, 2.2)], [Vector3(3.4, 2.9, 0.10), Vector3(0, 1.45, -1.36)], [Vector3(0.10, 0.6, 2.4), Vector3(1.66, 2.6, 0)]]:
		caixa(q[0], o + q[1], m)


func _telhado() -> void:
	var y := TELHADO
	var ch := pbr("concrete_floor_worn_001", 2.8, Color("bcae94"), {"so_relevo": true, "rug": 0.95})
	# laje com o buraco da escada (x -16.8..-14, z -46.3..-39.5)
	for q: Array in [[-20, -51.2, -16.9, -35], [-13.9, -51.2, 20, -35], [-16.9, -51.2, -13.9, -46.3], [-16.9, -39.4, -13.9, -35]]:
		piso(q[0], q[1], q[2], q[3], y + 0.003, ch, 0.3)          # 3 mm acima do topo das paredes de fora
	var pl := pbr("concrete_wall_006", 1.8, Color("d0c8b4"))
	for q: Array in [[Vector3(40.2, 1.05, 0.22), Vector3(0, 0.52, -35.0)], [Vector3(40.2, 1.05, 0.22), Vector3(0, 0.52, -51.2)], [Vector3(0.22, 1.05, 16.2), Vector3(-20, 0.52, -43.1)], [Vector3(0.22, 1.05, 16.2), Vector3(20, 0.52, -43.1)]]:
		caixa(q[0], q[1] + Vector3(0, y, 0), pl)
		bloqueio(Vector3(q[0].x, 4.0, q[0].z), q[1] + Vector3(0, y + 1.5, 0))
	# caixa-d'água: casca de concreto, vazia, com uma portinhola
	var c := Vector3(9.0, y, -43.0)
	var conc := pbr("concrete_wall_008", 2.2, Color("b8c4c4"))
	var azul := pbr("concrete_wall_008", 2.0, Color("6fa8b8"), {"so_relevo": true})
	for i in 24:
		var a := TAU * (i + 0.5) / 24
		if i in [11, 12]:
			caixa(Vector3(0.26, 3.2, 0.92), c + Vector3(cos(a) * 3.4, 3.9, sin(a) * 3.4), conc, true, Vector3(0, -a, 0))
			caixa(Vector3(0.04, 3.2, 0.90), c + Vector3(cos(a) * 3.24, 3.9, sin(a) * 3.24), azul, false, Vector3(0, -a, 0))
			continue
		caixa(Vector3(0.26, 5.5, 0.92), c + Vector3(cos(a) * 3.4, 2.75, sin(a) * 3.4), conc, true, Vector3(0, -a, 0))
		caixa(Vector3(0.04, 5.5, 0.90), c + Vector3(cos(a) * 3.24, 2.75, sin(a) * 3.24), azul, false, Vector3(0, -a, 0))
	for h: float in [0.7, 2.6, 4.9]:
		var tm := TorusMesh.new()
		tm.inner_radius = 3.50
		tm.outer_radius = 3.60
		tm.rings = 48
		tm.ring_segments = 8
		malha(tm, Transform3D(Basis.IDENTITY, c + Vector3(0, h, 0)), liso(Color("8a8478"), 0.6, 0.4)) if h > 2.4 else null
	cilindro(3.6, 0.14, c + Vector3(0, 5.55, 0), conc, false, Vector3.ZERO, 3.3)
	cilindro(3.1, 0.05, c + Vector3(0, 0.03, 0), azul, false)
	placa("ÁGUA", c + Vector3(-3.62, 3.9, 0), -PI * 0.5, 1.1, Color("4a8a9a"), "AlfaSlabOne")
	# a escada de ferro que desce no fundo
	cilindro(0.75, 0.05, c + Vector3(0.9, 0.05, 0), liso(Color("030404"), 1.0), false)
	var fer := liso(Color("b0583a"), 0.5, 0.5)
	for s: float in [-0.26, 0.26]:
		tubo(PackedVector3Array([c + Vector3(1.4, 0.0, s), c + Vector3(1.4, 1.25, s), c + Vector3(1.15, 1.42, s), c + Vector3(0.9, 1.25, s)]), 0.028, fer)
	for i in 5:
		caixa(Vector3(0.03, 0.03, 0.52), c + Vector3(1.4, 0.12 + i * 0.27, 0), fer, false)
	for i in 14:
		var a := TAU * i / 14
		caixa(Vector3(0.10, 0.12, 0.36), c + Vector3(0.9 + cos(a) * 0.80, 0.08, sin(a) * 0.80), conc, false, Vector3(0, -a, 0))
	passagem("E12", c + Vector3(0.95, 0.7, 0), Vector3(1.7, 1.3, 1.7), "ESCADA DE FERRO — DESCER", c + Vector3(-1.4, 0.06, 0), PI * 0.5, c + Vector3(2.9, 1.7, 1.2), -PI * 0.5 - 0.3)
	luz(c + Vector3(0, 3.4, 0), Color("bfe4ee"), 1.8, 7.0)
	som3d("agua_lago", c + Vector3(0.9, -0.5, 0), -20.0, 6.0)
	# varais, antenas, cadeira de praia
	for i in 3:
		var z := -38.0 - i * 1.7
		for x: float in [-9.0, 1.0]:
			caixa(Vector3(0.07, 2.1, 0.07), Vector3(x, y + 1.05, z), liso(Color("8a8a84"), 0.5, 0.5))
		fio(Vector3(-9.0, y + 2.05, z), Vector3(1.0, y + 2.05, z), 0.10)
		for k in 4:
			pano(Vector2(1.9, 1.5), Vector3(-7.7 + k * 2.35 + (i % 2) * 0.5, y + 1.97, z), 0.0, null, {"cor": [Color("d6cebe"), Color("d0a498"), Color("a8bccc")][(i + k) % 3], "forca": 0.16, "atravessa": 0.7})
	for q: Array in [[Vector3(17.6, y, -37.6), 0.4], [Vector3(-18.6, y, -49.4), 1.8], [Vector3(4.0, y, -49.6), 0.0]]:
		caixa(Vector3(0.05, 3.2, 0.05), q[0] + Vector3(0, 1.6, 0), liso(Color("9a9a94"), 0.4, 0.7), false)
		for k in 6:
			caixa(Vector3(1.3 - k * 0.14, 0.02, 0.02), q[0] + Vector3(0, 3.0, -0.4 + k * 0.17).rotated(Vector3.UP, 0.0), liso(Color("9a9a94"), 0.4, 0.7), false, Vector3(0, q[1], 0))
	modelo("mid_century_lounge_chair", Vector3(15.6, y, -38.6), 2.6)
	interagir(Vector3(15.6, y + 0.6, -38.6), Vector3(1.4, 1.2, 1.4), "CADEIRA — OLHAR O CÉU", func() -> void:
		main.falas([["Daqui dá pra ver a trincha. As nuvens têm cerda.", 3.0], ["Tem uma aranha andando no sol.", 2.2]]))


# ================================================================= Aurora
class Mae extends Fita02Ameaca:
	var d: Fita02Andar
	var onde := ""
	var vira := false
	var em_cena := false             # quem manda é a cena
	var atriz: Fita02Atriz
	var _t := 0.0
	var _yaw := 0.0

	## Troca o boneco pela atriz: pisca, muda de cara, vira pisando.
	func vestir() -> void:
		var e := corpo.scale
		var y := corpo.position
		corpo.queue_free()
		atriz = Fita02Atriz.criar("aurora")
		atriz.scale = e
		atriz.position = y
		add_child(atriz)
		corpo = atriz
		anim = atriz.anim
		atriz.humor("neutro", "sorriso", 0.01)

	func por(o: String) -> void:
		if o == onde:
			return
		onde = o
		vira = false
		visible = true
		flutua = true
		match o:
			"casa":
				global_position = d.MAE_CASA
				rotation.y = PI * 0.5           # de frente para o fogão (+X)
				animar("cozinha")
			"padaria":
				global_position = d.MAE_PAD
				rotation.y = PI
				animar("parado")
			"janela":
				global_position = d.MAE_JANELA
				rotation.y = 0.0
				for mi: VisualInstance3D in corpo.find_children("*", "VisualInstance3D", true, false):
					mi.layers = 1                # esta foto sai
				animar("acena")

	func agir(delta: float) -> void:
		_t += delta
		if em_cena:
			return
		var giro := absf(angle_difference(_yaw, rotation.y)) / maxf(delta, 0.001)
		_yaw = rotation.y
		if onde == "casa":
			if vira or distancia() < 3.4:
				vira = true
				olhar_para(main.player.global_position, delta, 2.6)
				animar("gira" if giro > 0.35 else "enxuga")
			if distancia() > 7.5 and vira:
				vira = false
			if not vira:
				rotation.y = lerp_angle(rotation.y, PI * 0.5, delta * 2.0)
				animar("cozinha")
		elif onde == "padaria":
			olhar_para(main.player.global_position, delta, 2.0)
			animar("gira" if giro > 0.35 else "enxuga")
		elif onde == "janela":
			olhar_para(main.player.global_position, delta, 1.5)


func _process(delta: float) -> void:
	_t += delta
	for q: Array in _caindo:                      # mais uma carta, sem pressa
		var k := fmod(_t + float(q[1]), 5.1) / 1.9
		var ct := q[0] as MeshInstance3D
		ct.visible = k < 1.0
		var ph := _t * 5.0 + float(q[1])
		ct.position = (q[2] as Vector3) + Vector3(sin(ph) * 0.16 * k, lerpf(3.92, 1.16, k), cos(ph * 0.8) * 0.12 * k)
		ct.rotation = Vector3(sin(ph * 1.1) * 0.7 * k, float(q[1]) + k * 2.0, PI * 0.5 * (1.0 - minf(1.0, k * 3.0)) + cos(ph) * 0.6 * k)
	if _balanco != null:
		_balanco.rotation.x = sin(_t * 1.7) * 0.32
	if _ponteiros != null and _ponteiros.get_child_count() > 1:
		if anom == "relogio":
			(_ponteiros.get_child(1) as Node3D).rotation.z += delta * 3.4
			(_ponteiros.get_child(0) as Node3D).rotation.z += delta * 0.3
		elif main != null and main.marcado("recusa"):
			(_ponteiros.get_child(1) as Node3D).rotation.z -= delta * 0.10
		else:
			(_ponteiros.get_child(1) as Node3D).rotation.z = -deg_to_rad(240.0)
			(_ponteiros.get_child(0) as Node3D).rotation.z = -deg_to_rad(320.0)
	if main == null or main.andar != self or main.player == null:
		return
	if _assando > 0.0 and main.livre():
		_assando -= delta
		_forno_luz.light_energy = 2.4 + sin(_t * 9.0) * 0.3
		if _assando <= 0.0:
			_forno_luz.light_energy = 1.2
			main.tocar("acerto", -10.0)
			main.legenda("Tá na hora. Dá pra sentir daqui.")
			prompt(_forno, "", true)
	var vt := _an.get("vulto") as Node3D
	if vt != null and vt.visible and main.player.global_position.distance_to(vt.global_position) < 5.5:
		vt.visible = false                     # some quando se chega perto, mas o corredor continua errado
		main.tocar("susto_1", -18.0, 0.8)
	if mae != null and main.livre():
		var baixo: bool = main.player.global_position.y < 6.0
		if (mae.onde == "casa" and baixo) or (mae.onde == "padaria" and not baixo):
			_por_mae()


func ao_renascer() -> void:
	_entrou = false
	_volta = []
	_lado_em = ""
	_por_mae()


# ================================================================= teste e revisão
func _ida() -> Array:                            # do patamar A até a ponta certa
	if main.marcado("casa_achada"):
		return []
	if anom == "":
		return [Vector3(-12.0, Y3, ZC), Vector3(12.0, Y3, ZC), Vector3(15.4, Y3, ZC), Vector3(16.12, Y3, -46.0), Vector3(16.12, Y3 + 1.5, -49.95)]
	return [Vector3(-11.0, Y3, ZC), Vector3(-15.4, Y3, ZC), Vector3(-16.12, Y3, -44.2), Vector3(-16.12, Y3 + 1.5, -40.25)]


func _cruza() -> Variant:
	if main.marcado("casa_achada"):
		return null
	return Vector3(14.2, Y3 + 1.5, -49.95) if anom == "" else Vector3(-14.2, Y3 + 1.5, -40.25)


func _sobe() -> Array:                           # do meio patamar de A até o piso
	return [Vector3(-14.68, Y3 - 0.2, -44.2), Vector3(-15.2, Y3, ZC)]


func roteiro() -> Array:
	var r := [
		["conferir", "chegou pela escada de incêndio", func() -> bool: return main.andar == self],
		["ir", Vector3(0, 0.05, -20.0)],
		["ir", Vector3(-20.6, 0.05, 23.0)],
		["usar", "AMARELINHA"],
		["ir", Vector3(1.0, 0.05, -38.6)],
		["usar", "INTERFONE"],
		["conferir", "ouviu a regra da mãe", func() -> bool: return main.marcado("interfone")],
		["ir", Vector3(-4.0, 0.05, -50.0)],
		["usar", "CAIXA DO F-34"],
		["ir", Vector3(-12.6, 0.05, ZC)],
		["reto", [Vector3(-15.4, 0, ZC), Vector3(-16.12, 0, -44.2), Vector3(-16.12, 1.5, -40.25)], 0.45],
		["emenda", Vector3(-14.2, 1.5, -40.25)],
		["reto", _sobe, 0.45],
	]
	for i in 9:
		r.append(["reto", _ida, 0.45])
		r.append(["emenda", _cruza])
		r.append(["reto", func() -> Array: return _sobe() if not main.marcado("casa_achada") else [], 0.45])
		r.append(["reto", func() -> Array: return [Vector3(-11.5, Y3, ZC)] if not main.marcado("casa_achada") else [], 0.6])
	r.append_array([
		["conferir", "achou o BLOCO F", func() -> bool: return predio == 5 and main.marcado("casa_achada")],
		["ir", Vector3(-1.0, Y3, -45.2)],
		["usar", "APARTAMENTO 34"],
		["fazer", func() -> void: await main.esperar(0.9)],
		["reto", [Vector3(-1.0, Y3, -45.2), Vector3(-1.0, Y3, -42.4)], 0.5],
		["usar", "GELADEIRA"],
		["responder", "Comer"],
		["usar", "MÃE — FALAR"],
		["esperar", func() -> bool: return int(main.valor("domingos", 0)) == 1 and main.livre(), 8.0, "comer recomeçou o domingo"],
		["ir", Vector3(1.0, Y3, -41.4)],
		["responder", "Agora não"],
		["usar", "MÃE — FALAR"],
		["conferir", "a mãe pediu a fornada", func() -> bool: return main.marcado("falou_mae")],
		["ir", Vector3(-1.0, Y3, -42.4)],
		["reto", [Vector3(-1.0, Y3, -42.4), Vector3(-1.0, Y3, -45.1), Vector3(-12.0, Y3, ZC), Vector3(-14.7, Y3, ZC), Vector3(-14.68, Y3, -44.2), Vector3(-14.68, Y3 - 1.5, -40.25)], 0.45],
		["emenda", Vector3(-16.6, Y3 - 1.5, -40.25)],
		["reto", [Vector3(-16.12, 0.2, -44.2), Vector3(-15.4, 0, ZC), Vector3(-12.0, 0, ZC)], 0.45],
		["ir", Vector3(20.6, 0.05, -40.6)],
		["usar", "CADERNO"],
		["ir", Vector3(14.6, 0.05, -38.0)],
		["usar", "PANFLETO"],
		["ir", Vector3(21.2, 0.05, -40.9)],
		["responder", "250", "1 copo", "1 colher", "4 horas"],
		["usar", "MASSA"],
		["conferir", "receita errada não passa", func() -> bool: return not main.feito("fornada")],
		["responder", "250", "1 copo", "1 colher", "40 min"],
		["usar", "MASSA"],
		["ir", Vector3(24.0, 0.05, -43.4)],
		["esperar", func() -> bool: return _forno.get_meta("interaction")["enabled"] and main.livre(), 30.0, "o pão assou"],
		["usar", "FORNO"],
		["conferir", "fornada pronta", func() -> bool: return main.feito("fornada")],
		["item", "pao"],
		["ir", Vector3(-12.6, 0.05, ZC)],
		["reto", [Vector3(-15.4, 0, ZC), Vector3(-16.12, 0, -44.2), Vector3(-16.12, 1.5, -40.25)], 0.45],
		["emenda", Vector3(-14.2, 1.5, -40.25)],
		["reto", _sobe, 0.45],
		["reto", [Vector3(-12.0, Y3, ZC), Vector3(-1.0, Y3, ZC), Vector3(-1.0, Y3, -42.4)], 0.45],
		["ir", Vector3(-6.4, Y3, -37.3)],
		["foto", "foto_de_casa", Vector3(-4.9, Y3, -37.4)],
		["conferir", "a foto saiu sem ninguém", func() -> bool: return main.marcado("foto_de_casa")],
		["usar", "MINHA CAMA"],
		["esperar", func() -> bool: return main.save.d["ponto"] == "cama" and main.livre(), 8.0, "descansou"],
		["ir", Vector3(0.6, Y3, -36.2)],
		["reto", [Vector3(0.6, Y3, -36.2), Vector3(0.6, Y3, -33.9)], 0.4],
		["usar", "VASOS"],
		["usar", "MUDA"],
		["item", "muda_4"],
		["reto", [Vector3(0.6, Y3, -33.9), Vector3(0.6, Y3, -36.6)], 0.5],
		["ir", Vector3(1.0, Y3, -41.4)],
		["responder", "Não, mãe"],
		["usar", "MÃE — FALAR"],
		["esperar", func() -> bool: return main.marcado("recusa"), 4.0, "disse não"],
		["ir", Vector3(-1.0, Y3, -42.4)],
		["reto", [Vector3(-1.0, Y3, -42.4), Vector3(-1.0, Y3, -45.1), Vector3(-12.0, Y3, ZC), Vector3(-14.7, Y3, ZC), Vector3(-14.68, Y3, -44.2), Vector3(-14.68, Y3 - 1.5, -40.25)], 0.45],
		["emenda", Vector3(-16.6, Y3 - 1.5, -40.25)],
		["reto", [Vector3(-16.12, 0.2, -44.2), Vector3(-15.4, 0, ZC), Vector3(-12.0, 0, ZC)], 0.45],
		["foto", "foto_conjunto", Vector3(1.0, 0.05, -14.0)],
		["conferir", "ela saiu na foto", func() -> bool: return main.feito("foto_conjunto")],
		["ir", Vector3(-12.6, 0.05, ZC)],
		["reto", [Vector3(-15.4, 0, ZC), Vector3(-16.12, 0, -44.2), Vector3(-16.12, 1.5, -40.25)], 0.45],
		["emenda", Vector3(-14.2, 1.5, -40.25)],
		["reto", _sobe, 0.45],
		["reto", [Vector3(-12.0, Y3, ZC), Vector3(-15.4, Y3, ZC), Vector3(-16.12, Y3, -44.2), Vector3(-16.12, Y3 + 1.5, -40.25)], 0.45],
		["emenda", Vector3(-14.2, Y3 + 1.5, -40.25)],
		["reto", [Vector3(-14.68, TELHADO - 0.2, -44.2), Vector3(-15.2, TELHADO, ZC), Vector3(-12.0, TELHADO, ZC)], 0.45],
		["ir", Vector3(4.4, TELHADO, -43.0)],
		["reto", [Vector3(4.4, TELHADO, -43.0), Vector3(7.6, TELHADO, -43.0)], 0.4],
		["passagem", "E12"],
	])
	return r


func vistas() -> Array:
	return [
		["i1_portaria", Vector3(-10.0, 0.05, -31.0), -110.0, 0.0],
		["i1_vidro", Vector3(3.0, 0.05, -38.8), 168.0, 4.0],
		["i9_praca", Vector3(0.0, 0.05, -24.0), 180.0, 8.0],
		["i9_blocos", Vector3(20.0, 0.05, 24.0), 40.0, 16.0],
		["i9_nosso", Vector3(4.0, 0.05, -10.0), 4.0, 20.0],
		["i9_parquinho", Vector3(12.0, 0.05, 20.0), -52.0, 2.0],
		["i2_hall", Vector3(11.4, 0.05, -42.4), 72.0, 0.0],
		["i2_corredor", Vector3(-13.0, Y3, ZC), -90.0, 0.0],
		["i2_corredor_b", Vector3(-4.6, Y3, -44.7), -72.0, 0.0],
		["i2_bicicleta", Vector3(-9.0, Y3, ZC), -90.0, 0.0, func() -> void: _ver("bicicleta")],
		["i2_vulto", Vector3(-2.0, Y3, ZC), -90.0, 0.0, func() -> void: _ver("vulto")],
		["i2_patamar", Vector3(-16.12, Y3 + 0.75, -42.7), 180.0, 4.0, func() -> void: _ver("")],
		["i9_empena", Vector3(33.0, 0.05, -26.0), 58.0, 14.0],
		["i9_onda", Vector3(-6.4, 0.05, -14.0), 22.0, -4.0],
		["i1_painel", Vector3(-3.4, 0.05, -34.6), 42.0, 4.0],
		["i7_cartas", Vector3(-0.6, 0.05, -50.2), 42.0, -10.0],
		["i4_doces", Vector3(25.6, 0.05, -33.4), 12.0, -16.0],
		["i4_paes", Vector3(26.4, 0.05, -41.0), -92.0, -2.0],
		["i3_mesa", Vector3(0.9, Y3, -40.6), -72.0, -12.0],
		["i2_escada", Vector3(-15.0, Y3, -45.6), 180.0, -8.0, func() -> void: _ver("")],
		["i3_casa", Vector3(-1.2, Y3, -42.8), -140.0, -2.0],
		["i3_cozinha", Vector3(0.4, Y3, -37.4), -62.0, -4.0],
		["i3_sala", Vector3(5.4, Y3, -37.6), 118.0, -2.0],
		["i5_quarto", Vector3(-4.8, Y3, -36.0), 58.0, -8.0],
		["i6_varanda", Vector3(-1.4, Y3, -34.2), -128.0, -4.0],
		["i6_vista", Vector3(0.6, Y3, -33.2), 180.0, -8.0],
		["i7_correio", Vector3(-3.0, 0.05, -47.2), 12.0, 0.0],
		["i4_padaria", Vector3(14.4, 0.05, -43.6), -96.0, -4.0],
		["i4_balcao", Vector3(27.0, 0.05, -41.4), 142.0, 0.0],
		["i8_telhado", Vector3(-12.4, TELHADO, ZC), -86.0, 4.0],
		["i8_caixa", Vector3(6.9, TELHADO, -43.0), -90.0, -14.0],
		["i9_mae", Vector3(1.0, 0.05, -14.0), 0.0, 26.0, func() -> void:
			main.marcar("recusa")
			_hora()
			_por_mae()],
		["i9_mae_zoom", Vector3(1.0, 0.05, -14.0), 4.4, 27.6, func() -> void: main.player.zoom = 3.8, "foto"],
	]


func _ver(a: String) -> void:
	predio = 2
	anom = a
	_aplicar()
