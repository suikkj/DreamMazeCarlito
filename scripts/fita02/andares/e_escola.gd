extends Fita02Andar
## ANDAR 7 — Escola noturna (bloco e). A rua de 240 m debaixo de um céu de lona, com a torre do relógio fechando o
## fim dela; o portão com corrente, a guarita, a quadra coberta, o pátio, o viveiro, o saguão dos troféus, o
## labirinto de corredores com a Professora (de costas anda, de frente para), a sala de ruído, o laboratório, a
## sala 7B (chamada), o teatro e a torre: o caracol começa atrás do palco e acaba dentro do relógio da rua.
## Salas: e1 Ponto de ônibus · e2 Rua da escola · e3 Fachada e portão · e4 Guarita do vigia · e5 Quadra
## coberta · e7 Barraca 4 · e6 Pátio do recreio · e16 Viveiro · e8 Saguão dos troféus · e9 Corredores do
## térreo · e10 Secretaria · e11 Refeitório · e3b Sala de ruído · e12 Laboratório · e4b Sala 7B ·
## e5b Teatro · e13 Torre do relógio. Manual do kit: docs/fita02/KIT.md

const E9_X0 := -6.0
const E9_Z0 := 62.0
const CEL := 4.0
## Labirinto dos corredores (19 × 13 células de 4 m). '#' = bloco de parede, '.' = corredor/sala.
const E9_MAPA := [
	"###############.###",
	"#.........#.......#",
	"#.###.#.###.#####.#",
	"#...#.............#",
	"#.#.#.##...######..",
	"..#.#.#...#.......#",
	"#.#.###.#.#.###.#.#",
	"#...........#.....#",
	"#.###########.#####",
	"#.#.........#.#...#",
	"#.#.#.#######.#.#.#",
	"#...#.............#",
	"###########.#######",
]
const ZS := -3.0                                  # fachadas do lado sul da rua
const ZN := -26.0                                 # muro e fachadas do lado norte
const TOR := Vector3(74.5, 0, -15.5)              # a torre do relógio, no fim da rua
const POCO := Vector3(110.5, 0, 90.5)             # o poço da escada, atrás do teatro (igual por dentro)
const Y_REL := 15.6                               # piso da sala do relógio
const Y_SOBE := 8.0                               # subindo, a emenda é aqui
const Y_DESCE := 7.5
const CARAC := Vector3(1.7, 0, 1.7)               # o caracol, a partir do centro do poço
const CR := 2.2
const A0 := -PI * 0.5
const VOLTAS := 4.75
const HORA := 216.5                               # 07h13, em graus a partir do doze
const MINUTO := 78.0
const VERDE := Color("4f7466")
const CREME := Color("d9cdaa")

var _prof: Professora
var _porta_sec: Fita02Porta             # a Secretaria: tranca vista aqui, chave só no RH do Shopping
var _bola: Node3D
var _bola_roll := 0.0
var _janelas: Array[Dictionary] = []              # {mi, mat, em}
var _jan_lit := 0
var _jan_t := 0.0
var _jan_vira := 0.0
var _jan_luz: OmniLight3D
var _jan_apagada := false
var _flicks: Array[Dictionary] = []               # {luz, base, i}
var _t := 0.0
var _dito := {}
var _porta_teatro: Fita02Porta
var _chamando := false
var _lendo_folha := false
var _ceu: ShaderMaterial
var _manha := 0.0
var _sol: DirectionalLight3D
var _postes: Array[Node3D] = []
var _relogios: Array[Dictionary] = []             # {h, m, sinal}: ponteiros
var _hora := HORA
var _min := MINUTO
var _rodas: Array = []                            # [nó, velocidade]
var _pendulos: Array[Node3D] = []
var _anda := 0.0                                  # 0 = mecanismo parado, 1 = andando
var _alav: Node3D
var _a_alav: Area3D
var _girando := false
var _tvs: Array[ShaderMaterial] = []
var _tv_luz: Array[OmniLight3D] = []
var _vultos: Array[Dictionary] = []               # {no, em}: sombras de criança no vidro das portas
var _mon_vp: SubViewport
var _mon_t := 0.0
var _piano: AudioStreamPlayer3D
var _ruido_som: AudioStreamPlayer3D
var _far0 := 220.0
var _fora_de_casa := true


# ================================================================= utilidades
func _quarto(x0: float, z0: float, x1: float, z1: float, h: float, m: Material, o := {}, vaos := {}, pular := "") -> void:
	if not o.get("sem_piso", false):
		piso(x0, z0, x1, z1, float(o.get("y", 0.0)), o.get("piso", m), 0.4)
	if not o.get("sem_teto", false):
		teto(x0, z0, x1, z1, h, o.get("teto", m), 0.3)
	if not "n" in pular:
		parede(Vector3(x0, 0, z0), Vector3(x1, 0, z0), h, 0.3, m, vaos.get("n", []), o)
	if not "e" in pular:
		parede(Vector3(x1, 0, z0), Vector3(x1, 0, z1), h, 0.3, m, vaos.get("e", []), o)
	if not "s" in pular:
		parede(Vector3(x1, 0, z1), Vector3(x0, 0, z1), h, 0.3, m, vaos.get("s", []), o)
	if not "w" in pular:
		parede(Vector3(x0, 0, z1), Vector3(x0, 0, z0), h, 0.3, m, vaos.get("w", []), o)


## Porta de sala com vidro fosco. eixo "x" = parede que corre em X (z constante); "z" = parede em Z.
func _porta(c: Vector3, eixo: String, larg: float, o := {}) -> Fita02Porta:
	var oo := {"larg": larg, "folha": "f02_porta_sala"}
	oo.merge(o, true)
	return porta(c, (0.0 if eixo == "x" else -PI * 0.5) + (PI if o.get("vira", false) else 0.0), oo)


static func _b(yaw: float) -> Basis:
	return Basis(Vector3.UP, yaw)


func _lambri() -> StandardMaterial3D:
	return estampa("esc_lambri.jpg", 2.0, "dark_wood", {"normal": 0.35, "rug": 0.72})


func _nog() -> StandardMaterial3D:
	return estampa("hot_nogueira.jpg", 1.2, "dark_wood", {"normal": 0.8, "rug": 0.75})


static func _alnum(t: String) -> String:
	var out := ""
	for ch in t.to_upper():
		if (ch >= "A" and ch <= "Z") or (ch >= "0" and ch <= "9"):
			out += ch
	return out


func _pode_corrente() -> bool:
	return main.marcado("corrente_solta")


func _pode_teatro() -> bool:
	return main.marcado("presenca")


## Gente do kit, parada numa animação. camada != 0: só aquela câmera a vê.
func _pessoa(nome: String, em: Vector3, yaw: float, anim := "parado", camada := 0, t := 0.0) -> Node3D:
	var n := cena(nome).instantiate() as Node3D
	n.position = em
	n.rotation.y = yaw
	add_child(n)
	if camada != 0:
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			mi.layers = camada
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ap := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null and ap.has_animation(anim):
		ap.get_animation(anim).loop_mode = Animation.LOOP_LINEAR
		ap.play(anim)
		ap.seek(t, true)
	return n


## Rampa invisível para degrau baixo (meio-fio, soleira): sobe de a (embaixo) até b (em cima), com a largura dada.
func _soleira(a: Vector3, b: Vector3, larg: float) -> void:
	var v := b - a
	var comp := v.length()
	var bas := Basis.looking_at(v.normalized(), Vector3.UP)
	bloqueio(Vector3(larg, 0.10, comp + 0.04), (a + b) * 0.5 - bas.y * 0.05, bas.get_euler())


## Luz que falha de vez em quando.
func _pisca(l: Light3D) -> Light3D:
	_flicks.append({"luz": l, "base": l.light_energy, "i": _flicks.size()})
	return l


## Calha fluorescente pendurada no teto (y = altura do teto) com a luz dela.
func _calha(em: Vector3, yaw := 0.0, energia := 1.6, alcance := 9.5, sombra := false, cor := Color("e4f0dc")) -> OmniLight3D:
	por("f02_calha", em, yaw, Vector3(1.15, 1.0, 1.0))
	return luz(em + Vector3(0, -0.78, 0), cor, energia, alcance, sombra)


# ================================================================= construir
func construir() -> void:
	var rua := area(-176, -30, 70, 0)
	var alto := area(69, -19, 80, -9, 4.0, 40.0)
	var qua := area(-16, 0, 28, 30)
	var pat := area(28, 0, 80, 40)
	var viv := area(80, 0, 104, 14)
	var sag := area(42, 40, 72, 62)
	var sec := area(72, 44, 88, 56)
	var cor := area(-6, 62, 70, 114)
	var rui := area(-24, 76, -6, 90)
	var lab := area(-24, 64, -6, 76)
	var ref := area(16, 114, 56, 138)
	var s7b := area(70, 76, 82, 86)
	var tea := area(70, 86, 106, 126)
	var poc := area(106, 86, 115, 95)
	ala("ceu", [rua, alto, qua, pat, viv, sag], _ceu_noturno)
	ala("rua", [rua, alto, qua, area(28, 0, 60, 40)], func() -> void:
		_chao_da_rua()
		_ponto_onibus()
		_rua()
		_torre_por_fora())
	ala("avesso", [alto], _avesso_da_rua)
	ala("fachada", [rua, alto, qua, pat], _fachada_portao)
	ala("guarita", [rua, qua], _guarita)
	ala("quadra", [qua, area(28, 0, 60, 30), area(12, -20, 38, 0)], func() -> void:
		_quadra()
		_barraca4())
	ala("patio", [pat, qua, sag, viv, alto, area(8, -30, 60, 0)], _patio)
	ala("viveiro", [viv, pat], _viveiro)
	ala("claraboia", [viv], _claraboia)
	ala("saguao", [sag, pat, sec, area(42, 62, 70, 78)], _saguao)
	ala("secretaria", [sec, sag], _secretaria)
	ala("corredores", [cor, sag, rui, ref, s7b], _corredores)
	ala("refeitorio", [ref, area(30, 98, 54, 114)], _refeitorio)
	ala("ruido", [rui, lab, area(-6, 74, 6, 94)], _sala_ruido)
	ala("laboratorio", [lab, rui], _laboratorio)
	ala("sala7b", [s7b, area(56, 74, 70, 90), area(70, 86, 90, 100)], _sala_7b)
	ala("teatro", [tea, s7b, poc], _teatro)
	ala("poco", [poc, tea], func() -> void: _poco_da_torre(POCO, true))
	ala("relogio", [alto], func() -> void:
		_poco_da_torre(TOR, false)
		_sala_do_relogio())
	assar_nav()


# ================================================================= o céu de lona
## A cúpula é só a tela: a pintura é escolhida pela direção do olhar, com um pouco de paralaxe que a entrega.
func _ceu_noturno() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c := Vector3(-38.0, -0.5, 8.0)
	var r := Vector3(149.0, 41.0, 74.0)
	for j in 13:
		var th := PI * 0.5 * j / 12.0
		for i in 65:
			var ph := TAU * i / 64.0
			# superelipse: enche os cantos da rua comprida
			var cx := signf(cos(ph)) * pow(absf(cos(ph)), 0.55)
			var cz := signf(sin(ph)) * pow(absf(sin(ph)), 0.55)
			st.add_vertex(c + Vector3(cx * r.x * pow(sin(th), 0.6), r.y * pow(cos(th), 0.8), cz * r.z * pow(sin(th), 0.6)))
	for j in 12:
		for i in 64:
			var q := j * 65 + i
			for k: int in [q, q + 1, q + 65, q + 1, q + 66, q + 65]:
				st.add_index(k)
	_ceu = ShaderMaterial.new()
	_ceu.shader = load("res://shaders/fita02/ceu_noite.gdshader")
	_ceu.set_shader_parameter("tinta", load(TEX_PROPRIA + "esc_ceu.jpg"))
	_ceu.set_shader_parameter("centro", Vector3(-40.0, 0.0, -12.0))
	var mi := malha(st.commit(), Transform3D.IDENTITY, _ceu)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.custom_aabb = AABB(Vector3(-195, -5, -70), Vector3(320, 60, 160))


# ================================================================= e2 · a rua
func _asfalto(tex: String, metros: float, tinta: Color, molhado: float) -> ShaderMaterial:
	return com_shader("res://shaders/fita02/asfalto.gdshader", {"cor_tex": load(TEX + tex + "_diff.jpg"), "rel_tex": load(TEX + tex + "_nor.jpg"),
		"rug_tex": load(TEX + tex + "_arm.jpg"), "tinta": tinta, "metros": metros, "molhado": molhado, "ganho": 2.3})


func _chao_da_rua() -> void:
	var asf := _asfalto("worn_asphalt", 3.4, Color("c2c6d0"), 0.62)
	var cal := _asfalto("concrete_pavers", 2.0, Color("d6d2c6"), 0.44)
	piso(-170.3, ZN - 0.4, 70.3, 0.3, 0.0, asf, 0.4)
	piso(-170.3, -10.0, 70.3, 0.3, 0.12, cal, 0.12)
	piso(-170.3, ZN - 0.4, 70.3, -20.0, 0.12, cal, 0.12)
	var guia := pbr("concrete_wall_006", 1.6, Color("b4b0a4"))
	for z: float in [-10.0, -20.0]:
		for i in 60:
			caixa(Vector3(3.97, 0.17, 0.20), Vector3(-168.3 + i * 4.0, 0.06, z), guia, false)
	# quem anda não tropeça no meio-fio
	_soleira(Vector3(-50.0, 0.0, -10.46), Vector3(-50.0, 0.12, -9.98), 240.0)
	_soleira(Vector3(-50.0, 0.0, -19.54), Vector3(-50.0, 0.12, -20.02), 240.0)
	_soleira(Vector3(32.5, 0.0, 0.76), Vector3(32.5, 0.12, 0.28), 5.0)
	_soleira(Vector3(25.0, 0.0, 0.76), Vector3(25.0, 0.12, 0.28), 1.6)
	# faixa tracejada gasta e a faixa de pedestre em frente ao portão
	var tin := pbr("worn_plaster_wall", 1.2, Color("b9b6a8"))
	for i in 50:
		if i % 7 != 3:
			caixa(Vector3(2.0, 0.006, 0.13), Vector3(-167.0 + i * 4.8, 0.003, -15.0), tin, false)
	for i in 9:
		caixa(Vector3(3.6, 0.006, 0.52), Vector3(32.5, 0.004, -19.3 + i * 1.08), tin, false)
	# paredes que ninguém passa: as duas pontas e as costas das fachadas
	bloqueio(Vector3(0.5, 12, 30), Vector3(-170.0, 6, -13))
	bloqueio(Vector3(160.0, 12, 0.6), Vector3(-90.0, 6, ZN - 0.2))
	bloqueio(Vector3(100.0, 12, 0.6), Vector3(20.0, 6, ZN - 0.2))


## Casas de fachada em fila: xs = centros; z = plano da fachada; sul = lado sul da rua (olham para o norte).
func _fila(xs: Array, z: float, sul: bool, semente: int) -> void:
	var tintas := [Color("ffffff"), Color("cfc3b4"), Color("b8c2c4"), Color("d8b8a4")]
	var ordem := ["f02_casa_a", "f02_casa_c", "f02_casa_b", "f02_casa_d"]
	var yaw := PI if sul else 0.0
	var fundo := pbr("dark_brick_wall", 2.4, Color("4a443e"))
	var s := 1.0 if sul else -1.0
	for i in xs.size():
		var k := i * 3 + semente
		por(ordem[k % 4], Vector3(xs[i], 0.12, z), yaw, Vector3.ONE, "", tintas[(i * 5 + semente) % 4])
	var x0: float = xs.min() - 5.6
	var x1: float = xs.max() + 5.6
	# muro atrás das casas (fecha as frestas) e a parede que segura
	caixa(Vector3(x1 - x0, 3.4, 0.3), Vector3((x0 + x1) * 0.5, 1.7, z + s * 0.55), fundo, false)
	bloqueio(Vector3(x1 - x0, 9.0, 0.5), Vector3((x0 + x1) * 0.5, 4.5, z + s * 0.25))


func _ponto_onibus() -> void:
	# a rua acaba numa parede pintada, atrás do carrossel
	parede(Vector3(-170.0, 0, 0.3), Vector3(-170.0, 0, ZN - 0.4), 7.5, 0.5, pbr("dark_brick_wall", 2.4, Color("5a4e46")), [], {"cornija": gesso(Color("8a8272"))})
	quadro("esc_graf_5.png", Vector3(-169.73, 2.9, -13.0), PI * 0.5, Vector2(16, 4), {"macio": true})
	_carrossel()
	# abrigo, banco, placa da linha 13 e o horário
	modelo("mrf_ex_bus_shelter", Vector3(-150.6, 0.12, -8.3), PI, {"alt": 2.6, "tinta": Color("9ab0a4")})
	por("f02_banco_praca", Vector3(-150.6, 0.12, -7.7), PI, Vector3.ONE, "caixa")
	cilindro(0.035, 2.9, Vector3(-147.4, 1.57, -9.3), liso(Color("8a8f96"), 0.4, 0.7))
	caixa(Vector3(0.62, 0.62, 0.03), Vector3(-147.4, 2.85, -9.3), liso(Color("2f5a4c"), 0.5), false)
	for g: float in [0.0, PI]:
		placa("13", Vector3(-147.4, 2.90, -9.3) + _b(g) * Vector3(0, 0, 0.02), g, 0.42, Color("efe6cc"), "Oswald")
		placa("PONTO", Vector3(-147.4, 2.62, -9.3) + _b(g) * Vector3(0, 0, 0.02), g, 0.10, Color("efe6cc"), "Oswald")
		quadro("esc_linha13.jpg", Vector3(-147.4, 1.62, -9.3) + _b(g) * Vector3(0, 0, 0.04), g, Vector2(0.36, 0.58))
	interagir(Vector3(-148.0, 1.5, -8.9), Vector3(1.4, 1.6, 1.2), "PONTO DE ÔNIBUS — OLHAR", _ver_ponto)
	luz(Vector3(-150.6, 2.35, -8.2), Color("e8f2e4"), 1.1, 5.0)
	# o 13, do outro lado da rua, de farol aceso para quem chega
	var on := Vector3(-127.0, 0.0, -17.6)
	modelo("f02_onibus", on, PI, {"bruto": true, "colide": ""})
	bloqueio(Vector3(9.6, 3.0, 2.6), on + Vector3(0, 1.5, 0))
	letras("13  ESCOLA", on + Vector3(-4.80, 2.60, 0), -PI * 0.5, 0.17, liso(Color("ffb648"), 0.5, 0.0, 2.6), 0.01)
	for s: float in [-0.86, 0.86]:
		esfera(Vector3(0.03, 0.10, 0.10), on + Vector3(-4.86, 0.92, s), liso(Color("fff0c8"), 0.3, 0.0, 6.0))
		facho(on + Vector3(-4.88, 0.92, s), on + Vector3(-17.0, 0.55, s * 1.9), 0.09, 1.7, Color("ffe6b0"), 0.13, 1.5)
	foco(on + Vector3(-4.9, 0.95, 0), on + Vector3(-20.0, 0.1, 0), Color("ffe4b0"), 4.5, 26.0, 26.0, true)
	luz(on + Vector3(5.2, 0.9, 0), Color("ff3a24"), 0.7, 4.0)
	interagir(on + Vector3(-2.2, 1.6, 1.4), Vector3(4.4, 1.8, 0.8), "ÔNIBUS 13 — OLHAR", _ver_onibus)
	zona("e1", Vector3(-155, 20, -13), Vector3(30, 40, 28), {"piso": "concrete", "eco": [0.62, 0.45, 0.08, 0.8], "amb": "amb_rua", "amb_db": -15.0})


## O carrossel do Fliperama, do tamanho de uma praça de bairro.
func _carrossel() -> void:
	var c := Vector3(-161.5, 0, -15.0)
	var ouro := liso(Color("c89a40"), 0.28, 0.75)
	cilindro(4.3, 0.24, c + Vector3(0, 0.12, 0), liso(Color("5a2438"), 0.45), true, Vector3.ZERO, 4.1, "", 48)
	cilindro(4.05, 0.03, c + Vector3(0, 0.255, 0), pbr("herringbone_parquet", 1.8, Color("c89a70"), {"rug": 0.5}), false, Vector3.ZERO, -1.0, "", 48)
	for i in 8:
		var a := TAU * i / 8.0
		var g := Vector3(0, -a, 0)
		if i == 0:                                     # a porta da coluna olha para o leste, para a rua
			caixa(Vector3(0.06, 2.3, 0.72), c + Vector3(0.98, 1.42, 0), _nog(), false)
			esfera(Vector3.ONE * 0.035, c + Vector3(1.05, 1.35, 0.25), ouro)
			caixa(Vector3(0.12, 2.4, 0.84), c + Vector3(0.92, 3.8, 0), liso(Color("e8dcc0"), 0.3), false)
		else:
			caixa(Vector3(0.12, 4.8, 0.84), c + Vector3(cos(a) * 0.98, 2.6, sin(a) * 0.98), liso(Color("e8dcc0"), 0.3), false, g)
			caixa(Vector3(0.03, 1.9, 0.52), c + Vector3(cos(a) * 1.05, 2.1, sin(a) * 1.05), liso(Color("9fb8c0"), 0.05, 0.9), false, g)
		cilindro(0.05, 4.8, c + Vector3(cos(a + PI / 8) * 1.08, 2.6, sin(a + PI / 8) * 1.08), ouro, false)
	bloqueio(Vector3(1.9, 5, 1.9), c + Vector3(0, 2.5, 0))
	_soleira(c + Vector3(5.05, 0.0, 0), c + Vector3(4.05, 0.24, 0), 1.9)      # a rampinha de embarque
	caixa(Vector3(1.03, 0.025, 1.8), c + Vector3(4.55, 0.125, 0), pbr("corrugated_iron", 0.6, Color("9a9c98")), false, Vector3(0, 0, -atan2(0.24, 1.0)))
	for i in 20:                                       # lona em gomos com lambrequim
		var a0 := TAU * i / 20.0
		var a1 := TAU * (i + 1) / 20.0
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var topo := Vector3(0, 6.5, 0)
		var b0 := Vector3(cos(a0) * 4.5, 4.9, sin(a0) * 4.5)
		var b1 := Vector3(cos(a1) * 4.5, 4.9, sin(a1) * 4.5)
		var c0 := b0 + Vector3(0, -0.5, 0)
		var c1 := b1 + Vector3(0, -0.5, 0)
		for t: Array in [[topo, b1, b0], [b0, b1, c1], [b0, c1, c0]]:
			for v: Vector3 in t:
				st.add_vertex(v)
		st.generate_normals()
		malha(st.commit(), Transform3D(Basis.IDENTITY, c), liso_duplo(Color("a8283a") if i % 2 == 0 else Color("efe2c4"), 0.6))
		if i % 2 == 0:
			for h: Array in [[4.55, 4.35], [4.2, 4.86]]:
				esfera(Vector3.ONE * 0.055, c + Vector3(cos(a0) * h[0], h[1], sin(a0) * h[0]), liso(Color("ffc060"), 0.4, 0.0, 3.0))
	cilindro(4.45, 0.10, c + Vector3(0, 4.92, 0), pbr("wood_floor", 2.0, Color("e0c8a0")), false, Vector3.ZERO, -1.0, "", 48)
	esfera(Vector3(0.18, 0.26, 0.18), c + Vector3(0, 6.7, 0), ouro)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var p := c + Vector3(cos(a) * 3.1, 0.24 + 0.34 * absf(sin(i * 1.9)), sin(a) * 3.1)
		modelo("f02_cavalo_%d" % (1 + i % 3), p, -a + PI, {"bruto": true, "colide": ""})
		cilindro(0.028, 4.6, Vector3(p.x, 2.6, p.z), ouro, false)
		bloqueio(Vector3(0.45, 1.9, 1.3), c + Vector3(cos(a) * 3.1, 1.2, sin(a) * 3.1), Vector3(0, -a, 0))
	luz(c + Vector3(2.2, 3.7, 0), Color("ffd09a"), 1.7, 11.0, true)
	luz(c + Vector3(-2.2, 3.7, 0), Color("ffd09a"), 1.0, 8.0)
	som3d("carrossel_orgao", c + Vector3(0, 3.0, 0), -20.0, 15.0)
	passagem("E5", c + Vector3(1.35, 1.3, 0), Vector3(0.9, 2.1, 1.0), "PORTA DA COLUNA — ENTRAR", c + Vector3(5.4, 0.05, 1.6), -PI * 0.5, c + Vector3(1.12, 2.95, 0), PI * 0.5)


func _rua() -> void:
	# sul: casas até a papelaria, papelaria, casas até a escola
	var oeste := []
	for i in 8:
		oeste.append(-91.7 - 10.4 * i)
	_fila(oeste, ZS, true, 0)
	var leste := []
	for i in 5:
		leste.append(-66.05 + 10.9 * i)
	_fila(leste, ZS, true, 2)
	parede(Vector3(-16.85, 0, ZS), Vector3(-16.85, 0, 0.3), 6.4, 0.3, pbr("dark_brick_wall", 2.4, Color("5a4e46")))
	_papelaria()
	# norte: quatro casas, o muro grafitado, oito casas diante da escola
	_fila([-164.8, -154.3, -143.8, -133.3], ZN + 0.4, false, 1)
	var diante := []
	for i in 8:
		diante.append(-14.4 + 11.25 * i)
	_fila(diante, ZN + 0.4, false, 3)
	var muro := pbr("dark_brick_wall", 2.4, Color("cbb09c"))
	parede(Vector3(-128.0, 0, ZN), Vector3(-20.0, 0, ZN), 4.5, 0.4, muro)
	for i in 19:
		caixa(Vector3(0.6, 4.9, 0.7), Vector3(-128.0 + i * 6.0, 2.45, ZN), muro, false)
		caixa(Vector3(0.78, 0.14, 0.88), Vector3(-128.0 + i * 6.0, 4.95, ZN), gesso(Color("a49a88")), false)
	caixa(Vector3(108.0, 0.12, 0.62), Vector3(-74.0, 4.55, ZN), gesso(Color("a49a88")), false)
	var gr := ["esc_graf_6.png", "esc_graf_1.png", "esc_graf_2.png", "esc_graf_4.png", "esc_graf_3.png", "esc_graf_5.png"]
	for i in 6:
		quadro(gr[i], Vector3(-119.0 + i * 18.0, 2.25, ZN + 0.215), 0.0, Vector2(16.0, 4.0), {"macio": true})
	for i in 6:
		var g := Vector3(-119.0 + i * 18.0, 5.2, ZN + 1.5)
		tubo(PackedVector3Array([g + Vector3(0, -0.5, -1.4), g + Vector3(0, 0.05, -0.8), g]), 0.025, liso(Color("23282a"), 0.5, 0.5), false, true, 6)
		cilindro(0.15, 0.16, g + Vector3(0, -0.04, 0), liso(Color("23282a"), 0.5, 0.5), false, Vector3(-0.5, 0, 0), 0.07)
		foco(g, g + Vector3(0, -3.2, -1.35), Color("ffe0b4"), 15.0, 10.0, 66.0, false)
		luz(g + Vector3(0, -1.6, 1.2), Color("ffe0b4"), 1.1, 10.0)
	# por cima do muro: árvores e nada mais
	for i in 6:
		arvore(Vector3(-122.0 + i * 19.0 + 3.0 * sin(i * 2.3), 0.0, ZN - 4.0 - (i % 3)), 8.5 + (i % 3) * 1.2, {"sem": 40 + i})
	# calçada: postes, árvores, bancos, carros cobertos
	var fio_m := liso(Color("141416"), 0.8)
	for i in 9:
		var x := -152.0 + i * 25.0
		por("f02_poste_fio", Vector3(x, 0.12, -20.9), PI * 0.5)
		bloqueio(Vector3(0.3, 4, 0.3), Vector3(x, 2, -20.9))
		if i > 0:
			for q: Array in [[8.07, -0.98], [8.07, 0.98], [7.37, -0.55], [7.37, 0.55]]:
				var p := Vector3(x + 0.1, q[0], -20.9 + q[1])
				fio(p - Vector3(25, 0, 0), p, 0.7 + 0.1 * float(q[1]), 0.012, fio_m)
	for lp: Array in [[-157.0, 0], [-138.0, 1], [-113.0, 0], [-90.0, 1], [-66.0, 0], [-42.0, 1], [-18.0, 0], [8.0, 1], [46.0, 0], [62.0, 1]]:
		_poste(Vector3(lp[0], 0.12, -9.2 if lp[1] == 0 else -20.7), lp[1] == 1)
	for x: float in [-125.0, -101.0, -54.0, -30.0]:
		arvore(Vector3(x, 0.1, -8.2), 5.6, {"sem": int(-x)})
		caixa(Vector3(1.7, 0.10, 1.7), Vector3(x, 0.14, -8.2), pbr("concrete_wall_006", 1.4, Color("8a8578")), false)
		caixa(Vector3(1.4, 0.03, 1.4), Vector3(x, 0.19, -8.2), liso(Color("2a2018"), 0.95), false)
	for q: Array in [[-107.0, -8.9], [-48.5, -8.9], [14.0, -8.9], [56.0, -8.9]]:
		por("f02_banco_praca", Vector3(q[0], 0.12, q[1]), PI, Vector3.ONE, "caixa")
	for q: Array in [[-97.0, -11.7, PI * 0.5], [-58.0, -18.4, PI * 0.5], [4.5, -18.4, PI * 0.5], [-34.0, -11.7, PI * 0.5]]:
		modelo("covered_car", Vector3(q[0], 0.0, q[1]), q[2] + 0.03)
	for q: Array in [[-86.9, -8.8], [-40.2, -9.0], [21.0, -9.1]]:
		modelo("metal_trash_can", Vector3(q[0], 0.12, q[1]), 0.3, {"alt": 0.85})
	modelo("ash_mailbox", Vector3(-70.6, 0.12, -9.0), PI)
	particulas("garoa", Vector3(-155, 12, -13), Vector3(34, 24, 26), 700)
	particulas("garoa", Vector3(-104, 12, -13), Vector3(68, 24, 26), 1200)
	particulas("garoa", Vector3(-36, 12, -13), Vector3(68, 24, 26), 1200)
	particulas("garoa", Vector3(34, 12, -13), Vector3(72, 24, 26), 1200)
	zona("e2", Vector3(-70, 20, -13), Vector3(140, 40, 28), {"piso": "concrete", "eco": [0.66, 0.42, 0.08, 0.8], "amb": "amb_rua", "amb_db": -15.0})


