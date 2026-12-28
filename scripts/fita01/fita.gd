class_name Fita01Fita
extends CanvasLayer
## A câmera do Carlito guarda os últimos vinte segundos: de onde ela viu, com que lente e a que horas. REVER (R) toca isso de
## volta, no mesmo mundo, com uma camada a mais: quem só existe na fita (Fita01Passageiro). O andar põe cada coisa no lugar em
## que estava naquele segundo com na_fita(t); por isso tudo que se mexe aqui é função do tempo, e não acúmulo de quadros.
##   A/D adianta e volta · R, E ou ESC para

signal viu(id: String)                    # a gravação mostrou este grupo por tempo bastante
signal acabou

const GUARDA := 20.0
const CAMADA := 1 << 17                   # o olho não vê, a fita vê
const PASSO := 1.0 / 40.0
const RAPIDO := 4.0

var main: Node
var agora := 0.0                          # relógio da gravação: para na pausa e na troca de andar
var quadros: Array[Array] = []            # [t, Transform3D, fov]
var rodando := false
var tocou := 0                            # quantas vezes ele já reviu (o tutorial some depois da primeira)
var vistos := {}                          # id -> segundos à vista na última reprodução
var _parar := false
var _cam: Camera3D
var _tela: ColorRect
var _mat: ShaderMaterial
var _estado: Label
var _conta: Label
var _dicas: Control


func _ready() -> void:
	layer = 62                            # por cima do vídeo, por baixo do HUD
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_cam = Camera3D.new()
	_cam.near = 0.03
	_cam.far = 220.0
	add_child(_cam)
	_tela = ColorRect.new()
	_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/fita01/play.gdshader")
	_tela.material = _mat
	add_child(_tela)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for l: String in ["left", "right"]:
		m.add_theme_constant_override("margin_" + l, 96)
	m.add_theme_constant_override("margin_top", 62)
	m.add_theme_constant_override("margin_bottom", 62)
	add_child(m)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(v)
	_estado = HorrorUI.mono("", 40, Color("f2efe4"))
	_estado.add_theme_font_override("font", HorrorUI.font_osd())
	v.add_child(_estado)
	_conta = HorrorUI.mono("", 26, Color("f2efe4"))
	_conta.add_theme_font_override("font", HorrorUI.font_osd())
	v.add_child(_conta)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sp)
	_dicas = HBoxContainer.new()
	v.add_child(_dicas)


func limpar() -> void:
	quadros.clear()


func _process(delta: float) -> void:
	if rodando or get_tree().paused or main.trocando or main.andar == null:
		return
	agora += delta
	if not main.feito("camera") and not main.andar.gravando_no_colo():
		return
	if not quadros.is_empty() and agora - float(quadros[-1][0]) < PASSO:
		return
	var c := get_viewport().get_camera_3d()
	if c == null or c == _cam:
		return
	quadros.append([agora, c.global_transform, c.fov])
	while quadros.size() > 2 and agora - float(quadros[0][0]) > GUARDA:
		quadros.pop_front()


## Quanto há para rever, em segundos.
func guardado() -> float:
	return float(quadros[-1][0]) - float(quadros[0][0]) if quadros.size() > 1 else 0.0


func parar() -> void:
	_parar = true


