extends Fita02Andar
## ANDAR 4 — Piscinas. Azulejo branco, água turquesa e um sol que não devia existir: atrás das janelas o céu é o mesmo
## céu pintado do Pátio. É o andar claro da fita; o medo é de lugar aberto e aceso. Depois do grito a luz baixa e esfria.
## Salas: c1 Chuveiros (E2), c2 Corredores de azulejo (labirinto meio alagado, o Salva-vidas), c3 Piscina das frases
## (RAM-504, placa 1), c4 Piscina cheia (placa 2), c5 Casa da bomba, c6 Quatro toboáguas (placa 3), c7 Barraca 2,
## c8 Fundo do ralo (E3), c9 Piscina infantil (E9), c10 Tanque olímpico.
## Projeto: C:/dm-work/f02/PISCINAS.md. Malhas curvas: scripts/fita02/azulejo.gd. Kit: docs/fita02/KIT.md

const S504 := "res://assets/fita02/setor05/504/"
const PLACA1 := S504 + "RAM-504_placa_1.png"
const PLACA2 := S504 + "RAM-504_placa_2.png"
const PLACA3 := S504 + "RAM-504_placa_3.png"
const TX := "res://assets/fita02/tex/"
## Labirinto (14 x 12 células de 5 m). Bits por célula: N=1, L=2, S=4, O=8.
const MAZE := [
	"bd155115551153", "a969144793a83a", "ac3c455540042e", "c541179516c143",
	"9512c52d411412", "a928138556c3ea", "a82c6c41515692", "8429393c52d142",
	"83806a87929296", "ea8012c56842c3", "92842c5512b83a", "c44545556c4446",
]
const GX := -35.0
const GZ := -30.04
const CEL := 5.0
const COL := 14
const LIN := 12
const MEIO := 0.05
const LAMINA := -0.04                         # água do labirinto
const RASO := -0.22                           # piso da metade alagada
const MOLA := 4.4                             # onde nascem as abóbadas do labirinto
const SOL := Vector3(0.35, -0.75, 0.80)       # para onde a luz vai
const CEU := Color("5b9bd0")
const CASA := Vector3(2.5, RASO + 0.02, 12.5)
const CADEIRA := Vector3(6.0, 0.0, -46.3)
## Colunas dos toboáguas (x, z), as mesmas de modL_piscinas.py.
const APOIOS := [[-17.5, 38.6], [-20.8, 43.2], [-19.2, 48.0], [-14.2, 42.2], [-12.0, 37.2], [-3.8, 47.8], [-12.4, 49.6], [-11.8, 45.2],
	[4.6, 48.6], [13.0, 48.8], [11.2, 44.8], [18.2, 37.6], [21.0, 42.6], [18.8, 47.0], [15.2, 39.8], [12.4, 36.0]]
const COR_TUBO := [Color("c8402f"), Color("eab52c"), Color("2f78c0"), Color("3f9a5c")]

var _m := {}
var _t := 0.0
var _t_onda := 0.0
var _agua_agita := 0.0
var _agua_eco := Vector3.ZERO
var _salva: Salvavidas
var _t_solto := 0.0                           # tempo que ele fica nos toboáguas depois de um grito errado

var _sol: DirectionalLight3D
var _ceu_m: StandardMaterial3D
var _luzes: Array[OmniLight3D] = []
var _corda_c3: Area3D
var _corda_no: Node3D
var _agua_c6: MeshInstance3D
var _agua_c9: MeshInstance3D
var _agua_tanque: MeshInstance3D
var _travas: Array = []
var _raias: Array[Node3D] = []
var _sentado: Node3D
var _boia: Node3D
var _nadador: Node3D
var _vulto: Node3D
var _chave_no: Node3D
var _flor_no: Node3D
var _cabo_no: Node3D
var _pegacabo: Area3D
var _porta_c6a: Fita02Porta
var _porta_c6b: Fita02Porta
var _porta_c6c: Fita02Porta


# ================================================================= utilidades
func _vao(em: float, larg: float, alt: float, base := 0.0, forma := "arco") -> Dictionary:
	return {"em": em, "larg": larg, "alt": alt, "base": base, "forma": forma}


## Vai de um ponto a outro do mesmo andar com o escuro rápido no meio (mesmo ritmo das escadas).
func _levar(para: Vector3, yaw: float, som := "escada_desce") -> void:
	main.trocando = true
	main.player.set_travel_lock(true)
	main.hud.set_prompt("")
	await main.escurecer(1.0, 0.35)
	main.tocar(som, -8.0)
	main.player.teleport(para, yaw)
	await main.esperar(0.25)
	main.player.set_travel_lock(false)
	main.trocando = false
	await main.escurecer(0.0, 0.5)


func _materiais() -> void:
	var br := {"peca": Vector2(0.10, 0.10), "cor": Color("eef1ea"), "rejunte": Color("a4aba4")}
	var u := {"usa_uv": 1.0}
	var faixa := {"desenho": 2, "cor2": CEU, "faixa": Vector4(1.1, 1.3, -99.0, -99.0)}
	_m.par = Fita02Azulejo.mat(br)
	_m.par_u = Fita02Azulejo.mat(br.merged(u))
	_m.fx = Fita02Azulejo.mat(br.merged(u).merged(faixa))
	_m.fx_p = Fita02Azulejo.mat(br.merged(faixa))
	_m.chao = Fita02Azulejo.mat({"peca": Vector2(0.15, 0.15), "cor": Color("dde5de"), "cor2": Color("bcd2ce"), "desenho": 3, "rejunte": Color("8d9892"), "rug": 0.20, "molhado": 0.55, "varia": 0.06})
	_m.chao_m = Fita02Azulejo.mat({"peca": Vector2(0.15, 0.15), "junta": 0.0045, "cor": Color("e4ebe4"), "cor2": Color("86b8ba"), "desenho": 1, "rejunte": Color("8b9791"), "rug": 0.18, "molhado": 0.95, "varia": 0.07})
	var pa := {"peca": Vector2(0.05, 0.05), "junta": 0.003, "cor": Color("a6e0dc"), "cor2": Color("5fbcc8"), "desenho": 3, "rejunte": Color("d2dcd6"), "varia": 0.07, "suja": 0.35}
	_m.past = Fita02Azulejo.mat(pa)
	_m.past_u = Fita02Azulejo.mat(pa.merged(u))
	_m.bacia = Fita02Azulejo.mat(pa.merged(u).merged({"cor3": Color("2c62a4"), "faixa": Vector4(-0.40, -0.16, 0.0, 0.0)}))
	_m.seca = Fita02Azulejo.mat(br.merged(u).merged({"cor": Color("e6ece6"), "cor2": Color("cfe0de"), "cor3": Color("2c62a4"), "desenho": 3, "faixa": Vector4(-0.50, -0.20, 0.0, 0.0), "suja": 0.45, "regua": 1.0}))
	_m.raia = Fita02Azulejo.mat({"peca": Vector2(0.05, 0.05), "junta": 0.003, "cor": Color("1c3f78"), "rejunte": Color("8aa4b4"), "varia": 0.12})
	_m.madeira = liso(Color("6a4e34"), 0.75)
	_m.cromo = liso(Color("c4cace"), 0.18, 0.9)
	_m.branco = liso(Color("eef0ea"), 0.35)
	_m.preto = liso(Color("0a0c0e"), 0.9)


## Parede perto da água: a luz da superfície anda nela.
func _par_agua(nivel: float, forca := 0.5, alcance := 3.5, extra := {}) -> ShaderMaterial:
	return Fita02Azulejo.mat({"peca": Vector2(0.10, 0.10), "cor": Color("eef1ea"), "rejunte": Color("a4aba4"), "usa_uv": 1.0, "nivel": nivel, "caustica": forca, "alcance": alcance}.merged(extra, true))


# ------------------------------------------------------------------ peças de sala
## Quatro muros com vãos de verdade, faces de dentro em x0..x1, z0..z1. o: {n, s, l, o: [vãos com "em" = coordenada do
## mundo], esp: 0.245 ou {lado: esp}, y0, sem: "ns"...}
func _sala(x0: float, z0: float, x1: float, z1: float, h: float, m: Material, o := {}) -> void:
	for lado: String in ["n", "s", "l", "o"]:
		if lado in str(o.get("sem", "")):
			continue
		var esp: Variant = o.get("esp", 0.245)
		var e := float((esp as Dictionary).get(lado, 0.245)) if esp is Dictionary else float(esp)
		var em_x := lado in ["n", "s"]
		var ini := (x0 if em_x else z0) - 0.24
		var fim := (x1 if em_x else z1) + 0.24
		var vs := []
		for q: Dictionary in o.get(lado, []):
			vs.append(q.merged({"em": float(q["em"]) - ini}, true))
		var t := Transform3D.IDENTITY
		match lado:
			"n": t.origin = Vector3(ini, 0, z0 - e * 0.5)
			"s": t.origin = Vector3(ini, 0, z1 + e * 0.5)
			"l": t = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x1 + e * 0.5, 0, ini))
			"o": t = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x0 - e * 0.5, 0, ini))
		_muro(t, fim - ini, h, e, vs, m, ini, float(o.get("y0", 0.0)))


func _muro(t: Transform3D, comp: float, h: float, e: float, vs: Array, m: Material, u0 := 0.0, y0 := 0.0, topo := false) -> void:
	malha(Fita02Azulejo.muro(comp, h, e, vs, u0, y0, topo), t, m)
	_colide_muro(t, comp, h, e, vs, y0)


func _colide_muro(t: Transform3D, comp: float, h: float, e: float, vs: Array, y0 := 0.0) -> void:
	var ord := vs.duplicate()
	ord.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return float(p["em"]) < float(q["em"]))
	var bl := func(a: float, b: float, ya: float, yb: float) -> void:
		if b - a < 0.02 or yb - ya < 0.02:
			return
		var tam := Vector3(b - a, yb - ya, e)
		var q := t * Transform3D(Basis.IDENTITY, Vector3((a + b) * 0.5, (ya + yb) * 0.5, 0))
		var f := BoxShape3D.new()
		f.size = tam
		solido(f, q)
		if tam.x > 1.8 and tam.y > 1.8:
			_oclusores.append(Transform3D(q.basis.scaled_local(tam), q.origin))
	var x := 0.0
	for v: Dictionary in ord:
		var r := float(v["larg"]) * 0.5
		var i := float(v["em"]) - r
		var base := float(v.get("base", 0.0))
		var topo := base + (r * 2.0 if v.get("forma", "ret") == "olho" else float(v["alt"]))
		bl.call(x, i, y0, h)
		bl.call(i, i + r * 2.0, y0, base)
		bl.call(i, i + r * 2.0, topo, h)
		x = i + r * 2.0
	bl.call(x, comp, y0, h)


## Cantos côncavos entre parede e forro nas quatro beiras de uma sala.
func _cantos(x0: float, z0: float, x1: float, z1: float, y: float, r: float, m: Material) -> void:
	malha(Fita02Azulejo.canto(x1 - x0, r), Transform3D(Basis.IDENTITY, Vector3(x0, y, z0)), m)
	malha(Fita02Azulejo.canto(x1 - x0, r), Transform3D(Basis(Vector3.UP, PI), Vector3(x1, y, z1)), m)
	malha(Fita02Azulejo.canto(z1 - z0, r), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x0, y, z1)), m)
	malha(Fita02Azulejo.canto(z1 - z0, r), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x1, y, z0)), m)


## Abóbada de berço ao longo de X sobre a sala, com nervuras nas posições de costelas e pilastras embaixo delas.
func _nave(x0: float, z0: float, x1: float, z1: float, mola: float, flecha: float, m: Material, costelas := [], w := 0.6, e := 0.24, misulas := []) -> void:
	var larg := z1 - z0
	var c := (z0 + z1) * 0.5
	var b := malha(Fita02Azulejo.berco(larg + 0.02, x1 - x0 - 0.006, flecha, 30, true), Transform3D(Basis.IDENTITY, Vector3(x0 + 0.003, mola, c)), m)      # 3 mm à frente do topo da parede
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	for x: float in costelas:
		malha(Fita02Azulejo.nervura(larg, flecha, e, w, 30), Transform3D(Basis.IDENTITY, Vector3(x - w * 0.5, mola, c)), _m.par_u)
		for s: float in [z0 + e * 0.5, z1 - e * 0.5]:
			var pe := 3.9 if [x, signf(s - c)] in misulas else 0.0     # em cima de porta a pilastra começa acima do vão
			caixa(Vector3(w, mola - pe, e), Vector3(x, (mola + pe) * 0.5, s), _m.par, pe == 0.0)
			if pe > 0.0:
				caixa(Vector3(w + 0.16, 0.16, e + 0.08), Vector3(x, pe, s), _m.par, false)
	for s: float in [z0 + 0.10, z1 - 0.10]:                          # cornija na mola
		caixa(Vector3(x1 - x0, 0.20, 0.20), Vector3((x0 + x1) * 0.5, mola + 0.02, s), _m.par, false)


## Janelão em arco: montantes e travessas brancas no vão (o vidro ficou no projeto).
func _caixilho(x: float, z: float, larg: float, base: float, alt: float, nx: int, ny: int) -> void:
	var r := larg * 0.5
	var mola := base + alt - r
	var arc := func(dx: float) -> float: return mola + sqrt(maxf(0.0, r * r - dx * dx))
	for i in range(1, nx):
		var dx := -r + larg * i / nx
		var topo: float = arc.call(dx)
		caixa(Vector3(0.06, topo - base, 0.07), Vector3(x + dx, (base + topo) * 0.5, z), _m.branco, false)
	for j in range(1, ny + 1):
		var y := base + (mola - base) * j / ny
		caixa(Vector3(larg, 0.06, 0.07), Vector3(x, y, z), _m.branco, false)
	caixa(Vector3(larg + 0.30, 0.09, 0.62), Vector3(x, base - 0.01, z + 0.10), _m.branco, false)


