extends Interactable3D
## R4b — tampa de laptop com dobradiça (cinemática): fechada (0) deitada sobre
## o teclado; arrastar para cima com E + mouse abre até 105°; toque curto de E
## abre e chama `on_activate` (no Escritório, main.open_laptop — login KALI-OS).
## O painel da tela acende quando a tampa passa de ~20°. Estado: {"angle": rad}.

@export var max_angle: float = deg_to_rad(105.0)
@export var drag_gain: float = 0.010
@export var base_size: Vector3 = Vector3(0.42, 0.025, 0.30)
@export var lid_size: Vector3 = Vector3(0.42, 0.28, 0.016)

var angle: float = 0.0
var pivot: Node3D
var _screen: MeshInstance3D


func _ready() -> void:
	_build()
	super._ready()


func _build() -> void:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.085, 0.085, 0.09)
	metal.metallic = 0.35
	metal.roughness = 0.55
	var base := MeshInstance3D.new()
	var bb := BoxMesh.new()
	bb.size = base_size
	base.mesh = bb
	base.material_override = metal
	base.position = Vector3(0.0, base_size.y * 0.5, 0.0)
	add_child(base)
	# teclado (faixa mais clara) sobre a base
	var keys := MeshInstance3D.new()
	var kb := BoxMesh.new()
	kb.size = Vector3(base_size.x * 0.84, 0.006, base_size.z * 0.55)
	keys.mesh = kb
	var kmat := StandardMaterial3D.new()
	kmat.albedo_color = Color(0.03, 0.03, 0.035)
	kmat.roughness = 0.7
	keys.material_override = kmat
	keys.position = Vector3(0.0, base_size.y + 0.003, 0.035)
	add_child(keys)
	# dobradiça na borda de trás (z negativo) e tampa pivotando em X
	pivot = Node3D.new()
	pivot.name = "LidPivot"
	pivot.position = Vector3(0.0, base_size.y, -base_size.z * 0.46)
	add_child(pivot)
	var lid := MeshInstance3D.new()
	var lb := BoxMesh.new()
	lb.size = lid_size
	lid.mesh = lb
	lid.material_override = metal
	lid.position = Vector3(0.0, lid_size.y * 0.5, 0.0)
	pivot.add_child(lid)
	# tela (quad emissivo) na face que olha o jogador quando aberta
	_screen = MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(lid_size.x * 0.86, lid_size.y * 0.80)
	_screen.mesh = qm
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.05, 0.09, 0.10)
	smat.emission_enabled = true
	smat.emission = Color(0.28, 0.62, 0.72)
	smat.emission_energy_multiplier = 0.55
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_screen.material_override = smat
	_screen.position = Vector3(0.0, lid_size.y * 0.5, lid_size.z * 0.5 + 0.004)
	pivot.add_child(_screen)
	_apply_pose()


func _apply_pose() -> void:
	if pivot != null:
		# fechada: deitada para a frente (+Z); aberta: em pé, inclinada 15° atrás
		pivot.rotation.x = PI * 0.5 - angle
	if _screen != null:
		_screen.visible = angle > deg_to_rad(20.0)


func prompt_text() -> String:
	if display_name.strip_edges() == "":
		return "E abrir"
	return "%s · E %s" % [display_name, verb]


func begin_drag(_by: Node = null) -> void:
	pass


func drag(rel: Vector2, _by: Node = null) -> void:
	if not enabled:
		return
	angle = clampf(angle - rel.y * drag_gain, 0.0, max_angle)
	_apply_pose()


func end_drag() -> void:
	_save_state()


func activate(by: Node = null) -> bool:
	if not enabled:
		return false
	angle = max_angle
	_apply_pose()
	if on_activate.is_valid():
		on_activate.call()
	interacted.emit(by)
	_save_state()
	return true


func get_state() -> Dictionary:
	return {"angle": angle, "enabled": enabled}


func apply_state(state: Dictionary) -> void:
	super.apply_state(state)
	angle = clampf(float(state.get("angle", 0.0)), 0.0, max_angle)
	_apply_pose()


func qa_complete() -> Dictionary:
	if enabled and angle < max_angle * 0.5:
		angle = max_angle
		_apply_pose()
		_save_state()
	return get_state()
