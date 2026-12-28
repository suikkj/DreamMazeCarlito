extends Fita02Andar
## ANDAR 9 — Hotel Oribela. Seis pisos de 80×46 empilhados, ligados por uma escadaria de verdade (_poco): saguão com
## galeria, recepção, piano-bar e restaurante; 2º (tapete vermelho, quartos que abrem, 207 / Barraca 7, rouparia);
## 3º (em reforma, lonas, quarto-modelo com a maquete); 4º (andar das crianças, metade do tamanho, e a biblioteca de
## livros em branco); 5º (Telefonia; Barraca 8 na cabine); cobertura (corredor que encolhe, quarto sem número, terraço).
## Ameaça: o Atendente vai ao telefone que toca mais perto dela. Todo telefone de corredor pode ser calado ou usado
## para fazer outro tocar. Quarto fechado é abrigo; no andar das crianças ele não cabe; na cabine nada toca.
## Escadas do fluxo: E8 (g9→h1), E9 (h9→c9), E10 (h16→i1), E14 (k5→h1). Manual: docs/fita02/KIT.md

const BX0 := -40.0
const BX1 := 40.0
const BZ0 := -23.0
const BZ1 := 23.0
const Y1 := 11.0
const Y2 := 14.7
const Y3 := 19.2
const Y4 := 21.7
const Y5 := 26.0
const LAJE := 0.3
const GAL := 5.2                                     # galeria do saguão
const POCO := [5.2, 11.0, 14.7, 19.2, 21.7, 26.0]    # patamares da escadaria
const KX0 := 20.0
const KX1 := 34.0
const KZ0 := -23.0
const KZ1 := -9.0
const KDX := 25.5                                    # portas da escadaria nos pisos
const TEX_H := "res://assets/fita02/tex/hot_%s.jpg"

var _at: Atendente
var _area_assinar: Area3D
var _area_chave_casa: Area3D
var _area_criado: Area3D
var _porta_terraco: Fita02Porta
var _portao: Fita02Porta
var _fones: Array[Dictionary] = []       # {em, yaw, piso, som, area, luz}
var _toca := -1                          # índice do telefone que está tocando
var _toca_t := 9.0
var _ult: Array[int] = [-1, -1]
var _quartos: Array[Dictionary] = []     # {ret, y, porta, frente, nos}
var _pisos := [[], [], [], [], [], []]   # nós que só aparecem com ela por perto
var _piso_on := -9
var _est := {}
var _proj_luzes: Array[Light3D] = []
var _proj_m: ShaderMaterial
var _proj_som: Array[AudioStreamPlayer3D] = []
var _area_proj: Area3D
var _maquete_luz: MeshInstance3D
var _maquete_omni: OmniLight3D
var _luva: Node3D
var _piano_som: AudioStreamPlayer3D
var _fone_207: AudioStreamPlayer3D
var _obra_luz: SpotLight3D
var _letreiro_luz: Array[OmniLight3D] = []
var _t := 0.0
var _tick := 0.0
var _sala_atual := ""
var _prova := 0
var _sem := false                    # robô: as ameaças estavam desligadas antes da prova do Atendente?
var _em_prova := false               # robô: na cena ensaiada do 207 ela fica parada de propósito


# ================================================================= utilidades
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


static func _b(yaw: float) -> Basis:
	return Basis(Vector3.UP, yaw)


## Estampa do Hotel: tex/hot_<arq>.jpg.
func _estampa(arq: String, metros: float, base := "dirty_carpet", o := {}) -> StandardMaterial3D:
	return estampa("hot_%s.jpg" % arq, metros, base, o)


func _lambri(metros := 2.3) -> StandardMaterial3D:
	return _estampa("lambri", metros, "dark_paneled_wood", {"normal": 1.0, "rug": 0.8})


func _nog(metros := 1.2) -> StandardMaterial3D:
	return _estampa("nogueira", metros, "dark_wood", {"normal": 0.8, "rug": 0.75})


func _latao() -> StandardMaterial3D:
	return liso(Color("c9a048"), 0.30, 0.80)


## Tudo o que fn criar pertence ao piso k e some quando ela está longe dele (luzes e móveis; as paredes ficam).
## O que nasce escondido fica de fora: é a história que mostra (projeção, chave, cabos), não a chegada ao piso.
func _no_piso(k: int, fn: Callable) -> void:
	var n0 := get_child_count()
	fn.call()
	despejar()
	for i in range(n0, get_child_count()):
		var n := get_child(i)
		if n is Node3D and not (n is CollisionObject3D or n is AudioStreamPlayer3D or n is Fita02Ameaca or n.has_meta("quarto")) and (n as Node3D).visible:
			_pisos[k].append(n)


## Laje 80×46 com furos retangulares (x, z em Rect2).
func _laje(y: float, m: Material, furos: Array = [], esp := LAJE) -> void:
	var xs: Array[float] = [BX0, BX1]
	var zs: Array[float] = [BZ0, BZ1]
	for r: Rect2 in furos:
		xs.append_array([r.position.x, r.end.x])
		zs.append_array([r.position.y, r.end.y])
	xs.sort()
	zs.sort()
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			if xs[i + 1] - xs[i] < 0.05 or zs[j + 1] - zs[j] < 0.05:
				continue
			var c := Vector2((xs[i] + xs[i + 1]) * 0.5, (zs[j] + zs[j + 1]) * 0.5)
			if not furos.any(func(r: Rect2) -> bool: return r.has_point(c)):
				piso(xs[i], zs[j], xs[i + 1], zs[j + 1], y, m, esp)


## Revestimento fino por cima da laje.
func _chao(x0: float, z0: float, x1: float, z1: float, y: float, m: Material, alt := 0.012) -> void:
	caixa(Vector3(x1 - x0, 0.012, z1 - z0), Vector3((x0 + x1) * 0.5, y + alt - 0.006, (z0 + z1) * 0.5), m, false)


## Forro de caixotões: fundo claro e vigas de madeira. y = altura do fundo.
func _caixotoes(x0: float, z0: float, x1: float, z1: float, y: float, passo: float, m: Material, viga: Material, alt := 0.26) -> void:
	teto(x0, z0, x1, z1, y - 0.05, m, 0.05)
	var nx := maxi(1, int(round((x1 - x0) / passo)))
	var nz := maxi(1, int(round((z1 - z0) / passo)))
	for i in nx + 1:
		caixa(Vector3(0.24, alt, z1 - z0), Vector3(lerpf(x0, x1, float(i) / nx), y - 0.05 - alt * 0.5, (z0 + z1) * 0.5), viga, false)
	for i in nz + 1:
		caixa(Vector3(x1 - x0, alt * 0.9, 0.24), Vector3((x0 + x1) * 0.5, y - 0.05 - alt * 0.45, lerpf(z0, z1, float(i) / nz)), viga, false)


## Porta do hotel com guarnição dos dois lados. eixo "x" = parede que corre em X. n = número na plaquinha de cima.
func _porta_h(c: Vector3, eixo: String, n: String, o := {}, esp := 0.22, esc := 1.0) -> Fita02Porta:
	var yaw := 0.0 if eixo == "x" else -PI * 0.5
	for g: float in [0.0, PI]:
		por("f02_batente", c + _b(yaw + g) * Vector3(0, 0, esp * 0.5), yaw + g, Vector3.ONE * esc)
		if n != "":
			placa(n, c + _b(yaw + g) * Vector3(0, 2.225 * esc, esp * 0.5 + 0.057 * esc), yaw + g, 0.085 * esc, Color("2a2018"), "Oswald")
	return porta(c, yaw, {"larg": 1.0 * esc, "alt": 2.13 * esc, "folha": "f02_folha_porta"}.merged(o, true))


## Porta que não abre: só folha e guarnição, encostadas na parede. yaw = para onde ela olha.
func _porta_falsa(em: Vector3, yaw: float, n := "", esc := 1.0) -> void:
	por("f02_folha_porta", em + _b(yaw) * Vector3(0, 0, 0.012 * esc), yaw, Vector3(1.05, 1.02, 0.6) * esc)
	por("f02_batente", em, yaw, Vector3.ONE * esc)
	if n != "":
		placa(n, em + _b(yaw) * Vector3(0, 2.225 * esc, 0.057 * esc), yaw, 0.085 * esc, Color("2a2018"), "Oswald")


## Balaustrada de a até b (nos pés), reta ou acompanhando um lance de escada.
func _balaustrada(a: Vector3, b: Vector3, poste_a := true, poste_b := true) -> void:
	var v := b - a
	var comp := v.length()
	var giro := Vector3(0, atan2(-v.z, v.x), atan2(v.y, Vector2(v.x, v.z).length()))
	var n := maxi(2, int(comp / 0.17))
	for i in n:
		por("f02_balaustre", a + v * ((i + 0.5) / n), giro.y)
	caixa(Vector3(comp, 0.055, 0.095), (a + b) * 0.5 + Vector3(0, 0.885, 0), _nog(), false, giro)
	caixa(Vector3(comp, 0.030, 0.060), (a + b) * 0.5 + Vector3(0, 0.920, 0), _nog(), false, giro)
	for q: Array in [[a, poste_a], [b, poste_b]]:
		if q[1]:
			por("f02_pilarete", q[0], giro.y)
	bloqueio(Vector3(comp, 1.15, 0.12), (a + b) * 0.5 + Vector3(0, 0.56, 0), giro, true)


## Lance de escada com passadeira presa por varões. em = centro da base; sobe para onde yaw olha (-Z local).
func _lance(em: Vector3, yaw: float, larg: float, alt: float, comp: float, m: Material, larg_tap := 1.5, fundo := true) -> void:
	escada_reta(em, yaw, larg, alt, comp, m)
	var n := maxi(2, int(round(alt / 0.175)))
	var b := _b(yaw)
	var g := Vector3(0, yaw, 0)
	var tap := _estampa("carpete_v", 1.0)
	var bor := liso(Color("c2953f"), 0.8)
	var ph := alt / n
	var pz := comp / n
	for i in n:
		var h := alt * (i + 1) / n
		var z := -comp * (i + 0.5) / n
		caixa(Vector3(larg_tap, 0.010, pz + 0.036), em + b * Vector3(0, h + 0.016, z), tap, false, g)
		caixa(Vector3(larg_tap, ph, 0.010), em + b * Vector3(0, h - ph * 0.5 + 0.012, z + pz * 0.5 + 0.021), tap, false, g)
		for s: float in [-1.0, 1.0]:
			caixa(Vector3(0.05, 0.012, pz + 0.038), em + b * Vector3(s * (larg_tap * 0.5 - 0.05), h + 0.0165, z), bor, false, g)
		caixa(Vector3(larg_tap + 0.14, 0.014, 0.014), em + b * Vector3(0, h - ph + 0.030, z + pz * 0.5 + 0.034), _latao(), false, g)
	if fundo:
		var rb := b * Basis(Vector3.RIGHT, atan2(alt, comp))
		caixa(Vector3(larg, 0.16, Vector2(alt, comp).length() + 0.10), em + b * Vector3(0, alt * 0.5 - 0.17, -comp * 0.5), forro(Color("efe4cc"), 0.16), false, rb.get_euler())


func _painel(arq: String, em: Vector3, yaw: float, tam: Vector2, brilho := 0.0) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = tam
	return malha(q, Transform3D(_b(yaw), em), imagem(TEX_H % arq, brilho))


## Janela com a vista impressa. em = meio do peitoril, na face da parede; yaw = para dentro do quarto.
func _janela(em: Vector3, yaw: float, larg: float, alt: float, cortina := "", base := 0.0, brilho := 0.55) -> void:
	var b := _b(yaw)
	var g := Vector3(0, yaw, 0)
	var ma := liso(Color("efe6d0"), 0.5)
	_painel("vista", em + b * Vector3(0, alt * 0.5, 0.015), yaw, Vector2(larg, alt), brilho)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.10, alt + 0.16, 0.12), em + b * Vector3(s * (larg * 0.5 + 0.03), alt * 0.5, 0.05), ma, false, g)
	caixa(Vector3(larg + 0.22, 0.12, 0.13), em + b * Vector3(0, alt + 0.04, 0.05), ma, false, g)
	caixa(Vector3(larg + 0.34, 0.07, 0.24), em + b * Vector3(0, -0.03, 0.10), ma, false, g)
	caixa(Vector3(0.05, alt, 0.05), em + b * Vector3(0, alt * 0.5, 0.045), ma, false, g)
	caixa(Vector3(larg, 0.05, 0.05), em + b * Vector3(0, alt * 0.62, 0.045), ma, false, g)
	if cortina != "":
		var h0: float = {"f02_cortina_alta": 4.9, "f02_cortina_q": 2.7}[cortina]
		var w0: float = {"f02_cortina_alta": 3.5, "f02_cortina_q": 2.6}[cortina]
		por(cortina, em + b * Vector3(0, -base, 0.10), yaw, Vector3((larg + 0.5) / w0, (alt + base + 0.45) / h0, 1.0))


## Quadro a óleo com moldura dourada. i = 1..8.
func _quadro(i: int, em: Vector3, yaw: float, larg := 1.2) -> void:
	var b := _b(yaw)
	var g := Vector3(0, yaw, 0)
	var h := larg * 0.75
	_painel("quadro_%d" % i, em + b * Vector3(0, 0, 0.022), yaw, Vector2(larg, h))
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.085, h + 0.17, 0.055), em + b * Vector3(s * (larg * 0.5 + 0.035), 0, 0.028), _latao(), false, g)
		caixa(Vector3(larg + 0.17, 0.085, 0.055), em + b * Vector3(0, s * (h * 0.5 + 0.035), 0.028), _latao(), false, g)


func _arandela(em: Vector3, yaw: float, esc := 1.0) -> void:
	por("f02_arandela", em, yaw, Vector3.ONE * esc)


