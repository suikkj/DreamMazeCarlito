class_name FoundFootageUI
extends RefCounted
## U0 (18/12/2026) — tokens, fontes e helpers da UI "found footage v3"
## (docs/DIRECAO-ARTE-UI-FOUND-FOOTAGE-2026-12-18.md §2–§3 e §5–§6).
##
## Regra-mãe: a interface é o OSD de um aparelho analógico (camcorder, VCR, CRT
## ou papel filmado). As telas usam estes tokens/helpers em vez de cor/fonte
## solta: OSD em bloco (caixa alta + sombra dura 1 px, sem glow), seleção =
## bloco invertido, papel = etiqueta física. Sem teal, sem gradiente, sem card
## arredondado, sem blur.

# --- Paleta (doc v3 §3.1) -------------------------------------------------
const TAPE_BLACK := Color("#070806")
const LCD_OSD := Color("#B4BCAF")
const OSD_WHITE := Color("#F2F1EA")
const OSD_SHADOW := Color("#000000")
const VCR_BLUE := Color("#182A8C")
const REC_RED := Color("#D0342C")
const DATE_AMBER := Color("#D9B24A")
const NV_GREEN := Color("#9DFF9A")
const LABEL_PAPER := Color("#E7DFC6")
const LABEL_INK := Color("#1D1A15")
const MARKER_RED := Color("#A83228")
const PAPER := Color("#D8C9A4")
const PAPER_INK := Color("#1B1712")

# --- Fontes (doc v3 §3.2) -------------------------------------------------
## OSD do aparelho: VCR OSD Mono (grátis p/ uso comercial, crédito Riciery Leal
## no CREDITS.md). Fallback: Oswald se o TTF não existir.
const FONT_OSD_PATH := "res://assets/fonts/VCR_OSD_MONO_1.001.ttf"
const FONT_FALLBACK_PATH := "res://assets/fonts/Oswald.ttf"
const FONT_MONO_PATH := "res://assets/fonts/IBMPlexMono-Medium.ttf"
const FONT_LABEL_PATH := "res://assets/fonts/SpecialElite-Regular.ttf"
const FONT_DOC_PATH := "res://assets/fonts/CormorantGaramond.ttf"

static var _fonts: Dictionary = {}


static func _font(path: String) -> Font:
	if _fonts.has(path):
		return _fonts[path]
	var f: Font = null
	if ResourceLoader.exists(path):
		f = load(path) as Font
	if f == null and ResourceLoader.exists(FONT_FALLBACK_PATH):
		f = load(FONT_FALLBACK_PATH) as Font
	_fonts[path] = f
	return f


static func font_osd() -> Font:
	return _font(FONT_OSD_PATH)


static func font_mono() -> Font:
	return _font(FONT_MONO_PATH)


static func font_label() -> Font:
	return _font(FONT_LABEL_PATH)


static func font_doc() -> Font:
	return _font(FONT_DOC_PATH)


## Fase global de piscar: 1 Hz, 50% duty, compartilhada por todos os OSDs
## (nunca criar Timer por elemento). `offset` em ciclos (0..1) p/ defasagem.
static func blink(offset := 0.0) -> bool:
	return fmod(Time.get_ticks_msec() / 1000.0 + offset, 1.0) < 0.5


