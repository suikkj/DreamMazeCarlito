extends RefCounted
## O que faz quem já entendeu a regra de cada criatura. O robô pergunta a cada quadro de física, e a resposta sai com
## atraso de gente (REAGE): o sinal que o jogo dá tem que bastar para quem leva um quarto de segundo para soltar a tecla.
##   segura(delta)  true = fica parada agora
##   corre()        false = anda em vez de correr
##   desvia(v)      muda o rumo para não passar rente a quem está no caminho
##   gesto()        o que a mão faria agora: ["foto", id], ["flash", posição], ["pedra", posição], ["volta", posição] ou []

const REAGE := 0.28

var main: Node
var alvo := Vector3.INF      # para onde ela está indo pela malha; INF = linha reta, sem dar meia-volta
var _viu := 0.0
var _quando := 0
var _livre_la := true
var _vez := 0
var _na_rota := false
var _sinal := false          # o que o jogo está mostrando
var _t := 0.0
var _dt := 0.0
var _parar := false          # o que a mão já decidiu
var _molhado := false
var _descanso := 0.0         # entre um gesto e outro


func segura(delta: float) -> bool:
	_dt = delta
	_descanso = maxf(0.0, _descanso - delta)
	var s := _olha()
	if s != _sinal:
		_sinal = s
		_t = 0.0
	_t += delta
	if _sinal != _parar and _t >= REAGE:
		_parar = _sinal
	return _parar


func _pos() -> Vector3:
	return main.player.global_position


func _olha() -> bool:
	var a: Node = main.andar
	match str(a.bloco):
		"c":                                     # água agitada chama o Salva-vidas: parar até ela assentar
			if not a.call("_em_agua", _pos()):
				_molhado = false
				return false
			var v := float(a.get("_agua_agita"))
			_molhado = v > 0.04 if _molhado else v > 0.20
			return _molhado
		"e":                                     # o giz calou: ninguém se mexe
			var p: Variant = a.get("_prof")
			if p == null or not p.visible:
				return false
			return p.sala.grow(0.5).has_point(_pos() + Vector3(0, 1, 0)) and int(p.fase) != 0
		"k":                                     # fora da sebe ela não caça: esperar ali até o caminho ficar livre. Na praça, enquanto ela estiver longe
			var b: Node3D = a.get("_bail")
			if alvo == Vector3.INF or main.sala in ["k2", "k7"] or not _acordada(b):
				return false
			if main.sala == "k4" and _metros(a.caminho(b.global_position, _pos())) < 18.0:
				return false
			_quando -= 1
			if _quando <= 0:
				_quando = 15
				_livre_la = _caminho_livre(a, b)
			return not _livre_la
		"h":                                     # ele só quer chegar ao telefone: fora dos olhos dele, esperar até ele atender e ir embora
			if alvo == Vector3.INF or not _atende(a, ["indo", "fone", "olha"]):
				return false
			_quando -= 1
			if _quando <= 0:
				_quando = 15
				var r := _rota_dele(a)
				_livre_la = _a_vista(a, r.slice(0, 5), _pos()) or not _cruza(a, r)
			return not _livre_la
	return false


## O Atendente está no andar, numa destas fases, e não é a cena ensaiada do 207.
func _atende(a: Node, fases: Array) -> bool:
	var b: Node3D = a.get("_at")
	return b.visible and str(b.get("fase")) in fases and not a.get("_em_prova") and not a.call("escondida", _pos())


## Por onde ele ainda vai passar até o telefone, de metro e meio em metro e meio.
func _rota_dele(a: Node) -> PackedVector3Array:
	var b: Node3D = a.get("_at")
	var r := PackedVector3Array([b.global_position])
	if str(b.get("fase")) != "indo":
		return r
	var p: PackedVector3Array = a.caminho(b.global_position, a.call("frente_do_fone", b.get("fone")))
	var m := 0.0
	var prox := 1.5
	for i in range(1, p.size()):
		var t := maxf(p[i].distance_to(p[i - 1]), 0.001)
		while m + t >= prox:
			r.append(p[i - 1].lerp(p[i], (prox - m) / t))
			prox += 1.5
		m += t
	return r


