extends Node
## Compila os scripts do jogo e dos testes com os autoloads de pé e sai. Código 1 se algum falhar. Leva segundos.
##   bash C:/dm-work/f02/compila.sh

func _ready() -> void:
	var ruins := 0
	var n := 0
	var pilha: Array[String] = ["res://scripts"]
	while not pilha.is_empty():
		var d: String = pilha.pop_back()
		for s in DirAccess.get_directories_at(d):
			pilha.append(d + "/" + s)
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				n += 1
				var g := load(d + "/" + f) as GDScript
				if g == null or not g.can_instantiate():
					ruins += 1
					print("[COMPILA] FALHOU ", d + "/" + f)
	print("[COMPILA] %d scripts, %d com erro" % [n, ruins])
	get_tree().quit(1 if ruins > 0 else 0)
