extends Fita02Andar
## ANDAR 3 — Fliperama da PGPM (bloco d).
## Fachada (d1) → salão de 56×42 (d2) com seis máquinas que se jogam (d10–d15) → balcão de prêmios (d3) → casa dos
## espelhos (d8: a planta é a fase 1 do Comilão) → boliche (d4), bate-bate (d9), festa (d6), barraca (d7) → cabine do
## simulador (d5, RAM-505) → carrossel (d16). O Mascote só existe em reflexo e em foto.
## Entrada: E3 (caracol do ralo). Atalho: E4 (atrás dos pinos). Saída: E5 (coluna do carrossel). Manual: docs/fita02/KIT.md

const MX := 47.0                       # canto noroeste da casa dos espelhos
const MZ := -21.0
const CEL := 2.0
const ESP_H := 3.1
const CAR := Vector3(121.0, 0, 0)      # centro do carrossel
const ROSA := Color("ff4fa0")
const CIANO := Color("46d8e8")
const ROXO := Color("9a5cf0")
const AMBAR := Color("ffc46a")
const APAGADAS := ["arc_cab_alleyknights", "arc_cab_fistfury", "arc_cab_lethalbadge", "arc_cab_puttparty", "arc_pin_rocketrally", "arc_cab_brickblaster", "arc_pin_wizardskeep", "arc_cab_starlancer", "arc_cab_stackfall"]
const PINOS := [Vector2(0, 0), Vector2(-0.153, -0.264), Vector2(0.153, -0.264), Vector2(-0.305, -0.528), Vector2(0, -0.528), Vector2(0.305, -0.528), Vector2(-0.457, -0.792), Vector2(-0.153, -0.792), Vector2(0.153, -0.792), Vector2(0.457, -0.792)]

var es: Fita02Espelhos
var mascote: Mascote
var _gab := {}
var _gira: Node3D
var _cavalos: Array[Node3D] = []
var _orgao: AudioStreamPlayer3D
var _luz_car: Array[OmniLight3D] = []
var _rodou := false
var _t := 0.0
var _pisca := 0.0
var _sv_ref: SubViewport
var _cam_ref: Camera3D
var _olhou := 0.0
var _pinos: Array[RigidBody3D] = []
var _bola: RigidBody3D
var _jogada := 0
var _placar: Label3D
var _carros: Array[Node3D] = []
var _carros_ok := false
var _tela_rota: Label3D
var _catraca: Node3D
var _mapa: Array = []
var _toque: AudioStreamPlayer3D        # telefone do salão
var _tel_area: Area3D
var _motorista: Node3D                 # o Magrelo num dos carrinhos
var _carro_dele: Node3D
var _ouro_m := liso(Color("c8a058"), 0.35, 0.45)
var _cartoes: Array[Texture2D] = []    # os dezessete da leitora, seguros enquanto ela está neste andar
var _cartoes_pedidos := false


func construir() -> void:
	musica = ""                        # o salão já toca sozinho
	_mapa = _ler_mapa()
	es = Fita02Espelhos.new()
	add_child(es)
	_fachada()
	_salao()
	_telefone()
	_maquinas()
	_balcao()
	_espelhos()
	_boliche()
	_batebate()
	_festa()
	_barraca3()
	_cabine()
	_carrossel()
	_criar_mascote()
	zona("d1", Vector3(-44, 4, 0), Vector3(32, 9, 20), {"piso": "concrete", "eco": [0.8, 0.5, 0.22, 0.8], "amb": "amb_fliperama", "amb_db": -26.0})
	zona("d2", Vector3(0, 4, 0), Vector3(56, 8, 42), {"piso": "carpet", "eco": [0.6, 0.6, 0.12, 0.7], "amb": "amb_fliperama", "amb_db": -15.0})
	zona("d3", Vector3(37.2, 2.5, 0), Vector3(18, 5, 10), {"piso": "carpet", "eco": [0.3, 0.7, 0.08, 0.5], "amb": "amb_fliperama", "amb_db": -20.0})
	zona("d8", Vector3(66, 4, 0), Vector3(39, 8, 42), {"piso": "tile", "eco": [0.5, 0.2, 0.26, 0.9], "amb": "amb_espelhos", "amb_db": -13.0})
	zona("d4", Vector3(68, 3, -36.7), Vector3(44, 6, 30), {"piso": "wood", "eco": [0.7, 0.4, 0.2, 0.9], "amb": "amb_boliche", "amb_db": -16.0})
	zona("d9", Vector3(106.2, 3.5, -37), Vector3(32, 7, 24), {"piso": "metal", "eco": [0.6, 0.4, 0.2, 0.8], "amb": "amb_ferragem", "amb_db": -20.0})
	zona("d6", Vector3(66, 2.5, 30.5), Vector3(24, 5, 18), {"piso": "wood", "eco": [0.4, 0.6, 0.1, 0.6], "amb": "amb_ruido", "amb_db": -24.0})
	zona("d7", Vector3(95.2, 3, 15.2), Vector3(18, 6, 14), {"piso": "rubber", "eco": [0.3, 0.8, 0.06, 0.4], "amb": "amb_ruido", "amb_db": -30.0})
	zona("d5", Vector3(95.2, 3.5, 0), Vector3(18, 7, 14), {"piso": "metal", "eco": [0.4, 0.4, 0.16, 0.7], "amb": "amb_maquinas", "amb_db": -18.0})
	zona("d16", Vector3(CAR.x, 7, 0), Vector3(32, 14, 32), {"piso": "wood", "eco": [0.9, 0.4, 0.26, 1.0], "amb": "amb_fliperama", "amb_db": -30.0})
	ponto("inicio", Vector3(-53.4, 0.05, 0), -PI * 0.5)
	assar_nav()


func ambiente(env: Environment) -> void:
	env.ambient_light_color = Color(0.60, 0.55, 0.74)
	env.fog_enabled = false
	env.ssr_enabled = true
	env.ssr_max_steps = 40
	env.ssr_fade_out = 1.6


func ao_entrar() -> void:
	main.entrou_na_sala.connect(_na_sala)
	main.base_ambiente(1.30, 1.14)
	main.cor_ambiente(Color(0.60, 0.55, 0.74))
	main.fill_luz(0.42)
	_objetivo()
	if main.marcado("carrossel_parou"):
		_parar_carrossel(true)


func _objetivo() -> void:
	if not main.tem("ficha") and not main.feito("cartoes_a"):
		main.objetivo("Achar o que a chave da raia 5 abre." if main.feito("chave_raia") else "O armário 5 está trancado. A chave da raia 5 ficou no fundo do tanque das Piscinas: caracol do ralo (E3).")
	elif not main.feito("cartoes_a"):
		main.objetivo("Ganhar bilhetes em três máquinas e trocar no balcão.")
	elif not main.marcado("rota"):
		main.objetivo("Juntar os dezessete cartões e levar à leitora da cabine.")
	elif not main.feito("foto_fliperama"):
		main.objetivo("A rota diz: carrossel.")
	else:
		main.objetivo("A porta fica na coluna do carrossel.")


# ================================================================= utilidades
func _neon(c: Color, forca := 3.2) -> StandardMaterial3D:
	return liso(c, 0.4, 0.0, forca)


func _barra_neon(a: Vector3, b: Vector3, c: Color, esp := 0.05, forca := 3.2) -> void:
	var v := b - a
	caixa(Vector3(v.length(), esp, esp), (a + b) * 0.5, _neon(c, forca), false, Vector3(0, atan2(-v.z, v.x), atan2(v.y, Vector2(v.x, v.z).length())))


## Máquinas do pacote com a tela morta e o letreiro ainda respirando.
func _apagados(nome: String, ts: Array[Transform3D], tom := 0.85, brilho := 0.45) -> void:
	espalhar(nome, ts, {"tinta": Color(tom, tom, tom), "emissao": brilho, "tela": "arc_screens", "colide": "caixa"})


func _bulbos(a: Vector3, b: Vector3, passo: float, c: Color, lotes := ["luz_a", "luz_b"]) -> void:
	var n := maxi(1, int(a.distance_to(b) / passo))
	for i in n + 1:
		esfera(Vector3.ONE * 0.045, a.lerp(b, float(i) / n), _neon(c, 4.0), false, Vector3.ZERO, lotes[i % lotes.size()])


# ================================================================= d1: fachada e bilheteria
func _fachada() -> void:
	var chao := com_shader("res://shaders/fita02/asfalto.gdshader", {"cor_tex": load(TEX + "concrete_floor_worn_001_diff.jpg"), "rel_tex": load(TEX + "concrete_floor_worn_001_nor.jpg"),
		"rug_tex": load(TEX + "concrete_floor_worn_001_arm.jpg"), "tinta": Color("a29ca8"), "metros": 3.4, "molhado": 0.86, "ganho": 1.6})
	var chapa := pbr("corrugated_iron_02", 2.6, Color("6a6e78"))
	piso(-60, -10, -28.1, 10, 0.0, chao)
	teto(-60, -10, -28.1, 10, 9.0, pbr("corrugated_iron", 3.0, Color("4a4c54")))
	parede(Vector3(-60, 0, -10), Vector3(-28, 0, -10), 9.0, 0.3, chapa)
	parede(Vector3(-28, 0, 10), Vector3(-60, 0, 10), 9.0, 0.3, chapa)
	parede(Vector3(-60, 0, 10), Vector3(-60, 0, -10), 9.0, 0.3, chapa)
	var ferro := pbr("rusty_metal_02", 1.6, Color("6a6058"))
	for x: float in [-54.0, -46.0, -38.0]:
		caixa(Vector3(0.28, 0.5, 20), Vector3(x, 8.5, 0), ferro, false)
		for z: float in [-9.75, 9.75]:
			caixa(Vector3(0.3, 9, 0.25), Vector3(x, 4.5, z), ferro)
	# o ralo por onde ela sobe
	var azul := pbr("blue_floor_tiles_01", 1.2)
	for i in 14:
		var a := TAU * i / 14
		caixa(Vector3(0.24, 0.42, 0.76), Vector3(-56.6 + cos(a) * 1.55, 0.21, sin(a) * 1.55), azul, true, Vector3(0, -a, 0))
	cilindro(1.5, 0.04, Vector3(-56.6, 0.24, 0), liso(Color("030404"), 1.0), false)
	escada_caracol(Vector3(-56.6, -1.9, 0), 1.35, 2.16, 0.9, pbr("metal_grate_rusty", 0.9), 0.12)
	tubo(PackedVector3Array([Vector3(-55.5, 0.2, 0.7), Vector3(-55.5, 1.15, 0.7), Vector3(-55.9, 1.35, 0.7), Vector3(-56.4, 0.9, 0.7)]), 0.028, liso(Color("a8a49a"), 0.35, 0.8))
	passagem("E3", Vector3(-56.6, 0.7, 0), Vector3(2.6, 1.0, 2.6), "CARACOL DO RALO — VOLTAR ÀS PISCINAS", Vector3(-53.4, 0.05, 0), -PI * 0.5, Vector3(-59.8, 1.7, -3.0), PI * 0.5)
	luz(Vector3(-55, 3.2, 0), Color("8fb8c8"), 0.7, 8.0)
	# marquise
	var preta := pbr("painted_concrete_02", 2.4, Color("191523"))
	caixa(Vector3(0.7, 4.4, 14.0), Vector3(-28.7, 6.2, 0), preta)
	caixa(Vector3(3.4, 0.30, 12.0), Vector3(-30.3, 3.86, 0), liso(Color("5a1838"), 0.4))
	letras("FLIPERAMA", Vector3(-29.12, 6.15, 0), -PI * 0.5, 1.75, _neon(ROSA, 3.6), 0.16, "LuckiestGuy")
	letras("PGPM", Vector3(-29.12, 7.55, 0), -PI * 0.5, 0.72, _neon(CIANO, 3.4), 0.12, "AlfaSlabOne")
	placa("DIVERSÃO PARA PACIENTES DE 1 A 14 ANOS", Vector3(-29.14, 4.62, 0), -PI * 0.5, 0.40, Color("ffe9b8"), "Oswald", 2.2)
	for z: float in [-5.9, 5.9]:
		_bulbos(Vector3(-31.9, 3.98, z), Vector3(-28.9, 3.98, z), 0.33, AMBAR)
	_bulbos(Vector3(-32.02, 3.86, -5.9), Vector3(-32.02, 3.86, 5.9), 0.33, AMBAR)
	_bulbos(Vector3(-29.14, 8.25, -6.7), Vector3(-29.14, 8.25, 6.7), 0.40, AMBAR)
	_bulbos(Vector3(-29.14, 4.18, -6.7), Vector3(-29.14, 4.18, 6.7), 0.40, AMBAR)
	for z: float in [-4.0, 0.0, 4.0]:
		foco(Vector3(-30.4, 3.7, z), Vector3(-31.0, 0, z), AMBAR, 3.4, 7.0, 58.0, z == 0.0)
	luz(Vector3(-32.5, 6.4, 0), ROSA, 3.4, 16.0)
	luz(Vector3(-33.5, 2.6, -4.6), CIANO, 1.6, 9.0)
	# parede da entrada (moldura e portão aberto)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.34, 3.7, 0.5), Vector3(-28.4, 1.85, s * 2.3), _neon(ROXO, 1.1))
		modelo("arc_lightbox_posters", Vector3(-28.202, 1.2, s * 3.9), -PI * 0.5, {"colide": ""})
	modelo("arc_change_booth", Vector3(-31.0, 0, -7.2), -PI * 0.5)
	placa("BILHETERIA", Vector3(-31.85, 2.62, -7.2), -PI * 0.5, 0.26, AMBAR, "Oswald", 2.0)
	caixa(Vector3(0.05, 0.05, 1.30), Vector3(-31.83, 2.475, -7.2), liso(Color("16171c"), 0.5, 0.5), false)
	caixa(Vector3(0.05, 2.82, 2.03), Vector3(-28.17, 2.0, 6.0), liso(Color("16171c"), 0.5, 0.5), false)      # a moldura, na parede
	cartaz("res://assets/fita02/ui/fli_cartaz.jpg", Vector3(-28.198, 2.0, 6.0), -PI * 0.5, 2.7)
	interagir(Vector3(-28.42, 1.7, 6.0), Vector3(0.5, 2.4, 1.9), "CARTAZ — LER", func() -> void:
		main.legenda("Paciente. De um a catorze. Que tipo de hospital tem fliperama?", 3.6))
	cartaz("res://assets/fita02/ui/fli_altura.jpg", Vector3(-31.6, 1.15, 9.83), PI, 2.3)
	interagir(Vector3(-31.6, 1.3, 9.7), Vector3(0.8, 2.2, 0.4), "RÉGUA — MEDIR", func() -> void:
		main.falas([["Um metro e sessenta e oito. Com bota.", 2.2], ["Passei. Não me prende em ala nenhuma, não.", 2.6]]))
	# catraca
	_catraca = Node3D.new()
	_catraca.position = Vector3(-28.9, 0.92, -1.15)
	add_child(_catraca)
	var inox := liso(Color("b9bcc0"), 0.25, 0.9)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(1.0, 1.0, 0.24), Vector3(-28.9, 0.5, s * 1.36), inox)
	for i in 3:
		var b := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.018
		cm.bottom_radius = 0.018
		cm.height = 0.62
		b.mesh = cm
		b.material_override = inox
		b.basis = Basis(Vector3.RIGHT, TAU * i / 3) * Basis(Vector3.RIGHT, 0.0)
		b.position = b.basis * Vector3(0, 0.31, 0)
		_catraca.add_child(b)
	_armarios()
	for p: Array in [["old_tyre", Vector3(-50, 0, 8.6), 0.4], ["concrete_road_barrier", Vector3(-46, 0, 7.6), 1.4], ["metal_trash_can", Vector3(-36.5, 0, 9.2), 0.0]]:
		modelo(p[0], p[1], p[2])
	particulas("poeira", Vector3(-44, 4, 0), Vector3(30, 7, 18), 70)
	# pinga do telhado: por isso as poças, por isso o neon aparece duas vezes
	particulas("garoa", Vector3(-47.0, 8.0, 5.6), Vector3(3.0, 0.4, 2.4), 26)
	particulas("garoa", Vector3(-38.6, 8.0, -3.2), Vector3(2.4, 0.4, 2.0), 20)
	var faixa := liso(Color("8f8a78"), 0.8)
	for i in 5:                                                        # vagas pintadas: ninguém nunca estacionou
		caixa(Vector3(0.10, 0.006, 4.2), Vector3(-52.0 + i * 2.9, 0.005, 7.5), faixa, false)
	sonda(Vector3(-41, 3.0, 0), Vector3(38, 9, 20), 1.0)
	for q: Array in [[Vector3(-52, 6.6, -3.5), 2.6], [Vector3(-44.5, 6.6, 4.5), 1.3], [Vector3(-38.5, 6.6, -4.5), 2.2]]:
		cilindro(0.34, 0.26, q[0], liso(Color("3c4a44"), 0.5, 0.4), false, Vector3.ZERO, 0.10)
		cilindro(0.30, 0.03, q[0] - Vector3(0, 0.13, 0), _neon(Color("ffe2b0"), 2.4), false)
		caixa(Vector3(0.02, 2.3, 0.02), q[0] + Vector3(0, 1.25, 0), liso(Color("202020")), false)
		luz(q[0] - Vector3(0, 0.5, 0), Color("ffdba8"), q[1], 11.0)


