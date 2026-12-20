extends RefCounted
## Fase de QA `docs_layout` — todos os designs de documento são renderizados e conferidos.
##   uso:  bash C:/dm-work/agents/tools/qa_slot.sh t1 docs_layout
## Fontes:
##   - `data/doc_layout.json`: manifesto gerado por `tools/doc_layout_audit.py` (roda o
##     `tools/gen_doc_designs.py` e grava a caixa de cada texto e de cada carimbo);
##   - `data/doc_layout_antigo.json`: fixture com a geometria ANTIGA (Ramais sobreposto,
##     caderno/mochila/carimbos vazando) — o mesmo detector tem de ACUSAR essa fixture,
##     senão a checagem não prova nada;
##   - `AsFitasDocs.DESIGNS`: todo design mapeado tem de abrir no zoom, com a imagem e o
##     título certos, e o PNG tem de bater com o manifesto (tamanho + tinta em cada caixa).
##
## Regras (iguais às do auditor): margem de segurança de 20 px em toda a borda da folha;
## sobreposição = interseção com >= 3 px de largura E >= 3 px de altura.

const MARGIN := 20.0
const TOL := 3.0
## designs que apontam para arte existente em assets/props (não são gerados pelo gen_doc_designs)
const PROPS := ["res://assets/props/calendar.png", "res://assets/props/fish_photo.png"]
## fora do escopo do a16_docs (o bilhete/carta da Glados é do a19_glados)
const GLADOS_PATHS := ["res://assets/docs/bilhete_glados.png"]
const GLADOS_DOCS := ["desk_carta_glados"]
## capturas do zoom dos documentos que mudaram nesta frente (evidência "depois")
const ZOOM_SHOTS := {
	"LISTA DE RAMAIS": "ramais",
	"AVISO DE LACRE — SETOR LESTE": "lacre",
	"REQUISIÇÃO DE MATERIAL": "requisicao",
	"LOG DO LINUS — TRECHO": "log_linus",
	"GAVETA — VOLTORN, G.": "gaveta_voltorn",
	"CADERNO DE REGISTRO": "caderno_registro",
	"FICHA C-01": "ficha_c01",
	"FICHA C-13": "ficha_c13",
	"ANÁLISE DO EXTERIOR — JERICÓ": "analise_jerico",
	"FICHA DE OBJETO — MOCHILA": "mochila",
	"QUADRO DE CORTIÇA": "quadro_cortica",
}


static func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	return JSON.parse_string(f.get_as_text())


static func _overlap(entry: Dictionary) -> Dictionary:
	var boxes: Array = entry.get("boxes", [])
	var sz: Array = entry.get("size", [0, 0])
	var w := float(sz[0])
	var h := float(sz[1])
	var ov: Array = []
	var oob: Array = []
	for i in range(boxes.size()):
		var a: Array = boxes[i]
		var ta := str(a[5]) if a.size() > 5 else "?"
		if float(a[0]) < MARGIN or float(a[1]) < MARGIN or float(a[2]) > w - MARGIN or float(a[3]) > h - MARGIN:
			oob.append(ta.substr(0, 30))
		for j in range(i + 1, boxes.size()):
			var b: Array = boxes[j]
			var iw: float = minf(float(a[2]), float(b[2])) - maxf(float(a[0]), float(b[0]))
			var ih: float = minf(float(a[3]), float(b[3])) - maxf(float(a[1]), float(b[1]))
			if iw >= TOL and ih >= TOL:
				ov.append("%s × %s" % [ta.substr(0, 26), (str(b[5]) if b.size() > 5 else "?").substr(0, 26)])
	return {"ov": ov, "oob": oob}


