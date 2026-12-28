extends Fita02Andar
## ANDAR 12 — Ginásio à noite (bloco j). O acampamento da expedição montado em cima da quadra.
## Túnel (j1) → embaixo da arquibancada, onde os quatro só existem na foto (j2) → quadra das cinco barracas (j3).
## Remontar a noite em três fotos: barraca do Jericó (j4), casa laranja de compensado (j5) e cabine do placar (j6).
## Depois: dividir o pão, a foto dos quatro, a carta na mesa do juiz (j8) e a arquibancada que passa do teto (j9).
## Os Quatro: andam quando ela anda. Quando ela para, falta um passo. Fotografar fixa cada um onde está.
## A verdade daquela noite: apitaram três vezes. Ela ouviu e aumentou o volume. Placar: ficaram 4, saiu 1.
## Entrada: E12 (escada de ferro). Saída: E13 (último degrau). Manual: docs/fita02/KIT.md

const CEL := 3.0
const COLS := 24
const LINS := 11
const ALTO := 24.0
const FOLGA_ARQ := 0.6435                          # atan(0,6 / 0,8): inclinação da arquibancada
const GENTE := {
	"sunny": ["cri_sunny", 1.74, "“Eu esperei.”", "Sunny. Com o chapéu e tudo. Fica aí, tá? Eu já volto."],
	"dottir": ["cri_exp3", 1.66, "“Um, dois, três, quatro…”", "Dottir. Ela tá contando a gente."],
	"kevin": ["cri_exp4", 1.90, "“Falei que dava azar.”", "Kevin. Sinistro até parado."],
	"jerico": ["cri_jerico", 1.82, "“Você ouviu o apito?”", "Oi, Albert."],
}
const FOGO := Vector3(0, 0, 0)
const TENDA := Vector3(-11.0, 0, -9.5)
const TENDA_YAW := 0.858
const HOLOFOTE := Vector3(18.0, 0, -6.0)

var _abre := {}                                    # paredes do labirinto que não existem
var _vultos := {}
var _alvo_vulto := {}
var _digitos := {"fica": [] as Array[Label3D], "sai": [] as Array[Label3D]}
var _jantar: Array[Node3D] = []
var _chama: MultiMeshInstance3D
var _luz_fogo: OmniLight3D
var _seguidor: SpotLight3D
var _torcida: AudioStreamPlayer3D
var _luzes_subida: Array[Node3D] = []
var _pratos_cheios: Array[Node3D] = []
var _lampiao: OmniLight3D
var _tela_tablet: MeshInstance3D
var _luz_tablet: OmniLight3D
var _areas := {}
var _vol := 0
var _t := 0.0
var _acampou := Vector3.ZERO
var _pl_1x4: Array[Label3D] = []                    # o repetidor do túnel: "1 × 4"...
var _pl_009: Label3D                                # ...e o que ele mostra por um segundo
var _toque: AudioStreamPlayer3D                     # telefone da mesa do juiz


func construir() -> void:
	musica = "mus_andar_3"
	_casca()
	_tunel()
	_labirinto()
	_arquibancadas()
	_quadra()
	_acampamento()
	_barraca_jerico()
	_casa()
	_placar()
	_cabine()
	_colchoes()
	_mesa_do_juiz()
	_ultimo_degrau()
	_os_quatro()
	zona("j3", Vector3(6, 10, 0), Vector3(80, 24, 62), {"piso": "wood", "eco": [0.85, 0.35, 0.30, 1.0], "amb": "amb_ginasio", "amb_db": -12.0})
	zona("j2", Vector3(-9, 1.6, -25.5), Vector3(72.4, 3.6, 9.4), {"piso": "concrete", "eco": [0.6, 0.5, 0.18, 0.8], "amb": "amb_ferragem", "amb_db": -12.0})
	zona("j2", Vector3(-40.5, 1.6, -9), Vector3(9.4, 3.6, 24.4), {"piso": "concrete", "eco": [0.6, 0.5, 0.18, 0.8], "amb": "amb_ferragem", "amb_db": -12.0})
	zona("j1", Vector3(-63, 2.5, 0), Vector3(36.2, 5.4, 6.4), {"piso": "rubber", "eco": [0.55, 0.4, 0.22, 0.9], "amb": "amb_ferragem", "amb_db": -18.0})
	zona("j4", TENDA + Vector3(0, 1.4, 0), Vector3(6.2, 3.2, 6.2), {"piso": "carpet", "eco": [0.12, 0.9, 0.02, 0.2], "amb": "amb_ginasio", "amb_db": -22.0})
	zona("j5", Vector3(35, 2.2, 0), Vector3(8.4, 4.8, 10.6), {"piso": "wood", "eco": [0.4, 0.6, 0.12, 0.7], "amb": "amb_ginasio", "amb_db": -20.0})
	zona("j6", Vector3(37, 7.4, -26), Vector3(12.4, 4.4, 6.6), {"piso": "metal", "eco": [0.2, 0.7, 0.05, 0.3], "amb": "amb_ginasio", "amb_db": -20.0})
	zona("j7", Vector3(-28, 3, -38.2), Vector3(24.4, 6.6, 16.4), {"piso": "rubber", "eco": [0.3, 0.8, 0.06, 0.4], "amb": "amb_ferragem", "amb_db": -26.0})
	zona("j8", Vector3(0, 1.5, 15.6), Vector3(12, 3.6, 5.0), {"piso": "wood", "eco": [0.85, 0.35, 0.30, 1.0], "amb": "amb_ginasio", "amb_db": -14.0})
	zona("j9", Vector3(22, 19, 43), Vector3(12.4, 24, 32), {"piso": "wood", "eco": [0.8, 0.4, 0.3, 1.0], "amb": "vento_alcapao", "amb_db": -18.0})
	ponto("inicio", Vector3(-79.0, 0.05, 0), -PI * 0.5)
	assar_nav()


func ambiente(env: Environment) -> void:
	env.ambient_light_color = Color(0.46, 0.54, 0.72)
	env.fog_enabled = false


func ao_entrar() -> void:
	if _nums() == Vector2i(4, 1):                      # fechou o jogo logo depois de acertar: o placar certo não pode ficar mudo
		main.marcar("j_placar")
	main.base_ambiente(1.20, 1.16)
	main.cor_ambiente(Color(0.58, 0.63, 0.78))
	main.fill_luz(0.34)
	_acampou = pontos["barraca"][0]
	if not main.marcado("viu_quadra"):
		pontos["barraca"] = pontos["inicio"]          # antes de achar a barraca, quem a pega devolve ao túnel
	_mostra_placar()
	_estado()
	_objetivo()


func _objetivo() -> void:
	if not main.marcado("viu_quadra"):
		main.objetivo("Achar a saída para a quadra.")
	elif not (main.marcado("verdade_1") and main.marcado("verdade_2") and main.marcado("verdade_3")):
		if not main.marcado("prancheta"):
			main.objetivo("Olhar o acampamento.")
		else:
			var f: Array[String] = []
			for q: Array in [["verdade_1", "a barraca do Jericó"], ["verdade_2", "a casa laranja"], ["verdade_3", "o placar"]]:
				if not main.marcado(q[0]):
					f.append(q[1])
			main.objetivo("Remontar aquela noite: %s." % ", ".join(f))
	elif not main.marcado("jantar"):
		main.objetivo("Dividir o pão na fogueira.")
	elif not main.feito("foto_ginasio"):
		main.objetivo("Fotografar os quatro.")
	elif not main.feito("carta"):
		main.objetivo("Escrever no livro em branco: mesa do juiz.")
	else:
		main.objetivo("Subir a arquibancada até o último degrau.")


# ================================================================= o ginásio
func _casca() -> void:
	var baixo := pbr("painted_concrete", 3.0, Color("8f9c98"), {"so_relevo": true})
	var faixa := pbr("painted_concrete", 3.0, Color("2f5a80"), {"so_relevo": true})
	var chapa := pbr("box_profile_metal_sheet", 2.6, Color("56646f"), {"so_relevo": true})
	piso(-45.2, -30.2, 45.2, 30.2, -0.01, pbr("concrete_floor_worn_001", 3.0, Color("a8a49c")))
	# paredes (norte, leste, oeste inteiras; sul com o rasgo da arquibancada que continua)
	parede(Vector3(-45, 0, -30), Vector3(45, 0, -30), 9.6, 0.3, baixo, [{"em": 19.5, "larg": 1.4, "alt": 2.2}], {"rodape": faixa, "alt_rodape": 1.5})
	parede(Vector3(45, 0, -30), Vector3(45, 0, 30), 9.6, 0.3, baixo, [], {"rodape": faixa, "alt_rodape": 1.5})
	parede(Vector3(-45, 0, 30), Vector3(-45, 0, -30), 9.6, 0.3, baixo, [{"em": 31.5, "larg": 2.2, "alt": 2.4}], {"rodape": faixa, "alt_rodape": 1.5})
	parede(Vector3(45, 0, 30), Vector3(28, 0, 30), 9.6, 0.3, baixo)
	parede(Vector3(28, 0, 30), Vector3(16, 0, 30), 8.8, 0.3, baixo)
	parede(Vector3(16, 0, 30), Vector3(-45, 0, 30), 9.6, 0.3, baixo)
	for q: Array in [[Vector3(-45, 9.6, -30), Vector3(45, 9.6, -30)], [Vector3(45, 9.6, -30), Vector3(45, 9.6, 30)], [Vector3(-45, 9.6, 30), Vector3(-45, 9.6, -30)], [Vector3(45, 9.6, 30), Vector3(28, 9.6, 30)], [Vector3(16, 9.6, 30), Vector3(-45, 9.6, 30)]]:
		parede(q[0], q[1], ALTO - 9.6, 0.2, chapa)
	# janelas altas: a noite pintada atrás do vidro
	var noite := liso(Color("5f7fb8"), 0.6, 0.0, 0.55)
	var cx := liso(Color("2a3038"), 0.6, 0.3)
	for z: float in [-29.86, 29.86]:
		for i in 12:
			var x := -40.0 + i * 7.2
			if z > 0.0 and x > 12.0 and x < 32.0:
				continue
			caixa(Vector3(4.6, 2.4, 0.04), Vector3(x, 17.4, z), noite, false)
			for k in 4:
				caixa(Vector3(0.08, 2.5, 0.10), Vector3(x - 2.3 + k * 1.533, 17.4, z), cx, false)
			for y: float in [16.2, 17.4, 18.6]:
				caixa(Vector3(4.7, 0.08, 0.10), Vector3(x, y, z), cx, false)
	# telhado com três rasgos de claraboia: por eles entra o luar
	var telha := pbr("corrugated_iron", 3.0, Color("5a6672"))
	for q: Array in [[-30.2, -13.2], [-10.8, -1.2], [1.2, 10.8], [13.2, 30.2]]:
		teto(-45.2, q[0], 45.2, q[1], ALTO, telha, 0.2)
	for z: float in [-12.0, 0.0, 12.0]:
		caixa(Vector3(90, 0.03, 2.4), Vector3(0, ALTO + 0.4, z), noite, false, Vector3.ZERO, "luz_ceu")
	# treliças
	var fer := liso(Color("6e7880"), 0.5, 0.45)
	for i in 11:
		var x := -45.0 + i * 9.0
		caixa(Vector3(0.16, 0.16, 60), Vector3(x, 21.6, 0), fer, false)
		caixa(Vector3(0.16, 0.16, 60), Vector3(x, 23.7, 0), fer, false)
		for k in 20:
			caixa(Vector3(0.08, 2.85, 0.08), Vector3(x, 22.65, -28.5 + k * 3.0), fer, false, Vector3(0.72 if k % 2 == 0 else -0.72, 0, 0))
	for z: float in [-20.0, 0.0, 20.0]:
		caixa(Vector3(90, 0.12, 0.12), Vector3(0, 21.6, z), fer, false)
	# campânulas apagadas
	for x: float in [-27.0, -9.0, 9.0, 27.0]:
		for z: float in [-10.0, 10.0]:
			caixa(Vector3(0.03, 2.4, 0.03), Vector3(x, 20.4, z), fer, false)
			cilindro(0.55, 0.60, Vector3(x, 19.0, z), liso(Color("3c464c"), 0.4, 0.5), false, Vector3.ZERO, 0.16)
	var lua := DirectionalLight3D.new()
	lua.light_color = Color("9db8ff")
	lua.light_energy = 0.55
	lua.rotation = Vector3(deg_to_rad(-68.0), deg_to_rad(24.0), 0)
	lua.shadow_enabled = true
	lua.directional_shadow_max_distance = 80.0
	lua.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	add_child(lua)
	# placas de saída
	for q: Array in [[Vector3(-32.9, 3.5, -1.5), PI * 0.5, "TÚNEL"], [Vector3(16.5, 3.4, -18.0), 0.0, "ARQUIBANCADA"], [Vector3(22.0, 3.3, 17.8), PI, "SUBIDA"]]:
		var b := Basis(Vector3.UP, q[1])
		caixa(Vector3(1.9, 0.42, 0.10), q[0], liso(Color("0f5a34"), 0.5, 0.0, 0.5), false, Vector3(0, q[1], 0))
		placa(q[2], q[0] + b * Vector3(0, 0, 0.06), q[1], 0.24, Color("d8ffe4"), "Oswald", 1.2)
		luz(q[0] + b * Vector3(0, -0.1, 0.7), Color("6affa0"), 0.5, 5.0)
	particulas("poeira", Vector3(0, 6, 0), Vector3(60, 12, 34), 220)
	for q: Array in [[-24.0, -12.0], [-10.0, 0.0], [3.0, 12.0], [9.0, -12.0], [24.0, 0.0], [31.0, 12.0], [-27.0, 12.0]]:      # o luar entra pelas claraboias
		var em := Vector3(q[0], ALTO - 0.2, q[1])
		facho(em, em + Vector3(-3.94, -ALTO + 0.25, -8.86), 1.15, 1.75, Color("8fb0ff"), 0.050, 0.8)
	for p: Vector3 in [Vector3(-39.6, 0, 24.0), Vector3(-37.4, 0, 27.6)]:
		modelo("f02_plinto" if p.x < -39.0 else "f02_carrinho_bolas", p, 0.6, {"bruto": true, "colide": "caixa"})


