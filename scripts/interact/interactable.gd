class_name Interactable3D
extends Node3D
## Base dos interativos físicos (R0 — Fundação do plano de realismo).
## O `interact()` legado continua funcionando; os objetos novos estendem esta
## classe e registram uma área na layer 4 com add_hit_area() (meta
## "interactable" = self). O jogador reconhece a área pelo raio (mesma layer 4)
## e mostra o prompt v5: "nome · E verbo".
## Estado persistente: WorldState (autoload) sob `state_key` (padrão: interact_id).

signal interacted(by: Node)
signal state_changed(state: Dictionary)

@export var interact_id: String = ""
@export var display_name: String = ""
@export var verb: String = "examinar"
@export var enabled: bool = true
@export var highlight: bool = false
@export var state_key: String = ""

var on_activate: Callable


func _ready() -> void:
	if state_key == "":
		state_key = interact_id
	add_to_group("interactable3d")
	var ws := get_node_or_null("/root/WorldState")
	if ws != null and state_key != "" and ws.has_state(state_key):
		apply_state(ws.get_state(state_key))


func prompt_text() -> String:
	if display_name.strip_edges() == "":
		return "E " + verb
	return "%s · E %s" % [display_name, verb]


## Área de colisão invisível na layer 4 (a mesma dos interatos antigos), com o
## meta que o raio do jogador lê. Devolve a área criada.
func add_hit_area(size: Vector3, offset: Vector3 = Vector3.ZERO) -> Area3D:
	var a := Area3D.new()
	a.name = "HitArea"
	a.position = offset
	a.collision_layer = 4
	a.collision_mask = 0
	a.monitoring = false
	a.monitorable = true
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(maxf(size.x, 0.05), maxf(size.y, 0.05), maxf(size.z, 0.05))
	cs.shape = sh
	a.add_child(cs)
	a.set_meta("interactable", self)
	add_child(a)
	return a


func activate(by: Node = null) -> bool:
	if not enabled:
		return false
	if on_activate.is_valid():
		on_activate.call(by)
	interacted.emit(by)
	_save_state()
	return true


func get_state() -> Dictionary:
	return {"enabled": enabled, "highlight": highlight}


func apply_state(state: Dictionary) -> void:
	enabled = bool(state.get("enabled", enabled))
	highlight = bool(state.get("highlight", highlight))
	state_changed.emit(state)


func _save_state() -> void:
	var ws := get_node_or_null("/root/WorldState")
	if ws != null and state_key != "":
		ws.set_state(state_key, get_state())
	state_changed.emit(get_state())


## Ponto de entrada dos testes headless (R1/R2): ativa sem input e devolve o
## estado resultante. Subclasses podem sobrescrever para exercitar o gesto.
func qa_complete() -> Dictionary:
	if enabled:
		activate(null)
	return get_state()
