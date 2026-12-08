class_name StoryEvents
extends Node
## Gatilhos de roteiro determinísticos (local/objetivo), sem RNG.
##
## A tabela vive em res://data/story_events.json. Cada evento tem:
##   id, action, once, enabled, location, objective_contains, payload
## O main registra handlers por ação; este nó só decide QUANDO disparar.
## Não é um sistema de missões: é o mínimo para que spawns e sustos sejam
## autorais e reproduzíveis, em vez de sorteio por frame.

signal event_fired(event: Dictionary)

const TABLE_PATH := "res://data/story_events.json"
const KNOWN_ACTIONS := [
	"enemy_spawn", "enemy_activate", "enemy_dormant", "enemy_teleport",
	"noise", "subtitle", "flag", "clear_enemy",
]

var events: Array = []
var fired: Dictionary = {}
var enabled := true


func _ready() -> void:
	load_table()


func load_table(path := TABLE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		push_warning("StoryEvents: tabela ausente em %s" % path)
		events = []
		return false
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("StoryEvents: JSON inválido em %s" % path)
		events = []
		return false
	var list: Variant = parsed.get("events", [])
	if typeof(list) != TYPE_ARRAY:
		push_error("StoryEvents: 'events' precisa ser array")
		events = []
		return false
	events = list
	var errors := validate()
	for e in errors:
		push_error("StoryEvents: %s" % e)
	return errors.is_empty()


func set_table(list: Array) -> void:
	events = list
	fired.clear()


func validate() -> Array[String]:
	var errors: Array[String] = []
	var seen: Dictionary = {}
	for i in events.size():
		var raw: Variant = events[i]
		if typeof(raw) != TYPE_DICTIONARY:
			errors.append("evento %d não é dicionário" % i)
			continue
		var ev: Dictionary = raw
		var id := str(ev.get("id", ""))
		if id == "":
			errors.append("evento %d sem id" % i)
		elif seen.has(id):
			errors.append("id duplicado: %s" % id)
		seen[id] = true
		var action := str(ev.get("action", ""))
		if not KNOWN_ACTIONS.has(action):
			errors.append("%s: ação desconhecida '%s'" % [id, action])
		if not ev.has("location") and not ev.has("objective_contains"):
			errors.append("%s: sem local nem objetivo (gatilho ambíguo)" % id)
		if ev.has("location") and str(ev.get("location", "")) == "":
			errors.append("%s: location vazia" % id)
	return errors


func reset_session() -> void:
	fired.clear()


func notify_location(location: String, objective := "") -> void:
	_dispatch(location, objective)


func notify_objective(objective: String) -> void:
	_dispatch("", objective)


func trigger(id: String, location := "", objective := "") -> bool:
	for raw in events:
		var ev: Dictionary = raw
		if str(ev.get("id", "")) == id:
			if _is_done(ev):
				return false
			_fire(ev, location, objective)
			return true
	return false


func _dispatch(location: String, objective: String) -> void:
	for raw in events:
		var ev: Dictionary = raw
		if not bool(ev.get("enabled", true)):
			continue
		if _is_done(ev):
			continue
		var loc := str(ev.get("location", ""))
		if loc != "" and loc != location:
			continue
		var want_obj := str(ev.get("objective_contains", "")).to_upper()
		if want_obj != "" and not objective.to_upper().contains(want_obj):
			continue
		_fire(ev, location, objective)


func _is_done(ev: Dictionary) -> bool:
	if not bool(ev.get("once", true)):
		return false
	return fired.has(str(ev.get("id", "")))


func _fire(ev: Dictionary, location: String, objective: String) -> void:
	var id := str(ev.get("id", ""))
	if bool(ev.get("once", true)):
		fired[id] = true
	var out := ev.duplicate(true)
	out["_location"] = location
	out["_objective"] = objective
	event_fired.emit(out)


func debug_snapshot() -> Dictionary:
	return {"events": events.size(), "fired": fired.keys(), "enabled": enabled}
