extends Node3D
## R1 — cena de teste isolada do kit de manipulação (scenes/test/interact_lab.tscn).
## Sete interativos, um de cada: grab_hinge, grab_slider, grab_rotary, socket,
## pickup, button_lever e readable, alinhados sobre um balcão, com piso sólido
## e luz. A fase `interact_lab` do QA instancia esta cena, arrasta com input
## sintético (E + mouse) e confere ângulo/posição/estado no WorldState.

const SPAWN_POS := Vector3(0.0, 0.05, 1.9)
const COUNTER_TOP := 0.75
const ITEM_Z := -1.35
const ITEM_XS := [-3.15, -2.1, -1.05, 0.0, 1.05, 2.1, 3.15]

var _items: Array = []


func _ready() -> void:
	_build_room()
	_build_items()


func items() -> Array:
	return _items


func _build_room() -> void:
	var floor_mi := MeshInstance3D.new()
	var fb := BoxMesh.new()
	fb.size = Vector3(9.0, 0.2, 6.0)
	floor_mi.mesh = fb
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.16, 0.15, 0.14)
	fmat.roughness = 0.9
	floor_mi.material_override = fmat
	floor_mi.position = Vector3(0.0, -0.1, 0.4)
	add_child(floor_mi)
	var body := StaticBody3D.new()
	body.name = "LabFloor"
	body.position = Vector3(0.0, -0.1, 0.4)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(9.0, 0.2, 6.0)
	cs.shape = sh
	body.add_child(cs)
	add_child(body)
	var wall := MeshInstance3D.new()
	var wb := BoxMesh.new()
	wb.size = Vector3(9.0, 3.2, 0.2)
	wall.mesh = wb
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.28, 0.27, 0.25)
	wmat.roughness = 0.85
	wall.material_override = wmat
	wall.position = Vector3(0.0, 1.6, -2.2)
	add_child(wall)
	# balcão (visual + colisão)
	var counter := MeshInstance3D.new()
	var cb := BoxMesh.new()
	cb.size = Vector3(7.8, COUNTER_TOP, 0.7)
	counter.mesh = cb
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.40, 0.35, 0.28)
	cmat.roughness = 0.8
	counter.material_override = cmat
	counter.position = Vector3(0.0, COUNTER_TOP * 0.5, -1.45)
	add_child(counter)
	var cbody := StaticBody3D.new()
	cbody.name = "LabCounter"
	cbody.position = Vector3(0.0, COUNTER_TOP * 0.5, -1.45)
	var ccs := CollisionShape3D.new()
	var csh := BoxShape3D.new()
	csh.size = Vector3(7.8, COUNTER_TOP, 0.7)
	ccs.shape = csh
	cbody.add_child(ccs)
	add_child(cbody)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42.0, 28.0, 0.0)
	key.light_energy = 1.35
	add_child(key)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0.0, 2.4, 0.8)
	fill.light_energy = 1.3
	fill.omni_range = 9.0
	add_child(fill)


func _make(node_name: String, script_path: String, cfg: Dictionary, x: float) -> void:
	var s: Script = load(script_path)
	var it: Interactable3D = s.new()
	it.name = node_name
	for k: Variant in cfg.keys():
		it.set(k, cfg[k])
	add_child(it)
	it.position = Vector3(x, COUNTER_TOP, ITEM_Z)
	it.add_hit_area(Vector3(0.72, 1.5, 0.5), Vector3(0.0, 0.45, 0.0))
	_items.append(it)


func _build_items() -> void:
	_make("lab_hinge", "res://scripts/interact/grab_hinge.gd", {
		"interact_id": "lab_hinge", "state_key": "lab/hinge",
		"display_name": "armário de aço", "verb": "abrir",
	}, ITEM_XS[0])
	_make("lab_slider", "res://scripts/interact/grab_slider.gd", {
		"interact_id": "lab_slider", "state_key": "lab/slider",
		"display_name": "gaveta", "verb": "puxar",
	}, ITEM_XS[1])
	_make("lab_rotary", "res://scripts/interact/grab_rotary.gd", {
		"interact_id": "lab_rotary", "state_key": "lab/rotary",
		"display_name": "válvula", "verb": "girar",
	}, ITEM_XS[2])
	_make("lab_socket", "res://scripts/interact/socket.gd", {
		"interact_id": "lab_socket", "state_key": "lab/socket",
		"display_name": "painel de fusíveis", "verb": "examinar",
		"requires_item": "fusivel_1", "accept_tag": "fusivel",
	}, ITEM_XS[3])
	_make("lab_pickup", "res://scripts/interact/pickup.gd", {
		"interact_id": "lab_pickup", "state_key": "lab/pickup",
		"display_name": "planta do labirinto", "verb": "examinar",
		"item_id": "mapa",
	}, ITEM_XS[4])
	_make("lab_lever", "res://scripts/interact/button_lever.gd", {
		"interact_id": "lab_lever", "state_key": "lab/lever",
		"display_name": "alavanca", "verb": "acionar",
	}, ITEM_XS[5])
	_make("lab_readable", "res://scripts/interact/readable.gd", {
		"interact_id": "lab_readable", "state_key": "lab/readable",
		"display_name": "bilhete", "verb": "ler",
		"document_id": "lab_bilhete",
	}, ITEM_XS[6])