## Um pedaço do céu pintado (24 x 20 m por repetição). deitado = visto de baixo; senão, de pé virado para +Z.
func _ceu(centro: Vector3, tam: Vector2, deitado := false) -> void:
	var a := Fita02Azulejo.new()
	var u := Vector2(tam.x / 24.0, tam.y / 20.0)
	var d := Vector2(centro.x * 0.031, centro.z * 0.047 + centro.y * 0.02)
	if deitado:
		a.quad(Vector3(-tam.x, 0, -tam.y) * 0.5, Vector3(tam.x, 0, -tam.y) * 0.5, Vector3(tam.x, 0, tam.y) * 0.5, Vector3(-tam.x, 0, tam.y) * 0.5, Vector3.DOWN, d, d + Vector2(u.x, 0), d + u, d + Vector2(0, u.y))
	else:
		a.quad(Vector3(-tam.x, tam.y, 0) * 0.5, Vector3(tam.x, tam.y, 0) * 0.5, Vector3(tam.x, -tam.y, 0) * 0.5, Vector3(-tam.x, -tam.y, 0) * 0.5, Vector3.BACK, d, d + Vector2(u.x, 0), d + u, d + Vector2(0, u.y))
	var mi := malha(a.fecha(), Transform3D(Basis.IDENTITY, centro), _ceu_m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Bacia de piscina com beira, colisão, grelha e a parede invisível que segura o jogador.
func _piscina(c: Vector3, lx: float, lz: float, fundo: float, rc: float, rp: float, m: Material, cerca := true, abre := {}) -> void:
	var b := malha(Fita02Azulejo.bacia(lx, lz, fundo, rc, rp, Vector2(c.x, c.z)), Transform3D(Basis.IDENTITY, c), m)
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	malha(Fita02Azulejo.beira(lx, lz, rc, 0.45, 0.05, Vector2(c.x, c.z)), Transform3D(Basis.IDENTITY, c), _m.par_u)
	bloqueio(Vector3(lx + 1.0, 0.4, lz + 1.0), c + Vector3(0, -fundo - 0.2, 0))
	for s: float in [-1.0, 1.0]:
		bloqueio(Vector3(lx + 0.8, fundo, 0.4), c + Vector3(0, -fundo * 0.5, s * (lz * 0.5 + 0.2)))
		bloqueio(Vector3(0.4, fundo, lz), c + Vector3(s * (lx * 0.5 + 0.2), -fundo * 0.5, 0))
	if cerca:
		for s: float in [-1.0, 1.0]:
			bloqueio(Vector3(lx, 1.2, 0.2), c + Vector3(0, 0.6, s * lz * 0.5), Vector3.ZERO, true)
			var x := s * lx * 0.5
			var lado := "l" if s > 0.0 else "o"
			if abre.has(lado):
				var q: Array = abre[lado]                             # [z0, z1] do vão da escada
				bloqueio(Vector3(0.2, 1.2, float(q[0]) - (c.z - lz * 0.5)), Vector3(c.x + x, 0.6, (float(q[0]) + c.z - lz * 0.5) * 0.5), Vector3.ZERO, true)
				bloqueio(Vector3(0.2, 1.2, c.z + lz * 0.5 - float(q[1])), Vector3(c.x + x, 0.6, (float(q[1]) + c.z + lz * 0.5) * 0.5), Vector3.ZERO, true)
				_travas.append(bloqueio(Vector3(0.3, 1.2, float(q[1]) - float(q[0])), Vector3(c.x + x, 0.6, (float(q[0]) + float(q[1])) * 0.5), Vector3.ZERO, true))
			else:
				bloqueio(Vector3(0.2, 1.2, lz), c + Vector3(x, 0.6, 0), Vector3.ZERO, true)


## Piso com um buraco retangular (a boca da piscina).
func _piso_furado(x0: float, z0: float, x1: float, z1: float, bx0: float, bz0: float, bx1: float, bz1: float, m: Material) -> void:
	piso(x0, z0, x1, bz0, 0.0, m, 0.4)
	piso(x0, bz1, x1, z1, 0.0, m, 0.4)
	piso(x0, bz0, bx0, bz1, 0.0, m, 0.4)
	piso(bx1, bz0, x1, bz1, 0.0, m, 0.4)


## Uma fileira de peças do modelo de 1 m ao longo de X ou Z.
func _grelhas(a: Vector3, b: Vector3) -> void:
	var v := b - a
	var n := int(v.length())
	var yaw := 0.0 if absf(v.x) > absf(v.z) else PI * 0.5
	for i in n:
		por("f02_grelha_pis", a + v * ((i + 0.5) / n), yaw)


## Luz sem dono. brilho = quanto dela aparece refletida (0 perto de água: senão vira uma bola branca boiando).
func _luzinha(em: Vector3, cor: Color, energia: float, alcance: float, sombra := false, brilho := 0.0) -> OmniLight3D:
	var l := luz(em, cor, energia, alcance, sombra)
	l.light_specular = brilho
	l.set_meta("base", energia)
	_luzes.append(l)
	return l


## Imagem com relevo, na parede (yaw) ou na pedra (basis).
func _entalhe(cor: String, relevo: String, t: Transform3D, tam: Vector2, forca := 1.0) -> MeshInstance3D:
	var k := StandardMaterial3D.new()
	k.albedo_texture = load(cor)
	k.normal_enabled = true
	k.normal_texture = load(relevo)
	k.normal_scale = forca
	k.roughness = 0.82
	k.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var q := QuadMesh.new()
	q.size = tam
	return malha(q, t, k)


func _som_queda(em: Vector3, raio: float, queda: float, qtd: int) -> GPUParticles3D:
	var p := particulas("garoa", em, Vector3(raio * 2.0, 0.05, raio * 2.0), qtd)
	p.lifetime = queda / 12.5
	p.preprocess = 1.0
	(p.draw_pass_1 as QuadMesh).size = Vector2(0.008, 0.20)
	return p


# ================================================================= o Salva-vidas
## Só percebe água em movimento: corre atrás do último lugar onde a água mexeu. Parado (ou na ponta do pé), ele volta
## para o canto dele e fica só olhando.
class Salvavidas extends Fita02Ameaca:
	var t := 0.0
	var passo := 0.0

	func agir(delta: float) -> void:
		t += delta
		var antes := global_position
		if float(andar.get("_agua_agita")) > 0.32:
			if ir_ate(andar.get("_agua_eco"), 2.3, delta, 0.7):
				animar("parado")                         # chegou aonde a água mexeu: escuta
			else:
				animar("andar", 1.45)
			if distancia() < 13.0 and int(t * 0.5) != int((t - delta) * 0.5):
				falar("apito_perto", -6.0)
			pegar_se_perto(8.5)
		elif ir_ate(casa, 1.5, delta, 0.5):
			animar("parado")
			parar(delta)
			olhar_para(main.player.global_position, delta, 1.1)
		else:
			animar("andar", 1.05)
		passo += Vector2(global_position.x - antes.x, global_position.z - antes.z).length()
		if passo > 0.8:
			passo = 0.0
			andar.onda_em(global_position, 0.9)


func _monte_salva() -> void:
	_salva = Salvavidas.new()
	_salva.montar(self, "cri_salvavidas", CASA, 0.0, 1.98)
	_salva.casa = CASA
	_salva.frase = "Uma mão de borracha puxou o meu tornozelo. O apito continuou tocando lá em cima, sem ninguém para soprar."
	_salva.depois = ""
	_salva.alcance = 1.25


## Tubo errado: ele sai da água no fundo dos toboáguas e vai até onde o grito bateu.
func _soltar_salva() -> void:
	if _salva == null or main.feito("grito"):
		return
	_salva.casa = Vector3(20.4, 0.05, 67.2)
	_salva.voltar_para_casa()
	_t_solto = 26.0
	_agua_agita = 1.5
	_agua_eco = main.player.global_position
	onda_em(Vector3(14.0, 0, 63.0), 3.0)
	som3d("apito_perto", Vector3(18.0, 1.6, 65.0), -2.0, 40.0, false)


# ================================================================= construir
func construir() -> void:
	_materiais()
	_dia()
	for sala: Callable in [_chuveiros, _corredores, _barraca2, _frases, _cheia, _bomba, _toboaguas, _ralo, _infantil, _tanque, _ligacoes]:
		sala.call()
		despejar()                                                     # cada sala fecha as suas peças: o que não se vê não se desenha
		fechar_lotes()
	assar_nav()


# ------------------------------------------------------------------ o sol e o céu pintado
func _dia() -> void:
	_sol = DirectionalLight3D.new()
	_sol.look_at_from_position(Vector3.ZERO, SOL)
	_sol.light_color = Color(1.0, 0.91, 0.76)
	_sol.light_energy = 1.9
	_sol.light_specular = 0.4
	_sol.light_angular_distance = 0.7
	_sol.light_indirect_energy = 1.6
	_sol.light_volumetric_fog_energy = 1.1
	_sol.shadow_enabled = true
	_sol.directional_shadow_max_distance = 96.0
	_sol.directional_shadow_split_1 = 0.09
	_sol.directional_shadow_split_2 = 0.24
	_sol.directional_shadow_split_3 = 0.52
	_sol.shadow_blur = 1.2
	add_child(_sol)
	_ceu_m = StandardMaterial3D.new()
	_ceu_m.albedo_color = Color.BLACK
	_ceu_m.metallic_specular = 0.0
	_ceu_m.roughness = 1.0
	_ceu_m.emission_enabled = true
	_ceu_m.emission_texture = load(TX + "pat_ceu.jpg")
	_ceu_m.emission_energy_multiplier = 1.35
	_ceu(Vector3(0, 10.4, -3.0), Vector2(76, 58), true)            # sobre o labirinto
	_ceu(Vector3(-57, 5.0, 1.4), Vector2(46, 16))                  # norte da piscina das frases
	_ceu(Vector3(57, 5.0, -34.2), Vector2(52, 16))                 # norte da piscina cheia
	_ceu(Vector3(0, 6.0, -81.6), Vector2(90, 24))                  # norte do tanque
	_ceu(Vector3(0, 16.0, 26.8), Vector2(60, 18))                  # norte dos toboáguas
	_ceu(Vector3(0, 27.0, 50.0), Vector2(60, 48), true)            # claraboias dos toboáguas
	_ceu(Vector3(51, 9.4, 14.0), Vector2(24, 22), true)            # claraboia da infantil
	_ceu(Vector3(52, 6.6, 31.0), Vector2(46, 12), true)            # claraboias do corredor
	_ceu(Vector3(70.5, 6.61, 12.0), Vector2(9, 14), true)
	_ceu(Vector3(-41, 2.6, -28.8), Vector2(12, 8))                 # janelinha da barraca


## 0 = dia, 1 = depois do grito.
func _luz_do_dia(k: float) -> void:
	_sol.light_energy = lerpf(1.9, 0.42, k)
	_sol.light_color = Color(1.0, 0.91, 0.76).lerp(Color(0.52, 0.70, 1.0), k)
	_ceu_m.emission_energy_multiplier = lerpf(1.35, 0.20, k)
	main.cor_ambiente(Color(0.86, 0.93, 0.94).lerp(Color(0.40, 0.54, 0.66), k))
	main.base_ambiente(lerpf(0.40, 0.26, k), lerpf(0.92, 1.0, k))
	main.fill_luz(lerpf(0.16, 0.10, k))
	for l in _luzes:
		if is_instance_valid(l):
			l.light_energy = float(l.get_meta("base")) * lerpf(1.0, 0.55, k)


# ================================================================= corredores entre salas e portas travadas
## Corredor de abóbada redonda ao longo de +X local, coroa em alto. baias = trechos [a, b] com forro reto e claraboia.
func _tunel(t: Transform3D, comp: float, larg: float, baias := [], alto := 4.6) -> void:
	var r := larg * 0.5
	var trechos := []
	var x := 0.0
	for b: Array in baias:
		trechos.append([x, b[0], false])
		trechos.append([b[0], b[1], true])
		x = b[1]
	trechos.append([x, comp, false])
	for q: Array in trechos:
		var c := float(q[1]) - float(q[0])
		if c < 0.05:
			continue
		if q[2]:
			var f := malha(Fita02Azulejo.forro_olho(c, larg + 0.02, minf(c, larg) * 0.30, 0.45), t * Transform3D(Basis.IDENTITY, Vector3((float(q[0]) + float(q[1])) * 0.5, alto, 0)), _m.par_u)
			f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			for xx: float in [q[0], q[1]]:
				if xx > 0.1 and xx < comp - 0.1:
					malha(Fita02Azulejo.muro(larg, alto + 0.05, 0.12, [_vao(r, larg - 0.02, alto - 0.02)]), t * Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(xx, 0, -r)), _m.par_u)
		else:
			var b := malha(Fita02Azulejo.berco(larg, c, r, 22), t * Transform3D(Basis.IDENTITY, Vector3(q[0], alto - r, 0)), _m.par_u)
			b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED


func _ligacoes() -> void:
	# --- c3 -> c6: x -39.8..-25.25, z 30.27..35.8
	piso(-40.1, 29.9, -24.9, 36.1, 0.0, _m.chao, 0.4)
	_sala(-39.8, 30.27, -25.25, 35.8, 4.6, _m.fx, {"n": [_vao(-37.0, 3.2, 3.2)], "sem": "l"})
	_tunel(Transform3D(Basis.IDENTITY, Vector3(-39.8, 0, 33.035)), 14.55, 5.53, [[4.6, 10.0]])
	_ceu(Vector3(-32.4, 6.6, 32.0), Vector2(14, 9), true)
	_luzinha(Vector3(-36.6, 3.4, 33.0), Color("fff1dc"), 0.7, 8.0)
	_luzinha(Vector3(-27.6, 3.2, 33.0), Color("e6f4f4"), 0.6, 7.0)
	# --- c2 -> c9: x 35..42, z 15.7..19.3
	piso(34.8, 15.4, 42.4, 19.6, 0.0, _m.chao, 0.4)
	_sala(34.995, 15.7, 41.995, 19.3, 3.7, _m.fx, {"sem": "lo"})
	_tunel(Transform3D(Basis.IDENTITY, Vector3(34.8, 0, 17.5)), 7.4, 3.6, [], 3.7)
	_luzinha(Vector3(38.5, 2.8, 17.5), Color("fff1dc"), 0.8, 7.0)
	# --- c4 -> c6: perna em z (x 68.25..72.75) e perna em x (z 30.27..35.8)
	piso(68.0, -0.1, 73.0, 36.1, 0.0, _m.chao, 0.4)
	piso(24.9, 30.02, 68.0, 36.1, 0.0, _m.chao, 0.4)
	_sala(68.25, 0.27, 72.75, 35.8, 4.6, _m.fx, {"n": [_vao(70.0, 3.0, 3.2)], "o": [_vao(33.035, 5.5, 4.56)]})
	_sala(25.25, 30.27, 68.25, 35.8, 4.6, _m.fx, {"sem": "lo"})
	_tunel(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(70.5, 0, 0.1)), 30.2, 4.5, [[11.6, 16.0]])
	_tunel(Transform3D(Basis.IDENTITY, Vector3(25.25, 0, 33.035)), 43.0, 5.53, [[11.8, 17.2], [27.8, 33.2]])
	var canto_ := malha(Fita02Azulejo.forro_olho(4.74, 5.53, 1.3, 0.45), Transform3D(Basis.IDENTITY, Vector3(70.38, 4.6, 33.035)), _m.par_u)
	canto_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	malha(Fita02Azulejo.muro(4.5, 4.65, 0.12, [_vao(2.25, 4.48, 4.58)]), Transform3D(Basis.IDENTITY, Vector3(68.25, 0, 30.27)), _m.par_u)
	for q: Array in [[70.5, 4.0], [70.5, 22.0], [64.0, 33.0], [47.8, 33.0], [31.0, 33.0]]:
		_luzinha(Vector3(q[0], 3.4, q[1]), Color("fff1dc"), 0.7, 9.0)
	modelo("WetFloorSign_01", Vector3(61.4, 0, 34.9), 0.4, {"alt": 0.62, "colide": ""})
	modelo("f02_banco_ripa", Vector3(50.6, 0, 35.45), PI)
	modelo("f02_boia_anel", Vector3(29.2, 0.0, 35.0), 0.3, {"colide": ""})
	# --- as portas (a trava é uma fileira de sinais: só abre para quem aprendeu a ler)
	var folha := liso(Color("5f97a6"), 0.38, 0.25)
	_porta_c6a = _porta(Vector3(-25.0, 0, 33.0), 2.4, {"mat": folha, "tranca": func() -> bool: return main.marcado("placa1"), "id": "porta_c6a", "aberta": main.marcado("porta_c6a"),
		"aviso": "Na trava tem um bicho entalhado e uma seta para cada lado. Eu ainda não sei de que lado se começa."})
	_porta_c6b = _porta(Vector3(25.0, 0, 33.0), 2.4, {"mat": folha, "tranca": func() -> bool: return main.marcado("placa2"), "id": "porta_c6b", "aberta": main.marcado("porta_c6b"),
		"aviso": "Quatro sinais na trava, e embaixo deles: “aperte o primeiro”. Eu ainda não sei qual é."})


func _porta(c: Vector3, larg: float, o := {}) -> Fita02Porta:
	return porta(c, -PI * 0.5, o.merged({"larg": larg, "alt": 2.5}))


# ================================================================= c1 · Chuveiros (E2)
func _chuveiros() -> void:
	var x0 := -11.8
	var x1 := 11.8
	var z0 := -43.8
	var z1 := -30.22
	var h := 4.0
	piso(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, 0.0, _m.chao_m, 0.4)
	teto(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, h, _m.par, 0.3)
	_sala(x0, z0, x1, z1, h + 0.1, _m.fx, {"n": [_vao(-6.0, 3.0, 3.2)], "s": [_vao(2.5, 2.6, 3.0)]})
	_cantos(x0, z0, x1, z1, h, 0.75, _m.par_u)
	for x: float in [-4.0, 4.2]:                                       # duas colunas que não seguram nada
		_coluna(Vector3(x, 0, -37.0), 0.34, h, 0.55)
	# escada retrátil (E2)
	caixa(Vector3(0.84, 0.02, 1.6), Vector3(8.5, h - 0.012, -42.0), _m.preto, false)
	modelo("f02_escada_sotao", Vector3(8.5, 0, -42.0), 0.0, {"bruto": true, "colide": ""})
	bloqueio(Vector3(0.7, 2.2, 1.0), Vector3(8.5, 1.1, -41.7))
	passagem("E2", Vector3(8.5, 1.3, -41.0), Vector3(1.4, 2.0, 1.0), "ESCADA RETRÁTIL — SUBIR", Vector3(8.5, MEIO, -39.7), PI, Vector3(10.2, 1.7, z0 + 0.02), 0.0)
	# cinco boxes na parede leste
	var dv := Fita02Azulejo.divisoria(1.42, 2.05, 0.10, 0.6)
	var ts: Array[Transform3D] = []
	for k in 6:
		var zp := -41.05 + k * 1.55
		ts.append(Transform3D(Basis(Vector3.UP, PI), Vector3(x1, 0, zp)))
		bloqueio(Vector3(1.42, 2.05, 0.10), Vector3(x1 - 0.71, 1.02, zp))
	repetir(dv, ts, _m.par_u)
	for k in 5:
		var zc := -40.275 + k * 1.55
		por("f02_ducha", Vector3(x1, 0, zc), -PI * 0.5)
		por("f02_ralo_pis", Vector3(x1 - 0.75, 0.002, zc), 0.0, Vector3(0.17, 0.6, 0.17))
	_som_queda(Vector3(x1 - 0.40, 2.15, -37.175), 0.085, 2.1, 150)     # o terceiro ficou aberto
	particulas("vapor", Vector3(10.6, 0.9, -37.2), Vector3(1.6, 1.0, 2.0), 26)
	som3d("agua_lago", Vector3(11.2, 1.2, -37.2), -13.0, 13.0)
	# box do fundo: cortina fechada e alguém atrás. De perto, ninguém.
	pano(Vector2(1.42, 1.72), Vector3(10.42, 1.98, -34.075), PI * 0.5, null, {"cor": Color("e9ede4"), "dobras": 0.035, "atravessa": 0.75})
	tubo(PackedVector3Array([Vector3(10.42, 2.0, -34.80), Vector3(10.42, 2.0, -33.35)]), 0.012, _m.cromo, false, false, 8)
	_vulto = Node3D.new()
	add_child(_vulto)
	var sil := malha(_plano(Vector2(0.72, 1.86)), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(10.58, 0.93, -34.05)), _silhueta())
	sil.reparent(_vulto, false)
	# armários, bancos, cabides, lavatório
	for banco: float in [-39.6, -33.4]:
		for k in 4:
			modelo("f02_armario_esc", Vector3(x0 + 0.235, 0, banco - 1.635 + k * 1.09), PI * 0.5, {"tinta": Color(0.95, 1.12, 1.42)})
	modelo("f02_banco_ripa", Vector3(-8.6, 0, -39.6), PI * 0.5)
	modelo("f02_banco_ripa", Vector3(-8.6, 0, -33.4), PI * 0.5)
	modelo("f02_banco_ripa", Vector3(6.6, 0, -35.6), PI * 0.5)
	por("f02_cabide_pis", Vector3(6.4, 0, z1), PI)
	por("f02_cabide_pis", Vector3(8.6, 0, z1), PI)
	for q: Array in [[5.8, "c86a58"], [6.7, "e8c866"], [8.0, "eef0e8"], [9.2, "4f86a8"]]:
		pano(Vector2(0.46, 0.98), Vector3(q[0], 1.70, z1 - 0.13), PI, null, {"cor": Color(q[1]), "dobras": 0.04, "atravessa": 0.25})
	por("f02_espelho_pis", Vector3(-4.8, 0, z1), PI)
	modelo("f02_bebedouro_esc", Vector3(-4.8, 0, z1 - 0.24), PI, {"alt": 1.02})
	modelo("metal_trash_can", Vector3(-7.4, 0, -30.7), 0.3, {"alt": 0.62})
	modelo("WetFloorSign_01", Vector3(7.6, 0, -38.2), 0.4, {"alt": 0.62, "colide": ""})
	modelo("f02_boia_anel", Vector3(-8.5, 0.47, -34.0), 0.3, {"colide": ""})
	# avisos
	placa("CHUVEIROS", Vector3(-6.0, 3.42, z0 + 0.02), 0.0, 0.26, Color("2c5f8c"), "Oswald")
	quadro("pis_aulas.jpg", Vector3(1.4, 1.75, z0 + 0.03), 0.0, Vector2(0.93, 1.24))
	placa("VESTIÁRIO E CHUVEIROS\nÁGUA MORNA ATÉ AS 18h\nLUZ ACESA POR CONTA DA CASA", Vector3(4.2, 1.66, z0 + 0.05), 0.0, 0.11, Color("26323a"), "Oswald")
	caixa(Vector3(1.55, 0.72, 0.03), Vector3(4.2, 1.66, z0 + 0.018), liso(Color("d9dcd2"), 0.35, 0.3), false)
	interagir(Vector3(4.2, 1.6, -43.6), Vector3(1.6, 1.0, 0.4), "PLACA DOS CHUVEIROS — LER", _ler_aviso_c1)
	quadro("pis_regras.jpg", Vector3(0.35, 1.72, z1 - 0.03), PI, Vector2(0.90, 1.195))
	interagir(Vector3(0.35, 1.6, z1 - 0.25), Vector3(1.0, 1.2, 0.4), "REGULAMENTO — LER", _ler_regras)
	# a luz que não se sabe de onde vem (sem luminária nenhuma)
	_luzinha(Vector3(0.0, 2.9, -37.0), Color("fff0d8"), 1.5, 15.0, true, 0.6)
	_luzinha(Vector3(8.8, 2.9, -37.4), Color("ffeed4"), 0.8, 8.0, false, 0.5)
	_luzinha(Vector3(-8.4, 2.9, -36.4), Color("ffeed4"), 0.8, 9.0)
	sonda(Vector3(0, 1.9, -37.0), Vector3(23.8, 4.2, 13.8), 0.8)
	zona("c1", Vector3(0, h * 0.5, -37.0), Vector3(24, h, 14.1), {"piso": "tile", "eco": [0.62, 0.5, 0.2, 0.85], "amb": "amb_piscinas", "amb_db": -24.0})


