class_name Fita02Comilao
extends Fita02Minijogo
## COMILÃO: um paciente come as pastilhas da ala e quatro enfermeiros vêm buscá-lo.
## Cada enfermeiro tem um hábito: 0 persegue, 1 corta a frente, 2 cerca pelo lado oposto,
## 3 vem de longe e desiste de perto. A pastilha grande inverte a caça.

const C := 12                       # px por casa
const TOPO := 20
const PORTA := Vector2i(9, 7)
const NASCE := Vector2i(9, 15)
const CANTOS: Array[Vector2i] = [Vector2i(17, 1), Vector2i(1, 1), Vector2i(17, 19), Vector2i(1, 19)]
const CORES: Array[Color] = [Color("d8443a"), Color("e38fb4"), Color("4fb3bf"), Color("e09a3e")]
const DIRS: Array[Vector2i] = [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT]
const V_JOGADOR := 6.2
const V_ENFERMEIRO := 4.1
const TEMPO_MEDO := 8.0
const PASSO_MAX := 1.0 / 60.0

var fases: Array = []
var larg := 19
var alt := 21
var fase := 0
var vidas := 3
var mapa: Array[PackedByteArray] = []   # 0 livre, 1 parede, 2 porta
var past := {}                          # Vector2i -> 1 pequena, 2 grande
var total := 0
var jog := {}
var enf: Array[Dictionary] = []
var medo := 0.0
var pausa := 0.0
var _relogio := 0.0
var _seguidos := 0
var _quer := Vector2i.ZERO
var _rng := RandomNumberGenerator.new()
var cautela := 8                        # só o robô do teste usa


func _init() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/fita02/comilao.json"))
	fases = d["fases"]
	larg = int(d["largura"])
	alt = int(d["altura"])
	_montar(0)


func semente(s: int) -> void:
	_rng.seed = s


func iniciar() -> void:
	super()
	vidas = 3
	_montar(0)


func _montar(f: int) -> void:
	fase = f
	mapa.clear()
	past.clear()
	for y in alt:
		var linha := PackedByteArray()
		for x in larg:
			var c: String = fases[f][y][x]
			linha.append(1 if c == "#" else (2 if c == "-" else 0))
			if c == "." or c == "o":
				past[Vector2i(x, y)] = 1 if c == "." else 2
		mapa.append(linha)
	total = past.size()
	_posicionar()


func _posicionar() -> void:
	jog = {"c": NASCE, "d": Vector2i.ZERO, "t": 0.0}
	enf.clear()
	for i in 4:
		enf.append({"c": PORTA, "d": Vector2i.LEFT if i % 2 == 0 else Vector2i.RIGHT, "t": 0.0, "preso": [0.0, 4.0, 10.0, 18.0][i], "medo": false, "olhos": false})
	medo = 0.0
	pausa = 1.6
	_relogio = 0.0
	_quer = Vector2i.ZERO


func dobra(c: Vector2i) -> Vector2i:
	return Vector2i(posmod(c.x, larg), c.y)


func livre(c: Vector2i) -> bool:
	var q := dobra(c)
	return q.y >= 0 and q.y < alt and mapa[q.y][q.x] == 0


func pos(a: Dictionary) -> Vector2:
	return Vector2(a["c"]) + Vector2(a["d"]) * float(a["t"])


func passo(delta: float) -> void:
	while delta > 0.0 and estado == JOGANDO:
		_passo(minf(delta, PASSO_MAX))
		delta -= PASSO_MAX


func _passo(dt: float) -> void:
	if pausa > 0.0:
		pausa -= dt
		return
	_relogio += dt
	if medo > 0.0:
		medo -= dt
		if medo <= 0.0:
			for e in enf:
				e["medo"] = false
	if direcao != Vector2i.ZERO:
		_quer = direcao
	_andar_jogador(dt)
	for i in 4:
		_andar_enfermeiro(i, dt)
		_encostar(i)
		if estado != JOGANDO or pausa > 0.0:
			return
	var comidas := total - past.size()
	if fase > 0 or comidas >= int(ceil(total * (0.6 if derrotas >= 3 else 1.0))):
		bater_meta()
	if past.is_empty():
		som.emit("fase")
		if fase + 1 >= fases.size():
			terminar(true)
		else:
			vidas = mini(vidas + 1, 4)
			_montar(fase + 1)


