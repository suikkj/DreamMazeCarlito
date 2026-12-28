class_name HorrorUI
extends RefCounted
## GUI v5 — "a TV na sala escura" (docs/DIRECAO-ARTE-UI-v5.md).
## Helper compartilhado pelo menu v7 e pelas telas 02–10: cores, fontes, botão
## de texto sem moldura (seleção = tinta cheia + traço `—  ` vermelho), vinheta
## radial e degradê lateral de escuridão. Nada aqui desenha caixa/painel.
## Telas usam: style_button/mark, title(), text(), mono(), italic(), rec(),
## timecode(), vignette(), side_gradient(), key_hints().

const INK := Color(0.86, 0.84, 0.78)        # #DBD6CB
## Texto de interface NÃO selecionado (itens de menu, abas, linhas de opções): 72 % de tinta. Medido na
## captura real (haste fina da Cormorant + filtro VHS) dá ≥ 4,5:1; os 36 % anteriores davam 1,8:1.
const DIM := Color(0.86, 0.84, 0.78, 0.72)
## OSD ambiente do HUD (data, bateria, andar, MIC): decorativo e discreto de propósito (a direção v5 quer assim).
const AMBIENT := Color(0.86, 0.84, 0.78, 0.36)
const FAINT := Color(0.86, 0.84, 0.78, 0.14)
const OFF := Color(0.86, 0.84, 0.78, 0.13)
const BLOOD := Color(0.72, 0.08, 0.06)      # #B8140F
const TV := Color(0.616, 0.706, 0.910)      # #9DB4E8 (só brilho de item 3D)

const FONT_TITLE_PATH := "res://assets/fonts/Cinzel.ttf"
const FONT_TEXT_PATH := "res://assets/fonts/CormorantGaramond.ttf"
const FONT_ITALIC_PATH := "res://assets/fonts/CormorantGaramond-Italic.ttf"
const FONT_MONO_PATH := "res://assets/fonts/IBMPlexMono-Regular.ttf"
const FONT_OSD_PATH := "res://assets/fonts/VCR_OSD_MONO_1.001.ttf"

static var _cache := {}


static func _font(path: String) -> Font:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else ThemeDB.fallback_font
	return _cache[path]


static func font_title() -> Font:
	return _font(FONT_TITLE_PATH)


static func font_text() -> Font:
	return _font(FONT_TEXT_PATH)


static func font_italic() -> Font:
	return _font(FONT_ITALIC_PATH)


static func font_mono() -> Font:
	return _font(FONT_MONO_PATH)


static func font_osd() -> Font:
	return _font(FONT_OSD_PATH)


static func _shadow(l: Label) -> void:
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)


## Título Cinzel com letter-spacing ~0,06em (CSS `.h`).
static func title(text: String, size := 54, color := INK) -> Label:
	var l := Label.new()
	l.text = text
	var fv := FontVariation.new()
	fv.base_font = font_title()
	fv.spacing_glyph = int(round(float(size) * 0.06))
	l.add_theme_font_override("font", fv)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	_shadow(l)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Texto Cormorant comum (corpo/opções).
static func text(text_: String, size := 30, color := INK) -> Label:
	var l := Label.new()
	l.text = text_
	l.add_theme_font_override("font", font_text())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	_shadow(l)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Fala/anotação em itálico.
static func italic(text_: String, size := 30, color := INK) -> Label:
	var l := text(text_, size, color)
	l.add_theme_font_override("font", font_italic())
	return l


## Metadado/tecla IBM Plex Mono pequeno (15–16 px).
static func mono(text_: String, size := 15, color := DIM) -> Label:
	var l := Label.new()
	l.text = text_
	l.add_theme_font_override("font", font_mono())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## `● REC` (VCR OSD Mono 22, vermelho-sangue).