# ================================================================= j1: o túnel
func _tunel() -> void:
	var par := pbr("painted_worn_brick", 2.4, Color("c4ccd0"))
	var az := pbr("painted_concrete", 2.0, Color("3d6684"), {"so_relevo": true, "rug": 0.7})
	piso(-81.2, -3.2, -44.8, 3.2, 0.0, pbr("concrete_floor_worn_001", 2.8, Color("8b9a92"), {"so_relevo": true, "rug": 0.62}))
	for q: Array in [[-0.62, "e9c33e"], [-0.42, "ece6d6"], [-0.22, "c8452f"]]:      # as faixas do chão levam até a quadra
		caixa(Vector3(35.4, 0.004, 0.11), Vector3(-62.9, 0.003, q[0]), liso(Color(q[1]), 0.55), false)
	for q: Array in [[4.72, -2.62, 0.085, "8a969c"], [4.70, -2.36, 0.055, "a8553c"], [4.74, 2.60, 0.11, "8a969c"]]:      # canos no alto
		tubo(PackedVector3Array([Vector3(-80.9, q[0], q[1]), Vector3(-45.1, q[0], q[1])]), q[2], liso(Color(q[3]), 0.45, 0.35), false, false, 10)
		for i in 8:
			caixa(Vector3(0.05, 0.30, float(q[2]) * 2.6), Vector3(-78.5 + i * 4.6, float(q[0]) + 0.13, q[1]), liso(Color("5a6266"), 0.5, 0.4), false)
	placa("VISITANTE", Vector3(-67.2, 3.1, 2.885), PI, 1.15, Color(0.17, 0.32, 0.46, 0.85), "AlfaSlabOne")
	placa("QUADRA", Vector3(-53.3, 3.1, -2.885), 0.0, 0.80, Color(0.17, 0.32, 0.46, 0.85), "AlfaSlabOne")
	teto(-81.2, -3.2, -45.0, 3.2, 5.0, pbr("ceiling_interior", 2.4, Color("9aa0a4")), 0.2)
	var o := {"rodape": az, "alt_rodape": 1.3}
	parede(Vector3(-81, 0, -3), Vector3(-45, 0, -3), 5.0, 0.2, par, [], o)
	parede(Vector3(-45, 0, 3), Vector3(-81, 0, 3), 5.0, 0.2, par, [], o)
	parede(Vector3(-81, 0, 3), Vector3(-81, 0, -3), 5.0, 0.2, par, [], o)
	# a escada de ferro da caixa-d'água
	var fer := liso(Color("b0583a"), 0.5, 0.5)
	for s: float in [-0.26, 0.26]:
		tubo(PackedVector3Array([Vector3(-80.5, 0, s), Vector3(-80.5, 5.0, s)]), 0.028, fer, false, false, 8)
	for i in 17:
		caixa(Vector3(0.03, 0.03, 0.52), Vector3(-80.5, 0.25 + i * 0.29, 0), fer, false)
	cilindro(0.62, 0.05, Vector3(-80.5, 4.97, 0), liso(Color("a8d4e0"), 0.6, 0.0, 0.9), false)
	luz(Vector3(-79.9, 4.2, 0), Color("bfe4ee"), 1.1, 5.5)
	passagem("E12", Vector3(-80.5, 1.3, 0), Vector3(0.9, 2.4, 1.1), "ESCADA DE FERRO — SUBIR", Vector3(-79.0, 0.05, 0), -PI * 0.5, Vector3(-78.6, 1.7, -2.88), 0.0)
	for i in 5:
		var x := -75.0 + i * 6.6
		caixa(Vector3(1.4, 0.06, 0.24), Vector3(x, 4.93, 0), liso(Color("fff0d0"), 0.5, 0.0, 1.8 if i != 2 else 0.2), false)
		if i != 2:
			luz(Vector3(x, 4.0, 0), Color("ffe2b0"), 2.6, 9.5)
	# o vestiário do visitante: quatro vãos com camisa e um vazio
	modelo("f02_armario_vest_1", Vector3(-71.4, 0, -2.62), 0.0, {"bruto": true, "colide": "caixa"})
	modelo("f02_armario_vest_2", Vector3(-69.78, 0, -2.62), 0.0, {"bruto": true, "colide": "caixa"})
	for q: Array in [["JERICÓ", -72.33, "10"], ["SUNNY", -71.71, "7"], ["DOTTIR", -71.09, "1"], ["KEVIN", -70.47, "5"], ["A CONFIRMAR", -69.78, ""]]:
		caixa(Vector3(0.40, 0.085, 0.012), Vector3(q[1], 2.0, -2.355), liso(Color("f0e8d4"), 0.8), false)
		placa(q[0], Vector3(q[1], 2.0, -2.347), 0.0, 0.062, Color("22303a"))
		if q[2] != "":
			placa(q[2], Vector3(q[1], 1.33, -2.555), 0.0, 0.20, Color("f4f0e4"), "AlfaSlabOne")
	interagir(Vector3(-71.4, 1.3, -2.3), Vector3(2.4, 1.6, 0.6), "ARMÁRIOS — OLHAR", func() -> void:
		main.falas([["Camisa, toalha, tênis. Pó em tudo.", 2.6], ["Dez, sete, um, cinco. São eles.", 2.4]]))
	interagir(Vector3(-69.78, 1.3, -2.3), Vector3(0.6, 1.6, 0.6), "ARMÁRIO VAZIO — OLHAR", func() -> void:
		main.falas([["Esse não tem pó.", 2.0], ["Alguém limpa todo dia. Esperando.", 2.6]])
		main.anotar("armario_j1", "Vestiário: quatro armários com camisa e pó. O quinto, “a confirmar”, está vazio e limpo. Alguém limpa todo dia."))
	for x: float in [-72.0, -66.0]:
		modelo("f02_banco_vest", Vector3(x, 0, 2.35), 0.0 if x < -70.0 else PI, {"bruto": true, "colide": "caixa"})
	modelo("f02_trofeus", Vector3(-61.2, 0, 2.66), PI, {"bruto": true, "colide": "caixa"})
	luz(Vector3(-61.2, 1.8, 2.1), Color("ffe2b0"), 0.8, 2.6)
	interagir(Vector3(-61.2, 1.3, 2.3), Vector3(1.9, 1.6, 0.6), "TROFÉUS — LER", func() -> void:
		main.falas([["Nove taças. A mesma plaquinha nas nove.", 2.6], ["“Para quem ficou.”", 2.4]])
		main.anotar("trofeus_j1", "Túnel do ginásio: nove taças com a mesma placa, “Para quem ficou”."))
	modelo("f02_quadro_tatico", Vector3(-64.4, 0, -2.45), 0.0, {"bruto": true, "colide": "caixa"})
	quadro("giz_tatica.jpg", Vector3(-64.4, 1.30, -2.437), 0.0, Vector2(1.72, 1.09))
	interagir(Vector3(-64.4, 1.3, -2.2), Vector3(1.8, 1.4, 0.6), "LOUSA DO TÉCNICO — OLHAR", func() -> void:
		main.falas([["Três apitos, todo mundo volta.", 2.4], ["O X sou eu. Fui pro lado errado.", 2.6]]))
	modelo("f02_bebedouro", Vector3(-54.6, 0, 2.70), PI, {"bruto": true, "colide": "caixa"})
	modelo("dirty_football", Vector3(-69.0, 0.0, 1.6), 0.3, {"colide": ""})
	modelo("f02_sapato", Vector3(-72.4, 0.0, 1.85), 0.4, {"colide": "", "tinta": Color("b08a34")})
	modelo("cardboard_box_01", Vector3(-59.8, 0, 2.4), 0.6)
	cartaz("res://assets/fita02/ui/gin_time.jpg", Vector3(-57.0, 2.25, -2.88), 0.0, 1.9)
	interagir(Vector3(-57.0, 2.0, -2.7), Vector3(3.2, 2.0, 0.5), "ESCALAÇÃO DO VISITANTE — LER", func() -> void:
		await main.ler("Escalação", "", ["res://assets/fita02/ui/gin_time.jpg"], {"papel": "papel_branco"})
		if not main.marcado("escalacao"):
			main.marcar("escalacao")
			main.falas([["Jericó, Sunny, Dottir, Kevin. Meu time.", 2.8], ["Eu sou o ponto de interrogação.", 2.4]])
			main.anotar("escalacao", "Túnel do ginásio: escalação do visitante. Jericó, Sunny Dantas, Dottir Canvas, Kevin Carballo. O quinto lugar está “a confirmar”."))
	# o placarzinho repetidor
	caixa(Vector3(1.9, 0.85, 0.12), Vector3(-50.0, 3.5, -2.86), liso(Color("101215"), 0.5, 0.2), false)
	for q: Array in [["fica", -0.6], ["sai", 0.6]]:
		placa(str(q[0]).to_upper(), Vector3(-50.0 + float(q[1]), 3.78, -2.78), 0.0, 0.15, Color("e8dcc0"))
		var dg := placa("0", Vector3(-50.0 + float(q[1]), 3.40, -2.78), 0.0, 0.5, Color("ff5a3a"), "VCR_OSD_MONO_1.001", 2.5)
		_digitos[q[0]].append(dg)
		_pl_1x4.append(dg)
	_pl_1x4.append(placa("×", Vector3(-50.0, 3.42, -2.78), 0.0, 0.32, Color("ff5a3a"), "Oswald", 2.0))
	_pl_009 = placa("009", Vector3(-50.0, 3.40, -2.775), 0.0, 0.58, Color("ff5a3a"), "VCR_OSD_MONO_1.001", 3.2)
	_pl_009.visible = false
	luz(Vector3(-50.0, 3.3, -2.2), Color("ff6a4a"), 0.5, 3.5)
	interagir(Vector3(-50.0, 2.6, -2.7), Vector3(2.0, 2.4, 0.5), "PLACAR — OLHAR", func() -> void:
		main.falas([["Fica um. Sai quatro.", 2.4], ["Que esporte é esse?", 2.0]] if not main.marcado("verdade_3") else [["Agora tá certo.", 2.0]]))
	placa("VISITANTE  ›", Vector3(-46.8, 3.0, -2.86), 0.0, 0.30, Color("e8dcc0"))
	placa("‹  QUADRA PELA ESQUERDA", Vector3(-44.80, 2.85, -1.5), PI * 0.5, 0.20, Color("e8dcc0"))
	_torcida = som3d("torcida", Vector3(6, 6, -26), -15.0, 90.0)


## Uma vez só, quando ela olha: o placar larga o 1 × 4 e marca o número de quem está assistindo à fita.
func _pisca_009() -> void:
	main.marcar("placar_009")
	for v: bool in [true, false]:
		main.tocar("placar_vira", -5.0 if v else -10.0)
		_pl_009.visible = v
		for l in _pl_1x4:
			l.visible = not v
		if v:
			await main.esperar(1.0)
	main.falas([["Um a quatro.", 1.6], ["Por um segundo não era isso.", 2.6]])
	main.anotar("placar_009", "Túnel do ginásio: o placar marca 1 × 4. Por um segundo, marcou 009.")


# ================================================================= j2: embaixo da arquibancada
func _val(c: int, l: int) -> bool:
	return c >= 0 and l >= 0 and ((l <= 2 and c < COLS) or (l < LINS and c <= 2))


func _centro(c: int, l: int) -> Vector3:
	return Vector3(-45.0 + CEL * (c + 0.5), 0.0, -30.0 + CEL * (l + 0.5))


func _borda(a: Vector2i, b: Vector2i) -> Vector3i:
	return Vector3i(mini(a.x, b.x), a.y, 0) if a.x != b.x else Vector3i(a.x, mini(a.y, b.y), 1)


