class_name Fita02PassoCerto
extends Fita02Minijogo
## PASSO CERTO — ritmo de quatro raias. As setas caem e o jogador pisa no tempo.
## Três músicas: a primeira entrega os bilhetes (meta); a terceira é a canção de ninar
## ("DORME"), que marca `musica_3` para a história (a Bailarina dorme no Jardim).

const LARG := 320
const ALT := 240
const X0 := 48.0
const L_RAIA := 56.0
const ALVO_Y := 186.0
const TOPO_Y := 30.0
const JANELA := 1.9               # s do topo até a linha de acerto
const ACERTO := 0.16              # s de tolerância de cada lado
const VEL := (ALVO_Y - TOPO_Y) / JANELA
const CORES: Array[Color] = [Color("e3564a"), Color("e0a13a"), Color("57c2a2"), Color("4f8fe0")]
const DIRS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP, Vector2i.RIGHT]

var musicas: Array = []
var dificuldade := 0
var faixa := 0
var musica_3 := false             ## a terceira música (a canção de ninar) já tocou até o fim
var relogio := 0.0
var vidas := 3
var combo := 0
var melhor_combo := 0
var luz_tela := Color("c07ad8")
var _nt := PackedFloat32Array()
var _nl := PackedByteArray()
var _nf := PackedByteArray()      # 0 pendente, 1 acertada, 2 perdida
var _cursor := 0
var _brilho := 0.0
var _brilho_raia := -1
var _tocou := false


func _init() -> void:
	tela = Vector2i(LARG, ALT)
	_ler_musicas()
	_montar(0)


func _ler_musicas() -> void:
	var caminho := "res://data/fita02/passo_certo.json"
	if FileAccess.file_exists(caminho):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
		if d is Dictionary and d.get("musicas") is Array:
			var ms: Array = d["musicas"]
			if ms.size() >= 3 and not ms.has(null):
				musicas = ms
	if musicas.size() < 3:
		musicas = []
		var nomes := ["PULSO SESSENTA", "FILA DE ESPERA", "DORME"]
		for i in 3:
			var n: Array = []
			var t := 1.0
			var k := 0
			var dur := 22.0 + i * 5.0
			while t < dur:
				n.append([t, (k * 3 + i * 2) % 4])
				t += 0.5
				k += 1
			musicas.append({"nome": nomes[i], "arquivo": "passo_%d" % (i + 1), "bpm": 120, "compasso": 3 if i == 2 else 4,
				"inicio": 0.5, "dur": t + 1.2, "secoes": [], "notas": [n, n, n]})


func iniciar() -> void:
	super()
	vidas = 3
	combo = 0
	melhor_combo = 0
	dificuldade = 0
	_montar(0)


func _montar(i: int) -> void:
	faixa = clampi(i, 0, musicas.size() - 1)
	var m: Dictionary = musicas[faixa]
	var ns: Array = m.get("notas", [])
	var dif: Array = []
	if not ns.is_empty():
		dif = ns[clampi(dificuldade, 0, ns.size() - 1)]
	_nt = PackedFloat32Array()
	_nl = PackedByteArray()
	_nf = PackedByteArray()
	for q in dif:
		_nt.append(float(q[0]))
		_nl.append(int(q[1]) % 4)
		_nf.append(0)
	_cursor = 0
	relogio = -1.0
	_tocou = false
	_brilho = 0.0
	_brilho_raia = -1
	combo = 0


func passo(delta: float) -> void:
	relogio += delta
	_brilho = maxf(0.0, _brilho - delta)
	if not _tocou and relogio >= 0.0:
		_tocou = true
		som.emit(str(musicas[faixa].get("arquivo", "passo_1")))
	while _cursor < _nt.size() and _nt[_cursor] < relogio - ACERTO:
		if _nf[_cursor] == 0:
			_nf[_cursor] = 2
			combo = 0
			vidas -= 1
			som.emit("passo_ruim")
			if vidas <= 0:
				_perder()
				return
		_cursor += 1
	if relogio >= float(musicas[faixa].get("dur", 60.0)):
		_fim_da_musica()


func apertar(dir: Vector2i) -> void:
	if estado != JOGANDO:
		return
	var raia := DIRS.find(dir)
	if raia < 0:
		return
	_brilho = 0.12
	_brilho_raia = raia
	var melhor := -1
	var melhor_err := ACERTO + 0.0001
	for i in range(_cursor, _nt.size()):
		if _nt[i] > relogio + ACERTO:
			break
		if _nf[i] != 0 or _nl[i] != raia:
			continue
		var err := absf(_nt[i] - relogio)
		if err <= melhor_err:
			melhor_err = err
			melhor = i
	if melhor < 0:
		combo = 0
		som.emit("passo_vazio")
		return
	_nf[melhor] = 1
	combo += 1
	melhor_combo = maxi(melhor_combo, combo)
	pontos += 100 + mini(combo, 12) * 10 + (50 if melhor_err <= 0.055 else 0)
	som.emit("passo_ok")


func _fim_da_musica() -> void:
	pontos += 500
	som.emit("passo_fase")
	if faixa >= 2:
		musica_3 = true
		bater_meta()
		terminar(true)
		return
	bater_meta()
	_montar(faixa + 1)


func _perder() -> void:
	terminar(false)
	if derrotas >= 3:
		bater_meta()


func dados() -> Dictionary:
	var d := super()
	d["musica_3"] = musica_3
	return d


