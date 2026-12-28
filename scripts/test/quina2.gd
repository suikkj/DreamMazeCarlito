extends Node3D
## Banco de prova 2: o corpo da jogadora contra a quina e a face de um pilar de pedra (0,40 x 1,05) com a passagem à direita, andando e
## correndo. Mede pelo DESLOCAMENTO: travado = em meio segundo andou menos de um quarto do que o deslize pedia. Só entram os casos em que
## há para onde escorregar. Aqui aparece o defeito "com velocidade" (o motor só acusa o chão). O outro, em que ele conta a parede duas vezes e
## zera a velocidade, depende do lugar e tem teste próprio no Jardim: --robo=quina.
##   bash C:/dm-work/f02/g.sh 300 --headless scenes/test/quina2.tscn [-- --modo=puro --sorteados=5400]     puro = sem a correção: tem de travar

var modo := "conserto"
var sorteados := 5400
var cola := 0.35                                               # floor_snap_length da Fita 02 (o padrão é 0,1)
var detalhe := false
var _corpos: Array = []


func _ready() -> void:
	for x in OS.get_cmdline_user_args():
		if x.begins_with("--modo="):
			modo = x.get_slice("=", 1)
		detalhe = detalhe or x == "--detalhe"
		if x.begins_with("--cola="):
			cola = float(x.get_slice("=", 1))
		if x.begins_with("--sorteados="):
			sorteados = int(x.get_slice("=", 1))
	_caixa(Vector3(2400, 1, 2400), Vector3(0, -0.5, 0))
	var casos := []                                            # [velocidade, tipo, ângulo ou profundidade, lado do toque, giro do pilar, distância]
	for vel: float in [2.15, 4.05]:
		for a: float in [8.0, 15.0, 25.0, 35.0, 45.0, 60.0]:
			for l in range(-8, 27):
				casos.append([vel, "fixo", a, l * 0.02, float(casos.size() % 12) * 30.0 + 7.0 * float(casos.size() % 5), 1.1])
		for z: float in [0.2, 0.6, 1.2]:                       # mira: um ponto livre na passagem, a três profundidades
			for l in range(-8, 27):
				casos.append([vel, "mira", z, l * 0.02, float(casos.size() % 12) * 30.0 + 7.0 * float(casos.size() % 5), 1.1])
	var g := RandomNumberGenerator.new()
	g.seed = 4021
	for k in sorteados:
		casos.append([4.05 if k % 3 else 2.15, "sorte", g.randf_range(8.0, 75.0), g.randf_range(-0.16, 0.50), g.randf_range(0.0, 360.0), g.randf_range(0.9, 1.3)])
	for vao: float in [-0.001, -0.0005, 0.0, 0.0002, 0.0004, 0.0006, 0.0008, 0.001, 0.0015]:            # encostada na face, dentro da margem de 1 mm
		for y: float in [0.0, 0.0001, 0.0003, 0.0005, 0.0008, 0.001]:
			for a: float in [15.0, 35.0, 55.0]:
				for giro: float in [0.0, 30.0, 47.0, 120.0]:
					casos.append([4.05, "encostada", a, -0.10, giro, vao, y])
	for r: float in [0.32, 0.30]:                              # quina de duas paredes: dois cantos vivos a 15 cm um do outro; a jogadora e o Atendente
		for a: float in [-30.0, -20.0, -10.0, -5.0, 0.0, 5.0, 10.0, 20.0]:            # rumo: 0 = ao longo da parede que ela quer passar
			for l in range(0, 26):
				var x := -0.36 + l * 0.02
				var s := sin(deg_to_rad(a))
				var q := cos(deg_to_rad(a))
				if a == 0.0 and l >= 16 or absf(-x * q - 0.34 * s) < r * 0.03 or absf((-0.11 - x) * q - 0.45 * s) < r * 0.03:      # de frente para a face ou para um dos cantos: parar é o certo
					continue
				for giro: float in [0.0, 33.0]:
					casos.append([4.05 if r > 0.31 else 1.65, "canto", a, -0.36 + l * 0.02, giro, 1.0, r])
	for giro: float in [0.0, 33.0, 71.0]:                      # empurrar parede (de frente e quase) e canto fechado: o corpo tem de ficar quieto
		for a: float in [0.0, 0.3, 0.6, 1.0, 2.0, 3.0, 5.0, 8.0]:
			casos.append([4.05, "parede", a, 0.0, giro, 1.0])
		for aberto: float in [90.0, 120.0, 150.0]:
			for a: float in [-20.0, -10.0, -3.0, 0.0, 3.0, 10.0, 20.0]:
				casos.append([4.05, "fechado", a, aberto, giro, 1.0])
	var i := 0
	for c: Array in casos:
		var em := Vector3(-470.0 + (i % 80) * 12.0, 0, -470.0 + (i / 80) * 12.0)
		var b0 := Basis(Vector3.UP, deg_to_rad(c[4]))
		if c[1] == "canto":                                    # as paredes do Hotel: uma ao longo de x, outra ao longo de z, encontrando-se em (0, 0)
			_caixa(Vector3(4.0, 3.4, 0.22), em + b0 * Vector3(2.0, 1.7, 0)).basis = b0
			_caixa(Vector3(0.22, 3.4, 5.0), em + b0 * Vector3(0, 1.7, 2.5)).basis = b0
		elif c[1] == "parede":
			_caixa(Vector3(10.0, 3.0, 0.3), em + b0 * Vector3(0, 1.5, 0.15)).basis = b0
		elif c[1] == "fechado":                                 # duas paredes que se encontram à frente, com o ângulo pedido entre elas
			for s: float in [-1.0, 1.0]:
				var bw := b0 * Basis(Vector3.UP, s * deg_to_rad(90.0 - float(c[3]) * 0.5))
				_caixa(Vector3(6.0, 3.0, 0.3), em + bw * Vector3(s * 3.0, 1.5, 0.15)).basis = bw
		else:
			_caixa(Vector3(0.40, 2.30, 1.05), em + b0 * Vector3(0, 1.15, 0.525)).basis = b0      # a frente do pilar fica em z = 0
			_caixa(Vector3(3.0, 2.0, 0.83), em + b0 * Vector3(-1.6, 1.0, 0.525)).basis = b0        # a sebe, à esquerda
		var b := CharacterBody3D.new()
		b.collision_layer = 0
		b.collision_mask = 1
		b.wall_min_slide_angle = 0.0
		b.floor_snap_length = cola
		var f := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = c[6] if c[1] == "canto" else 0.32
		cap.height = 1.72
		f.shape = cap
		f.position.y = 0.86
		b.add_child(f)
		add_child(b)
		var toca: Vector3 = em + b0 * Vector3(c[3], 0.02, -0.33)
		var ponto: Vector3 = em + b0 * Vector3(0.62, 0.02, float(c[2]) if c[1] == "mira" else 1.0)
		var rumo := (b0 * Vector3(sin(deg_to_rad(c[2])), 0, cos(deg_to_rad(c[2])))).normalized()
		if c[1] == "mira":
			rumo = (b0 * Vector3(0.05, 0, 1.0)).normalized()
		b.global_position = toca - rumo * float(c[5])
		if c[1] == "encostada":
			b.global_position = em + b0 * Vector3(c[3], 0, -0.32 - float(c[5])) + Vector3(0, c[6], 0)
		if c[1] in ["parede", "fechado"]:
			b.global_position = em + b0 * Vector3(0, 0.02, -1.6)
		if c[1] == "canto":
			b.global_position = em + b0 * Vector3(c[3] - sin(deg_to_rad(c[2])) * 1.2, 0.02, -0.45 - cos(deg_to_rad(c[2])) * 1.2)
		_corpos.append({"b": b, "rumo": rumo, "c": c, "ponto": ponto, "p": [], "v": [], "eixo": b0, "em": em, "fim": -1})
		i += 1
	for q in 60 * 2:
		await get_tree().physics_frame
		for d: Dictionary in _corpos:
			var b: CharacterBody3D = d["b"]
			var r: Vector3 = d["rumo"]
			if d["c"][1] == "mira":
				var v: Vector3 = (d["ponto"] as Vector3) - b.global_position
				v.y = 0.0
				if v.length() < 0.3 and d["fim"] < 0:
					d["fim"] = q
				r = v.normalized()
			var h := Vector3(b.velocity.x, 0, b.velocity.z).move_toward(r * float(d["c"][0]), 14.0 / 60.0)
			b.velocity = Vector3(h.x, -0.2 if b.is_on_floor() else b.velocity.y - 14.0 / 60.0, h.z)
			var de := b.global_position
			b.move_and_slide()
			if modo != "puro":
				PlayerCharacter.solta_da_quina(b, de, h, 1.0 / 60.0)
			(d["p"] as Array).append(b.global_position)
			(d["v"] as Array).append(Vector2(b.velocity.x, b.velocity.z).length())
	var tremor := {}                                            # tipo -> [pior vaivém em mm no último meio segundo, caso]
	for d: Dictionary in _corpos:
		var c: Array = d["c"]
		if not c[1] in ["parede", "fechado"]:
			continue
		var ps: Array = d["p"]
		var vai := 0.0                                         # soma do caminho menos o deslocamento: quanto foi e voltou
		for k in range(ps.size() - 30, ps.size()):
			vai += (ps[k] as Vector3).distance_to(ps[k - 1])
		vai = (vai - (ps[-1] as Vector3).distance_to(ps[ps.size() - 31])) * 1000.0
		var qual: String = "canto de %.0f°" % c[3] if c[1] == "fechado" else "parede plana"
		if not tremor.has(qual) or vai > tremor[qual][0]:
			tremor[qual] = [vai, "rumo %.1f, %s, giro %.0f" % [c[2], "ângulo %.0f" % c[3] if c[1] == "fechado" else "plana", c[4]]]
	for q: String in tremor:
		print("[QUINA2] %s | tremor empurrando %s: vaivém de %.1f mm em meio segundo no pior caso (%s)" % [modo, q, tremor[q][0], tremor[q][1]])
	var soma := {}
	_corpos = _corpos.filter(func(d: Dictionary) -> bool: return not d["c"][1] in ["parede", "fechado"])
	for d: Dictionary in _corpos:
		var c: Array = d["c"]
		var ch := "%.2f m/s %s" % [c[0], c[1]]
		if not soma.has(ch):
			soma[ch] = [0, 0, 0, 0, 0.0]                      # travou, total, com velocidade, zerada, pior
		var ps: Array = d["p"]
		var inv := (d["eixo"] as Basis).inverse()
		var esperado := float(c[0]) * 0.5 * (0.35 if c[1] == "mira" else sin(deg_to_rad(c[2])))
		var pior := 0
		var ultima := 0.0
		var ate: int = ps.size() if d["fim"] < 0 else d["fim"]
		for k in range(35 if c[1] == "encostada" else 45, ate):
			var loc: Vector3 = inv * ((ps[k] as Vector3) - (d["em"] as Vector3))
			if loc.z > (0.6 if c[1] == "canto" else 0.2):                             # já passou da quina
				break
			if (ps[k] as Vector3).distance_to(ps[k - 30]) < (0.03 if c[1] == "canto" else esperado * 0.25):
				pior += 1
				ultima = float(d["v"][k])
		soma[ch][1] += 1
		if pior > 0:
			soma[ch][0] += 1
			soma[ch][2 if ultima > float(c[0]) * 0.5 else 3] += 1
			soma[ch][4] = maxf(soma[ch][4], (pior + 30) / 60.0)
			if c[1] == "canto" and detalhe:
				print("[QUINA2]    canto r=%.2f rumo=%.0f lado=%.2f giro=%.0f" % [c[6], c[2], c[3], c[4]])
	var tudo := 0
	for ch: String in soma:
		tudo += int(soma[ch][0])
		print("[QUINA2] %s | %s: travou %d de %d (%d com velocidade, %d zerada), pior %.2f s" % [modo, ch, soma[ch][0], soma[ch][1], soma[ch][2], soma[ch][3], soma[ch][4]])
	print("[QUINA2] FIM %s: %d travados de %d" % [modo, tudo, _corpos.size()])
	get_tree().quit()


func _caixa(tam: Vector3, em: Vector3) -> StaticBody3D:
	var s := StaticBody3D.new()
	var f := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = tam
	f.shape = b
	s.add_child(f)
	s.position = em
	add_child(s)
	return s
