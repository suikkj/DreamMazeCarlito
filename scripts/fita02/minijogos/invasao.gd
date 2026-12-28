class_name Fita02Invasao
extends Fita02Minijogo
## INVASÃO — a nave da expedição contra fileiras que descem.
## Os inimigos vêm em grupos de cinco (os cinco da cordada) e um de cada grupo sempre foge.
## Seis ondas: as cinco primeiras em céus pintados, a última contra a bota gigante de ouro.

const LARG := 240
const ALT := 320
const NAVE_Y := 284.0
const NAVE_VEL := 132.0
const BALA_VEL := 265.0
const TOTAL_ONDAS := 6
const ESPACO := 32.0
const PASSO_MAX := 1.0 / 60.0
const PASTA := "res://assets/fita02/jogos/"

var luz_tela := Color("6fa8d8")
var px := 120.0
var vidas := 3
var onda := 0
var grupos_restantes := 0
var inimigos: Array[Dictionary] = []
var bala := {"ativa": false, "x": 0.0, "y": 0.0}
var chefe := {}
var pufs: Array[Dictionary] = []
var _onda_t := 0.0
var _prox_grupo := 0.0
var _gid := 0
var _rng := RandomNumberGenerator.new()
var _tempo := 0.0
var _atlas: Texture2D
var _spr := {}
var _ceus: Array[Texture2D] = []


func _init() -> void:
	tela = Vector2i(LARG, ALT)
	_carregar_arte()


func _carregar_arte() -> void:
	if ResourceLoader.exists(PASTA + "inv_atlas.png"):
		_atlas = load(PASTA + "inv_atlas.png")
		var txt := ""
		if FileAccess.file_exists(PASTA + "inv_atlas.json"):
			txt = FileAccess.get_file_as_string(PASTA + "inv_atlas.json")
		if txt != "":
			var d: Variant = JSON.parse_string(txt)
			if d is Dictionary:
				_spr = d
	for i in 4:
		var c := PASTA + "inv_ceu_%d.png" % (i + 1)
		if ResourceLoader.exists(c):
			_ceus.append(load(c))


func iniciar() -> void:
	super()
	px = LARG * 0.5
	vidas = 3
	_rng.seed = 909
	_tempo = 0.0
	_iniciar_onda(0)


func _iniciar_onda(i: int) -> void:
	onda = i
	inimigos.clear()
	pufs.clear()
	bala["ativa"] = false
	_onda_t = 0.0
	_prox_grupo = 0.8
	_gid = 0
	chefe = {}
	if i < TOTAL_ONDAS - 1:
		grupos_restantes = 3
	else:
		grupos_restantes = 0
		chefe = {"x": LARG * 0.5, "y": -64.0, "hp": 28, "max": 28, "t": 0.0, "flash": 0.0, "alvo_y": 132.0}
		som.emit("inv_chefe")


func _spawn_grupo() -> void:
	var gid := _gid
	_gid += 1
	grupos_restantes -= 1
	var fuga := _rng.randi() % 5
	var base := LARG * 0.5
	for i in 5:
		inimigos.append({
			"x": base + (i - 2) * ESPACO, "base": base + (i - 2) * ESPACO, "y": 40.0 - absf(i - 2) * 4.0,
			"kind": i, "gid": gid, "v": 9.0 + onda * 1.7, "anim": float(i) * 0.23,
			"fugitivo": i == fuga, "fuga": 2.0 + float(gid % 3) * 0.7, "fugindo": false, "vivo": true})


func _liberar_filtro() -> void:
	var f: Array[Dictionary] = []
	for e in inimigos:
		if e["vivo"]:
			f.append(e)
	inimigos = f


func passo(delta: float) -> void:
	while delta > 0.0 and estado == JOGANDO:
		_passo(minf(delta, PASSO_MAX))
		delta -= PASSO_MAX


