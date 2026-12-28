class_name Fita02Encaixe
extends Fita02Minijogo
## ENCAIXE — blocos caindo numa grade 10x16. Sete peças de quatro blocos, girar e
## completar linhas. São dez níveis; no último as peças viram as lascas do marco de pedra da Praia.

const LARG := 320
const ALT := 240
const COLS := 10
const ROWS := 16
const CEL := 12
const BX := 22.0
const BY := 30.0
const LINHAS_NIVEL := 4
const NIVEL_MAX := 10
const LINHAS_VITORIA := LINHAS_NIVEL * NIVEL_MAX
const PECAS_BASE := {
	"I": [[0, 1], [1, 1], [2, 1], [3, 1]],
	"O": [[1, 0], [2, 0], [1, 1], [2, 1]],
	"T": [[1, 0], [0, 1], [1, 1], [2, 1]],
	"S": [[1, 0], [2, 0], [0, 1], [1, 1]],
	"Z": [[0, 0], [1, 0], [1, 1], [2, 1]],
	"J": [[0, 0], [0, 1], [1, 1], [2, 1]],
	"L": [[2, 0], [0, 1], [1, 1], [2, 1]],
}
const LASCA_BASE := [
	[[0, 0], [1, 0], [1, 1], [1, 2]],
	[[1, 0], [0, 1], [1, 1], [0, 2]],
	[[0, 0], [1, 0], [0, 1], [0, 2]],
	[[0, 0], [1, 0], [2, 0], [1, 1]],
]
const CORES_PECA: Array[Color] = [Color("57c2d8"), Color("e8c84a"), Color("c06cd8"), Color("5fc06a"), Color("e05a4a"), Color("4a7fe0"), Color("e08a3a"), Color("c9b18a")]

var luz_tela := Color("d8a6c0")
var grade: Array[PackedByteArray] = []
var peca := {}
var prox := 0
var linhas := 0
var nivel := 1
var _rotes: Array = []
var _nomes: Array[String] = []
var _queda := 0.0
var _rep := 0.0
var _rng := RandomNumberGenerator.new()
var _bolsa: Array[int] = []
var _tempo := 0.0


func _init() -> void:
	tela = Vector2i(LARG, ALT)
	for nome in ["I", "O", "T", "S", "Z", "J", "L"]:
		_rotes.append(_rotacoes(PECAS_BASE[nome]))
		_nomes.append(nome)
	for base in LASCA_BASE:
		_rotes.append(_rotacoes(base))
		_nomes.append("LASCA")


func _rotacoes(base: Array) -> Array:
	var res: Array = []
	var atual: Array = []
	for q in base:
		atual.append(Vector2i(int(q[0]), int(q[1])))
	for r in 4:
		var norm := _norm(atual)
		var repetido := false
		for o in res:
			if o == norm:
				repetido = true
				break
		if not repetido:
			res.append(norm)
		atual = _girar(atual)
	return res


func _norm(p: Array) -> Array:
	var minx := 99
	var miny := 99
	for c: Vector2i in p:
		minx = mini(minx, c.x)
		miny = mini(miny, c.y)
	var out: Array = []
	for c: Vector2i in p:
		out.append(Vector2i(c.x - minx, c.y - miny))
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return out


func _girar(p: Array) -> Array:
	var out: Array = []
	for c: Vector2i in p:
		out.append(Vector2i(-c.y, c.x))
	return out


func iniciar() -> void:
	super()
	grade.clear()
	for y in ROWS:
		var linha := PackedByteArray()
		linha.resize(COLS)
		linha.fill(0)
		grade.append(linha)
	linhas = 0
	nivel = 1
	_tempo = 0.0
	_queda = 0.0
	_rep = 0.0
	_rng.seed = 1313
	_bolsa.clear()
	peca = {}
	prox = _sortear()
	_spawn()


func _sortear() -> int:
	if _bolsa.is_empty():
		if nivel >= NIVEL_MAX:
			_bolsa.assign([7, 8, 9, 10])
		else:
			_bolsa.assign([0, 1, 2, 3, 4, 5, 6])
		# embaralha
		for i in range(_bolsa.size() - 1, 0, -1):
			var j := _rng.randi() % (i + 1)
			var t := _bolsa[i]
			_bolsa[i] = _bolsa[j]
			_bolsa[j] = t
	return _bolsa.pop_back()


func _cabe(tipo: int, rot: int, x: int, y: int) -> bool:
	for c: Vector2i in _rotes[tipo][rot]:
		var gx := x + c.x
		var gy := y + c.y
		if gx < 0 or gx >= COLS or gy >= ROWS:
			return false
		if gy >= 0 and grade[gy][gx] != 0:
			return false
	return true


