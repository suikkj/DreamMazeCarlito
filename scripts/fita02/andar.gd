class_name Fita02Andar
extends Node3D
## Base de um andar da Fita 02 e kit de construção. Cada andar é um arquivo em
## scripts/fita02/andares/ que sobrescreve construir() e, se quiser, ambiente(), ao_entrar(),
## ao_renascer() e roteiro(). Unidades em metros. Yaw 0 olha para -Z.
##
## As peças (caixa, cilindro, parede...) não viram um nó cada: são juntadas por malha,
## material e pedaço do mapa (PEDACO) em MultiMesh. Um andar inteiro custa poucas chamadas.
## Manual completo com exemplos: docs/fita02/KIT.md

const CAMADA_SO_OLHO := 1 << 13        ## o olho vê, a foto não (a mãe no Conjunto)
const CAMADA_FOTO := 1 << 19     # só a câmera fotográfica enxerga
const POLIDO := 0.10             # rugosidade mínima: mais liso que isto, o brilho de uma luz forte estoura e vira pixel preto
const CAMADA_VIDRO := 1 << 7     # segura o jogador, não tampa a foto nem a visão das ameaças
const PEDACO := Vector3(24, 9, 24)
const TEX := "res://assets/fita02/ph/tex/"
const TEX_PROPRIA := "res://assets/fita02/tex/"

var main: Node
var bloco := ""                   # letra do fluxo ("a".."l")
var musica := "mus_andar"         # a passada do piano deste andar (Fita02Trilha.FAIXAS); "" = só o lugar
var pontos := {}                  # nome -> [posição, yaw]; "E1".. = chegada por aquela escada
var alvos: Array[Dictionary] = [] # fotos: {id, pos, ate, quando: Callable, ao: Callable, album: bool}
var zonas: Array[Dictionary] = [] # salas: {id, caixa: AABB, ...}
var nav: NavigationRegion3D
var _nav_fio: Thread
var _aguas: Array[ShaderMaterial] = []
var _pingos: Array[Vector4] = []
var _pingo_i := 0
var _oclusores: Array[Transform3D] = []
var _lotes := {}
var _corpo: StaticBody3D
var _corpo_vidro: StaticBody3D
static var _poro: NoiseTexture2D
static var _mats := {}
static var _malhas := {}
static var _cenas := {}
static var _velhos := [{}, {}, {}]        # materiais, malhas e modelos do andar anterior, à espera de quem ainda use
static var registra := false              # só o teste --assento liga: anota onde cada modelo foi posto
static var postos: Array = []             # [nome, nó ou caixa no andar]
static var planos: Array = []             # [nome, posição, tamanho] de cada papel, cartaz e letreiro


## Troca de andar: o que o anterior carregou vira reserva. O andar novo puxa de volta o que também usa...
static func virar() -> void:
	_velhos = [_mats, _malhas, _cenas]
	_mats = {}
	_malhas = {}
	_cenas = {}


## ...e o resto é solto. Sem isto a fita inteira ficava na placa: 3,5 GB no último andar.
static func soltar() -> void:
	_velhos = [{}, {}, {}]


## Já existe neste andar, ou sobrou do anterior?
static func _ja(q: int, k: Variant) -> bool:
	var d: Dictionary = [_mats, _malhas, _cenas][q]
	if d.has(k):
		return true
	if not (_velhos[q] as Dictionary).has(k):
		return false
	d[k] = _velhos[q][k]
	return true


func _init() -> void:
	_pingos.resize(16)
	_pingos.fill(Vector4.ZERO)


# ------------------------------------------------------------------ o que cada andar escreve
func construir() -> void:
	pass


## Ajusta o Environment do andar (já vem com os padrões de main._ambiente_padrao()).
func ambiente(_env: Environment) -> void:
	pass


## Depois de construir(), com o save já aplicado e o jogador no lugar.
func ao_entrar() -> void:
	pass


## O jogador foi capturado e voltou à barraca: recolocar ameaças.
func ao_renascer() -> void:
	pass


## Passos que o robô de teste executa para terminar o andar (ver scripts/test/fita02_robo.gd).
func roteiro() -> Array:
	return []


## Lugares para fotografar na revisão visual: [[nome, Vector3 dos pés, yaw em graus, pitch em graus, Callable opcional], ...]
func vistas() -> Array:
	return []


# ------------------------------------------------------------------ materiais
## Material PBR do Poly Haven (assets/fita02/ph/tex) ou próprio (assets/fita02/tex), triplanar no
## mundo. metros = quanto a textura cobre. o: {rug, metal, normal, brilho, uv (usa o UV da malha), local (espaço do objeto), so_relevo (sem a cor da textura)}
static func pbr(nome: String, metros := 2.0, tinta := Color.WHITE, o := {}) -> StandardMaterial3D:
	var k := "pbr|%s|%s|%s|%s" % [nome, metros, tinta.to_html(), o]
	if _ja(0, k):
		return _mats[k]
	var m := StandardMaterial3D.new()
	var b := TEX + nome
	if not ResourceLoader.exists(b + "_diff.jpg"):
		b = TEX_PROPRIA + nome
	var dif := b + ("_diff.jpg" if ResourceLoader.exists(b + "_diff.jpg") else ".png")
	if o.get("so_relevo", false):
		pass          # a cor é só a tinta; da textura ficam relevo e brilho
	elif ResourceLoader.exists(dif):
		m.albedo_texture = load(dif)
	else:
		push_warning("[FITA02] textura ausente: " + nome)
	m.albedo_color = tinta
	if ResourceLoader.exists(b + "_nor.jpg"):
		m.normal_enabled = true
		m.normal_texture = load(b + "_nor.jpg")
		m.normal_scale = float(o.get("normal", 1.0))
	if ResourceLoader.exists(b + "_arm.jpg"):
		var arm: Texture2D = load(b + "_arm.jpg")
		m.ao_enabled = true
		m.ao_texture = arm
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.roughness_texture = arm
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.roughness = float(o.get("rug", 1.0))
	m.metallic = float(o.get("metal", 0.0))
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if not o.get("uv", false):
		m.uv1_triplanar = true
		m.uv1_world_triplanar = not o.get("local", false)
		m.uv1_triplanar_sharpness = 6.0
	m.uv1_scale = Vector3.ONE / metros
	if float(o.get("brilho", 0.0)) > 0.0:
		m.emission_enabled = true
		m.emission = tinta
		m.emission_texture = m.albedo_texture
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission_energy_multiplier = float(o["brilho"])
	_mats[k] = m
	return m


## Material liso. brilho > 0 = emissivo (lâmpada, tela, letreiro).
static func liso(cor: Color, rug := 0.8, metal := 0.0, brilho := 0.0) -> StandardMaterial3D:
	var k := "liso|%s|%s|%s|%s" % [cor.to_html(), rug, metal, brilho]
	if not _ja(0, k):
		var m := StandardMaterial3D.new()
		m.albedo_color = cor
		m.roughness = maxf(rug, POLIDO)
		m.metallic = metal
		if cor.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if brilho > 0.0:
			m.emission_enabled = true
			m.emission = cor
			m.emission_energy_multiplier = brilho
		_mats[k] = m
	return _mats[k]


## Material liso visto por dentro e por fora (tubos, tobogã, tenda).
static func liso_duplo(cor: Color, rug := 0.5, metal := 0.0, brilho := 0.0) -> StandardMaterial3D:
	var m := liso(cor, rug, metal, brilho).duplicate() as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Vidro. Passe lote "vidro" às peças feitas com ele: colisão própria e sem sombra.
static func vidro(cor := Color(0.62, 0.74, 0.74, 0.16)) -> StandardMaterial3D:
	var k := "vidro|" + cor.to_html()
	if not _ja(0, k):
		var m := StandardMaterial3D.new()
		m.albedo_color = cor
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = POLIDO
		m.metallic_specular = 0.9
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[k] = m
	return _mats[k]


## Imagem solta (cartaz, tela, papel). brilho > 0 = tela acesa.
static func imagem(caminho: String, brilho := 0.0, alfa := false) -> StandardMaterial3D:
	var k := "img|%s|%s|%s" % [caminho, brilho, alfa]
	if not _ja(0, k):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(caminho)
		m.roughness = 0.9
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if alfa:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.4
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		if brilho > 0.0:
			m.emission_enabled = true
			m.emission_texture = m.albedo_texture
			m.emission_energy_multiplier = brilho
		_mats[k] = m
	return _mats[k]


static func com_shader(caminho: String, params := {}) -> ShaderMaterial:
	var k := "sh|%s|%s" % [caminho, params]
	if not _ja(0, k):
		var m := ShaderMaterial.new()
		m.shader = load(caminho)
		for p: String in params:
			m.set_shader_parameter(p, params[p])
		_mats[k] = m
	return _mats[k]


# ------------------------------------------------------------------ peças
## Duas faces no mesmo plano piscam quando ela anda (eram 4.100 à vista, nos doze andares). Então toda peça cresce menos de um
## milímetro no desenho (a colisão não muda), e a menor cresce mais: rodapé ganha de parede, modelo ganha de caixa, cartaz ganha de tudo.
## Quem confere é o C:/dm-work/f02/planos.sh, que lê a geometria inteira do andar.
static func _desempate(b: Basis, malha: Mesh) -> Basis:
	var t := Vector3(b.x.length(), b.y.length(), b.z.length())
	if t.x < 1e-5 or t.y < 1e-5 or t.z < 1e-5 or not (malha is BoxMesh or malha is CylinderMesh):
		return b
	var f := 0.000065 * (12.0 - log(t.x * t.y * t.z) / log(2.0)) + (0.000045 if t.max_axis_index() != Vector3.AXIS_X else 0.0)
	f = clampf(f, 0.0, 0.25 * t[t.min_axis_index()])             # folha de papel não vira tábua
	var lado := 2.0 if malha is BoxMesh else 1.0                 # o cilindro é medido pelo raio
	return Basis(b.x * (1.0 + lado * f / t.x), b.y * (1.0 + 2.0 * f / t.y), b.z * (1.0 + lado * f / t.z))


## O mesmo para um modelo inteiro, em volta do centro dele. Cada nome tem a sua folga: dois modelos encostados também desempatam.
static func _desempate_modelo(nome: String, centro: Vector3, tam: Vector3) -> Transform3D:
	var f := 0.0008 + 0.00006 * (nome.hash() % 6)
	var k := Vector3.ONE
	for i in 3:
		if tam[i] > 0.01:
			k[i] = 1.0 + 2.0 * f / tam[i]
	return Transform3D(Basis.from_scale(k), centro - centro * k)


const FOLGA_IMAGEM := 0.002           # cartaz, quadro e tela: na frente da parede em que alguém os colou rente


static func _cubo() -> Mesh:
	if not _ja(1, "cubo"):
		_malhas["cubo"] = BoxMesh.new()
	return _malhas["cubo"]


static func _cil(prop: float, lados: int) -> Mesh:
	var k := "cil%s_%d" % [prop, lados]
	if not _ja(1, k):
		var c := CylinderMesh.new()
		c.bottom_radius = 1.0
		c.top_radius = prop
		c.height = 1.0
		c.radial_segments = lados
		c.rings = 1
		_malhas[k] = c
	return _malhas[k]


static func _esf() -> Mesh:
	if not _ja(1, "esf"):
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 2.0
		s.radial_segments = 32
		s.rings = 16
		_malhas["esf"] = s
	return _malhas["esf"]


## Junta uma peça ao lote (malha + material + lote + pedaço do mapa).
func peca(malha: Mesh, onde: Transform3D, m: Material, lote := "") -> void:
	if lote != "vidro":
		onde.basis = _desempate(onde.basis, malha)
	var c := Vector3i((onde.origin / PEDACO).floor()) if lote == "" or lote == "vidro" else Vector3i.ZERO
	var k := [malha, m, lote, c]
	if not _lotes.has(k):
		_lotes[k] = [] as Array[Transform3D]
	_lotes[k].append(onde)


