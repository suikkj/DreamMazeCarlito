class_name Fita02Rolante
extends Node3D
## Escada rolante que anda: degraus em MultiMesh (shader), vidro, corrimão, rodapé aceso, e o passeio da Oribela.
## a = borda de baixo, b = borda de cima (no espaço do andar). sentido 1 sobe, -1 desce.
## o: {sentido, dupla (inverte conforme a ponta em que ela entra), muda (só cenário), pode: Callable, cor}

const CURVA := 1.1
const PASSO := 0.405
const INI := -0.8
const ESTEIRA := 0.62          # m/s
const ANDANDO := 1.55          # ela sobe andando
const PRESSA := 2.6            # segurando para a frente

var andar: Fita02Andar
var comp := 10.0
var alt := 6.0
var sentido := 1
var ligada := false
var pode := Callable()         # devolve false (e dá o recado) quando não dá para usar
var _n := 30
var _vel := 0.0
var _fase := 0.0
var _mat: ShaderMaterial
var _mat_led: StandardMaterial3D
var _som: AudioStreamPlayer3D
static var _degrau: ArrayMesh


func montar(dono: Fita02Andar, a: Vector3, b: Vector3, o := {}) -> Fita02Rolante:
	andar = dono
	var d := b - a
	comp = Vector2(d.x, d.z).length()
	alt = d.y
	sentido = int(o.get("sentido", 1))
	pode = o.get("pode", Callable())
	position = a
	rotation.y = atan2(-d.x, -d.z)
	dono.add_child(self)
	_n = int(ceil((comp + 1.6) / PASSO))
	_corpo(o.get("cor", Color("d8cfbb")))
	_degraus()
	_colisores()
	if not o.get("muda", false):
		for sd: int in ([1, -1] if o.get("dupla", false) else [sentido]):
			var s0 := -1.15 if sd > 0 else comp + 1.15
			dono.interagir(_mundo(Vector3(0, altura(s0) + 1.05, -s0)), Vector3(1.5, 0.9, 1.0) if absf(sin(rotation.y)) < 0.5 else Vector3(1.0, 0.9, 1.5), "ESCADA ROLANTE — SUBIR" if sd > 0 else "ESCADA ROLANTE — DESCER", usar.bind(sd))
	_som = dono.som3d("amb_maquinas", _mundo(Vector3(0, alt * 0.35, -comp * 0.4)), -24.0, 9.0, true, false)
	return self


func altura(s: float) -> float:
	var k := alt / (comp - CURVA)
	if s <= 0.0:
		return 0.0
	if s < CURVA:
		return k * s * s / (2.0 * CURVA)
	if s < comp - CURVA:
		return k * (s - CURVA * 0.5)
	if s < comp:
		var q := comp - s
		return alt - k * q * q / (2.0 * CURVA)
	return alt


func _mundo(p: Vector3) -> Vector3:
	return transform * p


func ligar(sim: bool, ja := false) -> void:
	ligada = sim
	if ja:
		_vel = ESTEIRA if sim else 0.0
	_mat_led.emission_energy_multiplier = 2.6 if sim else 0.0
	if _som != null and is_instance_valid(_som) and _som.is_inside_tree():
		if sim and not _som.playing:
			_som.play()
		elif not sim:
			_som.stop()


func _process(delta: float) -> void:
	_vel = move_toward(_vel, ESTEIRA if ligada else 0.0, delta * 0.5)
	if _vel > 0.0:
		_fase = fposmod(_fase + sentido * _vel * delta / PASSO, float(_n))
		_mat.set_shader_parameter("desloca", _fase)


# ------------------------------------------------------------------ malha
func _caminho() -> PackedVector2Array:
	var r := PackedVector2Array([Vector2(-1.5, 0.0), Vector2(-0.5, 0.0)])
	for i in 7:
		var s := CURVA * i / 6.0
		r.append(Vector2(s, altura(s)))
	for i in 7:
		var s := comp - CURVA + CURVA * i / 6.0
		r.append(Vector2(s, altura(s)))
	r.append(Vector2(comp + 0.5, alt))
	r.append(Vector2(comp + 1.5, alt))
	return r


## Fita ao longo do caminho entre (x0, y0) e (x1, y1), medidos a partir da linha dos degraus.
func _fita(st: SurfaceTool, cam: PackedVector2Array, x0: float, y0: float, x1: float, y1: float, base := -INF) -> void:
	for i in cam.size() - 1:
		var p := cam[i]
		var q := cam[i + 1]
		var a := Vector3(x0, maxf(p.y + y0, base), -p.x)
		var b := Vector3(x1, maxf(p.y + y1, base), -p.x)
		var c := Vector3(x1, maxf(q.y + y1, base), -q.x)
		var d := Vector3(x0, maxf(q.y + y0, base), -q.x)
		for v: Vector3 in [a, b, c, a, c, d]:
			st.add_vertex(v)


