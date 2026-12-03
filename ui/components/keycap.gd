class_name Keycap
extends Label
## Tecla/ação no estilo da fita. Troca o glifo quando houver suporte a gamepad.

@export var key_text := "E"


func _ready() -> void:
	theme_type_variation = &"Keycap"
	text = "[ %s ]" % key_text
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_key(value: String) -> void:
	key_text = value
	text = "[ %s ]" % value