## Só do relógio se vê: atrás das fachadas não tem bairro. Tem compensado, escora de sarrafo e as coisas de quem montou.
func _avesso_da_rua() -> void:
	var comp := estampa("esc_compensado.jpg", 2.44, "", {"rug": 0.85})
	var sar := estampa("esc_lambri.jpg", 2.0, "", {"rug": 0.9, "tinta": Color("fff0d8")})
	caixa(Vector3(262.0, 0.1, 44.0), Vector3(-55.0, -0.06, ZN - 22.4), comp, false)
	caixa(Vector3(170.0, 0.1, 74.0), Vector3(-101.6, -0.06, 37.3), comp, false)
	for i in 66:                                       # escoras: montante, mão-francesa e o saquinho de areia
		var x := -168.0 + i * 3.6
		var norte := i % 2 == 0 or x > -16.0
		var z := ZN - 6.6 if norte else 6.4
		var s := -1.0 if norte else 1.0
		caixa(Vector3(0.09, 5.2, 0.09), Vector3(x, 2.6, z), sar, false)
		caixa(Vector3(0.09, 5.9, 0.09), Vector3(x, 2.4, z + s * 1.5), sar, false, Vector3(s * -0.56, 0, 0))
		caixa(Vector3(0.09, 0.09, 3.2), Vector3(x, 0.05, z + s * 1.6), sar, false)
		if i % 3 == 0:
			esfera(Vector3(0.42, 0.20, 0.30), Vector3(x, 0.16, z + s * 3.0), pbr("rough_linen", 0.8, Color("a89a80")))
	# o lápis de quem riscou a rua
	var c := Vector3(6.0, 1.34, -47.0)
	var g := Vector3(0, 0.20, PI * 0.5)
	var eixo := Basis.from_euler(g) * Vector3.UP
	cilindro(1.5, 34.0, c, liso(Color("e0a828"), 0.35), false, g, -1.0, "", 6)
	cilindro(1.5, 4.4, c + eixo * 19.2, estampa("esc_compensado.jpg", 6.0, "", {"rug": 0.8, "tinta": Color("ffe6c4")}), false, g, 0.42, "", 24)
	cilindro(0.42, 1.3, c + eixo * 22.05, liso(Color("26262a"), 0.35, 0.3), false, g, 0.04, "", 16)
	cilindro(1.54, 2.2, c - eixo * 18.1, liso(Color("b8bcc0"), 0.25, 0.85), false, g, -1.0, "", 24)
	cilindro(1.42, 2.6, c - eixo * 20.4, liso(Color("d8788a"), 0.8), false, g, -1.0, "", 24)
	quadro("esc_mancha.png", Vector3(-34.0, 0.01, -50.0), 0.7, Vector2(15, 15), {"macio": true, "deitada": true})
	quadro("esc_mancha.png", Vector3(-58.0, 0.012, 34.0), 2.1, Vector2(15, 15), {"macio": true, "deitada": true})


## Poste da prefeitura com o cone de garoa iluminada. norte = calçada de lá (olha para o sul).
func _poste(em: Vector3, norte := false) -> void:
	var s := 1.0 if norte else -1.0
	var ferro := liso(Color("23282a"), 0.5, 0.5)
	cilindro(0.075, 5.6, em + Vector3(0, 2.8, 0), ferro, true, Vector3.ZERO, 0.05)
	cilindro(0.13, 0.5, em + Vector3(0, 0.25, 0), ferro, false, Vector3.ZERO, 0.09)
	var pts := PackedVector3Array([Vector3(0, 5.5, 0), Vector3(0, 6.1, s * 0.15), Vector3(0, 6.3, s * 0.7), Vector3(0, 6.22, s * 1.35)])
	for i in pts.size():
		pts[i] += em
	tubo(pts, 0.035, ferro, false, true, 8)
	var lam := em + Vector3(0, 6.10, s * 1.45)
	cilindro(0.26, 0.20, lam + Vector3(0, 0.08, 0), ferro, false, Vector3.ZERO, 0.08)
	var no := Node3D.new()                             # o que apaga quando amanhece
	add_child(no)
	var bulbo := malha(_esf(), Transform3D(Basis.from_scale(Vector3(0.15, 0.09, 0.15)), lam), liso(Color("ffd49a"), 0.4, 0.0, 5.0))
	bulbo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := foco(lam - Vector3(0, 0.1, 0), lam + Vector3(0, -6.0, 0.05), Color("ffcf94"), 15.0, 13.0, 64.0, true)
	var o := luz(lam - Vector3(0, 0.5, 0), Color("ffcf94"), 1.3, 12.0)
	var f := facho(lam - Vector3(0, 0.05, 0), lam + Vector3(0, -5.9, 0), 0.16, 3.3, Color("ffcf94"), 0.13, 1.3)
	for n: Node3D in [bulbo, l, o, f]:
		n.reparent(no, false)
	_postes.append(no)


func _papelaria() -> void:
	por("f02_papelaria", Vector3(-79.0, 0.12, ZS), PI)
	bloqueio(Vector3(15.2, 9.0, 0.5), Vector3(-79.0, 4.5, ZS + 0.2))
	letras("PAPELARIA ESTRELA", Vector3(-79.0, 4.04, ZS - 0.19), PI, 0.46, liso(Color("e8d48a"), 0.45, 0.35), 0.06)
	# vitrine: material de um ano letivo que não começou
	var vx := -83.0
	for i in 5:
		quadro("esc_desenhos.jpg", Vector3(vx - 2.2 + i * 1.1, 1.75 + 0.16 * (i % 2), ZS + 0.62), PI, Vector2(0.78, 0.585), {"grade": Vector2i(4, 3), "i": [0, 6, 8, 2, 11][i], "gira": 0.05 * (i - 2)})
		modelo("f02_mochila_infantil", Vector3(vx - 2.1 + i * 1.05, 0.752, ZS + 0.42), PI + 0.3 * sin(i * 2.0), {"bruto": true, "colide": ""})
	placa("VOLTA ÀS AULAS", Vector3(vx, 2.55, ZS + 0.92), PI, 0.27, Color("8a2a20"), "PatrickHand")
	luz(Vector3(vx, 2.55, ZS + 0.75), Color("ffdca0"), 1.3, 4.2)
	placa("FECHADO", Vector3(-76.1, 1.62, ZS - 0.02), PI, 0.17, Color("d8d0b8"), "SpecialElite-Regular")
	interagir(Vector3(-79.2, 1.5, ZS - 0.7), Vector3(9.0, 1.9, 1.0), "PAPELARIA — OLHAR", _ver_papelaria)


func _ver_ponto() -> void:
	main.anotar("ponto_e1", "Desci do carrossel num ponto de ônibus. O céu é uma cúpula pintada a 40 metros. Deu pra ver a emenda da tinta.")
	await main.ler("Ponto de ônibus", "O carrossel parou de girar feito gente educada e me deixou na calçada, com a câmera na mão.\n\nNoite, poste, garoa. Lá em cima, o céu é uma cúpula pintada a quarenta metros. Tem nuvem, tem lua, tem estrela de tinta. E tem emenda: dá pra ver onde a tinta acaba.\n\nO horário do 13 tem dezesseis linhas. Todas dizem 07:13.", ["res://assets/fita02/tex/esc_linha13.jpg"], {"papel": "papel_velho"})


func _ver_onibus() -> void:
	main.legenda("O 13. Farol aceso, motor frio, ninguém no volante. A tinta do pneu nunca encostou no chão.", 4.2)


func _ver_papelaria() -> void:
	main.anotar("papelaria_e2", "Papelaria Estrela: cortina de aço fechada, cartaz de volta às aulas. Bati: o eco foi de rua vazia, não de loja.")
	await main.ler("Papelaria Estrela", "Cortina de aço fechada até o chão. Na vitrine acesa, um cartaz desbotado: VOLTA ÀS AULAS. Mochilas novas, com o preço ainda na alça.\n\nBati na porta. O eco foi longo demais pra uma papelaria de bairro. Como se atrás daquela parede não tivesse loja nenhuma. Só mais rua.", [], {"papel": "papel_velho"})


# ================================================================= a torre, vista da rua
func _torre_por_fora() -> void:
	var t := TOR
	var tij := pbr("dark_brick_wall", 2.0, Color("e8cdb4"))
	var ped := pbr("concrete_wall_006", 2.0, Color("b8ae9a"))
	# quatro paredes; a da rua para no mostrador, que é uma peça com o furo redondo
	parede(t + Vector3(-4.3, 0, 4.5), t + Vector3(-4.3, 0, -4.5), 15.0, 0.4, tij)
	parede(t + Vector3(-4.1, 0, -4.3), t + Vector3(4.5, 0, -4.3), 22.0, 0.4, tij)
	parede(t + Vector3(4.3, 0, -4.1), t + Vector3(4.3, 0, 4.1), 22.0, 0.4, tij)
	parede(t + Vector3(4.5, 0, 4.3), t + Vector3(-4.1, 0, 4.3), 22.0, 0.4, tij)
	modelo("f02_torre_mostrador", t + Vector3(-4.5, 15.0, 0), -PI * 0.5, {"bruto": true, "colide": "malha"})
	por("f02_torre_topo", t + Vector3(0, 22.0, 0), 0.0)
	for q: Array in [[-1, -1], [-1, 1], [1, -1], [1, 1]]:           # cunhais
		caixa(Vector3(0.58, 22.0, 0.58), t + Vector3(4.40 * q[0], 11.0, 4.40 * q[1]), ped, false)
	for y: float in [0.45, 5.2, 10.2, 14.9]:           # cintas, só por fora
		var h := 0.9 if y < 1.0 else 0.28
		for s: float in [-1.0, 1.0]:
			caixa(Vector3(9.5, h, 0.24), t + Vector3(0, y, 4.60 * s), ped, false)
			caixa(Vector3(0.24, h, 9.5), t + Vector3(4.60 * s, y, 0), ped, false)
	for y: float in [6.2, 11.0]:
		por("f02_esc_janela", t + Vector3(-4.5, y, 0), -PI * 0.5)
		for s: float in [-1.0, 1.0]:
			por("f02_esc_janela", t + Vector3(0, y, 4.5 * s), 0.0 if s > 0.0 else PI)
	# a porta que não abre por aqui
	caixa(Vector3(0.12, 2.7, 1.7), t + Vector3(-4.52, 1.35, 0), _nog(), false)
	for z: float in [-0.98, 0.98]:
		caixa(Vector3(0.30, 2.9, 0.26), t + Vector3(-4.55, 1.45, z), ped, false)
	caixa(Vector3(0.40, 0.34, 2.5), t + Vector3(-4.58, 2.98, 0), ped, false)
	caixa(Vector3(0.9, 0.16, 3.0), t + Vector3(-4.9, 0.08, 0), ped)
	placa("TORRE DO RELÓGIO", t + Vector3(-4.80, 3.02, 0), -PI * 0.5, 0.17, Color("3a3028"), "Oswald")
	placa("acesso pelo teatro", t + Vector3(-4.60, 1.75, 0), -PI * 0.5, 0.12, Color("d8ccb0"), "SpecialElite-Regular")
	interagir(t + Vector3(-4.9, 1.4, 0), Vector3(0.9, 2.2, 1.8), "PORTA DA TORRE — EMPURRAR", func() -> void:
		main.tocar("trancado", -10.0)
		main.legenda("Não abre pela rua. A plaquinha diz: acesso pelo teatro.", 3.4))
	_mostrador(t + Vector3(-4.5, 18.3, 0))
	luz(t + Vector3(-8.5, 18.0, 0), Color("ffdc9a"), 2.2, 15.0)
	luz(t + Vector3(-7.0, 2.6, 0), Color("ffd49a"), 0.9, 7.0)
	for z: float in [-3.6, 3.6]:                       # dois refletores de jardim lavam a torre de baixo para cima
		var p := t + Vector3(-10.5, 0.30, z)
		caixa(Vector3(0.34, 0.26, 0.42), p, liso(Color("23282a"), 0.5, 0.5), false, Vector3(0, 0, -0.9))
		foco(p, t + Vector3(-4.5, 13.0, z * 0.35), Color("ffcf94"), 15.0, 26.0, 30.0, false)
	# muros que fecham o fim da rua, dos dois lados da torre, e o passadiço que a liga à escola
	var mur := pbr("dark_brick_wall", 2.4, Color("b89c88"))
	for q: Array in [[Vector3(70.4, 0, -20.0), Vector3(70.4, 0, ZN - 0.4)], [Vector3(70.4, 0, 0.0), Vector3(70.4, 0, -11.0)]]:
		parede(q[0], q[1], 5.0, 0.4, mur, [], {"cornija": gesso(Color("a49a88"))})
	for i in 3:
		por("f02_passarela_esc", Vector3(74.5, 9.0, -9.3 + i * 4.0), 0.0)
	luz(Vector3(74.5, 11.0, -5.5), Color("cfe0ff"), 0.8, 7.0)


## Vidro, aro e ponteiros. Da rua o vidro é leitoso e aceso; de dentro, dá para ver a rua através dele.
func _mostrador(c: Vector3) -> void:
	var yaw := -PI * 0.5
	por("f02_relogio_aro", c, yaw)
	var q := QuadMesh.new()
	q.size = Vector2(5.1, 5.1)
	for s: float in [1.0, -1.0]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/fita02/mostrador.gdshader" if s > 0.0 else "res://shaders/fita02/mostrador_dentro.gdshader")
		var mi := malha(q, Transform3D(_b(yaw if s > 0.0 else -yaw), c + Vector3(0.10 if s > 0.0 else 0.13, 0, 0)), m)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var n := Node3D.new()
	n.position = c + Vector3(-0.10, 0, 0)
	n.rotation.y = yaw
	add_child(n)
	var h := cena("f02_ponteiro_h").instantiate() as Node3D
	var m2 := cena("f02_ponteiro_m").instantiate() as Node3D
	m2.position.z = 0.07
	n.add_child(h)
	n.add_child(m2)
	_relogios.append({"h": h, "m": m2, "sinal": -1.0})
	bloqueio(Vector3(0.12, 5.4, 5.4), c + Vector3(0.12, 0, 0), Vector3.ZERO, true)


# ================================================================= e3 · Fachada e portão
const COLUNAS := [3.2, 7.6, 12.0, 16.4, 20.8, 25.2, 29.6, 35.4, 40.2, 44.6, 49.0, 53.4, 57.8, 62.2, 66.6]
const FILAS := [1.35, 5.5, 9.8]


func _fachada_portao() -> void:
	var reb := gesso(Color("c9ae86"))
	var ped := pbr("concrete_wall_006", 2.4, Color("b8ae9a"))
	parede(Vector3(0.0, 0, 0.0), Vector3(80.0, 0, 0.0), 13.6, 0.5, reb, [{"em": 32.5, "larg": 5.0, "alt": 4.75}, {"em": 25.0, "larg": 1.3, "alt": 2.2}],
		{"rodape": ped, "alt_rodape": 1.0, "cornija": ped})
	for y: float in [4.55, 8.95]:
		for z: float in [-0.29, 0.29]:
			caixa(Vector3(80.0, 0.20, 0.10), Vector3(40.0, y, z), ped, false)
	caixa(Vector3(80.4, 0.30, 1.10), Vector3(40.0, 13.72, 0), ped, false)
	for i in 20:                                       # platibanda com pináculos
		caixa(Vector3(0.7, 1.1, 0.5), Vector3(2.0 + i * 4.0, 14.4, 0), ped, false)
		esfera(Vector3(0.24, 0.30, 0.24), Vector3(2.0 + i * 4.0, 15.15, 0), ped)
	caixa(Vector3(80.0, 0.62, 0.26), Vector3(40.0, 14.2, 0), reb, false)
	for i in 10:                                       # pilastras (a guarita encosta entre 22 e 28)
		var px := [0.6, 5.4, 9.8, 14.2, 18.6, 42.4, 46.8, 51.2, 55.6, 60.0][i] as float
		caixa(Vector3(0.62, 13.0, 0.12), Vector3(px, 6.6, -0.31), ped, false)
	for x: float in COLUNAS:
		for r in 3:
			if (r == 0 and x > 22.0 and x < 37.0) or (r == 1 and x > 28.0 and x < 37.0):
				continue
			por("f02_esc_janela", Vector3(x, FILAS[r], -0.25), PI)
			if x > 36.0:                               # as mesmas janelas, vistas do pátio
				por("f02_esc_janela", Vector3(x, FILAS[r], 0.25), 0.0)
	# o portal, o letreiro e o portão de duas folhas
	por("f02_esc_portal", Vector3(32.5, 0.0, -0.25), PI)
	for s: float in [-1.0, 1.0]:
		bloqueio(Vector3(0.9, 5.0, 1.1), Vector3(32.5 + s * 3.15, 2.5, -0.95))
		luz(Vector3(32.5 + s * 3.75, 2.7, -1.5), Color("ffc87a"), 1.5, 7.5, s > 0.0)
	letras("ESCOLA  PGPM", Vector3(32.5, 7.35, -0.30), PI, 0.86, liso(Color("4a3a28"), 0.45, 0.4), 0.10)
	placa("LER SEM ERRAR  ·  DESDE 5899", Vector3(32.5, 6.75, -0.27), PI, 0.24, Color("5a4a38"), "Oswald")
	for k in 2:
		porta(Vector3(31.25 if k == 0 else 33.75, 0, 0.0), 0.0, {"nome": "PORTÃO", "larg": 2.5, "alt": 3.4, "folha": "f02_esc_portao", "abre": 1 if k == 0 else -1,
			"tranca": _pode_corrente, "id": "portao_e3", "aviso": "A corrente tá por dentro, do outro lado. Esse portão não abre por aqui."})
	var elo := TorusMesh.new()
	elo.inner_radius = 0.026
	elo.outer_radius = 0.046
	elo.rings = 14
	elo.ring_segments = 8
	var aco := liso(Color("8a8f96"), 0.35, 0.8)
	for i in 21:                                       # a corrente, por dentro
		var u := i / 20.0
		peca(elo, Transform3D(Basis.from_euler(Vector3(PI * 0.5 if i % 2 == 0 else 0.0, 0, 0.5 * (0.5 - u) * 2.0)).scaled_local(Vector3(1.5, 1, 1)), Vector3(31.75 + 1.5 * u, 1.30 - 0.34 * sin(PI * u), 0.10)), aco, "corrente")
	caixa(Vector3(0.13, 0.15, 0.06), Vector3(32.5, 0.86, 0.12), liso(Color("b89040"), 0.35, 0.7), false, Vector3.ZERO, "corrente")
	# a frente da quadra coberta, encostada na escola
	var blo := pbr("concrete_block_wall", 2.8, Color("b9b094"), {"so_relevo": true})
	parede(Vector3(-16.2, 0, 0.0), Vector3(0.0, 0, 0.0), 11.0, 0.4, blo, [{"em": 7.2, "larg": 3.2, "alt": 3.2}], {"rodape": gesso(VERDE, 0.55), "alt_rodape": 2.2, "cornija": ped})
	parede(Vector3(-16.2, 0, 6.0), Vector3(-16.2, 0, 0.0), 11.0, 0.4, blo, [], {"cornija": ped})
	caixa(Vector3(3.2, 3.2, 0.10), Vector3(-9.0, 1.6, 0.0), pbr("painted_metal_shutter", 1.3, Color("8a969a")))
	placa("QUADRA COBERTA  ·  ENTRADA LATERAL", Vector3(-9.0, 3.75, -0.22), PI, 0.36, Color("4a3828"), "Oswald")
	for i in 5:                                        # janelas altas de basculante, acesas por dentro
		caixa(Vector3(2.0, 1.5, 0.05), Vector3(-14.2 + i * 3.1, 8.6, -0.19), liso(Color("d8c890"), 0.4, 0.0, 0.35), false)
		for k in 3:
			caixa(Vector3(2.1, 0.07, 0.09), Vector3(-14.2 + i * 3.1, 7.88 + k * 0.72, -0.21), ped, false)
		for k in 4:
			caixa(Vector3(0.06, 1.5, 0.08), Vector3(-15.2 + i * 3.1 + k * 0.667, 8.6, -0.21), ped, false)
	luz(Vector3(-9.0, 4.3, -1.4), Color("ffd49a"), 1.4, 7.5)
	# a janela acesa: uma só, que muda de lugar
	for q: Array in [[7.6, 1], [20.8, 2], [44.6, 0], [53.4, 1], [62.2, 2], [40.2, 1], [12.0, 2]]:
		_janelas.append({"em": Vector3(q[0], FILAS[q[1]], -0.25)})
	var mj := ShaderMaterial.new()
	mj.shader = load("res://shaders/fita02/janela_acesa.gdshader")
	mj.set_shader_parameter("sombra", load(TEX_PROPRIA + "esc_silhueta.png"))
	var qj := QuadMesh.new()
	qj.size = Vector2(1.5, 2.3)
	_jan_no = malha(qj, Transform3D(_b(PI), Vector3.ZERO), mj)
	_jan_no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_jan_luz = luz(Vector3.ZERO, Color("ffb860"), 1.6, 7.5)
	interagir(Vector3(44.6, 2.3, -0.7), Vector3(2.4, 2.8, 0.7), "JANELA ACESA — OLHAR", _ver_janela)
	zona("e3", Vector3(35, 20, -13), Vector3(70, 40, 28), {"piso": "concrete", "eco": [0.68, 0.42, 0.08, 0.85], "amb": "amb_rua", "amb_db": -15.0})
	zona("e3", Vector3(75, 20, -13), Vector3(10, 40, 28), {"piso": "concrete", "eco": [0.68, 0.42, 0.08, 0.85], "amb": "amb_rua", "amb_db": -15.0})


var _jan_no: MeshInstance3D


func _ver_janela() -> void:
	main.pista("e2", "e9")
	main.anotar("janela_e3", "A escola tem sempre uma janela acesa, e ela muda de lugar: a Professora muda de sala quando ninguém tá olhando.")
	await main.ler("Janela acesa", "A escola tem três andares de janelas apagadas. Só uma está acesa: luz quente, de lâmpada velha.\n\nAtrás do vidro, uma sombra comprida escreve num quadro que eu não vejo. Piscou. A luz mudou de janela, e de andar.\n\nSempre uma, nunca duas. É a única luz da escola inteira. Se eu decorar em que janela ela tá, eu sei em que sala a Professora tá.", [], {"papel": "papel_velho"})


# ================================================================= e4 · Guarita do vigia
func _guarita() -> void:
	var fora := gesso(Color("b9a07a"))
	var dentro := gesso(Color("9fae9c"), 0.6)
	var mol := liso(Color("e6dec8"), 0.5)
	var vd := vidro(Color(0.62, 0.74, 0.74, 0.12))
	_quarto(22.0, -3.0, 28.0, 0.0, 2.9, fora, {"sem_piso": true, "teto": forro(Color("cfc8b0"), 0.08), "rodape": pbr("concrete_wall_006", 2.4, Color("b8ae9a")), "alt_rodape": 0.5, "moldura": mol, "larg_moldura": 0.07},
		{"n": [{"em": 3.0, "larg": 1.3, "alt": 2.15}, {"em": 5.0, "larg": 1.4, "alt": 1.05, "base": 1.05}, {"em": 1.15, "larg": 1.3, "alt": 1.05, "base": 1.05}], "e": [{"em": 1.5, "larg": 1.9, "alt": 1.05, "base": 1.05}]}, "s")
	for q: Array in [[Vector3(27.0, 1.575, -3.0), 0.0, 1.4], [Vector3(23.15, 1.575, -3.0), 0.0, 1.3], [Vector3(28.0, 1.575, -1.5), PI * 0.5, 1.9]]:
		caixa(Vector3(q[2], 1.05, 0.012), q[0], vd, false, Vector3(0, q[1], 0), "vidro")
	caixa(Vector3(6.9, 0.16, 3.9), Vector3(25.0, 3.28, -1.75), pbr("concrete_wall_006", 2.4, Color("a8a090")), false)
	caixa(Vector3(5.7, 0.012, 2.7), Vector3(25.0, 0.127, -1.5), pbr("old_linoleum_flooring_01", 1.8, Color("a8a48e")), false)
	for q: Array in [[23.18, 2.34, 0.0, 2.9], [26.82, 2.34, 0.0, 2.9], [25.0, 1.3, 2.2, 2.9]]:      # reboco de dentro no fundo da guarita
		caixa(Vector3(q[1], float(q[3]) - float(q[2]), 0.02), Vector3(q[0], (float(q[2]) + float(q[3])) * 0.5, -0.255), dentro, false)
	placa("VIGIA", Vector3(25.0, 2.48, -3.17), PI, 0.20, Color("4a3a28"), "Oswald")
	_porta(Vector3(25.0, 0.12, -3.0), "x", 1.2, {"nome": "GUARITA", "id": "porta_guarita", "alt": 2.02, "vira": true})
	_porta(Vector3(25.0, 0.0, 0.0), "x", 1.2, {"nome": "PORTA DA QUADRA", "tranca": "chave_quadra", "id": "porta_e5", "alt": 2.16, "aviso": "Trancada. A chave da quadra tá no quadro, do lado de dentro."})
	por("f02_calha", Vector3(25.0, 2.9, -1.5), 0.0, Vector3(1.0, 0.5, 1.0))
	luz(Vector3(25.0, 2.45, -1.5), Color("d8e8f0"), 1.5, 6.5, true)
	# mesa do vigia: monitor ao vivo, café morno, rádio, jornal
	modelo("metal_office_desk", Vector3(22.85, 0.12, -1.45), PI * 0.5, {"alt": 0.78})
	modelo("lab_office_chair", Vector3(23.9, 0.12, -1.35), -1.2, {"alt": 0.95})
	modelo("crt_tv", Vector3(22.75, 0.90, -1.55), PI * 0.5, {"alt": 0.56, "colide": ""})
	_monitor(Vector3(22.75, 0.90, -1.55))
	modelo("f02_caneca", Vector3(23.1, 0.90, -0.85), 0.5, {"bruto": true, "colide": ""})
	particulas("fumaca", Vector3(23.1, 1.02, -0.85), Vector3(0.05, 0.02, 0.05), 8)
	modelo("f02_telefone", Vector3(23.05, 0.90, -2.15), PI * 0.5 + 0.2, {"bruto": true, "colide": ""})
	interagir(Vector3(23.15, 1.2, -1.55), Vector3(0.7, 0.8, 0.8), "MONITOR DA GUARITA — OLHAR", _ver_monitor)
	quadro("esc_cartazes.jpg", Vector3(22.17, 1.95, -2.35), PI * 0.5, Vector2(0.50, 0.71), {"grade": Vector2i(4, 2), "i": 1})
	# quadro de chaves
	var qz := -0.275
	caixa(Vector3(1.62, 0.86, 0.04), Vector3(26.75, 1.62, qz), _nog(), false)
	caixa(Vector3(1.74, 0.07, 0.07), Vector3(26.75, 2.08, qz - 0.01), _nog(), false)
	for k in 3:
		var kx: float = 27.25 - k * 0.5
		cilindro(0.010, 0.07, Vector3(kx, 1.86, qz - 0.05), liso(Color("c9a048"), 0.3, 0.8), false, Vector3(PI * 0.5, 0, 0))
		caixa(Vector3(0.36, 0.11, 0.012), Vector3(kx, 1.36, qz - 0.025), liso(Color("e8dcc0"), 0.7), false)
		placa(["PORTÃO", "QUADRA", "TORRE"][k], Vector3(kx, 1.36, qz - 0.034), PI, 0.075, Color("2a2018"), "Oswald")
	interagir(Vector3(27.1, 1.62, -0.62), Vector3(0.62, 0.8, 0.5), "QUADRO DE CHAVES — OLHAR", _ver_chaves)
	var chave := modelo("f02_chave", Vector3(26.75, 1.735, qz - 0.055), PI, {"bruto": true, "esc": 1.25, "colide": ""})
	pegar("chave_quadra", Vector3(26.62, 1.70, -0.62), Vector3(0.36, 0.44, 0.44), chave, _pegou_chave)
	zona("e4", Vector3(25, 2.2, -1.5), Vector3(6, 4.4, 3), {"piso": "tile", "eco": [0.22, 0.8, 0.02, 0.4], "amb": "amb_rua", "amb_db": -25.0})


