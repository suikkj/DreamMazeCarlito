extends VBoxContainer
## Bateria da câmera — ícone de bateria com 5 células que apagam da direita para
## a esquerda conforme descarrega (estilo camcorder/Outlast). No HUD v5 ele
## substitui o rótulo `bateria` + linha de 2 px no rodapé direito (pedido do
## autor, 20/12/2026).
##
## Linha de baixo: legenda em mono 15 + ícone (corpo, polo à direita e 5 células).
## Linha de cima (só com a visão noturna ligada): "● NV" em verde.
##
## Leitura: a célula i (0 = esquerda … 4 = direita) acende com a fração
## clamp(ratio * 5 - i, 0, 1); a última célula acesa tem preenchimento contínuo
## (a borda desce a cada ponto porcentual) e as células da direita apagam
## primeiro. Cores: branco-quente acima de 50 %, âmbar até 20 %, vermelho em
## ≤ 20 % (pulso lento), ≤ 8 % pisca + glitch VHS curto, 0 % vazio vermelho
## piscando + legenda "sem bateria".
## Ajustes lidos do autoload Game: `osd_scale` (via set_ui_scale, chamado pelo
## Hud._apply_margins), `fotossensibilidade` (pulso suave no lugar de piscar) e
## `reduzir_vhs` (sem glitch).
##
## API: `set_ratio(r)`, `set_ui_scale(s)`, `nv_label` ("● NV", que o
## Hud.set_night_vision liga/desliga). Para QA: `ratio`, `low`, `critical`,
## `empty`, `state`, `cell_count()`, `full_cells()`, `lit_cells()`,
## `cell_fill(i)`, `level_color()`, `shell_alpha()`, `last_cell_alpha()`,
## `glitch_strength()`, `caption`, `glyph`.

const CELLS := 5
const LOW_AT := 0.20
const CRITICAL_AT := 0.08
const BASE_SIZE := Vector2(96.0, 40.0)
const BASE_FONT := 15
const COL_WARM := Color(0.953, 0.914, 0.824)    # #F3E9D2 — cheia (branco-quente)
const COL_AMBER := Color(0.906, 0.698, 0.290)   # #E7B24A — âmbar
const COL_RED := Color(0.882, 0.231, 0.180)     # #E13B2E — vermelho
const COL_NV := Color(0.616, 1.0, 0.604)        # #9DFF9A — verde da visão noturna
const COL_SHELL := Color(0.86, 0.84, 0.78)      # HorrorUI.INK
const CAPTION_OK := "bateria"
const CAPTION_LOW := "bateria fraca"
const CAPTION_EMPTY := "sem bateria"

var nv_label: Label
var caption: Label
var glyph: _Glyph

var ratio := 1.0
var low := false
var critical := false
var empty := false
var state := "ok"
var _row: HBoxContainer
var _t := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_END
	size_flags_vertical = Control.SIZE_SHRINK_END
	add_theme_constant_override("separation", 1)
	# linha de cima: "● NV" (direita), só aparece com a visão noturna ligada
	var nv_row := HBoxContainer.new()
	nv_row.alignment = BoxContainer.ALIGNMENT_END
	nv_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(nv_row)
	nv_label = HorrorUI.mono("● NV", BASE_FONT, COL_NV)
	nv_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	nv_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nv_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	nv_label.add_theme_constant_override("outline_size", 4)
	nv_label.visible = false
	nv_row.add_child(nv_label)
	# linha de baixo: legenda + ícone
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_END
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override("separation", 10)
	add_child(_row)
	caption = HorrorUI.mono(CAPTION_OK, BASE_FONT, Color(COL_SHELL, 0.80))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	caption.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	caption.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	caption.add_theme_constant_override("outline_size", 4)
	_row.add_child(caption)
	glyph = _Glyph.new()
	_row.add_child(glyph)
	_apply_state()
	set_ui_scale(float(Game.get_setting("osd_scale", 1.0)))


## Escala do OSD (`osd_scale` 0,75…2,0): ícone 96×40 e legenda 15 px na base.
func set_ui_scale(s: float) -> void:
	var sc := clampf(s, 0.75, 2.0)
	if glyph == null:
		return
	glyph.custom_minimum_size = BASE_SIZE * sc
	glyph.queue_redraw()
	_row.add_theme_constant_override("separation", int(round(10.0 * sc)))
	caption.add_theme_font_size_override("font_size", int(round(float(BASE_FONT) * sc)))
	nv_label.add_theme_font_size_override("font_size", int(round(float(BASE_FONT) * sc)))


