class_name ItemModels
extends RefCounted
## Modelos 3D low-poly dos itens de inventário (decisão 6-A do autor, 19/12):
## todos os itens ganham um modelo 3D próprio, gerados por código a partir de
## primitivas (BoxMesh/CylinderMesh/SphereMesh/TorusMesh/PrismMesh) e materiais
## PBR foscos — sem depender de Blender nem de assets externos. `build(id)`
## nunca falha: ids desconhecidos recebem uma caixa genérica com etiqueta.
## O palco 3D (inventário/inspeção) usa luz fria #9DB4E8 + preenchimento quente.

const C_PAPER := Color(0.80, 0.74, 0.58)
const C_PAPER_DIM := Color(0.62, 0.56, 0.43)
const C_INK := Color(0.06, 0.06, 0.07)
const C_METAL := Color(0.62, 0.64, 0.68)
const C_BRASS := Color(0.72, 0.58, 0.30)
const C_RED := Color(0.62, 0.14, 0.12)
const C_BLUE := Color(0.45, 0.62, 0.86)
const C_GLASS := Color(0.72, 0.86, 0.95, 0.55)


static func build(id: String) -> Node3D:
	var root := Node3D.new()
	root.name = "ItemModel_" + id
	match id:
		"mapa":
			_folded_map(root)
		"diagrama_valvulas":
			_paper(root, Color(0.76, 0.78, 0.72), Vector3(0.46, 0.006, 0.32))
			_bar(root, Vector3(-0.10, 0.008, 0.02), Vector3(0.18, 0.002, 0.012), C_RED, Vector3(0, 20, 0))
			_bar(root, Vector3(0.07, 0.008, -0.04), Vector3(0.14, 0.002, 0.010), C_BLUE, Vector3(0, -30, 0))
		"foto_polaroid":
			_bar(root, Vector3.ZERO, Vector3(0.26, 0.006, 0.31), Color(0.93, 0.92, 0.88))
			_bar(root, Vector3(0, 0.005, 0.028), Vector3(0.21, 0.004, 0.21), Color(0.22, 0.23, 0.26))
			_bar(root, Vector3(0.03, 0.008, 0.025), Vector3(0.08, 0.003, 0.10), Color(0.42, 0.44, 0.50))
		"cartao_hino":
			_bar(root, Vector3.ZERO, Vector3(0.20, 0.004, 0.10), C_PAPER_DIM, Vector3(0, 0, 4))
			_bar(root, Vector3(0.04, 0.004, 0.008), Vector3(0.07, 0.002, 0.012), C_RED, Vector3(0, 0, 4))
		"recibo_jerico":
			_bar(root, Vector3.ZERO, Vector3(0.12, 0.003, 0.24), Color(0.88, 0.86, 0.78), Vector3(6, 12, 0))
			_bar(root, Vector3(0.0, 0.006, 0.05), Vector3(0.08, 0.002, 0.02), Color(0.30, 0.30, 0.32), Vector3(6, 12, 0))
		"cifra_arquivista":
			_paper(root, Color(0.86, 0.82, 0.70), Vector3(0.30, 0.005, 0.38))
			_bar(root, Vector3(0.02, 0.007, -0.02), Vector3(0.16, 0.002, 0.016), C_INK, Vector3(0, 8, 0))
			_bar(root, Vector3(-0.02, 0.009, 0.05), Vector3(0.11, 0.002, 0.012), C_INK, Vector3(0, -10, 0))
		"caderno_achados", "missal":
			if id == "missal":
				_book(root, Color(0.24, 0.16, 0.14), Vector3(0.30, 0.075, 0.40), true)
			else:
				_book(root, Color(0.20, 0.22, 0.20), Vector3(0.28, 0.06, 0.36), false)
		"fita_vhs_sem_etiqueta", "fita_02":
			_vhs(root, id == "fita_02", id == "fita_02")
		"fita_cassete_oribela":
			_cassette(root)
		"tablet":
			_bar(root, Vector3.ZERO, Vector3(0.34, 0.020, 0.23), Color(0.07, 0.08, 0.09))
			_bar(root, Vector3(0, 0.011, 0), Vector3(0.31, 0.004, 0.19), Color(0.09, 0.16, 0.28))
			_bar(root, Vector3(-0.04, 0.014, 0.02), Vector3(0.16, 0.002, 0.09), Color(0.25, 0.45, 0.72))
			_bar(root, Vector3(0.10, 0.011, 0.02), Vector3(0.035, 0.002, 0.035), C_METAL)
		"fusivel_1", "fusivel_2", "fusivel_3":
			_fuse(root, id)
		"armario_key", "chave_fenda", "chave_arquivo", "chave_saida":
			_key(root, id)
		"cabo_valvula":
			_cable(root)
		"grampo_oribela":
			_bar(root, Vector3.ZERO, Vector3(0.16, 0.025, 0.05), C_METAL)
			_sphere(root, Vector3(0.09, 0.0, 0.0), 0.035, 0.035, C_BLUE, 0.8)
			_bar(root, Vector3(-0.06, 0.001, 0.0), Vector3(0.07, 0.006, 0.018), C_INK)
		_:
			_bar(root, Vector3.ZERO, Vector3(0.26, 0.18, 0.26), Color(0.22, 0.23, 0.25))
			_bar(root, Vector3(0, 0.03, 0.132), Vector3(0.16, 0.06, 0.004), C_PAPER)
	return root


