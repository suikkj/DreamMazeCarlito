class_name HideSpot
extends Node3D
## Armário/esconderijo do escritório.
##
## O corpo é oco (painéis, não uma caixa sólida) para a câmera em primeira
## pessoa ficar dentro sem clipping. A porta tem pivô e abre antes de a
## câmera entrar; fecha depois. A entrada/saída lógica é imediata; o
## deslocamento suave da câmera fica no PlayerCharacter.

const DOOR_OPEN_DEG := 104.0
const DOOR_TIME := 0.22

var player: PlayerCharacter
var exit_pos := Vector3.ZERO
var exit_yaw := 0.0
var _area: Area3D
var _inside_pos := Vector3.ZERO
var _door_hinge: Node3D
var _door_tween: Tween
var _busy := false


func setup(p: PlayerCharacter, in_pos: Vector3, out_pos: Vector3, out_yaw: float) -> void:
	player = p
	exit_pos = out_pos
	exit_yaw = out_yaw
	_inside_pos = in_pos


func _ready() -> void:
	_build()


func _build() -> void:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.052, 0.061, 0.052)
	metal.roughness = 0.66
	metal.metallic = 0.28
	# Faces internas precisam aparecer: sem isso a câmera dentro do armário
	# enxerga através das paredes.
	metal.cull_mode = BaseMaterial3D.CULL_DISABLED
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.014, 0.017, 0.014)
	dark.roughness = 0.92
	dark.cull_mode = BaseMaterial3D.CULL_DISABLED

	var w := 0.82
	var d := 0.62
	var h := 2.02
	var t := 0.035
	# painéis: fundo, laterais, teto e piso (interior oco)
	_panel(Vector3(w, h, t), Vector3(0, h * 0.5, d * 0.5 - t * 0.5), metal)
	_panel(Vector3(t, h, d), Vector3(-w * 0.5 + t * 0.5, h * 0.5, 0), metal)
	_panel(Vector3(t, h, d), Vector3(w * 0.5 - t * 0.5, h * 0.5, 0), metal)
	_panel(Vector3(w, t, d), Vector3(0, h - t * 0.5, 0), metal)
	_panel(Vector3(w, t, d), Vector3(0, t * 0.5, 0), metal)

	# porta com dobradiça à esquerda, abrindo para fora (-z)
	_door_hinge = Node3D.new()
	_door_hinge.name = "DoorHinge"
	_door_hinge.position = Vector3(-w * 0.5 + 0.015, h * 0.5, -d * 0.5 + 0.012)
	add_child(_door_hinge)
	_panel(Vector3(w - 0.04, h - 0.06, 0.028), Vector3((w - 0.04) * 0.5, 0, 0), metal, _door_hinge)

	# frestas de ventilação na porta
	for i in 3:
		_panel(Vector3(0.30, 0.022, 0.012), Vector3(0.41, 0.52 - 0.06 * float(i), -0.018), dark, _door_hinge)
	# puxador
	_panel(Vector3(0.032, 0.17, 0.032), Vector3(0.70, -0.02, -0.028), dark, _door_hinge)

	# luz mínima interna: o armário é escuro, mas não um buraco preto
	var lamp := OmniLight3D.new()
	lamp.name = "InteriorLamp"
	lamp.light_color = Color(0.72, 0.66, 0.52)
	lamp.light_energy = 0.22
	lamp.omni_range = 1.15
	lamp.omni_attenuation = 1.4
	lamp.position = Vector3(0, 1.72, 0.05)
	lamp.shadow_enabled = false
	add_child(lamp)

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
	s.size = Vector3(0.96, 2.08, 0.92)
	shape.shape = s
	shape.position.y = 1.02
	_area.add_child(shape)
	add_child(_area)


func _panel(size: Vector3, pos: Vector3, mat: Material, parent: Node3D = null) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = mat
	mesh.position = pos
	var host: Node3D = parent if parent != null else self
	host.add_child(mesh)


func _use() -> void:
	if player == null or not is_instance_valid(player) or _busy:
		return
	_busy = true
	if player.hidden:
		_animate_door(true)
		player.exit_hide()
		await get_tree().create_timer(0.64).timeout
		_animate_door(false)
	else:
		_animate_door(true)
		player.enter_hide(_inside_pos, 0.0, exit_pos, exit_yaw)
		await get_tree().create_timer(0.78).timeout
		_animate_door(false)
	_busy = false


func _animate_door(open: bool) -> void:
	if _door_hinge == null:
		return
	if _door_tween != null and _door_tween.is_valid():
		_door_tween.kill()
	_door_tween = create_tween()
	_door_tween.tween_property(
		_door_hinge,
		"rotation:y",
		deg_to_rad(DOOR_OPEN_DEG) if open else 0.0,
		DOOR_TIME
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func is_door_open() -> bool:
	return _door_hinge != null and absf(_door_hinge.rotation.y) > 0.2


func debug_snapshot() -> Dictionary:
	return {
		"inside": _inside_pos,
		"exit": exit_pos,
		"door_open": is_door_open(),
		"busy": _busy,
	}
