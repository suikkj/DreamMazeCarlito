class_name Fita02Rota13
extends Fita02Minijogo
## ROTA 13 — corrida de noite em perspectiva falsa. Três voltas numa pista que
## passa sempre pela mesma casa laranja; a cada volta a casa fica um pouco mais perto.

const LARG := 320
const ALT := 240
const HOR := 92.0
const CAM_H := 2.4
const K := 92.0
const Z_FAR := 130.0
const Z_MIN := 1.55
const Z_CAR := 2.0
const ROAD_W := 2.6
const PX_MAX := 1.9
const PX_VEL := 5.2
const VEL_INI := 34.0
const VEL_MAX := 104.0
const ACEL := 2.4
const LAP := 420.0
const VOLTAS := 3
const PASSO_MAX := 1.0 / 60.0
const BANDAS := 56
const CORES_CARRO: Array[Color] = [Color("d8443a"), Color("3f8fd0"), Color("d8b23a"), Color("58b06a"), Color("c9c9d2")]

var luz_tela := Color("7d8fd6")
var dist := 0.0
var vel := 0.0
var px := 0.0
var volta := 0
var vidas := 3
var invuln := 0.0
var obs: Array[Dictionary] = []
var _prox_s := 0.0
var _conta := 0.0
var _tempo := 0.0
var _rng := RandomNumberGenerator.new()
var _estrelas: Array[Vector3] = []


func _init() -> void:
	tela = Vector2i(LARG, ALT)
	for i in 46:
		var x := fmod(sin(i * 127.1 + 3.7) * 43758.5453, 1.0)
		var y := fmod(sin(i * 311.7 + 1.3) * 24634.6345, 1.0)
		_estrelas.append(Vector3(absf(x) * LARG, absf(y) * (HOR - 14.0) + 4.0, 0.4 + absf(fmod(sin(i * 74.7) * 9431.3, 1.0)) * 0.6))


func iniciar() -> void:
	super()
	dist = 0.0
	vel = VEL_INI
	px = 0.0
	volta = 0
	vidas = 3
	invuln = 1.0
	_conta = 0.0
	_tempo = 0.0
	_rng.seed = 1313
	obs.clear()
	_prox_s = 62.0
	_gerar(1400.0)


func _gerar(limite: float) -> void:
	while _prox_s < limite:
		var ox := 0.0
		if not obs.is_empty():
			var opcoes := [-1.8, -0.9, 0.0, 0.9, 1.8]
			ox = float(opcoes[_rng.randi() % opcoes.size()])
		obs.append({"s": _prox_s, "ox": ox, "cor": _rng.randi() % CORES_CARRO.size(), "batido": false})
		_prox_s += _rng.randf_range(108.0, 175.0)


func curva(s: float) -> float:
	return 26.0 * sin(s / 150.0) + 12.0 * sin(s / 61.0 + 1.0)


func passo(delta: float) -> void:
	while delta > 0.0 and estado == JOGANDO:
		_passo(minf(delta, PASSO_MAX))
		delta -= PASSO_MAX


func _passo(dt: float) -> void:
	_tempo += dt
	if invuln > 0.0:
		invuln -= dt
	var alvo := minf(VEL_MAX, VEL_INI + dist * 0.045 + volta * 3.0)
	vel = move_toward(vel, alvo, ACEL * dt)
	if direcao.y > 0:
		vel = maxf(10.0, vel - 34.0 * dt)
	px = clampf(px + float(direcao.x) * PX_VEL * dt, -PX_MAX, PX_MAX)
	dist += vel * dt
	_conta += vel * dt
	while _conta >= 2.0:
		_conta -= 2.0
		pontos += 1
	_gerar(dist + 1000.0)
	while not obs.is_empty() and float(obs[0]["s"]) < dist - 24.0:
		obs.pop_front()
	var v := int(dist / LAP)
	while volta < v:
		volta += 1
		pontos += 500
		som.emit("rota_volta")
		if volta >= VOLTAS:
			bater_meta()
			terminar(true)
			return
	if invuln <= 0.0:
		for o in obs:
			if o["batido"]:
				continue
			var dz: float = float(o["s"]) - dist
			if absf(dz) < 1.25 and absf(float(o["ox"]) - px) < 0.92:
				o["batido"] = true
				vidas -= 1
				invuln = 1.5
				vel = 20.0
				pontos = maxi(0, pontos - 80)
				som.emit("rota_batida")
				if vidas <= 0:
					_perder()
					return