func _andar_jogador(dt: float) -> void:
	var d: Vector2i = jog["d"]
	if d == Vector2i.ZERO:
		if _quer == Vector2i.ZERO or not livre(jog["c"] + _quer):
			return
		jog["d"] = _quer
	elif _quer == -d:
		jog["c"] = dobra(jog["c"] + d)
		jog["d"] = _quer
		jog["t"] = 1.0 - float(jog["t"])
	jog["t"] = float(jog["t"]) + V_JOGADOR * dt
	if jog["t"] < 1.0:
		return
	jog["t"] = float(jog["t"]) - 1.0
	jog["c"] = dobra(jog["c"] + jog["d"])
	_comer(jog["c"])
	if _quer != Vector2i.ZERO and livre(jog["c"] + _quer):
		jog["d"] = _quer
	elif not livre(jog["c"] + jog["d"]):
		jog["d"] = Vector2i.ZERO
		jog["t"] = 0.0


func _comer(c: Vector2i) -> void:
	var p := int(past.get(c, 0))
	if p == 0:
		return
	past.erase(c)
	pontos += 10 if p == 1 else 50
	som.emit("pastilha")
	if p == 2:
		medo = maxf(2.5, TEMPO_MEDO - fase)
		_seguidos = 0
		for e in enf:
			if not e["olhos"]:
				e["medo"] = true


func alvo(i: int) -> Vector2i:
	# de tempos em tempos todos recuam para o próprio canto: é a brecha do jogador
	if fmod(_relogio, 24.0) < 8.0 - fase:
		return CANTOS[i]
	var j: Vector2i = jog["c"]
	match i:
		1: return j + Vector2i(jog["d"]) * 4
		2: return j * 2 - Vector2i(enf[0]["c"])
		3: return j if Vector2(j - Vector2i(enf[3]["c"])).length() > 7.0 else CANTOS[3]
	return j


func _andar_enfermeiro(i: int, dt: float) -> void:
	var e := enf[i]
	if e["preso"] > 0.0:
		e["preso"] = float(e["preso"]) - dt
		return
	var v := 11.0 if e["olhos"] else (3.1 if e["medo"] else V_ENFERMEIRO + 0.4 * fase)
	e["t"] = float(e["t"]) + v * dt
	if e["t"] < 1.0:
		return
	e["t"] = float(e["t"]) - 1.0
	e["c"] = dobra(e["c"] + e["d"])
	if e["olhos"]:
		if e["c"] == PORTA:
			e["olhos"] = false
			e["t"] = 0.0
			e["preso"] = 2.5
			return
		e["d"] = rumo(e["c"], PORTA)
		return
	var op: Array[Vector2i] = []
	for d in DIRS:
		if d != -Vector2i(e["d"]) and livre(e["c"] + d):
			op.append(d)
	if op.is_empty():
		e["d"] = -Vector2i(e["d"])
	elif e["medo"]:
		e["d"] = op[_rng.randi() % op.size()]
	else:
		var a := alvo(i)
		op.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return Vector2(e["c"] + p - a).length_squared() < Vector2(e["c"] + q - a).length_squared())
		# o primeiro acha o caminho de verdade: ficar parado nunca é seguro
		var r := rumo(e["c"], a) if i == 0 and a == Vector2i(jog["c"]) else Vector2i.ZERO
		e["d"] = r if r in op else op[0]


func _encostar(i: int) -> void:
	var e := enf[i]
	if e["olhos"] or e["preso"] > 0.0 or pos(e).distance_to(pos(jog)) > 0.62:
		return
	if e["medo"]:
		e["medo"] = false
		e["olhos"] = true
		_seguidos += 1
		pontos += 100 * int(pow(2, _seguidos))
		som.emit("pega")
		return
	vidas -= 1
	som.emit("perde")
	if vidas <= 0:
		terminar(false)
	else:
		_posicionar()


## Primeiro passo do caminho mais curto de a até b (busca em largura), evitando `evita`.
func rumo(a: Vector2i, b: Vector2i, evita := {}) -> Vector2i:
	return _busca(a, func(c: Vector2i) -> bool: return c == b, evita)


