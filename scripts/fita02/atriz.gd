class_name Fita02Atriz
extends Node3D
## Personagem que atua numa cena: anda sem escorregar, vira pisando, olha para um ponto, pisca, fala e muda de humor.
## As ações vêm do Blender (tools/fita02/bonecos/atos_*.py). Os humores, da folha rosto_<nome>.png (humor.py).

signal chegou
signal pisou(pe: String)                # um pé encostou no chão

## Metros por segundo de cada passada com speed_scale 1 (o atos_*.py imprime). Fora disso o pé escorrega.
const ANDA := {"andar": 1.165, "andar_triste": 0.624, "andar_filma": 1.647, "correr_filma": 3.864}
## Ações que acabam em outro lugar: [giro em graus, metros para a frente, metros para cima]. A ação seguinte começa de lá.
const TERMINA := {"vira_180": [180.0, 0.0, 0.0], "vira_90": [90.0, 0.0, 0.0], "vira_dentro": [180.0, 0.0, 0.0], "sobe": [0.0, 1.0, 0.55], "encaixa": [0.0, -0.26, 0.0]}
## Ações que se repetem sem emenda. As outras acontecem uma vez e param no último quadro.
const LACO := ["parado", "parado_triste", "andar", "andar_triste", "andar_filma", "correr_filma", "selfie", "agachada", "olha_luz", "abraca", "abraca_fica", "palma_fica", "testa_fica", "filma", "sentado", "olha_fica", "toca_fica", "molde", "enxuga", "gira", "cozinha", "acena"]
const EIXO_CIMA := ["chora", "triste", "triste_1", "neutro", "riso"]      # vizinhos: passar de um a outro pelo meio parece movimento
const EIXO_BAIXO := ["chora", "triste", "triste_1", "neutro", "sorriso_1", "sorriso"]
const PISCA := {"triste": ["triste_meio", "triste_fechado"], "chora": ["triste_meio", "triste_fechado"], "baixo": ["triste_meio", "triste_fechado"], "triste_1": ["triste_meio", "triste_fechado"]}
const FALA := {"triste": ["triste_fala_a", "triste_fala_b", "triste_1"], "chora": ["triste_fala_a", "triste_fala_b", "triste"], "triste_1": ["triste_fala_a", "fala_a", "triste_1"], "sorriso_1": ["sorriso_fala", "sorriso_1"], "sorriso": ["sorriso_fala", "sorriso"]}

static var _dados := {}

var anim: AnimationPlayer
var esq: Skeleton3D
var pele: ShaderMaterial                # null = boneco sem folha de humores
var chao := Callable()                  # Vector2 -> Vector3: onde o pé pisa. Sem isto, fica na altura em que está
var pisca_cada := Vector2(2.2, 5.2)
var abre_olho := true                   # false = os olhos ficam como estão (fechados), sem piscar
var vento := Vector3.ZERO

var _olhar: _Olhar
var _molas: SpringBoneSimulator3D
var _cima := _Zona.new()
var _baixo := _Zona.new()
var _nc := {}
var _nb := {}
var _humor_c := "neutro"
var _humor_b := "neutro"
var _t := 0.0
var _t_pisca := 2.0
var _falando := 0.0
var _t_silaba := 0.0
var _ato := ""
var _acabou := false
var _rota := []                         # [de, para, comprimento, velocidade, estilo]
var _feito := 0.0
var _rumo := 0.0
var _rumo_fim := INF
var _v := 0.0
var _fase := 0.0


## Uma metade do rosto: mistura de dois humores e o que vem depois.
class _Zona:
	var de := 0
	var para := 0
	var k := 1.0
	var seg := 0.3
	var fila := []

	func anda(delta: float) -> Vector3:
		if k < 1.0:
			k = minf(1.0, k + delta / maxf(seg, 0.001))
		elif not fila.is_empty():
			var q: Array = fila.pop_front()
			de = para
			para = q[0]
			seg = q[1]
			k = 0.0
		return Vector3(de, para, k * k * (3.0 - 2.0 * k))

	func vai(l: Array) -> void:              # troca o que estava combinado
		if k < 0.5:
			para = de
		else:
			de = para
		k = 1.0
		fila = l