func set_ratio(v: float) -> void:
	var r := clampf(v, 0.0, 1.0)
	var before := state
	var prev := glyph.ratio
	ratio = r
	low = r <= LOW_AT
	critical = r > 0.0 and r <= CRITICAL_AT
	empty = r <= 0.0001
	state = "empty" if empty else ("critical" if critical else ("low" if low else "ok"))
	glyph.ratio = ratio
	if state != before:
		_apply_state()
	elif absf(prev - ratio) > 0.0004:
		glyph.queue_redraw()


func cell_count() -> int:
	return CELLS


## Células completamente acesas (0…5).
func full_cells() -> int:
	return int(floor(clampf(ratio, 0.0, 1.0) * float(CELLS) + 0.000001))


## Células com qualquer luz (inclui a parcial, 0…5).
func lit_cells() -> int:
	return int(ceil(clampf(ratio, 0.0, 1.0) * float(CELLS) - 0.000001))


## Fração acesa da célula i (0 = esquerda … 4 = direita), 0…1.
func cell_fill(i: int) -> float:
	return clampf(clampf(ratio, 0.0, 1.0) * float(CELLS) - float(i), 0.0, 1.0)


func level_color() -> Color:
	if ratio > 0.5:
		return COL_WARM
	if ratio > LOW_AT:
		return COL_AMBER
	return COL_RED


func shell_alpha() -> float:
	return glyph.shell_alpha if glyph != null else 1.0


func last_cell_alpha() -> float:
	return glyph.last_alpha if glyph != null else 1.0


func glitch_strength() -> float:
	return glyph.glitch if glyph != null else 0.0


func _apply_state() -> void:
	if caption == null or glyph == null:
		return
	_t = 0.0
	match state:
		"ok":
			caption.text = CAPTION_OK
			caption.add_theme_color_override("font_color", Color(COL_SHELL, 0.80))
			caption.modulate.a = 1.0
			glyph.shell_alpha = 1.0
			glyph.body_alpha = 1.0
			glyph.last_alpha = 1.0
			glyph.glitch = 0.0
		"low":
			caption.text = CAPTION_LOW
			caption.add_theme_color_override("font_color", COL_RED)
		"critical":
			caption.text = CAPTION_LOW
			caption.add_theme_color_override("font_color", COL_RED)
		"empty":
			caption.text = CAPTION_EMPTY
			caption.add_theme_color_override("font_color", COL_RED)
	glyph.ratio = ratio
	glyph.low = low
	glyph.critical = critical
	glyph.empty = empty
	glyph.queue_redraw()


func _process(delta: float) -> void:
	if glyph == null or state == "ok" or not is_visible_in_tree():
		return
	_t += delta
	var photo := bool(Game.get_setting("fotossensibilidade", false))
	var reduce := bool(Game.get_setting("reduzir_vhs", false))
	var burst := (not reduce) and fmod(_t + 0.30, 1.6) < 0.12
	match state:
		"low":
			# pulso lento: o ícone respira e a última célula chama mais atenção
			var wave := 0.5 + 0.5 * sin(TAU * _t / 1.5)
			glyph.shell_alpha = 0.82 + 0.18 * wave
			glyph.body_alpha = 0.88 + 0.12 * wave
			glyph.last_alpha = 0.25 + 0.75 * wave
			glyph.glitch = 0.0
			caption.modulate.a = 0.78 + 0.22 * wave
		"critical":
			glyph.shell_alpha = 1.0
			glyph.body_alpha = 1.0
			# ≤ 8 %: a última célula pisca; com fotossensibilidade, pulso suave
			if photo:
				glyph.last_alpha = 0.40 + 0.60 * (0.5 + 0.5 * sin(TAU * _t / 1.3))
			else:
				glyph.last_alpha = 1.0 if fmod(_t, 1.0) < 0.5 else 0.12
			glyph.glitch = 1.0 if burst else 0.0
			caption.modulate.a = 1.0
		"empty":
			glyph.glitch = 1.0 if burst else 0.0
			var a := 0.0
			if photo:
				a = 0.42 + 0.58 * (0.5 + 0.5 * sin(TAU * _t / 1.6))
			else:
				a = 1.0 if fmod(_t, 1.0) < 0.55 else 0.10
			glyph.shell_alpha = a
			glyph.body_alpha = a
			glyph.last_alpha = a
			caption.modulate.a = a
	glyph.queue_redraw()