func _vizinhas(a: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
		if _val(a.x + d.x, a.y + d.y):
			r.append(a + d)
	return r


func _labirinto() -> void:
	# busca em profundidade com semente fixa, depois abre os becos: quem é seguida precisa de volta
	var g := RandomNumberGenerator.new()
	g.seed = 1204
	var pilha: Array[Vector2i] = [Vector2i(0, 9)]
	var vista := {Vector2i(0, 9): true}
	while not pilha.is_empty():
		var a: Vector2i = pilha.back()
		var livres := _vizinhas(a).filter(func(v: Vector2i) -> bool: return not vista.has(v)) as Array[Vector2i]
		if livres.is_empty():
			pilha.pop_back()
			continue
		var b: Vector2i = livres[g.randi() % livres.size()]
		_abre[_borda(a, b)] = true
		vista[b] = true
		pilha.append(b)
	for c in COLS:
		for l in LINS:
			if not _val(c, l):
				continue
			var a := Vector2i(c, l)
			var fechadas := _vizinhas(a).filter(func(v: Vector2i) -> bool: return not _abre.has(_borda(a, v))) as Array[Vector2i]
			if _vizinhas(a).size() - fechadas.size() <= 1 and not fechadas.is_empty() and g.randf() < 0.85:
				_abre[_borda(a, fechadas[g.randi() % fechadas.size()])] = true
	# painéis
	var faixas: Array[StandardMaterial3D] = []
	for i in 6:
		var m := imagem("res://assets/fita02/ui/gin_faixa_%d.jpg" % (i + 1), 0.0).duplicate() as StandardMaterial3D
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.backlight_enabled = true
		m.backlight = Color(0.55, 0.52, 0.48)
		m.roughness = 0.55
		faixas.append(m)
	var comp := pbr("plywood", 1.6, Color("8c6f4c"), {"so_relevo": true})
	var osb := pbr("oriented_strand_board", 1.6, Color("c0a070"))
	var fer := liso(Color("707a82"), 0.45, 0.5)
	var ripa := pbr("weathered_planks", 1.2, Color("a89a88"))
	var k := 0
	for c in COLS:
		for l in LINS:
			if not _val(c, l):
				continue
			for d in 2:
				var b := Vector2i(c + 1, l) if d == 0 else Vector2i(c, l + 1)
				var meio := _centro(c, l) + (Vector3(CEL * 0.5, 0, 0) if d == 0 else Vector3(0, 0, CEL * 0.5))
				var yaw := PI * 0.5 if d == 0 else 0.0
				if _val(b.x, b.y):
					if _abre.has(Vector3i(c, l, d)):
						continue
					k += 1
					_painel(meio, yaw, k, faixas, comp if k % 2 == 0 else osb, fer)
				elif d == 1 and l == 2:                     # lado da quadra: ripas, por onde a luz entra
					if c != 20:
						_ripas(meio, 0.0, ripa)
				elif d == 0 and c == 2 and l >= 3:
					if l != 9:
						_ripas(meio, PI * 0.5, ripa)
				else:                                       # pontas
					caixa(Vector3(3.0, 2.8, 0.08), meio + Vector3(0, 1.4, 0), comp, true, Vector3(0, yaw, 0))
	for c in COLS + 1:
		for l in LINS + 1:
			if _val(c, l) or _val(c - 1, l) or _val(c, l - 1) or _val(c - 1, l - 1):
				var p := Vector3(-45.0 + CEL * c, 0, -30.0 + CEL * l)
				if p.x > -44.9 and p.z > -29.9:
					cilindro(0.045, 2.9, p + Vector3(0, 1.45, 0), fer, false, Vector3.ZERO, -1.0, "", 10)
					cilindro(0.11, 0.05, p + Vector3(0, 0.025, 0), fer, false, Vector3.ZERO, -1.0, "", 10)
	# canto noroeste: teto baixo e o painelão por cima
	teto(-45, -30, -33, -18, 2.9, pbr("plywood", 2.0, Color("8a7860")), 0.1)
	caixa(Vector3(12.0, 6.6, 12.0), Vector3(-39, 6.3, -24), pbr("painted_concrete", 3.0, Color("2f5a80"), {"so_relevo": true}))
	caixa(Vector3(12.0, 9.6, 12.0), Vector3(-39, 4.8, 24), pbr("painted_concrete", 3.0, Color("2f5a80"), {"so_relevo": true}))
	letras("CASA", Vector3(-32.9, 6.4, -24), PI * 0.5, 3.0, liso(Color("e8dcc0"), 0.7), 0.08, "AlfaSlabOne")
	letras("CASA", Vector3(-32.9, 6.4, 24), PI * 0.5, 3.0, liso(Color("e8dcc0"), 0.7), 0.08, "AlfaSlabOne")
	# saída norte para a quadra e o portão dos times
	for x: float in [15.0, 18.0]:
		caixa(Vector3(0.08, 2.9, 3.0), Vector3(x, 1.45, -19.5), comp)
	for z: float in [-3.0, 0.0]:
		caixa(Vector3(3.0, 2.9, 0.08), Vector3(-34.5, 1.45, z), comp)
	caixa(Vector3(0.10, 2.9, 0.75), Vector3(-33.1, 1.45, -2.62), comp)
	caixa(Vector3(0.10, 2.9, 0.75), Vector3(-33.1, 1.45, -0.38), comp)
	caixa(Vector3(0.10, 0.65, 1.5), Vector3(-33.1, 2.57, -1.5), comp)
	porta(Vector3(-33.1, 0, -1.5), PI * 0.5, {"nome": "PORTÃO DOS TIMES", "larg": 1.45, "alt": 2.22, "lisa": true, "mat": pbr("painted_metal_shutter", 1.0, Color("b0c0c8")), "id": "portao_times", "tranca": func() -> bool: return main.player.global_position.x > -33.0, "aviso": "O trinco é do lado da quadra."})
	# luz: três refletores virados para baixo da arquibancada
	for q: Array in [[Vector3(-22, 1.7, -14.6), Vector3(-25, 1.0, -28)], [Vector3(0, 1.7, -14.6), Vector3(-3, 1.0, -28)], [Vector3(24, 1.7, -14.8), Vector3(18, 1.0, -28)], [Vector3(-29.4, 1.7, -8), Vector3(-43, 1.0, -11)]]:
		var v: Vector3 = q[1] - q[0]
		modelo("floodlight_tripod", Vector3(q[0].x, 0, q[0].z) - v.normalized() * 0.7 * Vector3(1, 0, 1), atan2(v.x, v.z), {"alt": 2.1})
		foco(q[0], q[1], Color("ffdca6"), 16.0, 26.0, 84.0, true)
	for i in 6:
		luz(Vector3(-39.0 + i * 12.0, 2.6, -25.5), Color("ffcf98"), 1.5, 10.0)
	luz(Vector3(-40.5, 2.6, -15.0), Color("ffcf98"), 1.5, 9.0)
	luz(Vector3(-40.5, 2.6, -4.0), Color("ffcf98"), 1.7, 9.0)
	particulas("poeira", Vector3(-9, 1.4, -25.5), Vector3(70, 2.4, 8), 200)
	particulas("poeira", Vector3(-40.5, 1.4, -9), Vector3(8, 2.4, 22), 70)


func _painel(p: Vector3, yaw: float, k: int, faixas: Array[StandardMaterial3D], comp: Material, fer: Material) -> void:
	var gr := Vector3(0, yaw, 0)
	if k % 5 < 3:
		var q := QuadMesh.new()
		q.size = Vector2(2.86, 1.72)
		malha(q, Transform3D(Basis(Vector3.UP, yaw + (PI if k % 2 == 0 else 0.0)), p + Vector3(0, 1.62, 0)), faixas[(k * 7) % 6])
		caixa(Vector3(3.0, 0.62, 0.05), p + Vector3(0, 0.33, 0), comp, false, gr)
		for y: float in [0.70, 2.54]:
			caixa(Vector3(3.0, 0.04, 0.04), p + Vector3(0, y, 0), fer, false, gr)
	else:
		caixa(Vector3(2.92, 2.55, 0.05), p + Vector3(0, 1.30, 0), comp, false, gr)
		for x: float in [-0.95, 0.0, 0.95]:
			caixa(Vector3(0.07, 2.55, 0.09), p + Basis(Vector3.UP, yaw) * Vector3(x, 1.30, 0), pbr("wood_planks_grey", 0.8), false, gr)
		if k % 7 == 0:
			for s: float in [0.0, PI]:
				placa(["USO INTERNO", "NÃO CORRA", "ELES SENTAM AÍ EM CIMA", "SILÊNCIO DURANTE A CONTAGEM"][(k / 7) % 4], p + Basis(Vector3.UP, yaw + s) * Vector3(0, 1.75, 0.06), yaw + s, 0.16, Color("2a2622"), "Oswald")
	bloqueio(Vector3(3.0, 2.8, 0.14), p + Vector3(0, 1.4, 0), gr)


func _ripas(p: Vector3, yaw: float, m: Material) -> void:
	for i in 5:
		caixa(Vector3(3.0, 0.20, 0.03), p + Vector3(0, 0.30 + i * 0.52, 0), m, false, Vector3(0, yaw, 0))
	bloqueio(Vector3(3.0, 2.8, 0.12), p + Vector3(0, 1.4, 0), Vector3(0, yaw, 0), true)


func _caminho(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var de := {a: a}
	var fila: Array[Vector2i] = [a]
	while not fila.is_empty():
		var x: Vector2i = fila.pop_front()
		if x == b:
			break
		for v in _vizinhas(x):
			if not de.has(v) and _abre.has(_borda(x, v)):
				de[v] = x
				fila.append(v)
	var r: Array[Vector2i] = [b]
	while r[0] != a:
		r.push_front(de[r[0]])
	return r


func _pontos(a: Vector2i, b: Vector2i) -> Array:
	return _caminho(a, b).map(func(c: Vector2i) -> Vector3: return _centro(c.x, c.y))


# ================================================================= arquibancadas
## Um lance de 15 degraus. orig = meio da linha da frente; yaw: −Z local aponta para fora da quadra.
## cortes = [[u0, u1, quantas fileiras de baixo não existem], ...] em metros ao longo da frente.
func _arq(orig: Vector3, yaw: float, comp: float, cortes: Array) -> void:
	var b := Basis(Vector3.UP, yaw)
	var gr := Vector3(0, yaw, 0)
	var pis := pbr("wood_planks_grey", 1.4, Color("b8a890"))
	var bancos := [pbr("wood_table_001", 1.4, Color("d8874a")), pbr("wood_table_001", 1.4, Color("d8874a")), pbr("wood_table_001", 1.4, Color("5a88b0"))]
	var fer := liso(Color("707a82"), 0.45, 0.5)
	for i in 15:
		var y := 0.6 + 0.6 * i
		var v := 0.8 * i
		var ts := [[-comp * 0.5, comp * 0.5]]
		for q: Array in cortes:
			if i < int(q[2]):
				var novo := []
				for t: Array in ts:
					if q[1] <= t[0] or q[0] >= t[1]:
						novo.append(t)
						continue
					if q[0] > t[0]:
						novo.append([t[0], q[0]])
					if q[1] < t[1]:
						novo.append([q[1], t[1]])
				ts = novo
		for t: Array in ts:
			var n := maxi(1, int(ceil((float(t[1]) - float(t[0])) / 12.0)))
			var l := (float(t[1]) - float(t[0])) / n
			for k in n:
				var u := float(t[0]) + l * (k + 0.5)
				caixa(Vector3(l - 0.02, 0.05, 0.56), orig + b * Vector3(u, y - 0.025, -v - 0.34), pis, false, gr)
				caixa(Vector3(l - 0.02, 0.045, 0.28), orig + b * Vector3(u, y + 0.40, -v - 0.20), bancos[(i + k) % 3], false, gr)
				for w_ in maxi(1, int(l / 3.0)):
					caixa(Vector3(0.05, 0.40, 0.22), orig + b * Vector3(u - l * 0.5 + 1.5 + w_ * 3.0, y + 0.19, -v - 0.20), fer, false, gr)
	for i in int(comp / 3.0) + 1:
		var u := -comp * 0.5 + i * 3.0
		var fora := false
		for q: Array in cortes:
			fora = fora or (u > q[0] + 0.1 and u < q[1] - 0.1)
		if fora:
			continue
		caixa(Vector3(0.09, 0.16, 15.0), orig + b * Vector3(u, 4.78, -6.0), fer, false, Vector3(FOLGA_ARQ, yaw, 0))
		for v: float in [6.0, 9.0, 11.9]:
			caixa(Vector3(0.09, 0.45 + 0.75 * v - 2.9, 0.09), orig + b * Vector3(u, 2.9 + (0.45 + 0.75 * v - 2.9) * 0.5, -v), fer, false, gr)
	for v: float in [3.0, 6.0, 9.0]:
		caixa(Vector3(comp, 0.08, 0.08), orig + b * Vector3(0, 2.92, -v), fer, false, gr)
	# saia da frente
	var saia := pbr("plywood", 1.6, Color("3f6688"), {"so_relevo": true})
	var xs := [[-comp * 0.5, comp * 0.5]]
	for q: Array in cortes:
		var novo := []
		for t: Array in xs:
			if q[1] <= t[0] or q[0] >= t[1]:
				novo.append(t)
				continue
			if q[0] > t[0]:
				novo.append([t[0], q[0]])
			if q[1] < t[1]:
				novo.append([q[1], t[1]])
		xs = novo
	for t: Array in xs:
		var l := float(t[1]) - float(t[0])
		caixa(Vector3(l, 0.56, 0.05), orig + b * Vector3((float(t[0]) + float(t[1])) * 0.5, 0.28, -0.02), saia, false, gr)
		bloqueio(Vector3(l, 3.0, 0.3), orig + b * Vector3((float(t[0]) + float(t[1])) * 0.5, 1.5, -0.2), gr, true)


func _lado(orig: Vector3, yaw: float, u: float) -> void:                # tampa da ponta, em degraus
	var b := Basis(Vector3.UP, yaw)
	var m := pbr("plywood", 1.6, Color("3f6688"), {"so_relevo": true})
	for i in 15:
		var h := 0.58 + 0.6 * i
		caixa(Vector3(0.06, h, 0.8), orig + b * Vector3(u, h * 0.5, -0.4 - 0.8 * i), m, false, Vector3(0, yaw, 0))
	bloqueio(Vector3(0.2, 3.0, 12.0), orig + b * Vector3(u, 1.5, -6.0), Vector3(0, yaw, 0))


func _arquibancadas() -> void:
	_arq(Vector3(-3, 0, -18), 0.0, 60.0, [[18.0, 21.0, 4]])               # norte: x −33..27, saída em x 15..18
	_lado(Vector3(-3, 0, -18), 0.0, 30.0)
	_arq(Vector3(-33, 0, 0), PI * 0.5, 36.0, [[0.0, 3.0, 4]])             # oeste: portão dos times em z −3..0
	_arq(Vector3(6, 0, 18), PI, 78.0, [[-17.5, -14.5, 15]])               # sul: corredor da subida em x 20,5..23,5
	# gente de papelão na arquibancada: a torcida
	var pap := liso(Color("8a6a4c"), 1.0)
	var g := RandomNumberGenerator.new()
	g.seed = 77
	for i in 120:
		var norte := i % 2 == 0
		var f := g.randi_range(1, 14)
		var x := g.randf_range(-31.0, 25.0) if norte else g.randf_range(-31.0, 43.0)
		if (norte and f < 5 and x > 14.0 and x < 19.0) or (not norte and x > 19.5 and x < 24.5):
			continue
		var p := Vector3(x, 0.6 + 0.6 * f + 0.42, (-18.0 - 0.8 * f - 0.20) if norte else (18.0 + 0.8 * f + 0.20))
		var gi := Vector3(0, g.randf_range(-0.2, 0.2), g.randf_range(-0.06, 0.06))
		caixa(Vector3(0.46, 0.62, 0.02), p + Vector3(0, 0.31, 0), pap, false, gi)
		esfera(Vector3(0.13, 0.16, 0.012), p + Vector3(0, 0.80, 0), pap, false, gi)


# ================================================================= j3: a quadra
func _risca(a: Vector3, b: Vector3, cor: Material, larg := 0.05) -> void:
	var v := b - a
	var c := (cor as StandardMaterial3D).albedo_color
	var sobe := 0.0007 * (1.0 + signf(snappedf(c.b - c.r, 0.2)))          # vermelha, branca e azul se cruzam: cada cor na sua altura
	caixa(Vector3(v.length() + larg, 0.004, larg), (a + b) * 0.5 + Vector3(0, 0.003 + sobe, 0), cor, false, Vector3(0, atan2(-v.z, v.x), 0))


func _arco(c: Vector3, raio: float, a0: float, a1: float, cor: Material) -> void:
	var n := maxi(6, int(absf(a1 - a0) * raio / 0.35))
	for i in n:
		var p := lerpf(a0, a1, float(i) / n)
		var q := lerpf(a0, a1, float(i + 1) / n)
		_risca(c + Vector3(cos(p), 0, sin(p)) * raio, c + Vector3(cos(q), 0, sin(q)) * raio, cor)


func _quadra() -> void:
	piso(-33.0, -18.0, 45.0, 18.0, 0.0, pbr("wood_floor", 3.2, Color("e0a868"), {"rug": 0.42}), 0.02)
	var br := liso(Color("f0ece0"), 0.4)
	var ve := liso(Color("c8402e"), 0.4)
	var az := liso(Color("2f6aa0"), 0.4)
	for s: float in [-1.0, 1.0]:
		_risca(Vector3(-14, 0, 7.5 * s), Vector3(14, 0, 7.5 * s), br)
		_risca(Vector3(14 * s, 0, -7.5), Vector3(14 * s, 0, 7.5), br)
		_risca(Vector3(14 * s, 0, -2.45), Vector3(8.2 * s, 0, -2.45), br)
		_risca(Vector3(14 * s, 0, 2.45), Vector3(8.2 * s, 0, 2.45), br)
		_risca(Vector3(8.2 * s, 0, -2.45), Vector3(8.2 * s, 0, 2.45), br)
		_arco(Vector3(8.2 * s, 0, 0), 1.8, PI * 0.5, PI * 1.5 if s > 0.0 else -PI * 0.5, br)
		_arco(Vector3(12.4 * s, 0, 0), 6.75, PI * 0.5 if s > 0.0 else -PI * 0.5, PI * 1.5 if s > 0.0 else PI * 0.5, br)
		_risca(Vector3(-20, 0, 10.0 * s), Vector3(20, 0, 10.0 * s), ve, 0.08)
		_risca(Vector3(20 * s, 0, -10), Vector3(20 * s, 0, 10), ve, 0.08)
		_arco(Vector3(20 * s, 0, 0), 6.0, PI * 0.5 if s > 0.0 else -PI * 0.5, PI * 1.5 if s > 0.0 else PI * 0.5, ve)
		_risca(Vector3(-9, 0, 4.5 * s), Vector3(9, 0, 4.5 * s), az)
		_risca(Vector3(9 * s, 0, -4.5), Vector3(9 * s, 0, 4.5), az)
		_risca(Vector3(3 * s, 0, -4.5), Vector3(3 * s, 0, 4.5), az)
	_risca(Vector3(0, 0, -10), Vector3(0, 0, 10), ve, 0.08)
	_arco(Vector3.ZERO, 3.0, 0, TAU, ve)
	_arco(Vector3.ZERO, 1.8, 0, TAU, br)
	modelo("f02_tabela", Vector3(-17.2, 0, 0), PI * 0.5, {"colide": ""})
	modelo("f02_tabela", Vector3(21.0, 0, 11.5), -PI * 0.5 - 0.5, {"colide": ""})
	for p: Vector3 in [Vector3(-18.6, 0, 0), Vector3(22.2, 0, 12.2)]:
		bloqueio(Vector3(1.8, 2.0, 1.4), p + Vector3(0, 1.0, 0))
	for q: Array in [["football", Vector3(-6.2, 0, 11.4)], ["dirty_football", Vector3(9.8, 0, 8.6)], ["arc_hoops_ball", Vector3(-15.4, 0, 4.0)], ["arc_hoops_ball", Vector3(25.6, 0, -14.2)]]:
		modelo(q[0], q[1], q[1].x, {"colide": ""})
	# faixas penduradas na grade da arquibancada
	for q: Array in [[1, -26.0], [4, -15.0], [5, -4.0], [3, 7.0]]:
		cartaz("res://assets/fita02/ui/gin_faixa_%d.jpg" % q[0], Vector3(q[1], 9.6 + 1.7, -29.80), 0.0, 3.0)
	for q: Array in [[2, -24.0], [6, -10.0], [4, 4.0]]:
		cartaz("res://assets/fita02/ui/gin_faixa_%d.jpg" % q[0], Vector3(q[1], 9.6 + 1.7, 29.80), PI, 3.0)
	# a prancheta do técnico, logo na saída
	caixa(Vector3(1.9, 1.42, 0.05), Vector3(12.2, 1.45, -15.8), pbr("dark_wood", 0.9), false, Vector3(0, 0.45, 0))
	cartaz("res://assets/fita02/ui/gin_prancheta.jpg", Vector3(12.2, 1.45, -15.8) + Basis(Vector3.UP, 0.45) * Vector3(0, 0, 0.032), 0.45, 1.30)
	for x: float in [-0.85, 0.85]:
		caixa(Vector3(0.06, 1.7, 0.06), Vector3(12.2, 0.85, -15.8) + Basis(Vector3.UP, 0.45) * Vector3(x, 0, -0.05), pbr("dark_wood", 0.9), false, Vector3(0.10, 0.45, 0))
	bloqueio(Vector3(1.9, 2.0, 0.3), Vector3(12.2, 1.0, -15.8), Vector3(0, 0.45, 0))
	luz(Vector3(12.8, 2.5, -14.4), Color("ffe2b0"), 1.1, 4.5)
	interagir(Vector3(12.3, 1.45, -15.6), Vector3(1.9, 1.4, 0.9), "PRANCHETA — LER", func() -> void:
		await main.ler("Prancheta do técnico", "", ["res://assets/fita02/ui/gin_prancheta.jpg"], {"papel": "papel_branco"})
		if not main.marcado("prancheta"):
			main.marcar("prancheta")
			main.falas([["“Ela.” Sou a bolinha que sai de campo.", 2.8], ["Barraca do Jericó. Casa laranja. Placar. Deixar igual e tirar foto.", 3.4], ["Eu não quero remontar essa noite.", 2.6]])
			main.anotar("prancheta", "Prancheta: remontar a noite em três fotos. 1º tempo, a barraca do Jericó. 2º tempo, a casa laranja. Prorrogação, o placar. Deixar igual; depois a foto.")
		_objetivo())
	sonda(Vector3(4, 5, 0), Vector3(82, 12, 38), 0.7)


# ================================================================= o acampamento
func _boneco(quem: String, an: String, em: Vector3, yaw: float, camada: int, alt := 0.0) -> Node3D:
	var pc := cena(quem)
	var n := Node3D.new()
	n.position = em
	n.rotation.y = yaw
	add_child(n)
	if pc == null:
		return n
	var c := pc.instantiate() as Node3D
	n.add_child(c)
	if alt > 0.0:
		c.scale = Vector3.ONE * (alt / maxf(0.1, caixa_de(c).size.y))
	var ap := c.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null and ap.has_animation(an):
		ap.get_animation(an).loop_mode = Animation.LOOP_LINEAR
		ap.play(an)
		ap.seek(randf() * 2.0)
	for mi: VisualInstance3D in c.find_children("*", "VisualInstance3D", true, false):
		mi.layers = camada
	return n


func _acampamento() -> void:
	# a fogueira de celofane
	modelo("f02_fogueira", FOGO, 0.4, {"colide": ""})
	bloqueio(Vector3(0.9, 0.6, 0.9), FOGO + Vector3(0, 0.3, 0), Vector3(0, 0.6, 0), true)
	var ts: Array[Transform3D] = []
	var g := RandomNumberGenerator.new()
	g.seed = 9
	for i in 22:
		var a := g.randf() * TAU
		var r := g.randf() * 0.17
		ts.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3(0.75, g.randf_range(1.2, 2.3), 0.75)), Vector3(cos(a) * r, 0.14, sin(a) * r)))
	_chama = folhagem(ts, {"malha": _cacho(), "cor": Color("ff5a14"), "cor2": Color("ffc83a"), "vento": 0.16, "sombra": false})
	(_chama.material_override as ShaderMaterial).set_shader_parameter("emissao", 1.5)
	_luz_fogo = luz(FOGO + Vector3(0, 0.75, 0), Color("ff9a48"), 3.4, 13.0, true)
	som3d("fogo_celofane", FOGO + Vector3(0, 0.3, 0), -8.0, 12.0)
	# quatro pratos e quatro canecas; o quinto lugar não tem nada
	var ang := [PI * 1.02, PI * 1.25, PI * 1.75, PI * 1.98]      # do quinto lugar, ninguém fica atrás da chama
	var quem := ["cri_sunny", "cri_jerico", "cri_exp3", "cri_exp4"]
	for i in 4:
		var d := Vector3(cos(ang[i]), 0, sin(ang[i]))
		modelo("f02_prato", FOGO + d * 1.12 + Vector3(0, 0.004, 0), 0.0, {"colide": ""})
		if i != 1:
			modelo("f02_caneca", FOGO + Basis(Vector3.UP, 0.22) * d * 1.16 + Vector3(0, 0.004, 0), i * 1.3, {"colide": ""})
		var pd := modelo("f02_pao", FOGO + d * 1.12 + Vector3(0, 0.02, 0), i * 0.9, {"colide": "", "esc": 0.62})
		_pratos_cheios.append(pd)
		piso(FOGO.x + d.x * 1.95 - 0.42, FOGO.z + d.z * 1.95 - 0.42, FOGO.x + d.x * 1.95 + 0.42, FOGO.z + d.z * 1.95 + 0.42, 0.022, pbr("wool_boucle", 0.8, [Color("c8a050"), Color("6a8a5a"), Color("6a88a8"), Color("a8684a")][i]), 0.02)
		var at := Fita02Atriz.criar(str(quem[i]).trim_prefix("cri_"))
		at.position = FOGO + d * 1.95 + Vector3(0, 0.02, 0)
		at.rotation.y = atan2(-d.x, -d.z)
		add_child(at)
		at.fazer("sentado", 0.0)
		at.anim.seek(i * 1.13, true)
		_jantar.append(at)
	_areas["caneca"] = interagir(FOGO + Vector3(1.9, 0.35, 2.3), Vector3(0.7, 0.8, 0.7), "CANECA AZUL — PEGAR", func() -> void:
		main.marcar("j_caneca")
		main.tocar("item_pega", -10.0)
		_estado()
		main.legenda("Azul, com um lascado na alça. Era a que eu usava."))
	modelo("mrf_mil_ammo_crate", FOGO + Vector3(1.9, 0, 2.3), 0.5, {"colide": ""})
	_areas["caneca_no"] = modelo("f02_caneca", FOGO + Vector3(1.85, 0.36, 2.3), 0.8, {"colide": ""})
	_areas["pao"] = interagir(FOGO + Vector3(0, 0.45, 0), Vector3(2.7, 0.9, 2.7), "PRATOS — DIVIDIR O PÃO", _dividir)
	# cinco barracas: a dela, a do Sunny, a da Dottir, a do Kevin (a do Jericó é a grande)
	_lona_acesa(barraca(Vector3(-1.2, 0, 8.6), PI), Color("d86a34"), 0.55)
	for q: Array in [["SUNNY", Vector3(-9.2, 0, 2.6), PI * 0.5 + 0.25, Color("c8962c"), [["Fechada por dentro.", 1.8], ["Barraca não fecha sozinha por dentro.", 2.4]]], ["DOTTIR", Vector3(8.8, 0, 3.4), -PI * 0.5 - 0.3, Color("3f6fa8"), [["Cinco risquinhos na lona. Todo dia ela contava.", 3.0], ["No último dia são quatro.", 2.4]]], ["KEVIN", Vector3(7.6, 0, -6.4), -PI * 0.5 + 0.75, Color("a83c30"), [["“SINISTRO”, em caneta, na entrada.", 2.6], ["Ele escreveu isso na minha mochila também.", 2.4]]]]:
		_lona_acesa(modelo("f02_barraca", q[1], q[2], {"colide": "malha"}), q[3], 0.42)
		var b := Basis(Vector3.UP, q[2])
		placa(q[0], q[1] + b * Vector3(0, 0.62, 1.70), q[2], 0.16, Color("f0e8d4"), "PatrickHand")
		luz(q[1] + Vector3(0, 0.7, 0), Color("ffb060"), 0.7, 3.0)
		interagir(q[1] + b * Vector3(0, 0.7, 1.2), Vector3(1.5, 1.2, 1.5), "BARRACA: %s — OLHAR" % q[0], func() -> void: main.falas(q[4]))
	# cordões de luz do mastro central até as tabelas
	var bul := liso(Color("ffdf9a"), 0.4, 0.0, 5.0)
	for q: Array in [[Vector3(-14, 4.2, -14), Vector3(14, 4.6, 13)], [Vector3(-14, 4.4, 13), Vector3(14, 4.4, -13)]]:
		fio(q[0], q[1], 1.1, 0.010)
		for i in 15:
			var t := (i + 0.5) / 15.0
			esfera(Vector3.ONE * 0.045, (q[0] as Vector3).lerp(q[1], t) - Vector3(0, 1.1 * 4.0 * t * (1.0 - t) + 0.06, 0), bul, false)
	for p: Vector3 in [Vector3(-14, 0, -14), Vector3(14, 0, 13), Vector3(-14, 0, 13), Vector3(14, 0, -13)]:
		cilindro(0.045, 4.6, p + Vector3(0, 2.3, 0), liso(Color("d8d4c8"), 0.4, 0.4))
		cilindro(0.34, 0.12, p + Vector3(0, 0.06, 0), liso(Color("2a2c30"), 0.8))
	for p: Vector3 in [Vector3(-7.5, 3.1, -7), Vector3(7.5, 3.1, 6.5), Vector3(-7, 3.1, 6.5), Vector3(7.5, 3.1, -7)]:
		luz(p, Color("ffcf90"), 1.5, 10.5)
	modelo("folding_wooden_stool", Vector3(4.6, 0, 6.4), 0.7, {"colide": ""})
	modelo("mrf_mil_ammo_crate_stack", Vector3(11.4, 0, -1.4), 0.2)
	modelo("f02_mochila_infantil", Vector3(-2.7, 0, 7.4), 2.4, {"colide": ""})
	alvo_foto("foto_ginasio", FOGO + Vector3(0, 0.75, -0.7), 15.0, func() -> bool: return main.marcado("jantar"), func() -> void:
		main.falas([["Os quatro. Sentados.", 2.6], ["Ninguém olhou pra câmera. Melhor assim.", 2.8]])
		_estado()
		_objetivo(), true)