func tocar() -> void:
	if rodando:
		return
	if guardado() < 1.0:
		main.legenda("Ainda não gravou nada.")
		return
	rodando = true
	_parar = false
	vistos = {}
	var a: Node3D = main.andar
	var antes := get_viewport().get_camera_3d()
	get_tree().paused = true
	visible = true
	_cam.cull_mask = main.player.camera.cull_mask | CAMADA
	_cam.make_current()
	for f in _dicas.get_children():
		f.queue_free()
	_dicas.add_child(HorrorUI.key_hints([Game.teclas_lado(), "voltar e adiantar", Game.key_label("rewind", "R"), "parar"]))
	var ini := float(quadros[0][0])
	var fim := float(quadros[-1][0])
	# rebobina
	_estado.text = "◀◀ REW"
	_mat.set_shader_parameter("rebobina", 1.0)
	_mat.set_shader_parameter("calmo", 1.0 if main.calmo else 0.0)
	main.tocar("vhs_rewind", -9.0)
	var t := fim
	var ritmo := (fim - ini) / clampf((fim - ini) * 0.09, 0.45, 1.3)
	while t > ini and not _parar:
		await get_tree().process_frame
		t = maxf(ini, t - minf(get_process_delta_time(), 0.1) * ritmo)
		_por(t, fim)
	# toca
	if not _parar:
		_mat.set_shader_parameter("rebobina", 0.0)
		main.tocar("ui_clunk", -10.0, 0.9)
		var chia: AudioStreamPlayer = main.tocar("vhs_hiss", -20.0)
		while not _parar:
			await get_tree().process_frame
			var v := 1.0
			if not main.robo:
				if Input.is_action_pressed("move_left"):
					v = -RAPIDO
				elif Input.is_action_pressed("move_right"):
					v = RAPIDO
			var dt := minf(get_process_delta_time(), 0.1)
			t = clampf(t + dt * v, ini, fim)
			_estado.text = "▶ PLAY" if v == 1.0 else ("◀◀" if v < 0.0 else "▶▶")
			_mat.set_shader_parameter("rebobina", 0.0 if v == 1.0 else 0.45)
			_por(t, fim)
			_conferir(dt if v == 1.0 else dt * 0.5)
			if t >= fim:
				break
		if not _parar:                                        # a última imagem fica um instante parada
			_estado.text = "■ FIM"
			var resta := 0.8
			while resta > 0.0 and not _parar:
				await get_tree().process_frame
				resta -= get_process_delta_time()
		if is_instance_valid(chia):
			chia.stop()
			chia.queue_free()
	if is_instance_valid(a):
		a.volta_da_fita()
	visible = false
	if is_instance_valid(antes):
		antes.make_current()
	else:
		main.player.camera.make_current()
	get_tree().paused = false
	main.vhs.pulse("tracking")
	main.tocar("ui_clunk", -12.0, 1.1)
	rodando = false
	tocou += 1
	acabou.emit()


## Põe a câmera e o mundo no segundo t.
func _por(t: float, fim: float) -> void:
	var a := 0
	var b := quadros.size() - 1
	while b - a > 1:
		var m := (a + b) / 2
		if float(quadros[m][0]) <= t:
			a = m
		else:
			b = m
	var q0: Array = quadros[a]
	var q1: Array = quadros[b]
	var k := clampf((t - float(q0[0])) / maxf(0.0001, float(q1[0]) - float(q0[0])), 0.0, 1.0)
	if (q0[1] as Transform3D).origin.distance_to((q1[1] as Transform3D).origin) > 3.0:      # corte ou emenda do túnel: não desliza de um lado ao outro
		k = roundf(k)
	_cam.global_transform = (q0[1] as Transform3D).interpolate_with(q1[1], k)
	_cam.fov = lerpf(q0[2], q1[2], k)
	var falta := fim - t
	_conta.text = "-0:%02d" % int(ceilf(falta))
	main.andar.na_fita(t, _cam.global_position)


## Quem a gravação está mostrando agora, de verdade: dentro do quadro e sem parede na frente.
func _conferir(dt: float) -> void:
	for g: Array in main.andar.em_cena:                       # [id, ponto do peito]
		var p: Vector3 = g[1]
		if not _cam.is_position_in_frustum(p) or _cam.global_position.distance_to(p) > 34.0:
			continue
		var q := PhysicsRayQueryParameters3D.create(_cam.global_position, p, 1)
		q.exclude = [main.player.get_rid()]
		if not main.player.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			continue
		var id: String = g[0]
		var era := float(vistos.get(id, 0.0))
		vistos[id] = era + dt
		if era < 0.7 and era + dt >= 0.7:
			viu.emit(id)