## O monitor mostra o portão agora. E quem está atrás dele, que a olho nu não está.
func _monitor(tv: Vector3) -> void:
	_mon_vp = SubViewport.new()
	_mon_vp.size = Vector2i(400, 300)
	_mon_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_mon_vp)
	var cam := Camera3D.new()
	cam.fov = 58.0
	cam.cull_mask = 0xFFFFF & ~CAMADA_FOTO
	_mon_vp.add_child(cam)
	cam.look_at_from_position(Vector3(36.6, 4.5, -6.4), Vector3(32.3, 1.1, 0.4))
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("05070a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b9c8e0")
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.3
	cam.environment = env
	tela(_mon_vp.get_texture(), tv + Vector3(0.24, 0.315, 0), PI * 0.5, Vector2(0.385, 0.30), {"mono": true, "chuvisco": 0.16, "brilho": 1.5})
	placa("CAM 1  07:13", tv + Vector3(0.247, 0.205, 0.07), PI * 0.5, 0.028, Color("d8f0d0"), "SpecialElite-Regular", 1.4)
	luz(tv + Vector3(0.55, 0.35, 0), Color("a8c8ff"), 0.55, 2.4)
	if not main.tem("chave_quadra"):
		_visita = _pessoa("cri_professora", Vector3(32.5, 0.0, 1.5), PI, "parado", Fita02Espelhos.CAMADA_ESPELHO)


var _visita: Node3D
var _vento: Node3D


func _ver_monitor() -> void:
	main.anotar("guarita_e4", "Guarita: monitor ligado no portão, café morno, ninguém. Relógio da tela: 07:13.")
	await main.ler("Monitor da guarita", "Um monitor de tubo, ligado, chiando. A imagem é do portão, vista de cima: o portão fechado, a corrente, a rua vazia.\n\nNo canto da tela, o horário: 07:13.\n\nTem alguém alto parado do lado de dentro do portão. Eu passei por esse portão agora. Não tinha ninguém.\n\nO vigia não está em lugar nenhum. O café ainda está morno.", [ImageTexture.create_from_image(_mon_vp.get_texture().get_image())] if DisplayServer.get_name() != "headless" and _visita != null else [], {"papel": "papel_velho"})


func _ver_chaves() -> void:
	await main.ler("Quadro de chaves", "Um quadro de madeira com ganchos e plaquinhas.\n\nPORTÃO: gancho vazio.\nQUADRA: tem uma chave, com um penduricalho de plástico.\nTORRE: vazio também.\n\nA chave do portão não está aqui. Claro que não está.", [], {"papel": "papel_velho"})


func _pegou_chave() -> void:
	if _visita != null:
		_visita.queue_free()
		_visita = null
	main.falas([["A chave da quadra. Chaveiro de plástico, do tamanho de uma unha.", 2.8], ["A do portão sumiu do gancho bem na semana em que eu vim. Que conveniente.", 3.0]])
	_atualizar_objetivo()


# ================================================================= e5 · Quadra coberta (+ e7 Barraca 4)
func _quadra() -> void:
	var bloco_c := pbr("concrete_block_wall", 2.8, Color("b9b094"), {"so_relevo": true})
	var faixa := gesso(VERDE, 0.55)
	var ferro := liso(Color("4a5a56"), 0.55, 0.4)
	piso(-16.0, 0.0, 28.0, 30.0, 0.0, pbr("concrete_floor_painted", 3.2, Color("5f7f6e"), {"rug": 0.45, "so_relevo": true}), 0.4)
	teto(-16.0, 0.0, 28.0, 30.0, 11.0, pbr("corrugated_iron", 3.4, Color("8a9294")), 0.25)
	var o := {"rodape": faixa, "alt_rodape": 2.2}
	parede(Vector3(-16.0, 0, 30.0), Vector3(-16.0, 0, 0.0), 11.0, 0.4, bloco_c, [], o)
	parede(Vector3(28.0, 0, 30.0), Vector3(-16.0, 0, 30.0), 11.0, 0.4, bloco_c, [], o)
	parede(Vector3(28.0, 0, 0.0), Vector3(28.0, 0, 30.0), 11.0, 0.4, bloco_c, [{"em": 10.0, "larg": 2.6, "alt": 2.6}], {"rodape": faixa, "alt_rodape": 2.2, "moldura": ferro})
	for q: Array in [[12.17, 24.34, 0.0, 2.2, 0], [26.83, 2.34, 0.0, 2.2, 0], [14.0, 28.0, 2.2, 11.0, 1]]:      # avesso da fachada, do lado da quadra
		caixa(Vector3(q[1], float(q[3]) - float(q[2]), 0.03), Vector3(q[0], (float(q[2]) + float(q[3])) * 0.5, 0.265), faixa if q[4] == 0 else bloco_c, false)
	# treliças de verdade: banzos, montantes e diagonais
	for k in 6:
		var z := 2.5 + k * 5.0
		for y: float in [9.4, 10.8]:
			caixa(Vector3(43.6, 0.12, 0.14), Vector3(6.0, y, z), ferro, false)
		for i in 15:
			var x := -15.0 + i * 3.0
			caixa(Vector3(0.07, 1.4, 0.07), Vector3(x, 10.1, z), ferro, false)
			if i < 14:
				caixa(Vector3(3.30, 0.06, 0.06), Vector3(x + 1.5, 10.1, z), ferro, false, Vector3(0, 0, 0.436 if i % 2 == 0 else -0.436))
	for x: float in [-15.6, 27.6]:
		for k in 6:
			caixa(Vector3(0.30, 11.0, 0.34), Vector3(x, 5.5, 2.5 + k * 5.0), ferro, false)
	# refletores: três acesos, um que falha
	for q: Array in [[-7.0, 7.0, 1], [7.0, 7.0, 1], [21.0, 7.5, 2], [-7.0, 22.0, 0], [15.0, 20.0, 1]]:
		var p := Vector3(q[0], 8.3, q[1])
		cilindro(0.012, 1.1, p + Vector3(0, 0.65, 0), liso(Color("1a1a1c"), 0.6), false)
		cilindro(0.40, 0.42, p, liso(Color("2a3032"), 0.5, 0.4), false, Vector3.ZERO, 0.10)
		cilindro(0.33, 0.02, p - Vector3(0, 0.20, 0), liso(Color("fff0cc"), 0.4, 0.0, 4.0 if q[2] > 0 else 0.05), false)
		if q[2] > 0:
			var l := foco(p - Vector3(0, 0.25, 0), p - Vector3(0, 8.0, 0.02), Color("ffeccb"), 20.0, 17.0, 62.0, q[2] == 1)
			facho(p - Vector3(0, 0.22, 0), p - Vector3(0, 7.9, 0), 0.34, 5.6, Color("ffeccb"), 0.045, 1.1)
			luz(p - Vector3(0, 1.0, 0), Color("ffeccb"), 2.0, 19.0)
			if q[2] == 2:
				_pisca(l)
	# a quadra pintada, as traves e as tabelas
	quadro("esc_quadra.png", Vector3(-2.0, 0.012, 7.1), 0.0, Vector2(23.0, 13.1), {"macio": true, "deitada": true})
	for s: float in [-1.0, 1.0]:
		modelo("f02_trave", Vector3(-2.0 + s * 11.5, 0, 7.1), -s * PI * 0.5, {"bruto": true, "colide": ""})
		for z: float in [-1.5, 1.5]:
			bloqueio(Vector3(0.12, 2.1, 0.12), Vector3(-2.0 + s * 11.5, 1.05, 7.1 + z))
	por("f02_tabela", Vector3(-15.4, 0, 7.1), PI * 0.5)
	bloqueio(Vector3(0.4, 4, 0.8), Vector3(-15.3, 2, 7.1))
	# placar e a frase da casa
	caixa(Vector3(0.10, 1.5, 4.2), Vector3(27.74, 5.6, 19.0), liso(Color("16201c"), 0.6), false)
	placa("CASA  07", Vector3(27.68, 5.9, 20.0), -PI * 0.5, 0.46, Color("ffb648"), "Oswald", 1.6)
	placa("VISITA  13", Vector3(27.68, 5.9, 18.0), -PI * 0.5, 0.46, Color("ffb648"), "Oswald", 1.6)
	placa("LEITURA NÃO É CORRIDA", Vector3(6.0, 7.2, 29.78), PI, 1.1, Color("8a3a30"), "Oswald")
	# material de educação física
	modelo("traffic_cones", Vector3(-13.8, 0, 24.0), 0.4)
	for i in 4:
		modelo("f02_bola", Vector3(-14.6 + 0.26 * i, 0.11, 20.6 + 0.3 * sin(i * 2.0)), i * 1.3, {"bruto": true, "colide": ""})
	for i in 5:
		caixa(Vector3(1.2, 0.07, 2.0), Vector3(-14.4, 0.04 + i * 0.075, 27.4), gesso([Color("3a5a7a"), Color("7a3a34")][i % 2]), i == 4, Vector3(0, 0.02 * (i - 2), 0))
	por("f02_banco_praca", Vector3(-14.9, 0, 14.6), PI * 0.5, Vector3.ONE, "caixa")
	_arquibancada()
	_bola = modelo("f02_bola", Vector3(-4.0, 0.11, 10.0), 0.4, {"bruto": true, "colide": ""})
	zona("e5", Vector3(6, 6, 15), Vector3(44, 12, 30), {"piso": "concrete", "eco": [0.62, 0.45, 0.04, 0.7], "amb": "amb_escola", "amb_db": -16.0})


## Dezesseis degraus de concreto com bancos de tábua, um corredor no meio e o patamar da barraca em cima.
func _arquibancada() -> void:
	var con := pbr("concrete_wall_006", 2.2, Color("a8a090"))
	var tab := pbr("weathered_planks", 1.4, Color("8fae9c"))
	for i in 16:
		var top := 0.25 * (i + 1)
		caixa(Vector3(26.0, top, 0.5), Vector3(15.0, top * 0.5, 14.25 + i * 0.5), con, false)
		if i % 2 == 1:
			for q: Array in [[5.9, 7.0], [20.3, 14.6]]:
				caixa(Vector3(q[1], 0.045, 0.30), Vector3(q[0], top + 0.40, 14.22 + i * 0.5), tab, false)
				for k in int(q[1] / 1.8) + 1:
					caixa(Vector3(0.06, 0.38, 0.24), Vector3(q[0] - q[1] * 0.5 + 0.2 + k * (q[1] - 0.4) / int(q[1] / 1.8), top + 0.19, 14.22 + i * 0.5), liso(Color("3a4440"), 0.5, 0.4), false)
	caixa(Vector3(26.0, 0.25, 8.0), Vector3(15.0, 3.875, 26.0), con, true)
	caixa(Vector3(0.25, 4.0, 8.0), Vector3(2.0, 2.0, 26.0), con)
	guarda(Vector3(2.05, 4.0, 22.3), Vector3(2.05, 4.0, 29.7), liso(Color("3a4440"), 0.5, 0.4), null, 1.0)
	for x: float in [9.6, 12.8]:                       # corrimão do corredor
		guarda(Vector3(x, 0.35, 14.4), Vector3(x, 4.0, 21.7), liso(Color("c8a040"), 0.45, 0.4), null, 0.95, 2.4)
	var ang := atan2(4.0, 8.0)
	var b := _b(PI) * Basis(Vector3.RIGHT, ang)
	var hip := sqrt(80.0) + 0.12
	bloqueio(Vector3(3.2, 0.3, hip), Vector3(11.2, 2.0, 18.0) - b.y * 0.15, b.get_euler())
	for q: Array in [[5.8, 7.6], [20.4, 15.2]]:        # nas fileiras de banco ninguém anda
		bloqueio(Vector3(q[1], 0.3, hip), Vector3(q[0], 2.75, 18.0) - b.y * 0.15, b.get_euler())
		bloqueio(Vector3(q[1], 0.9, 0.2), Vector3(q[0], 0.45, 14.1))
	bloqueio(Vector3(0.2, 4.0, 8.2), Vector3(2.05, 2.0, 18.0))


func _barraca4() -> void:
	var y := 4.0
	barraca(Vector3(11.0, y, 26.2), 0.0)
	modelo("wooden_crate_01", Vector3(13.7, y, 25.2), 0.3, {"alt": 0.40})
	modelo("f02_lampiao", Vector3(13.7, y + 0.40, 25.2), 0.4, {"bruto": true, "colide": ""})
	modelo("wooden_stool_01", Vector3(13.2, y, 26.6), 0.0, {"alt": 0.45})
	modelo("f02_livro_aberto", Vector3(13.2, y + 0.46, 26.6), 0.5, {"bruto": true, "colide": ""})
	interagir(Vector3(13.2, y + 0.6, 26.6), Vector3(0.8, 0.6, 0.7), "CADERNO DA BARRACA — LER", _ler_caderno)
	modelo("vintage_suitcase", Vector3(8.6, y, 25.0), 0.5, {"alt": 0.46, "colide": ""})
	modelo("wicker_basket_02", Vector3(14.6, y, 27.8), 0.3, {"alt": 0.34})
	# varal de lâmpadas entre dois mastros
	for x: float in [7.6, 14.8]:
		cilindro(0.03, 2.3, Vector3(x, y + 1.15, 24.0), _nog(), false)
	fio(Vector3(7.6, y + 2.25, 24.0), Vector3(14.8, y + 2.25, 24.0), 0.35, 0.008)
	for i in 8:
		var u := (i + 0.5) / 8.0
		esfera(Vector3(0.035, 0.05, 0.035), Vector3(lerpf(7.6, 14.8, u), y + 2.25 - 0.35 * 4.0 * u * (1.0 - u) - 0.06, 24.0), liso([Color("ffc070"), Color("ff9a70"), Color("ffe0a0")][i % 3], 0.4, 0.0, 3.0))
	luz(Vector3(11.2, y + 1.9, 24.3), Color("ffc080"), 1.6, 7.0, true)
	luz(Vector3(13.6, y + 0.9, 25.6), Color("ffb060"), 0.8, 3.0)
	quadro("esc_desenhos.jpg", Vector3(11.0, y + 2.1, 29.78), PI, Vector2(1.2, 0.9), {"grade": Vector2i(4, 3), "i": 3, "gira": 0.04})
	zona("e7", Vector3(11, 8.2, 26), Vector3(10, 8.4, 7), {"piso": "concrete", "eco": [0.40, 0.7, 0.03, 0.5], "amb": "mus_barraca", "amb_db": -18.0})


func _ler_caderno() -> void:
	main.anotar("caderno_e7", "Caderno da Barraca 4: quando a Professora escreve no quadro, dá pra andar; quando vira, para. O giz para de riscar um pouco antes. E: “A 009 lia melhor que todo mundo. Foi por isso.”")
	await main.ler("Caderno da Barraca 4", "Um caderno aberto em cima do banquinho. Letra apressada, a lápis:\n\n“Dia 4. A escola acorda às 07h13. Não é sino, é o relógio. Quando ela escreve no quadro, dá pra andar. Quando vira, para. Se andar, ela vê. O giz cala um segundo antes. Presta atenção no giz.”\n\nEmbaixo, outra linha, mais funda no papel:\n\n“A 009 lia melhor que todo mundo. Foi por isso.”", [], {"letra": "mao", "papel": "papel_pautado"})
	_atualizar_objetivo()


# ================================================================= e6 · Pátio do recreio
func _patio() -> void:
	var tij := pbr("dark_brick_wall", 2.4, Color("b89c88"))
	piso(28.0, 0.25, 80.0, 40.0, 0.0, _asfalto("concrete_pavers", 2.0, Color("d6d2c6"), 0.38), 0.4)
	var cap := {"cornija": gesso(Color("a49a88"))}
	parede(Vector3(80.0, 0, 14.0), Vector3(80.0, 0, 40.0), 7.0, 0.4, gesso(Color("c4a47c")), [], {"rodape": gesso(VERDE, 0.6), "alt_rodape": 1.2, "cornija": gesso(Color("a49a88"))})
	parede(Vector3(80.0, 0, 40.0), Vector3(72.0, 0, 40.0), 7.0, 0.4, tij, [], cap)
	parede(Vector3(42.0, 0, 40.0), Vector3(28.0, 0, 40.0), 7.0, 0.4, tij, [], cap)
	parede(Vector3(28.0, 0, 40.0), Vector3(28.0, 0, 30.0), 7.0, 0.4, tij, [], cap)
	# mural de azulejo com os desenhos da turma
	for i in 5:
		quadro("esc_desenhos.jpg", Vector3(79.77, 3.0, 17.4 + i * 4.6), -PI * 0.5, Vector2(4.0, 3.0), {"grade": Vector2i(4, 3), "i": [4, 5, 10, 1, 9][i], "tinta": Color(0.86, 0.85, 0.82)})
		caixa(Vector3(0.05, 0.12, 4.24), Vector3(79.77, 1.44, 17.4 + i * 4.6), _nog(), false)
		caixa(Vector3(0.05, 0.12, 4.24), Vector3(79.77, 4.56, 17.4 + i * 4.6), _nog(), false)
	# amarelinha de giz: a casa do nove está borrada
	quadro("esc_amarelinha.png", Vector3(41.0, 0.014, 11.0), PI, Vector2(3.66, 9.75), {"macio": true, "deitada": true})
	interagir(Vector3(41.0, 0.5, 11.0), Vector3(3.0, 0.7, 8.0), "AMARELINHA — OLHAR", _ver_amarelinha)
	# a árvore do recreio, com banco em volta e bandeirinhas
	var c := Vector3(56.0, 0, 17.0)
	arvore(c, 9.0, {"sem": 9, "copa": 3.8})
	bloqueio(Vector3(0.7, 4, 0.7), c + Vector3(0, 2, 0))
	cilindro(1.75, 0.03, c + Vector3(0, 0.015, 0), liso(Color("2a2018"), 0.95), false)
	for i in 10:
		var a := TAU * i / 10.0
		var g := Vector3(0, -a, 0)
		caixa(Vector3(0.42, 0.05, 1.22), c + Vector3(cos(a) * 1.75, 0.45, sin(a) * 1.75), pbr("weathered_planks", 1.2, Color("a8845c")), true, g)
		caixa(Vector3(0.30, 0.42, 0.10), c + Vector3(cos(a + PI / 10) * 1.75, 0.21, sin(a + PI / 10) * 1.75), gesso(Color("b8ae9a")), false, Vector3(0, -a - PI / 10, 0))
	for q: Array in [[Vector3(29.0, 5.6, 8.0)], [Vector3(79.0, 5.6, 27.0)], [Vector3(44.0, 6.6, 39.7)], [Vector3(70.0, 6.6, 0.6)]]:
		_bandeirinhas(c + Vector3(0, 6.0, 0), q[0])
	# brinquedos
	modelo("f02_trepa", Vector3(68.0, 0, 9.0), 0.2, {"bruto": true, "colide": "malha"})
	modelo("f02_gangorra", Vector3(51.0, 0.12, 23.6), 0.9, {"bruto": true, "colide": "caixa"})
	modelo("f02_gira", Vector3(63.0, 0, 23.6), 0.3, {"bruto": true, "colide": "caixa"})
	modelo("f02_areia", Vector3(63.4, 0, 4.6), 0.1, {"bruto": true, "colide": ""})
	modelo("f02_mola_1", Vector3(73.6, 0, 13.6), 2.2, {"bruto": true, "colide": "caixa"})
	modelo("f02_mola_2", Vector3(75.4, 0, 15.0), 2.6, {"bruto": true, "colide": "caixa"})
	quadro("esc_caracol.png", Vector3(47.4, 0.014, 17.2), PI, Vector2(5.4, 5.4), {"macio": true, "deitada": true})
	for q: Array in [[Vector3(66.4, 0, 33.6), 0.2], [Vector3(70.6, 0, 34.4), -0.15], [Vector3(64.2, 0, 29.8), 1.4]]:
		modelo("picnic_bench", q[0], q[1])
	modelo("mrf_ex_flagpole", Vector3(39.6, 0, 3.4), PI * 0.5)
	for x: float in [46.6, 50.8, 63.2, 67.4]:          # floreiras na frente do saguão
		modelo("planter_box_02", Vector3(x, 0, 39.3), 0.0, {"alt": 0.45})
		modelo("shrub_02", Vector3(x, 0.36, 39.3), x, {"alt": 0.62, "colide": "", "sombra": false})
	_passeio()
	modelo("f02_balanco", Vector3(70.0, 0, 20.0), PI * 0.5, {"bruto": true, "colide": ""})
	for z: float in [-1.0, 1.0]:
		bloqueio(Vector3(1.2, 2.2, 0.15), Vector3(70.0, 1.1, 20.0 + z * 1.95))
	# filas pintadas no chão, por turma
	for i in 4:
		var x := 45.6 + i * 2.3
		caixa(Vector3(0.09, 0.006, 6.0), Vector3(x, 0.005, 34.4), gesso(Color("d8b040"), 0.9), false)
		var l := placa(["5A", "6B", "7A", "7B"][i], Vector3(x, 0.012, 31.0), 0.0, 0.62, Color("d8b040"), "Oswald")
		l.rotation = Vector3(-PI * 0.5, PI, 0)
	# bebedouro e mangueira
	modelo("f02_bebedouro_esc", Vector3(79.75, 0, 37.4), -PI * 0.5, {"bruto": true, "colide": "caixa"})
	interagir(Vector3(79.2, 0.9, 37.4), Vector3(1.2, 1.1, 2.6), "BEBEDOURO — BEBER", _beber)
	var verde := liso(Color("2f6a3a"), 0.55)
	cilindro(0.03, 0.30, Vector3(28.34, 0.72, 34.0), liso(Color("c9a048"), 0.3, 0.8), false, Vector3(0, 0, PI * 0.5))
	var pts := PackedVector3Array([Vector3(28.5, 0.68, 34.0), Vector3(28.7, 0.35, 34.0), Vector3(29.1, 0.05, 33.9), Vector3(30.0, 0.04, 33.4)])
	for k in 60:
		var a := k * 0.42
		pts.append(Vector3(31.4 + cos(a) * (0.95 - 0.004 * k), 0.035 + 0.045 * (k / 15), 33.0 + sin(a) * (0.95 - 0.004 * k)))
	tubo(pts, 0.020, verde, false, true, 7)
	interagir(Vector3(30.9, 0.5, 33.2), Vector3(2.6, 0.9, 2.4), "MANGUEIRA — OLHAR", _ver_mangueira)
	interagir(Vector3(32.5, 1.2, 1.2), Vector3(4.6, 1.6, 1.0), "CORRENTE DO PORTÃO — SOLTAR", _soltar_corrente)
	for q: Array in [[Vector3(29.0, 0, 20.0), PI * 0.5], [Vector3(29.0, 0, 24.0), PI * 0.5], [Vector3(74.6, 0, 39.2), PI], [Vector3(37.0, 0, 39.2), PI]]:
		por("f02_banco_praca", q[0], q[1], Vector3.ONE, "caixa")
	modelo("metal_trash_can", Vector3(77.0, 0, 39.0), 0.2, {"alt": 0.85})
	modelo("f02_mochila_infantil", Vector3(57.4, 0.475, 18.1), 0.8, {"bruto": true, "colide": ""})
	# luz de poste baixo nos cantos e a claridade da lona
	for q: Array in [[Vector3(36.5, 0, 3.0), false], [Vector3(77.5, 0, 24.0), true], [Vector3(31.0, 0, 37.0), false], [Vector3(66.0, 0, 37.0), true]]:
		var p: Vector3 = q[0]
		cilindro(0.05, 3.4, p + Vector3(0, 1.7, 0), liso(Color("23282a"), 0.5, 0.5))
		esfera(Vector3.ONE * 0.19, p + Vector3(0, 3.5, 0), liso(Color("fff0cc"), 0.5, 0.0, 2.6))
		luz(p + Vector3(0, 3.35, 0), Color("ffe0b0"), 1.9, 13.0, q[1])
	luz(Vector3(56.0, 13.0, 18.0), Color("8a9cc8"), 1.5, 44.0)
	particulas("garoa", Vector3(54, 14, 20), Vector3(50, 26, 38), 1300)
	zona("e6", Vector3(54, 20, 20), Vector3(52, 40, 40), {"piso": "concrete", "eco": [0.74, 0.42, 0.10, 0.88], "amb": "amb_escola", "amb_db": -13.0})


## Passeio coberto do portão até o saguão: colunas verdes, telha, uma luz a cada oito metros.
func _passeio() -> void:
	var ferro := liso(Color("3f6a58"), 0.45, 0.35)
	var telha := pbr("corrugated_iron", 1.6, Color("c9d2cc"))
	var trechos := [[Vector3(32.5, 0, 1.6), Vector3(32.5, 0, 30.4)], [Vector3(33.9, 0, 29.0), Vector3(58.4, 0, 29.0)], [Vector3(57.0, 0, 30.4), Vector3(57.0, 0, 39.4)]]
	for t: Array in trechos:
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var d := (b - a).normalized()
		var l := Vector3(-d.z, 0, d.x)
		var comp := a.distance_to(b)
		var yaw := atan2(-d.z, d.x)
		var g := Vector3(0, yaw, 0)
		var m := (a + b) * 0.5
		caixa(Vector3(comp, 0.012, 2.7), m + Vector3(0, 0.008, 0), pbr("concrete_wall_006", 2.4, Color("a8a294")), false, g)
		for s: float in [-1.0, 1.0]:                   # duas águas rasas, cumeeira e calha
			caixa(Vector3(comp + 0.3, 0.05, 1.68), m + Vector3(0, 2.98, 0) + l * 0.80 * s, telha, false, Vector3(0.17 * s, yaw, 0) if absf(d.x) > 0.5 else Vector3(0, yaw, 0))
			caixa(Vector3(comp + 0.3, 0.13, 0.08), m + Vector3(0, 2.80, 0) + l * 1.62 * s, ferro, false, g)
			caixa(Vector3(comp, 0.10, 0.07), m + Vector3(0, 2.72, 0) + l * 1.36 * s, ferro, false, g)
		caixa(Vector3(comp + 0.3, 0.07, 0.20), m + Vector3(0, 3.12, 0), ferro, false, g)
		var n := maxi(2, int(round(comp / 4.1)))
		for i in n + 1:
			var p := a.lerp(b, float(i) / n)
			for s: float in [-1.0, 1.0]:
				cilindro(0.055, 2.75, p + l * 1.36 * s + Vector3(0, 1.375, 0), ferro)
				caixa(Vector3(0.24, 0.05, 0.24), p + l * 1.36 * s + Vector3(0, 0.03, 0), ferro, false, g)
				caixa(Vector3(0.045, 0.045, 0.62), p + l * 1.16 * s + Vector3(0, 2.52, 0), ferro, false, Vector3(0.80 * s, yaw, 0))
			caixa(Vector3(0.06, 0.09, 2.9), p + Vector3(0, 2.72, 0), ferro, false, g)
			if i % 2 == 1:
				var q := p + Vector3(0, 2.50, 0)
				cilindro(0.17, 0.10, q + Vector3(0, 0.10, 0), ferro, false, Vector3.ZERO, 0.06)
				esfera(Vector3(0.085, 0.075, 0.085), q, liso(Color("ffe2ae"), 0.4, 0.0, 3.4))
				luz(q - Vector3(0, 0.25, 0), Color("ffd49a"), 1.9, 8.5, i % 4 == 1)


func _bandeirinhas(a: Vector3, b: Vector3) -> void:
	var cores := [Color("c03a30"), Color("e0a030"), Color("3a7ab0"), Color("e8e0cc"), Color("4a9a5a")]
	fio(a, b, 1.1, 0.006)
	var n := int(a.distance_to(b) / 0.42)
	var yaw := atan2(-(b - a).z, (b - a).x)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in [Vector3(-0.13, 0, 0), Vector3(0.13, 0, 0), Vector3(0, -0.15, 0), Vector3(-0.13, 0, 0), Vector3(0, -0.15, 0), Vector3(-0.13, -0.26, 0), Vector3(0.13, 0, 0), Vector3(0.13, -0.26, 0), Vector3(0, -0.15, 0)]:
		st.set_normal(Vector3(0, 0, 1))
		st.add_vertex(v)
	var m := st.commit()
	for i in range(1, n):
		var u := float(i) / n
		peca(m, Transform3D(Basis.from_euler(Vector3(0.25 * sin(i * 1.7), yaw, 0)), a.lerp(b, u) - Vector3(0, 1.1 * 4.0 * u * (1.0 - u), 0)), liso_duplo(cores[i % 5], 0.9))