func _spawn() -> void:
	var tipo := prox
	prox = _sortear()
	var cells: Array = _rotes[tipo][0]
	var larg := 1
	var miny := 99
	for c: Vector2i in cells:
		larg = maxi(larg, c.x + 1)
		miny = mini(miny, c.y)
	var px := int((COLS - larg) / 2)
	var py := -miny
	peca = {"tipo": tipo, "rot": 0, "x": px, "y": py}
	if not _cabe(tipo, 0, px, py):
		peca = {}
		_perder()


func _mover(dx: int) -> bool:
	if peca.is_empty():
		return false
	if _cabe(int(peca["tipo"]), int(peca["rot"]), int(peca["x"]) + dx, int(peca["y"])):
		peca["x"] = int(peca["x"]) + dx
		return true
	return false


func _girar_peca() -> void:
	if peca.is_empty():
		return
	var tipo := int(peca["tipo"])
	var novo: int = (int(peca["rot"]) + 1) % int(_rotes[tipo].size())
	for k: int in [0, -1, 1, -2, 2]:
		if _cabe(tipo, novo, int(peca["x"]) + k, int(peca["y"])):
			peca["rot"] = novo
			peca["x"] = int(peca["x"]) + k
			som.emit("enc_gira")
			return


func _descer_manual() -> void:
	if peca.is_empty():
		return
	_queda = 0.0
	if _cabe(int(peca["tipo"]), int(peca["rot"]), int(peca["x"]), int(peca["y"]) + 1):
		peca["y"] = int(peca["y"]) + 1
	else:
		_fixar()


func apertar(dir: Vector2i) -> void:
	if estado != JOGANDO:
		return
	if dir == Vector2i.LEFT:
		_mover(-1)
		_rep = 0.14
	elif dir == Vector2i.RIGHT:
		_mover(1)
		_rep = 0.14
	elif dir == Vector2i.UP:
		_girar_peca()
	elif dir == Vector2i.DOWN:
		_descer_manual()


func acionar() -> void:
	if estado != JOGANDO or peca.is_empty():
		return
	var tipo := int(peca["tipo"])
	var rot := int(peca["rot"])
	var x := int(peca["x"])
	var y := int(peca["y"])
	var cai := 0
	while _cabe(tipo, rot, x, y + 1):
		y += 1
		cai += 1
	peca["y"] = y
	pontos += cai * 2
	_fixar()


func _fixar() -> void:
	if peca.is_empty():
		return
	var tipo := int(peca["tipo"])
	var rot := int(peca["rot"])
	var px := int(peca["x"])
	var py := int(peca["y"])
	var cor := 8 if tipo >= 7 else tipo + 1
	for c: Vector2i in _rotes[tipo][rot]:
		var gy := py + c.y
		var gx := px + c.x
		if gy >= 0 and gy < ROWS and gx >= 0 and gx < COLS:
			var linha := grade[gy]
			linha[gx] = cor
			grade[gy] = linha
	peca = {}
	var mantidas: Array[PackedByteArray] = []
	var feitas := 0
	for y in ROWS:
		var cheia := true
		for x in COLS:
			if grade[y][x] == 0:
				cheia = false
				break
		if cheia:
			feitas += 1
		else:
			mantidas.append(grade[y])
	if feitas > 0:
		while mantidas.size() < ROWS:
			var vazia := PackedByteArray()
			vazia.resize(COLS)
			vazia.fill(0)
			mantidas.push_front(vazia)
		grade = mantidas
		linhas += feitas
		pontos += [0, 100, 300, 500, 800][mini(feitas, 4)] * nivel
		som.emit("enc_linha")
		bater_meta()
		var novo_nivel := mini(NIVEL_MAX, 1 + int(linhas / LINHAS_NIVEL))
		if novo_nivel != nivel:
			nivel = novo_nivel
			if nivel >= NIVEL_MAX:
				_bolsa.clear()
				prox = _sortear()
			som.emit("enc_nivel")
		if linhas >= LINHAS_VITORIA:
			terminar(true)
			return
	_spawn()


func passo(delta: float) -> void:
	if peca.is_empty():
		return
	_tempo += delta
	_rep = maxf(0.0, _rep - delta)
	if direcao.x != 0 and _rep <= 0.0:
		_mover(int(direcao.x))
		_rep = 0.055
	var intervalo := maxf(0.07, 0.64 - 0.06 * (nivel - 1))
	if direcao.y > 0:
		intervalo = 0.035
	_queda += delta
	if _queda >= intervalo:
		_queda = 0.0
		if _cabe(int(peca["tipo"]), int(peca["rot"]), int(peca["x"]), int(peca["y"]) + 1):
			peca["y"] = int(peca["y"]) + 1
		else:
			_fixar()


