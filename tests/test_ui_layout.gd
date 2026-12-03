extends SceneTree
## Teste de layout do HUD em três resoluções. Roda sem display.
## Uso: godot --headless --path . --script res://tests/test_ui_layout.gd

const SIZES: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1920, 1080),
	Vector2i(2560, 1080),
]


func _initialize() -> void:
	var failures := 0
	for size in SIZES:
		var vp := SubViewport.new()
		vp.size = size
		root.add_child(vp)
		var hud := Hud.new()
		vp.add_child(hud)
		await process_frame
		await process_frame
		var screen := Rect2(Vector2.ZERO, Vector2(size))
		var checked := 0
		for node in hud.find_children("*", "Control", true, false):
			var c := node as Control
			if c == null or not c.is_visible_in_tree():
				continue
			var r := c.get_global_rect()
			if r.size.x <= 0.0 or r.size.y <= 0.0:
				continue
			checked += 1
			if not screen.encloses(r):
				failures += 1
				push_error("HUD off-screen at %s: %s -> %s" % [size, c.get_path(), r])
		print("[UI] %s: %d controls checked" % [size, checked])
		vp.free()
	print("[UI] failures=%d" % failures)
	quit(1 if failures > 0 else 0)