func _soltar_corrente() -> void:
	if main.trocando or not main.livre():
		return
	if main.marcado("corrente_solta"):
		main.legenda("A corrente já tá no chão. O portão agora abre por dentro.", 3.0)
		return
	main.marcar("corrente_solta")
	main.tocar("portao_ferro", -8.0, 1.1)
	lote("corrente", false)
	await main.esperar(0.4)
	main.falas([["Puxei a corrente. Os elos caíram no chão, um por um, como se alguém contasse.", 3.0], ["Pronto. O portão agora abre por dentro. É a minha saída de emergência.", 2.6]])


func _ver_amarelinha() -> void:
	await main.ler("Amarelinha", "Amarelinha a giz branco, nove casas e o céu. O giz tá fundo no concreto, como se alguém tivesse desenhado muitas vezes, sempre igual.\n\nA casa do nove tá borrada, com uma marca de tênis virada pro lado. Como quem foi chamada e saiu correndo. Sem terminar o pulo.", [], {"papel": "papel_velho"})


func _beber() -> void:
	await main.ler("Bebedouro", "A torneira tá aberta no máximo. A água cai, cai, cai... e não faz poça.\n\nEncostei o dedo: a água é fria de verdade, e escorre e some antes de sair da minha mão.\n\nNão tenho sede. Ainda bem.", [], {"papel": "papel_velho"})


func _ver_mangueira() -> void:
	await main.ler("Mangueira", "A mangueira tá enrolada no chão, com a torneira aberta. A água corre pelo pátio inteiro e some no chão, sem molhar.\n\nNinguém rega nada aqui há muito tempo.", [], {"papel": "papel_velho"})


# ================================================================= e16 · Viveiro da escola
func _viveiro() -> void:
	var par := gesso(Color("c3ccb0"))
	var o := {"piso": estampa("esc_piso.jpg", 4.0, "", {"rug": 0.45}), "sem_teto": true, "rodape": gesso(VERDE, 0.55), "alt_rodape": 1.1, "moldura": liso(Color("e6dec8"), 0.5)}
	_quarto(80.0, 0.0, 104.0, 14.0, 6.0, par, o, {"w": [{"em": 7.0, "larg": 2.4, "alt": 2.6}]}, "")
	var tt := forro(Color("dcd8c4"), 0.10)
	for q: Array in [[80.0, 0.0, 104.0, 6.8], [80.0, 9.2, 104.0, 14.0], [80.0, 6.8, 90.8, 9.2], [93.2, 6.8, 104.0, 9.2]]:
		teto(q[0], q[1], q[2], q[3], 6.0, tt, 0.3)
	# bordas quebradas do buraco, e o dia lá em cima
	for i in 18:
		var a := TAU * i / 18.0
		caixa(Vector3(0.55, 0.22 + 0.10 * (i % 3), 0.34), Vector3(92.0 + cos(a) * 1.32, 6.12, 8.0 + sin(a) * 1.32), pbr("concrete_wall_006", 0.8, Color("b8b0a0")), false, Vector3(0.3 * sin(i * 2.1), -a, 0.4 * cos(i * 1.3)))
		if i % 3 == 0:
			caixa(Vector3(0.30, 0.12, 0.24), Vector3(92.0 + cos(a) * (1.4 + 0.3 * (i % 4)), 0.06, 8.0 + sin(a) * (1.3 + 0.25 * (i % 5))), pbr("concrete_wall_006", 0.8, Color("b8b0a0")), false, Vector3(0.2, i, 0.1))
	foco(Vector3(92.0, 12.8, 8.0), Vector3(92.0, 0.0, 8.01), Color("fff2d4"), 16.0, 15.0, 13.0, true)
	facho(Vector3(92.0, 6.4, 8.0), Vector3(92.0, 0.05, 8.0), 1.25, 1.75, Color("fff0cc"), 0.30, 0.5)
	luz(Vector3(92.0, 1.6, 8.0), Color("fff0d0"), 1.1, 9.0)
	particulas("poeira", Vector3(92, 3.2, 8), Vector3(2.4, 6, 2.4), 160)
	modelo("f02_pe_feijao", Vector3(92.0, 0, 8.0), 0.4, {"bruto": true, "colide": ""})
	bloqueio(Vector3(1.0, 3, 1.0), Vector3(92.0, 1.5, 8.0))
	# copinhos de feijão no algodão, 001 a 015
	var mad := pbr("weathered_planks", 1.4, Color("e0c49a"))
	var ex := 85.6
	for y: float in [0.62, 1.12, 1.62]:
		caixa(Vector3(4.5, 0.04, 0.44), Vector3(ex, y, 0.42), mad, false)
	for i in 3:
		caixa(Vector3(0.06, 1.66, 0.42), Vector3(ex - 2.22 + i * 2.22, 0.83, 0.42), mad, false)
	bloqueio(Vector3(4.6, 1.7, 0.5), Vector3(ex, 0.85, 0.42))
	for i in 15:
		var p := Vector3(ex - 1.80 + (i % 5) * 0.90, [1.64, 1.14, 0.64][i / 5], 0.46)
		if i == 8:
			esfera(Vector3(0.12, 0.05, 0.10), p + Vector3(0, 0.03, 0), liso(Color("f4f2ea"), 0.95))
			tubo(PackedVector3Array([p + Vector3(0, 0.05, 0), p + Vector3(0.1, 0.20, 0.12), p + Vector3(0.35, 0.05, 0.42), p + Vector3(0.7, -0.75, 0.70), Vector3(88.0, 0.04, 2.4), Vector3(89.6, 0.05, 5.2), Vector3(91.6, 0.30, 7.8)]), 0.024, liso(Color("4c8a3a"), 0.6), false, true, 7)
		else:
			modelo("f02_copo_feijao_%d" % (1 + (i * 7) % 3), p, 0.3 * sin(i * 3.0), {"bruto": true, "esc": 2.1, "colide": ""})
		caixa(Vector3(0.30, 0.12, 0.008), p + Vector3(0, -0.085, 0.205), liso(Color("efe6d0"), 0.8), false)
		placa("%03d" % (i + 1), p + Vector3(0, -0.085, 0.211), 0.0, 0.10, Color("a02c20") if i == 8 else Color("2a2a2a"), "PatrickHand")
	placa("NOSSO FEIJÃO  ·  7B", Vector3(ex, 2.25, 0.17), 0.0, 0.30, Color("3f6a34"), "PatrickHand")
	luz(Vector3(ex, 2.5, 1.7), Color("fff0d0"), 1.5, 5.5)
	interagir(Vector3(85.6, 1.1, 0.9), Vector3(4.6, 1.5, 0.9), "VIVEIRO — OLHAR", _ver_viveiro)
	interagir(Vector3(92.0, 0.6, 8.9), Vector3(1.8, 1.1, 1.0), "PÉ DE FEIJÃO — OLHAR", _ver_pe)
	# canteiros, vasos, regador, cartazes
	for q: Array in [[84.5, 12.6, 7.0], [97.0, 1.2, 9.0], [98.0, 12.6, 9.0]]:
		caixa(Vector3(q[2], 0.55, 1.3), Vector3(q[0], 0.275, q[1]), pbr("concrete_wall_006", 1.6, Color("b8a890")))
		caixa(Vector3(q[2] - 0.2, 0.05, 1.1), Vector3(q[0], 0.55, q[1]), liso(Color("2c2118"), 0.95), false)
		for i in int(q[2] / 0.8):
			modelo("f02_muda_%d" % (1 + i % 4), Vector3(q[0] - q[2] * 0.5 + 0.55 + i * 0.8, 0.56, q[1] + 0.2 * sin(i * 2.0)), i * 1.1, {"bruto": true, "esc": 1.5, "colide": ""})
	for q: Array in [["shrub_01", Vector3(102.6, 0, 7.0), 1.5], ["shrub_03", Vector3(82.0, 0, 11.0), 1.2]]:
		modelo(q[0], q[1], 0.6, {"alt": q[2]})
	modelo("f02_regador", Vector3(93.4, 0, 9.6), 0.9, {"bruto": true, "colide": ""})
	for x: float in [83.5, 88.0, 97.0, 101.0]:
		por("f02_esc_janela", Vector3(x, 2.0, 13.85), PI)
	quadro("esc_desenhos.jpg", Vector3(103.83, 2.4, 7.0), -PI * 0.5, Vector2(1.8, 1.35), {"grade": Vector2i(4, 3), "i": 6})
	_calha(Vector3(84.0, 6.0, 7.0), PI * 0.5, 1.5, 9.0, true)
	_pisca(_calha(Vector3(100.0, 6.0, 7.0), PI * 0.5, 1.2, 9.0))
	zona("e16", Vector3(92, 3, 7), Vector3(24, 6, 14), {"piso": "tile", "eco": [0.4, 0.6, 0.05, 0.7], "amb": "amb_escola", "amb_db": -22.0})


## O poço de luz por cima do furo: só existe para quem está dentro do viveiro.
func _claraboia() -> void:
	var claro := liso(Color("fff4dc"), 0.9, 0.0, 0.9)      # só a face de dentro: do pátio não se vê
	for k in 4:
		var yaw := PI * 0.5 * k
		peca(_placa(), Transform3D(_b(yaw).scaled_local(Vector3(5.0, 7.0, 1.0)), Vector3(92.0, 9.5, 8.0) - _b(yaw) * Vector3(0, 0, 2.4)), claro)
	peca(_placa(), Transform3D(Basis(Vector3.RIGHT, PI * 0.5).scaled_local(Vector3(5, 5, 1)), Vector3(92.0, 12.9, 8.0)), liso(Color("eaf4ff"), 0.5, 0.0, 5.0))


func _ver_viveiro() -> void:
	await main.ler("Viveiro da escola", "Uma prateleira cheia de copinhos com algodão molhado e um feijão cada. Número de aluno colado com fita: 001, 002, 003... 015.\n\nO lugar do 009 não tem copo. Tem um chumaço de algodão, e dele sai um cipó que desce a prateleira, atravessa o chão e engrossa.", [], {"papel": "papel_velho"})


func _ver_pe() -> void:
	main.anotar("viveiro_e16", "O feijão do 009 furou o teto do viveiro. Entra um fio de luz de verdade — luz de dia, quente.")
	await main.ler("Um pé de feijão", "Um pé de feijão do tamanho de um poste: subiu e furou o teto. Pelo buraco entra luz de verdade — luz de dia, quente, com poeira girando dentro.\n\nA luz cai no chão e faz uma roda perfeita. Fui lá e botei a mão. Tá quente.\n\nTem um lado de fora. Ou pelo menos uma claraboia.", [], {"papel": "papel_velho"})


# ================================================================= e8 · Saguão dos troféus
func _saguao() -> void:
	var par := gesso(CREME)
	var mad := _lambri()
	var ver := _nog()
	var mol := _nog()
	_quarto(42.0, 40.0, 72.0, 62.0, 10.0, par, {"piso": estampa("esc_piso.jpg", 4.0, "", {"rug": 0.28}), "teto": forro(Color("e4dcc4"), 0.09), "rodape": mad, "alt_rodape": 1.35, "moldura": mol, "cornija": mol},
		{"n": [{"em": 15.0, "larg": 3.6, "alt": 3.3}], "e": [{"em": 10.0, "larg": 1.2, "alt": 2.25}], "s": [{"em": 16.0, "larg": 1.4, "alt": 2.3}]})
	_porta_sec = _porta(Vector3(72.0, 0, 50.0), "z", 1.0, {"nome": "SECRETARIA", "tranca": "cracha", "id": "porta_e10", "alt": 2.2, "aviso": "Trancada. Tem um leitor de crachá no batente: ACESSO — RH. Eu não trabalho em RH nenhum."})
	_porta(Vector3(56.0, 0, 62.0), "x", 1.2, {"nome": "CORREDORES", "id": "porta_e9", "alt": 2.25})
	caixa(Vector3(0.10, 0.20, 0.13), Vector3(71.79, 1.25, 51.0), liso(Color("23282c"), 0.5), false)
	esfera(Vector3.ONE * 0.014, Vector3(71.73, 1.31, 51.0), liso(Color("ff4030"), 0.4, 0.0, 4.0))
	placa("SECRETARIA", Vector3(71.82, 2.62, 50.0), -PI * 0.5, 0.20, Color("4a3828"), "Oswald")
	# fachada do pátio: janelas, moldura da porta, sino e corneta
	for x: float in [44.6, 48.6, 65.4, 69.4]:
		for y: float in [1.35, 5.6]:
			por("f02_esc_janela", Vector3(x, y, 39.85), PI)
			if y > 3.0:                                # embaixo, por dentro, ficam as vitrines
				por("f02_esc_janela", Vector3(x, y, 40.15), 0.0)
	var ped := pbr("concrete_wall_006", 2.2, Color("b8ae9a"))
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.42, 3.9, 0.30), Vector3(57.0 + s * 2.05, 1.95, 39.75), ped, false)
	caixa(Vector3(4.9, 0.46, 0.44), Vector3(57.0, 3.86, 39.70), ped, false)
	placa("LEITURA  ·  SILÊNCIO  ·  ORDEM", Vector3(57.0, 3.86, 39.47), PI, 0.22, Color("3a3028"), "Oswald")
	modelo("f02_corneta_parede", Vector3(60.6, 4.4, 39.6), PI, {"bruto": true, "colide": ""})
	luz(Vector3(57.0, 3.1, 39.0), Color("ffe0b0"), 1.4, 7.0)
	# brasão no chão e o forro de madeira
	quadro("esc_brasao.jpg", Vector3(57.0, 0.012, 48.4), PI, Vector2(6.4, 6.4), {"deitada": true})
	for i in 7:
		caixa(Vector3(0.26, 0.34, 22.0), Vector3(42.0 + i * 5.0, 9.83, 51.0), mol, false)
	for i in 5:
		caixa(Vector3(30.0, 0.28, 0.22), Vector3(57.0, 9.86, 42.5 + i * 4.4), mol, false)
	# galeria do segundo piso com as duas escadas
	caixa(Vector3(29.7, 0.28, 8.85), Vector3(57.0, 4.86, 57.45), mad)
	caixa(Vector3(29.7, 0.02, 8.85), Vector3(57.0, 5.005, 57.45), pbr("wood_floor", 2.0, Color("ecca9e"), {"rug": 0.6}), false)
	caixa(Vector3(29.7, 0.50, 0.10), Vector3(57.0, 4.80, 53.0), mol, false)
	for x: float in [50.0, 57.0, 64.0]:
		cilindro(0.17, 4.7, Vector3(x, 2.35, 53.5), gesso(Color("e2d6b8")))
		caixa(Vector3(0.52, 0.18, 0.52), Vector3(x, 4.62, 53.5), ped, false)
		caixa(Vector3(0.52, 0.22, 0.52), Vector3(x, 0.11, 53.5), ped, false)
	for k in 2:
		var ex: float = [44.6, 69.4][k]
		escada_reta(Vector3(ex, 0.0, 46.0), PI, 2.3, 5.0, 7.0, ver, gesso(Color("cbbd98")))
		for s: float in [-1.0, 1.0]:
			_corrimao(Vector3(ex + s * 1.2, 0.0, 46.0), Vector3(ex + s * 1.2, 5.0, 53.0), mol)
	_corrimao(Vector3(45.9, 5.0, 53.05), Vector3(68.1, 5.0, 53.05), mol)
	# o que o segundo piso promete e não entrega: portas pregadas
	for x: float in [49.0, 57.0, 65.0]:
		por("f02_porta_sala", Vector3(x, 5.0, 61.80), PI, Vector3(1.15, 1.08, 1.0))
		for g: float in [0.5, -0.42]:
			caixa(Vector3(1.7, 0.16, 0.04), Vector3(x, 6.1 + g * 0.3, 61.72), pbr("weathered_planks", 1.0, Color("a08868")), false, Vector3(0, 0, g))
	placa("2º PISO  ·  EM OBRAS DESDE 5899", Vector3(57.0, 8.1, 61.82), PI, 0.34, Color("6a4a34"), "Oswald")
	# globos de luz
	for q: Array in [[49.5, 44.6, true], [64.5, 44.6, false], [57.0, 48.4, true], [49.5, 57.5, false], [64.5, 57.5, true]]:
		por("f02_globo_luz", Vector3(q[0], 10.0, q[1]), 0.0, Vector3(1.5, 1.5, 1.5))
		luz(Vector3(q[0], 7.3, q[1]), Color("ffe2b4"), 2.3, 13.0, q[2])
	for x: float in [47.0, 57.0, 67.0]:
		por("f02_globo_luz", Vector3(x, 4.72, 57.5), 0.0, Vector3(0.7, 0.55, 0.7))
		luz(Vector3(x, 3.5, 57.5), Color("ffdca8"), 1.4, 8.0)
	# vitrines: catorze troféus com número no lugar do nome, e um lugar vazio
	var n := 0
	for k in 4:
		var em := Vector3([49.0, 52.2, 61.8, 65.0][k], 0, 40.45)
		por("f02_vitrine", em, 0.0, Vector3.ONE, "caixa")
		for j in 4:
			if n >= 15:
				break
			var p := em + Vector3(-0.52 + 1.04 * (j % 2), [1.115, 0.625][j / 2], 0.0)
			if n != 14:
				modelo("f02_trofeu_%d" % (1 + n % 3), p, 0.15 * sin(n * 2.0), {"bruto": true, "esc": 1.05, "colide": ""})
			else:
				cilindro(0.075, 0.006, p + Vector3(0, 0.004, 0), liso(Color("8a8478"), 0.9), false)
			caixa(Vector3(0.24, 0.085, 0.008), p + Vector3(0, 0.05, 0.17), liso(Color("d0a848"), 0.35, 0.6), false)
			placa("%03d" % (n + 1), p + Vector3(0, 0.05, 0.176), 0.0, 0.07, Color("2a1e10"), "Oswald")
			n += 1
		luz(em + Vector3(0, 1.75, 0.55), Color("ffe6b8"), 0.65, 2.6)
	interagir(Vector3(50.6, 1.3, 41.0), Vector3(5.4, 1.6, 0.8), "TROFÉUS — OLHAR", _ver_trofeus)
	# quadro de funcionários, na parede oeste debaixo da galeria
	quadro("esc_funcionarios.jpg", Vector3(42.17, 2.45, 57.4), PI * 0.5, Vector2(4.6, 2.3), {})
	luz(Vector3(43.4, 3.7, 57.4), Color("ffe2b0"), 1.2, 4.5)
	interagir(Vector3(42.4, 2.2, 57.4), Vector3(0.6, 2.2, 4.6), "QUADRO DE FUNCIONÁRIOS — OLHAR", _ver_quadro)
	# bancos, plantas, relógio de parede, mural
	for q: Array in [[Vector3(43.0, 0, 43.0), PI * 0.5], [Vector3(71.0, 0, 43.0), -PI * 0.5]]:
		por("f02_banco_praca", q[0], q[1], Vector3.ONE, "caixa")
	for q: Array in [[Vector3(54.6, 0, 41.0)], [Vector3(59.4, 0, 41.0)]]:
		modelo("shrub_02", q[0] + Vector3(0, 0.42, 0), 0.4, {"alt": 1.1, "colide": ""})
		cilindro(0.30, 0.46, q[0] + Vector3(0, 0.23, 0), pbr("concrete_wall_006", 1.0, Color("b89a80")), true, Vector3.ZERO, 0.36)
	por("f02_relogio_parede", Vector3(57.0, 4.45, 53.25), PI, Vector3(1.5, 1.5, 1.5))
	som3d("tique", Vector3(57.0, 4.4, 52.6), -16.0, 9.0)
	por("f02_mural_cortica", Vector3(61.4, 1.75, 61.83), PI)
	for i in 3:
		quadro("esc_desenhos.jpg", Vector3(62.0 - i * 0.6, 1.78, 61.78), PI, Vector2(0.52, 0.39), {"grade": Vector2i(4, 3), "i": [7, 2, 11][i], "gira": 0.06 * (i - 1)})
	quadro("esc_planta.jpg", Vector3(53.2, 1.72, 61.83), PI, Vector2(1.10, 0.953))
	interagir(Vector3(53.2, 1.7, 61.5), Vector3(1.3, 1.2, 0.6), "PLANTA DO TÉRREO — OLHAR", _ver_planta)
	for q: Array in [[42.32, 44.6, PI * 0.5], [42.32, 47.4, PI * 0.5], [71.68, 44.6, -PI * 0.5], [71.68, 46.8, -PI * 0.5]]:
		pano(Vector2(1.5, 4.6), Vector3(q[0], 9.0, q[1]), q[2], null, {"cor": VERDE if q[1] < 45.0 else Color("7a2a2c"), "dobras": 0.03, "forca": 0.012})
		quadro("esc_brasao.jpg", Vector3(q[0], 7.3, q[1]) + _b(q[2]) * Vector3(0, 0, 0.055), q[2], Vector2(1.05, 1.05))
	sonda(Vector3(57.0, 4.0, 48.0), Vector3(30, 10, 22), 0.8)
	zona("e8", Vector3(57, 5, 51), Vector3(30, 10, 22), {"piso": "tile", "eco": [0.58, 0.5, 0.12, 0.9], "amb": "amb_escola", "amb_db": -17.0})


## Guarda-corpo de madeira com balaústres torneados, reto ou acompanhando a escada.
func _corrimao(a: Vector3, b: Vector3, m: Material) -> void:
	var v := b - a
	var comp := v.length()
	var giro := Vector3(0, atan2(-v.z, v.x), atan2(v.y, Vector2(v.x, v.z).length()))
	caixa(Vector3(comp + 0.1, 0.07, 0.10), (a + b) * 0.5 + Vector3(0, 0.98, 0), m, false, giro)
	caixa(Vector3(comp, 0.05, 0.07), (a + b) * 0.5 + Vector3(0, 0.10, 0), m, false, giro)
	var n := maxi(2, int(Vector2(v.x, v.z).length() / 0.26))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if i % 10 == 0 or i == n:
			caixa(Vector3(0.13, 1.12, 0.13), p + Vector3(0, 0.56, 0), m, false)
			esfera(Vector3.ONE * 0.075, p + Vector3(0, 1.17, 0), m)
		else:
			cilindro(0.024, 0.86, p + Vector3(0, 0.53, 0), m, false, Vector3.ZERO, 0.018, "", 8)
	bloqueio(Vector3(comp, 1.1, 0.12), (a + b) * 0.5 + Vector3(0, 0.55, 0), giro, true)


func _ver_trofeus() -> void:
	main.anotar("trofeus_e8", "Saguão dos troféus: troféus de leitura sem nome, só código. 001..014. O 015 tem lugar e plaquinha, mas não tem troféu.")
	await main.ler("Troféus de leitura", "Vitrines de vidro com troféus pequenos, desses de competição de escola. Nenhum nome: cada um tem um número. 001, 002, 003... 014.\n\nTem um lugar vazio na prateleira, com a plaquinha já pregada: 015. A poeira em volta faz uma roda limpa, do tamanho exato da base.\n\nO troféu do 015 não veio. Ou não deixaram ele ganhar.", [], {"papel": "papel_velho"})


func _ver_quadro() -> void:
	main.anotar("quadro_e8", "Quadro de funcionários: a mesma Professora em todas as sete matérias. “A mesma, desde 5899.”")
	await main.ler("Quadro de funcionários", "Português, Matemática, Ciências, História, Geografia, Inglês, Educação Física. Sete matérias, sete retratos, treze anos entre o primeiro e o último.\n\nÉ a mesma mulher em todos: o mesmo coque, os mesmos óculos, a mesma ruga. As fotos vão desbotando. Ela não.", ["res://assets/fita02/tex/esc_funcionarios.jpg"], {"papel": "papel_velho"})


func _ver_planta() -> void:
	main.anotar("planta_e8", "Planta do térreo: sala de ruído no canto oeste, 7B a leste, refeitório ao sul. No meio, uma sala EM AULA. A rota de fuga dá uma volta e termina onde começa.")
	await main.ler("Planta do térreo", "Plano de evacuação. A linha verde sai do VOCÊ, dá a volta nos corredores e chega no corredor onde começou.\n\nNo meio do labirinto, uma sala com uma etiqueta colada: EM AULA. Dá para cortar caminho por ela ou dar a volta por fora.", ["res://assets/fita02/tex/esc_planta.jpg"], {"papel": "papel_velho"})


# ================================================================= e10 · Secretaria
func _secretaria() -> void:
	var par := gesso(Color("cfc09a"))
	var mad := _lambri()
	_quarto(72.0, 44.0, 88.0, 56.0, 4.0, par, {"piso": pbr("wood_floor", 2.0, Color("ecca9e"), {"rug": 0.65}), "teto": forro(Color("d8d0b8"), 0.09), "rodape": mad, "alt_rodape": 1.1, "moldura": _nog()},
		{"w": [{"em": 6.0, "larg": 1.2, "alt": 2.25}]}, "w")
	parede(Vector3(72.165, 0, 56.0), Vector3(72.165, 0, 44.0), 4.0, 0.03, par, [{"em": 6.0, "larg": 1.2, "alt": 2.25}], {"rodape": mad, "alt_rodape": 1.1})
	for x: float in [76.5, 83.5]:
		_calha(Vector3(x, 4.0, 50.0), PI * 0.5, 2.3, 10.0, x > 80.0)
	# balcão de atendimento com grade
	var b := _nog()
	caixa(Vector3(0.62, 1.05, 7.4), Vector3(77.0, 0.525, 48.0), mad)
	caixa(Vector3(0.80, 0.06, 7.6), Vector3(77.0, 1.08, 48.0), b, false)
	for i in 30:
		cilindro(0.010, 0.95, Vector3(77.0, 1.58, 44.5 + i * 0.245), liso(Color("c9a048"), 0.3, 0.8), false, Vector3.ZERO, -1.0, "", 6)
	caixa(Vector3(0.07, 0.07, 7.4), Vector3(77.0, 2.07, 48.0), b, false)
	caixa(Vector3(0.03, 0.27, 1.36), Vector3(76.98, 2.235, 48.0), b, false)
	placa("INFORMAÇÕES", Vector3(76.96, 2.24, 48.0), -PI * 0.5, 0.20, Color("e8dcc0"), "Oswald")
	# mesa da secretária: máquina, aviso, telefone
	modelo("metal_office_desk", Vector3(81.0, 0, 47.4), 0.0, {"alt": 0.79})
	modelo("f02_maquina_escrever", Vector3(80.4, 0.83, 47.4), 0.2, {"bruto": true, "colide": ""})
	modelo("lab_office_chair", Vector3(80.8, 0, 46.3), 0.4, {"alt": 0.95})
	modelo("f02_lampada_banco", Vector3(81.8, 0.79, 47.3), 0.0, {"bruto": true, "colide": ""})
	luz(Vector3(81.7, 1.15, 47.5), Color("ffd8a0"), 0.8, 3.0)
	for k in 5:
		modelo("ash_file_cabinet", Vector3(87.45, 0, 46.0 + k * 0.52), -PI * 0.5, {"alt": 1.32})
	por("f02_estante_livro", Vector3(87.7, 0, 51.6), -PI * 0.5, Vector3.ONE, "caixa")
	por("f02_estante_livro", Vector3(87.7, 0, 52.9), -PI * 0.5, Vector3.ONE, "caixa")
	# a espera: cadeiras coladas, bebedouro, vaso, cartazes
	for z: float in [46.0, 53.4]:
		modelo("lab_waiting_chairs", Vector3(72.66, 0, z), PI * 0.5)
	modelo("pd_water_cooler", Vector3(72.72, 0, 55.5), PI * 0.5)
	modelo("planter_pot_clay", Vector3(75.9, 0, 44.8), 0.0, {"alt": 0.42})
	modelo("shrub_02", Vector3(75.9, 0.34, 44.8), 0.7, {"alt": 0.85, "colide": "", "sombra": false})
	for q: Array in [[Vector3(72.20, 2.05, 45.2), 2], [Vector3(72.20, 2.05, 46.6), 5], [Vector3(72.20, 2.05, 54.0), 3]]:
		_cartaz_esc(q[0], PI * 0.5, q[1])
	# escaninhos dos professores: sessenta, e só um tem papel
	var ez := 55.70
	caixa(Vector3(3.10, 1.52, 0.02), Vector3(75.6, 1.76, 55.83), mad, false)
	for i in 11:
		caixa(Vector3(0.022, 1.52, 0.26), Vector3(74.06 + i * 0.308, 1.76, ez), b, false)
	for j in 7:
		caixa(Vector3(3.12, 0.022, 0.26), Vector3(75.6, 1.01 + j * 0.25, ez), b, false)
	for i in 4:
		caixa(Vector3(0.21, 0.010, 0.22), Vector3(75.45, 1.53 + i * 0.012, ez - 0.02), liso(Color("efe6d0"), 0.9), false, Vector3(0, 0.04 * i, 0))
	placa("PROFESSORA", Vector3(75.6, 2.62, 55.82), PI, 0.15, Color("4a3828"), "Oswald")
	quadro("esc_brasao.jpg", Vector3(81.2, 2.85, 55.83), PI, Vector2(1.2, 1.2))
	# o segundo balcão: o som das salas, a copiadora, o cofre
	modelo("pd_desk_detective", Vector3(81.2, 0, 54.0), 0.0)
	modelo("lab_office_chair", Vector3(81.0, 0, 55.1), PI + 0.3, {"alt": 0.95})
	modelo("lab_photocopier", Vector3(87.2, 0, 54.8), -PI * 0.5)
	modelo("asy_safe_iron", Vector3(87.45, 0, 49.7), -PI * 0.5)
	for z: float in [46.9, 49.8]:
		por("f02_esc_janela", Vector3(87.85, 1.55, z), -PI * 0.5)
	modelo("vintage_radio_transceiver", Vector3(79.2, 0, 53.9) + Vector3(0, 0.80, 0), 0.2, {"alt": 0.40, "colide": ""})
	caixa(Vector3(0.90, 0.80, 0.62), Vector3(79.2, 0.40, 53.9), b)
	placa("SOM DAS SALAS", Vector3(79.2, 0.60, 53.58), PI, 0.075, Color("e8dcc0"), "Oswald")
	modelo("mrf_an_papers_scatter", Vector3(79.2, 0.012, 50.4), 0.4, {"colide": ""})
	_vento = modelo("mrf_mil_ceiling_fan", Vector3(80.4, 3.02, 50.6), 0.0, {"colide": ""})
	# trezentas fichas no chão: alguém procurou um nome
	for i in 46:
		var a := i * 2.399
		var r := 0.35 + 0.23 * sqrt(float(i))
		caixa(Vector3(0.21, 0.002, 0.29), Vector3(84.0 + cos(a) * r, 0.003 + i * 0.0004, 52.0 + sin(a) * r), liso([Color("e8dfc6"), Color("d8c8a0"), Color("e0b8a0")][i % 3], 0.9), false, Vector3(0, i * 1.7, 0))
	# o ramal na parede
	modelo("vintage_telephone_wall_clock", Vector3(79.6, 1.35, 44.27), 0.0, {"alt": 0.55, "colide": ""})
	interagir(Vector3(79.6, 1.6, 44.7), Vector3(1.0, 1.0, 0.7), "RAMAL DA SECRETARIA — ATENDER", _atender_ramal)
	por("f02_mural_cortica", Vector3(83.6, 1.9, 44.16), 0.0, Vector3(1.3, 1.0, 1.0))
	quadro("esc_cartazes.jpg", Vector3(83.0, 1.92, 44.215), 0.0, Vector2(0.62, 0.88), {"grade": Vector2i(4, 2), "i": 6})
	quadro("esc_cartazes.jpg", Vector3(83.95, 1.92, 44.215), 0.0, Vector2(0.62, 0.88), {"grade": Vector2i(4, 2), "i": 4, "gira": 0.03})
	por("f02_relogio_parede", Vector3(85.6, 2.7, 44.17), 0.0)
	# o aviso de desligamento em cima da mesa
	var aviso := Node3D.new()
	aviso.position = Vector3(81.25, 0.795, 47.55)
	aviso.rotation.y = 0.25
	add_child(aviso)
	var q := PlaneMesh.new()
	q.size = Vector2(0.21, 0.297)
	var pap := MeshInstance3D.new()
	pap.mesh = q
	pap.position.y = 0.003
	pap.material_override = imagem("res://assets/fita02/setor05/506/RAM-506_aviso_15_02_5912.png")
	aviso.add_child(pap)
	pegar("aviso", Vector3(81.25, 0.9, 47.55), Vector3(0.5, 0.3, 0.6), aviso, _pegou_aviso)
	zona("e10", Vector3(80, 2, 50), Vector3(16, 4, 12), {"piso": "wood", "eco": [0.3, 0.75, 0.03, 0.5], "amb": "amb_escola", "amb_db": -24.0})


