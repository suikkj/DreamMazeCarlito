class_name HideSpot
extends Node3D
## Armário/esconderijo do Escritório.
## A versão anterior era uma caixa 0,055 com uma porta chapada: no escuro
## lia como um retângulo preto. Agora tem corpo em aço com brilho, rodapé,
## duas portas com almofada, puxadores, dobradiças e etiqueta.

var player: PlayerCharacter
var exit_pos := Vector3.ZERO
var exit_yaw := 0.0
var _area: Area3D
var _inside_pos := Vector3.ZERO


func setup(p: PlayerCharacter, in_pos: Vector3, out_pos: Vector3, out_yaw: float) -> void:
	player = p
	exit_pos = out_pos
	exit_yaw = out_yaw
	_inside_pos = in_pos


func _ready() -> void:
	_build()


func _box(size: Vector3, pos: Vector3, mat: Material, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	(parent if parent != null else self).add_child(mi)
	return mi


func _build() -> void:
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.36, 0.38, 0.34)
	steel.roughness = 0.52
	steel.metallic = 0.28
	var door_mat := StandardMaterial3D.new()
	door_mat.albedo_color = Color(0.42, 0.44, 0.39)
	door_mat.roughness = 0.58
	door_mat.metallic = 0.20
	var inset := StandardMaterial3D.new()
	inset.albedo_color = Color(0.25, 0.27, 0.24)
	inset.roughness = 0.66
	inset.metallic = 0.16
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color(0.13, 0.14, 0.12)
	trim.roughness = 0.62
	trim.metallic = 0.35
	var chrome := StandardMaterial3D.new()
	chrome.albedo_color = Color(0.62, 0.64, 0.58)
	chrome.roughness = 0.34
	chrome.metallic = 0.72

	# rodapé recuado + pés: sombra de contato sem chapa preta no chão
	_box(Vector3(0.78, 0.09, 0.56), Vector3(0, 0.055, 0), trim)
	for sx in [-0.34, 0.34]:
		for sz in [-0.24, 0.24]:
			_box(Vector3(0.07, 0.05, 0.07), Vector3(sx, 0.03, sz), trim)

	# corpo (mantém o volume de colisão/entrada usado pelo esconderijo)
	_box(Vector3(0.82, 2.02, 0.62), Vector3(0, 1.01, 0), steel)
	_box(Vector3(0.86, 0.05, 0.66), Vector3(0, 2.045, 0), trim)
	_box(Vector3(0.84, 0.016, 0.64), Vector3(0, 2.012, 0), chrome)

	# duas portas na face -z, com almofada rebaixada e folga central
	for sx: float in [-1.0, 1.0]:
		var cx: float = sx * 0.203
		_box(Vector3(0.385, 1.92, 0.030), Vector3(cx, 1.01, -0.323), door_mat)
		_box(Vector3(0.345, 1.84, 0.010), Vector3(cx, 1.01, -0.340), inset)
		_box(Vector3(0.325, 1.80, 0.012), Vector3(cx, 1.01, -0.347), door_mat)
		# venezianas de ventilação no alto e embaixo
		for vy in [0.22, 0.26, 0.30, 1.78, 1.82, 1.86]:
			_box(Vector3(0.24, 0.010, 0.010), Vector3(cx, vy, -0.355), trim)
		# dobradiças na borda externa
		for hy in [0.34, 1.01, 1.68]:
			var hinge := MeshInstance3D.new()
			var hm := CylinderMesh.new()
			hm.top_radius = 0.016
			hm.bottom_radius = 0.016
			hm.height = 0.11
			hinge.mesh = hm
			hinge.material_override = chrome
			hinge.position = Vector3(sx * 0.393, hy, -0.344)
			add_child(hinge)
		# puxador em barra com dois afastadores
		_box(Vector3(0.026, 0.18, 0.026), Vector3(sx * 0.058, 1.04, -0.372), chrome)
		for hy in [0.975, 1.105]:
			_box(Vector3(0.044, 0.022, 0.044), Vector3(sx * 0.058, hy, -0.352), chrome)

	# fresta central e fecho
	_box(Vector3(0.016, 1.92, 0.030), Vector3(0, 1.01, -0.338), trim)
	_box(Vector3(0.10, 0.14, 0.016), Vector3(0, 1.06, -0.354), chrome)
	_box(Vector3(0.020, 0.048, 0.012), Vector3(0, 1.06, -0.364), trim)

	# etiqueta do esconderijo, na altura dos olhos
	_box(Vector3(0.34, 0.13, 0.010), Vector3(-0.19, 1.56, -0.346), trim)
	var plaque := Label3D.new()
	plaque.text = "ARMÁRIO"
	plaque.font_size = 42
	plaque.pixel_size = 0.0024
	plaque.modulate = Color(0.90, 0.78, 0.46)
	plaque.position = Vector3(-0.19, 1.56, -0.353)
	plaque.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	add_child(plaque)

	# Luz curta em frente: o armário não pode virar silhueta chapada no escuro.
	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 1.55, -0.95)
	fill.light_color = Color(0.92, 0.84, 0.66)
	fill.light_energy = 0.55
	fill.omni_range = 2.1
	fill.omni_attenuation = 1.5
	fill.shadow_enabled = false
	add_child(fill)

	_area = Area3D.new()
	_area.name = "Interaction"
	_area.collision_layer = 4
	_area.collision_mask = 0
	_area.monitoring = true
	_area.input_ray_pickable = true
	_area.set_meta("interaction", {
		"prompt": "ESCONDER-SE",
		"on_use": Callable(self, "_use"),
		"enabled": true,
	})
	var shape := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(0.92, 2.08, 0.76)
	shape.shape = s
	shape.position.y = 1.02
	_area.add_child(shape)
	add_child(_area)


func _use() -> void:
	if player == null:
		return
	if player.hidden:
		player.exit_hide()
	else:
		player.enter_hide(_inside_pos, 0.0, exit_pos, exit_yaw)