func _passo(dt: float) -> void:
	_tempo += dt
	_onda_t += dt
	# jogador
	px = clampf(px + float(direcao.x) * NAVE_VEL * dt, 18.0, LARG - 18.0)
	# tiro
	if bala["ativa"]:
		bala["y"] = float(bala["y"]) - BALA_VEL * dt
		if float(bala["y"]) < 28.0:
			bala["ativa"] = false
		elif not chefe.is_empty():
			if absf(float(bala["x"]) - float(chefe["x"])) < 34.0 and absf(float(bala["y"]) - float(chefe["y"])) < 30.0:
				bala["ativa"] = false
				chefe["hp"] = int(chefe["hp"]) - 1
				chefe["flash"] = 0.10
				pontos += 15
				pufs.append({"x": float(bala["x"]), "y": float(bala["y"]), "t": 0.0})
				som.emit("inv_baque")
				if int(chefe["hp"]) <= 0:
					pontos += 300
					_onda_vencida()
					return
		else:
			for e in inimigos:
				if e["vivo"] and absf(float(bala["x"]) - float(e["x"])) < 10.0 and absf(float(bala["y"]) - float(e["y"])) < 10.0:
					e["vivo"] = false
					bala["ativa"] = false
					pontos += 10 + onda * 2
					pufs.append({"x": float(e["x"]), "y": float(e["y"]), "t": 0.0})
					som.emit("inv_baque")
					break
	# grupos / inimigos
	if onda < TOTAL_ONDAS - 1:
		if grupos_restantes > 0 and _onda_t >= _prox_grupo:
			_spawn_grupo()
			_prox_grupo += 4.2
		for e in inimigos:
			if not e["vivo"]:
				continue
			e["anim"] = float(e["anim"]) + dt
			if e["fugindo"]:
				e["y"] = float(e["y"]) - 118.0 * dt
				if float(e["y"]) < -26.0:
					e["vivo"] = false
				continue
			e["y"] = float(e["y"]) + float(e["v"]) * dt
			e["x"] = float(e["base"]) + sin(_onda_t * 0.7 + float(int(e["gid"]) % 5)) * 8.0
			if e["fugitivo"]:
				e["fuga"] = float(e["fuga"]) - dt
				if float(e["fuga"]) <= 0.0:
					e["fugindo"] = true
					som.emit("inv_fuga")
					continue
			if float(e["y"]) > 258.0:
				e["vivo"] = false
				vidas -= 1
				som.emit("inv_penetra")
				if vidas <= 0:
					_perder()
					return
		_liberar_filtro()
		if grupos_restantes <= 0 and inimigos.is_empty():
			_onda_vencida()
			return
	else:
		chefe["t"] = float(chefe["t"]) + dt
		chefe["flash"] = maxf(0.0, float(chefe["flash"]) - dt)
		if float(chefe["y"]) < float(chefe["alvo_y"]):
			chefe["y"] = minf(float(chefe["alvo_y"]), float(chefe["y"]) + 22.0 * dt)
		else:
			chefe["x"] = LARG * 0.5 + 52.0 * sin(float(chefe["t"]) * 0.9)
		if float(chefe["y"]) >= 244.0:
			vidas = 0
			_perder()
			return
	# estouros
	for p in pufs:
		p["t"] = float(p["t"]) + dt
	var fp: Array[Dictionary] = []
	for p in pufs:
		if float(p["t"]) < 0.30:
			fp.append(p)
	pufs = fp


func _onda_vencida() -> void:
	pontos += 100
	som.emit("inv_onda")
	var proxima := onda + 1
	if proxima >= TOTAL_ONDAS:
		chefe = {}
		bater_meta()
		terminar(true)
		return
	_iniciar_onda(proxima)


func _perder() -> void:
	terminar(false)
	if derrotas >= 3:
		bater_meta()


func acionar() -> void:
	if estado != JOGANDO:
		return
	if not bala["ativa"]:
		bala["x"] = px
		bala["y"] = NAVE_Y - 14.0
		bala["ativa"] = true
		som.emit("inv_tiro")


func robo_joga(segundos: float = 600.0) -> bool:
	if estado != JOGANDO:
		iniciar()
	var dt := PASSO_MAX
	var t := 0.0
	while estado == JOGANDO and t < segundos:
		_auto()
		passo(dt)
		t += dt
	return meta_ok


func _auto() -> void:
	direcao = Vector2i.ZERO
	var tx := px
	var tolerancia := 4.0
	var achou := false
	if not chefe.is_empty():
		tolerancia = 6.0
		if float(chefe["y"]) < 120.0 or float(chefe["y"]) < float(chefe["alvo_y"]) - 0.5:
			tx = float(chefe["x"])
		else:
			var voo := (float(chefe["y"]) - (NAVE_Y - 14.0)) / BALA_VEL
			tx = LARG * 0.5 + 52.0 * sin((float(chefe["t"]) + voo) * 0.9)
	else:
		var melhor_y := -1e9
		for e in inimigos:
			if not e["vivo"] or e["fugindo"]:
				continue
			if float(e["y"]) > melhor_y:
				melhor_y = float(e["y"])
				tx = float(e["x"])
				achou = true
		if not achou:
			tx = px
	var dx := tx - px
	if dx > 2.2:
		direcao = Vector2i.RIGHT
	elif dx < -2.2:
		direcao = Vector2i.LEFT
	elif not bala["ativa"] and absf(dx) <= tolerancia and (not chefe.is_empty() or achou):
		acionar()


# ---------------------------------------------------------------- desenho
func _spr_draw(nome: String, c: Vector2, esc := 1.0, mod := Color.WHITE) -> bool:
	if _atlas == null or not _spr.has(nome):
		return false
	var r: Array = _spr[nome]
	var w := float(r[2]) * esc
	var h := float(r[3]) * esc
	draw_texture_rect_region(_atlas, Rect2(c.x - w * 0.5, c.y - h * 0.5, w, h), Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])), mod)
	return true


