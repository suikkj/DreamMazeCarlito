extends Node3D
## R4 — cadeado de 4 rodas físico (gaveta Voltorn dos Achados). Quatro rodas
## `grab_rotary` (arrastar com E + mouse gira; cada volta completa = 10 dígitos)
## num corpo metálico com aro dourado. Quando as rodas formam `code` (0712) a
## haste salta, emite `unlocked` e o main abre a gaveta (mesma via do teclado).
## Estado de cada roda fica no WorldState (`achados/lock_wheel_N`).

signal unlocked

@export var code: String = "0712"
@export var wheel_count: int = 4
@export var drag_gain: float = 0.012
@export var body_width: float = 0.70
@export var wheel_radius: float = 0.065
@export var wheel_color: Color = Color(0.42, 0.34, 0.16)

var wheels: Array = []
var digits: Array[int] = []
var solved: bool = false


func _ready() -> void:
	_build()


func _build() -> void:
	var plate := MeshInstance3D.new()
	var pb := BoxMesh.new()
	var wh := 0.20
	pb.size = Vector3(body_width, wh, 0.05)
	plate.mesh = pb
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.07, 0.07, 0.08)
	mat.metallic = 0.65
	mat.roughness = 0.42
	plate.material_override = mat
	add_child(plate)
	var trim := MeshInstance3D.new()
	var tb := BoxMesh.new()
	tb.size = Vector3(body_width + 0.04, 0.03, 0.06)
	trim.mesh = tb
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.62, 0.48, 0.22)
	tmat.metallic = 0.85
	tmat.roughness = 0.32
	trim.material_override = tmat
	trim.position = Vector3(0.0, wh * 0.5, 0.0)
	add_child(trim)
	var rv_script: Script = load("res://scripts/interact/grab_rotary.gd")
	var spacing := 0.155
	for i in range(wheel_count):
		var w: Variant = rv_script.new()
		w.name = "LockWheel%d" % i
		w.set("interact_id", "lock_wheel_%d" % i)
		w.set("state_key", "achados/lock_wheel_%d" % i)
		w.set("display_name", "roda %d" % (i + 1))
		w.set("verb", "girar")
		w.set("wheel_color", wheel_color if i % 2 == 0 else Color(0.54, 0.45, 0.22))
		w.set("wheel_radius", wheel_radius)
		w.set("drag_gain", drag_gain)
		add_child(w)
		w.set("position", Vector3((i - (wheel_count - 1) * 0.5) * spacing, 0.0, 0.065))
		var ha: Area3D = w.call("add_hit_area", Vector3(0.12, 0.13, 0.12), Vector3.ZERO)
		ha.name = "hit_lock_wheel_%d" % i
		var idx := i
		w.connect("turned", func(_ang: float) -> void: _on_wheel_turned(idx))
		wheels.append(w)
		digits.append(digit_of(float(w.get("turns"))))
	_check()


func digit_of(turns: float) -> int:
	return posmod(roundi(turns / TAU * 10.0), 10)


func code_now() -> String:
	var s := ""
	for d in digits:
		s += str(d)
	return s


func _on_wheel_turned(idx: int) -> void:
	var w: Variant = wheels[idx]
	digits[idx] = digit_of(float(w.get("turns")))
	_check()


func _check() -> void:
	if solved:
		return
	if code_now() == code:
		solved = true
		unlocked.emit()


func qa_complete() -> Dictionary:
	return {"digits": digits.duplicate(), "solved": solved, "code": code_now()}
