extends SceneTree

func _init() -> void:
	var lib = load("res://scripts/asset_library.gd")
	for key in lib.MODELS.keys():
		var size: Vector3 = lib.model_size(key)
		print("%s\t%s" % [key, size])
	quit()
