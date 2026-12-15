extends SceneTree
## Converte as animações do drifter.gltf (Deadlock, exportado pelo Source2Viewer)
## em JSON de chaves por osso: {clips:{nome:{length, tracks:{osso:{rot|pos:[[t,x,y,z(,w)]...]}}}}}

const GL := "C:/dm-work/drifter_anim/models/heroes_wip/drifter/drifter.gltf"
const OUT := "res://assets/enemy/drifter_anim.json"


func _init() -> void:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_file(GL, st)
	print("[CV] append err=", err)
	var scene: Node = doc.generate_scene(st)
	var ap: AnimationPlayer = null
	for n in scene.find_children("*", "AnimationPlayer", true, false):
		ap = n
		break
	if ap == null:
		print("[CV] SEM AnimationPlayer")
		quit(1)
		return
	var clips := {}
	for nm in ap.get_animation_list():
		var a: Animation = ap.get_animation(nm)
		var tracks := {}
		var types_seen := {}
		for ti in a.get_track_count():
			var tp := a.track_get_type(ti)
			if tp != Animation.TYPE_ROTATION_3D and tp != Animation.TYPE_POSITION_3D:
				continue
			var path := str(a.track_get_path(ti))
			var bn := path.get_slice(":", path.get_slice_count(":") - 1)
			var keys: Array = []
			for k in a.track_get_key_count(ti):
				var v: Variant = a.track_get_key_value(ti, k)
				var t: float = a.track_get_key_time(ti, k)
				if tp == Animation.TYPE_ROTATION_3D:
					var q: Quaternion = v
					keys.append([snappedf(t, 0.0001), snappedf(q.x, 0.00001), snappedf(q.y, 0.00001), snappedf(q.z, 0.00001), snappedf(q.w, 0.00001)])
				else:
					var p: Vector3 = v
					keys.append([snappedf(t, 0.0001), snappedf(p.x, 0.0001), snappedf(p.y, 0.0001), snappedf(p.z, 0.0001)])
			var field := "rot" if tp == Animation.TYPE_ROTATION_3D else "pos"
			if not tracks.has(bn):
				tracks[bn] = {}
			if not tracks[bn].has(field) or a.track_get_key_count(ti) > tracks[bn][field].size():
				tracks[bn][field] = keys
			types_seen[field] = int(types_seen.get(field, 0)) + 1
		var short := nm.get_file()
		clips[short] = {"length": snappedf(a.length, 0.0001), "tracks": tracks}
		print("[CV] clip ", short, " len=", snappedf(a.length, 0.001), " tracks=", a.get_track_count(), " bones=", tracks.size(), " tipos=", types_seen)
	# root motion: deslocamento do osso root_motion para estimar a velocidade natural
	for cn in clips.keys():
		var tr: Dictionary = clips[cn]["tracks"]
		var info := ""
		if tr.has("root_motion"):
			var rk: Array = tr["root_motion"].get("pos", [])
			if rk.size() > 1:
				var p0: Array = rk[0]
				var p1: Array = rk[rk.size() - 1]
				var dx: float = float(p1[1]) - float(p0[1])
				var dz: float = float(p1[3]) - float(p0[3])
				var dist := sqrt(dx * dx + dz * dz)
				info = "root_move=%.2f m  vel≈%.2f m/s" % [dist, dist / maxf(float(clips[cn]["length"]), 0.001)]
		elif tr.has("pelvis"):
			var pk: Array = tr["pelvis"].get("pos", [])
			if pk.size() > 1:
				var q0: Array = pk[0]
				var q1: Array = pk[pk.size() - 1]
				info = "pelvis_move=%.2f" % sqrt(pow(float(q1[1]) - float(q0[1]), 2.0) + pow(float(q1[3]) - float(q0[3]), 2.0))
		print("[CV]   ", cn, " ", info)
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	f.store_string(JSON.stringify({"clips": clips}))
	f.close()
	print("[CV] escrito ", OUT, " bytes=", FileAccess.get_file_as_bytes(OUT).size())
	quit(0)
