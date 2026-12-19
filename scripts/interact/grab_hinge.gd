extends Interactable3D
## R1 — dobradiça cinemática (porta / tampa / armário). Arrastar com E + mouse
## gira em torno do Y; toque curto de E alterna aberto/fechado (acessibilidade).
## Estado salvo no WorldState: {"angle": rad}.

@export var max_angle: float = deg_to_rad(100.0)
@export var drag_gain: float = 0.012
@export var panel_size: Vector3 = Vector3(0.62, 1.5, 0.06)

var angle: float = 0.0
var pivot: Node3D


func _ready() -> void:
	_build()
	super._ready()


func _build() -> void:
	pivot = Node3D.new()
	pivot.name = "HingePivot"
	add_child(pivot)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = panel_size
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.36, 0.27, 0.18)
	mat.roughness = 0.72
	mat.metallic = 0.06
	mi.material_override = mat
	mi.position = Vector3(panel_size.x * 0.5, panel_size.y * 0.5, 0.0)
	pivot.add_child(mi)
	# puxador do lado livre
	var knob := MeshInstance3D.new()
	var kb := BoxMesh.new()
	kb.size = Vector3(0.04, 0.16, 0.10)
	knob.mesh = kb
	var kmat := StandardMaterial3D.new()
	kmat.albedo_color = Color(0.72, 0.58, 0.30)
	kmat.metallic = 0.8
	kmat.roughness = 0.35
	knob.material_override = kmat
	knob.position = Vector3(panel_size.x - 0.12, panel_size.y * 0.52, 0.07)
	pivot.add_child(knob)
	_apply_pose()


func _apply_pose() -> void:
	if pivot != null:
		pivot.rotation.y = angle


func begin_drag(_by: Node = null) -> void:
	pass


func drag(rel: Vector2, _by: Node = null) -> void:
	if not enabled:
		return
	angle = clampf(angle + rel.x * drag_gain, 0.0, max_angle)
	_apply_pose()


func end_drag() -> void:
	_save_state()


func activate(by: Node = null) -> bool:
	if not enabled:
		return false
	angle = max_angle if angle < max_angle * 0.5 else 0.0
	_apply_pose()
	interacted.emit(by)
	_save_state()
	return true


func get_state() -> Dictionary:
	return {"angle": angle, "open": angle > max_angle * 0.5, "enabled": enabled}


func apply_state(state: Dictionary) -> void:
	super.apply_state(state)
	if state.has("angle"):
		angle = clampf(float(state.get("angle", 0.0)), 0.0, max_angle)
	_apply_pose()


func qa_complete() -> Dictionary:
	if enabled and angle <= 0.0:
		angle = max_angle
		_apply_pose()
		_save_state()
	return get_state()