func _plano(tam: Vector2) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = tam
	return q


func _silhueta() -> StandardMaterial3D:
	var k := StandardMaterial3D.new()
	k.albedo_texture = load(TX + "esc_silhueta.png")
	k.albedo_color = Color(0.05, 0.07, 0.08)
	k.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	k.cull_mode = BaseMaterial3D.CULL_DISABLED
	return k


var _malha_col := {}

func _coluna(em: Vector3, r: float, alt: float, boca := 0.45, m: Material = null) -> void:
	var k := "%s|%s|%s" % [r, alt, boca]
	if not _malha_col.has(k):
		_malha_col[k] = Fita02Azulejo.coluna(r, alt, boca)
	malha(_malha_col[k], Transform3D(Basis.IDENTITY, em), m if m != null else _m.par_u)
	var f := CylinderShape3D.new()
	f.radius = r + 0.02
	f.height = alt
	solido(f, Transform3D(Basis.IDENTITY, em + Vector3(0, alt * 0.5, 0)))


func _ler_aviso_c1() -> void:
	main.tocar("papel", -14.0)
	await main.ler("Placa dos chuveiros", "Numa chapa de metal, parafusada torta:\n\n“VESTIÁRIO E CHUVEIROS — ÁGUA MORNA ATÉ AS 18h.\nLUZ ACESA POR CONTA DA CASA.”\n\nNão tem janela. Não tem lâmpada. Não tem caixa de luz. E a luz tá acesa, morna, em cima de tudo. Por conta da casa.\n\nE esse cheiro de pão...", [], {"papel": "papel_branco"})
	main.anotar("aviso_c1", "Chuveiros: luz acesa sem luminária, água morna sem caldeira — e cheiro de pão num vestiário de piscina.")


func _ler_regras() -> void:
	main.tocar("papel", -14.0)
	await main.ler("Regulamento", "“3. Não faça onda.\n4. Se fizer onda, pare.\n5. Parado, ninguém se afoga.”\n\nTá. Então o problema não é a água. É a onda.", [TX + "pis_regras.jpg"], {"papel": "papel_branco"})
	main.anotar("regras_c1", "Regulamento das piscinas: não fazer onda. Se fizer, parar. O salva-vidas está sempre de serviço.")
	main.dica([Game.key_label("crouch", "CTRL"), "andar devagar (sem onda)", Game.key_label("sprint", "SHIFT"), "correr (onda grande)"], 7.0)


# ================================================================= c2 · Corredores de azulejo (labirinto alagado)
const OLHOS := [Vector2i(2, 2), Vector2i(5, 1), Vector2i(9, 1), Vector2i(11, 3), Vector2i(4, 4), Vector2i(7, 5), Vector2i(2, 6), Vector2i(10, 6),
	Vector2i(4, 8), Vector2i(9, 8), Vector2i(12, 8), Vector2i(5, 10), Vector2i(11, 10), Vector2i(1, 4), Vector2i(7, 9), Vector2i(7, 0), Vector2i(12, 5), Vector2i(0, 9)]

func _corredores() -> void:
	var x0 := -34.75
	var x1 := 34.75
	var z0 := -29.73
	var z1 := 29.73
	# piso seco, a rampa e o raso
	piso(x0 - 0.3, z0 - 0.3, x1 + 0.3, -0.5, 0.0, _m.chao, 0.4)
	var comp := Vector2(2.1, -RASO).length()
	caixa(Vector3(x1 - x0 + 0.6, 0.3, comp + 0.04), Vector3(0, RASO * 0.5, 0.55) - Basis(Vector3.RIGHT, atan2(-RASO, 2.1)).y * 0.15, _m.past, true, Vector3(atan2(-RASO, 2.1), 0, 0))
	piso(x0 - 0.3, 1.6, x1 + 0.3, z1 + 0.3, RASO, _m.past, 0.3)
	for s: float in [-1.0, 1.0]:                                       # subida para as portas de c3 e c9
		var l := Vector2(1.75, -RASO).length()
		var a := atan2(-RASO, 1.75) * s
		caixa(Vector3(l + 0.03, 0.3, 3.7), Vector3(s * 34.075, RASO * 0.5, 17.5) - Basis(Vector3.BACK, a).y * 0.15, _m.chao, true, Vector3(0, 0, a))
	_sala(x0, z0, x1, z1, 7.0, _m.fx, {"y0": -0.3, "n": [_vao(2.5, 2.6, 3.0)], "o": [_vao(-22.5, 2.4, 2.8), _vao(17.5, 3.0, 3.2)], "l": [_vao(-12.5, 3.0, 3.2), _vao(17.5, 2.4, 2.8)]})
	# paredes do labirinto: 3,7 m, capa redonda; algumas têm um olho por onde se vê o corredor vizinho
	var liso_ := Fita02Azulejo.muro(CEL, 3.7, 0.36, [], 0.0, -0.3)
	var furo := [_vao(2.5, 1.5, 1.5, 0.95, "olho")]
	var olho := Fita02Azulejo.muro(CEL, 3.7, 0.36, furo, 0.0, -0.3)
	var tl: Array[Transform3D] = []
	var to: Array[Transform3D] = []
	for r in LIN:
		for c in COL:
			var v := "0123456789abcdef".find(MAZE[r][c])
			var p := Vector3(GX + c * CEL, 0, GZ + r * CEL)
			for q: Array in [[1, r > 0, Basis.IDENTITY], [8, c > 0, Basis(Vector3.UP, -PI * 0.5)]]:
				if (v & int(q[0])) == 0 or not q[1]:
					continue
				var t := Transform3D(q[2], p)
				if (r * 7 + c * 5 + int(q[0])) % 7 == 0:
					to.append(t)
					_colide_muro(t, CEL, 3.7, 0.36, furo, -0.3)
				else:
					tl.append(t)
					_colide_muro(t, CEL, 3.7, 0.36, [], -0.3)
	repetir(liso_, tl, _m.fx)
	repetir(olho, to, _m.fx)
	var tc: Array[Transform3D] = []
	for t: Transform3D in tl + to:
		tc.append(t * Transform3D(Basis.IDENTITY, Vector3(0, 3.7, 0)))
	repetir(Fita02Azulejo.capa(CEL, 0.18), tc, _m.par_u)
	# colunas em todos os cruzamentos e uma abóbada de aresta por célula
	var cols: Array[Transform3D] = []
	var colf := CylinderShape3D.new()
	colf.radius = 0.33
	colf.height = MOLA
	for r in range(1, LIN):
		for c in range(1, COL):
			var p := Vector3(GX + c * CEL, 0, GZ + r * CEL)
			cols.append(Transform3D(Basis.IDENTITY, p + Vector3(0, RASO if r > 6 else 0.0, 0)))
			solido(colf, Transform3D(Basis.IDENTITY, p + Vector3(0, MOLA * 0.5, 0)))
	repetir(Fita02Azulejo.coluna(0.31, MOLA + 0.24, 0.42, 0.10), cols, _m.par_u)
	var cheias: Array[Transform3D] = []
	var abertas: Array[Transform3D] = []
	var laje := Fita02Azulejo.forro_olho(CEL + 0.02, CEL + 0.02, 1.0, 0.25)
	var lajes: Array[Transform3D] = []
	for r in LIN:
		for c in COL:
			var p := Vector3(GX + (c + 0.5) * CEL, MOLA, GZ + (r + 0.5) * CEL)
			if Vector2i(c, r) in OLHOS:
				abertas.append(Transform3D(Basis.IDENTITY, p))
				lajes.append(Transform3D(Basis.IDENTITY, Vector3(p.x, 6.75, p.z)))
				_luzinha(Vector3(p.x, 4.9, p.z), Color("eef6f6"), 1.5, 13.0)
			else:
				cheias.append(Transform3D(Basis.IDENTITY, p))
				caixa(Vector3(CEL + 0.02, 0.2, CEL + 0.02), Vector3(p.x, 6.95, p.z), _m.par, false)
	for q: Array in [[Fita02Azulejo.aresta(CEL * 0.5, 1.95), cheias], [Fita02Azulejo.aresta(CEL * 0.5, 1.95, 1.0, 0.45), abertas]]:
		repetir(q[0], q[1], _m.par_u).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	repetir(laje, lajes, _m.par_u).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	agua(x0, -0.35, x1, z1, LAMINA, {"cor": Color(0.62, 0.92, 0.90), "funda": Color(0.10, 0.42, 0.48), "turva": 0.55, "onda": 0.30, "brilho": 0.02, "caustica": 0.95, "refracao": 0.02, "beirada": 0.25})
	# o que ficou nos becos
	modelo("f02_cadeira_plast", Vector3(-32.4, 0, -28.3), 0.1)                     # (0,0) uma cadeira virada para a parede
	modelo("f02_boia_anel", Vector3(-26.6, 0, -27.0), 0.3, {"colide": ""})
	modelo("f02_carretel", Vector3(2.6, 0, -22.6), 0.5)
	modelo("f02_prancha_2", Vector3(-7.6, 0.02, -13.4), 0.5, {"colide": ""})
	modelo("f02_escada_partida", Vector3(32.4, 0, -17.4), PI * 0.5)
	modelo("f02_banco_ripa", Vector3(17.5, RASO, 24.2), 0.0)
	modelo("f02_boia_anel", Vector3(18.6, LAMINA - 0.05, 9.0), 1.1, {"colide": ""})
	for q: Array in [[-12.0, 7.2, 0.4], [-11.2, 8.0, 2.0], [-12.6, 8.4, 1.1], [-11.6, 6.6, 3.0], [22.4, 12.0, 5.2]]:      # quatro patos juntos, e um longe
		modelo("rubber_duck_toy", Vector3(q[0], LAMINA - 0.02, q[1]), q[2], {"alt": 0.17, "colide": ""})
	# um azulejo caiu: atrás dele tem tinta de céu
	var az := Vector3(-22.5, 1.42, GZ + CEL * 4 - 0.185)
	caixa(Vector3(0.30, 0.30, 0.01), az, _imagem_ceu(), false)
	for q: Array in [[-0.22, 0.02, 0.3], [0.05, 0.02, 1.2], [0.24, 0.02, 2.0]]:
		caixa(Vector3(0.095, 0.012, 0.095), Vector3(az.x + q[0], q[1], az.z - 0.35), _m.par, false, Vector3(0, q[2], 0.08))
	interagir(az + Vector3(0, 0, -0.2), Vector3(0.9, 0.9, 0.5), "AZULEJO SOLTO — OLHAR", _olhar_azulejo)
	_monte_salva()
	var eco := [0.52, 0.55, 0.26, 0.78]
	zona("c2", Vector3(0, 3.0, 0.0), Vector3(69.9, 6.4, 59.9), {"piso": "tile", "eco": eco, "amb": "amb_piscinas", "amb_db": -22.0})
	zona("c2", Vector3(0, 2.8, 15.2), Vector3(69.6, 6.0, 29.2), {"piso": "water", "eco": eco, "amb": "amb_piscinas", "amb_db": -20.0})


func _imagem_ceu() -> StandardMaterial3D:
	var k := imagem(TX + "pat_ceu.jpg").duplicate() as StandardMaterial3D
	k.uv1_scale = Vector3(0.02, 0.02, 1)
	k.uv1_offset = Vector3(0.62, 0.30, 0)
	return k


func _olhar_azulejo() -> void:
	main.tocar("qce_tijolo", -16.0, 1.4)
	await main.ler("Azulejo solto", "Caiu um pedaço da parede. Atrás do azulejo não tem tijolo nem cimento.\n\nTem tinta azul, com marca de pincel. É o mesmo azul do céu do Pátio, a mesma mão, o mesmo rolo.\n\nEles não puseram um céu nas piscinas. Puseram azulejo por cima do céu.", [], {"papel": "papel_pautado", "letra": "mao"})
	main.anotar("azulejo_c2", "Corredores de azulejo: atrás de um azulejo solto tem céu pintado. O mesmo azul do Pátio.")


func _c2c(c: Vector2i) -> Vector3:
	return Vector3(GX + (c.x + 0.5) * CEL, MEIO, GZ + (c.y + 0.5) * CEL)


func _vizinhos(c: Vector2i) -> Array:
	var v := "0123456789abcdef".find(MAZE[c.y][c.x])
	var out: Array = []
	if (v & 1) == 0 and c.y > 0:
		out.append(Vector2i(c.x, c.y - 1))
	if (v & 2) == 0 and c.x < COL - 1:
		out.append(Vector2i(c.x + 1, c.y))
	if (v & 4) == 0 and c.y < LIN - 1:
		out.append(Vector2i(c.x, c.y + 1))
	if (v & 8) == 0 and c.x > 0:
		out.append(Vector2i(c.x - 1, c.y))
	return out


## Caminho de células (centros) entre a e b, em linha reta de centro a centro (sem tocar em parede).
func _trilha(a: Vector2i, b: Vector2i) -> Array:
	var out: Array = []
	if a == b:
		return out
	var fila: Array = [a]
	var pai := {a: a}
	var i := 0
	while i < fila.size():
		var u: Vector2i = fila[i]
		i += 1
		if u == b:
			break
		for v: Vector2i in _vizinhos(u):
			if not pai.has(v):
				pai[v] = u
				fila.append(v)
	if not pai.has(b):
		return out
	var p: Vector2i = b
	while p != a:
		out.push_front(_c2c(p))
		p = pai[p]
	return out


func _rota(a: Vector2i, b: Vector2i, antes: Array = [], depois: Array = []) -> Array:
	var out: Array = []
	out.append_array(antes)
	if not antes.is_empty():
		out.append(_c2c(a))
	out.append_array(_trilha(a, b))
	out.append_array(depois)
	return out


func _em_agua(p: Vector3) -> bool:
	return p.y < 1.2 and p.x > -34.4 and p.x < 34.4 and p.z > 0.2 and p.z < 29.6


# ================================================================= c7 · Barraca 2 (o depósito das pranchas)
func _barraca2() -> void:
	var x0 := -46.85
	var x1 := -35.24
	var z0 := -25.85
	var z1 := -18.15
	var h := 4.2
	piso(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, 0.0, _m.chao, 0.4)
	teto(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, h, _m.par, 0.28)
	_sala(x0, z0, x1, z1, h + 0.1, _m.fx, {"l": [_vao(-22.5, 2.4, 2.8)], "n": [_vao(-41.6, 1.7, 1.7, 1.95, "olho")]})
	_cantos(x0, z0, x1, z1, h, 0.6, _m.par_u)
	caixa(Vector3(0.05, 1.7, 0.05), Vector3(-41.6, 2.8, z0 - 0.12), _m.branco, false)
	caixa(Vector3(1.7, 0.05, 0.05), Vector3(-41.6, 2.8, z0 - 0.12), _m.branco, false)
	# a pilha: duas camadas cruzadas de pranchas viram um estrado, e a barraca mora em cima, seca
	var est := Vector3(-42.2, 0, -22.0)
	for k in 10:
		var b := Basis(Vector3.UP, PI * 0.5 + 0.03 * sin(k * 2.9))
		por_t("f02_prancha_%d" % (k * 2 % 3 + 1), Transform3D(b, est + Vector3(-1.12 if k % 2 == 0 else 1.12, 0.04, -1.9 + 0.95 * floorf(k * 0.5))))
	for k in 14:
		var b := Basis(Vector3.UP, 0.035 * sin(k * 2.3) + (PI if k % 3 == 0 else 0.0))
		por_t("f02_prancha_%d" % (k % 3 + 1), Transform3D(b, est + Vector3(-1.92 + 0.64 * floorf(k * 0.5), 0.13 + 0.004 * (k % 3), -1.09 if k % 2 == 0 else 1.09)))
	bloqueio(Vector3(4.5, 0.17, 4.3), est + Vector3(0, 0.085, 0))
	for q: Array in [[Vector3(0, 0, 2.42), 0.0], [Vector3(0, 0, -2.42), PI], [Vector3(2.52, 0, 0), PI * 0.5], [Vector3(-2.52, 0, 0), -PI * 0.5]]:
		bloqueio(Vector3(4.6, 0.10, 0.62), est + (q[0] as Vector3) + Vector3(0, 0.035, 0), Vector3(0.29, q[1], 0))
	barraca(est + Vector3(0, 0.175, 0), PI * 0.5)
	for k in 4:
		por_t("f02_prancha_%d" % (k % 3 + 1), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.16), Vector3(x0 + 0.32, 1.10, -24.9 + k * 0.72)))
	modelo("f02_carretel", Vector3(-37.4, 0, -25.0), 0.1)
	modelo("f02_carretel", Vector3(-39.8, 0, -25.1), -0.05)
	for k in 7:
		por("f02_boia_anel", Vector3(-45.9, 0.225 * k, -19.0), k * 0.7)
	for k in 14:
		por("f02_pranchinha_%d" % (k % 4 + 1), Vector3(-36.0 - (0.42 if k > 6 else 0.0), 0.045 * (k % 7) + 0.02, -24.3), 0.1 * sin(k * 3.0))
	# as quatro toalhas no varal (a expedição era de cinco)
	var fio_z := -18.95
	fio(Vector3(x0, 2.42, fio_z), Vector3(x1, 2.42, fio_z), 0.06, 0.010, liso(Color("c8b890"), 0.9))
	var tc := [Color("4f86a8"), Color("c85a4a"), Color("e2c04a"), Color("5a9a6a")]
	for k in 4:
		pano(Vector2(0.72, 1.25), Vector3(-44.4 + k * 1.75, 2.38, fio_z), 0.0, null, {"cor": tc[k], "dobras": 0.05, "atravessa": 0.24})
	for k in 3:
		por_t("f02_gancho", Transform3D(Basis.IDENTITY, Vector3(-37.4 + k * 0.10, 2.40, fio_z)))
	interagir(Vector3(-41.6, 1.6, -19.2), Vector3(6.4, 1.3, 0.4), "QUATRO TOALHAS — OLHAR", _olhar_toalhas)
	modelo("Lantern_01", Vector3(-39.4, 0.0, -20.4), 0.4, {"alt": 0.34, "colide": ""})
	modelo("vintage_suitcase", Vector3(-45.0, 0, -20.0), 1.2, {"alt": 0.44})
	modelo("life_jacket", Vector3(-44.1, 0.9, z0 + 0.058), 0.0, {"alt": 0.6, "colide": ""})
	caixa(Vector3(0.03, 0.03, 0.09), Vector3(-44.1, 1.49, z0 + 0.045), liso(Color("8a8f92"), 0.4, 0.6), false)
	_luzinha(Vector3(-41.0, 3.2, -21.6), Color("ffdcaa"), 1.1, 9.0, true, 0.5)
	_luzinha(Vector3(-39.4, 0.45, -20.4), Color("ffc27a"), 0.9, 4.5)
	zona("c7", Vector3(-41.0, 2.2, -22.0), Vector3(12.2, 5.0, 8.2), {"piso": "wood", "eco": [0.2, 0.85, 0.02, 0.4], "amb": "amb_piscinas", "amb_db": -30.0})