func corpo(de_vidro := false) -> StaticBody3D:
	if de_vidro:
		if _corpo_vidro == null:
			_corpo_vidro = StaticBody3D.new()
			_corpo_vidro.collision_layer = CAMADA_VIDRO
			add_child(_corpo_vidro)
		return _corpo_vidro
	if _corpo == null:
		_corpo = StaticBody3D.new()
		_corpo.collision_layer = 1
		add_child(_corpo)
	return _corpo


func solido(forma: Shape3D, onde: Transform3D, de_vidro := false) -> CollisionShape3D:
	var s := CollisionShape3D.new()
	s.shape = forma
	s.transform = onde
	corpo(de_vidro).add_child(s)
	return s


## Colisão sem visual. Também serve de parede invisível.
func bloqueio(tam: Vector3, em: Vector3, giro := Vector3.ZERO, de_vidro := false) -> CollisionShape3D:
	# Corrimão de escada é parede fina e inclinada. A cápsula prende na ponta de uma caixa torta (36 de 60 aproximações, medido em
	# scenes/test/quina.tscn); o mesmo corrimão com as pontas a prumo não segura ninguém.
	var no_x := absf(giro.z) > 0.02 and absf(giro.x) < 0.001 and tam.z < 0.4
	var no_z := absf(giro.x) > 0.02 and absf(giro.z) < 0.001 and tam.x < 0.4
	if tam.y > 0.5 and (no_x or no_z):
		var pts := PackedVector3Array()
		for s: float in [-0.5, 0.5]:
			for l: float in [-0.5, 0.5]:
				for a: float in [-0.5, 0.5]:
					if no_x:
						pts.append(Vector3(tam.x * s * cos(giro.z), tam.x * s * sin(giro.z) + tam.y * a, tam.z * l))
					else:
						pts.append(Vector3(tam.x * l, -tam.z * s * sin(giro.x) + tam.y * a, tam.z * s * cos(giro.x)))
		var cv := ConvexPolygonShape3D.new()
		cv.points = pts
		return solido(cv, Transform3D(Basis(Vector3.UP, giro.y), em), de_vidro)
	var f := BoxShape3D.new()
	f.size = tam
	return solido(f, Transform3D(Basis.from_euler(giro), em), de_vidro)


## Caixa pelo centro. lote != "" vira um nó separado ("Lote_nome") para ligar/desligar;
## lotes "luz*" nascem apagados; lote "vidro" usa a colisão de vidro.
func caixa(tam: Vector3, em: Vector3, m: Material, colide := true, giro := Vector3.ZERO, lote := "") -> void:
	var t := Transform3D(Basis.from_euler(giro).scaled_local(tam), em)
	peca(_cubo(), t, m, lote)
	if colide:
		bloqueio(tam, em, giro, lote == "vidro")
	# placa grande e opaca tampa o que está atrás dela (poupa a placa de vídeo nos andares enormes)
	if lote == "" and int(tam.x > 1.8) + int(tam.y > 1.8) + int(tam.z > 1.8) >= 2 and not (m is BaseMaterial3D and (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED):
		_oclusores.append(t)


## Cilindro pelo centro; raio_topo < 0 = igual à base. Cone: raio_topo 0.
func cilindro(raio: float, alt: float, em: Vector3, m: Material, colide := true, giro := Vector3.ZERO, raio_topo := -1.0, lote := "", lados := 28) -> void:
	var prop := 1.0 if raio_topo < 0.0 else raio_topo / raio
	peca(_cil(snappedf(prop, 0.01), lados), Transform3D(Basis.from_euler(giro).scaled_local(Vector3(raio, alt, raio)), em), m, lote)
	if colide:
		var f := CylinderShape3D.new()
		f.radius = maxf(raio, maxf(raio_topo, 0.0))
		f.height = alt
		solido(f, Transform3D(Basis.from_euler(giro), em), lote == "vidro")


func esfera(raios: Vector3, em: Vector3, m: Material, colide := false, giro := Vector3.ZERO, lote := "") -> void:
	peca(_esf(), Transform3D(Basis.from_euler(giro).scaled_local(raios), em), m, lote)
	if colide:
		var f := SphereShape3D.new()
		f.radius = maxf(raios.x, raios.z)
		solido(f, Transform3D(Basis.IDENTITY, em))


## Placa horizontal: piso (topo em y) de x0,z0 a x1,z1.
func piso(x0: float, z0: float, x1: float, z1: float, y: float, m: Material, esp := 0.3) -> void:
	caixa(Vector3(absf(x1 - x0), esp, absf(z1 - z0)), Vector3((x0 + x1) * 0.5, y - esp * 0.5, (z0 + z1) * 0.5), m)


func teto(x0: float, z0: float, x1: float, z1: float, y: float, m: Material, esp := 0.3) -> void:
	piso(x0, z0, x1, z1, y + esp, m, esp)


## Parede de a até b (no chão), com vãos. vaos: [{em: metros desde a (centro do vão), larg, alt, base = 0}]
## o: {rodape: Material, alt_rodape: 0.12, moldura: Material, larg_moldura: 0.10, cornija: Material, lote}
func parede(a: Vector3, b: Vector3, alt: float, esp: float, m: Material, vaos := [], o := {}) -> void:
	var d := b - a
	var comp := Vector2(d.x, d.z).length()
	var u := Vector3(d.x, 0, d.z) / comp
	var yaw := atan2(-d.z, d.x)
	var lote := str(o.get("lote", ""))
	var vs := vaos.duplicate()
	vs.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return float(p["em"]) < float(q["em"]))
	var trecho := func(x0: float, x1: float, y0: float, y1: float, mat: Material, e: float, col: bool, fora := 0.0) -> void:
		if x1 - x0 < 0.005 or y1 - y0 < 0.005:
			return
		var c := a + u * ((x0 + x1) * 0.5) + Vector3(0, (y0 + y1) * 0.5, 0) + Vector3(-u.z, 0, u.x) * fora
		caixa(Vector3(x1 - x0, y1 - y0, e), c, mat, col, Vector3(0, yaw, 0), lote)
	var x := 0.0
	var livres := []
	for v: Dictionary in vs:
		var i := float(v["em"]) - float(v["larg"]) * 0.5
		var f := i + float(v["larg"])
		var base := float(v.get("base", 0.0))
		var topo := base + float(v["alt"])
		trecho.call(x, i, 0.0, alt, m, esp, true)
		trecho.call(i, f, 0.0, base, m, esp, true)
		trecho.call(i, f, topo, alt, m, esp, true)
		if base <= 0.0:
			livres.append([i, f])
		if o.has("moldura"):
			var lm := float(o.get("larg_moldura", 0.10))
			var em_ := esp + 0.05
			trecho.call(i, i + lm, base, topo, o["moldura"], em_, true)
			trecho.call(f - lm, f, base, topo, o["moldura"], em_, true)
			trecho.call(i - lm * 0.4, f + lm * 0.4, topo - lm, topo + lm * 0.3, o["moldura"], em_ + 0.02, false)
			if base > 0.0:
				trecho.call(i - lm * 0.6, f + lm * 0.6, base - 0.02, base + 0.05, o["moldura"], em_ + 0.10, false)
		x = f
	trecho.call(x, comp, 0.0, alt, m, esp, true)
	for faixa: Array in [["rodape", 0.0, float(o.get("alt_rodape", 0.12))], ["cornija", alt - 0.16, alt + 0.003]]:
		if not o.has(faixa[0]):
			continue
		var c0 := 0.0
		for l: Array in (livres if faixa[0] == "rodape" else []):                  # 3 mm a mais em cada ponta: na quina da parede quem aparece é o rodapé
			trecho.call(c0 - 0.003, float(l[0]) + 0.003, faixa[1], faixa[2], o[faixa[0]], esp + 0.04, false)
			c0 = l[1]
		trecho.call(c0 - 0.003, comp + 0.003, faixa[1], faixa[2], o[faixa[0]], esp + 0.04, false)


## Lance reto de escada. em = centro da base do primeiro degrau; sobe para onde yaw olha (-Z local).
func escada_reta(em: Vector3, yaw: float, larg: float, altura: float, comp: float, m: Material, lateral: Material = null) -> void:
	var n := maxi(2, int(round(altura / 0.175)))
	var b := Basis(Vector3.UP, yaw)
	for i in n:
		var h := altura * (i + 1) / n
		var z := -comp * (i + 0.5) / n
		caixa(Vector3(larg, altura / n + 0.02, comp / n + 0.03), em + b * Vector3(0, h - altura / n * 0.5, z), m, false, Vector3(0, yaw, 0))
		if lateral != null and h > altura / n:
			caixa(Vector3(larg - 0.06, h - altura / n, comp / n), em + b * Vector3(0, (h - altura / n) * 0.5, z), lateral, false, Vector3(0, yaw, 0))
	# o corpo sobe por uma rampa invisível que encosta na quina dos degraus
	var ang := atan2(altura, comp)
	var hip := Vector2(altura, comp).length()
	var rb := b * Basis(Vector3.RIGHT, ang)
	bloqueio(Vector3(larg, 0.3, hip + 0.12), em + b * Vector3(0, altura * 0.5, -comp * 0.5) - rb.y * 0.15, rb.get_euler())


## Escada caracol. Sobe no sentido anti-horário a partir de yaw. Colisão em rampa contínua.
func escada_caracol(em: Vector3, raio: float, altura: float, voltas: float, m: Material, miolo := 0.25, yaw := 0.0) -> void:
	var n := int(altura / 0.18)
	for i in n:
		var a0 := yaw + TAU * voltas * i / n
		var a1 := yaw + TAU * voltas * (i + 1) / n
		var am := (a0 + a1) * 0.5
		var y := altura * (i + 1) / n
		var lb := raio * absf(a1 - a0) + 0.06
		caixa(Vector3(lb, 0.05, raio - miolo), em + Vector3(sin(am), 0, cos(am)) * (raio + miolo) * 0.5 + Vector3(0, y - 0.025, 0), m, false, Vector3(0, am, 0))
	# Colisão: rampa em hélice, em células pequenas. Um triângulo que fosse do miolo à borda teria mais de 60° de
	# inclinação e viraria parede no meio de cada degrau.
	var faces := PackedVector3Array()
	var gomos := maxi(8, int(ceil(absf(voltas) * 60.0)))
	var aneis := 5
	for i in gomos:
		for k in aneis:
			var q := []
			for v: Array in [[i, k], [i, k + 1], [i + 1, k + 1], [i + 1, k]]:
				var t := float(v[0]) / gomos
				var a := yaw + TAU * voltas * t
				var r := lerpf(miolo, raio, float(v[1]) / aneis)
				q.append(Vector3(sin(a) * r, altura * t, cos(a) * r))
			faces.append_array([q[0], q[1], q[2], q[0], q[2], q[3], q[0], q[2], q[1], q[0], q[3], q[2]])
	cilindro(miolo, altura + 0.02, em + Vector3(0, altura * 0.5 + 0.01, 0), m, false)        # 2 cm acima do último degrau
	var c := CylinderShape3D.new()                           # afasta o corpo de onde a hélice passa de 41 graus
	c.radius = maxf(miolo, altura / absf(voltas) / TAU / tan(deg_to_rad(41.0)) - 0.32)
	c.height = altura
	solido(c, Transform3D(Basis.IDENTITY, em + Vector3(0, altura * 0.5, 0)))
	var f := ConcavePolygonShape3D.new()
	f.backface_collision = true
	f.set_faces(faces)
	solido(f, Transform3D(Basis.IDENTITY, em))