## Areia soprada: malha de 25 cm com ondinhas. fn(x, z) = altura.
func _duna(x0: float, z0: float, x1: float, z1: float, y: float, fn: Callable, pisa := false) -> void:
	var nx := maxi(2, int((x1 - x0) / 0.25))
	var nz := maxi(2, int((z1 - z0) / 0.25))
	var rd := FastNoiseLite.new()
	rd.seed = 9
	rd.frequency = 0.45
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in nz + 1:
		for i in nx + 1:
			var x := lerpf(x0, x1, float(i) / nx)
			var z := lerpf(z0, z1, float(j) / nz)
			var h: float = fn.call(x, z)
			h += (0.05 * rd.get_noise_2d(x, z) + 0.010 * sin(z * 11.0 + 3.0 * rd.get_noise_2d(x * 0.5, z))) * clampf(h * 6.0, 0.0, 1.0)
			st.set_uv(Vector2(x, z))
			st.add_vertex(Vector3(x, y + h, z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for k: int in [a, a + 1, a + nx + 2, a, a + nx + 2, a + nx + 1]:
				st.add_index(k)
	st.generate_normals()
	st.generate_tangents()
	var me := st.commit()
	malha(me, Transform3D.IDENTITY, pbr("sand_01", 2.0, Color("ecd6a8")))
	if pisa:
		solido(me.create_trimesh_shape(), Transform3D.IDENTITY)


func _placa_h(t: String, em: Vector3, yaw: float, larg: float, alt := 0.11) -> void:
	caixa(Vector3(larg, alt * 2.1, 0.02), em, _latao(), false, Vector3(0, yaw, 0))
	placa(t, em + _b(yaw) * Vector3(0, 0, 0.012), yaw, alt, Color("2a2018"), "Oswald")


## Palmeira em vaso de latão.
func _palma(em: Vector3, esc := 0.62) -> void:
	cilindro(0.30, 0.52, em + Vector3(0, 0.26, 0), _latao(), true, Vector3.ZERO, 0.38)
	cilindro(0.35, 0.03, em + Vector3(0, 0.50, 0), pbr("farm_soil", 0.8, Color("8a6a4c")), false)
	por("f02_palmeira_%d" % (1 + int(absf(em.x + em.z)) % 2), em + Vector3(0, 0.48, 0), em.x * 1.7 + em.z, Vector3.ONE * esc)


## Aparador de corredor com um telefone que toca. em = na parede, no chão; yaw = para onde olha.
func _telefone(em: Vector3, yaw: float, k: int, o := {}) -> void:
	var b := _b(yaw)
	var alt := float(o.get("alt", 0.753))
	if not o.has("alt"):
		por("f02_console", em + b * Vector3(0, 0, 0.21), yaw, Vector3.ONE, "caixa")
	var p := em + b * Vector3(0, alt, float(o.get("z", 0.21)))
	por("f02_telefone", p, yaw)
	var som := som3d("tel_toca", p, -3.0, 34.0, true, false)
	if som != null:
		som.bus = &"SFX"
	var l := luz(p + b * Vector3(0, 0.30, 0.25), Color("ff6a4a"), 0.0, 3.2)
	var lampada := MeshInstance3D.new()
	var es := SphereMesh.new()
	es.radius = 0.016
	es.height = 0.032
	lampada.mesh = es
	var ml := StandardMaterial3D.new()
	ml.albedo_color = Color("5a1a14")
	ml.emission_enabled = true
	ml.emission = Color("ff5a34")
	ml.emission_energy_multiplier = 0.0
	lampada.material_override = ml
	lampada.position = p + b * Vector3(0.085, 0.075, 0.060)
	add_child(lampada)
	var i := _fones.size()
	var a := interagir(p + b * Vector3(0, 0.12, 0.12), Vector3(0.62, 0.42, 0.42), "TELEFONE — LIGAR PARA OUTRO RAMAL", _usar_fone.bind(i))
	_fones.append({"em": p, "yaw": yaw, "piso": k, "som": som, "area": a, "luz": l, "mat": ml})


# ================================================================= construir
func construir() -> void:
	musica = "mus_andar_2"
	main.player.agacha_corpo = true
	_poco()
	despejar()
	_no_piso(0, _terreo)
	_no_piso(1, _segundo)
	_no_piso(2, _terceiro)
	_no_piso(3, _quarto_andar)
	_no_piso(4, _telefonia)
	_no_piso(5, _cobertura)
	_at = Atendente.new()
	_at.hotel = self
	_at.som_passo = "passo_salto"
	_at.passo_m = 0.72
	_at.frase = "QUEM ATENDE, FICA."
	_at.depois = "Ele me levou pela mão até o quarto. Com muita educação. Isso foi o pior."
	_at.montar(self, "cri_atendente", BALCAO, 0.0, 1.90)
	assar_nav(0.35, 1.0)


# ================================================================= ESCADARIA
## Poço de 14 × 14 m que sobe do mezanino à cobertura. Em cada piso: patamar sul, lance oeste, patamar norte, lance leste.
func _poco() -> void:
	var m_par := _estampa("papel_c", 1.7, "painted_plaster_wall")
	var nog := _nog()
	var m_deg := pbr("marble_01", 1.4, Color("eadfc8"), {"rug": 0.4})
	var gesso := gesso()
	for q: Array in [[Vector3(20, GAL, -23), Vector3(20, GAL, -9)], [Vector3(34, GAL, -9), Vector3(34, GAL, -23)], [Vector3(34, GAL, -23), Vector3(20, GAL, -23)]]:
		parede(q[0], q[1], 24.2 if (q[0] as Vector3).x != 20.0 else 20.8, 0.3, m_par, [], {"cornija": nog})
	parede(Vector3(20, Y5, -23), Vector3(20, Y5, -9), 3.396, 0.3, m_par, [{"em": 12.25, "larg": 1.7, "alt": 2.4}], {"cornija": nog, "moldura": nog})
	var o := {"rodape": _lambri(), "alt_rodape": 1.1, "cornija": nog, "moldura": nog, "larg_moldura": 0.16}
	parede(Vector3(20, GAL, -9), Vector3(34, GAL, -9), 5.8, 0.3, m_par, [{"em": 7.85, "larg": 3.4, "alt": 3.6}], o)
	parede(Vector3(20, Y1, -9), Vector3(34, Y1, -9), 3.7, 0.3, m_par, [{"em": 5.5, "larg": 2.2, "alt": 2.6}], o)
	parede(Vector3(20, Y2, -9), Vector3(34, Y2, -9), 4.5, 0.3, m_par, [{"em": 5.5, "larg": 2.2, "alt": 2.6}], o)
	parede(Vector3(20, Y3, -9), Vector3(34, Y3, -9), 2.5, 0.3, m_par, [{"em": 5.5, "larg": 0.95, "alt": 1.42}], o.merged({"alt_rodape": 0.55, "larg_moldura": 0.08}, true))
	parede(Vector3(20, Y4, -9), Vector3(34, Y4, -9), 4.3, 0.3, m_par, [{"em": 5.5, "larg": 2.2, "alt": 2.6}], o)
	parede(Vector3(20, Y5, -9), Vector3(34, Y5, -9), 3.4, 0.3, m_par, [], o)
	piso(KX0 + 0.15, KZ0 + 0.15, KX1 - 0.15, KZ1, GAL, _estampa("marmore", 2.83, "", {"rug": 0.25}), 0.3)
	_caixotoes(KX0, KZ0, KX1, KZ1, 29.4, 3.5, gesso, nog, 0.3)
	for k in 5:
		var a: float = POCO[k]
		var c: float = POCO[k + 1]
		var hm := (c - a) * 0.5
		var meio := a + hm
		_lance(Vector3(21.4, a, -12.4), 0.0, 2.5, hm, 7.2, m_deg)
		piso(KX0 + 0.15, KZ0 + 0.15, KX1 - 0.15, -19.6, meio, m_deg, 0.2)
		_chao(KX0 + 0.7, -22.3, KX1 - 0.7, -20.2, meio, _estampa("carpete_v", 1.0))
		_lance(Vector3(32.6, meio, -19.6), PI, 2.5, hm, 7.2, m_deg)
		_chao(KX0 + 0.15, -12.4, KX1 - 0.15, KZ1 - 0.15, c, m_deg, 0.016)
		_chao(KX0 + 0.7, -11.9, KX1 - 0.7, -9.8, c, _estampa("carpete_v", 1.0), 0.024)
		teto(KX0 + 0.15, -12.4, KX1 - 0.15, KZ1 - 0.15, c - LAJE - 0.03, forro(Color("efe4cc"), 0.14), 0.02)
		_balaustrada(Vector3(22.62, a, -12.45), Vector3(22.62, meio, -19.58))
		_balaustrada(Vector3(22.62, meio, -19.62), Vector3(31.38, meio, -19.62), false, false)
		_balaustrada(Vector3(31.38, meio, -19.58), Vector3(31.38, c, -12.45))
		_balaustrada(Vector3(22.62, c, -12.45), Vector3(31.38, c, -12.45), k == 4, false)
		# rodapé que acompanha os lances, quadros e arandelas
		var rod := func(p0: Vector3, p1: Vector3) -> void:
			var v := p1 - p0
			caixa(Vector3(v.length() + 0.05, 0.22, 0.035), (p0 + p1) * 0.5 + Vector3(0, 0.16, 0), nog, false, Vector3(0, atan2(-v.z, v.x), atan2(v.y, Vector2(v.x, v.z).length())))
		rod.call(Vector3(20.17, a, -12.4), Vector3(20.17, meio, -19.6))
		rod.call(Vector3(33.83, meio, -19.6), Vector3(33.83, c, -12.4))
		rod.call(Vector3(20.15, meio, -22.83), Vector3(33.85, meio, -22.83))
		_quadro(1 + (k * 3) % 8, Vector3(27.0, meio + 1.75, -22.83), 0.0, 1.9)
		_quadro(1 + (k * 3 + 1) % 8, Vector3(20.17, a + hm * 0.55 + 1.9, -16.2), PI * 0.5, 1.2)
		_quadro(1 + (k * 3 + 2) % 8, Vector3(33.83, meio + hm * 0.45 + 1.9, -15.6), -PI * 0.5, 1.2)
		for x: float in [22.6, 31.4]:
			_arandela(Vector3(x, meio + 1.75, -22.83), 0.0)
	_balaustrada(Vector3(20.25, Y5, -12.45), Vector3(22.62, Y5, -12.45), false, false)
	# números dos pisos, em latão; o do 4º tem metade do tamanho
	for q: Array in [["2", Y1, 1.0], ["3", Y2, 1.0], ["4", Y3, 0.5], ["5", Y4, 1.0]]:
		letras(q[0], Vector3(28.6, float(q[1]) + 1.85 * float(q[2]), -9.21), PI, 0.95 * float(q[2]), _latao(), 0.05, "Limelight")
	# globos pendurados em hélice, do teto ao mezanino
	for i in 15:
		var a := i * 0.92
		var p := Vector3(27.0 + cos(a) * 2.2, 27.0 - i * 1.36, -16.0 + sin(a) * 1.7)
		var r := 0.15 + 0.035 * (i % 3)
		fio(Vector3(p.x, 29.3, p.z), p + Vector3(0, r, 0), 0.0, 0.007, liso(Color("23201c"), 0.5))
		esfera(Vector3.ONE * r, p, liso(Color("ffe8bc"), 0.3, 0.0, 2.4), false)
		cilindro(0.05, 0.07, p + Vector3(0, r + 0.02, 0), _latao(), false)
		if i % 2 == 0:
			luz(p, Color("ffd9a2"), 1.35, 9.5)
	var alto := foco(Vector3(27.0, 28.4, -16.0), Vector3(27.0, GAL, -16.1), Color("ffe2b4"), 9.0, 25.0, 34.0, true)
	alto.spot_attenuation = 0.6
	alto.distance_fade_enabled = false
	por("f02_vaso_banco", Vector3(27.0, GAL, -16.0), 0.0)
	por("f02_palmeira_1", Vector3(27.1, GAL + 0.52, -16.0), 0.4, Vector3.ONE * 1.05)
	por("f02_palmeira_2", Vector3(26.5, GAL + 0.52, -15.6), 2.2, Vector3.ONE * 0.84)
	var fc := CylinderShape3D.new()
	fc.radius = 1.68
	fc.height = 0.8
	solido(fc, Transform3D(Basis.IDENTITY, Vector3(27.0, GAL + 0.4, -16.0)))
	# grade do arco (chave do 2º) e grade do 4º andar para cima
	_portao = porta(Vector3(27.85, GAL, -9.0), 0.0, {"folha": "f02_grade_folha", "larg": 1.3, "alt": 2.5, "nome": "GRADE DA ESCADARIA", "tranca": "chave_2", "id": "h_grade2",
		"aviso": "Trancada. A plaquinha diz: “2º ANDAR — PEÇA A CHAVE NA RECEPÇÃO”."})
	for s: float in [-1.0, 1.0]:
		por("f02_grade_lado", Vector3(27.85 + s * 1.175, GAL, -9.0), 0.0, Vector3.ONE, "caixa")
	por("f02_grade_topo", Vector3(27.85, GAL + 2.5, -9.0))
	_placa_h("2º ANDAR — PEÇA A CHAVE NA RECEPÇÃO", Vector3(29.05, GAL + 1.45, -8.95), 0.0, 0.92, 0.042)
	porta(Vector3(20.86, Y2, -12.52), 0.0, {"folha": "f02_grade_folha", "larg": 1.3, "alt": 2.5, "nome": "GRADE DO 4º ANDAR", "tranca": "chave_4", "id": "h_grade4",
		"aviso": "Trancada. “4º ANDAR — CRIANÇAS”. A chave deve estar em algum lugar desta obra."})
	por("f02_grade_lado", Vector3(22.06, Y2, -12.52), 0.0, Vector3.ONE, "caixa")
	_placa_h("4º ANDAR — CRIANÇAS", Vector3(22.06, Y2 + 1.45, -12.46), 0.0, 0.62, 0.046)
	zona("h0", Vector3(27.0, 17.4, -16.0), Vector3(13.6, 24.6, 13.6), {"piso": "tile", "eco": [0.85, 0.45, 0.04, 0.85], "amb": "amb_hotel", "amb_db": -18.0})


# ================================================================= TÉRREO
func _terreo() -> void:
	_laje(0.0, _estampa("marmore", 2.83, "", {"rug": 0.22}), [Rect2(5.0, 15.0, 5.0, 5.0)])
	_saguao()
	_recepcao()
	_piano_bar()
	_restaurante()


func _saguao() -> void:
	var papel := _estampa("papel_c", 1.9, "painted_plaster_wall")
	var lam := _lambri()
	var nog := _nog()
	var lat := _latao()
	var verm := _estampa("carpete_v", 1.2)
	var o := {"rodape": lam, "alt_rodape": 1.3, "cornija": nog, "moldura": nog, "larg_moldura": 0.18}
	parede(Vector3(0, 0, -9), Vector3(40, 0, -9), GAL, 0.35, papel, [{"em": 9.0, "larg": 6.0, "alt": 3.7}], o)
	parede(Vector3(0, GAL, -9), Vector3(20, GAL, -9), 5.5, 0.35, papel, [], o)
	parede(Vector3(34, GAL, -9), Vector3(40, GAL, -9), 5.5, 0.35, papel, [], o)
	parede(Vector3(40, 0, -9), Vector3(40, 0, 23), 10.7, 0.4, papel, [], o)
	parede(Vector3(40, 0, 23), Vector3(0, 0, 23), 10.7, 0.4, papel, [], o)
	parede(Vector3(0, 0, 23), Vector3(0, 0, 3), 10.7, 0.3, papel, [{"em": 15.0, "larg": 4.0, "alt": 3.4}], o)
	parede(Vector3(0, 0, 3), Vector3(0, 0, -9), 10.7, 0.3, papel, [], o)
	_caixotoes(0, -9, 40, 23, 10.7, 4.0, gesso(), nog, 0.34)
	# galeria em U, a 5,2 m
	for r: Array in [[0.15, -8.82, 39.8, -4.4], [0.15, -4.4, 3.6, 22.8], [36.4, -4.4, 39.8, 22.8]]:
		piso(r[0], r[1], r[2], r[3], GAL, gesso(), 0.32)
		_chao(r[0] + 0.05, r[1] + 0.05, r[2] - 0.05, r[3] - 0.05, GAL, verm, 0.014)
	for q: Array in [[Vector3(40.0, 0.34, 0.06), Vector3(20.0, GAL - 0.16, -4.38)], [Vector3(0.06, 0.34, 27.2), Vector3(3.62, GAL - 0.16, 9.2)], [Vector3(0.06, 0.34, 27.2), Vector3(36.38, GAL - 0.16, 9.2)]]:
		caixa(q[0], q[1], nog, false)
		caixa((q[0] as Vector3) * Vector3(1, 0.12, 1.6 if (q[0] as Vector3).z < 1.0 else 1.0) + Vector3(0.0 if (q[0] as Vector3).x > 1.0 else 0.03, 0, 0), (q[1] as Vector3) + Vector3(0, 0.13, 0), lat, false)
	_balaustrada(Vector3(3.62, GAL, -4.45), Vector3(25.62, GAL, -4.45), true, true)
	_balaustrada(Vector3(30.08, GAL, -4.45), Vector3(36.38, GAL, -4.45), true, true)
	_balaustrada(Vector3(3.62, GAL, -4.45), Vector3(3.62, GAL, 22.75), false, false)
	_balaustrada(Vector3(36.38, GAL, -4.45), Vector3(36.38, GAL, 22.75), false, false)
	for p: Vector2 in [Vector2(4.0, -4.1), Vector2(11.0, -4.1), Vector2(17.8, -4.1), Vector2(24.6, -4.1), Vector2(31.1, -4.1), Vector2(36.0, -4.1), Vector2(4.0, 3.2), Vector2(4.0, 12.8), Vector2(4.0, 21.6), Vector2(36.0, 6.8), Vector2(36.0, 15.6), Vector2(36.0, 21.6)]:
		por("f02_coluna_alta", Vector3(p.x, 0, p.y))
		var fc := CylinderShape3D.new()
		fc.radius = 0.50
		fc.height = 10.6
		solido(fc, Transform3D(Basis.IDENTITY, Vector3(p.x, 5.3, p.y)))
	for x: float in [2.4, 8.0, 14.4, 35.4]:
		_porta_falsa(Vector3(x, GAL + 0.014, -8.81), 0.0)
	for z: float in [1.0, 8.0, 15.0, 21.0]:
		_porta_falsa(Vector3(0.16, GAL + 0.014, z), PI * 0.5)
		_porta_falsa(Vector3(39.79, GAL + 0.014, z), -PI * 0.5)
	# escadaria nobre
	var marm := pbr("marble_01", 1.6, Color("f0e6d2"), {"rug": 0.35})
	_lance(Vector3(27.85, 0, 3.3), 0.0, 4.2, GAL, 7.7, marm, 2.7, false)
	for i in 30:                                   # miolo fechado por baixo dos degraus
		caixa(Vector3(4.1, GAL * i / 30.0, 7.7 / 30.0), Vector3(27.85, GAL * i / 60.0, 3.3 - 7.7 * (i + 0.5) / 30.0), lam, false)
	for i in 2:
		caixa(Vector3(5.3 - i * 0.55, 0.173, 0.34), Vector3(27.85, 0.087 + i * 0.173, 3.47 - i * 0.26), marm, false)
	for s: float in [-1.0, 1.0]:
		_balaustrada(Vector3(27.85 + s * 2.16, 0.02, 3.2), Vector3(27.85 + s * 2.16, GAL, -4.40))
		var pe := Vector3(27.85 + s * 2.55, 0, 3.75)
		caixa(Vector3(0.44, 1.12, 0.44), pe + Vector3(0, 0.56, 0), marm, true)
		caixa(Vector3(0.54, 0.09, 0.54), pe + Vector3(0, 1.16, 0), marm, false)
		cilindro(0.045, 0.85, pe + Vector3(0, 1.63, 0), lat, false, Vector3.ZERO, 0.03)
		for k in 3:
			var a := k * TAU / 3.0 + 0.5
			esfera(Vector3.ONE * 0.115, pe + Vector3(cos(a) * 0.22, 2.06, sin(a) * 0.22), liso(Color("ffe8bc"), 0.3, 0.0, 2.4), false)
			fio(pe + Vector3(0, 1.95, 0), pe + Vector3(cos(a) * 0.22, 1.96, sin(a) * 0.22), 0.05, 0.012, lat)
		luz(pe + Vector3(0, 2.35, 0), Color("ffd8a0"), 1.2, 6.5)
	# passadeiras: da porta à mesa das flores, da mesa à escada
	var bor := liso(Color("c2953f"), 0.8)
	_chao(18.0, 3.4, 22.0, 22.5, 0.0, verm, 0.014)
	_chao(22.0, 3.9, 29.95, 7.1, 0.0, verm, 0.014)
	for q: Array in [[18.0, 3.4, 18.12, 22.5], [21.88, 7.1, 22.0, 22.5], [18.0, 3.4, 22.0, 3.52], [22.0, 3.9, 29.95, 4.02], [21.88, 6.98, 29.95, 7.1], [29.83, 3.9, 29.95, 7.1]]:
		_chao(q[0], q[1], q[2], q[3], 0.0, bor, 0.017)
	# mesa redonda com um vaso de narcisos, embaixo do lustre
	var mf := Vector3(20.0, 0, 9.4)
	_chao(mf.x - 2.2, mf.z - 2.2, mf.x + 2.2, mf.z + 2.2, 0.0, _estampa("carpete_p", 1.1), 0.020)
	modelo("round_wooden_table_01", mf, 0.0, {"alt": 0.86, "colide": "caixa"})
	cilindro(0.17, 0.50, mf + Vector3(0, 1.11, 0), liso(Color("2f5146"), 0.12), false, Vector3.ZERO, 0.27)
	cilindro(0.29, 0.05, mf + Vector3(0, 1.36, 0), lat, false)
	for i in 34:
		var a := i * 2.4
		var r := 0.42 * sqrt((i + 0.5) / 34.0)
		var tb := _b(a) * Basis(Vector3.RIGHT, 0.95 * r / 0.42)
		por_t("f02_flor_1", Transform3D(tb.scaled(Vector3.ONE * 1.7), mf + Vector3(sin(a) * r * 0.35, 1.32, cos(a) * r * 0.35)))
	por("f02_lustre_hotel", Vector3(20.0, 10.62, 9.4), 0.0, Vector3.ONE * 1.28)
	var gr := luz(Vector3(20.0, 6.0, 9.4), Color("ffd9a2"), 5.2, 26.0, true)
	gr.distance_fade_enabled = false
	luz(Vector3(20.0, 8.6, 9.4), Color("ffe0b0"), 1.8, 13.0)
	# porta da rua, entaipada, com areia por baixo
	for s: float in [-1.0, 1.0]:
		por("f02_folha_porta", Vector3(20.0 + s * 0.92, 0, 22.76), PI, Vector3(1.88, 1.72, 1.2))
	por("f02_batente", Vector3(20.0, 0, 22.80), PI, Vector3(3.55, 1.72, 1.6))
	for k in 5:
		caixa(Vector3(4.6 - 0.3 * (k % 2), 0.24, 0.05), Vector3(20.0 + 0.1 * sin(k * 2.0), 0.7 + k * 0.72, 22.60 - 0.012 * k), pbr("weathered_planks", 1.4, Color("c9a37c")), false, Vector3(0, 0, [0.13, -0.09, 0.05, -0.15, 0.08][k]))
	bloqueio(Vector3(4.8, 4.0, 0.3), Vector3(20.0, 2.0, 22.6))
	var areia := pbr("sand_01", 2.0, Color("e0c79a"))
	_duna(15.6, 19.4, 24.6, 22.75, 0.0, func(x: float, z: float) -> float: return 0.62 * exp(-pow((x - 20.0) / 2.3, 2.0)) * smoothstep(19.8, 22.7, z) - 0.03)
	_duna(2.6, 11.4, 12.8, 14.98, 0.0, func(x: float, z: float) -> float: return 0.12 * smoothstep(11.6, 14.6, z) * exp(-pow((x - 7.5) / 3.0, 2.0)) - 0.02)
	# janelas: a mesma vista em todas
	for x: float in [7.0, 13.2, 26.8, 33.0]:
		_janela(Vector3(x, 1.35, 22.80), PI, 2.3, 2.6, "f02_cortina_alta", 1.35)
		_janela(Vector3(x, 6.3, 22.80), PI, 2.3, 2.6, "f02_cortina_alta", 1.0)
		luz(Vector3(x, 3.0, 21.2), Color("cfe0ee"), 0.55, 6.0)
	# degraus de pedra por onde ela chega (E8)
	var pedra := pbr("rock_wall_08", 2.0, Color("b8ab94"))
	var poco := liso(Color("0c0b0a"), 1.0)
	for q: Array in [[Vector3(5.1, 0.1, 5.1), Vector3(7.5, -3.0, 17.5)], [Vector3(0.12, 3.0, 5.2), Vector3(4.94, -1.52, 17.5)], [Vector3(0.12, 3.0, 5.2), Vector3(10.06, -1.52, 17.5)], [Vector3(5.2, 3.0, 0.12), Vector3(7.5, -1.52, 20.06)]]:
		caixa(q[0], q[1], pedra if (q[0] as Vector3).y > 1.0 else poco, false)
	for i in 14:
		caixa(Vector3(4.9, 0.20, 0.42), Vector3(7.5, -0.12 - i * 0.2, 15.25 + i * 0.34), pedra, false, Vector3(0, 0.02 * sin(i * 2.0), 0))
		if i > 1:
			caixa(Vector3(4.9, 0.02, 0.36), Vector3(7.5 + 0.2 * sin(i), -0.012 - i * 0.2, 15.25 + i * 0.34), areia, false, Vector3(0, 0.05 * sin(i * 3.0), 0.01))
	_balaustrada(Vector3(4.9, 0, 15.0), Vector3(4.9, 0, 20.1), true, true)
	_balaustrada(Vector3(10.1, 0, 15.0), Vector3(10.1, 0, 20.1), true, true)
	_balaustrada(Vector3(4.9, 0, 20.1), Vector3(10.1, 0, 20.1), false, false)
	bloqueio(Vector3(5.0, 1.3, 0.2), Vector3(7.5, 0.6, 15.1), Vector3.ZERO, true)
	luz(Vector3(7.5, -1.4, 17.2), Color("6a84b8"), 0.9, 4.0)
	passagem("E8", Vector3(7.5, 0.95, 14.55), Vector3(4.4, 1.6, 0.7), "DEGRAUS DE PEDRA — DESCER", Vector3(7.5, 0.05, 13.2), 0.0, Vector3(0.18, 2.15, 17.6), PI * 0.5)
	ponto("inicio", Vector3(7.5, 0.05, 13.2), 0.0)
	# salas de estar em tapetes, carrinho de malas, relógio, palmeiras
	for q: Array in [[Vector3(11.6, 0, 3.6), 0.0], [Vector3(32.2, 0, 13.2), PI * 0.5]]:
		var c: Vector3 = q[0]
		var b := _b(q[1])
		_chao(c.x - 2.3, c.z - 2.0, c.x + 2.3, c.z + 2.0, 0.0, _estampa("carpete_p", 1.1), 0.014)
		modelo("Sofa_01", c + b * Vector3(0, 0, -1.55), q[1])
		modelo("ArmChair_01", c + b * Vector3(-1.75, 0, 0.1), float(q[1]) + PI * 0.5 - 0.2)
		modelo("ArmChair_01", c + b * Vector3(1.75, 0, 0.1), float(q[1]) - PI * 0.5 + 0.2)
		modelo("CoffeeTable_01", c + b * Vector3(0, 0, 0.1), float(q[1]))
		por("f02_abajur", c + b * Vector3(-1.75, 0.62, -1.55), 0.0, Vector3.ONE * 1.3)
		modelo("ClassicNightstand_01", c + b * Vector3(-1.75, 0, -1.55), q[1], {"alt": 0.62})
		luz(c + b * Vector3(-1.75, 1.25, -1.45), Color("ffcf8a"), 1.3, 5.0)
	por("f02_carrinho_mala", Vector3(15.6, 0, -6.4), 0.5, Vector3.ONE, "caixa")
	por("f02_carrinho_mala", Vector3(33.6, 0, 20.4), 2.4, Vector3.ONE, "caixa")
	modelo("vintage_grandfather_clock_01", Vector3(39.4, 0, -2.6), -PI * 0.5)
	modelo("ornate_mirror_01", Vector3(39.76, 2.2, 6.2), -PI * 0.5, {"alt": 1.7, "colide": ""})
	for p: Vector3 in [Vector3(1.3, 0, -7.6), Vector3(18.6, 0, -7.9), Vector3(38.6, 0, -7.9), Vector3(38.5, 0, 21.6), Vector3(1.4, 0, 21.6), Vector3(1.2, 0, 4.4), Vector3(2.0, GAL, 21.4), Vector3(38.0, GAL, 21.4), Vector3(18.4, GAL, -7.9)]:
		_palma(p, 0.66)
	# duto da rouparia (E9), que passa por aqui fechado como pilar
	for q: Array in [[36.65, 2.45, 36.65, 3.95], [36.65, 3.95, 38.15, 3.95], [38.15, 3.95, 38.15, 2.45], [38.15, 2.45, 36.65, 2.45]]:
		parede(Vector3(q[0], 0, q[1]), Vector3(q[2], 0, q[3]), GAL - 0.3, 0.06, papel, [], {"rodape": lam, "alt_rodape": 1.3, "cornija": nog})
		parede(Vector3(q[0], GAL, q[1]), Vector3(q[2], GAL, q[3]), 5.5, 0.06, papel, [], {"rodape": lam, "alt_rodape": 1.3, "cornija": nog})
	_placa_h("ROUPA SUJA", Vector3(36.60, 1.6, 3.2), -PI * 0.5, 0.62, 0.075)
	# a muda pendurada
	modelo("ClassicNightstand_01", Vector3(2.6, 0, 15.2), PI * 0.5, {"alt": 0.72})
	var vm := modelo("f02_muda_3", Vector3(2.6, 0.72, 15.2), 0.6, {"colide": "", "esc": 1.7})
	luz(Vector3(2.7, 2.0, 15.4), Color("ffe2b0"), 0.8, 3.2)
	pegar("muda_3", Vector3(2.9, 1.10, 15.2), Vector3(0.9, 1.0, 0.9), vm, _pegou_muda)
	# livro de hóspedes, aberto na estante
	caixa(Vector3(0.44, 1.02, 0.44), Vector3(12.0, 0.51, 16.2), nog, true)
	caixa(Vector3(0.07, 0.74, 1.02), Vector3(12.03, 1.13, 16.2), nog, false, Vector3(0, 0, 1.12))
	_painel_deitado("registro", Vector3(12.055, 1.175, 16.2), PI * 0.5, Vector2(0.92, 0.613), -0.45)
	luz(Vector3(12.8, 2.1, 16.2), Color("ffe2b0"), 0.9, 3.0)
	interagir(Vector3(12.55, 1.2, 16.2), Vector3(0.9, 0.7, 1.0), "LIVRO DE HÓSPEDES — LER", _ler_livro_saguao)
	_elevador_pintado()
	# arandelas e luz embaixo da galeria
	for z: float in [-1.4, 4.4, 11.6, 19.2]:
		_arandela(Vector3(0.18, 2.35, z), PI * 0.5)
		luz(Vector3(1.0, 2.6, z), Color("ffcf8a"), 0.75, 5.2)
	for z: float in [-5.6, 7.6, 14.8, 19.4]:
		_arandela(Vector3(39.78, 2.35, z), -PI * 0.5)
		luz(Vector3(39.0, 2.6, z), Color("ffcf8a"), 0.75, 5.2)
	for x: float in [3.4, 14.6, 22.6, 33.2]:
		_arandela(Vector3(x, 2.5, -8.80), 0.0)
		luz(Vector3(x, 2.7, -7.8), Color("ffcf8a"), 0.75, 5.5)
	for q: Array in [[5.2, -8.81, 0.0], [11.2, -8.81, 0.0], [17.4, -8.81, 0.0], [38.4, -8.81, 0.0]]:
		_arandela(Vector3(q[0], GAL + 1.95, q[1]), q[2])
		luz(Vector3(q[0], GAL + 2.2, float(q[1]) + 1.0), Color("ffcf8a"), 0.7, 5.0)
	for z: float in [4.5, 11.5, 18.0]:
		_arandela(Vector3(0.18, GAL + 1.95, z), PI * 0.5)
		_arandela(Vector3(39.78, GAL + 1.95, z), -PI * 0.5)
		luz(Vector3(1.2, GAL + 2.2, z), Color("ffcf8a"), 0.7, 5.0)
		luz(Vector3(38.8, GAL + 2.2, z), Color("ffcf8a"), 0.7, 5.0)
	particulas("poeira", Vector3(20.0, 4.5, 8.0), Vector3(30.0, 8.0, 26.0), 140)
	zona("h1", Vector3(20.0, 5.35, 7.0), Vector3(40.0, 10.7, 32.0), {"piso": "tile", "eco": [0.88, 0.42, 0.03, 0.85], "amb": "amb_hotel", "amb_db": -15.0})


## Imagem deitada (livro, papel em cima da mesa). inclina = graus em radianos para quem lê, virado para -yaw.
func _painel_deitado(arq: String, em: Vector3, yaw: float, tam: Vector2, inclina := 0.0) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = tam
	return malha(q, Transform3D(_b(yaw) * Basis(Vector3.RIGHT, -PI * 0.5 - inclina), em), imagem(TEX_H % arq))


func _elevador_pintado() -> void:
	var nog := _nog()
	caixa(Vector3(0.10, 3.1, 2.8), Vector3(38.62, 1.55, 11.0), nog, true)
	_painel("elevador", Vector3(38.565, 1.52, 11.0), -PI * 0.5, Vector2(2.7, 3.0))
	caixa(Vector3(0.06, 2.8, 1.6), Vector3(39.76, 1.4, 11.0), liso(Color("060606"), 0.95), false)
	# lona no chão, latas, pincel e o aviso
	var lona := QuadMesh.new()
	lona.size = Vector2(1.6, 3.4)
	malha(lona, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(37.7, 0.017, 11.1)), imagem("res://assets/fita02/tex/hot_lona.png", 0.0, true)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for q: Array in [[38.1, 9.9, "c49a4e"], [37.8, 10.2, "8a6a3a"], [38.2, 12.3, "5c4630"]]:
		cilindro(0.09, 0.21, Vector3(q[0], 0.115, q[1]), liso(Color("a9adb0"), 0.35, 0.6), false)
		cilindro(0.082, 0.01, Vector3(q[0], 0.215, q[1]), liso(Color(q[2]), 0.2), false)
	caixa(Vector3(0.26, 0.018, 0.045), Vector3(37.7, 0.028, 11.9), liso(Color("8a5a34"), 0.6), false, Vector3(0, 0.7, 0))
	modelo("lab_wet_floor_sign", Vector3(37.2, 0, 12.5), -1.9, {"colide": ""})
	luz(Vector3(37.4, 3.3, 11.0), Color("ffe0b0"), 1.5, 4.8)
	passagem("E14", Vector3(39.25, 1.15, 11.0), Vector3(0.8, 1.9, 1.5), "PASSAGEM ATRÁS DO ELEVADOR — ENTRAR", Vector3(39.15, 0.05, 13.2), PI)
	marca(Vector3(39.78, 2.15, 13.4), -PI * 0.5, "para_k", 0.8)
	_placa_h("SAÍDA DE SERVIÇO", Vector3(39.78, 2.9, 11.0), -PI * 0.5, 0.9, 0.09)


func _pegou_muda() -> void:
	main.falas([["Uma muda de trepadeira, num vaso de mesa. Cada pedaço nasce do pedaço de trás, com uns dentinhos na beira.", 3.4], ["Tirei do saguão. O hotel nem notou.", 2.4]])
	_atualizar_objetivo()


func _ler_livro_saguao() -> void:
	main.tocar("papel", -14.0)
	main.anotar("livro_saguao", "Livro de hóspedes do saguão: o mesmo nome em todas as linhas, a mesma letra. Oribela Narciso. A última linha está em branco.")
	await main.ler("Livro de hóspedes", "Um livro enorme, aberto numa estante de madeira. Todas as linhas estão preenchidas com o mesmo nome, na mesma letra torta:\n\n    Oribela Narciso\n    Oribela Narciso\n    Oribela Narciso\n\nPágina atrás de página. É a minha letra. Eu nunca escrevi nesse livro.\n\nA última linha está em branco, esperando.", [], {"papel": "papel_velho", "letra": "mao"})


const BALCAO := Vector3(11.7, 0.0, -17.55)


func _recepcao() -> void:
	var papel := _estampa("papel_v", 1.6, "painted_plaster_wall")
	var nog := _nog()
	var lam := _lambri()
	var lat := _latao()
	var o := {"rodape": lam, "alt_rodape": 1.15, "cornija": nog}
	parede(Vector3(0, 0, -19), Vector3(20, 0, -19), 5.0, 0.3, papel, [], o)
	parede(Vector3(20, 0, -19), Vector3(20, 0, -9), 5.0, 0.3, papel, [], o)
	parede(Vector3(0, 0, -9), Vector3(0, 0, -19), 5.0, 0.3, papel, [], o)
	_caixotoes(0, -19, 20, -9, 5.0, 3.3, gesso(), nog, 0.24)
	_chao(0.15, -18.85, 19.85, -9.17, 0.0, pbr("herringbone_parquet", 1.4, Color("c49a70")), 0.010)
	_chao(5.4, -15.2, 14.6, -9.0, 0.0, _estampa("carpete_v", 1.2), 0.018)
	for s: float in [-1.0, 1.0]:
		por("f02_cortina_alta", Vector3(9.0 + s * 3.15, 0, -9.24), PI, Vector3(0.42, 0.80, 1.0))
	por("f02_balcao_hotel", Vector3(9.95, 0, -16.5), 0.0, Vector3.ONE, "caixa")
	caixa(Vector3(9.4, 1.0, 0.42), Vector3(9.95, 0.5, -18.62), nog, true)
	caixa(Vector3(9.5, 0.05, 0.48), Vector3(9.95, 1.02, -18.60), pbr("marble_01", 1.4, Color("e9dfca"), {"rug": 0.35}), false)
	for x: float in [6.8, 9.95, 13.1]:
		por("f02_chaveiro", Vector3(x, 1.05, -18.70))
	_placa_h("RECEPÇÃO", Vector3(9.95, 3.62, -18.80), 0.0, 1.8, 0.24)
	modelo("vintage_telephone_wall_clock", Vector3(15.9, 2.1, -18.82), 0.0, {"colide": "", "alt": 0.7})
	modelo("f02_campainha", Vector3(9.0, 1.13, -16.25), 0.0, {"alt": 0.10, "colide": ""})
	_placa_h("CAMPAINHA", Vector3(9.0, 1.155, -16.06), 0.0, 0.24, 0.026)
	interagir(Vector3(9.0, 1.28, -16.15), Vector3(0.7, 0.45, 0.6), "CAMPAINHA — TOCAR", _tocar_campainha)
	caixa(Vector3(0.98, 0.035, 0.66), Vector3(11.5, 1.148, -16.42), liso(Color("4a2c22"), 0.6), false)
	_painel_deitado("assinaturas", Vector3(11.5, 1.169, -16.42), 0.0, Vector2(0.92, 0.613))
	caixa(Vector3(0.010, 0.010, 0.17), Vector3(11.93, 1.178, -16.36), liso(Color("16161c"), 0.3, 0.4), false, Vector3(0, 0.5, 0))
	_area_assinar = interagir(Vector3(11.5, 1.30, -16.2), Vector3(0.95, 0.45, 0.6), "LIVRO DE HÓSPEDES — ASSINAR", _assinar_livro)
	por("f02_telefone", Vector3(12.65, 1.13, -16.55), PI + 0.3)
	for x: float in [7.0, 13.0]:
		por("f02_abajur", Vector3(x, 1.13, -16.6), 0.0, Vector3.ONE * 1.15)
		luz(Vector3(x, 1.75, -16.4), Color("ffcf8a"), 1.3, 5.0)
	for x: float in [2.4, 17.6]:
		modelo("ArmChair_01", Vector3(x, 0, -13.6), PI * 0.5 if x < 9.0 else -PI * 0.5)
		_palma(Vector3(x - 1.2 if x < 9.0 else x + 1.2, 0, -10.6), 0.55)
		_quadro(3 if x < 9.0 else 6, Vector3(0.17 if x < 9.0 else 19.83, 2.6, -13.6), PI * 0.5 if x < 9.0 else -PI * 0.5, 1.7)
	for x: float in [3.2, 16.8]:
		_arandela(Vector3(x, 2.5, -18.83), 0.0)
		luz(Vector3(x, 2.7, -17.9), Color("ffcf8a"), 0.8, 5.0)
	var l := luz(Vector3(9.95, 4.1, -14.2), Color("ffd9a2"), 2.6, 10.0, true)
	l.distance_fade_enabled = false
	por("f02_lustre_hotel", Vector3(9.95, 4.95, -13.0), 0.3, Vector3(0.52, 0.42, 0.52))
	zona("h2", Vector3(10, 2.5, -14), Vector3(20, 5, 10), {"piso": "wood", "eco": [0.35, 0.72, 0.04, 0.55], "amb": "amb_hotel", "amb_db": -20.0})


func _tocar_campainha() -> void:
	if main.trocando or not main.livre():
		return
	main.tocar("chapel_bell", -10.0, 2.4)
	if main.marcado("h2_campainha"):
		main.legenda("Ele continua de perfil, com o fone no ouvido.")
		return
	main.marcar("h2_campainha")
	_at.no_balcao(true)
	await main.esperar(0.1 if main.pressa else 1.5)
	if not is_instance_valid(self) or main.andar != self:
		return
	_at.falar("atendente_1", -2.0)
	await main.ligacao([
		["atendente", "Hotel Oribela, boa noite."],
		["atendente", "Sim. O senhor já está no livro. Todos os senhores já estão no livro."],
		["", "Ele não olhou pra mim. Nem uma vez. Falou só para o telefone."],
		["atendente", "Para receber a chave é preciso assinar. Quem assina o próprio nome fica."],
	], "atendente")
	_at.no_balcao(false)
	main.legenda("O Atendente voltou a ficar de perfil, com o fone no ouvido. O livro de assinaturas está aberto no balcão.", 5.0)
	_atualizar_objetivo()


func _assinar_livro() -> void:
	if main.trocando or not main.livre():
		return
	if main.tem("chave_2"):
		await main.ler("Livro de assinaturas", "A minha linha está lá: um nome que não é meu, na minha letra. O Atendente não olha para mim. Não precisa mais.", [], {"papel": "papel_velho", "letra": "mao"})
		return
	if not main.marcado("h2_campainha"):
		await main.ler("Recepção vazia", "O balcão está vazio. Ninguém atrás dele.\n\nEm cima do mármore, uma campainha de balcão e um livro de assinaturas aberto. Do outro lado da parede, um telefone começa a tocar e para. Começa e para.", [], {"papel": "papel_velho"})
		return
	if not main.marcado("h2_cargos"):
		main.marcar("h2_cargos")
		await main.ler("Livro da recepção", "Alguém passou o dedo em cada nome antes de a tinta secar. Nos cargos, ninguém mexeu.\n\nA última linha está sem nome. O quarto já tem número. O cargo já está escrito.\n\nBailarina.\n\nEu nem sei dançar.", [TEX_H % "assinaturas"], {"papel": "papel_velho", "letra": "mao"})
		main.pista("h2", "k8")
	var op: int = await main.escolher("Assinar o livro de hóspedes", [
		"Oribela Narciso — o meu nome",
		"O nome da plaquinha, o que eu devolvi no Shopping",
		"Deixar a linha em branco",
	], {"texto": "O livro está aberto na minha linha. A caneta está presa por um cordão. Em cima, os dizeres: “quem assina o próprio nome fica”."})
	if op < 0 or op == 2:
		main.legenda("Fechei o livro. Ainda não é hora de assinar.")
		return
	if op == 0:
		main.tocar("erro", -8.0)
		await main.ler("O livro recusa", "Encostei a caneta. A tinta não saiu.\n\nA página ficou quente. Uma voz, do outro lado da parede, repetiu baixinho: “quem assina o próprio nome fica”.\n\nO livro fechou sozinho. Quase caí nessa. Eu não vim pra ficar.", [], {"papel": "papel_velho"})
		return
	# op == 1: o nome da plaquinha
	if not main.tem("placa_nome"):
		main.tocar("erro", -8.0)
		main.legenda("O nome dele ficou no Shopping, na loja de uniformes. Sem a plaquinha, não sei que nome assinar.")
		return
	main.tocar("tecla", -10.0)
	await main.esperar(0.4)
	await main.ler("Assinado", "Tirei a plaquinha do bolso e copiei, letra por letra, o nome que não é meu.\n\nA tinta pegou na hora. A página aceitou a assinatura como quem confere um crachá.\n\nAtrás do balcão, uma gaveta destrancou. Dentro, uma chave de latão com uma etiqueta: 2º ANDAR.", [], {"papel": "papel_velho", "letra": "mao"})
	main.marcar("h2_assinado")
	main.ganhar("chave_2")
	main.tocar("acerto", -8.0)
	main.pista("h2", "l3")
	main.falas([["Peguei a chave. O Atendente continuou de perfil, com o fone no ouvido, como se eu não existisse.", 3.4], ["Quem assina o próprio nome fica. Eu assinei com o nome de outra pessoa. Vamos ver no que dá.", 3.6]])
	_atualizar_objetivo()


func _piano_bar() -> void:
	var papel := _estampa("papel_r", 1.8, "velour_velvet")
	var nog := _nog()
	var lam := _lambri()
	var lat := _latao()
	var o := {"rodape": lam, "alt_rodape": 1.25, "cornija": nog, "moldura": nog, "larg_moldura": 0.16}
	parede(Vector3(-40, 0, 3), Vector3(-0.15, 0, 3), 7.0, 0.3, papel, [{"em": 20.0, "larg": 2.6, "alt": 2.9}], o)
	parede(Vector3(-40, 0, 23), Vector3(-40, 0, 3), 6.2, 0.4, papel, [], o)
	parede(Vector3(0, 0, 23), Vector3(-40, 0, 23), 6.2, 0.4, papel, [], o)
	parede(Vector3(-0.17, 0, 3), Vector3(-0.17, 0, 23), 6.2, 0.06, papel, [{"em": 5.0, "larg": 4.0, "alt": 3.4}], o)
	_caixotoes(-40, 3, 0, 23, 6.0, 4.0, gesso(Color("8a5650")), nog, 0.28)
	_chao(-39.8, 3.15, -0.2, 22.8, 0.0, pbr("herringbone_parquet", 1.6, Color("d2a67c")), 0.010)
	for p: Vector2 in [Vector2(-28.6, 7.0), Vector2(-28.6, 17.6), Vector2(-14.5, 7.0), Vector2(-14.5, 17.0), Vector2(-3.4, 14.6)]:
		por("f02_coluna_media", Vector3(p.x, 0, p.y), 0.0, Vector3(1.0, 1.205, 1.0))
		var fc := CylinderShape3D.new()
		fc.radius = 0.35
		fc.height = 6.0
		solido(fc, Transform3D(Basis.IDENTITY, Vector3(p.x, 3.0, p.y)))
	# palco, cortina, piano de cauda e o fraque vazio
	caixa(Vector3(8.4, 0.36, 11.0), Vector3(-35.6, 0.18, 12.6), pbr("dark_wooden_planks", 1.6, Color("b58a62")), true)
	caixa(Vector3(0.08, 0.05, 11.1), Vector3(-31.38, 0.35, 12.6), lat, false)
	for k in 12:
		esfera(Vector3(0.05, 0.05, 0.05), Vector3(-31.35, 0.22, 7.5 + k * 0.93), liso(Color("ffd9a0"), 0.4, 0.0, 2.6), false)
	pano(Vector2(11.4, 5.3), Vector3(-39.45, 5.75, 12.6), PI * 0.5, null, {"cor": Color("7a1622"), "dobras": 0.10, "forca": 0.012, "atravessa": 0.05})
	var pp := Vector3(-35.6, 0.36, 11.9)
	por("f02_piano", pp, PI * 0.5 + 0.35, Vector3.ONE, "caixa")
	var bp := _b(PI * 0.5 + 0.35)
	por("f02_banco_piano", pp + bp * Vector3(0, 0, 0.92), PI * 0.5 + 0.35)
	por("f02_fraque", pp + bp * Vector3(0, 0, 0.87), PI * 1.5 + 0.35)
	_luva = modelo("f02_luva", pp + bp * Vector3(-0.26, 0.826, 0.385), PI * 1.5 + 0.35, {"bruto": true, "colide": ""})
	_luva.set_meta("casa", _luva.position)
	interagir(pp + bp * Vector3(0.0, 0.95, 1.55), Vector3(1.9, 1.3, 1.9), "PIANO — OLHAR", _olhar_piano)
	_piano_som = som3d("piano_esquerda", pp + Vector3(0, 1.0, 0), -5.0, 26.0, true, true)
	var hol := foco(Vector3(-30.6, 5.7, 14.6), pp + Vector3(0, 0.8, 0), Color("ffe2b0"), 15.0, 12.0, 22.0, true)
	hol.distance_fade_enabled = false
	luz(Vector3(-37.4, 3.2, 9.0), Color("e8606a"), 2.2, 8.0)
	luz(Vector3(-37.4, 3.2, 16.4), Color("e8606a"), 2.2, 8.0)
	# bar
	for i in 6:
		por("f02_balcao_bar", Vector3(-22.0 + i * 2.0, 0, 20.35), PI, Vector3.ONE, "caixa")
		por("f02_estante_bar", Vector3(-22.0 + i * 2.0, 0, 22.52), PI, Vector3.ONE, "caixa")
		if i % 2 == 0:
			luz(Vector3(-21.0 + i * 2.0, 2.4, 21.3), Color("ffc480"), 2.4, 6.0)
	for i in 9:
		por("f02_banqueta", Vector3(-22.4 + i * 1.32, 0, 19.35 + 0.08 * sin(i * 2.0)), i * 1.1, Vector3.ONE, "caixa")
	for q: Array in [[-24.6, 20.8], [-10.2, 20.8]]:
		_palma(Vector3(q[0], 0, q[1]), 0.6)
	# mesinhas com poltronas viradas para o palco
	for q: Array in [[-25.4, 9.4], [-25.4, 14.6], [-21.4, 6.4], [-21.4, 12.0], [-20.6, 16.6], [-17.4, 9.2], [-17.0, 13.8], [-11.6, 5.6], [-11.6, 11.2], [-10.6, 15.6], [-6.6, 17.8], [-5.6, 12.0], [-26.2, 19.6]]:
		var p := Vector3(q[0], 0, q[1])
		por("f02_mesa_bar", p, p.x, Vector3.ONE, "caixa")
		luz(p + Vector3(0, 1.15, 0), Color("ffa878"), 1.3, 4.2)
		for k in 2 + int(absf(p.x)) % 2:
			var a := 0.5 + k * 1.35 + p.z * 0.3
			por("f02_poltrona_bar", p + Vector3(cos(a) * 0.86, 0, sin(a) * 0.86), atan2(-cos(a), -sin(a)) + 0.3 * sin(p.x + k), Vector3.ONE, "caixa")
	for i in 6:
		_quadro(1 + i, Vector3(-37.0 + i * 5.4 + (3.2 if i > 2 else 0.0), 3.0, 3.17), 0.0, 1.5)
	for x: float in [-34.2, -24.0, -13.0, -4.0]:
		_arandela(Vector3(x, 2.5, 3.17), 0.0)
		luz(Vector3(x, 2.8, 4.3), Color("ffb878"), 1.8, 8.0)
	for q: Array in [[-20.6, 9.8], [-8.0, 9.0]]:
		por("f02_lustre_hotel", Vector3(q[0], 5.9, q[1]), 0.2, Vector3(0.60, 0.46, 0.60))
		luz(Vector3(q[0], 3.9, q[1]), Color("ffb878"), 4.2, 15.0, q[0] < -10.0)
	_placa_h("PIANO-BAR", Vector3(0.17, 3.85, 8.0), PI * 0.5, 1.7, 0.22)
	particulas("poeira", Vector3(-33.0, 3.0, 13.0), Vector3(9.0, 5.0, 10.0), 60)
	zona("h3", Vector3(-20, 3, 13), Vector3(40, 6, 20), {"piso": "wood", "eco": [0.55, 0.6, 0.05, 0.7], "amb": "amb_hotel", "amb_db": -22.0})


func _olhar_piano() -> void:
	main.anotar("piano_h3", "Piano-bar: o pianista vago toca só a mão esquerda. A direita está no colo, parada. A música é uma canção de caixinha que eu conheço de algum lugar.")
	await main.ler("O pianista", "O banquinho range e ninguém senta nele. Mesmo assim tem alguém tocando: o paletó está vazio, a cabeça está baixa, e só a mão esquerda anda pelo teclado.\n\nA direita está no colo, parada, com os dedos abertos por cima de nada.\n\nA música é uma canção de caixinha de música. Eu conheço essa música. Não sei de onde, e isso é o pior.", [], {"papel": "papel_velho", "letra": "mao"})


func _restaurante() -> void:
	var papel := _estampa("papel_c", 2.0, "painted_plaster_wall", {"tinta": Color("e6d3b8")})
	var nog := _nog()
	var lam := _lambri()
	var lat := _latao()
	var o := {"rodape": lam, "alt_rodape": 1.25, "cornija": nog}
	parede(Vector3(-40, 0, 3), Vector3(-40, 0, -23), 7.2, 0.4, papel, [], o)
	parede(Vector3(-40, 0, -23), Vector3(0, 0, -23), 7.2, 0.4, papel, [], o)
	parede(Vector3(-0.17, 0, -23), Vector3(-0.17, 0, 3), 7.2, 0.06, papel, [], o)
	parede(Vector3(0, 0, -23), Vector3(0, 0, -19), 7.2, 0.3, papel)
	_caixotoes(-40, -23, 0, 3, 7.0, 4.4, gesso(), nog, 0.3)
	_chao(-39.8, -22.8, -0.2, 2.85, 0.0, _estampa("carpete_p", 1.3), 0.012)
	# oitenta mesas postas
	for i in 10:
		for j in 8:
			var p := Vector3(-37.6 + i * 3.62, 0, -21.3 + j * 2.86)
			if j == 7 and i in [2, 3, 4, 5, 8, 9]:
				continue
			_mesa_rest(p, i * 0.7 + j)
	for q: Array in [[-2.4, -20.2], [-2.4, -16.6], [-2.4, -13.0], [-2.4, -9.4], [-2.4, -5.8], [-2.4, -2.2]]:
		_mesa_rest(Vector3(q[0], 0, q[1]), float(q[1]))
	# mesa reservada para cinco: quatro taças usadas e uma virada
	var mr := Vector3(-27.0, 0, 0.6)
	por("f02_mesa_posta", mr, 0.4, Vector3(1.32, 1.0, 1.32))
	bloqueio(Vector3(1.9, 0.8, 1.9), mr + Vector3(0, 0.4, 0))
	for k in 5:
		var a := -PI * 0.5 + k * TAU / 5.0
		por("f02_cadeira_rest", mr + Vector3(cos(a) * 1.42, 0, sin(a) * 1.42), atan2(-cos(a), -sin(a)), Vector3.ONE, "caixa")
	caixa(Vector3(0.40, 0.17, 0.015), mr + Vector3(0.0, 0.86, 0.30), liso(Color("f4ecd8"), 0.8), false, Vector3(-0.25, 0, 0))
	placa("RESERVADO\nCINCO LUGARES", mr + Vector3(0.0, 0.86, 0.312), 0.0, 0.115, Color("6a2028"), "Cinzel").rotation.x = -0.25
	luz(mr + Vector3(0, 2.3, 0), Color("ffe2b0"), 1.8, 4.2)
	interagir(mr + Vector3(0, 1.05, 0.95), Vector3(1.6, 0.8, 0.9), "MESA RESERVADA — OLHAR", _olhar_reservada)
	for x: float in [-8.35, -5.85]:
		por("f02_aparador", Vector3(x, 0, 2.2), PI, Vector3.ONE, "caixa")
	luz(Vector3(-7.1, 2.4, 1.6), Color("ffe2b0"), 1.8, 5.0)
	interagir(Vector3(-7.0, 1.2, 1.3), Vector3(3.8, 0.9, 0.8), "TRAVESSA DE CENOURA — OLHAR", _olhar_cenoura)
	caixa(Vector3(0.05, 1.25, 0.05), Vector3(-17.2, 0.62, 2.0), lat, true)
	caixa(Vector3(0.62, 0.86, 0.03), Vector3(-17.2, 1.55, 1.98), nog, false, Vector3(0.0, PI, 0))
	_painel("cardapio", Vector3(-17.2, 1.55, 1.955), PI, Vector2(0.56, 0.784))
	luz(Vector3(-17.2, 2.4, 1.2), Color("ffe2b0"), 0.9, 2.6)
	interagir(Vector3(-17.2, 1.4, 1.65), Vector3(0.8, 0.9, 0.6), "CARDÁPIO — LER", _ler_cardapio)
	for z: float in [-19.0, -12.4, -5.8]:
		_janela(Vector3(-39.79, 1.4, z), PI * 0.5, 2.5, 2.82, "f02_cortina_alta", 1.4)
		luz(Vector3(-38.2, 2.8, z), Color("cfe0ee"), 0.6, 6.5)
	for i in 5:
		_janela(Vector3(-35.4 + i * 7.6, 1.4, -22.79), 0.0, 2.5, 2.82, "f02_cortina_alta", 1.4)
		luz(Vector3(-35.4 + i * 7.6, 2.8, -21.2), Color("cfe0ee"), 0.6, 6.5)
		if i < 4:
			_quadro(2 + i, Vector3(-31.6 + i * 7.6, 3.0, -22.79), 0.0, 1.7)
	for q: Array in [[-32.0, -16.6], [-20.0, -16.6], [-8.0, -16.6], [-32.0, -5.6], [-20.0, -5.6], [-8.0, -5.6]]:
		por("f02_lustre_hotel", Vector3(q[0], 6.9, q[1]), 0.2, Vector3(0.74, 0.62, 0.74))
		luz(Vector3(q[0], 4.2, q[1]), Color("ffd49a"), 2.3, 11.5, q[0] == -20.0)
	zona("h4", Vector3(-20, 3.5, -10), Vector3(40, 7, 26), {"piso": "carpet", "eco": [0.62, 0.55, 0.03, 0.7], "amb": "amb_hotel", "amb_db": -23.0})


func _mesa_rest(p: Vector3, giro: float) -> void:
	por("f02_mesa_posta", p, giro)
	bloqueio(Vector3(1.35, 0.8, 1.35), p + Vector3(0, 0.4, 0))
	for k in 4:
		var a := giro + k * PI * 0.5
		por("f02_cadeira_rest", p + Vector3(sin(a), 0, cos(a)) * (1.02 + 0.10 * absf(sin(p.x * 3.0 + k * 2.0 + p.z))), a + PI + 0.12 * sin(p.x + k * 5.0))


func _olhar_reservada() -> void:
	main.anotar("mesa_reservada", "Restaurante: mesa redonda reservada para cinco. Quatro copos usados, um virado. O cartão não tem nome de ninguém.")
	await main.ler("Mesa reservada para cinco", "Uma mesa redonda fora da fileira, com uma placa: RESERVADO · 5.\n\nCinco pratos postos. Quatro copos têm marca de boca. O quinto está virado de boca para baixo, como quem não quis beber.\n\nNos cartõezinhos de lugar, o mesmo nome nas cinco cadeiras. Não é o meu. É o nome que eu devolvi no Shopping.", [], {"papel": "papel_velho", "letra": "mao"})


func _olhar_cenoura() -> void:
	await main.ler("Cenoura dourada", "Travessas de inox, cada uma com uma dúzia de cenouras do mesmo tamanho, do mesmo laranja.\n\nO cheiro é de cenoura. O gosto, quando eu encosto o dedo, é de nada.\n\nÉ o único prato do cardápio. Faz sentido: num hotel onde ninguém come, um prato só já é banquete.", [], {"papel": "papel_branco"})


func _ler_cardapio() -> void:
	main.tocar("papel", -14.0)
	await main.ler("Cardápio", "HOTEL ORIBELA — SERVIÇO DE SALA\n\nEntrada: cenoura dourada.\nPrato principal: cenoura dourada.\nGuarnição: cenoura dourada.\nSobremesa: cenoura dourada.\n\nObservação, em letra menor: “não deixe sobrar”.", [], {"papel": "papel_branco", "letra": "mao"})


# ================================================================= 2º ANDAR — TAPETE VERMELHO
func _segundo() -> void:
	var furo := [Rect2(KX0, KZ0, 14.0, 10.6)]
	_laje(Y1, pbr("concrete_floor_02", 3.0, Color("a89c86")), furo + [Rect2(36.65, 2.45, 1.5, 1.5)])
	var y := Y1
	var h := 3.4
	var papel := _estampa("papel_v", 1.4, "painted_plaster_wall")
	var o := {"rodape": _lambri(), "alt_rodape": 1.02, "cornija": _nog()}
	teto(-38.2, -9.1, 38.2, 22.2, y + 3.36, forro(), 0.04)
	# tapete dos corredores, com barra dourada
	var tap := _estampa("carpete_v", 1.25)
	var bor := liso(Color("c2953f"), 0.85)
	var esc := liso(Color("3a0a12"), 0.95)
	for q: Array in [[-38.0, -1.4, 38.0, 1.4], [-18.9, 1.4, -16.1, 15.1], [6.1, 1.4, 8.9, 15.1], [24.1, -9.0, 26.9, -1.4], [24.1, 1.4, 26.9, 15.1], [-38.0, 15.1, 26.9, 17.9]]:
		_chao(q[0], q[1], q[2], q[3], y, tap, 0.014)
		var ao_longo: bool = float(q[2]) - float(q[0]) > float(q[3]) - float(q[1])
		for s in 2:
			for k in 2:
				var d := 0.12 + 0.07 * k
				var m: Material = esc if k == 0 else bor
				if ao_longo:
					var z := float(q[1]) + d if s == 0 else float(q[3]) - d
					_chao(q[0], z - 0.03, q[2], z + 0.03, y, m, 0.017)
				else:
					var x := float(q[0]) + d if s == 0 else float(q[2]) - d
					_chao(x - 0.03, q[1], x + 0.03, q[3], y, m, 0.017)
	# paredes que não são de quarto
	for q: Array in [[18, -1.5, 24, -1.5], [27, -1.5, 38, -1.5], [-38, 1.5, -38, -1.5], [38, -1.5, 38, 1.5], [38, 1.5, 27, 1.5], [24, -9, 24, -1.5], [27, -1.5, 27, -9], [27, 11.5, 27, 18], [27, 18, 24, 18], [-38, 18, -38, 15]]:
		parede(Vector3(q[0], y, q[1]), Vector3(q[2], y, q[3]), h, 0.22, papel, [], o)
	# [x0, z0, x1, z1, número, lado da porta, centro da porta, tema ou "" (trancado), paredes que constrói]
	for q: Array in [
		[-38, -8.5, -30, -1.5, "201", "s", -34, "", "nsew"], [-30, -8.5, -22, -1.5, "202", "s", -26, "certo", "nse"],
		[-22, -8.5, -14, -1.5, "203", "s", -18, "", "nse"], [-14, -8.5, -6, -1.5, "204", "s", -10, "fones", "nse"],
		[-6, -8.5, 2, -1.5, "205", "s", -2, "", "nse"], [2, -8.5, 10, -1.5, "206", "s", 6, "avesso", "nse"],
		[10, -8.5, 18, -1.5, "207", "s", 14, "barraca", "nse"],
		[-38, 1.5, -29, 8.5, "208", "n", -33.5, "", "nsew"], [-29, 1.5, -19, 8.5, "209", "n", -24, "malas", "nse"],
		[-16, 1.5, -7, 8.5, "210", "n", -11.5, "", "nsew"], [-7, 1.5, 1, 8.5, "211", "n", -3, "praia", "nse"],
		[1, 1.5, 6, 8.5, "212", "n", 3.5, "camas", "nse"], [9, 1.5, 17, 8.5, "213", "n", 13, "", "nsew"],
		[17, 1.5, 24, 8.5, "214", "n", 20.5, "banheira", "nse"],
		[-38, 8.5, -19, 15, "215", "e", 11.5, "", "sew"], [-16, 8.5, -6, 15, "216", "w", 11.5, "cadeiras", "sew"],
		[-6, 8.5, 6, 15, "217", "e", 11.5, "corredor", "se"], [9, 8.5, 17, 15, "218", "w", 11.5, "", "sew"],
		[17, 8.5, 24, 15, "219", "e", 11.5, "", "se"],
		[-38, 18, -30, 22, "220", "n", -34, "relogios", "nsew"], [-30, 18, -22, 22, "221", "n", -26, "", "nse"],
		[-22, 18, -14, 22, "222", "n", -18, "uniformes", "nse"], [-14, 18, -6, 22, "223", "n", -10, "", "nse"],
		[-6, 18, 2, 22, "224", "n", -2, "certo", "nse"], [2, 18, 10, 22, "225", "n", 6, "", "nse"],
		[10, 18, 17, 22, "226", "n", 13.5, "crianca", "nse"], [17, 18, 24, 22, "227", "n", 20.5, "", "nsew"]]:
		_quarto_h(q[0], q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8])
	_corredores()
	_rouparia()
	zona("h5", Vector3(0, Y1 + 1.7, 0), Vector3(80, 3.4, 46), {"piso": "carpet", "eco": [0.42, 0.68, 0.03, 0.55], "amb": "amb_hotel", "amb_db": -14.0})
	zona("h6", Vector3(14, Y1 + 1.7, -5.0), Vector3(8, 3.4, 7), {"piso": "carpet", "eco": [0.22, 0.82, 0.02, 0.4], "amb": "amb_hotel", "amb_db": -26.0})
	zona("h9", Vector3(32.5, Y1 + 1.7, 6.5), Vector3(11, 3.4, 10), {"piso": "wood", "eco": [0.3, 0.78, 0.03, 0.45], "amb": "amb_hotel", "amb_db": -26.0})


func _corredores() -> void:
	var y := Y1
	# arandelas aos pares e a luz delas; algumas queimadas, para o corredor ter trechos escuros
	for x: float in [-30.0, -22.0, -6.0, 2.0, 10.0, 18.6, 21.4, 29.4, 34.6]:
		_arandela(Vector3(x, y + 1.95, -1.38), 0.0)
	for x: float in [-28.9, -20.4, -14.4, -7.0, 1.0, 9.8, 16.8, 30.6, 35.2]:
		_arandela(Vector3(x, y + 1.95, 1.38), PI)
	for x: float in [-36.4, -28.6, -21.0, -12.6, -3.0, 4.6, 11.4, 20.4]:
		_arandela(Vector3(x, y + 1.95, 15.12), 0.0)
	for x: float in [-30.0, -22.0, -14.0, -6.0, 2.0, 10.0, 17.0]:
		_arandela(Vector3(x, y + 1.95, 17.88), PI)
	for q: Array in [[-18.88, 5.0, 0.5], [-18.88, 9.2, 0.5], [-16.12, 5.0, -0.5], [-16.12, 9.2, -0.5], [6.12, 5.0, 0.5], [6.12, 9.4, 0.5], [6.12, 13.4, 0.5], [8.88, 5.0, -0.5], [8.88, 9.2, -0.5], [24.12, -5.4, 0.5], [24.12, 5.0, 0.5], [24.12, 9.2, 0.5], [26.88, -7.0, -0.5], [26.88, 3.4, -0.5], [26.88, 9.4, -0.5], [26.88, 13.4, -0.5]]:
		_arandela(Vector3(q[0], y + 1.95, q[1]), PI * float(q[2]))
	for x: float in [-34.0, -26.4, -9.6, -2.0, 6.4, 14.0, 20.4, 30.0, 36.0]:
		luz(Vector3(x, y + 2.35, 0.0), Color("ffcb84"), 1.55, 6.6, x == 14.0 or x == -9.6)
	for x: float in [-34.0, -25.0, -16.6, 0.0, 8.0, 17.6]:
		luz(Vector3(x, y + 2.35, 16.5), Color("ffcb84"), 1.45, 6.6)
	for q: Array in [[-17.5, 6.6], [7.5, 4.6], [7.5, 11.4], [25.5, -5.4], [25.5, 5.0], [25.5, 12.4]]:
		luz(Vector3(q[0], y + 2.35, q[1]), Color("ffcb84"), 1.45, 6.2)
	# telefones: nas pontas e nos cruzamentos
	_telefone(Vector3(-37.88, y, 0.0), PI * 0.5, 1)
	_telefone(Vector3(-14.0, y, -1.38), 0.0, 1)
	_telefone(Vector3(37.88, y, 0.0), -PI * 0.5, 1)
	_telefone(Vector3(-17.5, y, 17.88), PI, 1)
	_telefone(Vector3(7.5, y, 17.88), PI, 1)
	_telefone(Vector3(-37.88, y, 16.5), PI * 0.5, 1)
	_telefone(Vector3(26.88, y, 16.5), -PI * 0.5, 1)
	_telefone(Vector3(26.88, y, -3.6), -PI * 0.5, 1)
	for q: Array in [[-37.88, 0.0, PI * 0.5, 7], [-14.0, -1.38, 0.0, 8], [37.88, 0.0, -PI * 0.5, 4], [-17.5, 17.88, PI, 3], [7.5, 17.88, PI, 5], [-37.88, 16.5, PI * 0.5, 2], [26.88, 16.5, -PI * 0.5, 1]]:
		_quadro(q[3], Vector3(q[0], y + 1.75, q[1]), q[2], 1.0)
	# coisas deixadas do lado de fora das portas
	for q: Array in [[-25.1, -1.12, 0.3], [-11.2, 1.1, 2.0], [4.9, 1.12, 3.0], [-9.0, 17.6, 1.2], [21.6, 17.62, 2.7]]:
		por("f02_bandeja_servico", Vector3(q[0], y + 0.016, q[1]), q[2])
	for q: Array in [[-33.2, -1.15, 0.1], [13.0, 1.18, 3.3], [-26.8, 17.64, 3.0]]:
		por("f02_sapato", Vector3(q[0], y + 0.016, q[1]), q[2])
	por("f02_carrinho_limpeza", Vector3(29.6, y + 0.016, 0.98), 0.0, Vector3.ONE, "caixa")
	por("f02_carrinho_limpeza", Vector3(-24.2, y + 0.016, 17.4), PI, Vector3.ONE, "caixa")
	_painel("planta", Vector3(24.12, y + 1.62, -7.4), PI * 0.5, Vector2(0.90, 0.64))
	caixa(Vector3(0.02, 0.70, 0.96), Vector3(24.115, y + 1.62, -7.4), _latao(), false)
	interagir(Vector3(24.4, y + 1.55, -7.4), Vector3(0.6, 0.8, 1.0), "PLANTA DO ANDAR — LER", _ler_planta)


func _ler_planta() -> void:
	main.tocar("papel", -14.0)
	await main.ler("Em caso de fogo, use a escada", "Uma planta do 2º andar, numa moldura de latão. Vinte e sete quartos, um corredor que dá a volta em tudo e uma rouparia.\n\nEstá marcado onde eu estou.", [TEX_H % "planta"], {"papel": "papel_branco"})


## Um quarto. lado = parede da porta; em = centro da porta nessa parede; tema "" = trancado.
func _quarto_h(x0: float, z0: float, x1: float, z1: float, n: String, lado: String, em: float, tema: String, paredes: String) -> void:
	var y := Y1
	var m := _estampa("papel_v", 1.4, "painted_plaster_wall")
	var o := {"rodape": _lambri(), "alt_rodape": 1.02, "cornija": _nog()}
	var vao := func(d: float) -> Array: return [{"em": d, "larg": 1.0, "alt": 2.13}]
	if "n" in paredes or lado == "n":
		parede(Vector3(x0, y, z0), Vector3(x1, y, z0), 3.4, 0.22, m, vao.call(em - x0) if lado == "n" else [], o)
	if "e" in paredes or lado == "e":
		parede(Vector3(x1, y, z0), Vector3(x1, y, z1), 3.4, 0.22, m, vao.call(em - z0) if lado == "e" else [], o)
	if "s" in paredes:
		parede(Vector3(x1, y, z1), Vector3(x0, y, z1), 3.4, 0.22, m, vao.call(x1 - em) if lado == "s" else [], o)
	if "w" in paredes:
		parede(Vector3(x0, y, z1), Vector3(x0, y, z0), 3.4, 0.22, m, vao.call(z1 - em) if lado == "w" else [], o)
	var dp: Vector3 = {"n": Vector3(em, y, z0), "s": Vector3(em, y, z1), "e": Vector3(x1, y, em), "w": Vector3(x0, y, em)}[lado]
	var od := {"nome": "QUARTO " + n}
	if tema == "":
		od["tranca"] = func() -> bool: return false
		od["aviso"] = ["Trancada. Do outro lado, um telefone toca e ninguém atende.", "Trancada. Alguém do outro lado parou de andar.", "Trancada. Tem uma luz acesa por baixo da porta.", "Trancada. Encostei o ouvido. Estão discando."][int(n) % 4]
	var pt := _porta_h(dp, "x" if lado in ["n", "s"] else "z", n, od)
	if tema == "":
		caixa(Vector3(0.9, 0.012, 0.03) if lado in ["n", "s"] else Vector3(0.03, 0.012, 0.9), dp + Vector3(0, 0.012, 0), liso(Color("ffd9a0"), 0.5, 0.0, 1.2 if int(n) % 3 == 0 else 0.0), false)
		return
	# quadro local: origem no meio da parede da porta, -Z para dentro do quarto
	var yaw: float = {"s": 0.0, "n": PI, "e": PI * 0.5, "w": -PI * 0.5}[lado]
	var c0: Vector3 = {"n": Vector3((x0 + x1) * 0.5, y, z0), "s": Vector3((x0 + x1) * 0.5, y, z1), "e": Vector3(x1, y, (z0 + z1) * 0.5), "w": Vector3(x0, y, (z0 + z1) * 0.5)}[lado]
	var larg := x1 - x0 if lado in ["n", "s"] else z1 - z0
	var prof := z1 - z0 if lado in ["n", "s"] else x1 - x0
	_chao(x0 + 0.11, z0 + 0.11, x1 - 0.11, z1 - 0.11, y, pbr("dirty_carpet", 1.6, Color("d2e0cc") if int(n) % 2 else Color("ecd2b4")), 0.010)
	var guardado := _monte
	_monte = {}
	var n0 := get_child_count()
	_mobiliar(n, tema, c0, yaw, larg, prof)
	despejar()
	_monte = guardado
	var nos: Array[Node3D] = []
	for i in range(n0, get_child_count()):
		var q := get_child(i)
		if q is Node3D and not (q is CollisionObject3D or q is AudioStreamPlayer3D):
			q.set_meta("quarto", true)
			(q as Node3D).visible = false
			nos.append(q)
	_quartos.append({"ret": Rect2(x0, z0, x1 - x0, z1 - z0), "y": y, "porta": pt, "nos": nos, "n": n, "frente": dp + _b(yaw) * Vector3(0, 0, 0.85), "on": false})


func _mobiliar(n: String, tema: String, c0: Vector3, yaw: float, larg: float, prof: float) -> void:
	var b := _b(yaw)
	var q := func(x: float, y_: float, z: float) -> Vector3: return c0 + b * Vector3(x, y_, z)
	var w := larg * 0.5
	var completo: bool = tema in ["certo", "fones", "avesso", "barraca"]
	luz(q.call(0, 2.55, -prof * 0.5), Color("ffdcae") if tema != "praia" else Color("fff2dc"), 1.7, maxf(larg, prof) * 0.95, tema in ["fones", "banheira", "cadeiras"])
	cilindro(0.24, 0.07, q.call(0, 3.31, -prof * 0.5), liso(Color("fff0d0"), 0.4, 0.0, 1.8), false)
	if tema == "avesso":                       # tudo certo, só que no teto
		_padrao(q.call(0, 3.35, 0), yaw, larg, prof, true)
		luz(q.call(-w + 1.1, 2.4, -prof * 0.55), Color("ffc98a"), 1.0, 4.0)
		modelo("vintage_suitcase", q.call(1.2, 0, -3.4), 0.5)
		interagir(q.call(0, 1.6, -prof * 0.5), Vector3(2.4, 1.6, 2.4), "O TETO — OLHAR", _olhar_avesso)
		return
	if completo:
		_padrao(c0, yaw, larg, prof, false)
	match tema:
		"certo":
			por("f02_telefone", q.call(-w + 1.5, 0.64, -prof * 0.55 + 0.1), 0.9)
		"fones":
			var g := RandomNumberGenerator.new()
			g.seed = 204
			for i in 46:
				var px := g.randf_range(-w + 0.4, w - 0.9)
				var pz := g.randf_range(-prof + 0.5, -1.5)
				var cama := px < -w + 2.3 and absf(pz + prof * 0.55) < 0.95
				por("f02_telefone", q.call(px, 0.60 if cama else 0.012, pz), g.randf() * TAU)
			var sf := som3d("tel_toca", q.call(0.6, 0.3, -prof * 0.6), -14.0, 7.0, true, true)
			if sf != null:
				sf.bus = &"SFX"
			interagir(q.call(0.4, 0.7, -2.2), Vector3(2.0, 1.0, 1.0), "QUARENTA E SEIS TELEFONES — OLHAR", _olhar_fones)
		"barraca":
			_quarto_207(c0, yaw, larg, prof)
		"malas":
			var g2 := RandomNumberGenerator.new()
			g2.seed = 209
			for i in 26:
				var a := i * 2.4
				var r := 2.5 * sqrt((i % 14 + 0.5) / 14.0)
				modelo("vintage_suitcase", q.call(cos(a) * r, 0.0 if i < 14 else 0.42, -prof * 0.55 + sin(a) * r * 0.8), g2.randf() * TAU, {"colide": "caixa" if i < 14 else ""})
			por("f02_carrinho_mala", q.call(w - 1.2, 0, -1.3), yaw + 0.4, Vector3.ONE, "caixa")
			_janela(q.call(0, 0.85, -prof + 0.12), yaw, 1.9, 2.14, "f02_cortina_q", 0.85)
		"praia":                               # a vista vazou para dentro
			var a0: Vector3 = q.call(-w + 0.12, 0, -0.9)
			var a1: Vector3 = q.call(w - 0.12, 0, -prof + 0.12)
			var fim := a1.z
			_duna(minf(a0.x, a1.x), minf(a0.z, a1.z), maxf(a0.x, a1.x), maxf(a0.z, a1.z), Y1, func(_x: float, z: float) -> float: return 0.03 + 0.30 * smoothstep(prof - 1.2, 0.3, absf(z - fim)), true)
			_painel("vista_l", q.call(0, 1.70, -prof + 0.165), yaw, Vector2(larg - 0.24, 3.28), 0.75)
			modelo("plastic_monobloc_chair_01", q.call(-1.1, 0.14, -prof * 0.62), yaw + PI + 0.3)
			por("f02_bola_praia", q.call(1.5, 0.20, -prof * 0.72), 0.4)
			tubo(PackedVector3Array([q.call(0.5, 0.1, -prof * 0.66), q.call(0.62, 2.1, -prof * 0.68)]), 0.02, liso(Color("f2efe6"), 0.4), false, false, 8)
			for k in 8:
				var a := k * TAU / 8.0
				caixa(Vector3(0.86, 0.02, 0.62), q.call(0.62 + cos(a) * 0.55, 2.06, -prof * 0.68 + sin(a) * 0.55), liso(Color("d8543e") if k % 2 else Color("f6efdf"), 0.8), false, Vector3(0, yaw - a, -0.32))
			interagir(q.call(0, 1.1, -prof * 0.5), Vector3(2.6, 1.2, 1.2), "PRAIA — OLHAR", _olhar_praia)
		"camas":                               # três camas de casal num quarto de cinco metros
			for i in 3:
				por("f02_cama_hotel", q.call(-w + 0.95 + i * (larg - 1.9) * 0.5, 0, -prof + 1.35), yaw, Vector3.ONE, "caixa")
			_quadro(8, q.call(0, 2.2, -prof + 0.12), yaw, 1.3)
			for i in 2:
				por("f02_cama_hotel", q.call(-w + 1.2 + i * 2.5, 0, -prof + 3.85), yaw + PI * (i % 2), Vector3(0.94, 1.0, 0.94), "caixa")
		"banheira":
			_chao_local(q.call(0, 0, -prof * 0.5), yaw, Vector2(larg - 0.3, prof - 0.3), _estampa("ladrilho", 1.2, "", {"rug": 0.3}))
			modelo("ash_clawfoot_tub", q.call(0, 0.02, -prof * 0.52), yaw + 0.25)
			por("f02_cesto_roupa", q.call(w - 1.1, 0.02, -1.4), yaw, Vector3.ONE, "caixa")
			for i in 5:
				por("f02_palmeira_2" if i % 2 else "f02_samambaia", q.call(cos(i * 1.26) * 2.3, 0.02, -prof * 0.52 + sin(i * 1.26) * 1.9), i * 1.3, Vector3.ONE * (0.34 if i % 2 else 1.0))
			_janela(q.call(0, 0.85, -prof + 0.12), yaw, 1.9, 2.14, "f02_cortina_q", 0.85)
		"cadeiras":                            # doze cadeiras viradas para a parede
			for i in 12:
				por("f02_cadeira_rest", q.call(-w + 0.7 + (i % 6) * (larg - 1.4) / 5.0, 0, -prof + 0.95 + (i / 6) * 1.15), yaw + 0.05 * sin(i * 3.0) + PI, Vector3.ONE, "caixa")
			_quadro(8, q.call(0, 1.9, -prof + 0.12), yaw, 2.2)
		"corredor":
			_painel_ou("corredor", q.call(0, 1.69, -prof + 0.165), yaw, Vector2(larg - 0.24, 3.28))
			luz(q.call(0, 2.3, -prof + 2.2), Color("ffe2b4"), 1.8, 5.5)
			modelo("wooden_ladder", q.call(w - 0.8, 0, -prof + 1.0), yaw + 0.5, {"colide": "caixa"})
			for i in 4:
				cilindro(0.09, 0.21, q.call(w - 1.6 + 0.24 * i, 0.12, -prof + 1.5 + 0.1 * (i % 2)), liso(Color("a9adb0"), 0.35, 0.6), false)
		"relogios":
			for i in 11:
				modelo(["ash_grandfather_clock", "vintage_grandfather_clock_01", "asy_longcase_clock"][i % 3], q.call(-w + 0.55 + i * (larg - 1.1) / 10.0, 0, -prof + 0.45), yaw)
			som3d("tique", q.call(0, 1.5, -prof + 0.5), -8.0, 9.0, true, true)
		"uniformes":
			for i in 3:
				por("f02_arara_1", q.call(-2.4 + i * 2.4, 0, -prof + 1.0), yaw, Vector3.ONE, "caixa")
			for i in 6:
				por("f02_uni_atendente", q.call(-w + 0.8 + i * (larg - 1.6) / 5.0, 0, -prof * 0.52), yaw + 0.2 * sin(i * 2.0))
			interagir(q.call(0, 1.2, -1.6), Vector3(3.0, 1.2, 0.8), "SEIS UNIFORMES EM PÉ — OLHAR", _olhar_uni222)
		"crianca":
			por("f02_cama_solteiro", q.call(-w + 1.3, 0, -prof * 0.5), yaw + PI * 0.5, Vector3.ONE, "caixa")
			for i in 9:
				por("f02_urso", q.call(-w + 2.6 + 0.42 * i, 0.012, -prof + 0.5), yaw + 0.15 * sin(i * 2.0))
			por("f02_trenzinho", q.call(0.8, 0.012, -1.9), yaw + 0.6)
			_painel("medida", q.call(w - 0.13, 1.35, -1.3), yaw - PI * 0.5, Vector2(0.72, 1.28))


func _painel_ou(arq: String, em: Vector3, yaw: float, tam: Vector2) -> void:
	if ResourceLoader.exists(TEX_H % arq):
		_painel(arq, em, yaw, tam)


func _chao_local(c: Vector3, yaw: float, tam: Vector2, m: Material) -> void:
	caixa(Vector3(tam.x, 0.012, tam.y), c + Vector3(0, 0.014, 0), m, false, Vector3(0, yaw, 0))


## O quarto como deveria ser. avesso = pendurado no teto, de cabeça para baixo.
func _padrao(c0: Vector3, yaw: float, larg: float, prof: float, avesso: bool) -> void:
	var b := _b(yaw)
	var vira := Basis(Vector3(0, 0, 1), PI) if avesso else Basis.IDENTITY
	var w := larg * 0.5
	var pe := func(nome: String, x: float, y_: float, z: float, g: float, esc := 1.0) -> void:
		var p := c0 + b * Vector3(x, -y_ if avesso else y_, z)
		if avesso:
			por_t(nome, Transform3D(b * vira * _b(-g).scaled(Vector3.ONE * esc), p))
		else:
			por(nome, p, yaw + g, Vector3.ONE * esc, "caixa" if y_ < 0.05 else "")
	var zc := -prof * 0.55
	pe.call("f02_cama_hotel", -w + 1.28, 0.0, zc, PI * 0.5)
	for s: float in [-1.0, 1.0]:
		if absf(zc + s * 1.25) < prof - 0.4 and zc + s * 1.25 < -0.5:
			pe.call("f02_criado", -w + 0.42, 0.0, zc + s * 1.22, PI * 0.5)
			pe.call("f02_abajur", -w + 0.42, 0.56, zc + s * 1.22, 0.0)
	pe.call("f02_comoda", w - 0.42, 0.0, -prof * 0.42, -PI * 0.5)
	pe.call("f02_crt", w - 0.44, 0.88, -prof * 0.42, -PI * 0.5, 0.8)
	pe.call("f02_poltrona_bar", w - 1.0, 0.0, -prof + 1.0, -0.7)
	if avesso:
		return
	var q := func(x: float, y_: float, z: float) -> Vector3: return c0 + b * Vector3(x, y_, z)
	luz(q.call(-w + 0.7, 1.25, zc - 1.1), Color("ffc98a"), 1.0, 4.2)
	_quadro(1 + int(absf(c0.x)) % 7, q.call(-w + 0.12, 1.95, zc), yaw + PI * 0.5, 1.3)
	_janela(q.call(0.4, 0.85, -prof + 0.12), yaw, 1.9, 2.14, "f02_cortina_q", 0.85)
	luz(q.call(0.4, 1.9, -prof + 1.0), Color("cfe0ee"), 0.6, 4.0)
	_porta_falsa(q.call(w - 0.115, 0.01, -1.15), yaw - PI * 0.5, "BANHO")


## 207: o mesmo quarto, com uma barraca em cima da cama.
func _quarto_207(c0: Vector3, yaw: float, larg: float, prof: float) -> void:
	var b := _b(yaw)
	var cama := c0 + b * Vector3(-larg * 0.5 + 1.35, 0.58, -prof * 0.55)
	barraca(cama, yaw - PI * 0.5)
	ponto("barraca", Vector3(14.0, Y1 + 0.05, -4.2), 0.6)
	var f := cama + b * Vector3(1.75, -0.02, -0.95)
	por("f02_criado", Vector3(f.x, Y1, f.z), yaw)
	por("f02_telefone", Vector3(f.x, Y1 + 0.56, f.z), yaw - 0.3)
	_fone_207 = som3d("tel_brinquedo", f + Vector3(0, 0.3, 0), -9.0, 7.0, true, true)
	interagir(f + Vector3(0, 0.30, 0), Vector3(0.7, 0.55, 0.6), "TELEFONE DO QUARTO — ATENDER", _atender_207)


func _olhar_avesso() -> void:
	main.anotar("quarto_206", "Quarto 206: a cama, os abajures, a cômoda e a TV estão no teto. Arrumados. O lençol não cai.")
	main.falas([["A cama está arrumada. No teto.", 2.4], ["O lençol não cai. Então quem está errado aqui sou eu.", 3.0]])


func _olhar_fones() -> void:
	main.anotar("quarto_204", "Quarto 204: quarenta e seis telefones no chão e em cima da cama. Um deles toca.")
	main.falas([["Quarenta e seis telefones. Um está tocando. Não dá pra saber qual.", 3.2], ["E eu não vou ficar aqui procurando.", 2.2]])


func _olhar_praia() -> void:
	main.anotar("quarto_211", "Quarto 211: a vista da janela vazou pra dentro. Areia até o rodapé, cadeira, guarda-sol. O mar é papel de parede.")
	main.falas([["A vista vazou pra dentro do quarto.", 2.4], ["A areia é de verdade. O mar é papel de parede.", 2.8]])


func _olhar_uni222() -> void:
	main.anotar("quarto_222", "Quarto 222: seis uniformes de Atendente em pé, sem ninguém dentro. Esperando.")
	main.falas([["Seis uniformes, em pé. Sem ninguém dentro.", 2.6], ["Não é um guarda-roupa. É uma fila.", 2.6]])


func _atender_207() -> void:
	if main.trocando or not main.livre():
		return
	if main.marcado("tel_207"):
		main.legenda("O telefone dentro da barraca parou de tocar.")
		return
	main.marcar("tel_207")
	if _fone_207 != null and is_instance_valid(_fone_207):
		_fone_207.stop()
	main.tocar("tel_brinquedo", -10.0)
	await main.ligacao([
		["", "Alô?"],
		["voz", "Você já esteve aqui. Só não lembra do quarto."],
		["voz", "O número é 207. Está escrito na porta. Você nunca olhou para a porta."],
		["", "A voz é a minha, mas um pouco mais nova. Ou mais velha. Desliguei."],
	], "voz")


func _rouparia() -> void:
	var y := Y1
	var m := pbr("painted_plaster_wall", 2.4, Color("e6dcc8"), {"so_relevo": true})
	var o := {"rodape": _estampa("ladrilho", 1.2, "", {"rug": 0.3}), "alt_rodape": 1.5}
	parede(Vector3(38, y, 1.61), Vector3(38, y, 11.5), 3.4, 0.22, m, [], o)
	parede(Vector3(38, y, 11.5), Vector3(27, y, 11.5), 3.4, 0.22, m, [], o)
	parede(Vector3(27, y, 11.5), Vector3(27, y, 1.5), 3.4, 0.22, m, [{"em": 5.5, "larg": 1.0, "alt": 2.13}], o)
	parede(Vector3(37.89, y, 1.64), Vector3(27.11, y, 1.64), 3.4, 0.05, m, [], o)
	var pt := _porta_h(Vector3(27, y, 6.0), "z", "ROUPARIA", {"nome": "ROUPARIA"})
	# é um beco: de porta fechada esconde como os quartos, que é o que a dica promete
	_quartos.append({"ret": Rect2(27.0, 1.5, 11.0, 10.0), "y": y, "porta": pt, "nos": [], "n": "ROUPARIA", "frente": Vector3(26.15, y, 6.0), "on": false})
	_chao(27.11, 1.61, 37.89, 11.39, y, _estampa("ladrilho", 1.6, "", {"rug": 0.35, "tinta": Color("d6d2c4")}), 0.010)
	for i in 5:
		por("f02_prat_toalha", Vector3(28.4 + i * 1.75, y, 11.10), PI, Vector3.ONE, "caixa")
	for i in 3:
		por("f02_prat_toalha", Vector3(37.6, y, 6.0 + i * 1.75), -PI * 0.5, Vector3.ONE, "caixa")
	for q: Array in [[28.6, 2.7, 0.2], [30.2, 2.9, -0.1], [33.4, 8.4, 0.6]]:
		por("f02_cesto_roupa", Vector3(q[0], y, q[1]), q[2], Vector3.ONE, "caixa")
	por("f02_carrinho_limpeza", Vector3(29.0, y, 9.2), 0.3, Vector3.ONE, "caixa")
	# lençóis no varal e mesa de dobrar
	for k in 3:
		var z := 4.4 + k * 1.2
		fio(Vector3(31.4, y + 2.75, z), Vector3(35.4, y + 2.75, z), 0.05, 0.006)
		pano(Vector2(1.7, 1.75), Vector3(32.4, y + 2.72, z), 0.0, null, {"cor": Color("f6f1e4"), "dobras": 0.03, "forca": 0.05, "atravessa": 0.5})
		pano(Vector2(1.5, 1.55), Vector3(34.4, y + 2.72, z), 0.0, null, {"cor": Color("efe4d4"), "dobras": 0.03, "forca": 0.05, "atravessa": 0.5})
	# alçapão da roupa suja (E9): o duto desce até as Piscinas
	var hx := 37.4
	var hz := 3.2
	var esc := liso(Color("0a0a0a"), 1.0)
	var ch := pbr("rusty_metal_02", 1.2, Color("9aa0a0"))
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.06, 5.0, 1.488), Vector3(hx + s * 0.715, y - 2.6, hz), ch, false)          # 5 mm para dentro do papel do teto de baixo
		caixa(Vector3(1.49, 5.0, 0.06), Vector3(hx, y - 2.6, hz + s * 0.715), ch, false)
		caixa(Vector3(0.10, 0.10, 1.64), Vector3(hx + s * 0.78, y + 0.05, hz), _latao(), false)
		caixa(Vector3(1.64, 0.10, 0.10), Vector3(hx, y + 0.05, hz + s * 0.78), _latao(), false)
	caixa(Vector3(1.5, 0.05, 1.5), Vector3(hx, y - 5.0, hz), esc, false)
	caixa(Vector3(0.06, 1.44, 1.44), Vector3(hx + 0.50, y + 0.70, hz), pbr("plywood", 1.1, Color("d8b88c")), false, Vector3(0, 0, -0.22))
	bloqueio(Vector3(1.5, 1.2, 1.5), Vector3(hx, y + 0.6, hz), Vector3.ZERO, true)
	por("f02_corda_lencol", Vector3(hx - 0.1, y + 0.9, hz))
	tubo(PackedVector3Array([Vector3(hx - 0.1, y + 0.85, hz), Vector3(hx - 0.8, y + 0.30, hz + 0.9), Vector3(36.0, y + 0.25, 5.2), Vector3(37.3, y + 0.5, 5.35)]), 0.045, pbr("rough_linen", 0.5, Color("f4f0e6")), false, true, 10)
	_placa_h("ROUPA SUJA", Vector3(37.88, y + 1.9, hz), -PI * 0.5, 0.7, 0.085)
	passagem("E9", Vector3(hx - 0.95, y + 0.9, hz), Vector3(0.8, 1.5, 1.5), "CORDA DE LENÇÓIS — DESCER", Vector3(35.4, y + 0.05, hz), PI * 0.5, Vector3(36.0, y + 2.15, 1.62), 0.0)
	for q: Array in [[30.0, 5.0], [35.0, 8.2]]:
		cilindro(0.20, 0.06, Vector3(q[0], y + 3.32, q[1]), liso(Color("f4fff0"), 0.4, 0.0, 1.8), false)
		luz(Vector3(q[0], y + 2.8, q[1]), Color("f0f4e0"), 1.8, 7.5, q[0] > 32.0)
	luz(Vector3(hx - 0.4, y + 1.9, hz), Color("ffe2b0"), 0.9, 3.0)