static func rec(text_: String = "● REC") -> Label:
	var l := Label.new()
	l.text = text_
	l.add_theme_font_override("font", font_osd())
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", BLOOD)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Timecode (VCR OSD Mono 22, tinta).
static func timecode(text_: String = "0:00:00") -> Label:
	var l := Label.new()
	l.text = text_
	l.add_theme_font_override("font", font_osd())
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", INK)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Botão do kit v6 (pedido do autor, 20/12/2026): quem chama com um UiButton só ajusta
## fonte/tamanho; o botão de verdade (painel, borda, hover animado) mora em ui_button.gd.
## Para Button legado: mantém o visual de texto, mas SEM o traço "—" de seleção — o foco
## acende o texto (tinta cheia) e o clique fica sangue.
static func style_button(b: Button, font_size := 44, wire_mark := true, alignment := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	if b is UiButton:
		(b as UiButton).configure("menu", font_size)
		return
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty)
	b.add_theme_font_override("font", font_text())
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", DIM)
	b.add_theme_color_override("font_hover_color", INK)
	b.add_theme_color_override("font_focus_color", INK)
	b.add_theme_color_override("font_pressed_color", BLOOD)
	b.add_theme_color_override("font_hover_pressed_color", BLOOD)
	b.add_theme_color_override("font_disabled_color", OFF)
	# sombra dura (2 px) para o texto ficar legível sobre a cena escura
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	b.add_theme_constant_override("shadow_offset_x", 2)
	b.add_theme_constant_override("shadow_offset_y", 2)
	b.alignment = alignment
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if wire_mark:
		if not b.has_meta("label"):
			b.set_meta("label", b.text.to_lower())
		b.focus_entered.connect(func() -> void: mark(b, true))
		b.focus_exited.connect(func() -> void: mark(b, false))
		b.mouse_entered.connect(func() -> void:
			if b.focus_mode != Control.FOCUS_NONE and not b.disabled:
				b.grab_focus())


## Foco aceso = tinta cheia; sem traço "—" antes do item (pedido do autor).
static func mark(b: Button, on: bool) -> void:
	if b is UiButton:
		return
	b.add_theme_color_override("font_color", INK if on else DIM)


## Troca o rótulo visível mantendo o texto lógico em meta "label" (sem "—").
static func remap_label(b: Button, new_text: String) -> void:
	b.set_meta("label", new_text)
	if b is UiButton:
		(b as UiButton).set_label_text(new_text)
	else:
		b.text = new_text
	if b.has_focus():
		mark(b, true)


## Vinheta radial (CSS `.vig`): centro livre (0.60, 0.50), escuro até 93 %.
## Ruído de 1/255 no alfa dos degradês escuros: some com os anéis (banding) que
## o 8 bits faz na vinheta e no degradê lateral. Um único material compartilhado.
static var _dither_mat: ShaderMaterial = null


static func dither_material() -> ShaderMaterial:
	if _dither_mat == null:
		var sh := Shader.new()
		sh.code = """shader_type canvas_item;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec4 c = COLOR;   // textura x modulate (ler TEXTURE direto ignorava o modulate de quem usa)
	float n = hash(floor(FRAGCOORD.xy)) - 0.5;
	COLOR = vec4(c.rgb, clamp(c.a + n * (1.6 / 255.0), 0.0, 1.0));
}
"""
		_dither_mat = ShaderMaterial.new()
		_dither_mat.shader = sh
	return _dither_mat


## Botão de contorno fino do idioma v6 (sem caixa verde): painel do elevador e
## tablet. kind: "plain" · "current" (andar atual, preenchido) · "dest" (âmbar).
static func outline_button(b: Button, kind := "plain", size := 18) -> void:
	var amber := Color(0.95, 0.72, 0.32)
	b.add_theme_font_override("font", font_mono())
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_focus_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(INK, 0.30))
	var states := {
		"normal": [Color(INK, 0.035), Color(INK, 0.22), 1],
		"hover": [Color(INK, 0.09), Color(INK, 0.85), 1],
		"pressed": [Color(INK, 0.16), Color(INK, 1.0), 1],
		"focus": [Color(INK, 0.07), Color(amber, 0.95), 2],
		"disabled": [Color(0, 0, 0, 0.0), Color(INK, 0.08), 1],
	}
	for sn in states.keys():
		var spec: Array = states[sn]
		var sb := StyleBoxFlat.new()
		sb.bg_color = spec[0]
		sb.border_color = spec[1]
		sb.set_border_width_all(int(spec[2]))
		match kind:
			"current":
				if sn in ["normal", "disabled"]:
					sb.bg_color = Color(INK, 0.13)
					sb.border_color = Color(INK, 0.55)
			"dest":
				if sn in ["normal", "disabled"]:
					sb.border_color = Color(amber, 0.95)
					sb.set_border_width_all(2)
					sb.bg_color = Color(amber, 0.07)
				elif sn == "hover":
					sb.border_color = Color(amber, 1.0)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		b.add_theme_stylebox_override(sn, sb)


