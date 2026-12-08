extends SceneTree
## Carrega o save b722 copiado para o APPDATA isolado, sem gravar por cima.
## Uso: godot --headless --path . --script res://tests/test_b722_load.gd

func _initialize() -> void:
	var game_script: Script = load("res://scripts/game.gd")
	var game: Node = game_script.new()
	root.add_child(game)
	await process_frame
	var ok: bool = game.load_run()
	var seed_value := int(game.run.get("seed", 0)) if ok else 0
	var version := int(game.run.get("version", 0)) if ok else 0
	var deaths := int(game.run.get("deaths", 0)) if ok else 0
	var location := str(game.run.get("flags", {}).get("location", "")) if ok else ""
	print("[B722] ok=%s version=%s seed=%s deaths=%s loc=%s" % [ok, version, seed_value, deaths, location])
	quit(0 if ok and version == 2 else 1)
