class_name Fita02QuebraCeu
extends Fita02Minijogo
## QUEBRA-CÉU — bola e raquete contra tijolos de céu pintado. Cinco telas de tijolos
## azuis, três bônus que caem dos tijolos quebrados e, no fim, o céu se rasga:
## atrás dele aparece um campo de grama com algo preto no meio.

const LARG := 240
const ALT := 320
const PASTA := "res://assets/fita02/jogos/"
const RAQ_Y := 298.0
const RAQ_VEL := 190.0
const BOLA_R := 3.5
const TELAS := 5
const TOTAL_TIJOLOS := 40
const BONUS_LIMITE: Array[int] = [6, 16, 30]
const BONUS_TIPOS: Array[String] = ["vida", "larga", "lenta"]
const TELAS_CEU: Array[int] = [0, 1, 2, 3, 2]
const CORES_TIJOLO: Array[Color] = [Color("bfe4fb"), Color("93cdf2"), Color("69b0e8"), Color("458fda"), Color("2b6cc0")]

var luz_tela := Color("8fc4e6")
var tela_idx := 0
var vidas := 3
var bola := {"x": 120.0, "y": 294.0, "vx": 0.0, "vy": 0.0, "presa": true}
var raquete_x := 120.0
var raquete_w := 42.0
var vel_bola := 148.0
var tijolos: Array[Dictionary] = []
var bonus: Array[Dictionary] = []
var revelado := false
var bonus_dados := 0
var bonus_pegos := 0
var _quebrados := 0
var _tempo := 0.0
var _ceus: Array[Texture2D] = []


func _init() -> void:
	tela = Vector2i(LARG, ALT)
	for i in 4:
		var c := PASTA + "inv_ceu_%d.png" % (i + 1)
		if ResourceLoader.exists(c):
			_ceus.append(load(c))


func iniciar() -> void:
	super()
	vidas = 3
	raquete_x = LARG * 0.5
	raquete_w = 42.0
	vel_bola = 148.0
	revelado = false
	bonus_dados = 0
	bonus_pegos = 0
	_quebrados = 0
	_tempo = 0.0
	bonus.clear()
	_montar_tela(0)


func _montar_tela(i: int) -> void:
	tela_idx = clampi(i, 0, TELAS - 1)
	tijolos.clear()
	for r in 5:
		for c in 8:
			var duro := (tela_idx >= 2 and (c + r + tela_idx) % 5 == 0) or (tela_idx == 4 and (c + r) % 3 == 0)
			var hp := 2 if duro else 1
			tijolos.append({"x": 9.0 + c * 28.0, "y": 48.0 + r * 12.0, "r": r, "hp": hp, "max": hp})
	_soltar()


func _soltar() -> void:
	bola["presa"] = true
	bola["x"] = raquete_x
	bola["y"] = RAQ_Y - 8.0
	bola["vx"] = 0.0
	bola["vy"] = 0.0


func acionar() -> void:
	if estado != JOGANDO or not bola["presa"]:
		return
	var vel := vel_bola
	var lado := 1.0 if (int(_tempo * 10.0) % 2 == 0) else -1.0
	var vx := vel * 0.52 * lado
	var vy := -sqrt(maxf(1.0, vel * vel - vx * vx))
	bola["vx"] = vx
	bola["vy"] = vy
	bola["presa"] = false
	som.emit("qce_bate")


func passo(delta: float) -> void:
	while delta > 0.0 and estado == JOGANDO:
		_passo(minf(delta, 1.0 / 120.0))
		delta -= 1.0 / 120.0