static var _glow_cache: Dictionary = {}


## Brilho radial suave (alfa decai do centro à borda), 512×512, em cache por cor. Os
## degradês de UI moram aqui de propósito (static_checks `ui_tokens`): quem precisar
## de um brilho (ex.: a TV atrás da prévia do Acervo) chama este helper. Desenhe com
## `dither_material()` para não ter anéis (banding).
static func soft_glow_texture(tint: Color, center_alpha := 0.15) -> GradientTexture2D:
	var key := "%s|%.3f" % [tint.to_html(false), center_alpha]
	if _glow_cache.has(key):
		return _glow_cache[key]
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	g.colors = PackedColorArray([
		Color(tint, center_alpha), Color(tint, center_alpha * 0.57),
		Color(tint, center_alpha * 0.17), Color(tint, 0.0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 512
	t.height = 512
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	_glow_cache[key] = t
	return t


static func vignette(center := Vector2(0.60, 0.50)) -> TextureRect:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.93)])
	g.offsets = PackedFloat32Array([0.30, 1.0])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 144
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = center
	t.fill_to = Vector2(1.05, 1.05)
	var r := TextureRect.new()
	r.name = "VinhetaV5"
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = dither_material()
	return r


## Degradê lateral esquerdo (CSS `.side`): preto 88 % → transparente em 55 %.
static func side_gradient(right_dark := false) -> TextureRect:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.88)])
	g.offsets = PackedFloat32Array([0.45, 1.0])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 8
	t.fill = GradientTexture2D.FILL_LINEAR
	if right_dark:
		t.fill_from = Vector2(0.0, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
	else:
		t.fill_from = Vector2(1.0, 0.5)
		t.fill_to = Vector2(0.0, 0.5)
	var r := TextureRect.new()
	r.name = "EscuridaoLateralV5"
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = dither_material()
	return r


## Tecla em "keycap": caixinha escura com borda e base de 2 px, Plex Mono 14 na tinta.
static func keycap(text_: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.035, 0.033, 0.030, 0.86)
	sb.border_color = Color(INK, 0.40)
	sb.set_border_width_all(1)
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(0)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 1
	sb.content_margin_bottom = 2
	p.add_theme_stylebox_override("panel", sb)
	var l := Label.new()
	l.text = text_
	l.add_theme_font_override("font", font_mono())
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", INK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	p.set_meta("tecla", text_)
	p.add_to_group("keycap")
	return p


## No controle, "E" vira "A", "ESC" vira "B"... (scripts/controle.gd, que também refaz as dicas já abertas)
static func _tecla_ou_botao(t: String) -> String:
	var arvore := Engine.get_main_loop() as SceneTree
	var c := arvore.root.get_node_or_null("Controle") if arvore != null else null
	return str(c.call("traduz", t)) if c != null else t


## Rodapé de dicas: pares [tecla, descrição]; tecla em keycap, descrição em Plex Mono 15
## a 72 %. Mantém 3 filhos por par (keycap, texto, espaço) — quem conta filhos (QA) segue ok.
static func key_hints(entries: Array) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in range(0, entries.size() - 1, 2):
		var k := keycap(str(entries[i]))
		(k.get_child(0) as Label).text = _tecla_ou_botao(str(entries[i]))
		hb.add_child(k)
		var ds := mono(str(entries[i + 1]), 15, DIM)
		ds.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(ds)
		var sep := Control.new()
		sep.custom_minimum_size.x = 10.0
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(sep)
	return hb