# ================================================================= 3º ANDAR — EM REFORMA
func _terceiro() -> void:
	var y := Y2
	var h := 4.2
	var m_par := pbr("concrete_wall_006", 2.8, Color("cfc8b8"))
	var ap := [{"em": 12.0, "larg": 7.0, "alt": 2.4, "base": 1.1}, {"em": 34.0, "larg": 7.0, "alt": 2.4, "base": 1.1}]
	var ab := [{"em": 10.0, "larg": 7.0, "alt": 2.4, "base": 1.1}, {"em": 27.0, "larg": 7.0, "alt": 2.4, "base": 1.1}, {"em": 71.0 - 14.0, "larg": 7.0, "alt": 2.4, "base": 1.1}]
	_laje(y, pbr("concrete_floor_worn_001", 2.8, Color("fff6e4")), [Rect2(KX0, KZ0, 14.0, 10.6)])
	parede(Vector3(BX0, y, BZ0), Vector3(BX0, y, BZ1), h, 0.35, m_par, ap)
	parede(Vector3(BX1, y, BZ0), Vector3(BX1, y, BZ1), h, 0.35, m_par, ap)
	parede(Vector3(BX0, y, BZ0), Vector3(BX1, y, BZ0), h, 0.35, m_par, [ab[0], ab[1]])
	parede(Vector3(BX0, y, BZ1), Vector3(BX1, y, BZ1), h, 0.35, m_par, ab)
	# colunas com ferro à mostra
	var conc := pbr("concrete_wall_006", 1.6, Color("d6cfbf"))
	var fer := liso(Color("8a4a2c"), 0.7, 0.4)
	for ix in 10:
		for iz in 5:
			var p := Vector3(-35.5 + ix * 7.9, y, -18.4 + iz * 9.2)
			if (p.x > 18.5 and p.z < -7.5) or (p.x > -11.0 and p.x < 7.0 and p.z < 1.0 and p.z > -13.0):
				continue
			caixa(Vector3(0.62, h, 0.62), p + Vector3(0, h * 0.5, 0), conc, true)
			if (ix + iz) % 3 == 0:
				for s: float in [-1.0, 1.0]:
					cilindro(0.012, 1.3, p + Vector3(s * 0.22, 1.5, 0.325), fer, false)
				caixa(Vector3(0.50, 1.3, 0.04), p + Vector3(0, 1.5, 0.30), pbr("rock_wall_08", 0.8, Color("a89c8a")), false)
	# lonas de plástico penduradas, formando corredores que balançam
	var pl := {"cor": Color(0.86, 0.90, 0.90, 0.80), "dobras": 0.035, "forca": 0.14, "ritmo": 0.7, "atravessa": 0.95}
	for q: Array in [[-31.5, -9.2, 0.0, 7.0], [-23.6, -9.2, 0.0, 7.0], [-27.6, -4.6, 0.5, 8.4], [-15.8, -13.6, 0.5, 8.4], [-31.5, 9.2, 0.0, 7.0], [-19.7, 4.6, 0.5, 8.4], [-11.8, 9.2, 0.0, 7.0], [-3.9, 9.2, 0.0, 7.0], [11.9, 0.0, 0.0, 7.0], [15.8, 4.6, 0.5, 8.4], [19.8, 9.2, 0.0, 7.0], [27.7, 0.0, 0.0, 7.0], [31.6, 13.8, 0.5, 8.4], [11.9, 18.4, 0.0, 7.0], [-23.6, 18.4, 0.0, 7.0], [11.9, -9.2, 0.0, 7.0], [8.0, -14.0, 0.5, 8.0]]:
		pano(Vector2(q[3], h - 0.12), Vector3(q[0], y + h - 0.03, q[1]), PI * float(q[2]), null, pl)
	for q: Array in [[BX0 + 0.05, -11.0, 0.5], [BX0 + 0.05, 11.0, 0.5], [BX1 - 0.05, -11.0, 0.5], [BX1 - 0.05, 11.0, 0.5], [-30.0, BZ0 + 0.05, 0.0], [-13.0, BZ0 + 0.05, 0.0], [-30.0, BZ1 - 0.05, 0.0], [-13.0, BZ1 - 0.05, 0.0], [17.0, BZ1 - 0.05, 0.0]]:
		pano(Vector2(7.2, 2.7), Vector3(q[0], y + 3.65, q[1]), PI * float(q[2]), null, {"cor": Color(0.50, 0.60, 0.74, 0.92), "dobras": 0.05, "forca": 0.20, "ritmo": 1.2, "atravessa": 0.7})
		luz(Vector3(clampf(q[0], -37.0, 37.0), y + 2.2, clampf(q[1], -20.0, 20.0)), Color("7a98d8"), 2.0, 11.0)
	# montantes de parede que ninguém terminou
	var aco := liso(Color("b8bcc0"), 0.4, 0.55)
	for q: Array in [[-35.0, 4.6, 0.0, 9], [24.0, 5.4, 0.5, 10], [-6.0, 14.0, 0.0, 12], [33.0, 18.0, 0.0, 8]]:
		var b := _b(PI * float(q[2]))
		for i in int(q[3]):
			caixa(Vector3(0.04, h - 0.1, 0.09), Vector3(q[0], y + h * 0.5, q[1]) + b * Vector3(i * 0.6, 0, 0), aco, false, Vector3(0, PI * float(q[2]), 0))
		for yy: float in [0.03, h - 0.06]:
			caixa(Vector3(0.6 * (int(q[3]) - 1), 0.04, 0.09), Vector3(q[0], y + yy, q[1]) + b * Vector3(0.3 * (int(q[3]) - 1), 0, 0), aco, false, Vector3(0, PI * float(q[2]), 0))
		bloqueio(Vector3(0.6 * (int(q[3]) - 1), h, 0.12), Vector3(q[0], y + h * 0.5, q[1]) + b * Vector3(0.3 * (int(q[3]) - 1), 0, 0), Vector3(0, PI * float(q[2]), 0), true)
	for i in 3:
		caixa(Vector3(1.2, 2.5, 0.013), Vector3(-34.2 + i * 1.22, y + 1.27, 4.53), liso(Color("d8d2c4"), 0.9), false)
	# teto: dutos, eletrocalha, lâmpadas de obra num fio só
	modelo("duct_run_16", Vector3(-24.0, y + 3.35, 13.8), 0.0, {"colide": ""})
	modelo("duct_run_16", Vector3(10.0, y + 3.35, 13.8), 0.0, {"colide": ""})
	var ant := Vector3(-36.0, y + 4.0, -6.9)
	for i in 16:
		var p := Vector3(-36.0 + i * 4.8, y + 3.35 + 0.25 * absf(sin(i * 1.7)), -6.9 + 13.8 * ((i / 4) % 2) + 1.2 * sin(i * 2.0))
		fio(ant, p, 0.35, 0.010, liso(Color("e0a52e"), 0.6))
		ant = p
		esfera(Vector3(0.055, 0.075, 0.055), p + Vector3(0, -0.12, 0), liso(Color("ffe0a0"), 0.4, 0.0, 3.4), false)
		if i % 2 == 0 and not (p.x > 18.0 and p.z < -8.0):
			luz(p + Vector3(0, -0.5, 0), Color("ffd08a"), 2.6, 12.0, i == 6)
	# andaimes, escadas, sacos, tinta, madeira
	for q: Array in [[-20.0, -18.6, 0.0], [14.0, 14.0, 0.0], [-36.0, 15.5, 0.5]]:
		modelo("scaffold_8", Vector3(q[0], y, q[1]), PI * float(q[2]), {"alt": 3.7})
	for q: Array in [["cement_bag", -28.0, 13.0, 0.4], ["cement_bag", -27.2, 13.3, 1.9], ["cement_bag", -27.6, 12.4, 1.0], ["wooden_ladder", 19.0, -5.6, 0.3], ["lab_step_ladder", -13.0, 14.6, 1.2], ["sawhorse_barriers", 21.2, -4.4, 1.6], ["wooden_crate_01", -30.6, -16.0, 0.3], ["wooden_crate_02", -29.3, -16.4, 1.1], ["wooden_crate_01", 30.0, 9.4, 0.8], ["barrel", 34.6, -4.0, 0.0], ["portable_generator", 35.4, 5.2, -1.2], ["lab_tarp_pile", -8.0, 20.0, 0.6], ["cement_bag", 8.6, 20.0, 0.2]]:
		modelo(q[0], Vector3(q[1], y, q[2]), q[3])
	for i in 9:
		cilindro(0.13, 0.26, Vector3(-16.6 + (i % 3) * 0.32, y + 0.14, 17.0 + (i / 3) * 0.34), liso([Color("e9e4d6"), Color("7c1622"), Color("2f5146")][i % 3], 0.4), false)
	for i in 8:
		caixa(Vector3(3.2, 0.045, 0.14), Vector3(28.0 + 0.05 * sin(i * 3.0), y + 0.05 + (i / 4) * 0.05, 20.6 + (i % 4) * 0.17), pbr("plywood", 1.1, Color("e0c090")), false, Vector3(0, 0.02 * sin(i * 5.0), 0))
	# holofotes de tripé: é deles que nascem as sombras nas lonas
	_trip_obra(Vector3(20.6, y, 7.4), Vector3(16.0, y + 1.3, 4.4), true)
	_trip_obra(Vector3(-24.0, y, 2.0), Vector3(-19.7, y + 1.4, 5.0), false)
	_trip_obra(Vector3(-10.0, y, 5.4), Vector3(-6.0, y + 1.4, 9.2), false)
	_trip_obra(Vector3(33.4, y, 1.8), Vector3(27.7, y + 1.4, 0.0), false)
	_trip_obra(Vector3(0.6, y, 5.2), Vector3(-4.6, y + 1.7, 0.2), false)
	# o vulto: gente de gesso entre a luz e a lona
	modelo("cri_manequim", Vector3(17.6, y, 5.3), -PI * 0.5 + 0.3, {"colide": ""})
	interagir(Vector3(15.2, y + 1.15, 4.6), Vector3(0.9, 1.5, 2.2), "VULTO ATRÁS DA LONA — OLHAR", _olhar_vulto)
	# a chave do 4º, num prego
	var pc := Vector3(4.05, y, 8.86)
	caixa(Vector3(0.16, 0.16, 0.03), pc + Vector3(0, 1.62, -0.02), pbr("plywood", 0.6, Color("d8b88c")), false)
	cilindro(0.004, 0.06, pc + Vector3(0, 1.60, -0.05), fer, false, Vector3(PI * 0.5, 0, 0))
	var vis := modelo("f02_chave_hotel", pc + Vector3(0, 1.36, -0.05), PI, {"colide": "", "esc": 1.25})
	luz(pc + Vector3(0, 2.0, -0.8), Color("ffe2b0"), 0.9, 2.6)
	pegar("chave_4", pc + Vector3(0, 1.40, -0.15), Vector3(0.7, 0.7, 0.6), vis, _pegou_chave4)
	# telefones de obra: em caixote e no chão
	for q: Array in [[-33.0, -2.0, 0.6], [-9.0, 19.0, 2.6], [9.2, 4.0, -1.0], [30.4, 5.0, -1.5], [-20.4, -12.0, 0.9], [36.4, 17.0, -2.2]]:
		modelo("wooden_crate_01", Vector3(q[0], y, q[1]), q[2], {"alt": 0.55})
		_telefone(Vector3(q[0], y, q[1]), q[2], 2, {"alt": 0.55, "z": 0.05})
	particulas("poeira", Vector3(0, y + 2.0, 2.0), Vector3(70.0, 4.0, 40.0), 220)
	_quarto_modelo()
	zona("h7", Vector3(0, y + 2.1, 0), Vector3(80, 4.2, 46), {"piso": "concrete", "eco": [0.7, 0.48, 0.03, 0.75], "amb": "amb_obra", "amb_db": -13.0})


