class_name UiKit
extends RefCounted
## GUI v6 — sistema de design "fita de venda" (reforma 20/12/2026, pedido do autor:
## "uma nova GUI completa… botões de verdade, animação de hover").
##
## Continua o found-footage / VHS da direção v5 (Cinzel, Cormorant, Plex Mono, VCR OSD;
## tinta #DBD6CB, sangue #B8140F, azul de TV só em brilho 3D), agora com **botões de
## verdade**: painel escuro com borda e bisel, barra de acento à esquerda, brilho interno,
## estados normal / hover / foco / pressionado / desabilitado e animação curta (120 ms).
## O traço "—" de seleção saiu de todos os menus.
##
## Tokens e fábricas aqui; os widgets moram em ui_button.gd, ui_panel.gd, ui_slider.gd,
## ui_toggle.gd, ui_choice.gd, ui_tabs.gd e ui_modal.gd. Fontes e degradês continuam em
## HorrorUI (os únicos arquivos que o static_checks `ui_tokens` deixa usar gradiente).

# --- cores ---------------------------------------------------------------------------
const INK := Color(0.86, 0.84, 0.78)            # tinta #DBD6CB
const DIM := Color(0.86, 0.84, 0.78, 0.72)      # texto não selecionado (≥ 4,5:1 medido)
const FAINT := Color(0.86, 0.84, 0.78, 0.36)
const OFF := Color(0.86, 0.84, 0.78, 0.13)
const BLOOD := Color(0.72, 0.08, 0.06)          # #B8140F
const BLOOD_HOT := Color(0.94, 0.22, 0.15)
const AMBER := Color(0.95, 0.72, 0.32)
const TV := Color(0.616, 0.706, 0.910)
const PAPER := Color(0.88, 0.84, 0.74)
const TAPE := Color(0.031, 0.030, 0.027)        # preto da fita

# --- painéis / bordas ----------------------------------------------------------------
const PANEL := Color(0.058, 0.055, 0.049, 0.90)
const PANEL_HOT := Color(0.135, 0.123, 0.105, 0.96)
const PANEL_DOWN := Color(0.030, 0.028, 0.025, 0.97)
const PANEL_OFF := Color(0.058, 0.055, 0.049, 0.42)
const BORDER := Color(0.86, 0.84, 0.78, 0.22)
const BORDER_HOT := Color(0.86, 0.84, 0.78, 0.82)
const BORDER_OFF := Color(0.86, 0.84, 0.78, 0.08)

# --- ritmo ---------------------------------------------------------------------------
const GAP_XS := 6
const GAP_SM := 10
const GAP_MD := 18
const GAP_LG := 28
const GAP_XL := 44
const DUR := 0.12          # hover (100–160 ms)
const DUR_SWEEP := 0.16    # varredura de scanline
const DUR_ENTER := 0.24    # entrada de tela


static func sentence(s: String) -> String:
	var t := s.strip_edges()
	if t == "":
		return t
	if t == t.to_upper():
		t = t.to_lower()        # "NOVO JOGO" → "Novo jogo"; "OSD legível" fica como está
	return t.substr(0, 1).to_upper() + t.substr(1)


## sentence case + siglas do jogo em caixa alta ("osd legível" → "OSD legível", "msaa 3d" → "MSAA 3D").
const ACRONYMS := {
	"osd": "OSD", "sfx": "SFX", "vhs": "VHS", "fps": "FPS", "3d": "3D", "2d": "2D",
	"msaa": "MSAA", "ssao": "SSAO", "ssr": "SSR", "fov": "FOV", "lod": "LOD", "ui": "UI",
	"vsync": "VSync", "fxaa": "FXAA", "taa": "TAA", "fsr": "FSR", "hud": "HUD",
	"discord": "Discord", "drifter": "Drifter", "y": "Y",
}


static func pretty(s: String) -> String:
	var t := sentence(s)
	var out := PackedStringArray()
	for raw in t.split(" ", false):
		var w := raw
		var pre := ""
		var suf := ""
		while w.length() > 0 and w[0] in ["(", "[", "«", "\""]:
			pre += w[0]
			w = w.substr(1)
		while w.length() > 0 and w[w.length() - 1] in [")", "]", "»", ",", ".", ":", ";", "?"]:
			suf = w.substr(w.length() - 1) + suf
			w = w.substr(0, w.length() - 1)
		out.append(pre + str(ACRONYMS.get(w.to_lower(), w)) + suf)
	return " ".join(out)


static func ease_out(t: float) -> float:
	var c := clampf(t, 0.0, 1.0)
	return 1.0 - pow(1.0 - c, 3.0)


## StyleBoxFlat do idioma v6: canto reto, bisel superior claro, sombra dura.
static func box(bg: Color, border: Color, border_w := 1, pad_x := 0, pad_y := 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(0)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	sb.shadow_color = Color(0, 0, 0, 0)
	return sb


## Botão do kit. kind: "menu" | "opt" | "row" | "tab" | "small" | "choice" | "primary" | "ghost" | "danger"
static func button(text: String, kind := "menu", font_size := 0, index := "") -> UiButton:
	var b := UiButton.new()
	b.configure(kind, font_size, index)
	b.text = sentence(text)
	b.fit()
	if text != "":
		b.set_meta("label", text.to_lower())
	return b


## Painel com moldura e colchetes de foco (casca de menu, modal, lista).
## opts: {"bg": Color, "border": Color, "pad": int, "pad_x": int, "pad_y": int, "brackets": bool, "accent": Color}
static func panel(opts: Dictionary = {}) -> UiPanel:
	var p := UiPanel.new()
	p.configure(opts)
	return p


## Rótulo de seção (Plex Mono 15, âmbar, caixa alta) com fio de 1 px que completa a linha.
static func section(text: String, width_line := true) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.text = text.to_upper()
	l.add_theme_font_override("font", HorrorUI.font_mono())
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", AMBER)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(l)
	if width_line:
		var line := ColorRect.new()
		line.color = Color(INK, 0.12)
		line.custom_minimum_size = Vector2(12, 1)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(line)
	return hb


## Entrada de tela: fade de 220 ms + leve escala (98 % → 100 %) no bloco indicado.
static func enter(root: Control, slide: Control = null, dur := DUR_ENTER) -> void:
	if root == null or not is_instance_valid(root):
		return
	root.modulate.a = 0.0
	var tw := root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "modulate:a", 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if slide != null and is_instance_valid(slide):
		slide.pivot_offset = Vector2(0.0, slide.size.y * 0.5)
		slide.scale = Vector2(0.975, 0.975)
		tw.tween_property(slide, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Tecla em "keycap" (usada nas dicas de rodapé).
static func kbd(text: String) -> PanelContainer:
	return HorrorUI.keycap(text)
