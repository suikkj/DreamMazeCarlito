extends Interactable3D
## R1 — gaveta / bandeja / porta de correr (cinemática). Arrastar com E + mouse
## desloca no X local entre 0 e `travel`. Toque curto de E alterna fechado/aberto.

@export var travel: float = 0.45
@export var drag_gain: float = 0.0025
@export var body_size: Vector3 = Vector3(0.46, 0.30, 0.40)

var pos: float = 0.0
var pivot: Node3D


func _ready() -> void:
	_build()
	super._ready()


func _build() -> void:
	pivot = Node3D.new()
	pivot.name = "SliderPivot"
	add_child(pivot)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = body_size
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.30, 0.25, 0.19)
	mat.roughness = 0.68
	mat.metallic = 0.08
	mi.material_override = mat
	mi.position = Vector3(0.0, body_size.y * 0.5, 0.0)
	pivot.add_child(mi)
	var knob := MeshInstance3D.new()
	var kb := BoxMesh.new()
	kb.size = Vector3(0.16, 0.03, 0.03)
	knob.mesh = kb
	var kmat := StandardMaterial3D.new()
	kmat.albedo_color = Color(0.72, 0.58, 0.30)
	kmat.metallic = 0.8
	kmat.roughness = 0.35
	knob.material_override = kmat
	knob.position = Vector3(0.0, body_size.y * 0.55, body_size.z * 0.5 + 0.02)
	pivot.add_child(knob)
	_apply_pose()


func _apply_pose() -> void:
	if pivot != null:
		pivot.position.x = pos


func begin_drag(_by: Node = null) -> void:
	pass


func drag(rel: Vector2, _by: Node = null) -> void:
	if not enabled:
		return
	pos = clampf(pos + rel.x * drag_gain, 0.0, travel)
	_apply_pose()


func end_drag() -> void:
	_save_state()


func activate(by: Node = null) -> bool:
	if not enabled:
		return false
	pos = travel if pos < travel * 0.5 else 0.0
	_apply_pose()
	interacted.emit(by)
	_save_state()
	return true


func get_state() -> Dictionary:
	return {"pos": pos, "open": pos > travel * 0.5, "enabled": enabled}


func apply_state(state: Dictionary) -> void:
	super.apply_state(state)
	if state.has("pos"):
		pos = clampf(float(state.get("pos", 0.0)), 0.0, travel)
	_apply_pose()


func qa_complete() -> Dictionary:
	if enabled and pos <= 0.0:
		pos = travel
		_apply_pose()
		_save_state()
	return get_state()