## Guarda-volumes: o 5 abre com a chave da raia 5 das Piscinas.
func _armarios() -> void:
	var corpo_m := pbr("blue_metal_plate", 1.8, Color("7c93b0"))
	var porta_m := pbr("blue_metal_plate", 1.3, Color("b0c4dc"))
	var x0 := -43.0
	caixa(Vector3(3.36, 1.96, 0.05), Vector3(x0 + 1.68, 0.98, -9.80), corpo_m)
	for i in 7:
		caixa(Vector3(0.04, 1.96, 0.5), Vector3(x0 + i * 0.56, 0.98, -9.57), corpo_m)
	for y: float in [0.05, 1.0, 1.94]:
		caixa(Vector3(3.36, 0.05, 0.5), Vector3(x0 + 1.68, y, -9.57), corpo_m)
	for i in 12:
		var c := Vector3(x0 + 0.28 + (i % 6) * 0.56, 1.47 if i < 6 else 0.53, -9.31)
		placa(str(i + 1), c + Vector3(0.12, 0.30, 0.022), 0.0, 0.10, Color("22303c"))
		if i == 4:
			continue
		caixa(Vector3(0.51, 0.86, 0.03), c, porta_m)
		for k in 4:
			caixa(Vector3(0.26, 0.012, 0.008), c + Vector3(-0.03, 0.30 - k * 0.035, 0.018), liso(Color("2a3846")), false)
		caixa(Vector3(0.05, 0.09, 0.02), c + Vector3(-0.19, -0.02, 0.022), liso(Color("a8a89c"), 0.3, 0.9), false)
	# a porta do 5
	var p := Node3D.new()
	p.position = Vector3(x0 + 4 * 0.56 + 0.025, 1.47, -9.31)
	add_child(p)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.51, 0.86, 0.03)
	mi.mesh = bm
	mi.material_override = porta_m
	mi.position = Vector3(0.255, 0, 0)
	p.add_child(mi)
	var aberto: bool = main.feito("ficha")
	p.rotation.y = -2.0 if aberto else 0.0
	var copo := Fita02Itens.visual("ficha")
	copo.position = Vector3(x0 + 4.5 * 0.56, 1.03, -9.56)
	add_child(copo)
	copo.visible = not aberto
	luz(Vector3(x0 + 1.7, 2.55, -8.5), Color("dce8ff"), 2.4, 6.0)
	caixa(Vector3(1.3, 0.05, 0.14), Vector3(x0 + 1.68, 2.32, -9.62), _neon(Color("e6efff"), 2.6), false)
	caixa(Vector3(1.4, 0.06, 0.24), Vector3(x0 + 1.68, 2.37, -9.66), liso(Color("3a3f44"), 0.5), false)
	placa("GUARDA-VOLUMES", Vector3(x0 + 1.68, 2.62, -9.80), 0.0, 0.24, Color("e8e2d0"), "Oswald")
	var area := [null]
	area[0] = interagir(Vector3(x0 + 4.5 * 0.56, 1.47, -9.3), Vector3(0.52, 0.86, 0.22), "ARMÁRIO 5 — ABRIR", func() -> void:
		if main.feito("ficha"):
			main.legenda("Vazio. O resto da minha vida financeira está no copo.")
			return
		if not main.tem("chave_raia"):
			main.tocar("trancado", -10.0)
			main.legenda("Trancado. O chaveiro deste é uma boinha, RAIA 5. Deve ter ficado no fundo do tanque, lá nas piscinas.", 3.8)
			return
		main.tocar("porta_abre", -10.0, 1.5)
		p.create_tween().tween_property(p, "rotation:y", -2.0, 0.5).set_trans(Tween.TRANS_SINE)
		copo.visible = false
		main.gastar("chave_raia")
		main.ganhar("ficha")
		main.falas([["A chave da raia 5 abre o armário 5.", 2.2], ["Um copo de fichas. UM COPO.", 2.2]])
		_objetivo())
	interagir(Vector3(x0 + 1.0, 1.0, -9.25), Vector3(2.0, 1.8, 0.2), "GUARDA-VOLUMES — OLHAR", func() -> void: main.legenda("Doze portinhas. O chaveiro da minha chave combina com o 5."))


# ================================================================= d2: salão
func _salao() -> void:
	var preta := pbr("painted_concrete_02", 3.0, Color("1d1728"))
	piso(-28.1, -21, 28.1, 21, -0.005, liso(Color("0c0a12"), 0.95))
	var tacos: Array[Transform3D] = []
	for i in 14:
		for j in 11:
			tacos.append(Transform3D(Basis(Vector3.UP, PI * 0.5 * ((i * 7 + j * 3) % 4)), Vector3(-26 + i * 4, -0.012, -20 + j * 4)))
	espalhar("arc_floor_cosmic", tacos, {"sombra": false, "tinta": Color(0.62, 0.60, 0.70), "emissao": 0.35})
	teto(-28.1, -21, 28.1, 21, 8.0, liso(Color("0b0912"), 0.95))
	parede(Vector3(-28, 0, -21), Vector3(28, 0, -21), 8.0, 0.3, preta)
	parede(Vector3(28, 0, 21), Vector3(-28, 0, 21), 8.0, 0.3, preta)
	parede(Vector3(-28, 0, 21), Vector3(-28, 0, -21), 8.0, 0.3, preta, [{"em": 21.0, "larg": 4.0, "alt": 3.4}])
	parede(Vector3(28, 0, -21), Vector3(28, 0, 21), 8.0, 0.3, preta, [{"em": 21.0, "larg": 6.0, "alt": 3.6}])
	# painéis do pacote ao longo das paredes
	var mural: Array[Transform3D] = []
	var lisa: Array[Transform3D] = []
	for i in 14:
		var x := -26.0 + i * 4.0
		(mural if i % 3 == 1 else lisa).append(Transform3D(Basis.IDENTITY, Vector3(x, 0, -20.72)))
		(mural if i % 3 == 0 else lisa).append(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0, 20.72)))
	for j in 10:
		var z := -18.0 + j * 4.0
		if absf(z) > 3.9:
			(mural if j % 3 == 0 else lisa).append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-27.72, 0, z)))
			if absf(z) > 5.0:
				(mural if j % 3 == 1 else lisa).append(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(27.72, 0, z)))
	espalhar("arc_wall_mural", mural)
	espalhar("arc_wall_black", lisa)
	for y: Array in [[4.0, ROSA], [6.3, CIANO]]:
		for s: float in [-1.0, 1.0]:
			_barra_neon(Vector3(-27.8, y[0], s * 20.8), Vector3(27.8, y[0], s * 20.8), y[1])
			_barra_neon(Vector3(s * 27.8, y[0], -20.8), Vector3(s * 27.8, y[0], 20.8), y[1])
	# estrelas no teto
	var g := RandomNumberGenerator.new()
	g.seed = 33
	for i in 260:
		esfera(Vector3.ONE * g.randf_range(0.015, 0.04), Vector3(g.randf_range(-27, 27), 7.97, g.randf_range(-20, 20)), _neon([Color.WHITE, CIANO, ROSA, AMBAR][i % 4], 2.6), false)
	for p: Vector3 in [Vector3(-14, 0, -8), Vector3(14, 0, -8), Vector3(-14, 0, 8), Vector3(14, 0, 8)]:
		caixa(Vector3(0.9, 8, 0.9), p + Vector3(0, 4, 0), liso(Color("120e1c"), 0.35))
		modelo("arc_column", p, 0.0, {"esc": 1.45, "colide": ""})
		for y: float in [5.6, 6.2, 6.8]:
			for a in 4:
				var b := Basis(Vector3.UP, a * PI * 0.5)
				caixa(Vector3(0.96, 0.05, 0.03), p + Vector3(0, y, 0) + b * Vector3(0, 0, 0.47), _neon(ROXO, 2.6), false, Vector3(0, a * PI * 0.5, 0))
	for x: float in [-18.0, 0.0, 18.0]:
		modelo("arc_mirrorball", Vector3(x, 5.9, 0), 0.0, {"esc": 2.2, "colide": ""})
		caixa(Vector3(0.03, 0.9, 0.03), Vector3(x, 7.6, 0), liso(Color("333333")), false)
	# ilhas de máquinas apagadas
	var por_nome := {}
	var k := 0
	for sz: float in [-1.0, 1.0]:
		for i in 18:
			var x := -22.5 + i * 2.65
			if absf(absf(x) - 14.0) < 1.2 or absf(x) < 2.4:
				continue
			for lado: float in [-1.0, 1.0]:
				var n: String = APAGADAS[(k * 5 + i) % APAGADAS.size()]
				k += 1
				if not por_nome.has(n):
					por_nome[n] = [] as Array[Transform3D]
				por_nome[n].append(Transform3D(Basis(Vector3.UP, 0.0 if lado > 0.0 else PI), Vector3(x, 0, sz * 6.4 + lado * 0.72)))
	for n: String in por_nome:
		_apagados(n, por_nome[n])
	# atrações
	var solto := [
		["arc_airhockey", Vector3(-20, 0, -12.2), PI * 0.5], ["arc_airhockey", Vector3(20, 0, 12.4), PI * 0.5], ["arc_foosball", Vector3(-9, 0, 12.4), 0.0], ["arc_foosball", Vector3(8.6, 0, -12.2), 0.4],
		["arc_whackamole", Vector3(-25.8, 0, -9.0), PI * 0.5], ["arc_cyclone", Vector3(-25.8, 0, 8.4), PI * 0.5], ["arc_bigwheel", Vector3(-25.9, 0, 11.4), PI * 0.5], ["arc_fortune", Vector3(-26.2, 0, -12.2), PI * 0.5],
		["arc_photobooth", Vector3(26.4, 0, 9.0), -PI * 0.5], ["arc_highstriker", Vector3(26.4, 0, -8.4), -PI * 0.5], ["arc_jukebox_cd", Vector3(-26.4, 0, 5.4), PI * 0.5], ["arc_punchbag", Vector3(26.3, 0, -11.2), -PI * 0.5],
		["arc_cab_throttleking", Vector3(5.2, 0, 12.6), PI], ["arc_cab_throttleking", Vector3(-5.0, 0, -12.6), 0.0], ["arc_vending_soda", Vector3(26.6, 0, 5.4), -PI * 0.5], ["arc_vending_snack", Vector3(26.6, 0, 6.6), -PI * 0.5],
		["arc_token_changer", Vector3(-26.6, 0, 3.4), PI * 0.5], ["arc_token_changer", Vector3(-26.6, 0, -3.4), PI * 0.5], ["arc_trashcan", Vector3(-26.6, 0, 4.3), 0.0], ["arc_water_fountain", Vector3(26.9, 0, -5.4), -PI * 0.5],
		["arc_ride_rocket", Vector3(-20.5, 0, 2.6), 0.6], ["arc_ride_racecar", Vector3(20.6, 0, -2.5), -2.2], ["arc_claw", Vector3(-24.0, 0, -2.6), PI * 0.5], ["arc_claw", Vector3(-24.0, 0, -4.2), PI * 0.5], ["arc_standee", Vector3(24.6, 0, 3.8), -1.2],
	]
	for p: Array in solto:
		modelo(p[0], p[1], p[2])
	for i in 3:
		modelo("arc_skeeball", Vector3(24.2, 0, 14.4 + i * 1.5), -PI * 0.5)
		modelo("arc_hoops", Vector3(24.6, 0, -14.4 - i * 1.7), -PI * 0.5)
	for p: Vector3 in [Vector3(-2.6, 0, 2.2), Vector3(2.4, 0, -2.4), Vector3(-10.2, 0, -1.8), Vector3(11.0, 0, 2.0)]:
		modelo("arc_stool", p, 0.7, {"colide": ""})
	for p: Array in [[Vector3(-22, 5.0, -14), ROSA], [Vector3(-22, 5.0, 14), CIANO], [Vector3(-7, 5.4, -11), ROXO], [Vector3(-7, 5.4, 11), ROSA], [Vector3(8, 5.4, -11), CIANO], [Vector3(8, 5.4, 11), ROXO], [Vector3(22, 5.0, -13), ROSA], [Vector3(22, 5.0, 13), CIANO], [Vector3(-16, 4.6, 0), AMBAR], [Vector3(0, 4.8, 0), ROXO], [Vector3(16, 4.6, 0), AMBAR]]:
		luz(p[0], (p[1] as Color).lerp(Color.WHITE, 0.25), 3.6, 15.0)
	letras("PRÊMIOS", Vector3(27.75, 4.75, 0), -PI * 0.5, 0.9, _neon(AMBAR, 3.4), 0.1, "LuckiestGuy")
	particulas("poeira", Vector3(0, 3.5, 0), Vector3(54, 6, 40), 160)


# ================================================================= d10–d15: as seis que funcionam
const TEL := Vector3(27.55, 0.55, -4.1)


## Toca depois da primeira partida. Quem atende ouve a oferta de fichas de graça; elas caem no chão.
func _telefone() -> void:
	modelo("arc_payphone", TEL, -PI * 0.5, {"colide": "caixa"})
	caixa(Vector3(0.31, 0.18, 0.45), TEL + Vector3(0, 1.27, 0), liso(Color("1d4fc4"), 0.35, 0.0, 0.9), false)
	placa("TELEFONE", TEL + Vector3(-0.162, 1.27, 0), -PI * 0.5, 0.105, Color("ffffff"), "Oswald", 1.5)
	luz(TEL + Vector3(-1.3, 0.75, 0.2), Color("cfdcff"), 1.5, 3.2)
	_toque = som3d("tel_toca", TEL + Vector3(-0.2, 0.8, 0), -5.0, 48.0, true, false)
	_tel_area = interagir(TEL + Vector3(-0.15, 0.72, 0), Vector3(0.75, 1.0, 0.75), "TELEFONE — OUVIR", _atender_salao)
	if main.marcado("tel_d2"):
		_fichas_no_chao()


func _ver_telefone() -> void:
	var toca: bool = main.marcado("viu_maquinas") and not main.marcado("tel_d2") and main.jogando == null
	if toca == _toque.playing:
		return
	if toca:
		_toque.play()
		prompt(_tel_area, "TELEFONE — ATENDER")
		if not main.marcado("ouviu_tel_d2"):
			main.marcar("ouviu_tel_d2")
			main.legenda("Telefone. Do lado da saída.", 2.4)
	else:
		_toque.stop()