func _busca(a: Vector2i, chegou: Callable, evita: Dictionary) -> Vector2i:
	var fila: Array[Vector2i] = [a]
	var veio := {a: Vector2i.ZERO}
	var k := 0
	while k < fila.size():
		var c := fila[k]
		k += 1
		if c != a and chegou.call(c):
			return veio[c]
		for d in DIRS:
			var n := dobra(c + d)
			if livre(n) and not veio.has(n) and not evita.has(n):
				veio[n] = d if c == a else veio[c]
				fila.append(n)
	return Vector2i.ZERO


## Distância em casas de cada ponto até a origem mais próxima.
func _distancias(origens: Array[Vector2i]) -> Dictionary:
	var dist := {}
	var fila: Array[Vector2i] = []
	for o in origens:
		dist[o] = 0
		fila.append(o)
	var k := 0
	while k < fila.size():
		var c := fila[k]
		k += 1
		for d in DIRS:
			var n := dobra(c + d)
			if livre(n) and not dist.has(n):
				dist[n] = int(dist[c]) + 1
				fila.append(n)
	return dist


## Jogador automático do teste: pastilha mais próxima a que ele chega antes dos enfermeiros.
func robo() -> Vector2i:
	var r := _robo()
	# meia-volta só no fim da casa: senão ele muda de ideia a cada quadro e treme no lugar
	if r != Vector2i.ZERO and r == -Vector2i(jog["d"]) and float(jog["t"]) < 0.75:
		return jog["d"]
	return r


func _robo() -> Vector2i:
	var g: Array[Vector2i] = []
	for e in enf:
		if not e["olhos"] and not (e["medo"] and medo > 1.0) and float(e["preso"]) < 0.8:
			g.append(e["c"])
			g.append(dobra(e["c"] + e["d"]))
	var perigo := _distancias(g)
	var aqui: Vector2i = jog["c"]
	if float(jog["t"]) > 0.0:
		aqui = dobra(aqui + jog["d"])
	# espaço que ele alcança antes de qualquer enfermeiro, separado pela direção de saída
	var espaco := {}
	var comida := {}
	for q in DIRS:
		var n0 := dobra(aqui + q)
		if not livre(n0):
			continue
		var vis := {aqui: 0, n0: 1}
		var fila: Array[Vector2i] = [n0]
		var k := 0
		espaco[q] = 0
		while k < fila.size():
			var c := fila[k]
			k += 1
			if int(perigo.get(c, 99)) <= int(vis[c]) + 1:
				continue
			espaco[q] += 1
			if past.has(c) and not comida.has(q):
				comida[q] = int(vis[c])
			for d in DIRS:
				var n := dobra(c + d)
				if livre(n) and not vis.has(n):
					vis[n] = int(vis[c]) + 1
					fila.append(n)
	var melhor := Vector2i.ZERO
	var nota := -INF
	for q: Vector2i in espaco:
		var v := float(mini(espaco[q], cautela)) * 4.0 - float(comida.get(q, 40))
		if v > nota:
			nota = v
			melhor = q
	return melhor