## Pinta a lona de uma barraca e a acende por dentro.
func _lona_acesa(no: Node3D, cor: Color, forca: float) -> void:
	for mi: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as BaseMaterial3D
			if m == null or m.resource_name != "lona":
				continue
			var n := m.duplicate() as BaseMaterial3D
			n.albedo_color = cor
			n.emission_enabled = true
			n.emission = cor
			n.emission_energy_multiplier = forca
			mi.set_surface_override_material(i, n)


func _dividir() -> void:
	if main.marcado("jantar"):
		return
	if not (main.marcado("verdade_1") and main.marcado("verdade_2") and main.marcado("verdade_3")):
		main.legenda("Ainda não. Não vou sentar com eles fingindo que não sei.", 3.2)
		return
	if not main.tem("pao"):
		main.legenda("Quatro pratos vazios. Eu não tenho o que pôr.", 3.0)
		return
	main.player.set_travel_lock(true)
	await main.escurecer(1.0, 0.1 if main.pressa else 0.9)
	main.marcar("jantar")                            # o pão só sai da mochila junto com o jantar feito: não há meio-termo no save
	main.gastar("pao")
	_estado()
	if _torcida != null:
		_torcida.stop()
	if main.pressa:
		await main.esperar(0.1)
		if not is_inside_tree():
			return
		await main.escurecer(0.0, 0.1)
	else:
		await _cena_jantar()
		if not is_inside_tree():
			return
	main.player.set_travel_lock(false)
	main.gravar()
	_objetivo()


## Ela senta no quinto lugar, o que não tem prato. Fala com os três, depois com o Albert. Eles levantam a cabeça.
func _cena_jantar() -> void:
	var o := Fita02Olho.criar(main)
	var eu := FOGO + Vector3(0.10, 0.92, 2.02)
	var cabeca := func(i: int) -> Vector3: return (_jantar[i] as Fita02Atriz).osso("cabeca") + Vector3(0, 0.03, 0)
	o.vai(eu, 0.0)
	o.olha(FOGO + Vector3(0.05, 0.02, 1.12), 0.0)     # o chão na frente dela: nenhum prato
	o.tomba(0.0, 0.0)
	o.folego = 0.7
	for i in 4:                                      # no preto: quatro pedaços, quatro pratos
		main.tocar("pao_parte", -9.0, 0.94 + 0.05 * i)
		await main.esperar(0.42)
		main.tocar("prato_barro", -14.0, 0.95 + 0.06 * i)
		await main.esperar(0.36)
	await main.esperar(0.5)
	main.escurecer(0.0, 2.4)
	await o.espera(2.6)
	main.legenda("Quatro pedaços. É da padaria da minha mãe. Mais ou menos.", 3.6)
	o.fov(36.0, 2.2)
	for i: int in [0, 1, 2, 3]:                      # um por um
		o.olha(cabeca.call(i) + Vector3(0, -0.12, 0), 1.0)
		await o.espera(1.15 if i < 3 else 1.6)
	o.olha(FOGO + Vector3(0, 0.55, -0.6), 1.2)
	o.fov(64.0, 1.6)
	main.legenda("Vocês não precisam falar nada.", 2.8)
	await o.espera(3.4)                              # e ninguém fala
	await o.pisca(0.10)
	o.olha(cabeca.call(1) + Vector3(0, -0.05, 0), 0.9)
	o.fov(24.0, 2.4)
	await o.espera(1.4)
	main.legenda("…Come antes que esfrie, Albert.", 3.2)
	await o.espera(1.9)
	(_jantar[1] as Fita02Atriz).olha(o.cam.global_position, 1.0, 1.1)      # ele ouviu
	main.ambiencia("", 0.0)
	o.folego = 0.0
	await o.espera(1.9)
	o.fov(58.0, 1.2)
	o.olha(FOGO + Vector3(0, 0.70, -0.9), 1.0)
	for i: int in [0, 3, 2]:                         # e os outros também
		(_jantar[i] as Fita02Atriz).olha(o.cam.global_position, 1.0, 0.8)
		await o.espera(0.34)
	await o.espera(2.0)
	await o.pisca(0.34)                              # ela pisca: estão comendo, como se nada
	for i in 4:
		(_jantar[i] as Fita02Atriz).solta_olhar(0.05)
	o.folego = 1.2
	main.ambiencia("amb_ginasio", -20.0)
	await o.espera(1.4)
	main.legenda("Oi.", 1.8)
	await o.espera(1.0)
	main.tocar("pano_mexe", -15.0)
	o.vai(Vector3(0.35, 1.60, 3.05), 1.3)
	o.olha(FOGO + Vector3(0, 0.75, -0.7), 1.2)
	await o.espera(1.1)
	await o.entrega(0.6)


func _filme_jantar() -> void:
	main.pressa = false
	for m: String in ["verdade_1", "verdade_2", "verdade_3"]:
		main.save.d["marcas"][m] = true
	main.save.d["itens"].append("pao")
	main.player.teleport(FOGO + Vector3(0.3, 0.05, 3.0), 0.0)
	_dividir()


# ================================================================= j4: a barraca do Jericó (primeira foto)
func _tl(v: Vector3) -> Vector3:
	return TENDA + Basis(Vector3.UP, TENDA_YAW) * v


func _barraca_jerico() -> void:
	var y := TENDA_YAW
	var lona := (pbr("rough_linen", 1.4, Color("8a9a62"), {"uv": false}) as StandardMaterial3D).duplicate() as StandardMaterial3D
	lona.cull_mode = BaseMaterial3D.CULL_DISABLED
	lona.backlight_enabled = true
	lona.backlight = Color(0.34, 0.36, 0.18)
	var pau := pbr("wood_planks_grey", 0.6, Color("c8b090"))
	var rz := atan2(1.4, 2.5)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(2.95, 0.03, 6.3), _tl(Vector3(1.28 * s, 2.21, 0)), lona, true, Vector3(0, y, -rz * s))
		caixa(Vector3(0.03, 1.5, 6.1), _tl(Vector3(2.5 * s, 0.75, 0)), lona, true, Vector3(0, y, 0))
		caixa(Vector3(1.35, 1.52, 0.03), _tl(Vector3(1.82 * s, 0.76, 3.02)), lona, true, Vector3(0, y, 0))
		caixa(Vector3(0.55, 1.5, 0.03), _tl(Vector3(1.05 * s, 0.75, 3.24)), lona, false, Vector3(0, y + 0.95 * s, 0))
	caixa(Vector3(5.0, 1.52, 0.03), _tl(Vector3(0, 0.76, -3.02)), lona, true, Vector3(0, y, 0))
	for z: float in [-3.02, 3.02]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v: Vector3 in ([Vector3(-2.5, 1.5, z), Vector3(0, 2.9, z), Vector3(2.5, 1.5, z)] if z < 0.0 else [Vector3(-2.5, 1.5, z), Vector3(-0.0, 2.9, z), Vector3(2.5, 1.5, z)]):
			st.set_uv(Vector2(v.x, v.y))
			st.add_vertex(v)
		st.generate_normals()
		malha(st.commit(), Transform3D(Basis(Vector3.UP, y), TENDA), lona)
		cilindro(0.035, 2.95, _tl(Vector3(0, 1.47, z * 0.97)), pau, z < 0.0)
	caixa(Vector3(0.06, 0.06, 6.3), _tl(Vector3(0, 2.86, 0)), pau, false, Vector3(0, y, 0))
	caixa(Vector3(4.96, 0.012, 5.9), _tl(Vector3(0, 0.008, 0)), pbr("denim_fabric", 1.2, Color("5a6a58")), false, Vector3(0, y, 0))
	for q: Array in [[-1.0, -2.8], [-1.0, 0.0], [-1.0, 2.8], [1.0, -2.8], [1.0, 0.0], [1.0, 2.8]]:
		var pe := _tl(Vector3(3.7 * float(q[0]), 0.0, float(q[1]) * 1.12))
		fio(_tl(Vector3(2.5 * float(q[0]), 1.5, q[1])), pe + Vector3(0, 0.16, 0), 0.02, 0.008, liso(Color("d8c8a0"), 0.9))
		if not (q[0] == 1.0 and q[1] == 2.8):
			modelo("f02_estaca", pe, y, {"colide": ""})
	var pe0 := _tl(Vector3(3.7, 0.0, 3.14))
	_areas["estaca_no"] = modelo("f02_estaca", pe0, y, {"colide": ""})
	_areas["estaca"] = interagir(pe0 + Vector3(0, 0.25, 0), Vector3(0.7, 0.7, 0.7), "ESTACA — ARRANCAR", _arrancar)
	placa("JERICÓ", _tl(Vector3(0, 1.86, 3.06)), y, 0.24, Color("f0e8d4"), "PatrickHand")
	# dentro
	var cx := pbr("weathered_planks", 0.8, Color("c0a080"))
	caixa(Vector3(0.95, 0.42, 0.55), _tl(Vector3(-0.85, 0.21, -1.0)), cx, true, Vector3(0, y, 0))
	modelo("mrf_mil_cot_folding", _tl(Vector3(1.75, 0, -1.4)), y + PI * 0.5, {"alt": 0.55, "colide": ""})
	modelo("ash_pocket_radio", _tl(Vector3(-1.9, 0, -2.4)), y + 0.4, {"colide": ""})
	modelo("mrf_mil_footlocker", _tl(Vector3(-1.95, 0, 0.6)), y + PI * 0.5, {"alt": 0.42, "colide": ""})
	modelo("ap_book_stack", _tl(Vector3(-1.9, 0.42, 0.7)), y, {"colide": ""})
	cartaz("res://assets/fita02/ui/gin_dia9.jpg", _tl(Vector3(-1.25, 1.02, -2.98)), y, 0.62, 0.03)
	interagir(_tl(Vector3(-1.25, 1.05, -2.75)), Vector3(0.8, 0.9, 0.8), "DIA 9 — LER", func() -> void:
		await main.ler("Relatório do Jericó", "", ["res://assets/fita02/ui/gin_dia9.jpg"], {"papel": "papel_velho"})
		if not main.marcado("dia9"):
			main.marcar("dia9")
			main.falas([["O nome dele é Albert. Ninguém chama.", 2.6], ["“A segunda é para quem vier conversar.” Era eu. Toda noite era eu.", 3.4]])
			main.anotar("dia9", "Relatório do Jericó, dia 9. Sinal combinado: três apitos, volta todo mundo. Na barraca, sempre igual: lampião aceso, apito no mastro, duas canecas no caixote."))
	modelo("f02_lampiao", _tl(Vector3(-0.55, 0.42, -1.05)), y, {"colide": ""})
	_lampiao = luz(_tl(Vector3(-0.55, 0.72, -1.05)), Color("ffc070"), 2.2, 6.5, true)
	_areas["lampiao"] = interagir(_tl(Vector3(-0.55, 0.62, -1.0)), Vector3(0.36, 0.46, 0.36), "LAMPIÃO — ACENDER", func() -> void:
		main.marcar("j_lampiao")
		main.tocar("disjuntor", -20.0, 1.7)
		_montou())
	modelo("f02_caneca", _tl(Vector3(-0.95, 0.42, -0.95)), y + 1.0, {"colide": "", "tinta": Color(1.8, 1.0, 0.5)})
	_areas["caneca2_no"] = modelo("f02_caneca", _tl(Vector3(-1.15, 0.42, -1.05)), y + 2.2, {"colide": ""})
	_areas["caneca2"] = interagir(_tl(Vector3(-1.12, 0.60, -1.0)), Vector3(0.44, 0.44, 0.44), "CAIXOTE — PÔR A OUTRA CANECA", func() -> void:
		if not main.marcado("j_caneca"):
			main.legenda("Só tem uma. A outra é a azul. Deve estar perto do fogo.", 3.0)
			return
		main.marcar("j_caneca2")
		main.tocar("inv_baque", -20.0, 1.5)
		_montou())
	_areas["apito_chao"] = modelo("f02_apito", _tl(Vector3(0.75, 0.30, 0.9)), y + 0.7, {"colide": ""})
	(_areas["apito_chao"] as Node3D).rotation.x = -PI * 0.5
	(_areas["apito_chao"] as Node3D).position.y = 0.03
	_areas["apito_mastro"] = modelo("f02_apito", _tl(Vector3(0, 1.72, -2.86)), y, {"colide": ""})
	_areas["apito"] = interagir(_tl(Vector3(0.75, 0.15, 0.9)), Vector3(0.8, 0.5, 0.8), "APITO — PENDURAR NO MASTRO", func() -> void:
		main.marcar("j_apito")
		main.tocar("item_pega", -12.0)
		_montou())
	_boneco("cri_jerico", "sentado", _tl(Vector3(0.35, 0.02, -1.15)), y, CAMADA_FOTO)
	alvo_foto("cena_1", _tl(Vector3(0.35, 0.75, -1.15)), 9.0, func() -> bool: return _montada_1() and not main.marcado("verdade_1"), _verdade_1)