## Vira o pescoço e a cabeça para um ponto do mundo, por cima da ação que estiver tocando.
class _Olhar extends SkeletonModifier3D:
	var alvo := Vector3.ZERO
	var forca := 0.0
	var ritmo := 2.5
	var limite := deg_to_rad(62.0)
	var _k := 0.0
	var _q := Quaternion.IDENTITY

	func _process_modification_with_delta(delta: float) -> void:
		_k = move_toward(_k, forca, delta * ritmo)
		if _k <= 0.001:
			_q = Quaternion.IDENTITY
			return
		var e := get_skeleton()
		var c := e.find_bone("cabeca")
		var p := e.find_bone("pescoco")
		var t := e.get_bone_global_pose(c)
		var frente := (t.basis * e.get_bone_global_rest(c).basis.inverse()) * Vector3(0, 0, 1)
		var olho := t.origin + (t.basis * e.get_bone_global_rest(c).basis.inverse()) * Vector3(0, 0.045, 0.06)
		var d := (e.global_transform.affine_inverse() * alvo - olho).normalized()
		var eixo := frente.cross(d)
		var ang := minf(frente.angle_to(d), limite)
		var quer := Quaternion(eixo.normalized(), ang) if eixo.length() > 0.0005 else Quaternion.IDENTITY
		_q = _q.slerp(quer, 1.0 - exp(-delta * 6.0)) if _k > 0.02 else quer
		var k := _k * _k * (3.0 - 2.0 * _k)
		for w: Array in [[p, 0.34], [c, 0.66]]:
			var g := e.get_bone_global_pose(w[0])
			e.set_bone_global_pose(w[0], Transform3D(Basis(Quaternion.IDENTITY.slerp(_q, k * float(w[1]))) * g.basis, g.origin))


## quem: "oribela", "eris"... tons: {pele, roupa: Color} para cenas com sol forte.
static func criar(quem: String, tons := {}) -> Fita02Atriz:
	var a := Fita02Atriz.new()
	var c := Fita02Andar.cena("cri_" + quem)
	if c == null:
		return a
	var n := c.instantiate() as Node3D
	a.add_child(n)
	a.anim = n.find_child("AnimationPlayer", true, false) as AnimationPlayer
	a.anim.process_priority = -10                    # primeiro o corpo, depois quem pergunta onde está a mão
	for q in LACO:
		if a.anim.has_animation(q):
			a.anim.get_animation(q).loop_mode = Animation.LOOP_LINEAR
	a.anim.animation_finished.connect(func(_q: StringName) -> void: a._acabou = true)
	var es := n.find_children("*", "Skeleton3D", true, false)
	a.esq = es[0] if not es.is_empty() else null
	a._vestir(quem, tons)
	if a.esq != null:
		a._olhar = _Olhar.new()
		a.esq.add_child(a._olhar)
		a._cabelo()
	a.fazer("parado", 0.0)
	return a


