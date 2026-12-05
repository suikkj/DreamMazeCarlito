class_name PrologueCorridor
extends Node3D
## Corredor de abertura do Capítulo 1. Não é o labirinto: é um espaço curto,
## controlado, que ensina a andar, encontrar o mapa e entrar no Escritório.

signal map_taken
signal office_requested
signal notice(text)

const W := 4.4
const L := 34.0
const H := 3.0
const END_Z := -L * 0.5

var player_spawn := Vector3(0, 0.05, 13.4)
var player_yaw := 0.0
var map_taken_flag := false

var _wall_mat: StandardMaterial3D
var _floor_mat: StandardMaterial3D
var _ceil_mat: StandardMaterial3D
var _metal_mat: StandardMaterial3D
var _wood_mat: StandardMaterial3D
var _paper_mat: StandardMaterial3D
var _map_paper: Node3D
var _flicker: OmniLight3D
var _flicker_base := 1.5


func build() -> void:
	_materials()
	_shell()
	_lights()
	_props()
	_map_board()
	_office_door()
	_depot_door()


func _materials() -> void:
	_wall_mat = AssetLibrary.pbr_material("wall", Color(0.48, 0.52, 0.47), 0.34, 0.94, 0.0, 0.65, true)
	_floor_mat = AssetLibrary.pbr_material("concrete", Color(0.34, 0.35, 0.31), 0.42, 1.0, 0.0, 0.8, true)
	_ceil_mat = AssetLibrary.pbr_material("wall", Color(0.10, 0.11, 0.10), 0.55, 1.0, 0.0, 0.4, true)
	_metal_mat = AssetLibrary.pbr_material("metal", Color(0.46, 0.49, 0.45), 0.8, 0.52, 0.55, 0.8)
	_wood_mat = _mat("res://assets/textures/wood_detail.png", 0.82, Color(0.58, 0.44, 0.30))
	_paper_mat = _mat("res://assets/textures/paper_detail.png", 1.0, Color(0.82, 0.77, 0.61))


