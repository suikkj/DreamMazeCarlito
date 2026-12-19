class_name HorrorUI
extends RefCounted
## GUI v5 — "a TV na sala escura" (docs/DIRECAO-ARTE-UI-v5.md).
## Helper compartilhado pelo menu v7 e pelas telas 02–10: cores, fontes, botão
## de texto sem moldura (seleção = tinta cheia + traço `—  ` vermelho), vinheta
## radial e degradê lateral de escuridão. Nada aqui desenha caixa/painel.
## Telas usam: style_button/mark, title(), text(), mono(), italic(), rec(),
## timecode(), vignette(), side_gradient(), key_hints().

const INK := Color(0.86, 0.84, 0.78)        # #DBD6CB
const DIM := Color(0.86, 0.84, 0.78, 0.36)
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


## Botão de opção sem moldura (idêntico ao `_horror_button` do menu v7):
## normal/ hover/ pressed/ focus/ disabled = StyleBoxEmpty; não selecionado
## em 36 % de opacidade; selecionado vira tinta cheia e ganha `—  ` à esquerda.
## `wire_mark=false` deixa o chamador ligar o próprio `mark` (menu v7 só marca
## botões com meta "menu_id").
static func style_button(b: Button, font_size := 44, wire_mark := true, alignment := HORIZONTAL_ALIGNMENT_LEFT) -> void:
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
			b.set_meta("label", b.text)
		b.focus_entered.connect(func() -> void: mark(b, true))
		b.focus_exited.connect(func() -> void: mark(b, false))
		b.mouse_entered.connect(func() -> void:
			if b.focus_mode != Control.FOCUS_NONE and not b.disabled:
				b.grab_focus())


static func mark(b: Button, on: bool) -> void:
	var base := str(b.get_meta("label", b.text))
	b.set_meta("label", base)
	b.text = ("—  " + base) if on else base


static func remap_label(b: Button, new_text: String) -> void:
	b.set_meta("label", new_text)
	b.text = new_text
	if b.has_focus():
		mark(b, true)


## Vinheta radial (CSS `.vig`): centro livre (0.60, 0.50), escuro até 93 %.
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
	return r


## Rodapé de dicas (CSS `.hints`/`.key`): pares [tecla, descrição] em Plex Mono
## 15 px — tecla em tinta cheia, descrição em 36 %; espaçamento 34 px.
static func key_hints(entries: Array) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 34)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in range(0, entries.size() - 1, 2):
		var kb := mono(str(entries[i]), 15, INK)
		hb.add_child(kb)
		var ds := mono(str(entries[i + 1]), 15, DIM)
		hb.add_child(ds)
		var sep := Control.new()
		sep.custom_minimum_size.x = 0.0
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(sep)
		if i + 2 < entries.size():
			hb.move_child(sep, hb.get_child_count() - 1)
	return hb
