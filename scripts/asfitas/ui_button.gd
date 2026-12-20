class_name UiButton
extends Button
## Botão do kit v6 (scripts/asfitas/ui_kit.gd): painel escuro com borda e bisel, barra de
## acento à esquerda, brilho interno, seta à direita e estados
## normal → hover/foco → pressionado → desabilitado, com animação curta:
##   • hover/foco: texto desliza ~6 px, o painel clareia, a borda acende, a barra de
##     acento vira sangue e uma varredura de scanline VHS cruza o botão (120–160 ms);
##   • pressionar: fundo afunda, o texto desce 2 px e um flash claro pisca;
##   • foco: anel externo + colchetes de foco da câmera nos cantos;
##   • desabilitado: painel apagado, texto a 13 %.
## O texto é desenhado pelo próprio Button (fonte/cor via override de tema, lidos aqui para
## o realce); o `_draw` cobre o que o StyleBox não faz: acento, brilho, anel, varredura.
## Sem o traço "—" de seleção: o estado é o botão inteiro.

var kind := "menu"
var hover_amount := 0.0
var focus_amount := 0.0

var _hovered := false
var _down := false
var _active := false
var _wired := false
var _index_text := ""
var _pad_l := 26
var _pad_r := 24
var _slide := 6
var _hover_scale := 1.02
var _min_h := 56
var _align_center := false
var _show_arrow := false
var _sweep_t := -1.0
var _sweep_col := Color(0.92, 0.90, 0.84)
var _sweep_alpha := 0.16
var _flash := 0.0
var _bg0 := Color(0.058, 0.055, 0.049, 0.90)
var _bg1 := Color(0.135, 0.123, 0.105, 0.96)
var _bd0 := Color(0.86, 0.84, 0.78, 0.22)
var _bd1 := Color(0.86, 0.84, 0.78, 0.82)
var _accent0 := Color(0.86, 0.84, 0.78, 0.32)
var _accent1 := Color(0.94, 0.22, 0.15)
var _sb_normal: StyleBoxFlat
var _sb_hover: StyleBoxFlat
var _sb_pressed: StyleBoxFlat
var _sb_disabled: StyleBoxFlat
var _sb_empty: StyleBoxEmpty
var _font_mono: Font


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	clip_text = true
	_sb_empty = StyleBoxEmpty.new()
	_font_mono = HorrorUI.font_mono()
	_ensure_boxes()


func _ensure_boxes() -> void:
	if _sb_normal != null:
		return
	_sb_normal = StyleBoxFlat.new()
	_sb_hover = StyleBoxFlat.new()
	_sb_pressed = StyleBoxFlat.new()
	_sb_disabled = StyleBoxFlat.new()
	for sb in [_sb_normal, _sb_hover, _sb_pressed, _sb_disabled]:
		(sb as StyleBoxFlat).set_corner_radius_all(0)
		(sb as StyleBoxFlat).shadow_color = Color(0, 0, 0, 0)
		(sb as StyleBoxFlat).set_border_width_all(1)
	_apply_boxes()


func _apply_boxes() -> void:
	_sb_normal.bg_color = _bg0
	_sb_normal.border_color = _bd0
	_sb_normal.content_margin_left = _pad_l
	_sb_normal.content_margin_right = _pad_r
	_sb_normal.content_margin_top = 0
	_sb_normal.content_margin_bottom = 0
	_sb_hover.bg_color = _bg1
	_sb_hover.border_color = _bd1
	_sb_hover.content_margin_left = _pad_l + _slide
	_sb_hover.content_margin_right = _pad_r
	_sb_hover.content_margin_top = 0
	_sb_hover.content_margin_bottom = 0
	_sb_pressed.bg_color = UiKit.PANEL_DOWN
	_sb_pressed.border_color = UiKit.BLOOD_HOT
	_sb_pressed.content_margin_left = _pad_l + _slide
	_sb_pressed.content_margin_right = _pad_r
	_sb_pressed.content_margin_top = 4      # afunda o texto 2 px
	_sb_pressed.content_margin_bottom = 0
	_sb_disabled.bg_color = UiKit.PANEL_OFF
	_sb_disabled.border_color = UiKit.BORDER_OFF
	_sb_disabled.content_margin_left = _pad_l
	_sb_disabled.content_margin_right = _pad_r
	_sb_disabled.content_margin_top = 0
	_sb_disabled.content_margin_bottom = 0
	add_theme_stylebox_override("normal", _sb_normal)
	add_theme_stylebox_override("hover", _sb_hover)
	add_theme_stylebox_override("pressed", _sb_pressed)
	add_theme_stylebox_override("hover_pressed", _sb_pressed)
	add_theme_stylebox_override("disabled", _sb_disabled)
	add_theme_stylebox_override("focus", _sb_empty)