func _atender_salao() -> void:
	main.tocar("orelhao_gancho", -8.0)
	if main.marcado("tel_d2"):
		main.legenda("Só o tom. E, lá no fundo, ficha caindo.", 2.8)
		return
	if not main.marcado("viu_maquinas"):
		main.legenda("Mudo. Nem chiado.", 2.2)
		return
	main.marcar("tel_d2")
	_toque.stop()
	prompt(_tel_area, "TELEFONE — OUVIR")
	await main.ligacao([
		["", "Fliperama, boa noite."],
		["voz", "A senhora joga bem."],
		["", "Vocês tão vendo por onde? Não tem ninguém aqui."],
		["voz", "Fichas por conta da casa. Quantas quiser. É só não levantar."],
		["", "E pra ir no banheiro?"],
		["voz", "Até hoje ninguém pediu."],
		["", "Obrigada, eu já tenho um copo cheio."],
		["voz", "E quem a senhora acha que encheu?"],
	], "voz")
	main.tocar("tel_desliga", -10.0)
	_fichas_no_chao()
	for i in 5:
		main.tocar("ficha", -12.0 - i * 2.0, randf_range(0.9, 1.25))
		await main.esperar(0.02 if main.pressa else randf_range(0.10, 0.24))
	main.anotar("tel_d2", "Telefone do salão: fichas de graça, quantas eu quiser, desde que eu não levante. O copo do armário 5 também foi presente deles.")
	main.falas([["Vou devolver esse copo.", 2.2], ["…Depois da próxima.", 2.2]])


func _fichas_no_chao() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 27
	var ts: Array[Transform3D] = []
	for i in 46:
		var a := g.randf_range(-1.15, 1.15)
		var raio := 0.12 + 1.15 * pow(g.randf(), 1.5)
		ts.append(Transform3D(Basis(Vector3.UP, g.randf() * TAU), Vector3(27.35 - cos(a) * raio, 0.018 + 0.005 * (i % 3), TEL.z + sin(a) * raio)))
	espalhar("arc_token", ts, {"esc": 1.7, "colide": "", "sombra": false, "emissao": 0.5})
	interagir(Vector3(26.9, 0.12, TEL.z), Vector3(1.0, 0.24, 1.2), "FICHAS — PEGAR", func() -> void:
		main.falas([["De graça. Quantas eu quiser.", 2.2], ["…Não.", 1.6]]))


func _maquinas() -> void:
	var def := [
		["comilao", "arc_cab_cryptcrawler", Fita02Comilao.new(), Vector3(-17, 0, -18.4), 0.0, "COMILÃO", "bilhetes_1", Color("7fd0c4")],
		["passo_certo", "arc_cab_stepfever", Fita02PassoCerto.new(), Vector3(0, 0, -18.2), 0.0, "PASSO CERTO", "bilhetes_2", Color("d07ae8")],
		["rota13", "arc_cab_turbohighway", Fita02Rota13.new(), Vector3(17, 0, -18.2), 0.0, "ROTA 13", "bilhetes_3", Color("8a9cff")],
		["invasao", "arc_cab_starlancer", Fita02Invasao.new(), Vector3(-17, 0, 18.4), PI, "INVASÃO", "", Color("6fb8ff")],
		["encaixe", "arc_cab_stackfall", Fita02Encaixe.new(), Vector3(0, 0, 18.4), PI, "ENCAIXE", "", Color("f0a6c8")],
		["quebra_ceu", "arc_cab_brickblaster", Fita02QuebraCeu.new(), Vector3(17, 0, 18.4), PI, "QUEBRA-CÉU", "", Color("8fd0ff")],
	]
	for d: Array in def:
		var id: String = d[0]
		var em: Vector3 = d[3]
		var b := Basis(Vector3.UP, d[4])
		var cor: Color = d[7]
		var g := Fita02Gabinete.new()
		g.position = em
		g.rotation.y = d[4]
		add_child(g)
		g.montar(id, d[1], d[2])
		g.jogo.carregar(main.save.d["jogos"].get(id, {}))
		_gab[id] = g
		var tam: Vector3 = MODELOS_TAM(d[1])
		bloqueio(Vector3(tam.x, 1.8, minf(tam.z, 1.2)), em + b * Vector3(0, 0.9, -0.1), Vector3(0, d[4], 0))
		# nicho: fundo, abas, arco de neon e nome
		var fundo := liso(cor.darkened(0.72), 0.55)
		var gr := Vector3(0, d[4], 0)
		caixa(Vector3(3.3, 3.0, 0.16), em + b * Vector3(0, 1.5, -1.05), fundo, false, gr)
		for y in 5:
			caixa(Vector3(3.1, 0.03, 0.03), em + b * Vector3(0, 0.5 + y * 0.5, -0.95), _neon(cor.darkened(0.35), 1.2), false, gr)
		for s: float in [-1.0, 1.0]:
			caixa(Vector3(0.16, 3.0, 1.9), em + b * Vector3(s * 1.62, 1.5, -0.2), fundo, true, gr)
			caixa(Vector3(0.05, 2.9, 0.05), em + b * Vector3(s * 1.62, 1.46, 0.78), _neon(cor, 3.2), false, gr)
		caixa(Vector3(3.4, 0.62, 1.9), em + b * Vector3(0, 3.22, -0.2), fundo, false, gr)
		caixa(Vector3(3.28, 0.05, 0.05), em + b * Vector3(0, 2.92, 0.78), _neon(cor, 3.2), false, gr)
		letras(d[5], em + b * Vector3(0, 3.24, 0.77), d[4], 0.40, _neon(cor, 3.4), 0.05, "LuckiestGuy")
		luz(em + b * Vector3(0, 2.6, 0.9), cor.lerp(Color.WHITE, 0.35), 2.4, 5.5)
		var bil: String = d[6]
		g.jogo.meta_batida.connect(_meta.bind(id, bil))
		interagir(em + b * Vector3(0, 1.15, 0.45), Vector3(0.9, 1.3, 0.7), "%s — JOGAR" % d[5], _sentar.bind(id))


func MODELOS_TAM(nome: String) -> Vector3:
	var c := cena(nome)
	if c == null:
		return Vector3(0.8, 1.8, 1.0)
	var n := c.instantiate() as Node3D
	var t := caixa_de(n).size
	n.free()
	return t


func _sentar(id: String) -> void:
	if not main.tem("ficha"):
		main.tocar("trancado", -10.0)
		main.legenda("INSIRA FICHA. Não tenho. Deve ter um guarda-volumes lá fora.")
		return
	main.tocar("ficha", -8.0)
	main.sentar(_gab[id])
	if not main.marcado("viu_maquinas"):
		main.marcar("viu_maquinas")
		main.falas([["Um copo de fichas e nenhuma fila. Esse prédio me conhece.", 3.0]])


func _meta(id: String, bilhete: String) -> void:
	main.tocar("bilhete", -5.0)
	if bilhete != "" and not main.feito(bilhete):
		main.ganhar(bilhete)
	match id:
		"comilao":
			main.pista("d10", "d8")
		"passo_certo":
			main.pista("d11", "k7")
		"encaixe":
			main.pista("d14", "g8")
	if main.feito("bilhetes_1") and main.feito("bilhetes_2") and main.feito("bilhetes_3") and not main.feito("cartoes_a"):
		main.legenda("Três tiras. O balcão de prêmios que me aguarde.", 3.0)
	_objetivo()


# ================================================================= d3: balcão de prêmios
func _balcao() -> void:
	var par := pbr("painted_plaster_wall", 2.4, Color("6a3f8c"))
	piso(28.1, -5, 46.15, 5, -0.005, liso(Color("0c0a12"), 0.95))
	var tacos: Array[Transform3D] = []
	for i in 5:
		for j in 3:
			tacos.append(Transform3D(Basis.IDENTITY, Vector3(30 + i * 4, -0.012, -4 + j * 4)))
	espalhar("arc_floor_checker", tacos, {"sombra": false})
	teto(28.1, -5, 46.14, 5, 5.0, liso(Color("171022"), 0.9))
	parede(Vector3(28, 0, -5), Vector3(46, 0, -5), 5.0, 0.3, par)
	parede(Vector3(46, 0, 5), Vector3(28, 0, 5), 5.0, 0.3, par)
	parede(Vector3(46, 0, -5), Vector3(46, 0, 5), 5.0, 0.3, par, [{"em": 3.0, "larg": 1.6, "alt": 2.4}])
	for i in 4:
		modelo("arc_prize_counter", Vector3(33.0 + i * 2.05, 0, 2.3), PI)
	for i in 3:
		modelo("arc_prize_wall", Vector3(33.4 + i * 3.1, 0, 4.62), PI)
	modelo("arc_cash_register", Vector3(38.9, 1.0, 2.35), PI, {"colide": ""})
	for p: Array in [["arc_plush_bear", Vector3(33.1, 1.0, 2.3), PI], ["arc_plush_dino", Vector3(35.2, 1.0, 2.3), 2.4], ["arc_prize_candyjar", Vector3(36.6, 1.0, 2.3), 0.0], ["arc_prize_boombox", Vector3(34.2, 1.0, 2.4), PI], ["arc_plush_alien", Vector3(40.1, 1.0, 2.2), 3.4]]:
		modelo(p[0], p[1], p[2], {"colide": ""})
	modelo("arc_prize_toyrack", Vector3(30.0, 0, 3.9), PI)
	modelo("arc_sticker_vendor", Vector3(30.2, 0, -4.6), 0.0)
	modelo("arc_gumball_rack", Vector3(31.8, 0, -4.6), 0.0)
	modelo("arc_ticket_eater", Vector3(42.6, 0, 2.2), PI)
	for x: float in [34.0, 39.5]:
		foco(Vector3(x, 4.8, 0.6), Vector3(x, 1.0, 3.0), AMBAR, 5.0, 8.0, 62.0, false)
	luz(Vector3(43.0, 3.6, -1.8), Color("ffc8e0"), 3.0, 8.0)
	luz(Vector3(31.5, 3.8, -1.0), CIANO, 1.8, 8.0)
	letras("TROQUE AQUI", Vector3(36.4, 4.25, 4.2), PI, 0.55, _neon(ROSA, 3.2), 0.06, "LuckiestGuy")
	# o meio maço pendurado
	var maco := Fita02Itens.visual("cartoes_a")
	maco.position = Vector3(37.7, 1.36, 2.25)
	maco.rotation = Vector3(0, PI, 0)
	add_child(maco)
	maco.visible = not main.feito("cartoes_a")
	placa("BRINDE: CARTÕES (½ MAÇO)   3 TIRAS", Vector3(37.7, 1.22, 1.99), PI, 0.075, Color("2a1c14"), "Oswald")
	caixa(Vector3(1.02, 0.13, 0.02), Vector3(37.7, 1.22, 2.0), liso(Color("f0e2b8"), 0.9), false)
	interagir(Vector3(42.6, 1.1, 1.85), Vector3(0.9, 1.7, 0.7), "COME-BILHETE — TROCAR", func() -> void:
		if main.feito("cartoes_a"):
			main.legenda("Já troquei. Ele continua mastigando.")
			return
		var falta := 0
		for i in 3:
			falta += 0 if main.tem("bilhetes_%d" % (i + 1)) else 1
		if falta > 0:
			main.tocar("trancado", -12.0)
			main.legenda("O brinde custa três tiras. Falta%s %d." % ["" if falta == 1 else "m", falta])
			return
		for i in 3:
			main.gastar("bilhetes_%d" % (i + 1))
		main.tocar("bilhete", -4.0, 0.8)
		maco.visible = false
		main.ganhar("cartoes_a")
		main.ganhar("pulseira")
		main.falas([["Metade de um maço de cartão furado. Era isso ou o dinossauro.", 3.0], ["E uma pulseira. De hospital. De criança.", 2.6], ["De BRINDE.", 1.8]])
		_objetivo())
	# portão dos espelhos: só paciente
	porta(Vector3(46, 0, -2), PI * 0.5, {"nome": "CASA DOS ESPELHOS", "larg": 1.6, "alt": 2.4, "tranca": "pulseira", "id": "porta_espelhos", "lisa": true, "mat": pbr("blue_metal_plate", 1.6, Color("c86a9a")), "aberta": main.marcado("porta_espelhos"), "aviso": "Leitor de pulseira. “Só paciente.” Eu, hein."})
	# a entrada é a boca dele
	modelo("f02_boca", Vector3(45.84, 0, -2), -PI * 0.5, {"bruto": true, "colide": ""})
	for k: float in [-1.0, 1.0]:
		bloqueio(Vector3(1.30, 3.2, 1.0), Vector3(45.2, 1.6, -2.0 + k * 1.44))
	modelo("f02_leitor_pulseira", Vector3(43.95, 0, -0.42), -PI * 0.5, {"bruto": true})
	placa("SÓ PACIENTE\nENCOSTE A PULSEIRA", Vector3(43.78, 0.90, -0.42), -PI * 0.5, 0.045, Color("e8e0d0"))
	luz(Vector3(45.2, 1.9, -2), Color("ff5a50"), 1.3, 3.2)
	foco(Vector3(42.0, 0.25, -4.3), Vector3(45.3, 3.4, -2.4), Color("ffc8a0"), 7.0, 8.0, 46.0, true)
	foco(Vector3(42.0, 0.25, 0.6), Vector3(45.3, 3.6, -1.8), Color("ff9ad0"), 5.0, 8.0, 46.0, true)
	letras("CASA DOS", Vector3(45.82, 3.72, 2.45), -PI * 0.5, 0.46, _neon(CIANO, 3.2), 0.05, "LuckiestGuy")
	letras("ESPELHOS", Vector3(45.82, 3.02, 2.45), -PI * 0.5, 0.60, _neon(CIANO, 3.2), 0.05, "LuckiestGuy")


# ================================================================= d8: casa dos espelhos
func _ler_mapa() -> Array:
	var f := FileAccess.open("res://data/fita02/comilao.json", FileAccess.READ)
	var l: Array = JSON.parse_string(f.get_as_text())["fases"][0]
	var r := []
	for i in l.size():
		var s := str(l[i])
		if i == 0 or i == 20:
			s[9] = " "                     # saídas: boliche ao norte, festa ao sul
		if i == 15:
			s[18] = " "                    # barraca
		r.append(s)
	return r


func celula(lin: int, col: int) -> Vector3:
	return Vector3(MX + (col + 0.5) * CEL, 0, MZ + (lin + 0.5) * CEL)


func _bloco(lin: int, col: int) -> bool:
	if lin < 0 or col < 0 or lin >= _mapa.size() or col >= 19:
		return false
	return _mapa[lin][col] == "#"


