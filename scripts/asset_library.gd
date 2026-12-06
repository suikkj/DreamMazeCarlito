class_name AssetLibrary
extends RefCounted
## Carrega os modelos gratuitos de assets_sourced/ e materiais PBR do ambientCG.
## A cena principal não depende de autoload: RoomBuilder, PrologueCorridor e
## MazeBuilder chamam estes helpers.

const MODELS := {
	"desk": "res://assets_sourced/polyhaven/metal_office_desk/metal_office_desk_1k.gltf",
	"bookshelf": "res://assets_sourced/polyhaven/wooden_bookshelf_worn/wooden_bookshelf_worn_1k.gltf",
	"cabinet": "res://assets_sourced/polyhaven/modern_wooden_cabinet/modern_wooden_cabinet_1k.gltf",
	"notepads": "res://assets_sourced/polyhaven/office_notepads/office_notepads_1k.gltf",
	"binder": "res://assets_sourced/polyhaven/binder_notebook/binder_notebook_1k.gltf",
	"books": "res://assets_sourced/polyhaven/book_encyclopedia_set_01/book_encyclopedia_set_01_1k.gltf",
	"clipboard": "res://assets_sourced/polyhaven/clipboard/clipboard_1k.gltf",
	"stationery": "res://assets_sourced/polyhaven/stationery_supplies/stationery_supplies_1k.gltf",
	"box": "res://assets_sourced/polyhaven/cardboard_box_01/cardboard_box_01_1k.gltf",
	"desk_lamp": "res://assets_sourced/polyhaven/desk_lamp_arm_01/desk_lamp_arm_01_1k.gltf",
	"wall_clock": "res://assets_sourced/polyhaven/wall_clock/wall_clock_1k.gltf",
	"radio": "res://assets_sourced/polyhaven/vintage_radio_transceiver/vintage_radio_transceiver_1k.gltf",
	"security_camera": "res://assets_sourced/polyhaven/security_camera_01/security_camera_01_1k.gltf",
	"crt": "res://assets_sourced/polyhaven/television_02/television_02_1k.gltf",
	"plant": "res://assets_sourced/polyhaven/potted_plant_01/potted_plant_01_1k.gltf",
	"armchair": "res://assets_sourced/polyhaven/armchair/armchair_1k.gltf",
	"wooden_chair": "res://assets_sourced/polyhaven/wooden_chair/wooden_chair_1k.gltf",
	"old_bed": "res://assets_sourced/polyhaven/old_bed_frame/old_bed_frame_1k.gltf",
	"barrel": "res://assets_sourced/polyhaven/barrel/barrel_1k.gltf",
	"wooden_crate": "res://assets_sourced/polyhaven/wooden_crate/wooden_crate_1k.gltf",
	"vintage_cabinet": "res://assets_sourced/polyhaven/vintage_cabinet/vintage_cabinet_1k.gltf",
	"steel_shelves": "res://assets_sourced/polyhaven/steel_shelves/steel_shelves_1k.gltf",
	"camcorder": "res://assets_sourced/mint/camcorder.glb",
	"office_safe": "res://assets_sourced/tevy/double-door-office-safe-final.glb",
	"steel_door": "res://assets_sourced/tevy/steel-security-door-final.glb",
	"interior_door_wall": "res://assets_sourced/tevy/interior-door-wall-2-m-final.glb",
	"hotel_door_wall": "res://assets_sourced/tevy/hotel-corridor-door-wall-final.glb",
	"panel_door": "res://assets_sourced/vinish/panel-door.glb",
	"vinish_steel_door": "res://assets_sourced/vinish/steel-security-door.glb",
	"fire_exit": "res://assets_sourced/vinish/fire-exit-doors.glb",
	"vault_door": "res://assets_sourced/vinish/vault-door.glb",
	# Aliases: os nomes usados pelo world_builder para os mesmos arquivos.
	"metal_office_desk": "res://assets_sourced/polyhaven/metal_office_desk/metal_office_desk_1k.gltf",
	"desk_lamp_arm_01": "res://assets_sourced/polyhaven/desk_lamp_arm_01/desk_lamp_arm_01_1k.gltf",
	"binder_notebook": "res://assets_sourced/polyhaven/binder_notebook/binder_notebook_1k.gltf",
	"wooden_bookshelf_worn": "res://assets_sourced/polyhaven/wooden_bookshelf_worn/wooden_bookshelf_worn_1k.gltf",
	"vintage_radio_transceiver": "res://assets_sourced/polyhaven/vintage_radio_transceiver/vintage_radio_transceiver_1k.gltf",
	"television_02": "res://assets_sourced/polyhaven/television_02/television_02_1k.gltf",
	"old_bed_frame": "res://assets_sourced/polyhaven/old_bed_frame/old_bed_frame_1k.gltf",
	"cardboard_box_01": "res://assets_sourced/polyhaven/cardboard_box_01/cardboard_box_01_1k.gltf",
}

const MATS := {
	"wall": "res://assets/sourced_materials/ambientcg/PaintedPlaster017/PaintedPlaster017_2K-JPG_",
	"concrete": "res://assets/sourced_materials/ambientcg/Concrete034/Concrete034_2K-JPG_",
	"wood": "res://assets/sourced_materials/ambientcg/WoodFloor051/WoodFloor051_2K-JPG_",
	"metal": "res://assets/sourced_materials/ambientcg/MetalPlates006/MetalPlates006_2K-JPG_",
}