func _trip_obra(em: Vector3, para: Vector3, sombra: bool) -> void:
	modelo("floodlight_tripod", em, atan2(para.x - em.x, para.z - em.z), {"alt": 1.9})
	var l := foco(em + Vector3(0, 1.72, 0) + (para - em).normalized() * 0.35, para, Color("fff0d0"), 7.0 if sombra else 11.0, 17.0, 46.0, sombra)
	if not sombra:                                       # na lona do vulto só o facho, senão a silhueta lava
		luz(em + Vector3(0, 2.6, 0), Color("fff0d0"), 1.6, 9.0)
	if sombra:
		_obra_luz = l


func _olhar_vulto() -> void:
	main.anotar("vulto_h7", "3º andar em reforma: um vulto atrás da lona. Não é gente: é o formato de gente que sobra. Repete baixinho uma frase que eu já vi num vídeo de tablet.")
	await main.ler("Atrás da lona", "A lona de plástico balança, e atrás dela tem um vulto parado. Do tamanho de uma pessoa. Com ombros, cabeça e pescoço.\n\nMas não é gente. É o formato de gente que sobra quando alguém não veio.\n\nEle abre a boca e repete uma frase, sempre a mesma, com a voz de um vídeo de tablet que eu já vi. Não é uma frase dele. Ele só repete.", [], {"papel": "papel_velho", "letra": "mao"})


