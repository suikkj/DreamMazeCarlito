class_name ThreatDirector
extends Node
## Ponto único de eventos de ameaça para a IA e para as mecânicas.
## Não combate. O ElePresence escuta este diretor; o player/Rewind/Mic emitem.

signal heard_noise(position: Vector3, loudness: float)
signal saw_player


func _ready() -> void:
	add_to_group("threat_director")


func emit_noise(position: Vector3, loudness: float) -> void:
	heard_noise.emit(position, clampf(loudness, 0.0, 1.5))


func report_sight() -> void:
	saw_player.emit()
