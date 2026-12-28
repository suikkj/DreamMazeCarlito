extends Node
## Clarões: grava a luminância da tela, quadro a quadro e em tempo real, nos momentos que piscam. Quem conta é o clarao.py.
##   bash g.sh 900 --resolution 640x360 scenes/fita02.tscn -- --clarao --saida=C:/pasta [--calmo] [--so=foto,vila,...]
## Partes: foto, patio, vila, escola, vhs, maquinas, botes; e vistas (o jogo inteiro, à parte: leva dez minutos)

var main: Node
var args := {}
var saida := ""
var _arq: FileAccess
var _t0 := 0
const COLS := 40
const LINS := 22


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	saida = str(args.get("saida", "C:/dm-work/f02/clarao"))
	DirAccess.make_dir_recursive_absolute(saida)
	Game.settings["fotossensibilidade"] = args.has("calmo")
	Game.settings["photosensitivity"] = args.has("calmo")
	Game.settings_changed.emit()
	RenderingServer.frame_post_draw.connect(_quadro)
	_rodar.call_deferred()


func _quadro() -> void:
	if _arq == null:
		return
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	while im.get_width() >= COLS * 2 and im.get_height() >= LINS * 2:
		im.shrink_x2()
	if im.get_width() != COLS or im.get_height() != LINS:
		im.resize(COLS, LINS, Image.INTERPOLATE_BILINEAR)
	_arq.store_32(Time.get_ticks_msec() - _t0)
	_arq.store_buffer(im.get_data())


func _grava(nome: String) -> void:
	_t0 = Time.get_ticks_msec()
	_arq = FileAccess.open("%s/%s.lum" % [saida, nome], FileAccess.WRITE)


func _fim(nome: String) -> void:
	_arq.close()
	_arq = null
	print("[CLARAO] ", nome)


func _seg(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _vai(b: String) -> void:
	if main.andar == null or main.andar.bloco != b:
		main.dar_tudo_antes_de(b)
		await main.trocar_andar(b, "")
	main._veu.color.a = 0.0
	await _seg(1.0)


func _olha(p: Vector3, yaw: float, pitch := 0.0) -> void:
	main.player.teleport(p, deg_to_rad(yaw))
	main.player.set("_target_yaw", deg_to_rad(yaw))
	main.player.set("_pitch", deg_to_rad(pitch))
	main.player.set("_target_pitch", deg_to_rad(pitch))
	await _seg(0.4)


func _rodar() -> void:
	Fita02Save.apagar()
	main.save.d["aviso"] = true
	main.save.d["abertura"] = true
	main.sem_ameacas = true
	main.robo = false
	main.pressa = false
	for p: String in str(args.get("so", "foto,patio,vila,escola,vhs,maquinas,botes")).split(","):
		await call("_p_" + p)
	print("[CLARAO] FIM")
	get_tree().quit(0)


## Quem clica sem parar: oito cliques por segundo durante quatro segundos, de frente para uma parede clara.
func _p_foto() -> void:
	await _vai("a")
	main.ganhar("camera", true)
	main.save.d["poses"] = 24
	await _olha(Vector3(-72.0, 0.05, -1.9), 0.0)
	_grava("foto")
	for i in 32:
		main.foto.tirar()
		await _seg(0.125)
	await _seg(0.5)
	_fim("foto poses gastas %d" % (24 - int(main.save.d["poses"])))
	if main.foto.ultima != null:
		main.foto.ultima.save_jpg(saida + "/copia.jpg", 0.9)


func _p_patio() -> void:
	await _vai("a")
	await _olha(Vector3(-66.0, 0.05, 0.0), -90.0, 8.0)
	_grava("patio_lampada")
	await _seg(6.0)
	_fim("patio")


func _p_vila() -> void:
	await _vai("b")
	for v: Array in main.andar.vistas().slice(0, 60):
		if str(v[0]).begins_with("b2"):
			await _olha(v[1], float(v[2]), float(v[3]) if v.size() > 3 and not v[3] is Callable else 0.0)
			break
	_grava("vila_sino")
	main.andar.set("_pisca", 1.6)
	await _seg(3.0)
	_fim("vila")


func _p_escola() -> void:
	await _vai("e")
	var n := 0
	for f: Dictionary in main.andar.get("_flicks"):
		var l: Light3D = f["luz"]
		var p := l.global_position
		var chao: Dictionary = main.player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p - Vector3(0, 0.4, 0), p - Vector3(0, 9, 0), 1))
		if chao.is_empty():
			continue
		await _olha(chao["position"] + Vector3(0, 0.05, 0), 0.0, 20.0)
		_grava("escola_%d" % n)
		await _seg(4.0)
		_fim("escola_%d" % n)
		n += 1
		if n >= 5:
			break
	var tv: Array = main.andar.get("_tv_luz")
	if not tv.is_empty():
		await _olha((tv[0] as Node3D).global_position * Vector3(1, 0, 1) + Vector3(0, 0.05, 2.0), 0.0, 0.0)
		_grava("escola_tv")
		await _seg(4.0)
		_fim("escola_tv")


## O pior caso do Ginásio: o vulto perto manda estalos à vontade.
func _p_vhs() -> void:
	await _vai("a")
	_grava("vhs_estalos")
	for i in 40:
		main.vhs.pulse("burst")
		main.vhs.pulse("roll")
		await _seg(0.15)
	await _seg(0.5)
	_fim("vhs")


func _p_maquinas() -> void:
	await _vai("d")
	main.save.d["marcas"]["ficha"] = true
	for g: Node in main.andar.find_children("*", "Fita02Gabinete", true, false):
		var q := g as Fita02Gabinete
		main.sentar(q)
		await _seg(0.7)
		q.jogo.iniciar()
		_grava("maquina_" + q.nome)
		var t := 0.0
		while t < 12.0:
			var ds := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
			var d: Vector2i = ds[randi() % 4]
			q.jogo.apertar(d)
			q.jogo.direcao = d
			q.jogo.acionar()
			await _seg(0.12)
			t += 0.12
			if q.jogo.estado == Fita02Minijogo.FIM:
				q.jogo.iniciar()
		_fim("maquina_" + q.nome)
		main.levantar()
		await _seg(0.8)


## Pente-fino: um segundo e pouco parado em cada vista de cada andar. --andares=a,b,...
func _p_vistas() -> void:
	for b: String in str(args.get("andares", "a,b,c,d,e,f,g,h,i,j,k,l")).split(","):
		await _vai(b)
		for v: Array in main.andar.vistas():
			await _olha(v[1], float(v[2]), float(v[3]) if v.size() > 3 and not v[3] is Callable else 0.0)
			_grava("v_%s_%s" % [b, v[0]])
			await _seg(1.25)
			_arq.close()
			_arq = null
		print("[CLARAO] vistas ", b)


## A captura de cada criatura, do bote ao preto.
func _p_botes() -> void:
	for b in "cdefghjk":
		await _vai(b)
		var quem: Node3D = null
		for n: Node in get_tree().get_nodes_in_group("fita02_ameaca"):
			if main.andar.is_ancestor_of(n):
				quem = n
				break
		if quem == null:
			continue
		main.sem_ameacas = false
		_grava("bote_" + b)
		await _seg(0.6)
		await main.capturar("TESTE", "", quem)
		await _seg(0.4)
		_fim("bote_" + b)
		main.sem_ameacas = true
