extends RefCounted
## Tokens e fábricas de estilo do KALI-OS v6 (reforma de 20/12/2026).
## Sem class_name de propósito: os demais scripts do desktop usam preload(),
## então não dependem do cache global de classes do Godot.

const INK := Color(0.86, 0.84, 0.78)
const DIM := Color(0.86, 0.84, 0.78, 0.55)
const FAINT := Color(0.86, 0.84, 0.78, 0.14)
const TV := Color(0.616, 0.706, 0.910)
const BLOOD := Color(0.72, 0.08, 0.06)
const WARN := Color(0.88, 0.39, 0.35)
const OK := Color(0.50, 0.70, 0.55)
const WIN_BG := Color(0.039, 0.055, 0.082)
const WIN_BG2 := Color(0.055, 0.078, 0.118)
const SIDE_BG := Color(0.031, 0.047, 0.071)
const TB_ON := Color(0.078, 0.110, 0.161)
const TB_OFF := Color(0.031, 0.047, 0.071)
const PANEL_BG := Color(0.020, 0.031, 0.051, 0.95)
const SEL := Color(0.616, 0.706, 0.910, 0.16)
const SEL_LINE := Color(0.616, 0.706, 0.910, 0.38)
const INPUT_BG := Color(0.027, 0.039, 0.063)
const CLEAR := Color(0, 0, 0, 0)


static func mono() -> Font:
	return HorrorUI.font_mono()


static func title_font() -> Font:
	return HorrorUI.font_title()


static func box(bg: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0, radius: int = 0, shadow: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	if shadow > 0:
		s.shadow_size = shadow
		s.shadow_color = Color(0, 0, 0, 0.62)
		s.shadow_offset = Vector2(0, 8)
	return s


## Caixa com bordas só em alguns lados (esquerda, topo, direita, base).
static func box_sides(bg: Color, border: Color, l: int, t: int, r: int, b: int, radius: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = l
	s.border_width_top = t
	s.border_width_right = r
	s.border_width_bottom = b
	s.set_corner_radius_all(radius)
	return s


static func label(text: String, size: int = 15, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", mono())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func title_label(text: String, size: int = 30, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", title_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func style_button(b: Button, primary: bool = false, flat: bool = false, size: int = 14) -> void:
	b.add_theme_font_override("font", mono())
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", INK)
	b.add_theme_color_override("font_focus_color", INK)
	b.add_theme_color_override("font_disabled_color", DIM)
	var nb := Color(1, 1, 1, 0.035)
	var hb := Color(1, 1, 1, 0.09)
	var border := FAINT
	if primary:
		nb = Color(TV.r, TV.g, TV.b, 0.20)
		hb = Color(TV.r, TV.g, TV.b, 0.32)
		border = Color(TV.r, TV.g, TV.b, 0.50)
	if flat:
		nb = CLEAR
		border = CLEAR
	b.add_theme_stylebox_override("normal", box(nb, border, 1, 3))
	b.add_theme_stylebox_override("hover", box(hb, border, 1, 3))
	b.add_theme_stylebox_override("pressed", box(Color(TV.r, TV.g, TV.b, 0.40), border, 1, 3))
	b.add_theme_stylebox_override("focus", box(CLEAR, SEL_LINE, 2, 3))
	b.add_theme_stylebox_override("disabled", box(Color(1, 1, 1, 0.015), FAINT, 1, 3))
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func style_input(le: LineEdit, size: int = 15) -> void:
	le.add_theme_font_override("font", mono())
	le.add_theme_font_size_override("font_size", size)
	le.add_theme_color_override("font_color", INK)
	le.add_theme_color_override("caret_color", INK)
	le.add_theme_color_override("selection_color", Color(TV.r, TV.g, TV.b, 0.35))
	le.add_theme_color_override("font_placeholder_color", DIM)
	le.add_theme_stylebox_override("normal", box(INPUT_BG, SEL_LINE, 1, 3))
	le.add_theme_stylebox_override("focus", box(INPUT_BG, Color(TV.r, TV.g, TV.b, 0.75), 1, 3))
	le.add_theme_stylebox_override("read_only", box(INPUT_BG, FAINT, 1, 3))