## De algum destes pontos ele enxergaria quem estivesse em q? Um metro a mais do que ele alcança.
func _a_vista(a: Node, r: PackedVector3Array, q: Vector3) -> bool:
	var b: Node3D = a.get("_at")
	var raio := 10.0 if int(a.call("_piso_de", q)) == 1 else 14.0
	for p in r:
		if absf(p.y - q.y) < 2.0 and p.distance_to(q) < raio and b._livre_entre(Vector3(p.x, q.y + 1.6, p.z), Vector3(q.x, q.y + 1.4, q.z)):
			return true
	return false


## Nos próximos quarenta metros, correndo, ela passa à vista dele? Conta onde ele vai estar na hora (1,65 m/s contra 4,05).
func _cruza(a: Node, r: PackedVector3Array) -> bool:
	var p := _comeco(a.caminho(_pos(), alvo), 40.0)
	var m := 0.0
	var prox := 0.0
	for i in range(1, p.size()):
		var t := maxf(p[i].distance_to(p[i - 1]), 0.001)
		while m + t >= prox:
			var k := mini(int(prox * 0.41 / 1.5), r.size() - 1)
			if _a_vista(a, r.slice(maxi(0, k - 2), k + 5), p[i - 1].lerp(p[i], (prox - m) / t)):
				return true
			prox += 2.5
		m += t
	return false


func corre() -> bool:
	return not (str(main.andar.bloco) == "c" and main.andar.call("_em_agua", _pos()))


func desvia(v: Vector3) -> Vector3:
	var a: Node = main.andar
	if str(a.bloco) != "g" or a.get("_farol"):
		return v
	var f: Vector3 = (a.get("_far") as Node3D).global_position - _pos()
	f.y = 0.0
	var rumo := Vector3(v.x, 0, v.z).normalized()
	if f.length() > 6.0 or f.length() < 0.05 or rumo.dot(f.normalized()) < 0.1:
		return v
	var lado := Vector3(-rumo.z, 0, rumo.x)
	var perto := f.dot(lado)                       # quanto ele está para o lado
	if absf(perto) > 1.9:
		return v
	return (rumo + lado * (-1.0 if perto >= 0.0 else 1.0) * 0.9).normalized() * v.length()


func gesto() -> Array:
	if _descanso > 0.0:
		return []
	var a: Node = main.andar
	match str(a.bloco):
		"d":                                     # os passos de pelúcia chegaram perto: foto na direção do som
			var m: Node3D = a.get("mascote")
			if str(m.get("modo")) != "labirinto" or not m.visible or m.distancia() > 6.0 \
					or not m._livre_entre(main.player.camera.global_position, m.global_position + Vector3(0, 1.2, 0)):
				return []
			_descanso = 1.5
			return ["flash", m.global_position + Vector3(0, 1.2, 0)]
		"j":                                     # passo que não é o dela: foto na direção do som
			if main.sala != "j2":
				return []
			var vultos: Dictionary = a.get("_vultos")
			for q: String in vultos:
				var b: Node3D = vultos[q]
				if b.fixo or not b.visible or b.distancia() > 7.0:
					continue
				if b._livre_entre(b.global_position + Vector3(0, 1.0, 0), main.player.camera.global_position):
					_descanso = 1.2
					return ["foto", "vulto_" + q]
		"f":                                     # passo de gesso atrás: olha para ele um instante e segue
			for e: Node3D in a.get("_est") + a.get("_est_loja"):
				if e.modo == "caca" and e.visible and not e.visto_agora and e.distancia() < 3.2 and absf(e.global_position.y - _pos().y) < 1.5:
					_descanso = 0.9
					return ["espia", e.global_position + Vector3(0, 1.4, 0)]
		"g":                                     # passou por uma pedra com letra escrita: apaga
			if int(a.get("_letra_n")) >= 4 and a.get("_farol"):
				for l: Node3D in a.get("_pedras"):
					var d := l.global_position - _pos()
					if absf(d.y) < 2.4 and Vector2(d.x, d.z).length() < 7.5 and _passa(l.global_position):
						_descanso = 6.0
						return ["pedra", l.global_position]
		"k":                                     # ela caça: fugir por onde ela não chega antes; está no caminho: ir por outro
			var b: Node3D = a.get("_bail")
			var d: float = b.distancia()
			var caca: bool = str(b.get("estado")) == "persegue" and d < 16.0
			var ouve: bool = d < 8.0 or (d < 13.0 and b._livre_entre(b.global_position + Vector3(0, 1.5, 0), main.player.camera.global_position))
			if alvo == Vector3.INF or not main.sala in ["k2", "k4"] or not _acordada(b) \
					or not (caca or (ouve and _rente(_comeco(a.caminho(_pos(), alvo), 16.0), b.global_position, 3.5))):
				_viu = 0.0
				return []
			_viu += _dt
			if _viu >= REAGE:
				_viu = 0.0
				_descanso = 0.4
				var c := _outro_caminho(a, b, caca)
				if c != Vector3.INF:
					return ["volta", c]
		"h":                                     # ele a viu: correr até ele perder o rastro; vem para cá: sair de onde ele vai passar
			if alvo == Vector3.INF or not _atende(a, ["indo", "fone", "olha", "segue"]):
				_viu = 0.0
				return []
			var b: Node3D = a.get("_at")
			var caca := str(b.get("fase")) == "segue"
			_vez -= 1
			if _vez <= 0:
				_vez = 8
				_na_rota = caca or _a_vista(a, _rota_dele(a).slice(0, 5), _pos())
			if not _na_rota:
				_viu = 0.0
				return []
			_viu += _dt
			if _viu >= REAGE:
				_viu = 0.0
				_vez = 0
				_descanso = 0.4
				var c := _outro_caminho(a, b, caca)
				if c != Vector3.INF:
					return ["volta", c]
	return []


