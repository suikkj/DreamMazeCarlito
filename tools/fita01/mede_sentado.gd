extends SceneTree
# mede_sentado.gd   onde ficam quadril, pés e cabeça na pose sentada (metros, no espaço da raiz)
func _init() -> void:
	_v.call_deferred()


func _v() -> void:
	await process_frame
	for q: Array in [["estatua_1", 1.0], ["estatua_2", 1.0], ["estatua_3", 1.0], ["estatua_4", 1.0], ["jerico", 0.965], ["exp3", 0.915], ["aurora", 1.0]]:
		var c := ""
		for p: String in ["res://assets/fita02/bonecos/cri_%s.glb", "res://assets/fita02/mod/cri_%s.glb", "res://assets/fita02/cri/cri_%s.glb"]:
			if ResourceLoader.exists(p % q[0]):
				c = p % q[0]
		if c == "":
			print(q[0], " sem arquivo")
			continue
		var n := (load(c) as PackedScene).instantiate() as Node3D
		n.scale = Vector3.ONE * float(q[1])
		root.add_child(n)
		var es: Skeleton3D
		for e: Skeleton3D in n.find_children("*", "Skeleton3D", true, false):
			es = e
		var ap := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
		print(q[0], " ", c, " ", ap.get_animation_list())
		if false:
			ap.play("sentado", 0.0)
			ap.seek(0.3, true)
			await process_frame
			ap.seek(0.3, true)
		var o := ""
		for b: String in ["quadril", "bacia", "pelve", "raiz", "coxa_E", "canela_E", "pe_E", "peito", "cabeca", "mao_E"]:
			var i := es.find_bone(b)
			if i >= 0:
				var g := es.global_transform * es.get_bone_global_pose(i)
				o += "  %s=(%.2f %.2f %.2f)" % [b, g.origin.x, g.origin.y, g.origin.z]
		print(o)
		if q[0] == "jerico":
			var nomes := []
			for i in es.get_bone_count():
				nomes.append(es.get_bone_name(i))
			print(nomes)
		n.queue_free()
	quit()
