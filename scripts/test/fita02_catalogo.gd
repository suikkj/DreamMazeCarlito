extends Node
## Catálogo e visualizador dos modelos 3D da Fita 02 (precisa de janela, não use --headless).
##   catálogo completo:  scenes/test/fita02_catalogo.tscn -- --catalogo
##       grava data/fita02/modelos.json e as folhas docs/fita02/catalogo/<grupo>_NN.jpg
##   ver alguns:         scenes/test/fita02_catalogo.tscn -- --ver=f02_barraca,f02_corda --saida=C:/x/folha.png [--giros=3] [--lado=420]
##   um .glb solto:      --ver=res://assets/fita02/mod/x.glb      animação: --anim=andar (mostra 6 instantes)

const FONTES := {
	"ph": "res://assets/fita02/ph/mod", "f02": "res://assets/fita02/mod",
	"arcade": "res://assets_sourced/isberg_labs/ps2_arcade_pack", "asilo": "res://assets_sourced/isberg_labs/psx_asylum_pack",
	"delegacia": "res://assets_sourced/isberg_labs/psx_police_station_pack", "cidade": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack",
	"labs": "res://assets_sourced/isberg_labs/psx_labs_pack", "militar": "res://assets_sourced/isberg_labs/psx_military_base_pack",
	"casa": "res://assets_sourced/vuena", "anos90": "res://assets_sourced/lowbitlab", "polyhaven_f1": "res://assets_sourced/polyhaven", "mint": "res://assets_sourced/mint",
}
var args := {}
var sv: SubViewport
var cam: Camera3D
var palco: Node3D
var LADO := 256


func _ready() -> void:
	Game.qa_no_capture = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await get_tree().process_frame
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	DisplayServer.window_set_size(Vector2i(320, 180))
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_position(Vector2i(-4000, -4000))
	LADO = int(args.get("lado", "256" if args.has("catalogo") else "420"))
	sv = SubViewport.new()
	sv.size = Vector2i(LADO, LADO)
	sv.own_world_3d = true
	sv.msaa_3d = Viewport.MSAA_4X
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_tree().root.add_child(sv)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("3c4146")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("cfd8e0")
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	sv.add_child(we)
	for l: Array in [[Vector3(-45, 35, 0), 1.5, true, Color("fff2df")], [Vector3(-20, -130, 0), 0.5, false, Color("bcd2ff")]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = l[0]
		d.light_energy = l[1]
		d.shadow_enabled = l[2]
		d.light_color = l[3]
		sv.add_child(d)
	cam = Camera3D.new()
	cam.fov = 28.0
	cam.near = 0.01
	cam.far = 4000.0
	sv.add_child(cam)
	cam.current = true
	palco = Node3D.new()
	sv.add_child(palco)
	if args.has("catalogo"):
		await _catalogo()
	else:
		await _ver()
	get_tree().quit()


func _achar(dir: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		var n := f.trim_suffix(".import").trim_suffix(".remap")
		if (n.ends_with(".glb") or n.ends_with(".gltf")) and not out.has(dir + "/" + n):
			out.append(dir + "/" + n)
	for d in DirAccess.get_directories_at(dir):
		_achar(dir + "/" + d, out)


func _tris(n: Node) -> int:
	var t := 0
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(i)
			t += (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] != null else a[Mesh.ARRAY_VERTEX].size()) / 3
	return t


func _foto(n: Node3D, giro: float) -> Image:
	var cx := Fita02Andar.caixa_de(n)
	var c := cx.get_center()
	var raio := maxf(cx.size.length() * 0.5, 0.01)
	var dir := Vector3(sin(giro), 0.42, cos(giro)).normalized()
	cam.position = c + dir * raio / tan(deg_to_rad(cam.fov * 0.5)) * 1.02
	cam.look_at(c)
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return sv.get_texture().get_image()


func _escrever(im: Image, t: String, x: int, y: int) -> void:
	# etiqueta simples com a fonte do projeto, desenhada num viewport 2D
	var s2 := SubViewport.new()
	s2.size = Vector2i(LADO, 34)
	s2.disable_3d = true
	s2.render_target_update_mode = SubViewport.UPDATE_ONCE
	var r := ColorRect.new()
	r.color = Color("15181a")
	r.size = Vector2(LADO, 34)
	s2.add_child(r)
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", load("res://assets/fonts/IBMPlexMono-Medium.ttf"))
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_constant_override("line_spacing", -3)
	l.position = Vector2(4, 0)
	s2.add_child(l)
	get_tree().root.add_child(s2)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var e := s2.get_texture().get_image()
	e.convert(im.get_format())
	im.blit_rect(e, Rect2i(0, 0, LADO, 34), Vector2i(x, y))
	s2.queue_free()


func _catalogo() -> void:
	var cat := {}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/fita02/catalogo"))
	for g: String in FONTES:
		var arqs := []
		_achar(FONTES[g], arqs)
		arqs.sort()
		var fichas := []
		for a: String in arqs:
			var nome := a.get_file().get_basename().trim_suffix("_1k")
			if cat.has(nome) or not ResourceLoader.exists(a):
				continue
			var pc := load(a) as PackedScene
			if pc == null:
				continue
			Fita02Andar._vestir(pc)
			var n := pc.instantiate() as Node3D
			if n == null:
				continue
			palco.add_child(n)
			var cx := Fita02Andar.caixa_de(n)
			var t := _tris(n)
			cat[nome] = {"path": a, "tam": [snappedf(cx.size.x, 0.01), snappedf(cx.size.y, 0.01), snappedf(cx.size.z, 0.01)], "tris": t, "grupo": g}
			var im: Image = await _foto(n, 0.6)
			fichas.append([nome, "%s\n%.2fx%.2fx%.2f m  %dk" % [nome, cx.size.x, cx.size.y, cx.size.z, ceili(t / 1000.0)], im])
			palco.remove_child(n)
			n.free()
		var por := 40
		for p in range(0, fichas.size(), por):
			var lote := fichas.slice(p, p + por)
			await _folha(lote, 8, "res://docs/fita02/catalogo/%s_%02d.jpg" % [g, p / por + 1])
		print("[CAT] ", g, " ", fichas.size())
	var f := FileAccess.open("res://data/fita02/modelos.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(cat, "", true).replace("},", "},\n"))
	f.close()
	print("[CAT] total ", cat.size())