## kind: "menu" | "danger" | "opt" | "row" | "small" | "tab" | "choice" | "primary" | "ghost"
func configure(p_kind: String, font_size := 0, index := "") -> void:
	_ensure_boxes()
	kind = p_kind
	_index_text = index
	_align_center = false
	_show_arrow = false
	_slide = 6
	_hover_scale = 1.02
	_pad_l = 26
	_pad_r = 24
	var fsize := font_size
	var min_h := 58
	var font: Font = HorrorUI.font_text()
	_bg0 = UiKit.PANEL
	_bg1 = UiKit.PANEL_HOT
	_bd0 = UiKit.BORDER
	_bd1 = UiKit.BORDER_HOT
	_accent0 = Color(UiKit.INK, 0.34)
	_accent1 = UiKit.BLOOD_HOT
	match kind:
		"danger":
			fsize = 44 if fsize <= 0 else fsize
			min_h = 56
			_show_arrow = true
			_accent0 = Color(UiKit.BLOOD, 0.95)
			_accent1 = UiKit.BLOOD_HOT
		"opt":
			fsize = 32 if fsize <= 0 else fsize
			min_h = 52
			_pad_l = 22
			_pad_r = 18
			_slide = 5
			_hover_scale = 0.0
			_bg0 = Color(0.052, 0.050, 0.045, 0.62)
			_bg1 = Color(0.125, 0.114, 0.098, 0.94)
		"row":
			fsize = 32 if fsize <= 0 else fsize
			min_h = 46
			_pad_l = 20
			_pad_r = 18
			_slide = 5
			_hover_scale = 0.0
			_bg0 = Color(0.052, 0.050, 0.045, 0.48)
			_bg1 = Color(0.115, 0.105, 0.090, 0.86)
			_bd0 = Color(UiKit.INK, 0.16)
			_accent1 = Color(UiKit.INK, 0.92)      # hover acende em tinta; o selecionado é sangue
		"small":
			fsize = 32 if fsize <= 0 else fsize
			min_h = 44
			_pad_l = 20
			_pad_r = 16
			_slide = 4
			_hover_scale = 0.0
			_bg0 = Color(0.052, 0.050, 0.045, 0.56)
			_bg1 = Color(0.125, 0.114, 0.098, 0.92)
			_accent1 = Color(UiKit.INK, 0.92)
		"tab":
			fsize = 26 if fsize <= 0 else fsize
			min_h = 44
			_pad_l = 14
			_pad_r = 14
			_slide = 0
			_hover_scale = 0.0
			_align_center = true
			var fv := FontVariation.new()
			fv.base_font = HorrorUI.font_title()
			fv.spacing_glyph = 1
			font = fv
			_bg0 = Color(0.0, 0.0, 0.0, 0.0)
			_bg1 = Color(0.86, 0.84, 0.78, 0.06)
			_bd0 = Color(0.86, 0.84, 0.78, 0.0)
			_bd1 = Color(0.86, 0.84, 0.78, 0.0)
		"choice":
			fsize = 32 if fsize <= 0 else fsize
			min_h = 56
			_pad_l = 30
			_pad_r = 30
			_slide = 0
			_align_center = true
			_bg0 = Color(0.058, 0.055, 0.049, 0.76)
			_bg1 = Color(0.145, 0.132, 0.112, 0.96)
		"primary":
			fsize = 32 if fsize <= 0 else fsize
			min_h = 54
			_pad_l = 30
			_pad_r = 30
			_slide = 0
			_align_center = true
			_bg0 = Color(0.32, 0.055, 0.04, 0.62)
			_bg1 = Color(0.66, 0.085, 0.06, 0.86)
			_bd0 = Color(UiKit.BLOOD, 0.85)
			_bd1 = UiKit.BLOOD_HOT
			_accent0 = Color(UiKit.BLOOD, 0.95)
			_accent1 = Color(1.0, 0.36, 0.26)
		"ghost":
			fsize = 32 if fsize <= 0 else fsize
			min_h = 48
			_pad_l = 30
			_pad_r = 30
			_slide = 0
			_align_center = true
			_bg0 = Color(0.0, 0.0, 0.0, 0.0)
			_bg1 = Color(0.125, 0.114, 0.098, 0.80)
			_bd0 = Color(0.86, 0.84, 0.78, 0.30)
		_:
			fsize = 44 if fsize <= 0 else fsize
			min_h = 56
			_show_arrow = true
	if _index_text != "":
		_pad_l = 62
	add_theme_font_override("font", font)
	add_theme_font_size_override("font_size", fsize)
	add_theme_color_override("font_color", UiKit.DIM)
	add_theme_color_override("font_hover_color", UiKit.INK)
	add_theme_color_override("font_focus_color", UiKit.INK)
	add_theme_color_override("font_pressed_color", UiKit.INK)
	add_theme_color_override("font_hover_pressed_color", UiKit.INK)
	add_theme_color_override("font_disabled_color", UiKit.OFF)
	add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	add_theme_constant_override("shadow_offset_x", 2)
	add_theme_constant_override("shadow_offset_y", 2)
	add_theme_constant_override("outline_size", 0)
	alignment = HORIZONTAL_ALIGNMENT_CENTER if _align_center else HORIZONTAL_ALIGNMENT_LEFT
	custom_minimum_size.y = maxf(custom_minimum_size.y, float(min_h))
	_min_h = int(custom_minimum_size.y)
	_apply_boxes()
	hover_amount = 1.0 if _is_hot() else 0.0
	fit()
	queue_redraw()


