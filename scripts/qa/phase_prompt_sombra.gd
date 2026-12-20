extends RefCounted
## Fase de QA "prompt_sombra" (a10_prompt_sombra): sombra externa + contorno no
## texto de interação do HUD para o prompt ficar legível em qualquer fundo
## (porta branca, parede clara, fundo preto).
## Rode com:
##   DM_RES=1920x1080 bash C:/dm-work/agents/tools/qa_slot.sh <tag> prompt_sombra
##
## Mede no quadro REAL (PNG do viewport, 1920×1080), dentro do retângulo do
## texto tirado da métrica da fonte (não de chute no PNG):
##   L_fundo = média da luminância relativa do retângulo do texto + 6 px
##   L_letra = média dos 3 % mais claros do retângulo justo do texto
##   L_halo  = média dos 3 % mais escuros do retângulo do texto + 3 px (núcleo do
##             contorno/sombra; 5 % misturava a borda antisserrilhada e mascarava)
##   contraste(a,b) = (mais claro + 0,05) / (mais escuro + 0,05)   (WCAG 2.x)
## Alvo: ≥ 4,5:1 nas três situações (pior caso: porta branca da manutenção).
## Também grava as medidas em <out>/prompt_sombra_medidas.json.

const ALVO := 4.5


static func _lin(c: float) -> float:
	if c <= 0.04045:
		return c / 12.92
	return pow((c + 0.055) / 1.055, 2.4)


static func _lum(c: Color) -> float:
	return 0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b)


## Retângulo justo do texto desenhado por um Label (métrica da fonte; a caixa do
## Label ocupa a largura inteira quando o alinhamento é centralizado).
static func _text_rect(l: Label) -> Rect2:
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var ts := f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	var r := l.get_global_rect()
	var x := r.position.x
	if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
		x = r.position.x + (r.size.x - ts.x) * 0.5
	elif l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
		x = r.position.x + r.size.x - ts.x
	return Rect2(x, r.position.y, ts.x, ts.y)


## Luminâncias do retângulo `rect` (coordenadas do viewport) dentro de `img`.
static func _stats(img: Image, rect: Rect2) -> Dictionary:
	var w := img.get_width()
	var h := img.get_height()
	var x0 := clampi(int(floor(rect.position.x)), 0, w - 1)
	var y0 := clampi(int(floor(rect.position.y)), 0, h - 1)
	var x1 := clampi(int(ceil(rect.end.x)) + 1, 1, w)
	var y1 := clampi(int(ceil(rect.end.y)) + 1, 1, h)
	if x1 <= x0 or y1 <= y0:
		return {"l_bg": 0.0, "l_ink": 0.0, "l_halo": 0.0, "n": 0}
	var region: Image = img.get_region(Rect2i(x0, y0, x1 - x0, y1 - y0))
	var n := (x1 - x0) * (y1 - y0)
	var lums := PackedFloat32Array()
	lums.resize(n)
	var sum := 0.0
	var i := 0
	for yy in y1 - y0:
		for xx in x1 - x0:
			var t := _lum(region.get_pixel(xx, yy))
			lums[i] = t
			sum += t
			i += 1
	var s := lums.duplicate()
	s.sort()
	var hi_i := maxi(0, int(float(n) * 0.97))
	var lo_i := mini(n - 1, maxi(0, int(float(n) * 0.03) - 1))
	var hi_sum := 0.0
	for k in range(hi_i, n):
		hi_sum += s[k]
	var lo_sum := 0.0
	for k in range(0, lo_i + 1):
		lo_sum += s[k]
	return {
		"l_bg": sum / float(n),
		"l_ink": hi_sum / float(maxi(1, n - hi_i)),
		"l_halo": lo_sum / float(lo_i + 1),
		"n": n,
	}


static func _cr(a: float, b: float) -> float:
	return (maxf(a, b) + 0.05) / (minf(a, b) + 0.05)


