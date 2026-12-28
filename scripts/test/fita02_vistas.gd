extends Node
## Fotografa um andar para revisão visual e mede o quadro. Precisa de janela.
##   bash C:/dm-work/f02/g.sh 300 --resolution 1600x900 scenes/fita02.tscn -- --vistas=c --saida=C:/pasta [--so=nome,nome] [--limpo] [--marcas=grito,placa1]
## Usa andar.vistas(): [[nome, Vector3 (pés), yaw_graus, pitch_graus], ...]; sem isso, o centro de cada zona em 2 direções.
## Grava cada vista em JPG, a folha <andar>_folha.jpg e imprime fps, chamadas de desenho e triângulos.

var main: Node
var args := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_position(Vector2i(-6000, -4000))
	_rodar()


func _rodar() -> void:
	await get_tree().process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var b := str(args["vistas"])
	var dir := str(args.get("saida", "C:/dm-work/f02/vistas"))
	DirAccess.make_dir_recursive_absolute(dir)
	main.sem_ameacas = true
	main.save.d["_sem_disco"] = true
	main.dar_tudo_antes_de(b)
	for k in str(args.get("marcas", "")).split(",", false):
		main.save.d["marcas"][k] = true
	var t0 := Time.get_ticks_msec()
	await main.trocar_andar(b, str(args.get("ponto", "")))
	print("[VISTAS] %s montado em %d ms, nós=%d" % [b, Time.get_ticks_msec() - t0, get_tree().get_node_count()])
	main._veu.color.a = 0.0
	if args.has("limpo"):
		main.hud.visible = false
		main.vhs.visible = false
	if args.has("fundo"):                                         # --fundo=ff00ff: buraco na malha aparece nessa cor
		main.ambiente.background_mode = Environment.BG_COLOR
		main.ambiente.background_color = Color(str(args["fundo"]))
	for k in str(args.get("desliga", "")).split(",", false):      # --desliga=ssr_enabled,ssao_enabled: isola um efeito
		main.ambiente.set(k, false)
	for k in str(args.get("sem", "")).split(",", false):          # --sem=vhs | hud | vinheta: isola uma camada
		if k == "vinheta":
			main.vinheta(0.0)
		else:
			(main.get(k) as Node).set("visible", false)
	var lista: Array = main.andar.vistas()
	if lista.is_empty():
		for z: Dictionary in main.andar.zonas:
			var c: AABB = z["caixa"]
			for g: float in [25.0, 205.0]:
				lista.append(["%s_%d" % [z["id"], int(g)], Vector3(c.get_center().x, c.position.y + 0.1, c.get_center().z), g, 0.0])
	if args.has("cams"):                                          # --cams=nome@x:y:z:yaw:pitch,... no lugar de vistas()
		lista = []
		for c in str(args["cams"]).split(",", false):
			var q := c.split("@")[1].split(":")
			lista.append([c.split("@")[0], Vector3(float(q[0]), float(q[1]), float(q[2])), float(q[3]), float(q[4]) if q.size() > 4 else 0.0])
	if args.has("lanterna"):                                       # --lanterna: luz presa na câmera, só para examinar canto escuro
		var lt := OmniLight3D.new()
		lt.omni_range = 12.0
		lt.light_energy = 2.2
		main.player.camera.add_child(lt)
	for c in str(args.get("poe", "")).split(",", false):          # --poe=modelo@x:y:z:yaw,... figurante parado
		var q := c.split("@")[1].split(":")
		var fig: Node3D = main.andar.modelo(c.split("@")[0], Vector3(float(q[0]), float(q[1]), float(q[2])), deg_to_rad(float(q[3])), {"bruto": true, "colide": ""})
		var ap := fig.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap != null and ap.has_animation("parado"):
			ap.play("parado")
	if args.has("planos"):
		for i in 30:
			await get_tree().process_frame
		main.andar.set_process(false)
		main.andar.set_process_internal(false)
		for a: Dictionary in main.andar.get("_alas"):
			(a["no"] as Node3D).visible = true
		for k: Variant in (main.andar.get("_pisos") if main.andar.get("_pisos") is Array else []):
			for n: Variant in (k if k is Array else []):
				if n is Node3D and is_instance_valid(n):
					n.visible = true
		for q: Variant in (main.andar.get("_quartos") if main.andar.get("_quartos") is Array else []):
			for n: Variant in ((q as Dictionary).get("nos", []) if q is Dictionary else []):
				if n is Node3D and is_instance_valid(n):
					n.visible = true
		if main.andar.nav == null:
			main.andar.assar_nav(0.25, 1.7, 0.25)
		for i in 60 * 40:
			if main.andar.nav_pronta():
				break
			await get_tree().physics_frame
		if args.has("ver"):
			_planos_ver(str(args["ver"]))
		else:
			_planos(dir, b)                   # precisa de janela: sem placa de vídeo os lotes voltam todos na origem
		get_tree().quit()
		return
	if args.has("gente"):
		await _gente(dir, b)
		return
	if args.has("bote"):
		await _botes(dir, b)
		return
	var so := str(args.get("so", "")).split(",", false)
	var ims := []
	if args.has("seq"):                                           # --seq=_funcao:passo_s:quantos[:inicio_s]   cena contada em quadros
		var q := str(args["seq"]).split(":")
		for i in 30:
			await get_tree().process_frame
		main.andar.call(q[0])
		var t1 := Time.get_ticks_msec()
		for i in int(q[2]):
			while Time.get_ticks_msec() - t1 < int((float(q[1]) * i + (float(q[3]) if q.size() > 3 else 0.0)) * 1000.0):
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image()
			im.save_jpg("%s/%s_s%03d.jpg" % [dir, b, i], 0.88)
		if not Fita02Som.faltando.is_empty():
			print("[VISTAS] sons faltando: ", Fita02Som.faltando.keys())
		print("[VISTAS] fim da sequencia")
		get_tree().quit()
		return
	for v: Array in lista:
		if not so.is_empty() and not v[0] in so:
			continue
		var j: PlayerCharacter = main.player
		j.teleport(v[1], deg_to_rad(v[2]))
		j.set_pitch(deg_to_rad(v[3]))
		j.set_travel_lock(true)
		j.zoom = 1.0
		if v.size() > 4 and v[4] is Callable:
			v[4].call()
		j.set("_zoom_em", j.global_position)
		j.camera.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(37.0)) / j.zoom))
		main.hud.set_room("")
		if args.has("chama"):                                     # --chama=_ver_tv27: abre a janela do andar antes de fotografar
			for i in 40:
				await get_tree().process_frame
			main.robo = false
			main.andar.call(str(args["chama"]))
		var espera := 90 if main.ambiente.sdfgi_enabled else 24
		for i in espera:
			await get_tree().process_frame
		if args.has("briga"):
			await _briga(dir, b, str(v[0]))
			continue
		var vp := get_viewport().get_viewport_rid()
		RenderingServer.viewport_set_measure_render_time(vp, true)
		var gpu := 0.0
		var cpu := 0.0
		var u0 := Time.get_ticks_usec()
		for i in 60:
			await get_tree().process_frame
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp) / 60.0
			cpu += (RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()) / 60.0
		var ms := (Time.get_ticks_usec() - u0) / 60000.0
		while not DisplayServer.window_can_draw():                      # janela minimizada não desenha: o sinal nunca viria
			await get_tree().process_frame
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		im.save_jpg("%s/%s_%s.jpg" % [dir, b, v[0]], 0.9)
		var rs := RenderingServer
		print("[VISTAS] %-22s %5.1f ms (%4.0f fps) gpu=%.1f cpu=%.1f desenhos=%d tris=%dk" % [v[0], ms, 1000.0 / ms, gpu, cpu, rs.get_rendering_info(rs.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), rs.get_rendering_info(rs.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
		if v.size() > 5 and str(v[5]) == "foto":        # além da vista, a foto que iria para o álbum
			await main.foto.tirar()
			main.foto.ultima.save_jpg("%s/%s_%s_foto.jpg" % [dir, b, v[0]], 0.92)
			print("[VISTAS] foto acertou ", main.foto.ultimos)
			(main.foto.get("_papel") as Control).visible = false
		im.resize(640, 360, Image.INTERPOLATE_LANCZOS)
		im.convert(Image.FORMAT_RGB8)
		ims.append(im)
	var col := 3
	var f := Image.create(640 * col, 360 * ceili(float(ims.size()) / col), false, Image.FORMAT_RGB8)
	for i in ims.size():
		f.blit_rect(ims[i], Rect2i(0, 0, 640, 360), Vector2i((i % col) * 640, (i / col) * 360))
	f.save_jpg("%s/%s_folha.jpg" % [dir, b], 0.9)
	if not Fita02Som.faltando.is_empty():
		print("[VISTAS] sons faltando: ", Fita02Som.faltando.keys())
	print("[VISTAS] fim ", ims.size())
	get_tree().quit()


## --planos: despeja todas as faces do andar, em mundo, para o planos.py achar duas no mesmo plano com materiais diferentes.
func _planos(dir: String, b: String) -> void:
	var bin := FileAccess.open("%s/%s.bin" % [dir, b], FileAccess.WRITE)
	var sup := []                       # malha única: [byte dos vértices, quantos, byte dos índices, quantos]
	var cat := {}
	var mats := []
	var mcat := {}
	var inst := []                      # [malha, material, byte das transformadas, quantas, nome]
	for n: Node in main.andar.find_children("*", "GeometryInstance3D", true, false):
		var gi := n as GeometryInstance3D
		if not gi.is_visible_in_tree() or not (n is MeshInstance3D or n is MultiMeshInstance3D):
			continue
		var m: Mesh = (n as MeshInstance3D).mesh if n is MeshInstance3D else (n as MultiMeshInstance3D).multimesh.mesh
		if m == null:
			continue
		var ts := PackedFloat32Array()
		if n is MeshInstance3D:
			_poe_t(ts, gi.global_transform)
		else:
			var mm := (n as MultiMeshInstance3D).multimesh
			var qt := mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
			if qt > 4000:
				continue                    # capim, folha: não é parede
			for i in qt:
				_poe_t(ts, gi.global_transform * mm.get_instance_transform(i))
		var onde := bin.get_position()
		bin.store_buffer(ts.to_byte_array())
		for s in m.get_surface_count():
			var ch := "%d/%d" % [m.get_rid().get_id(), s]
			if not cat.has(ch):
				var a := m.surface_get_arrays(s)
				if a.is_empty() or a[Mesh.ARRAY_VERTEX] == null or (m is ArrayMesh and (m as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES):
					cat[ch] = -1
				else:
					var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
					var e := [bin.get_position(), v.size(), 0, 0]
					bin.store_buffer(v.to_byte_array())
					if a[Mesh.ARRAY_INDEX] != null:
						var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
						e[2] = bin.get_position()
						e[3] = ix.size()
						bin.store_buffer(ix.to_byte_array())
					cat[ch] = sup.size()
					sup.append(e)
			if int(cat[ch]) < 0:
				continue
			var mt: Material = gi.material_override
			if mt == null and n is MeshInstance3D:
				mt = (n as MeshInstance3D).get_surface_override_material(s)
			if mt == null:
				mt = m.surface_get_material(s)
			var id := mt.get_instance_id() if mt != null else 0
			if not mcat.has(id):
				mcat[id] = mats.size()
				mats.append(_diz_mat(mt))
			var quem := "%s/%s" % [gi.get_parent().name, gi.name]
			if gi.has_meta("modelo"):
				quem = "%s#%d#%d" % [gi.get_meta("modelo")[0], gi.get_meta("modelo")[1], gi.get_instance_id()]
			inst.append([cat[ch], mcat[id], onde, ts.size() / 12, quem])
	bin.close()
	var pts := []                       # onde ela pisa, para saber o que ela consegue ver
	var nm: NavigationMesh = null
	for r: Node in main.andar.find_children("*", "NavigationRegion3D", true, false):
		nm = (r as NavigationRegion3D).navigation_mesh
		if nm != null:
			var vs := nm.get_vertices()
			for i in nm.get_polygon_count():
				var c := Vector3.ZERO
				var pg := nm.get_polygon(i)
				for k in pg:
					c += vs[k]
				c = (r as NavigationRegion3D).global_transform * (c / pg.size())
				pts.append([c.x, c.y, c.z])
	var js := FileAccess.open("%s/%s.json" % [dir, b], FileAccess.WRITE)
	js.store_string(JSON.stringify({"sup": sup, "mats": mats, "inst": inst, "nav": pts}))
	js.close()
	print("[PLANOS] %s malhas=%d instâncias=%d materiais=%d nav=%d" % [b, sup.size(), inst.size(), mats.size(), pts.size()])


## Das faces achadas pelo planos.py, quais ela enxerga de algum lugar onde pisa? (raio de física até um palmo da face)
func _planos_ver(arq: String) -> void:
	var ls: Array = JSON.parse_string(FileAccess.get_file_as_string(arq))
	var pts := []
	for r: Node in main.andar.find_children("*", "NavigationRegion3D", true, false):
		var nm := (r as NavigationRegion3D).navigation_mesh
		var vs := nm.get_vertices()
		for i in nm.get_polygon_count():
			var c := Vector3.ZERO
			for k in nm.get_polygon(i):
				c += vs[k]
			pts.append(c / nm.get_polygon(i).size() + Vector3(0, 1.5, 0))
	var mundo: PhysicsDirectSpaceState3D = main.player.get_world_3d().direct_space_state
	for f: Dictionary in ls:
		var p := Vector3(f["p"][0], f["p"][1], f["p"][2])
		var nn := Vector3(f["n"][0], f["n"][1], f["n"][2])
		var perto := []
		for q: Vector3 in pts:
			var d := q.distance_to(p)
			if d < 30.0 and nn.dot(q - p) > 0.05 * d:
				perto.append([d, q])
		perto.sort_custom(func(a: Array, c: Array) -> bool: return a[0] < c[0])
		f["ve"] = 0
		for k in mini(80, perto.size()):
			var q: Vector3 = perto[k * perto.size() / mini(80, perto.size())][1]
			var h := mundo.intersect_ray(PhysicsRayQueryParameters3D.create(q, p + nn * 0.03, 1))
			if h.is_empty() or (h["position"] as Vector3).distance_to(p) < 0.12:
				f["ve"] = int(f["ve"]) + 1
				if not f.has("de"):
					f["de"] = [snappedf(q.x, 0.01), snappedf(q.y, 0.01), snappedf(q.z, 0.01)]
	var js := FileAccess.open(arq, FileAccess.WRITE)
	js.store_string(JSON.stringify(ls))
	print("[PLANOS] vistas de algum lugar: ", ls.filter(func(f: Dictionary) -> bool: return int(f["ve"]) > 0).size(), " de ", ls.size())


func _poe_t(a: PackedFloat32Array, t: Transform3D) -> void:
	for v: Vector3 in [t.basis.x, t.basis.y, t.basis.z, t.origin]:
		a.append(v.x)
		a.append(v.y)
		a.append(v.z)


func _diz_mat(m: Material) -> Dictionary:
	if m == null:
		return {"n": "sem", "duplo": false, "alfa": false}
	if m is BaseMaterial3D:
		var bm := m as BaseMaterial3D
		var t := bm.albedo_texture.resource_path.get_file() if bm.albedo_texture != null else ""
		return {"n": "%s #%s%s" % [t, bm.albedo_color.to_html(false), " emissivo" if bm.emission_enabled else ""], "duplo": bm.cull_mode == BaseMaterial3D.CULL_DISABLED, "alfa": bm.transparency != 0, "prio": bm.render_priority, "sobe": bm.grow_amount if bm.grow else 0.0}
	var sm := m as ShaderMaterial
	return {"n": "%s %s" % [sm.shader.resource_path.get_file(), sm.resource_name], "duplo": sm.shader.code.contains("cull_disabled"), "alfa": sm.shader.code.contains("ALPHA"), "prio": sm.render_priority}


## --briga: duas faces no mesmo plano piscam quando a câmera respira. Congela o tempo, mexe a câmera dois décimos de milímetro e grava a
## luminância de cada quadro; quem compara é o briga.py (só a borda dos objetos muda: mancha cheia é briga de planos).
func _briga(dir: String, b: String, nome: String) -> void:
	main.set_process(false)                      # é ele quem religa o HUD a cada quadro
	main.hud.visible = false
	main.foto.visible = false
	main.vhs.visible = false
	var olho: Camera3D = main.player.camera
	var cam := olho.duplicate(0) as Camera3D
	for n: Node in cam.get_children():
		n.queue_free()
	main.add_child(cam)
	cam.global_transform = olho.global_transform
	cam.fov = olho.fov
	cam.make_current()
	Engine.time_scale = 0.0001                  # zero de verdade faz o carrossel dividir por zero
	for i in 12:
		await get_tree().process_frame
	var arq := FileAccess.open("%s/%s_%s.brg" % [dir, b, nome], FileAccess.WRITE)
	var base := cam.global_position
	for d: Vector3 in [Vector3.ZERO, Vector3(0.0002, 0, 0), Vector3(0, 0.0002, 0), Vector3(0, 0, 0.0003), Vector3(-0.0002, 0.0001, -0.0003)]:
		cam.global_position = base + cam.global_basis * d
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		if d == Vector3.ZERO:
			im.save_jpg("%s/%s_%s.jpg" % [dir, b, nome], 0.9)
			arq.store_32(im.get_width())
			arq.store_32(im.get_height())
		im.convert(Image.FORMAT_L8)
		arq.store_buffer(im.get_data())
	arq.close()
	Engine.time_scale = 1.0
	main.set_process(true)
	olho.make_current()
	cam.queue_free()


## --gente[=cri_sunny,cri_eris]: cada personagem que existe no andar, corpo e rosto, com a luz e a fita da cena.
func _gente(dir: String, b: String) -> void:
	var quer := str(args["gente"]).split(",", false)
	var cam := Camera3D.new()
	cam.near = 0.03
	cam.far = 1200.0
	main.add_child(cam)
	main.hud.visible = false
	var n := 0
	for es: Skeleton3D in main.andar.find_children("*", "Skeleton3D", true, false):
		var raiz: Node3D = null
		var p: Node = es
		while p != null and p != main.andar:
			if p is Node3D:
				(p as Node3D).visible = true
				if str(p.name).begins_with("cri_"):
					raiz = p
			p = p.get_parent()
		var nome := str(raiz.name) if raiz != null else ""
		if raiz == null or es.find_bone("cabeca") < 0 or (not quer.is_empty() and quer[0] != "true" and not nome in quer):
			continue
		for mi: MeshInstance3D in raiz.find_children("*", "MeshInstance3D", true, false):
			mi.layers |= 1
		var esc := raiz.global_basis.get_scale().y
		var frente := raiz.global_basis.z.normalized()
		var lado := frente.cross(Vector3.UP).normalized()
		main.player.teleport(raiz.global_position + frente * 1.6 * esc + Vector3(0, 0.05, 0), atan2(frente.x, frente.z))
		main.player.set_travel_lock(true)
		n += 1
		for q: Array in [["corpo", 3.3, 44.0], ["rosto", 0.80, 34.0]]:
			for i in 20:
				await get_tree().process_frame
			var cab := es.global_transform * es.get_bone_global_pose(es.find_bone("cabeca")).origin
			var alvo: Vector3 = cab + Vector3(0, 0.075 * esc, 0) if q[0] == "rosto" else Vector3(cab.x, (cab.y + raiz.global_position.y) * 0.5 + 0.08, cab.z)
			var de: Vector3 = alvo + (frente * cos(0.35) + lado * sin(0.35)) * float(q[1]) * esc + Vector3(0, 0.04, 0)
			var raio := PhysicsRayQueryParameters3D.create(alvo + frente * 0.35 * esc, de, 1)
			var bate := raiz.get_world_3d().direct_space_state.intersect_ray(raio)
			if not bate.is_empty():
				de = alvo.lerp(bate["position"], 0.90)
			cam.fov = q[2]
			cam.current = true
			cam.look_at_from_position(de, alvo)
			for i in 30:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/%s_%02d_%s_%s.jpg" % [dir, b, n, nome, q[0]], 0.9)
		print("[GENTE] %s %s em %s esc=%.2f" % [b, nome, raiz.global_position, esc])
	print("[VISTAS] fim ", n)
	get_tree().quit()


## --bote: a captura de cada ameaça do andar, quadro a quadro, no lugar onde a fita começa (ou --bote=x:y:z:yaw).
func _botes(dir: String, b: String) -> void:
	main.robo = false
	main.sem_ameacas = false
	var todos: Array = get_tree().get_nodes_in_group("fita02_ameaca")
	if main.andar.get("_far") != null:
		todos.append(main.andar.get("_far"))
	for m: Node in todos:
		if "ativa" in m:
			m.set("ativa", false)
	var p: Array = main.andar.pontos.values()[0]
	var q := str(args["bote"]).split(":")
	if q.size() == 4:
		p = [Vector3(float(q[0]), float(q[1]), float(q[2])), deg_to_rad(float(q[3]))]
	var n := 0
	if str(args["bote"]) == "vidro":      # Fliperama: ela sentada na máquina, ele chega por trás e a captura sai da regra do andar
		var ma: Node3D = main.andar.get("mascote")
		main.sentar((main.andar.get("_gab") as Dictionary).values()[0])
		for i in 90:
			await get_tree().process_frame
		ma.set("ativa", true)
		ma.set("modo", "vidro")
		ma.set("etapa", 3)
		ma.set("t", 0.0)
		while not main.capturando:
			await get_tree().process_frame
		todos = [ma]
	for m: Node3D in todos:
		n += 1
		if main.capturando:
			await _quadros(dir, b, n)
			print("[BOTE] %s vidro camera=%s visivel=%s" % [b, get_viewport().get_camera_3d() == main.player.camera, m.visible])
			continue
		main.player.teleport(p[0], p[1])
		m.visible = true
		m.global_position = (p[0] as Vector3) + Vector3(-sin(p[1] + 0.7), 0, -cos(p[1] + 0.7)) * 1.1      # chega meio de lado
		for i in 30:
			await get_tree().process_frame
		main.capturar("", "", m)
		await _quadros(dir, b, n)
		print("[BOTE] %s %d %s camera=%s luzes=%d" % [b, n, m.get("frase") if "frase" in m else "", get_viewport().get_camera_3d() == main.player.camera, main.find_children("*", "OmniLight3D", false, false).size()])
	print("[VISTAS] fim ", n)
	get_tree().quit()


func _quadros(dir: String, b: String, n: int) -> void:
	var t0 := Time.get_ticks_msec()
	for i in 7:
		while Time.get_ticks_msec() - t0 < 60 + 105 * i:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%s_%02d_%d.jpg" % [dir, b, n, i], 0.9)
	while main.capturando:
		await get_tree().process_frame