## Ícone propriamente dito: contorno + polo + 5 células (desenho vetorial, base 96×40).
class _Glyph extends Control:
	const NC := 5
	const X0 := 7.6
	const Y0 := 7.2
	const CW := 12.56
	const STEP := 15.56
	const CH := 25.4
	const LOW_AT := 0.20
	const COL_WARM := Color(0.953, 0.914, 0.824)
	const COL_AMBER := Color(0.906, 0.698, 0.290)
	const COL_RED := Color(0.882, 0.231, 0.180)
	const COL_SHELL := Color(0.86, 0.84, 0.78)

	var ratio := 1.0
	var empty := false
	var low := false
	var critical := false
	var shell_alpha := 1.0
	var body_alpha := 1.0
	var last_alpha := 1.0
	var glitch := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(96, 40)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	func _level_color() -> Color:
		if ratio > 0.5:
			return COL_WARM
		if ratio > LOW_AT:
			return COL_AMBER
		return COL_RED

	func _shell_color() -> Color:
		return COL_RED if ratio <= LOW_AT else COL_SHELL

	func _draw() -> void:
		var k := clampf(size.y / 40.0, 0.2, 6.0)
		var total := clampf(ratio, 0.0, 1.0) * float(NC)
		var fills: Array[float] = []
		var last_lit := -1
		for i in NC:
			var f := clampf(total - float(i), 0.0, 1.0)
			fills.append(f)
			if f > 0.004:
				last_lit = i
		var body := PackedVector2Array([
			Vector2(3.4, 3.4) * k, Vector2(86.6, 3.4) * k, Vector2(86.6, 36.6) * k, Vector2(3.4, 36.6) * k, Vector2(3.4, 3.4) * k,
		])
		var nub := PackedVector2Array([
			Vector2(86.6, 14.2) * k, Vector2(92.6, 14.2) * k, Vector2(92.6, 25.8) * k, Vector2(86.6, 25.8) * k,
		])
		# 1) glitch VHS: fantasmas de croma deslocados (vermelho à direita, ciano à esquerda)
		if glitch > 0.001:
			_ghost(body, nub, fills, Vector2(4.2, 0.8) * k, Color(1.0, 0.18, 0.10, 0.52 * glitch), k)
			_ghost(body, nub, fills, Vector2(-3.6, -0.8) * k, Color(0.12, 0.82, 1.0, 0.42 * glitch), k)
		# 2) vidro escuro: silhueta e contraste sobre cena clara
		draw_rect(Rect2(Vector2(4.8, 4.8) * k, Vector2(80.8, 30.6) * k), Color(0.012, 0.012, 0.012, 0.52))
		draw_rect(Rect2(Vector2(85.6, 15.6) * k, Vector2(5.8, 8.8) * k), Color(0.012, 0.012, 0.012, 0.52))
		# 3) contorno: keyline escuro (lê na porta branca) + traço (tinta ou vermelho)
		draw_polyline(body, Color(0.0, 0.0, 0.0, 0.82), 6.2 * k, true)
		draw_polyline(nub, Color(0.0, 0.0, 0.0, 0.82), 6.2 * k, true)
		var shell := _shell_color()
		shell.a = clampf(shell.a * shell_alpha, 0.0, 1.0)
		draw_polyline(body, shell, 2.8 * k, true)
		draw_polyline(nub, shell, 2.8 * k, true)
		# 4) células acesas (a última acesa usa last_alpha nos estados baixo/crítico)
		var lit := _level_color()
		for i in NC:
			var f := fills[i]
			if f <= 0.004:
				continue
			var a := body_alpha
			if i == last_lit and (low or critical):
				a = last_alpha
			a = clampf(a, 0.0, 1.0)
			var r := Rect2(Vector2(X0 + float(i) * STEP, Y0) * k, Vector2(CW * f, CH) * k)
			draw_rect(r, Color(lit.r, lit.g, lit.b, a))
			if r.size.x > 2.5 * k:
				# brilho de topo: a célula parece um LED aceso
				draw_rect(Rect2(r.position, Vector2(r.size.x, 2.8 * k)), Color(1.0, 1.0, 1.0, 0.18 * a))

	func _ghost(body: PackedVector2Array, nub: PackedVector2Array, fills: Array[float], off: Vector2, col: Color, k: float) -> void:
		draw_polyline(_shift(body, off), col, 2.8 * k, true)
		draw_polyline(_shift(nub, off), col, 2.8 * k, true)
		for i in fills.size():
			if fills[i] > 0.004:
				draw_rect(Rect2(Vector2(X0 + float(i) * STEP, Y0) * k + off, Vector2(CW * fills[i], CH) * k), col)

	static func _shift(pts: PackedVector2Array, off: Vector2) -> PackedVector2Array:
		var out := PackedVector2Array()
		for p in pts:
			out.append(p + off)
		return out