func _atender_ramal() -> void:
	if main.trocando or not main.livre():
		return
	await main.ligacao([
		["", "Ramal da secretaria. Alguém atende, mas não fala."],
		["voz", "Ficha escolar. Oribela Narciso. Vinte e quatro anos."],
		["voz", "Escolaridade: nenhuma. A senhora nunca estudou aqui."],
		["voz", "Nem vai."],
		["", "Tá bom, anotado. Obrigada pela atenção."],
	], "voz")


func _pegou_aviso() -> void:
	main.falas([["O aviso de desligamento. Cópia da secretaria, carimbo de 15/02/5912.", 2.8], ["Tem data. Tem setor. O nome é que foi tarjado.", 2.6]])
	_atualizar_objetivo()


# ================================================================= e9 · a Professora
class Professora extends Fita02Ameaca:
	## De costas ela escreve e dá para andar. O giz cala, ela vira, e quem se mexer foi visto. Nada de correr atrás.
	enum { ESCREVE, CALA, VIRA, OLHA, VOLTA }
	var sala := AABB()
	var fase := ESCREVE
	var tf := 0.0
	var dura := 3.6
	var viu := 0.0
	var dentro := 0.0                              # quem acabou de entrar na sala tem um segundo para perceber que ela está olhando
	var indo := 1.0
	var giz: AudioStreamPlayer3D
	const X0 := 29.2
	const X1 := 34.8

	func comecar() -> void:
		position = casa
		rotation.y = PI
		velocity = Vector3.ZERO
		_ir(ESCREVE)

	func _ir(f: int) -> void:
		fase = f
		tf = 0.0
		viu = 0.0
		match f:
			ESCREVE:
				dura = randf_range(3.4, 5.6)
				animar("escreve")
				if giz != null and giz.is_inside_tree():
					giz.play()
			CALA:
				if giz != null:
					giz.stop()
				falar("giz_para", -4.0)
				animar("parado", 1.0, 0.15)
			OLHA:
				dura = randf_range(2.4, 4.0)
				animar("encara", 1.0, 0.1)
				if distancia() < 14.0 and sala.has_point(main.player.global_position + Vector3(0, 1, 0)):
					falar("professora_%d" % (1 + randi() % 3), -8.0)

	func agir(delta: float) -> void:
		tf += delta
		dentro = dentro + delta if sala.has_point(main.player.global_position + Vector3(0, 1.0, 0)) else 0.0
		match fase:
			ESCREVE:
				rotation.y = PI
				position.x = clampf(position.x + indo * 0.34 * delta, X0, X1)
				if position.x >= X1 or position.x <= X0:
					indo = -indo
				if tf >= dura:
					_ir(CALA)
			CALA:
				if tf >= 0.60:
					_ir(VIRA)
			VIRA:
				rotation.y = lerp_angle(PI, 0.0, smoothstep(0.0, 0.42, tf))
				if tf >= 0.42:
					rotation.y = 0.0
					_ir(OLHA)
			OLHA:
				var p: Vector3 = main.player.global_position
				if sala.has_point(p + Vector3(0, 1.0, 0)) and _livre_entre(global_position + Vector3(0, 1.72, 0.2), main.player.camera.global_position):
					olhar_para(p, delta, 3.0)
					main.ameaca(clampf(1.0 - p.distance_to(global_position) / 13.0, 0.25, 0.9))
					var v := Vector2(main.player.velocity.x, main.player.velocity.z).length()
					viu = viu + delta if v > 0.45 and dentro > 1.0 else maxf(0.0, viu - delta * 2.0)
					if viu > 0.30:
						falar("susto_1", 0.0)
						main.capturar("Olhos nos olhos. Quando a professora vira, você para.", "Ela escreve, eu ando. Ela vira, eu paro. Regra da escola.", self)
						_ir(VOLTA)
						return
				if tf >= dura:
					_ir(VOLTA)
			VOLTA:
				rotation.y = lerp_angle(rotation.y, PI, minf(1.0, 7.0 * delta))
				if tf >= 0.7:
					rotation.y = PI
					_ir(ESCREVE)


# ================================================================= e9 · Corredores do térreo (labirinto + sala da Professora)
func _cel(r: int, c: int) -> bool:
	return r >= 0 and r < E9_MAPA.size() and c >= 0 and c < 19 and E9_MAPA[r][c] == "."


func _corredores() -> void:
	var baixo := gesso(VERDE, 0.42)
	var alto := gesso(CREME, 0.95)
	var friso := gesso(Color("2f4a40"), 0.5)
	var roda := _nog()
	piso(E9_X0, E9_Z0, E9_X0 + 76.0, E9_Z0 + 52.0, 0.0, estampa("esc_piso.jpg", 4.0, "", {"rug": 0.24}), 0.4)
	teto(E9_X0, E9_Z0, E9_X0 + 76.0, E9_Z0 + 52.0, 4.0, forro(Color("d4ceb8"), 0.05), 0.3)
	for r in E9_MAPA.size():
		for c in 19:
			if E9_MAPA[r][c] != "#":
				continue
			var p := Vector3(E9_X0 + c * CEL + 2.0, 0, E9_Z0 + r * CEL + 2.0)
			caixa(Vector3(CEL, 1.25, CEL), p + Vector3(0, 0.625, 0), baixo, true, Vector3.ZERO, "")
			caixa(Vector3(CEL + 0.006, 2.75, CEL + 0.006), p + Vector3(0, 2.625, 0), alto, true, Vector3.ZERO, "")
			caixa(Vector3(CEL + 0.03, 0.07, CEL + 0.03), p + Vector3(0, 1.26, 0), friso, false)
			caixa(Vector3(CEL + 0.05, 0.13, CEL + 0.05), p + Vector3(0, 0.065, 0), roda, false)
	# luz: umas acesas, umas queimadas, duas que falham. Entre elas, escuro
	for q: Array in [[1, 15, 1], [1, 12, 1], [1, 8, 0], [1, 5, 1], [1, 2, 2], [3, 13, 1], [3, 16, 2], [4, 18, 1], [3, 6, 1], [3, 2, 0], [5, 1, 1], [5, 12, 0], [5, 15, 1], [7, 2, 1], [7, 5, 0], [7, 9, 1], [7, 14, 1],
			[9, 4, 2], [9, 8, 1], [9, 16, 1], [10, 13, 1], [11, 2, 1], [11, 7, 0], [11, 11, 1], [11, 15, 0]]:
		var em := Vector3(E9_X0 + q[1] * CEL + 2.0, 4.0, E9_Z0 + q[0] * CEL + 2.0)
		var yaw := 0.0 if _cel(q[0], q[1] - 1) or _cel(q[0], q[1] + 1) else PI * 0.5
		if q[2] == 0:
			modelo("f02_calha", em, yaw + 0.05, {"bruto": true, "tinta": Color(0.30, 0.30, 0.30), "colide": ""})
			continue
		var l := _calha(em, yaw, 1.75, 10.0, true)
		if q[2] == 2:
			_pisca(l)
	_paredes_dos_corredores()
	# portas para as salas em volta
	_porta(Vector3(-6.0, 0, 84.0), "z", 1.2, {"nome": "SALA DE RUÍDO", "tranca": "pulseira", "id": "porta_e3b", "alt": 2.2, "aviso": "A porta tem um leitor de pulseira. SÓ PACIENTE. Eu não sou paciente de nada."})
	_porta(Vector3(70.0, 0, 80.0), "z", 1.2, {"nome": "SALA 7B", "id": "porta_7b", "alt": 2.2})
	for q: Array in [["SALA DE RUÍDO", Vector3(-5.82, 2.55, 84.0), PI * 0.5], ["7B", Vector3(69.82, 2.62, 80.0), -PI * 0.5], ["REFEITÓRIO", Vector3(40.0, 2.85, 113.82), PI], ["SAGUÃO", Vector3(56.0, 2.75, 62.18), 0.0]]:
		placa(q[0], q[1], q[2], 0.26, Color("3a3028"), "Oswald")
	_sala_da_professora()
	sonda(Vector3(32.0, 2.0, 88.0), Vector3(76, 4, 52), 0.45)
	zona("e9", Vector3(32, 2, 88), Vector3(76, 4, 52), {"piso": "tile", "eco": [0.55, 0.5, 0.12, 0.85], "amb": "amb_escola", "amb_db": -15.0})
	zona("e9_sala", Vector3(32, 2, 78), Vector3(12, 4, 8), {"piso": "wood", "eco": [0.32, 0.65, 0.04, 0.55], "amb": "amb_escola", "amb_db": -22.0})


## Cada trecho de parede ganha o que parede de escola tem: armários, portas de sala, murais, cartazes, mochilas.
func _paredes_dos_corredores() -> void:
	var k := 0
	var sala := 0
	for r in E9_MAPA.size():
		for c in 19:
			if not _cel(r, c) or (r in [3, 4] and c in [8, 9, 10]):
				continue
			for lado: Array in [[-1, 0, 0.0], [1, 0, PI], [0, -1, PI * 0.5], [0, 1, -PI * 0.5]]:
				if _cel(r + lado[0], c + lado[1]) or r + lado[0] < 0 or r + lado[0] > 12 or c + lado[1] < 0 or c + lado[1] > 18:
					continue
				var yaw: float = lado[2]
				var em := Vector3(E9_X0 + c * CEL + 2.0 + lado[1] * 2.0, 0, E9_Z0 + r * CEL + 2.0 + lado[0] * 2.0)
				var b := _b(yaw)
				k += 1
				match (k * 7 + r * 3) % 11:
					0, 3, 7:                            # nove portas de armário
						for i in 3:
							por("f02_armario_esc_b" if (k + i) % 7 == 0 else "f02_armario_esc", em + b * Vector3(-1.12 + i * 1.12, 0, 0.23), yaw)
						bloqueio(Vector3(3.4, 1.9, 0.5), em + b * Vector3(0, 0.95, 0.25), Vector3(0, yaw, 0))
					1, 5:                               # sala com a luz acesa e a turma lá dentro
						_porta_acesa(em, yaw, sala)
						sala += 1
					2:
						por("f02_porta_sala", em + b * Vector3(0, 0, 0.05), yaw, Vector3(1.12, 1.05, 1.0))
						_batente(em, yaw)
						placa(["5A", "8C", "6B", "ZELADORIA", "9A", "4D"][k % 6], em + b * Vector3(0, 2.52, 0.03), yaw, 0.17, Color("3a3028"), "Oswald")
						_cartaz_esc(em + b * Vector3(1.35, 1.95, 0.02), yaw, k)
					4, 9:                               # mural de cortiça com desenhos
						por("f02_mural_cortica", em + b * Vector3(0, 1.95, 0), yaw, Vector3(1.55, 1.0, 1.0))
						for i in 5:
							quadro("esc_desenhos.jpg", em + b * Vector3(-1.05 + i * 0.52, 1.95 + 0.17 * (1 if i % 2 == 0 else -1), 0.034 + i * 0.001), yaw, Vector2(0.56, 0.42), {"grade": Vector2i(4, 3), "i": (k * 5 + i * 7) % 12, "gira": 0.09 * sin(i * 2.3 + k)})
					6:
						por("f02_cabideiro", em + b * Vector3(-0.95, 0, 0), yaw)
						por("f02_cabideiro", em + b * Vector3(0.95, 0, 0), yaw)
					8:
						por("f02_bebedouro_esc", em, yaw)
						bloqueio(Vector3(2.8, 1.2, 0.5), em + b * Vector3(0, 0.6, 0.25), Vector3(0, yaw, 0))
					_:
						_cartaz_esc(em + b * Vector3(-0.8, 1.95, 0.02), yaw, k)
						_cartaz_esc(em + b * Vector3(0.5, 2.0, 0.02), yaw, k + 3)
						modelo("korean_fire_extinguisher_01", em + b * Vector3(1.5, 0.0, 0.22), yaw, {"alt": 0.62, "colide": ""})
	# relógios parados em 07h13 e uma lixeira aqui e ali
	for q: Array in [[Vector3(56.0, 3.1, 69.93), PI], [Vector3(1.93, 3.1, 84.0), -PI * 0.5], [Vector3(16.0, 3.1, 89.937), PI]]:
		por("f02_relogio_parede", q[0], q[1], Vector3.ONE * 1.3)
	for q: Vector3 in [Vector3(1.6, 0, 69.6), Vector3(61.6, 0, 73.0), Vector3(49.4, 0, 93.6)]:
		modelo("f02_lixeira", q, 0.3, {"bruto": true, "colide": ""})


func _batente(em: Vector3, yaw: float) -> void:
	var m := _nog()
	var b := _b(yaw)
	for s: float in [-0.60, 0.60]:
		caixa(Vector3(0.13, 2.32, 0.10), em + b * Vector3(s, 1.16, 0.04), m, false, Vector3(0, yaw, 0))
	caixa(Vector3(1.40, 0.14, 0.12), em + b * Vector3(0, 2.30, 0.045), m, false, Vector3(0, yaw, 0))


func _cartaz_esc(em: Vector3, yaw: float, i: int) -> void:
	quadro("esc_cartazes.jpg", em, yaw, Vector2(0.62, 0.878), {"grade": Vector2i(4, 2), "i": i % 8, "gira": 0.025 * sin(i * 3.1)})


## Porta de sala com a luz acesa por trás do vidro fosco e as crianças de pé. Chegando perto, não tem ninguém.
func _porta_acesa(em: Vector3, yaw: float, i: int) -> void:
	var b := _b(yaw)
	por("f02_porta_sala", em + b * Vector3(0, 0, 0.05), yaw, Vector3(1.12, 1.05, 1.0))
	_batente(em, yaw)
	placa(["1A", "2B", "3C", "7A", "2A", "1C", "3A", "6A"][i % 8], em + b * Vector3(0, 2.52, 0.03), yaw, 0.17, Color("3a3028"), "Oswald")
	var g := em + b * Vector3(0, 1.638, 0.058)
	caixa(Vector3(0.78, 0.84, 0.004), g, liso(Color("f0b868"), 0.6, 0.0, 0.62), false, Vector3(0, yaw, 0))
	for s: float in [-0.26, 0.0, 0.26]:
		caixa(Vector3(0.022, 0.84, 0.02), g + b * Vector3(s, 0, 0.012), _nog(), false, Vector3(0, yaw, 0))
	var q := QuadMesh.new()
	q.size = Vector2(0.78, 0.80)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = load(TEX_PROPRIA + "esc_criancas.png")
	m.uv1_scale = Vector3(0.46, 0.80, 1)
	m.uv1_offset = Vector3([0.02, 0.50, 0.27][i % 3], 0.24, 0)
	var mi := malha(q, Transform3D(b, g + b * Vector3(0, -0.02, 0.006)), m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_vultos.append({"no": mi, "em": g, "a": 1.0})
	luz(g + b * Vector3(0, 0, 0.55), Color("ffcf88"), 0.65, 3.4)


func _sala_da_professora() -> void:
	var par := gesso(Color("cdbd94"))
	var mol := _nog()
	var faixa := gesso(Color("8a5a44"), 0.5)
	# fecha a sala: três portas abertas
	var o := {"moldura": mol, "rodape": faixa, "alt_rodape": 1.1}
	parede(Vector3(26.0, 0, 78.0), Vector3(26.0, 0, 74.0), 4.0, 0.22, par, [{"em": 2.0, "larg": 1.4, "alt": 2.3}], o)
	parede(Vector3(38.0, 0, 74.0), Vector3(38.0, 0, 78.0), 4.0, 0.22, par, [{"em": 2.0, "larg": 1.4, "alt": 2.3}], o)
	parede(Vector3(34.0, 0, 82.0), Vector3(26.0, 0, 82.0), 4.0, 0.22, par, [{"em": 4.0, "larg": 1.4, "alt": 2.3}], o)
	for q: Array in [["EM AULA", Vector3(25.85, 2.62, 76.0), -PI * 0.5], ["EM AULA", Vector3(38.15, 2.62, 76.0), PI * 0.5], ["EM AULA", Vector3(30.0, 2.62, 82.15), 0.0]]:
		placa(q[0], q[1], q[2], 0.18, Color("8a2a20"), "Oswald")
	piso(26.0, 74.0, 38.0, 82.0, 0.012, pbr("wood_floor", 1.8, Color("ecca9e"), {"rug": 0.6}), 0.012)
	# estrado, dois quadros-negros escritos, mesa, globo, esqueleto
	caixa(Vector3(9.6, 0.16, 1.5), Vector3(32.0, 0.08, 74.8), pbr("weathered_planks", 1.4, Color("a08060")), false)
	for k in 2:
		var x := 29.6 + k * 4.96
		por("f02_quadro_negro", Vector3(x, 1.95, 74.0), 0.0)
		quadro("esc_lousa_%s.jpg" % ["a", "b"][k], Vector3(x, 1.95, 74.034), 0.0, Vector2(4.8, 1.35))
	luz(Vector3(32.0, 2.95, 75.3), Color("fff0d0"), 1.1, 5.5)
	modelo("SchoolDesk_01", Vector3(27.3, 0.0, 80.9), PI * 0.5, {"alt": 0.90})
	for rz: float in [78.4, 79.9, 81.2]:
		for rx: float in [28.6, 30.0, 33.4, 34.8, 36.2]:
			if rz > 81.0 and rx < 34.0:
				continue
			modelo("SchoolDesk_01", Vector3(rx, 0.012, rz), PI, {"alt": 0.78})
			modelo("SchoolChair_01", Vector3(rx, 0.012, rz + 0.55), PI, {"alt": 0.86, "colide": ""})
	for i in 7:                                        # o que ficou em cima das carteiras
		quadro("esc_desenhos.jpg", Vector3([28.6, 30.0, 33.4, 34.8, 36.2, 28.6, 33.4][i], 0.80, [78.4, 78.4, 78.4, 78.4, 78.4, 79.9, 79.9][i]), 0.2 * sin(i * 2.0), Vector2(0.30, 0.225), {"grade": Vector2i(4, 3), "i": (i * 5) % 12, "deitada": true})
	modelo("asy_skeleton_stand", Vector3(37.4, 0.012, 80.9), -2.4, {"alt": 1.75})
	for q: Array in [[Vector3(37.985, 2.1, 79.6), -PI * 0.5, 0], [Vector3(26.015, 2.1, 79.4), PI * 0.5, 7]]:
		_cartaz_esc(q[0], q[1], q[2])
	_calha(Vector3(29.6, 4.0, 78.6), 0.0, 1.5, 9.0, true, Color("ffeccc"))
	_calha(Vector3(34.8, 4.0, 78.6), 0.0, 1.5, 9.0, true, Color("ffeccc"))
	_prof = Professora.new()
	_prof.sala = AABB(Vector3(26.0, 0.0, 74.0), Vector3(12.0, 4.0, 8.0))
	_prof.altura = 1.9
	_prof.montar(self, "cri_professora", Vector3(31.0, 0.17, 75.0), PI)
	_prof.giz = AudioStreamPlayer3D.new()
	_prof.giz.stream = Fita02Som.fluxo("giz", true)
	_prof.giz.unit_size = 3.2
	_prof.giz.max_distance = 30.0
	_prof.giz.volume_db = -4.0
	_prof.giz.bus = &"Creature"
	_prof.giz.position = Vector3(0, 1.6, 0.4)
	_prof.add_child(_prof.giz)
	_prof.comecar.call_deferred()


# ================================================================= e11 · Refeitório
func _refeitorio() -> void:
	var par := gesso(Color("d2c8a4"))
	var az := gesso(Color("7fa090"), 0.4)
	_quarto(16.0, 114.0, 56.0, 138.0, 6.0, par, {"piso": estampa("esc_piso.jpg", 4.0, "", {"rug": 0.35}), "teto": forro(Color("dcd6c0"), 0.07), "rodape": az, "alt_rodape": 1.5, "moldura": _nog()},
		{"n": [{"em": 24.0, "larg": 2.4, "alt": 2.6}]})
	# trezentos lugares: trinta mesas de dez, trezentas bandejas
	for r in 5:
		for c in 3:
			for h in 2:
				var em := Vector3(20.7 + c * 13.0 + h * 3.64, 0, 118.6 + r * 3.1)
				por("f02_mesa_esc", em, 0.0, Vector3.ONE, "caixa")
				for i in 10:
					if r == 1 and c == 1 and h == 1 and i == 2:
						continue
					por("f02_bandeja_longe", em + Vector3(-1.42 + (i % 5) * 0.71, 0.762, -0.19 if i < 5 else 0.19), 0.03 * sin(i * 5.0 + r))
	# o único prato servido
	var ps := Vector3(20.7 + 13.0 + 3.64 - 1.42 + 2 * 0.71, 0.762, 118.6 + 3.1 - 0.19)
	modelo("f02_bandeja_quente", ps, PI, {"bruto": true, "colide": ""})
	particulas("fumaca", ps + Vector3(0, 0.09, 0), Vector3(0.24, 0.03, 0.18), 16)
	foco(ps + Vector3(0, 4.4, 0.02), ps, Color("ffd49a"), 7.0, 7.0, 15.0, true)
	cilindro(0.20, 0.24, ps + Vector3(0, 4.52, 0), liso(Color("2a3a34"), 0.45, 0.3), false, Vector3.ZERO, 0.06)
	facho(ps + Vector3(0, 4.4, 0), ps, 0.14, 1.15, Color("ffd49a"), 0.05, 1.0)
	luz(ps + Vector3(0, 0.9, 0), Color("ffb870"), 0.35, 3.0)
	caixa(Vector3(0.22, 0.09, 0.006), ps + Vector3(0, 0.06, -0.21), liso(Color("f0e8d4"), 0.8), false, Vector3(0.35, PI, 0))
	placa("7B · Helena", ps + Vector3(0, 0.062, -0.216), PI, 0.052, Color("2a3454"), "Caveat")
	cilindro(0.012, 1.0, ps + Vector3(0, 4.9, 0), liso(Color("1a1a1c"), 0.6), false)
	interagir(ps + Vector3(0, 0.35, -0.3), Vector3(1.2, 0.8, 1.0), "MESA SERVIDA — OLHAR", _ver_mesa_servida)
	modelo("f02_mochila_infantil", ps + Vector3(0.1, -0.31, -0.62), PI + 0.3, {"bruto": true, "colide": ""})
	# a cozinha: balcões térmicos, coifa, porta de enrolar, cardápio
	for i in 4:
		por("f02_balcao_quente", Vector3(28.6 + i * 3.4, 0, 135.2), PI, Vector3.ONE, "caixa")
	caixa(Vector3(14.0, 2.6, 0.12), Vector3(33.7, 2.9, 137.8), pbr("painted_metal_shutter", 1.4, Color("9aa4a8")), false)
	placa("COZINHA", Vector3(33.7, 4.6, 137.80), PI, 0.55, Color("3a3028"), "Oswald")
	quadro("esc_cardapio.jpg", Vector3(45.6, 2.6, 137.82), PI, Vector2(3.0, 2.07))
	for q: Array in [[Vector3(16.17, 2.6, 121.0), PI * 0.5, 0], [Vector3(16.17, 2.6, 126.0), PI * 0.5, 5], [Vector3(16.17, 2.6, 131.0), PI * 0.5, 7]]:
		quadro("esc_cartazes.jpg", q[0], q[1], Vector2(1.2, 1.7), {"grade": Vector2i(4, 2), "i": q[2]})
	for z: float in [118.0, 123.0, 128.0, 133.0]:
		por("f02_esc_janela", Vector3(55.85, 2.0, z), -PI * 0.5)
	for x: float in [20.5, 25.5, 30.5, 49.0, 53.0]:    # a parede da porta: janelas para o corredor, tapadas de papel
		por("f02_esc_janela", Vector3(x, 2.0, 114.15), 0.0)
	letras("MASTIGUE  EM  SILÊNCIO", Vector3(16.17, 4.55, 126.0), PI * 0.5, 0.62, liso(Color("3f6a5a"), 0.5), 0.04)
	por("f02_relogio_parede", Vector3(40.0, 4.3, 114.17), 0.0, Vector3.ONE * 2.0)
	for i in 9:                                        # vigas de concreto do teto
		caixa(Vector3(0.30, 0.42, 24.0), Vector3(20.0 + i * 4.0, 5.78, 126.0), gesso(Color("b8b09a")), false)
	for q: Array in [[22.5, 121.0, 1], [35.5, 121.0, 0], [48.5, 121.0, 1], [22.5, 129.0, 0], [35.5, 129.0, 2], [48.5, 129.0, 0]]:
		if q[2] == 0:
			modelo("f02_calha", Vector3(q[0], 6.0, q[1]), 0.0, {"bruto": true, "tinta": Color(0.3, 0.3, 0.3), "colide": ""})
		else:
			var l := _calha(Vector3(q[0], 6.0, q[1]), 0.0, 3.4, 15.0, true)
			if q[2] == 2:
				_pisca(l)
	luz(Vector3(33.7, 2.4, 134.2), Color("ffe0b0"), 1.2, 7.0)
	zona("e11", Vector3(36, 3, 126), Vector3(40, 6, 24), {"piso": "tile", "eco": [0.66, 0.45, 0.05, 0.85], "amb": "amb_escola", "amb_db": -16.0})


func _ver_mesa_servida() -> void:
	main.pista("e11", "e4b")
	main.anotar("mesa_e11", "Refeitório: trezentos lugares, uma mesa servida e quente. A plaquinha diz 7B — Helena. É o único prato de hoje.")
	await main.ler("Mesa servida", "Trezentas bandejas vazias. Trezentos lugares. E um prato só, no meio do salão, cheio e fumegando.\n\nA plaquinha ao lado: 7B, HELENA.\n\nO resto é mesa posta pra ninguém. Quem tem prato servido é quem está na chamada.", [], {"papel": "papel_velho"})


# ================================================================= e3b · Sala de ruído
func _sala_ruido() -> void:
	var par := gesso(Color("7f8f8a"), 0.9)
	_quarto(-24.0, 76.0, -6.0, 90.0, 4.0, par, {"piso": pbr("old_linoleum_flooring_01", 2.4, Color("7c8a84"), {"rug": 0.45}), "teto": gesso(Color("5a6460")), "rodape": gesso(Color("3a4a46"), 0.5), "alt_rodape": 1.1, "moldura": _nog()},
		{"e": [{"em": 8.0, "larg": 1.4, "alt": 2.3}], "n": [{"em": 9.0, "larg": 1.4, "alt": 2.3}]})
	# a parede de televisões
	var g := RandomNumberGenerator.new()
	g.seed = 13
	var lista := []
	var cores := [Color("2a2622"), Color("5a4030"), Color("3a3e40"), Color("6a5a44"), Color("1e2226")]
	for c in 15:
		var y := 0.0
		for r in 6:
			var h := 0.50 + 0.10 * g.randf()
			if y + h > 3.7:
				break
			var em := Vector3(-23.35 + 0.10 * g.randf(), y + h * 0.5, 77.35 + c * 0.807)
			var yaw := PI * 0.5 + g.randf_range(-0.07, 0.07)
			var b := _b(yaw)
			caixa(Vector3(0.76, h - 0.012, 0.52), em, liso(cores[g.randi() % 5], 0.5, 0.1), false, Vector3(0, yaw, 0))
			caixa(Vector3(0.62, h - 0.09, 0.03), em + b * Vector3(-0.045, 0, 0.262), liso(Color("101214"), 0.35), false, Vector3(0, yaw, 0))
			for k in 2:
				cilindro(0.020, 0.03, em + b * Vector3(0.325, 0.10 - 0.11 * k, 0.27), liso(Color("b8b2a4"), 0.4, 0.5), false, Vector3(0, yaw, PI * 0.5), -1.0, "", 10)
			if c == 7 and r == 2:
				_tv_009 = placa("009", em + b * Vector3(-0.045, 0, 0.285), yaw, 0.26, Color("d8f0e0"), "SpecialElite-Regular", 2.2)
				_tv_009.visible = false
			lista.append([Transform3D(b.scaled_local(Vector3(1, (h - 0.13) / 0.42, 1)), em + b * Vector3(-0.045, 0, 0.279)), [0, 0, 0, 1, 0, 4, 0, 3, 0, 4][g.randi() % 10], g.randi() % 12])
			y += h
	bloqueio(Vector3(1.0, 4, 12.4), Vector3(-23.4, 2, 83.0))
	_tvs.append(telas(lista, Vector2(0.56, 0.42), 1.5, "res://assets/fita02/tex/esc_desenhos.jpg"))
	_tvs[0].set_shader_parameter("grade", Vector2(4, 3))
	# rádios, caixas de som e mais televisores nas laterais
	var mad := pbr("weathered_planks", 1.3, Color("8a7058"))
	var lados := []
	for lz: Array in [[76.55, 0.0], [89.45, PI]]:
		for y: float in [0.45, 1.15, 1.85]:
			for x0: float in [-20.6] if float(lz[1]) == 0.0 else [-20.6, -13.0]:
				caixa(Vector3(3.9 if float(lz[1]) == 0.0 else 6.4, 0.04, 0.52), Vector3(x0 + (1.95 if float(lz[1]) == 0.0 else 3.2) - (1.8 if float(lz[1]) == 0.0 else 1.8), y, lz[0]), mad, false)
				for i in 5 if float(lz[1]) == 0.0 else 8:
					var p := Vector3(x0 - 1.45 + i * 0.78, y + 0.02, lz[0])
					match (i * 3 + int(y * 10.0)) % 4:
						0:
							modelo("boombox", p, float(lz[1]) + 0.1 * sin(i), {"alt": 0.34, "colide": ""})
						1:                                 # caixa acústica
							caixa(Vector3(0.42, 0.56, 0.36), p + Vector3(0, 0.28, 0), liso(Color("2e2620"), 0.6), false)
							for q: Array in [[0.18, 0.15], [0.07, 0.42]]:
								cilindro(q[0], 0.02, p + _b(lz[1]) * Vector3(0, q[1] + 0.02, 0.185), liso(Color("0c0c0e"), 0.8), false, Vector3(PI * 0.5, 0, 0))
						_:
							var b2 := _b(float(lz[1]) + 0.08 * sin(i * 2.0))
							caixa(Vector3(0.60, 0.48, 0.42), p + Vector3(0, 0.24, 0), liso(cores[(i * 2) % 5], 0.5), false, Vector3(0, float(lz[1]), 0))
							lados.append([Transform3D(b2, p + _b(lz[1]) * Vector3(-0.04, 0.25, 0.222)), 0 if i % 3 else 1, i])
	_tvs.append(telas(lados, Vector2(0.44, 0.34), 1.3))
	for m in _tvs:
		m.set_shader_parameter("ligado", 1.0)
	# a cadeira do treino, os cabos que saem dela, a lâmpada em cima
	var cad := Vector3(-15.4, 0, 83.0)
	modelo("f02_cadeira_treino", cad, -PI * 0.5, {"bruto": true, "colide": ""})
	bloqueio(Vector3(0.7, 1.6, 0.7), cad + Vector3(0, 0.8, 0))
	cilindro(1.5, 0.02, cad + Vector3(0, 0.01, 0), gesso(Color("b8b09a"), 0.7), false, Vector3.ZERO, -1.0, "", 40)
	var pre := liso(Color("101012"), 0.6)
	for i in 7:
		var z := 78.4 + i * 1.5
		tubo(PackedVector3Array([cad + Vector3(0.25, 0.9, 0.12 * (i - 3) * 0.3), cad + Vector3(0.5, 0.15, 0.10 * (i - 3)), cad + Vector3(-0.2, 0.02, 0.5 * (i - 3)), Vector3(-19.5, 0.02, z + 0.4 * sin(i * 2.0)), Vector3(-22.6, 0.05, z)]), 0.012, pre, false, true, 6)
	cilindro(0.010, 1.5, cad + Vector3(0, 3.25, 0), pre, false)
	cilindro(0.26, 0.20, cad + Vector3(0, 2.5, 0), liso(Color("3a4a46"), 0.5, 0.3), false, Vector3.ZERO, 0.06)
	esfera(Vector3.ONE * 0.055, cad + Vector3(0, 2.42, 0), liso(Color("ffe8b8"), 0.4, 0.0, 5.0))
	foco(cad + Vector3(0, 2.42, 0), cad + Vector3(0, 0, 0.01), Color("ffe6bc"), 6.0, 5.0, 44.0, true)
	facho(cad + Vector3(0, 2.40, 0), cad + Vector3(0, 0.05, 0), 0.14, 1.9, Color("ffe6bc"), 0.06, 1.2)
	for q: Array in [[Vector3(-21.6, 1.9, 79.6), 3.6], [Vector3(-21.6, 1.9, 86.4), 3.6], [Vector3(-13.0, 1.7, 87.6), 1.8], [Vector3(-18.4, 1.5, 78.2), 1.6]]:
		var l := luz(q[0], Color("a8c4ff"), q[1], 11.0)
		l.set_meta("base", q[1])
		_tv_luz.append(l)
	_ruido_som = som3d("amb_ruido", Vector3(-20.0, 1.6, 83.0), -5.0, 24.0)
	interagir(cad + Vector3(-0.62, 1.05, 0), Vector3(0.9, 1.0, 1.1), "FOLHA DE TREINO — LER", _ler_folha)
	if main.feito("leitura"):
		_calar.call_deferred(true)
	zona("e3b", Vector3(-15, 2, 83), Vector3(18, 4, 14), {"piso": "tile", "eco": [0.62, 0.48, 0.1, 0.9], "amb": "amb_escola", "amb_db": -26.0})


var _tv_009: Label3D


## Treino cumprido: tudo se cala. Só uma televisão continua acesa.
func _calar(de_uma_vez := false) -> void:
	if _ruido_som != null:
		_ruido_som.stop()
	for m in _tvs:
		if de_uma_vez:
			m.set_shader_parameter("ligado", 0.0)
		else:
			create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter("ligado", v), 1.0, 0.0, 0.25)
	for l in _tv_luz:
		l.set_meta("base", 0.0)
	if _tv_009 != null:
		_tv_009.visible = true