static var _scenes: Dictionary = {}


static func has_model(key: String) -> bool:
	return ResourceLoader.exists(str(MODELS.get(key, "")))


static func _scene(key: String) -> PackedScene:
	if _scenes.has(key):
		return _scenes[key]
	var path := str(MODELS.get(key, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	if res is PackedScene:
		_scenes[key] = res
		return res
	return null


static func instantiate(key: String) -> Node3D:
	var sc := _scene(key)
	if sc == null:
		return null
	return sc.instantiate() as Node3D


static func place_prop(parent: Node3D, key: String, pos: Vector3, yaw := 0.0, scale := 1.0, collide := false, label := "") -> Node3D:
	var inst := instantiate(key)
	if inst == null:
		push_warning("[ASSET] chave inexistente: " + key)
		return null
	var holder := Node3D.new()
	holder.name = label if not label.is_empty() else key
	inst.scale = Vector3.ONE * scale
	holder.add_child(inst)
	var box := _aabb(inst)
	if box.size != Vector3.ZERO:
		var center := box.get_center()
		inst.position -= Vector3(center.x, box.position.y, center.z)
		if collide:
			var body := StaticBody3D.new()
			body.collision_layer = 1
			var cs := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = box.size
			cs.shape = shape
			cs.position = Vector3(0, box.size.y * 0.5, 0)
			body.add_child(cs)
			holder.add_child(body)
	holder.position = pos
	holder.rotation.y = yaw
	parent.add_child(holder)
	return holder


static func place_raw(parent: Node3D, key: String, pos: Vector3, yaw := 0.0, scale := 1.0, label := "") -> Node3D:
	var inst := instantiate(key)
	if inst == null:
		return null
	inst.name = label if not label.is_empty() else key
	inst.position = pos
	inst.rotation.y = yaw
	inst.scale = Vector3.ONE * scale
	parent.add_child(inst)
	return inst


static func find_node(root: Node, wanted: String) -> Node3D:
	if root == null:
		return null
	if root.name == wanted and root is Node3D:
		return root as Node3D
	for child in root.get_children():
		var found := find_node(child, wanted)
		if found != null:
			return found
	return null


static func apply_material(root: Node, mat: Material) -> void:
	if root == null:
		return
	if root is MeshInstance3D:
		(root as MeshInstance3D).material_override = mat
	for child in root.get_children():
		apply_material(child, mat)


static func aabb_of(root: Node3D) -> AABB:
	return _aabb(root)


static func model_size(key: String) -> Vector3:
	var inst := instantiate(key)
	if inst == null:
		return Vector3.ZERO
	var box := _aabb(inst)
	inst.free()
	return box.size


static func place_fit(parent: Node3D, key: String, pos: Vector3, yaw: float, height: float, collide := false, label := "") -> Node3D:
	var size := model_size(key)
	if size.y <= 0.001:
		push_warning("[ASSET] modelo ausente ou altura zero: " + key)
		return null
	return place_prop(parent, key, pos, yaw, height / size.y, collide, label)


static func _aabb(node: Node, xform := Transform3D.IDENTITY) -> AABB:
	var t := xform
	if node is Node3D:
		t = xform * (node as Node3D).transform
	var box := AABB()
	var has := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			box = _transform_aabb(t, mi.mesh.get_aabb())
			has = true
	for child in node.get_children():
		var cb := _aabb(child, t)
		if cb.size == Vector3.ZERO:
			continue
		if not has:
			box = cb
			has = true
		else:
			box = box.merge(cb)
	return box if has else AABB()


static func _transform_aabb(t: Transform3D, box: AABB) -> AABB:
	var p := box.position
	var s := box.size
	var pts := [
		t * p,
		t * (p + Vector3(s.x, 0, 0)),
		t * (p + Vector3(0, s.y, 0)),
		t * (p + Vector3(0, 0, s.z)),
		t * (p + Vector3(s.x, s.y, 0)),
		t * (p + Vector3(s.x, 0, s.z)),
		t * (p + Vector3(0, s.y, s.z)),
		t * (p + s),
	]
	var out := AABB(pts[0], Vector3.ZERO)
	for v: Vector3 in pts:
		out = out.expand(v)
	return out


static func pbr_material(kind: String, tint: Color, uv_scale := 1.0, roughness := 0.9, metallic := 0.0, normal_scale := 0.8, triplanar := false) -> StandardMaterial3D:
	var prefix := str(MATS.get(kind, MATS["wall"]))
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = roughness
	m.metallic = metallic
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var col := prefix + "Color.jpg"
	var nrm := prefix + "NormalGL.jpg"
	var rgh := prefix + "Roughness.jpg"
	var mtl := prefix + "Metalness.jpg"
	var ao := prefix + "AmbientOcclusion.jpg"
	if ResourceLoader.exists(col):
		m.albedo_texture = load(col)
	if ResourceLoader.exists(nrm):
		m.normal_enabled = true
		m.normal_texture = load(nrm)
		m.normal_scale = normal_scale
	if ResourceLoader.exists(rgh):
		m.roughness_texture = load(rgh)
	if ResourceLoader.exists(mtl):
		m.metallic_texture = load(mtl)
	if ResourceLoader.exists(ao):
		m.ao_enabled = true
		m.ao_texture = load(ao)
	m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_triplanar_sharpness = 3.0
	return m