func _pegou_chave4() -> void:
	main.falas([["Uma chave de latão pendurada num prego, no meio da obra.", 2.6], ["A etiqueta tem um ursinho desenhado. Quatro. É a chave do 4º andar.", 3.0]])
	_atualizar_objetivo()


func _quarto_modelo() -> void:
	var y := Y2
	var papel := _estampa("papel_v", 1.4, "painted_plaster_wall")
	var o := {"rodape": _lambri(), "alt_rodape": 1.02, "cornija": _nog(), "moldura": _nog(), "larg_moldura": 0.12}
	parede(Vector3(-10, y, -12), Vector3(6, y, -12), 3.6, 0.22, papel, [], o)
	parede(Vector3(6, y, 0), Vector3(-10, y, 0), 3.6, 0.22, papel, [], o)
	parede(Vector3(-10, y, 0), Vector3(-10, y, -12), 3.6, 0.22, papel, [], o)
	parede(Vector3(6, y, -12), Vector3(6, y, 0), 3.6, 0.22, papel, [{"em": 6.0, "larg": 1.8, "alt": 2.4}], o)
	_caixotoes(-10, -12, 6, 0, y + 3.6, 4.0, gesso(), _nog(), 0.2)
	_chao(-9.9, -11.9, 5.9, -0.1, y, pbr("herringbone_parquet", 1.4, Color("c49a70")), 0.012)
	_chao(-5.6, -9.6, 3.2, -3.2, y, _estampa("carpete_v", 1.2), 0.018)
	# por fora é cenário: compensado cru, ripas e escoras. Só a porta foi feita para ser vista
	var comp := pbr("plywood", 2.4, Color("dcbc92"))
	var rip := pbr("weathered_planks", 1.0, Color("d8b48a"))
	for q: Array in [[Vector3(16.2, 3.7, 0.03), Vector3(-2.0, y + 1.85, -12.14)], [Vector3(16.2, 3.7, 0.03), Vector3(-2.0, y + 1.85, 0.14)], [Vector3(0.03, 3.7, 12.2), Vector3(-10.14, y + 1.85, -6.0)]]:
		caixa(q[0], q[1], comp, false)
	for i in 10:
		for z: float in [-12.20, 0.20]:
			caixa(Vector3(0.09, 3.7, 0.09), Vector3(-9.95 + i * 1.77, y + 1.85, z), rip, false)
	for i in 7:
		caixa(Vector3(0.09, 3.7, 0.09), Vector3(-10.20, y + 1.85, -12.0 + i * 2.0), rip, false)
	for i in 5:
		for z: float in [-1.0, 1.0]:
			var pz := -12.2 if z < 0.0 else 0.2
			caixa(Vector3(0.07, 3.1, 0.07), Vector3(-8.2 + i * 3.54, y + 1.32, pz + z * 0.72), rip, false, Vector3(-z * 0.49, 0, 0))
			caixa(Vector3(0.07, 0.07, 1.5), Vector3(-8.2 + i * 3.54, y + 0.05, pz + z * 0.74), rip, false)
			modelo("cement_bag", Vector3(-8.2 + i * 3.54, y + 0.07, pz + z * 1.36), i * 1.3, {"colide": ""})
	placa("CENÁRIO 3 — ESTE LADO PARA A PAREDE", Vector3(-4.0, y + 2.3, 0.165), 0.0, 0.16, Color("3a2a1c"), "SpecialElite-Regular")
	_placa_h("QUARTO-MODELO", Vector3(6.13, y + 2.75, -6.0), PI * 0.5, 1.5, 0.17)
	# mesa de exposição: o hotel em corte e, do lado, uma casa laranja
	caixa(Vector3(4.6, 0.86, 2.0), Vector3(-1.6, y + 0.43, -6.5), _lambri(), true)
	caixa(Vector3(4.8, 0.06, 2.2), Vector3(-1.6, y + 0.88, -6.5), _nog(), false)
	var mq := Vector3(-0.75, y + 0.94, -6.5)
	por("f02_maquete_hotel", mq)
	por("f02_casa_mini", Vector3(-3.2, y + 0.91, -6.35), 0.25)
	bloqueio(Vector3(4.6, 1.2, 1.9), Vector3(-1.6, y + 1.5, -6.6), Vector3.ZERO, true)
	_maquete_luz = MeshInstance3D.new()
	var es := SphereMesh.new()
	es.radius = 0.014
	es.height = 0.028
	_maquete_luz.mesh = es
	_maquete_luz.material_override = liso(Color("ffe6a8"), 0.3, 0.0, 6.0)
	add_child(_maquete_luz)
	_maquete_luz.set_meta("centro", mq)
	_maquete_omni = luz(mq, Color("ffd88a"), 0.35, 0.5)
	var fm := foco(Vector3(-1.4, y + 3.3, -3.6), mq + Vector3(-0.4, 0.3, 0), Color("ffe6c0"), 0.9, 6.0, 34.0, true)
	fm.distance_fade_enabled = false
	interagir(Vector3(-0.6, y + 1.15, -5.0), Vector3(1.9, 0.6, 0.8), "MAQUETE — OLHAR", _olhar_maquete)
	interagir(Vector3(-3.2, y + 1.15, -5.0), Vector3(1.1, 0.6, 0.8), "CASA LARANJA — OLHAR", _olhar_casa_laranja)
	por("f02_cama_hotel", Vector3(-8.65, y + 0.012, -9.4), PI * 0.5, Vector3.ONE, "caixa")
	por("f02_criado", Vector3(-9.5, y + 0.012, -8.0), PI * 0.5)
	por("f02_abajur", Vector3(-9.5, y + 0.57, -8.0))
	luz(Vector3(-9.0, y + 1.3, -8.0), Color("ffc98a"), 1.1, 4.5)
	por("f02_poltrona_bar", Vector3(-8.6, y + 0.012, -2.0), 2.4, Vector3.ONE, "caixa")
	_janela(Vector3(-4.0, y + 0.85, -11.88), 0.0, 1.9, 2.14, "f02_cortina_q", 0.85)
	_janela(Vector3(2.0, y + 0.85, -11.88), 0.0, 1.9, 2.14, "f02_cortina_q", 0.85)
	for q: Array in [[-7.0, -0.12, PI], [3.6, -0.12, PI], [-9.88, -4.6, PI * 0.5]]:
		_arandela(Vector3(q[0], y + 1.95, q[1]), q[2])
	luz(Vector3(-2.0, y + 2.6, -3.0), Color("ffd9a2"), 1.5, 8.5)
	_quadro(5, Vector3(-2.0, y + 1.9, -0.12), PI, 1.5)
	zona("h10", Vector3(-2, y + 1.9, -6), Vector3(16, 3.8, 12), {"piso": "wood", "eco": [0.32, 0.76, 0.02, 0.4], "amb": "amb_hotel", "amb_db": -24.0})


func _olhar_maquete() -> void:
	main.anotar("maquete_h10", "A maquete do hotel: seis pisos, telhado, o letreiro em miniatura. No 3º andar, uma luzinha se mexe quando eu me mexo.")
	await main.ler("A maquete do hotel", "O hotel inteiro em miniatura, sobre uma mesa de exposição: o saguão, o tapete vermelho, a obra, os quartos, a central, a cobertura e o terraço com o letreiro.\n\nNo terceiro andar da maquete, uma luzinha acende e apaga devagar. Quando eu dou um passo para a esquerda, ela anda um tiquinho para a esquerda também.\n\nEu não deveria estar dentro dessa maquete. Mas estou.", [], {"papel": "papel_branco"})


func _olhar_casa_laranja() -> void:
	main.anotar("casa_h10", "Ao lado da maquete do hotel, a casa laranja: telhado escuro, janela acesa, cerca branca. Uma criança de nove anos desenharia igual.")
	await main.ler("A casa laranja", "Ao lado da maquete, separada dela, uma casinha de brinquedo: parede laranja, telhado escuro, uma janela acesa e uma cerca branca de cinco ripas.\n\nÉ igual à casa do desenho do depósito. A mesma casa laranja.\n\nPor que essa casa aparece em todo lugar?", [], {"papel": "papel_branco"})


# ================================================================= 4º ANDAR — CRIANÇAS (metade do tamanho)
func _quarto_andar() -> void:
	_andar_criancas()
	_biblioteca()


func _andar_criancas() -> void:
	var y := Y3
	var papel := _estampa("papel_k", 0.9, "painted_plaster_wall")
	var lam := pbr("painted_plaster_wall", 1.2, Color("f0dcc4"), {"so_relevo": true})
	var o := {"rodape": lam, "alt_rodape": 0.51, "cornija": lam}
	_laje(y, pbr("concrete_floor_02", 3.0, Color("a89c86")), [Rect2(KX0, KZ0, 14.0, 10.6)])
	var tap := _estampa("carpete_a", 0.62)
	const T := 1.70                                    # pé-direito dos corredores: metade de 3,4
	# corredores de 1,5 m (metade de 3): C1 da escada ao fundo, C2 até a biblioteca, C3 dá a volta na enfermaria
	for q: Array in [[24.75, -9.0, 26.25, 11.05], [0.15, 9.55, 24.75, 11.05], [3.25, -4.75, 24.75, -3.25], [3.25, -3.25, 4.75, 9.55]]:
		_chao(q[0], q[1], q[2], q[3], y, tap, 0.012)
		teto(q[0] - 0.05, q[1] - 0.05, q[2] + 0.05, q[3] + 0.05, y + T, gesso(Color("f4ead8")), 0.05)
	var vp := func(em: float) -> Dictionary: return {"em": em, "larg": 0.80, "alt": 1.30}
	# paredes: [x0, z0, x1, z1, altura, vãos]
	for q: Array in [
		[26.25, -9.0, 26.25, 11.05, 2.2, [vp.call(13.0)]],
		[24.75, -4.75, 24.75, -9.0, T, []], [24.75, -4.75, 3.25, -4.75, T, []], [3.25, -4.75, 3.25, 9.55, T, []],
		[3.25, 9.55, 0.15, 9.55, T, []], [26.25, 11.05, 0.15, 11.05, T, []],
		[4.75, -3.25, 24.75, -3.25, 2.2, []], [24.75, -3.25, 24.75, 9.55, 2.2, [vp.call(6.25)]],
		[24.75, 9.55, 4.75, 9.55, 2.2, [vp.call(17.08)]], [4.75, 9.55, 4.75, -3.25, 2.2, []],
		[26.25, -9.0, 39.8, -9.0, 2.2, []], [39.8, -9.0, 39.8, 11.05, 2.2, []], [39.8, 11.05, 26.25, 11.05, 2.2, []]]:
		parede(Vector3(q[0], y, q[1]), Vector3(q[2], y, q[3]), q[4], 0.12, papel, q[5], o)
	# portas de meio tamanho; quase todas são só pintadas de porta
	for i in 6:
		_porta_falsa(Vector3(6.4 + i * 3.2, y + 0.01, -4.69), 0.0, str(401 + i), 0.5)
		_porta_falsa(Vector3(2.0 + i * 3.7, y + 0.01, 10.99), PI, str(413 + i), 0.5)
	for z: float in [-7.4, -1.4, 6.9]:
		_porta_falsa(Vector3(26.19, y + 0.01, z), -PI * 0.5, str(420 + int(z)), 0.5)
	for z: float in [-1.0, 2.6, 6.2]:
		_porta_falsa(Vector3(3.31, y + 0.01, z), PI * 0.5, str(408 + int(z)), 0.5)
	for x: float in [8.0, 11.2, 14.4, 17.6, 20.8]:
		_arandela(Vector3(x, y + 0.98, -4.69), 0.0, 0.5)
	for x: float in [3.8, 7.5, 14.9, 18.6, 22.3]:
		_arandela(Vector3(x, y + 0.98, 10.99), PI, 0.5)
	for q: Array in [[24.81, -7.8, 0.5], [24.81, 1.0, 0.5], [24.81, 7.4, 0.5], [26.19, -4.4, -0.5], [4.69, 0.8, -0.5], [4.69, 4.4, -0.5]]:
		_arandela(Vector3(q[0], y + 0.98, q[1]), PI * float(q[2]), 0.5)
	for p: Vector2 in [Vector2(25.5, -7.2), Vector2(25.5, -2.6), Vector2(25.5, 2.4), Vector2(25.5, 7.4), Vector2(21.0, 10.3), Vector2(15.4, 10.3), Vector2(9.8, 10.3), Vector2(4.4, 10.3), Vector2(1.2, 10.3), Vector2(20.0, -4.0), Vector2(13.6, -4.0), Vector2(7.2, -4.0), Vector2(4.0, 0.0), Vector2(4.0, 5.4)]:
		luz(Vector3(p.x, y + 0.95, p.y), Color("ffd49a"), 0.42, 4.0)
	# telefone de brinquedo num aparador de boneca
	for q: Array in [[13.0, 9.63, 0.0], [3.42, 8.6, 0.5]]:
		por("f02_console", Vector3(q[0], y + 0.012, q[1]) + _b(PI * float(q[2])) * Vector3(0, 0, 0.11), PI * float(q[2]), Vector3.ONE * 0.5)
		por("f02_telefone_brinquedo", Vector3(q[0], y + 0.39, q[1]) + _b(PI * float(q[2])) * Vector3(0, 0, 0.11), PI * float(q[2]), Vector3.ONE * 0.6)
	_enfermaria(vp)
	_porta_h(Vector3(0, y, 10.3), "z", "BIBLIOTECA", {"nome": "BIBLIOTECA", "larg": 0.80, "alt": 1.30}, 0.3, 0.62)
	letras("4", Vector3(26.19, y + 1.05, -8.3), -PI * 0.5, 0.42, _latao(), 0.03, "Limelight")
	zona("h11", Vector3(20.0, y + 1.1, 0), Vector3(39.6, 2.2, 46), {"piso": "carpet", "eco": [0.2, 0.86, 0.02, 0.3], "amb": "amb_hotel", "amb_db": -24.0})


## A enfermaria das crianças: catorze camas, luz de cabeceira, e uma escrivaninha de adulto que parece enorme.
func _enfermaria(_vp: Callable) -> void:
	var y := Y3
	teto(4.75, -3.25, 24.75, 9.55, y + 2.16, forro(Color("e4ece4"), 0.08), 0.04)
	_chao(4.81, -3.19, 24.69, 9.49, y, _estampa("ladrilho", 0.8, "", {"rug": 0.45, "tinta": Color("b8c4bc")}), 0.012)
	for i in 14:
		var x := 6.4 + (i % 7) * 2.55
		var cima := i < 7
		var p := Vector3(x, y + 0.012, -2.45 if cima else 7.95)
		modelo("asy_bed_child", p, 0.0 if cima else PI, {"alt": 0.62})
		var n := "%03d" % (i + 1)
		_placa_h(n, Vector3(x, y + 1.12, -3.18 if cima else 9.48), 0.0 if cima else PI, 0.20, 0.052)
		if i == 8:
			caixa(Vector3(0.26, 0.05, 0.17), p + Vector3(0, 0.46, 0.48), liso(Color("f6f1e4"), 0.9), false)
			luz(p + Vector3(0, 1.0, -0.4), Color("ffe2b0"), 1.1, 2.4)
			interagir(p + Vector3(0, 0.62, -0.5), Vector3(0.9, 0.7, 0.9), "CAMA 009 — OLHAR", _olhar_cama_009)
		if i % 3 == 0:
			por("f02_lamp_nuvem", Vector3(x + 0.95, y + 0.012, p.z), 0.0, Vector3.ONE * 0.7)
			luz(Vector3(x + 0.95, y + 0.6, p.z), Color("9ac8ff"), 1.2, 3.2)
		if i % 4 == 1:
			por("f02_urso", p + Vector3(0.55, 0.0, 0.3 if cima else -0.3), 0.4 * i, Vector3.ONE * 0.8)
	# mesa da enfermeira, tamanho de gente
	modelo("asy_desk_superintendent", Vector3(6.6, y + 0.012, 3.1), PI * 0.5, {"alt": 0.80})
	modelo("asy_medical_cabinet_glass", Vector3(5.25, y + 0.012, 5.2), PI * 0.5, {"alt": 1.7})
	por("f02_lampada_banco", Vector3(6.5, y + 0.81, 2.6), PI * 0.5)
	luz(Vector3(6.6, y + 1.35, 2.8), Color("d8ffd8"), 0.9, 3.6)
	_painel("medida", Vector3(4.83, y + 0.98, 0.6), PI * 0.5, Vector2(0.98, 1.74))
	interagir(Vector3(5.2, y + 0.95, 0.6), Vector3(0.7, 1.2, 0.9), "RÉGUA — OLHAR", _olhar_regua)
	for x: float in [10.0, 15.0, 20.0]:
		cilindro(0.16, 0.05, Vector3(x, y + 2.13, 3.1), liso(Color("fff0d0"), 0.4, 0.0, 1.6), false)
		luz(Vector3(x, y + 1.45, 3.1), Color("ffe6c0"), 0.85, 8.5, x == 15.0)
	# sala de brincar, do outro lado do corredor
	teto(26.25, -9.0, 39.8, 11.05, y + 2.16, forro(Color("f4ead8"), 0.16), 0.04)
	_chao(26.31, -8.94, 39.74, 10.99, y, _estampa("carpete_a", 0.62), 0.012)
	por("f02_casinha", Vector3(35.6, y + 0.012, -4.6), -0.6, Vector3.ONE * 0.86, "caixa")
	for i in 3:
		por("f02_mesinha", Vector3(30.4 + i * 2.9, y + 0.012, 4.6 + 1.6 * (i % 2)), i * 0.6, Vector3.ONE, "caixa")
		for k in 3:
			var a := k * TAU / 3.0 + i
			por("f02_cadeirinha_%d" % (1 + k), Vector3(30.4 + i * 2.9 + cos(a) * 0.72, y + 0.012, 4.6 + 1.6 * (i % 2) + sin(a) * 0.72), atan2(-cos(a), -sin(a)), Vector3.ONE, "caixa")
	por("f02_trenzinho", Vector3(30.2, y + 0.012, -3.2), 0.6)
	por("f02_blocos", Vector3(29.0, y + 0.012, 0.4), 0.2)
	por("f02_nichos", Vector3(39.35, y + 0.012, 3.0), -PI * 0.5, Vector3.ONE * 0.9, "caixa")
	for i in 3:
		por("f02_cavalo_%d" % (i + 1), Vector3(33.0 + i * 1.3, y - 0.129, -7.6), 0.3 * i, Vector3.ONE * 0.5, "caixa")
	for q: Array in [[30.0, -4.0], [35.0, 3.0], [31.0, 7.0]]:
		cilindro(0.16, 0.05, Vector3(q[0], y + 2.13, q[1]), liso(Color("fff0d0"), 0.4, 0.0, 1.4), false)
		luz(Vector3(q[0], y + 1.5, q[1]), Color("ffe0b4"), 2.0, 9.0)


func _olhar_regua() -> void:
	main.anotar("regua_h11", "Régua de altura no andar das crianças. O 009 tem três marcas, uma em cima da outra. Os outros têm uma só.")
	main.falas([["Uma régua de altura: “Já cabe?”.", 2.4], ["O 004 tem uma marca. O 007 tem uma. O 009 tem três.", 3.0], ["Os outros pararam de crescer, ou pararam de medir.", 2.8]])


func _olhar_cama_009() -> void:
	main.anotar("cama_009", "Andar das crianças: catorze camas, tudo na metade do tamanho. A 009 tem o travesseiro ainda marcado, como se alguém tivesse deitado há pouco.")
	await main.ler("Cama 009", "Catorze camas, todas na metade do tamanho: cabeceira, colchão, cobertor, travesseiro.\n\nA 009 fica no meio da primeira fileira, e o travesseiro tem uma covinha no meio, do tamanho de uma cabeça pequena. Ainda está morna.\n\nO resto das camas está vazio. Só a 009 tem marca de alguém.", [], {"papel": "papel_velho", "letra": "mao"})


## Dois pisos de estante e cem livros em branco. x -40..0, z -14..14, 6,5 m de altura.
func _biblioteca() -> void:
	var y := Y3
	var papel := _estampa("papel_v", 1.8, "painted_plaster_wall")
	var nog := _nog()
	var lat := _latao()
	var o := {"rodape": _lambri(), "alt_rodape": 1.2, "cornija": nog}
	parede(Vector3(BX0, y, -14), Vector3(0, y, -14), 6.5, 0.3, papel, [], o)
	parede(Vector3(0, y, 14), Vector3(BX0, y, 14), 6.5, 0.3, papel, [], o)
	parede(Vector3(BX0, y, 14), Vector3(BX0, y, -14), 6.5, 0.3, papel, [], o)
	parede(Vector3(0, y, -14), Vector3(0, y, 14), 6.5, 0.3, papel, [{"em": 24.3, "larg": 0.80, "alt": 1.30}], o)
	_caixotoes(BX0, -14, 0, 14, y + 6.5, 4.0, gesso(), nog, 0.3)
	_chao(-39.8, -13.8, -0.2, 13.8, y, pbr("herringbone_parquet", 1.6, Color("b08660")), 0.010)
	_chao(-34.0, -4.6, -5.0, 4.6, y, _estampa("carpete_v", 1.3), 0.016)
	# estantes em volta, em dois níveis, com galeria
	var gy := y + 3.05
	for i in 32:
		var x := -38.9 + i * 1.22
		por("f02_estante_alta", Vector3(x, y, -13.62), 0.0, Vector3.ONE, "caixa")
		por("f02_estante_alta", Vector3(x, gy, -13.62), 0.0, Vector3(1, 1.04, 1), "caixa")
		por("f02_estante_alta", Vector3(x, y, 13.62), PI, Vector3.ONE, "caixa")
		por("f02_estante_alta", Vector3(x, gy, 13.62), PI, Vector3(1, 1.04, 1), "caixa")
	for i in 20:
		var z := -11.7 + i * 1.22
		por("f02_estante_alta", Vector3(-39.62, y, z), PI * 0.5, Vector3.ONE, "caixa")
		por("f02_estante_alta", Vector3(-39.62, gy, z), PI * 0.5, Vector3(1, 1.04, 1), "caixa")
	for r: Array in [[-39.8, -13.4, -1.6, -11.6], [-39.8, 11.6, -1.6, 13.4], [-39.4, -11.6, -37.6, 11.6]]:
		piso(r[0], r[1], r[2], r[3], gy, nog, 0.16)
	for q: Array in [[Vector3(38.2, 0.20, 0.05), Vector3(-20.7, gy - 0.08, -11.58)], [Vector3(38.2, 0.20, 0.05), Vector3(-20.7, gy - 0.08, 11.58)], [Vector3(0.05, 0.20, 23.2), Vector3(-37.58, gy - 0.08, 0)]]:
		caixa(q[0], q[1], lat, false)
	_balaustrada(Vector3(-37.6, gy, -11.65), Vector3(-1.6, gy, -11.65), true, true)
	_balaustrada(Vector3(-37.6, gy, 11.65), Vector3(-7.1, gy, 11.65), true, true)
	_balaustrada(Vector3(-37.65, gy, -11.65), Vector3(-37.65, gy, 11.65), false, false)
	_balaustrada(Vector3(-1.6, gy, -13.4), Vector3(-1.6, gy, -11.65), false, false)
	for x: float in [-33.0, -25.0, -17.0, -9.0]:
		for z: float in [-11.5, 11.5]:
			cilindro(0.085, 3.0, Vector3(x, y + 1.45, z), nog, true)
	# caracol de ferro até a galeria
	escada_caracol(Vector3(-4.4, y, 9.6), 1.35, 3.05, 1.0, liso(Color("23262a"), 0.45, 0.5), 0.10, 0.0)
	piso(-7.0, 10.6, -1.6, 13.4, gy, nog, 0.16)
	# mesas de leitura com lâmpadas verdes
	for i in 4:
		var x := -30.5 + i * 7.0
		por("f02_mesa_leitura", Vector3(x, y + 0.012, 0.0), 0.0, Vector3.ONE, "caixa")
		for s: float in [-0.9, 0.9]:
			por("f02_lampada_banco", Vector3(x + s, y + 0.80, 0.0), 0.0 if s > 0 else PI)
			luz(Vector3(x + s, y + 1.18, 0.12), Color("e8ffd0"), 0.8, 3.4)
		for k in 4:
			modelo("dining_chair_02", Vector3(x - 1.1 + (k % 2) * 2.2, y + 0.012, 1.05 if k < 2 else -1.05), PI if k < 2 else 0.0, {"colide": "caixa"})
		por("f02_pilha_livro", Vector3(x - 0.2, y + 0.80, 0.30 * (1 if i % 2 else -1)), i * 0.8)
	for q: Array in [[-22.0, -10.9, 0.0], [-34.0, 10.9, PI]]:
		por("f02_escada_bib", Vector3(q[0], y + 0.012, float(q[1]) - 2.0 * signf(q[1]) * -1.0 * 0.0) , q[2])
	por("f02_globo", Vector3(-35.4, y + 0.012, -7.4), 0.3, Vector3.ONE * 1.15, "caixa")
	for q: Array in [[-9.0, -9.4, 0.4], [-14.0, -9.0, -0.3], [-28.0, 8.6, 2.8]]:
		modelo("ArmChair_01", Vector3(q[0], y + 0.012, q[1]), q[2])
		por("f02_pilha_livro", Vector3(float(q[0]) + 0.9, y + 0.012, q[1]), q[2], Vector3.ONE * 1.2)
	# o livro que ela leva, o livro oco e o cabo vermelho
	var ml := Vector3(-9.5, y + 0.80, 0.0)
	var vl := modelo("f02_livro_vazio", ml + Vector3(-0.35, 0.0, 0.30), 0.3, {"colide": "", "esc": 1.1})
	pegar("livro_vazio", ml + Vector3(-0.35, 0.10, 0.42), Vector3(0.55, 0.45, 0.5), vl, _pegou_livro_vazio)
	var vx := Node3D.new()
	add_child(vx)
	vx.position = ml + Vector3(0.45, 0.0, 0.28)
	_pe(vx, _cubo(), _tm(Basis.IDENTITY, Vector3(0, 0.012, 0), Vector3(0.44, 0.022, 0.32)), liso(Color("e6ddc8"), 0.8))
	_pe(vx, _cubo(), _tm(Basis.IDENTITY, Vector3(-0.11, 0.030, 0), Vector3(0.20, 0.035, 0.29)), liso(Color("fbf8f0"), 0.9))
	for q: Array in [[0.11, 0.13, 0.20, 0.03], [0.11, -0.13, 0.20, 0.03], [0.20, 0.0, 0.03, 0.29], [0.02, 0.0, 0.03, 0.29]]:
		_pe(vx, _cubo(), _tm(Basis.IDENTITY, Vector3(q[0], 0.040, q[1]), Vector3(q[2], 0.055, q[3])), liso(Color("fbf8f0"), 0.9))
	var cx := cena("f02_cabo_x").instantiate() as Node3D
	cx.position = Vector3(0.11, 0.030, 0.0)
	vx.add_child(cx)
	luz(ml + Vector3(0.1, 0.9, 0.6), Color("ffe8c0"), 1.0, 2.4)
	pegar("cabo_x", ml + Vector3(0.45, 0.12, 0.42), Vector3(0.6, 0.45, 0.5), vx, _pegou_cabo_x)
	# lustres e a poeira
	for x: float in [-31.0, -19.0, -8.0]:
		por("f02_lustre_hotel", Vector3(x, y + 6.4, 0.0), 0.2, Vector3(0.80, 0.70, 0.80))
		var l := luz(Vector3(x, y + 3.9, 0.0), Color("ffd49a"), 2.8, 13.0, x == -19.0)
		l.distance_fade_enabled = false
	for q: Array in [[-34.0, -10.4], [-20.0, -10.4], [-8.0, -10.4], [-34.0, 10.4], [-20.0, 10.4]]:
		luz(Vector3(q[0], y + 2.4, q[1]), Color("ffcf8a"), 0.8, 6.0)
		luz(Vector3(q[0], gy + 2.2, float(q[1]) * 1.08), Color("ffcf8a"), 0.7, 5.5)
	particulas("poeira", Vector3(-20.0, y + 3.0, 0), Vector3(36.0, 6.0, 26.0), 160)
	zona("h12", Vector3(-20, y + 3.25, 0), Vector3(40, 6.5, 28), {"piso": "wood", "eco": [0.8, 0.4, 0.02, 0.8], "amb": "amb_hotel", "amb_db": -26.0})