func _mat(path: String, rough: float, tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	m.albedo_color = tint
	m.roughness = rough
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var normal_path := path.replace(".png", "_normal.png")
	if ResourceLoader.exists(normal_path):
		m.normal_enabled = true
		m.normal_texture = load(normal_path)
		m.normal_scale = 0.65
	return m


func _shell() -> void:
	_box(Vector3(W, 0.2, L), Vector3(0, -0.1, 0), _floor_mat, true)
	_box(Vector3(W, 0.2, L), Vector3(0, H + 0.1, 0), _ceil_mat, false)
	_box(Vector3(0.3, H, L), Vector3(-W * 0.5, H * 0.5, 0), _wall_mat, true)
	_box(Vector3(0.3, H, L), Vector3(W * 0.5, H * 0.5, 0), _wall_mat, true)
	_box(Vector3(W, H, 0.3), Vector3(0, H * 0.5, END_Z), _wall_mat, true)
	_box(Vector3(W, H, 0.3), Vector3(0, H * 0.5, L * 0.5), _wall_mat, true)
	# rodapé metálico contínuo
	for sx: float in [-1.0, 1.0]:
		_box(Vector3(0.06, 0.16, L - 0.6), Vector3(sx * (W * 0.5 - 0.18), 0.08, 0), _metal_mat, false)
	# uma faixa de contenção no fim do corredor
	_box(Vector3(W - 0.4, 0.12, 0.1), Vector3(0, 0.18, END_Z + 0.22), _metal_mat, false)


func _lights() -> void:
	for z: float in [-13.2, -7.0, -0.8, 5.4, 11.6]:
		var l := OmniLight3D.new()
		l.position = Vector3(0, H - 0.55, z)
		l.light_color = Color(0.82, 0.84, 0.78)
		l.light_energy = 2.2
		l.omni_range = 6.8
		l.omni_attenuation = 1.55
		l.shadow_enabled = false
		add_child(l)
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.30
		torus.outer_radius = 0.345
		torus.rings = 36
		torus.ring_segments = 12
		ring.mesh = torus
		var rm := StandardMaterial3D.new()
		rm.albedo_color = Color(0.92, 0.94, 0.86)
		rm.emission_enabled = true
		rm.emission = Color(0.92, 0.94, 0.86)
		rm.emission_energy_multiplier = 2.2
		rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material_override = rm
		ring.position = Vector3(0, H - 0.18, z)
		add_child(ring)
		var stem := MeshInstance3D.new()
		var stem_mesh := CylinderMesh.new()
		stem_mesh.top_radius = 0.012
		stem_mesh.bottom_radius = 0.012
		stem_mesh.height = 0.18
		stem_mesh.radial_segments = 6
		stem.mesh = stem_mesh
		stem.material_override = _metal_mat
		stem.position = Vector3(0, H - 0.09, z)
		add_child(stem)
		var cap := MeshInstance3D.new()
		var cap_mesh := CylinderMesh.new()
		cap_mesh.top_radius = 0.09
		cap_mesh.bottom_radius = 0.09
		cap_mesh.height = 0.025
		cap_mesh.radial_segments = 16
		cap.mesh = cap_mesh
		cap.material_override = _metal_mat
		cap.position = Vector3(0, H - 0.01, z)
		add_child(cap)
		if z == -0.8:
			_flicker = l
	# luz quente do fundo, para o mapa e a porta lerem antes de chegar
	var end_light := OmniLight3D.new()
	end_light.position = Vector3(0.2, 2.55, END_Z + 1.1)
	end_light.light_color = Color(1.0, 0.68, 0.36)
	end_light.light_energy = 2.4
	end_light.omni_range = 7.0
	end_light.omni_attenuation = 1.2
	end_light.shadow_enabled = false
	add_child(end_light)


func _props() -> void:
	# caixas e papéis nas laterais
	_crate(Vector3(-1.55, 0, 9.2), Vector3(0.85, 0.85, 0.85))
	_crate(Vector3(-1.5, 0, 8.5), Vector3(0.55, 0.55, 0.55))
	_crate(Vector3(1.5, 0, 3.0), Vector3(0.9, 0.7, 0.65))
	_crate(Vector3(-1.4, 0, -3.0), Vector3(0.7, 1.1, 0.7))
	_crate(Vector3(1.45, 0, -8.2), Vector3(0.8, 0.8, 0.8))
	for z: float in [6.2, -4.2, -11.0]:
		_papers(Vector3(-0.7 + fmod(z, 1.4), 0, z))
	# aviso de corredor, em chapa
	_label_3d("ARQUIVO // SETOR 04", Vector3(-1.93, 1.82, -6.0), -PI * 0.5, 0.0035, Color(0.72, 0.68, 0.54))
	_label_3d("SILÊNCIO", Vector3(1.93, 1.9, 2.4), PI * 0.5, 0.004, Color(0.58, 0.16, 0.12))


func _crate(pos: Vector3, size: Vector3) -> void:
	var s := clampf(size.y / 0.55, 0.65, 1.6)
	AssetLibrary.place_prop(self, "box", pos, randf_range(-0.35, 0.35), s, true, "CardboardBox")


func _papers(pos: Vector3) -> void:
	for i in 2:
		var p := pos + Vector3(randf_range(-0.35, 0.35), 0.0, randf_range(-0.35, 0.35))
		AssetLibrary.place_prop(self, "notepads", p, randf_range(-PI, PI), randf_range(0.65, 0.9), false, "PaperStack")


func _label_3d(text: String, pos: Vector3, yaw: float, pixel: float, color: Color, parent: Node3D = null) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font = UiFonts.mono()
	label.font_size = 38
	label.pixel_size = pixel
	label.modulate = color
	label.outline_size = 3
	label.outline_modulate = Color(0.01, 0.01, 0.01, 0.85)
	label.position = pos
	label.rotation.y = yaw
	if parent == null:
		parent = self
	parent.add_child(label)
	return label


func _map_board() -> void:
	var root := Node3D.new()
	root.name = "MapBoard"
	root.position = Vector3(1.15, 1.62, END_Z + 0.18)
	add_child(root)
	_map_paper = root
	_box_at(root, Vector3(2.0, 1.3, 0.05), Vector3.ZERO, _wood_mat, false)
	var map_mat := _mat("res://assets/textures/map_board.png", 1.0, Color(0.98, 0.92, 0.78))
	map_mat.emission_enabled = false
	map_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sheet := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(1.8, 1.12)
	sheet.mesh = quad
	sheet.material_override = map_mat
	sheet.position = Vector3(0, 0, 0.041)
	root.add_child(sheet)
	# quatro pinos
	for p: Vector2 in [Vector2(-0.46, 0.3), Vector2(0.46, 0.3), Vector2(-0.46, -0.3), Vector2(0.46, -0.3)]:
		var pin := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.025
		sm.height = 0.05
		pin.mesh = sm
		pin.material_override = _metal_mat
		pin.position = Vector3(p.x, p.y, 0.07)
		root.add_child(pin)
	var light := OmniLight3D.new()
	light.position = Vector3(0.0, 1.0, 0.6)
	light.light_color = Color(1.0, 0.72, 0.40)
	light.light_energy = 2.0
	light.omni_range = 4.5
	root.add_child(light)

	if Game.get_flag("has_map", false):
		_map_paper.visible = false
	var area := Area3D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	area.monitoring = false
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.45, 1.7, 0.8)
	cs.shape = sh
	cs.position = Vector3(0, 0, 0.35)
	area.add_child(cs)
	area.set_meta("interaction", {
		"prompt": "RETIRAR MAPA",
		"on_use": _take_map,
	})
	root.add_child(area)