## Guarda-corpo de a até b. painel: material entre os montantes (vidro usa a colisão de vidro) ou null.
func guarda(a: Vector3, b: Vector3, metal: Material, painel: Material = null, alt := 1.05, passo := 1.6) -> void:
	var v := b - a
	var comp := v.length()
	var giro := Vector3(0, atan2(-v.z, v.x), atan2(v.y, Vector2(v.x, v.z).length()))
	var meio := (a + b) * 0.5
	caixa(Vector3(comp, 0.06, 0.07), meio + Vector3(0, alt, 0), metal, false, giro)
	var n := maxi(1, int(round(comp / passo)))
	for i in n + 1:
		caixa(Vector3(0.05, alt, 0.05), a + v * (float(i) / n) + Vector3(0, alt * 0.5, 0), metal, false, Vector3(0, giro.y, 0))
	if painel != null:
		caixa(Vector3(comp, alt - 0.18, 0.02), meio + Vector3(0, alt * 0.5, 0), painel, false, giro, "vidro" if painel.albedo_color.a < 1.0 else "")
	else:
		for k in 3:
			caixa(Vector3(comp, 0.025, 0.025), meio + Vector3(0, alt * (0.25 + 0.22 * k), 0), metal, false, giro)
	bloqueio(Vector3(comp, alt + 0.1, 0.12), meio + Vector3(0, alt * 0.5, 0), giro, true)


## Tubo que passa pelos pontos (cano, corrimão, cabo, toboágua). Suavizado se curva = true.
func tubo(pts: PackedVector3Array, raio: float, m: Material, colide := false, curva := true, lados := 12) -> MeshInstance3D:
	var c := Curve3D.new()
	c.bake_interval = maxf(0.05, raio)
	for i in pts.size():
		var t := Vector3.ZERO
		if curva and pts.size() > 2:
			t = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]) / 6.0
		c.add_point(pts[i], -t, t)
	var p := c.get_baked_points() if curva else pts
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var up := Vector3.UP
	var dist := 0.0
	for i in p.size():
		var dir := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
		if absf(dir.dot(up)) > 0.98:
			up = Vector3.RIGHT
		var l := dir.cross(up).normalized()
		up = l.cross(dir).normalized()
		if i > 0:
			dist += p[i].distance_to(p[i - 1])
		for k in lados + 1:
			var a := TAU * k / lados
			var nrm := l * cos(a) + up * sin(a)
			st.set_normal(nrm)
			st.set_uv(Vector2(float(k) / lados, dist))
			st.add_vertex(p[i] + nrm * raio)
	for i in p.size() - 1:
		for k in lados:
			var q := i * (lados + 1) + k
			for ix in [q, q + 1, q + lados + 1, q + 1, q + lados + 2, q + lados + 1]:
				st.add_index(ix)
	return malha(st.commit(), Transform3D.IDENTITY, m, colide)


## Polígono (planta em XZ) extrudado para cima. em = canto (0,0) do polígono no chão.
func prisma(planta: PackedVector2Array, alt: float, em: Vector3, m: Material, colide := true) -> MeshInstance3D:
	if Geometry2D.is_polygon_clockwise(planta):
		planta.reverse()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var tri := Geometry2D.triangulate_polygon(planta)
	for i in range(0, tri.size(), 3):
		for k in [0, 1, 2]:
			var p := planta[tri[i + k]]
			st.add_vertex(Vector3(p.x, alt, p.y))
		for k in [0, 2, 1]:
			var p := planta[tri[i + k]]
			st.add_vertex(Vector3(p.x, 0, p.y))
	for i in planta.size():
		var p := planta[i]
		var q := planta[(i + 1) % planta.size()]
		for v in [Vector3(p.x, 0, p.y), Vector3(p.x, alt, p.y), Vector3(q.x, alt, q.y), Vector3(p.x, 0, p.y), Vector3(q.x, alt, q.y), Vector3(q.x, 0, q.y)]:
			st.add_vertex(v)
	st.generate_normals()
	return malha(st.commit(), Transform3D(Basis.IDENTITY, em), m, colide)