func _vestir(quem: String, tons: Dictionary) -> void:
	if _dados.is_empty():
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/fita02/rostos.json"))
		_dados = j if j is Dictionary else {}
	var d: Dictionary = _dados.get(quem, {})
	if not d.is_empty():
		_nc = d["cima"]
		_nb = d["baixo"]
		pele = ShaderMaterial.new()
		pele.shader = load("res://shaders/fita02/rosto.gdshader")
		pele.set_shader_parameter("humores", load("res://assets/fita02/tex/rosto_%s.png" % quem))
		pele.set_shader_parameter("atlas", load("res://assets/fita02/tex/bon_%s.jpg" % quem))
		pele.set_shader_parameter("ret", Vector4(d["ret"][0], d["ret"][1], d["ret"][2], d["ret"][3]))
		pele.set_shader_parameter("corte", float(d["corte"]))
		pele.set_shader_parameter("tinta", Color(0.84, 0.84, 0.84) * (tons.get("pele", Color.WHITE) as Color))
	var da_pele := Fita02Andar.boneco(quem, 0.62)
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			if m == da_pele and pele != null:
				mi.set_surface_override_material(i, pele)
			elif tons.has("roupa") and m is StandardMaterial3D and (m as StandardMaterial3D).albedo_texture != null and (m as StandardMaterial3D).albedo_texture.resource_path.contains("bon_" + quem):
				var c := m.duplicate() as StandardMaterial3D
				c.albedo_color *= tons["roupa"]
				c.metallic_specular = 0.16
				mi.set_surface_override_material(i, c)


## O cabelo comprido balança: correntes de ossos "cabelo_??1..3" com mola.
func _cabelo() -> void:
	var raizes := []
	for i in esq.get_bone_count():
		var n := esq.get_bone_name(i)
		if n.begins_with("cabelo_") and n.ends_with("1"):
			raizes.append(n.trim_suffix("1"))
	if raizes.is_empty():
		return
	_molas = SpringBoneSimulator3D.new()
	esq.add_child(_molas)
	_molas.setting_count = raizes.size()
	for i in raizes.size():
		var u := 1
		while esq.find_bone("%s%d" % [raizes[i], u + 1]) >= 0:
			u += 1
		_molas.set_root_bone_name(i, raizes[i] + "1")
		_molas.set_end_bone_name(i, "%s%d" % [raizes[i], u])
		_molas.set_extend_end_bone(i, true)
		_molas.set_end_bone_length(i, 0.14)
		_molas.set_radius(i, 0.02)
		_molas.set_stiffness(i, 1.15)
		_molas.set_drag(i, 0.42)
		_molas.set_gravity(i, 0.10)
		_molas.set_gravity_direction(i, Vector3.DOWN)


# ================================================================= atuar
## Começa uma ação. Devolve quanto ela dura.
func fazer(nome: String, mistura := 0.35, vel := 1.0) -> float:
	if anim == null or not anim.has_animation(nome):
		return 0.0
	if TERMINA.has(_ato) and _acabou:                # quem virou ou subiu já está lá: o nó alcança o corpo, sem mistura
		var q: Array = TERMINA[_ato]
		position += basis.orthonormalized().z * float(q[1]) + Vector3(0, q[2], 0)
		rotation.y += deg_to_rad(q[0])
		mistura = 0.0
	_ato = nome
	_acabou = false
	anim.play(nome, mistura, vel)
	if mistura <= 0.0:
		anim.advance(0.0)
	return anim.get_animation(nome).length / maxf(absf(vel), 0.01)


## Faz e espera acabar.
func faz(nome: String, mistura := 0.35, vel := 1.0) -> void:
	await espera(fazer(nome, mistura, vel))


func espera(seg: float) -> void:
	var fim := _t + seg
	while _t < fim and is_inside_tree():
		await get_tree().process_frame


## Anda em linha reta até lá, no passo certo: o pé que apoia não escorrega. Emite chegou.
## fim = para onde ela termina virada (radianos): as últimas passadas fazem a curva.
func anda(para: Vector2, estilo := "andar", vel := -1.0, fim := INF) -> void:
	var de := Vector2(position.x, position.z)
	var d := para - de
	if d.length() < 0.02:
		chegou.emit()
		return
	_rumo = atan2(d.x, d.y)
	_feito = 0.0
	_v = 0.0
	_rota = [de, para, d.length(), vel if vel > 0.0 else float(ANDA.get(estilo, 1.0)), estilo, 1.0]
	_rumo_fim = fim
	fazer(estilo, 0.45, 0.4)
	_fase = 0.0
	await chegou


