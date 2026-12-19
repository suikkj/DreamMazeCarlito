extends Interactable3D
## R1 — objeto que existe no mundo e vai para o inventário. E pega (Game.add_item),
## esconde a malha e salva {"picked": true}; ao restaurar o estado o pickup já
## nasce recolhido e desabilitado.

signal picked_up(item_id: String)

@export var item_id: String = ""

var picked: bool = false
var _visual: Node3D


func _ready() -> void:
	_build()
	super._ready()


func _build() -> void:
	_visual = ItemDef.for_id(item_id if item_id != "" else "mapa").build_node()
	_visual.position = Vector3(0.0, 0.12, 0.0)
	add_child(_visual)
	_refresh_visual()


func _refresh_visual() -> void:
	if _visual != null and is_instance_valid(_visual):
		_visual.visible = not picked
	enabled = not picked
	if picked and state_key != "":
		enabled = false


func prompt_text() -> String:
	if picked:
		return ""
	return "%s · E pegar" % display_name


func activate(by: Node = null) -> bool:
	if not enabled or picked:
		return false
	var g := get_node_or_null("/root/Game")
	if g != null and g.has_method("add_item"):
		g.call("add_item", item_id)
	picked = true
	_refresh_visual()
	picked_up.emit(item_id)
	interacted.emit(by)
	_save_state()
	return true


func get_state() -> Dictionary:
	return {"picked": picked, "enabled": enabled}


func apply_state(state: Dictionary) -> void:
	super.apply_state(state)
	picked = bool(state.get("picked", picked))
	_refresh_visual()


func qa_complete() -> Dictionary:
	if not picked:
		activate(null)
	return get_state()