func _espelhos() -> void:
	var x1 := MX + 19 * CEL
	var z1 := MZ + 21 * CEL
	piso(46.0, MZ, x1 + 1.0, z1, -0.005, liso(Color("0c0a12"), 0.95))
	teto(46.0, MZ - 0.3, x1 + 1.0, z1 + 0.3, 8.0, liso(Color("08070c"), 0.95))
	var tacos: Array[Transform3D] = []
	for i in 10:
		for j in 11:
			tacos.append(Transform3D(Basis.IDENTITY, Vector3(48 + i * 4, 0.004, -19 + j * 4)))
	espalhar("arc_floor_checker", tacos, {"sombra": false, "tinta": Color(0.80, 0.78, 0.84)})
	# lona de circo por cima do labirinto
	var lona := [liso_duplo(Color("7a1c30"), 0.8), liso_duplo(Color("cdbf9c"), 0.8)]
	for i in 40:
		caixa(Vector3(1.0, 0.03, 41.8), Vector3(46.5 + i, 4.25 + 0.10 * (i % 2), 0), lona[i % 2], false)
	var alta := pbr("painted_concrete_02", 3.0, Color("161222"))
	parede(Vector3(46, ESP_H, MZ), Vector3(46, ESP_H, z1), 8.0 - ESP_H, 0.3, alta)
	parede(Vector3(x1 + 0.85, ESP_H, z1), Vector3(x1 + 0.85, ESP_H, MZ), 8.0 - ESP_H, 0.3, alta)
	parede(Vector3(46, ESP_H, MZ), Vector3(x1 + 1, ESP_H, MZ), 8.0 - ESP_H, 0.3, alta)
	parede(Vector3(x1 + 1, ESP_H, z1), Vector3(46, ESP_H, z1), 8.0 - ESP_H, 0.3, alta)
	# corredores de entrada e saída (entre a porta e o anel de espelhos)
	for z: float in [-3.0, -1.0]:
		caixa(Vector3(1.0, ESP_H, 0.12), Vector3(46.5, ESP_H * 0.5, z), alta)
		caixa(Vector3(1.0, ESP_H, 0.12), Vector3(x1 + 0.5, ESP_H * 0.5, z), alta)
	for z: float in [9.0, 11.0]:
		caixa(Vector3(1.0, ESP_H, 0.12), Vector3(x1 + 0.5, ESP_H * 0.5, z), alta)
	var nucleo := liso(Color("15121c"), 0.5)
	var ouro := _ouro_m
	for l in 21:
		for c in 19:
			if not _bloco(l, c):
				continue
			var p := celula(l, c)
			caixa(Vector3(CEL - 0.03, ESP_H, CEL - 0.03), p + Vector3(0, ESP_H * 0.5, 0), nucleo)
			for a: Vector2i in [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
				if not _bloco(l + a.y, c) or not _bloco(l, c + a.x):
					caixa(Vector3(0.07, ESP_H, 0.07), p + Vector3(a.x * (CEL * 0.5 - 0.015), ESP_H * 0.5, a.y * (CEL * 0.5 - 0.015)), ouro, false)
	# espelhos: faces vizinhas viram um vidro só (até 3 células)
	for lado in 4:
		var d: Vector2i = [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)][lado]      # (col, lin) para fora
		var yaw := [0.0, PI * 0.5, PI, -PI * 0.5][lado] as float
		var ao_longo_col := d.x == 0
		for u in (21 if ao_longo_col else 19):
			var ini := -1
			for v in (20 if ao_longo_col else 22):
				var l := u if ao_longo_col else v
				var c := v if ao_longo_col else u
				var face := _bloco(l, c) and not _bloco(l + d.y, c + d.x) and l + d.y >= 0 and l + d.y < 21 and c + d.x >= 0 and c + d.x < 19
				if face and ini < 0:
					ini = v
				if ini >= 0 and (not face or v - ini == 3):
					_vidro(u, ini, v - 1, ao_longo_col, d, yaw)
					ini = v if face else -1
	# cordão de lâmpadas e luz colorida nas encruzilhadas
	for l: int in [1, 7, 11, 19]:
		var fio := liso(Color("111111"))
		caixa(Vector3(34, 0.02, 0.02), Vector3(66, 3.42, celula(l, 9).z), fio, false)
		for i in 18:
			esfera(Vector3.ONE * 0.055, Vector3(49.5 + i * 1.95, 3.34, celula(l, 9).z), _neon([AMBAR, ROSA, CIANO][i % 3], 3.2), false)
	var luzes: Array[OmniLight3D] = []
	for q: Array in [[1, 1, ROSA], [1, 9, AMBAR], [1, 17, CIANO], [5, 6, ROXO], [5, 12, ROSA], [7, 1, CIANO], [7, 17, AMBAR], [9, 3, AMBAR], [9, 15, ROSA], [11, 9, CIANO], [13, 9, ROXO], [15, 4, ROSA], [15, 14, CIANO], [19, 1, AMBAR], [19, 9, ROXO], [19, 17, ROSA]]:
		luzes.append(luz(celula(q[0], q[1]) + Vector3(0, 2.75, 0), (q[2] as Color).lerp(Color.WHITE, 0.35), 3.0, 9.5))
	es.labirinto({"mapa": _mapa, "colunas": 19, "canto": Vector2(MX, MZ), "cel": CEL, "alt": ESP_H, "teto": 4.25, "luzes": luzes, "neon": [ROSA, AMBAR, CIANO],
		"mais": {"piso": load("res://assets_sourced/isberg_labs/ps2_arcade_pack/PS2_Arcade_Pack/textures/arcade/arc_vinyl_checker.png"), "piso_tinta": Color(0.80, 0.78, 0.84),
		"lona_a": Color("7a1c30"), "lona_b": Color("cdbf9c"), "ouro": Color("c8a058"), "ambiente": Vector3(0.30, 0.27, 0.38)}})
	# uma sonda por região, sempre num corredor (no meio de um bloco ela só veria preto)
	for q: Array in [[1, 4], [1, 14], [7, 4], [7, 14], [5, 9], [11, 9], [15, 4], [15, 14], [19, 5], [19, 13]]:
		if not _bloco(q[0], q[1]):
			sonda(celula(q[0], q[1]) + Vector3(0, 1.7, 0), Vector3(17, 5.2, 11), 1.0)
	# a casinha do meio: sala do operador
	porta(celula(8, 9) + Vector3(0, 0, -0.95), 0.0, {"nome": "SÓ FUNCIONÁRIO", "larg": 1.9, "alt": 2.3, "lisa": true, "mat": pbr("green_metal_rust", 1.6, Color("8a9a8a"))})
	caixa(Vector3(2.0, ESP_H - 2.3, 0.2), celula(8, 9) + Vector3(0, 2.3 + (ESP_H - 2.3) * 0.5, -0.95), nucleo)
	var q0 := celula(9, 8)
	cartaz("res://assets/fita02/ui/fli_ponto.jpg", q0 + Vector3(0.4, 1.45, 0.94), PI, 0.62)
	caixa(Vector3(0.5, 0.6, 0.22), q0 + Vector3(-0.5, 1.5, 0.88), pbr("green_metal_rust", 1.0))
	placa("08:00", q0 + Vector3(-0.5, 1.62, 0.76), PI, 0.12, Color("ff5a3a"), "VCR_OSD_MONO_1.001", 2.6)
	interagir(q0 + Vector3(0.1, 1.45, 0.8), Vector3(1.4, 1.0, 0.4), "CARTÃO DE PONTO — LER", func() -> void:
		await main.ler("Cartão de ponto", "", ["res://assets/fita02/ui/fli_ponto.jpg"], {"papel": "papel_velho"})
		main.falas([["Ele bate entrada todo dia.", 2.0], ["Saída, só no primeiro.", 2.4]])
		main.anotar("ponto_mascote", "Cartão de ponto na casa dos espelhos. Cargo: mascote. Nome: um risco. Quinze entradas, uma saída."))
	modelo("steel_frame_shelves_01", celula(9, 10) + Vector3(0.3, 0, 0.55), PI, {"alt": 1.9})
	placa("UNIFORME: DEVOLVER LIMPO", celula(9, 9) + Vector3(0.2, 1.9, 0.955), PI, 0.09, Color("d8cfb8"))
	luz(celula(9, 9) + Vector3(0, 2.6, 0), Color("dff0d8"), 2.4, 5.0)


func _vidro(u: int, ini: int, fim: int, ao_longo_col: bool, d: Vector2i, yaw: float) -> void:
	var a := celula(u, ini) if ao_longo_col else celula(ini, u)
	var b := celula(u, fim) if ao_longo_col else celula(fim, u)
	var larg := (fim - ini + 1) * CEL - 0.12
	var o := {}
	if (u * 7 + ini * 3) % 5 == 0:
		o["ondula"] = 0.022                # espelho de parque: estica
	var m := (a + b) * 0.5 + Vector3(d.x * (CEL * 0.5 + 0.004), ESP_H * 0.5, d.y * (CEL * 0.5 + 0.004))
	es.por(m, yaw, Vector2(larg, ESP_H - 0.12), o)
	# filete de neon no alto: a cor diz em que pedaço do labirinto ela está, e o reflexo o repete sem fim
	var cor := ROSA if m.z < -7.0 else (AMBAR if m.z < 7.0 else CIANO)
	caixa(Vector3(larg, 0.035, 0.035), Vector3(m.x, ESP_H - 0.05, m.z) + Vector3(d.x, 0, d.y) * 0.03, _neon(cor, 2.8), false, Vector3(0, yaw, 0))
	caixa(Vector3(larg, 0.07, 0.03), Vector3(m.x, 0.035, m.z) + Vector3(d.x, 0, d.y) * 0.02, _ouro_m, false, Vector3(0, yaw, 0))


# ================================================================= d4: boliche
func _boliche() -> void:
	var par := pbr("dark_paneled_wood", 2.2, Color("8a6a52"))
	var tac := pbr("wooden_floor_02", 2.4, Color("a8886a"), {"rug": 0.6})
	piso(46, -52, 90.2, -21.15, 0.0, tac)
	teto(46, -52, 90.2, -21.15, 6.0, pbr("ceiling_interior", 2.4, Color("6a6468")))
	parede(Vector3(46, 0, -52), Vector3(90, 0, -52), 6.0, 0.3, par)
	parede(Vector3(90, 0, -21.3), Vector3(46, 0, -21.3), 6.0, 0.3, par, [{"em": 90.0 - 66.0, "larg": 2.0, "alt": 2.6}])
	parede(Vector3(46, 0, -21.3), Vector3(46, 0, -52), 6.0, 0.3, par)
	parede(Vector3(90, 0, -52), Vector3(90, 0, -21.3), 6.0, 0.3, par, [{"em": 15.0, "larg": 2.6, "alt": 2.8}])
	# doze pistas
	var pista_m := pbr("wood_floor", 1.6, Color("d8b078"), {"rug": 0.28})
	var canal := liso(Color("2c2a2c"), 0.5)
	var ts: Array[Transform3D] = []
	for i in 12:
		var x := 49.0 + i * 2.15
		caixa(Vector3(1.06, 0.07, 19.0), Vector3(x, 0.035, -40.0), pista_m)
		for s: float in [-1.0, 1.0]:
			caixa(Vector3(0.24, 0.02, 19.0), Vector3(x + s * 0.66, 0.012, -40.0), canal, false)
			caixa(Vector3(0.28, 0.20, 19.0), Vector3(x + s * 0.93, 0.10, -40.0), par)
		placa(str(i + 1), Vector3(x, 2.35, -48.28), 0.0, 0.5, AMBAR, "AlfaSlabOne", 1.8)
		for k in 7:
			caixa(Vector3(0.05, 0.004, 0.22), Vector3(x + (k - 3) * 0.13, 0.073, -34.6 - absf(k - 3) * 0.16), liso(Color("4a2a18")), false)
		if i != 5:
			for p: Vector2 in PINOS:
				if i == 11 or (i * 7 + int(p.x * 10)) % 5 == 0:
					continue
				ts.append(Transform3D(Basis(Vector3.UP, i + p.x), Vector3(x + p.x, 0.07, -47.9 + p.y)))
		luz(Vector3(x, 1.7, -48.6), Color("ffe6c0"), 1.4, 3.6) if i % 2 == 1 else null
	espalhar("f02_pino", ts)
	caixa(Vector3(26.4, 2.9, 0.18), Vector3(60.8, 3.05 - 0.1 + 0.05, -48.42), liso(Color("20162c"), 0.5))
	for i in 12:
		for s: float in [-1.0, 1.0]:
			if i == 11 and s > 0.0:
				continue
			caixa(Vector3(0.12, 1.6, 3.4), Vector3(49.0 + i * 2.15 + s * 1.0, 0.8, -50.1), canal)
	_barra_neon(Vector3(47.7, 1.64, -48.3), Vector3(73.9, 1.64, -48.3), ROSA, 0.05)
	_barra_neon(Vector3(47.7, 4.4, -48.3), Vector3(73.9, 4.4, -48.3), CIANO, 0.05)
	letras("STRIKE", Vector3(60.8, 3.4, -48.3), 0.0, 1.0, _neon(ROSA, 3.0), 0.08, "Pacifico")
	# atrás dos pinos da pista 12: os degraus
	var conc := pbr("concrete_wall_008", 2.0)
	escada_reta(Vector3(74.6, 0, -50.6), -PI * 0.5, 1.4, 1.08, 1.8, conc, conc)
	caixa(Vector3(0.1, 2.4, 1.6), Vector3(77.6, 2.2, -50.6), liso(Color("040404")), false)
	parede(Vector3(76.55, 0, -49.4), Vector3(76.55, 0, -51.9), 3.9, 0.16, par, [{"em": 1.2, "larg": 1.3, "alt": 2.1, "base": 1.08}])
	parede(Vector3(79.2, 0, -49.4), Vector3(76.5, 0, -49.4), 3.9, 0.16, par)
	parede(Vector3(79.2, 0, -51.9), Vector3(79.2, 0, -49.4), 3.9, 0.16, par)
	caixa(Vector3(2.9, 0.12, 2.7), Vector3(77.85, 3.95, -50.65), par, false)
	guarda(Vector3(74.7, 0.05, -49.86), Vector3(76.4, 1.08, -49.86), liso(Color("8f8a80"), 0.35, 0.7))
	placa("MÁQUINAS DAS PISTAS", Vector3(76.44, 3.42, -50.6), -PI * 0.5, 0.13, Color("d8cfb8"))
	passagem("E4", Vector3(75.6, 1.3, -50.6), Vector3(1.6, 1.8, 1.4), "DEGRAUS ATRÁS DOS PINOS — SUBIR", Vector3(72.6, 0.12, -50.2), PI, Vector3(73.6, 2.2, -51.82), 0.0)
	luz(Vector3(74.2, 2.2, -50.0), Color("a8baff"), 2.0, 5.0)
	# retorno de bolas, bancos, placares
	var retorno := liso(Color("3a2348"), 0.3)
	for i in 6:
		var x := 50.07 + i * 4.3
		caixa(Vector3(0.62, 0.62, 2.0), Vector3(x, 0.31, -28.6), retorno)
		for k in 5:
			var b := modelo("f02_bola_boliche", Vector3(x + (0.13 if k % 2 == 0 else -0.13), 0.62, -29.3 + k * 0.30), k * 1.3, {"colide": "", "tinta": [Color("a02038"), Color("1f4f9a"), Color("20222a"), Color("2f7a4a"), Color("c8782a")][(i + k) % 5]})
			b.name = "bola"
		modelo("arc_bench", Vector3(x - 1.0, 0, -26.2), 0.0)
		modelo("arc_bench", Vector3(x + 1.0, 0, -26.2), 0.0)
		modelo("arc_snack_table", Vector3(x, 0, -24.4), 0.0) if i % 2 == 0 else null
	for i in 12:
		var x := 49.0 + i * 2.15
		caixa(Vector3(1.3, 0.75, 0.12), Vector3(x, 3.9, -31.0), liso(Color("101014"), 0.3), false)
		if i == 5:
			_placar = placa("PISTA 6\n—", Vector3(x, 3.9, -30.93), 0.0, 0.17, Color("9fe0ff"), "VCR_OSD_MONO_1.001", 2.6)
		else:
			placa("PISTA %d\n000" % (i + 1), Vector3(x, 3.9, -30.93), 0.0, 0.15, Color("4a6a7a"), "VCR_OSD_MONO_1.001", 0.7)
	# balcão dos sapatos
	var bal := pbr("dark_wood", 1.8)
	caixa(Vector3(0.7, 1.08, 6.0), Vector3(80.6, 0.54, -28.0), bal)
	var sap := [[] as Array[Transform3D], [] as Array[Transform3D], [] as Array[Transform3D]]
	for y in 4:
		caixa(Vector3(0.38, 0.03, 6.0), Vector3(89.6, 0.55 + y * 0.5, -28.0), bal, false)
		for z in 11:
			sap[(y + z) % 3].append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(89.52, 0.57 + y * 0.5, -30.7 + z * 0.54)))
	for k in 3:
		espalhar("f02_sapato", sap[k], {"tinta": [Color("b8483e"), Color("e8dcc0"), Color("3f5f90")][k]})
	placa("SAPATOS · DEIXE O SEU NOME", Vector3(89.8, 3.0, -28.0), -PI * 0.5, 0.34, AMBAR, "Oswald", 1.6)
	interagir(Vector3(80.4, 1.2, -28.0), Vector3(0.9, 0.9, 4.0), "SAPATOS ALUGADOS — OLHAR", func() -> void:
		main.falas([["Cada par tem um nome costurado. Os tamanhos vão até o 34.", 3.0], ["O da ponta está com o nome cortado. Número 39.", 2.6], ["Eu calço 39.", 1.8]])
		main.anotar("sapatos_boliche", "Boliche: sapatos de criança com nome costurado. Um par 39 sem nome."))
	for p: Array in [["arc_pooltable", Vector3(82.5, 0, -36.5), 0.0], ["arc_pooltable", Vector3(86.6, 0, -36.5), 0.2], ["arc_pool_rack", Vector3(84.5, 0.8, -51.8), 0.0], ["arc_snack_counter", Vector3(84.0, 0, -47.5), 0.0], ["arc_popcorn_machine", Vector3(81.4, 0, -51.2), 0.0], ["arc_slushie_machine", Vector3(86.9, 0, -51.2), 0.0], ["arc_jukebox_cd", Vector3(77.6, 0, -23.0), PI], ["arc_dartboard", Vector3(89.6, 0, -43.0), -PI * 0.5]]:
		modelo(p[0], p[1], p[2])
	for p: Array in [[Vector3(54, 4.6, -26), AMBAR], [Vector3(66, 4.6, -26), AMBAR], [Vector3(78, 4.6, -27), ROSA], [Vector3(85, 4.6, -38), CIANO], [Vector3(84, 4.4, -47), AMBAR], [Vector3(54, 4.8, -38), ROXO], [Vector3(66, 4.8, -38), ROXO]]:
		luz(p[0], (p[1] as Color).lerp(Color.WHITE, 0.3), 3.4, 14.0)
	# a outra metade do maço, no retorno da pista 6
	var x6 := 50.07 + 2 * 4.3
	var maco := Fita02Itens.visual("cartoes_b")
	maco.position = Vector3(x6, 0.86, -27.78)
	add_child(maco)
	pegar("cartoes_b", Vector3(x6, 0.86, -27.78), Vector3(0.6, 0.5, 0.5), maco, func() -> void:
		main.falas([["Vieram rolando com as bolas. O resto do maço.", 2.6]])
		if main.tem("cartoes_a") and not main.tem("cartao_13"):
			main.legenda("Dezesseis. Falta um. Eu vi um cartão desses numa mesa posta, na vila.", 4.0)
		_objetivo())
	_pista6()


