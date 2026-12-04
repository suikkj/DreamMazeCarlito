class_name MenuBackdrop
extends Node3D
## Corredor de fundo do menu: uma cena 3D real, escura, com uma silhueta no fim.

var cam: Camera3D
var _t := 0.0
var _lamp: OmniLight3D
var _figure: Node3D

var _wall: StandardMaterial3D
var _floor: StandardMaterial3D
var _ceil: StandardMaterial3D
var _metal: StandardMaterial3D
var _wood: StandardMaterial3D
var _dark: StandardMaterial3D


func _ready() -> void:
	_build_materials()
	_build_corridor()
	_build_props()
	_build_figure()
	_build_camera()


func _mat(path: String, tint: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	m.albedo_color = tint
	m.roughness = rough
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _build_materials() -> void:
	_wall = _mat("res://assets/textures/wall_archive.png", Color(0.46, 0.50, 0.44), 0.96)
	_floor = _mat("res://assets/textures/floor_concrete.png", Color(0.44, 0.45, 0.41), 0.98)
	_ceil = _mat("res://assets/textures/ceiling.png", Color(0.38, 0.40, 0.37), 1.0)
	_metal = _mat("res://assets/textures/metal_detail.png", Color(0.28, 0.30, 0.28), 0.55)
	_metal.metallic = 0.55
	_wood = _mat("res://assets/textures/wood_detail.png", Color(0.42, 0.33, 0.23), 0.9)
	_dark = StandardMaterial3D.new()
	_dark.albedo_color = Color(0.014, 0.016, 0.014)
	_dark.roughness = 1.0


func _box(size: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)


func _build_corridor() -> void:
	# corredor de 4,2 m de largura, 22 m de comprimento
	_box(Vector3(4.2, 0.2, 22.0), Vector3(0, -0.1, -9.0), _floor)
	_box(Vector3(4.2, 0.2, 22.0), Vector3(0, 3.1, -9.0), _ceil)
	_box(Vector3(0.24, 3.1, 22.0), Vector3(-2.1, 1.55, -9.0), _wall)
	_box(Vector3(0.24, 3.1, 22.0), Vector3(2.1, 1.55, -9.0), _wall)
	_box(Vector3(4.2, 3.1, 0.24), Vector3(0, 1.55, -20.0), _wall)
	# rodapé
	_box(Vector3(0.06, 0.14, 22.0), Vector3(-1.98, 0.07, -9.0), _metal)
	_box(Vector3(0.06, 0.14, 22.0), Vector3(1.98, 0.07, -9.0), _metal)
	# porta no fim
	_box(Vector3(1.8, 2.55, 0.14), Vector3(0, 1.28, -19.86), _wood)
	_box(Vector3(2.1, 0.16, 0.28), Vector3(0, 2.64, -19.86), _metal)
	_box(Vector3(0.12, 2.6, 0.28), Vector3(-1.0, 1.3, -19.86), _metal)
	_box(Vector3(0.12, 2.6, 0.28), Vector3(1.0, 1.3, -19.86), _metal)

	# lâmpadas
	for z: float in [-4.0, -10.0, -16.0]:
		var l := OmniLight3D.new()
		l.position = Vector3(0, 2.86, z)
		l.light_color = Color(0.80, 0.72, 0.48) if z > -12.0 else Color(0.55, 0.66, 0.72)
		l.light_energy = 3.0
		l.omni_range = 9.0
		l.omni_attenuation = 1.6
		add_child(l)
		_box(Vector3(0.7, 0.07, 0.2), Vector3(0, 3.02, z), _metal)
		var bulb := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.58, 0.03, 0.12)
		bulb.mesh = bm
		var fm := StandardMaterial3D.new()
		fm.albedo_color = Color(0.9, 0.85, 0.62)
		fm.emission_enabled = true
		fm.emission = Color(0.9, 0.82, 0.55)
		fm.emission_energy_multiplier = 1.6
		bulb.material_override = fm
		bulb.position = Vector3(0, 2.98, z)
		add_child(bulb)

	# luz de recorte vinda da câmera, só para o menu não virar um borrão preto
	var key := SpotLight3D.new()
	key.position = Vector3(0, 2.4, -2.5)
	key.rotation.x = -0.06
	key.light_color = Color(0.82, 0.78, 0.64)
	key.light_energy = 1.6
	key.spot_range = 14.0
	key.spot_angle = 34.0
	key.spot_angle_attenuation = 1.2
	key.shadow_enabled = false
	add_child(key)


func _build_props() -> void:
	# caixas encostadas
	for i in 3:
		var s := 0.8 + i * 0.2
		_box(Vector3(s, s, s), Vector3(-1.5 + i * 0.1, s / 2, -6.0 - i * 0.7), _wood)
	# canos no teto
	for i in 2:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.07
		cm.bottom_radius = 0.07
		cm.height = 20.0
		cm.radial_segments = 8
		mi.mesh = cm
		mi.material_override = _metal
		mi.rotation.x = PI / 2.0
		mi.position = Vector3(-1.6 + i * 0.22, 2.85 - i * 0.12, -9.0)
		add_child(mi)


func _build_figure() -> void:
	_figure = Node3D.new()
	_figure.name = "EleMenu"
	_figure.position = Vector3(0.45, 0, -10.5)
	add_child(_figure)
	var glb := "res://assets/models/ele.glb"
	if ResourceLoader.exists(glb):
		var ps: PackedScene = load(glb)
		var model := ps.instantiate()
		_figure.add_child(model)
		var ap := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap != null and ap.has_animation("idle"):
			ap.play("idle")
	else:
		var body := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.22
		cm.bottom_radius = 0.42
		cm.height = 1.85
		cm.radial_segments = 8
		body.mesh = cm
		body.material_override = _dark
		body.position.y = 0.95
		_figure.add_child(body)
		var head := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.18
		sm.height = 0.4
		head.mesh = sm
		var hm := StandardMaterial3D.new()
		hm.albedo_color = Color(0.42, 0.40, 0.34)
		head.material_override = hm
		head.position.y = 2.1
		_figure.add_child(head)

	var red := OmniLight3D.new()
	red.light_color = Color(0.7, 0.04, 0.03)
	red.light_energy = 0.9
	red.omni_range = 3.6
	red.position = Vector3(0, 2.3, -0.5)
	_figure.add_child(red)

	var rim := OmniLight3D.new()
	rim.light_color = Color(0.45, 0.55, 0.65)
	rim.light_energy = 1.0
	rim.omni_range = 4.5
	rim.position = Vector3(-0.9, 1.7, -0.9)
	_figure.add_child(rim)


func _build_camera() -> void:
	cam = Camera3D.new()
	cam.current = true
	cam.fov = 62.0
	cam.near = 0.04
	cam.far = 60.0
	cam.position = Vector3(0, 1.58, 2.0)
	add_child(cam)


func _process(delta: float) -> void:
	_t += delta
	if cam != null:
		cam.position.x = sin(_t * 0.13) * 0.18
		cam.position.y = 1.56 + sin(_t * 0.7) * 0.008
		cam.position.z = 2.0 + sin(_t * 0.09) * 0.45
		cam.rotation.y = sin(_t * 0.07) * 0.035
		cam.rotation.x = sin(_t * 0.11) * 0.012
	if _figure != null:
		_figure.rotation.y = sin(_t * 0.17) * 0.05