func carregar(d: Dictionary) -> void:
	super(d)
	musica_3 = bool(d.get("musica_3", false))


## Joga sozinho: acerta cada seta no tempo, do início da primeira música ao fim da terceira.
func robo_joga(segundos: float = 600.0) -> bool:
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
	for i in range(_cursor, _nt.size()):
		if _nt[i] > relogio + 0.02:
			break
		if _nf[i] == 0 and relogio >= _nt[i] - 0.02:
			apertar(DIRS[_nl[i]])
			return


# ---------------------------------------------------------------- desenho
func _draw() -> void:
	draw_rect(Rect2(0, 0, LARG, ALT), Color("0c0a17"))
	if estado == TITULO:
		_capa()
		return
	_pista()
	_hud()
	if estado == FIM:
		draw_rect(Rect2(36, 82, LARG - 72, 84), Color(0, 0, 0, 0.86))
		texto("APLAUSOS" if ganhou else "PISOU FORA", 114, 24, Color("f2ead6"))
		texto("%05d pontos" % pontos, 137, 13, Color("e0a13a"))
		texto("E  JOGAR DE NOVO", 154, 11, Color("8a9a92"))


func _seta(c: Vector2, tam: float, raia: int, cor: Color, cheia := true) -> void:
	var f := Vector2(DIRS[raia])
	var s := Vector2(-f.y, f.x)
	var ponta := c + f * tam * 0.52
	var esq := c - f * tam * 0.42 + s * tam * 0.56
	var dir := c - f * tam * 0.42 - s * tam * 0.56
	var recorte := c - f * tam * 0.04
	if cheia:
		draw_colored_polygon(PackedVector2Array([ponta, esq, recorte]), cor)
		draw_colored_polygon(PackedVector2Array([ponta, recorte, dir]), cor)
		draw_polyline(PackedVector2Array([ponta, esq, recorte, dir, ponta]), Color(1, 1, 1, 0.72), 1.3)
	else:
		draw_polyline(PackedVector2Array([ponta, esq, recorte, dir, ponta]), cor, 2.4)


func _pista() -> void:
	var topo := 29.0
	var base := 212.0
	for i in 4:
		var x := X0 + i * L_RAIA
		draw_rect(Rect2(x, topo, L_RAIA, base - topo), Color(1, 1, 1, 0.025 if i % 2 == 0 else 0.05))
		draw_line(Vector2(x, topo), Vector2(x, base), Color(1, 1, 1, 0.09), 1.0)
		if i == 3:
			draw_line(Vector2(x + L_RAIA, topo), Vector2(x + L_RAIA, base), Color(1, 1, 1, 0.09), 1.0)
	for i in 4:
		var c := Vector2(X0 + (i + 0.5) * L_RAIA, ALVO_Y)
		var aceso := _brilho > 0.0 and _brilho_raia == i
		if aceso:
			_seta(c, 38.0, i, CORES[i].lightened(0.35), true)
		else:
			_seta(c, 34.0, i, Color(CORES[i].r, CORES[i].g, CORES[i].b, 0.8), false)
	for i in range(_cursor, _nt.size()):
		if _nt[i] - relogio > JANELA + 0.06:
			break
		if _nf[i] != 0:
			continue
		var y := ALVO_Y - (_nt[i] - relogio) * VEL
		if y < TOPO_Y - 16.0:
			continue
		_seta(Vector2(X0 + (_nl[i] + 0.5) * L_RAIA, y), 34.0, _nl[i], CORES[_nl[i]], true)


func _hud() -> void:
	draw_rect(Rect2(0, 0, LARG, 27), Color(0, 0, 0, 0.55))
	draw_string(fonte, Vector2(8, 18), "%06d" % pontos, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("f2ead6"))
	draw_string(fonte, Vector2(0, 18), "REC %06d" % maxi(recorde, pontos), HORIZONTAL_ALIGNMENT_RIGHT, LARG - 8, 11, Color("8a9a92"))
	var m: Dictionary = musicas[faixa]
	texto("%d/3  %s" % [faixa + 1, m.get("nome", "")], 17, 11, Color("c07ad8"))
	var dur := float(m.get("dur", 60.0))
	var f := clampf(relogio / dur, 0.0, 1.0)
	draw_rect(Rect2(0, 27, LARG, 3), Color(1, 1, 1, 0.08))
	draw_rect(Rect2(0, 27, LARG * f, 3), Color("c07ad8"))
	draw_rect(Rect2(0, 212, LARG, 28), Color(0, 0, 0, 0.55))
	draw_string(fonte, Vector2(8, 230), "COMBO x%d" % combo, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("e0a13a") if combo > 1 else Color("8a9a92"))
	for i in vidas:
		draw_circle(Vector2(LARG - 18 - i * 15, 226), 4.2, CORES[0])
	if relogio < 0.0 and estado == JOGANDO:
		texto("PREPARA…", 118, 14, Color("f2ead6"))


func _capa() -> void:
	texto("PASSO CERTO", 80, 36, Color("c07ad8"))
	texto("setas no tapete", 100, 13, Color("8a9a92"))
	for i in 4:
		_seta(Vector2(LARG * 0.5 + (i - 1.5) * 46, 142), 34.0, i, CORES[i], true)
	texto("acertar no tempo", 182, 11, Color("8a9a92"))
	texto("REC %06d" % recorde, 204, 12, Color("f2ead6"))
	if fmod(_t, 1.0) < 0.62:
		texto("E  COMEÇAR", 228, 13, Color("f2ead6"))