func _olhar_toalhas() -> void:
	await main.ler("Quatro toalhas", "Quatro toalhas penduradas no varal, secando. Azul, vermelha, amarela, verde.\n\nA barraca é para cinco. Tem um saco de dormir a mais aqui dentro, dobradinho no canto, e lugar de sobra no varal.\n\nA quinta toalha não secou porque nunca foi pendurada.", [], {"papel": "papel_pautado", "letra": "mao"})
	main.anotar("toalhas_c7", "Barraca 2: quatro toalhas no varal e saco de dormir a mais. A expedição era de cinco.")


# ================================================================= c3 · Piscina das frases
func _frases() -> void:
	var x0 := -74.8
	var x1 := -35.24
	var z0 := 5.24
	var z1 := 29.77
	var mola := 6.2
	_piso_furado(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, -72.0, 8.0, -38.0, 27.0, _m.chao)
	var js := []
	for k in 5:
		js.append(_vao(-71.0 + k * 8.0, 4.4, 4.3, 1.45))
		_caixilho(-71.0 + k * 8.0, z0 - 0.12, 4.4, 1.45, 4.3, 4, 2)
	_sala(x0, z0, x1, z1, mola + 0.1, _m.fx, {"n": js, "l": [_vao(17.5, 3.0, 3.2)], "s": [_vao(-37.0, 3.2, 3.2)]})
	_nave(x0, z0, x1, z1, mola, 3.1, _m.par_u, [-67.0, -59.0, -51.0, -43.0])
	# a fossa: oito metros, sem escada
	_piscina(Vector3(-55.0, 0, 17.5), 34.0, 19.0, 8.0, 1.3, 0.7, _m.seca)
	_grelhas(Vector3(-70.4, 0.052, 7.72), Vector3(-39.6, 0.052, 7.72))
	_grelhas(Vector3(-70.4, 0.052, 27.28), Vector3(-39.6, 0.052, 27.28))
	for k in 7:                                                        # medida de fundo: um risco azul a cada metro
		caixa(Vector3(0.02, 0.05, 1.0), Vector3(-71.99, -1.0 - k, 20.5), _m.raia, false)
		placa(str(k + 1), Vector3(-71.97, -1.0 - k, 21.3), PI * 0.5, 0.34, Color("1c3f78"), "Oswald")
	placa("8,00 m", Vector3(-55.0, -0.72, 26.98), PI, 0.5, Color("1c3f78"), "Oswald")
	modelo("f02_trampolim", Vector3(-72.6, 0, 17.5), PI * 0.5, {"bruto": true, "colide": ""})
	bloqueio(Vector3(2.2, 3.0, 4.6), Vector3(-73.7, 1.5, 16.6))
	modelo("f02_escada_pisc", Vector3(-38.0, 0.05, 12.6), -PI * 0.5, {"bruto": true, "colide": ""})
	modelo("f02_escada_pisc", Vector3(-38.0, 0.05, 23.4), -PI * 0.5, {"bruto": true, "colide": ""})
	quadro("pis_seca.jpg", Vector3(x1 - 0.03, 1.75, 21.0), -PI * 0.5, Vector2(1.55, 0.636))
	# a pedra das onze fileiras: deitada no fundo e, de pé, encostada na parede sul
	var pedra := pbr("concrete_wall_006", 1.8, Color("cdbf9f"))
	caixa(Vector3(9.3, 0.07, 13.4), Vector3(-55.0, -7.985, 17.6), pedra, false)
	_entalhe(PLACA1, TX + "pis_placa_1_n.png", Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-55.0, -7.945, 17.6)), Vector2(8.6, 12.88), 1.3)
	caixa(Vector3(4.5, 6.3, 0.16), Vector3(-55.0, -4.85, 26.92), pedra, false)
	_entalhe(PLACA1, TX + "pis_placa_1_n.png", Transform3D(Basis(Vector3.UP, PI), Vector3(-55.0, -4.85, 26.835)), Vector2(3.95, 5.917), 1.2)
	# o pórtico da limpeza, onde ela amarra a corda
	var aco := liso(Color("dfe4e0"), 0.35, 0.3)
	for x: float in [-56.7, -53.3]:
		tubo(PackedVector3Array([Vector3(x, 0, 6.6), Vector3(x, 2.9, 6.6), Vector3(x, 3.25, 6.9), Vector3(x, 3.3, 8.35)]), 0.055, aco, false, true, 12)
		cilindro(0.16, 0.03, Vector3(x, 0.015, 6.6), aco, false)
		bloqueio(Vector3(0.14, 2.9, 0.14), Vector3(x, 1.45, 6.6))
	tubo(PackedVector3Array([Vector3(-56.7, 3.3, 8.32), Vector3(-53.3, 3.3, 8.32)]), 0.055, aco, false, false, 12)
	cilindro(0.11, 0.10, Vector3(-55.0, 3.18, 8.32), _m.cromo, false, Vector3(0, 0, PI * 0.5))
	_corda_no = Node3D.new()
	add_child(_corda_no)
	var mc := pbr("rough_linen", 0.25, Color("d8b878"))
	for q: Array in [[[Vector3(-55.0, 3.30, 8.32), Vector3(-55.0, 0.0, 8.36), Vector3(-55.02, -4.0, 8.34), Vector3(-55.0, -7.9, 8.40)], 0.022], [[Vector3(-55.10, 3.30, 8.25), Vector3(-55.0, 3.42, 8.32), Vector3(-54.90, 3.30, 8.39), Vector3(-55.0, 3.18, 8.32), Vector3(-55.10, 3.30, 8.25)], 0.024]]:
		tubo(PackedVector3Array(q[0]), q[1], mc, false, true, 9).reparent(_corda_no, false)
	for k in 9:
		malha(_bolinha(0.040), Transform3D(Basis.IDENTITY.scaled(Vector3(1, 1.35, 1)), Vector3(-55.0, 2.2 - k * 1.1, 8.36)), mc).reparent(_corda_no, false)
	# tralha: uma bola que ninguém desceu para buscar
	modelo("f02_bola_praia", Vector3(-43.2, -8.0, 12.2), 0.7, {"alt": 0.42, "colide": ""})
	modelo("f02_banco_ripa", Vector3(-62.8, 0, 5.62), 0.0)
	modelo("f02_banco_ripa", Vector3(-46.6, 0, 5.62), 0.0)
	modelo("WetFloorSign_01", Vector3(-36.6, 0, 10.2), 0.5, {"alt": 0.62, "colide": ""})
	for x: float in [-65.0, -55.0, -45.0]:
		_luzinha(Vector3(x, 4.6, 19.0), Color("f6f4ec"), 1.3, 20.0)
		_luzinha(Vector3(x, -3.2, 16.0), Color("eef6f4"), 1.5, 14.0)
	sonda(Vector3(-55.0, 1.0, 17.5), Vector3(39.4, 18.0, 24.4), 0.7)
	_corda_c3 = interagir(Vector3(-55.0, 1.3, 7.5), Vector3(2.8, 1.8, 1.1), "PISCINA DAS FRASES — DESCER NA CORDA", _descer_piscina)
	interagir(Vector3(-55.0, -5.6, 26.25), Vector3(5.6, 4.8, 0.9), "ONZE FRASES EM GLIFO — LER", _ler_placa1)
	interagir(Vector3(-55.0, -7.0, 9.1), Vector3(1.7, 2.0, 1.2), "CORDA — SUBIR", _subir_piscina)
	zona("c3", Vector3(-55.0, 0.4, 17.5), Vector3(39.8, 18.6, 25.0), {"piso": "tile", "eco": [0.72, 0.42, 0.2, 0.88], "amb": "amb_piscinas", "amb_db": -24.0})


