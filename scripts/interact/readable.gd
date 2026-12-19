extends Interactable3D
## R1 — papel / livro que se pega e se segura na frente da câmera. No kit
## isolado, E lê: incrementa `reads`, emite `read_done(document_id, reads)` e
## salva {"reads": n}. O leitor v5 (note_reader) pode ser aberto pelo callback
## do objeto no jogo real.

signal read_done(document_id: String, reads: int)

@export var document_id: String = ""
@export var reads: int = 0


func _ready() -> void:
	_build()
	super._ready()


func _build() -> void:
	var paper := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(0.30, 0.42, 0.015)
	paper.mesh = pm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.80, 0.74, 0.58)
	mat.roughness = 0.85
	mat.metallic = 0.0
	paper.material_override = mat
	paper.position = Vector3(0.0, 0.21, 0.0)
	paper.rotation.x = deg_to_rad(-12.0)
	add_child(paper)


func activate(by: Node = null) -> bool:
	if not enabled:
		return false
	reads += 1
	read_done.emit(document_id, reads)
	interacted.emit(by)
	_save_state()
	return true


func get_state() -> Dictionary:
	return {"reads": reads, "enabled": enabled}


func apply_state(state: Dictionary) -> void:
	super.apply_state(state)
	reads = int(state.get("reads", reads))


func qa_complete() -> Dictionary:
	if enabled:
		activate(null)
	return get_state()