func _montada_1() -> bool:
	return main.marcado("j_lampiao") and main.marcado("j_caneca2") and main.marcado("j_apito")


func _montou() -> void:
	_estado()
	if _montada_1():
		main.falas([["Lampião, apito, duas canecas.", 2.2], ["Tá igual. Só falta ele.", 2.4]])
		main.dica([Game.key_label("foto", "Clique"), "a foto mostra quem falta"], 6.0)


func _verdade_1() -> void:
	main.marcar("verdade_1")
	main.falas([["Ele tá sentado ali. No lugar dele.", 2.6], ["“Três apitos, volta todo mundo.”", 2.6], ["Eu ri. Falei que ele contava a gente que nem galinha.", 3.2], ["Eu ia dizer uma coisa pra ele quando voltasse. Era coisa boa.", 3.4]])
	main.anotar("verdade_1", "Primeira foto: Jericó na barraca, com as duas canecas. Ele combinou três apitos para todo mundo voltar. Eu ri.")
	_estado()
	_objetivo()


func _arrancar() -> void:
	if not main.marcado("verdade_1"):
		main.legenda("Se eu tirar, a barraca dele cai desse lado. Ainda não.", 3.0)
		return
	main.tocar("arranca", -7.0)
	main.ganhar("estaca")
	_estado()
	main.falas([["Desculpa, Albert. Eu preciso mais que a barraca.", 3.0]])


# ================================================================= j5: a casa laranja (segunda foto)
func _casa() -> void:
	var lar := pbr("plywood", 2.2, Color("d8621a"), {"so_relevo": true})
	var cru := pbr("plywood", 2.0, Color("cfae80"), {"so_relevo": true})
	var ver := pbr("plywood", 2.2, Color("b83c2c"), {"so_relevo": true})
	var br := liso(Color("8a4418"), 0.6)
	# fachada de frente para a quadra (−X): porta no meio, uma janela de cada lado
	parede(Vector3(31, 0, 5), Vector3(31, 0, -5), 3.7, 0.08, lar, [{"em": 5.0, "larg": 1.2, "alt": 2.2}, {"em": 1.95, "larg": 1.5, "alt": 1.25, "base": 1.05}, {"em": 8.05, "larg": 1.5, "alt": 1.25, "base": 1.05}], {"moldura": br, "larg_moldura": 0.12})
	for z: float in [-5.0, 5.0]:
		caixa(Vector3(0.16, 3.7, 0.16), Vector3(30.98, 1.85, z), br, false)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in [Vector3(30.93, 3.66, 6.0), Vector3(30.93, 6.9, 0), Vector3(30.93, 3.66, -6.0)]:
		st.set_uv(Vector2(v.z, v.y))
		st.add_vertex(v)
	st.generate_normals()
	var vm := (ver as StandardMaterial3D).duplicate() as StandardMaterial3D
	vm.cull_mode = BaseMaterial3D.CULL_DISABLED
	malha(st.commit(), Transform3D.IDENTITY, vm)
	for s: float in [-1.0, 1.0]:                                   # escoras por trás: é só cenário
		caixa(Vector3(0.09, 2.95, 0.09), Vector3(32.2, 4.25, 1.9 * s), cru, false, Vector3(0, 0, 0.87))
		caixa(Vector3(0.09, 0.09, 10.0), Vector3(33.3, 3.05, 0.0), cru, false)
	# paredes de dentro, sem teto: por cima se vê a treliça do ginásio
	var papel_ := pbr("floral_jacquard", 1.6, Color("b89460"), {"so_relevo": true})
	parede(Vector3(38.5, 0, 5), Vector3(31, 0, 5), 3.0, 0.07, papel_)
	parede(Vector3(31, 0, -5), Vector3(38.5, 0, -5), 3.0, 0.07, papel_)
	parede(Vector3(38.5, 0, -5), Vector3(38.5, 0, 5), 3.0, 0.07, papel_)
	caixa(Vector3(0.02, 3.0, 10.0), Vector3(38.56, 1.5, 0), cru, false)
	piso(31, -5, 38.5, 5, 0.02, pbr("laminate_floor_02", 2.0, Color("d8b088")), 0.02)
	placa("CENÁRIO 3 · CASA DO CARLITO", Vector3(38.62, 1.8, 0), PI * 0.5, 0.34, Color("3a2a1a"), "Oswald")
	for z: float in [1.95 - 5.0 + 0.0, 5.0 - 1.95]:
		caixa(Vector3(0.02, 1.25, 1.5), Vector3(31.0, 1.675, z), vidro(Color(0.75, 0.82, 0.80, 0.10)), false, Vector3.ZERO, "vidro")
		bloqueio(Vector3(0.10, 1.4, 1.6), Vector3(31.0, 1.675, z), Vector3.ZERO, true)
		caixa(Vector3(0.05, 1.25, 0.05), Vector3(31.0, 1.675, z), br, false)
		pano(Vector2(0.42, 1.45), Vector3(31.12, 2.42, z - 0.62), PI * 0.5, null, {"cor": Color("f0e0b0"), "forca": 0.02, "atravessa": 0.6, "dobras": 0.02})
		pano(Vector2(0.42, 1.45), Vector3(31.12, 2.42, z + 0.62), PI * 0.5, null, {"cor": Color("f0e0b0"), "forca": 0.02, "atravessa": 0.6, "dobras": 0.02})
	porta(Vector3(31, 0, 0), PI * 0.5, {"nome": "PORTA DA CASA", "larg": 1.15, "alt": 2.15, "lisa": true, "mat": liso(Color("f4e8cc"), 0.5), "id": "casa_carlito"})
	# os móveis são desenhos: giz de cera em papelão, com escora atrás
	_recorte("estante", Vector3(38.05, 0.03, -3.95), -PI * 0.5, 1.90)
	_recorte("familia", Vector3(37.95, 0.03, -1.35), -PI * 0.5, 1.74)
	_recorte("tv", Vector3(37.95, 0.03, 1.75), -PI * 0.5 + 0.12, 1.20)
	_recorte("fogao", Vector3(32.9, 0.03, -4.55), 0.0, 1.15)
	_recorte("geladeira", Vector3(34.2, 0.03, -4.6), 0.0, 1.85)
	_recorte("mesa", Vector3(35.6, 0.03, -3.1), 0.25, 0.95)
	_recorte("gato", Vector3(32.4, 0.03, -1.9), PI * 0.5 + 0.7, 0.42)
	modelo("ap_floor_lamp", Vector3(37.9, 0, 4.2), 0.0, {"colide": ""})
	interagir(Vector3(37.6, 0.8, -1.25), Vector3(0.7, 1.3, 2.0), "FAMÍLIA DE PAPELÃO — OLHAR", func() -> void:
		main.falas([["Pai. Mãe. Eu. Ela.", 2.6], ["“Ela” tem orelha pontuda.", 2.4], ["Ele desenhou a gente sem nunca ter me visto.", 3.0]])
		main.anotar("familia_giz", "Casa laranja: os móveis são desenho de giz de cera. Na família tem pai, mãe, “eu”, “ela” e um riscado com três interrogações. “Ela” tem a minha orelha."))
	interagir(Vector3(35.6, 0.6, -3.0), Vector3(1.7, 0.9, 0.6), "MESA DE PAPELÃO — OLHAR", func() -> void:
		main.legenda("Cinco pratos. O quinto ele deixou em branco.", 2.8))
	modelo("potted_plant_02", Vector3(31.7, 0, 4.4), 0.0, {"alt": 0.9, "colide": ""})
	caixa(Vector3(3.0, 0.012, 2.6), Vector3(34.4, 0.03, 2.2), pbr("quatrefoil_jacquard_fabric", 1.2, Color("b86a4a")), false)
	cartaz("res://assets/fita02/tex/casa_laranja.png", Vector3(38.44, 1.95, 1.75), -PI * 0.5, 0.9)
	luz(Vector3(37.6, 1.9, 4.0), Color("ffd090"), 1.6, 6.5)
	luz(Vector3(33.6, 2.5, -2.6), Color("ffd8a0"), 0.9, 6.0)
	# almofada e tablet, de costas para a janela
	caixa(Vector3(0.62, 0.12, 0.62), Vector3(32.9, 0.09, 3.0), pbr("velour_velvet", 0.5, Color("9a3a3a")), false, Vector3(0, 0.2, 0))
	modelo("f02_tablet", Vector3(33.55, 0.05, 2.85), -PI * 0.5 + 0.15, {"colide": ""})
	var q := QuadMesh.new()
	q.size = Vector2(0.245, 0.160)
	_tela_tablet = malha(q, Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.15) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(33.55, 0.078, 2.85)), imagem("res://assets/fita02/ui/gin_tablet.jpg", 1.4))
	_tela_tablet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_luz_tablet = luz(Vector3(33.5, 0.5, 2.85), Color("a8d8ff"), 1.0, 3.4)
	_areas["tablet"] = interagir(Vector3(33.5, 0.28, 2.85), Vector3(0.8, 0.6, 0.8), "TABLET — LIGAR", _tablet)
	_boneco("cri_oribela", "sentado", Vector3(32.95, 0.13, 3.0), PI * 0.5, CAMADA_FOTO)
	_boneco("cri_sunny", "bate", Vector3(30.55, 0.02, 3.05), PI * 0.5, CAMADA_FOTO)
	alvo_foto("cena_2", Vector3(32.95, 0.95, 3.0), 9.0, func() -> bool: return main.marcado("j_volume") and not main.marcado("verdade_2"), _verdade_2)
	# do lado de fora: grama de plástico, céu de pano, sol pendurado
	piso(22.0, -10.0, 30.9, 10.0, 0.025, pbr("terry_cloth", 1.4, Color("5a9a44")), 0.02)
	grama(22.2, -9.8, 30.8, 9.8, 0.025, {"dens": 60, "alt": 0.09, "longe": 26.0, "sintetica": true, "fora": [Rect2(28.4, -0.9, 2.6, 1.8)]})
	caixa(Vector3(2.4, 0.02, 1.4), Vector3(29.6, 0.03, 0), pbr("concrete_pavers", 1.2), false)
	var ceu := QuadMesh.new()
	ceu.size = Vector2(36, 15)
	malha(ceu, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(44.6, 8.8, 0)), imagem("res://assets/fita02/tex/ceu_domingo.jpg", 0.16)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	foco(Vector3(36.0, 0.6, -9.0), Vector3(44.5, 9.0, -4.0), Color("cfe4ff"), 9.0, 20.0, 88.0, false)
	foco(Vector3(36.0, 0.6, 9.0), Vector3(44.5, 9.0, 6.0), Color("cfe4ff"), 9.0, 20.0, 88.0, false)
	cartaz("res://assets/fita02/ui/gin_sol.png", Vector3(43.4, 11.6, 9.0), -PI * 0.5, 4.2, 0.0, true)
	for z: float in [7.8, 10.2]:
		fio(Vector3(43.4, 13.2, z), Vector3(43.4, 21.5, z), 0.0, 0.012)
	foco(Vector3(27.0, 0.5, 6.0), Vector3(31.0, 3.0, 1.0), Color("ffe0b0"), 7.0, 14.0, 80.0, true)
	foco(Vector3(27.0, 0.5, -6.0), Vector3(31.0, 3.0, -1.0), Color("ffe0b0"), 7.0, 14.0, 80.0, false)


## Recorte de papelão pintado: frente desenhada, miolo pardo com espessura e uma escora.
func _recorte(nome: String, em: Vector3, yaw: float, alt: float) -> void:
	var tx := load(TEX_PROPRIA + "giz_%s.png" % nome) as Texture2D
	var w := alt * tx.get_width() / tx.get_height()
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.06)
	var qm := QuadMesh.new()
	qm.size = Vector2(w, alt)
	for i in 6:
		var m := StandardMaterial3D.new()
		m.albedo_texture = tx
		m.albedo_color = Color.WHITE if i == 0 else Color(0.42, 0.30, 0.19)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
		m.roughness = 1.0
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		var costas := i == 5
		if costas:                                 # verso: a mesma silhueta, espelhada
			m.uv1_scale.x = -1.0
			m.uv1_offset.x = 1.0
		malha(qm, Transform3D(b * Basis(Vector3.UP, PI if costas else 0.0), em + b * Vector3(0, alt * 0.5, -0.0035 * i)), m)
	caixa(Vector3(0.05, alt * 0.78, 0.022), em + b * Vector3(0, alt * 0.37, -0.15), pbr("plywood", 0.8, Color("b89468"), {"so_relevo": true}), false, Vector3(0.33, yaw, 0))
	bloqueio(Vector3(w * 0.9, alt, 0.16), em + b * Vector3(0, alt * 0.5, -0.05), Vector3(0, yaw, 0))


func _tablet() -> void:
	if not main.marcado("j_tablet"):
		main.marcar("j_tablet")
		main.tocar("jogo_liga", -14.0)
		_estado()
		await main.ligacao([["magrelo", "Oi. Aqui é o Carlito. Essa é a minha casa."], ["magrelo", "O céu tá bonito hoje. Tá sempre bonito."], ["magrelo", "Segura firme, que agora vem a parte boa."], ["", "Foi assim que eu te achei. Num tablet largado no chão."]], "magrelo")
		await _apitos()
		main.falas([["O apito.", 1.8], ["Eu ouvi o apito.", 2.2]])
		return
	_vol += 1
	main.tocar("tecla", -8.0, 0.8 + _vol * 0.12)
	main.tocar("magrelo_%d" % (_vol % 5 + 1), -16.0 + _vol * 4.0)
	if _vol < 3:
		main.legenda(["", "Mais um pouco.", "Ainda dá pra ouvir."][_vol], 2.2)
		_apitos(-6.0 * _vol)
		return
	main.marcar("j_volume")
	_estado()
	main.falas([["Pronto. Agora não dá mais pra ouvir.", 2.8], ["…", 1.4], ["Foi aqui que eu fiquei. Até o fim do vídeo.", 3.0]])
	main.dica([Game.key_label("foto", "Clique"), "fotografar a sala, de longe do tablet"], 6.0)


func _apitos(db := 0.0) -> void:
	for i in 3:
		som3d("apito_perto", Vector3(14, 1.6, 0), -5.0 + db, 60.0, false, true)
		await main.esperar(0.05 if main.pressa else 0.85)
		if not is_inside_tree():
			return


func _verdade_2() -> void:
	main.marcar("verdade_2")
	main.falas([["Sou eu.", 2.0], ["E aquele é o Sunny. Na janela.", 2.8], ["Ele voltou pra me buscar.", 2.6], ["Eu ouvi os três apitos. Eu aumentei o volume.", 3.8]])
	main.anotar("verdade_2", "Segunda foto: eu, sentada na casa laranja, vendo os vídeos do Carlito. O Sunny batendo no vidro. Apitaram três vezes. Eu ouvi. Eu aumentei o volume.")
	_estado()
	_objetivo()