func _ceu(indice: int) -> void:
	var tex: Texture2D = null
	if not _ceus.is_empty():
		tex = _ceus[posmod(indice, _ceus.size())]
	if tex != null:
		draw_texture_rect(tex, Rect2(0, 0, LARG, ALT), false)
		return
	draw_rect(Rect2(0, 0, LARG, ALT), Color("12102a"))
	draw_rect(Rect2(0, ALT * 0.55, LARG, ALT * 0.45), Color("1c1a40"))
	for i in 30:
		draw_rect(Rect2(fmod(i * 73.7, LARG), fmod(i * 41.3, 200.0), 1.5, 1.5), Color(0.8, 0.8, 1.0, 0.6))
	draw_rect(Rect2(0, 290, LARG, 30), Color("1a1828"))


func _draw() -> void:
	_ceu(onda if onda < 4 else (2 if onda == 5 else 4))
	if estado == TITULO:
		_capa()
		return
	for p in pufs:
		var fr := mini(2, int(float(p["t"]) / 0.10))
		if not _spr_draw("puf_%d" % fr, Vector2(float(p["x"]), float(p["y"])), 1.0):
			draw_circle(Vector2(float(p["x"]), float(p["y"])), 6.0 * (1.0 - float(p["t"]) / 0.3), Color("ffd84f"))
	for e in inimigos:
		if not e["vivo"]:
			continue
		var fr := int(float(e["anim"]) * 6.0) % 3
		if e["fugindo"]:
			_spr_draw("f%d_%d" % [int(e["kind"]), fr], Vector2(float(e["x"]), float(e["y"])), 1.0, Color(1, 1, 1, 0.7))
		else:
			_spr_draw("f%d_%d" % [int(e["kind"]), fr], Vector2(float(e["x"]), float(e["y"])), 1.0)
	if not chefe.is_empty():
		var cx := float(chefe["x"])
		var cy := float(chefe["y"])
		var apanhou := float(chefe["flash"]) > 0.0 and not calmo
		var fr := 1 if apanhou else 0
		var tint := Color(1.0, 0.72, 0.7) if apanhou else Color.WHITE
		if not _spr_draw("bota_%d" % fr, Vector2(cx, cy), 0.62, tint):
			draw_rect(Rect2(cx - 34, cy - 30, 68, 60), Color("e0a02b"))
		var hpf := clampf(float(chefe["hp"]) / float(chefe["max"]), 0.0, 1.0)
		draw_rect(Rect2(40, 26, 160, 7), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(41, 27, 158 * hpf, 5), Color("e2483c") if hpf > 0.35 else Color("ffd84f"))
		texto("BOTA DE OURO", 22, 10, Color("fff4b8"))
	if bala["ativa"]:
		if not _spr_draw("tiro", Vector2(float(bala["x"]), float(bala["y"]))):
			draw_rect(Rect2(float(bala["x"]) - 1.5, float(bala["y"]) - 4, 3, 8), Color("fff4b8"))
	if estado == JOGANDO or ganhou:
		if not _spr_draw("nave", Vector2(px, NAVE_Y)):
			draw_colored_polygon(PackedVector2Array([Vector2(px, NAVE_Y - 8), Vector2(px + 9, NAVE_Y + 7), Vector2(px - 9, NAVE_Y + 7)]), Color("9ce8f4"))
	_hud()
	if estado == FIM:
		draw_rect(Rect2(16, 104, LARG - 32, 92), Color(0, 0, 0, 0.86))
		texto("INVASÃO CONTIDA" if ganhou else "NAVE ABATIDA", 132, 17, Color("fff4b8"))
		texto("%05d pontos" % pontos, 156, 12, Color("ffd84f"))
		texto("E  JOGAR DE NOVO", 178, 11, Color("c3c3d6"))


func _hud() -> void:
	draw_rect(Rect2(0, 292, LARG, 28), Color(0, 0, 0, 0.5))
	draw_string(fonte, Vector2(6, 311), "%06d" % pontos, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("f6f1e4"))
	texto("ONDA %d/%d" % [mini(onda + 1, TOTAL_ONDAS), TOTAL_ONDAS], 311, 10, Color("ffd84f"))
	for i in vidas:
		var c := Vector2(LARG - 14 - i * 14, 306)
		if not _spr_draw("vida", c, 1.0):
			draw_rect(Rect2(c.x - 4, c.y - 3, 8, 6), Color("e2483c"))


func _capa() -> void:
	draw_rect(Rect2(0, 0, LARG, 22), Color(0, 0, 0, 0.35))
	if not _spr_draw("logo", Vector2(LARG * 0.5, 74), 0.92):
		texto("INVASÃO", 84, 34, Color("ffd84f"))
	texto("os cinco descem em fileiras", 112, 11, Color("c3c3d6"))
	if _atlas != null:
		_spr_draw("nave", Vector2(LARG * 0.5, 274), 1.4)
		for i in 5:
			_spr_draw("f%d_0" % i, Vector2(34 + i * 43, 168), 1.25)
	texto("um de cada grupo sempre foge", 198, 10, Color("c3c3d6"))
	texto("REC %05d" % recorde, 218, 11, Color("f6f1e4"))
	if fmod(_t, 1.0) < 0.62:
		texto("E  COMEÇAR", 246, 13, Color("fff4b8"))
