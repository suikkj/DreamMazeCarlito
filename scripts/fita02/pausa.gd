class_name Fita02Pausa
extends AsFitasPause
## A pausa da Fita 01 com os dados da Fita 02.

var main: Node


func _refresh_meta() -> void:
	if _meta == null or main == null:
		return
	var s: Dictionary = main.save.d
	var seg := int(s["tempo"])
	var onde := str(Fita02Dados.sala(main.sala).get("nome", "")).to_lower()
	_meta.text = "fita 02 · oribela narciso%s · %d:%02d:%02d" % [" · " + onde if onde != "" else "", seg / 3600, (seg / 60) % 60, seg % 60]
	if _obj_lbl != null:
		_obj_lbl.text = str(s["objetivo"])
		_obj_lbl.visible = _obj_lbl.text != ""