func _take_map() -> void:
	if map_taken_flag:
		return
	map_taken_flag = true
	_play_sfx("map_paper", -6.0)
	Game.add_item("mapa")
	Game.set_flag("has_map", true)
	Game.set_flag("chapter1_map_taken", true)
	Game.save_game(true)
	if _map_paper != null:
		_map_paper.visible = false
	notice.emit("MAPA DO ARQUIVO obtido. Só o Escritório está marcado.")
	map_taken.emit()


func _office_door() -> void:
	var root := Node3D.new()
	root.name = "OfficeDoor"
	root.position = Vector3(-W * 0.5 + 0.34, 0, 3.0)
	root.rotation.y = PI * 0.5
	add_child(root)
	# porta de painel CC BY do Vinish, com batente e maçaneta próprios
	var panel := AssetLibrary.place_raw(root, "panel_door", Vector3(0, 0, 0.08), 0.0, 1.15, "PanelDoor")
	if panel != null:
		AssetLibrary.apply_material(panel, AssetLibrary.pbr_material("metal", Color(0.52, 0.58, 0.48), 1.2, 0.68, 0.25, 0.8))
	if panel == null:
		_box_at(root, Vector3(0.14, 2.45, 0.16), Vector3(-0.78, 1.22, 0), _metal_mat, false)
		_box_at(root, Vector3(1.44, 2.3, 0.08), Vector3(0, 1.16, 0.03), _wood_mat, false)
	# placa luminosa acima da porta
	var sign_mat := StandardMaterial3D.new()
	sign_mat.albedo_color = Color(0.015, 0.035, 0.018)
	sign_mat.emission_enabled = true
	sign_mat.emission = Color(0.08, 0.22, 0.10)
	sign_mat.emission_energy_multiplier = 0.8
	var sign := MeshInstance3D.new()
	var sb := BoxMesh.new()
	sb.size = Vector3(1.9, 0.42, 0.04)
	sign.mesh = sb
	sign.material_override = sign_mat
	sign.position = Vector3(0, 2.6, 0.14)
	root.add_child(sign)
	var slabel := _label_3d("ESCRITÓRIO", Vector3(0, 2.6, 0.18), 0, 0.005, Color(1.0, 0.90, 0.56), root)
	slabel.font_size = 54
	slabel.outline_size = 4
	slabel.outline_modulate = Color(0.01, 0.03, 0.01, 1)
	slabel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.35, 0.65)
	light.light_color = Color(1.0, 0.72, 0.42)
	light.light_energy = 2.6
	light.omni_range = 4.6
	root.add_child(light)
	var door_fill := OmniLight3D.new()
	door_fill.position = Vector3(0, 1.25, 0.75)
	door_fill.light_color = Color(1.0, 0.82, 0.56)
	door_fill.light_energy = 1.4
	door_fill.omni_range = 3.0
	root.add_child(door_fill)

	var area := Area3D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	area.monitoring = false
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.8, 2.7, 0.9)
	cs.shape = sh
	cs.position = Vector3(0, 1.35, 0.25)
	area.add_child(cs)
	area.set_meta("interaction", {
		"prompt": "ENTRAR — ESCRITÓRIO",
		"on_use": func() -> void: office_requested.emit(),
	})
	root.add_child(area)


