class_name Fita01Save
extends Fita02Save
## Save da Fita 01 nova (Tomada 40). Arquivo próprio: não toca no dreammaze_save.json nem no da Fita 02.

const ARQ := "user://dreammaze_fita01t40.json"


func _init() -> void:
	caminho = ARQ
	d = _vazio()


func _vazio() -> Dictionary:
	var n := Fita02Save.novo()
	n["quintal"] = []             # números das cenas do quintal já gravadas por cima, na ordem em que se foram
	n["aviso"] = true             # o aviso de conteúdo é da área de trabalho; esta fita começa direto na van
	return n


static func gravado() -> bool:
	return FileAccess.file_exists(ARQ)


## "" sem gravação | "em curso" | "parou aqui" (chegou ao fim do que já está gravado)
static func situacao() -> String:
	if not gravado():
		return ""
	var s := Fita01Save.new()
	if not s.carregar():
		return ""
	return "parou aqui" if s.d["marcas"].has("fim_do_trecho") else "em curso"


static func limpar() -> void:
	for c: String in [ARQ, ARQ + ".tmp"]:
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(c))
