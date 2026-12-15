extends SceneTree
## Palco de preview da caminhada do Drifter: carrega o GLB, aplica a silhueta
## preta + olhos, e renderiza 16 fases do ciclo de marcha (câmera de perfil).
## Uso: godot --path . --script res://tests/walk_preview.gd -- <out_dir>

var skel: Skeleton3D
var out_dir := "user://"
var frame := 0
var phase_i := 0
var wait := 0

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	var ps := load("res://assets/enemy/drifter.glb") as PackedScene
	var model := ps.instantiate() as Node3D
	get_root().add_child(model)
	# silhueta preta (o que o jogo faz em _apply_silhouette) + olhos emissivos
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var m := mi.get_active_material(i)
			var keep := false
			if m is StandardMaterial3D:
				var sm := m as StandardMaterial3D
				if sm.emission_enabled and sm.emission.r > 0.5:
					keep = true
			if keep:
				continue
			var blk := StandardMaterial3D.new()
			blk.albedo_color = Color(0.04, 0.04, 0.04)
			blk.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mi.set_surface_override_material(i, blk)
	for n in model.find_children("*", "Skeleton3D", true, false):
		skel = n
		break
	print("[PREV] skeleton ossos=", skel.get_bone_count())
	# ambiente claro
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.64, 0.66)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.75, 0.78)
	env.ambient_light_energy = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	get_root().add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.8
	sun.rotation_degrees = Vector3(-35, 40, 0)
	get_root().add_child(sun)
	# piso
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(8, 8)
	floor_mi.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.45, 0.46, 0.48)
	floor_mi.material_override = fm
	get_root().add_child(floor_mi)
	# camera de perfil (modelo olha para +X; câmera em +Z)
	var cam := Camera3D.new()
	cam.fov = 38.0
	get_root().add_child(cam)
	cam.global_position = Vector3(0.0, 1.45, 5.2)
	cam.look_at(Vector3(0.0, 1.35, 0.0), Vector3.UP)
	cam.current = true


var anim_ok := false
var eye_ids: Array = []
var eye_base: Array = []
var head_idx := -1
var anim_len := 0.6
var anim_bones: Array = []
var rest: Array = []
var parents: Array = []


func _samp_q(keys: Array, t: float) -> Quaternion:
	var n := keys.size()
	if n == 0:
		return Quaternion.IDENTITY
	var lo := 0
	var hi := n - 1
	while lo < hi - 1:
		var mid := (lo + hi) >> 1
		if float(keys[mid][0]) <= t:
			lo = mid
		else:
			hi = mid
	var k0: Array = keys[lo]
	var k1: Array = keys[hi]
	var t0 := float(k0[0])
	var t1 := float(k1[0])
	var f := 0.0 if t1 <= t0 else clampf((t - t0) / (t1 - t0), 0.0, 1.0)
	return Quaternion(float(k0[1]), float(k0[2]), float(k0[3]), float(k0[4])).slerp(
		Quaternion(float(k1[1]), float(k1[2]), float(k1[3]), float(k1[4])), f)


func _samp_v(keys: Array, t: float) -> Vector3:
	var n := keys.size()
	if n == 0:
		return Vector3.ZERO
	var lo := 0
	var hi := n - 1
	while lo < hi - 1:
		var mid := (lo + hi) >> 1
		if float(keys[mid][0]) <= t:
			lo = mid
		else:
			hi = mid
	var k0: Array = keys[lo]
	var k1: Array = keys[hi]
	var t0 := float(k0[0])
	var t1 := float(k1[0])
	var f := 0.0 if t1 <= t0 else clampf((t - t0) / (t1 - t0), 0.0, 1.0)
	return Vector3(float(k0[1]), float(k0[2]), float(k0[3])).lerp(
		Vector3(float(k1[1]), float(k1[2]), float(k1[3])), f)


func _setup_anim() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/enemy/drifter_anim.json"))
	var clips: Dictionary = d["clips"]
	var chosen := ""
	for nm in clips.keys():
		if str(nm).ends_with("out_of_combat_run_center"):
			chosen = str(nm)
	var clip: Dictionary = clips[chosen]
	anim_len = float(clip["length"])
	var tracks: Dictionary = clip["tracks"]
	var n := skel.get_bone_count()
	rest.resize(n)
	parents.resize(n)
	for i in n:
		rest[i] = skel.get_bone_rest(i)
		parents[i] = skel.get_bone_parent(i)
	for bn in tracks.keys():
		var bi := skel.find_bone(str(bn))
		if bi < 0:
			continue
		anim_bones.append({"body": bi, "rot": tracks[bn].get("rot", []), "pos": tracks[bn].get("pos", [])})
	anim_ok = anim_bones.size() >= 30
	head_idx = skel.find_bone("head")
	for bn in ["eye_0_L", "eye_0_R"]:
		var eb := skel.find_bone(str(bn))
		if eb >= 0:
			var gr := skel.get_bone_global_rest(eb)
			eye_ids.append(eb)
			eye_base.append(Transform3D(gr.basis, gr.origin + Vector3(0.03, 0.0, 0.0)))
	print("[PREV] clipe=", chosen, " ossos=", anim_bones.size(), " len=", anim_len, " olhos=", eye_ids.size())


func _apply_dl_pose(t: float) -> void:
	var n := rest.size()
	var glob: Array = []
	glob.resize(n)
	var lr := {}
	var lp := {}
	for e in anim_bones:
		var bi: int = int(e["body"])
		if e["rot"].size() > 0:
			lr[bi] = _samp_q(e["rot"], t)
		if e["pos"].size() > 0:
			lp[bi] = _samp_v(e["pos"], t)
	for i in n:
		var local: Transform3D = rest[i]
		if lr.has(i):
			local.basis = Basis(lr[i])
		if lp.has(i):
			local.origin = lp[i]
		var p: int = parents[i]
		glob[i] = local if p < 0 else (glob[p] as Transform3D) * local
	for e in anim_bones:
		skel.set_bone_global_pose_override(int(e["body"]), glob[int(e["body"])], 1.0, true)
	if head_idx >= 0 and head_idx < glob.size():
		var hd: Transform3D = (glob[head_idx] as Transform3D) * skel.get_bone_global_rest(head_idx).affine_inverse()
		for i in eye_ids.size():
			skel.set_bone_global_pose_override(int(eye_ids[i]), hd * (eye_base[i] as Transform3D), 1.0, true)


func _process(_d: float) -> bool:
	frame += 1
	if frame == 3:
		_setup_anim()
	if frame < 5:
		return false
	if phase_i >= 16:
		print("[PREV] ok 16 quadros em ", out_dir)
		quit(0)
		return true
	wait += 1
	if wait == 1:
		_apply_dl_pose(float(phase_i) * anim_len / 16.0)
	elif wait == 5:
		var img: Image = get_root().get_texture().get_image()
		img.save_png(out_dir.path_join("pose_%02d.png" % phase_i))
		phase_i += 1
		wait = 0
	return false