func _depot_door() -> void:
	# porta espelhada do outro lado: o corredor é simétrico, mas cada sala
	# tem sua própria placa e iluminação.
	var root := Node3D.new()
	root.name = "DepotDoor"
	root.position = Vector3(W * 0.5 - 0.34, 0, 3.0)
	root.rotation.y = -PI * 0.5
	add_child(root)
	var panel := AssetLibrary.place_raw(root, "panel_door", Vector3(0, 0, 0.08), 0.0, 1.15, "PanelDoor")
	if panel != null:
		AssetLibrary.apply_material(panel, AssetLibrary.pbr_material("metal", Color(0.24, 0.28, 0.25), 1.0, 0.62, 0.36, 0.8))
	# batente escuro, para a porta não se dissolver na parede
	var frame_mat := AssetLibrary.pbr_material("metal", Color(0.10, 0.12, 0.11), 1.0, 0.55, 0.55)
	for sx: float in [-1.0, 1.0]:
		_box_at(root, Vector3(0.12, 2.62, 0.18), Vector3(sx * 0.61, 1.31, 0.10), frame_mat, false)
	_box_at(root, Vector3(1.34, 0.12, 0.18), Vector3(0, 2.62, 0.10), frame_mat, false)
	_box_at(root, Vector3(0.30, 0.045, 0.045), Vector3(0.26, 1.02, 0.20), _metal_mat, false)
	if panel == null:
		_box_at(root, Vector3(1.44, 2.3, 0.08), Vector3(0, 1.16, 0.03), _wood_mat, false)
	var sign_mat := StandardMaterial3D.new()
	sign_mat.albedo_color = Color(0.045, 0.028, 0.012)
	sign_mat.emission_enabled = true
	sign_mat.emission = Color(0.50, 0.30, 0.10)
	sign_mat.emission_energy_multiplier = 0.65
	var sign := MeshInstance3D.new()
	var sb := BoxMesh.new()
	sb.size = Vector3(1.75, 0.36, 0.04)
	sign.mesh = sb
	sign.material_override = sign_mat
	sign.position = Vector3(0, 2.55, 0.14)
	root.add_child(sign)
	var slabel := _label_3d("DEPÓSITO", Vector3(0, 2.55, 0.18), 0, 0.0046, Color(0.94, 0.72, 0.38), root)
	slabel.font_size = 46
	slabel.outline_size = 4
	slabel.outline_modulate = Color(0.02, 0.01, 0.0, 1)
	slabel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.25, 0.55)
	light.light_color = Color(0.94, 0.54, 0.24)
	light.light_energy = 1.5
	light.omni_range = 4.2
	root.add_child(light)
	var area := Area3D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	area.monitoring = false
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.7, 2.6, 0.8)
	cs.shape = sh
	cs.position = Vector3(0, 1.3, 0.22)
	area.add_child(cs)
	area.set_meta("interaction", {
		"prompt": "TRANCADA — DEPÓSITO",
		"on_use": func() -> void: _play_sfx("door_locked", -10.0),
	})
	root.add_child(area)


func _play_sfx(name: String, db := -8.0) -> void:
	var path := "res://assets/audio/%s.ogg" % name
	if not ResourceLoader.exists(path):
		path = "res://assets/audio/%s.wav" % name
	if not ResourceLoader.exists(path):
		return
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.stream = load(path)
	p.volume_db = db
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func _box(size: Vector3, pos: Vector3, mat: Material, collide: bool) -> void:
	_box_at(self, size, pos, mat, collide)


func _box_at(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, collide: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
		body.position = pos
		parent.add_child(body)
	return mi


func _process(_delta: float) -> void:
	if _flicker != null:
		var t := Time.get_ticks_msec() / 1000.0
		_flicker.light_energy = _flicker_base * (0.72 + 0.28 * absf(sin(t * 7.0) * sin(t * 1.7)))