func _ler_folha() -> void:
	if main.trocando or not main.livre() or _lendo_folha:
		return
	if main.feito("leitura"):
		await main.ler("Folha de treino", "A folha continua no suporte. Agora ela diz, em voz nenhuma:\n\n“Toda noite, às sete e treze, a escola espera. As cobaias entram em fila e leem em voz alta. Quem lê sem errar ganha um número. A professora anota. Depois da aula, ninguém volta para casa.”\n\nO silêncio aqui dentro é pior que o barulho.", [], {"papel": "papel_branco"})
		return
	_lendo_folha = true
	main.tocar("papel", -12.0)
	await main.ler("Folha de treino", "Uma cadeira com correias, um fone, um suporte de partitura com uma folha de leitura infantil. Em volta, uma centena de aparelhos ligados, cada um numa altura.\n\nEmbaixo da folha, as instruções: “O ruído troca as palavras. O paciente lê sem errar.”\n\nRespiro fundo, como se ensina a fazer quando o mundo grita: lê o que tá na sua frente e não escuta o resto.", [], {"papel": "papel_branco"})
	var jan := Fita02Leitura.new()
	jan.main = main
	jan.set_meta("robo_espera", true)                  # no teste, o robô joga o treino inteiro
	var r: Variant = await main.janela(jan)
	if r is bool and r:
		main.marcar("leitura")
		_calar()
		main.anotar("leitura_e3b", "Sala de ruído: treino de leitura da PGPM. Achei as seis palavras que o barulho trocou. A folha acabou dizendo outra coisa. A pulseira é da 009.")
		main.falas([["A sala inteira emudeceu de uma vez. Cem aparelhos, cem silêncios.", 3.0], ["“Pode ir, paciente.” Eu não sou paciente de nada. A pulseira no meu pulso é a da 009.", 3.6]])
		_atualizar_objetivo()
	else:
		main.legenda("Larguei a folha. O barulho ficou.", 2.6)
	_lendo_folha = false


# ================================================================= e12 · Laboratório
func _laboratorio() -> void:
	var par := gesso(Color("bccabf"))
	var az := pbr("long_white_tiles", 1.3, Color("dfeee6"), {"rug": 0.55})
	_quarto(-24.0, 64.0, -6.0, 76.0, 4.0, par, {"piso": pbr("square_tiles_03", 1.2, Color("8fa39a"), {"so_relevo": true, "rug": 0.45}), "teto": forro(Color("d0d6cc"), 0.10), "rodape": az, "alt_rodape": 1.5}, {}, "s")
	parede(Vector3(-6.0, 0, 75.84), Vector3(-24.0, 0, 75.84), 4.0, 0.02, par, [{"em": 9.0, "larg": 1.4, "alt": 2.3}], {"rodape": az, "alt_rodape": 1.5})
	_porta(Vector3(-15.0, 0, 76.0), "x", 1.2, {"nome": "LABORATÓRIO", "id": "porta_e12", "alt": 2.2})
	# bancadas em duas filas
	for q: Array in [[-20.4, 68.6], [-17.8, 68.6], [-20.4, 72.2], [-17.8, 72.2], [-10.6, 68.6], [-10.6, 72.2]]:
		por("f02_bancada_lab", Vector3(q[0], 0, q[1]), 0.0, Vector3.ONE, "caixa")
		for s: float in [-0.6, 0.5]:
			modelo("lab_stool", Vector3(q[0] + s, 0, float(q[1]) + 0.85), s, {"alt": 0.62, "colide": ""})
	# os três da mistura, na bancada da frente, e o bico aceso
	var fr := [["ESMALTE", Color("b83a34")], ["TINTA", Color("2f66a8")], ["SAL DE VIDRO", Color("6fb488")]]
	for i in 3:
		var p := Vector3(-11.3 + i * 0.42, 0.93, 68.45)
		_frasco(p, fr[i][1], 0.24 + 0.03 * i)
		placa(fr[i][0], p + Vector3(0, 0.07, 0.076), 0.0, 0.030, Color("1a1a1a"), "PatrickHand")
	for q: Array in [[Vector3(-20.9, 0.93, 68.5), 0], [Vector3(-20.5, 0.93, 68.7), 1], [Vector3(-18.2, 0.93, 72.1), 2], [Vector3(-10.9, 0.93, 72.3), 3], [Vector3(-10.4, 0.93, 72.0), 4], [Vector3(-17.6, 0.93, 68.6), 4]]:
		_frasco(q[0], [Color("d0b040"), Color("7a4a9a"), Color("c87a3a"), Color("8ab0c8"), Color("cfd8d0")][q[1]], 0.16 + 0.03 * int(q[1]))
	modelo("chemistry_set", Vector3(-20.2, 0.93, 72.1), 0.1, {"alt": 0.42, "colide": ""})
	modelo("vintage_microscope", Vector3(-17.9, 0.93, 68.5), 2.6, {"alt": 0.38, "colide": ""})
	modelo("bunsen_burner", Vector3(-9.85, 0.93, 68.5), 0.0, {"alt": 0.17, "colide": ""})
	cilindro(0.018, 0.15, Vector3(-9.85, 1.17, 68.5), liso(Color(0.35, 0.60, 1.0, 0.7), 0.5, 0.0, 4.0), false, Vector3.ZERO, 0.002)
	_pisca(luz(Vector3(-9.85, 1.25, 68.5), Color("6aa8ff"), 1.1, 4.0))
	# o vidro que escorreu para dentro
	for z: float in [68.0, 72.0]:
		por("f02_vidro_derretido", Vector3(-23.85, 1.45, z), PI * 0.5)
		caixa(Vector3(0.03, 1.7, 2.0), Vector3(-23.835, 2.3, z), liso(Color("0a0e14"), 0.6), false)
	luz(Vector3(-22.4, 1.5, 70.0), Color("a8d8d8"), 0.8, 4.5)
	# as duas sombras queimadas no azulejo
	quadro("esc_queimado.png", Vector3(-6.205, 1.02, 70.0), -PI * 0.5, Vector2(2.06, 2.06), {"macio": true})
	interagir(Vector3(-6.7, 1.4, 70.0), Vector3(0.9, 2.2, 2.6), "OPERADORES — OLHAR", _ver_operadores)
	foco(Vector3(-9.4, 3.7, 70.0), Vector3(-6.1, 0.9, 70.0), Color("e8fff4"), 5.0, 7.0, 32.0, true)
	# a lousa da mistura
	por("f02_quadro_negro", Vector3(-15.0, 2.05, 64.15), 0.0)
	quadro("esc_lousa_lab.jpg", Vector3(-15.0, 2.05, 64.184), 0.0, Vector2(4.8, 1.35))
	luz(Vector3(-15.0, 3.0, 65.2), Color("fff4dc"), 1.0, 4.5)
	interagir(Vector3(-15.0, 2.0, 64.7), Vector3(4.6, 1.8, 0.9), "QUADRO DO LABORATÓRIO — LER", _ver_quadro_lab)
	_cartaz_esc(Vector3(-19.4, 2.2, 64.17), 0.0, 7)
	_cartaz_esc(Vector3(-10.6, 2.2, 64.17), 0.0, 1)
	por("f02_relogio_parede", Vector3(-8.4, 2.9, 64.17), 0.0)
	_calha(Vector3(-19.0, 4.0, 70.4), 0.0, 1.5, 9.0, true, Color("d4f0e6"))
	_pisca(_calha(Vector3(-11.0, 4.0, 72.6), 0.0, 1.2, 8.0, false, Color("d4f0e6")))
	zona("e12", Vector3(-15, 2, 70), Vector3(18, 4, 12), {"piso": "tile", "eco": [0.45, 0.58, 0.15, 0.8], "amb": "amb_escola", "amb_db": -22.0})


func _frasco(p: Vector3, cor: Color, h: float) -> void:
	var vd := vidro(Color(0.8, 0.9, 0.9, 0.22))
	cilindro(0.068, h * 0.52, p + Vector3(0, h * 0.27, 0), liso(cor, 0.12), false, Vector3.ZERO, -1.0, "", 18)
	cilindro(0.074, h * 0.72, p + Vector3(0, h * 0.36, 0), vd, false, Vector3.ZERO, -1.0, "", 18)
	cilindro(0.074, h * 0.12, p + Vector3(0, h * 0.78, 0), vd, false, Vector3.ZERO, 0.026, "", 18)
	cilindro(0.030, h * 0.16, p + Vector3(0, h * 0.92, 0), _nog(), false, Vector3.ZERO, 0.026, "", 12)


func _ver_quadro_lab() -> void:
	main.pista("e12", "f8")
	main.anotar("quadro_e12", "Quadro do Laboratório: solvente = 1º esmalte de unha, 2º tinta de crachá, 3º sal de vidro. Aquecer só no fim.")
	await main.ler("Quadro do Laboratório", "MISTURA DO SOLVENTE (tira tinta de crachá)\n\n1º  Esmalte de unha. Dissolve a película.\n2º  Tinta de crachá. Sai inteira, sem rasgar o papel.\n3º  Sal de vidro. Fixa o que ficou.\n\nAquecer só no fim. Não beber.", ["res://assets/fita02/tex/esc_lousa_lab.jpg"], {"papel": "papel_branco"})


func _ver_operadores() -> void:
	await main.ler("Os dois operadores", "Duas sombras queimadas no azulejo, do tamanho de gente grande. Uma parada, de braços soltos. A outra apontando pro vidro derretido.\n\nSem nome. Só dois crachás no chão, com o número raspado.\n\nO vidro derreteu pra dentro. Quem estava aqui derreteu junto.", [], {"papel": "papel_velho"})


# ================================================================= e4b · Sala 7B
func _sala_7b() -> void:
	var par := gesso(Color("d6c8a0"))
	var faixa := gesso(Color("5f7f8a"), 0.5)
	var mol := _nog()
	_quarto(70.0, 76.0, 82.0, 86.0, 4.0, par, {"piso": pbr("wood_floor", 1.8, Color("ecca9e"), {"rug": 0.6}), "teto": forro(Color("dcd4bc"), 0.08), "rodape": faixa, "alt_rodape": 1.1, "moldura": mol},
		{"w": [{"em": 6.0, "larg": 1.4, "alt": 2.3}]}, "s")
	parede(Vector3(82.0, 0, 85.78), Vector3(70.0, 0, 85.78), 4.0, 0.02, par, [{"em": 6.0, "larg": 1.4, "alt": 2.3}], {"rodape": faixa, "alt_rodape": 1.1})
	_porta_teatro = _porta(Vector3(76.0, 0, 86.0), "x", 1.2, {"nome": "TEATRO", "tranca": _pode_teatro, "id": "porta_teatro", "alt": 2.2, "aviso": "Trancada. Atrás dela tem cheiro de poeira e de palco. A chamada ainda não terminou."})
	placa("TEATRO", Vector3(76.0, 2.62, 85.74), PI, 0.22, Color("8a2a20"), "Oswald")
	# lousa da chamada, mesa e o livro aberto
	por("f02_quadro_negro", Vector3(76.0, 1.98, 76.15), 0.0)
	quadro("esc_lousa_7b.jpg", Vector3(76.0, 1.98, 76.184), 0.0, Vector2(4.8, 1.35))
	luz(Vector3(76.0, 3.0, 77.2), Color("fff0d0"), 1.1, 5.0)
	modelo("metal_office_desk", Vector3(74.0, 0, 77.9), 0.0, {"alt": 0.79})
	var liv := Vector3(74.0, 0.815, 78.0)
	caixa(Vector3(0.62, 0.035, 0.42), liv - Vector3(0, 0.012, 0), liso(Color("5a2a24"), 0.7), false)
	quadro("esc_chamada.jpg", liv + Vector3(0, 0.0065, 0), 0.0, Vector2(0.60, 0.393), {"deitada": true})
	modelo("f02_lampada_banco", Vector3(74.75, 0.79, 77.75), 0.0, {"bruto": true, "colide": ""})
	luz(Vector3(74.5, 1.2, 77.95), Color("ffd8a0"), 0.9, 3.0)
	interagir(liv + Vector3(0, 0.22, 0), Vector3(1.0, 0.6, 0.9), "FAZER A CHAMADA — OUVIR", _fazer_chamada)
	# a foto da turma
	quadro("esc_foto_7b.jpg", Vector3(81.80, 1.95, 80.4), -PI * 0.5, Vector2(1.90, 1.613))
	for q: Array in [[Vector3(0, 0.85, 0), Vector3(0.06, 0.10, 2.10)], [Vector3(0, -0.85, 0), Vector3(0.06, 0.10, 2.10)], [Vector3(0, 0, 1.0), Vector3(0.06, 1.80, 0.10)], [Vector3(0, 0, -1.0), Vector3(0.06, 1.80, 0.10)]]:
		caixa(q[1], Vector3(81.80, 1.95, 80.4) + q[0], mol, false)
	luz(Vector3(80.8, 3.0, 80.4), Color("ffe0b0"), 0.9, 3.6)
	interagir(Vector3(81.5, 1.95, 80.4), Vector3(0.7, 1.9, 2.1), "FOTO DA TURMA — OLHAR", _ver_foto)
	# cinco carteiras com nome: quatro com papel preto, a da Helena com o caderno aberto
	var pos := [Vector3(73.0, 0, 80.9), Vector3(75.6, 0, 80.9), Vector3(78.2, 0, 80.9), Vector3(74.3, 0, 83.2), Vector3(77.1, 0, 83.2)]
	for i in 5:
		var p: Vector3 = pos[i]
		modelo("SchoolDesk_01", p, PI, {"alt": 0.78})
		modelo("SchoolChair_01", p + Vector3(0.12 if i == 2 else 0.0, 0, 0.62 if i == 2 else 0.52), PI + (0.5 if i == 2 else 0.0), {"alt": 0.86, "colide": ""})
		caixa(Vector3(0.24, 0.085, 0.010), p + Vector3(0, 0.825, -0.20), liso(Color("efe6d0"), 0.8), false, Vector3(-0.2, 0, 0))
		placa(["Bento", "Clara", "Helena", "Damião", "Ícaro"][i], p + Vector3(0, 0.827, -0.193), 0.0, 0.052, Color("2c3454"), "Caveat")
		if i == 2:
			quadro("esc_desenhos.jpg", p + Vector3(0.02, 0.795, 0.06), 0.06, Vector2(0.32, 0.24), {"grade": Vector2i(4, 3), "i": 4, "deitada": true})
			modelo("f02_mochila_infantil", p + Vector3(0.42, 0, 0.3), 0.4, {"bruto": true, "colide": ""})
		else:
			caixa(Vector3(0.24, 0.004, 0.27), p + Vector3(0.01 * i, 0.793, 0.05), liso(Color("08080a"), 0.95), false, Vector3(0, 0.12 * sin(i * 2.0), 0))
	modelo("f02_corneta_parede", Vector3(70.45, 3.3, 77.0), PI * 0.5 + 0.5, {"bruto": true, "colide": ""})
	por("f02_cabideiro", Vector3(80.2, 0, 76.15), 0.0)
	por("f02_mural_cortica", Vector3(70.15, 1.95, 83.6), PI * 0.5)
	for i in 4:
		quadro("esc_desenhos.jpg", Vector3(70.19 + i * 0.001, 1.95 + 0.15 * (1 if i % 2 else -1), 84.25 - i * 0.43), PI * 0.5, Vector2(0.52, 0.39), {"grade": Vector2i(4, 3), "i": [1, 3, 10, 0][i], "gira": 0.06 * sin(i * 2.0)})
	_calha(Vector3(73.6, 4.0, 81.6), 0.0, 1.35, 8.0, true, Color("ffeccc"))
	_pisca(_calha(Vector3(78.8, 4.0, 81.6), 0.0, 1.35, 8.0, false, Color("ffeccc")))
	zona("e4b", Vector3(76, 2, 81), Vector3(12, 4, 10), {"piso": "wood", "eco": [0.32, 0.68, 0.03, 0.55], "amb": "amb_escola", "amb_db": -22.0})


func _ver_foto() -> void:
	main.anotar("foto_e4b", "Foto da turma 7B: Bento, Clara, Helena, Damião, Ícaro. Quatro com papel preto na cara. Só Helena está com o rosto limpo.")
	await main.ler("Foto da turma — 7B", "Cinco crianças na frente das janelas da escola. Embaixo de cada uma, o nome: Bento. Clara. Helena. Damião. Ícaro.\n\nSó que o rosto de quatro deles está coberto com papel preto, cortado do tamanho da cara. O da Helena é o único que sobrou limpo.\n\nNessa sala, hoje, quem tá é só ela.", ["res://assets/fita02/tex/esc_foto_7b.jpg"], {"papel": "papel_branco"})


func _fazer_chamada() -> void:
	if main.trocando or not main.livre() or _chamando:
		return
	if main.feito("presenca"):
		await main.ler("Chamada", "Já respondi. A sala tá em silêncio, e a janela acesa da escola apagou.\n\nNa página da esquerda, a linha com o meu nome continua em branco.", ["res://assets/fita02/tex/esc_chamada.jpg"], {"papel": "papel_pautado"})
		return
	if not main.feito("leitura"):
		main.tocar("trancado", -12.0)
		main.legenda("Não dá pra ouvir a voz com o zumbido daquela sala de aparelhos no fim do corredor. Primeiro o treino de leitura.", 4.0)
		return
	_chamando = true
	await main.ler("Livro de chamada", "O livro está aberto na página de hoje. À direita, a turma. À esquerda, com a mesma letra, os visitantes: Jericó, Sunny, Dottir, Kevin. Todos com o carimbo de AUSENTE.\n\nO último nome é o meu. Ainda sem carimbo.", ["res://assets/fita02/tex/esc_chamada.jpg"], {"papel": "papel_pautado"})
	await main.ligacao([
		["", "A corneta chia. A voz vem devagar, como quem acompanha a lista com o dedo."],
		["voz", "Bento."],
		["voz", "Clara."],
		["voz", "Damião."],
		["voz", "Helena."],
		["voz", "Ícaro."],
	], "voz")
	var r: String = await main.digitar("A lista pergunta: quem responde PRESENTE?", "Só responde quem está na sala. A foto da turma mostra quem é, e o prato servido no refeitório confirma.", {"max": 24, "exemplo": "nome"})
	if _alnum(r) == "HELENA":
		main.marcar("presenca")
		main.tocar("acerto", -6.0)
		await main.ligacao([
			["", "“Presente.” Fui eu que falei. Pela Helena. Ninguém mais ia falar."],
			["voz", "Oribela Narciso."],
			["", "Fiquei quieta. Contei até treze."],
			["voz", "Oribela Narciso."],
			["", "Não respondi. Quem responde fica."],
		], "voz")
		main.anotar("chamada_e4b", "Chamada da 7B: respondi presente pela Helena, a única na foto. Depois chamaram o meu nome, duas vezes. Não respondi. A janela acesa se apagou.")
		_apagar_janelas()
		main.legenda("Lá fora, a única janela acesa da escola apagou. A porta do teatro destravou.", 4.2)
		_atualizar_objetivo()
	elif r == "":
		main.legenda("Fechei o livro. A voz continua chamando os outros nomes.", 3.0)
	else:
		main.tocar("erro", -8.0)
		main.legenda("Errado. A voz risca o nome: AUSENTE. E a chamada recomeça do começo.", 3.6)
	_chamando = false


# ================================================================= e5b · Teatro
const PAL := 1.15                                 # altura do palco


