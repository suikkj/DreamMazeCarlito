extends Node
## Mundo persistente (R0 do plano de realismo): estados de mecanismos e
## interativos físicos, {chave: dicionário}. Espelhado em Game.run["world_state"]
## e gravado junto com o save (user://dreammaze_save.json). Saves antigos (sem o
## campo) são convertidos a partir das flags legadas em migrate_legacy().

var states: Dictionary = {}


func get_state(key: String, default: Dictionary = {}) -> Dictionary:
	if states.has(key) and states[key] is Dictionary:
		return (states[key] as Dictionary).duplicate(true)
	return default.duplicate(true)


func set_state(key: String, value: Dictionary) -> void:
	if key == "":
		return
	states[key] = value.duplicate(true)
	_sync()


func has_state(key: String) -> bool:
	return states.has(key)


func erase_state(key: String) -> void:
	states.erase(key)
	_sync()


func clear() -> void:
	states.clear()
	_sync()


func to_dict() -> Dictionary:
	return states.duplicate(true)


func from_dict(data: Variant) -> void:
	states.clear()
	if data is Dictionary:
		for k: Variant in (data as Dictionary).keys():
			var v: Variant = (data as Dictionary)[k]
			if v is Dictionary:
				states[str(k)] = (v as Dictionary).duplicate(true)
	_sync()


func _sync() -> void:
	var g := get_node_or_null("/root/Game")
	if g == null:
		return
	var runv: Variant = g.get("run")
	if runv is Dictionary:
		(runv as Dictionary)["world_state"] = states.duplicate(true)


## Converte as flags dos saves antigos para o estado físico novo. Só cria
## chaves que ainda não existam (nunca sobrescreve estado já salvo).
func migrate_legacy(flags: Dictionary, _from_version: int = 0) -> void:
	if bool(flags.get("fuses_inserted", false)):
		for i in range(3):
			var k := "maquinas/fuse_slot_%d" % i
			if not states.has(k):
				states[k] = {"ocupado": true, "item": "fusivel_%d" % (i + 1)}
		if not states.has("maquinas/fuse_panel"):
			states["maquinas/fuse_panel"] = {"fuses": 3, "energizado": true}
	if bool(flags.get("valves_done", false)):
		for vn: String in ["maquinas/valve_C", "maquinas/valve_A", "maquinas/valve_B"]:
			if not states.has(vn):
				states[vn] = {"angle": 720.0, "done": true}
		if not states.has("maquinas/valves"):
			states["maquinas/valves"] = {"ordem": ["C", "A", "B"], "done": true}
	if bool(flags.get("music_box_open", false)):
		if not states.has("enfermaria/music_box"):
			states["enfermaria/music_box"] = {"open": true, "tocando": true}
	if bool(flags.get("candles_done", false)):
		if not states.has("capela/velas"):
			states["capela/velas"] = {"ordem": ["agaleon", "piedade", "perdicao"], "done": true}
	if bool(flags.get("drawer_open", false)):
		if not states.has("arquivo/gaveta"):
			states["arquivo/gaveta"] = {"open": true}
	if bool(flags.get("memory_done", false)):
		if not states.has("quarto/memory_bench"):
			states["quarto/memory_bench"] = {"done": true}
	_sync()