# ================================================================= o placar
func _placar() -> void:
	var c := Vector3(0, 15.6, 0)
	var pr := liso(Color("14171b"), 0.5, 0.25)
	caixa(Vector3(5.2, 3.5, 5.2), c, pr, false)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(5.6, 0.22, 5.6), c + Vector3(0, 1.85 * s, 0), liso(Color("c0392b"), 0.4, 0.2), false)
	for p: Array in [[-2.2, -2.2], [2.2, -2.2], [-2.2, 2.2], [2.2, 2.2]]:
		caixa(Vector3(0.05, 4.2, 0.05), c + Vector3(p[0], 3.9, p[1]), liso(Color("8a9096"), 0.4, 0.6), false)
	for k in 4:
		var yaw := k * PI * 0.5
		var b := Basis(Vector3.UP, yaw)
		for q: Array in [["fica", -1.35], ["sai", 1.35]]:
			placa(str(q[0]).to_upper(), c + b * Vector3(q[1], 1.15, 2.63), yaw, 0.62, Color("f0e6cc"), "Oswald", 0.8)
			_digitos[q[0]].append(placa("0", c + b * Vector3(q[1], -0.35, 2.63), yaw, 2.1, Color("ff5230"), "VCR_OSD_MONO_1.001", 3.0))
		placa("×", c + b * Vector3(0, -0.35, 2.63), yaw, 1.0, Color("ff5230"), "Oswald", 2.4)
		luz(c + b * Vector3(0, -1.0, 5.0), Color("ff5a3a"), 0.9, 10.0)


func _nums() -> Vector2i:
	var v: Variant = main.valor("placar", [1, 4])
	return Vector2i(int(v[0]), int(v[1]))


func _mostra_placar() -> void:
	var n := _nums()
	for l: Label3D in _digitos["fica"]:
		l.text = str(n.x)
	for l: Label3D in _digitos["sai"]:
		l.text = str(n.y)


# ================================================================= j6: a cabine do placar (terceira foto)
func _cabine() -> void:
	var y := 5.4
	var par := pbr("plywood", 2.0, Color("7f98a2"), {"so_relevo": true})
	var chao := pbr("metal_plate_02", 1.6, Color("8a9298"))
	var fer := liso(Color("707a82"), 0.45, 0.5)
	piso(31, -29.9, 43, -22.95, y, chao, 0.16)
	piso(34.95, -23.0, 43, -21.2, y, chao, 0.16)
	bloqueio(Vector3(3.1, 1.4, 0.1), Vector3(33.2, y + 1.7, -22.95), Vector3.ZERO, true)       # aberta, mas não dá para pular
	teto(30.8, -29.9, 43.2, -22.8, y + 3.2, pbr("corrugated_iron", 2.0, Color("7a868e")), 0.12)
	var m := {"moldura": liso(Color("3a4448"), 0.5, 0.3), "larg_moldura": 0.09}
	parede(Vector3(31, y, -23), Vector3(43, y, -23), 3.2, 0.12, par, [{"em": 5.0, "larg": 1.05, "alt": 2.15}, {"em": 2.2, "larg": 3.0, "alt": 1.35, "base": 1.0}, {"em": 9.2, "larg": 4.4, "alt": 1.35, "base": 1.0}], m)
	parede(Vector3(31, y, -29.8), Vector3(31, y, -23), 3.2, 0.12, par, [{"em": 3.4, "larg": 4.6, "alt": 1.35, "base": 1.0}], m)
	parede(Vector3(43, y, -23), Vector3(43, y, -29.8), 3.2, 0.12, par)
	for q: Array in [[Vector3(40.2, y + 1.675, -23), Vector3(4.4, 1.35, 0.02)], [Vector3(31, y + 1.675, -26.4), Vector3(0.02, 1.35, 4.6)]]:
		caixa(q[1], q[0], vidro(Color(0.7, 0.8, 0.82, 0.08)), false, Vector3.ZERO, "vidro")
		bloqueio(q[1] + Vector3(0.08, 0.1, 0.08), q[0], Vector3.ZERO, true)
	for p: Vector3 in [Vector3(31.2, 0, -29.6), Vector3(42.8, 0, -29.6), Vector3(31.2, 0, -23.1), Vector3(42.8, 0, -21.4), Vector3(37.0, 0, -29.6)]:
		caixa(Vector3(0.18, y, 0.18), p + Vector3(0, y * 0.5, 0), fer)
	escada_reta(Vector3(36, 0, -12.2), 0.0, 1.5, y, 9.0, chao)
	for x: float in [35.22, 36.78]:
		guarda(Vector3(x, 0, -12.2), Vector3(x, y, -21.2), fer)
	guarda(Vector3(36.8, y, -21.25), Vector3(43.0, y, -21.25), fer)
	for x: float in [35.0, 42.95]:
		guarda(Vector3(x, y, -21.25), Vector3(x, y, -23.0), fer)
	placa("PLACAR", Vector3(36, y + 2.55, -22.9), 0.0, 0.32, Color("e8dcc0"))
	placa("CABINE DO PLACAR", Vector3(38.2, 1.7, -12.0), 0.0, 0.26, Color("e8dcc0"))
	caixa(Vector3(0.07, 1.5, 0.07), Vector3(38.2, 0.75, -12.06), fer, false)
	luz(Vector3(36, 3.2, -15.5), Color("ffdca8"), 0.9, 8.0)
	porta(Vector3(36, y, -23), 0.0, {"nome": "CABINE", "larg": 1.0, "alt": 2.1, "id": "cabine_placar"})
	# embaixo: depósito de bola
	for i in 14:                                                       # a pilha: nove, quatro e uma, dentro do caixote baixo
		var c := i if i < 9 else (i - 9 if i < 13 else 0)
		var lado := 3 if i < 9 else (2 if i < 13 else 1)
		var andar_ := 0 if i < 9 else (1 if i < 13 else 2)
		modelo("arc_hoops_ball", Vector3(33.0 + (c % lado - (lado - 1) * 0.5) * 0.236, andar_ * 0.128, -28.5 + (floorf(float(c) / lado) - (lado - 1) * 0.5) * 0.236), i * 1.0, {"colide": ""})
	for q: Array in [[Vector3(0.80, 0.16, 0.025), Vector3(0, 0.08, 0.388)], [Vector3(0.80, 0.16, 0.025), Vector3(0, 0.08, -0.388)], [Vector3(0.025, 0.16, 0.75), Vector3(0.388, 0.08, 0)], [Vector3(0.025, 0.16, 0.75), Vector3(-0.388, 0.08, 0)]]:
		caixa(q[0], Vector3(33.0, 0, -28.5) + (q[1] as Vector3), pbr("weathered_planks", 0.8, Color("a08868")), false)
	modelo("lab_step_ladder", Vector3(41.4, 0, -27.6), 0.5)
	for i in 5:
		cilindro(0.16, 0.5, Vector3(39.2 + i * 0.42, 0.25, -29.0), liso(Color("e06a2a"), 0.6), false, Vector3.ZERO, 0.03)
	# painel
	caixa(Vector3(3.3, 0.78, 0.75), Vector3(33.0, y + 0.39, -23.55), pbr("painted_metal_shutter", 1.2, Color("7a8a90")))
	caixa(Vector3(3.3, 0.05, 0.80), Vector3(33.0, y + 0.80, -23.55), liso(Color("2a3036"), 0.4, 0.4), false)
	for q: Array in [["fica", 32.45], ["sai", 33.55]]:
		var x: float = q[1]
		caixa(Vector3(0.56, 0.40, 0.10), Vector3(x, y + 1.025, -23.42), liso(Color("101215"), 0.4, 0.2), false)
		placa(str(q[0]).to_upper(), Vector3(x, y + 1.165, -23.476), PI, 0.085, Color("f0e6cc"))
		_digitos[q[0]].append(placa("0", Vector3(x, y + 0.98, -23.476), PI, 0.23, Color("ff5230"), "VCR_OSD_MONO_1.001", 2.6))
		cilindro(0.07, 0.05, Vector3(x, y + 0.85, -23.82), liso(Color("c0392b"), 0.35), false)
		interagir(Vector3(x, y + 0.98, -23.85), Vector3(0.75, 0.55, 0.40), "%s — MUDAR" % str(q[0]).to_upper(), _mexe.bind(q[0]))
	caixa(Vector3(0.30, 0.012, 0.40), Vector3(34.35, y + 0.835, -23.65), liso(Color("f2efe2"), 0.9), false, Vector3(0, 0.2, 0))
	interagir(Vector3(34.35, y + 0.95, -23.7), Vector3(0.55, 0.40, 0.55), "SÚMULA — LER", func() -> void:
		await main.ler("Súmula", "", ["res://assets/fita02/ui/gin_sumula.jpg"], {"papel": "papel_branco"})
		if not main.marcado("sumula"):
			main.marcar("sumula")
			main.falas([["“Decide quem estiver do lado de fora quando apitarem três vezes.”", 3.6], ["Um por quatro. Era esse o trato.", 2.8]])
			main.anotar("sumula", "Súmula: o portão abre uma vez. Um fica e quatro saem, ou quatro ficam e um sai. Decide quem estiver do lado de fora quando apitarem três vezes. O placar mostra a versão que eu conto: fica 1, saem 4."))
	modelo("lab_office_chair", Vector3(33.0, y, -25.0), 0.4, {"colide": ""})
	modelo("asy_apothecary_cabinet", Vector3(41.6, y, -29.3), 0.0, {"alt": 1.9})
	modelo("desk_lamp_arm_01", Vector3(31.65, y + 0.82, -23.55), 0.6, {"colide": "", "alt": 0.55})
	luz(Vector3(32.4, y + 1.6, -24.0), Color("ffd090"), 1.5, 5.5)
	luz(Vector3(39.5, y + 2.6, -26.5), Color("ffdca8"), 1.0, 6.0)
	# o holofote que acende em cima de ninguém
	_seguidor = foco(Vector3(6, 20.5, -16), HOLOFOTE, Color("fff6e0"), 520.0, 36.0, 9.0, true)
	_seguidor.spot_angle_attenuation = 3.0
	var ql := [Vector3(-1.5, 0, 0.3), Vector3(-0.45, 0, -0.35), Vector3(0.55, 0, 0.25), Vector3(1.6, 0, -0.2)]
	for i in 4:
		var p: Vector3 = HOLOFOTE + ql[i]
		_boneco(["cri_sunny", "cri_jerico", "cri_exp3", "cri_exp4"][i], "olha", p + Vector3(0, 0.02, 0), atan2(33.0 - p.x, -23.5 - p.z), CAMADA_FOTO)
	alvo_foto("cena_3", HOLOFOTE + Vector3(0, 1.2, 0), 46.0, func() -> bool: return main.marcado("j_placar") and not main.marcado("verdade_3") and main.sala == "j6", _verdade_3)


func _mexe(qual: String) -> void:
	if main.marcado("j_placar"):
		main.legenda("Não. Agora tá certo.")
		return
	var n := _nums()
	if qual == "fica":
		n.x = (n.x + 1) % 6
	else:
		n.y = (n.y + 1) % 6
	main.marcar("placar", [n.x, n.y])
	main.tocar("placar_vira", -8.0)
	_mostra_placar()
	if n == Vector2i(4, 1):
		await main.esperar(0.1 if main.pressa else 0.9)
		if not is_inside_tree() or _nums() != Vector2i(4, 1):
			return
		main.marcar("j_placar")
		main.tocar("sino_badala", -6.0, 0.6)
		_estado()
		main.falas([["Ficaram quatro.", 2.4], ["Saiu uma.", 2.4], ["Acendeu um holofote na quadra. Em cima de ninguém.", 3.2]])
		main.dica(["RODINHA", "zoom", Game.key_label("foto", "Clique"), "fotografar pelo vidro"], 8.0)


func _verdade_3() -> void:
	main.marcar("verdade_3")
	main.falas([["Os quatro. Olhando pra cá.", 2.8], ["O placar mostrava a noite em que eu voltei.", 3.0], ["Essa noite não teve. Eu saí.", 3.2], ["Quatro pratos na fogueira. Eu tenho um pão.", 3.0]])
	main.anotar("verdade_3", "Terceira foto: ficaram quatro, saiu uma. O placar contava a noite em que eu voltei. Essa noite não aconteceu.")
	_estado()
	_objetivo()


# ================================================================= j7: depósito de colchões
func _colchoes() -> void:
	var par := pbr("concrete_block_wall", 2.4, Color("a4aaa4"), {"so_relevo": true})
	piso(-40.2, -46.2, -15.8, -30.0, 0.0, pbr("rubberized_track", 2.2, Color("6a5a54"), {"so_relevo": true}))
	teto(-40.2, -46.2, -15.8, -30.15, 6.0, pbr("corrugated_iron", 2.6, Color("6a747c")), 0.2)
	parede(Vector3(-40, 0, -30.1), Vector3(-40, 0, -46), 6.0, 0.2, par)
	parede(Vector3(-40, 0, -46), Vector3(-16, 0, -46), 6.0, 0.2, par)
	parede(Vector3(-16, 0, -46), Vector3(-16, 0, -30.1), 6.0, 0.2, par)
	porta(Vector3(-25.5, 0, -30), 0.0, {"nome": "DEPÓSITO DE COLCHÕES", "larg": 1.3, "alt": 2.15, "id": "porta_colchoes", "abre": -1})
	placa("COLCHÕES", Vector3(-25.5, 2.5, -29.82), 0.0, 0.24, Color("e8dcc0"))
	var cs := [pbr("rough_linen", 1.2, Color("3f6a9a"), {"so_relevo": true}), pbr("rough_linen", 1.2, Color("a8443a"), {"so_relevo": true}), pbr("rough_linen", 1.2, Color("4a7a52"), {"so_relevo": true})]
	for q: Array in [[Vector3(-38.6, 0, -43.8), 13], [Vector3(-38.6, 0, -40.6), 9], [Vector3(-34.9, 0, -44.4), 16], [Vector3(-18.0, 0, -43.8), 14], [Vector3(-18.0, 0, -40.4), 7], [Vector3(-21.6, 0, -44.6), 10], [Vector3(-38.4, 0, -33.4), 6], [Vector3(-17.8, 0, -33.6), 11]]:
		for i in int(q[1]):
			caixa(Vector3(2.0, 0.19, 1.5), q[0] + Vector3(0.05 * sin(i * 2.7), 0.10 + i * 0.20, 0.05 * cos(i * 1.9)), cs[(i + int(absf(q[0].x))) % 3], false, Vector3(0, 0.04 * sin(i * 1.3), 0))
		bloqueio(Vector3(2.1, float(q[1]) * 0.2, 1.6), q[0] + Vector3(0, float(q[1]) * 0.1, 0))
	for i in 5:                                                        # espaldares e cordas
		modelo("f02_espaldar", Vector3(-39.88, 0, -38.6 + i * 1.02), PI * 0.5, {"bruto": true, "colide": "caixa"})
	for p: Vector3 in [Vector3(-34.6, 0.35, -36.4), Vector3(-33.2, 0.2, -36.0), Vector3(-31.8, 0.5, -35.8)]:
		modelo("f02_corda_subir", p, p.x, {"bruto": true, "colide": ""})
	modelo("f02_plinto", Vector3(-36.6, 0, -32.6), 0.3, {"bruto": true, "colide": "caixa"})
	modelo("f02_carrinho_bolas", Vector3(-19.6, 0, -32.0), -0.5, {"bruto": true, "colide": "caixa"})
	for i in 6:
		modelo("f02_barreira", Vector3(-17.0 - i * 0.13, 0, -36.4 + i * 0.10), PI * 0.5, {"bruto": true, "colide": "caixa" if i == 0 else ""})
	for i in 5:
		var x := -31.4 + i * 1.7
		modelo("f02_colchao_%s" % ["1", "2", "3", "1", "novo"][i], Vector3(x, 0.0, -38.6), PI if i == 3 else 0.0, {"colide": "", "tinta": [Color(1, 1, 1), Color(1, 1, 1), Color(1, 1, 1), Color(1.7, 1.15, 0.45), Color(1, 1, 1)][i]})
		placa(["J.", "S. D.", "D. C.", "K. C.", "O. N."][i], Vector3(x, 0.02, -37.35), 0.0, 0.26, Color("f0e8d4"), "PatrickHand").rotation.x = -PI * 0.5
	caixa(Vector3(0.90, 0.20, 2.0), Vector3(-24.6, 0.10, -38.6), vidro(Color(0.9, 0.95, 1.0, 0.16)), false)
	cilindro(0.26, 0.30, Vector3(-28.0, 4.2, -38.6), liso(Color("3c464c"), 0.4, 0.5), false, Vector3.ZERO, 0.08)
	fio(Vector3(-28.0, 4.35, -38.6), Vector3(-28.0, 6.0, -38.6), 0.0, 0.012)
	foco(Vector3(-28.0, 4.0, -38.6), Vector3(-28.0, 0, -38.6), Color("ffe0b0"), 11.0, 9.0, 100.0, true)
	luz(Vector3(-28.0, 4.4, -33.5), Color("ffdca8"), 1.6, 12.0)
	luz(Vector3(-36.0, 4.2, -41.0), Color("ffdca8"), 1.1, 10.0)
	luz(Vector3(-20.0, 4.2, -41.0), Color("ffdca8"), 1.1, 10.0)
	interagir(Vector3(-28.0, 0.35, -38.6), Vector3(8.4, 0.8, 2.2), "COLCHÕES — OLHAR", func() -> void:
		main.falas([["Quatro com a forma de quem deitou.", 2.8], ["O quinto tá no plástico. Com a minha inicial.", 3.0], ["Eu não vou deitar aí.", 2.0]])
		main.anotar("colchoes", "Depósito: quatro colchões com a forma de quem deitou neles. O quinto é novo, no plástico, com a minha inicial."))


