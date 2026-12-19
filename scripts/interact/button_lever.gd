extends Interactable3D
## R1 — alavanca / interruptor / botão de elevador. Curso curto (quinemático):
## E alterna ligado/desligado, gira a alavanca e salva {"on": bool}. Emite
## `toggled(on)`.

signal toggled(on: bool)

@export var on: bool = false
@export var lever_size: Vector3 = Vector3(0.05, 0.42, 0.05)
@export var throw_angle: float = deg_to_rad(38.0)

var pivot: Node3D


func _ready() -> void:
	_build()
	super._ready()


func _build() -> void:
	var base := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.24, 0.10, 0.16)
	base.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.12, 0.13)
	mat.metallic = 0.6
	mat.roughness = 0.5
	base.material_override = mat
	base.position = Vector3(0.0, 0.05, 0.0)
	add_child(base)
	pivot = Node3D.new()
	pivot.name = "LeverPivot"
	pivot.position = Vector3(0.0, 0.10, 0.0)
	add_child(pivot)
	var arm := MeshInstance3D.new()
	var ab := BoxMesh.new()
	ab.size = lever_size
	arm.mesh = ab
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color(0.62, 0.64, 0.68)
	amat.metallic = 0.85
	amat.roughness = 0.3
	arm.material_override = amat
	arm.position = Vector3(0.0, lever_size.y * 0.5, 0.0)
	pivot.add_child(arm)
	var grip := MeshInstance3D.new()
	var gm := SphereMesh.new()
	gm.radius = 0.05
	gm.height = 0.10
	gm.radial_segments = 12
	gm.rings = 6
	grip.mesh = gm
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.62, 0.14, 0.12)
	gmat.roughness = 0.5
	grip.material_override = gmat
	grip.position = Vector3(0.0, lever_size.y, 0.0)
	pivot.add_child(grip)
	_apply_pose()


func _apply_pose() -> void:
	if pivot != null:
		pivot.rotation.x = throw_angle if on else -throw_angle


func activate(by: Node = null) -> bool:
	if not enabled:
		return false
	on = not on
	_apply_pose()
	toggled.emit(on)
	interacted.emit(by)
	_save_state()
	return true


func get_state() -> Dictionary:
	return {"on": on, "enabled": enabled}


func apply_state(state: Dictionary) -> void:
	super.apply_state(state)
	on = bool(state.get("on", on))
	_apply_pose()


func qa_complete() -> Dictionary:
	if enabled:
		activate(null)
	return get_state()