func _novo() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	return st


func _poe(st: SurfaceTool, m: Material, sombra := true) -> void:
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	if not sombra:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _corpo(cor: Color) -> void:
	var cam := _caminho()
	var aco := Fita02Andar.liso(Color("8d9398"), 0.34, 0.65)
	var painel := Fita02Andar.liso(cor, 0.42)
	var st := _novo()
	for sx: float in [-1.0, 1.0]:
		var v := sx > 0.0
		# rodapé (olha para dentro) e tampo de aço
		if v:
			_fita(st, cam, 0.52, 0.17, 0.52, -0.10)
			_fita(st, cam, 0.74, 0.17, 0.52, 0.17)
		else:
			_fita(st, cam, -0.52, -0.10, -0.52, 0.17)
			_fita(st, cam, -0.52, 0.17, -0.74, 0.17)
	_poe(st, aco)
	st = _novo()
	_fita(st, cam, -0.74, 0.17, -0.74, -0.78, 0.0)
	_fita(st, cam, 0.74, -0.78, 0.74, 0.17, 0.0)
	_fita(st, cam, -0.74, -0.78, 0.74, -0.78, 0.0)
	_poe(st, painel)
	# filete aceso no rodapé
	_mat_led = StandardMaterial3D.new()
	_mat_led.albedo_color = Color("dff0e6")
	_mat_led.emission_enabled = true
	_mat_led.emission = Color("d6ffe6")
	_mat_led.emission_energy_multiplier = 0.0
	st = _novo()
	var meio := cam.slice(1, cam.size() - 1)
	_fita(st, meio, 0.517, 0.145, 0.517, 0.115)
	_fita(st, meio, -0.517, 0.115, -0.517, 0.145)
	_poe(st, _mat_led, false)
	# vidro com as pontas redondas
	var vd := Fita02Andar.vidro(Color(0.66, 0.80, 0.82, 0.13))
	st = _novo()
	var s0 := -0.72
	var s1 := comp + 0.72
	var cv := PackedVector2Array([Vector2(s0, 0.0)]) + meio.slice(1, meio.size() - 1) + PackedVector2Array([Vector2(s1, alt)])
	for x: float in [-0.63, 0.63]:
		_fita(st, cv, x, 0.17, x, 0.93)
		for ponta: Array in [[s0, 0.0, -1.0], [s1, alt, 1.0]]:
			var c := Vector3(x, float(ponta[1]) + 0.55, -float(ponta[0]))
			for i in 10:
				var g0 := -PI * 0.5 + PI * i / 10.0
				var g1 := -PI * 0.5 + PI * (i + 1) / 10.0
				st.add_vertex(c)
				st.add_vertex(c + Vector3(0, sin(g0) * 0.38, -float(ponta[2]) * cos(g0) * 0.38))
				st.add_vertex(c + Vector3(0, sin(g1) * 0.38, -float(ponta[2]) * cos(g1) * 0.38))
	_poe(st, vd, false)
	# corrimão: por cima do vidro e em volta das pontas
	var bor := Fita02Andar.liso(Color("17181a"), 0.55)
	for x: float in [-0.63, 0.63]:
		var pts := PackedVector3Array()
		for i in 11:
			var g := -PI * 0.5 + PI * i / 10.0
			pts.append(_mundo(Vector3(x, 0.55 + sin(g) * 0.40, -(s0 - cos(g) * 0.40))))
		for q: Vector2 in meio.slice(1, meio.size() - 1):
			pts.append(_mundo(Vector3(x, q.y + 0.95, -q.x)))
		for i in 11:
			var g := PI * 0.5 - PI * i / 10.0
			pts.append(_mundo(Vector3(x, alt + 0.55 + sin(g) * 0.40, -(s1 + cos(g) * 0.40))))
		andar.tubo(pts, 0.036, bor, false, false, 10)
	# chapas de embarque e pente
	for q: Array in [[-1.0, 0.0], [comp + 1.0, alt]]:
		_placa(Vector3(1.474, 0.024, 1.06), Vector3(0, float(q[1]) + 0.004, -float(q[0])), aco)
	for q: Array in [[-0.49, 0.0], [comp + 0.49, alt]]:
		_placa(Vector3(1.02, 0.030, 0.05), Vector3(0, float(q[1]) + 0.006, -float(q[0])), Fita02Andar.liso(Color("e0ae24"), 0.5))