## Estilo do texto: sombra (offset + alfa) e contorno (letra e cópia da sombra).
## `ok` = sombra preta com deslocamento, contorno fechado (alfa ≥ 0,95) e o
## contorno da sombra pelo menos da largura do contorno.
static func _style(l: Label) -> Dictionary:
	var sc: Color = l.get_theme_color("font_shadow_color")
	var oc: Color = l.get_theme_color("font_outline_color")
	var ox: int = l.get_theme_constant("shadow_offset_x")
	var oy: int = l.get_theme_constant("shadow_offset_y")
	var osz: int = l.get_theme_constant("outline_size")
	var sho: int = l.get_theme_constant("shadow_outline_size")
	return {
		"shadow_a": sc.a, "outline_a": oc.a, "ox": ox, "oy": oy, "outline": osz, "sho": sho,
		"ok": sc.a >= 0.9 and ox >= 2 and oy >= 2 and osz >= 2 and oc.a >= 0.95 and sho >= osz,
	}


static func _style_txt(s: Dictionary) -> String:
	return "sombra(a=%.2f, %d,%d) contorno(a=%.2f, %d px) contorno_sombra(%d px)" % [float(s["shadow_a"]), int(s["ox"]), int(s["oy"]), float(s["outline_a"]), int(s["outline"]), int(s["sho"])]


## Luminância nominal do preenchimento: `font_color` composto em sRGB sobre o
## contorno preto (o preenchimento é desenhado por cima do contorno). É o valor
## que a WCAG usa como "cor do texto"; o medido no PNG (top 3 %) fica abaixo em
## fonte serifada fina por causa do antisserrilhado.
static func _ink_nominal(l: Label) -> float:
	var c: Color = l.get_theme_color("font_color")
	return _lum(Color(c.r * c.a, c.g * c.a, c.b * c.a))


## Mede as duas linhas do prompt (nome e linha da tecla/ação) no quadro atual.
static func _measure_prompt(q, h: Hud) -> Dictionary:
	var img: Image = q.get_viewport().get_texture().get_image()
	var out := {"size": [img.get_width(), img.get_height()], "prompt": str(q.main.player.current_prompt)}
	var name_rect := _text_rect(h._prompt_name)
	var row_rect := _text_rect(h._prompt_key).merge(_text_rect(h._prompt_text))
	out["name_rect"] = [name_rect.position.x, name_rect.position.y, name_rect.size.x, name_rect.size.y]
	out["row_rect"] = [row_rect.position.x, row_rect.position.y, row_rect.size.x, row_rect.size.y]
	var items := [
		["name", name_rect, _ink_nominal(h._prompt_name)],
		["row", row_rect, minf(_ink_nominal(h._prompt_key), _ink_nominal(h._prompt_text))],
	]
	for item in items:
		var key := str(item[0])
		var r: Rect2 = item[1]
		var tight := _stats(img, r)
		var halo := _stats(img, r.grow(3.0))
		var bg := _stats(img, r.grow(6.0))
		var d := {
			"l_ink": float(tight["l_ink"]),
			"l_ink_nom": float(item[2]),
			"l_halo": float(halo["l_halo"]),
			"l_bg": float(bg["l_bg"]),
		}
		d["cr_ink_halo"] = _cr(float(d["l_ink"]), float(d["l_halo"]))
		d["cr_halo_bg"] = _cr(float(d["l_halo"]), float(d["l_bg"]))
		d["cr_ink_bg"] = _cr(float(d["l_ink"]), float(d["l_bg"]))
		d["cr_nom_bg"] = _cr(float(d["l_ink_nom"]), float(d["l_bg"]))
		out[key] = d
	return out


static func _log_measure(tag: String, m: Dictionary) -> void:
	for key in ["name", "row"]:
		var d: Dictionary = m[key]
		print("[PROMPT_SOMBRA] %s %s: tinta=%.3f (nominal %.3f) halo=%.3f fundo=%.3f | tinta×halo=%.2f halo×fundo=%.2f tinta(medido)×fundo=%.2f tinta(nominal)×fundo=%.2f" % [
			tag, key, float(d["l_ink"]), float(d["l_ink_nom"]), float(d["l_halo"]), float(d["l_bg"]),
			float(d["cr_ink_halo"]), float(d["cr_halo_bg"]), float(d["cr_ink_bg"]), float(d["cr_nom_bg"])])


