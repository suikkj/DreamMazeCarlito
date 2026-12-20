extends RefCounted
## Fase de QA "luz_corredor" — o balanço da lâmpada pendurada do corredor.
## Rode com:  bash C:/dm-work/agents/tools/qa_slot.sh t1 luz_corredor
##
## Pedido do autor: "A luz do corredor se mexe muito para a pouca luz que vem da lampada".
## Em duas poses (início do corredor, z=4,8, e a pose do print do autor, z=−3,4, perto do
## mapa), com a câmera no "tripé" (o jogador fica sem o balanço de mão do _physics_process,
## que é da câmera e não da lâmpada), a fase grava 25 quadros em 8 s e mede:
##   - o CENTROIDE da mancha de luz da lâmpada/feixe, ponderado por (L−0,20)² numa grade
##     grossa 64×36 (célula ≈ 20 px): mede o feixe/pool como um todo, sem ser sequestrado
##     por brilhos especulares de 1–3 px no chão molhado (esses saem só como informação);
##   - a variação da luminância média da mancha e de cada terço lateral (o feixe varrendo);
##   - a inclinação do CORPO da lâmpada em relação à vertical (graus), se o FEIXE fx_* e a
##     OmniLight ficaram parados (≤ 1 mm) e se o topo do cabo continua na laje (≤ 2 cm).
## Medido na base ui-v2 (01d6593), 25 quadros em 8 s por pose:
##  ANTES (tween de ±2° no holder, pivô no chão do cone, cone junto, topo do cabo varrendo
##  20,6 cm): centróide da mancha 29,5 px (início) e 8,5 px (pose autor); mancha com
##  oscilação 0,044/0,014 e terços até 0,093.
##  DEPOIS: 1,6 / 1,5 px (-94,6 % / -82,5 %), mancha 0,005/0,002, terços ≤ 0,008, corpo
##  0,28°/0,24°, topo do cabo 1,0 cm, feixe/luz 0,0000 (o resíduo é a borda da sombra da
##  cúpula cruzando o ROI, não a luz — a luz fica parada). Ver REPORT_a05_luz_corredor.md.
## Aceite: centroide ≤ MAX_SHIFT_PX, luz estável (≤ MAX_MEAN_SPAN / MAX_THIRD_SPAN),
## corpo ≤ MAX_LAMP_DEG, feixe/luz parados e topo do cabo na laje.

const N_FRAMES := 25
const SPAN_S := 8.0
const GW := 320                 # grade fina (média/terços; centróide sensível só informativo)
const GH := 180
const BW := 64                  # grade grossa do centróide da mancha (média 5×5 da grade fina)
const BH := 36
const GATE := 0.20              # só pixels acima disto pesam no centróide
## Regiões (frações do quadro) em volta da lâmpada pendente + cone, sem os praticáveis do teto.
const POSES := [
	{"tag": "inicio", "pos": Vector3(0.0, 0.05, 4.8), "roi": Rect2(0.43, 0.34, 0.14, 0.34)},
	{"tag": "autor", "pos": Vector3(0.0, 0.05, -3.4), "roi": Rect2(0.39, 0.19, 0.22, 0.60)},
]
const MAX_SHIFT_PX := 3.5     # desloc. máx. do centróide da mancha em relação à média (px 1280×720; antes 29,5/8,5)
const MAX_MEAN_SPAN := 0.010  # oscilação máx. da luminância média da mancha (antes 0,044/0,014)
const MAX_THIRD_SPAN := 0.012 # oscilação máx. de cada terço lateral (antes até 0,083)
const MAX_LAMP_DEG := 0.70    # amplitude máx. do corpo da lâmpada (graus; antes 2,0°)
const MIN_LAMP_DEG := 0.12    # e o corpo continua vivo (não virou estátua)
const MAX_TOP_M := 0.020      # o topo do cabo não descola da laje (m; antes 0,207 m)
const MIN_MEAN := 0.050       # mancha legível (média de luminância da ROI)
const SAVE_AT := [0, 8, 16]


## Centroide ponderado (L−gate)² de uma grade gw×gh, dentro de `roi` (frações do quadro).
static func _centroid(im: Image, roi: Rect2, gw: int, gh: int) -> Array:
	var x0 := clampi(int(floor(roi.position.x * gw)), 0, gw - 1)
	var x1 := clampi(int(ceil((roi.position.x + roi.size.x) * gw)), x0 + 1, gw)
	var y0 := clampi(int(floor(roi.position.y * gh)), 0, gh - 1)
	var y1 := clampi(int(ceil((roi.position.y + roi.size.y) * gh)), y0 + 1, gh)
	var sw := 0.0
	var sx := 0.0
	var sy := 0.0
	for y in range(y0, y1):
		for x in range(x0, x1):
			var c := im.get_pixel(x, y)
			var l := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			if l > GATE:
				var wg := (l - GATE) * (l - GATE)
				sw += wg
				sx += wg * float(x)
				sy += wg * float(y)
	if sw <= 0.00001:
		return [0.0, 0.0, 0.0]
	return [sx / sw, sy / sw, sw]