## Malha solta. colide = trimesh.
func malha(mesh: Mesh, onde: Transform3D, m: Material = null, colide := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = onde
	if m != null:
		mi.material_override = m
	add_child(mi)
	if colide:
		var f := mesh.create_trimesh_shape()
		f.backface_collision = true
		solido(f, onde)
	return mi


## Fecha os lotes. O main chama depois de construir(); chame de novo se criar peças mais tarde.
func fechar_lotes() -> void:
	if not _monte.is_empty():                          # peça de por() enfileirada depois da última ala
		if OS.is_debug_build():
			print("[FITA02] por() pendente: ", _monte.keys().map(func(k: String) -> String: return "%s x%d" % [k.get_slice("|", 0), _monte[k].size()]))
		despejar()
	for k: Array in _lotes:
		var mi := repetir(k[0], _lotes[k], k[1])
		if k[2] != "" and k[2] != "vidro":
			mi.name = "Lote_%s" % k[2] if not has_node("Lote_%s" % k[2]) else "Lote_%s_%d" % [k[2], get_child_count()]
			mi.add_to_group("lote_" + str(k[2]))
			mi.visible = not str(k[2]).begins_with("luz")
		var mat := k[1] as BaseMaterial3D
		if k[2] == "vidro" or (mat != null and (mat.emission_energy_multiplier > 1.2 and mat.emission_enabled)):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lotes.clear()
	if _oclusores.is_empty():
		return
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for t in _oclusores:
		var b := v.size()
		for c in 8:
			v.append(t * (Vector3(c & 1, (c >> 1) & 1, (c >> 2) & 1) - Vector3.ONE * 0.5) )
		for q: int in [0, 2, 1, 1, 2, 3, 4, 5, 6, 5, 7, 6, 0, 1, 4, 1, 5, 4, 2, 6, 3, 3, 6, 7, 0, 4, 2, 2, 4, 6, 1, 3, 5, 3, 7, 5]:
			ix.append(b + q)
	var oc := ArrayOccluder3D.new()
	oc.set_arrays(v, ix)
	var oi := OccluderInstance3D.new()
	oi.occluder = oc
	add_child(oi)
	_oclusores.clear()


## Liga/desliga todas as peças de um lote.
func lote(nome: String, visivel: bool) -> void:
	for n: Node in get_tree().get_nodes_in_group("lote_" + nome):
		if is_ancestor_of(n):
			(n as Node3D).visible = visivel


func repetir(mesh: Mesh, onde: Array[Transform3D], m: Material = null) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = onde.size()
	for i in onde.size():
		mm.set_instance_transform(i, onde[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	if m != null:
		mi.material_override = m
	add_child(mi)
	return mi


# ------------------------------------------------------------------ modelos
## Resolve o nome do catálogo (data/fita02/modelos.json; veja docs/fita02/catalogo/) ou um caminho res://.
static func cena(nome: String) -> PackedScene:
	if not _ja(2, nome):
		var cam := nome
		if not nome.begins_with("res://"):
			cam = "res://assets/%s/mod/%s.glb" % ["fita01" if nome.begins_with("f01_") else "fita02", nome]
			if not ResourceLoader.exists(cam):
				cam = str(Fita02Dados.modelos().get(nome, {}).get("path", ""))
		_cenas[nome] = load(cam) if cam != "" and ResourceLoader.exists(cam) else null
		if _cenas[nome] == null:
			push_warning("[FITA02] modelo ausente: " + nome)
		else:
			_vestir(_cenas[nome], nome)
	return _cenas[nome]


## Troca, uma vez por malha, os materiais que o Blender deixou só com nome:
##   "ph|textura|metros|hex|rug|metal"   PBR compartilhado (triplanar no espaço do objeto)
##   "liso|hex|rug|metal|brilho"         cor lisa; brilho > 0 = aceso
##   "vidro|hexaa"                       vidro com alfa
static func _vestir(pc: PackedScene, nome := "") -> void:
	var n := pc.instantiate() as Node3D
	for ap: AnimationPlayer in n.find_children("*", "AnimationPlayer", true, false):      # nenhum boneco desliza parado
		for a: String in ["parado", "andar", "correr"]:
			if ap.has_animation(a):
				ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	var camadas: Dictionary = Fita02Dados.camadas().get(nome, {})
	var parte := 0
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var sobe: Dictionary = camadas.get(str(parte), {})
		parte += 1
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			if m != null and "|" in m.resource_name:
				var novo := mat_de_nome(m.resource_name)
				if novo != null:
					mi.mesh.surface_set_material(i, novo)
					m = novo
			# duas partes do modelo no mesmo plano: a de menor área sobe um nada (data/fita02/camadas.json, feito pelo planos.sh)
			if sobe.has(str(i)) and m is BaseMaterial3D:
				var d := m.duplicate() as BaseMaterial3D
				d.grow = true
				d.grow_amount = 0.00015 * float(sobe[str(i)]) / maxf(0.001, (n.transform * _ate(mi, n)).basis.get_scale().x)
				mi.mesh.surface_set_material(i, d)
	n.free()


static func mat_de_nome(nome: String) -> Material:
	var p := nome.split("|")
	var f := func(i: int, padrao: float) -> float: return float(p[i]) if p.size() > i and p[i] != "" else padrao
	match p[0]:
		"ph":
			return pbr(p[1], f.call(2, 1.0), Color(p[3]) if p.size() > 3 and p[3] != "" else Color.WHITE, {"rug": f.call(4, 1.0), "metal": f.call(5, 0.0), "local": true})
		"phn":       # triplanar, só com o relevo da textura (a cor é exatamente a do nome)
			return pbr(p[1], f.call(2, 1.0), Color(p[3]), {"rug": f.call(4, 1.0), "metal": f.call(5, 0.0), "local": true, "so_relevo": true})
		"liso":
			return liso(Color(p[1]), f.call(2, 0.8), f.call(3, 0.0), f.call(4, 0.0))
		"vidro":
			return vidro(Color(p[1]))
		"uv":        # tecido preso ao corpo: usa o UV do modelo (o triplanar escorregaria na animação)
			return pbr(p[1], f.call(2, 1.0), Color(p[3]) if p.size() > 3 and p[3] != "" else Color.WHITE, {"rug": f.call(4, 1.0), "metal": f.call(5, 0.0), "uv": true})
		"uvn":       # o mesmo, só com o relevo da textura (a cor é exatamente a do nome)
			return pbr(p[1], f.call(2, 1.0), Color(p[3]), {"rug": f.call(4, 1.0), "metal": f.call(5, 0.0), "uv": true, "so_relevo": true})
		"bon":       # boneco pintado: um atlas por personagem (tools/fita02/bonecos)
			return boneco(p[1], f.call(2, 0.8), f.call(3, 0.0), f.call(4, 0.0))
		"pele", "cor":
			return pele(f.call(1, 0.55), f.call(2, 7.0) if p[0] == "pele" else 0.0)
	return null


## Personagem pintado: a cor inteira vem do atlas dele. brilho > 0 = o que está pintado ali acende.
static func boneco(quem: String, rug := 0.8, metal := 0.0, brilho := 0.0) -> StandardMaterial3D:
	var k := "bon|%s|%s|%s|%s" % [quem, rug, metal, brilho]
	if not _ja(0, k):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/fita02/tex/bon_%s.jpg" % quem)
		m.albedo_color = Color(0.84, 0.84, 0.84)      # a pele clara estoura sem esta folga
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.roughness = maxf(rug, POLIDO)
		m.metallic = metal
		m.metallic_specular = 0.28
		if brilho > 0.0:
			m.emission_enabled = true
			m.emission_texture = m.albedo_texture
			m.emission = Color.BLACK
			m.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
			m.emission_energy_multiplier = brilho
		_mats[k] = m
	return _mats[k]


## Pele e cabelo das criaturas: a cor vem dos vértices. poros = repetições do relevo por metro de UV (0 = liso).
static func pele(rug := 0.55, poros := 7.0) -> StandardMaterial3D:
	var k := "pele|%s|%s" % [rug, poros]
	if not _ja(0, k):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = maxf(rug, POLIDO)
		m.metallic_specular = 0.45
		if poros > 0.0:
			if _poro == null:
				var fr := FastNoiseLite.new()
				fr.noise_type = FastNoiseLite.TYPE_CELLULAR
				fr.frequency = 0.09
				fr.fractal_octaves = 3
				_poro = NoiseTexture2D.new()
				_poro.width = 256
				_poro.height = 256
				_poro.seamless = true
				_poro.as_normal_map = true
				_poro.bump_strength = 3.0
				_poro.noise = fr
			m.normal_enabled = true
			m.normal_texture = _poro
			m.normal_scale = 0.55
			m.uv1_scale = Vector3.ONE * poros
		else:
			m.cull_mode = BaseMaterial3D.CULL_DISABLED      # mecha de cabelo é fita: dois lados
		_mats[k] = m
	return _mats[k]


## Põe um modelo com a base no chão e o centro em XZ. o: {alt: altura final em metros, esc: escala,
## colide: "caixa"(padrão)|"malha"|"", sombra: true, bruto: true (não recentra), tinta: Color}
func modelo(nome: String, em: Vector3, yaw := 0.0, o := {}) -> Node3D:
	var pai := Node3D.new()
	pai.position = em
	pai.rotation.y = yaw
	add_child(pai)
	var c := cena(nome)
	if c == null:
		return pai
	var n := c.instantiate() as Node3D
	pai.add_child(n)
	var cx := caixa_de(n)
	var esc := float(o.get("esc", 1.0))
	if o.has("alt") and cx.size.y > 0.001:
		esc = float(o["alt"]) / cx.size.y
	n.scale *= esc
	n.position *= esc
	var desloca := Vector3.ZERO if o.get("bruto", false) else -Vector3(cx.get_center().x, cx.position.y, cx.get_center().z) * esc
	n.position += desloca
	if n.find_children("*", "Skeleton3D", true, false).is_empty():
		n.transform = _desempate_modelo(nome, cx.get_center() * esc + desloca, cx.size * esc) * n.transform
	var parte := -1
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		parte += 1
		mi.set_meta("modelo", [nome, parte])
		if not o.get("sombra", true):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if o.has("tinta"):
			for i in mi.mesh.get_surface_count():
				var mt := mi.mesh.surface_get_material(i)
				if mt is BaseMaterial3D:
					var t := mt.duplicate() as BaseMaterial3D
					t.albedo_color *= o["tinta"]
					mi.set_surface_override_material(i, t)
	if registra:
		postos.append([nome, pai])
	var tipo := str(o.get("colide", "caixa"))
	if tipo == "caixa":
		var f := BoxShape3D.new()
		f.size = (cx.size * esc).max(Vector3.ONE * 0.04)
		var b := Basis(Vector3.UP, yaw)
		solido(f, Transform3D(b, em + b * Vector3(0, cx.size.y * esc * 0.5, 0)))
	elif tipo == "malha":
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			solido(mi.mesh.create_trimesh_shape(), global_transform.affine_inverse() * mi.global_transform if is_inside_tree() else pai.transform * _ate(mi, pai))
	return pai


static func _ate(n: Node3D, raiz: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	while n != raiz and n != null:
		t = n.transform * t
		n = n.get_parent() as Node3D
	return t


## AABB das malhas do nó, no espaço dele.
static func caixa_de(raiz: Node3D) -> AABB:
	var r := AABB()
	var tem := false
	var lista: Array = raiz.find_children("*", "MeshInstance3D", true, false)
	if raiz is MeshInstance3D:
		lista.append(raiz)
	for mi: MeshInstance3D in lista:
		var b := (raiz.transform * _ate(mi, raiz)) * mi.get_aabb()
		r = b if not tem else r.merge(b)
		tem = true
	return r


## Muitas cópias do mesmo modelo (MultiMesh por superfície). ts: base no chão, como modelo().
## o: {alt, esc, colide: "caixa"|"", sombra}
static func tingir(malha: Mesh, o: Dictionary) -> Mesh:
	var m := malha.duplicate() as Mesh
	var tela := str(o.get("tela", ""))
	for i in m.get_surface_count():
		var s := m.surface_get_material(i) as BaseMaterial3D
		if s == null:
			continue
		var d := s.duplicate() as BaseMaterial3D
		if tela != "" and s.resource_name == tela:
			d.emission_enabled = false
			d.albedo_color = s.albedo_color * Color(0.05, 0.055, 0.06)
			d.roughness = 0.12
		else:
			d.albedo_color = s.albedo_color * (o.get("tinta", Color.WHITE) as Color)
			d.emission_energy_multiplier = s.emission_energy_multiplier * float(o.get("emissao", 1.0))
		m.surface_set_material(i, d)
	return m


func espalhar(nome: String, ts: Array[Transform3D], o := {}) -> void:
	var c := cena(nome)
	if c == null or ts.is_empty():
		return
	var n := c.instantiate() as Node3D
	var cx := caixa_de(n)
	var esc := float(o.get("esc", 1.0))
	if o.has("alt") and cx.size.y > 0.001:
		esc = float(o["alt"]) / cx.size.y
	var bruto := bool(o.get("bruto", false))            # true = a origem é a do modelo (peças de parede, de teto)
	var ajuste := Transform3D(Basis.from_scale(Vector3.ONE * esc), Vector3.ZERO if bruto else -Vector3(cx.get_center().x, cx.position.y, cx.get_center().z) * esc)
	ajuste = _desempate_modelo(nome, ajuste * cx.get_center(), cx.size * esc) * ajuste
	if registra:
		for t in ts:
			postos.append([nome, t * (ajuste * cx)])
	var grupos := {}
	for t in ts:
		var c3 := Vector3i((t.origin / PEDACO).floor())
		var g := Vector4i(c3.x, c3.y, c3.z, 1 if t.basis.determinant() < 0.0 else 0)      # w = 1: peça espelhada
		if not grupos.has(g):
			grupos[g] = [] as Array[Transform3D]
		grupos[g].append(t)
	var parte := -1
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		parte += 1
		var loc := ajuste * n.transform * _ate(mi, n)
		var malha := tingir(mi.mesh, o) if o.has("tinta") or o.has("emissao") else mi.mesh
		for g: Vector4i in grupos:
			# MultiMesh não inverte a face de uma instância espelhada; o nó inteiro espelhado, sim
			var vira := Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO) if g.w == 1 else Transform3D.IDENTITY
			var lista: Array[Transform3D] = []
			for t: Transform3D in grupos[g]:
				lista.append(vira * t * loc)
			var r := repetir(malha, lista)
			r.transform = vira
			r.set_meta("modelo", [nome, parte])
			if not o.get("sombra", true):
				r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if str(o.get("colide", "")) == "caixa":
		var f := BoxShape3D.new()
		f.size = cx.size * esc
		for t in ts:
			solido(f, t * Transform3D(Basis.IDENTITY, cx.get_center() * esc if bruto else Vector3(0, cx.size.y * esc * 0.5, 0)))
	n.free()


# ------------------------------------------------------------------ peças de montar
var _monte := {}                  # peça repetida -> transformações, até despejar()
var _miudos := {}             # nome -> true: peça de por() pequena demais para valer a sombra que custa
var _alas: Array[Dictionary] = []
var sem_gi := 0.35                # luz ambiente (×) quando a qualidade desliga a luz indireta. Medido com --opcoes --so=calibra: com 1,7 o Pátio ficava quatro vezes mais claro no BAIXO
var flash := 1.0                  # força do flash da câmera (de dia, atrás de um vidro, quase nada)


## Material com estampa própria (assets/fita02/tex/<arq>) por cima do relevo de um PBR do catálogo ("" = sem relevo).
## o: {tinta, rug, normal, brilho, uv (usa o UV da malha)}
static func estampa(arq: String, metros: float, base := "dirty_carpet", o := {}) -> StandardMaterial3D:
	var k := "est|%s|%s|%s|%s" % [arq, metros, base, o]
	if not _ja(0, k):
		var m: StandardMaterial3D
		if base == "":                                  # pedra polida, pintura
			m = StandardMaterial3D.new()
			if not o.get("uv", false):
				m.uv1_triplanar = true
				m.uv1_world_triplanar = true
				m.uv1_triplanar_sharpness = 6.0
			m.uv1_scale = Vector3.ONE / metros
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		else:
			m = pbr(base, metros, Color.WHITE, {"so_relevo": true, "uv": o.get("uv", false)}).duplicate() as StandardMaterial3D
		m.albedo_texture = load(TEX_PROPRIA + arq)
		m.albedo_color = o.get("tinta", Color.WHITE)
		m.roughness = float(o.get("rug", 1.0))
		m.normal_scale = float(o.get("normal", 0.5))
		if float(o.get("brilho", 0.0)) > 0.0:
			m.emission_enabled = true
			m.emission_texture = m.albedo_texture
			m.emission_energy_multiplier = float(o["brilho"])
		_mats[k] = m
	return _mats[k]


## Parede pintada: só o relevo do reboco e a cor. rug baixo = tinta a óleo.
static func gesso(cor := Color("efe4cc"), rug := 1.0) -> StandardMaterial3D:
	return pbr("painted_plaster_wall", 3.0, cor, {"so_relevo": true, "rug": rug})


## Gesso de teto: devolve um pouco da luz que o chão rebate.
static func forro(cor := Color("efe4cc"), brilho := 0.10) -> StandardMaterial3D:
	var k := "forro|%s|%s" % [cor.to_html(), brilho]
	if not _ja(0, k):
		var m := gesso(cor).duplicate() as StandardMaterial3D
		m.emission_enabled = true
		m.emission = cor
		m.emission_energy_multiplier = brilho
		_mats[k] = m
	return _mats[k]


## Guarda uma peça repetida; despejar() cria todas de uma vez. A origem é a do modelo.
func por(nome: String, em: Vector3, yaw := 0.0, esc := Vector3.ONE, colide := "", tinta := Color.WHITE) -> void:
	por_t(nome, Transform3D(Basis(Vector3.UP, yaw).scaled_local(esc), em), colide, tinta)


## O mesmo com a transformação inteira (peça inclinada).
func por_t(nome: String, t: Transform3D, colide := "", tinta := Color.WHITE) -> void:
	var k := "%s|%s|%s" % [nome, colide, tinta.to_html()]
	if not _monte.has(k):
		_monte[k] = [] as Array[Transform3D]
	_monte[k].append(t)


func despejar() -> void:
	for k: String in _monte:
		var p := k.split("|")
		var o := {"bruto": true, "colide": p[1], "sombra": not _miudos.has(p[0])}
		if p[2] != "ffffffff":
			o["tinta"] = Color(p[2])
		espalhar(p[0], _monte[k], o)
	_monte.clear()


## Imagem plana encostada numa parede ou no chão (deitada = virada para cima). grade/i = pedaço de um atlas.
## Vai para o lote comum: sai barato repetir. o: {brilho, alfa, macio (transparência suave), grade: Vector2i, i, gira, deitada, tinta, lote}
func quadro(arq: String, em: Vector3, yaw: float, tam: Vector2, o := {}) -> void:
	var k := "quad|%s|%s|%s|%s|%s|%s|%s" % [arq, o.get("brilho", 0.0), o.get("alfa", false), o.get("macio", false), o.get("grade", Vector2i.ONE), o.get("i", 0), o.get("tinta", Color.WHITE)]
	if not _ja(0, k):
		var m := imagem(arq if arq.begins_with("res://") else TEX_PROPRIA + arq, float(o.get("brilho", 0.0)), o.get("alfa", false)).duplicate() as StandardMaterial3D
		if o.get("macio", false):
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = o.get("tinta", Color.WHITE)
		var g: Vector2i = o.get("grade", Vector2i.ONE)
		var i := int(o.get("i", 0))
		m.uv1_scale = Vector3(1.0 / g.x, 1.0 / g.y, 1)
		m.uv1_offset = Vector3(float(i % g.x) / g.x, float(i / g.x) / g.y, 0)
		m.texture_repeat = false
		_mats[k] = m
	var b := Basis(Vector3.UP, yaw)
	if o.get("deitada", false):
		b = b * Basis(Vector3.RIGHT, -PI * 0.5)
	b = b * Basis(Vector3.BACK, float(o.get("gira", 0.0)))
	if registra:
		planos.append([arq.get_file(), Transform3D(b, em), tam])
	peca(_placa(), Transform3D(b.scaled_local(Vector3(tam.x, tam.y, 1.0)), em + b.z * FOLGA_IMAGEM), _mats[k], str(o.get("lote", "")))


static var _placa_: QuadMesh
static func _placa() -> QuadMesh:
	if _placa_ == null:
		_placa_ = QuadMesh.new()
		_placa_.size = Vector2.ONE
	return _placa_


## Uma ala do andar: o que fn() construir só é desenhado quando a jogadora está numa das caixas (de onde dá para ver).
## Colisão, portas, sons e interações continuam valendo.
func ala(nome: String, caixas: Array, fn: Callable) -> Node3D:
	despejar()
	fechar_lotes()
	var n0 := get_child_count()
	fn.call()
	despejar()
	fechar_lotes()
	var levar: Array[Node] = []
	for i in range(n0, get_child_count()):
		var n := get_child(i)
		if n is Node3D and not (n is CollisionObject3D or n is AudioStreamPlayer3D or n is OccluderInstance3D or n is Fita02Porta):
			levar.append(n)
	var pai := Node3D.new()
	pai.name = "Ala_" + nome
	add_child(pai)
	for n in levar:
		n.reparent(pai, false)
	_alas.append({"no": pai, "caixas": caixas})
	set_process_internal(true)
	return pai


func _ver_alas() -> void:
	var p: Vector3 = main.player.global_position
	for a in _alas:
		var v := false
		for c: AABB in a["caixas"]:
			if c.has_point(p):
				v = true
				break
		if (a["no"] as Node3D).visible != v:
			(a["no"] as Node3D).visible = v


## Caixa no mapa para ala() e zonas: x0,z0 a x1,z1, do chão ao alto.
static func area(x0: float, z0: float, x1: float, z1: float, y0 := -6.0, y1 := 60.0) -> AABB:
	return AABB(Vector3(x0, y0, z0), Vector3(x1 - x0, y1 - y0, z1 - z0))


## Parede de televisões e monitores num lote só. lista: [[Transform3D, programa, semente], ...] (programas em sinal.gdshader).
## Devolve o material: "ligado" 0..1.
func telas(lista: Array, tam: Vector2, forca := 1.5, atlas := "") -> ShaderMaterial:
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
	return m


## Facho de luz no ar: cone aberto que sai de "em" na direção de "para".
func facho(em: Vector3, para: Vector3, raio0: float, raio1: float, cor: Color, forca := 0.2, queda := 1.6) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var comp := em.distance_to(para)
	for j in 9:
		var v := j / 8.0
		for i in 33:
			var a := TAU * i / 32.0
			st.set_uv(Vector2(i / 32.0, v))
			st.set_normal(Vector3(cos(a), sin(a), 0))
			st.add_vertex(Vector3(cos(a), sin(a), 0) * lerpf(raio0, raio1, v) + Vector3(0, 0, -comp * v))
	for j in 8:
		for i in 32:
			var q := j * 33 + i
			for k: int in [q, q + 1, q + 33, q + 1, q + 34, q + 33]:
				st.add_index(k)
	var up := Vector3.UP if absf((para - em).normalized().y) < 0.99 else Vector3.FORWARD
	var mi := malha(st.commit(), Transform3D(Basis.IDENTITY, em).looking_at(para, up), com_shader("res://shaders/fita02/facho.gdshader", {"cor": cor, "forca": forca, "queda": queda}))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


# ------------------------------------------------------------------ plantas
static var _malha_cacho: ArrayMesh
static var _malha_ramo: ArrayMesh


## Um cacho de sete folhas em leque (28 triângulos), preso na origem e aberto para +Y.
static func _cacho() -> ArrayMesh:
	if _malha_cacho != null:
		return _malha_cacho
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var giro := Basis(Vector3.UP, TAU * i / 6.0) if i < 6 else Basis.IDENTITY
		var cai := Basis(Vector3.RIGHT, 0.95 if i < 6 else 0.1)
		var b := giro * cai
		var c := 0.5 if i < 6 else 0.42
		var pts := [Vector3(0, 0, 0), Vector3(-0.13, c * 0.45, 0.03), Vector3(0, c * 0.5, -0.03), Vector3(0.13, c * 0.45, 0.03), Vector3(0, c, 0.05)]
		var uvs := [Vector2(0.5, 0), Vector2(0, 0.45), Vector2(0.5, 0.5), Vector2(1, 0.45), Vector2(0.5, 1)]
		for t: Array in [[0, 1, 2], [0, 2, 3], [1, 4, 2], [2, 4, 3]]:
			for k: int in t:
				st.set_uv(uvs[k])
				st.set_normal((b * Vector3(0, 0.25, 1.0) + Vector3(0, 0.6, 0)).normalized())
				st.add_vertex(b * pts[k])
	_malha_cacho = st.commit()
	return _malha_cacho


## Três cartões cruzados (6 triângulos) para o ramo.png: um aberto para +Y e dois inclinados, que dão volume.
static func _ramo() -> ArrayMesh:
	if _malha_ramo != null:
		return _malha_ramo
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q: Array in [[Basis.IDENTITY, Vector3(0, 0.10, 0), 1.0], [Basis(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, 0.95), Vector3(0, 0.16, 0), 0.86], [Basis(Vector3.UP, 2.7) * Basis(Vector3.RIGHT, 0.95), Vector3(0, 0.16, 0), 0.86]]:
		var b: Basis = q[0]
		var n := (b.y * 0.55 + Vector3.UP).normalized()
		for k: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_uv(k)
			st.set_normal(n)
			st.add_vertex(b * Vector3((k.x - 0.5) * q[2], 0, (k.y - 0.5) * q[2]) + q[1])
	_malha_ramo = st.commit()
	return _malha_ramo


## Cachos de folha em lote, balançando ao vento. o: cor, cor2, flor (Color) + flores (fração 0..1), vento, sombra, sem.
## Sem "malha" usa o ramo recortado (leve e detalhado); com "malha" (Fita02Flora, _cacho()) usa cor lisa ou por vértice.
func folhagem(ts: Array[Transform3D], o := {}) -> MultiMeshInstance3D:
	var g := RandomNumberGenerator.new()
	g.seed = int(o.get("sem", ts.size()))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = o.get("malha", _ramo())
	mm.instance_count = ts.size()
	var fl := float(o.get("flores", 0.0))
	for i in ts.size():
		mm.set_instance_transform(i, ts[i])
		mm.set_instance_custom_data(i, Color(g.randf(), g.randf(), 1.0 if g.randf() < fl else 0.0, 1.0))
	var m := ShaderMaterial.new()
	if o.has("malha"):
		m.shader = load("res://shaders/fita02/folhas.gdshader")
	else:
		m.shader = load("res://shaders/fita02/ramos.gdshader")
		m.set_shader_parameter("ramo", load("res://assets/fita02/tex/ramo.png"))
	m.set_shader_parameter("cor", o.get("cor", Color("2c4a1c")))
	m.set_shader_parameter("cor2", o.get("cor2", Color("6a8434")))
	m.set_shader_parameter("flor", o.get("flor", Color("e8a8c8")))
	m.set_shader_parameter("vento", float(o.get("vento", 0.05)))
	for k: String in ["usa_cor", "emissao", "rug", "luz_atravessa"]:
		if o.has(k):
			m.set_shader_parameter(k, float(o[k]))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	if o.has("longe"):
		mi.visibility_range_end = float(o["longe"])
	if not o.get("sombra", true):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


static func _galho(st: SurfaceTool, pts: PackedVector3Array, r0: float, r1: float, lados := 7) -> void:
	var up := Vector3.RIGHT
	var ini := 0
	var ant := []
	var dist := 0.0
	for i in pts.size():
		var dir := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		if absf(dir.dot(up)) > 0.95:
			up = Vector3.BACK
		var l := dir.cross(up).normalized()
		up = l.cross(dir).normalized()
		var raio := lerpf(r0, r1, float(i) / (pts.size() - 1))
		if i > 0:
			dist += pts[i].distance_to(pts[i - 1])
		var anel := []
		for k in lados + 1:
			var n := l * cos(TAU * k / lados) + up * sin(TAU * k / lados)
			anel.append([pts[i] + n * raio, n, Vector2(float(k) / lados * maxf(r0 * 6.0, 0.4), dist)])
		if i > 0:
			for k in lados:
				for q: Array in [ant[k], ant[k + 1], anel[k], ant[k + 1], anel[k + 1], anel[k]]:
					st.set_normal(q[1])
					st.set_uv(q[2])
					st.add_vertex(q[0])
		ant = anel
		ini += 1


## Árvore gerada na hora (~25 mil triângulos). o: copa (raio), folhas (nº de cachos), cor, cor2, flor, flores, sem,
## raio (tronco), tam (folha), tronco (Material), nua (sem folhas), cai (0..1: galhos pendentes, salgueiro).
func arvore(em: Vector3, alt := 6.0, o := {}) -> Node3D:
	var g := RandomNumberGenerator.new()
	g.seed = int(o.get("sem", absi(int(em.x * 31.0 + em.z * 17.0)) + 1))
	var copa := float(o.get("copa", alt * 0.38))
	var r0 := float(o.get("raio", alt * 0.030))
	var cai := float(o.get("cai", 0.0))
	var pai := Node3D.new()
	pai.position = em
	add_child(pai)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var torto := Vector3(g.randf_range(-0.05, 0.05), 0, g.randf_range(-0.05, 0.05)) * alt
	var forq := Vector3(torto.x, alt * 0.42, torto.z)
	_galho(st, PackedVector3Array([Vector3(0, -0.1, 0), Vector3(0, 0.12, 0), torto * 0.35 + Vector3(0, alt * 0.16, 0), torto * 0.8 + Vector3(0, alt * 0.30, 0), forq]), r0 * 1.45, r0 * 0.78, 10)
	for i in 5:           # raízes
		var a := TAU * i / 5.0 + g.randf()
		_galho(st, PackedVector3Array([Vector3(0, r0 * 1.8, 0), Vector3(cos(a), 0.4, sin(a)) * r0 * 1.6, Vector3(cos(a) * r0 * 3.4, -0.08, sin(a) * r0 * 3.4)]), r0 * 0.7, r0 * 0.12, 6)
	var pontas: Array[Vector3] = []
	var centro := Vector3(torto.x, alt * 0.70, torto.z)
	var n := int(o.get("galhos", 9))
	for i in n:
		var a := TAU * i / n + g.randf_range(-0.25, 0.25)
		var el := g.randf_range(-0.15, 0.95) if i % 3 != 0 else g.randf_range(0.7, 1.35)
		var d := Vector3(cos(a) * cos(el), sin(el), sin(a) * cos(el))
		var fim := centro + Vector3(d.x * copa, d.y * alt * 0.27, d.z * copa) * g.randf_range(0.70, 0.95)
		var ini := forq + Vector3(0, -alt * g.randf_range(0.0, 0.10), 0)
		var meio := ini.lerp(fim, 0.5) + Vector3(0, alt * 0.05, 0)
		_galho(st, PackedVector3Array([ini, ini.lerp(meio, 0.5) + Vector3(0, alt * 0.015, 0), meio, meio.lerp(fim, 0.6), fim]), r0 * 0.52, r0 * 0.10, 6)
		pontas.append(fim)
		pontas.append(meio.lerp(fim, 0.55))
		for k in 3:
			var p0 := meio.lerp(fim, g.randf_range(0.0, 0.7))
			var p1 := p0 + Vector3(g.randf_range(-1, 1), g.randf_range(-0.2, 0.8), g.randf_range(-1, 1)).normalized() * copa * g.randf_range(0.28, 0.48)
			_galho(st, PackedVector3Array([p0, p0.lerp(p1, 0.5) + Vector3(0, 0.05, 0), p1]), r0 * 0.16, r0 * 0.04, 4)
			pontas.append(p1)
	var tr := MeshInstance3D.new()
	tr.mesh = st.commit()
	tr.material_override = o.get("tronco", pbr("bark_brown_02", 0.8, Color("a89a88"), {"uv": true}))
	pai.add_child(tr)
	var f := CylinderShape3D.new()
	f.radius = r0 * 1.2
	f.height = alt * 0.42
	solido(f, Transform3D(Basis.IDENTITY, em + Vector3(0, alt * 0.21, 0)))
	if not o.get("nua", false):
		var ts: Array[Transform3D] = []
		var qt := int(o.get("folhas", 1500))
		var tam := float(o.get("tam", 0.55))
		for i in qt:
			var c := pontas[g.randi() % pontas.size()]
			var d := Vector3(g.randfn(), g.randfn() * 0.75, g.randfn()) * copa * 0.17
			var p := c + d - Vector3(0, cai * absf(g.randfn()) * alt * 0.22, 0)
			var fora := ((p - centro) * Vector3(1, 1.4, 1)).normalized().lerp(Vector3(0, 1, 0), 0.25 * (1.0 - cai)).normalized()
			if cai > 0.0:
				fora = fora.lerp(Vector3(0, -1, 0), cai * 0.8).normalized()
			var b := Basis(Quaternion(Vector3.UP, fora)) * Basis(Vector3.UP, g.randf() * TAU)
			ts.append(Transform3D(b.scaled(Vector3.ONE * tam * g.randf_range(0.7, 1.35)), em + p))
		var op := o.duplicate()
		op["sem"] = g.seed
		folhagem(ts, op)
	return pai


## Sebe podada entre dois pontos: miolo + folhas na casca. Tem colisão.
## o: os de folhagem() + miolo: Material, longe: metros até as folhas sumirem, junta: Array[Transform3D] que recebe as folhas.
func sebe(a: Vector3, b: Vector3, alt := 1.6, esp := 0.6, o := {}) -> void:
	var v := b - a
	var comp := v.length()
	var yaw := atan2(-v.z, v.x)
	var bs := Basis(Vector3.UP, yaw)
	var c := (a + b) * 0.5
	caixa(Vector3(comp, alt - 0.08, esp - 0.12), c + Vector3(0, alt * 0.5 - 0.04, 0), o.get("miolo", liso(Color("16240f"), 1.0)), true, Vector3(0, yaw, 0))
	var g := RandomNumberGenerator.new()
	g.seed = absi(int(a.x * 13.0 + a.z * 7.0 + comp * 101.0)) + 3
	var ts: Array[Transform3D] = []
	var tam := float(o.get("tam", 0.30))
	var dens := float(o.get("dens", 26.0))
	for q: Array in [[Vector3(0, 0, 1), comp, alt], [Vector3(0, 0, -1), comp, alt], [Vector3(0, 1, 0), comp, esp], [Vector3(1, 0, 0), esp, alt], [Vector3(-1, 0, 0), esp, alt]]:
		var n: Vector3 = q[0]
		for i in int(float(q[1]) * float(q[2]) * dens):
			var u := g.randf_range(-0.5, 0.5)
			var w := g.randf()
			var p := Vector3.ZERO
			if n.y > 0.5:
				p = Vector3(u * comp, alt - 0.06, (w - 0.5) * esp)
			elif absf(n.z) > 0.5:
				p = Vector3(u * comp, w * (alt - 0.04), n.z * (esp * 0.5 - 0.06))
			else:
				p = Vector3(n.x * (comp * 0.5 - 0.02), w * (alt - 0.04), u * esp)
			var fora := (n + Vector3(g.randf_range(-0.5, 0.5), g.randf_range(-0.1, 0.6), g.randf_range(-0.5, 0.5))).normalized()
			var bb := bs * Basis(Quaternion(Vector3.UP, fora)) * Basis(Vector3.UP, g.randf() * TAU)
			ts.append(Transform3D(bb.scaled(Vector3.ONE * tam * g.randf_range(0.7, 1.2)), c + bs * p))
	if o.has("junta"):                      # quem chama junta várias sebes num lote só (labirinto)
		(o["junta"] as Array[Transform3D]).append_array(ts)
		return
	folhagem(ts, o)


## Planta muitos pés de uma espécie de Fita02Flora, em lotes de 16 m. cores: [a, b] ou [a, b, terceira].
## o: esc, vento, sombra, longe (metros até sumir).
func flores(esp: String, pos: Array[Vector3], cores: Array, o := {}) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = hash(esp) + pos.size()
	var grupos := {}
	var esc := float(o.get("esc", 1.0))
	for p in pos:
		var k := Vector2i((Vector2(p.x, p.z) / 16.0).floor())
		if not grupos.has(k):
			grupos[k] = [] as Array[Transform3D]
		grupos[k].append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3.ONE * esc * g.randf_range(0.80, 1.20)), p))
	for k: Vector2i in grupos:
		folhagem(grupos[k], {"malha": Fita02Flora.malha(esp), "usa_cor": 1.0, "cor": cores[0], "cor2": cores[1], "flor": cores[mini(2, cores.size() - 1)], "flores": 0.22 if cores.size() > 2 else 0.0,
			"vento": float(o.get("vento", 0.035)), "sombra": o.get("sombra", false), "longe": float(o.get("longe", 52.0)), "rug": 0.7, "luz_atravessa": 0.55, "sem": 7 + k.x * 31 + k.y})


