class_name HideSpot
extends Node3D
## Armário/esconderijo mínimo do M0.
## O jogador entra com E, a câmera fica dentro do armário e C segura a
## respiração; E sai. A luz/porta são geometria simples, não um asset final.

var player: PlayerCharacter
var exit_pos := Vector3.ZERO
var exit_yaw := 0.0
var _area: Area3D
var _inside_pos := Vector3.ZERO


func setup(p: PlayerCharacter, in_pos: Vector3, out_pos: Vector3, out_yaw: float) -> void:
	player = p
	exit_pos = out_pos
	exit_yaw = out_yaw
	_inside_pos = in_pos


func _ready() -> void:
	_build()


func _build() -> void:
	var body := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.82, 2.02, 0.62)
	body.mesh = box
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.055, 0.065, 0.055)
	metal.roughness = 0.62
	metal.metallic = 0.35
	body.material_override = metal
	body.position.y = 1.01
	add_child(body)

	var door := MeshInstance3D.new()
	var door_box := BoxMesh.new()
	door_box.size = Vector3(0.76, 1.92, 0.025)
	door.mesh = door_box
	door.material_override = metal
	door.position = Vector3(0, 1.01, -0.33)
	add_child(door)

	var vent := MeshInstance3D.new()
	var vent_box := BoxMesh.new()
	vent_box.size = Vector3(0.42, 0.03, 0.012)
	vent.mesh = vent_box
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.015, 0.018, 0.015)
	dark.roughness = 0.9
	vent.material_override = dark
	vent.position = Vector3(0, 1.52, -0.345)
	add_child(vent)

	var handle := MeshInstance3D.new()
	var handle_mesh := BoxMesh.new()
	handle_mesh.size = Vector3(0.035, 0.16, 0.035)
	handle.mesh = handle_mesh
	handle.material_override = dark
	handle.position = Vector3(0.27, 1.02, -0.35)
	add_child(handle)

	_area = Area3D.new()
	_area.name = "Interaction"
	_area.collision_layer = 4
	_area.collision_mask = 0
	_area.monitoring = true
	_area.input_ray_pickable = true
	_area.set_meta("interaction", {
		"prompt": "ESCONDER-SE",
		"on_use": Callable(self, "_use"),
		"enabled": true,
	})
	var shape := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(0.92, 2.08, 0.76)
	shape.shape = s
	shape.position.y = 1.02
	_area.add_child(shape)
	add_child(_area)


func _use() -> void:
	if player == null:
		return
	if player.hidden:
		player.exit_hide()
	else:
		player.enter_hide(_inside_pos, 0.0, exit_pos, exit_yaw)