func _perder() -> void:
	terminar(false)
	if derrotas >= 3:
		bater_meta()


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
	var olhar := vel * 2.3 + 16.0
	var melhor := px
	var melhor_nota := -1e12
	for cand: float in [-1.85, -0.92, 0.0, 0.92, 1.85]:
		var livre := true
		for o in obs:
			if o["batido"]:
				continue
			var dz: float = float(o["s"]) - dist
			if dz < -2.5 or dz > olhar:
				continue
			if absf(float(o["ox"]) - cand) < 1.25:
				livre = false
				break
		if not livre:
			continue
		var nota := -absf(cand - px) * 1.6
		if nota > melhor_nota:
			melhor_nota = nota
			melhor = cand
	if px < melhor - 0.07:
		direcao = Vector2i.RIGHT
	elif px > melhor + 0.07:
		direcao = Vector2i.LEFT


# ---------------------------------------------------------------- desenho
func _draw() -> void:
	draw_rect(Rect2(0, 0, LARG, ALT), Color("070a16"))
	if estado == TITULO:
		_capa()
		return
	_mundo()
	_hud()
	if estado == FIM:
		draw_rect(Rect2(40, 82, LARG - 80, 82), Color(0, 0, 0, 0.86))
		texto("CHEGOU" if ganhou else "BATEU FEIO", 114, 24, Color("f2ead6"))
		texto("%05d pontos" % pontos, 137, 13, Color("e0a13a"))
		texto("E  JOGAR DE NOVO", 154, 11, Color("8a9a92"))