## Ajusta a largura mínima ao texto (o Button não mede o texto com clip_text ligado).
func fit() -> void:
	var fs := get_theme_font_size("font_size")
	var f := get_theme_font("font")
	var tw := 0.0
	if f != null and fs > 0 and text != "":
		tw = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var pad := float(_pad_l + _pad_r) + 8.0
	if _show_arrow:
		pad += 26.0
	var need := tw + pad
	if custom_minimum_size.x < need:
		custom_minimum_size.x = need
	update_minimum_size()


func _ready() -> void:
	if _wired:
		return
	_wired = true
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	focus_entered.connect(_on_focus_changed)
	focus_exited.connect(_on_focus_changed)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	set_process(true)


func _is_hot() -> bool:
	if disabled:
		return false
	return _hovered or has_focus() or _down


func _on_mouse_entered() -> void:
	if disabled:
		return
	_hovered = true
	_start_sweep(Color(0.92, 0.90, 0.84), 0.16)
	if focus_mode != Control.FOCUS_NONE and not has_focus():
		grab_focus()
	_apply_boxes()
	queue_redraw()


func _on_mouse_exited() -> void:
	_hovered = false


func _on_focus_changed() -> void:
	if has_focus() and not _hovered:
		_start_sweep(Color(0.92, 0.90, 0.84), 0.16)
	_apply_boxes()
	queue_redraw()


func _on_button_down() -> void:
	_down = true
	_flash = 1.0
	_start_sweep(UiKit.BLOOD_HOT, 0.26)


func _on_button_up() -> void:
	_down = false


func _start_sweep(col: Color, alpha: float) -> void:
	_sweep_t = 0.0
	_sweep_col = col
	_sweep_alpha = alpha
	queue_redraw()


