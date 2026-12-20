extends RefCounted
## Fase de QA "papel_labirinto": o papel colado nas paredes do labirinto usa a
## MESMA folha que o zoom abre ao interagir (AsFitasDocs.texture_for): mesma
## imagem de design (hash + diferença de imagem), mesma proporção, mipmaps,
## filtro anisotrópico, fosco e não emissivo. Vale para TODOS os labirintos
## (B2 fixo e andares 1..10) e para os dois murais (lacre / aviso_func).
## Rode com:  bash C:/dm-work/agents/tools/qa_slot.sh <tag> papel_labirinto

const MAZE_FLOORS: Array = [-2, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
const MAZE_DOCS: Array = ["lacre", "aviso_func"]


## Imagem do nível 0 (sem mipmaps), sempre RGBA8, para comparar bytes.
static func _level0(img: Image) -> Image:
	var im := img.duplicate() as Image
	if im.has_mipmaps():
		im.clear_mipmaps()
	im.convert(Image.FORMAT_RGBA8)
	return im


static func _sha(img: Image) -> String:
	var im := _level0(img)
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(im.get_data())
	return ctx.finish().hex_encode()


## Diferença média por canal (0..1) entre duas imagens reduzidas a 48×48.
static func _diff(a: Image, b: Image) -> float:
	var ia := _level0(a)
	var ib := _level0(b)
	ia.resize(48, 48, Image.INTERPOLATE_BILINEAR)
	ib.resize(48, 48, Image.INTERPOLATE_BILINEAR)
	var total := 0.0
	for y in 48:
		for x in 48:
			var ca := ia.get_pixel(x, y)
			var cb := ib.get_pixel(x, y)
			total += absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b)
	return total / (48.0 * 48.0 * 3.0)


## Material (StandardMaterial3D) do papel; null se o mesh não tiver material.
static func _mat(mi: MeshInstance3D) -> StandardMaterial3D:
	return mi.material_override as StandardMaterial3D


## Câmera livre a `dist` metros do papel, olhando para ele (fov = o do jogador).
## Sem HUD/VHS: é a captura limpa do papel para comparar com o zoom.
static func _clean_shot(q, mi: MeshInstance3D, dist: float, name: String, fov := 74.0) -> void:
	var p: Vector3 = mi.global_position
	var n: Vector3 = mi.global_transform.basis.z.normalized()
	var cam := Camera3D.new()
	cam.fov = fov
	q.main.world.add_child(cam)
	cam.global_position = p + n * dist
	cam.look_at(p, Vector3.UP)
	cam.current = true
	var hud_was: bool = q.main.hud != null and q.main.hud.visible
	var vhs_was: bool = q.main.vhs != null and q.main.vhs.visible
	q._quiet_screen()
	await q._frames(6)
	await q._shot(name)
	cam.queue_free()
	# câmera temporária leva o "current" junto: devolve a visão ao jogador
	if q.main.player != null and q.main.player.camera != null:
		q.main.player.camera.current = true
	await q._frames(2)
	if q.main.hud != null:
		q.main.hud.visible = hud_was
	if q.main.vhs != null:
		q.main.vhs.visible = vhs_was