## Centróide da MANCHA numa grade 64×36 obtida por média 5×5 da grade fina 320×180
## (célula = 20 px do quadro): o brilho médio da célula não é sequestrado por glint de 1–3 px.
static func _blob_centroid(im: Image, roi: Rect2) -> Array:
	var bx0 := clampi(int(floor(roi.position.x * BW)), 0, BW - 1)
	var bx1 := clampi(int(ceil((roi.position.x + roi.size.x) * BW)), bx0 + 1, BW)
	var by0 := clampi(int(floor(roi.position.y * BH)), 0, BH - 1)
	var by1 := clampi(int(ceil((roi.position.y + roi.size.y) * BH)), by0 + 1, BH)
	var sw := 0.0
	var sx := 0.0
	var sy := 0.0
	for by in range(by0, by1):
		for bx in range(bx0, bx1):
			var s := 0.0
			for yy in range(by * 5, by * 5 + 5):
				for xx in range(bx * 5, bx * 5 + 5):
					var c := im.get_pixel(xx, yy)
					s += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			var l := s / 25.0
			if l > GATE:
				var wg := (l - GATE) * (l - GATE)
				sw += wg
				sx += wg * (float(bx) + 0.5)
				sy += wg * (float(by) + 0.5)
	if sw <= 0.00001:
		return [0.0, 0.0, 0.0]
	return [sx / sw, sy / sw, sw]


static func _frame_stats(img: Image, roi: Rect2) -> Dictionary:
	var im: Image = img.duplicate()
	im.convert(Image.FORMAT_RGB8)
	im.resize(GW, GH, Image.INTERPOLATE_BILINEAR)
	var x0 := clampi(int(floor(roi.position.x * GW)), 0, GW - 1)
	var x1 := clampi(int(ceil((roi.position.x + roi.size.x) * GW)), x0 + 1, GW)
	var y0 := clampi(int(floor(roi.position.y * GH)), 0, GH - 1)
	var y1 := clampi(int(ceil((roi.position.y + roi.size.y) * GH)), y0 + 1, GH)
	var lsum := 0.0
	var n := 0
	var thirds := [0.0, 0.0, 0.0]
	var thirds_n := [0, 0, 0]
	for y in range(y0, y1):
		for x in range(x0, x1):
			var c := im.get_pixel(x, y)
			var l := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			lsum += l
			n += 1
			var k := int((x - x0) * 3 / (x1 - x0))
			thirds[k] += l
			thirds_n[k] += 1
	var t_out := []
	for k in 3:
		t_out.append(thirds[k] / float(maxi(int(thirds_n[k]), 1)))
	var blob := _blob_centroid(im, roi)
	var fine := _centroid(im, roi, GW, GH)
	return {
		"mean": lsum / float(maxi(n, 1)), "thirds": t_out,
		"bx": float(blob[0]), "by": float(blob[1]), "bw": float(blob[2]),
		"fx": float(fine[0]) / float(GW), "fy": float(fine[1]) / float(GH),
	}