## Pontos espalhados num retângulo (dens = por m²), sem amontoar. Para flores() e espalhar().
static func no_ret(x0: float, z0: float, x1: float, z1: float, dens: float, y := 0.0) -> Array[Vector3]:
	var r: Array[Vector3] = []
	var g := RandomNumberGenerator.new()
	g.seed = absi(int(x0 * 71.0 + z0 * 13.0 + x1 * 7.0)) + 1
	var passo := 1.0 / sqrt(dens)
	for i in maxi(1, int((x1 - x0) / passo)):
		for j in maxi(1, int((z1 - z0) / passo)):
			r.append(Vector3(clampf(x0 + (i + g.randf()) * passo, x0, x1), y, clampf(z0 + (j + g.randf()) * passo, z0, z1)))
	return r


## Pontos espalhados num setor de anel. Graus a partir do norte (−Z), no sentido do relógio.
static func no_anel(c: Vector3, r0: float, r1: float, g0: float, g1: float, dens: float) -> Array[Vector3]:
	var r: Array[Vector3] = []
	var g := RandomNumberGenerator.new()
	g.seed = absi(int(c.x * 71.0 + r0 * 130.0 + g0 * 7.0)) + 1
	for i in int((r1 * r1 - r0 * r0) * 0.5 * deg_to_rad(g1 - g0) * dens):
		var a := deg_to_rad(lerpf(g0, g1, g.randf()))
		var d := sqrt(lerpf(r0 * r0, r1 * r1, g.randf()))
		r.append(c + Vector3(sin(a) * d, 0, -cos(a) * d))
	return r