## Jogador de pé a `dist` metros do papel (dentro da célula), olhando para ele.
## Devolve o prompt de interação que o HUD mostra mirando o papel.
static func _player_shot(q, mi: MeshInstance3D, dist: float, name: String) -> String:
	var p: Vector3 = mi.global_position
	var n: Vector3 = mi.global_transform.basis.z.normalized()
	var want := Vector3(p.x + n.x * dist, 0.05, p.z + n.z * dist)
	q.main.player.teleport(want, 0.0)
	await q._w(0.35)
	await q._aim_at(p)
	await q._w(0.45)
	var prompt := str(q.main.player.current_prompt)
	var pushed := want.distance_to(q.main.player.global_position)
	await q._shot(name)
	q._check("jogador cabe a %.2f m do papel '%s' (sem colisão) e o E aparece: '%s'" % [dist, name, prompt], pushed < 0.2 and prompt != "", "pushed=%.2f" % pushed)
	return prompt


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261291)

	# --- 1) acessor compartilhado: texture_for(id) == design que o zoom abre
	var acc_ok := true
	var acc_detail: Array[String] = []
	for id in MAZE_DOCS:
		var title := str(AsFitasDocs.get_doc(id).get("title", ""))
		var dpath := AsFitasDocs.design_for_title(title)
		var tex: Texture2D = AsFitasDocs.texture_for(id)
		if tex == null or dpath == "" or not ResourceLoader.exists(dpath):
			acc_ok = false
			acc_detail.append("%s: tex=%s dpath='%s'" % [id, str(tex != null), dpath])
			continue
		var timg: Image = tex.get_image()
		var rimg: Image = (load(dpath) as Texture2D).get_image()
		if timg == null or rimg == null or _sha(timg) != _sha(rimg):
			acc_ok = false
			acc_detail.append("%s: textura != %s" % [id, dpath.get_file()])
		elif not (timg.has_mipmaps() and timg.get_width() >= 512):
			acc_ok = false
			acc_detail.append("%s: mipmaps=%s w=%d" % [id, str(timg.has_mipmaps()), timg.get_width()])
	q._check("AsFitasDocs.texture_for(id) devolve o design do documento, com mipmaps e >=512 px", acc_ok, " | ".join(acc_detail))
	var nd: Variant = AsFitasDocs.texture_for("nao_existe")
	q._check("texture_for(id) desconhecido devolve null (sem quebrar)", nd == null, str(nd))

	# --- 2) todos os labirintos: a parede mostra a imagem do documento
	for fl in MAZE_FLOORS:
		Game.run["maze_floor"] = fl
		q.main._load_location("labirinto", "", false)
		await q._w(0.9)
		q._connect_player()
		var nodes: Dictionary = q.main.world.get("_doc_nodes")
		for id in MAZE_DOCS:
			var raw: Variant = nodes.get(id, null)
			if not q._check("labirinto %d: papel '%s' colado na parede" % [fl, id], raw is MeshInstance3D and is_instance_valid(raw), "docs=%s" % str(nodes.keys())):
				continue
			var mi := raw as MeshInstance3D
			var mesh := mi.mesh as QuadMesh
			var mat := _mat(mi)
			var tex: Texture2D = mat.albedo_texture if mat != null else null
			var img: Image = tex.get_image() if tex != null else null
			var title2 := str(AsFitasDocs.get_doc(id).get("title", ""))
			var dpath2 := AsFitasDocs.design_for_title(title2)
			var ref: Image = (load(dpath2) as Texture2D).get_image() if dpath2 != "" and ResourceLoader.exists(dpath2) else null
			var same := img != null and ref != null and _sha(img) == _sha(ref)
			var dif := _diff(img, ref) if img != null and ref != null else 1.0
			q._check("labirinto %d: textura do papel '%s' é a imagem do documento (%s)" % [fl, id, dpath2.get_file()], same and dif < 0.005, "dif=%.5f tex='%s'" % [dif, tex.resource_path if tex != null else "null"])
			if mesh == null or ref == null or mat == null:
				q._check("labirinto %d: papel '%s' tem QuadMesh/material/imagem de referência" % [fl, id], false, "")
				continue
			var want := float(ref.get_width()) / float(ref.get_height())
			var got := mesh.size.x / mesh.size.y
			q._check("labirinto %d: proporção do papel '%s' igual à do design (%.3f)" % [fl, id, want], absf(got - want) < 0.02, "got=%.3f size=%.3fx%.3f" % [got, mesh.size.x, mesh.size.y])
			var mip_ok: bool = img != null and img.has_mipmaps() and mat.texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			q._check("labirinto %d: papel '%s' com mipmaps e filtro anisotrópico" % [fl, id], mip_ok, "mip=%s filter=%d" % [str(img != null and img.has_mipmaps()), mat.texture_filter])
			var col := mat.albedo_color
			var lit_ok: bool = not mat.emission_enabled and mat.shading_mode == BaseMaterial3D.SHADING_MODE_PER_PIXEL and mat.roughness >= 0.85 and col.r >= 0.85 and col.g >= 0.85 and col.b >= 0.8
			q._check("labirinto %d: papel '%s' fosco, não emissivo e com brilho de papel" % [fl, id], lit_ok, "emission=%s shading=%d rough=%.2f albedo=%.2f,%.2f,%.2f" % [str(mat.emission_enabled), mat.shading_mode, mat.roughness, col.r, col.g, col.b])
			# frente da folha (normal +Z do QuadMesh) virada para a área do E, dentro da sala
			var area: Area3D = q._area("doc_" + id)
			var front_ok := false
			var a_dbg := "sem área hit_doc_%s" % id
			if area != null:
				var nrm: Vector3 = mi.global_transform.basis.z.normalized()
				var dvec: Vector3 = area.global_position - mi.global_position
				var dotv := nrm.dot(Vector3(dvec.x, 0.0, dvec.z).normalized())
				front_ok = dotv > 0.9 and absf(nrm.y) < 0.01
				a_dbg = "dot=%.2f normal=%.2f,%.2f,%.2f" % [dotv, nrm.x, nrm.y, nrm.z]
			q._check("labirinto %d: frente do papel '%s' virada para a sala (área do E na frente, não espelhado)" % [fl, id], front_ok, a_dbg)

		# capturas de evidência: B2 (os dois murais) e andar 1 (um gerado)
		if fl == -2 or fl == 1:
			for id in MAZE_DOCS:
				var raw2: Variant = nodes.get(id, null)
				if not (raw2 is MeshInstance3D and is_instance_valid(raw2)):
					continue
				var mi2 := raw2 as MeshInstance3D
				await _clean_shot(q, mi2, 1.2, "parede_%s_%s_12m" % ["b2" if fl == -2 else "andar%d" % fl, id])
				if fl == -2:
					var pr := await _player_shot(q, mi2, 1.2, "jogador_%s_12m" % id)
					q._check("B2: prompt 'LER O ...' aparece mirando o papel '%s' a 1,2 m" % id, pr.to_upper().contains("LER"), pr)
					await _player_shot(q, mi2, 0.62, "jogador_%s_06m" % id)

	# --- 3) B2: o que o zoom abre ao interagir é a MESMA imagem do mesh
	Game.run["maze_floor"] = -2
	q.main._load_location("labirinto", "", false)
	await q._w(1.0)
	q._connect_player()
	var b2: Dictionary = q.main.world.get("_doc_nodes")
	var wall_hash := {}
	for id in MAZE_DOCS:
		var raws: Variant = b2.get(id, null)
		if raws is MeshInstance3D and _mat(raws as MeshInstance3D) != null:
			var t2: Texture2D = _mat(raws as MeshInstance3D).albedo_texture
			if t2 != null and t2.get_image() != null:
				wall_hash[id] = _sha(t2.get_image())
	for id in MAZE_DOCS:
		q.main.read_doc(id)
		await q._w(0.7)
		var zimg: Variant = q.main.zoom.get("_image") if q.main.zoom != null else null
		var ztex: Texture2D = (zimg as TextureRect).texture if zimg is TextureRect else null
		var zhash := _sha(ztex.get_image()) if ztex != null and ztex.get_image() != null else ""
		var whash := str(wall_hash.get(id, "?"))
		q._check("zoom de '%s' (ao interagir) mostra a mesma imagem do papel na parede" % id, zhash != "" and zhash == whash, "zoom=%s parede=%s path=%s" % [zhash.substr(0, 12), whash.substr(0, 12), ztex.resource_path if ztex != null else "null"])
		await q._shot("zoom_%s" % id)
		await q._close_modals()
		await q._w(0.3)