# ---------------------------------------------------------------- desenho
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(TELA)), Color("07090c"))
	if estado == TITULO:
		_capa()
		return
	draw_set_transform(Vector2(0, TOPO))
	var parede := Color("2f7f78") if fase == 0 else (Color("7a5aa6") if fase == 1 else Color("a65a4a"))
	for y in alt:
		for x in larg:
			if mapa[y][x] != 1:
				if mapa[y][x] == 2:
					draw_rect(Rect2(x * C, y * C + 5, C, 2), Color("d9d2c0"))
				continue
			for d in DIRS:
				var n := Vector2i(x, y) + d
				if n.x < 0 or n.y < 0 or n.x >= larg or n.y >= alt or mapa[n.y][n.x] == 1:
					continue
				var meio := Vector2(x + 0.5, y + 0.5) * C + Vector2(d) * 3.0
				var lado := Vector2(d.y, d.x).abs() * 6.0
				draw_line(meio - lado, meio + lado, parede, 2.0)
	for c: Vector2i in past:
		var p := (Vector2(c) + Vector2(0.5, 0.5)) * C
		if past[c] == 1:
			draw_rect(Rect2(p - Vector2(1.5, 1), Vector2(3, 2)), Color("e8dcc0"))
		elif fmod(_t, 0.4) < 0.28:
			draw_rect(Rect2(p - Vector2(4, 2.5), Vector2(4, 5)), Color("d8443a"))
			draw_rect(Rect2(p - Vector2(0, 2.5), Vector2(4, 5)), Color("f2ead6"))
	for i in 4:
		_enfermeiro(enf[i], CORES[i], i)
	if estado == JOGANDO or ganhou:
		_paciente((pos(jog) + Vector2(0.5, 0.5)) * C)
	draw_set_transform(Vector2.ZERO)
	draw_string(fonte, Vector2(6, 14), "%05d" % pontos, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("f2ead6"))
	draw_string(fonte, Vector2(0, 14), "REC %05d" % maxi(recorde, pontos), HORIZONTAL_ALIGNMENT_RIGHT, TELA.x - 6, 12, Color("8a9a92"))
	for i in vidas:
		_paciente(Vector2(12 + i * 14, TELA.y - 7))
	draw_string(fonte, Vector2(0, TELA.y - 4), "ALA %d" % (fase + 1), HORIZONTAL_ALIGNMENT_RIGHT, TELA.x - 6, 12, Color("8a9a92"))
	if estado == FIM:
		draw_rect(Rect2(20, 112, TELA.x - 40, 56), Color(0, 0, 0, 0.88))
		texto("ALTA MÉDICA" if ganhou else "DE VOLTA AO LEITO", 136, 15, Color("f2ead6"))
		texto("E  JOGAR DE NOVO", 156, 12, Color("8a9a92"))
	elif pausa > 0.0:
		texto("PRONTO?", TOPO + 11.8 * C, 13, Color("e09a3e"))


func _capa() -> void:
	texto("COMILÃO", 84, 38, Color("e09a3e"))
	texto("a hora do remédio", 104, 13, Color("8a9a92"))
	for i in 4:
		_enfermeiro({"c": Vector2i(4 + i * 3, 13), "d": Vector2i.LEFT, "t": 0.0, "preso": 0.0, "medo": false, "olhos": false}, CORES[i], i)
	_paciente(Vector2(28, 13.5 * C))
	texto("REC %05d" % recorde, 212, 13, Color("f2ead6"))
	if fmod(_t, 1.0) < 0.6:
		texto("E  COMEÇAR", 244, 14, Color("f2ead6"))


func _paciente(p: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(-3, 0), p + Vector2(3, 0), p + Vector2(5, 5), p + Vector2(-5, 5)]), Color("7fc4a0"))
	draw_circle(p + Vector2(0, -2), 3.6, Color("f0cfa8"))
	var abre := 1.0 + absf(sin(_t * 12.0)) * 1.6
	draw_rect(Rect2(p + Vector2(-1.5, -1.5), Vector2(3, abre)), Color("5a1f1f"))


func _enfermeiro(e: Dictionary, cor: Color, i: int) -> void:
	var p := (pos(e) + Vector2(0.5, 0.5)) * C
	if e["preso"] > 0.0:
		p = Vector2(8.0 + 0.6 * i, 9.5) * C + Vector2(0, sin(_t * 5.0 + i) * 1.5)
	var pele := Color("dfe6e4")
	if e["medo"]:
		cor = Color("3b55a8") if medo > 2.0 or fmod(_t, 0.9 if calmo else 0.3) < (0.45 if calmo else 0.15) else Color("dfe6e4")
		pele = cor
	if not e["olhos"]:
		draw_rect(Rect2(p + Vector2(-4, -1), Vector2(8, 7)), pele)
		draw_circle(p + Vector2(0, -2), 3.6, pele)
		draw_rect(Rect2(p + Vector2(-4, -6), Vector2(8, 3)), cor)
		draw_rect(Rect2(p + Vector2(-1, 1), Vector2(2, 4)), cor)
		draw_rect(Rect2(p + Vector2(-2, 2), Vector2(4, 2)), cor)
	var o := Vector2(e["d"]) * 0.8
	draw_rect(Rect2(p + Vector2(-2.5, -3) + o, Vector2(1.6, 1.8)), Color.BLACK if not e["olhos"] else Color.WHITE)
	draw_rect(Rect2(p + Vector2(1, -3) + o, Vector2(1.6, 1.8)), Color.BLACK if not e["olhos"] else Color.WHITE)