func _pegou_livro_vazio() -> void:
	main.falas([["Um livro em branco da estante. Capa dura, páginas lisas, sem uma linha.", 2.8], ["Eram cem na estante. Peguei um. O meu vai ter alguma coisa dentro.", 3.0]])
	_atualizar_objetivo()


func _pegou_cabo_x() -> void:
	main.falas([["O livro estava oco. Dentro dele, um cabo grosso, vermelho, com um X gravado no plugue.", 3.2], ["Alguém escondeu isso aqui. Ou guardou para alguém achar.", 2.8]])
	_atualizar_objetivo()


# ================================================================= 5º ANDAR — TELEFONIA
func _telefonia() -> void:
	var y := Y4
	var h := 4.0
	var m_par := pbr("painted_plaster_wall", 2.6, Color("b9c4ae"), {"so_relevo": true})
	var o := {"rodape": _estampa("ladrilho", 1.2, "", {"rug": 0.35, "tinta": Color("8fb0a0")}), "alt_rodape": 1.2}
	_laje(y, pbr("old_linoleum_flooring_01", 2.2, Color("b9c4b4"), {"rug": 0.6}), [Rect2(BX0, -14.0, 40.0, 28.0), Rect2(KX0, KZ0, 14.0, 10.6)])
	parede(Vector3(BX1, y, BZ0), Vector3(BX1, y, BZ1), h, 0.35, m_par, [], o)
	parede(Vector3(0, y, BZ0), Vector3(BX1, y, BZ0), h, 0.35, m_par, [], o)
	parede(Vector3(0, y, BZ1), Vector3(BX1, y, BZ1), h, 0.35, m_par, [], o)
	parede(Vector3(0.0, y, BZ0), Vector3(0.0, y, -14.0), h, 0.3, m_par, [], o)
	parede(Vector3(0.0, y, 14.0), Vector3(0.0, y, BZ1), h, 0.3, m_par, [], o)
	parede(Vector3(0.18, y, -14.0), Vector3(0.18, y, 14.0), h, 0.06, m_par, [], o)
	parede(Vector3(19.82, y, BZ0), Vector3(19.82, y, -9.0), h, 0.06, m_par, [], o)
	parede(Vector3(34.18, y, -9.0), Vector3(34.18, y, BZ0), h, 0.06, m_par, [], o)
	for q: Array in [[0.0, BZ0, 19.8, KZ1], [34.2, BZ0, BX1, KZ1], [0.0, KZ1, BX1, BZ1]]:      # sem tampar o poço da escada
		teto(q[0], q[1], q[2], q[3], y + h - 0.06, _estampa("forro", 4.8, "", {"rug": 0.95}), 0.05)
	# calhas de luz fria; duas piscam
	for ix in 5:
		for iz in 5:
			var p := Vector3(4.6 + ix * 7.6, y + 3.80, -18.4 + iz * 9.2)
			if p.x > 18.0 and p.x < 36.0 and p.z < -7.0:
				continue
			caixa(Vector3(1.5, 0.07, 0.42), p, liso(Color("d8dcd4"), 0.5), false)
			var viva := (ix * 3 + iz) % 7 != 2
			caixa(Vector3(1.36, 0.02, 0.30), p + Vector3(0, -0.04, 0), liso(Color("ecffe4"), 0.4, 0.0, 2.4 if viva else 0.0), false)
			if viva:
				luz(p + Vector3(0, -0.55, 0), Color("dcffd8"), 1.7, 8.5, ix == 1 and iz == 2)
	# cem baias: quatro fileiras duplas de vinte e uma de vinte
	for f in 4:
		for i in 10:
			for s in 2:
				por("f02_baia", Vector3(8.4 + i * 1.53, y, 3.6 + f * 4.9 + (0.46 if s == 0 else -0.46)), 0.0 if s == 0 else PI, Vector3.ONE, "caixa")
	for i in 7:
		for s in 2:
			por("f02_baia", Vector3(27.6 + i * 1.53, y, 8.5 + (0.46 if s == 0 else -0.46)), 0.0 if s == 0 else PI, Vector3.ONE, "caixa")
	for i in 6:
		por("f02_baia", Vector3(3.0 + i * 1.53, y, -15.0), PI, Vector3.ONE, "caixa")
	# a central: oito mesas de tomadas com cabos
	for i in 8:
		por("f02_central", Vector3(0.62, y, -7.0 + i * 2.0), PI * 0.5, Vector3.ONE, "caixa")
	for z: float in [-5.0, 0.0, 5.0]:
		luz(Vector3(2.0, y + 2.3, z), Color("ffcf8a"), 1.3, 5.0)
	_placa_h("CENTRAL — NÃO DEIXE TOCAR", Vector3(0.24, y + 2.75, 0.0), PI * 0.5, 3.0, 0.20)
	var vr := modelo("f02_ramal", Vector3(1.02, y + 0.84, -2.55), PI * 0.5, {"colide": ""})
	pegar("ramal", Vector3(1.25, y + 1.0, -2.55), Vector3(0.6, 0.6, 0.7), vr, _pegou_ramal)
	var vy := modelo("f02_cabo_y", Vector3(1.00, y + 0.86, 3.4), 0.6, {"colide": "", "esc": 1.25})
	luz(Vector3(1.7, y + 1.5, 3.4), Color("a8ffb0"), 0.8, 2.4)
	pegar("cabo_y", Vector3(1.25, y + 1.0, 3.4), Vector3(0.6, 0.6, 0.7), vy, _pegou_cabo_y)
	# mesa do supervisor, de frente para as fileiras
	modelo("metal_office_desk", Vector3(5.0, y, 6.0), PI * 0.5, {"alt": 0.76})
	modelo("lab_office_chair", Vector3(4.0, y, 6.0), PI * 0.5)
	por("f02_telefone", Vector3(5.1, y + 0.77, 6.0), PI * 0.5)
	por("f02_lampada_banco", Vector3(5.0, y + 0.77, 6.75), PI * 0.5)
	luz(Vector3(5.0, y + 1.4, 6.3), Color("e8ffd0"), 0.8, 3.0)
	interagir(Vector3(5.2, y + 1.05, 6.0), Vector3(0.8, 0.6, 0.8), "TELEFONE — ATENDER", _atender_telefonia)
	# quadro com o roteiro e o cabideiro dos uniformes
	_painel("roteiro", Vector3(7.0, y + 1.75, -22.79), 0.0, Vector2(3.8, 1.8))
	for q: Array in [[Vector3(3.96, 0.07, 0.05), Vector3(7.0, y + 2.68, -22.79)], [Vector3(3.96, 0.07, 0.05), Vector3(7.0, y + 0.82, -22.79)], [Vector3(0.07, 1.92, 0.05), Vector3(5.05, y + 1.75, -22.79)], [Vector3(0.07, 1.92, 0.05), Vector3(8.95, y + 1.75, -22.79)]]:
		caixa(q[0], q[1], _nog(), false)
	luz(Vector3(7.0, y + 2.9, -21.2), Color("fff4d8"), 1.6, 5.0)
	interagir(Vector3(7.0, y + 1.3, -22.3), Vector3(3.8, 1.6, 0.6), "ROTEIRO DE LIGAÇÕES — LER", _ler_roteiro)
	for i in 5:
		por("f02_uni_atendente", Vector3(11.2 + i * 0.78, y, -22.1), 0.05 * sin(i * 3.0))
	tubo(PackedVector3Array([Vector3(10.6, y + 2.05, -22.4), Vector3(14.9, y + 2.05, -22.4)]), 0.016, _latao(), false, false, 8)
	luz(Vector3(12.8, y + 2.6, -20.8), Color("fff4d8"), 1.5, 4.6)
	interagir(Vector3(12.7, y + 1.15, -21.3), Vector3(3.8, 1.6, 0.8), "UNIFORMES — OLHAR", _olhar_uniformes)
	modelo("lab_water_cooler", Vector3(17.6, y, -22.3), 0.0)
	modelo("lab_photocopier", Vector3(18.8, y, -14.0), -PI * 0.5)
	for i in 5:
		modelo("mrf_mil_filing_cabinet", Vector3(39.4, y, -20.0 + i * 0.75), -PI * 0.5)
	for q: Array in [[38.9, 21.8], [2.0, 21.9], [2.0, -21.8]]:
		_palma(Vector3(q[0], y, q[1]), 0.42)
	modelo("wall_clock", Vector3(20.0, y + 3.0, 22.79), PI, {"alt": 0.6, "colide": ""})
	var g := RandomNumberGenerator.new()
	g.seed = 5
	for i in 70:                                      # fichas pelo chão
		caixa(Vector3(0.21, 0.003, 0.297), Vector3(g.randf_range(2.6, 38.0), y + 0.006 + i * 0.0002, g.randf_range(-7.5, 21.5)), liso(Color("f3eedd") if i % 3 else Color("f2dc7a"), 0.9), false, Vector3(0, g.randf() * TAU, 0))
	# telefones que tocam, nas pontas das fileiras
	for q: Array in [[25.0, 3.6, 0.5], [25.0, 13.4, 0.5], [6.0, 18.3, -0.5], [38.6, 3.0, -0.5], [16.0, -5.6, 0.0], [37.8, -7.6, 0.0], [17.6, -18.4, 0.0]]:
		modelo("lab_utility_cabinet", Vector3(q[0], y, q[1]), PI * float(q[2]), {"alt": 0.86})
		_telefone(Vector3(q[0], y, q[1]), PI * float(q[2]), 4, {"alt": 0.86, "z": 0.0})
	_cabine_barraca8()
	zona("h13", Vector3(20.0, y + 2.0, 0), Vector3(40, 4.0, 46), {"piso": "tile", "eco": [0.5, 0.62, 0.03, 0.6], "amb": "amb_telefonia", "amb_db": -12.0})


func _pegou_cabo_y() -> void:
	main.falas([["Arranquei o cabo verde da central. Cem telefones reclamaram de uma vez, e depois calaram.", 3.2], ["No plugue, gravado: Y.", 2.2]])
	_atualizar_objetivo()


func _pegou_ramal() -> void:
	main.falas([["A lista de ramais. Quem fala com quem, no prédio inteiro.", 2.6], ["No fim da lista: “RAMAL 100 — ORELHÃO, PISCINAS”. O último cabo está lá.", 3.2]])
	_atualizar_objetivo()


func _olhar_uniformes() -> void:
	main.anotar("uniformes_h13", "Cabide da Telefonia: cinco uniformes iguais, camisa branca e colete escuro, todos com a plaquinha ATENDENTE. Eu já sei quem é o Atendente antes de ver.")
	await main.ler("Uniformes", "Cinco cabides, cinco uniformes iguais: camisa branca de manga comprida, colete escuro, crachá pendurado.\n\nTodos com a mesma plaquinha: ATENDENTE.\n\nEu já vi esse colete antes. Sei de quem é antes de ver quem está dentro. Não preciso nem olhar para o rosto.", [], {"papel": "papel_velho"})
	main.pista("f11", "h13")


func _ler_roteiro() -> void:
	main.tocar("papel", -14.0)
	main.anotar("roteiro_h13", "Telefonia: o quadro ROTEIRO DE LIGAÇÕES tem hora, ramal e a hora exata de cada risada minha. Tudo roteirizado. Quem liga já sabe quando eu vou rir.")
	await main.ler("Roteiro de ligações", "O quadro na parede está coberto de folhas de caderno, uma para cada ramal. Todas com a mesma tabela:\n\n    HORA   RAMAL   ASSUNTO\n\nE, em cada linha, uma anotação a lápis, na coluna da direita:\n\n    “aqui ela ri”   “aqui ela chora”   “aqui ela quase desliga”\n\nCada ligação que eu recebi desde que entrei neste hotel está aqui, com a hora certa e a minha reação. Até o “alô” que eu não ia dar.", [], {"papel": "papel_pautado", "letra": "mao"})


func _atender_telefonia() -> void:
	if main.trocando or not main.livre():
		return
	if main.marcado("h13_recusou"):
		main.legenda("Não. Aqui a lição é não atender.")
		return
	main.tocar("tel_brinquedo", -9.0)
	await main.ligacao([
		["voz", "Boa noite! Estamos ligando para lembrar que a sua linha está ativa."],
		["voz", "Você não precisa responder agora. Só precisa continuar na linha."],
		["", "A voz é igual à de todas as outras. Igual à minha, quando eu atendo."],
	], "voz")
	main.marcar("h13_recusou")
	main.tocar("phone_dead", -10.0)
	main.falas([["Desliguei. Aqui a lição é não atender.", 2.6], ["O epitáfio lá do farol dizia: “ignorei a voz que me chamava”. Agora eu entendo.", 3.4]])
	main.pista("g3", "h13")
	_atualizar_objetivo()


## Cabine à prova de som, 4 × 4 m. Aqui dentro os telefones param.
func _cabine_barraca8() -> void:
	var y := Y4
	var x0 := 32.0
	var x1 := 36.4
	var z0 := 14.4
	var z1 := 19.6
	var fora := pbr("dark_wood", 1.0, Color("9a7252"))
	parede(Vector3(x0, y, z0), Vector3(x1, y, z0), 2.9, 0.20, fora)
	parede(Vector3(x1, y, z0), Vector3(x1, y, z1), 2.9, 0.20, fora)
	parede(Vector3(x1, y, z1), Vector3(x0, y, z1), 2.9, 0.20, fora)
	parede(Vector3(x0, y, z1), Vector3(x0, y, z0), 2.9, 0.20, fora, [{"em": 2.5, "larg": 1.6, "alt": 2.1}], {"moldura": _latao(), "larg_moldura": 0.06})
	teto(x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1, y + 2.9, fora, 0.12)
	_chao(x0 + 0.1, z0 + 0.1, x1 - 0.1, z1 - 0.1, y, pbr("velour_velvet", 1.2, Color("6a7a90")), 0.012)
	# espuma em pirâmides
	var esp := PrismMesh.new()
	esp.size = Vector3(0.30, 0.10, 0.30)
	var esps: Array[Transform3D] = []
	for i in 14:
		for j in 8:
			for q: Array in [[Vector3(x0 + 0.35 + i * 0.30, y + 0.35 + j * 0.31, z0 + 0.10), Vector3.BACK], [Vector3(x0 + 0.35 + i * 0.30, y + 0.35 + j * 0.31, z1 - 0.10), Vector3.FORWARD]]:
				esps.append(Transform3D(_deita(q[1], (i + j) % 2), (q[0] as Vector3) + (q[1] as Vector3) * 0.05))
	for i in 16:
		for j in 8:
			esps.append(Transform3D(_deita(Vector3.LEFT, (i + j) % 2), Vector3(x1 - 0.15, y + 0.35 + j * 0.31, z0 + 0.30 + i * 0.30)))
	repetir(esp, esps, liso(Color("33404e"), 0.95))
	barraca(Vector3(35.0, y + 0.012, 17.0), -PI * 0.5)
	ponto("barraca", Vector3(14.0, Y1 + 0.05, -4.2), 0.6)
	luz(Vector3(34.0, y + 2.5, 17.0), Color("ffd9a2"), 1.4, 4.6)
	_placa_h("SILÊNCIO", Vector3(31.89, y + 2.35, 17.1), -PI * 0.5, 0.9, 0.13)
	zona("h14", Vector3(34.2, y + 1.5, 17.0), Vector3(4.2, 3.0, 5.0), {"piso": "carpet", "eco": [0.05, 0.96, 0.0, 0.2], "amb": "", "amb_db": -60.0})


static func _deita(n: Vector3, giro: int) -> Basis:
	var b := Basis(Quaternion(Vector3.UP, n))
	return b * Basis(Vector3.UP, PI * 0.5 * giro)


# ================================================================= COBERTURA
func _cobertura() -> void:
	_laje(Y5, pbr("concrete_floor_worn_001", 2.8, Color("a8a294")), [Rect2(KX0, KZ0, 14.0, 10.6)])
	_corredor_encolhe()
	_quarto_sem_numero()
	_terraco()


