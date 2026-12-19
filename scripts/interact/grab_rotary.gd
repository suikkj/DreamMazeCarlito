extends Interactable3D
## R1 — válvula / manivela / disco de rádio (rotativo cinemático). Arrastar com
## E + mouse soma giro; toque curto de E dá uma volta completa (acessibilidade).

@export var drag_gain: float = 0.012
@export var wheel_radius: float = 0.24
@export var wheel_color: Color = Color(0.55, 0.16, 0.14)
@export var flat: bool = false
@export var wheel_thickness: float = 0.07

signal turned(angle: float)
var _drag_start_turns: float = 0.0

var turns: float = 0.0
var pivot: Node3D


func _ready() -> void:
	_build()
	super._ready()


func _build() -> void:
	pivot = Node3D.new()
	pivot.name = "RotaryPivot"
	add_child(pivot)
	var wheel := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = wheel_radius
	cm.bottom_radius = wheel_radius
	cm.height = wheel_thickness
	cm.radial_segments = 16
	wheel.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = wheel_color
	mat.metallic = 0.45
	mat.roughness = 0.45
	mat.emission_enabled = true
	mat.emission = wheel_color
	mat.emission_energy_multiplier = 0.18
	wheel.material_override = mat
	wheel.rotation.x = 0.0 if flat else PI / 2.0
	pivot.add_child(wheel)
	# raio de referência para o giro ficar visível
	var spoke := MeshInstance3D.new()
	var sb := BoxMesh.new()
	sb.size = Vector3(wheel_radius * 1.7, 0.012, 0.018) if flat else Vector3(wheel_radius * 1.7, 0.04, 0.05)
	spoke.mesh = sb
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.72, 0.58, 0.30)
	smat.metallic = 0.8
	smat.roughness = 0.32
	spoke.material_override = smat
	spoke.position = Vector3(0.0, wheel_thickness * 0.5 + 0.007, 0.0) if flat else Vector3(0.0, 0.0, 0.045)
	pivot.add_child(spoke)
	var hub := MeshInstance3D.new()
	var hb := CylinderMesh.new()
	hb.top_radius = 0.028 if flat else 0.05
	hb.bottom_radius = 0.028 if flat else 0.05
	hb.height = 0.045 if flat else 0.12
	hub.mesh = hb
	hub.material_override = smat
	hub.rotation.x = 0.0 if flat else PI / 2.0
	hub.position = Vector3(0.0, 0.0, 0.0) if flat else Vector3(0.0, 0.0, 0.03)
	pivot.add_child(hub)
	_apply_pose()


func _apply_pose() -> void:
	if pivot != null:
		if flat:
			pivot.rotation.y = turns
		else:
			pivot.rotation.z = turns


func begin_drag(_by: Node = null) -> void:
	_drag_start_turns = turns


func drag(rel: Vector2, _by: Node = null) -> void:
	if not enabled:
		return
	turns += rel.x * drag_gain
	_apply_pose()


func end_drag() -> void:
	var moved := absf(turns - _drag_start_turns) > 0.12
	_save_state()
	if moved and enabled:
		turned.emit(turns)


func activate(by: Node = null) -> bool:
	if not enabled:
		return false
	turns += TAU
	_apply_pose()
	interacted.emit(by)
	_save_state()
	turned.emit(turns)
	return true


func get_state() -> Dictionary:
	return {"angle": turns, "enabled": enabled}


func apply_state(state: Dictionary) -> void:
	super.apply_state(state)
	if state.has("angle"):
		turns = float(state.get("angle", 0.0))
	_apply_pose()


func qa_complete() -> Dictionary:
	if enabled:
		turns += TAU
		_apply_pose()
		_save_state()
	return get_state()