## A caixa tem contraste de texto de verdade no PNG? (desvio-padrão da luminância amostrada)
static func _box_contrast(img: Image, box: Array) -> float:
	var iw := img.get_width()
	var ih := img.get_height()
	var x0 := clampi(int(floor(float(box[0]))), 0, iw - 1)
	var y0 := clampi(int(floor(float(box[1]))), 0, ih - 1)
	var x1 := clampi(int(ceil(float(box[2]))), x0 + 1, iw)
	var y1 := clampi(int(ceil(float(box[3]))), y0 + 1, ih)
	# amostra a caixa inteira (passo 2 so em caixas grandes), como o auditor em Python
	var px_area := (x1 - x0) * (y1 - y0)
	var step_x: int = 2 if px_area > 60000 else 1
	var step_y: int = step_x
	var n := 0
	var s := 0.0
	var s2 := 0.0
	var yy := y0
	while yy < y1:
		var xx := x0
		while xx < x1:
			var l := img.get_pixel(xx, yy).get_luminance()
			n += 1
			s += l
			s2 += l * l
			xx += step_x
		yy += step_y
	if n < 2:
		return 0.0
	var mean := s / float(n)
	return sqrt(maxf(0.0, s2 / float(n) - mean * mean))


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	q.main._load_location("escritorio", "", false)
	await q._w(1.0)
	q._connect_player()

	var designs: Dictionary = AsFitasDocs.DESIGNS
	var manifest: Variant = _load_json("res://data/doc_layout.json")
	var ok_manifest: bool = manifest is Dictionary and (manifest as Dictionary).has("designs")
	q._check("data/doc_layout.json existe e abre (manifesto do auditor)", ok_manifest, "res://data/doc_layout.json")
	if not ok_manifest:
		return
	var mdesigns: Dictionary = (manifest as Dictionary)["designs"]

	# ---------------- 1) o manifesto cobre todo design gerado
	var faltando: Array = []
	var n_gerados := 0
	for title: String in designs.keys():
		var path := str(designs[title])
		if path in PROPS:
			continue
		n_gerados += 1
		if not mdesigns.has(path):
			faltando.append(path.get_file())
	q._check("o manifesto cobre os 34 designs gerados (DESIGNS tem %d, %d em assets/props)" % [designs.size(), PROPS.size()],
		faltando.is_empty() and n_gerados == 34 and mdesigns.size() == 34,
		"gerados=%d manifesto=%d faltando=%s" % [n_gerados, mdesigns.size(), str(faltando)])
	var sobrando: Array = []
	for path: String in mdesigns.keys():
		if not (path in designs.values()):
			sobrando.append(str(path).get_file())
	q._check("todo design do manifesto é usado por AsFitasDocs.DESIGNS", sobrando.is_empty(), str(sobrando))

	# ---------------- 2) sobreposição / vazamento no manifesto atual
	var com_ov: Array = []
	var com_oob: Array = []
	var sem_caixas: Array = []
	for path: String in mdesigns.keys():
		var entry: Dictionary = mdesigns[path]
		var res := _overlap(entry)
		if not (res["ov"] as Array).is_empty():
			com_ov.append("%s: %s" % [str(path).get_file(), " | ".join(res["ov"])])
		if not (res["oob"] as Array).is_empty():
			com_oob.append("%s: %s" % [str(path).get_file(), " | ".join(res["oob"])])
		if (entry.get("boxes", []) as Array).is_empty():
			sem_caixas.append(str(path).get_file())
	q._check("nenhum texto sobreposto em nenhum dos 34 designs (interseção >= 3 px nos dois eixos)", com_ov.is_empty(), " | ".join(com_ov).substr(0, 260))
	q._check("nenhum texto vaza da margem de 20 px da folha", com_oob.is_empty(), " | ".join(com_oob).substr(0, 260))
	q._check("todo design tem caixas de texto registradas", sem_caixas.is_empty(), str(sem_caixas))

	# ---------------- 3) o mesmo detector ACUSA a geometria antiga (fixture) — falharia no Ramais velho
	var antigo: Variant = _load_json("res://data/doc_layout_antigo.json")
	var ok_fix: bool = antigo is Dictionary and (antigo as Dictionary).has("designs")
	q._check("data/doc_layout_antigo.json (fixture da geometria antiga) existe e abre", ok_fix, "res://data/doc_layout_antigo.json")
	if ok_fix:
		var fdesigns: Dictionary = (antigo as Dictionary)["designs"]
		var acusados := 0
		var ramais_ov := 0
		var detalhe: Array = []
		for path: String in fdesigns.keys():
			var res2 := _overlap(fdesigns[path])
			var n := (res2["ov"] as Array).size() + (res2["oob"] as Array).size()
			if n > 0:
				acusados += 1
			if str(path).ends_with("ramais.png"):
				ramais_ov = (res2["ov"] as Array).size()
				detalhe.append("ramais: " + " | ".join(res2["ov"]))
		q._check("o detector acusa o Ramais antigo (texto sobreposto na linha do Arquivo Morto)", ramais_ov >= 1, "sobreposições=%d %s" % [ramais_ov, " ".join(detalhe)])
		q._check("o detector acusa os 7 designs antigos com defeito (Ramais, requisição, caderno, mochila, análise, fichas C-01/C-13)", acusados == 7, "acusados=%d de %d" % [acusados, fdesigns.size()])

	# ---------------- 4) PNG x manifesto: tamanho igual e tinta em cada caixa
	var tam_ruim: Array = []
	var tinta_ruim: Array = []
	var png_ruim: Array = []
	for path: String in mdesigns.keys():
		var entry2: Dictionary = mdesigns[path]
		var abs_path: String = ProjectSettings.globalize_path(path)
		if not FileAccess.file_exists(abs_path):
			png_ruim.append(str(path).get_file())
			continue
		var img := Image.load_from_file(abs_path)
		if img == null:
			png_ruim.append(str(path).get_file())
			continue
		var sz: Array = entry2.get("size", [0, 0])
		if img.get_width() != int(sz[0]) or img.get_height() != int(sz[1]):
			tam_ruim.append("%s %dx%d != %sx%s" % [str(path).get_file(), img.get_width(), img.get_height(), str(sz[0]), str(sz[1])])
			continue
		if img.is_compressed():
			img.decompress()
		for b: Array in (entry2.get("boxes", []) as Array):
			if _box_contrast(img, b) < 0.03:
				tinta_ruim.append("%s: %s" % [str(path).get_file(), (str(b[5]) if b.size() > 5 else "?").substr(0, 28)])
	q._check("cada design em disco é um PNG legível com o tamanho do manifesto", png_ruim.is_empty() and tam_ruim.is_empty(), ("%s %s" % [str(png_ruim), str(tam_ruim)]).substr(0, 260))
	q._check("cada caixa do manifesto tem texto (contraste) no PNG: o manifesto não está velho", tinta_ruim.is_empty(), " | ".join(tinta_ruim).substr(0, 260))

	# ---------------- 5) grafia: nenhum documento meu grafa "Lynnus" (Glados fica com o a19_glados)
	var nomes_ruins: Array = []
	for k: String in AsFitasDocs.DOCS.keys():
		if k in GLADOS_DOCS:
			continue
		var d: Dictionary = AsFitasDocs.DOCS[k]
		for field: String in ["title", "meta", "body"]:
			if str(d.get(field, "")).to_lower().contains("lynnus"):
				nomes_ruins.append("%s.%s" % [k, field])
	var txt_ruins: Array = []
	for path: String in mdesigns.keys():
		if path in GLADOS_PATHS:
			continue
		for b: Array in (mdesigns[path].get("boxes", []) as Array):
			if b.size() > 5 and str(b[5]).to_lower().contains("lynnus"):
				txt_ruins.append("%s: %s" % [str(path).get_file(), str(b[5]).substr(0, 30)])
	q._check("documentos (textos de documents.gd) usam 'Linus', não 'Lynnus'", nomes_ruins.is_empty(), str(nomes_ruins).substr(0, 200))
	q._check("designs (texto desenhado nos PNGs) usam 'Linus', não 'Lynnus'", txt_ruins.is_empty(), " | ".join(txt_ruins).substr(0, 240))
	var docs_linus := 0
	for k: String in AsFitasDocs.DOCS.keys():
		var dd: Dictionary = AsFitasDocs.DOCS[k]
		if (str(dd.get("body", "")) + str(dd.get("meta", "")) + str(dd.get("title", ""))).to_lower().contains("linus"):
			docs_linus += 1
	q._check("8 documentos citam o Dr. Linus/L. Linus (lacre, ramais, requisição, log, 4 arquivos do desktop)", docs_linus >= 8, "n=%d" % docs_linus)

	# ---------------- 6) cada design ABRE no zoom, com a imagem e o título certos, inteiro na tela
	var zoom_ruim: Array = []
	var n_render := 0
	for title2: String in designs.keys():
		var path2 := str(designs[title2])
		if not mdesigns.has(path2):
			continue
		q.main._show_note(title2, "", "")
		await q._w(0.22)
		n_render += 1
		var zimg: Variant = q.main.zoom.get("_image") if q.main.zoom != null else null
		var ztex := ""
		if zimg is TextureRect and (zimg as TextureRect).texture != null:
			ztex = (zimg as TextureRect).texture.resource_path
		var zt: Variant = q.main.zoom.get("_title") if q.main.zoom != null else null
		var ztitle := str((zt as Label).text) if zt is Label else ""
		var ok_open: bool = q.main.zoom != null and q.main.zoom.visible and ztex.ends_with(path2.get_file()) \
			and ztitle.to_upper() == title2.to_upper() and not (q.main.note != null and q.main.note.visible)
		# imagem inteira dentro do palco (KEEP_ASPECT_CENTERED em _image, sem zoom/rotação)
		var inside := false
		var fit_scale := 0.0
		if zimg is TextureRect and (zimg as TextureRect).texture != null:
			var tsize: Vector2 = (zimg as TextureRect).texture.get_size()
			var rsize: Vector2 = (zimg as TextureRect).size
			if tsize.x > 0.0 and tsize.y > 0.0 and rsize.x > 0.0 and rsize.y > 0.0:
				fit_scale = minf(rsize.x / tsize.x, rsize.y / tsize.y)
				var drawn := tsize * fit_scale
				inside = drawn.x <= rsize.x + 1.0 and drawn.y <= rsize.y + 1.0 and fit_scale > 0.15
		if not ok_open or not inside:
			zoom_ruim.append("%s(open=%s inside=%s fit=%.2f)" % [path2.get_file(), str(ok_open), str(inside), fit_scale])
		if ZOOM_SHOTS.has(title2):
			var sk := str(ZOOM_SHOTS[title2])
			await q._shot("docs_layout_ramais_zoom" if sk == "ramais" else "docs_layout_zoom_" + sk)
		q.main.zoom.close()
		await q._w(0.12)
	q._check("todos os 34 designs abrem no ZOOM com imagem + título certos e cabem inteiros no palco", zoom_ruim.is_empty() and n_render == 34, "render=%d | %s" % [n_render, " ".join(zoom_ruim).substr(0, 240)])

	# ---------------- 7) desktop do Dr. Linus (texto, 5 arquivos) continua cabendo no leitor
	q.main.zoom.close()
	await q._w(0.1)
	q.main._show_note("DESKTOP DO DR. LINUS", AsFitasDocs.desktop_text() + "\n\nO diagrama das válvulas está aberto no canto da tela.", "L. LINUS  ·  SESSÃO ATIVA")
	var dw := 0.0
	while dw < 6.0:
		await q._w(0.15)
		dw += 0.15
		if q.main.note != null and q.main.note.visible and not bool(q.main.note.call("fit_pending")):
			break
	var dfit: bool = q.main.note != null and q.main.note.visible and bool(q.main.note.call("body_fits"))
	var dtxt: bool = q.main.note != null and str(q.main.note.get("_title").text).to_upper() == "DESKTOP DO DR. LINUS"
	q._check("desktop do Dr. Linus (5 arquivos) abre no leitor, com o título novo, e cabe", dfit and dtxt and not q.main.zoom.visible, "fit=%s title_ok=%s chars=%d" % [str(dfit), str(dtxt), AsFitasDocs.desktop_text().length()])
	await q._close_modals()
	await q._w(0.2)

	# ---------------- 8) papel genérico do mundo e login do laptop: grafia canônica
	var gd_path := ProjectSettings.globalize_path("res://tools/gen_documents.py")
	var gd_txt := ""
	if FileAccess.file_exists(gd_path):
		var gf := FileAccess.open(gd_path, FileAccess.READ)
		if gf != null:
			gd_txt = gf.get_as_text()
	q._check("o papel genérico (tools/gen_documents.py) grafa 'L. Linus'/'L. LINUS', não 'Lynnus'",
		gd_txt.contains("L. LINUS") and gd_txt.contains("L. Linus") and not gd_txt.to_lower().contains("lynnus"),
		"linus=%s lynnus=%s chars=%d" % [str(gd_txt.contains("L. LINUS")), str(gd_txt.to_lower().contains("lynnus")), gd_txt.length()])
	q._check("assets/textures/paper_document.png existe (papel genérico do mundo)",
		FileAccess.file_exists(ProjectSettings.globalize_path("res://assets/textures/paper_document.png")), "")

	Game.set_flag("laptop_open", false)
	q.main.open_laptop()
	await q._w(0.45)
	var lk: Variant = q.main.lock
	var lk_mode := str(lk.get("_mode")) if lk != null else ""
	var lt: Variant = lk.get("_title") if lk != null else null
	var lh: Variant = lk.get("_hint") if lk != null else null
	var login_txt := (str((lt as Label).text) if lt is Label else "") + " | " + (str((lh as Label).text) if lh is Label else "")
	var uf: Variant = lk.get("_user_field") if lk != null else null
	var pf: Variant = lk.get("_pass_field") if lk != null else null
	if uf is LineEdit:
		(uf as LineEdit).text = "l. linus"
	if pf is LineEdit:
		(pf as LineEdit).text = "piedade2004"
	await q._w(0.15)
	await q._shot("docs_layout_login_linus")
	if lk != null:
		lk.call("_submit")
	await q._w(0.45)
	var login_ok: bool = (lk_mode == "login" and bool(Game.get_flag("laptop_open", false))
		and q.main.note != null and q.main.note.visible
		and str(q.main.note.get("_title").text).to_upper() == "DESKTOP DO DR. LINUS")
	q._check("tela de login mostra 'l. linus' (não 'l. lynnus') e aceita usuário 'l. linus' + PIEDADE2004 (abre o desktop do Dr. Linus)",
		login_ok and login_txt.to_lower().contains("l. linus") and not login_txt.to_lower().contains("l. lynnus"),
		"ok=%s mode=%s txt=%s" % [str(login_ok), lk_mode, login_txt.substr(0, 140)])
	await q._close_modals()
	await q._w(0.2)