func _teatro() -> void:
	var par := gesso(Color("7c3236"), 0.85)
	var mad := _lambri()
	var ouro := liso(Color("b98f42"), 0.38, 0.65)
	var mol := _nog()
	piso(70.0, 86.0, 106.0, 126.0, 0.0, pbr("wood_floor", 2.4, Color("d8b490"), {"rug": 0.6}), 0.4)
	teto(70.0, 86.0, 106.0, 126.0, 16.0, forro(Color("5a3434"), 0.05), 0.3)
	var o := {"rodape": mad, "alt_rodape": 1.6, "moldura": mol}
	parede(Vector3(70.0, 0, 86.0), Vector3(106.0, 0, 86.0), 16.0, 0.4, par, [{"em": 6.0, "larg": 1.4, "alt": 2.3}], o)
	parede(Vector3(106.0, 0, 126.0), Vector3(106.0, 0, 86.0), 16.0, 0.4, par, [{"em": 35.5, "larg": 1.4, "alt": 2.3}], o)
	parede(Vector3(106.0, 0, 126.0), Vector3(70.0, 0, 126.0), 16.0, 0.4, liso(Color("141214"), 0.95))
	parede(Vector3(70.0, 0, 126.0), Vector3(70.0, 0, 86.0), 16.0, 0.4, par, [], o)
	# pilastras, frisos dourados, arandelas e camarotes
	for x: float in [70.26, 105.74]:
		var s := 1.0 if x < 88.0 else -1.0
		for y: float in [1.68, 5.0, 12.6]:
			caixa(Vector3(0.10, 0.12, 30.0), Vector3(x, y, 101.5), ouro, false)
		for i in 6:
			var z := 87.0 + i * 5.6
			caixa(Vector3(0.24, 12.6, 0.62), Vector3(x, 6.3, z), gesso(Color("94484a"), 0.8), false)
			caixa(Vector3(0.34, 0.34, 0.82), Vector3(x, 12.4, z), ouro, false)
			if i < 5:
				por("f02_arandela", Vector3(x - s * 0.06, 3.1, z + 2.8), PI * 0.5 * s, Vector3.ONE * 1.3)
				if i % 2 == 0:
					luz(Vector3(x + s * 0.7, 3.4, z + 2.8), Color("ffc48a"), 2.6, 9.5)
		for i in 3:
			var z := 92.6 + i * 5.6
			caixa(Vector3(1.5, 0.22, 4.0), Vector3(x + s * 0.75, 6.0, z), mad, false)
			caixa(Vector3(0.12, 0.95, 4.0), Vector3(x + s * 1.46, 6.55, z), par, false)
			caixa(Vector3(0.22, 0.12, 4.1), Vector3(x + s * 1.46, 7.05, z), ouro, false)
			caixa(Vector3(0.04, 3.4, 3.4), Vector3(x + s * 0.06, 7.9, z), liso(Color("0c0808"), 0.95), false)
			for k: float in [-1.55, 1.55]:
				pano(Vector2(0.9, 3.4), Vector3(x + s * 0.18, 9.6, z + k), PI * 0.5 * s, null, {"cor": Color("6a1c24"), "dobras": 0.05, "forca": 0.01})
	# trezentas poltronas; uma está com o assento abaixado
	for r in 10:
		var z := 94.0 + r * 1.25
		for b in 3:
			var x0: float = [75.8, 84.5, 93.2][b]
			for i in 10:
				var so := r == 4 and b == 1 and i == 5
				por("f02_poltrona_t2" if so else "f02_poltrona_t", Vector3(x0 + 0.35 + i * 0.70, 0, z), 0.0, Vector3.ONE, "", Color(1.9, 1.6, 1.6))
			bloqueio(Vector3(7.0, 1.0, 0.5), Vector3(x0 + 3.5, 0.5, z - 0.2))
	for x: float in [83.65, 92.35]:
		caixa(Vector3(1.4, 0.012, 27.0), Vector3(x, 0.006, 100.4), pbr("velour_velvet", 1.2, Color("9a2a34"), {"rug": 1.0}), false)
	caixa(Vector3(26.0, 0.012, 1.6), Vector3(88.0, 0.007, 107.6), pbr("velour_velvet", 1.2, Color("9a2a34"), {"rug": 1.0}), false)
	interagir(Vector3(88.35, 0.8, 99.0), Vector3(0.7, 1.0, 0.7), "POLTRONA — OLHAR", func() -> void:
		main.legenda("Duzentas e noventa e nove levantadas. Esta aqui tá abaixada. E morna.", 3.6))
	_palco(ouro, mol, par)
	# o piano que toca a mão esquerda sozinho
	modelo("asy_piano_upright", Vector3(98.4, 0, 113.9), PI - 0.35, {"alt": 1.34})
	_piano = som3d("piano_esquerda", Vector3(98.4, 1.0, 113.9), -7.0, 34.0, true, false)
	interagir(Vector3(98.3, 1.0, 113.75), Vector3(1.8, 1.3, 0.7), "PIANO DO TEATRO — OLHAR", _ver_piano)
	luz(Vector3(97.6, 1.8, 112.8), Color("ffcf96"), 1.0, 4.5)
	# lustre
	por("f02_lustre_hotel", Vector3(88.0, 16.0, 99.0), 0.0, Vector3.ONE * 1.25)
	luz(Vector3(88.0, 10.6, 99.0), Color("ffd8a0"), 15.0, 30.0, true)
	luz(Vector3(88.0, 7.5, 88.6), Color("ffc890"), 6.0, 24.0)
	particulas("poeira", Vector3(88.0, 6.0, 110.0), Vector3(26.0, 10.0, 14.0), 420)
	zona("e5b", Vector3(88, 8, 106), Vector3(36, 16, 40), {"piso": "wood", "eco": [0.72, 0.45, 0.05, 0.92], "amb": "amb_escola", "amb_db": -20.0})


func _palco(ouro: Material, mol: Material, par: Material) -> void:
	var tab := pbr("weathered_planks", 1.8, Color("9a7a5c"))
	# o tablado, com o vão do ponto na frente
	caixa(Vector3(35.6, PAL, 8.7), Vector3(88.0, PAL * 0.5, 121.45), tab)
	for q: Array in [[80.6, 13.4], [95.4, 13.4]]:
		caixa(Vector3(q[1], PAL, 1.7), Vector3(q[0], PAL * 0.5, 116.25), tab)
	caixa(Vector3(1.4, 0.10, 1.7), Vector3(88.0, PAL - 0.05, 116.25), tab)
	for q: Array in [[80.6, 13.4], [95.4, 13.4]]:
		caixa(Vector3(q[1], PAL - 0.06, 0.03), Vector3(q[0], PAL * 0.5 - 0.03, 115.385), _lambri(), false)
	caixa(Vector3(26.8, 0.09, 0.14), Vector3(88.0, PAL - 0.02, 115.36), ouro, false)
	por("f02_proscenio", Vector3(88.0, PAL, 117.3), PI)
	for q: Array in [[72.6, 4.8, 16.0, 0.0], [103.4, 4.8, 16.0, 0.0], [88.0, 26.0, 16.0, 14.1]]:
		var h: float = q[2] - q[3]
		caixa(Vector3(q[1], h, 0.4), Vector3(q[0], q[3] + h * 0.5, 117.3), par, q[3] < 1.0)
	for s: float in [-1.0, 1.0]:                       # as ombreiras da boca de cena seguram
		bloqueio(Vector3(3.0, 9.0, 0.9), Vector3(88.0 + s * 11.5, PAL + 4.5, 117.3))
	por("f02_cortina_palco", Vector3(98.0, PAL + 9.0, 117.9), PI)
	por("f02_cortina_palco", Vector3(78.0, PAL + 9.0, 117.9), PI, Vector3(-1, 1, 1))
	# o campo pintado no fundo
	quadro("esc_pano.jpg", Vector3(88.0, PAL + 5.6, 125.2), PI, Vector2(22.4, 11.2))
	cilindro(0.07, 23.0, Vector3(88.0, PAL + 11.25, 125.2), tab, false, Vector3(0, 0, PI * 0.5))
	for q: Array in [["f02_cen_arvore", 80.8, 122.0, 1.3], ["f02_cen_arvore", 83.0, 123.6, 0.95], ["f02_cen_arvore", 96.6, 123.4, 1.15], ["f02_cen_casa", 94.0, 121.6, 1.0], ["f02_cen_nuvem_1", 84.4, 121.0, 0.9], ["f02_cen_nuvem_2", 91.2, 123.8, 1.0], ["f02_cen_sol", 97.6, 121.2, 1.25]]:
		por(q[0], Vector3(q[1], PAL, q[2]), PI + 0.08 * sin(float(q[1])), Vector3.ONE * float(q[3]))
		bloqueio(Vector3(1.6, 2.0, 0.3), Vector3(q[1], PAL + 1.0, q[2]))
	for s: float in [-1.0, 1.0]:                       # coxias: guinchos e cordas que sobem
		modelo("f02_guincho", Vector3(88.0 + s * 15.4, PAL, 119.6), PI * 0.5, {"bruto": true})
		for i in 5:
			cilindro(0.016, 13.4, Vector3(88.0 + s * (14.4 + 0.35 * i), PAL + 7.6, 119.6 + 0.4 * i), pbr("rough_linen", 0.3, Color("b8a07c")), false, Vector3.ZERO, -1.0, "", 6)
		luz(Vector3(88.0 + s * 14.6, PAL + 2.6, 120.6), Color("8aa4d8"), 0.7, 6.0)
	# o ponto: a concha em cima, a portinhola embaixo
	modelo("f02_concha_ponto", Vector3(88.0, PAL, 115.9), PI, {"bruto": true, "colide": ""})
	caixa(Vector3(1.36, 1.02, 0.02), Vector3(88.0, 0.52, 117.05), liso(Color("0a0908"), 0.95), false)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.10, 1.06, 0.12), Vector3(88.0 + s * 0.68, 0.53, 115.36), mol, false)
	caixa(Vector3(0.62, 0.96, 0.04), Vector3(89.0, 0.50, 115.12), _nog(), false, Vector3(0, -1.0, 0))
	for i in 4:
		caixa(Vector3(1.2, 0.03, 0.26), Vector3(88.0, 0.02 - i * 0.0, 115.6 + i * 0.34), liso([Color("3a2c20"), Color("2a2018"), Color("1c1610"), Color("100c0a")][i], 0.9), false)
	luz(Vector3(88.0, 0.45, 116.4), Color("ffb060"), 0.9, 2.6)
	placa("PONTO", Vector3(88.0, 1.02, 115.28), PI, 0.10, Color("e0c070"), "Oswald")
	passagem("E6", Vector3(88.0, 0.62, 115.3), Vector3(1.9, 1.3, 1.0), "ALÇAPÃO DO PONTO — DESCER", Vector3(88.0, 0.05, 112.6), 0.0, Vector3(90.4, 0.60, 115.355), PI)
	# escadinha lateral para quem quiser ver o avesso do cenário
	escada_reta(Vector3(76.1, 0, 113.8), PI, 1.8, PAL, 1.6, tab, tab)
	# ribalta e refletores
	for i in 12:
		var x := 79.4 + i * 1.56
		if absf(x - 88.0) < 1.0:
			continue
		cilindro(0.09, 0.10, Vector3(x, PAL + 0.05, 115.7), liso(Color("3a2e20"), 0.5, 0.4), false, Vector3.ZERO, 0.11)
		esfera(Vector3(0.06, 0.05, 0.06), Vector3(x, PAL + 0.11, 115.7), liso(Color("ffd890"), 0.4, 0.0, 3.5))
	for x: float in [82.0, 94.0]:
		luz(Vector3(x, PAL + 0.7, 114.9), Color("ffcf90"), 2.0, 8.5)
	cilindro(0.05, 22.0, Vector3(88.0, 13.2, 109.0), liso(Color("1c1e22"), 0.5, 0.5), false, Vector3(0, 0, PI * 0.5))
	for q: Array in [[80.0, Vector3(84.0, 3.0, 122.0), Color("ffe6bc"), 1], [84.0, Vector3(82.0, 4.0, 124.0), Color("bcd4ff"), 0], [88.0, Vector3(88.0, 3.4, 124.8), Color("fff0d4"), 1], [92.0, Vector3(94.0, 4.0, 124.0), Color("bcd4ff"), 0], [96.0, Vector3(92.5, 3.0, 122.0), Color("ffd8b0"), 1]]:
		var em := Vector3(q[0], 12.9, 109.0)
		var alvo: Vector3 = q[1]
		var n := modelo("f02_refletor", em, 0.0, {"bruto": true, "colide": ""})
		n.look_at_from_position(em, em * 2.0 - alvo, Vector3.UP)
		if q[3] == 1:
			foco(em + (alvo - em).normalized() * 0.35, alvo, q[2], 11.0, 26.0, 17.0, q[0] == 88.0)
			facho(em + (alvo - em).normalized() * 0.4, alvo, 0.16, 3.6, q[2], 0.075, 0.9)


func _ver_piano() -> void:
	await main.ler("Piano do teatro", "Um piano de armário, desafinado, na frente do palco. Do fundo da plateia ele tocava. Cheguei perto e parou, com a última nota ainda no ar.\n\nAs teclas da esquerda estão gastas até a madeira. Só elas. É a mão esquerda de uma música que eu conheço e não sei de onde.\n\nNão toquei. Com medo de saber.", [], {"papel": "papel_velho"})


# ================================================================= e13 · a torre por dentro
## O poço da escada existe duas vezes, igual tijolo por tijolo: atrás do teatro (base) e dentro da torre da rua.
## Na altura de oito metros a subida passa de um para o outro (ver _emendar_torre).
func _poco_da_torre(c: Vector3, base: bool) -> void:
	var tij := pbr("dark_brick_wall", 2.0, Color("e8cdb4"))
	var tab := estampa("esc_lambri.jpg", 2.0, "weathered_planks", {"normal": 0.8, "tinta": Color("c8b49a")})
	if base:                                           # na torre da rua as paredes já existem
		parede(c + Vector3(-4.3, 0, 4.5), c + Vector3(-4.3, 0, -4.5), 22.0, 0.4, tij, [{"em": 4.5, "larg": 1.4, "alt": 2.3}])
		parede(c + Vector3(-4.1, 0, -4.3), c + Vector3(4.5, 0, -4.3), 22.0, 0.4, tij)
		parede(c + Vector3(4.3, 0, -4.1), c + Vector3(4.3, 0, 4.1), 22.0, 0.4, tij)
		parede(c + Vector3(4.5, 0, 4.3), c + Vector3(-4.1, 0, 4.3), 22.0, 0.4, tij)
		_porta(c + Vector3(-4.5, 0, 0), "z", 1.2, {"nome": "TORRE DO RELÓGIO", "id": "porta_e13", "alt": 2.2})
		piso(c.x - 4.5, c.z - 4.5, c.x + 4.5, c.z + 4.5, 0.0, pbr("concrete_wall_006", 2.0, Color("9a9484")), 0.4)
		teto(c.x - 4.5, c.z - 4.5, c.x + 4.5, c.z + 4.5, 22.0, liso(Color("0a0a0c"), 0.95), 0.3)
	else:
		por("f02_porta_sala", c + Vector3(-4.06, 0, 0), PI * 0.5, Vector3(1.26, 1.05, 1.0))
		caixa(Vector3(8.2, 0.02, 8.2), c + Vector3(0, 0.01, 0), pbr("concrete_wall_006", 2.0, Color("9a9484")), false)
	escada_caracol(c + CARAC, CR, Y_REL, VOLTAS, tab, 0.20, A0)
	# corrimão por fora, em hélice
	var pts := PackedVector3Array()
	for i in 121:
		var u := i / 120.0
		var a := A0 + TAU * VOLTAS * u
		pts.append(c + CARAC + Vector3(sin(a) * (CR + 0.02), Y_REL * u + 0.95, cos(a) * (CR + 0.02)))
	var ferro := liso(Color("2a2d30"), 0.5, 0.5)
	tubo(pts, 0.022, ferro, false, false, 7)
	for i in range(0, 121, 3):
		cilindro(0.010, 0.95, pts[i] - Vector3(0, 0.475, 0), ferro, false, Vector3.ZERO, -1.0, "", 6)
	_laje_furada(c + Vector3(0, Y_REL, 0), tab)
	for i in 5:                                        # vigas por baixo da laje
		caixa(Vector3(0.18, 0.24, 8.2), c + Vector3(-3.6 + i * 0.75, Y_REL - 0.37, 0), _nog(), false)
	# o que pende do relógio: pêndulo e pesos
	var pe := Node3D.new()
	pe.position = c + Vector3(-2.7, Y_REL - 0.3, 2.7)
	pe.rotation.y = PI * 0.25
	add_child(pe)
	var pn := cena("f02_relogio_pendulo").instantiate() as Node3D
	pn.scale = Vector3.ONE * 1.35
	pe.add_child(pn)
	_pendulos.append(pn)
	for q: Array in [[-3.2, 4.6, -2.9], [-2.5, 6.2, -3.4]]:
		por("f02_relogio_peso", c + Vector3(q[0], q[1], q[2]), 0.3)
		caixa(Vector3(0.014, 6.42 - float(q[1]), 0.014), c + Vector3(q[0], 12.19 + float(q[1]) * 0.5, q[2]), liso(Color("2a2d30"), 0.5, 0.6), false)      # o cabo até o forro
	for q: Array in [[Vector3(-3.9, 2.9, -1.6), 3.2, 9.5], [Vector3(3.9, 6.4, -3.0), 3.2, 10.0], [Vector3(-3.9, 9.8, 1.2), 3.2, 10.0], [Vector3(3.9, 13.4, -2.0), 2.8, 9.0]]:
		esfera(Vector3(0.09, 0.11, 0.09), c + q[0], liso(Color("ffd090"), 0.4, 0.0, 3.2))
		luz(c + q[0] * Vector3(0.93, 1, 0.93), Color("ffc88a"), q[1], q[2], q[0].x < 0.0)
	for i in 6:                                        # caixotes e tábuas no pé da escada
		modelo("wooden_crate_01", c + Vector3(3.2 - 0.9 * (i % 2), 0.02 + 0.36 * (i / 2), -3.4 + 0.05 * i), 0.1 * i, {"alt": 0.36})
	if base:
		zona("e13", c + Vector3(0, 11, 0), Vector3(9, 22, 9), {"piso": "wood", "eco": [0.7, 0.4, 0.04, 0.8], "amb": "amb_escola", "amb_db": -22.0})