## A pista 6 funciona: bola e pinos com física.
func _pista6() -> void:
	var x := 49.0 + 5 * 2.15
	for p: Vector2 in PINOS:
		var r := RigidBody3D.new()
		r.mass = 1.5
		r.position = Vector3(x + p.x, 0.075, -47.9 + p.y)
		r.set_meta("casa", r.position)
		r.angular_damp = 0.6
		var s := CollisionShape3D.new()
		var f := CylinderShape3D.new()
		f.radius = 0.05
		f.height = 0.36
		s.shape = f
		s.position.y = 0.19
		r.add_child(s)
		r.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
		r.center_of_mass = Vector3(0, 0.145, 0)
		var c := cena("f02_pino")
		if c != null:
			r.add_child(c.instantiate())
		add_child(r)
		r.sleeping = true
		_pinos.append(r)
	_bola = RigidBody3D.new()
	_bola.mass = 6.4
	_bola.continuous_cd = true
	_bola.position = Vector3(x, 0.4, -29.6)
	_bola.freeze = true
	var sb := CollisionShape3D.new()
	var e := SphereShape3D.new()
	e.radius = 0.108
	sb.shape = e
	_bola.add_child(sb)
	var cb := cena("f02_bola_boliche")
	if cb != null:
		var n := cb.instantiate() as Node3D
		n.position.y = -0.108
		_bola.add_child(n)
	_bola.visible = false
	add_child(_bola)
	interagir(Vector3(x, 0.9, -30.1), Vector3(1.5, 1.2, 0.9), "PISTA 6 — JOGAR A BOLA", func() -> void:
		var f: Vector3 = -main.player.camera.global_basis.z
		arremessar(Vector3(f.x, 0, minf(f.z, -0.4)).normalized()))


func arremessar(d: Vector3) -> void:
	if _bola.visible:
		return
	_jogada += 1
	_bola.visible = true
	_bola.freeze = false
	_bola.global_position = Vector3(49.0 + 5 * 2.15 + clampf(d.x, -0.2, 0.2), 0.22, -31.0)
	_bola.linear_velocity = d * 9.5
	_bola.angular_velocity = Vector3(-60.0, 0, 0)
	main.tocar("boliche_bola", -8.0)
	await main.esperar(1.75)
	main.tocar("boliche_pinos", -8.0) if absf(_bola.global_position.x - (49.0 + 5 * 2.15)) < 0.62 else main.tocar("inv_baque", -14.0)
	await main.esperar(2.6)
	if not is_inside_tree():
		return
	var n := 0
	for r in _pinos:
		if r.global_basis.y.y < 0.8 or r.global_position.distance_to(r.get_meta("casa")) > 0.35:
			n += 1
	_placar.text = "PISTA 6\n%s" % ("STRIKE" if n == 10 else "%d PINOS" % n)
	if n == 10:
		main.marcar("strike")
		main.falas([["STRIKE!", 1.6], ["Ninguém viu. Fita, você viu.", 2.2]])
	elif n == 0:
		main.legenda("Canaleta. Isso não foi pra fita.")
	await main.esperar(1.2)
	if not is_inside_tree():
		return
	_bola.visible = false
	_bola.freeze = true
	_bola.position = Vector3(49.0 + 5 * 2.15, 0.4, -29.6)
	for r in _pinos:
		r.linear_velocity = Vector3.ZERO
		r.angular_velocity = Vector3.ZERO
		r.global_transform = Transform3D(Basis.IDENTITY, r.get_meta("casa"))
		r.sleeping = true


# ================================================================= d9: bate-bate
func _batebate() -> void:
	var par := pbr("corrugated_iron", 2.4, Color("6a5a78"))
	piso(90, -49, 122.3, -25, 0.0, pbr("metal_plate_02", 2.0, Color("d0d2dc"), {"rug": 0.55, "metal": 0.35}))
	teto(90, -49, 122.3, -25, 7.0, liso(Color("0c0b12"), 0.9))
	parede(Vector3(90, 0, -49), Vector3(122, 0, -49), 7.0, 0.3, par)
	parede(Vector3(122, 0, -49), Vector3(122, 0, -25), 7.0, 0.3, par)
	parede(Vector3(122, 0, -25), Vector3(90, 0, -25), 7.0, 0.3, par)
	# grade energizada
	var fio := liso(Color("8a8c90"), 0.4, 0.8)
	for i in 14:
		caixa(Vector3(26, 0.02, 0.02), Vector3(108, 3.12, -47.0 + i * 1.55), fio, false)
	for i in 17:
		caixa(Vector3(0.02, 0.02, 20.4), Vector3(95.2 + i * 1.6, 3.12, -37.0), fio, false)
	var bor := liso(Color("191a1e"), 0.7)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(27, 0.42, 0.4), Vector3(108, 0.21, -37.0 + s * 10.6), bor)
	caixa(Vector3(0.4, 0.42, 21), Vector3(121.3, 0.21, -37), bor)
	for z: Array in [[-43.6, 8.0], [-30.4, 8.0]]:
		caixa(Vector3(0.4, 0.42, z[1]), Vector3(94.6, 0.21, z[0]), bor)
	letras("BATE-BATE", Vector3(108, 5.2, -48.8), 0.0, 1.2, _neon(AMBAR, 3.2), 0.1, "LuckiestGuy")
	var g := RandomNumberGenerator.new()
	g.seed = 9
	_carros_ok = main.marcado("bate_bate")
	for i in 14:
		var lado := -1.0 if i % 2 == 0 else 1.0
		var fim := Vector3(97.5 + floorf(i / 2.0) * 3.3, 0, -37.0 + lado * (4.2 + (i % 3) * 1.5))
		var ini := Vector3(g.randf_range(97, 118), 0, -37.0 + g.randf_range(-2.4, 2.4) + lado * 1.4)
		var c := modelo("f02_batebate_%d" % (1 + i % 6), fim if _carros_ok else ini, g.randf_range(-PI, PI), {"bruto": true, "colide": ""})
		_numero(c, "%03d" % (i + 1 if i < 8 else i + 2))
		c.set_meta("fim", fim)
		c.set_meta("yaw", (PI if lado > 0.0 else 0.0) + g.randf_range(-0.3, 0.3))
		if _carros_ok:
			c.rotation.y = c.get_meta("yaw")
		if i == 9:                                                     # de frente para o corredor: ela tem de passar na frente dele
			_carro_dele = c
			_por_motorista(c)
		_carros.append(c)
	_numero(modelo("f02_batebate_9", Vector3(119.0, 0, -37.0), -PI * 0.5, {"bruto": true, "colide": ""}), "009")
	bloqueio(Vector3(1.9, 1.0, 1.2), Vector3(119.0, 0.5, -37.0))
	for k: float in [-0.24, 0.24]:                                     # o único com farol aceso
		foco(Vector3(118.0, 0.5, -37.0 + k), Vector3(108.0, 0.0, -37.0 + k * 5.0), Color("ffe9b8"), 6.0, 15.0, 26.0, false)
	for i in 27:                                                       # zebra do para-choque da pista
		for k: float in [-1.0, 1.0]:
			caixa(Vector3(1.0, 0.09, 0.44), Vector3(95.0 + i, 0.46, -37.0 + k * 10.6), liso(Color("a83038") if i % 2 == 0 else Color("e6d8b8"), 0.4), false)
	for i in 21:
		caixa(Vector3(0.44, 0.09, 1.0), Vector3(121.3, 0.46, -47.0 + i), liso(Color("a83038") if i % 2 == 0 else Color("e6d8b8"), 0.4), false)
	for p: Array in [[Vector3(98, 5, -37), ROXO], [Vector3(108, 5, -30), CIANO], [Vector3(108, 5, -44), ROSA], [Vector3(118, 4.4, -37), AMBAR], [Vector3(99, 4.6, -45), CIANO], [Vector3(116, 4.6, -29), ROSA]]:
		luz(p[0], (p[1] as Color).lerp(Color.WHITE, 0.4), 5.4, 16.0)
	interagir(Vector3(119.0, 0.7, -37.0), Vector3(1.9, 1.0, 1.4), "CARRINHO 009 — OLHAR", func() -> void:
		if not main.marcado("carrinho_009"):
			main.marcar("carrinho_009")
			main.save.d["poses"] = mini(int(main.save.d["poses"]) + 8, Fita02Foto.POSES)
			main.foto.mostrar_poses(main.save.d["poses"])
			main.tocar("item_pega", -8.0)
			main.falas([["Tem um rolo de filme no banco. E um cinto afivelado, sem ninguém dentro.", 3.4], ["Os outros abriram caminho até aqui.", 2.4], ["Obrigada, 009.", 1.8]])
			main.anotar("carrinho_009", "Bate-bate: os carrinhos se afastaram sozinhos e deixaram um corredor até o 009. Cinto fechado, banco vazio.")
		else:
			main.legenda("O cinto do 009 continua fechado."))


## Número pintado no disco do capô, lido de frente.
## O Magrelo ao volante, imóvel. Vem dirigindo quando os carrinhos abrem caminho e some quando ela não está olhando.
func _por_motorista(c: Node3D) -> void:
	var pc := Fita02Andar.cena("cri_magrelo")
	if pc == null or main.marcado("motorista_saiu"):
		return
	_motorista = pc.instantiate() as Node3D
	c.add_child(_motorista)
	var an := _motorista.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if an != null and an.has_animation("volante"):
		an.get_animation("volante").loop_mode = Animation.LOOP_LINEAR
		an.play("volante")


func _ver_motorista() -> void:
	if _carro_dele == null or main.marcado("viu_vazio"):
		return
	var o := _carro_dele.global_position + Vector3(0, 1.35, 0)
	var cam: Camera3D = main.player.camera
	var d := cam.global_position.distance_to(o)
	var vendo := cam.is_position_in_frustum(o) and d < 26.0
	if _motorista == null:
		if vendo and d < 9.0:
			main.marcar("viu_vazio")
			main.falas([["O carrinho tá vazio.", 2.0], ["Ele não fez barulho nenhum pra levantar.", 2.8]])
	elif main.marcado("viu_motorista"):
		if main.marcado("carrinho_009") and not vendo:
			_motorista.queue_free()
			_motorista = null
			main.marcar("motorista_saiu")
	elif vendo and d < 10.0:
		main.marcar("viu_motorista")
		som3d("magrelo_2", o, -1.0, 26.0, false)
		main.falas([["Carlito?", 1.8], ["“Segura firme, que agora vem a parte boa.”", 3.2, "magrelo"], ["Falou isso olhando pra frente. Eu tô do lado.", 3.0]])
		main.anotar("motorista_d9", "Bate-bate: o homem branco e magro estava sentado num carrinho, com as duas mãos no volante. Chamei de Carlito. Ele falou com a voz do Carlito, mas não foi comigo.")


func _numero(c: Node3D, t: String) -> void:
	var l := placa(t, Vector3.ZERO, 0.0, 0.13, Color("22242a"), "AlfaSlabOne")
	l.reparent(c, false)
	l.transform = Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), Vector3(0, 0.679, 0.50))


func _abrir_carros() -> void:
	_carros_ok = true
	main.marcar("bate_bate")
	main.tocar("disjuntor", -8.0)
	main.legenda("Ligou sozinho.", 2.0)
	await main.esperar(0.7)
	som3d("bate_bate", Vector3(108, 1.0, -37), -4.0, 26.0, false)
	for c in _carros:
		var tw := create_tween().set_parallel()
		var d := randf_range(2.0, 3.4)
		tw.tween_property(c, "position", c.get_meta("fim"), d).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(c, "rotation:y", c.get_meta("yaw"), d).set_trans(Tween.TRANS_CUBIC)


