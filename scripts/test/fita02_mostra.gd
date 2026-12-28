extends Node3D
## Mostruário: põe modelos lado a lado, com os materiais e a luz do jogo, e grava uma folha.
##   g.sh 200 --resolution 1600x1000 scenes/test/fita02_mostra.tscn -- --nomes=a,b@andar:0.3,c --saida=C:/pasta/folha.jpg [--col=6] [--giro=25]

func _ready() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0).trim_prefix("--")] = a.substr(a.find("=") + 1)
	var nomes := str(o.get("nomes", "")).split(",", false)
	var col := int(o.get("col", 6))
	var lin := ceili(float(nomes.size()) / col)
	var tela := get_viewport().get_visible_rect().size
	var cel := Vector2(tela.x / col, tela.y / lin)
	var fundo := ColorRect.new()
	fundo.color = Color("2a2c2e")
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	for i in nomes.size():
		var sv := SubViewportContainer.new()
		sv.stretch = true
		sv.position = Vector2((i % col) * cel.x, floorf(float(i) / col) * cel.y)
		sv.size = cel - Vector2(4, 4)
		add_child(sv)
		var v := SubViewport.new()
		v.own_world_3d = true
		v.msaa_3d = Viewport.MSAA_4X
		sv.add_child(v)
		var env := WorldEnvironment.new()
		var e := Environment.new()
		e.background_mode = Environment.BG_COLOR
		e.background_color = Color("55595c")
		e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		e.ambient_light_color = Color("b8c0c8")
		e.ambient_light_energy = 0.7
		e.tonemap_mode = Environment.TONE_MAPPER_ACES
		env.environment = e
		v.add_child(env)
		var s := DirectionalLight3D.new()
		s.rotation_degrees = Vector3(-42, 35, 0)
		s.light_color = Color("fff0dc")
		s.light_energy = 1.7
		s.shadow_enabled = true
		v.add_child(s)
		var partes := nomes[i].split("@")
		var c := Fita02Andar.cena(partes[0])
		if c == null:
			print("[MOSTRA] FALTA ", nomes[i])
			continue
		var n := c.instantiate() as Node3D
		v.add_child(n)
		if partes.size() > 1:          # cri_x@andar:0.3
			var ap := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
			var an := partes[1].get_slice(":", 0)
			if ap != null and ap.has_animation(an):
				ap.play(an)
				ap.seek(ap.get_animation(an).length * float(partes[1].get_slice(":", 1) if ":" in partes[1] else "0.2"), true)
				ap.pause()
			else:
				print("[MOSTRA] sem animação ", nomes[i])
		var cx := Fita02Andar.caixa_de(n)
		n.position = -cx.get_center()
		var pai := Node3D.new()
		var r := cx.size.length() * 0.5
		var cam := Camera3D.new()
		cam.fov = 30.0
		var g := deg_to_rad(float(o.get("giro", 28)))
		var d := Vector3(sin(g), 0.42, cos(g)).normalized() * r / sin(deg_to_rad(15.0)) * 1.02
		var alvo := Vector3.ZERO
		var sk := n.find_child("Skeleton3D", true, false) as Skeleton3D
		if o.has("foco") and sk != null:          # de perto: --foco=osso --campo=metros --sobe=metros --olhar=0.1
			if partes.size() > 1 and partes[1].count(":") > 1:
				g = deg_to_rad(float(partes[1].get_slice(":", 2)))
			alvo = sk.global_transform * sk.get_bone_global_pose(sk.find_bone(str(o.foco))).origin + Vector3(0, float(o.get("sobe", 0.0)), 0)
			d = alvo + Vector3(sin(g), float(o.get("olhar", 0.06)), cos(g)).normalized() * float(o.get("campo", 0.5)) * 0.5 / tan(deg_to_rad(15.0))
		s.light_energy = float(o.get("sol", 1.7))
		cam.position = d
		cam.near = 0.01
		v.add_child(cam)
		cam.look_at(alvo)
		var t := Label.new()
		t.text = "%s  %.2fx%.2fx%.2f" % [nomes[i], cx.size.x, cx.size.y, cx.size.z]
		t.position = sv.position + Vector2(6, 4)
		t.add_theme_font_size_override("font_size", 14)
		add_child(t)
	for k in 20:
		await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_jpg(str(o.get("saida", "user://mostra.jpg")), 0.9)
	print("[MOSTRA] ok ", nomes.size())
	get_tree().quit()