## Piso da sala do relógio com o rasgo por onde o caracol chega (dos -56° aos 180° do último lance).
func _laje_furada(c: Vector3, m: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var r := CR + 0.10
	var esp := 0.22
	var o := CARAC
	var quad := func(a: Vector3, b: Vector3, d: Vector3, e: Vector3) -> void:
		for v: Vector3 in [a, b, d, a, d, e]:
			st.add_vertex(v)
	var borda := func(ang: float) -> Vector3:          # até a parede, no quadrado de 8,2 m
		var u := Vector3(sin(ang), 0, cos(ang))
		var t := 1e9
		if absf(u.x) > 1e-5:
			t = minf(t, ((4.1 if u.x > 0.0 else -4.1) - o.x) / u.x)
		if absf(u.z) > 1e-5:
			t = minf(t, ((4.1 if u.z > 0.0 else -4.1) - o.z) / u.z)
		return o + u * t
	var n := 72
	var by := Vector3(0, -esp, 0)
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var p0 := o + Vector3(sin(a0), 0, cos(a0)) * r
		var p1 := o + Vector3(sin(a1), 0, cos(a1)) * r
		var q0: Vector3 = borda.call(a0)
		var q1: Vector3 = borda.call(a1)
		# cantos do quadrado caem entre dois raios: passa pelo canto
		var qm := (q0 + q1) * 0.5
		if absf(q0.x - q1.x) > 0.001 and absf(q0.z - q1.z) > 0.001:
			qm = Vector3(4.1 * signf(q0.x + q1.x), 0, 4.1 * signf(q0.z + q1.z))
		for t: Array in [[p0, q0, qm], [p0, qm, p1], [p1, qm, q1]]:
			st.add_vertex(t[0])
			st.add_vertex(t[2])
			st.add_vertex(t[1])
			st.add_vertex(t[0] + by)
			st.add_vertex(t[1] + by)
			st.add_vertex(t[2] + by)
		var g := fposmod(rad_to_deg((a0 + a1) * 0.5), 360.0)
		if g > 180.0 and g < 304.0:                    # setor fechado: piso até o mastro
			st.add_vertex(o)
			st.add_vertex(p1)
			st.add_vertex(p0)
			st.add_vertex(o + by)
			st.add_vertex(p0 + by)
			st.add_vertex(p1 + by)
		else:
			quad.call(p0 + by, p1 + by, p1, p0)
	for ang: float in [PI, deg_to_rad(304.0)]:         # testeiras do rasgo
		var p := o + Vector3(sin(ang), 0, cos(ang)) * r
		quad.call(o + by, p + by, p, o)
		quad.call(p + by, o + by, o, p)
	st.generate_normals()
	malha(st.commit(), Transform3D(Basis.IDENTITY, c), m, true)
	# guarda-corpo do rasgo
	var ferro := liso(Color("2a2d30"), 0.5, 0.5)
	var ant := Vector3.INF
	for i in 10:
		var a := lerpf(deg_to_rad(-56.0), PI, i / 9.0)
		var p := c + o + Vector3(sin(a), 0, cos(a)) * (r + 0.05)
		p.x = minf(p.x, c.x + 4.0)
		p.z = minf(p.z, c.z + 4.0)
		if ant != Vector3.INF:
			guarda(ant, p, ferro, null, 1.0, 0.8)
		else:
			guarda(c + o + Vector3(sin(a), 0, cos(a)) * 0.3, p, ferro, null, 1.0, 0.8)
		ant = p


func _sala_do_relogio() -> void:
	var c := TOR + Vector3(0, Y_REL, 0)
	var mad := _nog()
	var tab := estampa("esc_lambri.jpg", 2.0, "weathered_planks", {"normal": 0.8, "tinta": Color("c8b49a")})
	teto(c.x - 4.1, c.z - 4.1, c.x + 4.1, c.z + 4.1, 22.0, tab, 0.2)
	for i in 5:
		caixa(Vector3(8.2, 0.26, 0.20), c + Vector3(0, 6.24, -3.6 + i * 1.8), mad, false)
	for q: Array in [[-1, -1], [-1, 1], [1, -1], [1, 1]]:
		caixa(Vector3(0.26, 6.4, 0.26), c + Vector3(3.95 * q[0], 3.2, 3.95 * q[1]), mad, false)
	# o mecanismo, a haste que vai até os ponteiros e as rodas
	var mec := Vector3(0.9, 0, -3.15)
	modelo("f02_relogio_cavalete", c + mec, 0.0, {"bruto": true})
	for q: Array in [["f02_engrenagem_1", Vector3(-0.55, 1.05, 0.22), 1.0], ["f02_engrenagem_2", Vector3(0.30, 1.42, 0.02), -1.41], ["f02_engrenagem_3", Vector3(0.80, 1.00, 0.02), 2.38], ["f02_engrenagem_2", Vector3(0.30, 1.42, -0.40), -1.41], ["f02_engrenagem_3", Vector3(-0.55, 1.05, -0.42), 1.0]]:
		var n := cena(q[0]).instantiate() as Node3D
		n.position = c + mec + q[1]
		add_child(n)
		_rodas.append([n, q[2]])
	var aco := liso(Color("5a5e62"), 0.35, 0.8)
	tubo(PackedVector3Array([c + mec + Vector3(0, 2.8, 0), c + Vector3(-3.35, 2.75, -0.05), c + Vector3(-4.4, 2.7, 0)]), 0.030, aco, false, false, 9)
	esfera(Vector3.ONE * 0.10, c + Vector3(-3.35, 2.75, -0.05), liso(Color("b89040"), 0.35, 0.7))
	# a alavanca
	var al := Vector3(-3.1, 0, -2.9)
	modelo("f02_alavanca_base", c + al, 0.0, {"bruto": true})
	_alav = cena("f02_alavanca_haste").instantiate() as Node3D
	_alav.position = c + al + Vector3(0, 0.74, 0.09)
	_alav.rotation.z = 0.75
	add_child(_alav)
	_a_alav = interagir(c + al + Vector3(0, 1.1, 0.1), Vector3(1.0, 1.5, 0.7), "ALAVANCA DO RELÓGIO — BAIXAR", _baixar_alavanca)
	caixa(Vector3(0.42, 0.20, 0.012), c + al + Vector3(0, 1.95, -1.17), liso(Color("e8dcc0"), 0.7), false)
	placa("MANHÃ", c + al + Vector3(0, 1.95, -1.162), 0.0, 0.13, Color("8a2a20"), "Oswald")
	# quem sentava aqui para olhar a rua: banquinho, garrafa, cobertor
	modelo("wooden_stool_01", c + Vector3(-2.7, 0, 1.9), 0.3, {"alt": 0.45})
	modelo("f02_lampiao", c + Vector3(-3.6, 0, 2.9), 0.2, {"bruto": true, "colide": ""})
	luz(c + Vector3(-3.4, 0.7, 2.7), Color("ffb868"), 1.2, 5.0, true)
	luz(c + Vector3(0.6, 4.6, -1.8), Color("ffcf94"), 1.5, 8.0, true)
	luz(c + Vector3(-3.3, 2.7, 0.0), Color("ffdca4"), 0.7, 4.0)
	particulas("poeira", c + Vector3(-1.5, 3.0, 0), Vector3(5, 5, 7), 140)
	som3d("tique", c + mec + Vector3(0, 1.3, 0), -9.0, 14.0)
	interagir(c + Vector3(-3.95, 2.3, 0), Vector3(0.5, 3.2, 4.4), "MOSTRADOR — OLHAR", _ver_mostrador)
	alvo_foto("foto_escola", Vector3(40.0, 1.2, -6.5), 60.0, func() -> bool: return main.feito("presenca") and main.marcado("manha_e"), _foto_escola_feita, true)
	zona("e13", c + Vector3(0, 2.9, 0), Vector3(9, 6.8, 9), {"piso": "wood", "eco": [0.3, 0.75, 0.02, 0.45], "amb": "amb_rua", "amb_db": -22.0})
	zona("e13", TOR + Vector3(0, 9.4, 0), Vector3(9, 12, 9), {"piso": "wood", "eco": [0.7, 0.4, 0.04, 0.8], "amb": "amb_escola", "amb_db": -22.0})


## A fila das sete e treze. Os olhos não veem; a foto vê. O nono lugar está vazio.
func _fila_da_manha() -> void:
	_fila_no = Node3D.new()
	add_child(_fila_no)
	var olha := TOR + Vector3(-4.5, 0, 0)
	for i in 14:
		if i == 8:
			continue
		var p := Vector3(35.6 + i * 1.5, 0.12, -5.6 - 0.10 * i + 0.16 * sin(i * 2.4))
		var n := _pessoa("cri_aluno_%d" % (1 + (i * 3) % 5), p, atan2(olha.x - p.x, olha.z - p.z), "parado", CAMADA_FOTO, 0.37 * i)
		n.reparent(_fila_no, false)
		(n.find_child("AnimationPlayer", true, false) as AnimationPlayer).pause()
	var pr := Vector3(33.4, 0.12, -4.9)
	var prof := _pessoa("cri_professora", pr, atan2(olha.x - pr.x, olha.z - pr.z), "parado", CAMADA_FOTO)
	prof.reparent(_fila_no, false)
	(prof.find_child("AnimationPlayer", true, false) as AnimationPlayer).pause()


var _fila_no: Node3D


func _baixar_alavanca() -> void:
	if _girando or main.trocando or not main.livre():
		return
	if main.marcado("manha_e"):
		main.legenda("Já amanheceu. Não tem alavanca para o contrário.", 3.0)
		return
	_girando = true
	prompt(_a_alav, "", false)
	main.tocar("disjuntor", -4.0, 0.8)
	var tw := create_tween()
	tw.tween_property(_alav, "rotation:z", -0.75, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await tw.finished
	main.tocar("maquina_gira", -6.0)
	main.tocar("sino_badala", -6.0)
	# os ponteiros dão a volta inteira enquanto a lona clareia, e param no mesmo lugar
	var t2 := create_tween().set_parallel()
	t2.tween_method(func(u: float) -> void:
		_min = MINUTO + 360.0 * 12.0 * u
		_hora = HORA + 360.0 * u
		, 0.0, 1.0, 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t2.tween_property(self, "_anda", 1.0, 1.2)
	t2.tween_property(self, "_manha", 1.0, 6.0).set_delay(0.8).set_trans(Tween.TRANS_SINE)
	await main.esperar(3.4)
	main.tocar("sino_badala", -9.0, 0.97)
	await t2.finished
	main.tocar("sino_badala", -5.0)
	_min = MINUTO
	_hora = HORA
	main.marcar("manha_e")
	_girando = false
	main.falas([["Os ponteiros deram a volta inteira e pararam no mesmo lugar. Sete e treze.", 3.2], ["E amanheceu. Do lado do poente, com um refletor.", 3.0]])
	_atualizar_objetivo()


func _ver_mostrador() -> void:
	if main.marcado("manha_e"):
		await main.ler("Dentro do relógio", "A manhã é uma lâmpada do tamanho de uma casa, atrás da lona, na outra ponta da rua. Dá para ver as emendas do céu, uma por uma.\n\nEmbaixo, a rua inteira às 07h13: o ponto, o ônibus, a papelaria, o portão. Tudo aceso, tudo vazio.\n\nAtrás das casas não tem bairro. Tem compensado, escora de sarrafo, uma mancha de café do tamanho de uma praça. E um lápis maior que o ônibus.\n\nParece que alguém arrumou a maquete e esqueceu de pôr as pessoas.", [], {"papel": "papel_velho"})
		return
	await main.ler("Dentro do relógio", "O mostrador, visto por dentro, é um olho redondo de vidro sujo. Alguém limpou um pedaço com a manga, na altura de quem senta.\n\nEu subi uma escada atrás de um palco. Estou no fim da rua por onde eu cheguei, a dezoito metros do chão.\n\nA rua está escura. Do lado do mecanismo tem uma alavanca com uma palavra só: MANHÃ.", [], {"papel": "papel_velho"})


func _foto_escola_feita() -> void:
	main.falas([["A rua inteira às 07h13, vazia.", 2.4], ["Vazia para mim. Na foto tem uma fila no portão. Treze crianças e um lugar.", 4.4], ["Estão todas olhando para cá.", 3.0]])
	main.anotar("fila_e13", "Do relógio, a rua às 07h13 está vazia. Na foto há uma fila de crianças no portão, a Professora na frente e um lugar vago: o nono. Todas olham para o relógio.")
	_atualizar_objetivo()


# ================================================================= ambiente, luz e estado
func ambiente(env: Environment) -> void:
	env.ambient_light_color = Color(0.46, 0.50, 0.62)
	env.ambient_light_energy = 0.44
	env.tonemap_exposure = 1.06
	env.glow_intensity = 0.34
	env.glow_bloom = 0.13
	env.glow_hdr_threshold = 1.1
	env.ssao_enabled = true
	env.ssil_enabled = true
	env.ssil_intensity = 1.3
	env.ssr_enabled = true
	env.ssr_max_steps = 72
	env.ssr_fade_in = 0.12
	env.ssr_fade_out = 1.6
	env.ssr_depth_tolerance = 0.35
	env.volumetric_fog_enabled = false
	env.sdfgi_enabled = false
	env.fog_enabled = true
	env.fog_light_color = Color(0.10, 0.13, 0.20)
	env.fog_density = 0.0


func ao_entrar() -> void:
	main.fill_luz(0.22)
	main.vinheta(0.42)
	_far0 = main.player.camera.far
	main.player.camera.far = 330.0
	main.player.agacha_corpo = true
	if not main.marcou.is_connected(_ao_marcar):
		main.marcou.connect(_ao_marcar)
	if not main.entrou_na_sala.is_connected(_ao_sala):
		main.entrou_na_sala.connect(_ao_sala)
	if main.marcado("corrente_solta"):
		lote("corrente", false)
	if main.feito("presenca"):
		_apagar_janelas()
	else:
		_mostrar_janela(0)
	_sol = DirectionalLight3D.new()                    # de noite é a lua pintada; de manhã, o refletor do poente
	_sol.shadow_enabled = true
	_sol.shadow_blur = 1.4
	_sol.directional_shadow_max_distance = 170.0
	_sol.visible = false
	add_child(_sol)
	_virar_sol(main.marcado("manha_e"))
	_fila_da_manha()
	if main.marcado("manha_e"):
		_manha = 1.0
		_anda = 1.0
		_alav.rotation.z = -0.75
	_ambiente_vivo(1.0)
	_atualizar_objetivo()


func _exit_tree() -> void:
	if main != null and is_instance_valid(main.player):
		main.player.camera.far = _far0


func ao_renascer() -> void:
	if _prof != null and is_instance_valid(_prof):
		_prof.comecar()
		main.legenda("De volta à barraca 4. A regra é a mesma: ela escreve, eu ando; ela vira, eu paro.", 4.0)


func _ao_marcar(_id: String) -> void:
	_atualizar_objetivo()


func _ao_sala(id: String) -> void:
	if main.pressa or _dito.has(id):
		return
	_dito[id] = true
	match id:
		"e2":
			main.falas([["No fim da rua tem uma torre com relógio. Dá para ver daqui: sete e treze.", 3.2]])
		"e9_sala":
			main.falas([["Uma sala de aula no meio dos corredores. A professora tá de costas, escrevendo no quadro.", 3.2], ["Ela escreve: eu ando. Ela vira: eu paro. Regra da escola.", 3.2]])
		"e5b":
			main.falas([["Trezentos lugares e ninguém sentado. O cenário é um campo pintado.", 3.2], ["O alçapão do ponto é embaixo do palco. E tem uma porta para a torre, à direita.", 3.4]])
		"e3b":
			if not main.feito("leitura"):
				main.falas([["Cem aparelhos ligados ao mesmo tempo. Como é que alguém lia alguma coisa aqui?", 3.0]])
		"e13":
			if main.player.global_position.y > Y_REL:
				main.falas([["Subi atrás de um palco e saí no relógio da rua. Este prédio não é bom de conta.", 3.8]])
			else:
				_dito.erase(id)


func _mostrar_janela(i: int) -> void:
	_jan_lit = i % _janelas.size()
	var em: Vector3 = _janelas[_jan_lit]["em"]
	_jan_no.position = em + Vector3(0, 1.15, -0.0165)
	_jan_luz.position = em + Vector3(0, 1.2, -1.3)


func _apagar_janelas() -> void:
	_jan_apagada = true


## A janela acesa: ela escreve de perfil, anda, e de vez em quando para e olha para a rua. Depois a luz muda de lugar.
func _janela_viva(delta: float) -> void:
	var m := _jan_no.material_override as ShaderMaterial
	_jan_t += delta
	var alvo := 0.0 if _jan_apagada or _jan_t < 0.5 or _jan_t > 11.0 else 1.0
	var a := move_toward(float(m.get_shader_parameter("acesa")) if m.get_shader_parameter("acesa") != null else 0.0, alvo, delta * 5.0)
	m.set_shader_parameter("acesa", a)
	_jan_luz.light_energy = 1.7 * a
	_jan_luz.visible = a > 0.02
	if _jan_t > 11.8:
		_jan_t = 0.0
		_mostrar_janela(_jan_lit + 1 + randi() % (_janelas.size() - 1))
	var olha := _jan_t > 6.4 and _jan_t < 9.6
	m.set_shader_parameter("frente", 1.0 if olha else 0.0)
	m.set_shader_parameter("pos", 0.05 if olha else lerpf(-0.75, 0.05, smoothstep(0.5, 6.2, _jan_t)) if _jan_t <= 6.4 else lerpf(0.05, 1.4, smoothstep(9.6, 11.0, _jan_t)))


func _atualizar_objetivo() -> void:
	if main.trocando:
		return
	var t := "Teatro: descer pelo alçapão do ponto, embaixo do palco (E6)"
	if main.feito("cracha") and not main.feito("placa_nome"):      # voltou do Shopping: aqui só falta o aviso
		t = "Levar o aviso ao Shopping: alçapão do ponto, embaixo do palco (E6)" if main.feito("aviso") else "Secretaria, no saguão dos troféus: o crachá do RH abre. Pegar o aviso de desligamento"
	elif not main.marcado("chave_quadra"):
		t = "Guarita do vigia: pegar a chave da quadra"
	elif not main.marcado("leitura"):
		t = "Sala de ruído (pulseira 009): fazer o treino de leitura"
	elif not main.marcado("presenca"):
		t = "Sala 7B: fazer a chamada. Quem está na sala responde presente"
	elif not main.marcado("manha_e"):
		t = "Teatro: subir a torre do relógio e baixar a alavanca"
	elif not main.feito("foto_escola"):
		t = "Torre do relógio: fotografar a rua às 07h13"
	main.objetivo(t)


## Rua, interior e manhã têm cada um a sua luz de base; a passagem é suave.
func _ambiente_vivo(k: float) -> void:
	var p: Vector3 = main.player.global_position
	var alto := p.x > 69.0 and p.z < -9.0
	flash = 0.12 if alto and _manha > 0.5 else 1.0     # de dia, atrás do vidro, o flash só clarearia o aro
	_fora_de_casa = alto or p.z < 0.0 and p.z > -30.0 or (p.x > 28.0 and p.x < 80.0 and p.z >= 0.0 and p.z < 40.0)
	var env: Environment = main.ambiente
	var cor := Color(0.50, 0.50, 0.47)
	var en := 0.46
	var neb := 0.0
	if _fora_de_casa:
		cor = Color(0.42, 0.48, 0.64).lerp(Color(0.80, 0.60, 0.46), _manha)
		en = lerpf(0.74, 0.95, _manha)
		neb = lerpf(0.0065, 0.0050, _manha)
	env.ambient_light_color = env.ambient_light_color.lerp(cor, k)
	_amb_e = lerpf(_amb_e, en, k)
	main.base_ambiente(_amb_e)
	env.fog_density = lerpf(env.fog_density, neb, k)
	env.fog_light_color = Color(0.10, 0.13, 0.20).lerp(Color(0.80, 0.46, 0.24), _manha)
	env.fog_light_energy = 1.0
	_sol.visible = _fora_de_casa
	if _manha > 0.12 and not _sol_dia:                 # troca de lado quando a lua já apagou
		_virar_sol(true)
	_sol.light_energy = 2.1 * smoothstep(0.12, 1.0, _manha) if _sol_dia else 0.62 * (1.0 - smoothstep(0.0, 0.11, _manha))
	_ceu.set_shader_parameter("manha", _manha)


var _amb_e := 0.44
var _sol_dia := false


func _virar_sol(dia: bool) -> void:
	_sol_dia = dia
	_sol.light_color = Color(1.0, 0.70, 0.42) if dia else Color(0.58, 0.70, 1.0)
	_sol.light_specular = 0.22 if dia else 1.0
	if dia:
		_sol.look_at_from_position(Vector3(-100, 40, -10), Vector3(20, 6, -16))
	else:
		_sol.look_at_from_position(Vector3(110, 62, -44), Vector3(0, 0, -6))


## A emenda da torre: os dois poços são iguais, então a subida continua no outro sem corte.
func _emendar_torre() -> void:
	var p: Vector3 = main.player.global_position
	if absf(p.x - POCO.x) < 4.6 and absf(p.z - POCO.z) < 4.6 and p.y > Y_SOBE:
		emendar(Transform3D(Basis.IDENTITY, POCO), Transform3D(Basis.IDENTITY, TOR))
	elif absf(p.x - TOR.x) < 4.6 and absf(p.z - TOR.z) < 4.6 and p.y < Y_DESCE and p.y > 1.0:
		emendar(Transform3D(Basis.IDENTITY, TOR), Transform3D(Basis.IDENTITY, POCO))


func _physics_process(_delta: float) -> void:
	if not main.trocando:
		_emendar_torre()


func _process(delta: float) -> void:
	_t += delta
	var p: Vector3 = main.player.global_position
	if _fora_de_casa and p.z < 1.0:
		_janela_viva(delta)
	_ambiente_vivo(minf(1.0, delta * 2.2))
	if _fila_no != null:
		_fila_no.visible = _manha > 0.5
	for n in _postes:
		n.visible = _manha < 0.25
	# relógio, mecanismo e pêndulo
	var tr := 0.35 * sin(_t * 9.0) * float(fmod(_t, 1.0) < 0.12) if _anda < 0.5 and not _girando else 0.0
	for r in _relogios:
		(r["h"] as Node3D).rotation.z = r["sinal"] * deg_to_rad(_hora)
		(r["m"] as Node3D).rotation.z = r["sinal"] * deg_to_rad(_min + tr)
	if p.x > 60.0:
		for r: Array in _rodas:
			(r[0] as Node3D).rotation.z += delta * r[1] * (0.35 * _anda + (3.0 if _girando else 0.0))
		for n in _pendulos:
			n.rotation.z = 0.10 * sin(_t * 1.9) * maxf(_anda, 0.12)
	# a bola que para sempre nos pés dela
	if _bola != null and p.x > -16.0 and p.x < 28.0 and p.z > 0.0 and p.z < 13.6 and p.y < 1.0:
		var b := _bola.position
		var d := Vector3(p.x - b.x, 0.0, p.z - b.z)
		var dist := d.length()
		if dist > 0.70:
			var passo := minf(dist - 0.70, 1.35 * delta)
			_bola.position = Vector3(b.x + d.x / dist * passo, 0.11, b.z + d.z / dist * passo)
			_bola.rotate(Vector3(d.z, 0, -d.x).normalized(), passo / 0.11)
	# sombras de criança: só de longe
	if p.z > 62.0 and p.z < 114.0:
		for v in _vultos:
			var a := move_toward(float(v["a"]), smoothstep(4.2, 7.5, p.distance_to(v["em"])), delta * 2.5)
			v["a"] = a
			((v["no"] as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = a
	# luzes que falham e o clarão das televisões
	for f in _flicks:
		var s := sin(_t * 11.0 + int(f["i"]) * 1.7) * 0.5 + sin(_t * 4.3 + int(f["i"]) * 2.9) * 0.5
		(f["luz"] as Light3D).light_energy = float(f["base"]) * (0.25 if s > 0.72 and not main.calmo else 1.0)
	for l in _tv_luz:
		l.light_energy = float(l.get_meta("base")) * (0.72 + (0.28 * sin(_t * 17.0 + l.position.z) * sin(_t * 7.3) if not main.calmo else 0.0))
	if _vento != null and p.x > 72.0 and p.x < 88.0 and p.z > 43.0 and p.z < 57.0:
		_vento.rotation.y += delta * 2.1
	# monitor da guarita: quatro quadros por segundo, só com ela por perto
	_mon_t -= delta
	if _mon_t <= 0.0 and p.distance_to(Vector3(24, 1, -1.5)) < 9.0:
		_mon_t = 0.25
		_mon_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	# o piano toca para plateia vazia
	if _piano != null and p.x > 70.0 and p.z > 86.0 and _piano.stream != null:
		var perto := p.distance_to(_piano.position) < 5.5
		if perto and _piano.playing:
			_piano.stop()
		elif not perto and not _piano.playing and p.x < 106.0 and p.distance_to(_piano.position) > 9.0:
			_piano.play()


# ================================================================= robô de teste
## Pontos do caracol da torre entre duas alturas, no poço de centro c.
func _helice(c: Vector3, y0: float, y1: float) -> Array:
	var out := []
	var n := int(absf(y1 - y0) / 0.36) + 1
	for i in n + 1:
		var y := lerpf(y0, y1, float(i) / n)
		var a := A0 + TAU * VOLTAS * y / Y_REL
		out.append(c + CARAC + Vector3(sin(a) * 1.42, y + 0.05, cos(a) * 1.42))
	return out


func roteiro() -> Array:
	return [
		["usar", "PONTO DE ÔNIBUS — OLHAR"],
		["usar", "ÔNIBUS 13 — OLHAR"],
		["ir", Vector3(-110.0, 0.12, -6.4)],
		["ir", Vector3(-83.0, 0.12, -6.0)],
		["usar", "PAPELARIA — OLHAR"],
		["ir", Vector3(-20.0, 0.12, -6.4)],
		["ir", Vector3(44.6, 0.12, -3.6)],
		["usar", "JANELA ACESA — OLHAR"],
		["conferir", "pista da janela acesa anotada", func() -> bool: return "e2_e9" in _notas()],
		["ir", Vector3(66.0, 0.0, -15.5)],
		["usar", "PORTA DA TORRE — EMPURRAR"],
		["ir", Vector3(25.0, 0.12, -5.4)],
		["usar", "GUARITA — ABRIR"],
		["reto", [Vector3(25.0, 0.12, -4.4), Vector3(25.0, 0.12, -1.9), Vector3(25.7, 0.12, -1.4)]],
		["usar", "MONITOR DA GUARITA — OLHAR"],
		["usar", "QUADRO DE CHAVES — OLHAR"],
		["usar", "CHAVE DA QUADRA — PEGAR"],
		["conferir", "pegou a chave da quadra", func() -> bool: return main.tem("chave_quadra")],
		["usar", "PORTA DA QUADRA — ABRIR"],
		["reto", [Vector3(25.4, 0.12, -1.4), Vector3(25.0, 0.05, 0.0), Vector3(25.0, 0.05, 2.6)]],
		["ir", Vector3(11.2, 0.05, 12.6)],
		["ir", Vector3(11.2, 4.05, 23.2)],
		["usar", "BARRACA — DESCANSAR"],
		["esperar", func() -> bool: return main.save.d["ponto"] == "barraca", 8.0, "descansou na barraca 4"],
		["usar", "CADERNO DA BARRACA — LER"],
		["ir", Vector3(11.2, 4.05, 23.2)],
		["ir", Vector3(11.2, 0.05, 12.6)],
		["ir", Vector3(25.0, 0.05, 10.0)],
		["ir", Vector3(33.0, 0.05, 10.0)],
		["ir", Vector3(32.5, 0.05, 2.6)],
		["usar", "CORRENTE DO PORTÃO — SOLTAR"],
		["esperar", func() -> bool: return main.marcado("corrente_solta"), 4.0, "corrente solta"],
		["usar", "PORTÃO — ABRIR"],
		["usar", "AMARELINHA — OLHAR"],
		["usar", "BEBEDOURO — BEBER"],
		["usar", "MANGUEIRA — OLHAR"],
		["ir", Vector3(78.0, 0.05, 7.0)],
		["ir", Vector3(84.0, 0.05, 7.0)],
		["usar", "VIVEIRO — OLHAR"],
		["usar", "PÉ DE FEIJÃO — OLHAR"],
		["ir", Vector3(78.0, 0.05, 7.0)],
		["ir", Vector3(57.0, 0.05, 37.6)],
		["ir", Vector3(57.0, 0.05, 43.6)],
		["usar", "TROFÉUS — OLHAR"],
		["usar", "QUADRO DE FUNCIONÁRIOS — OLHAR"],
		["usar", "PLANTA DO TÉRREO — OLHAR"],
		["ir", Vector3(69.8, 0.05, 50.0)],
		["usar", "SECRETARIA"],
		["conferir", "a Secretaria pede um crachá que ela ainda não tem", func() -> bool: return not _porta_sec.aberta and not main.tem("cracha")],
		["ir", Vector3(44.6, 0.05, 44.6)],
		["ir", Vector3(44.6, 5.05, 55.4)],
		["ir", Vector3(57.0, 5.05, 56.0)],
		["ir", Vector3(69.4, 5.05, 55.4)],
		["ir", Vector3(69.4, 0.05, 44.6)],
		["ir", Vector3(56.0, 0.05, 59.8)],
		["usar", "CORREDORES — ABRIR"],
		["reto", [Vector3(56.0, 0.05, 60.4), Vector3(56.0, 0.05, 64.6)]],
		["ir", Vector3(40.0, 0.05, 76.0)],
		["ir", Vector3(24.0, 0.05, 76.0)],
		["ir", Vector3(40.0, 0.05, 111.0)],
		["ir", Vector3(40.0, 0.05, 116.6)],
		["usar", "MESA SERVIDA — OLHAR"],
		["conferir", "pista do prato servido", func() -> bool: return "e11_e4b" in _notas()],
		["ir", Vector3(40.0, 0.05, 116.6)],
		["ir", Vector3(-3.6, 0.05, 84.0)],
		["usar", "SALA DE RUÍDO — ABRIR"],
		["reto", [Vector3(-3.6, 0.05, 84.0), Vector3(-9.0, 0.05, 84.0)]],
		["usar", "FOLHA DE TREINO — LER"],
		["esperar", func() -> bool: return main.marcado("leitura"), 60.0, "treino de leitura"],
		["ir", Vector3(-15.0, 0.05, 78.6)],
		["usar", "LABORATÓRIO — ABRIR"],
		["reto", [Vector3(-15.0, 0.05, 78.0), Vector3(-15.0, 0.05, 74.4), Vector3(-15.0, 0.05, 70.4)]],
		["usar", "QUADRO DO LABORATÓRIO — LER"],
		["usar", "OPERADORES — OLHAR"],
		["ir", Vector3(-15.0, 0.05, 74.2)],
		["reto", [Vector3(-15.0, 0.05, 74.2), Vector3(-15.0, 0.05, 78.4)]],
		["ir", Vector3(-8.0, 0.05, 84.0)],
		["reto", [Vector3(-8.0, 0.05, 84.0), Vector3(-3.6, 0.05, 84.0)]],
		["ir", Vector3(66.6, 0.05, 80.0)],
		["usar", "SALA 7B — ABRIR"],
		["reto", [Vector3(68.6, 0.05, 80.0), Vector3(71.8, 0.05, 79.6)]],
		["usar", "FOTO DA TURMA — OLHAR"],
		["responder", "HELENA"],
		["usar", "FAZER A CHAMADA — OUVIR"],
		["esperar", func() -> bool: return main.marcado("presenca"), 20.0, "chamada respondida"],
		["conferir", "janela acesa apagou", func() -> bool: return _jan_apagada],
		["ir", Vector3(76.0, 0.05, 84.8)],
		["usar", "TEATRO — ABRIR"],
		["reto", [Vector3(76.0, 0.05, 84.9), Vector3(76.0, 0.05, 88.4)]],
		["ir", Vector3(73.0, 0.05, 91.0)],
		["ir", Vector3(73.0, 0.05, 110.0)],
		["usar", "PIANO DO TEATRO — OLHAR"],
		["ir", Vector3(103.2, 0.05, 110.0)],
		["ir", Vector3(103.6, 0.05, 91.0)],
		["usar", "TORRE DO RELÓGIO — ABRIR"],
		["reto", [Vector3(104.6, 0.05, 90.5), Vector3(107.4, 0.05, 90.5), Vector3(110.7, 0.05, 91.0)]],
		["reto", _helice(POCO, 0.2, Y_SOBE - 0.3)],
		["emenda", _helice(POCO, Y_SOBE + 0.5, Y_SOBE + 0.6)[0]],
		["reto", _helice(TOR, Y_SOBE + 0.4, Y_REL - 0.1)],
		["reto", [TOR + Vector3(0.6, Y_REL + 0.05, 0.2), TOR + Vector3(-2.6, Y_REL + 0.05, -1.2)]],
		["conferir", "subiu ao relógio da rua", func() -> bool: return main.player.global_position.y > Y_REL - 0.2 and main.player.global_position.x < 80.0],
		["usar", "MOSTRADOR — OLHAR"],
		["usar", "ALAVANCA DO RELÓGIO — BAIXAR"],
		["esperar", func() -> bool: return main.marcado("manha_e"), 14.0, "a manhã acendeu"],
		["reto", [TOR + Vector3(-2.6, Y_REL + 0.05, -0.6)]],
		["foto", "foto_escola", TOR + Vector3(-2.8, Y_REL + 0.05, -0.2)],
		["conferir", "foto da escola no álbum", func() -> bool: return main.feito("foto_escola")],
		["reto", [TOR + Vector3(-1.2, Y_REL + 0.05, 0.1), TOR + Vector3(1.0, Y_REL + 0.05, 0.25)]],
		["reto", _helice(TOR, Y_REL - 0.1, Y_DESCE + 0.4)],
		["emenda", _helice(TOR, Y_DESCE - 0.5, Y_DESCE - 0.6)[0]],
		["reto", _helice(POCO, Y_DESCE - 0.4, 0.2)],
		["reto", [Vector3(110.7, 0.05, 90.8), Vector3(107.4, 0.05, 90.5), Vector3(104.6, 0.05, 90.5)]],
		["ir", Vector3(103.2, 0.05, 110.0)],
		["ir", Vector3(88.0, 0.05, 112.6)],
		["passagem", "E6"],
	]


## A volta do Shopping: o crachá do RH abre a Secretaria, e o aviso sai daqui.
func roteiro_visita() -> Array:
	return [
		["conferir", "voltou à Escola pelo alçapão do ponto", func() -> bool: return main.andar.bloco == "e" and main.player.global_position.distance_to(pontos["E6"][0]) < 2.0],
		["conferir", "o objetivo manda para a Secretaria", func() -> bool: return str(main.save.d["objetivo"]).begins_with("Secretaria")],
		["ir", Vector3(73.0, 0.05, 110.0)],
		["ir", Vector3(73.0, 0.05, 91.0)],
		["ir", Vector3(76.0, 0.05, 88.4)],
		["abrir", "TEATRO"],
		["reto", [Vector3(76.0, 0.05, 88.4), Vector3(76.0, 0.05, 84.9)]],
		["ir", Vector3(71.8, 0.05, 79.8)],             # o teatro fica atrás da 7B: a volta passa pela sala
		["abrir", "SALA 7B"],
		["reto", [Vector3(71.8, 0.05, 79.8), Vector3(68.4, 0.05, 80.0)]],
		["ir", Vector3(56.0, 0.05, 64.6)],
		["abrir", "CORREDORES"],
		["reto", [Vector3(56.0, 0.05, 64.6), Vector3(56.0, 0.05, 59.8)]],
		["ir", Vector3(69.8, 0.05, 50.0)],
		["abrir", "SECRETARIA"],
		["reto", [Vector3(69.8, 0.05, 50.0), Vector3(74.4, 0.05, 50.0)]],
		["usar", "RAMAL DA SECRETARIA — ATENDER"],
		["usar", "AVISO DE DESLIGAMENTO — PEGAR"],
		["item", "aviso"],
		["conferir", "o objetivo manda de volta ao Shopping", func() -> bool: return "(E6)" in str(main.save.d["objetivo"])],
		["ir", Vector3(74.4, 0.05, 50.0)],
		["reto", [Vector3(74.4, 0.05, 50.0), Vector3(69.8, 0.05, 50.0)]],
		["ir", Vector3(56.0, 0.05, 59.8)],
		["reto", [Vector3(56.0, 0.05, 59.8), Vector3(56.0, 0.05, 64.6)]],
		["ir", Vector3(68.4, 0.05, 80.0)],
		["reto", [Vector3(68.4, 0.05, 80.0), Vector3(71.8, 0.05, 79.8)]],
		["ir", Vector3(76.0, 0.05, 84.8)],
		["reto", [Vector3(76.0, 0.05, 84.8), Vector3(76.0, 0.05, 88.4)]],
		["ir", Vector3(73.0, 0.05, 91.0)],
		["ir", Vector3(73.0, 0.05, 110.0)],
		["recarregar"],
		["conferir", "fechou, reabriu, e o aviso continua com ela", func() -> bool: return main.tem("aviso") and main.andar.bloco == "e"],
		["ir", Vector3(88.0, 0.05, 112.6)],
		["passagem", "E6"],
	]


func _notas() -> Array:
	var out := []
	for n: Array in main.save.d["notas"]:
		out.append(n[0])
	return out


func vistas() -> Array:
	var manha := func() -> void:
		main.marcar("presenca")
		main.marcar("manha_e")
		_jan_apagada = true
		_manha = 1.0
		_anda = 1.0
	var r := TOR + Vector3(0, Y_REL + 0.05, 0)
	return [
		["e1_ponto", Vector3(-156.0, 0.05, -13.2), -84.0, 4.0],
		["e1_carrossel", Vector3(-150.5, 0.12, -11.0), 70.0, 6.0],
		["e2_rua", Vector3(-112.0, 0.12, -8.0), -93.0, 5.0],
		["e2_papelaria", Vector3(-81.0, 0.12, -8.8), -170.0, 6.0],
		["e2_muro", Vector3(-60.0, 0.05, -12.0), 34.0, 5.0],
		["e3_chegada", Vector3(-14.0, 0.05, -14.5), -100.0, 8.0],
		["e3_fachada", Vector3(18.0, 0.05, -19.0), -140.0, 13.0],
		["e3_torre", Vector3(44.0, 0.05, -14.0), -90.0, 17.0],
		["e4_guarita", Vector3(26.9, 0.12, -0.8), 62.0, -8.0],
		["e5_quadra", Vector3(26.0, 0.05, 3.0), 118.0, 4.0],
		["e5_arquibancada", Vector3(-11.0, 0.05, 3.0), -140.0, 7.0],
		["e7_barraca", Vector3(13.9, 4.05, 22.9), 146.0, -8.0],
		["e6_patio", Vector3(36.4, 0.05, 5.4), -128.0, 5.0],
		["e6_patio2", Vector3(74.0, 0.05, 33.0), 48.0, 8.0],
		["e6_amarelinha", Vector3(41.0, 0.05, 4.4), 180.0, -24.0],
		["e16_viveiro", Vector3(82.0, 0.05, 11.0), -66.0, 6.0],
		["e16_copos", Vector3(85.9, 0.05, 3.4), 2.0, -9.0],
		["e8_saguao", Vector3(57.0, 0.05, 41.6), 180.0, 9.0],
		["e8_saguao2", Vector3(57.0, 5.05, 58.0), 0.0, -14.0],
		["e8_quadro", Vector3(45.6, 0.05, 57.4), 90.0, 9.0],
		["e10_secretaria", Vector3(74.0, 0.05, 54.6), -62.0, -5.0],
		["e9_corredor", Vector3(56.0, 0.05, 64.0), 164.0, -2.0],
		["e9_corredor2", Vector3(20.0, 0.05, 67.8), 92.0, -2.0],
		["e9_corredor3", Vector3(38.0, 0.05, 107.8), -90.0, -2.0],
		["e9_sala", Vector3(27.2, 0.05, 77.6), -62.0, -1.0],
		["e9_sala2", Vector3(33.0, 0.05, 81.2), 8.0, 3.0],
		["e11_refeitorio", Vector3(41.4, 0.05, 115.4), 160.0, -4.0],
		["e11_prato", Vector3(37.0, 0.05, 119.9), 188.0, -32.0],
		["e3b_ruido", Vector3(-8.0, 0.05, 87.4), 68.0, 0.0],
		["e12_laboratorio", Vector3(-8.0, 0.05, 74.6), 52.0, -4.0],
		["e12_operadores", Vector3(-12.6, 0.05, 70.4), -92.0, -6.0],
		["e4b_sala7b", Vector3(71.2, 0.05, 85.0), -38.0, -3.0],
		["e4b_foto", Vector3(78.6, 0.05, 80.4), -90.0, 4.0],
		["e5b_teatro", Vector3(76.0, 0.05, 88.4), -156.0, 8.0],
		["e5b_palco", Vector3(88.0, 0.05, 107.6), 180.0, 13.0],
		["e13_poco", Vector3(107.2, 0.05, 91.6), -72.0, 38.0],
		["e13_relogio", r + Vector3(1.4, 0, -1.6), 72.0, 10.0],
		["e13_rua", r + Vector3(-2.7, 0, 0.4), 81.0, -15.0, manha, "foto"],
		["e13_manha", Vector3(20.0, 0.05, -15.0), -90.0, 10.0, manha],
	]