## Trepadeira numa parede: retângulo com canto em `em` (base, meio), virada para yaw. forma(u, v) -> 0..1 diz onde cresce.
func hera(em: Vector3, yaw: float, tam: Vector2, o := {}) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = absi(int(em.x * 7.0 + em.z * 13.0 + em.y * 3.0)) + 5
	var bs := Basis(Vector3.UP, yaw)
	var ts: Array[Transform3D] = []
	var esc := float(o.get("tam", 0.24))
	for i in int(tam.x * tam.y * float(o.get("dens", 22.0))):
		var u := g.randf()
		var v := g.randf()
		var alto := 0.35 + 0.65 * absf(sin(u * 9.0 + em.x) * 0.5 + sin(u * 23.0 + em.z) * 0.3 + 0.35)
		if o.get("de_cima", false):
			v = 1.0 - v * alto
		elif v > alto:
			continue
		var fora := Vector3(g.randf_range(-0.6, 0.6), g.randf_range(-0.9, 0.3), 1.0).normalized()
		var bb := bs * Basis(Quaternion(Vector3.UP, fora)) * Basis(Vector3.UP, g.randf() * TAU)
		ts.append(Transform3D(bb.scaled(Vector3.ONE * esc * g.randf_range(0.6, 1.3)), em + bs * Vector3((u - 0.5) * tam.x, v * tam.y, 0.02 + g.randf() * 0.06)))
	folhagem(ts, o)


static var _sombra_foto_: StandardMaterial3D


## Véu cinza de fotografia por cima de quem ficou preso na foto (andar 12).
static func sombra_de_foto() -> StandardMaterial3D:
	if _sombra_foto_ == null:
		_sombra_foto_ = StandardMaterial3D.new()
		_sombra_foto_.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_sombra_foto_.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_sombra_foto_.albedo_color = Color(0.12, 0.13, 0.15, 0.48)
	return _sombra_foto_


## Leva a jogadora de um lugar a outro idêntico sem ela perceber (corredor que se repete). de/para: molduras dos dois lugares.
func emendar(de: Transform3D, para: Transform3D) -> void:
	var j: PlayerCharacter = main.player
	var t := para * de.affine_inverse()
	var giro := t.basis.get_euler().y
	j.global_position = t * j.global_position
	j.velocity = t.basis * j.velocity
	j.rotation.y += giro
	j._target_yaw += giro
	j.reset_physics_interpolation()
	j.force_update_transform()