## 34 m de corredor que vai de 3,1 m de largura a 1,6. De longe parece ter o dobro.
func _corredor_encolhe() -> void:
	var y := Y5
	var papel := _estampa("papel_r", 1.3, "painted_plaster_wall")
	var o := {"rodape": _lambri(), "alt_rodape": 0.9, "cornija": _nog()}
	var n := 12
	var seg := func(t: float) -> Array:                   # [x, z norte, z sul, altura]
		return [lerpf(19.85, -13.85, t), lerpf(-12.35, -11.55, t), lerpf(-9.25, -9.95, t), lerpf(3.2, 2.35, t)]
	var fora := pbr("concrete_wall_006", 2.6, Color("a49c8c"))
	for i in n:
		var a: Array = seg.call(float(i) / n)
		var c: Array = seg.call(float(i + 1) / n)
		var h: float = (float(a[3]) + float(c[3])) * 0.5
		parede(Vector3(a[0], y, a[1]), Vector3(c[0], y, c[1]), h, 0.10, papel, [], o)
		parede(Vector3(c[0], y, c[2]), Vector3(a[0], y, a[2]), h, 0.10, papel, [], o)
		caixa(Vector3(float(a[0]) - float(c[0]) + 0.02, 0.06, 3.3), Vector3((float(a[0]) + float(c[0])) * 0.5, y + h + 0.03, -10.8), gesso(), false, Vector3(0, 0, (float(a[3]) - float(c[3])) / (float(a[0]) - float(c[0]))))
		var esc := lerpf(1.0, 0.70, float(i) / n)
		var xm: float = (float(a[0]) + float(c[0])) * 0.5
		var zn: float = (float(a[1]) + float(c[1])) * 0.5 + 0.055
		var zs: float = (float(a[2]) + float(c[2])) * 0.5 - 0.055
		_porta_falsa(Vector3(xm, y + 0.012, zn), 0.0, " ", esc)
		_porta_falsa(Vector3(xm, y + 0.012, zs), PI, " ", esc)
		_arandela(Vector3(float(c[0]) + 0.05, y + 1.9 * esc, float(c[1]) + 0.055), 0.0, esc)
		_arandela(Vector3(float(c[0]) + 0.05, y + 1.9 * esc, float(c[2]) - 0.055), PI, esc)
		if i % 2 == 1:
			luz(Vector3(c[0], y + 1.9 * esc, -10.8), Color("ffc27a"), 1.15 * esc, 5.4)
	parede(Vector3(20.0, y, -8.98), Vector3(-14.0, y, -8.98), 3.5, 0.16, fora)
	parede(Vector3(20.0, y, -12.6), Vector3(-14.0, y, -12.6), 3.5, 0.16, fora)
	piso(-14.0, -12.7, 20.0, -8.9, y + 3.62, pbr("roof_slates_02", 2.4, Color("8a8a8c")), 0.12)
	# carpete com o desenho encolhendo junto
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var m := _estampa("carpete_a", 1.0).duplicate() as StandardMaterial3D      # o tapete do andar das crianças
	m.uv1_triplanar = false
	m.uv1_scale = Vector3.ONE
	var passos := 60
	var u := 0.0
	var ant: Array = []
	for i in passos + 1:
		var s: Array = seg.call(float(i) / passos)
		var la: float = float(s[2]) - float(s[1])
		u += (33.7 / passos) / (la / 2.5) if i > 0 else 0.0
		var linha := [Vector3(s[0], y + 0.014, s[1]), Vector3(s[0], y + 0.014, s[2]), u]
		if not ant.is_empty():
			for v: Array in [[ant[0], ant[2], 0.0], [linha[1], linha[2], 2.0], [linha[0], linha[2], 0.0], [ant[0], ant[2], 0.0], [ant[1], ant[2], 2.0], [linha[1], linha[2], 2.0]]:
				st.set_normal(Vector3.UP)
				st.set_tangent(Plane(-1, 0, 0, 1))
				st.set_uv(Vector2(v[2], v[1]))
				st.add_vertex(v[0])
		ant = linha
	var mi := malha(st.commit(), Transform3D.IDENTITY, m)
	(mi.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	zona("h15b", Vector3(3.0, y + 1.5, -10.8), Vector3(33.6, 3.2, 3.2), {"piso": "carpet", "eco": [0.3, 0.8, 0.02, 0.45], "amb": "amb_hotel", "amb_db": -18.0})


func _quarto_sem_numero() -> void:
	var y := Y5
	var papel := _estampa("papel_v", 2.0, "painted_plaster_wall")
	var nog := _nog()
	var o := {"rodape": _lambri(), "alt_rodape": 1.2, "cornija": nog}
	parede(Vector3(-38, y, -23), Vector3(-14, y, -23), 5.0, 0.3, papel, [], o)
	parede(Vector3(-38, y, -5), Vector3(-38, y, -23), 5.0, 0.3, papel, [], o)
	parede(Vector3(-14, y, -5), Vector3(-38, y, -5), 5.0, 0.3, gesso(Color("e9e2d2")), [], o)
	parede(Vector3(-14, y, -23), Vector3(-14, y, -5), 5.0, 0.3, papel, [{"em": 12.25, "larg": 1.0, "alt": 2.13}, {"em": 14.6, "larg": 1.0, "alt": 2.13}], o)
	_caixotoes(-38, -23, -14, -5, y + 5.0, 4.0, gesso(), nog, 0.28)
	piso(-38.3, -23.3, -13.7, -4.7, y + 5.3, pbr("roof_slates_02", 2.4, Color("8a8a8c")), 0.2)
	_chao(-37.85, -22.85, -14.15, -5.15, y, pbr("herringbone_parquet", 1.6, Color("a07a56")), 0.012)
	_chao(-31.6, -20.0, -20.4, -11.6, y, _estampa("carpete_p", 1.3), 0.018)
	_porta_h(Vector3(-14, y, -10.75), "z", " ", {"nome": "PORTA SEM NÚMERO"}, 0.3)
	# cortinas de fora a fora: o quarto é grande demais para uma cama
	for q: Array in [[Vector3(-32.0, y + 4.72, -22.5), 0.0, 11.2], [Vector3(-20.2, y + 4.72, -22.5), 0.0, 11.4], [Vector3(-37.5, y + 4.72, -18.2), PI * 0.5, 8.6], [Vector3(-37.5, y + 4.72, -9.6), PI * 0.5, 8.4]]:
		pano(Vector2(q[2], 4.68), q[0], q[1], null, {"cor": Color("2f5a5a"), "dobras": 0.09, "forca": 0.012, "atravessa": 0.06})
	for q: Array in [[Vector3(23.6, 0.09, 0.09), Vector3(-26.0, y + 4.76, -22.5)], [Vector3(0.09, 0.09, 17.6), Vector3(-37.5, y + 4.76, -14.0)]]:
		caixa(q[0], q[1], _latao(), false)
	# ilha: cama de dossel, criado-mudo, abajur, escrivaninha
	modelo("GothicBed_01", Vector3(-30.2, y + 0.018, -17.6), 0.0)
	por("f02_criado", Vector3(-28.2, y + 0.018, -19.0), 0.0, Vector3.ONE * 1.15, "caixa")
	por("f02_abajur", Vector3(-28.35, y + 0.66, -19.1), 0.0, Vector3.ONE * 1.2)
	luz(Vector3(-28.2, y + 1.45, -18.8), Color("ffc98a"), 1.8, 7.0, true)
	_area_criado = interagir(Vector3(-28.2, y + 0.75, -18.55), Vector3(0.8, 0.9, 0.7), "CRIADO-MUDO — ABRIR", _abrir_criado)
	var vch := modelo("f02_chave_casa", Vector3(-28.0, y + 0.665, -18.85), 0.5, {"colide": "", "esc": 1.2})
	vch.add_to_group("lote_luz_chave_casa")
	vch.visible = false
	_area_chave_casa = pegar("chave_casa", Vector3(-28.0, y + 0.85, -18.65), Vector3(0.6, 0.5, 0.6), vch, _pegou_chave_casa)
	if _area_chave_casa != null:
		Fita02Andar.prompt(_area_chave_casa, "", false)
	modelo("ash_writing_desk", Vector3(-21.6, y + 0.018, -19.4), 0.0)
	modelo("dining_chair_02", Vector3(-21.6, y + 0.018, -18.4), PI, {"colide": ""})
	var alt_mesa := 0.78
	modelo("f02_comunicador", Vector3(-21.8, y + alt_mesa, -19.2), 0.25, {"colide": ""})
	luz(Vector3(-21.8, y + 1.3, -18.9), Color("8affa0"), 0.55, 2.6)
	interagir(Vector3(-21.7, y + 0.95, -18.9), Vector3(0.9, 0.7, 0.8), "COMUNICADOR — OLHAR", _olhar_comunicador)
	modelo("GothicCabinet_01", Vector3(-16.0, y + 0.012, -21.9), 0.0)
	modelo("ArmChair_01", Vector3(-24.4, y + 0.018, -13.4), PI * 0.9)
	por("f02_lustre_hotel", Vector3(-26.0, y + 4.9, -15.6), 0.3, Vector3(0.66, 0.50, 0.66))
	luz(Vector3(-26.0, y + 3.1, -15.2), Color("ffcf98"), 3.4, 15.0)
	for q: Array in [[-36.2, -7.4], [-15.4, -14.6], [-35.8, -20.6]]:
		por("f02_lampiao", Vector3(q[0], y + 0.012, q[1]), 0.4)
		luz(Vector3(q[0], y + 0.9, q[1]), Color("ffb870"), 1.4, 6.0)
	# o projetor de três entradas, apontado para a parede nua
	var pj := Vector3(-26.0, y, -10.4)
	caixa(Vector3(0.9, 0.80, 0.62), pj + Vector3(0, 0.40, 0), nog, true)
	por("f02_projetor_xyz", pj + Vector3(0, 0.80, 0), 0.0)
	for q: Array in [["luz_proj_lente", "f02_lente", Vector3(0.07, 0.945, 0.27), Vector3(PI * 0.5, 0, 0), 0.62], ["luz_proj_cabo_0", "f02_cabo_x", Vector3(-0.34, 0.80, 0.30), Vector3(0, 0.4, 0), 0.8], ["luz_proj_cabo_1", "f02_cabo_y", Vector3(-0.30, 0.80, 0.12), Vector3(0, 1.0, 0), 0.8], ["luz_proj_cabo_2", "f02_cabo_z", Vector3(-0.34, 0.80, -0.08), Vector3(0, 1.6, 0), 0.8]]:
		var v := modelo(q[1], pj + (q[2] as Vector3), 0.0, {"colide": "", "esc": q[4]})
		v.rotation = q[3]
		v.add_to_group("lote_" + str(q[0]))
		v.visible = false
	_area_proj = interagir(pj + Vector3(0, 1.05, 0.75), Vector3(1.3, 0.9, 0.9), "PROJETOR — LIGAR", _ligar_projetor)
	for q: String in ["ram509_xy", "ram509_z"]:                        # o áudio do site, canal por canal: X e Y num arquivo, Z no outro
		_proj_som.append(som3d(q, pj + Vector3(0, 1.0, 0), -13.0, 22.0, false, false))
	# a imagem: projeção de verdade (refletor com a figura) e um véu por cima para firmar o traço
	var spot := foco(pj + Vector3(0.07, 0.98, 0.35), Vector3(-26.0, y + 2.45, -5.15), Color.WHITE, 15.0, 8.5, 25.5, true)
	spot.light_projector = load("res://assets/fita02/tex/hot_projecao.png")
	spot.spot_attenuation = 0.4
	spot.spot_angle_attenuation = 0.15
	spot.distance_fade_enabled = false
	spot.visible = false
	_proj_luzes.append(spot)
	var veu := QuadMesh.new()
	veu.size = Vector2(4.7, 4.7)
	_proj_m = ShaderMaterial.new()
	_proj_m.shader = load("res://shaders/fita02/projecao_traco.gdshader")
	_proj_m.set_shader_parameter("predio", load("res://assets/fita02/tex/hot_proj_predio.png"))
	_proj_m.set_shader_parameter("rota", load("res://assets/fita02/tex/hot_proj_rota.png"))
	var mi := malha(veu, Transform3D(_b(PI), Vector3(-26.0, y + 2.45, -5.19)), _proj_m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.add_to_group("lote_luz_projeto")
	mi.visible = false
	var ref := luz(Vector3(-26.0, y + 2.0, -8.2), Color("ffe6c0"), 0.9, 9.0)
	ref.visible = false
	_proj_luzes.append(ref)
	# porta do terraço: sem maçaneta, três encaixes
	_porta_terraco = _porta_h(Vector3(-14, y, -8.4), "z", "TERRAÇO", {"nome": "PORTA DO TERRAÇO",
		"tranca": func() -> bool: return main.feito("rota_xyz"), "id": "porta_terraco",
		"aviso": "Sem maçaneta: três encaixes vazios, marcados X, Y e Z. Não abre sem os três canais."}, 0.3)
	for k in 3:
		esfera(Vector3(0.022, 0.030, 0.030), Vector3(-14.18, y + 1.35, -7.62 + 0.0 + k * 0.10), liso([Color("c23a30"), Color("3f9a55"), Color("3f66b8")][k], 0.3, 0.0, 1.4), false)
	zona("h15", Vector3(-26, y + 2.5, -14), Vector3(24, 5, 18), {"piso": "wood", "eco": [0.30, 0.78, 0.02, 0.45], "amb": "amb_hotel", "amb_db": -30.0})


func _olhar_comunicador() -> void:
	var som: AudioStreamPlayer = main.tocar("ram509_xy", -19.0)
	main.anotar("comunicador_h15", "No quarto sem número, um comunicador igual ao meu apita sozinho: bip, bop, bip. Um som que não faz sentido. Ainda bem que a voz não dá as caras.")
	await main.ler("Comunicador", "O comunicador está em cima da escrivaninha, com a luzinha verde piscando.\n\nBip. Bop. Bip. Bip. Bop.\n\nO som não é uma mensagem. Não tem letra, não tem voz. É só um ritmo, como alguém batendo no vidro de longe.\n\nDá vontade de responder. Não vou.", [], {"papel": "papel_velho"})
	if som != null and is_instance_valid(som):
		var tw := som.create_tween()
		tw.tween_property(som, "volume_db", -60.0, 0.5)
		tw.tween_callback(som.queue_free)


func _ligar_projetor() -> void:
	if main.trocando or not main.livre():
		return
	if main.marcado("rota_xyz"):
		await main.ler("A projeção", "Vermelho no X, verde no Y, azul no Z, a lente do farol no bocal.\n\nUm prédio de treze andares. O traço sobe em ziguezague pelos andares que eu já conheço e para no hotel. Em cima, três rabiscados, como se alguém ainda não soubesse o que tem lá.\n\nO traço termina onde começou.", ["res://assets/fita02/tex/hot_projecao.png"], {"papel": "papel_velho", "letra": "mao"})
		return
	var falta: Array = []
	if not main.tem("lente"):
		falta.append("a lente do farol (Praia, sala da lanterna)")
	if not main.tem("cabo_x"):
		falta.append("o cabo X, vermelho (biblioteca, 4º andar)")
	if not main.tem("cabo_y"):
		falta.append("o cabo Y, verde (Telefonia, 5º andar)")
	if not main.tem("cabo_z"):
		falta.append("o cabo Z, azul (orelhão das Piscinas)")
	if not main.tem("livro_vazio"):
		falta.append("o livro em branco (biblioteca, 4º andar)")
	if not falta.is_empty():
		main.tocar("erro", -9.0)
		await main.ler("O projetor", "O projetor está em cima da mesinha, com a lente vazia e três encaixes marcados X, Y e Z.\n\nAinda falta:\n- " + "\n- ".join(falta) + "\n\nEle não acende pela metade.", [], {"papel": "papel_velho"})
		return
	main.marcar("rota_xyz")
	main.diario("509")
	main.pista("h15", "k9")
	main.tocar("switch", -6.0)
	Fita02Andar.prompt(_area_proj, "PROJETOR — OLHAR")
	_atualizar_objetivo()
	mostrar_projecao(true, not main.pressa)
	await main.esperar(0.4)
	main.falas([["O barulho do comunicador. Agora com os três cabos.", 3.7], ["Treze andares. É este prédio.", 3.2], ["Do onze pro um. Do um pro quatro. É por onde eu passei.", 4.4],
		["Três, sete, seis, dez.", 4.3], ["Nove. Parou em mim.", 2.6], ["Faltam três. O último é onde eu comecei.", 4.2], ["O criado-mudo estalou. Destrancou sozinho.", 3.0]])


func _teste_projecao() -> void:                    # revisão: --seq=_teste_projecao:2.4:12
	main.player.teleport(Vector3(-24.2, Y5 + 0.05, -13.0), deg_to_rad(166.0))
	main.player.set_pitch(deg_to_rad(6.0))
	mostrar_projecao(true, true)


## desenhando = o traço aparece no tempo do áudio do RAM-509 (26,6 s); o refletor firma a imagem no fim.
func mostrar_projecao(on: bool, desenhando := false) -> void:
	lote("luz_projeto", on)
	_proj_m.set_shader_parameter("t", 0.0 if desenhando else 1.01)
	for l in _proj_luzes:
		if is_instance_valid(l):
			l.visible = on and not desenhando
	if not desenhando:
		return
	for s in _proj_som:
		s.play()
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: _proj_m.set_shader_parameter("t", v), 0.0, 1.01, 26.86)
	tw.tween_callback(func() -> void:
		main.tocar("acerto", -10.0)
		for l in _proj_luzes:
			var e := l.light_energy
			l.light_energy = 0.0
			l.visible = true
			create_tween().tween_property(l, "light_energy", e, 1.6))


func _abrir_criado() -> void:
	if main.trocando or not main.livre():
		return
	if main.marcado("criado_aberto"):
		main.legenda("A gaveta do criado-mudo já está aberta.")
		return
	if not main.marcado("rota_xyz"):
		main.tocar("trancado", -10.0)
		main.legenda("A gaveta não abre. Não é agora.")
		return
	main.marcar("criado_aberto")
	Fita02Andar.prompt(_area_criado, "", false)          # aberta, ela sai da frente da chave
	main.tocar("drawer_open", -8.0)
	lote("luz_chave_casa", true)
	if _area_chave_casa != null and is_instance_valid(_area_chave_casa):
		Fita02Andar.prompt(_area_chave_casa, "CHAVE DE CASA — PEGAR", true)
	main.legenda("A gaveta do criado-mudo abriu. Dentro, uma chave com um chaveiro de casinha laranja.", 4.0)


func _pegou_chave_casa() -> void:
	main.falas([["A chave da casa da minha mãe. Com o chaveiro de casinha que ela mesma fez.", 3.2], ["No criado-mudo de um hotel, na cobertura. Como é que isso veio parar aqui?", 3.2]])
	_atualizar_objetivo()


func _terraco() -> void:
	var y := Y5
	var muro := pbr("concrete_wall_006", 2.2, Color("b4ac9c"))
	var capa := pbr("concrete_floor_02", 1.6, Color("cfc6b4"))
	_chao(-13.9, -8.9, 35.9, 17.9, y, com_shader("res://shaders/fita02/asfalto.gdshader", {"cor_tex": load(TEX + "concrete_pavers_diff.jpg"), "rel_tex": load(TEX + "concrete_pavers_nor.jpg"),
		"rug_tex": load(TEX + "concrete_pavers_arm.jpg"), "tinta": Color("b8b2a4"), "metros": 2.2, "molhado": 0.62, "ganho": 1.35, "aneis": 0.0}), 0.012)
	for q: Array in [[Vector3(-14, y, 18), Vector3(36, y, 18)], [Vector3(36, y, 18), Vector3(36, y, 9.0)], [Vector3(36, y, 7.0), Vector3(36, y, -9)], [Vector3(36, y, -9), Vector3(34, y, -9)], [Vector3(-14, y, -5), Vector3(-14, y, 18)]]:
		parede(q[0], q[1], 1.05, 0.28, muro)
		var v: Vector3 = (q[1] as Vector3) - (q[0] as Vector3)
		caixa(Vector3(v.length() + 0.38, 0.08, 0.40), ((q[0] as Vector3) + (q[1] as Vector3)) * 0.5 + Vector3(0, 1.09, 0), capa, false, Vector3(0, atan2(-v.z, v.x), 0))
	for q: Array in [[Vector3(50, 3, 0.2), Vector3(11, y + 2.4, 18)], [Vector3(0.2, 3, 27), Vector3(-14, y + 2.4, 6.5)], [Vector3(0.2, 3, 9), Vector3(36, y + 2.4, 13.6)], [Vector3(0.2, 3, 16), Vector3(36, y + 2.4, -1.0)]]:
		bloqueio(q[0], q[1], Vector3.ZERO, true)
	# o letreiro por trás: caixas de aço, treliça, e as lâmpadas acesas só do outro lado
	var lx := 11.0
	var lz := 17.0
	for i in 9:
		por("f02_trelica", Vector3(lx - 10.4 + i * 2.6, y, lz), 0.0)
	bloqueio(Vector3(23.7, 5.0, 1.3), Vector3(lx, y + 2.5, lz - 0.4))
	letras("HOTEL ORIBELA", Vector3(lx, y + 3.15, lz + 0.14), 0.0, 3.0, liso(Color("33373a"), 0.5, 0.5), 0.24, "Limelight")
	letras("HOTEL ORIBELA", Vector3(lx, y + 3.15, lz + 0.29), 0.0, 2.90, liso(Color("ffd890"), 0.4, 0.0, 5.0), 0.05, "Limelight")
	for i in 32:
		var x := lx - 11.2 + i * 0.7
		fio(Vector3(x, y + 1.7 + 0.2 * sin(i), lz - 0.02), Vector3(x + 0.7, y + 1.7 + 0.2 * sin(i + 1.0), lz - 0.02), 0.16, 0.012, liso(Color("141414"), 0.6))
	var atras := luz(Vector3(lx - 1.0, y + 4.2, lz + 3.4), Color("ffb45a"), 34.0, 52.0, true)
	atras.distance_fade_enabled = false
	_letreiro_luz.append(atras)
	for x: float in [lx - 8.6, lx, lx + 8.6]:
		_letreiro_luz.append(luz(Vector3(x, y + 3.0, lz + 0.9), Color("ffb45a"), 2.4, 7.0))
	alvo_foto("foto_hotel", Vector3(lx, y + 2.9, lz - 1.4), 26.0, func() -> bool: return main.marcado("rota_xyz"), _foto_hotel_feita, true)
	# caixa d'água, respiros, varal, cadeiras de quem fumava aqui
	por("f02_caixa_dagua", Vector3(29.6, y, 14.0), 0.6)
	bloqueio(Vector3(2.4, 3.0, 2.4), Vector3(29.6, y + 1.5, 14.0))
	for q: Array in [[4.0, -6.0], [16.5, -5.8], [32.2, -1.2]]:
		caixa(Vector3(0.9, 0.9, 0.9), Vector3(q[0], y + 0.45, q[1]), pbr("rusty_metal_02", 1.2, Color("b0b4b4")), true)
		cilindro(0.34, 0.5, Vector3(q[0], y + 1.12, q[1]), pbr("rusty_metal_02", 0.9, Color("9aa0a0")), false)
		cilindro(0.52, 0.16, Vector3(q[0], y + 1.44, q[1]), pbr("rusty_metal_02", 0.9, Color("8a9090")), false, Vector3.ZERO, 0.08)
	modelo("radio_mast", Vector3(-10.0, y, 14.0), 0.0, {"alt": 6.0, "colide": ""})
	# o varal fica do lado da passarela: perto da porta, os lençóis tapavam o letreiro na primeira olhada
	var vx := 28.4
	var vz := -4.6
	for k in 2:
		fio(Vector3(vx - 8.0, y + 2.1, vz + k * 1.6), Vector3(vx, y + 2.1, vz + k * 1.6), 0.10, 0.006)
		for i in 3:
			pano(Vector2(1.9, 1.6), Vector3(vx - 6.6 + i * 2.5 + k * 0.4, y + 2.02, vz + k * 1.6), 0.0, null, {"cor": Color("7f796e"), "dobras": 0.03, "forca": 0.34, "ritmo": 1.6, "atravessa": 0.6})
	for x: float in [vx - 8.0, vx]:
		cilindro(0.035, 2.2, Vector3(x, y + 1.1, vz + 0.8), liso(Color("4a4e52"), 0.5, 0.5), true)
		caixa(Vector3(0.05, 0.05, 1.9), Vector3(x, y + 2.12, vz + 0.8), liso(Color("4a4e52"), 0.5, 0.5), false)
	# por fora o hotel é reboco: sem isto, o papel de parede da escadaria e do quarto aparecia do lado de cá
	var reb := pbr("concrete_wall_006", 2.6, Color("a49c8c"))
	parede(Vector3(34.15, y, -8.74), Vector3(20.0, y, -8.74), 3.62, 0.10, reb)
	parede(Vector3(-13.73, y, -8.9), Vector3(-13.73, y, -4.68), 5.3, 0.10, reb, [{"em": 0.5, "larg": 1.0, "alt": 2.13}])
	caixa(Vector3(24.5, 5.3, 0.06), Vector3(-26.2, y + 2.65, -4.80), reb, false)      # a parede da projeção é de gesso só por dentro
	for q: Array in [[Vector3(34.2, 0.10, 0.22), Vector3(3.0, y + 3.60, -8.86)], [Vector3(14.3, 0.10, 0.30), Vector3(27.1, y + 3.68, -8.78)]]:
		caixa(q[0], q[1], capa, false)
	_arandela(Vector3(-13.66, y + 2.55, -7.35), PI * 0.5, 1.2)
	luz(Vector3(-13.1, y + 2.4, -7.6), Color("ffc27a"), 1.6, 6.0)
	# máquinas de ar, canos e o rufo: o avesso de um hotel
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 916
	for q: Array in [[-13.0, -2.4], [-13.0, 0.0], [-13.0, 2.4], [-13.0, 9.4]]:
		modelo("exterior_aircon_unit", Vector3(q[0], y + 0.18, q[1]), PI * 0.5 + rnd.randf_range(-0.04, 0.04), {"alt": 1.05})
		for s: float in [-0.42, 0.42]:
			caixa(Vector3(0.9, 0.18, 0.10), Vector3(q[0], y + 0.09, float(q[1]) + s), muro, false)
	for q: Array in [[0.055, 0.30, "8a5a3a"], [0.040, 0.44, "9aa0a0"], [0.070, 0.62, "6a4c3a"]]:
		var cano := liso(Color(str(q[2])), 0.55, 0.6)
		tubo(PackedVector3Array([Vector3(-13.55, y + q[1], -4.2), Vector3(-13.55, y + q[1], 12.6), Vector3(-13.55, y + q[1], 13.6), Vector3(-13.0, y + q[1], 17.55), Vector3(-2.6, y + q[1], 17.55)]), q[0], cano, false, false, 8)
	for x: float in [2.0, 8.5, 15.0, 27.5]:             # canos que saem da casa e sobem para lugar nenhum
		cilindro(0.06, 3.5, Vector3(x, y + 1.75, -8.60), liso(Color("4a4e52"), 0.5, 0.5), false)
		for k in 3:
			caixa(Vector3(0.18, 0.04, 0.10), Vector3(x, y + 0.6 + k * 1.2, -8.64), liso(Color("3a3e42"), 0.5, 0.5), false)
	for q: Array in [[6.4, 13.4, 2.7], [8.0, 13.0, 3.4]]:
		por("f02_cadeira_rest", Vector3(q[0], y + 0.012, q[1]), q[2], Vector3.ONE, "caixa")
	# passarela de ferro para o prédio do lado, e a escada de incêndio que continua descendo
	var tij := pbr("brick_wall_10", 2.4, Color("a88a78"))
	caixa(Vector3(3.0, 46.0, 34.0), Vector3(42.2, y - 9.0, 6.0), tij, true)
	for iz in 8:
		for iy in 7:
			var p := Vector3(40.66, y - 17.4 + iy * 3.6, -8.0 + iz * 4.0)
			if absf(p.z - 8.0) < 1.2 and absf(p.y - y - 0.6) < 1.9:
				continue
			var acesa := (iz * 5 + iy * 3) % 11 == 0
			caixa(Vector3(0.06, 1.7, 1.1), p, liso(Color("ffcf8a"), 0.4, 0.0, 1.3) if acesa else liso(Color("10141c"), 0.15, 0.2), false)
			caixa(Vector3(0.14, 0.10, 1.4), p + Vector3(-0.03, -0.92, 0), capa, false)
			caixa(Vector3(0.10, 0.05, 1.1), p + Vector3(-0.02, 0, 0), capa, false)
	por("f02_passarela", Vector3(38.3, y, 8.0))
	bloqueio(Vector3(4.6, 0.10, 1.6), Vector3(38.3, y - 0.05, 8.0))
	for s: float in [-1.0, 1.0]:
		bloqueio(Vector3(4.6, 1.2, 0.08), Vector3(38.3, y + 0.6, 8.0 + s * 0.78), Vector3.ZERO, true)
	for k in 4:
		por("f02_lance_ferro", Vector3(40.1, y - 2.8 * k, 10.25 if k % 2 == 0 else 10.25), PI * 0.5 if k % 2 else -PI * 0.5)
	por("f02_folha_porta", Vector3(40.66, y, 8.0), -PI * 0.5, Vector3(1.15, 1.04, 1.0))
	por("f02_batente", Vector3(40.70, y, 8.0), -PI * 0.5, Vector3(1.15, 1.04, 1.0))
	esfera(Vector3(0.10, 0.10, 0.10), Vector3(40.55, y + 2.75, 8.0), liso(Color("ff8a5a"), 0.4, 0.0, 3.0), false)
	luz(Vector3(40.1, y + 2.7, 8.0), Color("ff9a5a"), 1.8, 7.0)
	passagem("E10", Vector3(39.9, y + 1.15, 8.0), Vector3(0.9, 1.9, 1.3), "ESCADA DE INCÊNDIO — DESCER", Vector3(35.0, y + 0.05, 8.0), PI * 0.5, Vector3(40.68, y + 1.6, 9.35), -PI * 0.5)
	# o céu daqui é preto de propósito; o que clareia o piso e as muretas é o avesso do letreiro e uma sobra azul que não vem de lugar nenhum
	for q: Array in [[-7.0, 3.0], [6.0, 0.0], [18.0, 3.0], [30.0, 0.0]]:
		luz(Vector3(q[0], y + 7.5, q[1]), Color("7f9ae0"), 12.0, 25.0)
	for i in 10:
		facho(Vector3(lx - 9.9 + i * 2.2, y + 3.4, lz - 0.2), Vector3(lx - 10.8 + i * 2.4, y + 0.05, lz - 9.5), 0.36, 1.05, Color("ffb45a"), 0.075, 1.3)
	for z: float in [-5.0, 17.0]:
		luz(Vector3(38.2, y + 3.2, z), Color("ff9a4a"), 3.2, 13.0)
		_arandela(Vector3(40.70, y + 2.9, z), -PI * 0.5, 1.4)
	som3d("vento_alcapao", Vector3(11.0, y + 4.0, 4.0), -12.0, 40.0, true, true)
	zona("h16", Vector3(13, y + 4, 4.6), Vector3(54, 8, 27), {"piso": "concrete", "eco": [0.25, 0.8, 0.02, 0.5], "amb": "", "amb_db": -60.0})


func _foto_hotel_feita() -> void:
	main.falas([["O letreiro visto por trás. Lâmpadas queimadas, fiação pendurada, as letras todas ao contrário.", 3.4], ["E atrás de tudo, o céu. Preto. Sem uma estrela. Ninguém pintou esse céu ainda.", 3.4]])
	_atualizar_objetivo()


# ================================================================= ambiente, luz e estado
func ambiente(env: Environment) -> void:
	env.ambient_light_color = Color(0.56, 0.54, 0.52)
	env.ambient_light_energy = 0.62
	env.tonemap_exposure = 1.06
	env.glow_intensity = 0.26
	env.glow_bloom = 0.14
	env.glow_hdr_threshold = 1.1
	env.ssao_enabled = true
	env.ssr_enabled = false
	env.volumetric_fog_enabled = false
	env.sdfgi_enabled = true
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = 0.25
	env.sdfgi_bounce_feedback = 0.45


func ao_entrar() -> void:
	main.vinheta(0.40)
	main.player.agacha_corpo = true
	if not main.marcou.is_connected(_ao_mudar):
		main.marcou.connect(_ao_mudar)
	if not main.entrou_na_sala.is_connected(_ao_sala):
		main.entrou_na_sala.connect(_ao_sala)
	_sala_atual = str(main.sala)
	_lotes_proj()
	if main.marcado("rota_xyz"):
		mostrar_projecao(true)
		Fita02Andar.prompt(_area_proj, "PROJETOR — OLHAR")
	if main.marcado("criado_aberto"):
		Fita02Andar.prompt(_area_criado, "", false)
	if main.marcado("criado_aberto") and not main.tem("chave_casa") and _area_chave_casa != null and is_instance_valid(_area_chave_casa):
		lote("luz_chave_casa", true)
		Fita02Andar.prompt(_area_chave_casa, "CHAVE DE CASA — PEGAR", true)
	if main.marcado("tel_207") and _fone_207 != null:
		_fone_207.stop()
	_at.no_balcao(false)
	_ver_pisos(true)
	_ajustar_luz()
	_atualizar_objetivo()


func ao_renascer() -> void:
	_calar()
	_toca_t = 16.0
	_at.sumir()
	_ver_pisos(true)


func _notification(what: int) -> void:
	super(what)
	if what == NOTIFICATION_EXIT_TREE and is_instance_valid(main) and is_instance_valid(main.player):
		main.player.agacha_corpo = false
		main.player.cam_agachada = PlayerCharacter.CAM_CROUCH_HEIGHT


func _lotes_proj() -> void:
	lote("luz_proj_lente", main.tem("lente"))
	lote("luz_proj_cabo_0", main.tem("cabo_x"))
	lote("luz_proj_cabo_1", main.tem("cabo_y"))
	lote("luz_proj_cabo_2", main.tem("cabo_z"))


func _ao_mudar(_id: String) -> void:
	_lotes_proj()
	_atualizar_objetivo()


func _ao_sala(id: String) -> void:
	_sala_atual = id
	_ajustar_luz()
	main.player.cam_agachada = 0.80 if id == "h11" else PlayerCharacter.CAM_CROUCH_HEIGHT
	if id == "h11" and not main.marcado("h11_dica"):
		main.marcar("h11_dica")
		main.falas([["Um hotel inteiro na metade do tamanho.", 2.4], ["Agachada, parece o andar de baixo. Igualzinho. Só a cor do tapete mudou.", 3.2]])
	if id == "h16" and not main.marcado("h16_silencio"):
		main.marcar("h16_silencio")
		main.falas([["Os telefones pararam. Todos. De uma vez.", 2.6], ["Aqui fora, só o letreiro e o céu preto.", 2.6]])
	if id in ["h15", "h15b", "h16", "h14", "h11", "h12"]:
		_calar()
		if _at.fase in ["indo", "fone", "olha", "segue", "porta"]:
			_at.sumir()


## [cor do ambiente, energia, exposição, preenchimento da câmera]
const LUZ_SALA := {
	"h1": [Color(0.62, 0.56, 0.49), 0.72, 1.06, 0.40], "h2": [Color(0.60, 0.55, 0.48), 0.72, 1.06, 0.40],
	"h3": [Color(0.64, 0.46, 0.42), 0.95, 1.08, 0.42], "h4": [Color(0.60, 0.54, 0.48), 0.70, 1.05, 0.40],
	"h0": [Color(0.60, 0.54, 0.47), 0.72, 1.06, 0.42], "h5": [Color(0.58, 0.54, 0.48), 0.66, 1.04, 0.36],
	"h6": [Color(0.60, 0.54, 0.47), 0.80, 1.06, 0.40], "h9": [Color(0.58, 0.58, 0.54), 0.72, 1.02, 0.36],
	"h7": [Color(0.56, 0.60, 0.68), 1.5, 1.10, 0.60], "h10": [Color(0.60, 0.55, 0.48), 0.80, 1.04, 0.38],
	"h11": [Color(0.58, 0.58, 0.54), 0.74, 0.98, 0.32], "h12": [Color(0.60, 0.53, 0.45), 0.90, 1.06, 0.42],
	"h13": [Color(0.52, 0.58, 0.54), 0.76, 1.04, 0.36], "h14": [Color(0.58, 0.54, 0.50), 0.80, 1.06, 0.40],
	"h15": [Color(0.58, 0.53, 0.47), 0.90, 1.05, 0.40], "h15b": [Color(0.62, 0.50, 0.44), 0.90, 1.06, 0.40],
	"h16": [Color(0.42, 0.50, 0.72), 1.25, 1.08, 0.36],
}


func _ajustar_luz() -> void:
	if main.ambiente == null:
		return
	main.ambiente.ssr_enabled = _sala_atual == "h16"      # lá fora o letreiro aparece de novo nas poças; aqui dentro não há piso que peça
	var l: Array = LUZ_SALA.get(_sala_atual, LUZ_SALA["h5"])
	main.cor_ambiente(l[0])
	main.base_ambiente(l[1], l[2])
	main.fill_luz(l[3])


func _atualizar_objetivo() -> void:
	if main.trocando:
		return
	if not main.tem("chave_2"):
		if not main.marcado("h2_campainha"):
			main.objetivo("Recepção: tocar a campainha do balcão")
		else:
			main.objetivo("Recepção: assinar o livro de hóspedes para receber a chave do 2º andar")
	elif not main.tem("chave_4"):
		main.objetivo("3º andar, em reforma: achar a chave do 4º. No 2º, o quarto 207 está aberto")
	elif not main.feito("livro_vazio") or not main.tem("cabo_x"):
		main.objetivo("4º andar: na biblioteca, pegar o livro em branco e o cabo vermelho")
	elif not main.tem("cabo_y") or not main.tem("ramal"):
		main.objetivo("5º andar (Telefonia): pegar o cabo verde da central e a lista de ramais")
	elif not main.tem("cabo_z"):
		main.objetivo("O último cabo está no orelhão das Piscinas. A corda de lençóis da rouparia, no 2º andar, desce até lá")
	elif not main.marcado("rota_xyz"):
		main.objetivo("Cobertura: no quarto sem número, ligar o projetor com a lente, os três cabos e o livro" if main.tem("lente") else "O projetor pede a lente do farol. Ficou na Praia, na sala da lanterna: degraus de pedra do saguão (E8)")
	elif not main.tem("chave_casa"):
		main.objetivo("Abrir o criado-mudo e pegar a chave de casa")
	elif not main.feito("foto_hotel"):
		main.objetivo("Terraço: fotografar o letreiro por trás")
	else:
		main.objetivo("Descer a escada de incêndio (E10)")


## Em que piso está este ponto (0 térreo e galeria, 1..4, 5 cobertura).
func _piso_de(p: Vector3) -> int:
	if p.y >= Y5 - 0.4:
		return 5
	if p.y >= Y3 - 0.4 and p.x < 0.0 and absf(p.z) < 14.2:
		return 3
	for k: int in [4, 3, 2, 1]:
		if p.y >= float(POCO[k]) - 0.4:
			return k
	return 0


func _no_poco(p: Vector3) -> bool:
	return p.x > KX0 and p.x < KX1 and p.z < KZ1 and p.y > GAL - 1.0


## Só o piso dela fica aceso e mobiliado; na escadaria, também os vizinhos.
func _ver_pisos(ja := false) -> void:
	var p: Vector3 = main.player.global_position
	var k := _piso_de(p)
	var no := _no_poco(p)
	var cod := k * 2 + int(no)
	if cod != _piso_on or ja:
		_piso_on = cod
		for i in 6:
			var on: bool = absi(i - k) <= 1 if no else i == k or (k == 0 and i == 0)
			for n in _pisos[i]:
				if is_instance_valid(n):
					n.visible = on
	for q: Dictionary in _quartos:
		var on: bool = k == 1 and ((q["porta"] as Fita02Porta).aberta or (q["ret"] as Rect2).has_point(Vector2(p.x, p.z)))
		if on != bool(q["on"]) or ja:
			q["on"] = on
			for n in q["nos"]:
				if is_instance_valid(n):
					n.visible = on


# ================================================================= telefones e o Atendente
func fone_em(i: int) -> Vector3:
	return _fones[i]["em"]


func frente_do_fone(i: int) -> Vector3:
	var f: Dictionary = _fones[i]
	var p: Vector3 = (f["em"] as Vector3) + _b(f["yaw"]) * Vector3(0, 0, 0.75)
	return Vector3(p.x, float(POCO[int(f["piso"])]) + 0.05, p.z)


func _quarto_de(p: Vector3) -> Dictionary:
	for q: Dictionary in _quartos:
		if absf(p.y - float(q["y"])) < 2.0 and (q["ret"] as Rect2).has_point(Vector2(p.x, p.z)):
			return q
	return {}


## Dentro de um quarto com a porta fechada ele não procura: bate e vai embora.
func escondida(p: Vector3) -> bool:
	var q := _quarto_de(p)
	return not q.is_empty() and not (q["porta"] as Fita02Porta).aberta


func frente_da_porta(p: Vector3) -> Vector3:
	return _quarto_de(p).get("frente", p)


func _calar() -> void:
	if _toca < 0:
		return
	var f: Dictionary = _fones[_toca]
	if f["som"] != null:
		(f["som"] as AudioStreamPlayer3D).stop()
	(f["luz"] as OmniLight3D).light_energy = 0.0
	(f["mat"] as StandardMaterial3D).emission_energy_multiplier = 0.0
	Fita02Andar.prompt(f["area"], "TELEFONE — LIGAR PARA OUTRO RAMAL", true)
	_toca = -1


## Faz o telefone i tocar e chama o Atendente até ele.
func tocar_fone(i: int) -> void:
	_calar()
	_toca = i
	_ult = [_ult[1], i]
	var f: Dictionary = _fones[i]
	if f["som"] != null:
		(f["som"] as AudioStreamPlayer3D).play()
	Fita02Andar.prompt(f["area"], "TELEFONE TOCANDO — TIRAR DO GANCHO", true)
	var k := int(f["piso"])
	var p: Vector3 = main.player.global_position
	if not _at.visible or _piso_de(_at.global_position) != k or _at.fase in ["balcao", "some"]:
		var melhor := Vector3.INF
		var nota := -1.0
		for e: Vector3 in ENTRADAS[k]:
			var d := e.distance_to(p)
			var v := minf(d, 30.0) - 0.35 * e.distance_to(f["em"]) - (100.0 if d < 13.0 else 0.0)
			if melhor == Vector3.INF or v > nota:
				nota = v
				melhor = e
		_at.global_position = melhor
		_at.velocity = Vector3.ZERO
	_at.ir_atender(i)


const ENTRADAS := {
	1: [Vector3(-36.6, 11.05, 0.0), Vector3(36.4, 11.05, 0.0), Vector3(-36.4, 11.05, 16.5), Vector3(25.5, 11.05, 16.4), Vector3(-17.5, 11.05, 13.0), Vector3(7.5, 11.05, 13.0), Vector3(25.5, 11.05, -7.6)],
	2: [Vector3(-38.0, 14.75, -20.6), Vector3(38.0, 14.75, 20.6), Vector3(-38.0, 14.75, 20.6), Vector3(37.6, 14.75, -4.4), Vector3(12.0, 14.75, -20.6), Vector3(4.0, 14.75, 20.8)],
	4: [Vector3(38.6, 21.75, 21.0), Vector3(3.4, 21.75, 21.2), Vector3(18.0, 21.75, -20.8), Vector3(37.0, 21.75, -20.6), Vector3(3.0, 21.75, -12.0), Vector3(25.4, 21.75, 21.0)],
}


func atendeu(i: int) -> void:
	if _toca == i:
		_calar()
	_toca_t = randf_range(13.0, 21.0)


func _usar_fone(i: int) -> void:
	if main.trocando or not main.livre():
		return
	main.tocar("tel_atende", -8.0)
	if _toca == i:
		_calar()
		_toca_t = randf_range(18.0, 26.0)
		main.falas([["Tirei do gancho e pus de volta. Parou.", 2.2], ["Mas ele já vem vindo pra cá.", 2.0]])
		return
	var longe := -1
	var d := 0.0
	for k in _fones.size():
		if int(_fones[k]["piso"]) == int(_fones[i]["piso"]) and fone_em(k).distance_to(fone_em(i)) > d:
			d = fone_em(k).distance_to(fone_em(i))
			longe = k
	main.legenda("Disquei um ramal do outro lado do andar. Está chamando.", 3.0)
	_toca_t = 26.0
	tocar_fone(longe)


## De tempos em tempos toca o telefone mais perto dela.
func _dirigir(delta: float) -> void:
	if main.sem_ameacas or main.marcado("h16_silencio") or not main.livre():
		return
	var p: Vector3 = main.player.global_position
	var k := _piso_de(p)
	if not k in [1, 2, 4] or _no_poco(p) or _sala_atual == "h14" or _at.fase in ["segue", "porta"]:
		return
	_toca_t -= delta
	if _toca_t > 0.0:
		return
	if _toca >= 0:
		_calar()
		_toca_t = randf_range(12.0, 20.0)
		return
	var perto := -1
	var d := 28.0
	for i in _fones.size():
		if int(_fones[i]["piso"]) != k or i in _ult:
			continue
		var q := fone_em(i).distance_to(p)
		if q < d and q > 3.0:
			d = q
			perto = i
	if perto < 0:
		_toca_t = 4.0
		return
	_toca_t = 32.0
	tocar_fone(perto)
	if not main.marcado("h_fone"):
		main.marcar("h_fone")
		main.falas([["Um telefone tocando no corredor.", 2.2], ["Num hotel, quando toca, alguém vem atender.", 2.6]])
		main.dica([Game.key_label("interact", "E"), "telefone: calar ou ligar para outro ramal", "PORTA", "quarto fechado ele não abre"], 9.0)


## O Atendente. Anda até o telefone que toca, atende, olha em volta e vai embora. Se a vê, vem oferecer ajuda.
class Atendente extends Fita02Ameaca:
	var hotel: Node
	var fase := "balcao"         # balcao, some, indo, fone, olha, segue, porta
	var fone := -1
	var t := 0.0
	var visto := Vector3.ZERO
	var cisma := 0.0

	func no_balcao(vira: bool) -> void:
		fase = "balcao"
		visible = true
		global_position = hotel.BALCAO
		velocity = Vector3.ZERO
		rotation.y = 0.0 if vira else 1.15
		animar("vira" if vira else "parado")

	func sumir() -> void:
		fase = "some"
		visible = false
		velocity = Vector3.ZERO

	func ir_atender(i: int) -> void:
		fone = i
		fase = "indo"
		visible = true
		cisma = 0.0
		t = 40.0

	func _percebe(delta: float) -> bool:
		var j: Vector3 = main.player.global_position
		# de longe só para a frente; de perto também de lado (quem passa em frente à porta aberta, olha para dentro)
		var perto: bool = (ve_jogador(9.0 if hotel._piso_de(j) == 1 else 13.0, 58.0) or ve_jogador(4.6, 105.0)) and not hotel.escondida(j)
		cisma = clampf(cisma + (delta if perto else -delta * 0.6), 0.0, 2.0)
		if cisma < 0.45:
			return false
		fase = "segue"
		visto = j
		t = 4.0
		falar("atendente_%d" % (2 + randi() % 3), 0.0)
		main.legenda("— Posso ajudar?", 2.6, "atendente")
		main.tremer(0.25, 0.5)
		return true

	func agir(delta: float) -> void:
		t -= delta
		if fase in ["balcao", "some"]:
			return
		if fase != "porta" and pegar_se_perto(8.0):
			sumir()
			return
		match fase:
			"indo":
				if _percebe(delta):
					return
				animar("andar", 1.0)
				if ir_ate(hotel.frente_do_fone(fone), 1.65, delta, 0.35) or t <= 0.0:
					fase = "fone"
					t = 6.5
					hotel.atendeu(fone)
					animar("parado")
					falar("atendente_1", -1.0)
					if distancia() < 16.0:
						main.legenda("— Hotel Oribela, boa noite.", 3.0, "atendente")
			"fone":
				olhar_para(hotel.fone_em(fone), delta, 6.0)
				parar(delta)
				if t <= 0.0:
					fase = "olha"
					t = 4.2
			"olha":
				parar(delta)
				rotation.y += delta * 1.5
				if not _percebe(delta) and t <= 0.0:
					sumir()
			"segue":
				main.caca()
				var j: Vector3 = main.player.global_position
				if hotel.escondida(j):
					fase = "porta"
					t = 14.0
					visto = hotel.frente_da_porta(j)
					return
				if absf(j.y - global_position.y) < 1.8 and ve_jogador(18.0, 100.0):
					visto = j
					t = 3.4
				if ir_ate(j if t > 1.2 else visto, 2.55, delta, 0.5):
					animar("parado")
				else:
					animar("andar", 1.45)
				if t <= 0.0 or hotel._piso_de(j) in [0, 3, 5]:
					fase = "olha"
					t = 4.2
					cisma = 0.0
					animar("parado")
			"porta":
				if not hotel.escondida(main.player.global_position):
					fase = "segue"
					t = 3.0
					return
				main.ameaca(0.45)
				animar("andar", 1.1)
				if ir_ate(visto, 1.9, delta, 0.35):
					olhar_para(main.player.global_position, delta, 5.0)
					animar("parado")
					if t > 6.0:
						t = 6.0
						falar("porta_bate", 2.0)
						main.legenda("— Serviço de quarto.", 3.0, "atendente")
				if t <= 0.0:
					sumir()
					main.falas([["Os passos foram embora.", 2.2]])


func _process(delta: float) -> void:
	_t += delta
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.15
		_ver_pisos()
	_dirigir(delta)
	if _toca >= 0:                                       # a lâmpada pisca com a campainha
		var on := fmod(_t, 0.5) < 0.28
		(_fones[_toca]["luz"] as OmniLight3D).light_energy = 1.6 if on else 0.15
		(_fones[_toca]["mat"] as StandardMaterial3D).emission_energy_multiplier = 5.0 if on else 0.4
	var p: Vector3 = main.player.global_position
	if _maquete_luz != null and _piso_de(p) == 2:        # a luzinha da maquete é ela, no mesmo lugar, 40 vezes menor
		var c: Vector3 = _maquete_luz.get_meta("centro")
		var q := c + Vector3(clampf(p.x, -39.0, 39.0), 15.6, clampf(p.z, -22.0, 22.0)) / 40.0
		_maquete_luz.position = _maquete_luz.position.lerp(q, clampf(delta * 5.0, 0.0, 1.0))
		_maquete_omni.position = _maquete_luz.position
	if _luva != null and p.y < 5.0:                      # a mão esquerda anda sozinha pelas teclas graves
		var c2: Vector3 = _luva.get_meta("casa")
		var comp := floorf(_t * 1.5)
		var bate := 1.0 - minf(1.0, fmod(_t * 1.5, 1.0) * 3.0)
		_luva.position = _luva.position.lerp(c2 + _luva.basis.x * 0.20 * sin(comp * 2.3), clampf(delta * 9.0, 0.0, 1.0))
		_luva.position.y = c2.y - 0.022 * bate
	if not _letreiro_luz.is_empty() and p.y > Y5 - 1.0:  # mau contato no letreiro
		var f := 0.35 if fmod(_t, 7.3) < 0.16 or fmod(_t, 11.9) < 0.10 else 1.0
		_letreiro_luz[0].light_energy = 34.0 * f


# ================================================================= robô
## Prova de que ele anda: fecha-a no 207, toca um telefone longe e espera ele chegar.
func _prova_atendente() -> bool:
	if _prova == 0:
		_prova = 1
		_em_prova = true
		_sem = main.sem_ameacas
		main.sem_ameacas = false
		tocar_fone(3)
	if _prova == 1 and _at.fase == "fone":
		_prova = 2
	if _prova == 2:
		main.sem_ameacas = _sem
		_at.sumir()
		return _at.global_position.distance_to(frente_do_fone(3)) < 1.2
	return false


## Solta o Atendente no corredor, vindo do leste, com a porta do 207 aberta e ela lá dentro.
func _prova_corredor() -> void:
	_em_prova = true
	_calar()
	_at.global_position = Vector3(22.0, Y1 + 0.05, 0.3)
	_at.rotation.y = -PI * 0.5
	main.sem_ameacas = false
	tocar_fone(1)
	_at.global_position = Vector3(22.0, Y1 + 0.05, 0.3)


func roteiro() -> Array:
	return [
		["conferir", "início no saguão (E8)", func() -> bool: return main.andar.pontos.has("inicio") and main.andar.pontos.has("E8")],
		["ir", Vector3(3.6, 0.05, 15.6)],
		["usar", "MUDA: A QUE SE PENDURA"],
		["conferir", "pegou a muda 3", func() -> bool: return main.tem("muda_3")],
		["ir", Vector3(13.2, 0.05, 16.2)],
		["usar", "LIVRO DE HÓSPEDES — LER"],
		["ir", Vector3(-31.0, 0.05, 15.6)],
		["usar", "PIANO — OLHAR"],
		["ir", Vector3(-24.4, 0.05, 2.0)],
		["usar", "MESA RESERVADA — OLHAR"],
		["usar", "CARDÁPIO — LER"],
		["ir", Vector3(-7.0, 0.05, 0.2)],
		["usar", "TRAVESSA DE CENOURA — OLHAR"],
		["ir", Vector3(9.0, 0.05, -14.6)],
		["usar", "CAMPAINHA — TOCAR"],
		["esperar", func() -> bool: return main.marcado("h2_campainha"), 6.0, "campainha tocou"],
		["ir", Vector3(11.5, 0.05, -14.9)],
		["responder", "O nome da plaquinha"],
		["usar", "LIVRO DE HÓSPEDES — ASSINAR"],
		["esperar", func() -> bool: return main.tem("chave_2"), 6.0, "assinou o livro e recebeu a chave do 2º"],
		# escadaria nobre, grade e o poço: tudo a pé
		["ir", Vector3(27.85, 5.25, -6.6)],
		["conferir", "subiu a escadaria nobre a pé", func() -> bool: return main.player.global_position.y > 5.0],
		["usar", "GRADE DA ESCADARIA"],
		["reto", [Vector3(27.85, 5.25, -7.6), Vector3(27.85, 5.25, -10.6)]],
		["ir", Vector3(25.5, Y1 + 0.05, -6.4)],
		["conferir", "chegou ao 2º pela escada", func() -> bool: return main.player.global_position.y > 10.9],
		["usar", "PLANTA DO ANDAR — LER"],
		["ir", Vector3(6.0, Y1 + 0.05, -0.2)],
		["usar", "QUARTO 206"],
		["reto", [Vector3(6.0, Y1 + 0.05, -0.4), Vector3(6.0, Y1 + 0.05, -4.0)]],
		["usar", "O TETO — OLHAR"],
		["reto", [Vector3(6.0, Y1 + 0.05, -4.0), Vector3(6.0, Y1 + 0.05, 0.0)]],
		["ir", Vector3(14.0, Y1 + 0.05, 0.2)],
		["usar", "QUARTO 207"],
		["reto", [Vector3(14.0, Y1 + 0.05, 0.2), Vector3(14.0, Y1 + 0.05, -2.8), Vector3(14.4, Y1 + 0.05, -4.2)]],
		["usar", "BARRACA — DESCANSAR"],
		["esperar", func() -> bool: return main.save.d["ponto"] == "barraca", 8.0, "descansou na Barraca 7"],
		["usar", "TELEFONE DO QUARTO — ATENDER"],
		["esperar", func() -> bool: return _prova_atendente(), 70.0, "o Atendente anda até o telefone que toca"],
		# a ameaça inteira: vê pela porta aberta, vem; porta fechada, bate, desiste
		["reto", [Vector3(14.4, Y1 + 0.05, -4.2), Vector3(14.0, Y1 + 0.05, -3.4)]],
		["abrir", "QUARTO 207"],
		["fazer", _prova_corredor],
		["esperar", func() -> bool: return _at.fase == "segue", 25.0, "o Atendente a vê pela porta aberta"],
		["usar", "QUARTO 207"],
		["esperar", func() -> bool: return _at.fase == "porta", 14.0, "de porta fechada, ele para do lado de fora"],
		["esperar", func() -> bool: return _at.fase == "some", 30.0, "bate, espera e vai embora"],
		["fazer", func() -> void:
			main.sem_ameacas = _sem
			_em_prova = false],
		["usar", "QUARTO 207"],
		["reto", [Vector3(14.0, Y1 + 0.05, -3.4), Vector3(14.0, Y1 + 0.05, -2.8), Vector3(14.0, Y1 + 0.05, 0.2)]],
		["ir", Vector3(-15.0, Y1 + 0.05, -0.3)],
		["fazer", func() -> void: _calar()],              # tocando sozinho, o telefone daqui mudaria de nome e ele procuraria outro
		["usar", "TELEFONE — LIGAR PARA OUTRO RAMAL"],
		["esperar", func() -> bool: return _toca >= 0, 3.0, "o telefone do outro lado toca"],
		["fazer", func() -> void: _calar()],
		["ir", Vector3(25.9, Y1 + 0.05, 6.0)],
		["conferir", "rouparia fechada esconde", func() -> bool: return escondida(Vector3(32.0, Y1 + 0.05, 5.0))],
		["usar", "ROUPARIA"],
		["conferir", "rouparia aberta não esconde", func() -> bool: return not escondida(Vector3(32.0, Y1 + 0.05, 5.0))],
		["reto", [Vector3(25.9, Y1 + 0.05, 6.0), Vector3(28.6, Y1 + 0.05, 6.0), Vector3(30.6, Y1 + 0.05, 5.2), Vector3(35.2, Y1 + 0.05, 3.3)]],
		["conferir", "corda de lençóis ao alcance", func() -> bool: return main.andar.pontos.has("E9")],
		["reto", [Vector3(35.2, Y1 + 0.05, 3.3), Vector3(30.6, Y1 + 0.05, 5.2), Vector3(28.6, Y1 + 0.05, 6.0), Vector3(25.9, Y1 + 0.05, 6.0)]],
		# 3º, a pé pelo poço
		["ir", Vector3(25.5, Y2 + 0.05, -6.6)],
		["conferir", "chegou ao 3º pela escada", func() -> bool: return main.player.global_position.y > 14.6],
		["ir", Vector3(13.6, Y2 + 0.05, 5.0)],
		["usar", "VULTO ATRÁS DA LONA — OLHAR"],
		["ir", Vector3(7.4, Y2 + 0.05, -6.0)],
		["ir", Vector3(-0.8, Y2 + 0.05, -4.0)],
		["usar", "MAQUETE — OLHAR"],
		["usar", "CASA LARANJA — OLHAR"],
		["ir", Vector3(4.0, Y2 + 0.05, 7.4)],
		["usar", "CHAVE DO 4º ANDAR"],
		["conferir", "pegou a chave do 4º", func() -> bool: return main.tem("chave_4")],
		["ir", Vector3(21.2, Y2 + 0.05, -10.9)],
		["usar", "GRADE DO 4º ANDAR"],
		["reto", [Vector3(20.95, Y2 + 0.05, -11.4), Vector3(20.95, Y2 + 0.4, -13.8)]],
		["ir", Vector3(25.5, Y3 + 0.05, -10.6)],
		["conferir", "chegou ao 4º pela escada", func() -> bool: return main.player.global_position.y > 19.1],
		# 4º, agachada: a porta tem 1,42 m
		["agachar", true],
		["reto", [Vector3(25.5, Y3 + 0.05, -10.4), Vector3(25.5, Y3 + 0.05, 3.0)]],
		["reto", [Vector3(25.5, Y3 + 0.05, 3.0), Vector3(23.6, Y3 + 0.05, 3.0), Vector3(11.6, Y3 + 0.05, 3.1), Vector3(9.0, Y3 + 0.05, 6.3)]],
		["usar", "CAMA 009 — OLHAR"],
		["reto", [Vector3(9.0, Y3 + 0.05, 6.3), Vector3(7.7, Y3 + 0.05, 6.3), Vector3(7.7, Y3 + 0.05, 10.3), Vector3(1.3, Y3 + 0.05, 10.3)]],
		["usar", "BIBLIOTECA"],
		["reto", [Vector3(1.3, Y3 + 0.05, 10.3), Vector3(-1.7, Y3 + 0.05, 10.3)]],
		["agachar", false],
		["conferir", "levantou na biblioteca", func() -> bool: return main.player.head.position.y > 0.9],
		["ir", Vector3(-9.6, Y3 + 0.05, 2.4)],
		["usar", "LIVRO EM BRANCO"],
		["conferir", "pegou o livro em branco", func() -> bool: return main.tem("livro_vazio")],
		["usar", "CABO VERMELHO"],
		["conferir", "pegou o cabo X", func() -> bool: return main.tem("cabo_x")],
		["ir", Vector3(-1.9, Y3 + 0.05, 10.3)],
		["agachar", true],
		["reto", [Vector3(-1.7, Y3 + 0.05, 10.3), Vector3(1.3, Y3 + 0.05, 10.3), Vector3(25.5, Y3 + 0.05, 10.3), Vector3(25.5, Y3 + 0.05, -10.6)]],
		["agachar", false],
		["ir", Vector3(25.5, Y4 + 0.05, -6.6)],
		["conferir", "chegou ao 5º pela escada", func() -> bool: return main.player.global_position.y > 21.6],
		["ir", Vector3(2.6, Y4 + 0.05, 3.4)],
		["usar", "CABO VERDE"],
		["conferir", "pegou o cabo Y", func() -> bool: return main.tem("cabo_y")],
		["ir", Vector3(2.6, Y4 + 0.05, -2.5)],
		["usar", "LISTA DE RAMAIS"],
		["conferir", "pegou a lista de ramais", func() -> bool: return main.tem("ramal")],
		["ir", Vector3(7.0, Y4 + 0.05, -20.9)],
		["usar", "ROTEIRO DE LIGAÇÕES — LER"],
		["ir", Vector3(12.7, Y4 + 0.05, -20.0)],
		["usar", "UNIFORMES — OLHAR"],
		["ir", Vector3(6.4, Y4 + 0.05, 6.4)],
		["usar", "TELEFONE — ATENDER"],
		["conferir", "não atendeu a voz", func() -> bool: return main.marcado("h13_recusou")],
		["ir", Vector3(30.8, Y4 + 0.05, 17.1)],
		["ir", Vector3(33.0, Y4 + 0.05, 17.1)],
		["usar", "BARRACA — DESCANSAR"],
		["esperar", func() -> bool: return main.livre(), 6.0, "descansou no 5º"],
		# o cabo azul está nas Piscinas: rouparia do 2º, corda de lençóis, orelhão, e de volta
		["conferir", "o objetivo manda para as Piscinas", func() -> bool: return "Piscinas" in str(main.save.d["objetivo"])],
		["ir", Vector3(25.5, Y4 + 0.05, -6.6)],
		["ir", Vector3(25.5, Y3 + 0.05, -10.6)],
		["ir", Vector3(20.95, Y2 + 0.4, -13.8)],
		["abrir", "GRADE DO 4º ANDAR"],
		["reto", [Vector3(20.95, Y2 + 0.4, -13.8), Vector3(20.95, Y2 + 0.05, -11.2)]],
		["ir", Vector3(25.5, Y2 + 0.05, -6.6)],
		["ir", Vector3(25.5, Y1 + 0.05, -6.4)],
		["ir", Vector3(25.9, Y1 + 0.05, 6.0)],
		["abrir", "ROUPARIA"],
		["reto", [Vector3(25.9, Y1 + 0.05, 6.0), Vector3(28.6, Y1 + 0.05, 6.0), Vector3(30.6, Y1 + 0.05, 5.2), Vector3(35.2, Y1 + 0.05, 3.3)]],
		["visita", "E9", "roteiro_visita"],
		["conferir", "voltou à rouparia com o cabo azul", func() -> bool: return main.tem("cabo_z") and main.sala == "h9" or main.player.global_position.distance_to(pontos["E9"][0]) < 2.5],
		["reto", [Vector3(30.6, Y1 + 0.05, 5.2), Vector3(28.6, Y1 + 0.05, 6.0)]],
		["abrir", "ROUPARIA"],
		["reto", [Vector3(28.6, Y1 + 0.05, 6.0), Vector3(25.9, Y1 + 0.05, 6.0)]],
		["ir", Vector3(25.5, Y1 + 0.05, -6.4)],
		["ir", Vector3(25.5, Y2 + 0.05, -6.6)],
		["ir", Vector3(21.2, Y2 + 0.05, -10.9)],
		["abrir", "GRADE DO 4º ANDAR"],
		["reto", [Vector3(20.95, Y2 + 0.05, -11.4), Vector3(20.95, Y2 + 0.4, -13.8)]],
		["ir", Vector3(25.5, Y3 + 0.05, -10.6)],
		["ir", Vector3(25.5, Y4 + 0.05, -6.6)],
		["ir", Vector3(27.0, Y5 + 0.05, -10.8)],
		["conferir", "chegou à cobertura pela escada", func() -> bool: return main.player.global_position.y > 25.9],
		["ir", Vector3(-12.6, Y5 + 0.05, -10.75)],
		["usar", "PORTA SEM NÚMERO"],
		["reto", [Vector3(-12.6, Y5 + 0.05, -10.75), Vector3(-15.6, Y5 + 0.05, -10.75)]],
		["ir", Vector3(-26.0, Y5 + 0.05, -8.6)],
		["usar", "PROJETOR — LIGAR"],
		["esperar", func() -> bool: return main.marcado("rota_xyz"), 8.0, "projeção ligada (rota_xyz)"],
		["conferir", "diário ganhou a página 509", func() -> bool: return "509" in main.save.d["diario"]],
		["ir", Vector3(-27.6, Y5 + 0.05, -17.4)],
		["usar", "CRIADO-MUDO — ABRIR"],
		["esperar", func() -> bool: return main.marcado("criado_aberto"), 5.0, "gaveta do criado-mudo aberta"],
		["usar", "CHAVE DE CASA"],
		["conferir", "pegou a chave de casa", func() -> bool: return main.tem("chave_casa")],
		["ir", Vector3(-15.8, Y5 + 0.05, -8.4)],
		["usar", "PORTA DO TERRAÇO"],
		["esperar", func() -> bool: return _porta_terraco.aberta, 5.0, "porta do terraço aberta"],
		["reto", [Vector3(-15.8, Y5 + 0.05, -8.4), Vector3(-12.4, Y5 + 0.05, -8.1), Vector3(-10.0, Y5 + 0.05, -4.0)]],
		["ir", Vector3(12.0, Y5 + 0.05, 5.0)],
		["foto", "foto_hotel"],
		["conferir", "foto do letreiro no álbum", func() -> bool: return main.feito("foto_hotel")],
		["ir", Vector3(34.4, Y5 + 0.05, 8.0)],
		["reto", [Vector3(34.4, Y5 + 0.05, 8.0), Vector3(38.6, Y5 + 0.05, 8.0)]],
		["passagem", "E10"],
	]


func _abre_tudo() -> void:
	for q: Dictionary in _quartos:
		(q["porta"] as Fita02Porta).mover(true)


func vistas() -> Array:
	return [
		["h1_saguao", Vector3(17.0, 0.05, 20.4), -14.0, 7.0],
		["h1_galeria", Vector3(6.0, 5.27, -7.0), -122.0, -9.0],
		["h1_escadaria", Vector3(24.0, 0.05, 9.6), -20.0, 9.0],
		["h1_chegada", Vector3(7.5, 0.05, 13.2), -40.0, 6.0],
		["h1_elevador", Vector3(33.4, 0.05, 8.6), -112.0, 2.0],
		["h2_recepcao", Vector3(9.2, 0.05, -9.8), 4.0, 0.0],
		["h2_balcao", Vector3(10.4, 0.05, -14.9), -28.0, -6.0],
		["h3_piano", Vector3(-28.4, 0.05, 15.6), 62.0, 0.0],
		["h3_bar", Vector3(-9.0, 0.05, 11.0), 142.0, 0.0],
		["h4_restaurante", Vector3(-19.0, 0.05, 1.6), 28.0, 0.0],
		["h4_reservada", Vector3(-24.2, 0.05, 1.6), 76.0, -10.0],
		["h0_poco", Vector3(24.0, 5.27, -11.0), -28.0, 34.0],
		["h0_alto", Vector3(26.0, Y4 + 0.05, -11.6), -26.0, -40.0],
		["h5_corredor_a", Vector3(23.0, Y1 + 0.05, 0.0), 90.0, 0.0],
		["h5_corredor_e", Vector3(-30.0, Y1 + 0.05, 16.5), -90.0, 0.0],
		["h5_207", Vector3(15.6, Y1 + 0.05, -2.3), 42.0, -8.0, _abre_tudo],
		["h5_206", Vector3(9.2, Y1 + 0.05, -2.3), 42.0, 20.0, _abre_tudo],
		["h5_217", Vector3(5.0, Y1 + 0.05, 11.6), 90.0, 2.0, _abre_tudo],
		["h5_209", Vector3(-24.0, Y1 + 0.05, 2.2), 180.0, -6.0, _abre_tudo],
		["h5_214", Vector3(20.4, Y1 + 0.05, 2.2), 180.0, -8.0, _abre_tudo],
		["h5_216", Vector3(-15.0, Y1 + 0.05, 11.5), -90.0, -4.0, _abre_tudo],
		["h5_220", Vector3(-34.0, Y1 + 0.05, 18.4), 180.0, -2.0, _abre_tudo],
		["h5_226", Vector3(13.4, Y1 + 0.05, 18.4), 160.0, -8.0, _abre_tudo],
		["h5_204", Vector3(-9.0, Y1 + 0.05, -1.9), 24.0, -14.0, _abre_tudo],
		["h5_211", Vector3(-3.0, Y1 + 0.05, 2.0), 180.0, -4.0, _abre_tudo],
		["h5_222", Vector3(-18.0, Y1 + 0.05, 18.4), 180.0, -2.0, _abre_tudo],
		["h9_rouparia", Vector3(28.0, Y1 + 0.05, 6.2), -74.0, -4.0],
		["h7_obra", Vector3(25.5, Y2 + 0.05, -6.6), 128.0, 0.0],
		["h7_lonas", Vector3(-12.0, Y2 + 0.05, 16.0), 58.0, 2.0],
		["h7_vulto", Vector3(12.4, Y2 + 0.05, 4.4), -92.0, 0.0],
		["h10_maquete", Vector3(-1.2, Y2 + 0.05, -4.2), 0.0, -17.0],
		["h11_corredor", Vector3(25.5, Y3 + 0.05, -8.0), 180.0, 0.0, func() -> void: Input.action_press("crouch")],
		["h11_enfermaria", Vector3(23.6, Y3 + 0.05, 5.4), 82.0, -6.0, func() -> void: Input.action_release("crouch")],
		["h12_biblioteca", Vector3(-3.0, Y3 + 0.05, 6.4), 74.0, 6.0],
		["h12_galeria", Vector3(-36.0, Y3 + 3.1, -12.4), -122.0, -14.0],
		["h13_telefonia", Vector3(25.5, Y4 + 0.05, -6.0), 146.0, -6.0],
		["h13_central", Vector3(4.6, Y4 + 0.05, 0.4), 72.0, -2.0],
		["h13_uniformes", Vector3(9.8, Y4 + 0.05, -18.4), -4.0, 0.0],
		["h14_barraca8", Vector3(31.2, Y4 + 0.05, 17.0), -90.0, -4.0],
		["h15_corredor", Vector3(18.6, Y5 + 0.05, -10.8), 90.0, 0.0],
		["h15_quarto", Vector3(-16.0, Y5 + 0.05, -8.0), 58.0, 0.0],
		["h15_projecao", Vector3(-24.2, Y5 + 0.05, -13.0), 166.0, 6.0, func() -> void: mostrar_projecao(true)],
		["h16_letreiro", Vector3(9.0, Y5 + 0.05, 5.6), 194.0, 10.0],
		["h16_terraco", Vector3(-6.0, Y5 + 0.05, 8.0), -104.0, 2.0],
		["h16_escada", Vector3(33.0, Y5 + 0.05, 5.4), -118.0, -2.0],
	]
