extends Interactable3D
## R6 — tecla física de pressão (afunda ao apertar e volta). Usada nas 5 teclas
## da caixa de música da Enfermaria (controller `music_box_keys.gd`). O corpo
## visual é uma peça metálica pequena; `activate` anima o afundamento em z e
## emite `pressed` para o controller da sequência.

signal pressed

@export var press_depth: float = 0.018
@export var key_size: Vector3 = Vector3(0.05, 0.05, 0.04)
@export var key_color: Color = Color(0.62, 0.50, 0.26)

var _visual: MeshInstance3D
var _busy: bool = false


func _ready() -> void:
	_build()
	super._ready()


func _build() -> void:
	_visual = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = key_size
	_visual.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = key_color
	mat.metallic = 0.75
	mat.roughness = 0.34
	_visual.material_override = mat
	add_child(_visual)


func prompt_text() -> String:
	if display_name.strip_edges() == "":
		return "E pressionar"
	return "%s · E %s" % [display_name, verb]


func activate(by: Node = null) -> bool:
	if not enabled or _busy:
		return false
	_busy = true
	if _visual != null:
		var tw := create_tween()
		tw.tween_property(_visual, "position:z", -press_depth, 0.06)
		tw.tween_property(_visual, "position:z", 0.0, 0.10)
		tw.tween_callback(func() -> void: _busy = false)
	else:
		_busy = false
	pressed.emit()
	interacted.emit(by)
	return true


func qa_complete() -> Dictionary:
	if enabled and not _busy:
		activate(null)
	return {"enabled": enabled}