func _mundo() -> void:
	var w2 := LARG * 0.5
	# céu
	draw_rect(Rect2(0, 0, LARG, HOR + 2.0), Color("080b1c"))
	draw_rect(Rect2(0, HOR * 0.45, LARG, HOR * 0.55 + 2.0), Color("101838"))
	draw_rect(Rect2(0, HOR * 0.72, LARG, HOR * 0.28 + 2.0), Color("1b2548"))
	for e in _estrelas:
		var a := 0.45 + 0.4 * sin(_tempo * 2.0 + e.x * 0.7)
		draw_rect(Rect2(e.x, e.y, 1.6, 1.6), Color(0.85, 0.88, 1.0, a * e.z))
	draw_circle(Vector2(262, 40), 14.0, Color("d8d8ec"))
	draw_circle(Vector2(257, 36), 3.0, Color("b8b8d0"))
	draw_circle(Vector2(267, 45), 2.0, Color("b8b8d0"))
	# serra
	var serra := PackedVector2Array()
	for x in range(0, LARG + 1, 16):
		serra.append(Vector2(x, HOR - 10.0 - 8.0 * sin(x * 0.045 + 0.6) - 4.0 * sin(x * 0.11)))
	serra.append(Vector2(LARG, HOR + 2.0))
	serra.append(Vector2(0, HOR + 2.0))
	draw_colored_polygon(serra, Color("0e1428"))
	draw_rect(Rect2(0, HOR, LARG, ALT - HOR), Color("132119"))

	# pista em faixas, de longe para perto
	for i in BANDAS:
		var t0 := float(i) / BANDAS
		var t1 := float(i + 1) / BANDAS
		var z_far := Z_FAR * pow(Z_MIN / Z_FAR, t0)
		var z_near := Z_FAR * pow(Z_MIN / Z_FAR, t1)
		var s_far := dist + z_far
		var s_near := dist + z_near
		var y_far := HOR + CAM_H * K / z_far
		var y_near := HOR + CAM_H * K / z_near
		var c_far := w2 + (curva(s_far) - curva(dist)) * K / z_far
		var c_near := w2 + (curva(s_near) - curva(dist)) * K / z_near
		var w_far := ROAD_W * K / z_far
		var w_near := ROAD_W * K / z_near
		var faixa := int(floorf(s_far / 7.0))
		draw_rect(Rect2(0, y_far, LARG, y_near - y_far + 1.0), Color("16281e") if faixa % 2 == 0 else Color("12221a"))
		var asfalto := Color("23252c") if int(floorf(s_far / 5.0)) % 2 == 0 else Color("1d1f26")
		draw_colored_polygon(PackedVector2Array([
			Vector2(c_near - w_near, y_near), Vector2(c_near + w_near, y_near),
			Vector2(c_far + w_far, y_far), Vector2(c_far - w_far, y_far)]), asfalto)
		# faixas da borda (branco / vermelho)
		var be := 0.20
		var cor_borda := Color("e8e2d0") if int(floorf(s_far / 4.0)) % 2 == 0 else Color("c8403a")
		for lado: float in [-1.0, 1.0]:
			draw_colored_polygon(PackedVector2Array([
				Vector2(c_near + lado * w_near, y_near), Vector2(c_near + lado * (w_near - be * K / z_near), y_near),
				Vector2(c_far + lado * (w_far - be * K / z_far), y_far), Vector2(c_far + lado * w_far, y_far)]), cor_borda)
		# tracejado do meio
		if faixa % 2 == 0:
			var d := 0.09
			draw_colored_polygon(PackedVector2Array([
				Vector2(c_near - d * K / z_near, y_near), Vector2(c_near + d * K / z_near, y_near),
				Vector2(c_far + d * K / z_far, y_far), Vector2(c_far - d * K / z_far, y_far)]), Color(0.85, 0.82, 0.74, 0.75))

	# coisas sobre a pista, de longe para perto
	var fila: Array[Dictionary] = []
	# postes à direita
	var p0 := floorf(dist / 21.0) * 21.0
	for k in 5:
		var sp := p0 + k * 21.0
		var zp := sp - dist
		if zp > 2.0 and zp < Z_FAR:
			fila.append({"z": zp, "tipo": "poste"})
	# a casa laranja: uma por volta, mais perto da pista a cada volta
	var hs := floorf(dist / LAP) * LAP + LAP * 0.62
	if hs < dist + 1.0:
		hs += LAP
	var zh := hs - dist
	if zh > 2.2 and zh < Z_FAR:
		fila.append({"z": zh, "tipo": "casa", "s": hs})
	for o in obs:
		if o["batido"]:
			continue
		var zo: float = float(o["s"]) - dist
		if zo > 2.15 and zo < Z_FAR:
			fila.append({"z": zo, "tipo": "carro", "o": o})
	fila.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["z"]) > float(b["z"]))
	for f in fila:
		var z: float = float(f["z"])
		var esc := K / z
		var y := HOR + CAM_H * esc
		match f["tipo"]:
			"poste":
				var sp2: float = dist + z
				var xp := w2 + (curva(sp2) - curva(dist) + ROAD_W + 0.55) * esc
				draw_rect(Rect2(xp - 1.2 * esc * 0.5, y - 1.8 * esc, maxf(1.0, 0.12 * esc), maxf(2.0, 1.8 * esc)), Color("b8b4a8"))
				draw_rect(Rect2(xp - 2.0, y - 1.9 * esc, 4.0, 2.0), Color("e8d8a0"))
			"casa":
				var sh: float = float(f["s"])
				var lap := int(sh / LAP)
				var ox := maxf(3.4, 9.0 - 1.7 * lap)
				var xh := w2 + (curva(sh) - curva(dist) + ox) * esc
				_casa(xh, y, esc)
			"carro":
				var o: Dictionary = f["o"]
				var sc: float = float(o["s"])
				var xo := w2 + (curva(sc) - curva(dist) + float(o["ox"])) * esc
				_carro(xo, y, esc, CORES_CARRO[int(o["cor"])])

	# o carro do jogador
	if invuln <= 0.0 or calmo or fmod(_tempo, 0.16) < 0.10:
		_carro(w2 + px * K / Z_CAR, HOR + CAM_H * K / Z_CAR, K / Z_CAR * 0.62, Color("f2ead6"), true)


func _casa(x: float, y: float, esc: float) -> void:
	if esc < 0.10:
		return
	var w := 4.4 * esc
	var h := 3.2 * esc
	var x0 := x - w * 0.5
	draw_rect(Rect2(x0, y - h, w, h), Color("d8742a"))
	draw_rect(Rect2(x0, y - h, w * 0.18, h), Color("b85f20"))
	draw_colored_polygon(PackedVector2Array([Vector2(x0 - w * 0.14, y - h), Vector2(x, y - h - h * 0.55), Vector2(x0 + w * 1.14, y - h)]), Color("7d3514"))
	draw_rect(Rect2(x0 + w * 0.34, y - h * 0.6, w * 0.32, h * 0.6), Color("3a2414"))
	if w > 9.0:
		draw_rect(Rect2(x0 + w * 0.14, y - h * 0.84, w * 0.2, h * 0.24), Color("ffe9a8"))
		draw_rect(Rect2(x0 + w * 0.66, y - h * 0.84, w * 0.2, h * 0.24), Color("ffe9a8"))
	if w > 30.0:
		draw_rect(Rect2(x0 + w * 0.34, y - h * 0.97, w * 0.32, h * 0.28), Color("3a2414"))
		var tam := int(clampf(minf(w * 0.24, h * 0.22), 7.0, 16.0))
		draw_string(fonte, Vector2(x0 + w * 0.34, y - h * 0.74), "13", HORIZONTAL_ALIGNMENT_CENTER, w * 0.32, tam, Color("ffe9a8"))