# ================================================================= j8: a mesa do juiz
func _mesa_do_juiz() -> void:
	var pan := pbr("velour_velvet", 1.4, Color("2f5a80"), {"so_relevo": true})
	caixa(Vector3(5.2, 0.05, 0.95), Vector3(0, 0.76, 15.6), pbr("wood_table_001", 1.4, Color("e8c8a0")))
	caixa(Vector3(5.24, 0.74, 0.03), Vector3(0, 0.38, 15.11), pan, false)
	bloqueio(Vector3(5.2, 0.8, 0.95), Vector3(0, 0.4, 15.6))
	placa("MESA DO JUIZ", Vector3(0, 0.40, 15.08), PI, 0.30, Color("e8dcc0"))
	for x: float in [-1.7, 0.0, 1.7]:
		modelo("plastic_monobloc_chair_01", Vector3(x, 0, 16.5), PI, {"colide": ""})
	modelo("desk_lamp_arm_01", Vector3(-0.75, 0.785, 15.75), 2.7, {"colide": "", "alt": 0.62})
	foco(Vector3(-0.55, 1.42, 15.55), Vector3(0.05, 0.78, 15.4), Color("ffe0a8"), 5.0, 3.0, 78.0, true)
	luz(Vector3(0, 2.2, 14.4), Color("ffd8a0"), 2.0, 7.5)
	modelo("f02_sino", Vector3(1.9, 0.785, 15.6), 0.0, {"colide": "", "alt": 0.20})
	modelo("ap_mug", Vector3(1.2, 0.785, 15.7), 0.8, {"colide": ""})
	caixa(Vector3(0.21, 0.004, 0.30), Vector3(-1.5, 0.789, 15.5), liso(Color("f2efe2"), 0.9), false, Vector3(0, 0.3, 0))
	caixa(Vector3(0.21, 0.004, 0.30), Vector3(-1.75, 0.790, 15.55), liso(Color("f2efe2"), 0.9), false, Vector3(0, -0.2, 0))
	cilindro(0.004, 0.15, Vector3(0.36, 0.792, 15.42), liso(Color("d8a020"), 0.5), false, Vector3(PI * 0.5, 0.6, 0))
	_areas["livro_no"] = modelo("f02_livro_aberto", Vector3(0.05, 0.785, 15.42), PI, {"colide": ""})
	(_areas["livro_no"] as Node3D).rotation.x = -PI * 0.5 + 0.12
	interagir(Vector3(0.05, 1.0, 15.42), Vector3(1.8, 0.65, 0.9), "MESA DO JUIZ — ESCREVER", _escrever).set_meta("carta", true)
	# o último telefone que toca: é o único que ela não atende
	modelo("f02_telefone", Vector3(-2.15, 0.785, 15.55), PI + 0.3, {"colide": ""})
	_toque = som3d("tel_toca", Vector3(-2.15, 1.0, 15.5), -7.0, 46.0, true, false)
	_toque.process_mode = Node.PROCESS_MODE_ALWAYS          # continua tocando enquanto ela escreve
	_areas["telefone"] = interagir(Vector3(-2.15, 1.0, 15.45), Vector3(0.75, 0.6, 0.8), "TELEFONE — OLHAR", _deixar_tocar)


func _ver_telefone() -> void:
	var toca: bool = main.feito("foto_ginasio") and not main.feito("carta") and not main.marcado("tel_calou")
	if toca == _toque.playing:
		return
	if toca:
		_toque.volume_db = -7.0
		_toque.play()
	else:
		_toque.stop()
	prompt(_areas["telefone"], "TELEFONE — DEIXAR TOCAR" if toca else "TELEFONE — OLHAR")


func _deixar_tocar() -> void:
	if _toque.playing:
		main.falas([["Eu sei quem é.", 1.8], ["Eu sei o que vão oferecer.", 2.4], ["Deixa tocar.", 1.8]])
		main.anotar("tel_j8", "Mesa do juiz: o telefone toca e eu deixo tocar. Tenho uma carta para escrever.")
	elif main.feito("foto_ginasio"):
		main.legenda("Desistiram.", 2.0)
	else:
		main.legenda("Tem telefone em todo lugar. Este ainda não tocou.", 2.8)


## Enquanto ela escreve, o toque vai sumindo até desistir.
func _cansar_telefone() -> void:
	if not _toque.playing:
		return
	var tw := _toque.create_tween().set_process_mode(Tween.TWEEN_PROCESS_IDLE).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_toque, "volume_db", -30.0, 16.0)
	tw.tween_callback(func() -> void:
		main.marcar("tel_calou")
		_toque.stop())


func _escrever() -> void:
	if main.feito("carta"):
		main.legenda("Já escrevi. Agora é subir.")
		return
	if not main.feito("foto_ginasio"):
		main.falas([["Uma lâmpada, um lápis, uma cadeira. Tudo me esperando.", 3.0], ["Ainda não tenho o que escrever.", 2.2]])
		return
	if not main.tem("livro_vazio"):
		main.legenda("Falta papel. Os livros em branco ficaram na biblioteca do hotel.", 3.4)
		return
	if not main.marcado("carta_comecou"):
		main.marcar("carta_comecou")
		await main.ligacao([["", "Deixa tocar."], ["", "Eram cem livros em branco. Eu peguei um."], ["", "Nunca vi esse homem. Só as mãos dele, e a voz."], ["", "É pra ele mesmo assim."]], "")
	main.ambiencia("", -40.0)
	_cansar_telefone()
	var c := Fita02Carta.new()
	c.name = "carta"
	c.main = main
	var v: Variant = await main.janela(c)
	main.ambiencia("amb_ginasio", -16.0)
	if v != true and not main.robo:
		main.legenda("Depois eu termino.")
		return
	main.gastar("livro_vazio")
	main.ganhar("carta")
	_estado()
	main.gravar()
	_acende_subida()
	main.falas([["Ele nunca vai ler.", 2.4], ["Tudo bem.", 2.0], ["Eles já foram. Deixaram os pratos limpos.", 3.0]])
	_objetivo()


# ================================================================= j9: a arquibancada que passa do teto
func _ultimo_degrau() -> void:
	var deg := pbr("wood_planks_grey", 1.4, Color("c0b098"))
	var fer := liso(Color("707a82"), 0.45, 0.5)
	escada_reta(Vector3(22, 0, 18.0), PI, 2.9, 9.0, 12.0, deg)
	escada_reta(Vector3(22, 9.0, 30.0), PI, 2.9, 15.0, 20.0, deg)
	for x: float in [20.55, 23.45]:
		guarda(Vector3(x, 0, 18.1), Vector3(x, 9.0, 30.0), fer)
		guarda(Vector3(x, 9.0, 30.0), Vector3(x, 24.0, 50.0), fer)
	# corrente com plaquinha: solta quando a carta está escrita
	var elo := liso(Color("9aa0a4"), 0.35, 0.7)
	for y: float in [0.62, 1.05]:
		for i in 28:
			var t := (i + 0.5) / 28.0
			caixa(Vector3(0.085, 0.030, 0.012) if i % 2 == 0 else Vector3(0.085, 0.012, 0.030), Vector3(20.55 + 2.9 * t, y - 0.16 * 4.0 * t * (1.0 - t), 17.9), elo, false, Vector3.ZERO, "corrente")
	caixa(Vector3(0.92, 0.36, 0.02), Vector3(22, 0.72, 17.87), liso(Color("d8b43a"), 0.5), false, Vector3.ZERO, "corrente")
	_areas["plaquinha"] = placa("SÓ SOBE QUEM ENTREGOU\nA SÚMULA ASSINADA", Vector3(22, 0.72, 17.855), PI, 0.17, Color("1c1a16"))
	_areas["corrente_col"] = bloqueio(Vector3(3.0, 2.2, 0.2), Vector3(22, 1.1, 17.9), Vector3.ZERO, true)
	_areas["corrente"] = interagir(Vector3(22, 0.95, 17.85), Vector3(2.8, 1.0, 0.5), "CORRENTE — SOLTAR", func() -> void:
		if not main.feito("carta"):
			main.tocar("trancado", -10.0)
			main.legenda("“Só sobe quem entregou a súmula assinada.” Não tem o que soltar.", 3.2)
			return
		main.marcar("subida_j9")
		main.tocar("grade_abre", -10.0, 1.2)
		_estado())
	for x: float in [20.5, 23.5]:
		caixa(Vector3(0.10, 2.3, 0.10), Vector3(x, 1.15, 17.9), fer)
	# o poço: 12 m de largura, fileiras que continuam, parede que vira terra
	var par := pbr("concrete_wall_008", 3.0, Color("9aa4a0"))
	var ter := pbr("farm_soil", 2.0, Color("b8a08a"))
	for x: float in [16.0, 28.0]:
		caixa(Vector3(0.3, 22.0, 28.2), Vector3(x, 19.6, 44.0), par)
	caixa(Vector3(12.3, 7.0, 0.3), Vector3(22, 27.2, 58.0), par)
	teto(15.8, 29.9, 28.2, 58.2, 30.6, ter, 0.3)
	caixa(Vector3(12.0, 9.8, 0.3), Vector3(22, 26.0, 30.0), par)
	piso(16, 50.0, 28, 58, 24.0, pbr("forest_ground_04", 2.2, Color("c0b098")), 0.3)
	caixa(Vector3(12.0, 0.4, 25.4), Vector3(22, 15.4, 40.0), par, false, Vector3(-FOLGA_ARQ, 0, 0))
	var bancos := [pbr("wood_table_001", 1.4, Color("d8874a")), pbr("wood_table_001", 1.4, Color("d8874a")), pbr("wood_table_001", 1.4, Color("5a88b0"))]
	for i in range(15, 40):
		var y := 0.6 + 0.6 * i
		var z := 18.0 + 0.8 * i
		for x: float in [18.25, 25.75]:
			caixa(Vector3(4.4, 0.05, 0.56), Vector3(x, y - 0.025, z + 0.34), deg, false)
			caixa(Vector3(4.4, 0.62, 0.04), Vector3(x, y - 0.33, z + 0.05), deg, false)
			caixa(Vector3(4.4, 0.045, 0.28), Vector3(x, y + 0.40, z + 0.20), bancos[i % 3], false)
	# luzes que sobem quando ela escreve
	for i in 11:
		var y := 1.2 + i * 2.25
		var z := 18.8 + i * 3.0
		for x: float in [20.35, 23.65]:
			caixa(Vector3(0.07, 0.12, 0.20), Vector3(x, y + 0.2, z), liso(Color("ffd890"), 0.4, 0.0, 4.0), false, Vector3.ZERO, "luz_subida")
		var l := luz(Vector3(22, y + 1.8, z), Color("ffd090"), 2.4, 8.5)
		l.visible = false
		_luzes_subida.append(l)
	# lá em cima já é jardim
	var verde := {"cor": Color("2f5220"), "cor2": Color("7a9a3c"), "flor": Color("f0e8f4"), "flores": 0.10, "dens": 30.0}
	hera(Vector3(16.18, 18.0, 50.0), PI * 0.5, Vector2(15, 12), verde.merged({"de_cima": true}))
	hera(Vector3(27.82, 18.0, 50.0), -PI * 0.5, Vector2(15, 12), verde.merged({"de_cima": true}))
	hera(Vector3(22, 24.0, 57.8), PI, Vector2(12, 6.4), verde)
	grama(16.2, 50.6, 27.8, 57.8, 24.0, {"dens": 110, "alt": 0.22, "longe": 30.0, "fora": [Rect2(21.0, 50.6, 2.0, 7.0)]})
	for q: Array in [["fern_02", Vector3(17.4, 24, 53.0)], ["fern_02", Vector3(26.3, 24, 55.2)], ["fern_02", Vector3(18.2, 24, 56.6)], ["flower_heliophila", Vector3(25.2, 24, 53.0)], ["periwinkle_plant", Vector3(19.0, 24, 54.4)], ["flower_gazania", Vector3(24.6, 24, 56.4)]]:
		modelo(q[0], q[1], q[1].x, {"colide": ""})
	caixa(Vector3(1.5, 2.5, 0.10), Vector3(22, 25.25, 57.80), liso(Color("3f5a48"), 0.5), false)
	caixa(Vector3(1.24, 2.2, 0.06), Vector3(22, 25.15, 57.73), liso(Color("9ccf8c"), 0.3, 0.0, 0.55), false)
	for x: float in [-0.31, 0.31]:
		caixa(Vector3(0.05, 2.2, 0.08), Vector3(22 + x, 25.15, 57.69), liso(Color("3f5a48"), 0.5), false)
	for y: float in [24.6, 25.2, 25.8]:
		caixa(Vector3(1.24, 0.05, 0.08), Vector3(22, y, 57.69), liso(Color("3f5a48"), 0.5), false)
	luz(Vector3(22, 26.2, 55.6), Color("dcffc8"), 3.0, 13.0)
	passagem("E13", Vector3(22, 25.1, 57.4), Vector3(1.5, 2.2, 0.9), "PORTA DE VIDRO — ABRIR", Vector3(22, 24.05, 55.6), 0.0, Vector3(24.6, 25.6, 57.70), PI)


func _acende_subida() -> void:
	lote("luz_subida", true)
	for i in _luzes_subida.size():
		if not is_inside_tree():
			return
		_luzes_subida[i].visible = true
		if not main.robo:
			main.tocar("disjuntor", -20.0 - i, 0.9 + i * 0.05)
			await main.esperar(0.32)


# ================================================================= Os Quatro
class Ausente extends Fita02Ameaca:
	var d: Fita02Andar
	var quem := ""
	var fixo := false
	var _eco := 0.0
	var _passo := 0.0

	## Fixar: a foto o pega, e daí em diante o olho também vê, parado como no papel.
	func fixar() -> void:
		fixo = true
		if anim != null:
			anim.pause()
		for mi: GeometryInstance3D in corpo.find_children("*", "GeometryInstance3D", true, false):
			mi.layers = 1
			mi.material_overlay = Fita02Andar.sombra_de_foto()

	func agir(delta: float) -> void:
		if fixo or not visible:
			return
		if main.sala != "j2" or distancia() > 17.0:
			parar(delta)
			animar("parado")
			return
		var v: float = Vector2(main.player.velocity.x, main.player.velocity.z).length()
		if v > 0.5:
			_eco = 0.62                              # ela parou, e ainda falta um passo
		_eco = maxf(0.0, _eco - delta)
		if _eco > 0.0:
			var vel := 0.8 if v < 1.7 else (1.35 if v < 3.4 else 2.1)
			ir_ate(main.player.global_position, vel, delta, 0.4)
			animar("andar", vel)
			_passo -= delta
			if _passo <= 0.0:
				_passo = 0.56 if vel < 2.0 else 0.40
				falar("passo_bota_%d" % randi_range(1, 3), -7.0, randf_range(0.92, 1.05))
		else:
			parar(delta)
			animar("parado")
		if distancia() < 4.0 and randf() < delta * 1.2:
			main.vhs.pulse("burst")
		pegar_se_perto(6.5)


func _os_quatro() -> void:
	var onde := {"sunny": Vector2i(1, 6), "dottir": Vector2i(3, 1), "kevin": Vector2i(10, 0), "jerico": Vector2i(16, 1)}
	for q: String in GENTE:
		var a := Ausente.new()
		a.d = self
		a.quem = q
		a.altura = 1.6
		a.raio = 0.24
		a.alcance = 1.0
		a.frase = GENTE[q][2]
		a.depois = ["Dei um passo. Ouvi dois.", "Eles só andam quando eu ando.", "Parar. Ouvir. Foto na direção do passo."][onde.keys().find(q) % 3]
		var c: Vector2i = onde[q]
		a.montar(self, GENTE[q][0], _centro(c.x, c.y) + Vector3(0, 0.03, 0), randf() * TAU, GENTE[q][1])
		a.collision_layer = 0
		for mi: VisualInstance3D in a.corpo.find_children("*", "VisualInstance3D", true, false):
			mi.layers = CAMADA_FOTO
		_vultos[q] = a
		alvo_foto("vulto_" + q, a.global_position + Vector3(0, 1.0, 0), 15.0, func() -> bool: return not a.fixo and a.visible, _fixou.bind(q))
		_alvo_vulto[q] = alvos.back()
		_alvo_vulto[q]["folga"] = 26.0


