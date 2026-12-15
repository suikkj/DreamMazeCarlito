extends SceneTree
## Palco de preview da caminhada do Drifter: carrega o GLB, aplica a silhueta
## preta + olhos, e renderiza 16 fases do ciclo de marcha (câmera de perfil).
## Uso: godot --path . --script res://tests/walk_preview.gd -- <out_dir>

var skel: Skeleton3D
var idx := {}
var rest := {}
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
	for bn in ["leg_upper_L", "leg_upper_R", "leg_lower_L", "leg_lower_R",
			"arm_upper_L", "arm_upper_R", "arm_lower_L", "arm_lower_R", "spine_1"]:
		var bi := skel.find_bone(bn)
		if bi >= 0:
			idx[bn] = bi
			rest[bn] = skel.get_bone_global_rest(bi)
	print("[PREV] ossos=", idx.size())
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


func _piv(g: Transform3D, pivot: Vector3, axis: Vector3, ang: float) -> Transform3D:
	var r := Basis(axis, ang)
	return Transform3D(r * g.basis, pivot + r * (g.origin - pivot))


func _apply_walk_pose(amp: float, phase: float) -> void:
	var lat := Vector3(0.0, 0.0, 1.0)
	var s := sin(phase)
	var leg_l := 0.52 * amp * s
	var leg_r := -0.52 * amp * s
	for side in ["L", "R"]:
		var thigh := "leg_upper_" + str(side)
		var knee := "leg_lower_" + str(side)
		if not idx.has(thigh):
			continue
		var ang: float = leg_l if side == "L" else leg_r
		var tg: Transform3D = rest[thigh]
		var hip: Vector3 = tg.origin
		skel.set_bone_global_pose_override(int(idx[thigh]), _piv(tg, hip, lat, ang), 1.0, true)
		if idx.has(knee):
			var kg: Transform3D = rest[knee]
			var swung := _piv(kg, hip, lat, ang)
			var bend: float = 0.62 * amp * maxf(0.0, (-sin(phase - 0.35)) if side == "L" else sin(phase - 0.35))
			bend += 0.08 * amp
			skel.set_bone_global_pose_override(int(idx[knee]), Transform3D(Basis(lat, bend) * swung.basis, swung.origin), 1.0, true)
	for side in ["L", "R"]:
		var arm := "arm_upper_" + str(side)
		if not idx.has(arm):
			continue
		var ag: Transform3D = rest[arm]
		var sh: Vector3 = ag.origin
		var lower := deg_to_rad(-78.0 if side == "L" else 78.0)
		var g := _piv(ag, sh, Vector3(1.0, 0.0, 0.0), lower)
		var sw := 0.34 * amp * (-s if side == "L" else s)
		g = _piv(g, sh, lat, sw)
		skel.set_bone_global_pose_override(int(idx[arm]), g, 1.0, true)
	if idx.has("spine_1"):
		var sg: Transform3D = rest["spine_1"]
		var lean := deg_to_rad(4.0) * amp
		skel.set_bone_global_pose_override(int(idx["spine_1"]), _piv(sg, sg.origin, lat, lean), 1.0, true)


func _process(_d: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	if phase_i >= 16:
		print("[PREV] ok 16 quadros em ", out_dir)
		quit(0)
		return true
	wait += 1
	if wait == 1:
		_apply_walk_pose(1.0, float(phase_i) * TAU / 16.0)
	elif wait == 5:
		var img: Image = get_root().get_texture().get_image()
		img.save_png(out_dir.path_join("pose_%02d.png" % phase_i))
		phase_i += 1
		wait = 0
	return false