func _passo(dt: float) -> void:
	_tempo += dt
	if direcao.x != 0:
		raquete_x = clampf(raquete_x + float(direcao.x) * RAQ_VEL * dt, raquete_w * 0.5, LARG - raquete_w * 0.5)
	# bônus caindo
	if not bonus.is_empty():
		var fb: Array[Dictionary] = []
		for b in bonus:
			b["y"] = float(b["y"]) + 72.0 * dt
			if float(b["y"]) >= RAQ_Y - 4.0 and absf(float(b["x"]) - raquete_x) <= raquete_w * 0.5 + 7.0:
				_pegar_bonus(str(b["tipo"]))
				continue
			if float(b["y"]) < ALT + 10.0:
				fb.append(b)
		bonus = fb
	if bola["presa"]:
		bola["x"] = raquete_x
		bola["y"] = RAQ_Y - 8.0
		return
	var x := float(bola["x"])
	var y := float(bola["y"])
	var vx := float(bola["vx"])
	var vy := float(bola["vy"])
	x += vx * dt
	y += vy * dt
	var r := BOLA_R
	if x - r < 2.0:
		x = 2.0 + r
		vx = absf(vx)
		som.emit("qce_bate")
	elif x + r > LARG - 2.0:
		x = LARG - 2.0 - r
		vx = -absf(vx)
		som.emit("qce_bate")
	if y - r < 28.0:
		y = 28.0 + r
		vy = absf(vy)
		som.emit("qce_bate")
	if vy > 0.0 and y + r >= RAQ_Y and y - r <= RAQ_Y + 8.0 and absf(x - raquete_x) <= raquete_w * 0.5 + r:
		var d := clampf((x - raquete_x) / (raquete_w * 0.5), -1.0, 1.0)
		var sp := sqrt(vx * vx + vy * vy)
		var ang := d * 1.05
		vx = sp * sin(ang)
		vy = -sp * cos(ang)
		y = RAQ_Y - r
		som.emit("qce_bate")
	for t in tijolos:
		var bx := float(t["x"])
		var by := float(t["y"])
		if x + r < bx or x - r > bx + 26.0 or y + r < by or y - r > by + 10.0:
			continue
		var penx := minf(x + r - bx, bx + 26.0 - (x - r))
		var peny := minf(y + r - by, by + 10.0 - (y - r))
		if penx < peny:
			vx = -vx
			x += penx if x < bx + 13.0 else -penx
		else:
			vy = -vy
			y += peny if y < by + 5.0 else -peny
		t["hp"] = int(t["hp"]) - 1
		if int(t["hp"]) <= 0:
			t["morta"] = true
			_quebrados += 1
			pontos += 10
			_talvez_bonus(bx + 13.0, by + 5.0)
			som.emit("qce_tijolo")
		else:
			som.emit("qce_racha")
		break
	var vivos: Array[Dictionary] = []
	for t in tijolos:
		if not t.get("morta", false):
			vivos.append(t)
	tijolos = vivos
	if y - r > ALT + 16.0:
		vidas -= 1
		som.emit("qce_fora")
		if vidas <= 0:
			_perder()
			return
		_soltar()
		return
	bola["x"] = x
	bola["y"] = y
	bola["vx"] = vx
	bola["vy"] = vy
	if tijolos.is_empty():
		if tela_idx >= TELAS - 1:
			revelado = true
			pontos += 300
			som.emit("qce_abre")
			bater_meta()
			terminar(true)
		else:
			pontos += 150
			som.emit("qce_fase")
			bonus.clear()
			_montar_tela(tela_idx + 1)


func _talvez_bonus(x: float, y: float) -> void:
	if bonus_dados >= 3:
		return
	if _quebrados >= BONUS_LIMITE[bonus_dados]:
		bonus.append({"x": x, "y": y, "tipo": BONUS_TIPOS[bonus_dados]})
		bonus_dados += 1


func _pegar_bonus(tipo: String) -> void:
	bonus_pegos += 1
	pontos += 50
	match tipo:
		"vida":
			vidas = mini(vidas + 1, 4)
		"larga":
			raquete_w = minf(62.0, raquete_w + 12.0)
		"lenta":
			vel_bola = maxf(120.0, vel_bola * 0.88)
			if not bola["presa"]:
				bola["vx"] = float(bola["vx"]) * 0.88
				bola["vy"] = float(bola["vy"]) * 0.88
	som.emit("qce_bonus")


func _perder() -> void:
	terminar(false)
	if derrotas >= 3:
		bater_meta()