# ------------------------------------------------------------------ luz, texto, som, efeito
func luz(em: Vector3, cor: Color, energia: float, alcance: float, sombra := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = em
	l.light_color = cor
	l.light_energy = energia
	l.omni_range = alcance
	l.omni_attenuation = 1.2
	l.shadow_enabled = sombra
	l.shadow_blur = 1.6
	l.light_size = 0.12 if sombra else 0.0
	l.distance_fade_enabled = true
	l.distance_fade_begin = 48.0
	l.distance_fade_shadow = 26.0
	l.distance_fade_length = 12.0
	add_child(l)
	return l


func foco(em: Vector3, para: Vector3, cor: Color, energia: float, alcance: float, abertura := 40.0, sombra := true) -> SpotLight3D:
	var l := SpotLight3D.new()
	add_child(l)
	var up := Vector3.UP if absf((para - em).normalized().dot(Vector3.UP)) < 0.99 else Vector3.FORWARD
	l.transform = Transform3D(Basis.IDENTITY, em).looking_at(para, up)
	l.light_color = cor
	l.light_energy = energia
	l.spot_range = alcance
	l.spot_angle = abertura
	l.spot_angle_attenuation = 0.7
	l.shadow_enabled = sombra
	l.shadow_blur = 1.4
	l.distance_fade_enabled = true
	l.distance_fade_begin = 55.0
	l.distance_fade_shadow = 32.0
	l.distance_fade_length = 12.0
	return l


## Texto pintado (Label3D). brilho > 1 = letreiro aceso.
func placa(t: String, em: Vector3, yaw := 0.0, alt := 0.3, cor := Color("e8dcc0"), fonte := "Oswald", brilho := 0.0) -> Label3D:
	var l := Label3D.new()
	l.text = t
	l.font = load("res://assets/fonts/%s.ttf" % fonte)
	l.font_size = 96
	l.pixel_size = alt / 96.0
	l.modulate = cor if brilho <= 0.0 else Color(cor.r * brilho, cor.g * brilho, cor.b * brilho)
	l.outline_size = 0
	l.shaded = brilho <= 0.0
	l.double_sided = false
	l.position = em
	l.rotation.y = yaw
	add_child(l)
	if registra:
		planos.append(["\"%s\"" % t.left(22).replace("\n", " "), Transform3D(l.basis, em), Vector2(alt * 0.45 * t.get_slice("\n", 0).length(), alt)])
	return l


## Letras em relevo (TextMesh), para fachada e letreiro.
func letras(t: String, em: Vector3, yaw: float, alt: float, m: Material, prof := 0.08, fonte := "Oswald") -> MeshInstance3D:
	var tm := TextMesh.new()
	tm.text = t
	tm.font = load("res://assets/fonts/%s.ttf" % fonte)
	tm.font_size = 64
	tm.pixel_size = alt / 64.0
	tm.depth = prof
	return malha(tm, Transform3D(Basis(Vector3.UP, yaw), em), m)


func decalque(tex: String, em: Vector3, tam: Vector3, giro := Vector3.ZERO, cor := Color.WHITE) -> Decal:
	var d := Decal.new()
	d.texture_albedo = load(tex)
	d.size = tam
	d.position = em
	d.rotation = giro
	d.modulate = cor
	d.distance_fade_enabled = true
	d.distance_fade_begin = 30.0
	add_child(d)
	return d


## Som preso a um lugar. O nome é o arquivo em assets/fita02/som/ (ou assets/audio/), sem extensão.
func som3d(nome: String, em: Vector3, db := -6.0, alcance := 14.0, laco := true, tocar := true) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = Fita02Som.fluxo(nome, laco)
	p.position = em
	p.volume_db = db
	p.unit_size = maxf(1.0, alcance * 0.22)
	p.max_distance = alcance
	p.bus = &"Ambience" if laco else &"SFX"
	if nome.get_slice("_", 0) in ["piano", "caixinha", "carrossel", "cantarola", "mus"]:
		p.add_to_group("fita02_canta")                 # música do próprio lugar: a trilha não passa por cima
	add_child(p)
	if tocar and p.stream != null:
		p.play.call_deferred()
	return p


## Poeira no ar, garoa ou vapor numa caixa. tipo: "poeira" | "garoa" | "vapor" | "fumaca"
func particulas(tipo: String, em: Vector3, tam: Vector3, qtd := 0) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = tam * 0.5
	var q := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_texture = _ponto()
	match tipo:
		"garoa":
			p.amount = qtd if qtd > 0 else 1400
			p.lifetime = 1.1
			q.size = Vector2(0.012, 0.42)
			m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
			m.albedo_color = Color(0.75, 0.82, 0.9, 0.22)
			pm.direction = Vector3(0.05, -1, 0)
			pm.spread = 1.0
			pm.initial_velocity_min = 11.0
			pm.initial_velocity_max = 14.0
			pm.gravity = Vector3.ZERO
		"vapor":
			p.amount = qtd if qtd > 0 else 40
			p.lifetime = 6.0
			q.size = Vector2(1.6, 1.6)
			m.albedo_color = Color(1, 1, 1, 0.05)
			pm.direction = Vector3.UP
			pm.spread = 25.0
			pm.initial_velocity_min = 0.1
			pm.initial_velocity_max = 0.35
			pm.gravity = Vector3.ZERO
		"fumaca":                                      # vapor de prato e de caneca
			p.amount = qtd if qtd > 0 else 10
			p.lifetime = 2.6
			q.size = Vector2(0.17, 0.17)
			m.albedo_color = Color(1, 1, 1, 0.045)
			pm.direction = Vector3.UP
			pm.spread = 9.0
			pm.initial_velocity_min = 0.06
			pm.initial_velocity_max = 0.13
			pm.gravity = Vector3.ZERO
			p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_:
			p.amount = qtd if qtd > 0 else 260
			p.lifetime = 9.0
			q.size = Vector2(0.012, 0.012)
			m.albedo_color = Color(1, 0.97, 0.9, 0.5)
			pm.spread = 180.0
			pm.initial_velocity_min = 0.01
			pm.initial_velocity_max = 0.06
			pm.gravity = Vector3(0, -0.004, 0)
	q.material = m
	p.draw_pass_1 = q
	p.process_material = pm
	p.preprocess = p.lifetime
	p.position = em
	p.visibility_aabb = AABB(-tam * 0.6 - Vector3.ONE * 2, tam * 1.2 + Vector3.ONE * 4)
	add_child(p)
	return p


static func _ponto() -> Texture2D:
	if not _ja(1, "ponto"):
		var g := Gradient.new()
		g.set_color(0, Color.WHITE)
		g.set_color(1, Color(1, 1, 1, 0))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(0.5, 0.0)
		t.width = 32
		t.height = 32
		_malhas["ponto"] = t
	return _malhas["ponto"]


## Água. nivel = y da superfície. o: {cor, funda, turva, onda, brilho, caustica, refracao}. Shader: shaders/fita02/agua.gdshader
func agua(x0: float, z0: float, x1: float, z1: float, nivel: float, o := {}) -> MeshInstance3D:
	var p := PlaneMesh.new()
	p.size = Vector2(absf(x1 - x0), absf(z1 - z0))
	p.subdivide_width = int(clampf(p.size.x * 1.5, 1, 160))
	p.subdivide_depth = int(clampf(p.size.y * 1.5, 1, 160))
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/agua.gdshader")
	for k: String in o:
		m.set_shader_parameter(k, o[k])
	m.set_shader_parameter("pingos", _pingos)
	_aguas.append(m)
	var mi := malha(p, Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, nivel, (z0 + z1) * 0.5)), m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Anel que se abre na água onde algo encosta (passo, gota, mergulho). forca 0.3 = gota, 1 = passo, 3 = mergulho.
func onda_em(p: Vector3, forca := 1.0) -> void:
	_pingos[_pingo_i] = Vector4(p.x, p.z, main.relogio, forca)
	_pingo_i = (_pingo_i + 1) % 16
	for m in _aguas:
		m.set_shader_parameter("pingos", _pingos)


## Grama de verdade (folha por folha, vento, abre onde se pisa) no retângulo dado.
## o: {dens: folhas por m² (90), alt: 0.28, larg: 0.012, fora: [Rect2(x, z, larg, prof), ...] onde não nasce,
##     relevo: Texture2D (R = altura 0..1 no retângulo), relevo_alt: metros, longe: 45, sintetica: 0..1,
##     raiz: Color, ponta: Color, seca: Color, quanto_seca: 0..1, vento: 0..2}
func grama(x0: float, z0: float, x1: float, z1: float, y: float, o := {}) -> void:
	var larg := x1 - x0
	var prof := z1 - z0
	var im := Image.create(clampi(int(larg * 4.0), 16, 1024), clampi(int(prof * 4.0), 16, 1024), false, Image.FORMAT_L8)
	im.fill(Color.WHITE)
	var px := Vector2(im.get_width() / larg, im.get_height() / prof)
	for f: Rect2 in o.get("fora", []):
		im.fill_rect(Rect2i(Rect2((f.position - Vector2(x0, z0)) * px, f.size * px)), Color.BLACK)
	var masc := ImageTexture.create_from_image(im)
	var longe := float(o.get("longe", 45.0))
	var fator := 1.0 if int(Game.get_setting("quality_preset", 2)) != 0 else 0.45
	const LADO := 10.0
	for nivel in 2:
		var dens := float(o.get("dens", 90.0)) * fator * (1.0 if nivel == 0 else 0.22)
		var de := 0.0 if nivel == 0 else 13.0
		var ate := 19.0 if nivel == 0 else longe
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/fita02/grama.gdshader")
		for k: String in ["raiz", "ponta", "seca", "quanto_seca", "vento", "sintetica"]:
			if o.has(k):
				m.set_shader_parameter(k, o[k])
		m.set_shader_parameter("some_de", ate - 5.0)
		m.set_shader_parameter("some_ate", ate)
		m.set_shader_parameter("caixa", Vector4(x0, z0, larg, prof))
		m.set_shader_parameter("mascara", masc)
		if o.has("relevo"):
			m.set_shader_parameter("relevo", o["relevo"])
			m.set_shader_parameter("relevo_alt", float(o.get("relevo_alt", 1.0)))
		var folha := _folha_de_grama(float(o.get("larg", 0.012)) * (1.0 if nivel == 0 else 2.4), float(o.get("alt", 0.28)))
		var tufos := [_tufo(folha, int(dens * LADO * LADO), LADO, 11 + nivel), _tufo(folha, int(dens * LADO * LADO), LADO, 57 + nivel)]
		for i in ceili(larg / LADO):
			for j in ceili(prof / LADO):
				var mi := MultiMeshInstance3D.new()
				mi.multimesh = tufos[(i + j * 3) % 2]
				mi.material_override = m
				mi.position = Vector3(x0 + (i + 0.5) * LADO, y, z0 + (j + 0.5) * LADO)
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
				mi.custom_aabb = AABB(Vector3(-LADO * 0.55, -0.5, -LADO * 0.55), Vector3(LADO * 1.1, 1.5 + float(o.get("relevo_alt", 0.0)), LADO * 1.1))
				mi.visibility_range_begin = maxf(0.0, de - LADO * 0.75)
				mi.visibility_range_end = ate + LADO * 0.75
				add_child(mi)