func para() -> void:
	_rota = []


## Anda de costas, sem tirar o olho de quem está na frente.
func recua(ate: Vector2, estilo := "andar_triste", vel := -1.0) -> void:
	var de := Vector2(position.x, position.z)
	_rumo = atan2(de.x - ate.x, de.y - ate.y)
	_feito = 0.0
	_v = 0.0
	_rota = [de, ate, de.distance_to(ate), vel if vel > 0.0 else float(ANDA.get(estilo, 1.0)), estilo, -1.0]
	_rumo_fim = INF
	fazer(estilo, 0.45, -0.4)
	_fase = 0.0
	await chegou


## Corta para mais adiante na rota (a fita pulou).
func pula(metros: float) -> void:
	if not _rota.is_empty():
		_feito = minf(float(_rota[2]) - 0.1, _feito + metros)


func sem_camera() -> void:
	for mi in find_children("camera_mao*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).visible = false


func andando() -> bool:
	return not _rota.is_empty()


## Olha para um ponto do mundo. forca 0 = solta a cabeça para a ação.
func olha(alvo: Vector3, forca := 1.0, seg := 0.5) -> void:
	if _olhar != null:
		_olhar.alvo = alvo
		_olhar.forca = forca
		_olhar.ritmo = 1.0 / maxf(seg, 0.05)


func solta_olhar(seg := 0.6) -> void:
	if _olhar != null:
		_olhar.forca = 0.0
		_olhar.ritmo = 1.0 / maxf(seg, 0.05)


# ================================================================= rosto
## cima = olhos e sobrancelhas, baixo = boca. "" = não mexe.
func humor(cima: String, baixo := "", seg := 0.7) -> void:
	if cima != "" and _nc.has(cima):
		_cima.vai(_caminho(EIXO_CIMA, _nc, _humor_c, cima, seg))
		_humor_c = cima
	if baixo != "" and _nb.has(baixo):
		_baixo.vai(_caminho(EIXO_BAIXO, _nb, _humor_b, baixo, seg))
		_humor_b = baixo


func _caminho(eixo: Array, nomes: Dictionary, de: String, ate: String, seg: float) -> Array:
	var a := eixo.find(de)
	var b := eixo.find(ate)
	if a < 0 or b < 0 or a == b:
		return [[int(nomes[ate]), seg]]
	var l := []
	var passo := signi(b - a)
	while a != b:
		a += passo
		l.append([int(nomes[eixo[a]]), seg / absf(b - eixo.find(de))])
	return l


func piscar(seg := 0.0) -> void:
	if _nc.is_empty() or not _cima.fila.is_empty() or _cima.k < 1.0:
		return
	var f: Array = PISCA.get(_humor_c, ["neutro_meio", "fechado"])
	_cima.fila = [[int(_nc[f[0]]), 0.05], [int(_nc[f[1]]), 0.045], [int(_nc[f[1]]), 0.03 + seg], [int(_nc[f[0]]), 0.075], [int(_nc[_humor_c]), 0.07]]


## Fecha os olhos e fica assim até abrir_olhos().
func fechar_olhos(seg := 0.5) -> void:
	abre_olho = false
	var f: Array = PISCA.get(_humor_c, ["neutro_meio", "fechado"])
	if not _nc.is_empty():
		_cima.vai([[int(_nc[f[0]]), seg * 0.5], [int(_nc[f[1]]), seg * 0.5]])


func abrir_olhos(cima := "", seg := 0.5) -> void:
	abre_olho = true
	_t_pisca = randf_range(1.2, 2.6)
	if cima != "":
		_humor_c = cima
	var f: Array = PISCA.get(_humor_c, ["neutro_meio", "fechado"])
	if not _nc.is_empty():
		_cima.vai([[int(_nc[f[0]]), seg * 0.5], [int(_nc[_humor_c]), seg * 0.5]])


## Mexe a boca pelo tempo do texto. Sem voz: quem lê é o jogador.
func diz(texto: String) -> float:
	var n := 0
	for ch in texto.to_lower():
		if ch in "aeiouáéíóúâêôãõ":
			n += 1
	_falando = 0.19 * n
	_t_silaba = 0.0
	return _falando


## Uma lágrima desce em `seg` segundos.
func lagrima(seg := 3.0) -> void:
	if pele != null:
		pele.set_shader_parameter("seca", 0.0)
		create_tween().tween_method(func(k: float) -> void: pele.set_shader_parameter("lagrima", k), 0.02, 1.05, seg).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func sem_lagrima() -> void:
	if pele != null:
		pele.set_shader_parameter("lagrima", 0.0)


## Onde está um osso no mundo ("cabeca", "lente", "mira", "mao_D"...).
func osso(nome: String) -> Vector3:
	return esq.global_transform * esq.get_bone_global_pose(esq.find_bone(nome)).origin if esq != null else global_position


func frente_do_rosto() -> Vector3:
	if esq == null:
		return global_basis.z
	var c := esq.find_bone("cabeca")
	return (esq.global_basis * (esq.get_bone_global_pose(c).basis * esq.get_bone_global_rest(c).basis.inverse()) * Vector3(0, 0, 1)).normalized()


func _process(delta: float) -> void:
	_t += delta
	if _molas != null:
		_molas.external_force = vento * (0.75 + 0.35 * sin(_t * 1.9) + 0.20 * sin(_t * 4.7 + 1.0))
	if not _rota.is_empty():
		_andar(delta)
	if pele == null:
		return
	_t_pisca -= delta
	if _t_pisca <= 0.0:
		_t_pisca = randf_range(pisca_cada.x, pisca_cada.y)
		if abre_olho:
			piscar()
	if _falando > 0.0:
		_falando -= delta
		_t_silaba -= delta
		if _falando <= 0.0:
			_baixo.vai([[int(_nb[_humor_b]), 0.12]])
		elif _t_silaba <= 0.0:
			_t_silaba = randf_range(0.085, 0.15)
			var l: Array = FALA.get(_humor_b, ["fala_a", "fala_b", "neutro"])
			_baixo.vai([[int(_nb[l[randi() % l.size()]]), 0.07]])
	pele.set_shader_parameter("cima", _cima.anda(delta))
	pele.set_shader_parameter("baixo", _baixo.anda(delta))


func _andar(delta: float) -> void:
	var de: Vector2 = _rota[0]
	var ate: Vector2 = _rota[1]
	var total: float = _rota[2]
	var quer: float = _rota[3]
	var freia := clampf((total - _feito) / (quer * 0.42), 0.30, 1.0)      # encurta o passo antes de parar
	_v = move_toward(_v, quer * freia, delta * quer / 0.38)
	_feito = minf(total, _feito + _v * delta)
	var p := de.lerp(ate, _feito / total)
	var vira := _rumo if _rumo_fim == INF else lerp_angle(_rumo, _rumo_fim, smoothstep(1.3, 0.25, total - _feito))
	rotation.y = rotate_toward(rotation.y, vira, delta * 2.4)
	position = chao.call(p) if chao.is_valid() else Vector3(p.x, position.y, p.y)
	anim.speed_scale = 1.0
	if anim.current_animation == _rota[4]:
		anim.play(_rota[4], -1, float(_rota[5]) * clampf(_v / float(ANDA.get(_rota[4], 1.0)), 0.25, 2.5))
		var f := anim.current_animation_position / anim.current_animation_length
		if absf(f - _fase) > 0.5:                    # deu a volta no ciclo, para a frente ou para trás
			pisou.emit("E")
		elif (_fase < 0.5) != (f < 0.5):
			pisou.emit("D")
		_fase = f
	if _feito >= total - 0.001:
		_rota = []
		chegou.emit()