func _bolinha(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 16
	s.rings = 8
	return s


func _descer_piscina() -> void:
	if main.trocando or not main.livre():
		return
	if not main.tem("corda"):
		main.tocar("trancado", -10.0)
		main.legenda("Funda e sem escada. Sem corda eu não desço, e não vou pular oito metros por causa de umas letrinhas. No varal da vila tinha uma.", 4.6)
		return
	if not main.marcado("corda_c3"):
		main.marcar("corda_c3")
		_corda_no.visible = true
		main.tocar("borracha_arrasta", -8.0)
		main.legenda("Amarrei a corda do varal na trave da limpeza. Ainda bem que o Sunny me ensinou o nó.", 3.0)
	_levar(Vector3(-55.0, -7.95, 10.4), PI, "borracha_arrasta")


func _subir_piscina() -> void:
	if main.trocando or not main.livre():
		return
	_levar(Vector3(-55.0, MEIO, 6.9), PI, "borracha_arrasta")


const PLACA1_TXT := "Onze fileiras de sinais entalhados na pedra do fundo, da fundura de uma unha.\n\nUmas encostam na esquerda. Outras encostam na direita, com os mesmos sinais virados ao contrário, como se tivessem posto um espelho no meio.\n\nTem um bicho de quatro patas. Tem um passarinho sentado. E cada um deles olha para um lado."


func _ler_placa1() -> void:
	main.tocar("papel", -14.0)
	await main.ler("Placa 1 — onze fileiras de sinais", PLACA1_TXT, [PLACA1], {"papel": "papel_velho", "letra": "mao"})
	if main.marcado("placa1"):
		return
	var op: int = await main.escolher("De que lado se começa a ler uma fileira?", ["Sempre da esquerda", "Sempre da direita", "Do lado para onde o bicho olha", "Do lado para onde o rabo aponta", "Deixar para depois"], {"texto": "Olhe a primeira linha de um texto seu: ela encosta no lado em que começa. Em que lado cada fileira encosta, e para onde os bichos dela estão olhando?"})
	if op == 2:
		main.marcar("placa1")
		main.tocar("acerto", -6.0)
		main.diario("504")
		main.pista("c3", "c6")
		main.anotar("placa1", "Piscina das frases: onze fileiras de sinais. Começa-se do lado para onde o bicho olha. Quando ele olha para a direita, a fileira inteira está espelhada.")
		main.falas([["Os bichos olham para o começo. Quando eles viram a cara, a fileira inteira vira junto.", 3.4], ["Fotografei as onze. Se existir tradução disso, ela vai ter onze linhas.", 3.0]])
		_atualizar_objetivo()
	elif op >= 0 and op < 4:
		main.tocar("erro", -8.0)
		main.legenda(["Então por que metade delas encosta na direita?", "Então por que metade delas encosta na esquerda?", "", "O rabo aponta para o fim da fala, não para o começo. Olha de novo."][op], 3.6)


# ================================================================= c4 · Piscina cheia
const PEDRAS := [Vector2(49.6, -7.2), Vector2(54.4, -6.6), Vector2(59.2, -7.4), Vector2(64.0, -6.8), Vector2(47.4, -11.4), Vector2(52.2, -10.8),
	Vector2(57.0, -11.6), Vector2(61.8, -11.0), Vector2(66.4, -11.5), Vector2(53.6, -15.4), Vector2(60.2, -15.2)]

func _cheia() -> void:
	var x0 := 35.24
	var x1 := 79.75
	var z0 := -29.77
	var z1 := -0.22
	var mola := 8.2
	_piso_furado(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, 38.0, -27.0, 77.0, -3.0, _m.chao)
	var pm := _par_agua(-0.10, 0.55, 4.2, {"desenho": 2, "cor2": CEU, "faixa": Vector4(1.1, 1.3, -99.0, -99.0)})
	var js := []
	for k in 6:
		js.append(_vao(39.5 + k * 7.2, 4.8, 5.9, 1.65))
		_caixilho(39.5 + k * 7.2, z0 - 0.12, 4.8, 1.65, 5.9, 4, 3)
	_sala(x0, z0, x1, z1, mola + 0.1, pm, {"n": js, "s": [_vao(70.0, 3.0, 3.2)], "o": [_vao(-12.5, 3.0, 3.2)], "l": [_vao(-15.0, 2.4, 2.8)]})
	_nave(x0, z0, x1, z1, mola, 3.7, _par_agua(-0.10, 0.42, 7.0), [43.1, 50.3, 57.5, 64.7, 71.9])
	var c := Vector3(57.5, 0, -15.0)
	_piscina(c, 39.0, 24.0, 3.0, 1.2, 0.5, _m.bacia)
	_grelhas(Vector3(39.6, 0.052, -27.28), Vector3(75.4, 0.052, -27.28))
	_grelhas(Vector3(39.6, 0.052, -2.72), Vector3(75.4, 0.052, -2.72))
	_grelhas(Vector3(77.28, 0.052, -25.6), Vector3(77.28, 0.052, -4.4))
	agua(38.0, -27.0, 77.0, -3.0, -0.10, {"cor": Color(0.55, 0.93, 0.92), "funda": Color(0.03, 0.36, 0.46), "turva": 0.075, "onda": 0.22, "brilho": 0.03, "caustica": 1.05, "refracao": 0.05, "beirada": 0.15})
	for k in 8:                                                        # riscas do fundo, raias e blocos de partida
		var zc := -25.5 + k * 3.0
		caixa(Vector3(34.0, 0.006, 0.25), Vector3(57.5, -2.996, zc), _m.raia, false)
		for s: float in [-17.0, 17.0]:
			caixa(Vector3(0.25, 0.006, 1.0), Vector3(57.5 + s, -2.995, zc), _m.raia, false)
		por("f02_bloco_partida", Vector3(77.72, 0.05, zc), -PI * 0.5, Vector3.ONE, "caixa")
		placa(str(k + 1), Vector3(77.395, 0.255, zc), -PI * 0.5, 0.20, Color("1c3f78"), "Oswald")
	_raias.append(_fio_de_raias(38.75, 76.25, -24.0, 3.0, 7, -0.07))
	for q: Array in [[Vector3(38.0, 0.05, -23.0), PI * 0.5], [Vector3(38.0, 0.05, -7.0), PI * 0.5]]:
		modelo("f02_escada_pisc", q[0], q[1], {"bruto": true, "colide": ""})
	# as onze lousas no fundo, inclinadas para a borda sul
	for k in 11:
		var p := Vector3(PEDRAS[k].x, -2.30, PEDRAS[k].y)
		var b := Basis(Vector3.UP, 0.16 * sin(k * 2.7)) * Basis(Vector3.RIGHT, deg_to_rad(-50.0))
		por_t("f02_pedra_frase", Transform3D(b, p))
		_entalhe(TX + "pis_lousa_%02d.jpg" % (k + 1), TX + "pis_lousa_%02d_n.png" % (k + 1), Transform3D(b, p + b.z * 0.068), Vector2(2.16, 0.81))
	# o vulto que nada em volta delas
	_nadador = Node3D.new()
	add_child(_nadador)
	var pc := Fita02Andar.cena("cri_salvavidas")
	if pc != null:
		var n := pc.instantiate() as Node3D
		_nadador.add_child(n)
		var esc := liso(Color("0c2a34"), 0.9)
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			mi.material_override = esc
		var an := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if an != null and an.has_animation("nadar"):
			an.get_animation("nadar").loop_mode = Animation.LOOP_LINEAR
			an.play("nadar", -1, 0.6)
	letras("PGPM", Vector3(x0 + 0.10, 9.0, -15.0), PI * 0.5, 1.7, liso(Color("2c62a4"), 0.35), 0.08)
	modelo("f02_banco_ripa", Vector3(43.1, 0, -29.2), 0.0)
	modelo("f02_banco_ripa", Vector3(57.5, 0, -29.2), 0.0)
	modelo("f02_banco_ripa", Vector3(71.9, 0, -29.2), 0.0)
	modelo("lifebuoy", Vector3(x0 + 0.10, 1.7, -20.0), PI * 0.5, {"alt": 0.72, "colide": ""})
	por("f02_relogio_pis", Vector3(x1, 3.6, -8.6), -PI * 0.5)
	modelo("WetFloorSign_01", Vector3(42.4, 0, -0.9), 0.3, {"alt": 0.62, "colide": ""})
	_luzinha(Vector3(47.0, 5.4, -11.0), Color("f0f8f6"), 0.8, 22.0)
	_luzinha(Vector3(68.0, 5.4, -11.0), Color("f0f8f6"), 0.8, 22.0)
	_luzinha(Vector3(57.5, -1.0, -11.0), Color("b8f4ee"), 0.8, 15.0)
	sonda(Vector3(57.5, 2.4, -15.0), Vector3(44.4, 13.0, 29.5), 0.8)
	interagir(Vector3(56.5, 1.0, -2.55), Vector3(4.4, 1.5, 0.9), "FUNDO DA PISCINA — OLHAR", _ler_placa2)
	zona("c4", Vector3(57.5, 4.6, -15.0), Vector3(44.8, 16.0, 29.9), {"piso": "tile", "eco": [0.70, 0.45, 0.24, 0.86], "amb": "amb_piscinas", "amb_db": -20.0})


## n cordas de boias ao longo de X, de x0 a x1, a primeira em z e as outras a cada passo.
func _fio_de_raias(x0: float, x1: float, z: float, passo: float, n: int, y: float) -> Node3D:
	var pai := Node3D.new()
	add_child(pai)
	var pec := int(round((x1 - x0) / 2.5))
	for q in 3:
		var ts: Array[Transform3D] = []
		for l in n:
			if [0, 1, 1, 2, 1, 1, 0][l % 7] == q:
				for k in pec:
					ts.append(Transform3D(Basis.IDENTITY, Vector3(x0 + 1.25 + k * 2.5, y, z + l * passo)))
		var a := get_child_count()
		espalhar("f02_raia_%d" % (q + 1), ts, {"bruto": true, "sombra": false})
		for k in range(get_child_count() - 1, a - 1, -1):
			get_child(k).reparent(pai, false)
	return pai


const PLACA2_TXT := "A água é limpa e a piscina é funda. No fundo, onze lousas de pedra, cada uma com uma frase em português.\n\n“Seli não vê Votura. / Votura vê a primeira noite. / A criatura teme Tuce. / A criatura não dorme. / Marase vê a pedra da noite. / Tuce dorme. / Celina ouve a noite. / Celina teme a criatura. / A pedra não ouve. / Voli ouve Marase. / Votura ouve a criatura.”"


func _ler_placa2() -> void:
	main.tocar("papel", -14.0)
	if main.marcado("placa2"):
		await main.ler("Placa 2 — as traduções no fundo", PLACA2_TXT, [PLACA2], {"papel": "papel_velho", "letra": "mao"})
		return
	if not main.marcado("placa1"):
		await main.ler("Onze lousas no fundo", PLACA2_TXT + "\n\nParece tradução. Mas tradução de quê?", [PLACA2], {"papel": "papel_velho", "letra": "mao"})
		main.legenda("Onze frases traduzidas. Falta achar o que elas traduzem.", 3.4)
		return
	if not main.marcado("placa2_lida"):
		main.marcar("placa2_lida")
		await main.ler("Placa 2 — as traduções no fundo", PLACA2_TXT + "\n\nOnze. Igual às fileiras da outra piscina, só que fora de ordem.", [PLACA2], {"papel": "papel_velho", "letra": "mao"})
	var c := Fita02Glifos.new()
	c.main = main
	c.set_meta("robo_espera", true)
	var ok: Variant = await main.janela(c)
	if ok != true:
		return
	main.marcar("placa2")
	main.anotar("placa2", "Piscina cheia: onze traduções no fundo, fora de ordem. “Primeira” só aparece uma vez, e o sinal dela também: uma bandeirinha com um ponto embaixo.")
	main.falas([["“Primeira.” Uma bandeirinha com um ponto embaixo.", 2.6], ["Se tem uma primeira, tem uma fila. Fila de quê?", 2.8]])
	_atualizar_objetivo()


# ================================================================= c5 · Casa da bomba (opcional)
func _bomba() -> void:
	var x0 := 80.24
	var x1 := 101.75
	var z0 := -21.77
	var z1 := -8.23
	var h := 5.0
	var par := Fita02Azulejo.mat({"peca": Vector2(0.20, 0.10), "amarra": 0.5, "junta": 0.005, "cor": Color("d9ddcb"), "cor2": Color("3f7468"), "rejunte": Color("8a8d80"), "desenho": 2, "faixa": Vector4(-1.0, 1.4, 1.5, 1.6), "usa_uv": 1.0, "suja": 0.8})
	var mf := pbr("concrete_wall_006", 2.4, Color("8f958c"), {"rug": 0.7})
	piso(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, 0.0, mf, 0.4)
	teto(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, h, pbr("concrete_panels", 3.0, Color("9aa098")), 0.3)
	_sala(x0, z0, x1, z1, h + 0.05, par, {"o": [_vao(-15.0, 2.4, 2.8)]})
	for x: float in [87.4, 94.6]:
		caixa(Vector3(0.24, 0.34, z1 - z0), Vector3(x, h - 0.16, -15.0), pbr("concrete_panels", 2.0, Color("8a9088")), false)
	# bombas e filtros na parede sul, com a tubulação azul (vai) e verde (volta)
	for x: float in [83.6, 87.4]:
		modelo("f02_bomba_pis", Vector3(x, 0, -10.0), PI)
	for x: float in [92.4, 97.4]:
		modelo("f02_filtro_pis", Vector3(x, 0, -9.9), PI, {"bruto": true, "colide": ""})
		bloqueio(Vector3(3.3, 1.95, 1.75), Vector3(x, 0.97, -9.9))
	var azul := liso(Color("3f7f9a"), 0.4, 0.2)
	var verde := liso(Color("4c9a62"), 0.4, 0.2)
	tubo(PackedVector3Array([Vector3(81.0, 2.52, -8.75), Vector3(101.4, 2.52, -8.75)]), 0.12, azul, false, false, 18)
	tubo(PackedVector3Array([Vector3(81.0, 2.98, -8.75), Vector3(101.4, 2.98, -8.75)]), 0.12, verde, false, false, 18)
	tubo(PackedVector3Array([Vector3(81.0, 2.52, -8.75), Vector3(80.7, 2.52, -8.75), Vector3(80.7, 2.52, -9.1), Vector3(80.7, 2.52, -21.4)]), 0.12, azul, false, false, 18)
	for q: Array in [[93.1, 91.7], [98.1, 96.7]]:                      # os canos de cima dos filtros (o verde e o azul do modelo, virados)
		tubo(PackedVector3Array([Vector3(q[0], 2.52, -8.86), Vector3(q[0], 2.52, -8.75)]), 0.085, azul, false, false, 14)
		tubo(PackedVector3Array([Vector3(q[1], 2.52, -8.86), Vector3(q[1], 2.80, -8.75), Vector3(q[1], 2.98, -8.75)]), 0.085, verde, false, true, 14)
	for x: float in [83.84, 87.64]:                                    # recalque das bombas até o cano azul
		tubo(PackedVector3Array([Vector3(x, 1.28, -10.0), Vector3(x, 2.2, -10.0), Vector3(x, 2.5, -9.6), Vector3(x, 2.52, -8.75)]), 0.095, azul, false, true, 16)
	for x: float in [82.4, 90.0, 95.0, 100.4]:
		por("f02_valvula", Vector3(x, 2.52, -8.75), 0.0)
	por("f02_valvula", Vector3(90.0, 2.98, -8.75), 0.0)
	for x in range(82, 102, 3):
		caixa(Vector3(0.05, 0.9, 0.05), Vector3(x + 0.3, 2.75, -8.42), liso(Color("2e363a"), 0.5, 0.5), false)
	por("f02_quadro_pis", Vector3(x1, 0, -13.0), -PI * 0.5, Vector3.ONE, "caixa")
	som3d("maquina_gira", Vector3(85.4, 0.8, -10.0), -18.0, 13.0)
	# a canaleta e a poça
	_grelhas(Vector3(81.4, 0.004, -13.2), Vector3(100.4, 0.004, -13.2))
	agua(82.4, -12.6, 85.6, -11.2, 0.012, {"cor": Color(0.42, 0.50, 0.48), "funda": Color(0.10, 0.16, 0.16), "turva": 2.2, "onda": 0.06, "brilho": 0.0, "caustica": 0.1, "refracao": 0.012, "beirada": 0.0})
	# a mesa do registro
	modelo("metal_office_desk", Vector3(88.0, 0, -20.9), 0.0, {"alt": 0.76})
	caixa(Vector3(0.70, 0.035, 0.49), Vector3(88.0, 0.778, -20.82), liso(Color("4a3428"), 0.75), false)
	quadro("pis_registro.jpg", Vector3(88.0, 0.799, -20.82), 0.0, Vector2(0.66, 0.458), {"deitada": true})
	modelo("desk_lamp_arm_01", Vector3(88.85, 0.76, -21.1), PI * 0.8, {"alt": 0.45, "colide": ""})
	modelo("f02_cadeira_plast", Vector3(89.5, 0, -19.9), -PI * 0.75)
	placa("REGISTRO DA ÁGUA", Vector3(88.0, 2.05, z0 + 0.02), 0.0, 0.20, Color("26423c"), "Oswald")
	quadro("pis_escala.jpg", Vector3(90.8, 1.85, z0 + 0.03), 0.0, Vector2(0.78, 1.04))
	interagir(Vector3(88.0, 1.05, -20.25), Vector3(1.7, 0.9, 0.7), "REGISTRO DA ÁGUA — LER", _ler_registro)
	interagir(Vector3(90.8, 1.7, -21.45), Vector3(0.9, 1.2, 0.5), "ESCALA DE SERVIÇO — OLHAR", _ler_escala)
	modelo("steel_frame_shelves_01", Vector3(100.9, 0, -18.4), PI * 0.5, {"alt": 1.9})
	modelo("propane_tank", Vector3(98.6, 0, -20.9), 0.4, {"alt": 0.78})
	modelo("wooden_broom", Vector3(80.7, 0, -11.6), 0.2, {"alt": 1.25, "colide": ""})
	modelo("WetFloorSign_01", Vector3(84.4, 0, -13.9), 0.6, {"alt": 0.62, "colide": ""})
	for x: float in [85.0, 95.8]:
		modelo("caged_hanging_light", Vector3(x, 3.7, -15.6), 0.0, {"alt": 0.55, "colide": ""})
		cilindro(0.012, 0.8, Vector3(x, 4.6, -15.6), _m.preto, false)
		luz(Vector3(x, 3.6, -15.6), Color("ffdcae"), 3.2, 15.0, true)
	luz(Vector3(88.7, 1.35, -20.8), Color("ffd49a"), 0.9, 3.4)
	zona("c5", Vector3(91.0, 2.6, -15.0), Vector3(22.0, 6.0, 14.0), {"piso": "concrete", "eco": [0.36, 0.72, 0.06, 0.5], "amb": "amb_maquinas", "amb_db": -22.0})


func _ler_registro() -> void:
	main.tocar("papel", -14.0)
	await main.ler("Registro de troca da água", "Um caderno de capa dura, preso na mesa por um barbante. Cada linha é uma troca de água.\n\n“12/03/5871 — TROCA TOTAL. 1º tubo: 3. Depois: 1, 4, 2.”\n“04/09/5871 — TROCA TOTAL. 1º tubo: 3. Depois: 1, 4, 2.”\n“12/03/5872 — TROCA TOTAL. 1º tubo: 3. Depois: 1, 4, 2.”\n\nA mesma letra. A mesma ordem. A mesma palavra “total”. Sessenta páginas. Quarenta anos.\n\n“TROCA TOTAL. 1º tubo: 3. Depois: 1, 4, 2.”", [TX + "pis_registro.jpg"], {"papel": "papel_velho", "letra": "mao"})
	main.marcar("dica_tubo")
	main.anotar("registro_bomba", "Casa da bomba: 40 anos de troca de água, sempre na mesma letra e na mesma ordem — o primeiro tubo é o 3.")
	main.falas([["A letra é sempre a mesma há quarenta anos. Ninguém escreve igual por quarenta anos.", 3.0], ["A não ser que seja sempre a mesma mão. O Salva-vidas não troca de letra. Nem de mão.", 3.2], ["E toda troca começa pelo tubo 3. Depois 1, 4, 2.", 2.4]])
	_atualizar_objetivo()


func _ler_escala() -> void:
	main.tocar("papel", -14.0)
	main.legenda("Segunda, terça, quarta... domingo, feriado. O mesmo salva-vidas. Ninguém pediu para trocar de turno.", 4.4)
	main.anotar("escala_c5", "Casa da bomba: a escala de serviço tem oito dias e um nome só. “O salva-vidas”, até no feriado.")


# ================================================================= c6 · Quatro toboáguas
func _toboaguas() -> void:
	var x0 := -24.75
	var x1 := 24.75
	var z0 := 30.29
	var z1 := 69.75
	var h := 22.0
	_piso_furado(x0 - 0.5, z0 - 0.3, x1 + 0.5, z1 + 0.3, -16.0, 52.0, 16.0, 66.0, _m.chao)
	var pm := _par_agua(-0.10, 0.45, 6.0, {"desenho": 2, "cor2": CEU, "faixa": Vector4(1.1, 1.3, 7.6, 7.9)})
	var js := []
	for k in 5:
		js.append(_vao(-19.0 + k * 9.5, 5.6, 10.6, 8.6))
		_caixilho(-19.0 + k * 9.5, z0 - 0.12, 5.6, 8.6, 10.6, 4, 5)
	_sala(x0, z0, x1, z1, h + 0.1, pm, {"n": js, "esp": {"l": 0.5, "o": 0.5}, "l": [_vao(33.0, 2.4, 2.5, 0.0, "ret")], "o": [_vao(33.0, 2.4, 2.5, 0.0, "ret"), _vao(50.0, 2.2, 2.5, 0.0, "ret")]})
	_cantos(x0, z0, x1, z1, h, 1.6, _m.par_u)
	var fo := Fita02Azulejo.forro_olho(16.52, 13.18, 2.9, 0.9)
	var tf: Array[Transform3D] = []
	for a in 3:
		for b in 3:
			tf.append(Transform3D(Basis.IDENTITY, Vector3(-16.5 + a * 16.5, h, z0 + 6.577 + b * 13.153)))
	repetir(fo, tf, _m.par_u).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	# o muro das bocas, com os quatro furos de verdade
	var furos := []
	for k in 4:
		furos.append(_vao(3.7 + k * 4.2, 2.2, 2.2, 0.30, "olho"))
	_muro(Transform3D(Basis.IDENTITY, Vector3(-10.0, 0, 40.5)), 20.0, 3.75, 1.8, furos, _m.par_u, -10.0, 0.0)
	malha(Fita02Azulejo.capa(20.0, 0.9, 14), Transform3D(Basis.IDENTITY, Vector3(-10.0, 3.75, 40.5)), _m.par_u)
	for s: float in [-1.0, 1.0]:                                       # cabeceiras do muro
		caixa(Vector3(0.06, 3.75, 1.8), Vector3(s * 10.0, 1.875, 40.5), _m.par, false)
	for k in 4:
		var bx := -6.3 + k * 4.2
		var cor: Color = COR_TUBO[k]
		modelo("f02_tobo_boca", Vector3(bx, 1.40, 41.4), 0.0, {"bruto": true, "tinta": cor, "colide": ""})
		modelo("f02_tobo_%d" % (k + 1), Vector3(0, 0, 40.0), 0.0, {"bruto": true, "colide": ""})
		bloqueio(Vector3(2.1, 2.1, 0.3), Vector3(bx, 1.4, 40.4))
		# a fileira de sinais de cada tubo, e a pista de água até o tanque
		caixa(Vector3(2.05, 0.80, 0.10), Vector3(bx, 3.29, 41.45), pbr("concrete_wall_006", 1.0, Color("c8bb9c")), false)
		_entalhe(TX + "pis_tubo_%d.jpg" % (k + 1), TX + "pis_tubo_%d_n.png" % (k + 1), Transform3D(Basis.IDENTITY, Vector3(bx, 3.29, 41.504)), Vector2(1.90, 0.712), 1.2)
		var fm := Fita02Azulejo.mat({"peca": Vector2(0.05, 0.05), "junta": 0.003, "cor": cor.lerp(Color.WHITE, 0.28), "cor2": cor, "desenho": 3, "rejunte": Color("c8ccc4"), "molhado": 1.0, "varia": 0.10})
		caixa(Vector3(2.0, 0.012, 10.1), Vector3(bx, 0.006, 46.5), fm, false)
		var n := placa(str(k + 1), Vector3(bx, 0.02, 45.6), 0.0, 1.5, Color("f6f4ea"), "Oswald")
		n.rotation.x = -PI * 0.5
		interagir(Vector3(bx, 1.5, 42.5), Vector3(2.6, 2.3, 1.4), "TUBO %d — ENTRAR" % (k + 1), _entrar_tubo.bind(k + 1))
		_luzinha(Vector3(bx, 1.5, 42.9), cor.lerp(Color.WHITE, 0.6), 0.35, 4.0)
	modelo("f02_tobo_torre", Vector3(0, 0, 40.0), 0.0, {"bruto": true, "colide": ""})
	for sx: float in [-4.7, 4.7]:
		for z: float in [34.1, 37.3]:
			bloqueio(Vector3(0.5, 4.0, 0.5), Vector3(sx, 2.0, z))
	bloqueio(Vector3(9.4, 2.4, 0.2), Vector3(0, 1.2, 34.1))
	for q: Array in APOIOS:
		var f := CylinderShape3D.new()
		f.radius = 0.2
		f.height = 3.0
		solido(f, Transform3D(Basis.IDENTITY, Vector3(q[0], 1.5, q[1])))
	for k in 5:                                                        # a escada de marinheiro da torre
		por("f02_escada_ceu", Vector3(0.0, k * 3.0, 33.7), PI)
	quadro("pis_torre.jpg", Vector3(-7.6, 2.3, 34.0), 0.0, Vector2(1.7, 0.697))
	var est := liso(Color("6a7076"), 0.5, 0.5)                          # a placa tem chapa atrás e dois pés
	caixa(Vector3(1.74, 0.74, 0.02), Vector3(-7.6, 2.3, 33.988), est, false)
	for sx: float in [-0.78, 0.78]:
		caixa(Vector3(0.05, 2.62, 0.05), Vector3(-7.6 + sx, 1.31, 33.95), est, false)
	quadro("pis_torre.jpg", Vector3(0.0, 1.6, 33.95), PI, Vector2(1.7, 0.697))
	# o tanque de chegada
	_piscina(Vector3(0, 0, 59.0), 32.0, 14.0, 1.4, 1.0, 0.35, _m.bacia)
	_grelhas(Vector3(-15.0, 0.052, 51.72), Vector3(15.0, 0.052, 51.72))
	_agua_c6 = agua(-16.0, 52.0, 16.0, 66.0, -0.10, {"cor": Color(0.55, 0.93, 0.92), "funda": Color(0.03, 0.36, 0.46), "turva": 0.22, "onda": 0.45, "brilho": 0.03, "caustica": 1.05, "refracao": 0.05, "beirada": 0.15})
	por("f02_ralo_pis", Vector3(0, -1.398, 59.0), 0.0)
	for q: Array in [[-9.0, 56.4, 0.3], [2.6, 61.0, 1.2], [10.4, 57.2, 2.1]]:
		por_t("f02_boia_anel", Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], -0.14, q[1])))
	# a placa 3 inteira, de pé na parede leste
	caixa(Vector3(0.14, 3.0, 4.4), Vector3(x1 - 0.07, 2.35, 46.0), pbr("concrete_wall_006", 1.8, Color("cdbf9f")), false)
	_entalhe(PLACA3, TX + "pis_placa_3_n.png", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x1 - 0.145, 2.35, 46.0)), Vector2(3.95, 2.585), 1.2)
	interagir(Vector3(24.2, 1.6, 46.0), Vector3(0.9, 2.0, 4.4), "PLACA 3 — LER", _ler_placa3)
	modelo("f02_banco_ripa", Vector3(24.2, 0, 56.0), -PI * 0.5)
	modelo("f02_banco_ripa", Vector3(24.2, 0, 60.0), -PI * 0.5)
	modelo("f02_banco_ripa", Vector3(-24.2, 0, 60.0), PI * 0.5)
	modelo("lifebuoy", Vector3(-24.683, 1.7, 56.0), PI * 0.5, {"alt": 0.72, "colide": ""})
	for k in 9:
		por("f02_boia_anel", Vector3(22.6, 0.225 * (k % 5), 66.6 + (1.0 if k > 4 else 0.0)), k * 0.7)
	_luzinha(Vector3(-13.0, 9.0, 46.0), Color("f2f8f6"), 1.0, 26.0)
	_luzinha(Vector3(13.0, 9.0, 46.0), Color("f2f8f6"), 1.0, 26.0)
	_luzinha(Vector3(0.0, 4.6, 46.0), Color("fff2de"), 0.8, 14.0)
	sonda(Vector3(0, 7.0, 50.0), Vector3(49.4, 23.0, 39.4), 0.8)
	_porta_c6c = _porta(Vector3(-25.0, 0, 50.0), 2.2, {"nome": "PORTA DO RALO", "mat": liso(Color("4c7480"), 0.4, 0.45), "tranca": func() -> bool: return main.feito("grito"), "id": "porta_c6c", "aberta": main.marcado("porta_c6c"), "aviso": "Trancada por dentro da parede. Alguém emperrou um cano na trava: só abre quando a água fizer pressão. Quando o tanque esvaziar."})
	zona("c6", Vector3(0.0, 11.0, 50.0), Vector3(50.0, 23.0, 40.0), {"piso": "tile", "eco": [0.78, 0.40, 0.14, 0.9], "amb": "amb_piscinas", "amb_db": -18.0})


func _estado_c6(vazio: bool) -> void:
	if _agua_c6 != null and is_instance_valid(_agua_c6):
		_agua_c6.visible = not vazio