func _perder() -> void:
	terminar(false)
	if derrotas >= 3:
		bater_meta()


func robo_joga(segundos: float = 400.0) -> bool:
	if estado != JOGANDO:
		iniciar()
	var dt := 1.0 / 60.0
	var t := 0.0
	while estado == JOGANDO and t < segundos:
		_auto()
		passo(dt)
		t += dt
	return meta_ok


func _auto() -> void:
	direcao = Vector2i.ZERO
	if peca.is_empty():
		return
	var plano := _robo_plano()
	var guarda := 0
	while int(peca["rot"]) != int(plano[0]) and guarda < 6:
		var antes := int(peca["rot"])
		apertar(Vector2i.UP)
		if int(peca["rot"]) == antes:
			break
		guarda += 1
	guarda = 0
	while int(peca["x"]) != int(plano[1]) and guarda < 24:
		var ox := int(peca["x"])
		apertar(Vector2i.RIGHT if ox < int(plano[1]) else Vector2i.LEFT)
		if int(peca["x"]) == ox:
			break
		guarda += 1
	if peca.is_empty():
		return
	acionar()


func _robo_plano() -> Array:
	var tipo := int(peca["tipo"])
	var melhor_r := 0
	var melhor_x := int(peca["x"])
	var melhor_nota := -1e12
	for r in _rotes[tipo].size():
		for x in COLS:
			if not _cabe(tipo, r, x, int(peca["y"])):
				continue
			var y := int(peca["y"])
			while _cabe(tipo, r, x, y + 1):
				y += 1
			var nota := _avaliar(tipo, r, x, y)
			if nota > melhor_nota:
				melhor_nota = nota
				melhor_r = r
				melhor_x = x
	return [melhor_r, melhor_x]


func _avaliar(tipo: int, rot: int, px: int, py: int) -> float:
	var g: Array = []
	for y in ROWS:
		g.append(grade[y].duplicate())
	for c: Vector2i in _rotes[tipo][rot]:
		var gy := py + c.y
		var gx := px + c.x
		if gy >= 0:
			var linha: PackedByteArray = g[gy]
			linha[gx] = 1
			g[gy] = linha
	var cheias := 0
	var resto: Array = []
	for y in ROWS:
		var cheia := true
		for x in COLS:
			if g[y][x] == 0:
				cheia = false
				break
		if cheia:
			cheias += 1
		else:
			resto.append(g[y])
	while resto.size() < ROWS:
		var v := PackedByteArray()
		v.resize(COLS)
		v.fill(0)
		resto.push_front(v)
	var alturas := PackedInt32Array()
	alturas.resize(COLS)
	var buracos := 0
	var agg := 0.0
	for x in COLS:
		var h := 0
		var achou := false
		for y in ROWS:
			if resto[y][x] != 0:
				if not achou:
					h = ROWS - y
					achou = true
			elif achou:
				buracos += 1
		alturas[x] = h
		agg += float(h)
	var bump := 0.0
	for x in COLS - 1:
		bump += absf(float(alturas[x] - alturas[x + 1]))
	var maxh := 0
	for x in COLS:
		maxh = maxi(maxh, alturas[x])
	return 0.76 * float(cheias) - 0.51 * agg - 0.36 * float(buracos) - 0.18 * bump - 0.22 * float(maxh)


# ---------------------------------------------------------------- desenho
func _bloco(p: Vector2, cor: Color, tam := float(CEL)) -> void:
	draw_rect(Rect2(p.x + 1.0, p.y + 1.0, tam - 2.0, tam - 2.0), cor)
	draw_rect(Rect2(p.x + 1.0, p.y + 1.0, tam - 2.0, 2.0), cor.lightened(0.35))
	draw_rect(Rect2(p.x + 1.0, p.y + 1.0, 2.0, tam - 2.0), cor.lightened(0.2))
	draw_rect(Rect2(p.x + 1.0, p.y + tam - 3.0, tam - 2.0, 2.0), cor.darkened(0.35))
	draw_rect(Rect2(p.x + tam - 3.0, p.y + 1.0, 2.0, tam - 2.0), cor.darkened(0.25))
	if cor == CORES_PECA[7]:
		draw_line(p + Vector2(tam * 0.25, tam * 0.2), p + Vector2(tam * 0.7, tam * 0.78), Color("7a6a52"), 1.2)