static func _bar(root: Node3D, pos: Vector3, size: Vector3, col: Color, rot_deg: Vector3 = Vector3.ZERO, metallic := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add(root, mesh, pos, rot_deg, col, metallic)


static func _cyl(root: Node3D, pos: Vector3, radius: float, height: float, col: Color, rot_deg: Vector3 = Vector3.ZERO, sides := 12, metallic := 0.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return _add(root, mesh, pos, rot_deg, col, metallic)


static func _sphere(root: Node3D, pos: Vector3, radius: float, height: float, col: Color, metallic := 0.0) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	mesh.rings = 5
	return _add(root, mesh, pos, Vector3.ZERO, col, metallic)


static func _torus(root: Node3D, pos: Vector3, inner: float, outer: float, col: Color, rot_deg: Vector3 = Vector3.ZERO, metallic := 0.2) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 12
	mesh.ring_segments = 8
	return _add(root, mesh, pos, rot_deg, col, metallic)


static func _prism(root: Node3D, pos: Vector3, size: Vector3, col: Color, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := PrismMesh.new()
	mesh.size = size
	return _add(root, mesh, pos, rot_deg, col)


static func _add(root: Node3D, mesh: Mesh, pos: Vector3, rot_deg: Vector3, col: Color, metallic := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.metallic = metallic
	mat.roughness = 0.72 if metallic > 0.3 else 0.9
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	root.add_child(mi)
	return mi


static func _paper(root: Node3D, col: Color, size: Vector3) -> void:
	_bar(root, Vector3.ZERO, size, col, Vector3(0, -6, 0))


static func _folded_map(root: Node3D) -> void:
	# mapa dobrado em três (sanfona) com uma marca vermelha de rota
	var y := 0.0
	for i in 3:
		var x := -0.17 + float(i) * 0.16
		var ang := 18.0 if i == 1 else -14.0
		_bar(root, Vector3(x, y + (0.03 if i == 1 else 0.0), 0), Vector3(0.155, 0.005, 0.30), C_PAPER if i != 1 else C_PAPER_DIM, Vector3(0, 0, ang))
	_bar(root, Vector3(0.03, 0.045, 0.0), Vector3(0.20, 0.003, 0.012), C_RED, Vector3(0, 0, 8))


static func _book(root: Node3D, cover: Color, size: Vector3, ornate: bool) -> void:
	_bar(root, Vector3.ZERO, size, cover)
	_bar(root, Vector3(0.012, 0.0, 0.0), Vector3(size.x - 0.03, size.y - 0.022, size.z - 0.03), Color(0.82, 0.78, 0.66))
	_bar(root, Vector3(-size.x * 0.5 + 0.012, 0.0, 0.0), Vector3(0.024, size.y + 0.004, size.z + 0.004), cover)
	if ornate:
		_bar(root, Vector3(0.0, size.y * 0.5 + 0.004, 0.0), Vector3(0.05, 0.006, 0.16), C_BRASS, Vector3.ZERO, 0.6)
		_bar(root, Vector3(0.0, size.y * 0.5 + 0.008, 0.0), Vector3(0.12, 0.006, 0.03), C_BRASS, Vector3.ZERO, 0.6)


static func _vhs(root: Node3D, named: bool, labeled: bool) -> void:
	_bar(root, Vector3.ZERO, Vector3(0.40, 0.065, 0.22), Color(0.07, 0.07, 0.08))
	_bar(root, Vector3(0, 0.034, -0.02), Vector3(0.30, 0.004, 0.12), C_PAPER if labeled else Color(0.15, 0.15, 0.16))
	if named:
		_bar(root, Vector3(0, 0.037, -0.05), Vector3(0.20, 0.002, 0.018), C_INK)
		_bar(root, Vector3(0, 0.037, -0.012), Vector3(0.14, 0.002, 0.014), C_RED)
	else:
		_bar(root, Vector3(0, 0.037, -0.02), Vector3(0.12, 0.002, 0.012), Color(0.35, 0.33, 0.30))
	_bar(root, Vector3(0, 0.032, 0.075), Vector3(0.24, 0.006, 0.05), Color(0.03, 0.03, 0.04))
	_torus(root, Vector3(-0.07, 0.036, 0.075), 0.018, 0.038, Color(0.55, 0.52, 0.46), Vector3(90, 0, 0))
	_torus(root, Vector3(0.07, 0.036, 0.075), 0.018, 0.038, Color(0.55, 0.52, 0.46), Vector3(90, 0, 0))


static func _cassette(root: Node3D) -> void:
	_bar(root, Vector3.ZERO, Vector3(0.42, 0.045, 0.27), Color(0.10, 0.09, 0.10))
	_bar(root, Vector3(0, 0.024, -0.015), Vector3(0.33, 0.004, 0.15), C_PAPER_DIM)
	_bar(root, Vector3(0, 0.027, -0.06), Vector3(0.22, 0.002, 0.016), C_RED)
	_torus(root, Vector3(-0.065, 0.027, 0.045), 0.017, 0.036, Color(0.58, 0.56, 0.50), Vector3(90, 0, 0))
	_torus(root, Vector3(0.065, 0.027, 0.045), 0.017, 0.036, Color(0.58, 0.56, 0.50), Vector3(90, 0, 0))
	_prism(root, Vector3(0, 0.026, 0.10), Vector3(0.14, 0.02, 0.06), Color(0.05, 0.05, 0.06), Vector3(90, 0, 0))


static func _fuse(root: Node3D, id: String) -> void:
	var idx := 0
	if id.ends_with("1"):
		idx = 1
	elif id.ends_with("2"):
		idx = 2
	elif id.ends_with("3"):
		idx = 3
	var band := C_RED if idx == 1 else (C_BLUE if idx == 2 else C_BRASS)
	# corpo de vidro com filamento, deitado no eixo X
	_cyl(root, Vector3.ZERO, 0.030, 0.11, C_GLASS, Vector3(0, 0, 90), 14)
	_bar(root, Vector3(0, 0, 0), Vector3(0.075, 0.004, 0.008), Color(0.85, 0.75, 0.55))
	_cyl(root, Vector3(-0.070, 0, 0), 0.034, 0.032, C_METAL, Vector3(0, 0, 90), 14, 0.7)
	_cyl(root, Vector3(0.070, 0, 0), 0.034, 0.032, C_METAL, Vector3(0, 0, 90), 14, 0.7)
	_cyl(root, Vector3(-0.045, 0, 0), 0.032, 0.012, band, Vector3(0, 0, 90), 14)
	_cyl(root, Vector3(0.045, 0, 0), 0.032, 0.012, band, Vector3(0, 0, 90), 14)


static func _key(root: Node3D, id: String) -> void:
	var col := C_BRASS
	var head := 0.0
	match id:
		"armario_key":
			col = Color(0.55, 0.57, 0.60)
			head = 0.06
		"chave_fenda":
			col = C_BRASS
			head = 0.02
		"chave_arquivo":
			col = Color(0.66, 0.60, 0.46)
			head = 0.09
		"chave_saida":
			col = Color(0.70, 0.30, 0.22)
			head = 0.12
	# haste deitada no eixo X, cabeça redonda em toro e dentes
	_cyl(root, Vector3(0.0, 0.0, 0.0), 0.011, 0.26, col, Vector3(0, 0, 90), 10, 0.6)
	_torus(root, Vector3(-0.155, head, 0.0), 0.030, 0.060, col, Vector3(90, 0, 0), 0.6)
	_bar(root, Vector3(0.105, 0.0, 0.022), Vector3(0.022, 0.022, 0.050), col, Vector3.ZERO, 0.6)
	_bar(root, Vector3(0.135, 0.0, 0.016), Vector3(0.016, 0.016, 0.038), col, Vector3.ZERO, 0.6)
	_bar(root, Vector3(0.085, 0.0, -0.020), Vector3(0.020, 0.020, 0.044), col, Vector3.ZERO, 0.6)


static func _cable(root: Node3D) -> void:
	# cabo de válvula: trecho retorcido (3 cilindros em cotovelo) + conexões
	_cyl(root, Vector3(-0.14, 0.0, 0.0), 0.022, 0.26, Color(0.16, 0.17, 0.18), Vector3(0, 0, 90), 10)
	_cyl(root, Vector3(0.03, 0.03, 0.0), 0.022, 0.20, Color(0.14, 0.15, 0.16), Vector3(0, 0, 62), 10)
	_cyl(root, Vector3(0.13, 0.11, 0.0), 0.022, 0.14, Color(0.16, 0.17, 0.18), Vector3(0, 0, 75), 10)
	_cyl(root, Vector3(-0.27, 0.0, 0.0), 0.034, 0.06, C_BRASS, Vector3(0, 0, 90), 12, 0.7)
	_cyl(root, Vector3(0.19, 0.14, 0.0), 0.034, 0.06, C_BRASS, Vector3(0, 0, 90), 12, 0.7)
	_bar(root, Vector3(-0.20, 0.035, 0.0), Vector3(0.05, 0.03, 0.05), C_RED)
