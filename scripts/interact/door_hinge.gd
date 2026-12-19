extends Interactable3D
## R3 — porta com dobradiça física (opção A do plano): a folha gira até ~35°
## arrastando com E + mouse e revela o vestíbulo escuro atrás; ao cruzar 65%
## do curso o mundo é carregado (fade curto em main.goto_location). Toque curto
## de E abre em animação (acessibilidade). Portas trancadas/barradas não giram:
## o `_door_use` do world_builder sacode a folha e avisa o motivo.
## O interato legado da porta vira uma HitArea `hit_door_<target>_<label>`.

@export var custom_prompt: String = ""
@export var max_angle: float = deg_to_rad(35.0)
@export var drag_gain: float = 0.0045
@export var locked: bool = false
@export var gesture_sfx: String = "gesture_door"
@export var gesture_min_angle: float = 0.06

var leaf: Node3D
var angle: float = 0.0
var _drag_t0: int = 0
var _drag_a0: float = 0.0
var last_gesture_speed: float = 0.0
var on_drag_open: Callable
var _returning: bool = false


func prompt_text() -> String:
	if custom_prompt != "":
		return custom_prompt
	if display_name.strip_edges() == "":
		return "E abrir"
	return "%s · E abrir" % display_name


func _apply_angle() -> void:
	if leaf != null and is_instance_valid(leaf):
		leaf.rotation.y = -angle


func begin_drag(_by: Node = null) -> void:
	_drag_t0 = Time.get_ticks_msec()
	_drag_a0 = angle
	_returning = false


func drag(rel: Vector2, _by: Node = null) -> void:
	if not enabled or locked:
		return
	angle = clampf(angle + rel.x * drag_gain, 0.0, max_angle)
	_apply_angle()


func end_drag() -> void:
	# R8: som do gesto pela velocidade (porta rápida bate, lenta range)
	var moved := absf(angle - _drag_a0)
	var elapsed := maxf(float(Time.get_ticks_msec() - _drag_t0) / 1000.0, 0.01)
	last_gesture_speed = moved / elapsed
	if gesture_sfx != "" and moved > gesture_min_angle and not locked:
		Audio.play_sfx(gesture_sfx, -20.0 + clampf(last_gesture_speed * 3.0, 0.0, 8.0), clampf(0.82 + last_gesture_speed * 0.25, 0.8, 1.4))
	if locked or not enabled:
		angle = 0.0
		_apply_angle()
		return
	if angle >= max_angle * 0.97:
		if on_drag_open.is_valid():
			on_drag_open.call()
		return
	# soltou antes de abrir: a folha volta devagar para o batente
	var target_angle := angle
	angle = 0.0
	var lv := leaf
	if lv != null and is_instance_valid(lv):
		_returning = true
		var tw := lv.create_tween()
		tw.tween_property(lv, "rotation:y", 0.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void:
			if target_angle >= 0.0:
				_returning = false)


func activate(by: Node = null) -> bool:
	if not enabled:
		return false
	if on_activate.is_valid():
		# o callback do construtor é um lambda sem parâmetros (func() -> void)
		on_activate.call()
	interacted.emit(by)
	return true


func get_state() -> Dictionary:
	return {"angle": angle, "enabled": enabled}


func apply_state(state: Dictionary) -> void:
	super.apply_state(state)
	angle = clampf(float(state.get("angle", 0.0)), 0.0, max_angle)
	_apply_angle()


func qa_complete() -> Dictionary:
	if enabled and not locked and on_activate.is_valid():
		on_activate.call()
	return get_state()