## Uma pose: teleporta, congela o "tripé" (balanço de mão do jogador), grava N quadros em SPAN_S.
static func _measure(q, player, lamp: Node3D, pose: Dictionary, fx_node: Node3D, light: OmniLight3D) -> Dictionary:
	var tag := str(pose["tag"])
	var roi: Rect2 = pose["roi"]
	player.teleport(pose["pos"], 0.0)
	await q._pframes(4)
	player.set_pitch(0.0)
	await q._w(1.0)
	player.set_physics_process(false)
	await q._w(0.3)
	q._quiet_screen()
	var t0 := Time.get_ticks_msec()
	var xs: Array[float] = []
	var ys: Array[float] = []
	var fxs: Array[float] = []
	var fys: Array[float] = []
	var means: Array[float] = []
	var thirds: Array = []
	var tilt_deg: Array[float] = []
	var tops: Array[Vector3] = []
	var fx_moved := 0.0
	var light_moved := 0.0
	var fx0 := Transform3D.IDENTITY
	var lx0 := Vector3.ZERO
	if fx_node != null:
		fx0 = fx_node.global_transform
	if light != null:
		lx0 = light.global_position
	var img_size := Vector2i.ZERO
	for i in N_FRAMES:
		var due := int(round(float(i) * SPAN_S / float(N_FRAMES - 1) * 1000.0))
		var now := Time.get_ticks_msec() - t0
		if due > now:
			await q._w(float(due - now) / 1000.0)
		var img: Image = await q._grab_scene()
		img_size = img.get_size()
		if i in SAVE_AT:
			img.save_png(q.out_dir.path_join("luz_corredor_%s_%02d.png" % [tag, i]))
		var st := _frame_stats(img, roi)
		xs.append(float(st["bx"]))
		ys.append(float(st["by"]))
		fxs.append(float(st["fx"]))
		fys.append(float(st["fy"]))
		means.append(float(st["mean"]))
		thirds.append(st["thirds"])
		# corpo da lâmpada: o quanto a instância GLB se afasta da vertical (o holder pode girar antes do conserto)
		var body: Node3D = lamp.get_child(0) as Node3D if lamp.get_child_count() > 0 else null
		var tilt := 0.0
		if body != null:
			tilt = rad_to_deg(body.global_transform.basis.y.angle_to(Vector3.UP))
			tilt_deg.append(tilt)
			tops.append(body.global_transform.origin)   # topo do cabo (origem da instância GLB = laje)
		if fx_node != null:
			fx_moved = maxf(fx_moved, fx_node.global_transform.origin.distance_to(fx0.origin) + rad_to_deg(fx_node.global_transform.basis.get_euler().length()))
		if light != null:
			light_moved = maxf(light_moved, light.global_position.distance_to(lx0))
		print("[LUZ] %s f=%02d t=%.2f mancha=(%.2f,%.2f) w=%.1f mean=%.4f thirds=(%.4f,%.4f,%.4f) tilt=%.3f° fino=(%.4f,%.4f)" % [tag, i, float(Time.get_ticks_msec() - t0) / 1000.0, float(st["bx"]), float(st["by"]), float(st["bw"]), float(st["mean"]), float(st["thirds"][0]), float(st["thirds"][1]), float(st["thirds"][2]), tilt, float(st["fx"]), float(st["fy"])])
	player.set_physics_process(true)
	var px_x := float(img_size.x) / float(BW)
	var px_y := float(img_size.y) / float(BH)
	var n := xs.size()
	var mx := 0.0
	var my := 0.0
	var fmx := 0.0
	var fmy := 0.0
	for i in n:
		mx += xs[i]
		my += ys[i]
		fmx += fxs[i]
		fmy += fys[i]
	mx /= float(maxi(n, 1))
	my /= float(maxi(n, 1))
	fmx /= float(maxi(n, 1))
	fmy /= float(maxi(n, 1))
	var shift_px := 0.0
	var span_x := 0.0
	var span_y := 0.0
	var fine_shift := 0.0
	var mean_min := 1.0
	var mean_max := 0.0
	var mean0 := 0.0
	var t_spans := [0.0, 0.0, 0.0]
	if n > 0:
		var x_min := xs[0]
		var x_max := xs[0]
		var y_min := ys[0]
		var y_max := ys[0]
		for i in n:
			shift_px = maxf(shift_px, Vector2((xs[i] - mx) * px_x, (ys[i] - my) * px_y).length())
			fine_shift = maxf(fine_shift, Vector2((fxs[i] - fmx) * float(img_size.x), (fys[i] - fmy) * float(img_size.y)).length())
			x_min = minf(x_min, xs[i])
			x_max = maxf(x_max, xs[i])
			y_min = minf(y_min, ys[i])
			y_max = maxf(y_max, ys[i])
			mean_min = minf(mean_min, means[i])
			mean_max = maxf(mean_max, means[i])
			mean0 += means[i]
		span_x = (x_max - x_min) * px_x
		span_y = (y_max - y_min) * px_y
		mean0 /= float(n)
		for k in 3:
			var tmin := 1.0
			var tmax := 0.0
			for i in n:
				tmin = minf(tmin, float(thirds[i][k]))
				tmax = maxf(tmax, float(thirds[i][k]))
			t_spans[k] = tmax - tmin
	var tilt_max := 0.0
	for r in tilt_deg:
		tilt_max = maxf(tilt_max, r)
	var top_span := 0.0
	if tops.size() > 1:
		var lo := tops[0]
		var hi := tops[0]
		for v in tops:
			lo = Vector3(minf(lo.x, v.x), minf(lo.y, v.y), minf(lo.z, v.z))
			hi = Vector3(maxf(hi.x, v.x), maxf(hi.y, v.y), maxf(hi.z, v.z))
		top_span = (hi - lo).length()
	var out := {
		"tag": tag, "frames": n, "size": img_size, "roi": roi, "px": [mx * px_x, my * px_y],
		"shift": shift_px, "span_x": span_x, "span_y": span_y, "fine_shift": fine_shift, "mean": mean0,
		"mean_span": (mean_max - mean_min) if n > 0 else 0.0,
		"thirds_span": t_spans, "tilt_max": tilt_max, "top_span": top_span, "fx_moved": fx_moved, "light_moved": light_moved,
	}
	print("[LUZ2] %s quadros=%d tamanho=%s roi=%s mancha_média=(%.1f,%.1f)px desloc_máx=%.2fpx span=(%.2f×%.2f)px mean=%.4f span=%.4f terços_span=(%.4f,%.4f,%.4f) tilt_máx=%.3f° topo_cabo=%.2fcm fx_moveu=%.4f light_moveu=%.5f (centroide_fino=%.1fpx)" % [tag, n, str(img_size), str(roi), mx * px_x, my * px_y, shift_px, span_x, span_y, mean0, out["mean_span"], t_spans[0], t_spans[1], t_spans[2], tilt_max, top_span * 100.0, fx_moved, light_moved, fine_shift])
	return out


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261224)
	q.main._load_location("corredor", "", false)
	await q._w(1.8)
	q._connect_player()
	var player = q.main.player
	var lamp: Node3D = q.main.world.find_child("corredor_swinging_lamp", true, false)
	q._check("lâmpada pendurada do corredor existe", lamp != null, "")
	if lamp == null:
		return
	var fx_node: Node3D = q.main.world.find_child("corredor_lamp_fx", true, false)
	var light: OmniLight3D = q.main.world.find_child("corredor_lamp_light", true, false)
	var res: Array = []
	for pose in POSES:
		res.append(await _measure(q, player, lamp, pose, fx_node, light))
	var worst_shift := 0.0
	var worst_mean_span := 0.0
	var worst_third_span := 0.0
	var min_mean := 1.0
	var max_tilt := 0.0
	var max_top := 0.0
	var frames_ok := true
	var fx_fixed := true
	for r in res:
		var d: Dictionary = r
		worst_shift = maxf(worst_shift, float(d["shift"]))
		worst_mean_span = maxf(worst_mean_span, float(d["mean_span"]))
		for k in 3:
			worst_third_span = maxf(worst_third_span, float(d["thirds_span"][k]))
		min_mean = minf(min_mean, float(d["mean"]))
		max_tilt = maxf(max_tilt, float(d["tilt_max"]))
		max_top = maxf(max_top, float(d["top_span"]))
		frames_ok = frames_ok and int(d["frames"]) == N_FRAMES
		fx_fixed = fx_fixed and float(d["fx_moved"]) <= 0.001 and float(d["light_moved"]) <= 0.001
	q._check("lâmpada do corredor: feixe/mancha quase parado (desloc. máx. do centróide %.2f px ≤ %.2f px em 8 s)" % [worst_shift, MAX_SHIFT_PX], frames_ok and worst_shift <= MAX_SHIFT_PX, "worst_shift=%.2f" % worst_shift)
	q._check("lâmpada do corredor: luz estável (oscilação da mancha %.4f ≤ %.3f e dos terços %.4f ≤ %.3f)" % [worst_mean_span, MAX_MEAN_SPAN, worst_third_span, MAX_THIRD_SPAN], frames_ok and worst_mean_span <= MAX_MEAN_SPAN and worst_third_span <= MAX_THIRD_SPAN, "mean_span=%.4f thirds_span=%.4f" % [worst_mean_span, worst_third_span])
	q._check("lâmpada do corredor: corpo ainda oscila de leve (%.2f°, aceito entre %.2f° e %.2f°)" % [max_tilt, MIN_LAMP_DEG, MAX_LAMP_DEG], max_tilt >= MIN_LAMP_DEG and max_tilt <= MAX_LAMP_DEG, "tilt_max=%.2f" % max_tilt)
	q._check("lâmpada do corredor: feixe fx_* e OmniLight parados (≤ 1 mm) e topo do cabo na laje (≤ 2 cm)", fx_node != null and light != null and fx_fixed and max_top <= MAX_TOP_M, "fx=%s light=%s parados=%s topo=%.2fcm" % [str(fx_node != null), str(light != null), str(fx_fixed), max_top * 100.0])
	q._check("lâmpada do corredor: corredor legível (média mínima da mancha %.4f ≥ %.3f)" % [min_mean, MIN_MEAN], min_mean >= MIN_MEAN, "min_mean=%.4f" % min_mean)