## Grama sintética: tapete em camadas, com emenda de rolo e gasto onde se pisa.
## o: {cor, cor2, alt: 0.030, fora: [Rect2 sem grama], gasto: [[Vector2 centro, raio, quanto 0..1]], camadas: 14, some: 7.5}
func turfa(x0: float, z0: float, x1: float, z1: float, y: float, o := {}) -> void:
	var larg := x1 - x0
	var prof := z1 - z0
	var im := Image.create(clampi(int(larg * 5.0), 16, 512), clampi(int(prof * 5.0), 16, 512), false, Image.FORMAT_L8)
	im.fill(Color.WHITE)
	var px := Vector2(im.get_width() / larg, im.get_height() / prof)
	for g: Array in o.get("gasto", []):
		var c := ((g[0] as Vector2) - Vector2(x0, z0)) * px
		var ra := float(g[1]) * px.x
		for i in range(maxi(0, int(c.x - ra)), mini(im.get_width(), int(c.x + ra) + 1)):
			for j in range(maxi(0, int(c.y - ra)), mini(im.get_height(), int(c.y + ra) + 1)):
				var d := Vector2(i, j).distance_to(c) / ra
				if d < 1.0:
					var v := 1.0 - float(g[2]) * (1.0 - smoothstep(0.35, 1.0, d))
					im.set_pixel(i, j, Color(minf(im.get_pixel(i, j).r, v), 0, 0))
	for f: Rect2 in o.get("fora", []):
		im.fill_rect(Rect2i(Rect2((f.position - Vector2(x0, z0)) * px, f.size * px)), Color.BLACK)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/turfa.gdshader")
	for k: String in ["cor", "cor2", "alt", "fio", "some", "rolo_m"]:
		if o.has(k):
			m.set_shader_parameter(k, o[k])
	m.set_shader_parameter("base", y + 0.005)
	m.set_shader_parameter("caixa", Vector4(x0, z0, larg, prof))
	m.set_shader_parameter("mascara", ImageTexture.create_from_image(im))
	var chao := PlaneMesh.new()
	chao.size = Vector2(larg, prof)
	malha(chao, Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, y + 0.005, (z0 + z1) * 0.5)), m).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var n := int(o.get("camadas", 14))
	if int(Game.get_setting("quality_preset", 2)) == 0:
		n = 6
	var q := PlaneMesh.new()
	q.size = Vector2.ONE * float(o.get("some", 7.5)) * 2.0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(float(i + 1) / n, 0, 0, 0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.custom_aabb = AABB(Vector3(x0, y - 0.1, z0), Vector3(larg, 0.4, prof))
	add_child(mi)


static func _folha_de_grama(larg: float, alt: float) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ys := [0.0, 0.38, 0.72, 1.0]
	var ls := [1.0, 0.86, 0.55, 0.0]
	for i in 4:
		for sx: float in [-1.0, 1.0]:
			st.set_normal(Vector3(sx * 0.35, 0.2, 1.0).normalized())
			st.set_uv(Vector2(sx * 0.5 + 0.5, ys[i]))
			st.add_vertex(Vector3(sx * larg * 0.5 * ls[i], ys[i] * alt, 0.0))
	for i in 3:
		for k: int in ([0, 1, 2, 1, 3, 2] if i < 2 else [0, 1, 2]):
			st.add_index(i * 2 + k)
	return st.commit()


static func _tufo(folha: Mesh, n: int, lado: float, semente: int) -> MultiMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var buf := PackedFloat32Array()
	buf.resize(n * 16)
	for i in n:
		var a := rng.randf() * TAU
		var c := cos(a)
		var s := sin(a)
		var b := i * 16
		buf[b] = c
		buf[b + 2] = s
		buf[b + 3] = (rng.randf() - 0.5) * lado
		buf[b + 5] = 1.0
		buf[b + 8] = -s
		buf[b + 10] = c
		buf[b + 11] = (rng.randf() - 0.5) * lado
		buf[b + 12] = rng.randf()
		buf[b + 13] = rng.randf()
		buf[b + 14] = rng.randf()
		buf[b + 15] = rng.randf_range(0.15, 0.9)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = folha
	mm.instance_count = n
	mm.buffer = buf
	return mm


## Pano, lona, cortina, toalha ou bandeira que balança. em = meio da borda presa (em cima). tex pode ser null.
## o: {cor: Color, forca: 0.08, ritmo: 1.0, atravessa: 0.4, dobras: ondulação fixa em metros}
func pano(tam: Vector2, em: Vector3, yaw: float, tex: Texture2D = null, o := {}) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := clampi(int(tam.x * 9.0), 4, 90)
	var ny := clampi(int(tam.y * 4.0), 3, 30)
	var dob := float(o.get("dobras", 0.0))
	for j in ny + 1:
		for i in nx + 1:
			var u := float(i) / nx
			var v := float(j) / ny
			st.set_uv(Vector2(u, v))
			st.add_vertex(Vector3((u - 0.5) * tam.x, -v * tam.y, sin(u * tam.x * 13.0) * dob + sin(u * tam.x * 5.1 + 1.3) * dob * 0.6))
	for j in ny:
		for i in nx:
			var q := j * (nx + 1) + i
			for k: int in [q, q + 1, q + nx + 1, q + 1, q + nx + 2, q + nx + 1]:
				st.add_index(k)
	st.generate_normals()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/folha.gdshader")
	if tex != null:
		m.set_shader_parameter("imagem", tex)
	m.set_shader_parameter("cor", o.get("cor", Color.WHITE))
	m.set_shader_parameter("forca", float(o.get("forca", 0.08)))
	m.set_shader_parameter("ritmo", float(o.get("ritmo", 1.0)))
	m.set_shader_parameter("luz_atravessa", float(o.get("atravessa", 0.4)))
	return malha(st.commit(), Transform3D(Basis(Vector3.UP, yaw), em), m)


## Tela acesa (TV, monitor, letreiro digital). tex pode ser a get_texture() de um SubViewport.
## o: {brilho, chuvisco, falha, tom: Color, linhas, mono: bool}
func tela(tex: Texture2D, em: Vector3, yaw: float, tam: Vector2, o := {}) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = tam
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fita02/tela.gdshader")
	if tex != null:
		m.set_shader_parameter("imagem", tex)
	for k: String in o:
		m.set_shader_parameter(k, o[k])
	var b := Basis(Vector3.UP, yaw)
	var mi := malha(q, Transform3D(b, em + b.z * FOLGA_IMAGEM), m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Papel, cartaz ou quadro plano com imagem. alt = altura em metros (a largura vem da imagem).
func cartaz(caminho: String, em: Vector3, yaw: float, alt: float, inclina := 0.0, alfa := false) -> MeshInstance3D:
	var t: Texture2D = load(caminho)
	var q := QuadMesh.new()
	q.size = Vector2(alt * t.get_width() / t.get_height(), alt)
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, inclina)
	if registra:
		planos.append([caminho.get_file(), Transform3D(b, em), q.size])
	return malha(q, Transform3D(b, em + b.z * FOLGA_IMAGEM), imagem(caminho, 0.0, alfa))


## Cabo com barriga entre dois pontos.
func fio(a: Vector3, b: Vector3, barriga := 0.3, raio := 0.012, m: Material = null) -> void:
	var pts := PackedVector3Array()
	for i in 9:
		var t := i / 8.0
		pts.append(a.lerp(b, t) - Vector3(0, barriga * 4.0 * t * (1.0 - t), 0))
	tubo(pts, raio, m if m != null else liso(Color("141414"), 0.7), false, false, 5)


## Reflexo do lugar em piso molhado, mármore, vidro e metal. Uma por sala grande; tam = caixa da sala.
func sonda(em: Vector3, tam: Vector3, forca := 1.0) -> ReflectionProbe:
	var p := ReflectionProbe.new()
	p.position = em
	p.size = tam
	p.box_projection = true
	p.interior = true
	p.intensity = forca
	p.max_distance = maxf(tam.x, tam.z)
	p.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	p.cull_mask = ~(CAMADA_FOTO | 1 << 12)      # nem o álbum nem o que só existe no espelho
	add_child(p)
	return p


# ------------------------------------------------------------------ jogo
func ponto(nome: String, em: Vector3, yaw := 0.0) -> void:
	pontos[nome] = [em, yaw]


## Registra a sala do fluxo ("b3") numa caixa do mapa: nome na tela, mapa, eco e ambiência.
## o: {piso: "tile|wood|carpet|metal|concrete", eco: [sala, amortecimento, molhado, abertura], amb: "som"}
func zona(id: String, centro: Vector3, tam: Vector3, o := {}) -> void:
	zonas.append({"id": id, "caixa": AABB(centro - tam * 0.5, tam), "o": o})


func interagir(em: Vector3, tam: Vector3, texto: String, ao_usar: Callable, ligado := true) -> Area3D:
	var a := Area3D.new()
	a.collision_layer = 4 if ligado else 0
	a.collision_mask = 0
	a.monitoring = false
	a.position = em
	var s := CollisionShape3D.new()
	var f := BoxShape3D.new()
	f.size = tam
	s.shape = f
	a.add_child(s)
	a.set_meta("interaction", {"prompt": texto, "on_use": ao_usar, "enabled": ligado})
	add_child(a)
	return a


## Troca o texto e liga/desliga uma interação. O texto usa "NOME — AÇÃO".
static func prompt(a: Area3D, texto: String, ligado := true) -> void:
	if a == null or not is_instance_valid(a):
		return
	var d: Dictionary = a.get_meta("interaction")
	if texto != "":
		d["prompt"] = texto
	d["enabled"] = ligado
	# área desligada também sai da camada de mira (senão tapa o que está atrás dela)
	a.collision_layer = 4 if ligado else 0


## Porta de dobradiça que abre com E. o: {larg: 0.95, alt: 2.1, mat: Material, tranca: "item" ou Callable -> bool,
## aviso: "texto quando trancada", id: marca salva ao destrancar, abre: 1|-1, ao_abrir: Callable, aberta: bool, nome}
func porta(em: Vector3, yaw: float, o := {}) -> Fita02Porta:
	var p := Fita02Porta.new()
	p.andar = self
	p.o = o
	p.position = em
	p.rotation.y = yaw
	add_child(p)
	return p


## Objeto que se pega com E e entra na mochila. visual = nó 3D já montado (some ao pegar).
func pegar(item: String, em: Vector3, tam: Vector3, visual: Node3D = null, ao_pegar := Callable()) -> Area3D:
	if main.feito(item):                              # já pegou, mesmo que já tenha gasto: quem volta ao andar não acha outro
		if visual != null:
			visual.queue_free()
		return null
	if visual != null and visual.get_parent() == null:
		push_error("[FITA02] objeto invisível: %s foi montado e ninguém o pôs na cena" % item)
	var a := interagir(em, tam, "%s — PEGAR" % str(Fita02Dados.item(item).get("nome", item)).to_upper(), func() -> void: pass)
	(a.get_meta("interaction") as Dictionary)["on_use"] = func() -> void:
		if visual != null and is_instance_valid(visual):
			visual.queue_free()
		a.queue_free()
		main.ganhar(item)
		if ao_pegar.is_valid():
			ao_pegar.call()
	return a


## Barraca da Oribela: salva, recarrega o filme e vira o ponto de volta.
func barraca(em: Vector3, yaw := 0.0) -> Node3D:
	var n := modelo("f02_barraca", em, yaw, {"colide": "malha"})
	var b := Basis(Vector3.UP, yaw)
	luz(em + Vector3(0, 0.75, 0), Color("ffb765"), 1.3, 4.5)
	ponto("barraca", em + b * Vector3(0, 0.05, 2.3), yaw)
	interagir(em + b * Vector3(0, 0.75, 0.9), Vector3(1.8, 1.3, 1.0), "BARRACA — DESCANSAR", func() -> void: main.descansar())
	return n


## Uma das escadas do prédio (código do fluxo). chegada = onde se nasce ao vir do outro lado, virado para
## yaw_chegada. marca_em/marca_yaw = onde está o desenho de giz que só a foto mostra (parede: yaw para onde olha).
func passagem(codigo: String, em: Vector3, tam: Vector3, texto: String, chegada: Vector3, yaw_chegada: float, marca_em := Vector3.INF, marca_yaw := 0.0) -> Area3D:
	ponto(codigo, chegada, yaw_chegada)
	if marca_em != Vector3.INF:
		marca(marca_em, marca_yaw, "para_" + main.destino_de(codigo))
	var a := interagir(em, tam, texto, func() -> void: main.usar_passagem(codigo))
	a.set_meta("passagem", codigo)
	return a


## Desenho de giz que só a câmera vê. desenho = arquivo em assets/fita02/marcas/ ("para_b" = desenho da Vila).
## deitada = no chão, virada para cima.
func marca(em: Vector3, yaw: float, desenho: String, tam := 0.9, deitada := false) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(tam, tam)
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/fita02/marcas/%s.png" % desenho)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.25, 1.2, 1.1)
	var b := Basis(Vector3.UP, yaw)
	if deitada:
		b = b * Basis(Vector3.RIGHT, -PI * 0.5)
	var mi := malha(q, Transform3D(b, em), m)
	mi.layers = CAMADA_FOTO
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Alvo de foto. album = true é a foto do andar. quando: Callable -> bool (andar resolvido?).
func alvo_foto(id: String, pos: Vector3, ate: float, quando := Callable(), ao := Callable(), album := false) -> void:
	alvos.append({"id": id, "pos": pos, "ate": ate, "quando": quando, "ao": ao, "album": album})


## Assa a malha de navegação a partir das colisões, em segundo plano. A folha de uma Fita02Porta corta a malha;
## quem liga os dois lados é o elo dela, que só vale com a porta aberta.
func assar_nav(raio := 0.35, altura := 1.7, celula := 0.2) -> void:
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = 1 | CAMADA_VIDRO
	nm.cell_size = celula
	nm.cell_height = 0.1
	nm.agent_radius = ceilf(raio / celula) * celula
	nm.agent_height = altura
	nm.agent_max_climb = 0.3
	nm.agent_max_slope = 46.0
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map, celula)
	NavigationServer3D.map_set_cell_height(get_world_3d().navigation_map, 0.1)
	nav = NavigationRegion3D.new()
	add_child(nav)
	var geo := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, geo, self)
	# Thread própria em vez de bake_..._async: fechar o jogo (ou trocar de andar) com a malha ainda assando
	# derrubava o Godot. Assim dá para esperar por ela antes de o andar sair da memória (_soltar_nav).
	_soltar_nav()
	_nav_fio = Thread.new()
	_nav_fio.start(func() -> void:
		NavigationServer3D.bake_from_source_geometry_data(nm, geo)
		_nav_assada.call_deferred(nm))


func _nav_assada(nm: NavigationMesh) -> void:
	_soltar_nav()
	if is_instance_valid(nav):
		nav.navigation_mesh = nm


func _soltar_nav() -> void:
	if _nav_fio != null:
		_nav_fio.wait_to_finish()
		_nav_fio = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_INTERNAL_PROCESS:
		_ver_alas()
	if what == NOTIFICATION_EXIT_TREE or what == NOTIFICATION_PREDELETE:
		_soltar_nav()


func nav_pronta() -> bool:
	return nav != null and nav.navigation_mesh != null and nav.navigation_mesh.get_polygon_count() > 0


## Tem parede inteira entre os dois pontos? O andar que tem manequins responde pela planta; na dúvida, não tampa.
func tampa(_a: Vector3, _b: Vector3) -> bool:
	return false


func manequim_na_foto(_quem: Node3D, _longe: float) -> void:
	pass


func caminho(de: Vector3, para: Vector3) -> PackedVector3Array:
	return NavigationServer3D.map_get_path(get_world_3d().navigation_map, de, para, true)