func _entrar_tubo(n: int) -> void:
	if main.trocando or not main.livre():
		return
	if main.feito("grito"):
		main.legenda("O tubo %d está seco. O grito já foi." % n, 3.0)
		return
	if n == 3:
		main.marcar("grito")
		main.tocar("acerto", -5.0)
		main.tocar("susto_1", -12.0, 0.7)
		main.tremer(0.7, 1.4)
		_salva_embora()
		_estado_c6(true)
		_estado_tanque(true)     # o grito esvazia os dois: sem isto a chave da raia 5 fica debaixo d'água
		main.anotar("grito", "Quatro toboáguas: o primeiro a gritar foi o tubo 3. O tanque esvaziou, e o dia foi embora junto.")
		var tw := create_tween()
		tw.tween_method(_luz_do_dia, 0.0, 1.0, 0.1 if main.pressa else 9.0)
		main.falas([["O tubo 3 engole e cospe. Lá dentro é escuro e quente.", 2.6], ["O grito que sobe não é palavra nem pedido. É o primeiro. O que chamou os outros três.", 3.4], ["A água do tanque desce, some pelo ralo... e a luz vai junto.", 3.2]])
		_atualizar_objetivo()
	else:
		main.tocar("erro", -8.0)
		main.tocar("susto_2", -14.0, 0.8)
		main.tremer(0.45, 0.6)
		main.falas([["O tubo %d cospe ar quente na minha cara. Depois grita." % n, 2.4], ["É grito de resposta, não de chamado. Esse não foi o primeiro.", 2.8], ["A água do tanque mexeu. Alguém ouviu.", 2.2]])
		_soltar_salva()


func _salva_embora() -> void:
	_t_solto = 0.0
	_agua_agita = 0.0
	if _salva != null:
		_salva.casa = CASA
		_salva.voltar_para_casa()


func _ler_placa3() -> void:
	main.tocar("papel", -14.0)
	await main.ler("Placa 3 — quatro fileiras", "Quatro fileiras de sinais, uma para cada tubo: são as mesmas que estão em cima das bocas.\n\nDo lado, quatro molduras, com dois sinais em cada uma. Moldura é nome.\n\nEu não vou ler o nome de ninguém em voz alta aqui dentro. Só preciso saber qual gritou primeiro.", [PLACA3], {"papel": "papel_velho", "letra": "mao"})
	main.anotar("placa3_c6", "Quatro toboáguas: cada boca tem a sua fileira de sinais em cima. Uma delas tem o sinal de “primeira”.")


# ================================================================= c8 · Fundo do ralo (E3)
func _ralo() -> void:
	var c := Vector3(-30.03, 0, 50.0)
	var h := 20.0
	var r := 4.75
	var tm := Fita02Azulejo.mat({"peca": Vector2(0.10, 0.10), "cor": Color("d5dfd8"), "cor2": Color("6f9ea2"), "rejunte": Color("7d8780"), "usa_uv": 1.0, "suja": 1.0, "desenho": 2, "faixa": Vector4(2.9, 3.1, 9.0, 9.2)})
	malha(Fita02Azulejo.tambor(r, h, [[0.0, 1.12, 2.5]]), Transform3D(Basis.IDENTITY, c), tm).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	for k in 16:                                                       # a colisão do poço redondo, em gomos (menos o da porta)
		var a := TAU * k / 16.0
		if k == 0:
			continue
		bloqueio(Vector3(0.3, h, 1.95), c + Vector3(cos(a) * (r + 0.13), h * 0.5, sin(a) * (r + 0.13)), Vector3(0, -a, 0))
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.40, 2.5, 0.10), Vector3(-25.42, 1.25, 50.0 + s * 1.15), _m.par)
		bloqueio(Vector3(0.4, 4.0, 1.0), Vector3(-25.46, 2.0, 50.0 + s * 1.62))
	caixa(Vector3(0.40, 0.12, 2.4), Vector3(-25.42, 2.55, 50.0), _m.par, false)
	piso(-25.6, 48.8, -24.7, 51.2, 0.001, _m.chao, 0.2)
	# piso com o ralo aberto no meio: o furo desce quatro metros
	var pf := _m.past_u as ShaderMaterial
	malha(Fita02Azulejo.forro_olho(9.9, 9.9, 2.0, 4.0), Transform3D(Basis(Vector3.RIGHT, PI), c), pf)
	for q: Array in [[-35.3, 44.7, -32.0, 55.3], [-28.0, 44.7, -24.9, 55.3], [-32.0, 44.7, -28.0, 48.0], [-32.0, 52.0, -28.0, 55.3]]:
		bloqueio(Vector3(q[2] - q[0], 0.4, q[3] - q[1]), Vector3((q[0] + q[2]) * 0.5, -0.2, (q[1] + q[3]) * 0.5))
	for s: float in [-2.1, 2.1]:
		bloqueio(Vector3(4.4, 4.0, 0.3), Vector3(-30.0, -2.0, 50.0 + s))
		bloqueio(Vector3(0.3, 4.0, 4.4), Vector3(-30.0 + s, -2.0, 50.0))
	piso(-32.2, 47.8, -27.8, 52.2, -4.0, _m.past, 0.3)
	por("f02_ralo_pis", Vector3(-30.03, -3.995, 50.0), 0.0, Vector3(1.6, 1.4, 1.6))
	escada_caracol(Vector3(-30.03, -4.0, 50.0), 1.85, 4.0, 1.1, liso(Color("b9c6c6"), 0.42, 0.25), 0.35, -TAU * 1.1)
	# corrimão em volta do buraco, com a boca ao sul
	var cor := liso(Color("8fa0a4"), 0.32, 0.8)
	var ang := []
	for k in 25:
		ang.append(PI * 0.5 + 0.30 + (TAU - 0.60) * k / 24.0)
	for y: float in [0.55, 1.05]:
		var pts := PackedVector3Array()
		for a: float in ang:
			pts.append(c + Vector3(cos(a) * 2.14, y, sin(a) * 2.14))
		tubo(pts, 0.026 if y > 1.0 else 0.016, cor, false, true, 10)
	for k in range(0, 25, 3):
		cilindro(0.022, 1.05, c + Vector3(cos(ang[k]) * 2.14, 0.525, sin(ang[k]) * 2.14), cor, false)
	for q: Array in [[Vector3(-32.10, 0, 48.0), Vector3(-32.10, 0, 52.0)], [Vector3(-32.0, 0, 47.9), Vector3(-28.0, 0, 47.9)], [Vector3(-27.94, 0, 48.0), Vector3(-27.94, 0, 52.0)], [Vector3(-32.1, 0, 52.1), Vector3(-31.0, 0, 52.1)], [Vector3(-29.0, 0, 52.1), Vector3(-27.9, 0, 52.1)]]:
		var v: Vector3 = q[1] - q[0]
		bloqueio(Vector3(maxf(v.x, 0.08), 1.05, maxf(v.z, 0.08)), (q[0] as Vector3) + v * 0.5 + Vector3(0, 0.525, 0), Vector3.ZERO, true)
	# lá em cima, a grelha do tanque; a água que sobrou cai em fios
	var barra := liso(Color("39474c"), 0.5, 0.5)
	for k in 13:
		var x := -4.32 + 0.72 * k
		caixa(Vector3(0.13, 0.34, 2.0 * sqrt(r * r - x * x)), c + Vector3(x, h - 0.4, 0), barra, false)
	for z: float in [-2.4, 0.0, 2.4]:
		caixa(Vector3(2.0 * sqrt(r * r - z * z), 0.22, 0.16), c + Vector3(0, h - 0.42, z), barra, false)
	malha(_plano(Vector2(9.6, 9.6)), Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c + Vector3(0, h + 0.4, 0)), liso(Color("9fc6d0"), 0.9, 0.0, 1.6)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sp := foco(c + Vector3(0.4, h - 1.0, -0.6), c + Vector3(0, 0, 0.6), Color("c4e4ec"), 5.0, 26.0, 17.0, true)
	sp.set_meta("base", 5.0)
	facho(c + Vector3(0.4, h - 1.0, -0.6), c + Vector3(0, -1.0, 0.6), 2.2, 3.4, Color("bfe0e8"), 0.10)
	for q: Array in [[-1.2, 0.4, 0.05], [0.9, -0.9, 0.04], [0.2, 1.3, 0.03]]:
		var p := _som_queda(c + Vector3(q[0], h - 1.0, q[1]), q[2], 23.0, 60)
		(p.draw_pass_1 as QuadMesh).size = Vector2(0.012, 0.7)
	som3d("agua_lago", c + Vector3(0, -2.0, 0), -12.0, 14.0)
	for q: Array in [[2.2, 6.4, 0.62], [4.1, 11.6, 0.85], [5.3, 4.2, 0.42]]:      # bocas de cano na parede
		var a := float(q[0])
		var d := Vector3(cos(a), 0, sin(a))
		cilindro(q[2], 0.7, c + d * (r - 0.15) + Vector3(0, q[1], 0), liso(Color("5c7278"), 0.45, 0.4), false, Vector3(0, -a, PI * 0.5))
		cilindro(float(q[2]) * 0.86, 0.72, c + d * (r - 0.17) + Vector3(0, q[1], 0), _m.preto, false, Vector3(0, -a, PI * 0.5))
	agua(-32.0, 48.0, -28.0, 52.0, -3.90, {"cor": Color(0.40, 0.62, 0.62), "funda": Color(0.04, 0.14, 0.18), "turva": 1.6, "onda": 0.25, "brilho": 0.0, "caustica": 0.5, "refracao": 0.02, "beirada": 0.0})
	passagem("E3", Vector3(-30.0, 0.95, 52.2), Vector3(1.9, 1.8, 0.6), "CARACOL DO RALO — DESCER", Vector3(-29.4, MEIO, 53.6), -0.9, Vector3(-30.03, 2.2, 45.30), 0.0)
	luz(Vector3(-30.0, 2.6, 53.0), Color("e8f4f0"), 1.2, 8.0, true)
	luz(Vector3(-28.6, -0.9, 50.9), Color("a8e8ea"), 1.6, 6.0)
	luz(Vector3(-31.4, -2.6, 49.2), Color("8fdce0"), 1.6, 6.0)
	zona("c8", Vector3(-30.0, 7.9, 50.0), Vector3(10.0, 24.4, 10.0), {"piso": "tile", "eco": [0.85, 0.35, 0.24, 0.94], "amb": "amb_piscinas", "amb_db": -18.0})


# ================================================================= c9 · Piscina infantil (E9)
func _infantil() -> void:
	var x0 := 42.24
	var x1 := 67.76
	var z0 := 8.24
	var z1 := 29.77
	var h := 5.6
	var olho := Vector2(48.6, 17.6)                                    # daqui o sol cai em cima da flor
	_piso_furado(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, 46.0, 10.0, 62.0, 22.0, _m.chao)
	var par := _par_agua(-0.10, 0.5, 3.0, {"desenho": 2, "cor2": Color("f2cf58"), "faixa": Vector4(0.0, 0.6, -99.0, -99.0)})
	_sala(x0, z0, x1, z1, h + 0.1, par, {"o": [_vao(17.5, 2.4, 2.8)]})
	malha(Fita02Azulejo.forro_olho(x1 - x0, z1 - z0, 3.0, 0.7, olho - Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5)), Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, h, (z0 + z1) * 0.5)), _par_agua(-0.10, 0.55, 8.0)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	_cantos(x0, z0, x1, z1, h, 0.9, _m.par_u)
	_piscina(Vector3(54.0, 0, 16.0), 16.0, 12.0, 0.5, 3.6, 0.3, Fita02Azulejo.mat({"peca": Vector2(0.10, 0.10), "cor": Color("9fe0e2"), "cor2": Color("f4dd86"), "desenho": 1, "rejunte": Color("d2dcd6"), "usa_uv": 1.0, "varia": 0.08}))
	_agua_c9 = agua(46.0, 10.0, 62.0, 22.0, -0.08, {"cor": Color(0.66, 0.95, 0.95), "funda": Color(0.10, 0.45, 0.55), "turva": 0.45, "onda": 0.16, "brilho": 0.02, "caustica": 1.1, "refracao": 0.03, "beirada": 0.15})
	# o mosaico dos cinco patos na parede sul
	var mm := Fita02Azulejo.mat({"peca": Vector2(0.05, 0.05), "junta": 0.003, "rejunte": Color("d8dcd2"), "varia": 0.03, "mosaico": load(TX + "pis_mosaico_patos.png"), "mosaico_n": Vector2(520, 60)})
	malha(_plano(Vector2(25.5, 2.94)), Transform3D(Basis(Vector3.UP, PI), Vector3(55.0, 2.35, z1 - 0.02)), mm)
	# cogumelo que chove, elefante escorregador, patos
	modelo("f02_cogumelo", Vector3(57.6, -0.5, 13.4), 0.0, {"bruto": true, "colide": ""})
	var ch := particulas("garoa", Vector3(57.6, 1.04, 13.4), Vector3(2.5, 0.02, 2.5), 420)
	var pm := ch.process_material as ParticleProcessMaterial
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pm.emission_ring_axis = Vector3.UP
	pm.emission_ring_radius = 1.32
	pm.emission_ring_inner_radius = 1.28
	pm.emission_ring_height = 0.02
	pm.initial_velocity_min = 4.0
	pm.initial_velocity_max = 5.0
	ch.lifetime = 0.25
	(ch.draw_pass_1 as QuadMesh).size = Vector2(0.007, 0.13)
	som3d("agua_lago", Vector3(57.6, 0.6, 13.4), -11.0, 16.0)
	modelo("f02_elefante", Vector3(65.3, 0, 14.6), -PI * 0.5, {"bruto": true, "colide": ""})
	bloqueio(Vector3(3.6, 2.2, 1.7), Vector3(65.7, 1.1, 14.6))
	for q: Array in [[49.4, 13.4, 0.8], [50.0, 12.8, 1.0], [50.6, 13.6, 0.7], [49.9, 14.3, 1.2], [59.0, 19.4, 3.6]]:
		modelo("rubber_duck_toy", Vector3(q[0], -0.09, q[1]), q[2], {"alt": 0.22, "colide": ""})
	modelo("f02_boia_anel", Vector3(55.0, -0.16, 19.6), 0.3, {"colide": ""})
	# o céu desta sala é de papelão, com pé e contrapeso: sobrou do Pátio
	for q: Array in [["f02_cen_nuvem_1", 48.6, 8.75, 0.10, 2.3], ["f02_cen_nuvem_2", 59.6, 8.80, -0.12, 2.6], ["f02_cen_nuvem_1", 66.9, 21.6, -PI * 0.5 + 0.1, 2.5], ["f02_cen_sol", 43.0, 11.8, PI * 0.5, 3.3]]:
		modelo(q[0], Vector3(q[1], 0, q[2]), q[3], {"alt": q[4], "colide": "caixa"})
	# a flor debruçada sobre a própria imagem, no único raio de sol da sala
	_flor_no = Node3D.new()
	_flor_no.name = "FlorDebrucada"
	add_child(_flor_no)
	var vaso := modelo("f02_muda_1", Vector3(51.0, 0.05, 22.24), 0.0, {"alt": 0.66, "colide": ""})
	vaso.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-24.0)) * Basis(Vector3.UP, PI), Vector3(51.0, 0.075, 22.26))
	vaso.reparent(_flor_no, false)
	por_t("f02_seixo", Transform3D(Basis(Vector3.UP, 0.6).scaled(Vector3.ONE * 0.9), Vector3(51.0, 0.05, 22.42)))
	pegar("muda_1", Vector3(51.0, 0.7, 22.5), Vector3(1.4, 1.5, 1.2), _flor_no, _pegou_muda)
	# o orelhão mudo e o cabo azul com Z
	modelo("f02_orelhao", Vector3(58.0, 0, 25.05), PI, {"colide": "caixa"})
	_cabo_no = Node3D.new()
	_cabo_no.name = "CaboAzul"
	add_child(_cabo_no)
	tubo(PackedVector3Array([Vector3(58.05, 0.95, 24.98), Vector3(58.22, 0.55, 24.86), Vector3(58.12, 0.06, 24.5), Vector3(57.7, 0.03, 24.2), Vector3(57.3, 0.03, 24.3), Vector3(57.1, 0.03, 24.1)]), 0.018, liso(Color("2a6ab0"), 0.4), false, true, 10).reparent(_cabo_no, false)
	var zp := placa("Z", Vector3(57.3, 0.05, 24.3), 0.0, 0.14, Color("4a8ad8"))
	zp.rotation.x = -PI * 0.5
	zp.reparent(_cabo_no, false)
	_pegacabo = pegar("cabo_z", Vector3(57.5, 0.5, 24.2), Vector3(1.3, 0.9, 1.1), _cabo_no, _pegou_cabo)
	if _pegacabo != null:
		Fita02Andar.prompt(_pegacabo, "", false)
	interagir(Vector3(58.0, 1.35, 24.72), Vector3(1.0, 1.1, 0.35), "ORELHÃO MUDO — ESCUTAR", _orelhao_mudo)
	# cama elástica e a corda de lençóis do hotel (E9)
	var tp := Vector3(63.6, 0, 26.2)
	var az := liso(Color("2f78c0"), 0.35, 0.3)
	var aro := PackedVector3Array()
	for k in 33:
		aro.append(tp + Vector3(cos(TAU * k / 32.0) * 1.35, 0.55, sin(TAU * k / 32.0) * 1.35))
	tubo(aro, 0.055, az, false, false, 10)
	cilindro(1.20, 0.02, tp + Vector3(0, 0.55, 0), liso(Color("22262a"), 0.75), false)
	for k in 32:
		var a := TAU * k / 32.0
		caixa(Vector3(0.16, 0.012, 0.018), tp + Vector3(cos(a) * 1.27, 0.55, sin(a) * 1.27), _m.cromo, false, Vector3(0, -a, 0))
	for k in 6:
		var a := TAU * k / 6.0 + 0.3
		tubo(PackedVector3Array([tp + Vector3(cos(a) * 1.35, 0.55, sin(a) * 1.35), tp + Vector3(cos(a) * 1.38, 0.0, sin(a) * 1.38)]), 0.035, az, false, false, 9)
	var ca := CylinderShape3D.new()                  # ninguém atravessa a cama elástica andando
	ca.radius = 1.38
	ca.height = 0.60
	solido(ca, Transform3D(Basis.IDENTITY, tp + Vector3(0, 0.30, 0)))
	var cl := modelo("f02_corda_lencol", tp + Vector3(0, 0.62, 0), 0.0, {"alt": h - 0.62, "colide": ""})
	cl.name = "CordaDeLencois"
	caixa(Vector3(0.9, 0.02, 0.9), tp + Vector3(0, h - 0.01, 0), _m.preto, false)
	passagem("E9", Vector3(tp.x, 1.5, tp.z), Vector3(1.5, 1.9, 1.5), "CORDA DE LENÇÓIS — SUBIR", Vector3(60.9, MEIO, 26.2), PI * 0.5, Vector3(x1 - 0.02, 1.9, 24.4), -PI * 0.5)
	modelo("f02_banco_ripa", Vector3(47.2, 0, 29.2), PI)
	modelo("f02_banco_ripa", Vector3(54.4, 0, 29.2), PI)
	quadro("pis_aulas.jpg", Vector3(x0 + 0.03, 1.8, 21.6), PI * 0.5, Vector2(0.93, 1.24))
	sonda(Vector3(55.0, 1.6, 19.0), Vector3(25.4, 5.6, 21.4), 0.85)
	_luzinha(Vector3(60.0, 4.4, 20.0), Color("fff4e0"), 0.9, 15.0)
	_luzinha(Vector3(47.0, 3.6, 24.0), Color("fff0d6"), 0.6, 9.0)
	zona("c9", Vector3(55.0, 2.8, 19.0), Vector3(26.0, 6.4, 22.0), {"piso": "tile", "eco": [0.5, 0.55, 0.14, 0.8], "amb": "amb_piscinas", "amb_db": -26.0})