## Texto OSD: caixa alta, sombra dura 1 px (sem glow, sem contorno).
static func style_osd(label: Label, size_px: int = 24, color: Color = OSD_WHITE) -> Label:
	label.add_theme_font_override("font", font_osd())
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", OSD_SHADOW)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.add_theme_constant_override("shadow_outline_size", 0)
	label.add_theme_constant_override("outline_size", 0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


static func osd_label(text: String, size_px: int = 24, color: Color = OSD_WHITE) -> Label:
	var l := Label.new()
	l.text = text.to_upper()
	return style_osd(l, size_px, color)


## Bloco invertido (seleção/realce de menu VCR): fundo OSD_WHITE, texto escuro.
static func invert_stylebox(pad_h: int = 10, pad_v: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = OSD_WHITE
	sb.border_color = OSD_WHITE
	sb.set_border_width_all(0)
	sb.set_corner_radius_all(0)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0, 0, 0, 0)
	return sb


## Linha de menu/lista estilo VCR: foco e pressão = bloco invertido; sem
## arredondamento, sem realce de cor/glow no hover (hover só sinaliza cursor).
static func apply_vcr_row(btn: Button) -> void:
	btn.focus_mode = Control.FOCUS_ALL
	btn.add_theme_font_override("font", font_osd())
	btn.add_theme_color_override("font_color", OSD_WHITE)
	btn.add_theme_color_override("font_hover_color", OSD_WHITE)
	btn.add_theme_color_override("font_focus_color", TAPE_BLACK)
	btn.add_theme_color_override("font_pressed_color", TAPE_BLACK)
	btn.add_theme_color_override("font_hover_pressed_color", TAPE_BLACK)
	btn.add_theme_color_override("font_disabled_color", Color(OSD_WHITE, 0.42))
	btn.add_theme_color_override("font_shadow_color", OSD_SHADOW)
	btn.add_theme_constant_override("shadow_offset_x", 1)
	btn.add_theme_constant_override("shadow_offset_y", 1)
	var empty := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", empty)
	btn.add_theme_stylebox_override("disabled", empty)
	btn.add_theme_stylebox_override("pressed", invert_stylebox())
	btn.add_theme_stylebox_override("focus", invert_stylebox())
	btn.add_theme_stylebox_override("hover_pressed", invert_stylebox())
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


## Etiqueta de fita física (papel LABEL_PAPER + Special Elite, leve rotação).
## O texto é vivo (Label); nunca cozinhar texto em PNG. Devolve um Control
## wrapper: Containers (VBox/HBox) zeram a rotação dos filhos diretos, então o
## PanelContainer rotacionado fica dentro de um Control neutro.
static func tape_label(text: String, font_size: int = 36, rot_deg: float = -1.5) -> Control:
	var wrap := Control.new()
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = LABEL_PAPER
	sb.border_color = LABEL_INK
	sb.set_border_width_all(0)
	sb.set_corner_radius_all(0)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 10
	sb.content_margin_bottom = 12
	sb.shadow_color = Color(0, 0, 0, 0)
	panel.add_theme_stylebox_override("panel", sb)
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font_label())
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", LABEL_INK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(l)
	wrap.add_child(panel)
	var ms := panel.get_combined_minimum_size()
	wrap.custom_minimum_size = ms + Vector2(16, 16)
	panel.position = Vector2(8, 8)
	panel.size = ms
	panel.pivot_offset = ms * 0.5
	panel.rotation_degrees = rot_deg
	return wrap


## Legenda (IBM Plex Mono) sobre backplate preto 70%, até 2 linhas.
static func subtitle_style(label: Label, size_px: int = 30) -> Label:
	label.add_theme_font_override("font", font_mono())
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", Color(0.95, 0.94, 0.91))
	label.add_theme_stylebox_override("normal", _backplate())
	label.add_theme_constant_override("line_spacing", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


static func _backplate() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.70)
	sb.set_corner_radius_all(0)
	sb.set_border_width_all(0)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb


static func _osd_scale() -> float:
	var ml := Engine.get_main_loop()
	if ml is SceneTree:
		var g := (ml as SceneTree).root.get_node_or_null("Game")
		if g != null:
			var st: Variant = g.get("settings")
			if st is Dictionary:
				return clampf(float((st as Dictionary).get("osd_scale", 1.0)), 0.75, 2.0)
	return 1.0


static func _clock_text() -> String:
	var t := "00:00"
	var ml := Engine.get_main_loop()
	if ml is SceneTree:
		var g := (ml as SceneTree).root.get_node_or_null("Game")
		if g != null and g.has_method("playtime_text"):
			t = str(g.call("playtime_text"))
	return ("0:" + t) if t.length() <= 5 else t


