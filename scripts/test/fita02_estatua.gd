extends Node
## Os manequins do shopping cumprem a regra? Só andam quando ninguém olha, param no instante em que ela vira, pegam quem fica de
## costas, e a foto segura quem saiu nela. A conferência de "ninguém viu mexer" não usa a conta do jogo: projeta todos os ossos.
##   bash g.sh 400 --headless scenes/fita02.tscn -- --estatua [--semente=3]

const Y := 12.07

var main: Node
var args: Dictionary
var a: Node
var _ok_n := 0
var _falhas := 0
var _capturas := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	seed(int(args.get("semente", 3)))
	_rodar.call_deferred()


func _ok(nome: String, passou: bool, extra := "") -> void:
	if passou:
		_ok_n += 1
	else:
		_falhas += 1
	print("[ESTATUA] %s %s %s" % ["PASS" if passou else "FAIL", nome, extra])


func _fis(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _seg(s: float) -> void:
	await _fis(int(s * 60.0))


func _vira(yaw: float, pitch := 0.0) -> void:
	var j: PlayerCharacter = main.player
	j.rotation.y = yaw
	j.set("_target_yaw", yaw)
	j.set_pitch(pitch)


## Vira a câmera de frente para o ponto (ou de costas).
func _olha(p: Vector3, costas := false) -> void:
	var v: Vector3 = p - main.player.global_position
	_vira(atan2(-v.x, -v.z) + (PI if costas else 0.0))


func _poe(onde: Vector3, e: Fita02Estatua, dele: Vector3, modo := "caca") -> void:
	main.player.teleport(onde, 0.0)
	for o: Fita02Estatua in a._est + a._est_loja:
		if o != e:
			o.guardar()
	e.por(dele, atan2(onde.x - dele.x, onde.z - dele.z), "parado", modo)
	_olha(dele)
	await _fis(3)


func _rodar() -> void:
	await get_tree().process_frame
	Engine.time_scale = 4.0
	Engine.physics_ticks_per_second = 240
	Engine.max_physics_steps_per_frame = 32
	main.save.d["_sem_disco"] = true
	main.pressa = true
	main.dar_tudo_antes_de("f")
	for k: String in ["energia", "solvente", "f10_cracha", "folha", "cracha", "aviso", "placa_nome", "est_regra", "est_foto", "est_vitrine"]:
		main.save.d["marcas"][k] = true
	main.sem_ameacas = false
	await main.trocar_andar("f", "")
	a = main.andar
	for i in 3000:
		if a.nav_pronta():
			break
		await get_tree().physics_frame
	await _seg(1.0)
	_ok("os cinco da galeria e os três de terno existem", a._est.size() == 5 and a._est_loja.size() == 3)
	_ok("com a plaquinha na mão, os cinco estão soltos", a._est.all(func(e: Fita02Estatua) -> bool: return e.modo == "caca" and e.visible))
	var e: Fita02Estatua = a._est[1]

	# ---- olhar segura
	await _poe(Vector3(-38, Y, -14.0), e, Vector3(-38, Y, -7.0))
	var p0 := e.global_position
	await _seg(20.0)
	_ok("vinte segundos sendo olhado: não sai do lugar", e.global_position.distance_to(p0) < 0.0005 and int(main.save.d["capturas"]) == 0, "%.4f m" % e.global_position.distance_to(p0))

	# ---- de costas, vem e pega
	_olha(e.global_position, true)
	var t := 0.0
	var n0 := int(main.save.d["capturas"])
	while int(main.save.d["capturas"]) == n0 and t < 30.0:
		await get_tree().physics_frame
		t += 1.0 / 60.0
	_ok("de costas e parada: ele atravessa sete metros e pega", int(main.save.d["capturas"]) == n0 + 1 and t > 1.6 and t < 6.0, "%.1f s" % t)
	while main.capturando:
		await get_tree().physics_frame
	await _seg(0.5)
	var perto := INF
	for o: Fita02Estatua in a._est:
		perto = minf(perto, o.distancia())
	_ok("volta pela vitrine, com ninguém em cima dela", main.player.global_position.distance_to(Vector3(-38.07, Y, 2.2)) < 1.0 and perto > 8.0, "em %s, o mais perto a %.1f m" % [main.player.global_position.snappedf(0.1), perto])

	# ---- quem volta tem tempo de entender onde está, mesmo sem fazer nada (o meio segundo de espera acima já conta)
	n0 = int(main.save.d["capturas"])
	t = 0.5
	while int(main.save.d["capturas"]) == n0 and t < 30.0:
		await get_tree().physics_frame
		t += 1.0 / 60.0
	_ok("quem volta e fica parada olhando para a frente tem pelo menos quatro segundos", t >= 4.0, "%.1f s" % t)
	while main.capturando:
		await get_tree().physics_frame

	# ---- virar a tempo salva
	await _poe(Vector3(-38, Y, -14.0), e, Vector3(-38, Y, -7.0))
	_olha(e.global_position, true)
	n0 = int(main.save.d["capturas"])
	while e.distancia() > 1.6 and int(main.save.d["capturas"]) == n0:
		await get_tree().physics_frame
	_olha(e.global_position)
	await _fis(2)
	p0 = e.global_position
	await _seg(6.0)
	_ok("vira com ele a um passo: ele trava, com a mão no ar", e.global_position.distance_to(p0) < 0.0005 and int(main.save.d["capturas"]) == n0 and str(e.get("_pose")) in ["alcanca_1", "alcanca_2", "gola", "rosto"], "%s a %.2f m" % [e.get("_pose"), e.distancia()])

	# ---- andando dá para ir embora
	await _poe(Vector3(-38, Y, -16.0), e, Vector3(-38, Y, -14.6))
	_vira(PI)                                                   # para o sul, com ele atrás... e ela anda para longe
	await _poe(Vector3(-38, Y, -12.0), e, Vector3(-38, Y, -13.3))
	_vira(PI)
	n0 = int(main.save.d["capturas"])
	Input.action_press("move_forward")
	await _seg(5.0)
	Input.action_release("move_forward")
	_ok("com ele a 1,3 m nas costas, andar sem parar basta", int(main.save.d["capturas"]) == n0, "acabou a %.2f m" % e.distancia())

	# ---- a foto segura
	await _poe(Vector3(-38, Y, -14.0), e, Vector3(-38, Y, -9.0))
	main.save.d["poses"] = 20
	main.foto.tirar()
	while main.foto.ocupada:
		await get_tree().process_frame
	_olha(e.global_position, true)
	p0 = e.global_position
	await _seg(8.0)
	var andou := e.global_position.distance_to(p0)
	await _seg(1.6)
	_ok("quem sai na foto fica na foto oito segundos, e depois volta a andar", andou < 0.0005 and e.global_position.distance_to(p0) > 0.3, "%.3f m, depois %.2f m" % [andou, e.global_position.distance_to(p0)])

	# ---- parede tampa, vão de porta não
	await _poe(Vector3(-46.0, Y, -5.5), e, Vector3(-38, Y, 3.5))
	_olha(e.global_position)
	p0 = e.global_position
	await _seg(1.5)
	_ok("atrás da parede do RH ele não está sendo visto", e.global_position.distance_to(p0) > 0.5 or not e.visto(), "andou %.2f m" % e.global_position.distance_to(p0))
	await _poe(Vector3(-46.0, Y, -5.5), e, Vector3(-37.4, Y, -5.5))
	p0 = e.global_position
	await _seg(2.0)
	_ok("pelo vão da porta, está", e.global_position.distance_to(p0) < 0.0005)

	# ---- não tranca passagem: entre a escada rolante e a parede cabe um corpo só
	await _poe(Vector3(-39.5, Y, 17.6), e, Vector3(-39.4, Y, 14.9), "segue")
	n0 = int(main.save.d["capturas"])
	Input.action_press("move_forward")
	t = 0.0
	while main.player.global_position.z > 12.4 and t < 14.0:
		_vira(0.0)
		await get_tree().physics_frame
		t += 1.0 / 60.0
	Input.action_release("move_forward")
	_ok("na passagem estreita ela empurra o manequim e passa, olhando para ele", main.player.global_position.z <= 12.4 and int(main.save.d["capturas"]) == n0, "%.1f s, ela em z=%.1f" % [t, main.player.global_position.z])

	# ---- cada um no seu lugar
	await _poe(Vector3(37.0, Y, -16.0), e, Vector3(29.6, Y, -16.0))
	_olha(e.global_position, true)
	var x := -INF
	for i in 60 * 8:
		await get_tree().physics_frame
		x = maxf(x, e.global_position.x)
	_ok("os da galeria não entram na última loja", x < 32.0, "x máximo %.2f" % x)

	# ---- ninguém vê ninguém se mexer: câmera ao acaso, cinco em volta, todos os ossos projetados
	await _acaso()

	# ---- depois de tudo, na grade
	main.marcar("f13_parou")
	await _seg(0.5)
	_ok("com o Rasurado em paz, os cinco vão para a grade e não andam mais", a._est.all(func(o: Fita02Estatua) -> bool: return o.modo == "fim" and str(o.get("_pose")) == "grade" and absf(o.global_position.x + 36.62) < 0.1))
	print("[ESTATUA] FIM ok=%d falhas=%d" % [_ok_n, _falhas])
	get_tree().quit(1 if _falhas > 0 else 0)


## Vista de verdade: algum osso cai dentro da tela e nenhum corpo opaco tampa.
func _na_tela(o: Fita02Estatua) -> bool:
	var cam := get_viewport().get_camera_3d()
	var es: Skeleton3D = o.get("_esq")
	var r := get_viewport().get_visible_rect()
	var esp := cam.get_world_3d().direct_space_state
	for b in es.get_bone_count():
		var p := es.global_transform * es.get_bone_global_pose(b).origin
		if cam.is_position_behind(p) or not r.has_point(cam.unproject_position(p)):
			continue
		if esp.intersect_ray(PhysicsRayQueryParameters3D.create(cam.global_position, p, 1)).is_empty():
			return true
	return false


func _acaso() -> void:
	main.player.teleport(Vector3(-38, Y, -10.0), 0.0)
	var lugares := [Vector3(-38, Y, 4.0), Vector3(-37.4, Y, -21.0), Vector3(-30.0, Y, -21.4), Vector3(-39.0, Y, 17.0), Vector3(-37.0, Y, -4.0)]
	for k in 5:
		a._est[k].por(lugares[k], 0.0, "parado", "caca")
	var antes := {}
	var mexeu := 0
	var viu := 0
	var andou := 0.0
	var n0 := int(main.save.d["capturas"])
	var yaw := 0.0
	var gira := 0.0
	var resta := 0
	for q in 60 * 150:
		if resta <= 0:                                          # ora encara, ora varre, ora dá um tranco
			resta = randi_range(8, 80)
			gira = [0.0, 0.0, randf_range(-0.04, 0.04), randf_range(-0.20, 0.20), 0.0][randi() % 5]
			if randf() < 0.35:
				yaw = randf() * TAU
		resta -= 1
		yaw += gira
		_vira(yaw, randf_range(-0.2, 0.2) if randf() < 0.05 else 0.0)
		for o: Fita02Estatua in a._est:
			var v := _na_tela(o)
			var est := [o.global_transform, o.get("_pose")]
			if antes.has(o):
				if antes[o][0] and v:
					viu += 1
					if not (antes[o][1][0] as Transform3D).is_equal_approx(est[0]) or antes[o][1][1] != est[1]:
						mexeu += 1
				andou += (antes[o][1][0] as Transform3D).origin.distance_to((est[0] as Transform3D).origin)
			antes[o] = [v, est]
		if int(main.save.d["capturas"]) > n0 or main.capturando:      # pegou: recomeça de longe
			while main.capturando:
				await get_tree().physics_frame
			n0 = int(main.save.d["capturas"])
			main.player.teleport(Vector3(-38, Y, -10.0), 0.0)
			for k in 5:
				a._est[k].por(lugares[k], 0.0, "parado", "caca")
			antes.clear()
		await get_tree().physics_frame
	_ok("câmera ao acaso por 150 s: nenhum osso à vista saiu do lugar", mexeu == 0 and viu > 3000 and andou > 20.0, "%d de %d olhares; andaram %.0f m sem ninguém ver" % [mexeu, viu, andou])