func _pegou_muda() -> void:
	main.falas([["A muda. Amarela, com nariz.", 2.2], ["Passou a vida debruçada na água, olhando pra própria cara. Te entendo, amiga.", 3.2]])


func _pegou_cabo() -> void:
	_atualizar_objetivo()
	main.anotar("cabo_z_c9", "Piscina infantil: o orelhão mudo não dá tom, mas dentro dele tem um cabo azul marcado com um Z.")
	main.falas([["Cabo azul, com um Z gravado a caneta.", 2.4], ["Do orelhão da piscina das crianças. Alguém abriu esse telefone antes de mim.", 3.0]])


func _orelhao_mudo() -> void:
	main.tocar("orelhao_gancho", -12.0, 0.8)
	if not main.tem("ramal"):
		await main.ler("Orelhão mudo", "O fone está no gancho. Eu encosto no ouvido: nada.\n\nNem tom de discar. Nem chiado. Nem aquela vozinha que sempre vem.\n\nÉ a primeira vez, desde que eu entrei aqui, que a voz não vem.", [], {"papel": "papel_branco"})
		main.anotar("orelhao_c9", "Piscina infantil: orelhão mudo. A primeira vez que a voz não veio.")
	else:
		await main.ler("Orelhão mudo", "O fone está no gancho. Nada: nem tom, nem chiado, nem voz.\n\nAbro a lista de ramais. Última linha: “100 — ORELHÃO, PISCINAS”. É este aqui.\n\nO disco vai de 1 a 9: o zero foi arrancado. Ninguém nunca ligou para cá. Mas a tampa de baixo está solta, presa com fita: dentro, um cabo azul marcado com um Z.", [], {"papel": "papel_branco"})
		main.anotar("orelhao_c9", "Piscina infantil: orelhão mudo, ramal 100. A primeira vez que a voz não veio. A tampa escondia um cabo azul com Z.")
		main.legenda("Tem um cabo azul aqui dentro. E a tampa está solta.", 3.4)
	_sincronizar()


func _sincronizar() -> void:
	if _pegacabo != null and is_instance_valid(_pegacabo):
		Fita02Andar.prompt(_pegacabo, "CABO AZUL — PEGAR", main.tem("ramal") and not main.tem("cabo_z"))


func _cabo_liberado() -> bool:
	return _pegacabo != null and is_instance_valid(_pegacabo) and (_pegacabo.collision_layer & 4) != 0


# ================================================================= c10 · Tanque olímpico
func _tanque() -> void:
	var x0 := -30.75
	var x1 := 30.75
	var z0 := -75.75
	var z1 := -44.29
	var mola := 10.0
	_piso_furado(x0 - 0.3, z0 - 0.3, x1 + 0.3, z1 + 0.3, -25.0, -69.0, 25.0, -49.0, _m.chao)
	var pm := _par_agua(-0.10, 0.5, 5.0, {"desenho": 2, "cor2": CEU, "faixa": Vector4(1.1, 1.3, -99.0, -99.0), "varia": 0.046})
	var pt := _par_agua(-0.10, 0.4, 8.0, {"varia": 0.046})
	_m.tanque = [pm, pt]
	var js := []
	for k in 5:
		js.append(_vao(-24.0 + k * 12.0, 8.2, 8.0, 1.35))
		_caixilho(-24.0 + k * 12.0, z0 - 0.12, 8.2, 1.35, 8.0, 6, 3)
	_sala(x0, z0, x1, z1, mola + 0.1, pm, {"n": js, "s": [_vao(-6.0, 3.0, 3.2)]})
	_nave(x0, z0, x1, z1, mola, 4.3, pt, [-18.0, -6.0, 6.0, 18.0], 0.9, 0.34, [[-6.0, 1.0]])
	_piscina(Vector3(0, 0, -59.0), 50.0, 20.0, 2.0, 0.7, 0.35, _m.bacia, true, {"o": [-59.0, -56.0]})
	escada_reta(Vector3(-21.8, -2.0, -57.5), PI * 0.5, 3.0, 2.0, 3.2, _m.par, _m.par)
	_grelhas(Vector3(-24.0, 0.052, -69.28), Vector3(24.0, 0.052, -69.28))
	_grelhas(Vector3(-24.0, 0.052, -48.72), Vector3(24.0, 0.052, -48.72))
	_agua_tanque = agua(-25.0, -69.0, 25.0, -49.0, -0.10, {"cor": Color(0.55, 0.93, 0.92), "funda": Color(0.03, 0.36, 0.46), "turva": 0.14, "onda": 0.32, "brilho": 0.03, "caustica": 1.05, "refracao": 0.05, "beirada": 0.15})
	for k in 8:                                                        # raia 1 é a do lado da cadeira
		var zc := -50.25 - k * 2.5
		caixa(Vector3(46.0, 0.006, 0.25), Vector3(0, -1.996, zc), _m.raia, false)
		for s: float in [-23.0, 23.0]:
			caixa(Vector3(0.25, 0.006, 1.0), Vector3(s, -1.995, zc), _m.raia, false)
		por("f02_bloco_partida", Vector3(25.72, 0.05, zc), -PI * 0.5, Vector3.ONE, "caixa")
		placa(str(k + 1), Vector3(25.395, 0.255, zc), -PI * 0.5, 0.20, Color("1c3f78"), "Oswald")
		var n := placa(str(k + 1), Vector3(23.6, -1.985, zc), -PI * 0.5, 0.9, Color("1c3f78"), "Oswald")
		n.rotation = Vector3(-PI * 0.5, -PI * 0.5, 0)
	_raias.append(_fio_de_raias(-25.0, 25.0, -66.5, 2.5, 7, -0.07))
	por("f02_ralo_pis", Vector3(0, -1.996, -68.0), 0.0)
	for q: Array in [[Vector3(25.0, 0.05, -66.4), -PI * 0.5], [Vector3(-25.0, 0.05, -66.4), PI * 0.5], [Vector3(25.0, 0.05, -51.6), -PI * 0.5]]:
		modelo("f02_escada_pisc", q[0], q[1], {"bruto": true, "colide": ""})
	# bandeirinhas de costas
	var verm: Array[Transform3D] = []
	var bran: Array[Transform3D] = []
	for xb: float in [-20.0, 20.0]:
		fio(Vector3(xb, 2.9, -69.4), Vector3(xb, 2.9, -48.6), 0.12, 0.010, _m.branco)
		for z: float in [-69.4, -48.6]:
			cilindro(0.035, 2.9, Vector3(xb, 1.45, z), _m.cromo, false)
		for k in 40:
			var u := (k + 0.5) / 40.0
			(verm if k % 2 == 0 else bran).append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(xb, 2.9 - 0.12 * 4.0 * u * (1.0 - u), -69.4 + 20.8 * u)))
	repetir(_bandeira(), verm, liso_duplo(Color("d23c32"), 0.6))
	repetir(_bandeira(), bran, liso_duplo(Color("2c62a4"), 0.6))
	# o mosaico das raias, sobre a porta
	var mm := Fita02Azulejo.mat({"peca": Vector2(0.10, 0.10), "rejunte": Color("d8dcd2"), "varia": 0.03, "mosaico": load(TX + "pis_mosaico_raias.png"), "mosaico_n": Vector2(600, 32)})
	malha(_plano(Vector2(60.0, 3.2)), Transform3D(Basis(Vector3.UP, PI), Vector3(0, 6.2, z1 - 0.02)), mm)
	# a cadeira do Salva-vidas no deque sul, de frente para a água
	modelo("f02_cadeira_salva", CADEIRA, PI, {"bruto": true, "colide": ""})
	bloqueio(Vector3(1.4, 2.6, 1.4), CADEIRA + Vector3(0, 1.3, 0))
	_boia = modelo("lifebuoy", CADEIRA + Vector3(-0.66, 1.55, -0.45), PI, {"alt": 0.66, "colide": ""})
	_sentado = Node3D.new()
	add_child(_sentado)
	var pc := Fita02Andar.cena("cri_salvavidas")
	if pc != null:
		var n := pc.instantiate() as Node3D
		_sentado.add_child(n)
		_sentado.position = CADEIRA + Vector3(0, 2.13, 0.06)
		_sentado.rotation.y = PI
		var an := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if an != null and an.has_animation("sentado"):
			an.get_animation("sentado").loop_mode = Animation.LOOP_LINEAR
			an.play("sentado")
	caixa(Vector3(0.52, 0.07, 0.40), CADEIRA + Vector3(0.02, 2.65, 0.02), pbr("rough_linen", 0.5, Color("4f86a8")), false, Vector3(0, 0.12, 0), "luz_vazio")
	por("f02_apito", CADEIRA + Vector3(0.10, 2.70, -0.04), 0.6, Vector3.ONE * 1.6)
	# a chave da raia 5, no fundo (só com o tanque vazio)
	_chave_no = Node3D.new()
	_chave_no.name = "ChaveRaia5"
	add_child(_chave_no)
	var ck := modelo("f02_chave_raia", Vector3.ZERO, 0.0, {"esc": 1.9, "colide": ""})      # deitada no ladrilho claro, ao lado da faixa: em cima dela sumia
	ck.transform = Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(8.1, -1.965, -59.62))
	ck.reparent(_chave_no, false)
	luz(Vector3(8.0, -1.40, -59.35), Color("d2e2e6"), 0.50, 1.9).reparent(_chave_no, false)      # o que resta do luar no tanque cai aqui
	pegar("chave_raia", Vector3(8.1, -1.5, -59.80), Vector3(0.9, 1.3, 1.3), _chave_no, _pegou_chave)
	# lá fora, pela janela do meio: o sol é de papelão, e quem o acende é um refletor de estúdio (continua aceso no escuro)
	modelo("f02_cen_sol", Vector3(1.5, 0.2, -79.4), 0.0, {"alt": 6.6, "colide": "", "sombra": false})
	var rf := modelo("f02_refletor", Vector3(-2.3, 6.0, -77.6), deg_to_rad(118.0), {"esc": 3.0, "colide": "", "sombra": false})
	rf.rotation.x = 0.35
	fio(Vector3(-2.3, 6.6, -77.6), Vector3(-2.3, 15.0, -77.6), 0.0, 0.014, _m.preto)
	foco(Vector3(-1.6, 5.8, -77.3), Vector3(1.5, 4.4, -79.4), Color("ffe2a0"), 22.0, 9.0, 52.0, false).light_specular = 0.0
	quadro("pis_regras.jpg", Vector3(-2.6, 1.8, z1 - 0.03), PI, Vector2(1.05, 1.394))
	por("f02_relogio_pis", Vector3(x0, 3.4, -52.0), PI * 0.5, Vector3.ONE * 1.5)
	letras("PGPM", Vector3(x1 - 0.10, 6.6, -59.0), -PI * 0.5, 2.2, liso(Color("2c62a4"), 0.35), 0.10)
	for x: float in [-17.0, -13.6, 14.0, 17.4, 20.8]:
		modelo("f02_banco_ripa", Vector3(x, 0, -44.8), PI)
	modelo("f02_carretel", Vector3(28.8, 0, -73.6), 0.2)
	modelo("f02_carretel", Vector3(28.8, 0, -71.6), 0.1)
	modelo("WetFloorSign_01", Vector3(12.0, 0, -47.4), -0.4, {"alt": 0.62, "colide": ""})
	modelo("lifebuoy", Vector3(x0 + 0.10, 1.7, -62.0), PI * 0.5, {"alt": 0.72, "colide": ""})
	_luzinha(Vector3(-16.0, 6.4, -56.0), Color("f0f8f6"), 0.9, 24.0)
	_luzinha(Vector3(16.0, 6.4, -56.0), Color("f0f8f6"), 0.9, 24.0)
	_luzinha(Vector3(6.0, 5.6, -50.0), Color("fff4e2"), 0.6, 9.0)
	sonda(Vector3(0, 3.0, -60.0), Vector3(61.4, 16.0, 31.4), 0.8)
	alvo_foto("foto_piscinas", Vector3(6.0, 3.15, -46.15), 26.0, func() -> bool: return main.feito("grito"), _foto_piscinas_feita, true)
	zona("c10", Vector3(0.0, 5.85, -60.0), Vector3(62.0, 18.0, 31.8), {"piso": "tile", "eco": [0.80, 0.40, 0.22, 0.9], "amb": "amb_piscinas", "amb_db": -18.0})


func _bandeira() -> ArrayMesh:
	var a := Fita02Azulejo.new()
	a.quad(Vector3(-0.11, 0, 0), Vector3(0.11, 0, 0), Vector3(0.012, -0.30, 0.02), Vector3(-0.012, -0.30, 0.02), Vector3.BACK, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN)
	return a.fecha()


func _foto_piscinas_feita() -> void:
	main.legenda("A cadeira do Salva-vidas, vazia, no alto. A boia ainda gira devagar, como se alguém tivesse acabado de levantar.", 5.0)
	_atualizar_objetivo()


func _pegou_chave() -> void:
	main.falas([["Uma chave de guarda-volumes com uma boia vermelha amarrada.", 2.8], ["Tava no fundo da raia 5. A boinha era pra não afundar. Afundou.", 3.2]])
	_atualizar_objetivo()


func _estado_tanque(vazio: bool) -> void:
	if _agua_tanque != null and is_instance_valid(_agua_tanque):
		_agua_tanque.visible = not vazio
	if _raias.size() > 1:
		_raias[1].position.y = -1.86 if vazio else 0.0                 # sem água, as raias deitam no fundo
	for t: Node in _travas:
		if is_instance_valid(t) and t is CollisionShape3D:
			(t as CollisionShape3D).set_deferred("disabled", vazio)
	for k: ShaderMaterial in _m.tanque:
		k.set_shader_parameter("luz_agua", 0.0 if vazio else 1.0)
	lote("luz_vazio", vazio)
	if _sentado != null:
		_sentado.visible = not vazio
	if _nadador != null:
		_nadador.visible = not vazio and not main.marcado("placa2")
	if _chave_no != null and is_instance_valid(_chave_no):
		_chave_no.visible = vazio and not main.feito("chave_raia")


# ================================================================= ambiente, estado e objetivo
func ambiente(env: Environment) -> void:
	sem_gi = 0.47
	env.ambient_light_color = Color(0.86, 0.93, 0.94)
	env.ambient_light_energy = 0.40
	env.tonemap_exposure = 0.92
	env.glow_intensity = 0.42
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.05
	env.ssao_enabled = true
	env.ssr_enabled = true
	env.ssr_max_steps = 64
	env.ssr_fade_in = 0.10
	env.ssr_fade_out = 1.8
	env.ssr_depth_tolerance = 0.3
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0065
	env.volumetric_fog_albedo = Color(0.92, 0.98, 1.0)
	env.volumetric_fog_anisotropy = 0.35
	env.volumetric_fog_length = 70.0
	env.volumetric_fog_ambient_inject = 0.05
	env.sdfgi_enabled = true
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = 0.3
	env.sdfgi_energy = 1.7
	env.sdfgi_bounce_feedback = 0.5


func ao_entrar() -> void:
	main.vinheta(0.40)
	if not main.marcou.is_connected(_ao_mudar):
		main.marcou.connect(_ao_mudar)
	if not main.entrou_na_sala.is_connected(_ao_sala):
		main.entrou_na_sala.connect(_ao_sala)
	_luz_do_dia(1.0 if main.feito("grito") else 0.0)
	_corda_no.visible = main.marcado("corda_c3")
	_estado_tanque(main.feito("grito"))
	_estado_c6(main.feito("grito"))
	_sincronizar()
	_atualizar_objetivo()


func ao_renascer() -> void:
	_salva_embora()


func _ao_mudar(id: String) -> void:
	if id == "placa2" and _nadador != null:
		_nadador.visible = false
	_atualizar_objetivo()


func _ao_sala(id: String) -> void:
	if id == "c2" and not main.marcado("fio_agua_c2"):
		main.marcar("fio_agua_c2")
		main.falas([["Metade do labirinto está debaixo d'água. Azulejo claro, água parada.", 3.0], ["Se eu pisar, a água mexe. E tem alguém aqui que escuta água mexendo.", 3.2]])
		main.dica([Game.key_label("crouch", "CTRL"), "andar devagar (sem onda)", Game.key_label("sprint", "SHIFT"), "correr (onda grande)"], 7.0)
	elif id == "c1" and not main.marcado("fio_pao_c1"):
		main.marcar("fio_pao_c1")
		main.legenda("Cheiro de pão num vestiário. Vestiário de piscina não cheira a pão.", 4.5)
		main.anotar("cheiro_pao_c1", "Chuveiros: azulejo claro, água morna e cheiro de pão, como se alguém tivesse assado ali.")
	elif id == "c10" and not main.marcado("fio_tanque_c10"):
		main.marcar("fio_tanque_c10")
		if main.feito("grito"):
			main.legenda("O tanque vazio. A cadeira do Salva-vidas vazia, lá em cima.", 4.0)
		else:
			main.legenda("Cinquenta metros de raia. E tem alguém sentado na cadeira, olhando a água.", 4.2)
	elif id == "c6" and not main.marcado("fio_tubos_c6"):
		main.marcar("fio_tubos_c6")
		main.legenda("Quatro toboáguas descendo de uma torre. E os quatro estão calados. Por enquanto.", 4.0)
	elif id == "c4" and not main.feito("placa2") and not main.marcado("fio_vulto_c4"):
		main.marcar("fio_vulto_c4")
		main.legenda("Tem uma sombra nadando em volta das pedras. Não tem ninguém na superfície fazendo ela.", 4.4)