func robo_joga(segundos: float = 900.0) -> bool:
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
	if bola["presa"]:
		acionar()
		return
	var bx := float(bola["x"])
	var alvo := bx
	if float(bola["vy"]) > 0.0 and not tijolos.is_empty():
		# mira no tijolo mais próximo e rebate deslocado para o lado dele
		var tx := bx
		var melhor := 1e12
		for t in tijolos:
			var cx := float(t["x"]) + 13.0
			var d := absf(cx - bx) + absf(float(t["y"]) - 70.0) * 0.3
			if d < melhor:
				melhor = d
				tx = cx
		var dx := tx - bx
		if absf(dx) > 8.0:
			alvo = bx - signf(dx) * 11.0
	alvo = clampf(alvo, raquete_w * 0.5, LARG - raquete_w * 0.5)
	var erro := alvo - raquete_x
	if erro > 2.5:
		direcao = Vector2i.RIGHT
	elif erro < -2.5:
		direcao = Vector2i.LEFT


# ---------------------------------------------------------------- desenho
func _ceu() -> void:
	var tex: Texture2D = null
	if not _ceus.is_empty():
		tex = _ceus[posmod(TELAS_CEU[clampi(tela_idx, 0, TELAS - 1)], _ceus.size())]
	if tex != null and not (estado == FIM and ganhou and revelado):
		draw_texture_rect(tex, Rect2(0, 0, LARG, ALT), false)
		return
	draw_rect(Rect2(0, 0, LARG, ALT), Color("0b0d20"))
	draw_rect(Rect2(0, ALT * 0.5, LARG, ALT * 0.5), Color("16213c"))


func _draw() -> void:
	if estado == FIM and ganhou and revelado:
		_campo()
		draw_rect(Rect2(18, 232, LARG - 36, 76), Color(0, 0, 0, 0.72))
		texto("O CÉU ABRIU", 260, 18, Color("f2ead6"))
		texto("%05d pontos" % pontos, 281, 12, Color("e0a13a"))
		texto("E  JOGAR DE NOVO", 298, 10, Color("f2ead6"))
		return
	_ceu()
	if estado == TITULO:
		_capa()
		return
	for t in tijolos:
		var bx := float(t["x"])
		var by := float(t["y"])
		var cor := CORES_TIJOLO[clampi(int(t["r"]), 0, CORES_TIJOLO.size() - 1)]
		draw_rect(Rect2(bx, by, 26.0, 10.0), cor)
		draw_rect(Rect2(bx, by, 26.0, 2.0), cor.lightened(0.4))
		draw_rect(Rect2(bx, by + 8.0, 26.0, 2.0), cor.darkened(0.35))
		if int(t["hp"]) >= 2:
			draw_rect(Rect2(bx, by, 26.0, 10.0), Color(1, 1, 1, 0.7), false, 1.0)
		elif int(t["hp"]) < int(t["max"]):
			draw_line(Vector2(bx + 9.0, by + 2.0), Vector2(bx + 13.0, by + 7.0), Color("173a66"), 1.2)
			draw_line(Vector2(bx + 13.0, by + 7.0), Vector2(bx + 18.0, by + 4.0), Color("173a66"), 1.2)
		# pinceladas do céu pintado
		draw_rect(Rect2(bx + 4.0, by + 4.0, 5.0, 1.0), Color(1, 1, 1, 0.25))
		draw_rect(Rect2(bx + 17.0, by + 6.0, 4.0, 1.0), Color(1, 1, 1, 0.18))
	for b in bonus:
		var c := Color("e2483c") if str(b["tipo"]) == "vida" else (Color("57c2a2") if str(b["tipo"]) == "larga" else Color("8fce4a"))
		draw_rect(Rect2(float(b["x"]) - 8.0, float(b["y"]) - 3.5, 16.0, 7.0), c)
		draw_rect(Rect2(float(b["x"]) - 2.0, float(b["y"]) - 3.5, 4.0, 7.0), Color("f2ead6"))
	draw_rect(Rect2(raquete_x - raquete_w * 0.5, RAQ_Y, raquete_w, 7.0), Color("e8dcc0"))
	draw_rect(Rect2(raquete_x - raquete_w * 0.5, RAQ_Y, raquete_w, 2.0), Color("fff8e8"))
	draw_rect(Rect2(raquete_x - raquete_w * 0.5, RAQ_Y + 5.0, raquete_w, 2.0), Color("b8a888"))
	if not bola["presa"] or estado == JOGANDO:
		draw_circle(Vector2(float(bola["x"]), float(bola["y"])), BOLA_R, Color("fff4b8"))
		draw_circle(Vector2(float(bola["x"]) - 1.0, float(bola["y"]) - 1.0), 1.6, Color("ffffff"))
	if estado == JOGANDO and bola["presa"]:
		texto("E  LANÇAR", 286, 11, Color("f2ead6"))
	_hud()
	if estado == FIM:
		draw_rect(Rect2(16, 104, LARG - 32, 92), Color(0, 0, 0, 0.86))
		texto("PINTURA ESCURA", 132, 17, Color("f2ead6"))
		texto("%05d pontos" % pontos, 156, 12, Color("e0a13a"))
		texto("E  JOGAR DE NOVO", 178, 11, Color("8a9a92"))