func _fixou(q: String) -> void:
	var a: Ausente = _vultos[q]
	if a.fixo:
		return
	a.fixar()
	main.marcar("fixo_" + q, [a.global_position.x, a.global_position.z, a.rotation.y])
	main.falas([[GENTE[q][3], 3.0]])
	var n := 0
	for k: String in GENTE:
		n += 1 if main.marcado("fixo_" + k) else 0
	if n == 4:
		main.anotar("os_quatro", "Embaixo da arquibancada, os quatro só aparecem na foto. Andam quando eu ando. Fotografei os quatro: Sunny, Dottir, Kevin e Jericó.")


# ================================================================= estado
func _estado() -> void:
	var jantar: bool = main.marcado("jantar")
	var foi: bool = main.feito("carta")
	for n in _jantar:
		n.visible = jantar and not foi
	for n in _pratos_cheios:
		n.visible = jantar and not foi
	for q: String in _vultos:
		var a: Ausente = _vultos[q]
		a.visible = not jantar
		var v: Variant = main.valor("fixo_" + q, null)
		if v is Array and not a.fixo:
			a.global_position = Vector3(v[0], 0.03, v[1])
			a.rotation.y = v[2]
			a.fixar()
	prompt(_areas["pao"], "", not jantar)
	prompt(_areas["caneca"], "", not main.marcado("j_caneca"))
	(_areas["caneca_no"] as Node3D).visible = not main.marcado("j_caneca")
	(_areas["caneca2_no"] as Node3D).visible = main.marcado("j_caneca2")
	prompt(_areas["caneca2"], "", not main.marcado("j_caneca2"))
	_lampiao.visible = main.marcado("j_lampiao")
	prompt(_areas["lampiao"], "", not main.marcado("j_lampiao"))
	(_areas["apito_chao"] as Node3D).visible = not main.marcado("j_apito")
	(_areas["apito_mastro"] as Node3D).visible = main.marcado("j_apito")
	prompt(_areas["apito"], "", not main.marcado("j_apito"))
	(_areas["estaca_no"] as Node3D).visible = not main.feito("estaca")
	prompt(_areas["estaca"], "", not main.feito("estaca"))
	_tela_tablet.visible = main.marcado("j_tablet")
	_luz_tablet.visible = main.marcado("j_tablet")
	var solta: bool = main.marcado("subida_j9")
	lote("corrente", not solta)
	(_areas["plaquinha"] as Node3D).visible = not solta
	(_areas["corrente_col"] as CollisionShape3D).set_deferred("disabled", solta)
	prompt(_areas["corrente"], "", not solta)
	prompt(_areas["tablet"], "TABLET — AUMENTAR O VOLUME" if main.marcado("j_tablet") else "TABLET — LIGAR", not main.marcado("j_volume"))
	_seguidor.visible = main.marcado("j_placar") and not jantar
	(_areas["livro_no"] as Node3D).visible = false
	if foi and not _luzes_subida[0].visible and main.trocando:
		lote("luz_subida", true)
		for l in _luzes_subida:
			l.visible = true
	if _torcida != null and (jantar or foi) and _torcida.playing:
		_torcida.stop()


func _process(delta: float) -> void:
	flash = 0.30 if main != null and main.sala == "j5" else 1.0      # papelão claro e parede creme: flash cheio estoura
	_t += delta
	if _luz_fogo != null:
		_luz_fogo.light_energy = 3.3 + sin(_t * 11.0) * 0.35 + sin(_t * 17.3) * 0.25 + sin(_t * 3.1) * 0.3
	if main == null or main.andar != self or main.player == null or main.trocando:
		return
	for q: String in _alvo_vulto:
		_alvo_vulto[q]["pos"] = (_vultos[q] as Node3D).global_position + Vector3(0, 1.0, 0)
	_ver_telefone()
	if main.sala == "j1" and not main.marcado("placar_009") and main.livre():
		var cam: Camera3D = main.player.camera
		var pl := Vector3(-50.0, 3.4, -2.78)
		if main.player.global_position.x > -57.5 and cam.global_position.distance_to(pl) < 8.0 and -cam.global_basis.z.dot((pl - cam.global_position).normalized()) > 0.86:
			_pisca_009()
	if main.sala == "j2" and not main.marcado("entrou_j2"):
		main.marcar("entrou_j2")
		main.falas([["Embaixo da arquibancada. Ótimo. Adoro onde cai chiclete.", 3.2], ["…Eu dei um passo. Ouvi dois.", 3.0]])
		main.dica([Game.key_label("foto", "Clique"), "a foto mostra quem está aí e prende no lugar", "PARAR", "eles param também"], 9.0)
	elif main.sala == "j3" and not main.marcado("viu_quadra"):
		main.marcar("viu_quadra")
		pontos["barraca"] = [_acampou, PI]
		main.falas([["Cinco barracas. Em cima de uma quadra.", 2.6], ["É o nosso acampamento. Até a fogueira tá no lugar.", 2.8], ["A fogueira é de celofane.", 2.2]])
		main.anotar("quadra_j3", "O acampamento da expedição, montado numa quadra. Cinco barracas, quatro pratos. A fogueira é celofane com ventilador.")
		_objetivo()


func ao_renascer() -> void:
	for q: String in _vultos:
		if not (_vultos[q] as Ausente).fixo:
			(_vultos[q] as Ausente).voltar_para_casa()


# ================================================================= teste e revisão
func _teste_vulto() -> void:                       # põe o Sunny na célula ao lado, em linha reta
	var r := _pontos(Vector2i(0, 9), Vector2i(20, 2))
	(_vultos["sunny"] as Ausente).global_position = r[1] + Vector3(0, 0.03, 0)


func roteiro() -> Array:
	return [
		["conferir", "chegou pela escada de ferro", func() -> bool: return main.andar == self],
		["ir", Vector3(-57.0, 0.05, -0.8)],
		["usar", "ESCALAÇÃO"],
		["ir", Vector3(-50.0, 0.05, -0.8)],
		["usar", "PLACAR — OLHAR"],
		["conferir", "o placar marcou 009", func() -> bool: return main.marcado("placar_009")],
		["reto", func() -> Array: return [Vector3(-46.4, 0.05, -1.5), _centro(0, 9)], 0.5],
		["conferir", "está entre os colchões", func() -> bool: return main.sala == "j2"],
		["fazer", _teste_vulto],
		["foto", "vulto_sunny", Vector3(-43.5, 0.05, -1.5)],
		["conferir", "Sunny ficou preso na foto", func() -> bool: return main.marcado("fixo_sunny")],
		["reto", func() -> Array: return _pontos(Vector2i(0, 9), Vector2i(6, 0)), 0.5],
		["usar", "DEPÓSITO DE COLCHÕES"],
		["fazer", func() -> void: await main.esperar(0.9)],
		["reto", [Vector3(-25.5, 0.05, -28.8), Vector3(-25.5, 0.05, -33.0), Vector3(-28.0, 0.05, -36.2)], 0.5],
		["usar", "COLCHÕES — OLHAR"],
		["reto", [Vector3(-25.5, 0.05, -33.0), Vector3(-25.5, 0.05, -28.5)], 0.5],
		["reto", func() -> Array: return _pontos(Vector2i(6, 0), Vector2i(20, 2)) + [Vector3(16.5, 0.05, -16.8)], 0.5],
		["conferir", "achou a quadra", func() -> bool: return main.marcado("viu_quadra")],
		["ir", Vector3(13.0, 0.05, -14.2)],
		["usar", "PRANCHETA"],
		["ir", Vector3(2.4, 0.05, 3.6)],
		["usar", "CANECA AZUL"],
		["usar", "DIVIDIR O PÃO"],
		["conferir", "não divide o pão antes da verdade", func() -> bool: return not main.marcado("jantar")],
		["ir", _tl(Vector3(0, 0.05, 4.6))],
		["reto", [_tl(Vector3(0, 0.05, 4.6)), _tl(Vector3(0, 0.05, 1.9))], 0.4],
		["usar", "APITO — PENDURAR"],
		["reto", [_tl(Vector3(-0.2, 0.05, 0.4))], 0.4],
		["usar", "LAMPIÃO"],
		["usar", "CAIXOTE"],
		["usar", "DIA 9"],
		["conferir", "barraca remontada", _montada_1],
		["foto", "cena_1", _tl(Vector3(0, 0.05, 2.2))],
		["conferir", "primeira foto", func() -> bool: return main.marcado("verdade_1")],
		["reto", [_tl(Vector3(0, 0.05, 2.4)), _tl(Vector3(0, 0.05, 4.8)), _tl(Vector3(3.6, 0.05, 4.7))], 0.5],
		["usar", "ESTACA"],
		["item", "estaca"],
		["ir", Vector3(28.6, 0.05, 0.0)],
		["usar", "PORTA DA CASA"],
		["fazer", func() -> void: await main.esperar(0.9)],
		["reto", [Vector3(28.6, 0.05, 0.0), Vector3(33.2, 0.05, 0.0), Vector3(34.6, 0.05, 1.8)], 0.5],
		["usar", "TABLET — LIGAR"],
		["esperar", func() -> bool: return main.marcado("j_tablet") and main.livre(), 8.0, "tablet ligado"],
		["usar", "AUMENTAR O VOLUME"],
		["usar", "AUMENTAR O VOLUME"],
		["usar", "AUMENTAR O VOLUME"],
		["conferir", "volume no máximo", func() -> bool: return main.marcado("j_volume")],
		["foto", "cena_2", Vector3(36.4, 0.05, 1.2)],
		["conferir", "segunda foto", func() -> bool: return main.marcado("verdade_2")],
		["reto", [Vector3(34.0, 0.05, 0.0), Vector3(28.6, 0.05, 0.0)], 0.5],
		["ir", Vector3(36.0, 0.05, -11.0)],
		["reto", [Vector3(36.0, 0.05, -11.0), Vector3(36.0, 5.4, -22.0)], 0.5],
		["usar", "CABINE"],
		["fazer", func() -> void: await main.esperar(0.9)],
		["reto", [Vector3(36.0, 5.4, -22.0), Vector3(36.0, 5.4, -24.6), Vector3(33.4, 5.4, -24.6)], 0.5],
		["usar", "SÚMULA"],
		["usar", "FICA — MUDAR"],
		["usar", "FICA — MUDAR"],
		["usar", "FICA — MUDAR"],
		["usar", "SAI — MUDAR"],
		["usar", "SAI — MUDAR"],
		["usar", "SAI — MUDAR"],
		["esperar", func() -> bool: return main.marcado("j_placar"), 5.0, "placar 4 x 1"],
		["foto", "cena_3", Vector3(33.2, 5.4, -24.4)],
		["conferir", "terceira foto", func() -> bool: return main.marcado("verdade_3")],
		["reto", [Vector3(36.0, 5.4, -24.6), Vector3(36.0, 5.4, -21.8), Vector3(36.0, 0.05, -11.0)], 0.5],
		["ir", Vector3(0.6, 0.05, 3.2)],
		["usar", "DIVIDIR O PÃO"],
		["esperar", func() -> bool: return main.marcado("jantar") and main.livre(), 8.0, "os quatro sentaram"],
		["foto", "foto_ginasio", Vector3(0.6, 0.05, 6.0)],
		["conferir", "foto dos quatro no álbum", func() -> bool: return main.feito("foto_ginasio")],
		["usar", "BARRACA — DESCANSAR"],
		["esperar", func() -> bool: return main.livre(), 6.0, "descansou"],
		["ir", Vector3(-1.9, 0.05, 13.9)],
		["usar", "TELEFONE — DEIXAR TOCAR"],
		["ir", Vector3(0.0, 0.05, 13.9)],
		["usar", "MESA DO JUIZ"],
		["esperar", func() -> bool: return main.feito("carta") and main.livre(), 10.0, "carta escrita"],
		["item", "carta"],
		["ir", Vector3(-31.6, 0.05, -1.5)],
		["reto", [Vector3(-32.1, 0.05, -1.5)], 0.3],
		["usar", "PORTÃO DOS TIMES"],
		["conferir", "atalho do túnel aberto", func() -> bool: return main.marcado("portao_times")],
		["ir", Vector3(22.0, 0.05, 15.9)],
		["usar", "CORRENTE"],
		["conferir", "corrente solta", func() -> bool: return main.marcado("subida_j9")],
		["reto", [Vector3(22, 0.05, 16.4), Vector3(22, 9.0, 30.0), Vector3(22, 24.0, 50.6), Vector3(22, 24.0, 55.4)], 0.6],
		["passagem", "E13"],
	]


func vistas() -> Array:
	var cor := _centro(4, 1)
	return [
		["j1_tunel", Vector3(-78.0, 0.05, 0.8), -86.0, 0.0],
		["j1_escalacao", Vector3(-57.0, 0.05, 1.4), 0.0, 6.0],
		["j2_ferragem", _centro(1, 5), 40.0, 0.0],
		["j2_corredor", cor, -80.0, 2.0],
		["j2_luz", _centro(12, 1), 200.0, 4.0],
		["j2_fixo", _centro(0, 9) + Vector3(-1.0, 0, 0), -90.0, 0.0, func() -> void:
			_teste_vulto()
			(_vultos["sunny"] as Ausente).rotation.y = -PI * 0.5
			_fixou("sunny")],
		["j1_vestiario", Vector3(-68.6, 0.05, 1.2), 28.0, -4.0],
		["j1_lousa", Vector3(-62.8, 0.05, 0.6), 34.0, -2.0],
		["j1_trofeus", Vector3(-59.6, 0.05, -0.4), 206.0, -4.0],
		["j5_familia", Vector3(33.0, 0.05, 0.6), -100.0, -4.0],
		["j3_luar", Vector3(-26.0, 0.05, -14.0), -122.0, 16.0],
		["j7_colchoes", Vector3(-25.6, 0.05, -33.4), 26.0, -14.0],
		["j3_quadra", Vector3(16.5, 0.05, -17.0), 132.0, 2.0],
		["j3_camp", Vector3(9.5, 0.05, 11.5), 40.0, -2.0],
		["j3_alto", Vector3(-28.0, 0.05, 12.0), -68.0, 14.0],
		["j3_fogo", Vector3(3.0, 0.05, 3.6), 38.0, -14.0],
		["j4_barraca", _tl(Vector3(0.9, 0.05, 6.4)), rad_to_deg(TENDA_YAW) + 6.0, 2.0],
		["j4_dentro", _tl(Vector3(0.3, 0.05, 2.4)), rad_to_deg(TENDA_YAW), -14.0, func() -> void:
			for m: String in ["j_lampiao", "j_caneca", "j_caneca2", "j_apito"]:
				main.marcar(m)
			_estado(), "foto"],
		["j5_casa", Vector3(21.0, 0.05, 3.0), -84.0, 6.0],
		["j5_dentro", Vector3(37.2, 0.05, 0.2), 124.0, -9.0, func() -> void:
			main.marcar("j_tablet")
			main.marcar("j_volume")
			_estado(), "foto"],
		["j6_cabine", Vector3(35.4, 5.45, -27.4), 146.0, -6.0],
		["j6_vista", Vector3(33.2, 5.45, -24.4), 139.0, -11.0, func() -> void:
			main.sala = "j6"
			main.marcar("placar", [4, 1])
			main.marcar("j_placar")
			_mostra_placar()
			_estado()
			main.player.zoom = 2.2, "foto"],
		["j3_jantar", Vector3(0.6, 0.05, 6.0), 5.0, -9.0, func() -> void:
			main.marcar("jantar")
			_estado(), "foto"],
		["j8_mesa", Vector3(0.6, 0.05, 13.4), 172.0, -14.0],
		["j8_telefone", Vector3(-1.6, 0.05, 13.9), 166.0, -20.0],
		["j1_placar009", Vector3(-51.6, 0.05, 0.6), -14.0, 26.0, func() -> void:
			_pl_009.visible = true
			for l in _pl_1x4:
				l.visible = false],
		["j9_portao", Vector3(20.0, 0.05, 12.6), 200.0, 12.0],
		["j9_subida", Vector3(22, 9.1, 30.2), 180.0, 22.0, func() -> void:
			main.ganhar("carta")
			main.robo = true
			_acende_subida()],
		["j9_topo", Vector3(22, 24.05, 51.4), 176.0, 0.0],
		["j9_volta", Vector3(22, 24.05, 51.0), 0.0, -30.0],
	]