## Dá para ir reto até lá, sem mureta nem cerca no meio? (a Praia não tem malha de navegação)
func _passa(la: Vector3) -> bool:
	var de := _pos() + Vector3(0, 0.6, 0)
	var ate := Vector3(la.x, de.y, la.z)
	ate -= (ate - de).normalized() * 0.9
	return main.player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, ate, 1 | 128, [main.player.get_rid()])).is_empty()


func _acordada(b: Node3D) -> bool:
	return str(b.get("estado")) in ["danca", "ronda", "gira", "persegue", "chamada"]


## Chegou aonde fugia e a criatura ainda vem: o próximo canto, sem pensar de novo. Antes ela retomava o caminho antigo e
## dava meia-volta para cima de quem a perseguia; todas as capturas do Jardim em corrida eram isso.
func foge_ainda() -> Vector3:
	var a: Node = main.andar
	match str(a.bloco):
		"k":
			var b: Node3D = a.get("_bail")
			if str(b.get("estado")) == "persegue" and b.distancia() < 16.0 and main.sala in ["k2", "k4"]:
				return _outro_caminho(a, b, true)
		"h":
			if _atende(a, ["segue"]):
				return _outro_caminho(a, a.get("_at"), true)
	return Vector3.INF


## Depois da volta: ainda procura, e aqui não chegou. Ficar quieta.
func escondida() -> bool:
	match str(main.andar.bloco):
		"k":
			var b: Node3D = main.andar.get("_bail")
			return str(b.get("estado")) == "persegue" and b.distancia() > 8.0
		"h":
			var b: Node3D = main.andar.get("_at")
			return b.visible and str(b.get("fase")) == "segue" and b.distancia() > 8.0
	return false


func _metros(p: PackedVector3Array) -> float:
	var m := 0.0
	for i in range(1, p.size()):
		m += p[i].distance_to(p[i - 1])
	return m


func _comeco(p: PackedVector3Array, ate: float) -> PackedVector3Array:
	var m := 0.0
	for i in range(1, p.size()):
		m += p[i].distance_to(p[i - 1])
		if m > ate:
			return p.slice(0, i + 1)
	return p


func _rente(p: PackedVector3Array, onde: Vector3, raio: float) -> bool:
	for i in range(1, p.size()):
		if Geometry3D.get_closest_point_to_segment(onde, p[i - 1], p[i]).distance_to(onde) < raio:
			return true
	return false