func _hud() -> void:
	draw_rect(Rect2(0, 0, LARG, 26), Color(0, 0, 0, 0.5))
	draw_string(fonte, Vector2(6, 15), "%06d" % pontos, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("f2ead6"))
	texto("TELA %d/%d" % [tela_idx + 1, TELAS], 15, 10, Color("bfe4fb"))
	draw_string(fonte, Vector2(0, 15), "REC %05d" % maxi(recorde, pontos), HORIZONTAL_ALIGNMENT_RIGHT, LARG - 6, 9, Color("8a9a92"))
	for i in vidas:
		draw_circle(Vector2(10.0 + i * 10.0, 21.5), 3.0, Color("e2483c"))


func _campo() -> void:
	draw_rect(Rect2(0, 0, LARG, 140), Color("8fc4e6"))
	draw_rect(Rect2(0, 0, LARG, 46), Color("6fb0d8"))
	for i in 5:
		draw_circle(Vector2(26.0 + i * 47.0, 42.0 + (i % 2) * 18.0), 15.0, Color("eaf6fc"))
		draw_circle(Vector2(42.0 + i * 47.0, 46.0 + (i % 2) * 18.0), 11.0, Color("eaf6fc"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 132), Vector2(0, 96), Vector2(46, 78), Vector2(96, 102), Vector2(150, 74), Vector2(196, 98), Vector2(240, 84), Vector2(240, 132)]), Color("6da85a"))
	for i in 9:
		var y := 112.0 + i * 24.0
		draw_rect(Rect2(0, y, LARG, 24.0), Color("4f8f3e") if i % 2 == 0 else Color("5a9c46"))
	for i in 30:
		var gx := fmod(i * 37.0, LARG)
		var gy := 130.0 + fmod(i * 53.0, 180.0)
		draw_line(Vector2(gx, gy), Vector2(gx - 2.0, gy - 5.0), Color("3f7a32"), 1.0)
		draw_line(Vector2(gx, gy), Vector2(gx + 2.0, gy - 4.0), Color("3f7a32"), 1.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(120, 138), Vector2(131, 152), Vector2(137, 180), Vector2(134, 220),
		Vector2(126, 250), Vector2(120, 262), Vector2(114, 250), Vector2(106, 220),
		Vector2(103, 180), Vector2(109, 152)]), Color("0b0b0e"))
	draw_line(Vector2(120, 142), Vector2(120, 258), Color("20202a"), 2.0)
	draw_line(Vector2(112, 170), Vector2(128, 196), Color("20202a"), 1.5)
	draw_line(Vector2(128, 170), Vector2(112, 196), Color("20202a"), 1.5)


func _capa() -> void:
	for i in 8:
		var cor := CORES_TIJOLO[(i + 1) % CORES_TIJOLO.size()]
		draw_rect(Rect2(9.0 + i * 28.0, 142.0, 26.0, 10.0), cor)
		draw_rect(Rect2(9.0 + i * 28.0, 142.0, 26.0, 2.0), cor.lightened(0.4))
	texto("QUEBRA-CÉU", 84, 30, Color("bfe4fb"))
	texto("tijolos de céu pintado", 106, 12, Color("8a9a92"))
	texto("bola e raquete · 5 telas · 3 bônus", 180, 10, Color("8a9a92"))
	texto("REC %05d" % recorde, 204, 12, Color("f2ead6"))
	if fmod(_t, 1.0) < 0.62:
		texto("E  COMEÇAR", 228, 13, Color("f2ead6"))