func _draw() -> void:
	draw_rect(Rect2(0, 0, LARG, ALT), Color("0c0a17"))
	if estado == TITULO:
		_capa()
		return
	draw_rect(Rect2(BX - 4.0, BY - 4.0, COLS * CEL + 8.0, ROWS * CEL + 8.0), Color("1c1734"))
	draw_rect(Rect2(BX, BY, COLS * CEL, ROWS * CEL), Color("090712"))
	for x in COLS + 1:
		draw_line(Vector2(BX + x * CEL, BY), Vector2(BX + x * CEL, BY + ROWS * CEL), Color(1, 1, 1, 0.045), 1.0)
	for y in ROWS + 1:
		draw_line(Vector2(BX, BY + y * CEL), Vector2(BX + COLS * CEL, BY + y * CEL), Color(1, 1, 1, 0.045), 1.0)
	for y in ROWS:
		for x in COLS:
			var c := grade[y][x]
			if c != 0:
				_bloco(Vector2(BX + x * CEL, BY + y * CEL), CORES_PECA[c - 1])
	if not peca.is_empty():
		var tipo := int(peca["tipo"])
		var rot := int(peca["rot"])
		var cor := CORES_PECA[7] if tipo >= 7 else CORES_PECA[tipo]
		for c: Vector2i in _rotes[tipo][rot]:
			var gx := int(peca["x"]) + c.x
			var gy := int(peca["y"]) + c.y
			if gy >= 0:
				_bloco(Vector2(BX + gx * CEL, BY + gy * CEL), cor)
	_painel()
	if estado == FIM:
		draw_rect(Rect2(28, 84, LARG - 56, 84), Color(0, 0, 0, 0.86))
		texto("ENCAIXOU" if ganhou else "TRANCOU", 116, 24, Color("f2ead6"))
		texto("%05d pontos · %d linhas" % [pontos, linhas], 138, 12, Color("e0a13a"))
		texto("E  JOGAR DE NOVO", 156, 11, Color("8a9a92"))


func _painel() -> void:
	var x := 152.0
	draw_string(fonte, Vector2(x, 46), "ENCAIXE", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("d8a6c0"))
	draw_string(fonte, Vector2(x, 70), "%06d" % pontos, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("f2ead6"))
	draw_string(fonte, Vector2(x, 88), "REC %05d" % maxi(recorde, pontos), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("8a9a92"))
	draw_string(fonte, Vector2(x, 112), "LINHAS %02d/40" % mini(linhas, LINHAS_VITORIA), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("e0a13a"))
	draw_string(fonte, Vector2(x, 128), "NÍVEL %d/%d" % [nivel, NIVEL_MAX], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("d8a6c0"))
	draw_string(fonte, Vector2(x, 150), "PRÓXIMA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("8a9a92"))
	var bx := 168.0
	var by := 158.0
	draw_rect(Rect2(bx, by, 52.0, 36.0), Color(1, 1, 1, 0.05))
	if prox >= 0:
		var cells: Array = _rotes[prox][0]
		var larg := 1
		var alt := 1
		for c: Vector2i in cells:
			larg = maxi(larg, c.x + 1)
			alt = maxi(alt, c.y + 1)
		var cor := CORES_PECA[7] if prox >= 7 else CORES_PECA[prox]
		var ox := bx + 26.0 - larg * 4.0
		var oy := by + 18.0 - alt * 4.0
		for c: Vector2i in cells:
			draw_rect(Rect2(ox + c.x * 8.0 + 1.0, oy + c.y * 8.0 + 1.0, 6.0, 6.0), cor)
	draw_string(fonte, Vector2(x, 210), "← → mover  ↑ girar", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("8a9a92"))
	draw_string(fonte, Vector2(x, 224), "↓ descer  E soltar", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("8a9a92"))


func _capa() -> void:
	texto("ENCAIXE", 76, 38, Color("d8a6c0"))
	texto("as lascas da pedra em pé", 98, 12, Color("8a9a92"))
	for i in 5:
		_bloco(Vector2(LARG * 0.5 - 70.0 + i * 28.0, 122.0 + (i % 2) * 10.0), CORES_PECA[(i + 2) % 7], 22.0)
	texto("complete as linhas, dez níveis", 178, 11, Color("8a9a92"))
	texto("REC %05d" % recorde, 202, 12, Color("f2ead6"))
	if fmod(_t, 1.0) < 0.62:
		texto("E  COMEÇAR", 228, 13, Color("f2ead6"))
