extends Node3D
## Banco de prova: o corpo da jogadora empurrado em diagonal contra uma quina viva. Conta em quantas aproximações ele trava.
##   bash C:/dm-work/f02/g.sh 200 --headless scenes/test/quina.tscn
## Cada raia tem o seu próprio pedaço de parede; os corpos não se enxergam.

const ANGULOS := [15.0, 25.0, 35.0, 48.0, 60.0, 72.0]
const LADOS := [-0.36, -0.30, -0.22, -0.14, -0.06, 0.02, 0.10, 0.18, 0.26, 0.33]
var _corpos: Array = []


func _ready() -> void:
	var chao := _caixa(Vector3(400, 1, 400), Vector3(0, -0.5, 0))
	chao.name = "Chao"
	var casos := []
	for m: float in [0.2618, 0.0]:                                            # wall_min_slide_angle (15° é o padrão do motor)
		for esp: String in ["reta", "inclinada", "prisma", "rampa", "rampa prisma"]:
			for a: float in ANGULOS:
				for l: float in LADOS:
					casos.append([m, esp, a, l])
	var i := 0
	for c: Array in casos:
		var em := Vector3(-150.0 + (i % 40) * 7.5, 0, -150.0 + (i / 40) * 15.0)
		var yaw := deg_to_rad(float(i % 4) * 90.0)                            # o mesmo empurrão nas quatro direções
		_parede(str(c[1]), em, yaw)
		var b := CharacterBody3D.new()
		b.collision_layer = 0
		b.collision_mask = 1
		b.wall_min_slide_angle = c[0]
		var f := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.32
		cap.height = 1.72
		f.shape = cap
		f.position.y = 0.86
		b.add_child(f)
		add_child(b)
		var rumo := Vector3(sin(deg_to_rad(c[2])), 0, cos(deg_to_rad(c[2]))).rotated(Vector3.UP, yaw)     # ângulo entre o passo e a normal da ponta
		b.global_position = em + Vector3(c[3], 0.02, -0.33).rotated(Vector3.UP, yaw) - rumo * 0.8
		_corpos.append([b, rumo, c, b.global_position])
		i += 1
	for q in 60 * 4:
		await get_tree().physics_frame
		for c: Array in _corpos:
			var b := c[0] as CharacterBody3D
			var h := Vector3(b.velocity.x, 0, b.velocity.z).move_toward((c[1] as Vector3) * 2.15, 14.0 / 60.0)
			b.velocity = Vector3(h.x, -0.2 if b.is_on_floor() else b.velocity.y - 14.0 / 60.0, h.z)
			b.move_and_slide()
			if q == 60 * 3:
				c.append(b.global_position)
	var soma := {}
	for c: Array in _corpos:
		var ch := "deslize mínimo %.2f  %s" % [c[2][0], c[2][1]]
		if not soma.has(ch):
			soma[ch] = [0, 0, {}, 0]
		soma[ch][1] += 1
		if (c[0] as CharacterBody3D).global_position.distance_to(c[4]) < 0.10:       # um segundo inteiro sem sair do lugar
			soma[ch][0] += 1
			var bb := c[0] as CharacterBody3D
			if Vector2(bb.velocity.x, bb.velocity.z).length() > 0.3:              # o caso feio: a velocidade desliza e o corpo não sai do lugar
				soma[ch][3] += 1
	for ch: String in soma:
		print("[QUINA] %s: travou %d de %d (%d com velocidade)  por ângulo %s" % [ch, soma[ch][0], soma[ch][1], soma[ch][3], soma[ch][2]])
	get_tree().quit()


## Ponta da parede em z = 0, comprida para +z. Inclinada = o corrimão de um lance de 14,4°.
func _parede(tipo: String, em: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var inc := deg_to_rad(14.4)
	match tipo:
		"reta":
			_caixa(Vector3(0.12, 1.15, 4.0), em + b * Vector3(0, 0.6, 2.0)).basis = b
		"prisma":
			var pts := PackedVector3Array()
			for z: float in [0.0, 7.2]:
				for x: float in [-0.06, 0.06]:
					for y: float in [0.0, 1.15]:
						pts.append(Vector3(x, y + z * tan(inc), z))
			var s := StaticBody3D.new()
			var f := CollisionShape3D.new()
			var cv := ConvexPolygonShape3D.new()
			cv.points = pts
			f.shape = cv
			s.add_child(f)
			s.transform = Transform3D(b, em)
			add_child(s)
		"rampa", "rampa prisma":                                              # a lateral do pé de um lance: rampa de 2,5 m à direita da aproximação
			var larg := 2.5
			if tipo == "rampa":
				var ra := _caixa(Vector3(larg, 0.3, 7.55), em + b * (Vector3(larg * 0.5 - 0.06, 0.925, 3.6) - Basis(Vector3.RIGHT, -inc).y * 0.15))
				ra.basis = b * Basis(Vector3.RIGHT, -inc)
			else:
				var pts := PackedVector3Array()
				for z: float in [-0.06, 7.26]:
					for x: float in [-0.06, larg - 0.06]:
						for y: float in [-0.31, 0.0]:
							pts.append(Vector3(x, y + z * tan(inc), z))
				var s := StaticBody3D.new()
				var f := CollisionShape3D.new()
				var cv := ConvexPolygonShape3D.new()
				cv.points = pts
				f.shape = cv
				s.add_child(f)
				s.transform = Transform3D(b, em)
				add_child(s)
		_:
			var s := _caixa(Vector3(0.12, 1.15, 7.37), em + b * Vector3(0, 1.49, 3.71))
			s.basis = b * Basis(Vector3.RIGHT, -inc)
			if tipo.ends_with("chao"):                                    # a rampa do lance encostada no corrimão
				var ra := _caixa(Vector3(2.5, 0.3, 7.55), em + b * Vector3(1.22, 0.78, 3.76))
				ra.basis = b * Basis(Vector3.RIGHT, -inc)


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
