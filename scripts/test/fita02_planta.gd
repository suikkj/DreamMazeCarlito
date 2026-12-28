extends Node
## Diagnóstico: exporta a malha de navegação e os colisores do andar vistos de cima.
##   -- --planta=k --saida=C:/dm-work/f02/planta_k.json     depois: python C:/dm-work/f02/planta.py k

var main: Node
var args := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar()


func _rodar() -> void:
	await get_tree().process_frame
	var b := str(args["planta"])
	main.save.d["aviso"] = true
	main.save.d["abertura"] = true
	main.sem_ameacas = true
	main.dar_tudo_antes_de(b[0])
	await main.trocar_andar(b[0], "")
	var t0 := Time.get_ticks_msec()
	while main.andar.nav != null and not main.andar.nav_pronta() and Time.get_ticks_msec() - t0 < 120000:
		await get_tree().process_frame
	for i in 10:
		await get_tree().physics_frame
	var d := {"pol": [], "col": [], "pontos": {}, "alcance": []}
	var nm: NavigationMesh = main.andar.nav.navigation_mesh if main.andar.nav != null else NavigationMesh.new()
	var vs := nm.get_vertices()
	for i in nm.get_polygon_count():
		var q := []
		for k in nm.get_polygon(i):
			q.append([snappedf(vs[k].x, 0.01), snappedf(vs[k].y, 0.01), snappedf(vs[k].z, 0.01)])
		d["pol"].append(q)
	for s: Node in main.andar.find_children("*", "CollisionShape3D", true, false):
		var c := s as CollisionShape3D
		if c.disabled or not c.shape is BoxShape3D or c.get_parent() is Area3D:
			continue
		var t := (c.shape as BoxShape3D).size
		if t.x > 60.0 or t.z > 60.0:
			continue
		var q := []
		for v: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
			var w := c.global_transform * Vector3(v.x * t.x, 0, v.y * t.z)
			q.append([snappedf(w.x, 0.01), snappedf(w.z, 0.01)])
		d["col"].append([q, snappedf(c.global_position.y - t.y * 0.5, 0.01), snappedf(c.global_position.y + t.y * 0.5, 0.01)])
	for n: String in main.andar.pontos:
		var p: Vector3 = main.andar.pontos[n][0]
		d["pontos"][n] = [p.x, p.y, p.z]
	var f := FileAccess.open(str(args.get("saida", "user://planta.json")), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	print("[PLANTA] polígonos=%d colisores=%d" % [d["pol"].size(), d["col"].size()])
	get_tree().quit()