# ================================================================= d6: salão de festas
func _festa() -> void:
	var par := pbr("gingham_check", 1.6, Color("e0a8b8"))
	piso(54, 21.0, 78, 39.6, 0.0, pbr("herringbone_parquet", 2.0, Color("c8a888"), {"rug": 0.7}))
	teto(54, 21.0, 78, 39.6, 5.0, pbr("ceiling_interior", 2.0, Color("b8a8b0")))
	parede(Vector3(54, 0, 21.3), Vector3(78, 0, 21.3), 5.0, 0.3, par, [{"em": 12.0, "larg": 2.0, "alt": 2.6}])
	parede(Vector3(78, 0, 21.3), Vector3(78, 0, 39.6), 5.0, 0.3, par)
	parede(Vector3(78, 0, 39.6), Vector3(54, 0, 39.6), 5.0, 0.3, par)
	parede(Vector3(54, 0, 39.6), Vector3(54, 0, 21.3), 5.0, 0.3, par)
	for i in 4:
		modelo("arc_party_table", Vector3(58.0 + i * 5.2, 0, 31.0), 0.0 if i % 2 == 0 else PI)
	var toalha := pbr("cotton_jersey", 1.2, Color("f2e8d8"))
	caixa(Vector3(3.0, 0.8, 1.2), Vector3(66, 0.4, 37.4), toalha)
	for p: Array in [["strawberry_chocolate_cake", Vector3(66, 0.8, 37.3), 0.42], ["carrot_cake", Vector3(65.0, 0.8, 37.4), 0.16]]:
		modelo(p[0], p[1], 0.0, {"alt": p[2] * 0.5, "colide": ""})
	for i in 9:
		cilindro(0.012, 0.11, Vector3(66 + cos(i * TAU / 9) * 0.34, 1.05, 37.3 + sin(i * TAU / 9) * 0.34), liso([ROSA, CIANO, AMBAR][i % 3].lightened(0.2), 0.5), false)
		esfera(Vector3(0.012, 0.026, 0.012), Vector3(66 + cos(i * TAU / 9) * 0.34, 1.13, 37.3 + sin(i * TAU / 9) * 0.34), _neon(Color("ffb050"), 6.0))
	luz(Vector3(66, 1.6, 37.0), Color("ffb060"), 1.5, 5.0)
	var g := RandomNumberGenerator.new()
	g.seed = 12
	for i in 34:
		var p := Vector3(g.randf_range(55, 77), g.randf_range(4.2, 4.8), g.randf_range(23, 39))
		esfera(Vector3(0.15, 0.19, 0.15), p, liso([Color("c8383e"), Color("2f6ab8"), Color("e0b03a"), Color("3a9a58")][i % 4], 0.22))
		caixa(Vector3(0.006, 0.9, 0.006), p - Vector3(0, 0.62, 0), liso(Color("d8d0c0")), false)
	for i in 16:      # chapeuzinhos
		cilindro(0.075, 0.19, Vector3(56.6 + i * 1.28 + (i % 3) * 0.1, 0.86, 30.8 + (i % 2) * 0.5), liso([ROSA.darkened(0.2), CIANO.darkened(0.3), AMBAR.darkened(0.1)][i % 3], 0.6), false, Vector3(0, 0, 0.0 if i % 4 else 1.5), 0.004)
	letras("PARABÉNS", Vector3(66, 3.7, 39.4), PI, 0.8, liso(Color("d8a23a"), 0.35, 0.6), 0.04, "Pacifico")
	for i in 22:
		caixa(Vector3(0.34, 0.24, 0.01), Vector3(55.0 + i * 1.05, 4.15 - 0.28 * sin(PI * fmod(i, 5.5) / 5.5), 38.9), liso([Color("c8383e"), Color("e0b03a"), Color("2f6ab8")][i % 3], 0.8), false, Vector3(0, 0, PI * 0.25))
	cartaz("res://assets/fita02/ui/fli_convidados.jpg", Vector3(54.18, 1.65, 28.0), PI * 0.5, 1.0)
	interagir(Vector3(54.3, 1.65, 28.0), Vector3(0.4, 1.2, 1.0), "LISTA DE CONVIDADOS — LER", func() -> void:
		await main.ler("Lista de convidados", "", ["res://assets/fita02/ui/fli_convidados.jpg"], {"papel": "papel_branco"})
		main.falas([["Doze convidados. Um veio.", 2.4], ["Zero zero nove. O da minha pulseira.", 2.6]])
		main.anotar("convidados", "Festa: doze pacientes convidados. Só o 009 veio. “Sobrou bolo.”"))
	# canto de descanso de quem veste a fantasia: a escala, o banquinho, a água e o cabide sem nada
	cartaz("res://assets/fita02/ui/fli_escala.jpg", Vector3(77.82, 1.72, 28.6), -PI * 0.5, 0.86)
	luz(Vector3(76.6, 2.7, 28.6), Color("ffe2b8"), 1.6, 3.6)
	modelo("wooden_stool_01", Vector3(77.2, 0, 30.2), 0.4)
	caixa(Vector3(0.03, 0.11, 0.9), Vector3(77.83, 1.78, 27.2), pbr("dark_wood", 0.8, Color("a88058")), false)
	for i in 4:
		cilindro(0.012, 0.09, Vector3(77.78, 1.77, 26.9 + i * 0.2), liso(Color("b9a878"), 0.35, 0.7), false, Vector3(0, 0, PI * 0.5 + 0.35))
	tubo(PackedVector3Array([Vector3(77.76, 1.76, 27.1), Vector3(77.76, 1.69, 27.1), Vector3(77.76, 1.60, 26.88), Vector3(77.76, 1.585, 27.1), Vector3(77.76, 1.60, 27.32), Vector3(77.76, 1.69, 27.1)]), 0.007, liso(Color("a8a8a0"), 0.35, 0.7), false, false, 6)
	for i in 4:
		modelo("plastic_bottle_gallon", Vector3(77.45 - (i % 2) * 0.24, 0, 30.9 + i * 0.21), i * 1.3, {"colide": ""})
	interagir(Vector3(77.7, 1.65, 28.6), Vector3(0.4, 1.1, 1.3), "ESCALA DA FANTASIA — LER", func() -> void:
		await main.ler("Revezamento da fantasia", "", ["res://assets/fita02/ui/fli_escala.jpg"], {"papel": "papel_branco"})
		main.falas([["Nilza, um dia. Beto, um dia. Nando, todos os outros.", 3.4], ["No dia quinze ele parou de escrever o nome.", 2.8]])
		main.anotar("escala_d6", "Salão de festas: a escala de quem veste a fantasia do Mascote. Eram três pessoas. Do dia 3 em diante é sempre a mesma, e o nome vai encurtando até virar “eu”."))
	interagir(Vector3(66, 1.0, 36.9), Vector3(1.6, 0.7, 0.6), "BOLO — PROVAR", func() -> void: main.falas([["Plástico.", 1.4], ["As velas estão acesas e o bolo é de plástico.", 2.4]]))
	for p: Array in [[Vector3(60, 3.9, 30), AMBAR], [Vector3(72, 3.9, 30), ROSA]]:
		luz(p[0], (p[1] as Color).lerp(Color.WHITE, 0.3), 2.8, 11.0)


# ================================================================= d7: a barraca na piscina de bolinhas
func _barraca3() -> void:
	var par := pbr("painted_plaster_wall", 2.2, Color("6ab0c8"))
	piso(86.0, 8, 104, 22, 0.0, pbr("rubber_tiles", 1.6, Color("5a8a9a")))
	teto(86.0, 8, 104, 22, 6.0, pbr("ceiling_interior", 2.0, Color("8aa0a8")))
	parede(Vector3(86, 0, 22), Vector3(86, 0, 8), 6.0, 0.3, par, [{"em": 12.0, "larg": 2.0, "alt": 2.6}])
	parede(Vector3(104, 0, 8), Vector3(104, 0, 22), 6.0, 0.3, par)
	parede(Vector3(104, 0, 22), Vector3(86, 0, 22), 6.0, 0.3, par)
	parede(Vector3(86, 0, 8), Vector3(104, 0, 8), 6.0, 0.3, par)
	var esp := liso(Color("e0a83a"), 0.7)
	for a: Array in [[Vector3(95.8, 0.3, 21.2), Vector3(15.2, 0.6, 0.5)], [Vector3(95.8, 0.3, 8.8), Vector3(15.2, 0.6, 0.5)], [Vector3(103.2, 0.3, 15), Vector3(0.5, 0.6, 12)], [Vector3(88.4, 0.3, 18.6), Vector3(0.5, 0.6, 5.0)]]:
		caixa(a[1], a[0], esp)
	# bolinhas: raso no caminho, monte nos cantos
	var g := RandomNumberGenerator.new()
	g.seed = 7
	var sm := SphereMesh.new()
	sm.radius = 0.042
	sm.height = 0.084
	sm.radial_segments = 10
	sm.rings = 6
	for k in 4:
		var m := sm.duplicate() as SphereMesh
		m.material = liso([Color("d8383e"), Color("2f72c8"), Color("f0c03a"), Color("3aa85a")][k], 0.32)
		var lista: Array[Transform3D] = []
		for i in 1700:
			var p := Vector3(g.randf_range(88.8, 102.9), 0, g.randf_range(9.2, 20.9))
			var dc := Vector2(p.x - 96.6, p.z - 14.8).length()
			if dc < 2.0 or (p.x < 95.6 and absf(p.z - 11.2 - (p.x - 88.0) * 0.42) < 0.8):
				continue
			p.y = 0.04 + g.randf() * 0.34 * clampf((dc - 2.2) / 3.0, 0.0, 1.0)
			lista.append(Transform3D(Basis.IDENTITY, p))
		repetir(m, lista)
	barraca(Vector3(97.0, 0.0, 15.4), -PI * 0.62)
	tubo(PackedVector3Array([Vector3(102.6, 3.6, 19.8), Vector3(100.4, 2.9, 20.0), Vector3(98.6, 1.5, 19.6), Vector3(97.4, 0.55, 19.2)]), 0.45, liso_duplo(Color("d8483a"), 0.3), false, true, 18)
	luz(Vector3(92.0, 4.4, 15.0), Color("bfe4ff"), 1.3, 9.0)
	luz(Vector3(101.0, 4.4, 11.0), AMBAR, 1.0, 7.0)
	placa("CAPACIDADE: 12 PACIENTES", Vector3(95.0, 3.0, 8.18), 0.0, 0.3, Color("f2ead8"))


# ================================================================= d5: a leitora de cartões
func _cabine() -> void:
	var par := pbr("blue_metal_plate", 2.4, Color("6a7484"))
	piso(86.0, -7, 104.3, 7, 0.0, pbr("metal_plate", 2.0, Color("8a8e98"), {"rug": 0.7}))
	teto(86.0, -7, 104.3, 7, 7.0, pbr("box_profile_metal_sheet", 2.0, Color("4a4e58")))
	parede(Vector3(86, 0, 7), Vector3(86, 0, -7), 7.0, 0.3, par, [{"em": 9.0, "larg": 2.0, "alt": 2.6}])
	parede(Vector3(86, 0, -7), Vector3(104, 0, -7), 7.0, 0.3, par)
	parede(Vector3(104, 0, 7), Vector3(86, 0, 7), 7.0, 0.3, par)
	parede(Vector3(104, 0, -7), Vector3(104, 0, 7), 7.0, 0.3, par, [{"em": 7.0, "larg": 2.4, "alt": 2.6}])
	# o simulador, em cima dos seis pistões
	var c := Vector3(95.4, 0, -3.6)
	modelo("f02_simulador", c, 0.0, {"bruto": true, "colide": ""})
	bloqueio(Vector3(3.7, 0.6, 2.5), c + Vector3(0, 0.3, 0))
	bloqueio(Vector3(4.5, 2.9, 2.7), c + Vector3(0, 2.85, 0))
	bloqueio(Vector3(1.0, 2.2, 1.4), c + Vector3(-1.2, 1.1, 1.9))
	placa("SIMULADOR DE VIAGEM", c + Vector3(0.62, 2.46, 1.372), 0.0, 0.16, Color("2a3450"), "Oswald")
	foco(Vector3(97.0, 6.7, 3.6), c + Vector3(0.2, 2.9, 0.8), Color("e4ecff"), 13.0, 12.0, 44.0, true)
	foco(Vector3(91.6, 0.2, 1.2), c + Vector3(-1.4, 3.0, 0.4), Color("ff7ac0"), 5.0, 9.0, 50.0, true)
	foco(Vector3(99.6, 0.2, 1.2), c + Vector3(1.6, 3.0, 0.4), Color("6ad8ff"), 5.0, 9.0, 50.0, true)
	interagir(c + Vector3(-1.2, 1.3, 2.75), Vector3(1.0, 1.7, 0.7), "ESCOTILHA — CHAMAR", _escotilha)
	for q: Array in [[Vector3(86.25, 3.9, -6.78), Vector3(103.7, 3.9, -6.78), CIANO], [Vector3(86.25, 0.12, -6.78), Vector3(103.7, 0.12, -6.78), ROXO], [Vector3(86.25, 3.9, 6.78), Vector3(103.7, 3.9, 6.78), CIANO], [Vector3(86.25, 0.12, 6.78), Vector3(103.7, 0.12, 6.78), ROXO]]:
		_barra_neon(q[0], q[1], q[2], 0.05, 2.6)
	for x: float in [89.0, 95.0, 101.0]:
		luz(Vector3(x, 3.4, -5.9), CIANO, 1.5, 6.5)
		luz(Vector3(x, 0.7, -5.9), ROXO, 1.3, 5.0)
		luz(Vector3(x, 3.4, 5.9), CIANO, 1.1, 6.0)
	# a leitora
	var m := Vector3(95.4, 0, 1.6)
	modelo("f02_leitora", m, 0.0, {"bruto": true, "colide": ""})
	bloqueio(Vector3(2.24, 2.5, 0.95), m + Vector3(0, 1.25, 0))
	_tela_rota = placa("ROTA: ____\nINSIRA CARTÕES", m + Vector3(-0.28, 1.72, -0.136), 0.0, 0.10, Color("8ff0b0"), "VCR_OSD_MONO_1.001", 2.4)
	modelo("f02_cartoes", m + Vector3(0.66, 1.33, -0.03), 0.4, {"colide": ""}) if main.marcado("rota") else null
	luz(m + Vector3(0, 2.3, 0.8), Color("9ff0c0"), 1.1, 5.0)
	luz(Vector3(95, 5.4, 1.5), Color("cfe0ff"), 2.6, 13.0)
	luz(Vector3(101.5, 3.4, 3.0), Color("ff9ac8"), 2.4, 8.0)
	interagir(m + Vector3(0, 1.25, 0.2), Vector3(2.2, 1.0, 0.9), "LEITORA DE CARTÕES — USAR", _usar_leitora)
	porta(Vector3(104, 0, 0), PI * 0.5, {"nome": "CARROSSEL", "larg": 2.4, "alt": 2.6, "lisa": true, "id": "porta_carrossel", "tranca": func() -> bool: return main.marcado("rota"), "aberta": main.marcado("porta_carrossel"), "mat": pbr("blue_metal_plate", 1.8, Color("d8a24a")), "aviso": "“AGUARDANDO ROTA.” A leitora manda na porta."})
	letras("CARROSSEL", Vector3(103.82, 3.4, 0), -PI * 0.5, 0.6, _neon(AMBAR, 3.0), 0.05, "LuckiestGuy")


func _escotilha() -> void:
	if main.marcado("escotilha"):
		main.legenda("Não. Uma vez chega.")
		return
	main.marcar("escotilha")
	main.tocar("trancado", -8.0, 0.8)
	main.legenda("Tem alguém?", 1.6)
	await main.esperar(2.4)
	som3d("batida_casco", Vector3(94.2, 2.6, -2.6), 2.0, 18.0, false)
	await main.esperar(3.0)
	main.legenda("Tem alguém.", 2.2)
	main.anotar("escotilha", "Simulador de viagem: bati na escotilha. Bateram de volta, três vezes.")


## Os cartões são imagens grandes: abrir as dezessete no clique da leitora travava 180 ms. Elas carregam em segundo plano
## quando ela entra na cabine.
func _na_sala(id: String) -> void:
	if id == "d5" and _cartoes.is_empty() and not _cartoes_pedidos and not main.marcado("rota"):
		_cartoes_pedidos = true
		for i in 17:
			ResourceLoader.load_threaded_request(Fita02Cartoes.PASTA % (i + 1))


func _buscar_cartoes() -> void:
	if _cartoes_pedidos:
		_cartoes_pedidos = false
		for i in 17:
			_cartoes.append(ResourceLoader.load_threaded_get(Fita02Cartoes.PASTA % (i + 1)))


func _exit_tree() -> void:
	_buscar_cartoes()                  # pedido que ninguém busca fica preso na memória
	_cartoes.clear()


func _usar_leitora() -> void:
	if main.marcado("rota"):
		main.legenda("Rota lida. A porta do carrossel abriu.")
		return
	var tem_a: bool = main.tem("cartoes_a")
	var tem_b: bool = main.tem("cartoes_b")
	if not (tem_a and tem_b):
		main.tocar("trancado", -10.0)
		main.legenda("Ela quer dezessete cartões. Eu tenho %s." % ("metade" if tem_a or tem_b else "duas mãos e nenhum cartão"))
		return
	if not main.tem("cartao_13"):
		main.tocar("trancado", -10.0)
		main.legenda("Do 1 ao 17, falta o 13. Eu vi um cartão desses na mesa da casa 13, lá na vila.", 4.0)
		return
	_buscar_cartoes()
	var c := Fita02Cartoes.new()
	c.main = main
	var v: Variant = await main.janela(c)
	if v != true and not main.robo:
		return
	for i: String in ["cartoes_a", "cartoes_b", "cartao_13"]:
		main.gastar(i)
	main.marcar("rota")
	_cartoes.clear()
	main.diario("505")
	_tela_rota.text = "ROTA ACEITA\nCARROSSEL"
	main.tocar("lock_accept", -8.0)
	main.falas([["Engoliu os dezessete e não devolveu nenhum.", 2.4], ["ROTA: CARROSSEL. MEIA VOLTA.", 2.4], ["Meia volta eu dou desde que nasci.", 2.2]])
	_objetivo()