## Moldura OSD de "papel filmado" (doc v3 §4.5/§4.7) para as telas de documento,
## leitura e mapa: `❚❚ PAUSA 0:mm:ss` (topo esq.), `FITA 01 …` (topo dir.), dica
## (rodapé esq.) e data âmbar (rodapé dir.), em faixas finas nas bordas da TELA
## (nunca por cima do papel) + 4 colchetes de foco nos cantos da folha
## (`SheetBrackets`: `fit_tex` = design 4:3-ish do zoom, `target` = folha do
## leitor, `page_mode` = página do mapa). Devolve os Labels para o chamador
## ajustar textos (ex.: trecho/andar) e o Control dos colchetes.
static func doc_frame(parent: Control, opts: Dictionary = {}) -> Dictionary:
	var s := _osd_scale()
	var brackets := SheetBrackets.new()
	brackets.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	brackets.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brackets.target = opts.get("bracket_target", null)
	brackets.fit_tex = opts.get("fit_tex", null)
	brackets.page_mode = bool(opts.get("page_mode", false))
	parent.add_child(brackets)

	var layer := Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(layer)

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", int(24.0 * s))
	m.add_theme_constant_override("margin_right", int(24.0 * s))
	m.add_theme_constant_override("margin_top", int(2.0 * s))
	m.add_theme_constant_override("margin_bottom", int(2.0 * s))
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(m)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(col)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	var pause := osd_label(str(opts.get("pause", "❚❚ PAUSA  " + _clock_text())), 20, OSD_WHITE)
	top.add_child(pause)
	var sp1 := Control.new()
	sp1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(sp1)
	var trecho := osd_label(str(opts.get("trecho", "FITA 01")), 18, LCD_OSD)
	top.add_child(trecho)

	var mid := Control.new()
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(mid)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 16)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bottom)
	var hint := osd_label(str(opts.get("hint", "[E] / [ESC] FECHAR")), 18, LCD_OSD)
	bottom.add_child(hint)
	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(sp2)
	var date := osd_label(str(opts.get("date", "17/12/5912")), 18, DATE_AMBER)
	bottom.add_child(date)
	return {"layer": layer, "brackets": brackets, "pause": pause, "trecho": trecho, "hint": hint, "date": date}


## Colchetes de foco 1-bit nos cantos da folha filmada.
class SheetBrackets extends Control:
	var target: Control
	var fit_tex: TextureRect
	var page_mode := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_d: float) -> void:
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		var r := Rect2()
		if page_mode:
			# página desenhada pelo MapPaper: Rect2(48, 26) até size - (96, 82)
			r = Rect2(Vector2(48, 26), size - Vector2(96, 82))
		elif fit_tex != null and is_instance_valid(fit_tex) and fit_tex.texture != null:
			var gr := fit_tex.get_global_rect()
			var ts := fit_tex.texture.get_size()
			if ts.x <= 0.0 or ts.y <= 0.0:
				return
			var sc := minf(gr.size.x / ts.x, gr.size.y / ts.y)
			var sz := ts * sc
			r = Rect2(gr.position + (gr.size - sz) * 0.5 - get_global_rect().position, sz)
		elif target != null and is_instance_valid(target):
			var gr2 := target.get_global_rect()
			r = Rect2(gr2.position - get_global_rect().position, gr2.size)
		else:
			return
		if r.size.x < 10.0 or r.size.y < 10.0:
			return
		# na página do mapa os colchetes ficam por dentro da margem impressa;
		# nas folhas (design/leitor), colados na borda externa da folha.
		r = r.grow(-12.0 if page_mode else -2.0)
		var arm := 28.0
		var under := Color(0, 0, 0, 0.78)
		var white := Color(OSD_WHITE, 1.0)
		for sx in [-1.0, 1.0]:
			for sy in [-1.0, 1.0]:
				var c := Vector2(r.position.x + (0.0 if float(sx) < 0.0 else r.size.x), r.position.y + (0.0 if float(sy) < 0.0 else r.size.y))
				var p1 := c + Vector2(-float(sx) * arm, 0.0)
				var p2 := c + Vector2(0.0, -float(sy) * arm)
				draw_line(c, p1, under, 5.0)
				draw_line(c, p2, under, 5.0)
				draw_line(c, p1, white, 2.5)
				draw_line(c, p2, white, 2.5)