## Aba ativa / linha selecionada: acento aceso + fundo levemente mais forte.
func set_active(on: bool) -> void:
	if _active == on:
		return
	_active = on
	queue_redraw()


## Seta à direita (linhas que abrem algo: ações, "entar na gravação"…).
func set_arrow(on: bool) -> void:
	_show_arrow = on
	queue_redraw()


func is_active() -> bool:
	return _active


## Troca o rótulo visível (frase) mantendo o rótulo lógico em meta "label".
func set_label_text(new_text: String) -> void:
	set_meta("label", new_text.to_lower())
	text = UiKit.sentence(new_text)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var target := 1.0 if _is_hot() else 0.0
	var ftarget := 1.0 if has_focus() else 0.0
	var changed := false
	if not is_equal_approx(hover_amount, target):
		hover_amount = move_toward(hover_amount, target, delta / UiKit.DUR)
		changed = true
		# o StyleBox "normal" acompanha o foco por teclado (o "hover" é do mouse)
		var e := UiKit.ease_out(hover_amount)
		var slide := int(round(float(_slide) * e))
		var bg := _bg0.lerp(_bg1, e)
		var bd := _bd0.lerp(_bd1, e)
		_sb_normal.bg_color = bg
		_sb_normal.border_color = bd
		_sb_normal.content_margin_left = _pad_l + slide
		_sb_hover.bg_color = bg
		_sb_hover.border_color = bd
		_sb_hover.content_margin_left = _pad_l + slide
	if not is_equal_approx(focus_amount, ftarget):
		focus_amount = move_toward(focus_amount, ftarget, delta / UiKit.DUR)
		changed = true
	if _sweep_t >= 0.0:
		_sweep_t += delta / UiKit.DUR_SWEEP
		if _sweep_t >= 1.0:
			_sweep_t = -1.0
		changed = true
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta / 0.20)
		changed = true
	# escala do hover (só nos botões que não vivem dentro de rolagem)
	if _hover_scale > 0.0:
		var want := 1.0 + (_hover_scale - 1.0) * UiKit.ease_out(hover_amount)
		if not is_equal_approx(scale.x, want):
			scale = Vector2(want, want)
			pivot_offset = Vector2(0.0, size.y * 0.5) if not _align_center else size * 0.5
	if changed:
		queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 4.0 or h < 4.0:
		return
	var e := UiKit.ease_out(hover_amount)
	var fe := UiKit.ease_out(focus_amount)
	var accent: Color = _accent0.lerp(_accent1, e)
	if disabled:
		accent = Color(UiKit.INK, 0.08)

	if _active and not disabled:
		# selecionado (aba/linha): fundo um pouco mais forte que o repouso
		draw_rect(Rect2(2.0, 2.0, w - 4.0, h - 4.0), Color(UiKit.INK, 0.055), true)
	# bisel: fio claro no topo, sombra dura embaixo
	draw_rect(Rect2(1.0, 1.0, w - 2.0, 1.0), Color(UiKit.INK, 0.10 + 0.16 * e), true)
	draw_rect(Rect2(1.0, h - 2.0, w - 2.0, 1.0), Color(0, 0, 0, 0.50), true)

	# segunda linha de borda (acende com o hover/foco sem trocar a largura do StyleBox)
	if e > 0.01 and not disabled:
		draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(_bd1, 0.55 * e), false, 1.0)

	# barra de acento à esquerda (3 px → 6 px no hover; sangue quando aceso)
	if kind != "tab":
		var bar_w := 3.0 + 3.0 * e
		var bar_a := 1.0
		if disabled:
			bar_a = 0.6
		draw_rect(Rect2(1.0, 1.0, bar_w, h - 2.0), Color(accent, accent.a * bar_a), true)
		if _active:
			draw_rect(Rect2(1.0, 1.0, 3.0, h - 2.0), Color(UiKit.BLOOD_HOT, 0.95), true)
		# brilho interno suave à direita da barra
		if e > 0.01:
			for i in 8:
				var gx := 1.0 + bar_w + float(i) * 5.0
				if gx >= w - 2.0:
					break
				var ga := 0.085 * e * (1.0 - float(i) / 8.0)
				draw_rect(Rect2(gx, 2.0, 5.0, h - 4.0), Color(accent, ga), true)
	else:
		# aba: fio inferior (sangue quando ativa; tinta quando só em hover)
		var ua := 0.0
		var ucol := UiKit.INK
		if _active:
			ua = 0.95
			ucol = UiKit.BLOOD_HOT
		elif e > 0.01:
			ua = 0.55 * e
		if ua > 0.0:
			draw_rect(Rect2(8.0, h - 3.0, w - 16.0, 3.0), Color(ucol, ua), true)

	# índice de fita (mono, à esquerda) — "01  Novo jogo"
	if _index_text != "":
		var fs := 14
		var asc := _font_mono.get_ascent(fs)
		var desc := _font_mono.get_descent(fs)
		var ty := (h - (asc + desc)) * 0.5 + asc
		var icol := UiKit.INK.lerp(UiKit.BLOOD_HOT, e) if not disabled else UiKit.OFF
		draw_string(_font_mono, Vector2(20.0, ty), _index_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.8))
		draw_string(_font_mono, Vector2(19.0, ty - 1.0), _index_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, icol)

	# seta à direita (aparece no hover/foco)
	if _show_arrow and not disabled and e > 0.01:
		var ax := w - 24.0 + 6.0 * e
		var ay := h * 0.5
		draw_colored_polygon(PackedVector2Array([
			Vector2(ax - 4.0, ay - 6.0), Vector2(ax + 4.0, ay), Vector2(ax - 4.0, ay + 6.0)]),
			Color(UiKit.INK, 0.25 + 0.75 * e))

	# varredura de scanline VHS (hover e clique)
	if _sweep_t >= 0.0 and _sweep_t <= 1.0:
		var bw := maxf(90.0, w * 0.30)
		var cx := -bw + (w + bw * 2.0) * _sweep_t
		var x0 := cx - bw * 0.5
		var strips := 18
		var sw := bw / float(strips)
		for i in strips:
			var u := (float(i) + 0.5) / float(strips)
			var a := sin(u * PI) * _sweep_alpha
			var sx := x0 + float(i) * sw
			if sx + sw < 2.0 or sx > w - 2.0:
				continue
			var cl := maxf(sx, 2.0)
			var cr := minf(sx + sw, w - 2.0)
			if cr <= cl:
				continue
			draw_rect(Rect2(cl, 2.0, cr - cl, h - 4.0), Color(_sweep_col, a), true)
			# scanlines horizontais dentro da faixa
			var y := 3.0
			while y < h - 3.0:
				draw_rect(Rect2(cl, y, cr - cl, 1.0), Color(_sweep_col, a * 0.45), true)
				y += 3.0

	# flash do clique
	if _flash > 0.0:
		draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(1.0, 1.0, 1.0, 0.16 * _flash), true)

	# anel de foco: colchetes de foco da câmera nos cantos + fio externo
	if fe > 0.01 and not disabled:
		var g := 3.0
		var arm := 10.0
		var rr := Rect2(-g, -g, w + g * 2.0, h + g * 2.0)
		draw_rect(rr, Color(UiKit.INK, 0.30 * fe), false, 1.0)
		var col := Color(UiKit.INK, 0.95 * fe)
		for cxs in [0.0, 1.0]:
			for cys in [0.0, 1.0]:
				var cx2: float = rr.position.x if cxs < 0.5 else rr.position.x + rr.size.x
				var cy2: float = rr.position.y if cys < 0.5 else rr.position.y + rr.size.y
				var dx: float = arm if cxs < 0.5 else -arm
				var dy: float = arm if cys < 0.5 else -arm
				draw_line(Vector2(cx2, cy2), Vector2(cx2 + dx, cy2), col, 2.0)
				draw_line(Vector2(cx2, cy2), Vector2(cx2, cy2 + dy), col, 2.0)
