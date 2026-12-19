extends Interactable3D
## R1 — encaixe de item (fusível, fita, cabo). Com o item exigido no inventário
## (ou um item com a tag aceita), o prompt vira "nome · E encaixar"; confirmar
## consome o item, instancia o modelo no slot (ItemDef.build_node) e salva
## {"item": id} no WorldState. Emite `filled(id)`.

signal filled(item_id: String)

@export var requires_item: String = ""
@export var accept_tag: String = ""
@export var slot_size: Vector3 = Vector3(0.16, 0.16, 0.10)
@export var custom_prompt: String = ""
@export var consume_item: bool = true

var occupied_item: String = ""
var holder: Node3D
var _visual: Node3D


func _ready() -> void:
	_build()
	super._ready()


func _build() -> void:
	var base := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = slot_size * Vector3(1.25, 1.25, 1.0)
	base.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.10, 0.10, 0.11)
	mat.metallic = 0.6
	mat.roughness = 0.5
	base.material_override = mat
	add_child(base)
	holder = Node3D.new()
	holder.name = "SocketHolder"
	holder.position = Vector3(0.0, 0.0, slot_size.z * 0.5)
	add_child(holder)
	_refresh_visual()


func _refresh_visual() -> void:
	if holder == null:
		return
	if _visual != null and is_instance_valid(_visual):
		_visual.queue_free()
		_visual = null
	if occupied_item != "":
		var node := ItemDef.for_id(occupied_item).build_node()
		node.scale = Vector3.ONE * 0.7
		holder.add_child(node)
		_visual = node


func _game() -> Node:
	return get_node_or_null("/root/Game")


func _candidate() -> String:
	var g := _game()
	if g == null:
		return ""
	if requires_item != "" and bool(g.call("has_item", requires_item)):
		return requires_item
	if accept_tag != "":
		var invv: Variant = g.get("run").get("inventory", []) if g.get("run") is Dictionary else []
		if invv is Array:
			for it: Variant in invv:
				if ItemDef.for_id(str(it)).has_tag(accept_tag):
					return str(it)
	return ""


func prompt_text() -> String:
	if custom_prompt != "":
		return custom_prompt
	if occupied_item != "":
		return "%s · ocupado" % display_name
	if _candidate() != "":
		return "%s · E encaixar" % display_name
	return super.prompt_text()


func activate(by: Node = null) -> bool:
	if not enabled or occupied_item != "":
		return false
	var c := _candidate()
	if c == "":
		return false
	var g := _game()
	if consume_item and g != null and g.has_method("remove_item"):
		g.call("remove_item", c)
	occupied_item = c
	_refresh_visual()
	filled.emit(c)
	interacted.emit(by)
	_save_state()
	return true


func get_state() -> Dictionary:
	return {"item": occupied_item, "enabled": enabled}


func apply_state(state: Dictionary) -> void:
	super.apply_state(state)
	occupied_item = str(state.get("item", occupied_item))
	_refresh_visual()


func qa_complete() -> Dictionary:
	if enabled and occupied_item == "":
		activate(null)
	return get_state()