func _placa(tam: Vector3, em: Vector3, m: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = tam
	mi.mesh = bm
	mi.material_override = m
	mi.position = em
	add_child(mi)


static func _malha_degrau() -> ArrayMesh:
	if _degrau != null:
		return _degrau
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# piso (0,405 de fundo) e espelho curvo, que desce atrás do degrau seguinte
	var perfil := [Vector2(0.0, PASSO * 0.5), Vector2(0.0, -PASSO * 0.5)]        # (y, z): da frente para o fundo
	var frente := [Vector2(0.0, PASSO * 0.5), Vector2(-0.10, PASSO * 0.5 - 0.012), Vector2(-0.21, PASSO * 0.5 - 0.055), Vector2(-0.34, PASSO * 0.5 - 0.14)]
	for i in perfil.size() - 1:
		_tira(st, perfil[i], perfil[i + 1], 0.0, 1.0, true)
	for i in frente.size() - 1:
		_tira(st, frente[i + 1], frente[i], 1.0, 0.3, false)
	st.generate_normals()
	_degrau = st.commit()
	return _degrau


static func _tira(st: SurfaceTool, a: Vector2, b: Vector2, v0: float, v1: float, _piso: bool) -> void:
	var q := [Vector3(-0.505, a.x, a.y), Vector3(0.505, a.x, a.y), Vector3(0.505, b.x, b.y), Vector3(-0.505, b.x, b.y)]
	var u := [Vector2(0, v0), Vector2(1, v0), Vector2(1, v1), Vector2(0, v1)]
	for k: int in [0, 2, 1, 0, 3, 2]:
		st.set_uv(u[k])
		st.add_vertex(q[k])


func _degraus() -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/fita02/degrau.gdshader")
	_mat.set_shader_parameter("comp", comp)
	_mat.set_shader_parameter("alt", alt)
	_mat.set_shader_parameter("curva", CURVA)
	_mat.set_shader_parameter("n", float(_n))
	_mat.set_shader_parameter("passo", PASSO)
	_mat.set_shader_parameter("ini", INI)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _malha_degrau()
	mm.instance_count = _n
	for i in _n:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(float(i), 0, 0, 0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _mat
	mi.custom_aabb = AABB(Vector3(-0.6, -0.5, -comp - 1.2), Vector3(1.2, alt + 1.0, comp + 2.4))
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(mi)


func _colisores() -> void:
	var b := transform.basis
	var ang := atan2(alt, comp - CURVA)
	var L := Vector2(comp, alt).length()
	# laterais e barriga: um bloco inclinado, mais as bocas fechadas (só se entra usando)
	andar.bloqueio(Vector3(1.6, 2.4, L), _mundo(Vector3(0, alt * 0.5 + 0.35, -comp * 0.5)), (b * Basis(Vector3.RIGHT, ang)).get_euler())
	andar.bloqueio(Vector3(1.6, 1.2, 1.1), _mundo(Vector3(0, 0.6, 0.25)), Vector3(0, rotation.y, 0))
	andar.bloqueio(Vector3(1.6, 1.2, 1.1), _mundo(Vector3(0, alt + 0.6, -comp - 0.25)), Vector3(0, rotation.y, 0))


# ------------------------------------------------------------------ o passeio
func usar(rumo_dela := 0) -> void:
	var main := andar.main
	if main.trocando or main.capturando or not main.livre():
		return
	if pode.is_valid() and not pode.call():
		return
	if rumo_dela != 0 and rumo_dela != sentido:
		sentido = rumo_dela
		_vel = 0.0
	main.trocando = true
	var j: Node3D = main.player
	j.set_travel_lock(true)
	main.hud.set_prompt("")
	var de := j.global_position
	var s := -0.95 if sentido > 0 else comp + 0.95
	var fim := comp + 1.75 if sentido > 0 else -1.75
	var rumo := rotation.y if sentido > 0 else rotation.y + PI
	var yaw := j.rotation.y
	var t := 0.0
	while t < 1.0:
		var dt := get_physics_process_delta_time()
		t = minf(1.0, t + dt / 0.55)
		var k := smoothstep(0.0, 1.0, t)
		j.global_position = de.lerp(_mundo(Vector3(0, altura(s) + 0.05, -s)), k)
		j._target_yaw = lerp_angle(yaw, rumo, k)
		await get_tree().physics_frame
	var v := 0.0
	var passo := 0.0
	while (fim - s) * sentido > 0.0:
		if not is_inside_tree() or not is_instance_valid(j):
			return
		var dt := get_physics_process_delta_time()
		v = 7.0 if main.pressa else move_toward(v, PRESSA if Input.is_action_pressed("move_forward") else ANDANDO, dt * 2.4)
		s += sentido * v * dt
		j.global_position = _mundo(Vector3(0, altura(s) + 0.05 + absf(sin(passo * 3.4)) * 0.018, -s))
		var antes := int(passo * 1.35)
		passo += v * dt
		if int(passo * 1.35) != antes:
			main.tocar("step_metal_%d" % (1 + int(passo * 1.35) % 6), -17.0, 1.0)
		await get_tree().physics_frame
	j.velocity = Vector3.ZERO
	j.set_travel_lock(false)
	main.trocando = false
