extends Node3D
## R6 — caixa de música física: 5 teclas de pressão (`push_button.gd`) numa
## fileira no frontal da mesa (y 0,68; z 1,80 — abaixo da hit area legada
## `hit_music_box`, para o story continuar abrindo o teclado de texto).
## A sequência 3-1-4-2-5 (partitura + móbile) destrava: emite `unlocked`.
## Tecla errada zera a sequência e emite `reset`.

signal unlocked
signal reset

@export var sequence: Array[int] = [3, 1, 4, 2, 5]
@export var key_count: int = 5
@export var spacing: float = 0.11

var keys: Array = []
var input: Array[int] = []
var solved: bool = false


func _ready() -> void:
	_build()


func _build() -> void:
	var pb_script: Script = load("res://scripts/interact/push_button.gd")
	for i in range(key_count):
		var num := i + 1
		var k: Variant = pb_script.new()
		k.name = "MusicKey%d" % num
		k.set("interact_id", "music_key_%d" % num)
		k.set("state_key", "")
		k.set("display_name", "tecla %d" % num)
		k.set("verb", "pressionar")
		k.set("press_depth", 0.018)
		add_child(k)
		k.set("position", Vector3((i - (key_count - 1) * 0.5) * spacing, 0.0, 0.0))
		var ha: Area3D = k.call("add_hit_area", Vector3(0.055, 0.062, 0.55), Vector3(0.0, 0.0, 0.30))
		ha.name = "hit_music_key_%d" % num
		var n2 := num
		k.connect("pressed", func() -> void: _on_key(n2))
		keys.append(k)


func _on_key(num: int) -> void:
	Audio.play_sfx("music_box_%d" % num, -10.0)
	if solved:
		return
	input.append(num)
	var seq: Array = sequence
	var ok := true
	for i in range(input.size()):
		if i >= seq.size() or input[i] != int(seq[i]):
			ok = false
			break
	if not ok:
		input.clear()
		reset.emit()
		return
	if input.size() == seq.size():
		solved = true
		unlocked.emit()


func qa_complete() -> Dictionary:
	return {"input": input.duplicate(), "solved": solved, "sequence": sequence.duplicate()}