## Confere as duas linhas do prompt: a letra contra o próprio halo e o prompt
## contra o fundo (halo escuro em fundo claro; tinta clara em fundo escuro).
static func _check_contrast(q, tag: String, m: Dictionary, meas: Dictionary) -> void:
	meas[tag] = m
	var pior := 99.0
	var pior_quem := ""
	var sep := 99.0
	var sep_quem := ""
	for key in ["name", "row"]:
		var d: Dictionary = m[key]
		var a := float(d["cr_ink_halo"])
		var b := maxf(float(d["cr_halo_bg"]), float(d["cr_nom_bg"]))
		if a < pior:
			pior = a
			pior_quem = key
		if b < sep:
			sep = b
			sep_quem = key
	q._check("%s: contraste letra×halo ≥ %.1f:1 (pior=%.2f:1 na linha '%s')" % [tag, ALVO, pior, pior_quem], pior >= ALVO, "medidas=%s" % str(m.get("name", {})))
	q._check("%s: o prompt se separa do fundo (halo×fundo ou tinta×fundo ≥ %.1f:1, pior=%.2f:1 na linha '%s')" % [tag, ALVO, sep, sep_quem], sep >= ALVO, "")


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	Game.set_setting("osd_scale", 1.0, false)
	Game.set_setting("osd_legivel", false, false)
	Game.set_setting("objetivo_hud", 0.0, false)
	Game.set_setting("legendas", true, false)
	Game.settings_changed.emit()
	var meas := {}

	# ---------------------------------------------------------------- corredor: porta branca da manutenção (pior caso)
	q.main._load_location("corredor", "", false)
	await q._w(5.8)          # tempo para o cartão da sala sair e o rastreador assentar
	q._connect_player()
	var h: Hud = q.main.hud
	var pl = q.main.player
	pl.teleport(Vector3(0.55, 0.0, -5.55), -1.4)
	await q._pframes(3)
	await q._aim_at(q._area_center(q._area("maintenance_door")))
	await q._w(0.6)
	var pr := str(pl.current_prompt)
	q._check("corredor: o prompt da porta da manutenção aparece sobre a porta branca", pr.to_upper().contains("MANUTENÇÃO") and h._prompt_root.visible, "prompt='%s' nome='%s' acao='%s'" % [pr, h._prompt_name.text, h._prompt_text.text])
	# ---- estilo das linhas do prompt (sombra externa + contorno)
	var sn := _style(h._prompt_name)
	var sk := _style(h._prompt_key)
	var sx := _style(h._prompt_text)
	q._check("prompt: nome em itálico com sombra preta (alfa ≥ 0,9, offset ≥ 2 px) e contorno (≥ 2 px) + contorno da sombra ≥ contorno", bool(sn["ok"]), _style_txt(sn))
	q._check("prompt: tecla 'E' e ação em mono com sombra preta e contorno", bool(sk["ok"]) and bool(sx["ok"]), "E: %s | ação: %s" % [_style_txt(sk), _style_txt(sx)])
	await q._frames(3)
	await q._shot("prompt_sombra_porta")
	var m1 := _measure_prompt(q, h)
	_log_measure("porta_branca", m1)
	await _check_contrast(q, "porta branca da manutenção", m1, meas)
	# legenda + "anotado" na mesma pose (mesmo tratamento de sombra/contorno)
	h.subtitle("É sua culpa Carlito.", 4.0)
	await q._frames(3)
	q._check("legenda visível com 'anotado' na pose da porta", h._subtitle.visible and h._sub_note.visible, "")
	await q._shot("prompt_sombra_legenda")
	h.subtitle("", 0.1)
	await q._frames(2)

	# ---------------------------------------------------------------- escritório: laptop sobre a mesa
	q.main._load_location("escritorio", "", false)
	await q._w(5.8)
	q._connect_player()
	h = q.main.hud
	pl = q.main.player
	pl.teleport(Vector3(-0.15, 0.0, 0.92), 0.0)
	await q._pframes(3)
	var lap: Area3D = q._area_prefix("laptop")
	await q._aim_at(q._area_center(lap) if lap != null else Vector3(-0.15, 1.05, -0.28))
	await q._w(0.6)
	pr = str(pl.current_prompt)
	q._check("escritório: o prompt do laptop aparece sobre a mesa", pr.to_upper().contains("LAPTOP") and h._prompt_root.visible, "prompt='%s'" % pr)
	await q._frames(3)
	await q._shot("prompt_sombra_laptop")
	var m2 := _measure_prompt(q, h)
	_log_measure("laptop", m2)
	await _check_contrast(q, "laptop (mesa do escritório)", m2, meas)

	# ---------------------------------------------------------------- escritório: bilhete (papel claro na mesa)
	pl.teleport(Vector3(0.78, 0.0, 0.78), 0.0)
	await q._pframes(3)
	await q._aim_at(q._area_center(q._area("glados_note")))
	await q._w(0.6)
	pr = str(pl.current_prompt)
	q._check("escritório: o prompt do bilhete aparece sobre o papel claro", pr.to_upper().contains("BILHETE") and h._prompt_root.visible, "prompt='%s'" % pr)
	await q._frames(3)
	await q._shot("prompt_sombra_bilhete")
	var m3 := _measure_prompt(q, h)
	_log_measure("bilhete", m3)
	await _check_contrast(q, "bilhete (papel claro)", m3, meas)

	# ---------------------------------------------------------------- legenda e rastreador: mesmo tratamento
	var ssub := _style(h._subtitle)
	q._check("legenda (Cormorant itálico 34) com sombra preta e contorno", bool(ssub["ok"]), _style_txt(ssub))
	var sobj := _style(h._objective)
	var swher := _style(h._trk_where)
	q._check("rastreador do objetivo com sombra preta e contorno (título e destino)", bool(sobj["ok"]) and bool(swher["ok"]), "título: %s | destino: %s" % [_style_txt(sobj), _style_txt(swher)])

	# ---------------------------------------------------------------- HUD acima da camada VHS (filtro não borra o texto)
	var vhs_layer := -1
	if q.main.vhs_overlay != null:
		vhs_layer = int(q.main.vhs_overlay.layer)
	q._check("HUD (layer %d) acima da camada VHS (layer %d): o contorno não passa pelo filtro" % [int(h.layer), vhs_layer], int(h.layer) > vhs_layer, "")

	# ---------------------------------------------------------------- osd_legivel reforça o contorno
	var os0: int = h._prompt_name.get_theme_constant("outline_size")
	Game.set_setting("osd_legivel", true, false)
	await q._frames(3)
	var os1: int = h._prompt_name.get_theme_constant("outline_size")
	var ox1: int = h._prompt_name.get_theme_constant("shadow_offset_x")
	q._check("osd_legivel liga: contorno do prompt fica mais forte (%d → %d px, sombra %d px)" % [os0, os1, ox1], os1 > os0 and ox1 >= 3, "")
	await q._shot("prompt_sombra_legivel")
	Game.set_setting("osd_legivel", false, false)
	await q._frames(3)
	var os2: int = h._prompt_name.get_theme_constant("outline_size")
	q._check("osd_legivel desliga: contorno volta a %d px" % os0, os2 == os0, "")

	# ---------------------------------------------------------------- fontes/tamanhos preservados (ui_hud / hud_objective)
	q._check("fontes preservadas: nome Cormorant itálico 34, tecla/ação Plex Mono 20",
		h._prompt_name.get_theme_font("font").resource_path.ends_with("CormorantGaramond-Italic.ttf") and h._prompt_name.get_theme_font_size("font_size") == 34 and h._prompt_key.get_theme_font_size("font_size") == 20 and h._prompt_text.get_theme_font_size("font_size") == 20 and h._prompt_text.get_theme_font("font").resource_path.ends_with("IBMPlexMono-Regular.ttf"), "")

	# grava as medidas para o relatório
	var f := FileAccess.open(q.out_dir.path_join("prompt_sombra_medidas.json"), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(meas, "  "))
		f.close()
	Game.set_setting("osd_legivel", false, false)
	Game.save_disabled = false
