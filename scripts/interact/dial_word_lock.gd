extends Node3D
## R5 — cadeado de discos de LETRAS (gira letra a letra, A–Z). Cada disco é um
## `grab_rotary.gd` com um Label3D billboard mostrando a letra atual; uma volta
## completa = 26 letras. Quando os discos formam `word` (MINERVA / PERDICAO),
## emite `unlocked`. Estado dos discos no WorldState (`state_prefix` + "_wheel_N").

signal unlocked

@export var word: String = "MINERVA"
@export var id_prefix: String = "crypto"
@export var drag_gain: float = 0.012
@export var wheel_radius: float = 0.058
@export var wheel_color: Color = Color(0.42, 0.34, 0.16)

const ALPHABET := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

var wheels: Array = []
var letters: Array = []
var labels: Array = []
var solved: bool = false


func _ready() -> void:
	_build()


func _build() -> void:
	var n := word.length()
	var spacing := 0.13
	var body_w := maxf(0.50, n * spacing + 0.10)
	var plate := MeshInstance3D.new()
	var pb := BoxMesh.new()
	pb.size = Vector3(body_w, 0.20, 0.05)
	plate.mesh = pb
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.07, 0.07, 0.08)
	mat.metallic = 0.65
	mat.roughness = 0.42
	plate.material_override = mat
	add_child(plate)
	var trim := MeshInstance3D.new()
	var tb := BoxMesh.new()
	tb.size = Vector3(body_w + 0.04, 0.03, 0.06)
	trim.mesh = tb
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.62, 0.48, 0.22)
	tmat.metallic = 0.85
	tmat.roughness = 0.32
	trim.material_override = tmat
	trim.position = Vector3(0.0, 0.10, 0.0)
	add_child(trim)
	var rv_script: Script = load("res://scripts/interact/grab_rotary.gd")
	for i in range(n):
		var w: Variant = rv_script.new()
		w.name = "Dial%s%d" % [id_prefix.capitalize(), i]
		w.set("interact_id", "%s_dial_%d" % [id_prefix, i])
		w.set("state_key", "%s_wheel_%d" % [id_prefix, i])
		w.set("display_name", "disco %d" % (i + 1))
		w.set("verb", "girar")
		w.set("wheel_color", wheel_color if i % 2 == 0 else Color(0.54, 0.45, 0.22))
		w.set("wheel_radius", wheel_radius)
		w.set("drag_gain", drag_gain)
		add_child(w)
		w.set("position", Vector3((i - (n - 1) * 0.5) * spacing, 0.0, 0.065))
		var ha: Area3D = w.call("add_hit_area", Vector3(0.115, 0.13, 0.12), Vector3.ZERO)
		ha.name = "hit_dial_%s_%d" % [id_prefix, i]
		var lbl := Label3D.new()
		lbl.text = "A"
		lbl.font_size = 48
		lbl.pixel_size = 0.0016
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.modulate = Color(0.95, 0.86, 0.62)
		lbl.outline_size = 6
		lbl.outline_modulate = Color(0.05, 0.04, 0.03)
		lbl.position = Vector3(0.0, 0.0, 0.09)
		w.add_child(lbl)
		var idx := i
		w.connect("turned", func(_ang: float) -> void: _on_dial_turned(idx))
		wheels.append(w)
		labels.append(lbl)
		letters.append(letter_of(float(w.get("turns"))))
	_update_labels()
	_check()


func letter_of(turns: float) -> String:
	var idx := posmod(roundi(turns / TAU * 26.0), 26)
	return ALPHABET.substr(idx, 1)


func word_now() -> String:
	var s := ""
	for c in letters:
		s += str(c)
	return s


func _update_labels() -> void:
	for i in range(labels.size()):
		var lbl: Label3D = labels[i] as Label3D
		if lbl != null:
			lbl.text = str(letters[i])


func _on_dial_turned(idx: int) -> void:
	var w: Variant = wheels[idx]
	letters[idx] = letter_of(float(w.get("turns")))
	_update_labels()
	_check()


func _check() -> void:
	if solved:
		return
	if word_now() == word:
		solved = true
		unlocked.emit()


func qa_complete() -> Dictionary:
	return {"letters": "".join(PackedStringArray(letters)), "word": word_now(), "solved": solved}
