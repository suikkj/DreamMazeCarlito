class_name Fita01Pausa
extends Fita02Pausa
## A pausa com os dados da Fita 01 nova.


func _refresh_meta() -> void:
	super()
	if _meta == null or main == null:
		return
	var onde := str(Fita02Dados.sala(main.sala).get("nome", "")).to_lower()
	_meta.text = "fita 01 · carlito pascoal · tomada 40%s · 20:51" % (" · " + onde if onde != "" else "")