func _atualizar_objetivo() -> void:
	if main == null or main.trocando:
		return
	var t := ""
	if not main.feito("placa1") and not main.feito("corda"):
		t = "A piscina das frases é funda e não tem escada. Buscar a corda no varal da Vila: escada retrátil dos chuveiros (E2)."
	elif not main.feito("placa1"):
		t = "Piscina das frases, a oeste do labirinto alagado: descer na corda e entender como se leem os sinais do fundo."
	elif not main.feito("placa2"):
		t = "Piscina cheia, a leste do labirinto: as traduções estão no fundo. Descobrir qual sinal quer dizer “primeira”."
	elif not main.feito("grito"):
		t = "Quatro toboáguas, ao sul: entrar no tubo que tem o sinal de “primeira” em cima. (A casa da bomba guarda um registro.)"
	elif not main.feito("foto_piscinas"):
		t = "Tanque olímpico, ao norte dos chuveiros: a cadeira do Salva-vidas está vazia. Fotografar."
	elif not main.feito("chave_raia"):
		t = "O tanque olímpico secou. Tem uma chave no fundo, na raia 5."
	elif main.tem("ramal") and not main.tem("cabo_z"):
		t = "Piscina infantil: o orelhão mudo é o ramal 100. O último cabo está nele."
	elif main.tem("cabo_z") and not main.marcado("rota_xyz"):
		t = "Voltar ao hotel pela corda de lençóis, em cima da cama elástica."
	else:
		t = "Fundo do ralo, a oeste dos toboáguas: descer o caracol (E3)."
	main.objetivo(t)


func _process(delta: float) -> void:
	_t += delta
	if _nadador != null and _nadador.visible:
		var a := _t * 0.20
		var p := Vector3(57.5 + cos(a) * 13.5, -1.55 - 0.25 * sin(a * 2.0), -13.0 + sin(a) * 7.6)
		_nadador.look_at_from_position(p, p - Vector3(-sin(a) * 13.5, 0, cos(a) * 7.6), Vector3.UP)
	if _boia != null and is_instance_valid(_boia) and _sentado != null and not _sentado.visible:
		_boia.rotation.y = PI + 0.55 * sin(_t * 0.9)
	if main == null or main.player == null or main.trocando:
		return
	var j: PlayerCharacter = main.player
	if _vulto != null and _vulto.visible and j.global_position.distance_to(Vector3(10.4, 0, -34.0)) < 2.7:
		_vulto.visible = false
		main.tocar("passo_molhado_2", -10.0, 0.8)
	if _t_solto > 0.0 and main.livre():
		_t_solto -= delta
		if _t_solto <= 0.0:
			if _salva.sendo_vista():
				_t_solto = 1.5
			else:
				_salva_embora()
	var vel := Vector2(j.velocity.x, j.velocity.z).length()
	if main.livre() and _em_agua(j.global_position):
		if vel > 2.7:
			_agua_agita = minf(1.5, _agua_agita + delta * 0.95)
			_agua_eco = j.global_position
			_onda_em(j.global_position, clampf(vel * 0.32, 0.4, 1.5), delta, 0.4)
		elif vel > 1.25:
			_agua_agita = minf(1.5, _agua_agita + delta * 0.22)
			_agua_eco = j.global_position
			_onda_em(j.global_position, 0.55, delta, 0.78)
		else:
			_agua_agita = maxf(0.0, _agua_agita - delta * 0.32)
	else:
		_agua_agita = maxf(0.0, _agua_agita - delta * (0.10 if _t_solto > 0.0 else 0.4))


func _onda_em(p: Vector3, forca: float, delta: float, espera: float) -> void:
	_t_onda -= delta
	if _t_onda <= 0.0:
		_t_onda = espera
		onda_em(Vector3(p.x, LAMINA, p.z), forca)


# ================================================================= vistas (revisão visual)
func _vista_cheio() -> void:
	_estado_tanque(false)


func _vista_vazio() -> void:
	main.marcar("grito")
	_estado_tanque(true)
	_estado_c6(true)
	_luz_do_dia(1.0)


func _vista_glifos() -> void:
	main.robo = false
	main.marcar("placa1")
	main.marcar("placa2_lida")
	_ler_placa2()


func vistas() -> Array:
	return [
		["c1_chegada", Vector3(8.5, MEIO, -39.7), 100.0, 0.0],
		["c1_chuveiros", Vector3(2.0, MEIO, -31.8), 0.0, -2.0],
		["c1_boxes", Vector3(5.4, MEIO, -38.6), -72.0, 0.0],
		["c1_armarios", Vector3(1.0, MEIO, -41.6), 122.0, -3.0],
		["c2_entrada", Vector3(2.5, MEIO, -28.6), 178.0, 4.0],
		["c2_seco", _c2c(Vector2i(4, 4)) + Vector3(0, 0, 1.6), -40.0, 8.0],
		["c2_beira", _c2c(Vector2i(2, 5)), 180.0, -2.0],
		["c2_alagado", _c2c(Vector2i(4, 8)) + Vector3(0, -0.2, 1.8), 20.0, 2.0],
		["c2_patos", _c2c(Vector2i(4, 8)) + Vector3(-1.0, -0.2, -1.4), 4.0, -12.0],
		["c2_porta", _c2c(Vector2i(0, 9)) + Vector3(1.6, -0.2, 0), 90.0, 0.0],
		["c7_barraca", Vector3(-36.2, MEIO, -23.4), 78.0, 0.0],
		["c3_porta", Vector3(-36.0, MEIO, 17.5), 84.0, -6.0],
		["c3_borda", Vector3(-55.0, MEIO, 6.9), 180.0, -34.0],
		["c3_fundo", Vector3(-55.0, -7.95, 13.0), 180.0, 6.0],
		["c3_salto", Vector3(-46.0, -7.95, 22.0), 62.0, 16.0],
		["c4_porta", Vector3(36.4, MEIO, -11.4), -80.0, -4.0],
		["c4_cheia", Vector3(56.5, MEIO, -1.6), 0.0, -18.0],
		["c4_lousas", Vector3(56.5, MEIO, -3.1), 0.0, -38.0],
		["c5_bomba", Vector3(82.0, MEIO, -16.6), -102.0, -3.0],
		["c5_registro", Vector3(88.6, MEIO, -18.9), 4.0, -16.0],
		["corredor", Vector3(63.0, MEIO, 33.0), 90.0, 4.0],
		["c6_toboaguas", Vector3(21.0, MEIO, 50.6), 38.0, 14.0],
		["c6_bocas", Vector3(4.2, MEIO, 48.6), 4.0, 2.0],
		["c6_tanque", Vector3(-20.5, MEIO, 67.6), -34.0, 14.0],
		["c6_placa3", Vector3(20.6, MEIO, 46.0), -90.0, 4.0],
		["c9_infantil", Vector3(43.8, MEIO, 26.6), -52.0, -4.0],
		["c9_flor", Vector3(51.7, MEIO, 24.2), 18.0, -34.0],
		["c9_elefante", Vector3(56.0, MEIO, 23.4), -40.0, -4.0],
		["c10_cheio", Vector3(-27.4, MEIO, -46.8), -58.0, 1.0, Callable(_vista_cheio)],
		["c10_cadeira", Vector3(1.6, MEIO, -46.9), -88.0, 18.0, Callable(_vista_cheio)],
		["c10_porta", Vector3(-6.0, MEIO, -45.4), 0.0, 4.0, Callable(_vista_cheio)],
		["c10_vazio", Vector3(-18.0, MEIO, -47.2), -52.0, -4.0, Callable(_vista_vazio)],
		["c10_fundo", Vector3(-17.0, -1.95, -59.0), -84.0, 4.0],
		["c10_foto", Vector3(0.5, MEIO, -47.6), -76.0, 20.0, Callable(_vista_vazio), "foto"],
		["c6_noite", Vector3(21.0, MEIO, 50.6), 38.0, 14.0, Callable(_vista_vazio)],
		["c8_ralo", Vector3(-28.6, MEIO, 53.7), 22.0, -30.0, Callable(_vista_vazio)],
		["c8_poco", Vector3(-26.0, MEIO, 50.6), 82.0, 6.0],
		["c8_alto", Vector3(-28.4, MEIO, 53.6), 20.0, 58.0],
		["c4_glifos", Vector3(56.5, MEIO, -1.6), 0.0, -18.0, Callable(_vista_glifos)],
	]


# ================================================================= robô de teste
func _anotado(chave: String) -> bool:
	for n: Array in main.save.d["notas"]:
		if n[0] == chave:
			return true
	return false


## O que o robô faz quando desce do Hotel pela corda de lençóis (E9), com a lista de ramais.
func roteiro_visita() -> Array:
	return [
		["conferir", "chegou à piscina infantil pela corda", func() -> bool: return main.andar.bloco == "c" and main.player.global_position.distance_to(pontos["E9"][0]) < 2.0],
		["reto", [Vector3(60.9, MEIO, 23.4), Vector3(57.4, MEIO, 23.4)], 0.5],
		["usar", "ORELHÃO MUDO — ESCUTAR"],
		["esperar", func() -> bool: return _cabo_liberado(), 5.0, "cabo azul liberado"],
		["usar", "CABO AZUL — PEGAR"],
		["conferir", "pegou o cabo Z", func() -> bool: return main.tem("cabo_z")],
		["reto", [Vector3(57.4, MEIO, 23.4), Vector3(60.9, MEIO, 23.4), Vector3(60.9, MEIO, 26.0)], 0.5],
		["passagem", "E9"],
	]


func roteiro() -> Array:
	var r: Array = []
	var e0 := Vector2i(7, 0)
	var c7c := Vector2i(0, 1)
	var c3c := Vector2i(0, 9)
	var c4c := Vector2i(13, 3)
	var c9c := Vector2i(13, 9)
	var P := func(x: float, z: float) -> Vector3: return Vector3(x, MEIO, z)
	var d_c3: Vector3 = P.call(-36.4, 17.5)

	# ---------- c1 Chuveiros: chega pela escada retrátil (E2) e vai para o labirinto
	r.append(["conferir", "chegou pelo E2 nos Chuveiros", func() -> bool: return main.andar.bloco == "c" and main.player.global_position.y > -1.0])
	r.append(["reto", [P.call(7.2, -39.6), P.call(5.2, -41.6), P.call(4.4, -42.4)], 0.5])
	r.append(["usar", "PLACA DOS CHUVEIROS — LER"])
	r.append(["reto", [P.call(5.8, -39.6), P.call(2.4, -36.0), P.call(1.0, -31.8)], 0.5])
	r.append(["usar", "REGULAMENTO — LER"])
	r.append(["conferir", "leu o regulamento", func() -> bool: return _anotado("regras_c1")])
	r.append(["reto", [P.call(2.5, -31.8), _c2c(e0)], 0.5])
	r.append(["conferir", "entrou nos Corredores de azulejo", func() -> bool: return main.sala == "c2"])

	# ---------- c7 Barraca 2 (descanso)
	r.append(["reto", _rota(e0, c7c, [], [P.call(-35.6, -22.5), P.call(-38.5, -22.1)]), 0.6])
	r.append(["usar", "BARRACA — DESCANSAR"])
	r.append(["esperar", func() -> bool: return main.save.d["ponto"] == "barraca", 8.0, "descansou na barraca 2"])
	r.append(["reto", [P.call(-40.4, -20.3)], 0.45])
	r.append(["usar", "QUATRO TOALHAS — OLHAR"])

	# ---------- c3 Piscina das frases (placa 1)
	r.append(["reto", _rota(c7c, c3c, [P.call(-38.6, -22.3), P.call(-35.8, -22.5)], [d_c3, P.call(-36.4, 6.7), P.call(-51.6, 6.7), P.call(-54.6, 6.9)]), 0.6])
	r.append(["usar", "PISCINA DAS FRASES — DESCER NA CORDA"])
	r.append(["esperar", func() -> bool: return main.player.global_position.y < -7.0, 8.0, "desceu na piscina vazia"])
	r.append(["reto", [Vector3(-55.0, -7.95, 15.0), Vector3(-55.0, -7.95, 24.9)], 0.45])
	r.append(["responder", "Do lado para onde o bicho olha"])
	r.append(["usar", "ONZE FRASES EM GLIFO — LER"])
	r.append(["esperar", func() -> bool: return main.marcado("placa1"), 8.0, "placa 1 entendida"])
	r.append(["conferir", "pista c3→c6 no diário", func() -> bool: return _anotado("c3_c6")])
	r.append(["reto", [Vector3(-55.0, -7.95, 10.7)], 0.4])
	r.append(["usar", "CORDA — SUBIR"])
	r.append(["esperar", func() -> bool: return main.player.global_position.y > -1.0, 8.0, "subiu da piscina vazia"])
	r.append(["reto", [P.call(-51.6, 6.7), P.call(-36.4, 6.7), d_c3, P.call(-32.5, 17.46)], 0.6])

	# ---------- c9 Piscina infantil (o cabo azul só sai depois, com a lista de ramais do Hotel: roteiro_visita)
	r.append(["reto", _rota(c3c, c9c, [], [P.call(35.6, 17.5), P.call(40.0, 17.5), P.call(44.0, 17.5), P.call(44.0, 24.2), P.call(51.0, 24.0)]), 0.6])
	r.append(["usar", "MUDA: A QUE SE OLHA — PEGAR"])
	r.append(["conferir", "pegou a muda 1", func() -> bool: return main.tem("muda_1")])
	r.append(["reto", [P.call(51.4, 24.6), P.call(56.6, 23.5)], 0.5])
	r.append(["usar", "ORELHÃO MUDO — ESCUTAR"])
	r.append(["conferir", "sem a lista de ramais o cabo não sai", func() -> bool: return not _cabo_liberado() and not main.tem("cabo_z")])
	r.append(["reto", [P.call(51.0, 24.6), P.call(44.0, 24.4), P.call(44.0, 17.5), P.call(40.0, 17.5), P.call(35.6, 17.5), _c2c(c9c)], 0.6])

	# ---------- c4 Piscina cheia (placa 2) e c5 Casa da bomba (registro)
	r.append(["reto", _rota(c9c, c4c, [], [P.call(35.6, -12.5), P.call(36.7, -12.5), P.call(36.6, -1.6), P.call(56.5, -1.7)]), 0.6])
	r.append(["usar", "FUNDO DA PISCINA — OLHAR"])
	r.append(["esperar", func() -> bool: return main.marcado("placa2"), 12.0, "achou o sinal de primeira"])
	r.append(["reto", [P.call(66.0, -1.6), P.call(76.4, -1.6), P.call(78.9, -1.7), P.call(78.9, -15.0), P.call(82.6, -15.0), P.call(85.4, -16.4), P.call(88.0, -18.9)], 0.5])
	r.append(["usar", "REGISTRO DA ÁGUA — LER"])
	r.append(["esperar", func() -> bool: return main.marcado("dica_tubo"), 8.0, "registro lido (tubo 3)"])
	r.append(["reto", [P.call(87.8, -18.2), P.call(85.4, -16.0), P.call(82.6, -15.0), P.call(78.9, -15.0), P.call(78.9, -2.0), P.call(70.0, -1.6), P.call(70.2, 1.4), P.call(70.4, 33.0), P.call(50.0, 33.0), P.call(28.0, 33.0)], 0.5])

	# ---------- c6 Quatro toboáguas: tubo errado, espera parada, tubo 3
	r.append(["usar", "PORTA", Vector3(25.0, 1.2, 33.0)])
	r.append(["fazer", func() -> void: await main.esperar(1.0)])
	r.append(["reto", [P.call(23.2, 33.2), P.call(23.2, 45.0)], 0.5])
	r.append(["usar", "PLACA 3 — LER"])
	r.append(["reto", [P.call(16.6, 45.6), P.call(6.4, 45.4), P.call(6.3, 44.0)], 0.4])
	r.append(["usar", "TUBO 4 — ENTRAR"])
	r.append(["conferir", "tubo errado chama o Salva-vidas", func() -> bool: return _t_solto > 0.0 and _salva.global_position.z > 40.0])
	r.append(["reto", [P.call(4.4, 45.2), P.call(2.1, 44.0)], 0.4])
	r.append(["usar", "TUBO 3 — ENTRAR"])
	r.append(["esperar", func() -> bool: return main.feito("grito"), 8.0, "grito: o tanque esvaziou"])
	r.append(["conferir", "tanques drenados e o Salva-vidas de volta ao labirinto", func() -> bool: return not _agua_c6.visible and not _agua_tanque.visible and _salva.global_position.z < 20.0])

	# ---------- c10 Tanque olímpico: chave da raia 5 e a foto da cadeira vazia
	r.append(["reto", [P.call(6.4, 45.4), P.call(16.6, 45.6), P.call(23.2, 44.0), P.call(23.2, 33.2), P.call(28.0, 33.0), P.call(50.0, 33.0), P.call(70.4, 33.0), P.call(70.2, 1.4), P.call(70.0, -1.6), P.call(36.7, -1.7), P.call(36.7, -12.5), _c2c(c4c)], 0.5])
	r.append(["reto", _rota(c4c, e0, [], [P.call(2.5, -31.4), P.call(1.8, -34.4), P.call(-0.4, -38.4), P.call(-3.4, -40.8), P.call(-6.0, -42.2), P.call(-6.0, -45.8), P.call(-14.0, -46.9), P.call(-27.6, -46.9), P.call(-27.6, -57.5), P.call(-25.4, -57.5), P.call(-21.6, -57.5), P.call(-12.0, -58.6), P.call(7.4, -60.25)]), 0.45])
	r.append(["usar", "CHAVE COM BOIA — PEGAR"])
	r.append(["conferir", "pegou a chave da raia", func() -> bool: return main.tem("chave_raia")])
	r.append(["reto", [P.call(-12.0, -58.6), P.call(-21.6, -57.5), P.call(-25.4, -57.5), P.call(-27.6, -57.5), P.call(-27.6, -47.2), P.call(-12.0, -46.9), P.call(0.5, -47.4)], 0.5])
	r.append(["foto", "foto_piscinas", Vector3(0.5, MEIO, -47.4)])
	r.append(["conferir", "foto da cadeira vazia no álbum", func() -> bool: return main.feito("foto_piscinas")])

	# ---------- volta aos toboáguas e desce o caracol do ralo (E3)
	r.append(["reto", [P.call(-4.4, -46.0), P.call(-6.0, -43.6), P.call(-6.0, -40.6), P.call(-3.2, -38.6), P.call(1.6, -34.4), P.call(2.5, -31.4), _c2c(e0)], 0.5])
	r.append(["reto", _rota(e0, c3c, [], [d_c3, P.call(-36.8, 28.4), P.call(-37.0, 33.0), P.call(-27.4, 33.0)]), 0.5])
	r.append(["usar", "PORTA", Vector3(-25.0, 1.2, 33.0)])
	r.append(["fazer", func() -> void: await main.esperar(1.0)])
	r.append(["reto", [P.call(-23.2, 33.2), P.call(-22.6, 44.4), P.call(-22.6, 50.0)], 0.45])
	r.append(["usar", "PORTA DO RALO", Vector3(-25.0, 1.2, 50.0)])
	r.append(["fazer", func() -> void: await main.esperar(1.0)])
	r.append(["reto", [P.call(-26.7, 50.1), P.call(-27.0, 53.2), P.call(-29.6, 53.7)], 0.4])
	r.append(["passagem", "E3"])
	return r