# ================================================================= d16: carrossel
func _carrossel() -> void:
	var par := pbr("dark_paneled_wood", 2.6, Color("6a3a44"))
	piso(104.0, -16, 137.3, 16, 0.0, pbr("wooden_floor_02", 2.4, Color("7a5a4a"), {"rug": 0.6}))
	teto(104.0, -16, 137.3, 16, 14.0, liso(Color("0a0810"), 0.95))
	parede(Vector3(104, 0, -16), Vector3(137, 0, -16), 14.0, 0.3, par)
	parede(Vector3(137, 0, -16), Vector3(137, 0, 16), 14.0, 0.3, par)
	parede(Vector3(137, 0, 16), Vector3(104, 0, 16), 14.0, 0.3, par)
	parede(Vector3(104, 2.6, -16), Vector3(104, 2.6, 16), 11.4, 0.3, par)
	for z: Array in [[-9.1, 13.8], [9.1, 13.8]]:
		parede(Vector3(104, 0, z[0] - z[1] * 0.5 + (0.0 if z[0] > 0.0 else 1.0) * 0.0), Vector3(104, 0, z[0] + z[1] * 0.5), 2.6, 0.3, par)
	for i in 40:
		var a := TAU * i / 40
		esfera(Vector3.ONE * 0.05, CAR + Vector3(cos(a) * 14.4, 12.6 + 0.5 * sin(a * 5.0), sin(a) * 14.4), _neon([AMBAR, ROSA][i % 2], 2.6), false)
	# coluna fixa com a porta
	var esmalte := liso(Color("e8dcc0"), 0.3)
	var ouro := liso(Color("c89a40"), 0.28, 0.75)
	for i in 8:
		if i == 4:
			continue                       # a oeste fica a porta
		var a := TAU * i / 8
		caixa(Vector3(0.14, 11.0, 1.22), CAR + Vector3(cos(a) * 1.45, 5.5, sin(a) * 1.45), esmalte, true, Vector3(0, -a, 0))
		var fora := Vector3(cos(a), 0, sin(a))
		modelo("f02_moldura_carr", CAR + fora * 1.525 + Vector3(0, 2.06, 0), PI * 0.5 - a, {"bruto": true, "colide": "", "sombra": false})
		quadro("fli_painel_%d.jpg" % (1 + (i + 3) % 8), CAR + fora * 1.538 + Vector3(0, 2.06, 0), PI * 0.5 - a, Vector2(0.94, 1.52), {"brilho": 0.10})
		caixa(Vector3(0.05, 1.7, 0.86), CAR + fora * 1.50 + Vector3(0, 4.0, 0), liso(Color("8a2a3a"), 0.4), false, Vector3(0, -a, 0))
	caixa(Vector3(0.14, 8.4, 1.22), CAR + Vector3(-1.45, 6.8, 0), esmalte, true)
	for i in 8:
		var a := TAU * (i + 0.5) / 8
		cilindro(0.07, 11.0, CAR + Vector3(cos(a) * 1.58, 5.5, sin(a) * 1.58), ouro, false)
	# base fixa (colisão) e o que gira (visual)
	cilindro(9.95, 0.27, CAR + Vector3(0, 0.135, 0), liso(Color("5a2438"), 0.45), false, Vector3.ZERO, 9.3, "", 64)
	var rampa := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for i in 40:
		var a := TAU * i / 40
		pts.append(Vector3(cos(a) * 10.0, 0.0, sin(a) * 10.0))
		pts.append(Vector3(cos(a) * 9.25, 0.28, sin(a) * 9.25))
	rampa.points = pts
	solido(rampa, Transform3D(Basis.IDENTITY, CAR))
	_gira = Node3D.new()
	_gira.position = CAR
	add_child(_gira)
	var gm := func(mesh: Mesh, t: Transform3D, m: Material) -> void:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.transform = t
		mi.material_override = m
		_gira.add_child(mi)
	var disco := CylinderMesh.new()
	disco.top_radius = 9.2
	disco.bottom_radius = 9.2
	disco.height = 0.06
	disco.radial_segments = 64
	gm.call(disco, Transform3D(Basis.IDENTITY, Vector3(0, 0.25, 0)), pbr("herringbone_parquet", 1.8, Color("c89a70"), {"rug": 0.5}))
	var aro := TorusMesh.new()
	for q: Array in [[9.0, 9.35, 0.30], [8.7, 9.1, 5.1], [9.3, 9.9, 9.3]]:
		var tm := aro.duplicate() as TorusMesh
		tm.inner_radius = q[0]
		tm.outer_radius = q[1]
		tm.rings = 72
		gm.call(tm, Transform3D(Basis.IDENTITY, Vector3(0, q[2], 0)), ouro)
	var d2 := CylinderMesh.new()
	d2.top_radius = 8.9
	d2.bottom_radius = 8.9
	d2.height = 0.24
	d2.radial_segments = 64
	gm.call(d2, Transform3D(Basis.IDENTITY, Vector3(0, 4.95, 0)), pbr("wood_floor", 2.0, Color("e0c8a0")))
	# teto de lona em gomos
	for i in 24:
		var a0 := TAU * i / 24
		var a1 := TAU * (i + 1) / 24
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var topo := Vector3(0, 12.0, 0)
		var b0 := Vector3(cos(a0) * 9.6, 9.3, sin(a0) * 9.6)
		var b1 := Vector3(cos(a1) * 9.6, 9.3, sin(a1) * 9.6)
		var c0 := b0 + Vector3(0, -0.9, 0)
		var c1 := b1 + Vector3(0, -0.9, 0)
		for t: Array in [[topo, b1, b0], [b0, b1, c1], [b0, c1, c0]]:
			for v: Vector3 in t:
				st.add_vertex(v)
		st.generate_normals()
		gm.call(st.commit(), Transform3D.IDENTITY, liso_duplo(Color("a8283a") if i % 2 == 0 else Color("efe2c4"), 0.6))
	var lamp := SphereMesh.new()
	lamp.radius = 0.075
	lamp.height = 0.15
	lamp.radial_segments = 10
	lamp.rings = 6
	for i in 72:
		var a := TAU * i / 72
		gm.call(lamp, Transform3D(Basis.IDENTITY, Vector3(cos(a) * 9.7, 8.4, sin(a) * 9.7)), _neon(AMBAR, 3.2))
		if i % 2 == 0:
			gm.call(lamp, Transform3D(Basis.IDENTITY, Vector3(cos(a) * 9.1, 4.8, sin(a) * 9.1)), _neon(AMBAR, 3.0))
	var varao := CylinderMesh.new()
	varao.top_radius = 0.028
	varao.bottom_radius = 0.028
	varao.height = 4.6
	varao.radial_segments = 10
	# cavalos: 12 fora, 8 dentro, 12 em cima
	var roda := [[7.7, 12, 0.28, 4.6], [5.0, 8, 0.28, 4.6], [6.9, 12, 5.07, 4.2]]
	var k := 0
	for q: Array in roda:
		for i: int in q[1]:
			var a := TAU * i / int(q[1]) + (0.0 if q[2] < 1.0 else 0.26)
			var sobe := 0.22 + 0.30 * absf(sin(i * 1.9 + q[0]))
			var p := Vector3(cos(a) * float(q[0]), float(q[2]) + sobe - 0.32, sin(a) * float(q[0]))
			var cv := cena("f02_cavalo_%d" % (1 + k % 3))
			if cv != null:
				var n := cv.instantiate() as Node3D
				n.position = p
				n.rotation.y = -a + PI                  # de frente para o sentido do giro
				_gira.add_child(n)
				if q[2] < 1.0 and q[1] == 12:
					_cavalos.append(n)
			gm.call(varao, Transform3D(Basis.IDENTITY, Vector3(p.x, float(q[2]) + 2.3, p.z)), ouro)
			k += 1
	for i in 12:      # colisão dos cavalos parados (o carrossel para sempre em simetria)
		var a := TAU * i / 12
		bloqueio(Vector3(0.45, 1.9, 1.3), CAR + Vector3(cos(a) * 7.7, 1.2, sin(a) * 7.7), Vector3(0, -a, 0))
		if i < 8:
			var b := TAU * i / 8
			bloqueio(Vector3(0.45, 1.9, 1.3), CAR + Vector3(cos(b) * 5.0, 1.2, sin(b) * 5.0), Vector3(0, -b, 0))
	for i in 6:
		var a := TAU * i / 6
		var l := luz(CAR + Vector3(cos(a) * 6.4, 3.9, sin(a) * 6.4), Color("ffd9a0"), 0.8, 8.0)
		l.light_specular = 0.12                                       # o teto encerado não pode virar bola de luz
		_luz_car.append(l)
	luz(CAR + Vector3(0, 10.5, 0), Color("ffd8a0"), 2.6, 20.0)
	luz(CAR + Vector3(-12.5, 5.0, 0), Color("ffc0dc"), 2.6, 13.0)
	# grade de fila em volta, aberta para a porta
	var ferro := liso(Color("b8923e"), 0.35, 0.6)
	for i in 14:
		var g0 := PI + 0.52 + (TAU - 1.04) * i / 14.0
		var g1 := PI + 0.52 + (TAU - 1.04) * (i + 1) / 14.0
		guarda(CAR + Vector3(cos(g0), 0, sin(g0)) * 11.6, CAR + Vector3(cos(g1), 0, sin(g1)) * 11.6, ferro)
	modelo("arc_change_booth", Vector3(108.4, 0, -9.0), PI * 0.5 - 0.5)
	for i in 20:                                                       # ribalta: a grade e o piso aparecem sem acender o galpão
		var a := PI + 0.52 + (TAU - 1.04) * (i + 0.5) / 20.0
		esfera(Vector3.ONE * 0.05, CAR + Vector3(cos(a) * 11.6, 1.13, sin(a) * 11.6), _neon([AMBAR, ROSA][i % 2], 2.8), false)
	for i in 5:
		var a := PI + 1.0 + (TAU - 2.0) * i / 4.0
		luz(CAR + Vector3(cos(a) * 13.4, 2.6, sin(a) * 13.4), ROSA if i % 2 == 0 else ROXO, 2.4, 9.0)
	interagir(CAR + Vector3(cos(TAU * 3 / 8.0), 0, sin(TAU * 3 / 8.0)) * 1.75 + Vector3(0, 1.9, 0), Vector3(0.9, 1.6, 0.9), "PAINEL RASPADO — OLHAR", func() -> void:
		main.falas([["Neste rasparam a tinta. Sobrou o céu e a grama.", 2.8], ["Alguém não quis que eu visse o fim.", 2.6]])
		main.anotar("painel_raspado", "Carrossel: sete pinturas na coluna. A última é um campo, e o que ficava no meio foi raspado."))
	interagir(CAR + Vector3(cos(TAU * 5 / 8.0), 0, sin(TAU * 5 / 8.0)) * 1.75 + Vector3(0, 1.9, 0), Vector3(0.9, 1.6, 0.9), "PINTURAS — OLHAR", func() -> void:
		main.falas([["O parquinho. A vila. As piscinas. Nessa ordem.", 3.0], ["As outras eu ainda não conheço.", 2.4]])
		main.anotar("paineis", "Carrossel: pintaram os andares por onde eu passei, na ordem. E os que faltam: uma escola, um farol, um hotel."))
	_orgao = som3d("carrossel_orgao", CAR + Vector3(0, 3.0, 0), -5.0, 40.0, true, false)
	# E5
	passagem("E5", CAR + Vector3(-1.1, 1.3, 0), Vector3(1.0, 2.1, 1.1), "PORTA DA COLUNA — DESCER", CAR + Vector3(-3.2, 0.33, 0), PI * 0.5, CAR + Vector3(-1.56, 2.95, 0), -PI * 0.5)
	caixa(Vector3(0.06, 2.35, 1.1), CAR + Vector3(-1.42, 1.42, 0), pbr("dark_wood", 1.2, Color("8a5a4a")), true)
	esfera(Vector3.ONE * 0.04, CAR + Vector3(-1.50, 1.35, 0.4), ouro)
	luz(CAR + Vector3(-2.2, 2.6, 0), Color("bfd0ff"), 0.7, 3.0)
	alvo_foto("foto_fliperama", _lugar_mascote() + Vector3(0, 1.4, 0), 15.0, func() -> bool: return main.marcado("carrossel_parou"), func() -> void:
		main.tocar("mascote_respira", -10.0)
		main.falas([["A fantasia está vazia.", 2.0], ["Quem estava dentro foi embora no meio do expediente. Fez bem.", 3.4]])
		_objetivo(), true)


## O cavalo de frente para quem entra (oeste).
func _lugar_mascote() -> Vector3:
	return CAR + Vector3(-7.7, 1.02, -0.02)      # o quadril dele cai na sela


func _rodar_carrossel() -> void:
	_rodou = true
	for l in _luz_car:
		create_tween().tween_property(l, "light_energy", 3.2, 1.2)
	_orgao.pitch_scale = 0.7
	_orgao.play()
	var tw := create_tween()
	tw.tween_property(_gira, "rotation:y", PI, 9.0 if not main.pressa else 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var ts := create_tween()
	ts.tween_property(_orgao, "pitch_scale", 1.0, 2.0)
	ts.tween_interval(4.0)
	ts.tween_property(_orgao, "pitch_scale", 0.35, 3.0)
	await tw.finished
	if not is_inside_tree():
		return
	_orgao.stop()
	_parar_carrossel(false)


func _parar_carrossel(de_volta: bool) -> void:
	_rodou = true
	_gira.rotation.y = PI
	for l in _luz_car:
		l.light_energy = 3.2
	mascote.montar_no_cavalo(_lugar_mascote())
	if not de_volta:
		main.marcar("carrossel_parou")
		main.tocar("mascote_guizo", -8.0)
		main.falas([["Parou.", 1.4], ["E tem alguém no cavalo. Fora do espelho.", 2.8]])


# ================================================================= o Mascote
class Mascote extends Fita02Ameaca:
	var d: Fita02Andar
	var modo := "some"                 # some | vidro | labirinto | cavalo
	var t := 0.0
	var etapa := 0
	var paz := 14.0
	var _caca := 0.0

	func agir(delta: float) -> void:
		if modo == "labirinto":
			_labirinto(delta)

	func montar_no_cavalo(p: Vector3) -> void:
		modo = "cavalo"
		visible = true
		flutua = true
		collision_layer = 0
		collision_mask = 0
		global_position = p
		rotation.y = 0.0
		for mi: VisualInstance3D in corpo.find_children("*", "VisualInstance3D", true, false):
			mi.layers = 1
		animar("montado")

	func some() -> void:
		visible = false
		modo = "some"

	## No labirinto ele anda até ela quando ninguém o vê. Visto num espelho, para e acena.
	func _labirinto(delta: float) -> void:
		var visto: bool = d.es.mostra(global_position + Vector3(0, 1.4, 0))
		if visto:
			parar(delta)
			olhar_para(main.player.global_position, delta, 3.0)
			animar("acena")
			main.ameaca(0.35)
			if not main.marcado("viu_mascote"):
				main.marcar("viu_mascote")
				main.falas([["Tem um coelho no espelho.", 1.8], ["Olhei pra trás. Não tem coelho.", 2.2], ["Tem no espelho.", 1.6]])
				main.dica(["CLIQUE", "a foto mostra onde ele está de verdade"], 7.0)
			return
		_caca += delta
		animar("andar", 1.1)
		ir_ate(main.player.global_position, 1.25 + minf(_caca * 0.012, 0.75), delta, 0.6)
		if randf() < delta * 0.22:
			falar("mascote_guizo", -8.0, randf_range(0.9, 1.1))
		pegar_se_perto(7.0)

	## O flash da foto pega nele: some por um tempo.
	func ao_flash(o: Vector3, dir: Vector3) -> void:
		if modo != "labirinto" or not visible:
			return
		var v := global_position + Vector3(0, 1.2, 0) - o
		if v.length() < 13.0 and dir.angle_to(v) < deg_to_rad(30.0) and _livre_entre(o, global_position + Vector3(0, 1.2, 0)):
			d.espantar()


func _criar_mascote() -> void:
	mascote = Mascote.new()
	mascote.d = self
	mascote.altura = 1.9
	mascote.montar(self, "cri_mascote", celula(9, 9) + Vector3(0, 0.05, 0), 0.0, 1.95)
	mascote.bote_perto = 0.80
	mascote.frase = "DIVERSÃO GARANTIDA"
	mascote.depois = "Acordei na barraca com uma pulseira nova. Arranquei."
	mascote.som_passo = "passo_pelucia"
	mascote.passo_m = 0.72
	mascote.add_to_group("fita02_flash")
	Fita02Espelhos.so_no_espelho(mascote.corpo, true)
	mascote.some()
	es.oribela()
	es.boneco = mascote
	# o reflexo no vidro das máquinas
	_sv_ref = SubViewport.new()
	_sv_ref.size = Vector2i(420, 520)
	_sv_ref.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_sv_ref)
	_cam_ref = Camera3D.new()
	_cam_ref.cull_mask = 1 | Fita02Espelhos.CAMADA_ESPELHO
	_cam_ref.fov = 62.0
	_cam_ref.far = 40.0
	_sv_ref.add_child(_cam_ref)
	_cam_ref.current = true


