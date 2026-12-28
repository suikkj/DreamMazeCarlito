extends Fita02Andar
## ANDAR 6 — Shopping (bloco f). Quatro pisos em volta de um átrio de 28 m: subsolo (doca de carga,
## corredores de serviço, estacionamento, subestação), térreo (átrio com chafariz seco e claraboia,
## supermercado, Barraca 5, farmácia, eletrônicos), 2º piso (galeria f9, RH f10, loja de uniformes
## f11, central de segurança f12, loja de departamentos f13) e 3º piso (praça de alimentação f14,
## cinema f15, brinquedos f17, terraço das escadas rolantes f18).
## Entrada: E6 (alçapão na doca). Saída: E7 (escada rolante do terraço). Manual: docs/fita02/KIT.md

const Y_SUB := 0.0
const Y_TER := 4.5
const Y_2 := 12.0
const Y_3 := 18.0
const AY := 1.05          # centro das áreas de interação acima do piso
const AX0 := -36.0
const AX1 := 28.0
const AZ0 := -20.0
const AZ1 := 20.0
const ACX := -4.0         # centro do átrio
const ACZ := 0.0
const ROOF := 32.5
const CX0 := -55.0
const CX1 := 55.0
const CZ0 := -23.0
const CZ1 := 23.0

const VAGAS := [
	"ADILSON P.", "BERENICE M.", "CÁSSIO T.", "DALVA R.", "EDMAR S.", "FLÁVIA N.", "GILBERTO A.", "HELENA C.",
	"IVO B.", "JANDIRA L.", "KLEBER F.", "LÚCIA D.", "MAURÍCIO V.", "NEUSA Q.", "OTÁVIO G.", "PAULA E.",
	"QUITÉRIA Z.", "RAIMUNDO J.", "SELMA H.", "TIAGO O.", "ÚRSULA K.", "VALDIR M.", "WANDA P.", "XAVIER R.",
	"YOLANDA S.", "ZEFERINO A.", "ALINE T.", "BENEDITO C.", "CLARICE F.", "DEOLINDA B.", "ELIAS N.", "FÁTIMA G.",
	"GERSON L.", "HORTÊNCIA D.", "ISMAEL V.", "JOANA R.", "LAÉRCIO M.", "MARGARIDA S.", "NELSON P.", "ODETE A.",
	"PEDRO H.", "ROSANA C.", "SEBASTIÃO F.", "TÂNIA L.", "UBIRACI G.", "VERA J.", "WALDEMAR E.", "ZILDA B.",
	"AURORA M.", "BENTO S.", "CÉLIA R.", "DIOGO P.", "ESTELA N.", "FÁBIO T.", "GLÓRIA A.", "HUGO C.",
	"INÊS D.", "JORGE L.", "KÁTIA M.", "LEONARDO F.", "MIRIAM S.", "NORBERTO A.", "OLGA R.", "PAULO V.",
]


var _lg: Array = []                # luzes gerais (com energia)
var _le: Array = []                # luzes de emergência (sem energia)
var _levas: Array = []             # alavancas dos disjuntores
var _b := [false, false, false]
var _alarme: OmniLight3D
var _on := -1                      # -1 ainda não aplicado, 0 sem energia, 1 com energia
var _sub := false                  # construindo o subsolo
var _mat_luz := {}                 # materiais que acendem com a energia
var _mat_tela: Array[ShaderMaterial] = []
var _nos_on: Array[Node] = []      # só com energia
var _nos_off: Array[Node] = []     # só sem energia
var _rolantes: Array[Fita02Rolante] = []
var _luz_loja: Array = []          # luzes da loja de departamentos
var _ras: Rasurado
var _ras_rosto: Node3D             # ele sem o rabisco, atrás do balcão
var _ras_atrio: Node3D             # ele no átrio, para a foto
var _foco_atrio: SpotLight3D
var _vulto_alto: Node3D            # parado no 3º piso até ela saber o nome
var _maneq7: Node3D
var _maneq8: Node3D
var _trocadas := false
var _tv_mao: Node3D
var _terminal_tela: MeshInstance3D
var _filme_mat: ShaderMaterial
var _filme_q := -1
var _t := 0.0
var _solvente_area: Area3D
var _cracha_area: Area3D
var _terminal_area: Area3D
var _placa_area: Area3D
var _medir_area: Area3D
var _aviso_area: Area3D                 # o lugar do aviso no balcão dos uniformes: vazio até ela trazer o papel da Escola
var _aviso_no: Node3D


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


## Porta de dobradiça centrada em c (eixo "x" = parede que corre em X; "z" = parede em Z).
func _porta(c: Vector3, eixo: String, larg: float, o := {}) -> Fita02Porta:
	var oo: Dictionary = o.duplicate()
	oo["larg"] = larg
	if eixo == "x":
		return porta(c, 0.0, oo)
	return porta(c, -PI * 0.5, oo)


## Parede em qualquer altura (y0), de a até b (XZ), com vãos. Substitui parede() nos pisos altos.
func _parede_y(a: Vector3, b: Vector3, y0: float, alt: float, esp: float, m: Material, vaos := [], lote := "") -> void:
	var dx := b.x - a.x
	var dz := b.z - a.z
	var comp := sqrt(dx * dx + dz * dz)
	if comp < 0.01:
		return
	var ux := dx / comp
	var uz := dz / comp
	var yaw := atan2(-uz, ux)
	var vs := vaos.duplicate()
	vs.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return float(p["em"]) < float(q["em"]))
	var x := 0.0
	for v: Dictionary in vs:
		var i := float(v["em"]) - float(v["larg"]) * 0.5
		var f := i + float(v["larg"])
		var base := float(v.get("base", 0.0))
		var topo := base + float(v["alt"])
		_trecho_y(a, ux, uz, yaw, esp, m, x, i, y0, y0 + alt, lote)
		_trecho_y(a, ux, uz, yaw, esp, m, i, f, y0, y0 + base, lote)
		_trecho_y(a, ux, uz, yaw, esp, m, i, f, y0 + topo, y0 + alt, lote)
		x = f
	_trecho_y(a, ux, uz, yaw, esp, m, x, comp, y0, y0 + alt, lote)


func _trecho_y(a: Vector3, ux: float, uz: float, yaw: float, esp: float, m: Material, x0: float, x1: float, y0: float, y1: float, lote := "") -> void:
	if x1 - x0 < 0.01 or y1 - y0 < 0.01:
		return
	var c := Vector3(a.x + ux * (x0 + x1) * 0.5, (y0 + y1) * 0.5, a.z + uz * (x0 + x1) * 0.5)
	caixa(Vector3(x1 - x0, y1 - y0, esp), c, m, true, Vector3(0, yaw, 0), lote)


func _luz_g(em: Vector3, cor: Color, en: float, alc: float, sombra := false) -> OmniLight3D:
	var l := luz(em, cor, en * 1.75, alc * 1.22, sombra)
	l.visible = false
	_lg.append(l)
	return l


func _luz_e(em: Vector3, cor: Color, en: float, alc: float, sombra := false) -> OmniLight3D:
	var l := luz(em, cor, en * 2.1, alc * 1.15, sombra)
	l.visible = false
	l.set_meta("base", en * 2.1)
	_le.append(l)
	return l


## Vidro de balaustrada bem transparente (não esbranquiça a vista do átrio).
## Carpete estampado: textura própria repetida em metros do mundo.
func _carpete(arq: String, metros: float, tinta := Color.WHITE) -> StandardMaterial3D:
	var k := "carpete|%s|%s" % [arq, tinta]
	if not _ja(0, k):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/fita02/tex/" + arq)
		m.albedo_color = tinta
		m.roughness = 1.0
		m.metallic_specular = 0.15
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE / metros
		_mats[k] = m
	return _mats[k]


func _vidro_claro() -> StandardMaterial3D:
	return liso(Color(0.72, 0.84, 0.94, 0.07), 0.03, 0.0)


func _so_num(t: String) -> String:
	var out := ""
	for ch in t:
		if ch >= "0" and ch <= "9":
			out += ch
	return out


func _levar(para: Vector3, yaw: float, som := "escada_sobe") -> void:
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


# ================================================================= construir
# ================================================================= ajudantes
## Nós criados por fn (para acender e apagar em grupo).
func _grupo(fn: Callable) -> Array[Node]:
	var n0 := get_child_count()
	fn.call()
	var r: Array[Node] = []
	for i in range(n0, get_child_count()):
		r.append(get_child(i))
	return r


## Modelo com lâmpada dentro: uma versão acesa e outra apagada, trocadas com a energia.
func _par(nome: String, ts: Array[Transform3D], o := {}) -> void:
	_nos_on.append_array(_grupo(func() -> void: espalhar(nome, ts, o.merged({"emissao": 1.0}))))
	_nos_off.append_array(_grupo(func() -> void: espalhar(nome, ts, o.merged({"emissao": 0.0, "colide": ""}, true))))


func _um(em: Vector3, yaw := 0.0, esc := 1.0) -> Array[Transform3D]:
	return [Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * esc), em)] as Array[Transform3D]


## Material que acende com a energia do shopping.
func _m_luz(cor: Color, brilho := 2.4) -> StandardMaterial3D:
	var k := "%s|%s" % [cor.to_html(), brilho]
	if not _mat_luz.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_color = cor.darkened(0.30)
		m.roughness = 0.45
		m.emission_enabled = true
		m.emission = cor
		m.emission_energy_multiplier = 0.0
		m.set_meta("brilho", brilho)
		_mat_luz[k] = m
	return _mat_luz[k]


func _m_img(caminho: String, brilho := 0.9) -> StandardMaterial3D:
	var k := "%s|%s" % [caminho, brilho]
	if not _mat_luz.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(caminho)
		m.roughness = 0.5
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.emission_enabled = true
		m.emission_texture = m.albedo_texture
		m.emission_energy_multiplier = 0.0
		m.set_meta("brilho", brilho)
		_mat_luz[k] = m
	return _mat_luz[k]


## Teto que devolve um pouco da luz do piso (o rebatimento que os focos não fazem).
func _mt(m: StandardMaterial3D, k := -1.0) -> StandardMaterial3D:
	var ch := "teto|%d|%s" % [m.get_instance_id(), _sub]
	if not _mat_luz.has(ch):
		var q := m.duplicate() as StandardMaterial3D
		q.emission_enabled = true
		q.emission = m.albedo_color
		q.emission_texture = m.albedo_texture
		q.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		q.emission_energy_multiplier = 0.0
		q.set_meta("brilho", k if k > 0.0 else (0.05 if _sub else 0.20))
		_mat_luz[ch] = q
	return _mat_luz[ch]


func _luminaria(tam: Vector3, em: Vector3, cor := Color("fff0d8"), yaw := 0.0, brilho := 2.4) -> void:
	caixa(tam, em, _m_luz(cor, brilho), false, Vector3(0, yaw, 0))


func _painel(caminho: String, em: Vector3, yaw: float, tam: Vector2, brilho := 0.9) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = tam
	return malha(q, Transform3D(Basis(Vector3.UP, yaw), em), _m_img(caminho, brilho))


func _letreiro(t: String, em: Vector3, yaw: float, alt: float, cor: Color, fonte := "Oswald", prof := 0.07) -> void:
	letras(t, em, yaw, alt, _m_luz(cor, 2.0), prof, fonte)


## Lâmpada de teto que só ilumina para baixo (não vaza para o piso de cima). liga = "on" ou "off".
func _teto_luz(em: Vector3, cor: Color, en: float, alc: float, abre := 62.0, sombra := false, liga := "on") -> SpotLight3D:
	var l := foco(em, em + Vector3.DOWN, cor, en, alc, abre, sombra)
	l.spot_attenuation = 0.8
	l.spot_angle_attenuation = 0.55
	l.visible = false
	if liga == "on":
		_lg.append(l)
	else:
		l.set_meta("base", en)
		_le.append(l)
	return l


## Bloco autônomo de emergência: caixa com dois olhos, na parede. yaw = para onde olha.
func _emerg(em: Vector3, yaw: float, en := 1.0, alc := 13.0) -> void:
	var b := Basis(Vector3.UP, yaw)
	caixa(Vector3(0.44, 0.17, 0.10), em, liso(Color("d9dad2"), 0.5), false, Vector3(0, yaw, 0))
	for s: float in [-1.0, 1.0]:
		cilindro(0.062, 0.05, em + b * Vector3(s * 0.12, -0.01, 0.07), liso(Color("3a3d40"), 0.4), false, Vector3(PI * 0.5, 0, 0) if absf(b.z.z) > 0.7 else Vector3(0, 0, PI * 0.5))
		esfera(Vector3(0.050, 0.050, 0.050), em + b * Vector3(s * 0.12, -0.01, 0.085), liso(Color("d8e8ff"), 0.3, 0.0, 3.2), false, Vector3.ZERO, "luz_emerg")
	_luz_e(em + b * Vector3(0, -0.15, 0.55), Color("b3c8ee"), en, alc)


func _saida(em: Vector3, yaw: float, texto := "SAÍDA") -> void:
	var b := Basis(Vector3.UP, yaw)
	caixa(Vector3(0.62, 0.24, 0.06), em, liso(Color("0f3a26"), 0.4, 0.0, 0.5), false, Vector3(0, yaw, 0))
	placa(texto, em + b * Vector3(0, 0, 0.034), yaw, 0.15, Color("b8ffd8"), "Oswald", 1.5)


## Pessoa parada, só respirando.
func _pessoa(nome: String, em: Vector3, yaw: float) -> Node3D:
	var pc := cena(nome)
	var n := pc.instantiate() as Node3D
	n.position = em
	n.rotation.y = yaw
	add_child(n)
	var a := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if a != null and a.has_animation("parado"):
		a.get_animation("parado").loop_mode = Animation.LOOP_LINEAR
		a.play("parado")
	return n


## Grade de enrolar vazada, repetida em 1,28 m.
func _grade(em: Vector3, yaw: float, tam: Vector2) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/fita02/tex/grade_enrolar.png")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.45
	m.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.metallic = 0.5
	m.roughness = 0.4
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.uv1_scale = Vector3(tam.x / 1.28, tam.y / 1.28, 1.0)
	var q := QuadMesh.new()
	q.size = tam
	malha(q, Transform3D(Basis(Vector3.UP, yaw), em), m)


## Loja embutida na parede. c = meio da frente, no chão, na face da parede; yaw = para onde a loja olha.
## o: {alt, prof, cor, fundo (1..4), fechada, letra, fonte, alt_letra}
func _loja(c: Vector3, yaw: float, larg: float, nome: String, tema: String, o := {}) -> void:
	var b := Basis(Vector3.UP, yaw)
	var g := Vector3(0, yaw, 0)
	var h := float(o.get("alt", 3.2))
	var prof := float(o.get("prof", 2.3))
	var cor: Color = o.get("cor", Color("2f6f74"))
	var q := func(x: float, y: float, z: float) -> Vector3: return c + b * Vector3(x, y, z)
	var par := liso(cor.lerp(Color("efe6d2"), 0.72), 0.7)
	var lat := liso(Color("b8904a"), 0.28, 0.78)
	caixa(Vector3(larg, 0.05, prof), q.call(0, 0.025, -prof * 0.5), pbr("laminate_floor_02", 2.0, Color("c8ab84")), false, g)
	caixa(Vector3(larg, h, 0.06), q.call(0, h * 0.5, -prof), par, false, g)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.06, h, prof), q.call(s * larg * 0.5, h * 0.5, -prof * 0.5), par, false, g)
		caixa(Vector3(0.16, h + 0.04, 0.24), q.call(s * (larg * 0.5 + 0.04), h * 0.5, 0.02), lat, false, g)
	caixa(Vector3(larg, 0.06, prof), q.call(0, h, -prof * 0.5), liso(Color("e9e2d2"), 0.8), false, g)
	for s: float in [-0.28, 0.28]:
		_luminaria(Vector3(larg * 0.36, 0.03, 0.22), q.call(s * larg, h - 0.05, -prof * 0.42), Color("ffeed0"), yaw, 2.6)
	# testeira com o nome
	caixa(Vector3(larg + 0.44, 0.86, 0.18), q.call(0, h + 0.46, 0.05), liso(cor, 0.35), false, g)
	for y: float in [h + 0.045, h + 0.885]:
		caixa(Vector3(larg + 0.48, 0.035, 0.22), q.call(0, y, 0.05), lat, false, g)
	_letreiro(nome, q.call(0, h + 0.46, 0.16), yaw, float(o.get("alt_letra", 0.52)), o.get("letra", Color("ffe6b4")), str(o.get("fonte", "Oswald")))
	_painel("res://assets/fita02/tex/sho_fundo_%d.jpg" % int(o.get("fundo", 1)), q.call(0, h * 0.60, -prof + 0.045), yaw, Vector2(2.5, 1.607), 0.5)
	_lg.append(luz(q.call(0, h - 0.5, -prof * 0.35), Color("ffe6c2"), 1.7, 4.6))
	(_lg.back() as Light3D).visible = false
	bloqueio(Vector3(larg, h, 0.10), q.call(0, h * 0.5, 0.0), g)
	if o.get("fechada", false):
		_grade(q.call(0, h * 0.5, 0.05), yaw, Vector2(larg, h))
	else:
		caixa(Vector3(larg, h - 0.30, 0.02), q.call(0, (h - 0.30) * 0.5 + 0.30, 0.02), _vidro_claro(), false, g, "vidro")
		caixa(Vector3(larg, 0.30, 0.10), q.call(0, 0.15, 0.0), liso(Color("23272c"), 0.35), false, g)
		if larg > 4.0:
			for s: float in [-0.25, 0.25]:
				caixa(Vector3(0.035, h - 0.30, 0.05), q.call(s * larg, (h - 0.30) * 0.5 + 0.30, 0.02), lat, false, g)
	var pe := func(nomes: Array, z: float, giro := 0.0, op := {}) -> void:
		for i in nomes.size():
			modelo(nomes[i], q.call((i + 0.5 - nomes.size() * 0.5) * larg / nomes.size(), 0.05, z), yaw + giro * (1 if i % 2 else -1), op.merged({"colide": ""}))
	match tema:
		"moda":
			pe.call(["f02_maneq_1", "f02_maneq_3", "f02_maneq_2", "f02_maneq_4"].slice(0, 3 if larg < 5.0 else 4), -0.72, 0.22)
			modelo("f02_arara_1", q.call(-larg * 0.24, 0.05, -prof + 0.45), yaw, {"colide": ""})
			modelo("f02_arara_3", q.call(larg * 0.24, 0.05, -prof + 0.45), yaw, {"colide": ""})
		"papel", "livro":
			pe.call(["f02_estante_livro", "f02_estante_livro", "f02_estante_livro", "f02_estante_livro"], -prof + 0.24)
			modelo("f02_mesa_roupa" if tema == "papel" else "coffee_table_round_01", q.call(0, 0.05, -0.85), yaw, {"colide": ""})
		"perfume":
			pe.call(["f02_expo_perfume", "f02_expo_perfume", "f02_expo_perfume"], -0.75)
		"otica":
			pe.call(["f02_expo_oculos", "f02_expo_oculos", "f02_expo_oculos"], -0.75)
		"sapato":
			pe.call(["f02_expo_sapato", "f02_expo_sapato", "f02_expo_sapato"], -0.75)
		"tec":
			pe.call(["f02_criado", "f02_comoda", "f02_criado"], -0.9)
			for i in 3:
				modelo(["ash_pocket_radio", "classic_laptop", "arc_prize_boombox"][i], q.call((i - 1) * larg / 3.0, [0.60, 0.93, 0.60][i], -0.9), yaw, {"colide": ""})
		"cafe":
			modelo("f02_balcao_lanche", q.call(0, 0.05, -1.05), yaw, {"colide": ""})
			modelo("f02_fundo_lanche", q.call(0, 0.05, -prof + 0.34), yaw, {"colide": ""})
		"brinquedo":
			pe.call(["f02_prat_brinquedo", "f02_prat_brinquedo", "f02_prat_brinquedo"], -prof + 0.28)
			pe.call(["f02_urso", "f02_bola_praia", "f02_urso", "f02_urso"], -0.6, 0.4)


## Vitrine solta encostada na parede da galeria, com um manequim dentro. centro = meio da caixa, no chão.
func _vitrine(centro: Vector3, yaw: float, idx: int, quem: String) -> Node3D:
	var b := Basis(Vector3.UP, yaw)
	var g := Vector3(0, yaw, 0)
	var lat := liso(Color("b8904a"), 0.28, 0.78)
	var esc := liso(Color("23272c"), 0.35)
	caixa(Vector3(2.3, 0.34, 0.96), centro + Vector3(0, 0.17, 0), esc, false, g)
	caixa(Vector3(2.32, 0.05, 0.98), centro + Vector3(0, 0.365, 0), pbr("marble_01", 1.4, Color("d8ccb6")), false, g)
	caixa(Vector3(2.3, 2.34, 0.05), centro + b * Vector3(0, 1.55, -0.455), liso(Color("e6dcc6"), 0.7), false, g)
	_painel("res://assets/fita02/tex/sho_fundo_%d.jpg" % (1 + idx % 4), centro + b * Vector3(0, 1.80, -0.425), yaw, Vector2(2.16, 1.389), 0.55)
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.46, 0.46]:
			caixa(Vector3(0.036, 2.34, 0.036), centro + b * Vector3(s * 1.13, 1.55, z), lat, false, g)
		caixa(Vector3(0.012, 2.32, 0.90), centro + b * Vector3(s * 1.13, 1.55, 0), _vidro_claro(), false, g, "vidro")
	caixa(Vector3(2.24, 2.32, 0.012), centro + b * Vector3(0, 1.55, 0.46), _vidro_claro(), false, g, "vidro")
	caixa(Vector3(2.42, 0.32, 1.06), centro + Vector3(0, 2.88, 0), esc, false, g)
	caixa(Vector3(2.46, 0.03, 1.10), centro + Vector3(0, 2.73, 0), lat, false, g)
	_luminaria(Vector3(1.9, 0.02, 0.24), centro + b * Vector3(0, 2.708, 0.16), Color("ffeed0"), yaw, 2.8)
	_letreiro("LOJA %02d" % (idx + 1), centro + b * Vector3(0, 2.88, 0.535), yaw, 0.20, Color("ffe6b4"), "Oswald", 0.02)
	var l := luz(centro + b * Vector3(0, 2.3, 0.22), Color("ffe6c2"), 1.35, 3.0)
	l.visible = false
	_lg.append(l)
	bloqueio(Vector3(2.32, 2.8, 0.98), centro + Vector3(0, 1.4, 0), g)
	return modelo(quem, centro + b * Vector3(0, 0.39, 0.02), yaw + sin(idx * 2.7) * 0.35, {"colide": ""})


func construir() -> void:
	musica = "mus_andar_2"
	_sub = true
	_subsolo()
	_sub = false
	_terreo()
	_piso2()
	_piso3()
	assar_nav()
	_criar_estatuas()                              # depois da malha: quem anda não vira parede


# ================================================================= SUBSOLO
func _subsolo() -> void:
	_doca()
	_servico()
	_estacionamento()
	_subestacao()


func _doca() -> void:
	var m_parede := pbr("concrete_block_wall", 3.0, Color("8f8b7e"), {"so_relevo": true, "rug": 0.9})
	var m_chao := pbr("concrete_floor_worn_001", 3.0, Color("bdb8ab"))
	var m_teto := pbr("concrete_panels", 3.2, Color("a3a198"))
	var ama := liso(Color("d8a322"), 0.6)
	var aco := liso(Color("6a7076"), 0.45, 0.5)
	var h := 4.15
	piso(-55.0, -23.0, -36.0, -3.0, 0.0, m_chao, 0.3)
	teto(-55.0, -23.0, -36.0, -3.0, h, _mt(m_teto), 0.26)
	parede(Vector3(-55, 0, -23), Vector3(-36, 0, -23), h, 0.4, m_parede)
	parede(Vector3(-55, 0, -23), Vector3(-55, 0, -3), h, 0.4, m_parede)
	parede(Vector3(-36, 0, -3), Vector3(-55, 0, -3), h, 0.4, m_parede, [{"em": 10.0, "larg": 3.6, "alt": 3.0}])
	parede(Vector3(-36, 0, -3), Vector3(-36, 0, -23), h, 0.4, m_parede)
	# faixa pintada na parede, com o nome do lugar
	for r in [[Vector3(18.6, 0.9, 0.02), Vector3(-45.5, 0.95, -22.78)], [Vector3(0.02, 0.9, 19.6), Vector3(-54.78, 0.95, -13.0)], [Vector3(0.02, 0.9, 19.6), Vector3(-36.22, 0.95, -13.0)]]:
		caixa(r[0], r[1], liso(Color("2f6f74"), 0.7), false)
	placa("DOCA 1", Vector3(-41.2, 2.35, -22.77), 0.0, 1.0, Color("2f6f74"), "Oswald")
	placa("DOCA 2", Vector3(-49.0, 3.78, -22.77), 0.0, 0.42, Color("2f6f74"), "Oswald")
	# porta de doca, trilhos e batentes de borracha
	caixa(Vector3(4.6, 3.3, 0.10), Vector3(-49.0, 1.68, -22.74), pbr("painted_metal_shutter", 1.6, Color("b9bdbf")), false)
	for sx: float in [-2.42, 2.42]:
		caixa(Vector3(0.22, 3.5, 0.24), Vector3(-49.0 + sx, 1.75, -22.68), ama, false)
	caixa(Vector3(5.06, 0.24, 0.30), Vector3(-49.0, 3.46, -22.66), aco, false)
	# a carreta da T.U.R. MODAS (o letreiro é a textura psx_lb_sign_main_box_truck.png)
	modelo("box_truck", Vector3(-52.6, 0, -13.6), 0.0, {"alt": 3.35})
	# caixas da T.U.R., paletes e porta-paletes
	var cx: Array[Transform3D] = []
	for q in [[-42.6, -20.6, 3, 2, 3], [-39.4, -14.2, 2, 3, 2], [-49.6, -8.4, 2, 2, 2], [-38.0, -6.2, 2, 2, 3]]:
		for i in int(q[2]):
			for j in int(q[3]):
				for k in int(q[4]):
					if (i + j * 2 + k * 3) % 7 == 6 and k > 0:
						continue
					cx.append(Transform3D(Basis(Vector3.UP, sin(i * 5.1 + j * 2.7 + k) * 0.10), Vector3(float(q[0]) + i * 0.64, 0.16 + k * 0.445, float(q[1]) + j * 0.50)))
	espalhar("f02_caixa_tur", cx, {"colide": "caixa"})
	for q in [[-42.0, -20.35], [-39.1, -13.7], [-49.3, -8.15], [-37.7, -5.95]]:
		_palete(Vector3(q[0], 0, q[1]))
	modelo("hall_pallet_racking", Vector3(-37.1, 0, -19.0), PI * 0.5, {"alt": 3.7})
	modelo("forklift", Vector3(-41.6, 0, -9.6), 0.4, {"alt": 2.15})
	modelo("hand_truck", Vector3(-43.8, 0, -21.9), 0.3, {"alt": 1.3})
	modelo("industrial_storage_cart", Vector3(-49.6, 0, -19.6), 0.5, {"alt": 1.25})
	# manequins que ainda não têm loja, embrulhados de costas
	for i in 5:
		modelo(["f02_maneq_2", "f02_uni_rasurado", "f02_maneq_3", "f02_maneq_1", "f02_uni_atendente"][i], Vector3(-46.6 + i * 0.82, 0, -22.1), PI + sin(i * 3.0) * 0.2, {"colide": "caixa"})
	# o alçapão (E6): boca escura, aro e a escada de mão que desce
	caixa(Vector3(1.5, 0.02, 1.5), Vector3(-46.5, 0.012, -17.5), liso(Color("050608"), 1.0), false)
	for k in 4:
		caixa(Vector3(1.78 if k < 2 else 0.14, 0.07, 0.14 if k < 2 else 1.78), Vector3(-46.5 + (0.0 if k < 2 else (-0.82 if k == 2 else 0.82)), 0.04, -17.5 + ((-0.82 if k == 0 else 0.82) if k < 2 else 0.0)), ama, false)
	for sx: float in [-0.24, 0.24]:
		tubo(PackedVector3Array([Vector3(-46.5 + sx, -0.2, -18.18), Vector3(-46.5 + sx, 0.85, -18.18), Vector3(-46.5 + sx, 1.02, -18.36), Vector3(-46.5 + sx, 0.80, -18.62), Vector3(-46.5 + sx, 0.0, -18.66)]), 0.022, aco, false, true, 8)
	for y in [0.18, 0.46, 0.74]:
		tubo(PackedVector3Array([Vector3(-46.74, y, -18.18), Vector3(-46.26, y, -18.18)]), 0.016, aco, false, false, 8)
	passagem("E6", Vector3(-46.5, 0.95, -17.5), Vector3(1.5, 1.1, 1.4), "ALÇAPÃO — DESCER", Vector3(-44.6, 0.05, -16.0), 3.0)
	# luz
	for p in [[-50.0, -8.0], [-50.0, -18.0], [-41.5, -8.0], [-41.5, -18.0]]:
		_luminaria(Vector3(0.20, 0.09, 2.4), Vector3(p[0], h - 0.10, p[1]), Color("f2f4ea"))
		_teto_luz(Vector3(p[0], h - 0.2, p[1]), Color("eef0e4"), 7.0, 7.0, 74.0)
	for p in [[-50.0, -8.0], [-50.0, -18.0], [-41.5, -8.0], [-41.5, -18.0]]:
		_luz_g(Vector3(p[0], 2.7, p[1]), Color("eef0e4"), 0.95, 10.0)
	_emerg(Vector3(-45.6, 3.35, -22.72), 0.0, 1.5, 15.0)
	_emerg(Vector3(-36.26, 3.2, -10.4), -PI * 0.5, 1.3, 14.0)
	_emerg(Vector3(-50.6, 3.35, -3.26), PI, 1.3, 14.0)
	_saida(Vector3(-46.0, 3.42, -3.24), PI, "SERVIÇO")
	particulas("poeira", Vector3(-45.0, 2.0, -13.0), Vector3(18.0, 3.4, 18.0), 90)
	zona("f1", Vector3(-45.5, 2.1, -13.0), Vector3(19.0, 4.2, 20.0), {"piso": "concrete", "eco": [0.58, 0.46, 0.04, 0.6], "amb": "amb_becos", "amb_db": -22.0})


func _palete(em: Vector3) -> void:
	var m := pbr("weathered_planks", 0.9, Color("c9a878"))
	for z: float in [-0.44, 0.0, 0.44]:
		caixa(Vector3(1.24, 0.09, 0.09), em + Vector3(0, 0.055, z), m, false)
	for i in 7:
		caixa(Vector3(0.13, 0.022, 0.98), em + Vector3(-0.55 + i * 0.183, 0.112, 0), m, false)


func _servico() -> void:
	var m_parede := pbr("painted_concrete_02", 2.8, Color("b7b8ad"), {"so_relevo": true})
	var m_baixo := liso(Color("6f8f86"), 0.55)
	var m_chao := pbr("concrete_floor_02", 2.4, Color("b9b4a8"))
	var m_teto := pbr("concrete_panels", 3.0, Color("9d9b93"))
	var m_metal := liso(Color("7b8288"), 0.42, 0.55)
	var h := 4.15
	for r in [[-48.0, -3.0, -44.0, 16.0], [-48.0, 16.0, 10.0, 22.0], [10.0, 20.0, 14.0, 22.0], [-44.0, 8.0, -36.0, 12.0], [-52.0, 6.0, -48.0, 12.0]]:
		piso(r[0], r[1], r[2], r[3], 0.0, m_chao, 0.3)
		teto(r[0], r[1], r[2], r[3], h, _mt(m_teto), 0.26)
	piso(10.0, 16.0, 14.0, 20.0, 0.0, pbr("metal_plate_02", 1.4, Color("8a9094"), {"metal": 0.5, "rug": 0.5}), 0.3)
	teto(10.0, 16.0, 14.0, 20.0, h, _mt(m_teto), 0.26)
	var muros := [[-48, -3, -48, 6], [-48, 12, -48, 16], [-52, 6, -48, 6], [-48, 12, -52, 12], [-52, 12, -52, 6], [-44, -3, -44, 8], [-44, 12, -44, 16], [-44, 8, -36, 8], [-36, 12, -44, 12], [-36, 12, -36, 8], [-44, 16, 10, 16], [10, 16, 14, 16], [-48, 22, 14, 22], [-48, 22, -48, 16], [10, 16, 10, 20]]
	for m in muros:
		var a := Vector3(m[0], 0, m[1])
		var b := Vector3(m[2], 0, m[3])
		parede(a, b, h, 0.3, m_parede)
		# barra pintada e rodapé de borracha
		var d := (b - a)
		var yw := atan2(-d.z, d.x)
		caixa(Vector3(d.length() - 0.02, 1.25, 0.316), (a + b) * 0.5 + Vector3(0, 0.625, 0), m_baixo, false, Vector3(0, yw, 0))
		caixa(Vector3(d.length() - 0.02, 0.05, 0.322), (a + b) * 0.5 + Vector3(0, 1.275, 0), liso(Color("d8a322"), 0.5), false, Vector3(0, yw, 0))
	# elevador de carga: portal, cabine de aço, porta pantográfica recolhida
	for sx: float in [10.15, 13.85]:
		caixa(Vector3(0.18, 3.1, 0.24), Vector3(sx, 1.55, 19.95), liso(Color("d8a322"), 0.5), false)
	caixa(Vector3(3.9, 0.30, 0.24), Vector3(12.0, 3.25, 19.95), liso(Color("d8a322"), 0.5), false)
	caixa(Vector3(3.6, 4.0, 0.06), Vector3(12.0, 2.0, 16.2), pbr("metal_plate", 1.6, Color("a9afb3"), {"metal": 0.5, "rug": 0.6}), false)
	for sx2: float in [10.18, 13.82]:
		caixa(Vector3(0.06, 4.0, 3.6), Vector3(sx2, 2.0, 18.0), pbr("metal_plate", 1.6, Color("a9afb3"), {"metal": 0.5, "rug": 0.6}), false)
		tubo(PackedVector3Array([Vector3(sx2 + (0.10 if sx2 < 12.0 else -0.10), 1.0, 16.4), Vector3(sx2 + (0.10 if sx2 < 12.0 else -0.10), 1.0, 19.7)]), 0.025, m_metal, false, false, 8)
	for k in 9:
		for sx: float in [-1.0, 1.0]:
			caixa(Vector3(0.018, 2.9, 0.03), Vector3(12.0 + sx * (1.70 - k * 0.045), 1.46, 19.80), m_metal, false, Vector3(0, 0, 0.05 * (1 if k % 2 else -1)))
	caixa(Vector3(3.6, 0.06, 3.6), Vector3(12.0, 4.0, 18.0), m_metal, false)
	_luminaria(Vector3(1.8, 0.05, 0.5), Vector3(12.0, 3.94, 18.0), Color("f2f4ea"))
	_teto_luz(Vector3(12.0, 3.85, 18.0), Color("eef0e4"), 5.0, 6.0, 70.0)
	placa("CARGA", Vector3(12.0, 3.25, 20.08), 0.0, 0.22, Color("23272c"), "Oswald")
	interagir(Vector3(12.0, AY, 19.2), Vector3(1.5, 0.9, 0.7), "ELEVADOR DE CARGA — SUBIR", _elevador_sobe)
	# tubulação no teto
	var t1 := liso(Color("7d848a"), 0.42, 0.6)
	var t2 := liso(Color("a8432e"), 0.45, 0.2)
	var t3 := liso(Color("3f7f8c"), 0.45, 0.2)
	for q in [[3.70, -46.0, 0.13, t1], [3.55, -46.8, 0.07, t2], [3.58, -45.3, 0.05, t3]]:
		tubo(PackedVector3Array([Vector3(q[1], q[0], -2.6), Vector3(q[1], q[0], 21.4)]), q[2], q[3], false, false, 10)
	for q in [[3.72, 20.9, 0.13, t1], [3.58, 20.2, 0.07, t2], [3.60, 17.0, 0.05, t3], [3.70, 17.4, 0.09, t1]]:
		tubo(PackedVector3Array([Vector3(-47.6, q[0], q[1]), Vector3(9.6, q[0], q[1])]), q[2], q[3], false, false, 10)
	for k in 12:
		caixa(Vector3(0.05, 0.36, 5.4), Vector3(-42.0 + k * 4.4, 3.94, 19.0), m_metal, false)
	# portas corta-fogo: cada uma dá no fundo de uma loja
	var m_fogo := liso(Color("a8432e"), 0.45, 0.1)
	for d in [[-38.0, "SUPERMERCADO"], [-30.0, "CAMPING"], [-22.0, "LIVRARIA"], [-14.0, "SAPATARIA"], [-6.0, "FARMÁCIA"], [2.0, "T.U.R. MODAS"]]:
		var x := float(d[0])
		caixa(Vector3(1.24, 2.28, 0.10), Vector3(x, 1.14, 21.83), m_metal, false)
		caixa(Vector3(1.06, 2.12, 0.08), Vector3(x, 1.08, 21.78), m_fogo, false)
		tubo(PackedVector3Array([Vector3(x - 0.40, 1.02, 21.70), Vector3(x + 0.40, 1.02, 21.70)]), 0.022, liso(Color("cfd3d6"), 0.3, 0.7), false, false, 8)
		caixa(Vector3(0.22, 0.34, 0.02), Vector3(x, 1.62, 21.735), vidro(Color(0.7, 0.8, 0.8, 0.25)), false)
		placa(str(d[1]), Vector3(x, 2.48, 21.83), PI, 0.17, Color("23272c"), "Oswald")
		interagir(Vector3(x, AY, 21.4), Vector3(0.9, 0.9, 0.5), "PORTA CORTA-FOGO", _porta_fogo)
	# o que as lojas largam aqui atrás
	for q in [["wheelie_bins", -39.2, 8.75, 0.0, 1.15], ["wheelie_bins", -41.6, 8.75, 0.0, 1.15], ["trashbag", -37.2, 11.2, 0.3, 0.55], ["trashbag", -37.9, 11.4, 1.7, 0.50], ["f02_carrinho", -33.0, 16.9, 1.7, 0.0], ["f02_carrinho", -31.9, 17.1, 1.45, 0.0], ["f02_arara_2", -26.0, 21.2, 0.0, 0.0], ["f02_arara_1", -18.0, 21.2, 0.0, 0.0], ["lab_janitor_cart", -2.0, 16.8, 0.2, 1.15], ["lab_wet_floor_sign", -10.0, 18.3, 0.6, 0.62], ["hand_truck", 6.0, 21.2, 2.8, 1.3], ["pallet_stack", -10.4, 21.2, 0.1, 0.8], ["ladder_leaning", 8.6, 16.45, 0.0, 3.4]]:
		var o := {"colide": "caixa"}
		if float(q[4]) > 0.0:
			o["alt"] = float(q[4])
		modelo(q[0], Vector3(q[1], 0, q[2]), float(q[3]), o)
	var cx: Array[Transform3D] = []
	for i in 9:
		cx.append(Transform3D(Basis(Vector3.UP, sin(i * 4.0) * 0.2), Vector3(-43.0 + (i % 3) * 0.66, 0.002 + (i / 3) * 0.445, 11.5)))
	for i in 6:
		cx.append(Transform3D(Basis(Vector3.UP, 0.1 * i), Vector3(-15.6 + (i % 3) * 0.66, (i / 3) * 0.445, 16.5)))
	espalhar("f02_caixa_tur", cx, {"colide": "caixa"})
	# três manequins esperando no corredor, virados para a parede
	for i in 3:
		modelo(["f02_maneq_4", "f02_maneq_2", "f02_maneq_3"][i], Vector3(-6.6 + i * 0.95, 0, 16.65), PI + 0.1 * i, {"colide": "caixa"})
	# relógios de água no ramal D
	for k in 3:
		var z := 7.4 + k * 1.6
		caixa(Vector3(0.36, 0.62, 0.42), Vector3(-51.66, 1.45, z), liso(Color("5f7f8c"), 0.4, 0.3), false)
		cilindro(0.15, 0.05, Vector3(-51.46, 1.52, z), liso(Color("efe8d4"), 0.4), false, Vector3(0, 0, PI * 0.5))
		tubo(PackedVector3Array([Vector3(-51.7, 0.0, z), Vector3(-51.7, 1.2, z)]), 0.05, t1, false, false, 8)
		tubo(PackedVector3Array([Vector3(-51.7, 1.75, z), Vector3(-51.7, 3.9, z)]), 0.05, t3, false, false, 8)
	particulas("poeira", Vector3(-18.0, 2.2, 19.0), Vector3(50.0, 2.6, 4.6), 120)
	# luz: tubulares que voltam com a energia; blocos de emergência até lá
	for x in [-40.0, -31.0, -22.0, -13.0, -4.0, 5.0]:
		_luminaria(Vector3(1.6, 0.08, 0.20), Vector3(x, h - 0.09, 18.8), Color("f2f4ea"))
		_teto_luz(Vector3(x, h - 0.2, 18.8), Color("eceee0"), 6.0, 6.5, 74.0)
	for z in [0.0, 6.5, 13.0]:
		_luminaria(Vector3(0.20, 0.08, 1.6), Vector3(-45.4, h - 0.09, z), Color("f2f4ea"))
		_teto_luz(Vector3(-45.4, h - 0.2, z), Color("eceee0"), 6.0, 6.5, 74.0)
	_teto_luz(Vector3(-40.0, h - 0.2, 10.0), Color("eceee0"), 5.0, 6.5, 74.0)
	for q in [[-47.78, 1.5, PI * 0.5], [-47.78, 14.4, PI * 0.5]]:
		_emerg(Vector3(q[0], 3.1, q[1]), q[2], 1.2, 12.0)
	for x in [-34.0, -18.0, -2.0]:
		_emerg(Vector3(x, 3.05, 21.76), PI, 1.25, 12.5)
	_emerg(Vector3(-36.22, 3.1, 10.0), -PI * 0.5, 0.9, 9.0)
	_saida(Vector3(13.72, 2.86, 21.1), -PI * 0.5, "GARAGEM")
	_saida(Vector3(-47.78, 2.9, 19.0), PI * 0.5, "DOCA")
	zona("f2", Vector3(-17.0, 2.1, 19.0), Vector3(62.0, 4.2, 6.0), {"piso": "concrete", "eco": [0.7, 0.42, 0.05, 0.65], "amb": "amb_becos", "amb_db": -20.0})
	zona("f2b", Vector3(-46.0, 2.1, 7.0), Vector3(20.0, 4.2, 30.0), {"piso": "concrete", "eco": [0.68, 0.44, 0.05, 0.65], "amb": "amb_becos", "amb_db": -20.0})


func _porta_fogo() -> void:
	main.tocar("trancado", -9.0)
	main.legenda(["Trancada por dentro da loja.", "Não abre. Do outro lado tem alguém arrastando um cabide. Ou é o vento.", "Trancada. A placa jura que é uma loja."][randi() % 3], 2.8)


func _elevador_sobe() -> void:
	if main.trocando or main.capturando:
		return
	if not main.marcado("energia"):
		main.tocar("trancado", -9.0)
		main.legenda("O elevador de carga não anda sem energia. Os botões estão apagados.")
		return
	_levar(Vector3(-38.4, Y_TER + 0.05, 17.6), -PI * 0.5, "escada_sobe")


func _estacionamento() -> void:
	var m_parede := pbr("concrete_wall_008", 3.0, Color("b3b0a5"))
	var m_chao := pbr("garage_floor", 3.4, Color("a9a79f"), {"rug": 0.55})
	var m_teto := pbr("concrete_panels", 3.4, Color("96948b"))
	var m_pil := pbr("concrete_wall_006", 2.2, Color("c2bfb4"))
	var h := 4.15
	piso(14.0, -23.0, 35.0, 23.0, 0.0, m_chao, 0.3)
	piso(35.0, -7.0, 55.0, 23.0, 0.0, m_chao, 0.3)
	teto(14.0, -23.0, 35.0, 23.0, h, _mt(m_teto), 0.26)
	teto(35.0, -7.0, 55.0, 23.0, h, _mt(m_teto), 0.26)
	parede(Vector3(14, 0, -23), Vector3(14, 0, 23), h, 0.4, m_parede, [{"em": 44.2, "larg": 1.6, "alt": 2.35}])
	parede(Vector3(14, 0, -23), Vector3(55, 0, -23), h, 0.4, m_parede)
	parede(Vector3(55, 0, -23), Vector3(55, 0, 23), h, 0.4, m_parede)
	parede(Vector3(55, 0, 23), Vector3(14, 0, 23), h, 0.4, m_parede)
	# faixa de cor e letra de cada setor
	for r in [[Vector3(0.02, 0.7, 45.0), Vector3(14.22, 1.75, -0.8), "c8483c"], [Vector3(40.6, 0.7, 0.02), Vector3(34.5, 1.75, 22.78), "c8483c"], [Vector3(0.02, 0.7, 29.6), Vector3(54.78, 1.75, 8.0), "3f78a8"], [Vector3(20.6, 0.7, 0.02), Vector3(24.5, 1.75, -22.78), "5a9457"]]:
		caixa(r[0], r[1], liso(Color(r[2]), 0.6), false)
	# pilares com faixa zebrada e a letra do setor; viga em cada linha
	var letra := 0
	for px in [18.5, 25.0, 31.5, 38.5, 45.0, 51.5]:
		for pz in [-17.2, -7.6, 1.8, 11.4]:
			if px > 35.0 and pz < -6.0:
				continue
			if px < 35.0 and pz == -17.2:
				continue
			caixa(Vector3(0.60, h, 0.60), Vector3(px, h * 0.5, pz), m_pil, true, Vector3.ZERO, "estrutura")
			for k in 4:
				caixa(Vector3(0.625, 0.20, 0.625), Vector3(px, 0.16 + k * 0.20, pz), liso(Color("d8a322") if k % 2 == 0 else Color("23272c"), 0.6), false, Vector3.ZERO, "pintura")
			for yw in [0.0, PI * 0.5, PI, -PI * 0.5]:
				placa("%s%d" % ["ABCDEF"[letra % 6], 1 + letra / 6], Vector3(px, 2.25, pz) + Basis(Vector3.UP, yw) * Vector3(0, 0, 0.306), yw, 0.42, Color("23272c"), "Oswald")
			letra += 1
	for pz in [-7.6, 1.8, 11.4]:
		caixa(Vector3(20.8 if pz < -6.0 else 40.8, 0.42, 0.40), Vector3(24.5 if pz < -6.0 else 34.5, h - 0.20, pz), m_pil, false, Vector3.ZERO, "estrutura")
	# canos e bicos de incêndio
	var verm := liso(Color("b23a30"), 0.42, 0.2)
	for pz in [-12.0, -2.6, 6.6, 16.0]:
		tubo(PackedVector3Array([Vector3(14.4, 3.78, pz), Vector3(34.6 if pz < -7.0 else 54.6, 3.78, pz)]), 0.045, verm, false, false, 8)
	tubo(PackedVector3Array([Vector3(16.2, 3.70, -22.6), Vector3(16.2, 3.70, 22.6)]), 0.09, liso(Color("8d9398"), 0.4, 0.55), false, false, 10)
	# setenta vagas: linhas, batente de concreto e o nome de um funcionário em cada uma
	var linhas: Array[Transform3D] = []
	var topes: Array[Transform3D] = []
	var idx := 0
	for r in [[-20.2, 15.2, 7, 1], [-10.6, 15.2, 7, 1], [-1.0, 15.2, 7, 1], [-1.0, 37.5, 6, 1], [8.6, 15.2, 7, 1], [8.6, 37.5, 6, 1], [18.3, 15.2, 6, 1], [18.3, 37.5, 6, 1]]:
		var zc: float = r[0]
		for i in int(r[2]):
			var xc: float = float(r[1]) + i * 2.5 + 1.25
			if xc > 35.0 and zc < -7.0:
				continue
			for sx: float in [-1.25, 1.25]:
				linhas.append(Transform3D(Basis.from_scale(Vector3(0.10, 0.006, 4.6)), Vector3(xc + sx, 0.006, zc)))
			linhas.append(Transform3D(Basis.from_scale(Vector3(2.5, 0.006, 0.10)), Vector3(xc, 0.006, zc - 2.25)))
			topes.append(Transform3D(Basis.from_scale(Vector3(1.6, 0.11, 0.16)), Vector3(xc, 0.055, zc - 1.95)))
			if not (absf(xc - 43.75) < 0.2 and absf(zc - 18.3) < 0.2):
				var lb := placa(VAGAS[idx % VAGAS.size()], Vector3(xc, 0.014, zc + 1.55), 0.0, 0.24, Color("e6dfc6"), "Oswald")
				lb.rotation.x = -PI * 0.5
			idx += 1
	repetir(_cubo(), linhas, liso(Color("e0d8bc"), 0.8))
	repetir(_cubo(), topes, liso(Color("c9b24a"), 0.8))
	# setas de circulação
	for q in [[24.0, -5.8, 0.0], [34.0, 4.0, PI * 0.5], [46.0, 4.0, PI * 0.5], [24.0, 13.6, PI], [36.0, 13.6, -PI * 0.5]]:
		_seta(Vector3(q[0], 0.010, q[1]), q[2])
	# a vaga repintada (pista para f11)
	caixa(Vector3(2.38, 0.012, 1.10), Vector3(43.75, 0.012, 19.85), liso(Color("16171a"), 0.55), false)
	var vb := placa("SETOR 03", Vector3(43.75, 0.022, 19.85), 0.0, 0.24, Color("c0a63a"), "Oswald")
	vb.rotation.x = -PI * 0.5
	interagir(Vector3(43.75, AY, 16.6), Vector3(1.6, 0.9, 0.6), "VAGA REPINTADA — OLHAR", _ver_vaga_repintada)
	modelo("bleach_bottle", Vector3(45.6, 0, 20.4), 0.5, {"alt": 0.30, "colide": ""})
	# o único carro, com o alarme piscando
	modelo("abandoned_sedan", Vector3(43.8, 0, 8.4), 0.0, {"alt": 1.46})
	caixa(Vector3(0.05, 0.10, 0.22), Vector3(43.3, 0.72, 10.92), liso(Color("ff8a22"), 0.4, 0.0, 4.0), false, Vector3.ZERO, "luz_alarme")
	caixa(Vector3(0.05, 0.10, 0.22), Vector3(44.3, 0.72, 10.92), liso(Color("ff8a22"), 0.4, 0.0, 4.0), false, Vector3.ZERO, "luz_alarme")
	_alarme = luz(Vector3(43.8, 0.9, 11.6), Color("ff8a26"), 3.2, 11.0)
	_alarme.visible = false
	for q in [[17.2, 20.6, 0.4], [18.0, 20.9, 0.7], [30.0, -12.4, 2.2], [52.4, -4.6, 1.1]]:
		modelo("f02_carrinho", Vector3(q[0], 0, q[1]), q[2], {"colide": "caixa"})
	modelo("traffic_cones", Vector3(33.4, 0, -19.6), 0.2, {"alt": 0.65})
	# luz
	for lp in [[21.6, -13.0], [21.6, -3.0], [21.6, 6.6], [21.6, 16.2], [31.0, -13.0], [31.0, -3.0], [31.0, 6.6], [31.0, 16.2], [41.6, -3.0], [41.6, 6.6], [41.6, 16.2], [50.0, -3.0], [50.0, 6.6], [50.0, 16.2]]:
		_luminaria(Vector3(2.4, 0.08, 0.18), Vector3(lp[0], h - 0.12, lp[1]), Color("eef2e2"))
		_teto_luz(Vector3(lp[0], h - 0.25, lp[1]), Color("e9ecdc"), 7.0, 7.5, 76.0)
	for q in [[14.24, 21.9, PI * 0.5], [14.24, 2.0, PI * 0.5], [54.76, 2.0, -PI * 0.5], [54.76, 17.0, -PI * 0.5], [24.0, -22.76, 0.0], [34.76, -11.0, -PI * 0.5]]:
		_emerg(Vector3(q[0], 3.15, q[1]), q[2], 1.6, 16.0)
	for q in [[29.0, 22.76, PI], [43.0, 22.76, PI]]:
		_emerg(Vector3(q[0], 3.15, q[1]), q[2], 1.5, 15.0)
	_saida(Vector3(14.24, 2.72, 20.4), PI * 0.5, "ELEVADOR")
	_saida(Vector3(34.80, 2.75, -15.0), -PI * 0.5, "FORÇA")
	sonda(Vector3(24.5, 2.0, 0.0), Vector3(21.0, 4.2, 46.0), 0.5)
	zona("f3", Vector3(34.0, 2.1, 8.0), Vector3(42.0, 4.2, 30.0), {"piso": "concrete", "eco": [0.65, 0.5, 0.04, 0.7], "amb": "amb_garagem", "amb_db": -22.0})
	zona("f3b", Vector3(24.0, 2.1, -15.0), Vector3(22.0, 4.2, 16.0), {"piso": "concrete", "eco": [0.65, 0.5, 0.04, 0.7], "amb": "amb_garagem", "amb_db": -22.0})


func _seta(em: Vector3, yaw: float) -> void:
	var g := Vector3(0, yaw, 0)
	var b := Basis(Vector3.UP, yaw)
	var m := liso(Color("e0d8bc"), 0.8)
	caixa(Vector3(0.16, 0.006, 1.5), em, m, false, g)
	for s: float in [-1.0, 1.0]:
		caixa(Vector3(0.16, 0.006, 0.75), em + b * Vector3(s * 0.22, 0, -0.55), m, false, Vector3(0, yaw + s * 0.70, 0))


func _ver_vaga_repintada() -> void:
	if main.trocando or not main.livre():
		return
	main.tocar("papel", -12.0)
	await main.ler("A vaga repintada", "Alguém passou tinta preta por cima de um nome inteiro. A faixa amarela por baixo ainda aparece: é a vaga de quem foi mandado embora.\n\nNo canto, o número do setor que pintaram por último não saiu:\n\n        SETOR 03 — UNIFORMES\n\nEntão o uniforme dele tá na loja de uniformes. Guardado, esperando.", [], {"papel": "papel_velho"})
	main.pista("f3", "f11")
	main.legenda("Setor 03. A loja de uniformes.", 3.0)


func _subestacao() -> void:
	var m_parede := pbr("painted_concrete_02", 3.0, Color("b9beb6"), {"so_relevo": true})
	var m_chao := pbr("concrete_floor_painted", 2.6, Color("b4babb"))
	var m_teto := pbr("concrete_panels", 3.0, Color("93948f"))
	var h := 4.15
	piso(35.0, -23.0, 55.0, -7.0, 0.0, m_chao, 0.3)
	teto(35.0, -23.0, 55.0, -7.0, h, _mt(m_teto), 0.26)
	_parede_y(Vector3(35, 0, -23), Vector3(35, 0, -7), 0.0, h, 0.3, m_parede, [{"em": 8.0, "larg": 2.2, "alt": 2.35}])
	_parede_y(Vector3(35, 0, -7), Vector3(55, 0, -7), 0.0, h, 0.3, m_parede)
	_porta(Vector3(35, 0, -15), "z", 2.2, {"nome": "PORTA", "alt": 2.35, "lisa": true, "mat": liso(Color("c9a22e"), 0.45, 0.2)})
	for r in [[Vector3(0.012, 1.2, 15.6), Vector3(54.79, 0.60, -15.0)], [Vector3(19.6, 1.2, 0.012), Vector3(45.0, 0.60, -7.16)], [Vector3(19.6, 1.2, 0.012), Vector3(45.0, 0.60, -22.79)]]:
		caixa(r[0], r[1], liso(Color("5f7f86"), 0.6), false)
	# tapete isolante e faixa zebrada na frente do quadro
	caixa(Vector3(1.3, 0.02, 7.0), Vector3(53.3, 0.012, -15.0), pbr("rubber_tiles", 1.0, Color("4a4e50")), false)
	for k in 24:
		caixa(Vector3(0.16, 0.012, 0.15), Vector3(52.55, 0.010, -18.45 + k * 0.30), liso(Color("d8a322") if k % 2 == 0 else Color("23272c"), 0.6), false)
	# transformadores zumbindo atrás da cerca
	for k in 3:
		modelo("mrf_ex_transformer_pad", Vector3(38.6 + k * 3.6, 0, -21.0), 0.0, {"alt": 1.9, "tinta": Color("9fb0a6")})
	var ferro := liso(Color("8d9398"), 0.4, 0.6)
	for x in [36.4, 40.0, 43.6, 47.2]:
		cilindro(0.035, 2.3, Vector3(x, 1.15, -18.9), ferro, false)
	for y in [0.15, 2.25]:
		tubo(PackedVector3Array([Vector3(36.4, y, -18.9), Vector3(47.2, y, -18.9)]), 0.022, ferro, false, false, 8)
	var tl := StandardMaterial3D.new()
	tl.albedo_texture = load("res://assets/fita02/tex/grade_enrolar.png")
	tl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	tl.alpha_scissor_threshold = 0.4
	tl.cull_mode = BaseMaterial3D.CULL_DISABLED
	tl.metallic = 0.5
	tl.uv1_scale = Vector3(36.0, 7.0, 1.0)
	var qd := QuadMesh.new()
	qd.size = Vector2(10.8, 2.1)
	malha(qd, Transform3D(Basis.IDENTITY, Vector3(41.8, 1.2, -18.9)), tl)
	bloqueio(Vector3(10.9, 2.4, 0.12), Vector3(41.8, 1.2, -18.9))
	for x in [38.2, 41.8, 45.4]:
		caixa(Vector3(0.44, 0.44, 0.012), Vector3(x, 1.5, -18.86), liso(Color("d8a322"), 0.5), false, Vector3(0, 0, PI * 0.25))
		placa("!", Vector3(x, 1.5, -18.845), 0.0, 0.42, Color("23272c"), "Oswald")
	modelo("pd_generator_emergency", Vector3(38.2, 0, -9.0), PI, {"alt": 1.8})
	modelo("mrf_mil_switchboard", Vector3(42.2, 0, -7.7), PI, {"alt": 1.6})
	modelo("lab_fire_extinguisher", Vector3(35.262, 0.3, -12.4), PI * 0.5, {"alt": 1.0, "colide": ""})
	modelo("mrf_mil_tool_cabinet", Vector3(48.2, 0, -7.6), PI, {"alt": 1.9})
	# bandejas de cabos no teto, descendo para os quadros
	var m_cabo := liso(Color("1e2022"), 0.6, 0.1)
	for pz2 in [-20.0, -15.0, -10.0]:
		caixa(Vector3(18.6, 0.04, 0.46), Vector3(45.0, 3.62, pz2), ferro, false)
		for s: float in [-0.23, 0.23]:
			caixa(Vector3(18.6, 0.12, 0.02), Vector3(45.0, 3.67, pz2 + s), ferro, false)
		for j2 in 4:
			tubo(PackedVector3Array([Vector3(36.0, 3.68, pz2 - 0.15 + j2 * 0.10), Vector3(54.0, 3.68, pz2 - 0.15 + j2 * 0.10)]), 0.036, liso([Color("1e2022"), Color("8a2e26"), Color("1e2022"), Color("2f5a6a")][j2], 0.5), false, false, 6)
	# os quatro armários, com relógio, placa e a alavanca vermelha
	for k in 4:
		var cz: float = [-16.7, -15.65, -14.6, -13.3][k]
		modelo("f02_armario_disj", Vector3(54.45, 0, cz), -PI * 0.5, {"colide": "caixa"})
		tubo(PackedVector3Array([Vector3(54.5, 2.18, cz - 0.2), Vector3(54.5, 3.0, cz - 0.2), Vector3(54.3, 3.64, cz)]), 0.045, m_cabo, false, true, 8)
		var al := modelo("f02_alavanca", Vector3(54.215, 1.44, cz), -PI * 0.5, {"bruto": true, "colide": ""})
		var eixo := al.get_child(0) as Node3D
		eixo.rotation.x = -0.95
		_levas.append(eixo)
		var cor := Color("efe8d4") if k < 3 else Color("e0a49a")
		caixa(Vector3(0.02, 0.17, 0.80), Vector3(54.205, 2.02, cz + 0.02), liso(Color("23272c"), 0.4), false)
		placa("%d · %s" % [k + 1, ["TÉRREO", "2º PISO", "3º PISO"][k]] if k < 3 else "ALTO-FALANTE", Vector3(54.19, 2.02, cz + 0.02), -PI * 0.5, 0.125, cor, "Oswald")
		if k < 3:
			esfera(Vector3(0.035, 0.035, 0.035), Vector3(54.20, 1.20, cz - 0.36), liso(Color("58e06a"), 0.4, 0.0, 4.0), false, Vector3.ZERO, "luz_ind%d" % (k + 1))
	# a corneta (a chave que não se deve baixar)
	modelo("f02_corneta_parede", Vector3(54.25, 3.05, -13.3), -PI * 0.5, {"alt": 0.46, "colide": ""})
	interagir(Vector3(54.1, AY, -16.7), Vector3(0.5, 0.9, 0.72), "DISJUNTOR 1 — BAIXAR", func() -> void: _disjuntor(0))
	interagir(Vector3(54.1, AY, -15.65), Vector3(0.5, 0.9, 0.72), "DISJUNTOR 2 — BAIXAR", func() -> void: _disjuntor(1))
	interagir(Vector3(54.1, AY, -14.6), Vector3(0.5, 0.9, 0.72), "DISJUNTOR 3 — BAIXAR", func() -> void: _disjuntor(2))
	interagir(Vector3(54.1, AY, -13.3), Vector3(0.5, 0.9, 0.76), "ALTO-FALANTE — BAIXAR", _alto_falante)
	caixa(Vector3(0.02, 0.44, 3.1), Vector3(54.78, 2.72, -15.9), liso(Color("d8a322"), 0.5), false)
	placa("UM PISO POR VEZ, DE BAIXO PARA CIMA\nNÃO LIGUE O SOM ANTES DA CARGA", Vector3(54.765, 2.72, -15.9), -PI * 0.5, 0.145, Color("23272c"), "Oswald")
	# luz
	for p in [[40.0, -15.0], [47.0, -15.0], [52.4, -15.0], [44.0, -9.6]]:
		_luminaria(Vector3(0.20, 0.08, 2.0), Vector3(p[0], h - 0.10, p[1]), Color("f2f4ea"))
		_teto_luz(Vector3(p[0], h - 0.2, p[1]), Color("eef0e4"), 7.0, 6.5, 74.0)
	_emerg(Vector3(54.74, 3.35, -18.6), -PI * 0.5, 1.6, 14.0)
	_emerg(Vector3(46.0, 3.1, -7.2), PI, 1.5, 14.0)
	_emerg(Vector3(35.2, 3.1, -17.6), PI * 0.5, 1.3, 13.0)
	var lq := foco(Vector3(51.6, 3.7, -15.0), Vector3(54.6, 1.3, -15.0), Color("cfe0ff"), 5.0, 6.0, 52.0, false)
	_le.append(lq)
	lq.set_meta("base", 5.0)
	zona("f4", Vector3(45.0, 2.1, -15.0), Vector3(20.0, 4.2, 16.0), {"piso": "concrete", "eco": [0.42, 0.62, 0.03, 0.5], "amb": "amb_maquinas", "amb_db": -24.0})


func _disjuntor(k: int) -> void:
	if main.trocando or main.capturando or not main.livre():
		return
	if main.marcado("energia"):
		main.legenda("Já está tudo ligado. Não mexo mais nesse quadro.", 3.0)
		return
	if _b[k]:
		return
	var esperado: int = _b.find(false)
	if k != esperado:
		main.tocar("erro", -6.0)
		main.falas([["O disjuntor %d não engata. O intertravamento cospe ele de volta." % (k + 1), 2.8], ["É na ordem. Primeiro o térreo, depois os andares de cima.", 2.8]])
		_resetar_disjuntores()
		return
	_b[k] = true
	(_levas[k] as Node3D).rotation.x = 0.95
	lote("luz_ind%d" % (k + 1), true)
	main.tocar("disjuntor", -5.0)
	if k == 0:
		main.legenda("Clique. O térreo acendeu lá em cima — dá pra ouvir.", 3.2)
	elif k == 1:
		main.legenda("Clique. O segundo piso. As vitrines estão zumbindo.", 3.2)
	else:
		_ligar_energia()


func _resetar_disjuntores() -> void:
	for i in 3:
		_b[i] = false
		(_levas[i] as Node3D).rotation.x = -0.95
		lote("luz_ind%d" % (i + 1), false)


func _alto_falante() -> void:
	if main.trocando or main.capturando or not main.livre():
		return
	if main.marcado("energia"):
		main.legenda("O alto-falante fica quieto. Do jeito que eu quero.", 3.0)
		return
	main.tocar("erro", -4.0)
	main.tocar("tel_brinquedo", -9.0)
	_resetar_disjuntores()
	main.falas([
		["O alto-falante chia. Uma voz de locutor começa: “Atenção, clientes...”", 3.2],
		["E os três disjuntores caem de uma vez. CLARO que caem.", 3.0],
		["Regra da casa: primeiro a luz, o papo com o alto-falante fica pra depois. Ou pra nunca.", 3.4],
	])


func _ligar_energia() -> void:
	if main.marcado("energia"):
		return
	main.marcar("energia")
	main.tocar("acerto", -5.0)
	main.tremer(0.25, 0.7)
	main.falas([
		["Clique. E o shopping inteiro acordou, piso por piso.", 3.0],
		["Geladeira da farmácia, escada rolante, o zumbido das vitrines... e o alto-falante respirando fundo.", 3.4],
		["Oribela: 1. Prédio: 0. Sem tocar no som.", 2.8],
	])
	_atualizar_objetivo()


# ================================================================= TÉRREO
func _terreo() -> void:
	piso(AX0, AZ0, AX1, AZ1, Y_TER, pbr("terrazzo_tiles", 3.2, Color("e6dcc6"), {"rug": 0.42}), 0.1)
	piso(-40.0, -20.0, -36.004, 20.0, Y_TER, pbr("terrazzo_tiles", 2.4, Color("cfc3ab"), {"rug": 0.42}), 0.1)
	_atrio()
	_arcade()
	_supermercado()
	_barraca5()
	_farmacia()
	_eletronicos()
	_loja_fechada()
	_loja_rolante()


func _atrio() -> void:
	var creme := pbr("painted_plaster_wall", 3.0, Color("efe4cc"))
	var creme2 := pbr("painted_plaster_wall", 3.4, Color("e2d6bd"))
	var lat := liso(Color("b8904a"), 0.26, 0.80)
	var verde := liso(Color("2f6f66"), 0.42)
	var h := 7.2
	# --- paredes do térreo, com as lojas abertas nelas
	var vn := []
	for x in [-30.0, -18.0, -6.0, 6.0, 18.0]:
		vn.append({"em": x + 36.0, "larg": 5.6, "alt": 3.2})
	var vs := []
	for x in [17.0, 3.0, -11.0, -25.0]:
		vs.append({"em": 28.0 - x, "larg": 6.0, "alt": 3.2})
	_parede_y(Vector3(-36, 0, -20), Vector3(28, 0, -20), Y_TER, h, 0.35, creme, vn)
	_parede_y(Vector3(28, 0, 20), Vector3(-36, 0, 20), Y_TER, h, 0.35, creme, vs)
	_parede_y(Vector3(28, 0, -20), Vector3(28, 0, 20), Y_TER, h, 0.35, creme, [{"em": 5.0, "larg": 3.6, "alt": 2.9}, {"em": 20.0, "larg": 7.0, "alt": 3.2}, {"em": 34.6, "larg": 6.0, "alt": 3.2}])
	var tn := [["T.U.R. MODAS", "moda", "a83a2e", 1], ["PAPELARIA", "papel", "3f78a8", 2], ["PERFUMARIA", "perfume", "8a5c7c", 4], ["ÓTICA", "otica", "2f6f74", 3], ["T.U.R. TECH", "tec", "33506e", 2]]
	for k in 5:
		_loja(Vector3(-30.0 + k * 12.0, Y_TER, -19.82), 0.0, 5.6, tn[k][0], tn[k][1], {"cor": Color(tn[k][2]), "fundo": tn[k][3], "fechada": k % 2 == 1, "fonte": ["Limelight", "Oswald", "Pacifico", "Oswald", "BarlowCondensed-SemiBold"][k], "alt_letra": 0.50})
	var ts := [["LIVRARIA", "livro", "5a3a2a", 3], ["SAPATARIA", "sapato", "7a4a2c", 1], ["CAFÉ", "cafe", "3a5a44", 2], ["BRINQUEDOS", "brinquedo", "c07a24", 4]]
	for k in 4:
		_loja(Vector3(-25.0 + k * 14.0, Y_TER, 19.82), PI, 6.0, ts[k][0], ts[k][1], {"cor": Color(ts[k][2]), "fundo": ts[k][3], "fechada": k == 0 or k == 3, "fonte": ["Limelight", "Oswald", "Pacifico", "LuckiestGuy"][k], "alt_letra": 0.50})
	# farmácia (aberta), eletrônicos (vidro, dá para ver a parede de TVs) e a loja que nunca abriu
	_testeira(Vector3(27.82, Y_TER + 3.36, -15.0), 4.4, "FARMÁCIA", Color("3f9a70"), Color("e2ffe6"))
	for r in [Vector3(0.10, 1.10, 0.36), Vector3(0.10, 0.36, 1.10)]:
		caixa(r, Vector3(27.68, Y_TER + 4.85, -15.0), _m_luz(Color("4ae07a"), 2.6), false)
	_testeira(Vector3(27.82, Y_TER + 3.66, 0.0), 7.4, "ELETRÔNICOS", Color("33406e"), Color("cfe6ff"))
	caixa(Vector3(0.02, 2.9, 7.0), Vector3(27.98, Y_TER + 1.75, 0.0), _vidro_claro(), true, Vector3.ZERO, "vidro")
	caixa(Vector3(0.24, 0.30, 7.0), Vector3(28.0, Y_TER + 0.15, 0.0), liso(Color("23272c"), 0.35), true)
	for z in [-3.5, -1.17, 1.17, 3.5]:
		caixa(Vector3(0.08, 3.2, 0.05), Vector3(27.96, Y_TER + 1.6, z), lat, false)
	_testeira(Vector3(27.82, Y_TER + 3.66, 14.6), 6.4, "EM BREVE", Color("8a7f68"), Color("efe6cf"))
	_grade(Vector3(27.90, Y_TER + 1.6, 14.6), -PI * 0.5, Vector2(6.0, 3.2))
	bloqueio(Vector3(0.2, 3.2, 6.0), Vector3(28.0, Y_TER + 1.6, 14.6))
	# --- piso: roseta em volta do chafariz e frisos de latão
	var aneis := [[9.6, "5f7f74"], [9.2, "efe4cc"], [7.4, "a8584a"], [7.0, "efe4cc"], [5.2, "5f7f74"], [4.9, "d8c9a8"]]
	for i in aneis.size():
		cilindro(aneis[i][0], 0.006, Vector3(ACX, Y_TER + 0.003 + i * 0.0022, ACZ), pbr("marble_01", 2.6, Color(aneis[i][1]), {"rug": 0.35}), false, Vector3.ZERO, -1.0, "", 96)
	for x in [-32.0, -24.0, -16.0, 8.0, 16.0, 24.0]:
		caixa(Vector3(0.05, 0.004, 40.0), Vector3(x, Y_TER + 0.003, 0.0), lat, false)
	for z in [-16.0, 16.0]:
		caixa(Vector3(64.0, 0.004, 0.05), Vector3(-4.0, Y_TER + 0.003, z), lat, false)
	# --- pilares até o teto, com anel de latão em cada piso
	for x in [-36.0, -24.0, -12.0, 0.0, 12.0, 24.0]:
		_pilar(Vector3(x, Y_TER, -19.70), creme, lat)
	for x in [-32.0, -18.0, -4.0, 10.0, 24.0]:
		_pilar(Vector3(x, Y_TER, 19.70), creme, lat)
	for z in [-13.6, -4.6, 4.6, 11.6]:
		_pilar(Vector3(-35.7, Y_TER, z), creme, lat)
	for z in [-10.4, -5.2, 5.6, 10.4]:
		_pilar(Vector3(27.68, Y_TER, z), creme, lat)
	# --- testa das galerias: faixa verde, filete de latão e uma linha de luz
	for y in [Y_2, Y_3]:
		for q in [[Vector3(64.0, 0.66, 0.10), Vector3(-4.0, y - 0.26, -19.95)], [Vector3(64.0, 0.66, 0.10), Vector3(-4.0, y - 0.26, 19.95)], [Vector3(0.10, 0.66, 40.0), Vector3(-35.95, y - 0.26, 0.0)], [Vector3(0.10, 0.66, 40.0), Vector3(27.95, y - 0.26, 0.0)]]:
			if y == Y_3 and absf((q[1] as Vector3).z) > 1.0:
				continue
			var tam: Vector3 = q[0]
			var em: Vector3 = q[1]
			caixa(tam, em, verde, false)
			var fino := Vector3(tam.x if tam.x > 1.0 else 0.14, 0.05, tam.z if tam.z > 1.0 else 0.14)
			caixa(fino, em + Vector3(0, 0.31, 0), lat, false)
			caixa(fino, em - Vector3(0, 0.31, 0), lat, false)
			caixa(Vector3(tam.x if tam.x > 1.0 else 0.05, 0.03, tam.z if tam.z > 1.0 else 0.05), em - Vector3(0, 0.36, 0), _m_luz(Color("ffe9c4"), 3.0), false)
	# --- paredes altas: mural ao norte, painéis e faixas ao sul
	caixa(Vector3(64.0, 14.2, 0.3), Vector3(-4.0, 25.4, -20.15), creme2, false)
	caixa(Vector3(64.0, 14.2, 0.3), Vector3(-4.0, 25.4, 20.15), creme2, false)
	cartaz("res://assets/fita02/tex/sho_mural.jpg", Vector3(-4.0, 25.2, -19.98), 0.0, 13.6)
	for y in [18.36, 32.06]:
		caixa(Vector3(64.0, 0.12, 0.10), Vector3(-4.0, y, -19.95), lat, false)
		caixa(Vector3(64.0, 0.12, 0.10), Vector3(-4.0, y, 19.95), lat, false)
	for k in 2:
		var bx := -25.0 + k * 39.0
		cartaz("res://assets/fita02/tex/sho_faixa_%d.jpg" % (k + 1), Vector3(bx, 24.6, 19.5), PI, 11.4)
		tubo(PackedVector3Array([Vector3(bx - 2.1, 30.4, 19.5), Vector3(bx + 2.1, 30.4, 19.5)]), 0.05, lat, false, false, 10)
	_letreiro("SHOPPING", Vector3(-4.0, 25.4, 19.86), PI, 4.2, Color("ffe2a4"), "Limelight", 0.30)
	caixa(Vector3(0.3, 14.5, 14.4), Vector3(-36.15, 25.25, 12.8), creme2, false)
	caixa(Vector3(0.3, 7.5, 25.5), Vector3(-36.146, 28.754, -7.25), creme2, false)        # 4 mm à frente do canto do forro
	caixa(Vector3(0.3, 14.2, 11.7), Vector3(28.15, 25.4, 5.846), creme2, false)
	caixa(Vector3(0.3, 6.5, 8.2), Vector3(28.146, 29.254, 15.9), creme2, false)
	# --- teto com a claraboia 32 x 20
	var m_teto := pbr("painted_plaster_wall", 3.6, Color("d8ceb8"))
	for r in [[-36.0, -20.0, 28.0, -10.0], [-36.0, 10.0, 28.0, 20.0], [-36.0, -10.0, -20.0, 10.0], [12.0, -10.0, 28.0, 10.0]]:
		teto(r[0], r[1], r[2], r[3], ROOF, _mt(m_teto), 0.35)
	var ferro := liso(Color("2f3a3a"), 0.4, 0.4)
	for k in 6:
		caixa(Vector3(32.4, 0.34, 0.14), Vector3(-4.0, ROOF + 0.12, -10.0 + k * 4.0), ferro, false)
	for k in 9:
		caixa(Vector3(0.14, 0.34, 20.4), Vector3(-20.0 + k * 4.0, ROOF + 0.12, 0.0), ferro, false)
	for r in [[Vector3(33.0, 0.9, 0.4), Vector3(-4.0, ROOF - 0.1, -10.2)], [Vector3(33.0, 0.9, 0.4), Vector3(-4.0, ROOF - 0.1, 10.2)], [Vector3(0.4, 0.9, 20.8), Vector3(-20.2, ROOF - 0.1, 0.0)], [Vector3(0.4, 0.9, 20.8), Vector3(12.2, ROOF - 0.1, 0.0)]]:
		caixa(r[0], r[1], verde, false)
	caixa(Vector3(32.0, 0.04, 20.0), Vector3(-4.0, ROOF + 0.32, 0.0), vidro(Color(0.62, 0.74, 0.82, 0.10)), false, Vector3.ZERO, "vidro")
	var ceu := PlaneMesh.new()
	ceu.size = Vector2(70.0, 52.0)
	var mc := malha(ceu, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(-4.0, ROOF + 1.4, 0.0)), imagem("res://assets/fita02/ceu_pintado.png", 1.1))
	mc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# --- chafariz seco, com o narciso de bronze
	modelo("f02_chafariz", Vector3(ACX, Y_TER, ACZ), 0.6, {"bruto": true, "colide": ""})
	cilindro(3.6, 0.6, Vector3(ACX, Y_TER + 0.3, ACZ), liso(Color("c9beab"), 0.6), false, Vector3.ZERO, -1.0, "oculto_chafariz")
	var cf := CylinderShape3D.new()
	cf.radius = 3.6
	cf.height = 2.4
	solido(cf, Transform3D(Basis.IDENTITY, Vector3(ACX, Y_TER + 1.2, ACZ)))
	lote("oculto_chafariz", false)
	# --- floreiras com banco e palmeiras
	for q in [[-17.4, -9.6, 0.3], [-17.4, 9.6, 1.4], [14.4, -9.6, 2.6], [14.4, 9.6, 0.9], [-29.4, 0.0, 2.0]]:
		var em := Vector3(q[0], Y_TER, q[1])
		modelo("f02_vaso_banco", em, q[2], {"colide": ""})
		var fc := CylinderShape3D.new()
		fc.radius = 1.68
		fc.height = 0.7
		solido(fc, Transform3D(Basis.IDENTITY, em + Vector3(0, 0.35, 0)))
		modelo("f02_palmeira_1", em + Vector3(0.10, 0.52, 0.05), q[2] * 2.0, {"bruto": true, "esc": 1.16, "colide": ""})
		modelo("f02_palmeira_2", em + Vector3(-0.52, 0.52, 0.42), q[2] * 3.0 + 1.0, {"bruto": true, "esc": 0.94, "colide": ""})
		var fo: Array[Transform3D] = []
		for i in 46:
			var a := i * 2.399963
			var rr := 1.02 * sqrt((i + 0.5) / 46.0)
			fo.append(Transform3D(Basis(Vector3.UP, a * 1.7).scaled(Vector3.ONE * (0.34 + 0.16 * absf(sin(i * 3.1)))), em + Vector3(cos(a) * rr, 0.54, sin(a) * rr)))
		folhagem(fo, {"cor": Color("4f7a3c"), "cor2": Color("86a552"), "vento": 0.05})
	# --- quiosques, lixeiras, diretório
	_quiosque(Vector3(19.0, Y_TER, 0.0), PI * 0.5, "CRACHÁS NA HORA")
	_quiosque(Vector3(-26.0, Y_TER, -12.6), 0.0, "CHAVES E NOMES")
	for q in [[-12.6, -17.6, 0.0], [21.6, -17.6, 0.0], [-19.0, 17.4, PI], [10.8, 17.4, PI], [-33.6, 8.0, PI * 0.5]]:
		modelo("f02_lixeira", Vector3(q[0], Y_TER, q[1]), q[2], {"colide": "caixa"})
	_diretorio(Vector3(-10.0, Y_TER, 15.4), PI)
	_diretorio(Vector3(1.6, Y_TER, -15.4), 0.0)
	# --- lustres e o relógio sem ponteiros, pendurados do teto
	for q in [[-28.0, -6.0], [-28.0, 6.0], [20.0, -6.0], [20.0, 6.0]]:
		_par("f02_lustre", _um(Vector3(q[0], 21.6, q[1]), q[0], 1.35))
		fio(Vector3(q[0], ROOF, q[1]), Vector3(q[0], 27.2, q[1]), 0.0, 0.02, lat)
	_par("f02_relogio", _um(Vector3(ACX, 11.6, ACZ), 0.35, 1.25))
	fio(Vector3(ACX, ROOF, ACZ), Vector3(ACX, 16.8, ACZ), 0.0, 0.03, lat)
	# --- a silhueta no 3º piso, até ela descobrir o nome
	_vulto_alto = _pessoa("cri_rasurado", Vector3(28.95, Y_3 + 0.02, 14.4), -PI * 0.5)
	# --- luz com energia
	for q in [[-28.0, 0.0], [20.0, 0.0]]:
		_luz_g(Vector3(q[0], 22.0, q[1]), Color("ffe2b4"), 3.4, 26.0)
	_luz_g(Vector3(ACX, 26.0, 0.0), Color("fff0d8"), 3.6, 34.0, true)
	_luz_g(Vector3(ACX, 11.0, 0.0), Color("ffe8c4"), 1.6, 20.0)
	for q in [[-24.0, -13.0], [-24.0, 13.0], [12.0, -14.0], [16.0, 13.0], [-4.0, 14.0], [-4.0, -13.0]]:
		_teto_luz(Vector3(q[0], 17.0, q[1]), Color("ffe9c8"), 9.0, 15.0, 50.0)
	# --- sem energia: luar pintado que entra pela claraboia e desenha a grade no chão
	var lua := foco(Vector3(-13.0, ROOF + 13.0, -7.0), Vector3(-2.0, Y_TER, 2.0), Color("b4cbf2"), 26.0, 62.0, 33.0, true)
	lua.shadow_blur = 0.6
	lua.spot_attenuation = 0.25
	lua.distance_fade_enabled = false
	lua.set_meta("base", 26.0)
	_le.append(lua)
	_luz_e(Vector3(ACX, 19.0, 0.0), Color("8fa9d8"), 2.0, 40.0)
	for q in [[-24.0, -19.62, 0.0], [12.0, -19.62, 0.0], [-18.0, 19.62, PI], [10.0, 19.62, PI]]:
		_emerg(Vector3(q[0], Y_TER + 5.6, q[1] + (0.42 if q[2] == 0.0 else -0.42)), q[2], 1.3, 15.0)
	_emerg(Vector3(27.2, Y_TER + 5.4, 5.6), -PI * 0.5, 1.2, 14.0)
	luz(Vector3(-4.0, 29.5, 0.0), Color("a9bfe6"), 2.4, 30.0, false)
	sonda(Vector3(-4.0, Y_TER + 7.0, 0.0), Vector3(64.0, 16.0, 40.0), 0.55)
	particulas("poeira", Vector3(-4.0, Y_TER + 6.0, 0.0), Vector3(44.0, 12.0, 30.0), 220)
	# --- escadas rolantes do térreo ao 2º piso: uma sobe, a gêmea desce, dos dois lados
	_rolantes.append(Fita02Rolante.new().montar(self, Vector3(-8.0, Y_TER, 8.6), Vector3(-8.0, Y_2, 20.0), {"pode": _pode_rolante}))
	_rolantes.append(Fita02Rolante.new().montar(self, Vector3(-5.9, Y_TER, 8.6), Vector3(-5.9, Y_2, 20.0), {"sentido": -1, "pode": _pode_rolante}))
	zona("f5", Vector3(ACX, 18.5, 0.0), Vector3(64.0, 28.0, 40.0), {"piso": "tile", "eco": [0.86, 0.5, 0.08, 0.95], "amb": "amb_shopping", "amb_db": -19.0})


func _pode_rolante() -> bool:
	if main.marcado("energia"):
		return true
	main.tocar("trancado", -9.0)
	main.falas([["A escada rolante está parada. Morta. Nem um estalo.", 2.6], ["Sem energia, ela é só uma escada. E dessas eu já tenho medo.", 2.8]])
	return false


func _pilar(em: Vector3, m: Material, lat: Material) -> void:
	var y1 := ROOF - 0.2
	cilindro(0.38, y1 - em.y, Vector3(em.x, (y1 + em.y) * 0.5, em.z), m, true, Vector3.ZERO, -1.0, "", 24)
	cilindro(0.50, 0.42, Vector3(em.x, em.y + 0.21, em.z), pbr("marble_01", 1.6, Color("5f7f74"), {"rug": 0.35}), false, Vector3.ZERO, -1.0, "", 24)
	for y in [em.y + 0.44, em.y + 2.6, Y_2 - 0.75, Y_2 + 1.1, Y_3 - 0.75, 30.6]:
		cilindro(0.405, 0.07, Vector3(em.x, y, em.z), lat, false, Vector3.ZERO, -1.0, "", 24)
	cilindro(0.38, 0.9, Vector3(em.x, y1 - 0.45, em.z), m, false, Vector3.ZERO, 0.80, "", 24)


## Testeira com nome, na parede leste (olha para -X).
func _testeira(em: Vector3, larg: float, nome: String, cor: Color, letra: Color) -> void:
	caixa(Vector3(0.18, 0.86, larg), em, liso(cor, 0.35), false)
	for s: float in [-0.43, 0.43]:
		caixa(Vector3(0.22, 0.035, larg + 0.04), em + Vector3(0, s, 0), liso(Color("b8904a"), 0.26, 0.80), false)
	_letreiro(nome, em + Vector3(-0.12, 0, 0), -PI * 0.5, 0.52, letra)


func _quiosque(em: Vector3, yaw: float, nome: String) -> void:
	_par("f02_quiosque_loja", _um(em, yaw), {"colide": "caixa"})
	var b := Basis(Vector3.UP, yaw)
	for q in [[0.0, 1.46], [PI, 1.46], [PI * 0.5, 1.86], [-PI * 0.5, 1.86]]:
		var bq := b * Basis(Vector3.UP, q[0])
		_letreiro(nome, em + bq * Vector3(0, 2.86, float(q[1]) + 0.01), yaw + float(q[0]), 0.27 if float(q[1]) > 1.5 else 0.34, Color("fff0c8"), "Oswald", 0.03)


func _diretorio(em: Vector3, yaw: float) -> void:
	modelo("f02_totem", em, yaw, {"colide": "caixa"})
	var b := Basis(Vector3.UP, yaw)
	for s: float in [0.0, PI]:
		var bq := b * Basis(Vector3.UP, s)
		_painel("res://assets/fita02/ui/sho_mapa.jpg", em + bq * Vector3(0, 1.30, 0.090), yaw + s, Vector2(0.88, 1.35), 0.75)
	interagir(em + b * Vector3(0, AY + 0.1, 0.55), Vector3(1.0, 0.9, 0.6) if absf(b.z.z) > 0.7 else Vector3(0.6, 0.9, 1.0), "DIRETÓRIO — OLHAR", _ver_diretorio)


func _ver_diretorio() -> void:
	main.tocar("papel", -12.0)
	await main.ler("Diretório", "Farmácia no térreo. RH, segurança e uniformes no segundo. Cinema, brinquedos e praça no terceiro.\n\nEm cima do terceiro piso tinha mais uma linha. Rasparam com chave, com força, várias vezes. Sobrou o fantasma de umas letras.\n\nUm C. Um M. Acho que um O no fim.", ["res://assets/fita02/ui/sho_mapa.jpg"], {"papel": "papel_branco"})
	main.anotar("diretorio_f5", "Diretório do shopping: farmácia no térreo; RH, segurança e uniformes no 2º; cinema, brinquedos e praça no 3º. Um piso acima de todos foi raspado: C, M, O.")


func _arcade() -> void:
	var creme := pbr("painted_plaster_wall", 2.8, Color("e9dec6"))
	var lat := liso(Color("b8904a"), 0.26, 0.80)
	var h := 7.2
	_parede_y(Vector3(-40, 0, -20), Vector3(-36, 0, -20), Y_TER, h, 0.3, creme)
	_parede_y(Vector3(-36, 0, 20), Vector3(-40, 0, 20), Y_TER, h, 0.3, creme)
	_parede_y(Vector3(-40, 0, -20), Vector3(-40, 0, 20), Y_TER, h, 0.35, creme, [{"em": 10.0, "larg": 4.0, "alt": 2.9}, {"em": 35.0, "larg": 4.0, "alt": 2.9}])
	for q in [[-10.0, "SUPERMERCADO", "b23a30"], [15.0, "BARRACA 5", "4a7a5a"]]:
		var em := Vector3(-39.80, Y_TER + 3.40, q[0])
		caixa(Vector3(0.18, 0.86, 4.6), em, liso(Color(q[2]), 0.35), false)
		for s: float in [-0.43, 0.43]:
			caixa(Vector3(0.22, 0.035, 4.64), em + Vector3(0, s, 0), lat, false)
		_letreiro(q[1], em + Vector3(0.12, 0, 0), PI * 0.5, 0.50, Color("ffe9c0"))
		for s: float in [-2.05, 2.05]:
			caixa(Vector3(0.40, 2.95, 0.14), Vector3(-40.0, Y_TER + 1.475, float(q[0]) + s), lat, false)
	# entre as duas entradas: cartazes na parede e bancos
	for q in [[-3.4, 1], [2.0, 2], [7.4, 4]]:
		caixa(Vector3(0.06, 1.98, 1.36), Vector3(-39.79, Y_TER + 1.75, q[0]), lat, false)
		_painel("res://assets/fita02/tex/sho_cine_%d.jpg" % int(q[1]), Vector3(-39.75, Y_TER + 1.75, q[0]), PI * 0.5, Vector2(1.24, 1.86), 0.8)
	for z in [-0.7, 4.7]:
		modelo("painted_wooden_bench", Vector3(-39.3, Y_TER, z), PI * 0.5, {"alt": 0.86})
	# porta do elevador de carga
	caixa(Vector3(0.10, 2.35, 1.9), Vector3(-39.80, Y_TER + 1.18, 18.0), pbr("metal_plate", 1.4, Color("b9bfc3"), {"metal": 0.5, "rug": 0.6}), false)
	caixa(Vector3(0.02, 2.30, 0.03), Vector3(-39.74, Y_TER + 1.16, 18.0), liso(Color("23272c"), 0.6), false)
	for r in [[Vector3(0.16, 0.16, 2.14), Vector3(-39.78, Y_TER + 2.42, 18.0)], [Vector3(0.16, 2.42, 0.12), Vector3(-39.78, Y_TER + 1.2, 17.0)], [Vector3(0.16, 2.42, 0.12), Vector3(-39.78, Y_TER + 1.2, 19.0)]]:
		caixa(r[0], r[1], liso(Color("d8a322"), 0.5), false)
	placa("CARGA", Vector3(-39.815, Y_TER + 2.68, 18.0), PI * 0.5, 0.20, Color("23272c"), "Oswald")
	interagir(Vector3(-39.25, Y_TER + AY, 18.0), Vector3(0.6, 0.9, 1.2), "ELEVADOR DE CARGA — DESCER", _elevador_desce)
	for z2 in [-16.0, -9.6, -3.2, 3.2, 9.6, 16.0]:
		cilindro(0.17, 0.05, Vector3(-38.0, 11.66, z2), _m_luz(Color("ffe9c8"), 3.0), false)
		_teto_luz(Vector3(-38.0, 11.6, z2), Color("ffe6c0"), 9.0, 8.6, 56.0)
	_emerg(Vector3(-39.72, Y_TER + 4.6, -4.0), PI * 0.5, 1.2, 13.0)
	_emerg(Vector3(-39.72, Y_TER + 4.6, 10.0), PI * 0.5, 1.2, 13.0)
	zona("f5b", Vector3(-38.0, Y_TER + 3.5, 0.0), Vector3(4.0, 7.0, 40.0), {"piso": "tile", "eco": [0.4, 0.55, 0.08, 0.5], "amb": "amb_shopping", "amb_db": -22.0})


func _elevador_desce() -> void:
	if main.trocando or main.capturando:
		return
	if not main.marcado("energia"):
		main.tocar("trancado", -9.0)
		main.legenda("O elevador de carga está sem energia.", 2.8)
		return
	_levar(Vector3(12.0, Y_SUB + 0.05, 21.0), 0.0, "escada_desce")


func _supermercado() -> void:
	var m_par := pbr("painted_plaster_wall", 3.0, Color("e6e2d2"))
	var h := 5.4
	piso(-55.0, -23.0, -40.0, 7.0, Y_TER, pbr("square_tiles_03", 2.6, Color("dcd6c6"), {"rug": 0.5}), 0.1)
	_parede_y(Vector3(-55, 0, -23), Vector3(-40, 0, -23), Y_TER, 7.2, 0.4, m_par)
	_parede_y(Vector3(-55, 0, -23), Vector3(-55, 0, 7), Y_TER, 7.2, 0.4, m_par)
	_parede_y(Vector3(-55, 0, 7), Vector3(-40, 0, 7), Y_TER, 7.2, 0.3, m_par, [{"em": 13.85, "larg": 1.9, "alt": 2.35}])
	teto(-55.0, -23.0, -40.0, 7.0, Y_TER + h, _mt(pbr("ceiling_interior", 1.2, Color("dedbd0"))), 0.1)
	for r in [[Vector3(14.6, 0.55, 0.02), Vector3(-47.6, Y_TER + 3.7, -22.78)], [Vector3(0.02, 0.55, 29.6), Vector3(-54.78, Y_TER + 3.7, -8.0)]]:
		caixa(r[0], r[1], liso(Color("b23a30"), 0.5), false)
	placa("TUDO O QUE VOCÊ JÁ COMPROU", Vector3(-54.76, Y_TER + 3.7, -8.0), PI * 0.5, 0.34, Color("fbe6c0"), "Oswald")
	# dez gôndolas de dois lados: doze corredores de produto sem rótulo
	var lados := [[] as Array[Transform3D], [] as Array[Transform3D], [] as Array[Transform3D]]
	for i in 10:
		var gz := -21.2 + i * 1.8
		for m in 8:
			var x := -53.4 + m * 1.27
			(lados[(i * 3 + m) % 3] as Array[Transform3D]).append(Transform3D(Basis.IDENTITY, Vector3(x, Y_TER, gz + 0.232)))
			(lados[(i + m * 2 + 1) % 3] as Array[Transform3D]).append(Transform3D(Basis(Vector3.UP, PI), Vector3(x, Y_TER, gz - 0.232)))
		bloqueio(Vector3(10.2, 1.9, 0.94), Vector3(-48.95, Y_TER + 0.95, gz))
		# placa do corredor, pendurada: número e mais nada
		if i < 9:
			caixa(Vector3(0.05, 0.44, 0.96), Vector3(-43.6, Y_TER + 2.95, gz + 0.9), liso(Color("b23a30"), 0.45), false)
			for yw in [PI * 0.5, -PI * 0.5]:
				placa("%d" % (i + 1), Vector3(-43.6 + (0.03 if yw > 0.0 else -0.03), Y_TER + 2.95, gz + 0.9), yw, 0.40, Color("fff3d6"), "Oswald")
			for s: float in [-0.4, 0.4]:
				fio(Vector3(-43.6, Y_TER + h, gz + 0.9 + s), Vector3(-43.6, Y_TER + 3.17, gz + 0.9 + s), 0.0, 0.004, liso(Color("8d9398"), 0.4, 0.6))
	for k in 3:
		espalhar("f02_gondola_m%d" % (k + 1), lados[k], {"colide": ""})
	# caixas
	for z in [-1.0, 2.6]:
		modelo("f02_caixa_mercado", Vector3(-41.65, Y_TER, z), PI, {"colide": "caixa"})
	caixa(Vector3(0.10, 0.30, 0.34), Vector3(-41.38, Y_TER + 2.36, -1.95), liso(Color("101418"), 0.5), false)
	placa("009", Vector3(-41.44, Y_TER + 2.36, -1.95), -PI * 0.5, 0.20, Color("ff7a3a"), "VCR_OSD_MONO_1.001", 2.0)
	interagir(Vector3(-42.35, Y_TER + AY, -1.0), Vector3(0.6, 0.9, 1.3), "CAIXA — CHAMAR PRÓXIMO", _chamar_proximo)
	# carrinhos encaixados e geladeiras na parede
	for k in 7:
		modelo("f02_carrinho", Vector3(-41.2, Y_TER, -21.6 + k * 0.30), PI, {"colide": ""})
	bloqueio(Vector3(0.7, 1.1, 3.0), Vector3(-41.2, Y_TER + 0.55, -20.7))
	modelo("f02_carrinho", Vector3(-43.0, Y_TER, 4.6), 0.7, {"colide": "caixa"})
	for k in 4:
		modelo("arc_vending_soda", Vector3(-54.2, Y_TER, -0.6 + k * 1.5), PI * 0.5, {"alt": 1.9})
	# o panfleto da padaria (pista para o Conjunto)
	caixa(Vector3(0.05, 1.30, 0.05), Vector3(-40.62, Y_TER + 0.65, -6.2), liso(Color("8d9398"), 0.35, 0.6), false)
	cartaz("res://assets/fita02/ui/con_panfleto.jpg", Vector3(-40.68, Y_TER + 1.44, -6.2), -PI * 0.5, 0.46)
	caixa(Vector3(0.02, 0.50, 0.38), Vector3(-40.655, Y_TER + 1.44, -6.2), liso(Color("8d9398"), 0.35, 0.6), false)
	interagir(Vector3(-41.2, Y_TER + AY, -6.2), Vector3(0.6, 0.9, 0.9), "PANFLETO DA PADARIA — LER", _ler_panfleto)
	# luz: fileiras de tubulares
	for lz in [-20.3, -16.7, -13.1, -9.5, -5.9, -1.0, 3.0]:
		for lx in [-51.6, -46.4]:
			_luminaria(Vector3(3.6, 0.06, 0.22), Vector3(lx, Y_TER + h - 0.08, lz), Color("f4f6ea"))
			_teto_luz(Vector3(lx, Y_TER + h - 0.15, lz), Color("f2f4e6"), 6.0, 7.0, 72.0)
		_teto_luz(Vector3(-41.8, Y_TER + h - 0.15, lz), Color("f2f4e6"), 4.0, 7.0, 62.0)
	for z in [-18.0, -8.0, 3.0]:
		_luz_g(Vector3(-46.5, Y_TER + 3.6, z), Color("f2f4e6"), 0.55, 12.0)
	_emerg(Vector3(-54.74, Y_TER + 2.9, 3.4), PI * 0.5, 1.5, 14.0)
	_emerg(Vector3(-47.5, Y_TER + 3.0, 6.8), PI, 1.5, 15.0)
	_emerg(Vector3(-46.0, Y_TER + 3.0, -22.74), 0.0, 1.4, 14.0)
	_emerg(Vector3(-40.22, Y_TER + 3.4, -15.0), -PI * 0.5, 1.3, 14.0)
	zona("f6", Vector3(-47.5, Y_TER + 3.5, -8.0), Vector3(15.0, 7.0, 30.0), {"piso": "tile", "eco": [0.5, 0.55, 0.06, 0.6], "amb": "amb_shopping", "amb_db": -22.0})


func _chamar_proximo() -> void:
	if main.trocando or not main.livre():
		return
	main.tocar("tecla", -7.0, 0.6)
	await main.ler("Caixa — chamar o próximo", "Apertei o botão. O visor piscou e a voz de sempre saiu do alto-falante do caixa:\n\n        “CLIENTE 009. GUICHÊ 3.”\n\nNão tem ninguém nas filas. Não tem fila. Só o shopping vazio e o número que não muda.\n\nApertei de novo. “CLIENTE 009. GUICHÊ 3.” De novo. “CLIENTE 009.”\n\nTá bom. Já entendi. O próximo cliente sou eu.", [], {"papel": "papel_branco"})
	main.anotar("caixa_f6", "Caixa do supermercado: chama sempre o cliente 009.")


func _ler_panfleto() -> void:
	main.tocar("papel", -12.0)
	await main.ler("Panfleto da padaria da Aurora", "Um panfleto amassado num suporte de acrílico:\n\n        PÃO DA AURORA — o pão de todo dia\n        “250 g de farinha, 1 copo de leite, 1 colher de sal,\n        e deixe descansar por 4 horas.”\n\nTodo mundo sabe que pão não descansa 4 horas. Deve ser 40 minutos. Deve ser... sei lá, mãe faz de olho.\n\nAlguma coisa aí tá errada de propósito. Ou alguém escreveu de memória e lembrou errado.", [], {"papel": "papel_pautado"})
	main.pista("f6", "i4")
	main.legenda("Pão da Aurora. Com um erro na receita.", 3.2)


func _barraca5() -> void:
	var m_par := pbr("raw_plank_wall", 2.4, Color("d8bd92"))
	var lat := liso(Color("b8904a"), 0.26, 0.80)
	var h := 5.4
	piso(-55.0, 7.0, -40.0, 23.0, Y_TER, pbr("laminate_floor_02", 2.4, Color("c8a878")), 0.1)
	_parede_y(Vector3(-55, 0, 7), Vector3(-55, 0, 23), Y_TER, 7.2, 0.4, m_par)
	_parede_y(Vector3(-55, 0, 23), Vector3(-40, 0, 23), Y_TER, 7.2, 0.4, m_par)
	teto(-55.0, 7.0, -40.0, 23.0, Y_TER + h, _mt(pbr("raw_plank_wall", 2.4, Color("b8976a"))), 0.1)
	# a vitrine: cinco barracas iguais às da expedição, em cima de grama de plástico
	caixa(Vector3(12.4, 0.16, 4.4), Vector3(-48.4, Y_TER + 0.08, 9.7), liso(Color("6a4a30"), 0.6), true)
	turfa(-54.5, 7.55, -42.3, 11.85, Y_TER + 0.16)
	for k in 5:
		var tx := -53.4 + k * 2.44
		modelo("f02_barraca", Vector3(tx, Y_TER + 0.17, 9.75), 0.0, {"tinta": [Color("ff7a62"), Color("7ab4e6"), Color("ffd25a"), Color("8fd08a"), Color("c79ae0")][k], "colide": ""})
		caixa(Vector3(0.30, 0.20, 0.03), Vector3(tx, Y_TER + 0.32, 11.78), liso(Color("efe6cf"), 0.7), false, Vector3(-0.25, 0, 0))
		placa("KIT %d" % (k + 1), Vector3(tx, Y_TER + 0.325, 11.80), 0.0, 0.10, Color("23272c"), "Oswald")
	bloqueio(Vector3(12.4, 2.2, 4.4), Vector3(-48.4, Y_TER + 1.1, 9.7))
	caixa(Vector3(12.4, 2.9, 0.02), Vector3(-48.4, Y_TER + 1.61, 11.92), _vidro_claro(), false, Vector3.ZERO, "vidro")
	for x in [-54.6, -51.5, -48.4, -45.3, -42.2]:
		caixa(Vector3(0.05, 3.06, 0.07), Vector3(x, Y_TER + 1.53, 11.92), lat, false)
	caixa(Vector3(12.6, 0.72, 0.20), Vector3(-48.4, Y_TER + 3.42, 11.90), liso(Color("4a7a5a"), 0.4), false)
	for s: float in [-0.36, 0.36]:
		caixa(Vector3(12.64, 0.035, 0.24), Vector3(-48.4, Y_TER + 3.42 + s, 11.90), lat, false)
	_letreiro("LEVE O GRUPO INTEIRO", Vector3(-48.4, Y_TER + 3.42, 12.02), 0.0, 0.42, Color("ffe9c0"))
	interagir(Vector3(-47.7, Y_TER + AY, 12.75), Vector3(1.6, 0.9, 0.6), "VITRINE DAS CINCO BARRACAS — OLHAR", _ver_vitrine_cinco)
	# a barraca da Oribela, no fundo da loja, com uma fogueira de mentira
	barraca(Vector3(-51.0, Y_TER, 20.3), PI * 0.5)
	modelo("f02_fogueira", Vector3(-47.6, Y_TER, 19.4), 0.4, {"colide": ""})
	for q in [[-46.7, 18.7, 2.4], [-48.0, 18.2, 0.4], [-46.4, 20.2, 1.4]]:
		modelo("folding_wooden_stool", Vector3(q[0], Y_TER, q[1]), q[2], {"alt": 0.44, "colide": ""})
	# mostruário: mochilas, casacos, lampiões, cordas
	modelo("f02_arara_2", Vector3(-48.4, Y_TER, 22.45), 0.0, {"colide": "caixa"})
	for k in 3:
		modelo("painted_wooden_shelves", Vector3(-54.5, Y_TER, 13.4 + k * 1.25), PI * 0.5, {"alt": 1.9})
		modelo(["wooden_lantern_01", "f02_lampiao", "f02_corda"][k], Vector3(-54.60, Y_TER + 1.248, 13.4 + k * 1.25), 0.6, {"alt": [0.34, 0.34, 0.12][k], "colide": ""})      # a prateleira
		modelo(["f02_corda", "wooden_lantern_01", "f02_caneca"][k], Vector3(-54.52, Y_TER + 0.009, 13.4 + k * 1.25), 1.6, {"alt": [0.16, 0.34, 0.16][k], "colide": ""})      # e o fundo do casco
	modelo("f02_comoda", Vector3(-41.2, Y_TER, 20.9), -PI * 0.5, {"colide": "caixa"})
	modelo("CashRegister_01", Vector3(-41.2, Y_TER + 0.88, 20.7), -PI * 0.5, {"alt": 0.36, "colide": ""})
	modelo("vintage_suitcase", Vector3(-43.6, Y_TER, 22.3), 0.0, {"alt": 0.5, "colide": ""})
	modelo("f02_bicicleta", Vector3(-45.6, Y_TER, 22.2), 0.0, {"colide": "caixa"})
	for q in [[-52.0, 14.2], [-46.0, 14.2], [-46.0, 20.0]]:
		cilindro(0.20, 0.06, Vector3(q[0], Y_TER + h - 0.05, q[1]), _m_luz(Color("ffd9a0"), 3.0), false)
		_teto_luz(Vector3(q[0], Y_TER + h - 0.12, q[1]), Color("ffd8a4"), 8.0, 7.2, 64.0)
	for x in [-52.0, -48.4, -44.8]:
		_teto_luz(Vector3(x, Y_TER + 4.6, 10.4), Color("ffe6c0"), 6.0, 5.6, 58.0)
	for x in [-51.0, -44.0]:
		_luz_g(Vector3(x, Y_TER + 3.2, 16.5), Color("ffdcaa"), 0.60, 11.0)
	_emerg(Vector3(-44.0, Y_TER + 3.0, 22.74), PI, 1.5, 15.0)
	_emerg(Vector3(-54.74, Y_TER + 3.1, 18.0), PI * 0.5, 1.3, 13.0)
	zona("f7", Vector3(-47.5, Y_TER + 3.5, 15.0), Vector3(15.0, 7.0, 16.0), {"piso": "wood", "eco": [0.35, 0.7, 0.03, 0.45], "amb": "amb_shopping", "amb_db": -23.0})


## Tenda A-frame simples (duas águas + fundo).
func _ver_vitrine_cinco() -> void:
	main.tocar("papel", -12.0)
	await main.ler("Vitrine das cinco barracas", "Cinco barracas de camping montadas na vitrine, uma de cada cor, todas iguais.\n\nIguais às da expedição. À minha também.\n\nO cartaz de preço diz: “KIT EXPEDIÇÃO — 5 UNIDADES — PARA GRUPOS DE CINCO”.\n\nNós éramos cinco. A vitrine tá inteira. A minha barraca não.", [], {"papel": "papel_branco"})
	main.anotar("vitrine_f7", "Barraca 5: vitrine com cinco barracas, kit para grupos de cinco. A expedição era de cinco.")


func _farmacia() -> void:
	var m_par := pbr("painted_plaster_wall", 2.8, Color("eef1ea"))
	var vd := liso(Color("3f9a70"), 0.42)
	var aco := liso(Color("b9bec2"), 0.28, 0.65)
	var h := 4.8
	piso(28.0, -23.0, 55.0, -9.0, Y_TER, pbr("square_tiles", 1.6, Color("d9ddd2"), {"rug": 0.42, "so_relevo": true}), 0.1)
	_parede_y(Vector3(28, 0, -23), Vector3(55, 0, -23), Y_TER, 7.2, 0.4, m_par)
	_parede_y(Vector3(55, 0, -23), Vector3(55, 0, -9), Y_TER, 7.2, 0.4, m_par)
	_parede_y(Vector3(28, 0, -9), Vector3(55, 0, -9), Y_TER, 7.2, 0.3, m_par, [{"em": 16.0, "larg": 2.6, "alt": 2.35}])
	teto(28.0, -23.0, 55.0, -9.0, Y_TER + h, _mt(pbr("ceiling_interior", 1.2, Color("eceee8"))), 0.1)
	for r in [[Vector3(26.6, 0.34, 0.02), Vector3(41.5, Y_TER + 2.55, -22.78)], [Vector3(0.02, 0.34, 13.6), Vector3(54.78, Y_TER + 2.55, -16.0)], [Vector3(26.6, 0.34, 0.02), Vector3(41.5, Y_TER + 2.75, -9.16)]]:
		caixa(r[0], r[1], vd, false)
	# prateleiras: ilhas de dois lados e a parede atrás do balcão
	var a: Array[Transform3D] = []
	var b: Array[Transform3D] = []
	for q in [[32.2, -17.3, 5], [47.0, -17.3, 3], [32.2, -12.5, 6], [47.4, -12.5, 3]]:
		for m in int(q[2]):
			var x := float(q[0]) + m * 1.27
			(a if m % 2 == 0 else b).append(Transform3D(Basis.IDENTITY, Vector3(x, Y_TER, float(q[1]) + 0.232)))
			(b if m % 2 == 0 else a).append(Transform3D(Basis(Vector3.UP, PI), Vector3(x, Y_TER, float(q[1]) - 0.232)))
		bloqueio(Vector3(int(q[2]) * 1.27, 1.9, 0.94), Vector3(float(q[0]) + (int(q[2]) - 1) * 0.635, Y_TER + 0.95, float(q[1])))
	for m in 9:
		(a if m % 2 else b).append(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(54.55, Y_TER, -21.4 + m * 1.27)))
	for m in 6:
		(b if m % 2 else a).append(Transform3D(Basis.IDENTITY, Vector3(29.6 + m * 1.27, Y_TER, -22.55)))
	bloqueio(Vector3(7.7, 1.9, 0.5), Vector3(32.8, Y_TER + 0.95, -22.55))
	espalhar("f02_gondola_f1", a, {"colide": ""})
	espalhar("f02_gondola_f2", b, {"colide": ""})
	# balcão de atendimento
	caixa(Vector3(0.62, 1.0, 8.4), Vector3(52.3, Y_TER + 0.5, -16.4), liso(Color("f1f3ec"), 0.4), true)
	caixa(Vector3(0.02, 0.22, 8.4), Vector3(51.98, Y_TER + 0.72, -16.4), vd, false)
	caixa(Vector3(0.74, 0.04, 8.5), Vector3(52.3, Y_TER + 1.02, -16.4), aco, false)
	modelo("CashRegister_01", Vector3(52.3, Y_TER + 1.04, -14.6), -PI * 0.5, {"alt": 0.36, "colide": ""})
	modelo("mrf_lab_analytical_balance", Vector3(52.3, Y_TER + 1.04, -17.6), -PI * 0.5, {"alt": 0.40, "colide": ""})
	for r in [Vector3(0.06, 1.0, 0.32), Vector3(0.06, 0.32, 1.0)]:
		caixa(r, Vector3(54.72, Y_TER + 3.5, -16.4), _m_luz(Color("4ae07a"), 2.4), false)
	modelo("ash_medicine_cabinet", Vector3(54.7, Y_TER + 2.9, -11.0), -PI * 0.5, {"alt": 0.7, "colide": ""})
	# bancada de manipulação
	caixa(Vector3(5.6, 0.90, 0.78), Vector3(42.0, Y_TER + 0.45, -22.36), liso(Color("dfe4de"), 0.4), true)
	for i in 5:
		caixa(Vector3(1.04, 0.70, 0.012), Vector3(39.8 + i * 1.1, Y_TER + 0.47, -21.965), liso(Color("cfd6cf"), 0.4), false)
		caixa(Vector3(0.30, 0.016, 0.03), Vector3(39.8 + i * 1.1, Y_TER + 0.74, -21.95), aco, false)
	caixa(Vector3(5.7, 0.045, 0.86), Vector3(42.0, Y_TER + 0.92, -22.34), aco, false)
	modelo("mrf_lab_chem_shelf", Vector3(45.6, Y_TER, -22.5), 0.0, {"alt": 2.0})
	modelo("lab_glassware_shelf", Vector3(38.3, Y_TER, -22.5), 0.0, {"alt": 2.1})
	modelo("mrf_lab_glassware_set", Vector3(43.9, Y_TER + 0.945, -22.4), 0.3, {"alt": 0.46, "colide": ""})
	modelo("mrf_lab_test_tube_rack", Vector3(42.9, Y_TER + 0.945, -22.2), 0.0, {"alt": 0.20, "colide": ""})
	modelo("mrf_lab_microscope", Vector3(44.5, Y_TER + 0.945, -22.3), -0.5, {"alt": 0.40, "colide": ""})
	for k in 3:
		var em := Vector3(41.0 + k * 0.42, Y_TER + 0.945, -22.25)
		cilindro(0.082, 0.26, em + Vector3(0, 0.13, 0), vidro([Color(0.78, 0.86, 0.94, 0.62), Color(0.80, 0.92, 0.94, 0.50), Color(0.94, 0.86, 0.62, 0.62)][k]), false)
		cilindro(0.082, 0.07, em + Vector3(0, 0.29, 0), vidro(Color(0.8, 0.9, 0.9, 0.5)), false, Vector3.ZERO, 0.036)
		cilindro(0.036, 0.055, em + Vector3(0, 0.345, 0), liso(Color("23272c"), 0.4), false)
		caixa(Vector3(0.12, 0.11, 0.006), em + Vector3(0, 0.13, 0.082), liso(Color("f6f2e4"), 0.8), false)
		placa(["ÁCIDO", "ÁGUA", "ÁLCOOL"][k], em + Vector3(0, 0.13, 0.087), 0.0, 0.042, Color("23272c"), "SpecialElite-Regular")
	caixa(Vector3(3.5, 1.20, 0.03), Vector3(42.0, Y_TER + 1.86, -22.77), liso(Color("f6f5ee"), 0.35), false)
	caixa(Vector3(3.58, 1.28, 0.02), Vector3(42.0, Y_TER + 1.86, -22.78), aco, false)
	placa("BANCADA 3 — REGRAS DA MISTURA\n1. O ácido vai por último, sempre.\n2. A água nunca depois do álcool.\n3. Não misture nada no frasco de origem.", Vector3(42.0, Y_TER + 1.86, -22.75), 0.0, 0.16, Color("26323a"), "PatrickHand")
	interagir(Vector3(42.0, Y_TER + AY, -21.35), Vector3(1.8, 0.9, 0.6), "BANCADA DE MANIPULAÇÃO — MISTURAR", _misturar_solvente)
	for lx in [31.5, 37.0, 42.5, 48.0, 53.0]:
		for lz in [-20.0, -14.8, -10.6]:
			_luminaria(Vector3(1.16, 0.03, 0.56), Vector3(lx, Y_TER + h - 0.05, lz), Color("f2faf2"), 0.0, 2.2)
			_teto_luz(Vector3(lx, Y_TER + h - 0.12, lz), Color("eef7ee"), 4.4, 6.2, 70.0)
	for x in [34.5, 41.5, 49.0]:
		_luz_g(Vector3(x, Y_TER + 3.2, -15.5), Color("eef8f0"), 0.60, 11.0)
	_emerg(Vector3(48.6, Y_TER + 3.4, -22.74), 0.0, 1.5, 15.0)
	_emerg(Vector3(33.0, Y_TER + 3.4, -22.74), 0.0, 1.4, 14.0)
	_emerg(Vector3(40.0, Y_TER + 3.3, -9.2), PI, 1.4, 14.0)
	zona("f8", Vector3(42.0, Y_TER + 3.5, -16.0), Vector3(27.0, 7.0, 14.0), {"piso": "tile", "eco": [0.35, 0.68, 0.06, 0.45], "amb": "amb_shopping", "amb_db": -23.0})


func _misturar_solvente() -> void:
	if main.trocando or main.capturando or not main.livre():
		return
	if main.marcado("f8_mistura"):
		main.legenda("O solvente já está pronto. Frasco guardado na mochila.", 3.0)
		return
	var ops := ["Álcool, água, ácido", "Água, álcool, ácido", "Ácido, álcool, água", "Ácido, água, álcool", "Água, ácido, álcool", "Álcool, ácido, água"]
	var op: int = await main.escolher("Bancada de manipulação", ops, {"texto": "Na parede, as regras da bancada 3:\n1. O ácido vai por último, sempre.\n2. A água nunca depois do álcool.\n3. Não misture nada no frasco de origem.\n\nEm que ordem eu ponho?"})
	if op < 0:
		return
	if op == 1:
		main.marcar("f8_mistura")
		main.tocar("acerto", -7.0)
		await main.ler("Solvente pronto", "Água primeiro. Depois o álcool, devagar. O ácido por último, e o frasco esquentou um pouquinho na minha mão.\n\nSaiu um líquido transparente que cheira a posto de gasolina e a remédio.\n\nTira tinta de crachá, cola de etiqueta e esmalte de unha. Não beber. Anotado.", [], {"papel": "papel_branco"})
		_soltar_solvente()
		_atualizar_objetivo()
	else:
		main.tocar("erro", -8.0)
		main.legenda(["Espirrou. Ácido não vai antes de ninguém, Oribela.", "Espuma branca e um cheiro que queima o nariz. A água tinha que ter ido antes do álcool."][0 if not ops[op].ends_with("ácido") else 1], 3.8)


func _soltar_solvente() -> void:
	if main.feito("solvente") or (_solvente_area != null and is_instance_valid(_solvente_area)):
		return
	var v := modelo("f02_solvente", Vector3(40.35, Y_TER + 0.945, -22.1), 0.3, {"colide": ""})
	_solvente_area = pegar("solvente", Vector3(40.4, Y_TER + 1.22, -21.7), Vector3(0.6, 0.5, 0.7), v, _pegou_solvente)


func _pegou_solvente() -> void:
	main.falas([["Solvente da minha receita. Cheira a posto de gasolina.", 2.6], ["Tira tinta de qualquer coisa. Qualquer coisa.", 2.4]])
	_atualizar_objetivo()


func _eletronicos() -> void:
	var m_par := pbr("painted_plaster_wall", 2.8, Color("cdd2da"))
	var esc := liso(Color("23272c"), 0.4)
	var h := 5.2
	piso(28.0, -9.0, 55.0, 9.0, Y_TER, _carpete("sho2_carpete_3.jpg", 2.6), 0.1)
	_parede_y(Vector3(55, 0, -9), Vector3(55, 0, 9), Y_TER, 7.2, 0.4, m_par)
	_parede_y(Vector3(28, 0, 9), Vector3(55, 0, 9), Y_TER, 7.2, 0.3, m_par)
	teto(28.0, -9.0, 55.0, 9.0, Y_TER + h, _mt(liso(Color("2c3036"), 0.8)), 0.1)
	# parede de quarenta TVs, em estante preta
	caixa(Vector3(0.10, 4.3, 8.2), Vector3(54.76, Y_TER + 2.25, 0.0), esc, false)
	var cx: Array[Transform3D] = []
	var tl := []
	for l in 5:
		caixa(Vector3(0.72, 0.035, 8.2), Vector3(54.44, Y_TER + 0.40 + l * 0.80, 0.0), esc, false)
		for c in 8:
			var em := Vector3(54.42, Y_TER + 0.42 + l * 0.80, (c - 3.5) * 0.98)
			cx.append(Transform3D(Basis(Vector3.UP, -PI * 0.5).scaled(Vector3.ONE * 1.38), em))
			var tela_em := em + Vector3(-0.2245 * 1.38 - 0.006, 0.272 * 1.38, 0)
			if l == 3 and c == 3:
				_tv27_montar(tela_em)
				continue
			var k := (l * 8 + c * 5 + (l * c) % 3) % 11
			tl.append([Transform3D(Basis(Vector3.UP, -PI * 0.5), tela_em), 2 if k < 6 else (0 if k < 8 else (1 if k == 8 else 3)), 0.0 if k < 4 else float(l + c * 0.5)])
	bloqueio(Vector3(0.8, 4.4, 8.3), Vector3(54.5, Y_TER + 2.2, 0.0))
	espalhar("f02_crt", cx, {"colide": ""})
	_telas(tl, Vector2(0.506, 0.381) * 1.37, 1.7)
	interagir(Vector3(54.0, Y_TER + AY + 0.55, -0.7), Vector3(0.7, 1.3, 1.5), "TELEVISÃO 27 — OLHAR", _ver_tv27)
	# balcão com o laptop (na TV, alguém digita nele)
	caixa(Vector3(0.80, 0.94, 3.6), Vector3(45.4, Y_TER + 0.47, 1.7), liso(Color("e7e5dc"), 0.35), true)
	caixa(Vector3(0.90, 0.04, 3.7), Vector3(45.4, Y_TER + 0.96, 1.7), esc, false)
	caixa(Vector3(0.012, 0.30, 3.6), Vector3(44.99, Y_TER + 0.60, 1.7), liso(Color("33406e"), 0.4), false)
	modelo("classic_laptop", Vector3(45.52, Y_TER + 0.98, 0.75), PI, {"alt": 0.34, "colide": ""})
	modelo("CashRegister_01", Vector3(45.4, Y_TER + 0.98, 2.7), -PI * 0.5, {"alt": 0.36, "colide": ""})
	# mesas de demonstração: rádios, toca-fitas, telefones
	for q in [[33.4, -5.6], [38.2, -5.6], [43.0, -5.6], [33.4, 5.8], [38.2, 5.8]]:
		caixa(Vector3(2.6, 0.05, 1.0), Vector3(q[0], Y_TER + 0.84, q[1]), liso(Color("efece2"), 0.35), true)
		for sx: float in [-1.15, 1.15]:
			caixa(Vector3(0.06, 0.82, 0.86), Vector3(float(q[0]) + sx, Y_TER + 0.41, q[1]), esc, false)
		var i0 := int(absf(q[0] * 3.0 + q[1]))
		for i in 4:
			modelo(["ash_pocket_radio", "arc_prize_boombox", "television_02", "classic_laptop"][(i0 + i) % 4], Vector3(float(q[0]) - 0.95 + i * 0.64, Y_TER + 0.865, float(q[1]) + (0.08 if i % 2 else -0.08)), sin(i * 2.0 + i0) * 0.4, {"alt": [0.26, 0.40, 0.40, 0.34][(i0 + i) % 4], "colide": ""})
	for z in [-8.5, 8.5]:
		for k in 4:
			modelo("painted_wooden_shelves", Vector3(31.0 + k * 2.1, Y_TER, z), 0.0 if z < 0.0 else PI, {"alt": 1.9, "tinta": Color("5a6270")})
			for y in 2:
				modelo(["f02_crt", "arc_prize_boombox", "ash_pocket_radio", "crt_tv"][(k + y * 2) % 4], Vector3(31.0 + k * 2.1, Y_TER + 0.52 + y * 0.74, z), (0.0 if z < 0.0 else PI) + 0.2 * sin(k * 3.0), {"alt": 0.42, "colide": ""})
	var gb: Array[Transform3D] = []
	for k in 8:
		if k < 1 or k > 4:                            # a porta que vem da farmácia fica no meio
			gb.append(Transform3D(Basis.IDENTITY, Vector3(40.2 + k * 1.27, Y_TER, -8.55)))
		gb.append(Transform3D(Basis(Vector3.UP, PI), Vector3(40.2 + k * 1.27, Y_TER, 8.60)))
	espalhar("f02_gondola_b", gb, {"colide": "caixa"})
	for q in [[44.6, 8.83, PI, "sho_fundo_2"], [44.6, -8.83, 0.0, "sho_fundo_4"]]:
		_painel("res://assets/fita02/tex/%s.jpg" % q[3], Vector3(q[0], Y_TER + 3.1, q[1]), q[2], Vector2(2.95, 1.9), 0.6)
	# vitrine de filmadoras: seis, todas ligadas, todas viradas para a porta
	var vb := Vector3(37.0, Y_TER, -1.9)
	caixa(Vector3(0.78, 0.84, 3.4), vb + Vector3(0, 0.42, 0), liso(Color("e7e5dc"), 0.35), true)
	caixa(Vector3(0.80, 0.10, 3.42), vb + Vector3(0, 0.05, 0), esc, false)
	caixa(Vector3(0.012, 0.26, 3.4), vb + Vector3(-0.397, 0.52, 0), liso(Color("a83a5a"), 0.4), false)
	caixa(Vector3(0.78, 0.62, 3.4), vb + Vector3(0, 1.16, 0), vidro(Color(0.85, 0.93, 1.0, 0.09)), false, Vector3.ZERO, "vidro")
	caixa(Vector3(0.80, 0.02, 3.42), vb + Vector3(0, 1.48, 0), liso(Color("c8ccd0"), 0.3, 0.6), false)
	bloqueio(Vector3(0.80, 1.5, 3.42), vb + Vector3(0, 0.75, 0))
	for i in 6:
		var pc_ := vb + Vector3(0.02, 0.845, -1.36 + i * 0.545)
		caixa(Vector3(0.44, 0.03, 0.40), pc_ + Vector3(0, 0.015, 0), liso(Color("30364a"), 0.7), false)
		modelo("camcorder" if i % 3 != 1 else "vintage_video_camera", pc_ + Vector3(0, 0.03, 0), -PI * 0.5, {"alt": 0.20 if i % 3 != 1 else 0.27, "colide": ""})
		esfera(Vector3.ONE * 0.007, pc_ + Vector3(-0.16, 0.17, 0.06), _m_luz(Color("ff2a1a"), 7.0), false)
	var lv := luz(vb + Vector3(0, 1.40, 0), Color("dce6ff"), 0.8, 2.2)
	lv.visible = false
	_lg.append(lv)
	_painel("res://assets/fita02/tex/sho2_cameras.jpg", Vector3(37.0, Y_TER + 3.2, 8.82), PI, Vector2(4.6, 1.64), 0.7)
	interagir(vb + Vector3(-0.75, AY + 0.1, 0), Vector3(0.7, 1.0, 3.0), "FILMADORAS — OLHAR", func() -> void:
		main.falas([["Todas ligadas. Todas apontadas pra porta.", 2.6], ["Então tem seis fitas minhas começando agora.", 2.8]])
		main.anotar("filmadoras", "Loja de eletrônicos: seis filmadoras na vitrine, ligadas, gravando quem entra. Seis fitas minhas."))
	# sala de demonstração: duas poltronas viradas para as quarenta telas
	caixa(Vector3(3.2, 0.016, 3.4), Vector3(49.6, Y_TER + 0.012, 0.0), pbr("terry_cloth", 1.2, Color("33406e")), false)
	for z in [-1.0, 1.0]:
		modelo("armchair", Vector3(49.0, Y_TER + 0.02, z * 1.35), PI * 0.5 + z * 0.12, {"alt": 1.0})
	for lx in [32.0, 37.5, 43.0, 49.0]:
		for lz in [-5.4, 0.0, 5.4]:
			cilindro(0.15, 0.05, Vector3(lx, Y_TER + h - 0.04, lz), _m_luz(Color("dfeaff"), 2.6), false)
			_teto_luz(Vector3(lx, Y_TER + h - 0.10, lz), Color("dce6ff"), 5.0, 6.4, 56.0)
	var brilho := luz(Vector3(53.0, Y_TER + 2.3, 0.0), Color("9fb8ff"), 1.7, 7.5)
	brilho.visible = false
	_lg.append(brilho)
	for x in [33.0, 41.0, 48.0]:
		_luz_g(Vector3(x, Y_TER + 3.0, 0.0), Color("e4e8f6"), 1.05, 12.0)
	_emerg(Vector3(41.0, Y_TER + 3.4, 8.78), PI, 1.5, 15.0)
	_emerg(Vector3(50.0, Y_TER + 3.4, -8.78), 0.0, 1.4, 14.0)
	zona("f16", Vector3(42.0, Y_TER + 3.5, 0.0), Vector3(27.0, 7.0, 18.0), {"piso": "carpet", "eco": [0.3, 0.7, 0.04, 0.45], "amb": "amb_shopping", "amb_db": -24.0})


## Muitas telas num lote só. lista = [transform, programa, semente]
func _telas(lista: Array, tam: Vector2, forca := 1.5, atlas := "") -> void:
	var q := QuadMesh.new()
	q.size = tam
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = lista.size()
	for i in lista.size():
		mm.set_instance_transform(i, lista[i][0])
		mm.set_instance_custom_data(i, Color(float(lista[i][1]), float(lista[i][2]), 0, 0))
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/sinal.gdshader")
	m.set_shader_parameter("forca", forca)
	if atlas != "" and ResourceLoader.exists(atlas):
		m.set_shader_parameter("quadros", load(atlas))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_mat_tela.append(m)


# ------------------------------------------------------------------ a TV 27: esta loja, com atraso, vista por trás dela
const CAMADA_TV := 1 << 19
var _tv_vp: SubViewport
var _tv_ela: Node3D
var _tv_hist: Array = []
var _tv_quadro := 0.0


func _tv27_montar(em: Vector3) -> void:
	_tv_vp = SubViewport.new()
	_tv_vp.size = Vector2i(480, 360)
	_tv_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_tv_vp)
	var cam := Camera3D.new()
	cam.fov = 46.0
	cam.cull_mask = 0xFFFFF
	_tv_vp.add_child(cam)
	cam.look_at_from_position(Vector3(44.1, Y_TER + 1.72, 1.55), Vector3(52.0, Y_TER + 0.86, -0.1))
	var env := Environment.new()                  # clareia e não paga o SDFGI de novo
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("05070a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b9c8e0")
	env.ambient_light_energy = 1.05
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.35
	cam.environment = env
	var mt := tela(_tv_vp.get_texture(), em, -PI * 0.5, Vector2(0.506, 0.381) * 1.37)
	_nos_on.append(mt)
	_tv_ela = _pessoa("cri_oribela", Vector3(52.0, Y_TER - 20.0, 0.0), PI * 0.5)
	var ap := _tv_ela.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null and ap.has_animation("filma"):
		ap.get_animation("filma").loop_mode = Animation.LOOP_LINEAR
		ap.play("filma")
	var so_na_tv: Array[Node] = [_tv_ela]
	if ResourceLoader.exists("res://assets/fita02/mod/f02_mao_crianca.glb"):
		_tv_mao = modelo("f02_mao_crianca", Vector3(45.54, Y_TER + 1.02, 0.60), PI * 0.5, {"colide": "", "bruto": true})
		so_na_tv.append(_tv_mao)
	for n: Node in so_na_tv:
		for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
			g.layers = CAMADA_TV
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _tv27_passo(delta: float) -> void:
	if _tv_vp == null:
		return
	var j: Node3D = main.player
	var perto: bool = main.marcado("energia") and j.global_position.y < Y_2 - 1.0 and j.global_position.y > Y_TER - 0.5 and j.global_position.x > 26.0 and absf(j.global_position.z) < 9.5
	if not perto:
		_tv_hist.clear()
		return
	var cam := j.get("camera") as Camera3D
	if cam != null and cam.cull_mask & CAMADA_TV:
		cam.cull_mask &= ~CAMADA_TV
	_tv_hist.append([_t, j.global_position, j.rotation.y])
	while _tv_hist.size() > 2 and float(_tv_hist[1][0]) < _t - 2.2:
		_tv_hist.pop_front()
	_tv_ela.global_position = (_tv_hist[0][1] as Vector3) - Vector3(0, 0.02, 0)
	_tv_ela.rotation.y = float(_tv_hist[0][2]) + PI
	if _tv_mao != null and is_instance_valid(_tv_mao):
		var bate := maxf(0.0, sin(_t * 5.3)) * (1.0 if fmod(_t, 3.4) < 2.3 else 0.0)
		_tv_mao.position = Vector3(45.54, Y_TER + 1.012 + 0.016 * (1.0 - bate), 0.60 + 0.05 * sin(floorf(_t * 0.85) * 2.1))
	_tv_quadro -= delta
	if _tv_quadro <= 0.0:
		_tv_quadro = 0.10
		_tv_vp.render_target_update_mode = SubViewport.UPDATE_ONCE


func _ver_tv27() -> void:
	main.tocar("tecla", -10.0)
	if not main.marcado("energia"):
		main.legenda("Quarenta televisões apagadas. Eu apareço em todas.", 3.0)
		return
	await main.ler("Televisão 27", "A TV 27 não está passando propaganda. Está passando ESTA loja, agora, com uns segundos de atraso.\n\nDá para me ver de costas, parada aqui na frente dela. E atrás de mim, no balcão, tem uma mão em cima do teclado do laptop.\n\nA mão é de criança. Pequenininha. Aperta uma letra, espera, aperta outra. Como quem escreve devagar, olhando o teclado.\n\nEu me viro. O balcão está vazio. Na TV, a mão continua digitando.", [ImageTexture.create_from_image(_tv_vp.get_texture().get_image())] if DisplayServer.get_name() != "headless" else [], {"papel": "papel_branco"})
	main.anotar("tv_f16", "TV 27 dos eletrônicos: mostra a loja com atraso. Uma mão de criança digita no laptop do balcão, que está vazio.")


## Documento em quad com tom controlado (para não estourar no claro).
func _doc(caminho: String, em: Vector3, yaw: float, alt: float, tom := 0.62) -> MeshInstance3D:
	var t: Texture2D = load(caminho)
	var q := QuadMesh.new()
	q.size = Vector2(alt * t.get_width() / t.get_height(), alt)
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	m.albedo_color = Color(tom, tom, tom * 0.97)
	m.roughness = 0.95
	return malha(q, Transform3D(Basis(Vector3.UP, yaw), em), m)


func _loja_fechada() -> void:
	# a loja que nunca abriu: obra parada e os manequins virados para a rua
	var m_par := pbr("worn_cracked_plaster", 3.0, Color("cfc8b8"))
	_parede_y(Vector3(55, 0, 23), Vector3(28, 0, 23), Y_TER, 7.2, 0.4, m_par)
	_parede_y(Vector3(55, 0, 9), Vector3(55, 0, 23), Y_TER, 7.2, 0.4, m_par)
	piso(28.0, 9.0, 55.0, 23.0, Y_TER, pbr("concrete_floor_worn_001", 2.8, Color("c4bfb2")), 0.1)
	teto(28.0, 9.0, 55.0, 23.0, Y_TER + 5.0, _mt(pbr("concrete_panels", 3.0, Color("a9a79f"))), 0.1)
	for k in 7:
		modelo(["f02_uni_atendente", "f02_maneq_2", "f02_uni_professora", "f02_maneq_4", "f02_uni_rasurado", "f02_maneq_1", "f02_uni_salvavidas"][k], Vector3(30.6 + absf(k - 3) * 0.35, Y_TER, 11.9 + k * 0.88), -PI * 0.5, {"colide": ""})
	var cx: Array[Transform3D] = []
	for k in 14:
		cx.append(Transform3D(Basis(Vector3.UP, sin(k * 3.0) * 0.2), Vector3(35.0 + (k % 5) * 0.66, Y_TER + (k / 5) * 0.445, 20.6)))
	espalhar("f02_caixa_tur", cx, {})
	modelo("ladder_leaning", Vector3(36.0, Y_TER, 9.6), PI, {"alt": 3.6, "colide": ""})
	modelo("sawhorse_barriers", Vector3(37.0, Y_TER, 14.5), 0.6, {"alt": 1.1, "colide": ""})
	_teto_luz(Vector3(33.0, Y_TER + 4.8, 14.6), Color("ffe0b0"), 5.0, 6.5, 60.0)
	_emerg(Vector3(34.0, Y_TER + 3.6, 22.76), PI, 1.2, 13.0)


func _loja_rolante() -> void:
	# o par do lado norte
	_rolantes.append(Fita02Rolante.new().montar(self, Vector3(6.0, Y_TER, -8.6), Vector3(6.0, Y_2, -20.0), {"pode": _pode_rolante}))
	_rolantes.append(Fita02Rolante.new().montar(self, Vector3(8.1, Y_TER, -8.6), Vector3(8.1, Y_2, -20.0), {"sentido": -1, "pode": _pode_rolante}))


# ================================================================= 2º PISO
func _piso2() -> void:
	var m_laje := pbr("concrete_floor_02", 3.2, Color("b4b0a6"))
	var m_terr := pbr("terrazzo_tiles", 2.8, Color("e0d5bd"), {"rug": 0.42})
	var creme := pbr("painted_plaster_wall", 3.0, Color("ece1c9"))
	var casca := pbr("painted_plaster_wall", 3.2, Color("ddd2ba"))
	var e := 0.3
	piso(-55.0, -23.0, -36.0, 23.0, Y_2, m_laje, e)
	piso(28.0, -23.0, 55.0, 23.0, Y_2, m_laje, e)
	piso(-36.0, -23.0, 28.0, -20.0, Y_2, m_laje, e)
	piso(-36.0, 20.0, 28.0, 23.0, Y_2, m_laje, e)
	for r in [[-40.0, -23.0, -36.0, 23.0], [-36.0, -23.0, 28.0, -20.0], [-36.0, 20.0, 28.0, 23.0], [28.0, -23.0, 32.0, 23.0]]:
		piso(r[0], r[1], r[2], r[3], Y_2 + 0.02, m_terr, 0.02)
	piso(-55.0, -11.0, -40.0, 0.0, Y_2 + 0.02, _carpete("sho2_carpete_2.jpg", 2.4), 0.02)
	piso(-55.0, -23.0, -40.0, -11.0, Y_2 + 0.02, pbr("rubber_tiles", 1.4, Color("8a9094")), 0.02)
	piso(-55.0, 0.0, -40.0, 23.0, Y_2 + 0.02, pbr("herringbone_parquet", 2.4, Color("d8bd92"), {"rug": 0.5}), 0.02)
	piso(32.0, -23.0, 55.0, 23.0, Y_2 + 0.02, _carpete("sho2_carpete_1.jpg", 2.8, Color(0.72, 0.68, 0.66)), 0.02)
	# casca externa, com as oito lojas embutidas ao norte e ao sul
	var vn := []
	var vs := []
	for x in [-26.0, -14.0, 1.0, 16.0]:
		vn.append({"em": x + 55.0, "larg": 5.2, "alt": 3.0})
	for x in [16.0, 2.0, -14.0, -26.0]:
		vs.append({"em": 55.0 - x, "larg": 5.2, "alt": 3.0})
	_parede_y(Vector3(-55, 0, -23), Vector3(55, 0, -23), Y_2, 5.7, 0.4, casca, vn)
	_parede_y(Vector3(55, 0, 23), Vector3(-55, 0, 23), Y_2, 5.7, 0.4, casca, vs)
	_parede_y(Vector3(-55, 0, -23), Vector3(-55, 0, 23), Y_2, 5.7, 0.4, casca)
	_parede_y(Vector3(55, 0, -23), Vector3(55, 0, 23), Y_2, 5.7, 0.4, casca)
	_parede_y(Vector3(-40, 0, -23), Vector3(-40, 0, 23), Y_2, 5.7, 0.3, creme, [{"em": 17.5, "larg": 1.8, "alt": 2.4}, {"em": 34.5, "larg": 2.4, "alt": 2.4}])
	_parede_y(Vector3(-55, 0, -11), Vector3(-40, 0, -11), Y_2, 5.7, 0.3, creme, [{"em": 9.0, "larg": 1.6, "alt": 2.35}])
	_parede_y(Vector3(-55, 0, 0), Vector3(-40, 0, 0), Y_2, 5.7, 0.3, creme)
	_parede_y(Vector3(32, 0, -23), Vector3(32, 0, 23), Y_2, 5.7, 0.3, creme, [{"em": 7.0, "larg": 2.2, "alt": 2.35}])
	_porta(Vector3(32, Y_2, -16), "z", 2.2, {"nome": "PORTA", "alt": 2.35, "tranca": "placa_nome", "lisa": true, "mat": liso(Color("8a4a3c"), 0.4, 0.1),
		"aviso": "Trancada. No vidro: “FECHADA PARA BALANÇO”. O trinco é do tamanho de uma plaquinha de nome.", "abre": 1})
	# nomes nas portas
	for q in [[-39.82, -5.5, PI * 0.5, 2.6, "RECURSOS HUMANOS", "5f7f86", 0.24], [-39.82, 11.5, PI * 0.5, 4.2, "UNIFORMES", "4a6f92", 0.44], [31.82, -16.0, -PI * 0.5, 5.6, "CASA & VOCÊ", "8a4a3c", 0.50]]:
		var em := Vector3(q[0], Y_2 + 2.88, q[1])
		var s := 1.0 if float(q[2]) > 0.0 else -1.0
		caixa(Vector3(0.16, 0.66, q[3]), em, liso(Color(q[5]), 0.35), false)
		for y: float in [-0.33, 0.33]:
			caixa(Vector3(0.20, 0.03, float(q[3]) + 0.04), em + Vector3(0, y, 0), liso(Color("b8904a"), 0.26, 0.8), false)
		_letreiro(q[4], em + Vector3(s * 0.11, 0, 0), q[2], q[6], Color("ffe9c0"), "Oswald", 0.05)
	# guarda de vidro em volta do vão, com as bocas das escadas rolantes
	var m_rail := liso(Color("b8904a"), 0.28, 0.78)
	var m_gv: StandardMaterial3D = _vidro_claro()
	for g in [[-36, -20, -36, 20], [-36, -20, 5.1, -20], [9.0, -20, 28, -20], [-36, 20, -8.9, 20], [-5.0, 20, 28, 20], [28, -20, 28, 20]]:
		guarda(Vector3(g[0], Y_2, g[1]), Vector3(g[2], Y_2, g[3]), m_rail, m_gv)
	# vinte vitrines: sete a oeste, quatro ao norte, quatro ao sul, cinco a leste
	var gente := ["f02_maneq_1", "f02_maneq_3", "f02_maneq_2", "f02_maneq_4"]
	var i := 4                                     # a oeste vão da 05 à 11: a 07 e a 08 são vizinhas
	for z in [-20.6, -17.6, -14.6, -9.8, 2.2, 6.4, 20.8]:
		var m := _vitrine(Vector3(-39.32, Y_2 + 0.02, z), PI * 0.5, i, gente[(i + 2) % 4])
		if absf(z + 14.6) < 0.1:
			_maneq7 = m
		elif absf(z + 9.8) < 0.1:
			_maneq8 = m
		_vit["o%.1f" % z] = m
		i += 1
	var nl := [["BOTÕES", "moda", "7a4a5a", 1], ["MOLDURAS", "papel", "4a5a3a", 3], ["LUVAS", "moda", "2f6f74", 2], ["VÉUS", "moda", "6a5a7a", 4]]
	for k in 4:
		_loja(Vector3([-26.0, -14.0, 1.0, 16.0][k], Y_2 + 0.02, -22.79), 0.0, 5.2, nl[k][0], nl[k][1], {"cor": Color(nl[k][2]), "fundo": nl[k][3], "alt": 3.0, "alt_letra": 0.44, "fechada": k == 1})
		i += 1
	var sl := [["ESPELHOS", "otica", "33506e", 2], ["SAPATOS", "sapato", "7a4a2c", 1], ["MÚSICA", "tec", "8a2e3a", 4], ["PERFUME", "perfume", "5a7a5e", 3]]
	for k in 4:
		_loja(Vector3([-26.0, -14.0, 2.0, 16.0][k], Y_2 + 0.02, 22.79), PI, 5.2, sl[k][0], sl[k][1], {"cor": Color(sl[k][2]), "fundo": sl[k][3], "alt": 3.0, "alt_letra": 0.44, "fechada": k == 2})
		i += 1
	for z in [-11.0, -7.2, -3.4, 15.6, 19.6]:
		_vit["l%.1f" % z] = _vitrine(Vector3(31.32, Y_2 + 0.02, z), -PI * 0.5, i % 20, gente[(i + 1) % 4])
		i += 1
	interagir(Vector3(-38.35, Y_2 + AY, -12.2), Vector3(0.6, 0.9, 1.5), "VITRINE 07 — OLHAR", _ver_vitrine07)
	for q in [[-36.9, -9.0, -PI * 0.5], [-36.9, 0.5, -PI * 0.5], [28.9, 0.8, PI * 0.5], [28.9, -13.0, PI * 0.5]]:
		modelo("painted_wooden_bench", Vector3(q[0], Y_2 + 0.02, q[1]), q[2], {"alt": 0.84})
	for q in [[-20.0, -20.7], [22.0, -20.7], [-20.0, 20.7], [9.4, 20.7]]:
		modelo("planter_box_02", Vector3(q[0], Y_2 + 0.02, q[1]), 0.0, {"alt": 0.62})
	# luz da galeria: embutidos no forro
	teto(-40.0, -23.0, -36.0, 5.4, Y_3 - 0.31, _mt(liso(Color("e6dcc6"), 0.8)), 0.02)
	for lp in [[-38.0, -20.0], [-38.0, -14.0], [-38.0, -8.0], [-38.0, -2.0], [-38.0, 3.4], [-38.0, 17.6], [-38.0, 21.4], [-32.0, -21.5], [-26.0, -21.5], [-20.0, -21.5], [-14.0, -21.5], [-8.0, -21.5], [1.0, -21.5], [12.0, -21.5], [18.0, -21.5], [24.0, -21.5], [-32.0, 21.5], [-26.0, 21.5], [-20.0, 21.5], [-14.0, 21.5], [-2.0, 21.5], [4.0, 21.5], [10.0, 21.5], [16.0, 21.5], [22.0, 21.5], [30.0, -20.0], [30.0, -14.0], [30.0, -8.0], [30.0, -2.0], [30.0, 14.2], [30.0, 19.4]]:
		var em := Vector3(lp[0], Y_2 + 5.62, lp[1])
		cilindro(0.16, 0.06, em, _m_luz(Color("ffe9c8"), 3.0), false)
		_teto_luz(em - Vector3(0, 0.06, 0), Color("ffe6c0"), 6.5, 7.0, 54.0)
	for q in [[-39.80, -12.2, PI * 0.5], [-39.80, 8.8, PI * 0.5], [31.80, -13.4, -PI * 0.5], [31.80, 1.0, -PI * 0.5]]:
		_emerg(Vector3(q[0], Y_2 + 3.7, q[1]), q[2], 1.4, 14.0)
	for x in [-20.0, 8.6, 22.0]:
		_emerg(Vector3(x, Y_2 + 3.9, -22.74), 0.0, 1.3, 14.0)
		_emerg(Vector3(x, Y_2 + 3.9, 22.74), PI, 1.3, 14.0)
	zona("f9", Vector3(-4.0, Y_2 + 3.0, 0.0), Vector3(110.0, 5.8, 46.0), {"piso": "tile", "eco": [0.72, 0.5, 0.08, 0.85], "amb": "amb_shopping", "amb_db": -20.0})
	_rh_f10()
	_seguranca_f12()
	_uniformes_f11()
	_departamentos_f13()
	# escadas rolantes do 2º ao 3º
	_rolantes.append(Fita02Rolante.new().montar(self, Vector3(-38.0, Y_2 + 0.02, 14.6), Vector3(-38.0, Y_3, 5.6), {"pode": _pode_rolante, "dupla": true}))
	_rolantes.append(Fita02Rolante.new().montar(self, Vector3(30.0, Y_2 + 0.02, 2.6), Vector3(30.0, Y_3, 11.6), {"pode": _pode_rolante, "dupla": true}))


func _ver_vitrine07() -> void:
	if main.marcado("vitrine_troca"):
		main.legenda("A vitrine 07 continua com a plaquinha da loja 08. E o manequim com a roupa da loja 07.", 3.4)
		return
	main.tocar("papel", -12.0)
	main.marcar("vitrine_troca")
	main.ler("Vitrine 07", "O manequim da vitrine 07 tá com a plaquinha da loja 08. A roupa é da loja 07.\n\nPassei pra vitrine 08. Lá tem um manequim com a plaquinha da loja 07 e a roupa da loja 08.\n\nEles trocaram de loja. Eu juro que trocaram. Ninguém encostou neles.", [], {"papel": "papel_branco"})
	_atualizar_objetivo()


func _rh_f10() -> void:
	var lat := liso(Color("8d9398"), 0.32, 0.6)
	teto(-55.0, -11.0, -40.0, 0.0, Y_2 + 3.9, _mt(pbr("ceiling_interior", 1.2, Color("e2dfd4"))), 0.1)
	for r in [[Vector3(0.02, 1.05, 10.6), Vector3(-54.79, Y_2 + 0.55, -5.5)], [Vector3(14.6, 1.05, 0.02), Vector3(-47.5, Y_2 + 0.55, -0.16)], [Vector3(6.4, 1.05, 0.02), Vector3(-51.5, Y_2 + 0.55, -10.84)], [Vector3(4.8, 1.05, 0.02), Vector3(-42.6, Y_2 + 0.55, -10.84)]]:
		caixa(r[0], r[1], liso(Color("8aa39a"), 0.65), false)
	# quadro com os dois documentos do RH (RAM-506) na parede oeste
	caixa(Vector3(0.05, 1.80, 3.5), Vector3(-54.77, Y_2 + 1.95, -4.7), pbr("cork_board" if ResourceLoader.exists("res://assets/fita02/ph/tex/cork_board_diff.jpg") else "plywood", 1.0, Color("c9a070")), false)
	for r in [[Vector3(0.08, 0.06, 3.62), Vector3(-54.76, Y_2 + 2.86, -4.7)], [Vector3(0.08, 0.06, 3.62), Vector3(-54.76, Y_2 + 1.04, -4.7)], [Vector3(0.08, 1.86, 0.06), Vector3(-54.76, Y_2 + 1.95, -6.48)], [Vector3(0.08, 1.86, 0.06), Vector3(-54.76, Y_2 + 1.95, -2.92)]]:
		caixa(r[0], r[1], lat, false)
	_doc("res://assets/fita02/setor05/506/RAM-506_folha_pagamento_fev_5912.png", Vector3(-54.72, Y_2 + 1.95, -5.55), PI * 0.5, 1.45, 0.74)
	# o aviso não está aqui: ficou a marca clara do papel, um canto rasgado no alfinete e o bilhete de quem levou
	caixa(Vector3(0.006, 1.45, 1.03), Vector3(-54.742, Y_2 + 1.95, -3.85), liso(Color("6e4a34"), 0.95), false)
	caixa(Vector3(0.004, 0.12, 0.15), Vector3(-54.734, Y_2 + 2.59, -4.27), liso(Color("d9d6cc"), 0.9), false, Vector3(0.12, 0, 0))
	caixa(Vector3(0.004, 0.62, 0.78), Vector3(-54.732, Y_2 + 1.96, -3.85), liso(Color("d9c25e"), 0.9), false, Vector3(0.035, 0, 0))
	placa("AVISO DE 15/02/5912:\nCÓPIA NA SECRETARIA\nDA ESCOLA, 7º ANDAR.\nRETIRAR COM O\nCRACHÁ DO RH", Vector3(-54.722, Y_2 + 1.955, -3.85), PI * 0.5, 0.072, Color("26323a"), "SpecialElite-Regular")
	for q: Array in [[2.62, -6.0], [2.62, -5.1], [2.62, -4.3], [2.23, -3.85]]:
		esfera(Vector3(0.022, 0.022, 0.022), Vector3(-54.69, Y_2 + q[0], q[1]), liso(Color("c8301e"), 0.3), false)
	var fq := foco(Vector3(-52.9, Y_2 + 3.7, -4.7), Vector3(-54.8, Y_2 + 1.8, -4.7), Color("fff0d8"), 1.3, 4.2, 48.0, false)
	fq.visible = false
	_lg.append(fq)
	interagir(Vector3(-54.25, Y_2 + AY + 0.25, -4.7), Vector3(0.6, 0.9, 1.6), "QUADRO DO RH — OLHAR", _ver_quadro_rh)
	# baias: divisória, mesa, computador de tubo, cadeira
	var tl := []
	for q in [[-50.4, -9.3, 0.0], [-47.6, -9.3, 0.0], [-42.2, -2.2, PI], [-44.9, -2.2, PI], [-47.6, -2.2, PI]]:
		var em := Vector3(q[0], Y_2 + 0.02, q[1])
		var yaw := float(q[2])
		var b := Basis(Vector3.UP, yaw)
		modelo("metal_office_desk", em, yaw, {"alt": 0.76})
		caixa(Vector3(2.4, 1.45, 0.05), em + b * Vector3(0, 0.725, -0.62), pbr("rough_linen", 0.8, Color("8f9fa0")), true, Vector3(0, yaw, 0))
		caixa(Vector3(2.44, 0.04, 0.07), em + b * Vector3(0, 1.46, -0.62), lat, false, Vector3(0, yaw, 0))
		modelo("f02_crt", em + b * Vector3(-0.35, 0.76, -0.16), yaw, {"esc": 0.86, "colide": ""})
		tl.append([Transform3D(b, em + b * Vector3(-0.35, 0.76 + 0.234, 0.040)), 3, float(q[0])])
		modelo("office_notepads", em + b * Vector3(0.45, 0.765, 0.1), yaw + 0.3, {"esc": 0.5, "colide": ""})
		modelo("mrf_mil_office_chair", em + b * Vector3(0.1, 0, 0.80), yaw + PI + 0.5 * sin(q[0] * 3.0), {"alt": 0.92, "colide": ""})
	_telas(tl, Vector2(0.506, 0.381) * 0.85, 1.1)
	# arquivos, copiadora, bebedouro, planta seca
	for k in 4:
		modelo("mrf_mil_filing_cabinet", Vector3(-41.0 - k * 0.52, Y_2 + 0.02, -10.45), 0.0, {"alt": 1.42, "tinta": Color("b9c2b4")})
	modelo("lab_photocopier", Vector3(-40.7, Y_2 + 0.02, -1.5), -PI * 0.5, {"alt": 1.15})
	modelo("pd_water_cooler", Vector3(-52.2, Y_2 + 0.02, -10.4), 0.0, {"alt": 1.35})
	modelo("lab_plant_dead", Vector3(-54.2, Y_2 + 0.02, -10.2), 0.4, {"alt": 1.5, "colide": ""})
	placa("QUEM CHEGA NO HORÁRIO\nNUNCA VAI EMBORA", Vector3(-50.0, Y_2 + 2.5, -10.83), 0.0, 0.62, Color("35504a"), "Oswald")
	caixa(Vector3(0.02, 1.2, 1.6), Vector3(-40.18, Y_2 + 1.9, -8.6), liso(Color("f1ead8"), 0.7), false)
	placa("VAGAS EM ABERTO\n\nSALVA-VIDAS\nPROFESSORA\nFAROLEIRO\nATENDENTE\n\nINÍCIO IMEDIATO", Vector3(-40.20, Y_2 + 1.9, -8.6), -PI * 0.5, 0.115, Color("26323a"), "BarlowCondensed-SemiBold")
	# funcionário do mês: doze quadros. Dezembro já tem plaquinha
	var mold := pbr("dark_wood", 0.6, Color("b08a62"))
	for k in 12:
		var pq := Vector3(-48.05 - (k % 6) * 0.80, Y_2 + (3.02 if k < 6 else 2.02), -0.175)
		caixa(Vector3(0.68, 0.935, 0.035), pq, mold, false)
		quadro("sho2_func.jpg", pq - Vector3(0, 0, 0.0195), PI, Vector2(0.60, 0.84), {"grade": Vector2i(6, 2), "i": k})
	caixa(Vector3(4.1, 0.24, 0.03), Vector3(-50.05, Y_2 + 3.64, -0.17), liso(Color("35504a"), 0.6), false)
	placa("FUNCIONÁRIO DO MÊS", Vector3(-50.05, Y_2 + 3.635, -0.192), PI, 0.20, Color("f0dfae"), "Oswald")
	for x: float in [-51.4, -48.7]:
		var ff := foco(Vector3(x, Y_2 + 3.75, -1.9), Vector3(x, Y_2 + 2.4, -0.1), Color("ffe6bc"), 1.5, 3.6, 46.0, false)
		ff.visible = false
		_lg.append(ff)
	interagir(Vector3(-50.6, Y_2 + AY + 0.5, -0.5), Vector3(3.2, 1.4, 0.7), "FUNCIONÁRIO DO MÊS — OLHAR", func() -> void:
		main.falas([["Doze meses, onze funcionários.", 2.4], ["Dezembro tá vazio. A plaquinha já veio com o meu nome.", 3.2]])
		main.anotar("func_mes", "RH do shopping: parede de “funcionário do mês”. Salva-vidas, professora, faroleiro, atendente, até “mãe”. Dezembro está sem foto, mas a plaquinha já diz Oribela N."))
	# mesa do terminal, com gaveta, e a folha de pagamento em cima da mesa ao lado
	var tampo := pbr("dark_wood", 0.9, Color("a07a54"))
	caixa(Vector3(0.80, 0.05, 1.9), Vector3(-53.4, Y_2 + 0.74, -1.5), tampo, true)
	for sz2: float in [-0.9, 0.9]:
		caixa(Vector3(0.74, 0.72, 0.06), Vector3(-53.4, Y_2 + 0.37, -1.5 + sz2), tampo, false)
	caixa(Vector3(0.70, 0.18, 0.62), Vector3(-53.42, Y_2 + 0.63, -0.90), tampo, false)
	caixa(Vector3(0.026, 0.15, 0.58), Vector3(-53.055, Y_2 + 0.63, -0.90), pbr("dark_wood", 0.7, Color("b98a5e")), false, Vector3.ZERO, "gaveta_fechada")
	caixa(Vector3(0.026, 0.15, 0.58), Vector3(-52.80, Y_2 + 0.60, -0.90), pbr("dark_wood", 0.7, Color("b98a5e")), false, Vector3.ZERO, "luz_gaveta")
	caixa(Vector3(0.50, 0.012, 0.54), Vector3(-53.05, Y_2 + 0.565, -0.90), liso(Color("d8c8a8"), 0.85), false, Vector3.ZERO, "luz_gaveta")
	for s: float in [-0.275, 0.275]:
		caixa(Vector3(0.50, 0.11, 0.012), Vector3(-53.05, Y_2 + 0.61, -0.90 + s), tampo, false, Vector3.ZERO, "luz_gaveta")
	modelo("f02_crt", Vector3(-53.52, Y_2 + 0.765, -1.95), PI * 0.5, {"esc": 0.92, "colide": ""})
	_terminal_tela = tela(null, Vector3(-53.30, Y_2 + 1.017, -1.95), PI * 0.5, Vector2(0.506, 0.381) * 0.90)
	_nos_on.append(placa("SENHA: ____", Vector3(-53.29, Y_2 + 1.02, -1.95), PI * 0.5, 0.055, Color("7dffa0"), "VCR_OSD_MONO_1.001", 2.2))
	caixa(Vector3(0.17, 0.028, 0.44), Vector3(-53.12, Y_2 + 0.78, -1.95), liso(Color("d8d2c0"), 0.45), false)
	for l in 4:
		caixa(Vector3(0.026, 0.010, 0.40), Vector3(-53.18 + l * 0.038, Y_2 + 0.798, -1.95), liso(Color("efe9d8"), 0.5), false)
	_terminal_area = interagir(Vector3(-52.45, Y_2 + AY, -1.95), Vector3(0.6, 0.9, 0.95), "TERMINAL DO RH — DIGITAR", _terminal_rh)
	modelo("metal_office_desk", Vector3(-53.55, Y_2 + 0.02, -7.4), PI * 0.5, {"alt": 0.74})
	caixa(Vector3(0.9, 0.05, 1.2), Vector3(-53.55, Y_2 + 0.735, -5.7), tampo, true)
	for s: float in [-0.52, 0.52]:
		caixa(Vector3(0.8, 0.70, 0.05), Vector3(-53.55, Y_2 + 0.36, -5.7 + s), tampo, false)
	var fv := _papel_visual("res://assets/fita02/setor05/506/RAM-506_folha_pagamento_fev_5912.png", 0.32)
	fv.position = Vector3(-53.4, Y_2 + 0.765, -5.6)
	fv.rotation.y = PI * 0.5 + 0.1
	add_child(fv)
	pegar("folha", Vector3(-52.85, Y_2 + AY, -5.6), Vector3(0.6, 0.9, 0.8), fv, _pegou_folha)
	# luz
	for q in [[-51.6, -8.2], [-51.6, -3.0], [-47.4, -5.5], [-43.2, -8.2], [-43.2, -3.0]]:
		_luminaria(Vector3(1.16, 0.03, 0.56), Vector3(q[0], Y_2 + 3.83, q[1]), Color("f4f6ea"), 0.0, 2.2)
		_teto_luz(Vector3(q[0], Y_2 + 3.75, q[1]), Color("f2f2e2"), 5.0, 5.6, 70.0)
	for x in [-51.6, -43.8]:
		_luz_g(Vector3(x, Y_2 + 2.7, -5.5), Color("f4f0e0"), 0.62, 9.0)
	_emerg(Vector3(-47.0, Y_2 + 2.9, -0.24), PI, 1.5, 13.0)
	_emerg(Vector3(-54.74, Y_2 + 3.3, -8.6), PI * 0.5, 1.2, 11.0)
	zona("f10", Vector3(-47.5, Y_2 + 2.85, -5.5), Vector3(15.0, 5.7, 11.0), {"piso": "carpet", "eco": [0.28, 0.78, 0.02, 0.4], "amb": "amb_shopping", "amb_db": -26.0})


func _papel_visual(caminho: String, alt := 0.3) -> Node3D:
	var n := Node3D.new()
	var tex: Texture2D = load(caminho)
	var larg := alt * tex.get_width() / tex.get_height()
	_pe(n, _cubo(), _tm(Basis.IDENTITY, Vector3(0, 0.004, 0), Vector3(larg, 0.006, alt)), liso(Color("e2d8c2"), 0.9))
	var q := QuadMesh.new()
	q.size = Vector2(larg * 0.97, alt * 0.97)
	var m := (imagem(caminho) as StandardMaterial3D).duplicate() as StandardMaterial3D
	m.albedo_color = Color(0.62, 0.60, 0.56)
	_pe(n, q, _tm(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.009, 0), Vector3(1, 1, 1)), m)
	return n


func _ver_quadro_rh() -> void:
	main.tocar("papel", -12.0)
	await main.ler("Quadro do RH — fevereiro de 5912", "Um papel alfinetado e, do lado, o lugar de outro que levaram:\n\nA FOLHA DE PAGAMENTO de fevereiro. Oito nomes, três tarjados de preto, “desligado por justa causa — valor 0”. Um texto embaixo: “Nomes de desligados são tarjados por ordem da Diretoria.”\n\nNo lugar do segundo sobrou um canto rasgado e um bilhete: “Aviso de 15/02/5912: cópia na Secretaria da Escola, 7º andar. Retirar com o crachá do RH.”\n\nO nome foi apagado. O espaço dele não. Com o aviso na mão, dá pra medir a tarja.", ["res://assets/fita02/setor05/506/RAM-506_folha_pagamento_fev_5912.png"], {"papel": "papel_branco"})
	main.diario("506")
	main.anotar("rh_f10", "RH: três nomes tarjados na folha de fev/5912. O aviso de 15/02 não está no quadro: a cópia ficou na Secretaria da Escola, no 7. Só entra lá quem tem o crachá do RH.")


func _pegou_folha() -> void:
	main.diario("506")
	main.falas([["A folha de pagamento de fevereiro. Oito nomes e três buracos.", 2.8], ["O nome foi apagado. O espaço dele não.", 2.6]])
	_atualizar_objetivo()


func _terminal_rh() -> void:
	if main.trocando or main.capturando or not main.livre():
		return
	if main.marcado("f10_cracha"):
		main.legenda("A gaveta já está aberta.", 2.4)
		return
	if not main.tem("folha"):
		main.legenda("O terminal pede uma senha de 4 dígitos. Tem um papel pregado na borda: “a data do aviso”. Primeiro eu quero a folha e o quadro.", 4.0)
		return
	var r: String = await main.digitar("Terminal do RH", "Senha de 4 dígitos: dia e mês do aviso de desligamento (DDMM).", {"max": 4, "numeros": true, "exemplo": "0000"})
	if r == "":
		return
	if _so_num(r) == "1502":
		main.marcar("f10_cracha")
		main.tocar("acerto", -7.0)
		main.tocar("porta_abre", -12.0, 0.8)
		lote("luz_gaveta", true)
		main.falas([["15/02. A data do aviso. A gaveta destrancou e abriu sozinha.", 2.8], ["Tem um crachá do RH aqui dentro. A foto é um borrão. Pra porta, serve.", 3.0]])
		_soltar_cracha()
		_atualizar_objetivo()
	else:
		main.tocar("erro", -8.0)
		main.legenda("Senha incorreta. O terminal apita. De novo, com calma: dia e mês do aviso.", 3.4)


func _soltar_cracha() -> void:
	if _terminal_area != null and is_instance_valid(_terminal_area):
		Fita02Andar.prompt(_terminal_area, "", false)                  # senha aceita: o terminal não fica na frente do crachá
	if main.tem("cracha") or (_cracha_area != null and is_instance_valid(_cracha_area)):
		return
	var v := modelo("f02_cracha", Vector3(-53.12, Y_2 + 0.60, -0.85), 0.4, {"colide": ""})
	_cracha_area = pegar("cracha", Vector3(-53.05, Y_2 + 0.8, -0.85), Vector3(0.55, 0.5, 0.5), v, _pegou_cracha)


func _pegou_cracha() -> void:
	main.falas([["Crachá do RH. A foto é um borrão, mas o campo “setor” tá legível: PESSOAL.", 2.8], ["Pra porta, serve. Pra mim, nem sei.", 2.2]] + ([] if main.feito("aviso") else [["A Secretaria da Escola pede um desses. É voltar pelo alçapão da doca.", 3.0]]))
	_atualizar_objetivo()


func _seguranca_f12() -> void:
	var esc := liso(Color("23272c"), 0.4, 0.1)
	var aco := liso(Color("8d9398"), 0.32, 0.6)
	teto(-55.0, -23.0, -40.0, -11.0, Y_2 + 3.9, _mt(liso(Color("3a3f45"), 0.8)), 0.1)
	for r in [[Vector3(0.02, 1.3, 11.6), Vector3(-54.79, Y_2 + 0.67, -17.0)], [Vector3(14.6, 1.3, 0.02), Vector3(-47.5, Y_2 + 0.67, -22.79)]]:
		caixa(r[0], r[1], liso(Color("4a5a64"), 0.6), false)
	# trinta monitores: dez por fileira
	caixa(Vector3(7.0, 2.1, 0.06), Vector3(-50.2, Y_2 + 1.98, -22.72), esc, false)
	var cx: Array[Transform3D] = []
	var tl := []
	for l in 3:
		caixa(Vector3(7.0, 0.03, 0.62), Vector3(-50.2, Y_2 + 0.94 + (2 - l) * 0.62, -22.42), aco, false)
		for c in 10:
			var em := Vector3(-53.32 + c * 0.692, Y_2 + 0.955 + (2 - l) * 0.62, -22.40)
			cx.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.06), em))
			tl.append([Transform3D(Basis.IDENTITY, em + Vector3(0, 0.272 * 1.06, 0.2245 * 1.06 + 0.006)), 4, float(l * 10 + c)])
	espalhar("f02_crt", cx, {"colide": ""})
	_telas(tl, Vector2(0.506, 0.381) * 1.05, 1.5, "res://assets/fita02/tex/sho_monitores.jpg")
	bloqueio(Vector3(7.1, 3.0, 0.8), Vector3(-50.2, Y_2 + 1.5, -22.4))
	var br := luz(Vector3(-50.2, Y_2 + 1.9, -21.3), Color("a8d8cc"), 1.5, 5.5)
	br.visible = false
	_lg.append(br)
	# bancada com teclados, microfone, café frio
	caixa(Vector3(7.8, 0.05, 0.74), Vector3(-50.2, Y_2 + 0.79, -21.1), liso(Color("5b6670"), 0.4), true)
	caixa(Vector3(7.6, 0.74, 0.05), Vector3(-50.2, Y_2 + 0.40, -21.38), esc, true)
	for x in [-54.0, -51.4, -48.9, -46.4]:
		caixa(Vector3(0.05, 0.76, 0.66), Vector3(x, Y_2 + 0.38, -21.1), esc, false)
	for k in 3:
		caixa(Vector3(0.46, 0.03, 0.17), Vector3(-52.6 + k * 1.9, Y_2 + 0.83, -20.95), liso(Color("d8d2c0"), 0.45), false)
		for l in 4:
			caixa(Vector3(0.42, 0.010, 0.026), Vector3(-52.6 + k * 1.9, Y_2 + 0.848, -21.01 + l * 0.038), liso(Color("efe9d8"), 0.5), false)
	for q in [[-51.6, 0.0], [-49.9, 0.5]]:
		modelo("lab_office_chair", Vector3(q[0], Y_2 + 0.02, -20.1), PI + float(q[1]), {"alt": 1.0, "colide": ""})
	modelo("f02_caneca", Vector3(-49.9, Y_2 + 0.815, -21.25), 0.4, {"alt": 0.10, "colide": ""})
	modelo("mrf_gp_intercom", Vector3(-47.3, Y_2 + 0.815, -21.05), 0.0, {"alt": 0.42, "colide": ""})
	interagir(Vector3(-50.0, Y_2 + AY, -21.55), Vector3(1.8, 0.9, 0.5), "MONITORES — OLHAR", _ver_monitores)
	interagir(Vector3(-47.3, Y_2 + AY, -20.55), Vector3(0.9, 0.9, 0.5), "INTERFONE — ATENDER", _atender_interfone)
	# painel de portas: oito chaves, oito luzes
	caixa(Vector3(0.22, 1.15, 1.5), Vector3(-40.27, Y_2 + 1.55, -16.0), liso(Color("6f7a7c"), 0.42, 0.35), false)
	caixa(Vector3(0.02, 0.20, 1.36), Vector3(-40.39, Y_2 + 1.98, -16.0), esc, false)
	placa("COMPORTAS", Vector3(-40.405, Y_2 + 1.98, -16.0), -PI * 0.5, 0.13, Color("efe8d4"), "Oswald")
	for k in 8:
		var em := Vector3(-40.40, Y_2 + 1.70 - (k / 4) * 0.42, -16.48 + (k % 4) * 0.32)
		cilindro(0.045, 0.05, em, liso(Color("c8301e"), 0.35), false, Vector3(0, 0, PI * 0.5))
		esfera(Vector3(0.018, 0.018, 0.018), em + Vector3(-0.01, 0.11, 0), _m_luz(Color("58e06a"), 3.0), false)
		placa("%d" % (k + 1), em + Vector3(-0.012, -0.11, 0), -PI * 0.5, 0.06, Color("23272c"), "Oswald")
	interagir(Vector3(-40.95, Y_2 + AY, -16.0), Vector3(0.5, 0.9, 1.2), "PAINEL DE PORTAS — BAIXAR", _baixar_portas)
	# armários, cabideiro com casaco de guarda, chaves
	for k in 4:
		modelo("mrf_lab_tall_cabinet", Vector3(-54.4, Y_2 + 0.02, -18.4 + k * 1.05), PI * 0.5, {"alt": 1.95, "tinta": Color("8a98a4")})
	modelo("pd_filing_bank_4", Vector3(-42.0, Y_2 + 0.02, -11.75), PI, {"alt": 1.35})
	caixa(Vector3(1.4, 0.9, 0.04), Vector3(-50.6, Y_2 + 1.8, -11.18), liso(Color("5b4a38"), 0.6), false)
	for k in 28:
		var kp := Vector3(-51.16 + (k % 10) * 0.125, Y_2 + 2.10 - (k / 10) * 0.27, -11.215)
		caixa(Vector3(0.022, 0.11, 0.008), kp, liso(Color("c8a646") if k % 3 else Color("b9bec2"), 0.3, 0.8), false, Vector3(0, 0, sin(k * 3.0) * 0.08))
		cilindro(0.024, 0.008, kp + Vector3(0, 0.055, 0), liso(Color("c8a646") if k % 3 else Color("b9bec2"), 0.3, 0.8), false, Vector3(PI * 0.5, 0, 0))
	for q in [[-52.0, -15.6], [-44.0, -18.8], [-46.0, -13.2]]:
		_luminaria(Vector3(1.16, 0.03, 0.30), Vector3(q[0], Y_2 + 3.83, q[1]), Color("dce8f0"), 0.0, 1.8)
		_teto_luz(Vector3(q[0], Y_2 + 3.75, q[1]), Color("cfe0ee"), 3.6, 6.0, 68.0)
	_luz_g(Vector3(-46.5, Y_2 + 2.7, -16.0), Color("cfe0ee"), 0.42, 10.0)
	_emerg(Vector3(-54.74, Y_2 + 3.2, -13.0), PI * 0.5, 1.4, 13.0)
	_emerg(Vector3(-43.0, Y_2 + 3.2, -22.74), 0.0, 1.3, 13.0)
	zona("f12", Vector3(-47.5, Y_2 + 2.85, -17.0), Vector3(15.0, 5.7, 12.0), {"piso": "rubber", "eco": [0.3, 0.75, 0.02, 0.4], "amb": "amb_maquinas", "amb_db": -28.0})


func _ver_monitores() -> void:
	main.tocar("tecla", -12.0, 0.8)
	await main.ler("Central de segurança — trinta monitores", "Trinta telas, cada uma num canto do prédio. Corredor, escada, loja, estacionamento.\n\nEm quatro delas tem uma figura branca, magra, de pé, olhando pra câmera. Num corredor da vila. Numa sala de aula. No fliperama. Aqui, no corredor atrás de mim.\n\nSão os lugares por onde eu já passei. Ele só aparece onde eu já estive. Sempre de pé. Sempre olhando.\n\nNenhuma câmera pega o corredor onde eu tô agora.", ["res://assets/fita02/tex/sho_monitores.jpg"], {"papel": "papel_branco"})
	main.anotar("monitores_f12", "Central de segurança: nos monitores, o Magrelo aparece nos lugares por onde eu já passei.")


func _atender_interfone() -> void:
	if main.trocando or main.capturando or not main.livre():
		return
	main.tocar("orelhao_gancho", -10.0)
	await main.ligacao([
		["", "Interfone da segurança. Identifique-se."],
		["", "Oribela Narciso. Eu tô... perdida? Procurando a saída?"],
		["voz", "A senhora não está perdida. A senhora está em processo de admissão."],
		["voz", "Temos uma vaga no seu setor. Benefícios: uniforme, crachá e um lugar para ficar para sempre."],
		["", "Eu já tenho lugar. Obrigada."],
		["voz", "Todos têm. É por isso que ficam."],
	], "voz")
	main.anotar("interfone_f12", "Interfone da segurança: oferece uma vaga no meu setor. “Uniforme, crachá e um lugar para ficar para sempre.”")


func _baixar_portas() -> void:
	if main.trocando or not main.livre():
		return
	if main.marcado("f12_portas"):
		main.legenda("As comportas já estão baixadas. Dá pra ouvir as chapas batendo lá embaixo.", 3.0)
		return
	main.marcar("f12_portas")
	main.tocar("porta_abre", -8.0, 0.7)
	main.tremer(0.2, 0.6)
	await main.ler("Painel de portas", "Oito botões, oito portas de aço no prédio inteiro. Apertei o que fecha as do outro lado do shopping.\n\nDá pra ouvir as chapas descendo, uma por uma, longe.\n\nSe algum dia eu precisar de tempo — de um tempinho só — é aqui que eu compro.", [], {"papel": "papel_branco"})


func _uniformes_f11() -> void:
	var lat := liso(Color("b8904a"), 0.26, 0.80)
	var azul := liso(Color("35506e"), 0.55)
	teto(-55.0, 0.0, -40.0, 23.0, Y_2 + 4.6, _mt(liso(Color("e2dac6"), 0.85)), 0.1)
	for r in [[Vector3(0.02, 3.4, 22.6), Vector3(-54.79, Y_2 + 1.72, 11.5)], [Vector3(14.6, 3.4, 0.02), Vector3(-47.5, Y_2 + 1.72, 22.79)]]:
		caixa(r[0], r[1], azul, false)
	for r in [[Vector3(0.05, 0.05, 22.6), Vector3(-54.77, Y_2 + 3.45, 11.5)], [Vector3(14.6, 0.05, 0.05), Vector3(-47.5, Y_2 + 3.45, 22.77)], [Vector3(14.6, 0.05, 0.05), Vector3(-47.5, Y_2 + 3.45, 0.18)]]:
		caixa(r[0], r[1], lat, false)
	placa("CADA UM TEM O SEU TAMANHO", Vector3(-54.76, Y_2 + 3.95, 11.5), PI * 0.5, 0.46, Color("4a6f92"), "Oswald")
	# parede norte: os uniformes de quem ela já enfrentou, um cabide vazio no meio, e os que faltam
	caixa(Vector3(14.4, 3.3, 0.04), Vector3(-47.5, Y_2 + 1.75, 0.17), pbr("velour_velvet", 1.6, Color("7a2a34")), false)
	caixa(Vector3(14.4, 0.22, 0.92), Vector3(-47.5, Y_2 + 0.13, 0.62), pbr("dark_wood", 1.0, Color("a07a54")), true)
	caixa(Vector3(14.42, 0.03, 0.94), Vector3(-47.5, Y_2 + 0.25, 0.62), lat, false)
	var exp := [[-53.6, "f02_uni_salvavidas"], [-52.0, "f02_uni_professora"], [-50.4, "f02_uni_rasurado"], [-44.6, "f02_uni_faroleiro"], [-43.0, "f02_uni_atendente"], [-41.4, "f02_uni_bailarina"]]
	for q: Array in exp:
		modelo(q[1], Vector3(q[0], Y_2 + 0.265, 0.58), 0.0, {"colide": ""})
		caixa(Vector3(0.24, 0.12, 0.012), Vector3(q[0], Y_2 + 0.13, 1.09), liso(Color("d8d2c0"), 0.5), false)
		caixa(Vector3(0.17, 0.05, 0.004), Vector3(q[0], Y_2 + 0.13, 1.097), liso(Color("17181a"), 0.7), false, Vector3(0, 0, 0.05))
		var f := foco(Vector3(q[0], Y_2 + 4.4, 2.1), Vector3(q[0], Y_2 + 1.2, 0.5), Color("ffe2b4"), 3.2, 5.6, 22.0, false)
		f.visible = false
		_lg.append(f)
	for sx: float in [-1.35, 1.35]:
		tubo(PackedVector3Array([Vector3(-47.5 + sx, Y_2 + 0.26, 0.5), Vector3(-47.5 + sx, Y_2 + 2.16, 0.5), Vector3(-47.5 + sx * 0.96, Y_2 + 2.22, 0.5), Vector3(-47.5, Y_2 + 2.22, 0.5)]), 0.018, lat, false, true, 10)
	modelo("f02_cabide", Vector3(-47.5, Y_2 + 2.11, 0.5), 0.0, {"bruto": true, "esc": 1.05, "colide": ""})
	var fc := foco(Vector3(-47.5, Y_2 + 4.45, 1.6), Vector3(-47.5, Y_2 + 1.6, 0.45), Color("fff4e0"), 7.0, 5.6, 20.0, true)
	fc.visible = false
	_lg.append(fc)
	interagir(Vector3(-47.5, Y_2 + AY, 0.75), Vector3(1.8, 0.9, 0.55), "CABIDE VAZIO — OLHAR", _ver_cabide_vazio)
	# balcão de medição
	caixa(Vector3(0.72, 0.95, 4.4), Vector3(-40.55, Y_2 + 0.475, 19.0), pbr("dark_wood", 1.0, Color("a07a54")), true)
	caixa(Vector3(0.80, 0.05, 4.5), Vector3(-40.55, Y_2 + 0.975, 19.0), pbr("dark_wood", 0.9, Color("c89a68")), false)
	caixa(Vector3(0.02, 0.03, 4.44), Vector3(-40.955, Y_2 + 0.975, 19.0), lat, false)
	# régua grande na parede
	caixa(Vector3(0.03, 0.26, 3.2), Vector3(-40.19, Y_2 + 1.72, 18.9), liso(Color("efe4c4"), 0.5), false)
	for k in 33:
		var alto := 0.13 if k % 5 == 0 else 0.07
		caixa(Vector3(0.006, alto, 0.008), Vector3(-40.208, Y_2 + 1.84 - alto * 0.5, 17.4 + k * 0.094), liso(Color("23272c"), 0.7), false)
	for k in 4:
		placa("%d" % (k * 50), Vector3(-40.21, Y_2 + 1.65, 17.4 + k * 0.94), -PI * 0.5, 0.075, Color("23272c"), "VCR_OSD_MONO_1.001")
	for k in 2:
		var pv := _papel_visual(["res://assets/fita02/setor05/506/RAM-506_folha_pagamento_fev_5912.png", "res://assets/fita02/setor05/506/RAM-506_aviso_15_02_5912.png"][k], 0.34)
		pv.position = Vector3(-40.66, Y_2 + 1.0, 17.7 + k)
		pv.rotation.y = -PI * 0.5 + 0.08 * (1 if k else -1)
		add_child(pv)
		if k == 1:
			_aviso_no = pv
	for k in 3:
		var em := Vector3(-40.68, Y_2 + 1.012, 19.46 + k * 0.24)
		caixa(Vector3(0.075, 0.014, 0.19), em, liso(Color("cfd3d6"), 0.28, 0.75), false)
		caixa(Vector3(0.040, 0.003, 0.155), em + Vector3(0, 0.009, 0), liso(Color("101114"), 0.55), false, Vector3(0, 0.04 * (k - 1), 0), "tarja_tinta")
		for j in 2:
			caixa(Vector3(0.026, 0.003, 0.055 + 0.012 * j), em + Vector3(0, 0.009, -0.042 + j * 0.078), liso(Color("2f3236"), 0.8), false, Vector3.ZERO, "tarja_limpa")
	modelo("f02_solvente", Vector3(-40.42, Y_2 + 1.0, 20.15), 0.4, {"colide": ""}).visible = false
	# os três de fevereiro, de terno cinza, ao lado do balcão
	for k in 3:
		var em := Vector3(-40.62, Y_2 + 0.02, 14.0 + k * 0.92)
		modelo("f02_uni_rasurado", em, -PI * 0.5, {"colide": "caixa"})
		placa(["14/02", "15/02", "16/02"][k], em + Vector3(-0.36, 0.10, 0), -PI * 0.5, 0.10, Color("efe8d4"), "Oswald")
	interagir(Vector3(-41.25, Y_2 + AY + 0.2, 17.7), Vector3(0.5, 0.9, 0.72), "FOLHA DE PAGAMENTO — LER", _ler_folha_f11)
	_aviso_area = interagir(Vector3(-41.25, Y_2 + AY + 0.2, 18.7), Vector3(0.5, 0.9, 0.72), "LUGAR VAZIO NO BALCÃO — OLHAR", _ler_aviso_f11)
	interagir(Vector3(-41.25, Y_2 + AY + 0.2, 19.7), Vector3(0.5, 0.9, 0.72), "PLAQUINHAS BORRADAS — PASSAR SOLVENTE", _passar_solvente)
	_medir_area = interagir(Vector3(-41.25, Y_2 + AY + 0.2, 20.8), Vector3(0.5, 0.9, 0.72), "MEDIR QUAL NOME CABE — RESPONDER", _responder_nome)
	# a multidão: seis fileiras de manequins fardados, de costas para quem entra
	var tipos := ["f02_uni_atendente", "f02_maneq_1", "f02_uni_rasurado", "f02_maneq_2", "f02_uni_faroleiro", "f02_uni_professora", "f02_maneq_3", "f02_uni_salvavidas", "f02_maneq_4"]
	var onde := {}
	for c in 6:
		var mx := -53.8 + c * 2.0
		for rr in range(1, 25):
			if rr == 11:
				continue
			var mz := 2.2 + rr * 0.8
			var t: String = tipos[(c * 5 + rr * 7 + (rr * rr) % 5) % tipos.size()]
			if not onde.has(t):
				onde[t] = []
			onde[t].append(Vector3(mx + sin(rr * 2.3 + c) * 0.06, Y_2 + 0.02, mz))
			bloqueio(Vector3(0.44, 1.85, 0.34), Vector3(mx, Y_2 + 0.94, mz))
	for t: String in onde:
		_multidao(t, onde[t], -PI * 0.5, "f11")
	for q in [[-50.8, 5.0], [-50.8, 11.0], [-50.8, 17.0], [-46.8, 5.0], [-46.8, 11.0], [-46.8, 17.0], [-42.2, 7.0], [-42.0, 12.4], [-42.0, 19.0]]:
		cilindro(0.17, 0.05, Vector3(q[0], Y_2 + 4.57, q[1]), _m_luz(Color("ffe9c8"), 3.0), false)
		_teto_luz(Vector3(q[0], Y_2 + 4.5, q[1]), Color("ffe4bc"), 5.0, 6.2, 62.0)
	for z in [6.0, 16.0]:
		_luz_g(Vector3(-47.0, Y_2 + 3.4, z), Color("ffe8c8"), 0.55, 11.0)
	_emerg(Vector3(-54.74, Y_2 + 3.0, 6.0), PI * 0.5, 1.4, 13.0)
	_emerg(Vector3(-54.74, Y_2 + 3.0, 17.0), PI * 0.5, 1.4, 13.0)
	_emerg(Vector3(-40.24, Y_2 + 3.1, 6.0), -PI * 0.5, 1.4, 13.0)
	zona("f11", Vector3(-47.5, Y_2 + 2.85, 11.5), Vector3(15.0, 5.7, 23.0), {"piso": "wood", "eco": [0.28, 0.78, 0.02, 0.4], "amb": "amb_shopping", "amb_db": -28.0})


# ------------------------------------------------------------------ manequins que viram quando ninguém olha
var _gente: Array[Dictionary] = []
var _gente_t := 0.0
var _gente_viradas := 0


func _multidao(nome: String, onde: Array, yaw: float, sala: String) -> void:
	var c := cena(nome)
	if c == null:
		return
	var n := c.instantiate() as Node3D
	var cx := caixa_de(n)
	var ajuste := Transform3D(Basis.IDENTITY, -Vector3(cx.get_center().x, cx.position.y, cx.get_center().z))
	var g := {"onde": onde, "yaw": [], "mm": [], "loc": [], "sala": sala}
	for i in onde.size():
		g["yaw"].append(yaw + sin(i * 4.7) * 0.05)
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var loc := ajuste * n.transform * _ate(mi, n)
		var ts: Array[Transform3D] = []
		for i in onde.size():
			ts.append(Transform3D(Basis(Vector3.UP, g["yaw"][i]), onde[i]) * loc)
		g["mm"].append(repetir(mi.mesh, ts).multimesh)
		g["loc"].append(loc)
	n.free()
	_gente.append(g)


## Quem está fora do quadro vira o corpo para ela. Uma passada a cada 0,2 s.
func _gente_passo(delta: float) -> void:
	_gente_t -= delta
	if _gente_t > 0.0 or main.sem_ameacas or not main.livre() or not main.marcado("energia"):
		return
	_gente_t = 0.2
	var cam := get_viewport().get_camera_3d()
	var sala := ""
	var j: Vector3 = main.player.global_position
	if absf(j.y - Y_2) > 1.5 or cam == null:
		return
	if j.x < -40.2 and j.z > 0.0:
		sala = "f11"
	elif j.x > 32.2:
		sala = "f13"
	if sala == "":
		return
	for g: Dictionary in _gente:
		if g["sala"] != sala:
			continue
		for i in (g["onde"] as Array).size():
			var p: Vector3 = g["onde"][i]
			var d := j - p
			d.y = 0.0
			if d.length() < 1.0 or cam.is_position_in_frustum(p + Vector3(0, 0.2, 0)) or cam.is_position_in_frustum(p + Vector3(0, 1.0, 0)) or cam.is_position_in_frustum(p + Vector3(0, 1.75, 0)):
				continue
			var y := atan2(d.x, d.z)
			if absf(angle_difference(g["yaw"][i], y)) < 0.12:
				continue
			g["yaw"][i] = y
			_gente_viradas += 1
			for k in (g["mm"] as Array).size():
				(g["mm"][k] as MultiMesh).set_instance_transform(i, Transform3D(Basis(Vector3.UP, y), p) * (g["loc"][k] as Transform3D))
	if sala == "f11" and _gente_viradas > 110 and not main.marcado("f11_viraram"):
		main.marcar("f11_viraram")
		main.tocar("uni_viram", -14.0) if ResourceLoader.exists("res://assets/fita02/som/uni_viram.ogg") else main.tocar("borracha_arrasta", -22.0, 0.6)
		main.falas([["Eles estavam de costas quando eu entrei.", 2.8], ["Tá. Eu vou medir o que eu tenho que medir. E vou andar de lado.", 3.0]])


# ------------------------------------------------------------------ estátua: os das vitrines só andam quando ela não olha
## Um ensina (vestido vermelho, não pega), a loja de uniformes conta até oito, cinco cobram na galeria, e na última loja três de
## terno dividem a sala com o Rasurado, que anda mesmo sendo olhado. A foto segura quem sai nela, e mostra quem ficou lá dentro.
const MUROS := [      # paredes inteiras do 2º piso: [eixo, onde, de, até, [[centro do vão, largura, altura], ...]]
	["x", -40.0, -23.0, 23.0, [[-5.5, 1.8, 2.4], [11.5, 2.4, 2.4]]],
	["x", 32.0, -23.0, 23.0, [[-16.0, 2.2, 2.35]]],
	["z", 0.0, -55.0, -40.0, []],
	["z", -11.0, -55.0, -40.0, [[-46.0, 1.6, 2.35]]],
]
const CASAS := [[2, "o2.2"], [3, "l-7.2"], [1, "o20.8"], [1, "l-11.0"], [2, "l-3.4"]]      # [roupa, vitrine de onde saiu]
const TERNOS := [Vector3(36.0, 12.02, -11.4), Vector3(39.2, 12.02, 3.4), Vector3(48.2, 12.02, -12.6)]
const VITRINE_O := Vector3(-39.32, 12.02, 2.2)
const VITRINE_L := Vector3(31.32, 12.02, -11.0)

var _vit := {}                                   # vitrine -> o manequim parado dela
var _est: Array[Fita02Estatua] = []
var _est_loja: Array[Fita02Estatua] = []
var _est_fase := ""
var _pegou_onde := ""                            # "galeria" ou "loja": de qual vitrine ela sai
var _flagras := 0


func tampa(a: Vector3, b: Vector3) -> bool:
	for m: Array in MUROS:
		var i := 0 if m[0] == "x" else 2
		var da := a[i] - float(m[1])
		var db := b[i] - float(m[1])
		if da * db >= 0.0:
			continue
		var p := a.lerp(b, da / (da - db))
		var o := p[2 - i]
		if o < float(m[2]) or o > float(m[3]) or p.y < Y_2 - 0.3 or p.y > Y_3:
			continue
		var vao := false
		for d: Array in m[4]:
			vao = vao or (absf(o - float(d[0])) < float(d[1]) * 0.5 + 0.06 and p.y < Y_2 + float(d[2]) + 0.08)
		if not vao:
			return true
	return false


func _criar_estatuas() -> void:
	var na_galeria := func(q: Vector3) -> bool: return q.x < 31.4 and (q.x > -39.9 or q.z > 0.0)      # não entra no RH nem na CASA & VOCÊ
	for q: Array in CASAS:
		var e := Fita02Estatua.new().preparar(self, q[0], (_vit[q[1]] as Node3D).position, (_vit[q[1]] as Node3D).rotation.y)
		e.limite = na_galeria
		e.frase = "Mãos de gesso no meu pescoço. Não apertaram. Ajeitaram a gola, alisaram o ombro e me viraram de frente pro vidro."
		e.flagrado.connect(_flagrei.bind(e))
		e.guardar()
		_est.append(e)
	for p: Vector3 in TERNOS:
		var e := Fita02Estatua.new().preparar(self, 4, p, 0.6)
		e.limite = func(q: Vector3) -> bool: return q.x > 32.4
		e.frase = "Eu olhei pra ele e esqueci dos outros. Uma mão de gesso segurou o meu crachá, como quem confere o nome."
		_est_loja.append(e)


## Sai da vitrine (o parado some, o pedestal fica) ou volta para ela.
func _na_vitrine(k: int, sim: bool) -> void:
	(_vit[CASAS[k][1]] as Node3D).visible = sim
	if sim:
		_est[k].guardar()


## Em que pé está a brincadeira, pelo que ela já fez. Chamar só com ninguém à vista.
func _estatuas(ja := false) -> void:
	var f := "vitrine"
	if main.marcado("f13_parou"):
		f = "fim"
	elif main.marcado("placa_nome"):
		f = "caca"
	elif main.marcado("f10_cracha"):
		f = "vidro"
	elif main.marcado("energia"):
		f = "espia"
	if f == _est_fase and not ja:
		return
	_est_fase = f
	var y := Y_2 + 0.02
	for k in _est.size():
		_na_vitrine(k, f in ["vitrine", "espia", "vidro"] and not (k == 0 and f != "vitrine"))
	match f:
		"espia":                                       # de costas, no meio da galeria, na altura do RH
			_est[0].para_em = 2.4
			_est[0].por(Vector3(-38.0, y, -1.6), PI, "parado", "segue")
		"vidro":                                       # voltou para dentro, com as mãos no vidro
			_est[0].por(VITRINE_O + Vector3(0.10, 0.39, 0.0), PI * 0.5, "vidro", "vitrine")
		"caca":
			for q: Array in [[0, Vector3(-37.7, y, -13.5), 0.0, "passo_2"], [1, Vector3(-18.0, y, -21.4), PI * 0.5, "parado"], [2, Vector3(-29.0, y, 21.4), PI * 0.5, "passo_1"], [3, Vector3(10.0, y, -21.4), -PI * 0.5, "conta"], [4, Vector3(30.0, y, -3.6), PI, "parado"]]:
				_est[q[0]].por(q[1], q[2], q[3], "caca")
		"fim":                                         # na grade, olhando ele ir embora
			for k in _est.size():
				_est[k].por(Vector3(-36.62, y, -14.5 + k * 2.35), PI * 0.5, "grade", "fim")
	for k in _est_loja.size():
		_est_loja[k].por(TERNOS[k], [0.6, 0.6, 0.6][k], "parado", "vitrine")


## Viu de novo e ele não estava mais lá.
func _flagrei(_andou: float, e: Fita02Estatua) -> void:
	if e.modo != "segue" or main.marcado("est_regra"):
		return
	_flagras += 1
	if _flagras == 1:
		main.falas([["Ele tava de costas.", 2.0], ["E tava mais longe.", 2.2]])
	elif _flagras == 3:
		main.marcar("est_regra")
		main.falas([["É que nem brincar de estátua.", 2.2], ["Quem tá atrás só anda quando eu viro.", 2.6]])


func manequim_na_foto(_quem: Node3D, longe: float) -> void:
	if longe > 9.0 or main.marcado("est_foto") or _est_fase == "vitrine":
		return
	main.marcar("est_foto")
	await main.esperar(1.1)
	main.falas([["Na foto eles têm cara.", 2.4], ["E ficaram quietos, igual gente esperando a foto sair.", 3.2]])
	main.anotar("manequins", "Shopping, 2º piso: os manequins saem das vitrines. Nunca na minha frente. Na cópia da foto, em vez de gesso, tem gente chorando.")


## Com a plaquinha na mão, a luz cai. Quando volta, eles estão no corredor da loja, de cara tampada, contando.
func _esconde_esconde() -> void:
	_est_fase = "caca"
	var y := Y_2 + 0.02
	if main.sem_ameacas or main.pressa:
		_estatuas(true)
		if not main.sem_ameacas:
			_no_corredor(y, "caca")
		return
	await main.esperar(5.6)
	if main.andar != self or main.capturando or main.trocando:
		_estatuas(true)
		return
	main.tocar("disjuntor", -5.0)
	main.player.set_travel_lock(true)
	await main.escurecer(1.0, 0.06)
	await main.esperar(0.7)
	main.tocar("maneq_correm", -7.0)
	_estatuas(true)
	_no_corredor(y, "conta")
	await main.esperar(2.3)
	main.tocar("disjuntor", -11.0, 1.2)
	await main.escurecer(0.0, 0.10)
	main.player.set_travel_lock(false)
	main.tremer(0.35, 0.6)
	for i in 8:
		_est[0].falar("maneq_conta", -1.0, 1.0 + 0.012 * i)
		if i == 1:
			main.legenda("Eles tão contando.", 2.2)
		elif i == 5:
			main.legenda("É pra eu me esconder.", 2.4)
		await main.esperar(0.86)
		if main.andar != self:
			return
	await main.esperar(0.9)
	if main.andar != self or main.marcado("f13_parou"):
		return
	main.tocar("voz_3", -8.0, 0.9)
	main.legenda("Lá vou eu.", 2.4, "VOZ")
	for k in 3:
		_est[k].modo = "caca"


## Os três do corredor dos uniformes, entre ela e a porta.
func _no_corredor(y: float, novo_modo: String) -> void:
	for q: Array in [[0, Vector3(-42.72, y, 18.3)], [2, Vector3(-41.92, y, 16.5)], [4, Vector3(-42.62, y, 14.0)]]:
		_est[q[0]].por(q[1], 0.0, "conta", novo_modo)


# as mesmas cenas, para filmar em teste: --seq=_filme_conta:0.5:40
func _filme_prepara(marcas: Array, onde: Vector3, yaw: float) -> void:
	main.pressa = false
	main.sem_ameacas = false
	for m: String in marcas:
		main.save.d["marcas"][m] = true
	_aplicar_luz()
	_estatuas(true)
	main.player.teleport(onde, yaw)
	main.player.camera.make_current()
	main._veu.color.a = 0.0


func _filme_conta() -> void:
	_filme_prepara(["energia", "f10_cracha"], Vector3(-42.1, Y_2 + 0.05, 20.8), 0.0)
	_esconde_esconde()


func _filme_volta() -> void:
	_filme_prepara(["energia", "f10_cracha", "placa_nome"], Vector3(-38.0, Y_2 + 0.05, 2.2), 0.0)
	main._veu.color.a = 1.0
	_pegou_onde = "galeria"
	cena_da_volta(null)


func _filme_bote() -> void:
	_filme_prepara(["energia", "f10_cracha", "placa_nome"], Vector3(-38.0, Y_2 + 0.05, -14.0), 0.0)
	for e in _est:
		e.modo = "fim"
	_est[2].por(Vector3(-38.1, Y_2 + 0.02, -13.3), PI, "gola", "fim")
	await main.esperar(1.0)
	main._bote_parado(_est[2])


func _filme_foto() -> void:
	_filme_prepara(["energia", "f10_cracha", "placa_nome"], Vector3(-38.0, Y_2 + 0.05, -14.0), 0.0)
	for k in 4:
		var e: Fita02Estatua = ([_est[3], _est[0], _est[1], _est_loja[0]] as Array)[k]
		for o in _est:
			o.guardar()
		e.por(Vector3(-38.0, Y_2 + 0.02, -15.9), 0.0, ["alcanca_1", "gola", "passo_3", "rosto"][k], "fim")
		main.save.d["poses"] = 20
		await main.esperar(0.6)
		main.foto.tirar()
		while main.foto.ocupada:
			await get_tree().process_frame
		if main.foto.ultima != null:
			(main.foto.ultima as Image).save_jpg("C:/dm-work/f02/ref/est_copia_%d.jpg" % k, 0.93)


func volta_da_captura(bicho: Node3D) -> Array:
	_pegou_onde = ""
	if not main.marcado("placa_nome"):
		return []
	_pegou_onde = "loja" if bicho is Rasurado or bicho in _est_loja else "galeria"
	if _pegou_onde == "loja":
		return [VITRINE_L + Vector3(-1.25, 0.05, 0), PI * 0.5]
	return [VITRINE_O + Vector3(1.25, 0.05, 0), -PI * 0.5]


## Ela acorda do lado de dentro do vidro. Os fregueses são eles.
func cena_da_volta(_bicho: Node3D) -> void:
	if _pegou_onde == "":
		return
	var loja := _pegou_onde == "loja"
	var c := VITRINE_L if loja else VITRINE_O
	var f := Vector3(-1, 0, 0) if loja else Vector3(1, 0, 0)      # para onde a vitrine olha
	var parado: Node3D = _vit["l-11.0" if loja else "o2.2"]
	var estava := parado.visible
	parado.visible = false
	var cam := Camera3D.new()
	cam.fov = 58.0
	cam.near = 0.03
	cam.cull_mask = main.player.camera.cull_mask
	add_child(cam)
	cam.global_position = c + Vector3(0, 0.39 + 1.50, 0) - f * 0.16
	cam.look_at(cam.global_position + f * 3.0 + Vector3(0, -0.42, 0.10))
	cam.make_current()
	main.hud.visible = false
	main.ambiencia("amb_tubo", -20.0)
	var yaw := atan2(-f.x, -f.z)
	var lugares := [[[2.7, -0.9, "parado"], [3.3, 0.7, "passo_1"], [4.4, -0.1, "passo_3"]], [[1.35, -0.55, "rosto"], [1.7, 0.75, "alcanca_1"], [2.6, 0.15, "passo_2"]], [[0.93, -0.42, "vidro"], [0.95, 0.52, "vidro"], [1.6, 0.05, "conta"]]]
	for v in 3:
		for k in 3:
			var q: Array = lugares[v][k]
			_est[[0, 2, 3][k]].por(c + f * float(q[0]) + Vector3(0, 0, float(q[1])), yaw, q[2], "fim")
		if v == 0:
			await main.escurecer(0.0, 0.7)
			await main.esperar(1.1)
		else:
			main.vhs.pulse("tracking")
			main.tocar("maneq_trava", -9.0, 0.9)
			await main.esperar(1.0 if v == 1 else 1.7)
	main.vhs.pulse("burst")
	main.tocar("vidro_surdo", -12.0, 1.2)
	main._veu.color.a = 1.0
	main.hud.visible = true
	main.player.camera.make_current()
	cam.queue_free()
	parado.visible = estava
	_estatuas(true)
	main.ambiencia("amb_shopping", -20.0)
	await main.esperar(0.4)
	if not main.marcado("est_vitrine"):
		main.marcar("est_vitrine")
		main.falas([["Eu tava na vitrine. Em pé, do lado de dentro do vidro.", 3.0], ["Tinha uma plaquinha com a minha altura.", 2.6]])


func _ver_cabide_vazio() -> void:
	main.tocar("papel", -12.0)
	main.pista("f11", "h13")
	await main.ler("O cabide vazio", "Os uniformes de todos os que eu já enfrentei. E de alguns que eu ainda vou. Cada um com a plaquinha borrada, e um cabide.\n\nNo meio deles, um cabide vazio. No meu tamanho. A plaquinha já está lá, sem nome.\n\nQuando eu terminar de descobrir o nome dele, esse cabide não vai ficar vazio pra sempre. Ou eu termino a fila, ou eu entro nela.", [], {"papel": "papel_branco"})


func _ler_folha_f11() -> void:
	main.tocar("papel", -12.0)
	await main.ler("Folha de pagamento — fevereiro de 5912", "A mesma folha do quadro do RH, agora na minha mão. Três nomes tarjados, três datas: 14/02, 15/02 e 16/02. Todos “desligado por justa causa — valor 0”.\n\nA tarja de cada um tem um tamanho diferente. Dá pra ver no papel: uma é mais curta, a do meio é mais comprida, a terceira é curta de novo.", ["res://assets/fita02/setor05/506/RAM-506_folha_pagamento_fev_5912.png"], {"papel": "papel_branco"})


func _ler_aviso_f11() -> void:
	if not main.feito("aviso"):
		main.falas([["A folha está aqui. Do lado, o lugar de outro papel.", 2.6], ["Falta o aviso de 15/02. É na tarja dele que o nome tem que caber.", 3.0]])
		return
	main.tocar("papel", -12.0)
	await main.ler("Aviso de desligamento — 15/02/5912", "“Senhor(a) █████, comunicamos o seu desligamento por justa causa, a contar desta data.”\n\n15 de fevereiro de 5912. A tarja em cima do nome é comprida. Dá pra medir com a régua da parede: 126 milímetros.", ["res://assets/fita02/setor05/506/RAM-506_aviso_15_02_5912.png"], {"papel": "papel_branco"})


func _passar_solvente() -> void:
	if main.trocando or not main.livre():
		return
	if main.marcado("f11_limpo"):
		main.legenda("As plaquinhas já estão limpas. Os dois buracos de cada uma estão medidos.", 3.2)
		return
	if not main.tem("solvente"):
		main.legenda("As plaquinhas estão cobertas de tinta preta. Com um solvente isso sairia.", 3.2)
		return
	main.tocar("borracha_arrasta", -12.0)
	await main.ler("Plaquinhas borradas", "Passei um pingo de solvente em cada plaquinha. A tinta saiu, e o que ficou no lugar foram dois buracos: o do primeiro nome e o do sobrenome. Nome e sobrenome não estão escritos. Mas o buraco de cada um ficou do tamanho certo.\n\nMedi com a régua da parede:\n\n    Manequim de 14/02 — 41 mm + 68 mm\n    Manequim de 15/02 — 47 mm + 79 mm\n    Manequim de 16/02 — 44 mm + 63 mm\n\nCada um tem dois buracos. Só um tem os dois buracos que cabem na tarja do aviso.", [], {"papel": "papel_branco"})
	main.marcar("f11_limpo")
	_atualizar_objetivo()


func _responder_nome() -> void:
	if main.trocando or main.capturando or not main.livre():
		return
	if main.tem("placa_nome"):
		main.legenda("A plaquinha já está na minha mochila.", 2.6)
		return
	if not main.marcado("f11_limpo"):
		main.legenda("Eu ainda não sei medir nada. As plaquinhas estão borradas de tinta.", 3.0)
		return
	if not main.feito("aviso"):
		main.legenda("Os buracos eu já medi. Falta a tarja: o aviso ficou na Secretaria da Escola.", 3.4)
		return
	var op: int = await main.escolher("Qual nome cabe nos dois buracos da tarja?", ["O do manequim de 14/02 (41 + 68)", "O do manequim de 15/02 (47 + 79)", "O do manequim de 16/02 (44 + 63)", "Nenhum cabe"], {"texto": "A tarja do aviso de 15/02/5912 mede 126 mm. Qual manequim tem os dois buracos que somam isso?"})
	if op < 0:
		return
	if op == 1:
		main.marcar("f11_medido")
		main.tocar("acerto", -7.0)
		await main.ler("O nome cabe", "47 mais 79. Cento e vinte e seis milímetros. A tarja do aviso é exatamente do tamanho dos dois buracos do manequim de 15/02.\n\nÉ ele. O uniforme do manequim de 15/02. O nome que volta pra plaquinha.\n\nNão vou escrever o nome aqui. Ele não é meu. Ele só precisava estar de volta no lugar.", [], {"papel": "papel_branco"})
		_soltar_placa()
		_atualizar_objetivo()
	else:
		main.tocar("erro", -8.0)
		main.legenda("Não fecha. A tarja mede 126 mm e esse par de buracos não dá 126.", 3.2)


func _soltar_placa() -> void:
	if main.tem("placa_nome") or (_placa_area != null and is_instance_valid(_placa_area)):
		return
	# deitada numa tira de papel do tamanho da tarja, virada para quem está no balcão (de pé, de cima, era só um risco)
	var v := Node3D.new()
	v.name = "PlaquinhaComNome"
	add_child(v)
	var pn := modelo("f02_placa_nome", Vector3.ZERO, 0.0, {"colide": "", "esc": 1.5})
	pn.transform = Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.10) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.30), Vector3(-40.74, Y_2 + 1.012, 20.8))
	pn.reparent(v, false)
	_pe(v, _cubo(), _tm(Basis(Vector3.UP, 0.06), Vector3(-40.72, Y_2 + 1.003, 20.8), Vector3(0.13, 0.003, 0.25)), liso(Color("e6dfca"), 0.95))
	Fita02Andar.prompt(_medir_area, "", false)
	_placa_area = pegar("placa_nome", Vector3(-41.15, Y_2 + 1.25, 20.8), Vector3(0.55, 0.5, 0.6), v, _pegou_placa_nome)


func _pegou_placa_nome() -> void:
	_esconde_esconde()
	main.falas([["Tá aqui. A plaquinha com o nome de volta no lugar.", 2.6], ["Pequena, de metal, com dois pinos atrás. O nome está gravado. Eu sei ler.", 2.8], ["Guardei no bolso da frente. Se ele vier atrás de mim, eu vou saber o que gritar.", 3.0]])
	_atualizar_objetivo()


func _departamentos_f13() -> void:
	var creme := liso(Color("efe6d2"), 0.8)
	var lat := liso(Color("b8904a"), 0.26, 0.80)
	var n0 := _lg.size()
	teto(32.0, -23.0, 49.2, 23.0, Y_2 + 4.9, _mt(liso(Color("e2d8c4"), 0.85)), 0.1)
	teto(49.2, -3.0, 55.0, 23.0, Y_2 + 4.9, _mt(liso(Color("e2d8c4"), 0.85)), 0.1)
	# faixas de setor nas paredes
	for r in [[Vector3(0.02, 0.7, 25.0), Vector3(54.79, Y_2 + 3.5, 10.0), "8a4a3c"], [Vector3(22.6, 0.7, 0.02), Vector3(43.5, Y_2 + 3.5, 22.79), "8a4a3c"], [Vector3(0.02, 0.7, 36.0), Vector3(32.17, Y_2 + 3.5, 4.4), "5f7f86"]]:
		caixa(r[0], r[1], liso(Color(r[2]), 0.55), false)
	placa("CAMA & SONO", Vector3(46.0, Y_2 + 3.5, 22.77), PI, 0.46, Color("fbe9cc"), "Limelight")
	placa("SALA & VISITA", Vector3(54.77, Y_2 + 3.5, 7.0), -PI * 0.5, 0.46, Color("fbe9cc"), "Limelight")
	placa("PROVADORES", Vector3(32.19, Y_2 + 3.5, 7.0), PI * 0.5, 0.42, Color("fbe9cc"), "Limelight")
	placa("MODA PARA FICAR", Vector3(32.19, Y_2 + 3.5, -8.0), PI * 0.5, 0.42, Color("fbe9cc"), "Limelight")
	# passadeira que leva da porta ao balcão do microfone
	caixa(Vector3(5.4, 0.012, 2.0), Vector3(35.0, Y_2 + 0.03, -16.0), pbr("laminate_floor_02", 2.0, Color("d8b98c")), false)
	caixa(Vector3(2.0, 0.012, 35.0), Vector3(37.0, Y_2 + 0.032, -1.5), pbr("laminate_floor_02", 2.0, Color("d8b98c")), false)
	caixa(Vector3(14.0, 0.012, 2.4), Vector3(44.0, Y_2 + 0.031, -1.6), pbr("laminate_floor_02", 2.0, Color("d8b98c")), false)
	# camas em duas fileiras, com criado e abajur
	var camas := ["f02_cama_loja_2", "f02_cama_loja_3", "f02_cama_casal", "f02_cama_loja_3", "f02_cama_loja_2"]
	var ab: Array[Transform3D] = []
	for k in 5:
		var bx := 36.5 + k * 3.8
		if k > 0:
			modelo(camas[k], Vector3(bx, Y_2 + 0.02, 15.6), 0.0, {"colide": "caixa"})
		modelo(camas[4 - k], Vector3(bx, Y_2 + 0.02, 21.4), PI, {"colide": "caixa"})
		for z in ([14.9, 22.3] if k > 0 else [22.3]):
			modelo("f02_criado", Vector3(bx + 1.28, Y_2 + 0.02, z), 0.0 if z < 18.0 else PI, {"colide": "caixa"})
			ab.append(Transform3D(Basis.IDENTITY, Vector3(bx + 1.28, Y_2 + 0.58, z)))
	_par("f02_abajur", ab)
	for t in ab:
		if int(t.origin.x) % 2 == 0:
			var la := luz(t.origin + Vector3(0, 0.38, 0), Color("ffc27a"), 0.9, 3.4)
			la.visible = false
			_lg.append(la)
	modelo("f02_roupeiro", Vector3(54.45, Y_2 + 0.02, 12.6), -PI * 0.5, {"colide": "caixa"})
	modelo("f02_roupeiro_2", Vector3(54.45, Y_2 + 0.02, 10.4), -PI * 0.5, {"colide": "caixa"})
	# salas montadas: sofá, poltrona, tapete, mesa de centro, luminária
	for k in 2:
		var o := Vector3(42.4 + k * 7.6, Y_2 + 0.03, 8.4)
		caixa(Vector3(3.6, 0.016, 2.6), o, pbr("persian_rug" if ResourceLoader.exists("res://assets/fita02/ph/tex/persian_rug_diff.jpg") else "terry_cloth", 1.8, Color("a85a4a") if k == 0 else Color("5a7a86")), false)
		modelo("sofa_03" if k == 0 else "sofa_02", o + Vector3(0, 0, 1.35), PI, {"alt": 0.92 if k == 0 else 0.78})
		modelo("armchair", o + Vector3(-1.75, 0, -0.2), PI * 0.5 + 0.2, {"alt": 1.0})
		modelo("coffee_table_round_01", o + Vector3(0, 0, -0.1), 0.0, {"alt": 0.42, "colide": "caixa"})
		modelo("ap_floor_lamp", o + Vector3(1.85, 0, 1.4), 0.0, {"alt": 1.62, "colide": ""})
		var ls := luz(o + Vector3(1.75, 1.5, 1.2), Color("ffc98a"), 1.2, 4.2)
		ls.visible = false
		_lg.append(ls)
		modelo("ap_book_stack", o + Vector3(0.1, 0.43, -0.1), 0.4, {"alt": 0.10, "colide": ""})
	# provadores: cinco cabines, cortinas; numa delas tem alguém de sapato
	for k in 5:
		var pz := 2.2 + k * 1.24
		modelo("f02_provador", Vector3(32.86, Y_2 + 0.02, pz), PI * 0.5, {"colide": "caixa"})
		if k != 1:
			pano(Vector2(1.12, 1.92 if k != 3 else 1.72), Vector3(33.52, Y_2 + 2.20, pz), PI * 0.5, null, {"cor": Color("8a2e3a"), "dobras": 0.045, "atravessa": 0.1, "forca": 0.02})
	modelo("f02_uni_rasurado", Vector3(32.95, Y_2 + 0.03, 5.92), PI * 0.5, {"colide": ""})
	# roupas
	for q in [["f02_arara_1", 34.6, -20.6, 0.0], ["f02_arara_2", 37.4, -20.6, 0.0], ["f02_arara_3", 40.2, -20.6, 0.0], ["f02_arara_redonda", 41.0, -15.6, 0.0], ["f02_arara_redonda", 45.2, -13.4, 0.4], ["f02_arara_redonda", 41.4, -10.6, 0.9], ["f02_mesa_roupa", 45.4, -17.4, PI * 0.5], ["f02_mesa_roupa", 46.2, -8.6, 0.0], ["f02_arara_3", 41.0, -6.2, 0.0], ["f02_arara_2", 33.4, -9.6, PI * 0.5], ["f02_arara_1", 33.4, -6.6, PI * 0.5], ["f02_arara_3", 33.4, -3.4, PI * 0.5]]:
		modelo(q[0], Vector3(q[1], Y_2 + 0.02, q[2]), float(q[3]), {"colide": "caixa"})
	for q in [[54.5, -19.0, -PI * 0.5], [54.5, -17.0, -PI * 0.5]]:
		modelo("f02_expo_sapato" if float(q[1]) < -18.0 else "f02_expo_perfume", Vector3(q[0], Y_2 + 0.02, q[1]), q[2], {"colide": "caixa"})
	# espelhos de corpo inteiro
	for q in [[32.24, 9.2, PI * 0.5], [32.24, 11.0, PI * 0.5]]:
		caixa(Vector3(0.05, 2.0, 0.86), Vector3(q[0], Y_2 + 1.2, q[1]), lat, false)
		caixa(Vector3(0.02, 1.88, 0.74), Vector3(float(q[0]) + 0.03, Y_2 + 1.2, q[1]), liso(Color("c4ccd0"), 0.03, 0.98), false)
	# manequins de terno cinza, parados pela loja: um deles não é manequim
	var ternos := [Vector3(47.4, Y_2 + 0.02, 4.2), Vector3(53.2, Y_2 + 0.02, 5.0), Vector3(35.6, Y_2 + 0.02, 13.2), Vector3(44.2, Y_2 + 0.02, 18.5), Vector3(39.0, Y_2 + 0.02, 18.5)]      # mais três que andam: TERNOS
	for p: Vector3 in ternos:
		bloqueio(Vector3(0.50, 1.9, 0.50), p + Vector3(0, 0.95, 0))
	_multidao("f02_uni_rasurado", ternos, 0.6, "f13")
	var civis := [Vector3(43.0, Y_2 + 0.02, -19.4), Vector3(38.6, Y_2 + 0.02, -13.0), Vector3(43.6, Y_2 + 0.02, -8.2)]
	for p: Vector3 in civis:
		bloqueio(Vector3(0.50, 1.9, 0.50), p + Vector3(0, 0.95, 0))
	_multidao("f02_maneq_3", civis, 2.4, "f13")
	# o "QUARTO DA CASA", igual ao da casa laranja
	var laranja := pbr("painted_plaster_wall", 2.2, Color("e08a42"))
	caixa(Vector3(5.6, 0.10, 3.6), Vector3(49.0, Y_2 + 0.05, -21.0), pbr("herringbone_parquet", 1.6, Color("d8a870")), true)
	caixa(Vector3(5.6, 3.0, 0.12), Vector3(49.0, Y_2 + 1.6, -22.72), laranja, false)
	caixa(Vector3(0.12, 3.0, 3.6), Vector3(51.8, Y_2 + 1.6, -21.0), laranja, true)
	for r in [[Vector3(5.6, 0.14, 0.03), Vector3(49.0, Y_2 + 0.17, -22.65)], [Vector3(0.03, 0.14, 3.6), Vector3(51.73, Y_2 + 0.17, -21.0)]]:
		caixa(r[0], r[1], creme, false)
	modelo("f02_cama_oribela", Vector3(48.0, Y_2 + 0.10, -21.55), 0.0, {"colide": "caixa"})
	modelo("f02_criado", Vector3(49.25, Y_2 + 0.10, -22.35), 0.0, {"colide": "caixa"})
	_par("f02_abajur", _um(Vector3(49.25, Y_2 + 0.66, -22.35)))
	caixa(Vector3(0.05, 0.016, 0.012), Vector3(49.25, Y_2 + 0.86, -22.285), liso(Color("efe6c8"), 0.4), false, Vector3(0, 0, 0.5))
	var lq := luz(Vector3(49.25, Y_2 + 1.15, -22.0), Color("ffb868"), 2.6, 5.0, true)
	lq.light_specular = 0.15
	lq.visible = false
	_lg.append(lq)
	modelo("f02_comoda", Vector3(51.45, Y_2 + 0.10, -20.7), -PI * 0.5, {"colide": "caixa"})
	modelo("f02_caixa_musica", Vector3(51.45, Y_2 + 0.98, -20.45), -PI * 0.5 + 0.3, {"alt": 0.16, "colide": ""})
	modelo("ap_book_stack", Vector3(51.45, Y_2 + 0.98, -21.0), 0.6, {"alt": 0.10, "colide": ""})
	modelo("f02_urso", Vector3(48.45, Y_2 + 0.72, -22.1), 0.2, {"alt": 0.34, "colide": ""})
	caixa(Vector3(2.0, 0.012, 1.1), Vector3(49.9, Y_2 + 0.106, -20.2), pbr("terry_cloth", 0.7, Color("e8c088")), false)
	cartaz("res://assets/fita02/tex/casa_laranja.png", Vector3(49.6, Y_2 + 2.05, -22.65), 0.0, 0.70)
	for r in [[Vector3(0.05, 0.80, 0.03), -0.47], [Vector3(0.05, 0.80, 0.03), 0.47]]:
		caixa(r[0], Vector3(49.6 + float(r[1]), Y_2 + 2.05, -22.64), pbr("plywood", 0.8, Color("b98a56")), false)
	for s: float in [-0.38, 0.38]:
		caixa(Vector3(0.99, 0.05, 0.03), Vector3(49.6, Y_2 + 2.05 + s, -22.64), pbr("plywood", 0.8, Color("b98a56")), false)
	caixa(Vector3(0.9, 0.36, 0.03), Vector3(46.7, Y_2 + 1.26, -19.15), liso(Color("f6f0dc"), 0.6), false, Vector3(-0.12, 0, 0))
	tubo(PackedVector3Array([Vector3(46.7, Y_2, -19.2), Vector3(46.7, Y_2 + 1.1, -19.2)]), 0.014, lat, false, false, 8)
	placa("QUARTO DA CASA\nMONTADO COMO VOCÊ DEIXOU", Vector3(46.7, Y_2 + 1.262, -19.128), 0.0, 0.066, Color("8a4a3c"), "Oswald").rotation.x = -0.12
	interagir(Vector3(49.0, Y_2 + AY, -19.0), Vector3(2.2, 0.9, 0.6), "QUARTO DA CASA — OLHAR", _ver_quarto_casa)
	# balcão com o microfone
	caixa(Vector3(0.90, 1.0, 2.0), Vector3(44.0, Y_2 + 0.5, -1.6), pbr("dark_wood", 1.0, Color("a07a54")), true)
	caixa(Vector3(0.98, 0.05, 2.1), Vector3(44.0, Y_2 + 1.025, -1.6), pbr("marble_01", 1.4, Color("e0d6c2")), false)
	caixa(Vector3(0.012, 0.05, 2.0), Vector3(43.545, Y_2 + 0.86, -1.6), lat, false)
	placa("ATENDIMENTO", Vector3(43.54, Y_2 + 0.55, -1.6), -PI * 0.5, 0.20, Color("efd9a8"), "Oswald")
	cilindro(0.075, 0.03, Vector3(43.85, Y_2 + 1.065, -1.6), liso(Color("23272c"), 0.4, 0.4), false)
	tubo(PackedVector3Array([Vector3(43.85, Y_2 + 1.07, -1.6), Vector3(43.87, Y_2 + 1.26, -1.6), Vector3(43.80, Y_2 + 1.42, -1.6), Vector3(43.70, Y_2 + 1.46, -1.6)]), 0.009, liso(Color("b9bec2"), 0.3, 0.7), false, true, 8)
	esfera(Vector3(0.042, 0.032, 0.032), Vector3(43.66, Y_2 + 1.465, -1.6), liso(Color("4a4e52"), 0.5, 0.5), false)
	esfera(Vector3(0.010, 0.010, 0.010), Vector3(43.80, Y_2 + 1.09, -1.55), _m_luz(Color("ff4a2a"), 5.0), false)
	modelo("CashRegister_01", Vector3(44.05, Y_2 + 1.05, -2.25), -PI * 0.5, {"alt": 0.36, "colide": ""})
	modelo("f02_corneta_parede", Vector3(36.0, Y_2 + 4.2, -1.6), PI * 0.5, {"alt": 0.40, "colide": ""})
	modelo("f02_corneta_parede", Vector3(48.8, Y_2 + 4.2, 6.0), -PI * 0.5, {"alt": 0.40, "colide": ""})
	for q: Vector3 in [Vector3(36.0, Y_2 + 4.70, -1.6), Vector3(48.8, Y_2 + 4.70, 6.0)]:      # penduradas no forro
		cilindro(0.014, 0.42, q, liso(Color("8a8f94"), 0.4, 0.6), false, Vector3.ZERO, -1.0, "", 8)
	interagir(Vector3(43.35, Y_2 + AY, -1.6), Vector3(0.6, 0.9, 1.3), "ALTO-FALANTE DA LOJA — GRITAR O NOME", _gritar_nome)
	# ele
	_ras = Rasurado.new()
	_ras.som_passo = "step_carpet"
	_ras.passo_m = 0.78
	_ras.altura = 1.88
	_ras.alcance = 1.05
	_ras.frase = "Ele me alcançou no corredor dos móveis. De perto dá pra ver: alguém riscou o rosto dele com força, várias vezes, até não sobrar ninguém."
	_ras.montar(self, "cri_rasurado", Vector3(51.2, Y_2 + 0.03, 18.5), PI)
	_ras.visible = false
	_ras_rosto = _pessoa("cri_rasurado_nome", Vector3(47.6, Y_2 + 0.02, -1.6), -PI * 0.5)
	_ras_rosto.visible = false
	# luz da loja
	for q in [[37.0, -19.0], [37.0, -13.0], [37.0, -7.0], [37.0, -1.0], [37.0, 5.0], [37.0, 11.0], [37.0, 18.5], [43.0, -18.5], [43.0, -12.4], [43.6, -6.4], [44.0, -1.6], [43.0, 5.0], [43.0, 12.0], [43.0, 18.5], [48.4, -16.8], [47.6, -9.6], [49.6, 0.6], [50.0, 6.4], [50.0, 12.0], [50.0, 18.5]]:
		cilindro(0.17, 0.05, Vector3(q[0], Y_2 + 4.87, q[1]), _m_luz(Color("ffe9c8"), 3.0), false)
		_teto_luz(Vector3(q[0], Y_2 + 4.8, q[1]), Color("ffe2ba"), 5.4, 6.6, 58.0)
	_luz_g(Vector3(52.8, Y_2 + 3.6, -10.0), Color("ffe6c4"), 1.0, 8.0)
	for q in [[38.0, -14.0], [46.0, -10.0], [40.0, 4.0], [49.0, 8.0], [40.0, 17.0], [50.0, 18.0]]:
		_luz_g(Vector3(q[0], Y_2 + 3.2, q[1]), Color("ffe6c4"), 0.62, 11.0)
	for i in range(n0, _lg.size()):
		_luz_loja.append(_lg[i])
	for q in [[43.0, 22.74, PI], [32.24, -11.6, PI * 0.5], [54.76, 9.0, -PI * 0.5], [40.0, -22.74, 0.0]]:
		_emerg(Vector3(q[0], Y_2 + 2.9, q[1]), q[2], 1.4, 14.0)
	zona("f13", Vector3(43.5, Y_2 + 2.85, 0.0), Vector3(23.0, 5.7, 46.0), {"piso": "carpet", "eco": [0.34, 0.72, 0.02, 0.5], "amb": "amb_shopping", "amb_db": -26.0})
	_rolantes.append(Fita02Rolante.new().montar(self, Vector3(50.5, Y_2 + 0.02, -4.4), Vector3(50.5, Y_3, -14.7), {"pode": _pode_rolante, "dupla": true}))


func _ver_quarto_casa() -> void:
	main.tocar("papel", -12.0)
	await main.ler("Quarto montado na loja", "Uma cama de casal, criado-mudo com abajur, cômoda, tapete. A parede laranja. O desenho da casa laranja emoldurado do lado da cama.\n\nÉ o quarto da minha casa. Não é parecido: é IGUAL. Até a marca do abajur que eu quebrei aos nove anos e colei com fita.\n\nNuma loja de departamentos, no segundo piso de um shopping que não existe. Alguém montou o meu quarto aqui. Pra me receber? Ou pra me lembrar que eu não tô em casa?", [], {"papel": "papel_branco"})
	main.anotar("quarto_f13", "Loja de departamentos: um quarto montado igual ao meu, com a parede laranja e o desenho da casa.")


func _gritar_nome() -> void:
	if main.trocando or main.capturando or not main.livre():
		return
	if main.marcado("f13_parou"):
		main.legenda("Ele já parou. Não tem ninguém aqui.", 2.8)
		return
	if not main.tem("placa_nome"):
		main.legenda("Eu não sei o nome dele. Ainda não.", 2.8)
		return
	_ras.parar_de_vez()
	for e in _est_loja:
		e.modo = "vitrine"
	main.falas([["Eu li a plaquinha no microfone. O nome dele inteiro. A loja toda repetiu.", 3.0]])
	main.tocar("acerto", -6.0, 0.8)
	await main.esperar(0.1 if main.pressa else 2.4)
	# a loja apaga; quando volta, ele está do outro lado do balcão, sem o rabisco
	_apagar_loja(true)
	main.tocar("disjuntor", -6.0)
	_ras.visible = false
	await main.esperar(0.1 if main.pressa else 0.9)
	_ras_rosto.visible = true
	_apagar_loja(false)
	main.tremer(0.35, 0.6)
	main.falas([["O rabisco saiu. Tinha um homem embaixo.", 2.8], ["Ele olhou pra plaquinha. Leu. Mexeu a boca, como quem confere se ainda sabe dizer.", 3.4]])
	await main.esperar(0.1 if main.pressa else 5.6)
	_apagar_loja(true)
	main.tocar("disjuntor", -10.0)
	await main.esperar(0.1 if main.pressa else 0.7)
	_ras_rosto.visible = false
	_apagar_loja(false)
	main.marcar("f13_parou")
	main.falas([["E foi embora andando, pelo lado certo, feito gente que sabe onde fica a saída.", 3.2]])
	_atualizar_objetivo()


func _apagar_loja(sim: bool) -> void:
	for l: Light3D in _luz_loja:
		if is_instance_valid(l):
			l.visible = not sim
	if main.ambiente != null:
		main.base_ambiente(0.10 if sim else 0.8, 1.05)
		main.fill_luz(0.02 if sim else 0.35)
	for k: String in _mat_luz:
		var m: StandardMaterial3D = _mat_luz[k]
		m.emission_energy_multiplier = 0.0 if sim else float(m.get_meta("brilho", 1.0))


## O Rasurado: anda sem pressa, não para em porta nenhuma, e só o próprio nome segura ele.
class Rasurado extends Fita02Ameaca:
	var espera := 0.0
	var andando := false
	var falou := false

	func comecar(atraso: float) -> void:
		voltar_para_casa()
		rotation.y = PI
		espera = atraso
		andando = true
		falou = false
		visible = true
		animar("pose_2")

	func parar_de_vez() -> void:
		andando = false
		velocity = Vector3.ZERO
		animar("parado")

	func agir(delta: float) -> void:
		if not andando:
			return
		if espera > 0.0:
			espera -= delta
			main.ameaca(0.12)
			return
		if not falou:
			falou = true
			main.tremer(0.3, 0.7)
			main.legenda("Passos de sapato, no carpete. Um dos manequins de terno não é manequim.", 3.4)
		var j: Vector3 = main.player.global_position
		if distancia() < 24.0:
			main.caca()
		else:
			main.ameaca(0.14)                          # longe, mas vindo
		ir_ate(j, 1.95, delta, 0.7)
		animar("andar", 1.05)
		pegar_se_perto(11.0)


# ================================================================= 3º PISO
func _piso3() -> void:
	var m_laje := pbr("concrete_floor_02", 3.2, Color("b4b0a6"))
	var m_terr := pbr("terrazzo_tiles", 2.8, Color("e0d5bd"), {"rug": 0.42})
	var creme := pbr("painted_plaster_wall", 3.0, Color("e6dac0"))
	# lajes (topo 18), com os buracos das escadas rolantes
	for r in [[-55.0, -23.0, -40.0, 23.0], [-40.0, -23.0, -36.0, 5.5], [-40.0, 14.9, -36.0, 23.0], [-40.0, 5.5, -39.4, 14.9], [-36.6, 5.5, -36.0, 14.9], [-36.0, -23.0, 28.0, -20.0], [-36.0, 20.0, 28.0, 23.0], [28.0, 11.8, 32.0, 23.0], [28.0, 0.0, 32.0, 2.4], [28.0, 2.4, 28.7, 11.8], [31.3, 2.4, 32.0, 11.8],
			[28.0, -23.0, 49.4, 0.0], [51.6, -23.0, 55.0, 0.0], [49.4, -23.0, 51.6, -14.9], [49.4, -4.1, 51.6, 0.0], [32.0, 0.0, 55.0, 23.0]]:
		piso(r[0], r[1], r[2], r[3], Y_3, m_laje, 0.3)
	piso(-55.0, -23.0, -40.0, -3.0, Y_3 + 0.02, pbr("laminate_floor_03", 2.4, Color("dcc49c")), 0.02)
	piso(-55.0, -3.0, -40.0, 23.0, Y_3 + 0.02, pbr("square_tiles_03", 2.4, Color("d8cdb6"), {"rug": 0.45}), 0.02)
	for r in [[-40.0, -23.0, -36.0, 5.5], [28.0, 11.8, 32.0, 23.0]]:
		piso(r[0], r[1], r[2], r[3], Y_3 + 0.02, m_terr, 0.02)
	for r in [[28.0, -23.0, 49.4, 0.0], [51.6, -23.0, 55.0, 0.0], [49.4, -23.0, 51.6, -14.9], [49.4, -4.1, 51.6, 0.0]]:
		piso(r[0], r[1], r[2], r[3], Y_3 + 0.02, pbr("concrete_pavers", 2.6, Color("b3a992")), 0.02)
	piso(32.0, 0.0, 55.0, 23.0, Y_3 + 0.02, pbr("dirty_carpet", 2.6, Color("9a5a62")), 0.02)
	# paredes das alas (18 a 26,5; 30 no cinema)
	_parede_y(Vector3(-55, 0, -23), Vector3(-40, 0, -23), Y_3, 8.5, 0.4, creme)
	_parede_y(Vector3(-55, 0, -23), Vector3(-55, 0, 23), Y_3, 8.5, 0.4, creme)
	_parede_y(Vector3(-55, 0, 23), Vector3(-36, 0, 23), Y_3, 8.5, 0.4, creme)
	_parede_y(Vector3(-40, 0, -23), Vector3(-40, 0, 23), Y_3, 8.5, 0.3, creme, [{"em": 7.0, "larg": 2.4, "alt": 2.45}, {"em": 24.5, "larg": 2.4, "alt": 2.45}])
	_parede_y(Vector3(-40, 0, -23), Vector3(-36, 0, -23), Y_3, 8.5, 0.4, creme)
	_parede_y(Vector3(-55, 0, -3), Vector3(-40, 0, -3), Y_3, 8.5, 0.3, creme, [{"em": 8.0, "larg": 2.4, "alt": 2.45}])
	teto(-55.0, -23.0, -40.0, 23.0, 25.0, _mt(pbr("concrete_panels", 3.2, Color("bdb6a6"))), 0.3)
	teto(-40.0, -23.0, -36.0, 23.0, 25.0, _mt(pbr("concrete_panels", 3.0, Color("c9c1ae"))), 0.25)
	var m_rail := liso(Color("b8904a"), 0.28, 0.78)
	var m_gv: StandardMaterial3D = _vidro_claro()
	for g in [[-36, -20, -36, 5.5], [-40, 5.5, -38.95, 5.5], [-37.05, 5.5, -36, 5.5]]:
		guarda(Vector3(g[0], Y_3, g[1]), Vector3(g[2], Y_3, g[3]), m_rail, m_gv)
	# galeria leste e caixa do cinema
	_parede_y(Vector3(32, 0, 0), Vector3(32, 0, 23), Y_3, 12.0, 0.3, creme, [{"em": 17.0, "larg": 2.4, "alt": 2.45}])
	_parede_y(Vector3(32, 0, 0), Vector3(55, 0, 0), Y_3, 12.2, 0.4, creme)
	_parede_y(Vector3(55, 0, 0), Vector3(55, 0, 23), Y_3, 12.0, 0.4, creme)
	_parede_y(Vector3(55, 0, 23), Vector3(28, 0, 23), Y_3, 12.0, 0.4, creme)
	_parede_y(Vector3(28, 0, 0), Vector3(28, 0, 11.8), Y_3, 8.0, 0.3, creme)
	_parede_y(Vector3(28, 0, 0), Vector3(32, 0, 0), Y_3, 12.2, 0.4, creme)
	teto(32.0, 3.8, 55.0, 23.0, 24.2, _mt(liso(Color("17151a"), 0.9)), 0.3)
	teto(32.0, 0.0, 55.0, 3.8, 24.2, _mt(liso(Color("5a2430"), 0.8)), 0.3)
	teto(28.0, 0.0, 32.0, 23.0, 26.0, _mt(pbr("concrete_panels", 3.0, Color("c9c1ae"))), 0.25)
	for g in [[28, 12.2, 28, 22.8], [28, 11.8, 28.95, 11.8], [31.05, 11.8, 32, 11.8]]:
		guarda(Vector3(g[0], Y_3, g[1]), Vector3(g[2], Y_3, g[3]), m_rail, m_gv)
	# nomes sobre as portas
	for q in [[-39.82, -16.0, PI * 0.5, 4.2, "BRINQUEDOS", "e0a52e", 0.46, "LuckiestGuy", "7a2a1a"], [-39.82, 1.5, PI * 0.5, 5.4, "PRAÇA DE ALIMENTAÇÃO", "d0682e", 0.40, "Oswald", "fff0cc"]]:
		var em := Vector3(q[0], Y_3 + 3.0, q[1])
		caixa(Vector3(0.16, 0.78, q[3]), em, liso(Color(q[5]), 0.35), false)
		for y: float in [-0.39, 0.39]:
			caixa(Vector3(0.20, 0.03, float(q[3]) + 0.04), em + Vector3(0, y, 0), m_rail, false)
		_letreiro(q[4], em + Vector3(0.11, 0, 0), q[2], q[6], Color(q[8]), q[7], 0.05)
	for z in [-20.6, -10.6, -6.4]:
		_vitrine(Vector3(-39.32, Y_3 + 0.02, z), PI * 0.5, 20 + int(absf(z)) % 7, ["f02_maneq_4", "f02_maneq_1", "f02_maneq_2"][int(absf(z)) % 3])
	for z in [-18.0, -12.6, -7.2, -1.8, 3.6]:
		cilindro(0.17, 0.05, Vector3(-38.0, 24.98, z), _m_luz(Color("ffe9c8"), 3.0), false)
		_teto_luz(Vector3(-38.0, 24.9, z), Color("ffe6c0"), 9.0, 8.4, 52.0)
	for z in [2.0, 7.4, 14.0, 20.0]:
		cilindro(0.17, 0.05, Vector3(30.0, 25.98, z), _m_luz(Color("ffe9c8"), 3.0), false)
		_teto_luz(Vector3(30.0, 25.9, z), Color("ffe6c0"), 9.0, 9.2, 50.0)
	_emerg(Vector3(-39.78, Y_3 + 4.4, -3.6), PI * 0.5, 1.3, 14.0)
	_emerg(Vector3(31.78, Y_3 + 4.2, 13.0), -PI * 0.5, 1.3, 14.0)
	_praca_f14()
	_cinema_f15()
	_brinquedos_f17()
	_terraco_f18()


func _praca_f14() -> void:
	var h := 7.0
	# doze lanchonetes: seis a oeste, quatro ao sul, duas ao norte
	var k := 0
	for q in [[-54.78, 0.4, PI * 0.5], [-54.78, 4.0, PI * 0.5], [-54.78, 7.6, PI * 0.5], [-54.78, 11.2, PI * 0.5], [-54.78, 14.8, PI * 0.5], [-54.78, 18.4, PI * 0.5], [-51.2, 22.78, PI], [-48.0, 22.78, PI], [-44.8, 22.78, PI], [-41.8, 22.78, PI], [-51.2, -2.83, 0.0], [-42.4, -2.83, 0.0]]:
		_lanchonete(Vector3(q[0], Y_3 + 0.02, q[1]), q[2], k)
		k += 1
	# mesas com quatro cadeiras presas, e bandejas de quem levantou e não voltou
	var ts: Array[Transform3D] = []
	var bd: Array[Transform3D] = []
	for z in [3.6, 6.4, 9.2, 12.0, 15.2, 18.0]:
		for x in [-50.6, -48.0, -44.8, -42.0]:
			if z > 7.0 and z < 14.0 and x > -49.0 and x < -44.0:
				continue
			var p := Vector3(x, Y_3 + 0.02, z)
			ts.append(Transform3D(Basis.IDENTITY, p))
			if int(absf(x * 3.0 + z * 5.0)) % 3 != 0:
				bd.append(Transform3D(Basis(Vector3.UP, sin(x + z) * 0.6), p + Vector3(0.05, 0.762, 0.08)))
	espalhar("f02_mesa_praca", ts, {})
	espalhar("f02_bandeja", bd, {})
	for t in ts:
		var cf := CylinderShape3D.new()
		cf.radius = 0.74
		cf.height = 0.9
		solido(cf, Transform3D(Basis.IDENTITY, t.origin + Vector3(0, 0.45, 0)))
	# pendentes por cima das mesas
	for z in [5.0, 10.6, 16.6]:
		for x in [-49.4, -43.2]:
			fio(Vector3(x, Y_3 + h, z), Vector3(x, Y_3 + 3.5, z), 0.0, 0.012, liso(Color("23272c"), 0.5))
			cilindro(0.46, 0.34, Vector3(x, Y_3 + 3.36, z), liso(Color("d0682e"), 0.4, 0.1), false, Vector3.ZERO, 0.12)
			esfera(Vector3(0.12, 0.12, 0.12), Vector3(x, Y_3 + 3.20, z), _m_luz(Color("ffe2b0"), 4.0), false)
			_teto_luz(Vector3(x, Y_3 + 3.12, z), Color("ffd9a0"), 5.5, 4.6, 68.0)
	# a padaria fechada, no meio
	var mad := pbr("raw_plank_wall", 1.6, Color("c9986a"))
	caixa(Vector3(4.6, 3.0, 3.2), Vector3(-46.4, Y_3 + 1.5, 10.5), pbr("painted_plaster_wall", 2.0, Color("e6cfa0")), true)
	caixa(Vector3(4.62, 0.9, 3.22), Vector3(-46.4, Y_3 + 0.47, 10.5), mad, false)
	caixa(Vector3(3.7, 1.75, 0.06), Vector3(-46.4, Y_3 + 1.98, 12.12), pbr("painted_metal_shutter", 1.2, Color("c9cdd0")), false)
	for s: float in [-1.92, 1.92]:
		caixa(Vector3(0.14, 1.95, 0.16), Vector3(-46.4 + s, Y_3 + 1.98, 12.14), mad, false)
	for i in 12:
		caixa(Vector3(0.385, 0.03, 1.05), Vector3(-46.4 - 2.12 + i * 0.385, Y_3 + 3.02 + 0.002 * (i % 2), 12.62), liso(Color("a8322e") if i % 2 == 0 else Color("f4ead2"), 0.8), false, Vector3(0.36, 0, 0))
	_toldo(Vector3(-46.4, Y_3 + 3.02, 8.90), PI, 4.6)
	_toldo(Vector3(-44.1, Y_3 + 3.02, 10.5), PI * 0.5, 3.2)
	_toldo(Vector3(-48.7, Y_3 + 3.02, 10.5), -PI * 0.5, 3.2)
	quadro("sho2_padaria.jpg", Vector3(-46.4, Y_3 + 1.92, 8.885), PI, Vector2(3.30, 1.54), {"brilho": 0.12})
	for q in [[Vector3(3.44, 0.08, 0.06), Vector3(0, 0.80, 0)], [Vector3(3.44, 0.08, 0.06), Vector3(0, -0.80, 0)], [Vector3(0.08, 1.60, 0.06), Vector3(1.69, 0, 0)], [Vector3(0.08, 1.60, 0.06), Vector3(-1.69, 0, 0)]]:
		caixa(q[0], Vector3(-46.4, Y_3 + 1.92, 8.875) + (q[1] as Vector3), mad, false)
	caixa(Vector3(0.05, 1.30, 1.6), Vector3(-44.09, Y_3 + 1.85, 10.9), _m_luz(Color("ffcf8a"), 1.3), false)      # alguém deixou a luz acesa lá dentro
	for i in 15:
		caixa(Vector3(0.03, 0.078, 1.62), Vector3(-44.06, Y_3 + 1.24 + i * 0.0885, 10.9), liso(Color("e0d2b0"), 0.6), false, Vector3(0, 0, 0.45))
	for q in [[Vector3(0.09, 1.50, 0.09), Vector3(0, 0, 0.85)], [Vector3(0.09, 1.50, 0.09), Vector3(0, 0, -0.85)], [Vector3(0.09, 0.09, 1.8), Vector3(0, 0.71, 0)], [Vector3(0.14, 0.07, 1.9), Vector3(0.03, -0.71, 0)]]:
		caixa(q[0], Vector3(-44.07, Y_3 + 1.86, 10.9) + (q[1] as Vector3), mad, false)
	quadro("cj_calendario.jpg", Vector3(-44.085, Y_3 + 1.85, 9.45), PI * 0.5, Vector2(0.56, 0.80))
	quadro("sho2_padaria.jpg", Vector3(-48.715, Y_3 + 1.92, 10.5), -PI * 0.5, Vector2(2.6, 1.21), {"brilho": 0.12})
	interagir(Vector3(-46.4, Y_3 + AY + 0.4, 8.5), Vector3(3.0, 1.4, 0.7), "PAINEL DA PADARIA — LER", func() -> void:
		main.falas([["“Abrimos todo domingo.”", 2.2], ["“Aqui nunca é domingo.” Alguém escreveu isso embaixo.", 3.0]]))
	caixa(Vector3(4.7, 0.70, 0.16), Vector3(-46.4, Y_3 + 3.62, 12.05), mad, false)
	_letreiro("PADARIA", Vector3(-46.4, Y_3 + 3.62, 12.15), 0.0, 0.48, Color("ffe2a8"), "Pacifico")
	caixa(Vector3(0.62, 0.30, 0.02), Vector3(-45.4, Y_3 + 1.9, 12.17), liso(Color("f6f0dc"), 0.6), false, Vector3(0, 0, -0.05))
	placa("FECHADA", Vector3(-45.4, Y_3 + 1.9, 12.185), 0.0, 0.15, Color("a8322e"), "Oswald")
	caixa(Vector3(4.2, 0.07, 0.62), Vector3(-46.4, Y_3 + 1.06, 12.42), pbr("dark_wood", 1.0, Color("c89a68")), true)
	var fv := Node3D.new()
	add_child(fv)
	fv.position = Vector3(-46.5, Y_3 + 1.10, 12.5)
	fv.rotation.y = 0.08
	_pe(fv, _cubo(), _tm(Basis.IDENTITY, Vector3(0, 0.003, 0), Vector3(0.23, 0.004, 0.31)), liso(Color("f3ecd8"), 0.9))
	for i in 7:
		_pe(fv, _cubo(), _tm(Basis.IDENTITY, Vector3(-0.02 if i % 2 else 0.0, 0.0058, -0.12 + i * 0.036), Vector3(0.14 if i % 2 else 0.18, 0.0008, 0.0035 if i > 0 else 0.016)), liso(Color("5a5a58"), 0.9))
	caixa(Vector3(0.010, 0.010, 0.17), Vector3(-46.32, Y_3 + 1.106, 12.52), liso(Color("e0ae24"), 0.5), false, Vector3(0, 0.5, 0))
	interagir(Vector3(-46.6, Y_3 + AY, 13.0), Vector3(1.6, 0.9, 0.55), "PADARIA FECHADA — OLHAR", _ver_padaria)
	for q in [[-41.0, 21.0, -PI * 0.5], [-53.0, 21.4, PI * 0.75]]:
		modelo("f02_lixeira", Vector3(q[0], Y_3 + 0.02, q[1]), q[2], {"colide": "caixa"})
	for q in [[-51.6, 5.0], [-51.6, 13.0], [-47.0, 1.0], [-42.4, 5.0], [-42.4, 13.0], [-47.0, 20.0]]:
		_teto_luz(Vector3(q[0], Y_3 + h - 0.2, q[1]), Color("ffe4bc"), 7.0, 8.6, 58.0)
		cilindro(0.20, 0.05, Vector3(q[0], Y_3 + h - 0.04, q[1]), _m_luz(Color("ffe9c8"), 3.0), false)
	for q in [[-50.0, 4.0], [-43.5, 16.0]]:
		_luz_g(Vector3(q[0], Y_3 + 4.6, q[1]), Color("ffe4bc"), 0.70, 13.0)
	_emerg(Vector3(-40.24, Y_3 + 3.6, 8.0), -PI * 0.5, 1.6, 16.0)
	_emerg(Vector3(-46.0, Y_3 + 5.0, 22.74), PI, 1.5, 16.0)
	_emerg(Vector3(-47.0, Y_3 + 4.4, -2.76), 0.0, 1.5, 15.0)
	zona("f14", Vector3(-47.5, Y_3 + 4.2, 10.0), Vector3(15.0, 8.5, 26.0), {"piso": "tile", "eco": [0.66, 0.48, 0.06, 0.8], "amb": "amb_shopping", "amb_db": -20.0})
	zona("f14b", Vector3(-38.0, Y_3 + 3.2, -9.0), Vector3(4.0, 6.5, 28.0), {"piso": "tile", "eco": [0.5, 0.5, 0.06, 0.7], "amb": "amb_shopping", "amb_db": -21.0})


## Toldo listrado: c = meio da beirada de cima, na face da parede; a frente é +Z girado por yaw.
func _toldo(c: Vector3, yaw: float, larg: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var n := int(larg / 0.385)
	var w := larg / n
	for i in n:
		var m := liso(Color("a8322e") if i % 2 == 0 else Color("f4ead2"), 0.8)
		caixa(Vector3(w, 0.03, 0.85), c + b * Vector3((i - (n - 1) * 0.5) * w, 0.002 * (i % 2), 0.40), m, false, Vector3(0.36, yaw, 0))
		caixa(Vector3(w, 0.16, 0.02), c + b * Vector3((i - (n - 1) * 0.5) * w, -0.225, 0.795), m, false, Vector3(0, yaw, 0))


## Lanchonete encostada na parede. c = meio, no chão, na face da parede.
func _lanchonete(c: Vector3, yaw: float, k: int) -> void:
	var b := Basis(Vector3.UP, yaw)
	var g := Vector3(0, yaw, 0)
	modelo("f02_fundo_lanche", c + b * Vector3(0, 0, 0.32), yaw, {"colide": "caixa"})
	modelo("f02_balcao_lanche", c + b * Vector3(0, 0, 1.62), yaw, {"colide": "caixa"})
	caixa(Vector3(2.96, 1.25, 0.03), c + b * Vector3(0, 2.0, 0.02), pbr("square_tiles", 0.8, Color("f0e8d4"), {"rug": 0.35}), false, g)
	caixa(Vector3(3.0, 0.92, 0.12), c + b * Vector3(0, 2.96, 1.06), liso(Color("23272c"), 0.4), false, g)
	_painel("res://assets/fita02/tex/sho_menu_%02d.jpg" % (k + 1), c + b * Vector3(0, 2.96, 1.125), yaw, Vector2(2.9, 0.816), 1.0)
	caixa(Vector3(3.0, 0.05, 1.1), c + b * Vector3(0, 2.50, 0.55), liso(Color("d9d2c0"), 0.6), false, g)
	for s: float in [-1.49, 1.49]:
		caixa(Vector3(0.05, 2.9, 1.1), c + b * Vector3(s, 1.45, 0.55), liso(Color("cfc6b2"), 0.6), false, g)
	_luminaria(Vector3(2.4, 0.03, 0.14), c + b * Vector3(0, 2.46, 0.62), Color("fff0d0"), yaw, 2.8)
	if k % 2 == 0:
		_teto_luz(c + b * Vector3(1.4, 2.4, 0.9), Color("ffe8c4"), 3.2, 3.4, 74.0)


func _ver_padaria() -> void:
	main.tocar("papel", -12.0)
	await main.ler("Padaria fechada", "A persiana está fechada e tem um cartaz: “PADARIA — FECHADA”. Cheiro de pão não tem. Cheiro de pó.\n\nEm cima do balcão, um formulário de seguro de vida em branco, com o cabeçalho da T.U.R.:\n\n    Nome: ______\n    Beneficiário: ______\n    Setor: ______\n\nO campo do nome e o do beneficiário estão vazios. O do setor já está preenchido, a lápis, com a letra dela: “PADARIA DA AURORA”.\n\nMinha mãe. O beneficiário é a minha mãe.", [], {"papel": "papel_pautado", "letra": "mao"})
	main.anotar("padaria_f14", "Praça de alimentação: padaria fechada no meio, formulário de seguro em branco com o beneficiário já preenchido: a padaria da Aurora.")


func _cinema_f15() -> void:
	var lat := liso(Color("b8904a"), 0.26, 0.80)
	var vinho := pbr("velour_velvet", 1.4, Color("8a2e3a"))
	var escuro := pbr("velour_velvet", 1.4, Color("4a2a36"))
	var creme := liso(Color("e8d6b4"), 0.7)
	# --- foyer: painéis de madeira, letreiro de lâmpadas, bilheteria, pipoca
	caixa(Vector3(22.7, 1.1, 0.04), Vector3(43.5, Y_3 + 0.57, 0.23), pbr("dark_wood", 1.0, Color("9a6a48")), false)
	caixa(Vector3(22.7, 0.05, 0.07), Vector3(43.5, Y_3 + 1.13, 0.24), lat, false)
	caixa(Vector3(22.7, 4.9, 0.03), Vector3(43.5, Y_3 + 3.6, 0.215), liso(Color("6a2a34"), 0.7), false)
	caixa(Vector3(8.6, 1.5, 0.20), Vector3(46.0, Y_3 + 4.3, 0.34), liso(Color("23181c"), 0.35), false)
	_letreiro("CINE 3 SALAS", Vector3(46.0, Y_3 + 4.3, 0.45), 0.0, 0.92, Color("ffdf9a"), "Limelight", 0.10)
	var lamp: Array[Transform3D] = []
	for i in 35:
		for y: float in [-0.68, 0.68]:
			lamp.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.045), Vector3(41.84 + i * 0.245, Y_3 + 4.3 + y, 0.47)))
	for i in 5:
		for x: float in [-4.2, 4.2]:
			lamp.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.045), Vector3(46.0 + x, Y_3 + 3.78 + i * 0.26, 0.47)))
	var es := SphereMesh.new()
	es.radius = 1.0
	es.height = 2.0
	es.radial_segments = 10
	es.rings = 6
	repetir(es, lamp, _m_luz(Color("ffdca0"), 4.0))
	caixa(Vector3(2.8, 1.05, 0.75), Vector3(33.9, Y_3 + 0.545, 0.80), vinho, true)
	caixa(Vector3(2.9, 0.05, 0.85), Vector3(33.9, Y_3 + 1.09, 0.80), pbr("marble_01", 1.2, Color("e0d6c2")), false)
	caixa(Vector3(2.8, 1.1, 0.012), Vector3(33.9, Y_3 + 1.68, 1.10), vidro(Color(0.75, 0.85, 0.85, 0.14)), false, Vector3.ZERO, "vidro")
	caixa(Vector3(2.96, 0.50, 0.30), Vector3(33.9, Y_3 + 2.48, 0.98), liso(Color("23181c"), 0.35), false)
	_letreiro("BILHETERIA", Vector3(33.9, Y_3 + 2.48, 1.14), 0.0, 0.32, Color("ffdf9a"), "Oswald", 0.04)
	for s: float in [-1.36, 1.36]:
		caixa(Vector3(0.07, 1.2, 0.07), Vector3(33.9 + s, Y_3 + 1.68, 1.10), lat, false)
	caixa(Vector3(2.0, 0.95, 0.70), Vector3(38.6, Y_3 + 0.495, 0.75), vinho, true)
	caixa(Vector3(2.1, 0.05, 0.80), Vector3(38.6, Y_3 + 0.99, 0.75), pbr("marble_01", 1.2, Color("e0d6c2")), false)
	modelo("arc_popcorn_machine", Vector3(38.2, Y_3 + 1.01, 0.70), 0.0, {"alt": 0.95, "colide": ""})
	for i in 6:
		cilindro(0.050, 0.17, Vector3(38.86 + (i % 3) * 0.13, Y_3 + 1.10, 0.62 + (i / 3) * 0.14), liso(Color("f4ead2") if i % 2 else Color("c23a30"), 0.6), false, Vector3.ZERO, 0.066)
	# passadeira, cordas de veludo, cartazes acesos
	caixa(Vector3(20.6, 0.014, 2.0), Vector3(44.0, Y_3 + 0.03, 2.2), vinho, false)
	caixa(Vector3(2.0, 0.014, 18.6), Vector3(34.0, Y_3 + 0.03, 13.4), vinho, false)
	for x in [41.6, 43.4, 51.0, 52.8]:
		cilindro(0.15, 0.03, Vector3(x, Y_3 + 0.045, 1.0), lat, false)
		cilindro(0.022, 0.94, Vector3(x, Y_3 + 0.50, 1.0), lat, false)
		esfera(Vector3(0.042, 0.042, 0.042), Vector3(x, Y_3 + 0.99, 1.0), lat, false)
	for x in [41.6, 51.0]:
		fio(Vector3(x, Y_3 + 0.90, 1.0), Vector3(x + 1.8, Y_3 + 0.90, 1.0), 0.24, 0.024, liso(Color("a8323e"), 0.7))
	for q in [[32.2, 5.4, PI * 0.5, 1], [32.2, 8.0, PI * 0.5, 2], [32.2, 10.6, PI * 0.5, 3], [32.2, 13.2, PI * 0.5, 4], [35.83, 7.0, -PI * 0.5, 2], [35.83, 12.0, -PI * 0.5, 1], [35.83, 17.0, -PI * 0.5, 4], [35.83, 21.0, -PI * 0.5, 3]]:
		var b := Basis(Vector3.UP, q[2])
		var em := Vector3(q[0], Y_3 + 1.95, q[1])
		caixa(Vector3(1.28, 1.86, 0.07), em, lat, false, Vector3(0, q[2], 0))
		_painel("res://assets/fita02/tex/sho_cine_%d.jpg" % int(q[3]), em + b * Vector3(0, 0, 0.042), q[2], Vector2(1.16, 1.74), 1.0)
	# --- paredes das salas
	_parede_y(Vector3(36, 0, 3.8), Vector3(55, 0, 3.8), Y_3, 6.2, 0.25, escuro, [{"em": 3.1, "larg": 1.6, "alt": 2.7}, {"em": 9.6, "larg": 1.6, "alt": 2.7}, {"em": 15.9, "larg": 1.6, "alt": 2.7}])
	for x in [36.0, 42.4, 48.8]:
		_parede_y(Vector3(x, 0, 3.8), Vector3(x, 0, 23.0), Y_3, 6.2, 0.25, escuro)
	for si in 3:
		var cx: float = [39.2, 45.6, 51.9][si]
		var px: float = [39.1, 45.6, 51.9][si]
		# número da sala, aceso
		caixa(Vector3(1.9, 0.52, 0.10), Vector3(px, Y_3 + 3.05, 3.62), liso(Color("23181c"), 0.35), false)
		_letreiro("SALA %d" % (si + 1), Vector3(px, Y_3 + 3.05, 3.555), PI, 0.32, Color("ffdf9a"), "Limelight", 0.04)
		for s: float in [-0.86, 0.86]:
			caixa(Vector3(0.12, 2.72, 0.34), Vector3(px + s, Y_3 + 1.37, 3.8), lat, false)
		# tela, moldura preta, cortina dos dois lados
		var fm := ShaderMaterial.new()
		fm.shader = load("res://shaders/fita02/filme.gdshader")
		fm.set_shader_parameter("forca", 1.7 if si == 1 else 0.5)
		if si == 1:
			fm.set_shader_parameter("imagem", load("res://assets/fita02/tex/sho_fita_1.jpg") if ResourceLoader.exists("res://assets/fita02/tex/sho_fita_1.jpg") else null)
			_filme_mat = fm
		else:
			fm.set_shader_parameter("imagem", _branco())
		_mat_tela.append(fm)
		var q := QuadMesh.new()
		q.size = Vector2(4.9, 2.756)
		malha(q, Transform3D(Basis(Vector3.UP, PI), Vector3(cx, Y_3 + 2.35, 22.52)), fm).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		caixa(Vector3(5.2, 3.05, 0.06), Vector3(cx, Y_3 + 2.35, 22.58), liso(Color("0b0a0d"), 0.9), false)
		caixa(Vector3(6.0, 0.55, 1.1), Vector3(cx, Y_3 + 0.28, 22.1), pbr("dark_wood", 1.0, Color("7a5238")), true)
		for s: float in [-2.72, 2.72]:
			pano(Vector2(0.85, 4.6), Vector3(cx + s, Y_3 + 4.75, 22.30), PI, null, {"cor": Color("8a2e3a"), "dobras": 0.07, "atravessa": 0.05, "forca": 0.012})
		pano(Vector2(6.0, 0.62), Vector3(cx, Y_3 + 4.80, 22.22), PI, null, {"cor": Color("8a2e3a"), "dobras": 0.07, "atravessa": 0.05, "forca": 0.012})
		# poltronas
		var pol: Array[Transform3D] = []
		for r in 8:
			for c in 5:
				pol.append(Transform3D(Basis.IDENTITY, Vector3(cx - 1.24 + c * 0.62, Y_3 + 0.02, 8.0 + r * 1.22)))
			bloqueio(Vector3(3.1, 0.9, 0.55), Vector3(cx, Y_3 + 0.45, 8.0 + r * 1.22))
		espalhar("f02_poltrona", pol, {})
		# passadeira, luz de degrau, arandelas
		for s: float in [-2.35, 2.35]:
			caixa(Vector3(0.95, 0.012, 16.0), Vector3(cx + s, Y_3 + 0.03, 13.0), vinho, false)
			for r in 7:
				caixa(Vector3(0.02, 0.03, 0.16), Vector3(cx + s * 1.21, Y_3 + 0.16, 7.0 + r * 2.0), _m_luz(Color("ffb45a"), 2.6), false)
			for z in [8.6, 14.6]:
				caixa(Vector3(0.07, 0.62, 0.20), Vector3(cx + s * 1.30, Y_3 + 2.5, z), lat, false)
				var la := foco(Vector3(cx + s * 1.18, Y_3 + 2.4, z), Vector3(cx + s * 1.30, Y_3 + 5.6, z), Color("ffb060"), 1.9, 4.0, 46.0, false)
				la.visible = false
				_lg.append(la)
		for z in [6.0, 12.4, 18.8]:
			_teto_luz(Vector3(cx, Y_3 + 6.0, z), Color("ffcf98") if si != 1 else Color("c8b0a0"), 2.6 if si != 1 else 1.4, 7.4, 62.0)
		var clarao := luz(Vector3(cx, Y_3 + 2.4, 21.0), Color("fff0d4") if si == 1 else Color("cfd6e6"), 2.2 if si == 1 else 0.7, 9.0)
		clarao.visible = false
		_lg.append(clarao)
		# cabine: janelinha e o facho
		caixa(Vector3(0.44, 0.30, 0.05), Vector3(cx, Y_3 + 4.4, 3.96), liso(Color("0b0a0d"), 0.6), false)
		caixa(Vector3(0.16, 0.12, 0.02), Vector3(cx, Y_3 + 4.4, 3.995), _m_luz(Color("fff4dc"), 9.0 if si == 1 else 2.0), false)
		if si == 1:
			_nos_on.append(_facho(Vector3(cx, Y_3 + 4.4, 4.05), Vector3(cx, Y_3 + 2.35, 22.4), Vector2(4.9, 2.756)))
	# sala 3: a plateia
	var pl := []
	for q in [[0, 0], [1, 3], [2, 1], [3, 4], [4, 2], [5, 0], [5, 3], [6, 1], [7, 2]]:
		pl.append(Vector3(51.9 - 1.24 + int(q[1]) * 0.62, Y_3 + 0.02, 8.0 + int(q[0]) * 1.22 + 0.42))
	for i in pl.size():
		modelo(["f02_maneq_2", "f02_maneq_4", "f02_maneq_1", "f02_maneq_3"][i % 4], pl[i], sin(i * 2.0) * 0.1, {"colide": ""})
	interagir(Vector3(45.6, Y_3 + AY, 5.6), Vector3(1.6, 0.9, 0.55), "SALA 2 — ASSISTIR", _ver_sala2)
	# --- luz do foyer
	for x in [34.0, 38.6, 43.5, 48.4, 53.0]:
		cilindro(0.30, 0.10, Vector3(x, Y_3 + 6.12, 2.0), lat, false)
		cilindro(0.25, 0.05, Vector3(x, Y_3 + 6.05, 2.0), _m_luz(Color("ffe2b0"), 3.0), false)
		_teto_luz(Vector3(x, Y_3 + 5.98, 2.0), Color("ffd8a0"), 7.0, 7.4, 64.0)
	for z in [8.0, 13.4, 19.0]:
		cilindro(0.25, 0.05, Vector3(34.0, Y_3 + 6.05, z), _m_luz(Color("ffe2b0"), 3.0), false)
		_teto_luz(Vector3(34.0, Y_3 + 5.98, z), Color("ffd8a0"), 6.0, 7.4, 58.0)
	for x in [36.5, 44.0, 51.5]:
		_luz_g(Vector3(x, Y_3 + 3.4, 2.4), Color("ffd8a0"), 0.55, 9.0)
	for q in [[43.5, 3.62, PI], [32.24, 20.6, PI * 0.5]]:
		_emerg(Vector3(q[0], Y_3 + 3.9, q[1]), q[2], 1.4, 14.0)
	for x in [39.2, 45.6, 51.9]:
		_emerg(Vector3(x, Y_3 + 3.6, 4.0), 0.0, 1.0, 13.0)
	zona("f15", Vector3(42.0, Y_3 + 4.0, 11.5), Vector3(28.0, 8.5, 23.0), {"piso": "carpet", "eco": [0.5, 0.55, 0.02, 0.65], "amb": "amb_shopping", "amb_db": -26.0})


static func _branco() -> Texture2D:
	var im := Image.create(8, 8, false, Image.FORMAT_RGB8)
	im.fill(Color(0.82, 0.84, 0.86))
	return ImageTexture.create_from_image(im)


## Facho do projetor: tronco de pirâmide que some nas beiradas.
func _facho(a: Vector3, b: Vector3, tam: Vector2) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 5
	for k in n:                                   # folhas verticais e horizontais cruzadas
		for eixo in 2:
			var t := (k + 0.5) / n * 2.0 - 1.0
			var v := [Vector3(0, 0, 0), Vector3(0, 0, 0), Vector3(tam.x * 0.5 * (t if eixo == 0 else 1.0), tam.y * 0.5 * (1.0 if eixo == 0 else t), 0), Vector3(tam.x * 0.5 * (t if eixo == 0 else -1.0), tam.y * 0.5 * (-1.0 if eixo == 0 else t), 0)]
			var u := [Vector2(0.5, 0), Vector2(0.5, 0), Vector2(1, 1), Vector2(0, 1)]
			for i: int in [0, 2, 3]:
				st.set_uv(u[i])
				st.add_vertex((a if i < 2 else b) + v[i])
	var m := ShaderMaterial.new()
	var s := Shader.new()
	s.code = "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;\nvoid fragment() {\n\tfloat pulso = 0.88 + 0.12 * sin(TIME * 41.0) * sin(TIME * 13.0);\n\tfloat borda = smoothstep(0.0, 0.18, UV.x) * smoothstep(1.0, 0.82, UV.x);\n\tALBEDO = vec3(1.0, 0.94, 0.82) * 0.014 * pulso * mix(1.0, borda, UV.y) * (1.0 - UV.y * 0.75);\n}\n"
	m.shader = s
	var mi := malha(st.commit(), Transform3D.IDENTITY, m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _ver_sala2() -> void:
	main.tocar("tecla", -10.0)
	await main.ler("Sala 2 — o que a câmera gravou", "Na sala 2 a tela está acesa. Passa a minha fita, em ordem, do jeito que a câmera gravou:\n\nO pátio com o céu pintado. A vila com as janelas acesas. As piscinas. O fliperama. A escola de noite.\n\nE no meio das imagens, uma que eu não tirei: o mesmo pátio, o mesmo ângulo — e eu, de costas, parada embaixo do céu pintado. Alguém tirou essa foto de trás de mim.\n\nEu estava sozinha. A câmera estava na minha mão. Mas a foto está ali, gravada, entre as outras.", range(1, 7).map(func(k: int) -> String: return "res://assets/fita02/tex/sho_fita_%d.jpg" % k), {"papel": "papel_branco"})
	main.anotar("cinema_f15", "Cinema, sala 2: a minha fita, em ordem. Numa das imagens, tirada por outra pessoa, eu apareço de costas no pátio.")


func _brinquedos_f17() -> void:
	var mad := pbr("plywood", 1.1, Color("e0b478"))
	var cores := [Color("c8483c"), Color("d8a233"), Color("3f78a8"), Color("5a9457"), Color("8a5c9c")]
	var h := 7.0
	# faixas de cor, bandeirolas e o nome da loja por dentro
	for i in 5:
		caixa(Vector3(0.02, 0.36, 19.6), Vector3(-54.78, Y_3 + 2.6 + i * 0.36, -13.0), liso(cores[i], 0.6), false)
		caixa(Vector3(14.6, 0.36, 0.02), Vector3(-47.5, Y_3 + 2.6 + i * 0.36, -22.78), liso(cores[i], 0.6), false)
	_letreiro("BRINQUEDOS", Vector3(-47.5, Y_3 + 5.4, -22.74), 0.0, 1.0, Color("ffe08a"), "LuckiestGuy", 0.12)
	for k in 3:
		var z0 := -20.0 + k * 6.0
		var ant := Vector3(-54.6, Y_3 + 5.2, z0)
		for i in range(1, 15):
			var t := i / 14.0
			var p := Vector3(lerpf(-54.6, -40.3, t), Y_3 + 5.2 - sin(t * PI) * 0.7, z0)
			fio(ant, p, 0.0, 0.006, liso(Color("efe6cf"), 0.7))
			var pr := PrismMesh.new()
			pr.size = Vector3(0.34, 0.40, 0.006)
			malha(pr, Transform3D(Basis(Vector3.RIGHT, PI), (ant + p) * 0.5 - Vector3(0, 0.21, 0)), liso(cores[(i + k) % 5], 0.8))
			ant = p
	# prateleiras cheias, em volta e no meio
	var ps: Array[Transform3D] = []
	for i in 7:
		ps.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-54.55, Y_3 + 0.02, -21.6 + i * 1.64)))
	for i in 5:
		ps.append(Transform3D(Basis.IDENTITY, Vector3(-52.6 + i * 1.64, Y_3 + 0.02, -22.5)))
	for i in 3:
		ps.append(Transform3D(Basis(Vector3.UP, PI), Vector3(-43.6 + i * 1.64 - 1.0, Y_3 + 0.02, -3.45)))
	espalhar("f02_prat_brinquedo", ps, {"colide": "caixa"})
	_colecao(Vector3(-42.35, Y_3 + 0.02, -9.0))
	# montes de ursos, bolas, trenzinho no chão, cavalinhos
	var ur: Array[Transform3D] = []
	for i in 26:
		var a := i * 2.4
		var rr := 0.95 * sqrt((i % 13) / 13.0)
		ur.append(Transform3D(Basis(Vector3.UP, a * 1.3) * Basis(Vector3.RIGHT, -0.25 + 0.5 * absf(sin(i * 1.7))), Vector3(-52.2 + cos(a) * rr, Y_3 + 0.04 + (0.32 if i >= 13 else 0.0), -7.2 + sin(a) * rr * (0.7 if i >= 13 else 1.0))))
	espalhar("f02_urso", ur, {})
	bloqueio(Vector3(1.9, 0.9, 1.9), Vector3(-52.2, Y_3 + 0.45, -7.2))
	for i in 9:
		modelo("f02_bola_praia", Vector3(-41.4 + (i % 3) * 0.42 - 0.2, Y_3 + 0.02 + (i / 6) * 0.3, -20.8 + (i / 3 % 2) * 0.44), i * 0.7, {"alt": 0.38, "colide": ""})
	bloqueio(Vector3(1.3, 0.8, 1.0), Vector3(-41.2, Y_3 + 0.4, -20.6))
	for i in 3:
		modelo("f02_cavalo_%d" % (i + 1), Vector3(-50.4 + i * 1.3, Y_3 + 0.02, -4.4), PI + 0.2 * (i - 1), {"alt": 1.0, "colide": "caixa"})
	modelo("asy_toy_theatre", Vector3(-41.0, Y_3 + 0.02, -13.4), -PI * 0.5, {"alt": 1.5})
	modelo("f02_trenzinho", Vector3(-50.4, Y_3 + 0.02, -11.6), 0.3, {"colide": ""})
	# a maquete do pátio, 1 para 26, com o céu pintado por cima. E, por cima do céu, o campo
	var mx := -47.6
	var mz := -15.6
	var o := Vector3(mx, Y_3 + 0.90, mz)
	const S := 0.0385
	caixa(Vector3(3.0, 0.10, 2.4), Vector3(mx, Y_3 + 0.83, mz), pbr("dark_wood", 1.0, Color("a07a54")), true)
	caixa(Vector3(2.8, 0.76, 2.2), Vector3(mx, Y_3 + 0.40, mz), pbr("dark_wood", 1.0, Color("8a6444")), true)
	bloqueio(Vector3(2.9, 1.3, 2.3), Vector3(mx, Y_3 + 1.5, mz))
	var peca := func(nome: String, em: Vector3, yaw: float) -> void:
		modelo(nome, o + em * S, yaw, {"bruto": true, "esc": S, "colide": "", "sombra": false})
	caixa(Vector3(60, 0.5, 50) * S, o + Vector3(0, 0.006, 0), liso(Color("6fa24e"), 0.95), false)
	for r in [[Vector3(60.6, 4.6, 0.6), Vector3(0, 2.3, -25.2)], [Vector3(0.6, 4.6, 50.6), Vector3(-30.2, 2.3, 0)], [Vector3(0.6, 4.6, 50.6), Vector3(30.2, 2.3, 0)]]:
		caixa((r[0] as Vector3) * S, o + (r[1] as Vector3) * S, liso(Color("f0dfae"), 0.8), false)
	for q in [["f02_balanco", Vector3(-3.0, 0.3, 6.0), 0.0], ["f02_gangorra", Vector3(-9.0, 0.3, 17.0), 0.5], ["f02_gira", Vector3(-22.0, 0.3, 15.5), 0.3], ["f02_trepa", Vector3(-20.5, 0.3, -10.5), 0.2], ["f02_areia", Vector3(18.5, 0.3, 17.0), 0.35], ["f02_casinha", Vector3(21.5, 0.3, -14.5), -0.75], ["f02_mola_1", Vector3(11.4, 0.3, 16.6), -2.3], ["f02_mola_2", Vector3(14.0, 0.3, 14.0), -2.0]]:
		peca.call(q[0], q[1], q[2])
	cilindro(2.2 * S, 13.8 * S, o + Vector3(10.0, 6.9, -12.0) * S, liso(Color("d8a233"), 0.5), false)
	for i in 30:
		var a := i * TAU / 11.0
		caixa(Vector3(1.6, 0.35, 1.1) * S, o + (Vector3(10.0 + cos(a) * 2.9, 0.6 + i * 0.44, -12.0 + sin(a) * 2.9)) * S, liso(Color("a8432e"), 0.5), false, Vector3(0, -a, 0))
	cilindro(3.4 * S, 0.4 * S, o + Vector3(10.0, 13.9, -12.0) * S, liso(Color("a8432e"), 0.5), false)
	# ela: do tamanho de um palito, deitada onde acordou
	var bon := modelo("cri_oribela", o + Vector3(-1.5, 0.62, 13.0) * S, 0.0, {"bruto": true, "esc": S * 1.9, "colide": "", "sombra": false})
	(bon.get_child(0) as Node3D).rotation.x = -PI * 0.5
	# teto: céu pintado visto de baixo; em cima dele, grama e o casulo
	var alto := 14.6 * S
	for q in [[-29.6, -24.6], [29.6, -24.6], [-29.6, 24.6], [29.6, 24.6]]:
		tubo(PackedVector3Array([o + Vector3(q[0] * S, 0, q[1] * S), o + Vector3(q[0] * S, alto, q[1] * S)]), 0.007, liso(Color("b8904a"), 0.26, 0.8), false, false, 8)
	var qd := QuadMesh.new()
	qd.size = Vector2(61, 51) * S
	malha(qd, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), o + Vector3(0, alto, 0)), imagem("res://assets/fita02/ceu_pintado.png", 0.7))
	caixa(Vector3(61.4, 0.5, 51.4) * S, o + Vector3(0, alto + 0.012, 0), pbr("plywood", 0.8, Color("c9986a")), false)
	turfa(o.x - 30.4 * S, o.z - 25.4 * S, o.x + 30.4 * S, o.z + 25.4 * S, o.y + alto + 0.024)
	modelo("f02_crisalida", o + Vector3(0, alto + 0.03, 0), 0.4, {"alt": 0.26, "colide": "", "sombra": false})
	# redoma
	caixa(Vector3(2.52, 1.02, 0.008), o + Vector3(0, 0.50, 1.08), vidro(Color(0.8, 0.9, 0.9, 0.07)), false, Vector3.ZERO, "vidro")
	for s: float in [-1.26, 1.26]:
		caixa(Vector3(0.008, 1.02, 2.16), o + Vector3(s, 0.50, 0), vidro(Color(0.8, 0.9, 0.9, 0.07)), false, Vector3.ZERO, "vidro")
	caixa(Vector3(0.86, 0.17, 0.012), Vector3(mx, Y_3 + 0.62, mz + 1.108), liso(Color("c9a44e"), 0.3, 0.75), false)
	placa("PÁTIO COBERTO — CONJUNTO COMPLETO", Vector3(mx, Y_3 + 0.62, mz + 1.117), 0.0, 0.055, Color("23181c"), "Oswald")
	var lm := foco(Vector3(mx, Y_3 + 4.6, mz + 1.6), Vector3(mx, Y_3 + 1.1, mz), Color("fff0d4"), 7.0, 5.6, 30.0, true)
	lm.visible = false
	_lg.append(lm)
	var li := luz(o + Vector3(0, alto * 0.72, 0.5), Color("fff0d0"), 0.55, 1.6)
	li.visible = false
	_lg.append(li)
	interagir(Vector3(mx, Y_3 + AY, mz + 1.75), Vector3(2.2, 0.9, 0.55), "MAQUETE DO PÁTIO — OLHAR", _ver_maquete)
	for q in [[-51.6, -19.0], [-51.6, -13.0], [-51.6, -7.0], [-43.4, -19.0], [-43.4, -13.0], [-43.4, -7.0]]:
		cilindro(0.20, 0.05, Vector3(q[0], Y_3 + h - 0.04, q[1]), _m_luz(Color("ffe9c8"), 3.0), false)
		_teto_luz(Vector3(q[0], Y_3 + h - 0.12, q[1]), Color("ffe6bc"), 7.5, 8.4, 60.0)
	for z in [-17.5, -8.0]:
		_luz_g(Vector3(-47.5, Y_3 + 4.4, z), Color("ffe6bc"), 0.70, 13.0)
	_emerg(Vector3(-54.74, Y_3 + 2.4, -12.0), PI * 0.5, 1.5, 15.0)
	_emerg(Vector3(-40.24, Y_3 + 3.0, -9.0), -PI * 0.5, 1.5, 15.0)
	zona("f17", Vector3(-47.5, Y_3 + 3.3, -13.0), Vector3(15.0, 6.5, 20.0), {"piso": "wood", "eco": [0.32, 0.72, 0.03, 0.45], "amb": "amb_shopping", "amb_db": -25.0})


## Estante de duas faces com a "Coleção Andares": sete brinquedos esgotando e um que ainda não saiu.
func _colecao(c: Vector3) -> void:
	var mad := pbr("plywood", 1.1, Color("e0b478"))
	var L := 3.9
	caixa(Vector3(L, 1.95, 0.05), c + Vector3(0, 0.975, 0), mad, false)
	caixa(Vector3(L + 0.06, 0.14, 0.86), c + Vector3(0, 0.07, 0), liso(Color("3f78a8"), 0.5), false)
	bloqueio(Vector3(L, 1.95, 0.84), c + Vector3(0, 0.975, 0))
	for x: float in [-L * 0.5, L * 0.5]:
		caixa(Vector3(0.05, 1.95, 0.80), c + Vector3(x, 0.975, 0), mad, false)
	for s: float in [-1.0, 1.0]:
		for l in 4:
			caixa(Vector3(L - 0.04, 0.025, 0.38), c + Vector3(0, 0.16 + l * 0.44, s * 0.215), mad, false)
			caixa(Vector3(L - 0.04, 0.05, 0.012), c + Vector3(0, 0.165 + l * 0.44, s * 0.41), liso(Color("d8a233"), 0.5), false)
	caixa(Vector3(L + 0.1, 0.42, 0.06), c + Vector3(0, 2.18, 0), liso(Color("c8302a"), 0.45), false)
	for s: float in [0.0, PI]:
		placa("COLEÇÃO ANDARES", c + Vector3(0, 2.18, 0.036 if s == 0.0 else -0.036), s, 0.30, Color("fff0c8"), "LuckiestGuy")
	var g := RandomNumberGenerator.new()
	g.seed = 6
	var ts := {}
	for k in 7:
		var v: Array[Transform3D] = []
		ts[k] = v
	for s: float in [-1.0, 1.0]:
		for l in 4:
			for i in 13:
				if s > 0.0 and l == 2 and absi(i - 6) < 2 or g.randf() < 0.14:      # o lugar dela
					continue
				var fila := 2 if g.randf() < 0.6 else 1
				for f in fila:
					(ts[(i / 2 + l * 3 + (2 if s < 0.0 else 0)) % 7] as Array[Transform3D]).append(Transform3D(Basis(Vector3.UP, (0.0 if s > 0.0 else PI) + g.randfn(0.0, 0.07)), c + Vector3((i - 6) * 0.292, 0.174 + l * 0.44, s * (0.31 - f * 0.125))))
	for k: int in ts:
		repetir(_caixa_brinquedo(k), ts[k], _papel_brinquedo())
	malha(_caixa_brinquedo(7), Transform3D(Basis(Vector3.UP, 0.10), c + Vector3(0, 0.174 + 2 * 0.44, 0.27)), _papel_brinquedo())
	var l7 := foco(c + Vector3(0, 2.9, 1.5), c + Vector3(0, 1.2, 0.3), Color("e8d0ff"), 3.0, 3.4, 13.0, false)
	l7.visible = false
	_lg.append(l7)
	interagir(c + Vector3(0, AY + 0.1, 0.75), Vector3(1.5, 0.9, 0.6), "CAIXA ROXA — OLHAR", func() -> void:
		main.falas([["Bailarina, Magrelo, Faroleiro... eu conheço essa gente.", 3.0], ["“Oribela. Em breve. Acompanha câmera.”", 2.8], ["Não. Pode tirar da vitrine.", 2.2]])
		main.anotar("colecao_andares", "Loja de brinquedos: “Coleção Andares”, um boneco de cada bicho daqui. O oitavo sou eu: “Em breve. Acompanha câmera.”"))


func _papel_brinquedo() -> StandardMaterial3D:
	return imagem("res://assets/fita02/tex/sho2_caixas.jpg")


## Caixa de papelão de 25 x 31 x 11 cm; frente e verso com a arte, lados com a tarja da caixa. Origem na base.
func _caixa_brinquedo(k: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cel := Vector2(0.25, 0.5)
	var o := Vector2(k % 4, k / 4) * cel
	var h := Vector3(0.125, 0.31, 0.055)
	var faces := [[Vector3(-1, 0, 1), Vector3(2, 0, 0), Vector3(0, 0, 1), Rect2(0, 0, 1, 1)], [Vector3(1, 0, -1), Vector3(-2, 0, 0), Vector3(0, 0, -1), Rect2(0, 0, 1, 1)],
		[Vector3(1, 0, 1), Vector3(0, 0, -2), Vector3(1, 0, 0), Rect2(0.02, 0.02, 0.04, 0.96)], [Vector3(-1, 0, -1), Vector3(0, 0, 2), Vector3(-1, 0, 0), Rect2(0.02, 0.02, 0.04, 0.96)]]
	for f: Array in faces:
		var r: Rect2 = f[3]
		for q: Vector2 in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(1, 0)]:      # y = 0 embaixo
			st.set_normal(f[2])
			st.set_uv(o + Vector2(r.position.x + q.x * r.size.x, r.position.y + (1.0 - q.y) * r.size.y) * cel)
			st.add_vertex(((f[0] as Vector3) + (f[1] as Vector3) * q.x) * Vector3(h.x, 0, h.z) + Vector3(0, q.y * h.y, 0))
	for q: Vector2 in [Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
		st.set_normal(Vector3.UP)
		st.set_uv(o + Vector2(0.5 + q.x * 0.4, 0.06 + q.y * 0.02) * cel)
		st.add_vertex(Vector3(q.x * h.x, h.y, q.y * h.z))
	return st.commit()


func _ver_maquete() -> void:
	main.tocar("papel", -12.0)
	await main.ler("Maquete do Pátio", "Uma maquete do pátio coberto da creche, com a torre, o balanço, a casinha, a areia. Miniatura exata.\n\nNa grama da maquete, deitada de costas, tem uma bonequinha. Colete preto, laço vermelho, bota dourada. Do tamanho de um palito de fósforo. No lugar exato em que eu acordei.\n\nE em cima do teto pintado tem mais um andar. Grama de verdade, bem cortadinha. E no meio da grama, um casulo.\n\nQuem montou isso sabia o que tem em cima do céu.", [], {"papel": "papel_branco"})
	main.anotar("maquete_f17", "Loja de brinquedos: maquete do pátio com uma bonequinha igual a mim, deitada onde eu acordei. Em cima do teto pintado tem um campo, com um casulo no meio.")


func _terraco_f18() -> void:
	var lat := liso(Color("b8904a"), 0.28, 0.78)
	var creme := pbr("painted_plaster_wall", 3.0, Color("e6dac0"))
	var gv: StandardMaterial3D = _vidro_claro()
	# muros baixos, e daí para cima o céu pintado em painéis, até o teto
	_parede_y(Vector3(28, 0, -23), Vector3(55, 0, -23), Y_3, 3.4, 0.4, creme)
	_parede_y(Vector3(55, 0, -23), Vector3(55, 0, 0), Y_3, 3.4, 0.4, creme)
	for q in [[Vector3(41.5, Y_3 + 15.4, -22.95), 0.0, Vector2(27.2, 24.2)], [Vector3(54.95, Y_3 + 15.4, -11.5), -PI * 0.5, Vector2(23.2, 24.2)], [Vector3(41.5, Y_3 + 19.8, -0.05), PI, Vector2(27.2, 15.4)], [Vector3(28.05, Y_3 + 21.2, -11.5), PI * 0.5, Vector2(23.2, 12.6)]]:
		_ceu_painel(q[0], q[1], q[2])
	_ceu_painel(Vector3(41.5, Y_3 + 27.4, -11.5), 0.0, Vector2(27.2, 23.2), true)
	for q in [[Vector3(27.0, 0.12, 0.10), Vector3(41.5, Y_3 + 3.44, -22.78)], [Vector3(0.10, 0.12, 23.0), Vector3(54.78, Y_3 + 3.44, -11.5)]]:
		caixa(q[0], q[1], lat, false)
	bloqueio(Vector3(27.0, 24.0, 0.3), Vector3(41.5, Y_3 + 15.0, -23.0))
	# guarda-corpo do mirante e do vão da escada
	for g in [[28, -22.6, 28, -0.2], [49.3, -14.9, 49.3, -4.1], [51.7, -14.9, 51.7, -4.1], [49.3, -3.95, 51.7, -3.95]]:
		guarda(Vector3(g[0], Y_3, g[1]), Vector3(g[2], Y_3, g[3]), lat, gv)
	# jardim de terraço: floreiras, palmeiras, espreguiçadeiras de shopping
	for q in [[33.4, -19.6], [41.0, -19.6], [33.4, -10.0], [43.6, -8.6]]:
		var em := Vector3(q[0], Y_3 + 0.02, q[1])
		modelo("f02_vaso_banco", em, float(q[0]), {"colide": ""})
		var fc := CylinderShape3D.new()
		fc.radius = 1.68
		fc.height = 0.7
		solido(fc, Transform3D(Basis.IDENTITY, em + Vector3(0, 0.35, 0)))
		modelo("f02_palmeira_1", em + Vector3(0.1, 0.52, 0.05), float(q[1]) * 1.7, {"bruto": true, "esc": 1.05, "colide": ""})
		modelo("f02_palmeira_2", em + Vector3(-0.5, 0.52, 0.42), float(q[0]) * 2.1, {"bruto": true, "esc": 0.86, "colide": ""})
		var fo: Array[Transform3D] = []
		for i in 40:
			var a := i * 2.399963
			var rr := 1.02 * sqrt((i + 0.5) / 40.0)
			fo.append(Transform3D(Basis(Vector3.UP, a * 1.7).scaled(Vector3.ONE * (0.34 + 0.16 * absf(sin(i * 3.1)))), em + Vector3(cos(a) * rr, 0.54, sin(a) * rr)))
		folhagem(fo, {"cor": Color("4f7a3c"), "cor2": Color("86a552"), "vento": 0.05})
	for q in [[37.4, -15.0, 0.3], [38.8, -5.0, 2.4], [46.2, -19.0, -0.6]]:
		modelo("f02_mesa_praca", Vector3(q[0], Y_3 + 0.02, q[1]), q[2], {"colide": "caixa"})
	modelo("f02_totem", Vector3(31.6, Y_3 + 0.02, -1.3), PI, {"colide": "caixa"})
	_painel("res://assets/fita02/ui/sho_mapa.jpg", Vector3(31.6, Y_3 + 1.32, -1.39), PI, Vector2(0.88, 1.35), 0.75)
	_letreiro("TERRAÇO", Vector3(41.5, Y_3 + 6.4, -0.36), PI, 1.3, Color("ffe2a4"), "Limelight", 0.12)
	# ele, com rosto, no meio do átrio aceso: só depois do nome
	_ras_atrio = _pessoa("cri_rasurado_nome", Vector3(ACX, Y_TER + 0.02, ACZ + 5.6), atan2(28.95 - ACX, -2.0 - (ACZ + 5.6)))
	_ras_atrio.visible = false
	alvo_foto("foto_shopping", Vector3(ACX, Y_TER + 1.70, ACZ + 5.6), 55.0, func() -> bool: return main.marcado("placa_nome") and main.marcado("f13_parou"), _foto_shopping_feita, true)
	_foco_atrio = foco(Vector3(ACX + 4.0, 25.0, ACZ + 9.0), Vector3(ACX, Y_TER, ACZ + 5.6), Color("fff2dc"), 22.0, 26.0, 9.0, true)
	_foco_atrio.distance_fade_enabled = false
	_foco_atrio.visible = false
	# a última escada rolante (E7): sobe para dentro do céu
	_rolantes.append(Fita02Rolante.new().montar(self, Vector3(50.0, Y_3 + 0.02, -2.0), Vector3(50.0, Y_3 + 12.0, -21.4), {"muda": true}))
	caixa(Vector3(2.6, 3.0, 0.06), Vector3(50.0, Y_3 + 13.4, -22.88), liso(Color("050608"), 1.0), false)
	for r in [[Vector3(0.18, 3.2, 0.5), Vector3(48.66, Y_3 + 13.5, -22.72)], [Vector3(0.18, 3.2, 0.5), Vector3(51.34, Y_3 + 13.5, -22.72)], [Vector3(2.86, 0.18, 0.5), Vector3(50.0, Y_3 + 15.0, -22.72)], [Vector3(2.86, 0.14, 1.4), Vector3(50.0, Y_3 + 11.93, -22.3)]]:
		caixa(r[0], r[1], lat, false)
	caixa(Vector3(1.5, 0.42, 0.10), Vector3(50.0, Y_3 + 15.4, -22.62), liso(Color("0f3a26"), 0.4, 0.0, 0.6), false)
	placa("SAÍDA", Vector3(50.0, Y_3 + 15.4, -22.56), 0.0, 0.30, Color("b8ffd8"), "Oswald", 2.0)
	passagem("E7", Vector3(50.0, Y_3 + AY, -0.85), Vector3(1.3, 0.9, 0.55), "ESCADA ROLANTE — SUBIR", Vector3(47.6, Y_3 + 0.05, -1.6), PI * 0.5)
	# luz de céu
	for q in [[34.0, -16.0], [34.0, -6.0], [43.0, -16.0], [43.0, -6.0], [52.6, -11.0]]:
		_teto_luz(Vector3(q[0], Y_3 + 20.0, q[1]), Color("f4efe0"), 11.0, 23.0, 40.0, q[0] == 43.0 and q[1] == -6.0)
	_luz_g(Vector3(41.0, Y_3 + 9.0, -11.0), Color("dfe8f4"), 2.0, 24.0)
	_luz_e(Vector3(41.0, Y_3 + 10.0, -11.0), Color("8ea6d0"), 1.8, 26.0)
	luz(Vector3(50.0, Y_3 + 13.6, -21.0), Color("cfe2ff"), 3.0, 9.0)
	particulas("poeira", Vector3(41.0, Y_3 + 5.0, -11.0), Vector3(26.0, 9.0, 22.0), 120)
	zona("f18", Vector3(41.5, Y_3 + 10.0, -11.5), Vector3(27.0, 20.0, 23.0), {"piso": "concrete", "eco": [0.8, 0.45, 0.1, 0.95], "amb": "amb_shopping", "amb_db": -17.0})


## Painel do céu pintado, com as emendas de dois em dois metros e meio.
func _ceu_painel(em: Vector3, yaw: float, tam: Vector2, no_teto := false) -> void:
	var q := QuadMesh.new()
	q.size = tam
	var b := Basis(Vector3.RIGHT, PI * 0.5) if no_teto else Basis(Vector3.UP, yaw)
	malha(q, Transform3D(b, em), _m_img("res://assets/fita02/ceu_pintado.png", 0.62))
	if no_teto:
		return
	var n := int(tam.x / 3.0)
	var m := liso(Color("8fa9b8"), 0.8)
	for i in range(1, n):
		caixa(Vector3(0.03, tam.y, 0.02), em + b * Vector3((float(i) / n - 0.5) * tam.x, 0, 0.012), m, false, Vector3(0, yaw, 0))
	for i in range(1, 6):
		caixa(Vector3(tam.x, 0.03, 0.02), em + b * Vector3(0, (i / 6.0 - 0.5) * tam.y, 0.012), m, false, Vector3(0, yaw, 0))


func _foto_shopping_feita() -> void:
	main.falas([
		["Ele tá parado no meio do átrio, embaixo da claraboia. De terno cinza. Com rosto.", 3.4],
		["Um rosto comum. Cansado. De quem pegava ônibus cedo.", 3.0],
		["Essa é a do álbum, Carlito: alguém com rosto.", 2.8],
	])
	_atualizar_objetivo()


# ================================================================= ambiente, luz, estado
func ambiente(env: Environment) -> void:
	sem_gi = 0.22
	env.ambient_light_color = Color(0.52, 0.55, 0.64)
	env.ambient_light_energy = 0.4
	env.tonemap_exposure = 1.05
	env.glow_intensity = 0.34
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.2
	env.ssao_enabled = true
	env.ssr_enabled = false
	env.volumetric_fog_enabled = false
	env.sdfgi_enabled = true
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = 0.3
	env.sdfgi_bounce_feedback = 0.5


func _aplicar_luz(ja := false) -> void:
	var on: bool = main.marcado("energia")
	if _on == int(on) and not ja:
		return
	var primeira := _on == -1
	_on = int(on)
	for l: Light3D in _lg:
		if is_instance_valid(l):
			l.visible = on
	for l: Light3D in _le:
		if is_instance_valid(l):
			l.visible = not on
	for k: String in _mat_luz:
		var m: StandardMaterial3D = _mat_luz[k]
		m.emission_energy_multiplier = float(m.get_meta("brilho", 1.0)) if on else 0.0
	for m: ShaderMaterial in _mat_tela:
		m.set_shader_parameter("ligado", 1.0 if on else 0.0)
	for n: Node in _nos_on:
		if is_instance_valid(n):
			n.set("visible", on)
	for n: Node in _nos_off:
		if is_instance_valid(n):
			n.set("visible", not on)
	for r: Fita02Rolante in _rolantes:
		r.ligar(on, primeira)
	lote("luz_emerg", not on)
	if main.ambiente != null:
		if on:
			main.cor_ambiente(Color(0.80, 0.74, 0.66))
			main.base_ambiente(0.80, 1.05)
			main.fill_luz(0.35)
		else:
			main.cor_ambiente(Color(0.46, 0.54, 0.70))
			main.base_ambiente(0.50, 1.12)
			main.fill_luz(0.26)


func _estado_figuras() -> void:
	var livre_dele: bool = main.marcado("placa_nome") and main.marcado("f13_parou")
	_ras_atrio.visible = livre_dele
	_foco_atrio.visible = livre_dele
	_vulto_alto.visible = not main.marcado("placa_nome")
	if main.marcado("vitrine_troca") and not _trocadas:
		_trocadas = true
		var p := _maneq7.position
		_maneq7.position = _maneq8.position
		_maneq8.position = p
	var aberta: bool = main.marcado("f10_cracha")
	lote("luz_gaveta", aberta)
	lote("gaveta_fechada", not aberta)
	lote("tarja_tinta", not main.marcado("f11_limpo"))
	lote("tarja_limpa", main.marcado("f11_limpo"))
	var veio: bool = main.feito("aviso")
	_aviso_no.visible = veio
	Fita02Andar.prompt(_aviso_area, "AVISO DE DESLIGAMENTO — LER" if veio else "LUGAR VAZIO NO BALCÃO — OLHAR", true)


func ao_entrar() -> void:
	main.vinheta(0.42)
	if not main.marcou.is_connected(_ao_mudar):
		main.marcou.connect(_ao_mudar)
	if not main.entrou_na_sala.is_connected(_ao_sala):
		main.entrou_na_sala.connect(_ao_sala)
	_aplicar_luz(true)
	_estado_figuras()
	var on: bool = main.marcado("energia")
	for i in _levas.size():
		(_levas[i] as Node3D).rotation.x = 0.95 if on and i < 3 else -0.95
	for i in 3:
		lote("luz_ind%d" % (i + 1), on)
	if main.marcado("f10_cracha"):
		_soltar_cracha()
	if main.marcado("f8_mistura"):
		_soltar_solvente()
	if main.marcado("f11_medido"):
		Fita02Andar.prompt(_medir_area, "", false)
		_soltar_placa()
	elif _medir_area != null and is_instance_valid(_medir_area):
		Fita02Andar.prompt(_medir_area, "MEDIR QUAL NOME CABE — RESPONDER", true)
	_ras.parar_de_vez()
	_ras.visible = false
	_estatuas(true)
	_atualizar_objetivo()


func ao_renascer() -> void:
	_ras.parar_de_vez()
	_ras.visible = false
	_estatuas(true)
	_atualizar_objetivo()


func _ao_mudar(_id: String) -> void:
	_aplicar_luz()
	_estado_figuras()
	_estatuas()
	_atualizar_objetivo()


func _ao_sala(id: String) -> void:
	if id == "f10" and _est_fase == "espia" and not main.sem_ameacas:      # enquanto ela está no RH, ele vem até a porta
		_est[0].para_em = 1.9
		_est[0].por(Vector3(-38.35, Y_2 + 0.02, -5.15), -PI * 0.5, "rosto", "segue")
	elif id == "f9" and _est_fase == "espia" and _est[0].para_em < 2.0 and not main.marcado("est_porta"):
		main.marcar("est_porta")
		main.legenda("Ele ficou me esperando na porta.", 2.8)
	if id == "f13" and not main.marcado("f13_parou") and not _ras.andando and not main.capturando and not main.trocando:
		_comecar_chase()
	elif id != "f13" and _ras.andando:
		_ras.parar_de_vez()
		_ras.visible = false
		for e in _est_loja:
			e.modo = "vitrine"
		main.legenda("Ele parou na porta. Não atravessa. Aqui fora ele não tem setor.", 3.2)


func _comecar_chase() -> void:
	var folga := 2.0
	if main.marcado("f12_portas"):
		folga = 9.0
		main.falas([["Uma chapa de aço batendo, lá no fundo da loja. Alguém empurrando do outro lado.", 3.2], ["As comportas. Valeu, Oribela de meia hora atrás.", 2.6]])
	_ras.comecar(folga)
	for e in _est_loja:
		e.modo = "caca"
	main.ameaca(0.3)


func _atualizar_objetivo() -> void:
	if main.trocando or main.ambiente == null:
		return
	var t := ""
	if not main.marcado("energia"):
		t = "Subestação: religar os três disjuntores na ordem — sem ligar o alto-falante."
	elif not main.feito("solvente"):
		t = "Farmácia, no térreo: preparar o solvente na bancada 3."
	elif not main.tem("folha") or not main.tem("cracha"):
		t = "RH, no 2º piso: pegar a folha de pagamento e abrir a gaveta do crachá."
	elif not main.feito("aviso") and not main.tem("placa_nome"):
		t = "Voltar à Escola pelo alçapão da doca (E6): a Secretaria abre com o crachá do RH e guarda o aviso."
	elif not main.tem("placa_nome"):
		t = "Loja de uniformes, 2º piso: medir qual nome cabe nos dois buracos da tarja."
	elif not main.marcado("f13_parou"):
		t = "Loja de departamentos, 2º piso: dizer o nome dele."
	elif not main.feito("foto_shopping"):
		t = "Terraço, 3º piso: fotografar o átrio aceso com ele parado no meio."
	else:
		t = "Terraço: a escada rolante do telhado (E7) leva à praia."
	main.objetivo(t)


func _process(delta: float) -> void:
	_t += delta
	if _alarme != null and is_instance_valid(_alarme):
		var pisca := fmod(_t, 0.9) < 0.3 and _on == 1
		_alarme.visible = pisca
		lote("luz_alarme", pisca)
	_tv27_passo(delta)
	_gente_passo(delta)
	if _filme_mat != null and _on == 1 and absf(main.player.global_position.y - Y_3) < 2.0:
		var q := int(_t / 3.6) % 6
		if q != _filme_q:
			_filme_q = q
			var c := "res://assets/fita02/tex/sho_fita_%d.jpg" % (q + 1)
			if ResourceLoader.exists(c):
				_filme_mat.set_shader_parameter("imagem", load(c))


# ================================================================= ROBÔ
func roteiro() -> Array:
	return [
		# ---- subsolo: doca, corredores, estacionamento, subestação
		["conferir", "chegou pela E6 na doca", func() -> bool: return main.andar != null and main.andar.bloco == "f" and main.player.global_position.y < 1.0],
		["ir", Vector3(-46.0, 0.05, -12.0)],
		["ir", Vector3(-46.0, 0.05, 2.0)],
		["ir", Vector3(-46.0, 0.05, 19.0)],
		["ir", Vector3(0.0, 0.05, 19.0)],
		["ir", Vector3(22.0, 0.05, 17.0)],
		["ir", Vector3(43.75, 0.05, 15.6)],
		["usar", "VAGA REPINTADA — OLHAR"],
		["ir", Vector3(32.5, 0.05, -15.0)],
		["usar", "PORTA", Vector3(35.0, 1.0, -15.0)],
		["fazer", func() -> void: await main.esperar(0.9)],
		["reto", [Vector3(33.2, 0.05, -15.0), Vector3(38.0, 0.05, -15.0)], 0.6],
		["ir", Vector3(52.3, 0.05, -15.0)],
		["usar", "DISJUNTOR 1"],
		["usar", "DISJUNTOR 2"],
		["usar", "DISJUNTOR 3"],
		["esperar", func() -> bool: return main.marcado("energia"), 5.0, "energia ligada"],
		["conferir", "energia restaurada", func() -> bool: return main.marcado("energia")],
		["ir", Vector3(40.0, 0.05, -14.0)],
		["reto", [Vector3(37.0, 0.05, -15.0), Vector3(32.4, 0.05, -15.0)], 0.6],
		["ir", Vector3(22.0, 0.05, 21.0)],
		["ir", Vector3(12.0, 0.05, 21.0)],
		["usar", "ELEVADOR DE CARGA — SUBIR"],
		["esperar", func() -> bool: return main.player.global_position.y > 4.0, 4.0, "subiu ao térreo"],
		# ---- térreo: Barraca 5, supermercado, farmácia, eletrônicos
		["ir", Vector3(-38.2, 4.55, 16.5)],
		["ir", Vector3(-41.5, 4.55, 15.0)],
		["ir", Vector3(-47.0, 4.55, 14.0)],
		["usar", "VITRINE DAS CINCO BARRACAS — OLHAR"],
		["ir", Vector3(-45.0, 4.55, 18.0)],
		["usar", "BARRACA — DESCANSAR"],
		["esperar", func() -> bool: return main.save.d["ponto"] == "barraca", 8.0, "descansou"],
		["ir", Vector3(-41.1, 4.55, 9.4)],
		["ir", Vector3(-41.1, 4.55, 5.2)],
		["ir", Vector3(-43.1, 4.55, -1.0)],
		["usar", "CAIXA — CHAMAR PRÓXIMO", Vector3(-42.35, 5.55, -1.0)],
		["ir", Vector3(-41.9, 4.55, -6.2)],
		["usar", "PANFLETO DA PADARIA — LER"],
		["ir", Vector3(-41.1, 4.55, 5.2)],
		["ir", Vector3(-41.1, 4.55, 9.4)],
		["ir", Vector3(-41.0, 4.55, 11.0)],
		["ir", Vector3(-38.2, 4.55, 6.0)],
		["ir", Vector3(-30.0, 4.55, -2.0)],
		["ir", Vector3(-8.0, 4.55, -13.0)],
		["ir", Vector3(20.0, 4.55, -15.0)],
		["ir", Vector3(30.0, 4.55, -15.0)],
		["ir", Vector3(38.0, 4.55, -15.5)],
		["ir", Vector3(42.0, 4.55, -20.3)],
		["responder", "Água, álcool, ácido"],
		["usar", "BANCADA DE MANIPULAÇÃO — MISTURAR"],
		["esperar", func() -> bool: return main.marcado("f8_mistura"), 8.0, "solvente misturado"],
		["usar", "SOLVENTE — PEGAR"],
		["conferir", "solvente na mochila", func() -> bool: return main.tem("solvente")],
		["ir", Vector3(44.0, 4.55, -7.6)],
		["ir", Vector3(44.0, 4.55, -5.0)],
		["ir", Vector3(51.5, 4.55, -1.0)],
		["usar", "TELEVISÃO 27 — OLHAR"],
		["ir", Vector3(44.0, 4.55, -4.0)],
		["ir", Vector3(44.0, 4.55, -10.6)],
		["ir", Vector3(30.0, 4.55, -15.0)],
		["ir", Vector3(-8.0, 4.55, -12.5)],
		["ir", Vector3(-8.0, 4.55, 5.8)],
		["usar", "ESCADA ROLANTE — SUBIR", Vector3(-8.0, 5.55, 7.45)],
		["esperar", func() -> bool: return main.player.global_position.y > 11.5 and not main.trocando, 9.0, "subiu à galeria"],
		["ir", Vector3(-6.0, 12.05, 21.7)],
		["usar", "ESCADA ROLANTE — DESCER", Vector3(-5.9, 13.05, 21.15)],
		["esperar", func() -> bool: return main.player.global_position.y < 5.0 and not main.trocando, 9.0, "desceu pela gêmea"],
		["ir", Vector3(-8.0, 4.55, 5.8)],
		["usar", "ESCADA ROLANTE — SUBIR", Vector3(-8.0, 5.55, 7.45)],
		["esperar", func() -> bool: return main.player.global_position.y > 11.5 and not main.trocando, 9.0, "subiu de novo"],
		# ---- 2º piso: galeria, RH, segurança, uniformes, departamentos
		["ir", Vector3(-12.0, 12.05, 21.6)],
		["ir", Vector3(-38.0, 12.05, 17.4)],
		["usar", "ESCADA ROLANTE — SUBIR", Vector3(-38.0, 13.05, 15.75)],
		["esperar", func() -> bool: return main.player.global_position.y > 17.5 and not main.trocando, 9.0, "subiu à praça de alimentação"],
		["ir", Vector3(-39.0, 18.07, 1.5)],
		["ir", Vector3(-43.0, 18.07, 1.5)],
		["ir", Vector3(-46.5, 18.07, 14.2)],
		["usar", "PADARIA FECHADA — OLHAR"],
		["ir", Vector3(-46.5, 18.07, -1.4)],
		["ir", Vector3(-46.8, 18.07, -4.6)],
		["ir", Vector3(-47.6, 18.07, -12.4)],
		["usar", "MAQUETE DO PÁTIO — OLHAR"],
		["ir", Vector3(-46.8, 18.07, -4.6)],
		["ir", Vector3(-46.5, 18.07, -1.4)],
		["ir", Vector3(-39.0, 18.07, 1.5)],
		["ir", Vector3(-38.0, 18.07, 2.8)],
		["usar", "ESCADA ROLANTE — DESCER", Vector3(-38.0, 19.05, 4.45)],
		["esperar", func() -> bool: return main.player.global_position.y < 12.5 and not main.trocando, 9.0, "desceu à galeria"],
		["ir", Vector3(-37.0, 12.05, -12.2)],
		["usar", "VITRINE 07 — OLHAR", Vector3(-38.35, 13.05, -12.2)],
		["conferir", "os manequins trocaram de loja", func() -> bool: return main.marcado("vitrine_troca")],
		["ir", Vector3(-38.0, 12.05, -4.5)],
		["ir", Vector3(-41.4, 12.05, -5.0)],
		["ir", Vector3(-51.9, 12.05, -5.6)],
		["usar", "QUADRO DO RH — OLHAR"],
		["usar", "FOLHA DE PAGAMENTO — PEGAR"],
		["conferir", "folha de pagamento", func() -> bool: return main.tem("folha")],
		["ir", Vector3(-51.9, 12.05, -1.5)],
		["responder", "1502"],
		["usar", "TERMINAL DO RH — DIGITAR"],
		["esperar", func() -> bool: return main.marcado("f10_cracha"), 8.0, "gaveta do crachá aberta"],
		["usar", "CRACHÁ DO RH — PEGAR"],
		["conferir", "folha e crachá", func() -> bool: return main.tem("folha") and main.tem("cracha")],
		["ir", Vector3(-44.0, 12.05, -6.5)],
		["ir", Vector3(-46.0, 12.05, -9.4)],
		["ir", Vector3(-46.0, 12.05, -12.6)],
		["ir", Vector3(-49.5, 12.05, -19.5)],
		["usar", "MONITORES — OLHAR"],
		["ir", Vector3(-47.4, 12.05, -19.6)],
		["usar", "INTERFONE — ATENDER"],
		["ir", Vector3(-44.0, 12.05, -17.0)],
		["ir", Vector3(-42.5, 12.05, -21.2)],
		["usar", "PAINEL DE PORTAS — BAIXAR"],
		["ir", Vector3(-46.0, 12.05, -12.6)],
		["ir", Vector3(-46.0, 12.05, -9.4)],
		["ir", Vector3(-42.5, 12.05, -5.4)],
		["ir", Vector3(-38.0, 12.05, -5.4)],
		["ir", Vector3(-39.3, 12.05, 11.2)],
		["ir", Vector3(-42.6, 12.05, 11.2)],
		["ir", Vector3(-42.1, 12.05, 17.6)],
		["usar", "FOLHA DE PAGAMENTO — LER"],
		["ir", Vector3(-42.1, 12.05, 18.7)],
		["usar", "LUGAR VAZIO NO BALCÃO — OLHAR"],
		["ir", Vector3(-42.1, 12.05, 19.7)],
		["usar", "PLAQUINHAS BORRADAS — PASSAR SOLVENTE"],
		["esperar", func() -> bool: return main.marcado("f11_limpo"), 8.0, "plaquinhas limpas"],
		["ir", Vector3(-42.1, 12.05, 20.8)],
		["usar", "MEDIR QUAL NOME CABE — RESPONDER"],
		["conferir", "sem o aviso não dá para medir", func() -> bool: return not main.marcado("f11_medido")],
		["conferir", "o objetivo manda para a Escola", func() -> bool: return "Escola" in str(main.save.d["objetivo"])],
		# ---- a volta à Escola: o crachá do RH abre a Secretaria, e o aviso está lá
		["ir", Vector3(-42.6, 12.05, 11.2)],
		["ir", Vector3(-39.3, 12.05, 11.2)],
		["ir", Vector3(-12.0, 12.05, 21.6)],
		["ir", Vector3(-6.0, 12.05, 21.7)],
		["usar", "ESCADA ROLANTE — DESCER", Vector3(-5.9, 13.05, 21.15)],
		["esperar", func() -> bool: return main.player.global_position.y < 5.0 and not main.trocando, 9.0, "desceu ao térreo"],
		["ir", Vector3(-30.0, 4.55, -2.0)],
		["ir", Vector3(-38.2, 4.55, 6.0)],
		["ir", Vector3(-38.2, 4.55, 17.6)],
		["usar", "ELEVADOR DE CARGA — DESCER"],
		["esperar", func() -> bool: return main.player.global_position.y < 1.0 and not main.trocando, 6.0, "desceu ao subsolo"],
		["ir", Vector3(0.0, 0.05, 19.0)],
		["ir", Vector3(-46.0, 0.05, 19.0)],
		["ir", Vector3(-46.0, 0.05, 2.0)],
		["ir", Vector3(-46.0, 0.05, -12.0)],
		["visita", "E6", "roteiro_visita"],
		["conferir", "voltou à doca com o aviso", func() -> bool: return main.andar.bloco == "f" and main.tem("aviso")],
		["ir", Vector3(-46.0, 0.05, 2.0)],
		["ir", Vector3(-46.0, 0.05, 19.0)],
		["ir", Vector3(0.0, 0.05, 19.0)],
		["ir", Vector3(12.0, 0.05, 21.0)],
		["usar", "ELEVADOR DE CARGA — SUBIR"],
		["esperar", func() -> bool: return main.player.global_position.y > 4.0 and not main.trocando, 6.0, "subiu ao térreo com o aviso"],
		["ir", Vector3(-38.2, 4.55, 6.0)],
		["ir", Vector3(-30.0, 4.55, -2.0)],
		["ir", Vector3(-8.0, 4.55, 5.8)],
		["usar", "ESCADA ROLANTE — SUBIR", Vector3(-8.0, 5.55, 7.45)],
		["esperar", func() -> bool: return main.player.global_position.y > 11.5 and not main.trocando, 9.0, "subiu à galeria com o aviso"],
		["ir", Vector3(-12.0, 12.05, 21.6)],
		["ir", Vector3(-39.3, 12.05, 11.2)],
		["ir", Vector3(-42.6, 12.05, 11.2)],
		["ir", Vector3(-46.8, 12.05, 11.0)],
		["ir", Vector3(-46.8, 12.05, 1.4)],
		["ir", Vector3(-47.5, 12.05, 1.4)],
		["usar", "CABIDE VAZIO — OLHAR"],
		["ir", Vector3(-46.8, 12.05, 11.0)],
		["ir", Vector3(-42.6, 12.05, 11.2)],
		["ir", Vector3(-42.1, 12.05, 18.7)],
		["usar", "AVISO DE DESLIGAMENTO — LER"],
		["ir", Vector3(-42.1, 12.05, 20.8)],
		["responder", "O do manequim de 15/02"],
		["usar", "MEDIR QUAL NOME CABE — RESPONDER"],
		["esperar", func() -> bool: return main.marcado("f11_medido"), 8.0, "nome medido"],
		["usar", "O NOME DELE — PEGAR"],
		["conferir", "plaquinha do nome", func() -> bool: return main.tem("placa_nome")],
		["ir", Vector3(-42.6, 12.05, 11.2)],
		["ir", Vector3(-39.3, 12.05, 11.2)],
		["ir", Vector3(-37.6, 12.05, -20.6)],
		["ir", Vector3(-10.0, 12.05, -21.5)],
		["ir", Vector3(29.6, 12.05, -21.3)],
		["ir", Vector3(30.0, 12.05, -0.2)],
		["usar", "ESCADA ROLANTE — SUBIR", Vector3(30.0, 13.05, 1.45)],
		["esperar", func() -> bool: return main.player.global_position.y > 17.5 and not main.trocando, 9.0, "subiu à galeria do cinema"],
		["ir", Vector3(30.0, 18.07, 16.8)],
		["ir", Vector3(34.2, 18.07, 17.0)],
		["ir", Vector3(34.2, 18.07, 2.2)],
		["ir", Vector3(45.6, 18.07, 2.2)],
		["ir", Vector3(45.6, 18.07, 6.4)],
		["usar", "SALA 2 — ASSISTIR", Vector3(45.6, 19.05, 5.6)],
		["ir", Vector3(45.6, 18.07, 1.8)],
		["ir", Vector3(34.2, 18.07, 2.2)],
		["ir", Vector3(34.2, 18.07, 11.2)],
		["ir", Vector3(34.2, 18.07, 16.9)],
		["ir", Vector3(30.0, 18.07, 16.8)],
		["ir", Vector3(30.0, 18.07, 14.4)],
		["usar", "ESCADA ROLANTE — DESCER", Vector3(30.0, 19.05, 12.75)],
		["esperar", func() -> bool: return main.player.global_position.y < 12.5 and not main.trocando, 9.0, "desceu à galeria leste"],
		["ir", Vector3(30.6, 12.05, -16.0)],
		["usar", "PORTA", Vector3(32.0, 13.0, -16.0)],
		["fazer", func() -> void: await main.esperar(0.9)],
		["reto", [Vector3(30.8, 12.05, -16.0), Vector3(35.0, 12.05, -16.0)], 0.6],
		["ir", Vector3(41.6, 12.05, -2.2)],
		["usar", "ALTO-FALANTE DA LOJA — GRITAR O NOME"],
		["esperar", func() -> bool: return main.marcado("f13_parou"), 10.0, "o Rasurado parou"],
		["conferir", "Rasurado parou", func() -> bool: return main.marcado("f13_parou")],
		["ir", Vector3(49.0, 12.05, -17.6)],
		["usar", "QUARTO DA CASA — OLHAR"],
		["ir", Vector3(50.5, 12.05, -1.6)],
		["usar", "ESCADA ROLANTE — SUBIR", Vector3(50.5, 13.05, -3.25)],
		["esperar", func() -> bool: return main.player.global_position.y > 17.5 and not main.trocando, 9.0, "subiu ao terraço"],
		# ---- 3º piso: terraço, foto, E7
		["ir", Vector3(29.9, 18.07, -2.0)],
		["foto", "foto_shopping", Vector3(29.9, 18.07, -2.0)],
		["conferir", "foto do álbum: alguém com rosto", func() -> bool: return main.feito("foto_shopping")],
		["ir", Vector3(46.8, 18.07, -1.8)],
		["passagem", "E7"],
	]


func vistas() -> Array:
	return [
		["f1_doca", Vector3(-39.0, 0.05, -5.0), 40.0, 0.0],
		["f2_corredor", Vector3(-30.0, 0.05, 19.0), -90.0, 2.0],
		["f3_estacionamento", Vector3(20.0, 0.05, 15.0), -48.0, 2.0],
		["f4_subestacao", Vector3(47.4, 0.05, -10.6), -58.0, 0.0],
		["f5_atrio", Vector3(9.0, 4.55, 15.5), 38.0, 12.0],
		["f5_galerias", Vector3(-27.0, 4.55, 9.0), -72.0, 14.0],
		["f5_lojas", Vector3(-13.0, 4.55, -9.0), 24.0, 3.0],
		["f6_mercado", Vector3(-42.4, 4.55, -3.2), 58.0, -2.0],
		["f7_barraca", Vector3(-41.6, 4.55, 16.4), 62.0, -4.0],
		["f8_farmacia", Vector3(37.0, 4.55, -14.9), -30.0, -2.0],
		["f9_galeria", Vector3(-37.0, 12.07, -19.6), 172.0, 0.0],
		["f9_alto", Vector3(-10.0, 12.07, -20.9), 200.0, -8.0],
		["f10_rh", Vector3(-46.4, 12.07, -6.4), 82.0, -4.0],
		["f11_uniformes", Vector3(-42.0, 12.07, 11.2), 66.0, -2.0],
		["f11_cabide", Vector3(-46.8, 12.07, 6.2), 5.0, 0.0],
		["f12_monitores", Vector3(-46.2, 12.07, -17.2), 42.0, -2.0],
		["f13_departamentos", Vector3(37.0, 12.07, 1.6), -152.0, -3.0],
		["f13_quarto", Vector3(47.4, 12.07, -17.4), -14.0, -3.0],
		["f14_praca", Vector3(-41.6, 18.07, 1.6), 128.0, -4.0],
		["f15_foyer", Vector3(35.4, 18.07, 3.0), -70.0, 5.0],
		["f15_cinema", Vector3(47.9, 18.07, 6.6), 166.0, 4.0],
		["f16_tvs", Vector3(42.6, 4.55, 3.4), -72.0, -2.0],
		["f17_maquete", Vector3(-46.2, 18.07, -12.2), 24.0, -16.0],
		["f17_loja", Vector3(-42.0, 18.07, -5.4), 52.0, 0.0],
		["f18_terraco", Vector3(32.0, 18.07, -3.0), -50.0, 9.0],
		["f10_func", Vector3(-50.4, 12.07, -3.6), 180.0, 8.0],
		["f16_cameras", Vector3(33.4, 4.55, -0.6), -72.0, -10.0],
		["f17_colecao", Vector3(-42.6, 18.07, -6.4), 0.0, -4.0],
		["f14_padaria", Vector3(-43.0, 18.07, 4.6), 146.0, 0.0],
		["f18_foto", Vector3(28.95, 18.07, -2.0), 102.6, -21.5],
	]