func _folha(fichas: Array, cols: int, saida: String) -> void:
	var lin := ceili(float(fichas.size()) / cols)
	var im := Image.create(cols * LADO, lin * (LADO + 34), false, Image.FORMAT_RGB8)
	for i in fichas.size():
		var x := (i % cols) * LADO
		var y := (i / cols) * (LADO + 34)
		var q: Image = fichas[i][2]
		q.convert(Image.FORMAT_RGB8)
		im.blit_rect(q, Rect2i(0, 0, LADO, LADO), Vector2i(x, y))
		await _escrever(im, fichas[i][1], x, y + LADO)
	if saida.ends_with(".jpg"):
		im.save_jpg(saida, 0.86)
	else:
		im.save_png(saida)


func _ver() -> void:
	var fichas := []
	var giros := int(args.get("giros", "3"))
	for nome in str(args.get("ver", "")).split(","):
		var pc := Fita02Andar.cena(nome)
		if pc == null:
			print("[VER] AUSENTE ", nome)
			continue
		var n := pc.instantiate() as Node3D
		palco.add_child(n)
		var cx := Fita02Andar.caixa_de(n)
		var t := _tris(n)
		var ap := n.find_child("AnimationPlayer", true, false) as AnimationPlayer
		print("[VER] %s tam=%s base_y=%.3f tris=%d nos=%s anims=%s" % [nome, cx.size.snappedf(0.01), cx.position.y, t, n.find_children("*", "MeshInstance3D", true, false).map(func(m: Node) -> String: return str(m.name)), ap.get_animation_list() if ap != null else []])
		if args.has("anim") and ap != null and ap.has_animation(args["anim"]):
			ap.play(args["anim"])
			for k in 6:
				ap.seek(ap.current_animation_length * k / 6.0, true)
				fichas.append([nome, "%s\n%s %d/6" % [nome, args["anim"], k], await _foto(n, 0.5)])
		else:
			for k in giros:
				fichas.append([nome, "%s\n%.2fx%.2fx%.2f m  %d tris" % [nome, cx.size.x, cx.size.y, cx.size.z, t], await _foto(n, 0.5 + TAU * k / giros)])
		palco.remove_child(n)
		n.free()
	var cols := 6 if args.has("anim") else (giros * maxi(1, 6 / giros))
	await _folha(fichas, mini(cols, maxi(1, fichas.size())), str(args.get("saida", "C:/dm-work/f02/ver.png")))
	print("[VER] gravado")