func _carro(x: float, y: float, esc: float, cor: Color, jogador := false) -> void:
	if esc < 0.12:
		return
	var w := 1.8 * esc
	var h := 1.2 * esc
	if jogador:
		w = 1.5 * esc
		h = 1.15 * esc
	var x0 := x - w * 0.5
	draw_rect(Rect2(x0 - w * 0.06, y - maxf(1.5, h * 0.10), w * 1.12, maxf(2.0, h * 0.10)), Color(0, 0, 0, 0.4))
	draw_rect(Rect2(x0 - w * 0.05, y - h * 0.42, w * 0.16, h * 0.42), Color("0a0a0c"))
	draw_rect(Rect2(x0 + w * 0.89, y - h * 0.42, w * 0.16, h * 0.42), Color("0a0a0c"))
	draw_rect(Rect2(x0, y - h * 0.72, w, h * 0.72), cor)
	draw_rect(Rect2(x0 + w * 0.14, y - h, w * 0.72, h * 0.42), cor.darkened(0.18))
	draw_rect(Rect2(x0 + w * 0.22, y - h * 0.94, w * 0.56, h * 0.28), Color("141a26"))
	for l: float in [0.16, 0.84]:
		draw_rect(Rect2(x0 + w * l - w * 0.07, y - h * 0.36, w * 0.14, maxf(1.0, h * 0.12)), Color("ff5a3c"))
	for l: float in [0.26, 0.74]:
		draw_rect(Rect2(x0 + w * l - w * 0.06, y - h * 0.62, w * 0.12, maxf(1.0, h * 0.07)), Color("ff5a3c"))


func _hud() -> void:
	draw_rect(Rect2(0, 0, LARG, 25), Color(0, 0, 0, 0.55))
	draw_string(fonte, Vector2(8, 17), "%06d" % pontos, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("f2ead6"))
	draw_string(fonte, Vector2(0, 17), "REC %05d" % maxi(recorde, pontos), HORIZONTAL_ALIGNMENT_RIGHT, LARG - 8, 10, Color("8a9a92"))
	texto("VOLTA %d/%d" % [mini(volta + 1, VOLTAS), VOLTAS], 17, 11, Color("7d8fd6"))
	draw_rect(Rect2(0, 212, LARG, 28), Color(0, 0, 0, 0.55))
	draw_string(fonte, Vector2(8, 230), "%d km/h" % int(vel * 3.6), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("e0a13a"))
	texto("CASA 13 · %dm" % int(round(maxf(3.4, 9.0 - 1.7 * mini(volta, VOLTAS)))), 230, 10, Color("f2ead6"))
	for i in vidas:
		draw_rect(Rect2(LARG - 18 - i * 14, 222, 9, 5), Color("d8443a" if i == 0 else "c9c9d2"))
	if direcao.y > 0 and estado == JOGANDO:
		texto("FREANDO", 60, 11, Color("e0a13a"))


func _capa() -> void:
	draw_rect(Rect2(0, 30, LARG, 2), Color("7d8fd6"))
	# um pedaço de pista sob o carro
	draw_colored_polygon(PackedVector2Array([Vector2(96, 190), Vector2(224, 190), Vector2(186, 148), Vector2(134, 148)]), Color("23252c"))
	draw_line(Vector2(134, 148), Vector2(96, 190), Color("e8e2d0"), 2.0)
	draw_line(Vector2(186, 148), Vector2(224, 190), Color("e8e2d0"), 2.0)
	draw_line(Vector2(160, 150), Vector2(160, 172), Color("d8d2c0"), 2.0)
	texto("ROTA 13", 78, 40, Color("e0a13a"))
	texto("a estrada sempre volta à mesma casa", 100, 12, Color("8a9a92"))
	_carro(LARG * 0.5, 176, 34.0, Color("f2ead6"), true)
	texto("a casa laranja fica mais perto a cada volta", 204, 10, Color("f2ead6"))
	texto("REC %05d" % recorde, 218, 11, Color("e0a13a"))
	if fmod(_t, 1.0) < 0.62:
		texto("E  ACELERAR", 232, 13, Color("f2ead6"))