func espantar() -> void:
	mascote.some()
	mascote.paz = 24.0
	mascote._caca = 0.0
	main.tocar("mascote_guizo", -10.0, 0.7)
	if not main.marcado("espantou"):
		main.marcar("espantou")
		main.legenda("A foto pegou. E ele foi embora com ela.", 3.0)


func _no_labirinto(p: Vector3) -> bool:
	return p.x > MX and p.x < MX + 38.0 and absf(p.z) < 21.0


func _process(delta: float) -> void:
	_t += delta
	_pisca += delta
	if _pisca > 0.42:
		_pisca = 0.0
		var a := int(_t / 0.42) % 2 == 0
		lote("luz_a", a)
		lote("luz_b", not a)
	if main == null or main.player == null or main.andar != self:
		return
	var p: Vector3 = main.player.global_position
	if _catraca != null and absf(p.x + 28.9) < 0.7 and absf(p.z) < 1.3 and not _catraca.has_meta("giro"):
		_catraca.set_meta("giro", true)
		main.tocar("catraca", -8.0)
		var tw := create_tween()
		tw.tween_property(_catraca, "rotation:x", _catraca.rotation.x + TAU / 3, 0.35)
		tw.tween_interval(1.6)
		tw.tween_callback(func() -> void: _catraca.remove_meta("giro"))
	if not main.trocando:
		_ver_telefone()
	if not main.livre() or main.trocando:
		return
	if not _carros_ok and p.x > 91.5 and p.z < -26.0 and p.z > -48.0:
		_abrir_carros()
	if _carros_ok and p.x > 91.0 and p.z < -24.0:
		_ver_motorista()
	if not _rodou and main.marcado("rota") and p.x > 106.5 and absf(p.z) < 15.0:
		_rodar_carrossel()
	if mascote.modo == "cavalo" or main.sem_ameacas:
		return
	if main.jogando != null:
		_vigiar_vidro(delta)
	elif mascote.modo == "vidro":
		_largou()
	elif _no_labirinto(p):
		mascote.paz -= delta
		if mascote.modo == "some" and mascote.paz <= 0.0:
			_soltar(p)
	elif mascote.modo == "labirinto":
		mascote.some()
		mascote.paz = 9.0


## Põe o Mascote numa esquina longe dela e fora de vista.
func _soltar(p: Vector3) -> void:
	var melhor := Vector3.INF
	var nota := -1.0
	for l: int in [1, 5, 7, 11, 15, 19]:
		for c: int in [1, 4, 9, 14, 17]:
			if _mapa[l][c] == "#":
				continue
			var q := celula(l, c)
			var dist := q.distance_to(p)
			if dist < 11.0 or dist > 26.0:
				continue
			var n := dist + randf() * 9.0
			if n > nota:
				nota = n
				melhor = q
	if melhor == Vector3.INF:
		return
	mascote.modo = "labirinto"
	mascote.visible = true
	mascote.global_position = melhor + Vector3(0, 0.05, 0)
	mascote.falar("mascote_guizo", -4.0)


## Enquanto ela joga, ele chega por trás: três paradas, só no vidro. Olhar para trás ou largar o controle o manda embora.
func _vigiar_vidro(delta: float) -> void:
	var g := main.jogando as Fita02Gabinete
	if mascote.modo != "vidro":
		mascote.modo = "vidro"
		mascote.etapa = 0
		mascote.t = randf_range(20.0, 30.0) if main.marcado("viu_vidro") else 14.0
		_cam_ref.global_transform = g.camera_reflexo()
		g.refletir(_sv_ref.get_texture())
		g.forca_reflexo = 0.10
		_sv_ref.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		mascote.visible = false
	mascote.t -= delta
	if main.olhando_para_tras() > 0.75:
		_olhou += delta
		if _olhou > 0.3 and mascote.etapa > 0:
			mascote.etapa = 0
			mascote.visible = false
			mascote.t = randf_range(18.0, 28.0)
			main.tocar("passo_pelucia_2", -14.0)
			if not main.marcado("viu_vidro"):
				main.marcar("viu_vidro")
				main.legenda("Ninguém. No vidro tinha.", 2.6)
	else:
		_olhou = 0.0
	if mascote.etapa > 0:
		main.ameaca(0.28 * mascote.etapa)
	if mascote.t > 0.0:
		return
	mascote.etapa += 1
	if mascote.etapa > 3:
		main.capturar(mascote.frase, mascote.depois, mascote)
		_largou()
		return
	mascote.t = 6.5
	var b := g.global_basis
	mascote.visible = true
	mascote.global_position = g.global_position + b * Vector3([1.6, -1.0, 0.45][mascote.etapa - 1], 0.02, [10.5, 6.0, 2.5][mascote.etapa - 1])
	mascote.olhar_para(g.global_position)
	mascote.animar("acena" if mascote.etapa < 3 else "pega")
	g.forca_reflexo = [0.20, 0.30, 0.44][mascote.etapa - 1]
	main.tocar("mascote_guizo", -20.0 + mascote.etapa * 3.0, 0.9)
	if mascote.etapa == 1 and not main.marcado("viu_vidro"):
		main.legenda("Tem alguém atrás de mim. No vidro.", 2.6)


func _largou() -> void:
	mascote.some()
	mascote.etapa = 0
	mascote.paz = 12.0
	_sv_ref.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for g: Fita02Gabinete in _gab.values():
		g.refletir(null)


func ao_renascer() -> void:
	if mascote.modo != "cavalo":
		mascote.some()
		mascote.paz = 18.0
	_largou() if mascote.modo != "cavalo" else null


# ================================================================= teste e revisão
func roteiro() -> Array:
	return [
		["conferir", "chegou pelo ralo", func() -> bool: return main.andar == self],
		["ir", Vector3(-40.5, 0.05, -7.8)],
		["usar", "ARMÁRIO 5"],
		["item", "ficha"],
		["ir", Vector3(-34.0, 0.05, 0.0)],
		["reto", [Vector3(-31.0, 0.05, 0.0), Vector3(-26.0, 0.05, 0.0)], 0.6],
		["ir", Vector3(-17.0, 0.05, -16.0)],
		["usar", "COMILÃO — JOGAR"],
		["esperar", func() -> bool: return main.jogando != null, 4.0, "sentou no Comilão"],
		["fazer", func() -> void: _gab["comilao"].jogo.trapaca()],
		["fazer", func() -> void: main.levantar()],
		["conferir", "bilhetes 1", func() -> bool: return main.tem("bilhetes_1")],
		["ir", Vector3(0.0, 0.05, -15.4)],
		["usar", "PASSO CERTO — JOGAR"],
		["fazer", func() -> void: _gab["passo_certo"].jogo.trapaca()],
		["fazer", func() -> void: main.levantar()],
		["ir", Vector3(17.0, 0.05, -15.4)],
		["usar", "ROTA 13 — JOGAR"],
		["fazer", func() -> void: _gab["rota13"].jogo.trapaca()],
		["fazer", func() -> void: main.levantar()],
		["conferir", "três tiras de bilhetes", func() -> bool: return main.tem("bilhetes_1") and main.tem("bilhetes_2") and main.tem("bilhetes_3")],
		["ir", Vector3(17.0, 0.05, 15.6)],
		["usar", "QUEBRA-CÉU — JOGAR"],
		["fazer", func() -> void: main.levantar()],
		["ir", Vector3(0.0, 0.05, 15.6)],
		["usar", "ENCAIXE — JOGAR"],
		["fazer", func() -> void: main.levantar()],
		["ir", Vector3(-17.0, 0.05, 15.6)],
		["usar", "INVASÃO — JOGAR"],
		["fazer", func() -> void: main.levantar()],
		["ir", Vector3(26.2, 0.05, -3.9)],
		["usar", "TELEFONE — ATENDER"],
		["conferir", "atendeu o telefone do salão", func() -> bool: return main.marcado("tel_d2")],
		["ir", Vector3(42.6, 0.05, 0.4)],
		["usar", "COME-BILHETE"],
		["item", "cartoes_a"],
		["item", "pulseira"],
		["ir", Vector3(44.6, 0.05, -2.0)],
		["usar", "CASA DOS ESPELHOS"],
		["esperar", func() -> bool: return main.marcado("porta_espelhos"), 3.0, "leitor aceitou a pulseira"],
		["fazer", func() -> void: await main.esperar(0.9)],
		["reto", [Vector3(45.0, 0.05, -2.0), Vector3(49.5, 0.05, -2.0)], 0.6],
		["ir", celula(7, 9)],
		["usar", "SÓ FUNCIONÁRIO"],
		["fazer", func() -> void: await main.esperar(0.9)],
		["reto", [celula(7, 9), celula(9, 9) + Vector3(0, 0, -0.2)], 0.5],
		["usar", "CARTÃO DE PONTO"],
		["reto", [celula(9, 9) + Vector3(0, 0, -0.2), celula(7, 9)], 0.5],
		["ir", Vector3(66.0, 0.05, -24.0)],
		["ir", Vector3(58.7, 0.05, -27.0)],
		["usar", "CARTÕES DO BOLICHE"],
		["item", "cartoes_b"],
		["ir", Vector3(59.75, 0.05, -29.2)],
		["fazer", func() -> void: await arremessar(Vector3(0.0, 0, -1))],
		["conferir", "a bola derrubou pinos", func() -> bool: return _placar.text.contains("PINOS") or _placar.text.contains("STRIKE")],
		["ir", Vector3(79.4, 0.05, -28.0)],
		["usar", "SAPATOS ALUGADOS"],
		["ir", Vector3(92.4, 0.05, -37.0)],
		["esperar", func() -> bool: return main.marcado("bate_bate"), 3.0, "bate-bate ligou"],
		["fazer", func() -> void: await main.esperar(4.2)],
		["reto", [Vector3(93.5, 0.05, -37.0), Vector3(116.6, 0.05, -37.0)], 0.8],
		["conferir", "viu o motorista", func() -> bool: return main.marcado("viu_motorista")],
		["usar", "CARRINHO 009"],
		["reto", [Vector3(116.0, 0.05, -37.0), Vector3(91.0, 0.05, -37.0)], 0.8],
		["conferir", "o motorista sumiu", func() -> bool: return main.marcado("motorista_saiu") and _motorista == null],
		["ir", Vector3(66.0, 0.05, -24.0)],
		["ir", Vector3(66.0, 0.05, 24.0)],
		["ir", Vector3(56.0, 0.05, 28.0)],
		["usar", "LISTA DE CONVIDADOS"],
		["ir", Vector3(76.2, 0.05, 28.6)],
		["usar", "ESCALA DA FANTASIA"],
		["ir", Vector3(66.0, 0.05, 35.6)],
		["usar", "BOLO"],
		["ir", Vector3(66.0, 0.05, 24.0)],
		["ir", Vector3(89.0, 0.05, 11.4)],
		["usar", "BARRACA — DESCANSAR"],
		["esperar", func() -> bool: return main.save.d["ponto"] == "barraca", 8.0, "descansou"],
		["ir", Vector3(88.0, 0.05, -2.0)],
		["ir", Vector3(95.4, 0.05, 3.2)],
		["usar", "LEITORA DE CARTÕES"],
		["esperar", func() -> bool: return main.marcado("rota"), 6.0, "rota lida"],
		["ir", Vector3(102.4, 0.05, 0.0)],
		["usar", "CARROSSEL"],
		["fazer", func() -> void: await main.esperar(0.9)],
		["reto", [Vector3(102.6, 0.05, 0.0), Vector3(108.0, 0.05, 0.0)], 0.6],
		["esperar", func() -> bool: return main.marcado("carrossel_parou"), 14.0, "carrossel deu meia volta"],
		["foto", "foto_fliperama", Vector3(108.2, 0.05, 1.6)],
		["conferir", "foto do carrossel no álbum", func() -> bool: return main.feito("foto_fliperama")],
		["ir", CAR + Vector3(-9.8, 0.05, 1.9)],
		["reto", [CAR + Vector3(-8.4, 0.3, 2.0), CAR + Vector3(-3.0, 0.3, 0.6)], 0.6],
		["passagem", "E5"],
	]


func vistas() -> Array:
	return [
		["d1_chegada", Vector3(-51.5, 0.05, 1.5), -90.0, 6.0],
		["d1_fachada", Vector3(-38.5, 0.05, 3.2), -80.0, 14.0],
		["d1_armarios", Vector3(-41.0, 0.05, -6.6), 0.0, -4.0],
		["d2_entrada", Vector3(-26.0, 0.05, 0.6), -90.0, 4.0],
		["d2_ilhas", Vector3(-3.0, 0.05, 12.8), -40.0, 2.0],
		["d2_telefone", Vector3(25.5, 0.05, -3.3), -68.0, -8.0, func() -> void:
			if not main.marcado("tel_d2"):
				_fichas_no_chao()],
		["d10_comilao", Vector3(-16.4, 0.05, -14.8), 8.0, 4.0],
		["d11_passo", Vector3(1.2, 0.05, -14.2), 16.0, 4.0],
		["d3_balcao", Vector3(30.6, 0.05, -2.6), -118.0, 0.0],
		["d3_portao", Vector3(39.8, 0.05, -1.4), -94.0, 8.0],
		["d8_entrada", Vector3(48.6, 0.05, -2.0), -90.0, 0.0],
		["d8_corredor", celula(7, 4), -90.0, 0.0],
		["d8_esquina", celula(5, 9), 28.0, 0.0],
		["d8_ponto", celula(9, 9) + Vector3(0.2, 0.05, -0.6), 168.0, 0.0],
		["d8_mascote", celula(7, 3), -90.0, 0.0, func() -> void:
			mascote.visible = true
			mascote.global_position = celula(7, 6)
			mascote.olhar_para(celula(7, 3))
			mascote.animar("acena")],
		["d4_pistas", Vector3(64.0, 0.05, -24.4), 12.0, 2.0],
		["d4_pinos", Vector3(59.75, 0.12, -44.0), 0.0, 2.0],
		["d4_degraus", Vector3(72.6, 0.12, -46.0), -12.0, 0.0],
		["d9_batebate", Vector3(92.4, 0.05, -37.0), -90.0, 2.0],
		["d6_festa", Vector3(66.0, 0.05, 23.4), 180.0, 2.0],
		["d7_barraca", Vector3(88.0, 0.05, 11.0), -118.0, -4.0],
		["d5_cabine", Vector3(88.6, 0.05, 3.4), -62.0, 6.0],
		["d5_simulador", Vector3(98.4, 0.05, 4.6), 22.0, 10.0],
		["d5_leitora", Vector3(95.4, 0.05, 3.9), 0.0, 0.0],
		["d16_carrossel", Vector3(106.0, 0.05, 2.0), -86.0, 12.0],
		["d16_mascote", Vector3(109.0, 0.05, 1.4), -98.0, 4.0, func() -> void: _parar_carrossel(true)],
		["d16_perto", Vector3(110.2, 0.05, 1.0), -112.0, 12.0, func() -> void: _parar_carrossel(true)],
		["d16_coluna", CAR + Vector3(-4.6, 0.33, 0.4), -88.0, 2.0],
		["d16_pinturas", CAR + Vector3(-3.0, 0.33, 3.4), -44.0, 4.0],
		["d9_009", Vector3(114.4, 0.05, -35.6), -72.0, -6.0],
		["d9_motorista", Vector3(107.4, 0.05, -36.6), -140.0, -6.0],
		["d9_motorista_perto", Vector3(110.2, 0.05, -35.4), -176.0, -10.0],
		["d6_escala", Vector3(75.4, 0.05, 29.0), -90.0, -4.0],
	]