## Ela ronda a 1,15 m/s e enxerga a quinze metros: em nenhum ponto da ida, na hora em que eu passar, pode estar mais perto.
func _caminho_livre(a: Node, b: Node3D) -> bool:
	var p: PackedVector3Array = a.caminho(_pos(), alvo)
	var m := 0.0
	var prox := 0.0
	for i in range(1, p.size()):
		var t := maxf(p[i].distance_to(p[i - 1]), 0.001)
		while m + t >= prox:
			var q := p[i - 1].lerp(p[i], (prox - m) / t)
			if absf(q.x) < 41.0 and absf(q.z) < 41.0 and _metros(a.caminho(b.global_position, q)) - 1.15 * prox / 4.05 < 15.0:
				return false
			prox += 5.0
		m += t
	return true


## Segundos de vantagem no ponto mais apertado dos primeiros trinta metros: ela vem pela sebe a 3,15 m/s (o Atendente, a
## 2,55); eu viro o corpo e corro a 4,05.
func _folga(a: Node, p: PackedVector3Array, dela: Vector3, vel := 3.15) -> float:
	var f := INF
	var m := 0.0
	var prox := 3.0
	for i in range(1, p.size()):
		var t := p[i].distance_to(p[i - 1])
		while m + t >= prox and prox <= 30.0:
			var q := p[i - 1].lerp(p[i], (prox - m) / t)
			f = minf(f, (_metros(a.caminho(dela, q)) - 1.2) / vel - prox / 4.05 - 0.45)
			prox += 3.0
		m += t
	return f


## Aonde dá para ir: os canteiros da sebe, com as quatro saídas primeiro; no Hotel, as pontas dos corredores do piso dela e
## a frente de cada telefone.
func _lugares(a: Node) -> Array[Vector3]:
	var onde: Array[Vector3] = []
	if str(a.bloco) == "k":
		for s: int in [2, 3, 5, 8]:
			onde.append(a.call("_pol", 43.5, 30.0 * (s + 1)))
		for an in 5:
			for s in int(a.SET):
				onde.append(a.call("_centro", an, s))
	else:
		var k: int = a.call("_piso_de", _pos())
		for e: Vector3 in a.ENTRADAS.get(k, []):
			onde.append(e)
		var fones: Array = a.get("_fones")
		for i in fones.size():
			if int(fones[i]["piso"]) == k:
				onde.append(a.call("frente_do_fone", i))
	return onde


## Para onde ir sem que ela chegue antes. Fugindo, o mais perto que sirva, e de preferência uma das quatro saídas da sebe;
## senão, o que menos alonga a ida ao alvo. Vale mais o que ela não enxerga de onde está, nem de onde ainda vai passar.
func _outro_caminho(a: Node, b: Node3D, caca: bool) -> Vector3:
	var dela := b.global_position
	var melhor := Vector3.INF
	var custo := INF
	var onde := _lugares(a)
	var hotel := str(a.bloco) == "h"
	var rota := _rota_dele(a) if hotel else PackedVector3Array()
	for i in onde.size():
		var c := onde[i] + Vector3(0, 0.05, 0)
		var ida: PackedVector3Array = a.caminho(_pos(), c)
		var m := _metros(ida)
		if m < (12.0 if caca and (hotel or i > 3) else 4.0) or m > 70.0:
			continue
		var f := _folga(a, ida, dela, 3.15 if not hotel else 2.55 if caca else 1.65)
		if f < 0.25:
			m = 1000.0 - f * 100.0                 # se nenhum é folgado, o menos apertado
		else:
			if not caca:
				var resto: PackedVector3Array = a.caminho(c, alvo)
				m += _metros(resto) + (60.0 if _rente(resto, dela, 8.0) else 0.0)
			elif i < 4 and not hotel:
				m -= 25.0
			if b._livre_entre(dela + Vector3(0, 1.5, 0), c + Vector3(0, 1.5, 0)):
				m += 40.0
			if hotel and _a_vista(a, rota, c):
				m += 200.0
		if m < custo:
			custo = m
			melhor = c
	return melhor
