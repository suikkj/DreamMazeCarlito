extends RefCounted
## Fase de QA "gui_kit" (pedido a03_gui, reforma 20/12/2026): o kit de GUI v6.
## Verifica que cada widget (UiButton, UiSlider, UiToggle, UiChoice, UiPanel, UiModal)
## responde a hover / foco / pressão / teclado E sai do hover; que título, pausa, opções,
## Acervo, escolha/morte e modal não têm texto cortado nem sobreposição (rects dos filhos);
## e que a tela de Opções (contrato de dados do a02: section/bar/range/choice/choice_str/
## toggle/keybind/action) funciona com os widgets do kit.
## Rode com:  bash C:/dm-work/agents/tools/qa_slot.sh <tag> gui_kit


static func _opt_idx(o: Node, key: String) -> int:
	var d: Array = o.get("_descs")
	for k in d.size():
		if str((d[k] as Dictionary).get("key", "")) == key:
			return k
	return -1


static func _opt_row(o: Node, key: String) -> int:
	var i := _opt_idx(o, key)
	return int(o.call("row_of", i)) if i >= 0 else -1


static func slwr_abs(c: Control) -> Rect2:
	return c.get_global_rect()


## Controls visíveis fora do viewport (entende rolagem: dentro dela só checa vazamento
## horizontal; o ScrollContainer em si tem de caber na tela).
static func _outside(node: Node, vp: Vector2) -> Array:
	var bad: Array = []
	var lim := Rect2(Vector2.ZERO, vp).grow(2.0)
	for n in node.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree():
			continue
		if not (c is Label or c is Button or c is UiSlider or c is UiToggle or c is UiChoice or c is UiPanel or c is ScrollContainer):
			continue
		var r := c.get_global_rect()
		if r.size.x < 1.0 or r.size.y < 1.0:
			continue
		var sc: ScrollContainer = null
		var p := c.get_parent()
		while p != null and p != node:
			if p is ScrollContainer:
				sc = p as ScrollContainer
				break
			p = p.get_parent()
		if sc != null:
			if c is Label and r.end.x > sc.get_global_rect().end.x + 2.0:
				bad.append("vaza na horizontal '%s'" % str((c as Label).text).substr(0, 20))
			continue
		if not lim.encloses(r):
			bad.append("%s r=%s" % [c.get_class(), str(r)])
	return bad


## Texto de botão/rótulo que não cabe na própria caixa (seria cortado).
static func _clipped(node: Node) -> Array:
	var bad: Array = []
	for n in node.find_children("*", "Button", true, false):
		var b := n as Button
		if not b.is_visible_in_tree():
			continue
		var f := b.get_theme_font("font")
		var fs := b.get_theme_font_size("font_size")
		if f == null or fs <= 0 or str(b.text) == "":
			continue
		var tw := f.get_string_size(str(b.text), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pad := 18.0
		if b is UiButton and (b as UiButton)._index_text != "":
			pad = 58.0
		if b is UiButton and (b as UiButton)._show_arrow:
			pad += 22.0
		if b is UiButton and (b as UiButton).get_theme_font_size("font_size") >= 40:
			pad += 6.0
		if tw > b.size.x - pad + 2.0:
			bad.append("botão '%s' texto=%.0f caixa=%.0f" % [str(b.text).substr(0, 26), tw, b.size.x])
	for n in node.find_children("*", "Label", true, false):
		var l := n as Label
		if not l.is_visible_in_tree() or l.autowrap_mode != TextServer.AUTOWRAP_OFF or l.clip_text:
			continue
		if l.size.x <= 0.0:
			continue
		var ms := l.get_minimum_size()
		if ms.x > l.size.x + 1.5:
			bad.append("label '%s' min=%.0f caixa=%.0f" % [str(l.text).substr(0, 22), ms.x, l.size.x])
	return bad


## Sobreposição entre irmãos visíveis (Labels, botões e widgets).
static func _overlaps(node: Node) -> Array:
	var bad: Array = []
	var by_parent := {}
	for n in node.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree():
			continue
		if not (c is Label or c is Button or c is UiSlider or c is UiToggle or c is UiChoice):
			continue
		# o logo tem dois Labels sobrepostos de propósito (fantasma de chroma)
		var anc: Node = c
		var skip := false
		while anc != null and anc != node:
			if str(anc.name) == "Logo":
				skip = true
				break
			anc = anc.get_parent()
		if skip:
			continue
		var key := c.get_parent().get_instance_id()
		if not by_parent.has(key):
			by_parent[key] = []
		(by_parent[key] as Array).append(c)
	for key in by_parent.keys():
		var arr: Array = by_parent[key]
		for i in arr.size():
			for j in range(i + 1, arr.size()):
				var a: Control = arr[i]
				var b: Control = arr[j]
				var ra := a.get_global_rect().grow(-2.0)
				var rb := b.get_global_rect().grow(-2.0)
				if ra.size.x > 2.0 and ra.size.y > 2.0 and rb.size.x > 2.0 and rb.size.y > 2.0 and ra.intersects(rb):
					var ta := str(a.get("text")) if a.get("text") != null else a.get_class()
					var tb := str(b.get("text")) if b.get("text") != null else b.get_class()
					bad.append("'%s' × '%s'" % [ta.substr(0, 16), tb.substr(0, 16)])
	return bad


static func _audit(q, tag: String, node: Node, vp: Vector2) -> void:
	var out := _outside(node, vp)
	var clip := _clipped(node)
	var ovl := _overlaps(node)
	q._check("%s: tudo dentro do viewport" % tag, out.is_empty(), str(out.slice(0, 3)))
	q._check("%s: nenhum texto cortado" % tag, clip.is_empty(), str(clip.slice(0, 3)))
	q._check("%s: nenhuma sobreposição entre irmãos" % tag, ovl.is_empty(), str(ovl.slice(0, 3)))


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	q.main._load_location("corredor", "", false)
	await q._w(1.2)
	q._connect_player()
	var vp: Vector2 = q.main.get_viewport().get_visible_rect().size

	# ================================================= 1) UiButton isolado
	var layer := CanvasLayer.new()
	layer.layer = 190
	q.main.add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(root)
	var bg := ColorRect.new()
	bg.color = Color(0.020, 0.019, 0.017, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	var panel := UiKit.panel({"bg": Color(0.050, 0.048, 0.043, 0.92), "pad": 24})
	panel.position = Vector2(90, 70)
	panel.custom_minimum_size = Vector2(640, 0)
	root.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(col)
	var b1 := UiKit.button("Novo jogo", "menu", 44, "01")
	b1.custom_minimum_size = Vector2(580, 56)
	col.add_child(b1)
	var b2 := UiKit.button("Continuar", "menu", 44, "02")
	b2.custom_minimum_size = Vector2(580, 56)
	col.add_child(b2)
	var b3 := UiKit.button("Sair", "danger", 44, "03")
	b3.custom_minimum_size = Vector2(580, 56)
	col.add_child(b3)
	await q._frames(4)
	q._check("UiButton: é um Button de verdade, com painel StyleBoxFlat e borda (≥ 1 px) e 56 px de altura", b1 is Button and b1.get_theme_stylebox("normal") is StyleBoxFlat and (b1.get_theme_stylebox("normal") as StyleBoxFlat).border_width_left >= 1 and b1.size.y >= 55.0, "h=%.0f" % b1.size.y)
	q._check("UiButton: rótulo em sentence case e sem o traço '—'", str(b1.text) == "Novo jogo" and str(b2.text) == "Continuar" and not str(b1.text).begins_with("—"), str(b1.text))
	q._check("UiButton: estado normal apagado (hover_amount≈0, escala 1.0)", b1.hover_amount < 0.05 and is_equal_approx(b1.scale.x, 1.0) and b1.focus_amount < 0.05, "h=%.2f f=%.2f" % [b1.hover_amount, b1.focus_amount])
	_audit(q, "kit (botões de teste)", root, vp)
	await q._shot("gui_kit_idle")

	var sb_hover := b2.get_theme_stylebox("hover") as StyleBoxFlat
	var sb_norm_b := b2.get_theme_stylebox("normal") as StyleBoxFlat
	var v_antes := sb_norm_b.bg_color.v
	Audio.ui_reset()
	b2.mouse_entered.emit()
	await q._frames(2)
	var sweep_on: bool = b2._sweep_t >= 0.0
	await q._shot("gui_kit_hover_meio")
	await q._w(0.26)
	q._check("UiButton: hover anima em ~120 ms (hover_amount > 0,95), escala ~1,02 e clareia o painel", b2.hover_amount > 0.95 and b2.scale.x > 1.015 and b2.scale.x < 1.035 and sb_norm_b.bg_color.v > v_antes + 0.04 and sb_hover.bg_color.v > v_antes + 0.04, "h=%.2f scale=%.3f v=%.3f→%.3f" % [b2.hover_amount, b2.scale.x, v_antes, sb_norm_b.bg_color.v])
	q._check("UiButton: hover dispara a varredura de scanline VHS e ela termina sozinha (≤ 160 ms)", sweep_on and b2._sweep_t < 0.0, "inicio=%s fim=%s" % [str(sweep_on), str(b2._sweep_t)])
	q._check("UiButton: entrar com o mouse dá foco ao botão (paridade mouse/teclado)", b2.has_focus(), "")
	q._check("UiButton: hover toca o som de UI (Audio.ui('hover'))", int(Audio.ui_counts.get("hover", 0)) >= 1, str(Audio.ui_counts))
	await q._shot("gui_kit_hover")

	# sai do hover
	b2.mouse_exited.emit()
	b2.release_focus()
	await q._w(0.24)
	q._check("UiButton: ao sair com o mouse o hover volta ao repouso (hover_amount < 0,05, escala 1,0)", b2.hover_amount < 0.05 and is_equal_approx(b2.scale.x, 1.0) and b2.focus_amount < 0.05, "h=%.2f scale=%.3f" % [b2.hover_amount, b2.scale.x])

	# foco por teclado
	b1.grab_focus()
	await q._frames(2)
	var sweep_f: bool = b1._sweep_t >= 0.0
	await q._shot("gui_kit_foco_meio")
	await q._w(0.24)
	q._check("UiButton: foco por teclado acende o botão e desenha o anel de foco (focus_amount > 0,95)", b1.has_focus() and b1.focus_amount > 0.95 and b1.hover_amount > 0.95 and sweep_f, "f=%.2f h=%.2f" % [b1.focus_amount, b1.hover_amount])
	await q._shot("gui_kit_foco")

	# pressão: afunda o texto 2 px + flash
	var sb_pressed := b1.get_theme_stylebox("pressed") as StyleBoxFlat
	var sb_normal := b1.get_theme_stylebox("normal") as StyleBoxFlat
	b1.button_down.emit()
	await q._frames(1)
	var down_ok: bool = b1._down and b1._flash > 0.5
	b1.button_up.emit()
	await q._w(0.3)
	q._check("UiButton: pressionar afunda o texto 2 px (StyleBox pressed), pisca flash e solta", down_ok and sb_pressed.content_margin_top > sb_normal.content_margin_top and not b1._down and b1._flash <= 0.01, "pressed_top=%.0f normal_top=%.0f" % [sb_pressed.content_margin_top, sb_normal.content_margin_top])
	var hits := [0]
	b1.pressed.connect(func() -> void: hits[0] += 1)
	await q._click(b1)
	q._check("UiButton: clique real do mouse emite `pressed` exatamente 1 vez", hits[0] == 1 and b1.has_focus(), "hits=%d" % hits[0])

	# desabilitado
	b3.disabled = true
	b3.mouse_entered.emit()
	await q._w(0.2)
	q._check("UiButton: desabilitado ignora hover e fica apagado (texto a 13 %)", b3.hover_amount < 0.05 and b3.get_theme_color("font_disabled_color").is_equal_approx(UiKit.OFF) and (b3.get_theme_stylebox("disabled") as StyleBoxFlat).bg_color.a < 0.6, "h=%.2f" % b3.hover_amount)
	b3.disabled = false
	b3.mouse_exited.emit()
	await q._frames(2)

	# ================================================= 2) UiSlider / UiToggle / UiChoice
	var p2 := UiKit.panel({"bg": Color(0.050, 0.048, 0.043, 0.92), "pad": 20})
	p2.position = Vector2(90, 420)
	p2.custom_minimum_size = Vector2(660, 0)
	root.add_child(p2)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 26)
	row2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p2.add_child(row2)
	var sl := UiSlider.new()
	sl.setup("range", 0.0, 1.0, 0.1, 0.5)
	sl.custom_minimum_size = Vector2(260, 40)
	row2.add_child(sl)
	var tg := UiToggle.new()
	row2.add_child(tg)
	var chw := UiChoice.new()
	chw.value_label.add_theme_font_override("font", HorrorUI.font_mono())
	chw.value_label.add_theme_font_size_override("font_size", 18)
	chw.value_label.add_theme_color_override("font_color", UiKit.INK)
	chw.set_text("100%")
	row2.add_child(chw)
	await q._frames(3)
	var sl_vals: Array = []
	sl.value_changed.connect(func(v: float) -> void: sl_vals.append(v))
	var sl_rect := sl.get_global_rect()
	await q._click_at(sl_rect.position + Vector2(sl_rect.size.x * 0.9, sl_rect.size.y * 0.5))
	q._check("UiSlider: clique do mouse no trilho move o valor (≈ 0,9) e emite value_changed", sl.value >= 0.8 and sl_vals.size() >= 1, "v=%.2f emits=%d" % [sl.value, sl_vals.size()])
	sl.grab_focus()
	await q._w(0.2)
	q._check("UiSlider: recebe foco (anel da câmera) e clareia no hover/foco", sl.has_focus() and sl._t > 0.9, "t=%.2f" % sl._t)
	var tg_vals: Array = []
	tg.toggled.connect(func(on: bool) -> void: tg_vals.append(on))
	await q._click(tg)
	await q._w(0.2)
	q._check("UiToggle: clique do mouse alterna (on=true), emite toggled e anima o cursor", tg.on and tg_vals.size() == 1 and tg._anim > 0.9, "on=%s anim=%.2f" % [str(tg.on), tg._anim])
	await q._click(tg)
	q._check("UiToggle: segundo clique desliga (on=false)", not tg.on and tg_vals.size() == 2 and tg_vals[1] == false, "on=%s" % str(tg.on))
	var ch_vals: Array = []
	chw.stepped.connect(func(d: int) -> void: ch_vals.append(d))
	var ch_rect := chw.get_global_rect()
	await q._click_at(ch_rect.position + Vector2(14.0, ch_rect.size.y * 0.5))
	await q._click_at(ch_rect.position + Vector2(ch_rect.size.x - 14.0, ch_rect.size.y * 0.5))
	q._check("UiChoice: seta esquerda devolve -1 e seta direita +1; o valor é um Label filho", ch_vals == [-1, 1] and str(chw.value_label.text) == "100%", str(ch_vals))
	await q._shot("gui_kit_widgets")
	# a camada de teste sai da frente (senão cobre as telas reais e engole o mouse)
	layer.visible = false
	await q._frames(2)

	# ================================================= 3) Título
	q.main._show_title()
	await q._w(1.4)
	var t: AsFitasTitle = q.main.title
	q._check("Título: 5 itens são UiButton (painel/borda) com índice de fita e sem '—'", t._buttons.size() == 5 and t._buttons[0] is UiButton and str(t._buttons[0].text) == "Novo jogo" and str(t._buttons[4].text) == "Sair" and not str(t._buttons[0].text).begins_with("—") and t._buttons[0].get_theme_stylebox("normal") is StyleBoxFlat, str(t._buttons[0].text))
	_audit(q, "título", t, vp)
	var bh := t._buttons[1] as UiButton
	bh.mouse_entered.emit()
	var t_sw: bool = bh._sweep_t >= 0.0
	await q._frames(2)
	await q._shot("gui_kit_titulo_hover")
	q._check("Título: frame de hover em andamento (varredura ativa, hover_amount subindo, foco no botão)", t_sw and bh.hover_amount > 0.0 and bh.has_focus(), "sweep=%s h=%.2f" % [str(t_sw), bh.hover_amount])
	await q._w(0.25)
	await q._shot("gui_kit_titulo_hover_ok")
	bh.mouse_exited.emit()
	# modal de confirmação (Enter em Novo jogo)
	(t._buttons[0] as Button).grab_focus()
	await q._frames(2)
	await q._tap(KEY_ENTER)
	await q._w(0.3)
	q._check("Modal: Enter em 'Novo jogo' abre o UiModal com botões de verdade", t._modal.visible and t._modal is UiModal and t._modal_primary is UiButton and t._modal_secondary is UiButton and str(t._modal_title.text) in ["ANTES DE GRAVAR", "SOBRESCREVER GRAVAÇÃO?"], str(t._modal_title.text))
	_audit(q, "modal", t._modal, vp)
	var bm := t._modal_secondary as UiButton
	bm.mouse_entered.emit()
	await q._frames(3)
	await q._shot("gui_kit_modal_hover")
	await q._w(0.25)
	await q._shot("gui_kit_modal_hover_ok")
	await q._tap(KEY_ESCAPE)
	await q._w(0.3)
	q._check("Modal: Esc fecha e o foco volta ao botão de origem", not t._modal.visible and q.main.get_viewport().gui_get_focus_owner() == t._buttons[0], str(q.main.get_viewport().gui_get_focus_owner()))

	# ================================================= 4) Opções (contrato do a02 + kit)
	(t._buttons[2] as Button).grab_focus()
	await q._frames(2)
	await q._tap(KEY_ENTER)
	await q._w(0.45)
	var o: AsFitasOptions = t._options
	q._check("Opções: abre pelo título com UiPanel + lista rolável", o != null and o.visible and o._panel is UiPanel and o._scroll is ScrollContainer, "")
	_audit(q, "opções", o, vp)
	await q._shot("gui_kit_opcoes")
	var orig: Dictionary = Game.settings.duplicate(true)
	var wa: int = _opt_idx(o, "window_mode")
	var ra: int = _opt_row(o, "window_mode")
	q._check("Opções: foco inicial em 'Modo de janela' (1ª linha, pulando a seção 'Tela') e o UiButton está aceso", o._selected == wa and o._rows[ra].has_focus() and o._rows[ra] is UiButton and (o._rows[ra] as UiButton).hover_amount > 0.5 and str(o._rows[ra].text) == "Modo de janela", "sel=%d txt=%s" % [o._selected, str(o._rows[ra].text)])
	await q._tap(KEY_DOWN)
	await q._w(0.22)
	q._check("Opções: ↓ leva o foco para 'Tamanho da janela' (UiButton) e o anterior apaga", o._selected == wa + 1 and o._rows[ra + 1].has_focus() and (o._rows[ra] as UiButton).hover_amount < 0.1, "sel=%d h0=%.2f foco1=%s" % [o._selected, (o._rows[ra] as UiButton).hover_amount, str(o._rows[ra + 1].has_focus())])
	await q._tap(KEY_UP)
	await q._frames(2)
	q._check("Opções: ↑ volta para 'Modo de janela'", o._selected == wa and o._rows[ra].has_focus(), "sel=%d" % o._selected)
	# UiSlider no teclado (volume geral, tipo "bar")
	var ma: int = _opt_idx(o, "master")
	o.focus_key("master")
	await q._frames(3)
	var m0 := float(Game.get_setting("master", 0.85))
	await q._tap(KEY_RIGHT)
	await q._w(0.2)
	var m1 := float(Game.get_setting("master", 0.85))
	await q._tap(KEY_LEFT)
	await q._w(0.2)
	var m2 := float(Game.get_setting("master", 0.85))
	q._check("Opções: → sobe e ← desce o UiSlider pelo teclado (e volta ao valor original)", absf(m1 - clampf(snappedf(m0 + 0.1, 0.01), 0.0, 1.0)) < 0.001 and absf(m2 - m0) < 0.001 and o._widgets[o.row_of(ma)] is UiSlider and str(o._values[o.row_of(ma)].text).contains("%"), "%.2f→%.2f→%.2f" % [m0, m1, m2])
	# UiSlider no mouse (arrasta para ~90 %)
	var slw := o._widgets[o.row_of(ma)] as UiSlider
	var slwr := slwr_abs(slw)
	await q._click_at(slwr.position + Vector2(slwr.size.x * 0.9, slwr.size.y * 0.5))
	await q._w(0.25)
	q._check("Opções: clique do mouse no UiSlider de 'Volume geral' define o volume (≈ 90 %) e grava em Game.settings", float(Game.get_setting("master", 0.85)) > 0.8 and absf(slw.value - float(Game.get_setting("master", 0.85))) < 0.02 and str(o._values[o.row_of(ma)].text).contains("%"), "v=%.2f txt=%s rect=%s scroll=%s hov=%s" % [float(Game.get_setting("master", 0.85)), str(o._values[o.row_of(ma)].text), str(slwr), str(o._scroll.get_global_rect()), str(q.main.get_viewport().gui_get_hovered_control())])
	# UiChoice no teclado em item pesado (modo de janela): fica pendente e volta
	o.focus_key("window_mode")
	await q._frames(2)
	await q._tap(KEY_RIGHT)
	await q._w(0.2)
	q._check("Opções: → em 'Modo de janela' (UiChoice pesado) deixa pendente e o valor ganha '· pendente'", int(o._pending.get("window_mode", -1)) == 1 and str(o._value_text(wa)).begins_with("TELA CHEIA") and str(o._value_text(wa)).contains("pendente") and str(o._values[o.row_of(wa)].text).contains("pendente") and o._widgets[o.row_of(wa)] is UiChoice, str(o._values[o.row_of(wa)].text))
	await q._tap(KEY_LEFT)
	await q._w(0.2)
	q._check("Opções: ← devolve 'JANELA' e tira a pendência", o._pending.is_empty() and str(o._value_text(wa)) == "JANELA", str(o._value_text(wa)))
	# End / Home com rolagem
	var precisa_rolar: bool = o._list.size.y > o._scroll.size.y + 4.0
	await q._tap(KEY_END)
	await q._w(0.3)
	var last_d: int = o._row_of_desc.size() - 1
	var last_r: int = o.row_of(last_d)
	q._check("Opções: End vai à última linha ('Restaurar padrões'), foca e rola até ela", o._selected == last_d and o._rows[last_r].has_focus() and (not precisa_rolar or o._scroll.scroll_vertical > 0) and str(o._rows[last_r].text) == "Restaurar padrões", "sel=%d lista=%.0f area=%.0f scroll=%d" % [o._selected, o._list.size.y, o._scroll.size.y, o._scroll.scroll_vertical])
	await q._shot("gui_kit_opcoes_fim")
	await q._tap(KEY_HOME)
	await q._w(0.3)
	q._check("Opções: Home volta à primeira linha ('Modo de janela') e ao topo da rolagem", o._selected == wa and o._rows[ra].has_focus() and o._scroll.scroll_vertical == 0, "sel=%d scroll=%d" % [o._selected, o._scroll.scroll_vertical])
	# UiToggle pelo teclado (Enter em 'Legendas')
	var il: int = _opt_idx(o, "legendas")
	var rl: int = _opt_row(o, "legendas")
	o.focus_key("legendas")
	await q._frames(3)
	var l0 := bool(Game.get_setting("legendas", true))
	await q._tap(KEY_ENTER)
	await q._w(0.25)
	var l1 := bool(Game.get_setting("legendas", true))
	q._check("Opções: Enter alterna o UiToggle de 'Legendas' e o rótulo vira 'desligado'/'ligado'", l1 != l0 and o._widgets[rl] is UiToggle and (o._widgets[rl] as UiToggle).on == l1 and str(o._values[rl].text) == ("ligado" if l1 else "desligado"), "%s→%s txt=%s" % [str(l0), str(l1), str(o._values[rl].text)])
	# UiToggle no mouse
	var itl: int = _opt_idx(o, "osd_legivel")
	o.focus_key("osd_legivel")
	await q._frames(4)
	await q._w(0.2)
	var tg_obj: UiToggle = o._widgets[_opt_row(o, "osd_legivel")] as UiToggle
	var tg0 := tg_obj.on
	await q._click(tg_obj)
	await q._w(0.2)
	q._check("Opções: clique do mouse no UiToggle alterna 'OSD legível' e grava em Game.settings", tg_obj.on != tg0 and bool(Game.get_setting("osd_legivel", false)) == tg_obj.on, str(tg_obj.on))
	# UiChoice nas setas do mouse ('Escala de OSD')
	var ic: int = _opt_idx(o, "osd_scale")
	var rc: int = _opt_row(o, "osd_scale")
	o.focus_key("osd_scale")
	await q._frames(3)
	var ch_obj: UiChoice = o._widgets[rc] as UiChoice
	var ch_r := ch_obj.get_global_rect()
	var s0 := float(Game.get_setting("osd_scale", 1.0))
	await q._click_at(ch_r.position + Vector2(14.0, ch_r.size.y * 0.5))
	await q._w(0.3)
	var s1 := float(Game.get_setting("osd_scale", 1.0))
	q._check("Opções: seta esquerda do UiChoice gira a escala de OSD (100%% → 150%%) e o valor acompanha", absf(s1 - 1.5) < 0.001 and str(o._values[rc].text) == "150%" and s0 != s1 and str(o._value_text(ic)) == "150%", "%.2f→%.2f (%s)" % [s0, s1, str(o._values[rc].text)])
	await q._frames(4)
	await q._w(0.2)
	var cr2 := ch_obj.get_global_rect()
	var vis2: bool = o._scroll.get_global_rect().encloses(cr2)
	await q._click_at(cr2.position + Vector2(cr2.size.x - 14.0, cr2.size.y * 0.5))
	await q._w(0.3)
	q._check("Opções: seta direita do UiChoice gira de volta (150%% → 100%%) e a linha continua visível depois de a moldura mudar", absf(float(Game.get_setting("osd_scale", 1.0)) - 1.0) < 0.001 and str(o._values[rc].text) == "100%" and vis2, "txt=%s rect=%s scroll=%s vis=%s" % [str(o._values[rc].text), str(cr2), str(o._scroll.get_global_rect()), str(vis2)])
	# Keybind: Enter escuta a tecla; K rebinda 'interagir'; pedestal do keycap mostra a tecla
	var ib: int = _opt_idx(o, "bind:interact")
	var rb: int = _opt_row(o, "bind:interact")
	o.focus_key("bind:interact")
	await q._frames(3)
	await q._tap(KEY_ENTER)
	await q._w(0.2)
	q._check("Opções: Enter em 'Interagir' (keybind) entra em escuta — keycap vira 'pressione uma tecla…' e a ajuda pede Esc", o._capture_action == "interact" and str(o._values[rb].text) == "pressione uma tecla…" and o._help.text.contains("esc cancela"), "cap=%s val=%s" % [o._capture_action, str(o._values[rb].text)])
	await q._shot("gui_kit_opcoes_captura")
	await q._tap(KEY_K)
	await q._w(0.3)
	q._check("Opções: tecla K rebinda 'Interagir' — keycap mostra 'K', InputMap e settings['keys'] acompanham", o._capture_action == "" and str(o._values[rb].text) == "K" and SettingsApply.key_raw("interact") == KEY_K and int((Game.settings["keys"] as Dictionary).get("interact", 0)) == KEY_K, "val=%s raw=%d" % [str(o._values[rb].text), SettingsApply.key_raw("interact")])
	# Action: Enter em 'Restaurar padrões' abre a confirmação com UiPanel e dois UiButtons
	var ar: int = _opt_row(o, "act:reset")
	o.focus_key("act:reset")
	await q._frames(3)
	var m_antes := float(Game.get_setting("master", 0.85))
	await q._tap(KEY_ENTER)
	await q._w(0.25)
	q._check("Opções: Enter em 'Restaurar padrões' (action) abre a confirmação com UiPanel e dois UiButtons (sem mexer em nada ainda)", o._confirm_mode == "reset" and o._confirm.visible and o._confirm_panel is UiPanel and o._confirm_yes is UiButton and o._confirm_no is UiButton and absf(float(Game.get_setting("master", 0.85)) - m_antes) < 0.001, "mode=%s master=%.2f antes=%.2f" % [o._confirm_mode, float(Game.get_setting("master", 0.85)), m_antes])
	await q._shot("gui_kit_opcoes_confirmar")
	await q._tap(KEY_ESCAPE)
	await q._w(0.25)
	q._check("Opções: Esc cancela a restauração, a confirmação fecha e a tela continua aberta com foco na linha", o._confirm_mode == "" and not o._confirm.visible and o.visible and o._rows[ar].has_focus(), "mode=%s vis=%s" % [o._confirm_mode, str(o.visible)])
	# restaura estado real (tecla + settings) e fecha
	o.run_action("reset_keys")
	await q._w(0.2)
	for k in orig.keys():
		Game.settings[k] = orig[k]
	Game.save_settings()
	Game.apply_settings()
	Game.settings_changed.emit()
	await q._frames(3)
	q._check("Opções: 'Restaurar teclas padrão' devolve 'Interagir' para E e limpa settings['keys']", SettingsApply.key_raw("interact") == KEY_E and (Game.settings["keys"] as Dictionary).is_empty() and str(o._values[rb].text) == "E", "raw=%d keys=%s" % [SettingsApply.key_raw("interact"), str(Game.settings["keys"])])
	await q._tap(KEY_ESCAPE)
	await q._w(0.35)
	q._check("Opções: Esc fecha e volta ao título", not o.visible and t.visible, "")

	# ================================================= 5) Pausa
	q.main._load_location("corredor", "", false)
	await q._w(0.7)
	var p: AsFitasPause = q.main.pause
	p.open()
	await q._w(0.4)
	var frase_pausa := ""
	for nl in p.find_children("*", "Label", true, false):
		if str((nl as Label).text).to_lower().contains("não " + "pausa"):
			frase_pausa = str((nl as Label).text)
	q._check("Pausa: 4 UiButtons (painel/borda), sem '—' e sem a frase de canto (pedido do autor)", p._resume_button is UiButton and p._resume_button.get_theme_stylebox("normal") is StyleBoxFlat and str(p._resume_button.text) == "Continuar" and not str(p._resume_button.text).begins_with("—") and p.get("_corner_lbl") == null and frase_pausa == "" and p._menu_panel is UiPanel, "frase='%s'" % frase_pausa)
	_audit(q, "pausa", p, vp)
	await q._shot("gui_kit_pausa")
	var ps := p._settings_button as UiButton
	ps.mouse_entered.emit()
	var p_sw: bool = ps._sweep_t >= 0.0
	await q._frames(2)
	await q._shot("gui_kit_pausa_hover")
	q._check("Pausa: frame de hover em andamento em 'Opções' (varredura + hover_amount + foco)", p_sw and ps.hover_amount > 0.0 and ps.has_focus(), "sweep=%s h=%.2f" % [str(p_sw), ps.hover_amount])
	await q._w(0.25)
	await q._shot("gui_kit_pausa_hover_ok")
	ps.mouse_exited.emit()
	ps.release_focus()
	await q._w(0.2)
	q._check("Pausa: ao sair do hover o botão volta ao repouso", ps.hover_amount < 0.05, "h=%.2f" % ps.hover_amount)
	p.resume()
	await q._frames(2)

	# ================================================= 6) Acervo
	q.main.inventory.open(["mapa", "doc_ramais", "fusivel_1", "recado_cozinha"])
	await q._w(0.45)
	var inv: AsFitasInventory = q.main.inventory
	_audit(q, "acervo", inv, vp)
	q._check("Acervo: abas e linhas agora são UiButtons (sem '—'; aba ativa com fio sangue)", inv._tab_itens is UiButton and (inv._tab_itens as UiButton).is_active() and inv._row_buttons[0] is UiButton and (inv._row_buttons[0] as UiButton).is_active() and not str((inv._row_buttons[0] as Button).text).begins_with("—"), str((inv._row_buttons[0] as Button).text))
	await q._shot("gui_kit_acervo")
	var ir := inv._row_buttons[1] as UiButton
	ir.mouse_entered.emit()
	var i_sw: bool = ir._sweep_t >= 0.0
	await q._frames(2)
	await q._shot("gui_kit_acervo_hover")
	q._check("Acervo: hover na 2ª linha acende o botão (varredura ativa)", ir.hover_amount > 0.0 and i_sw, "h=%.2f sweep=%s" % [ir.hover_amount, str(i_sw)])
	await q._w(0.25)
	await q._shot("gui_kit_acervo_hover_ok")
	ir.mouse_exited.emit()
	await q._frames(2)
	inv.close()
	await q._frames(2)

	# ================================================= 7) Escolha e morte
	var ch: AsFitasChoice = q.main.choice
	var opts: Array[String] = ["Se tornar uma mácula — abrir a Crisálida e entrar", "Negar seu destino — dar meia volta"]
	ch.open("A CRISÁLIDA", "O que você gostaria de se tornar agora, Carlito?", opts, false, 0)
	await q._w(0.45)
	q._check("Escolha: botões são UiButtons 'choice' centrados, sem '—' e sem [1]/[2]", ch._buttons[0] is UiButton and str(ch._buttons[0].text) == "Se tornar uma mácula — abrir a Crisálida e entrar" and not str(ch._buttons[0].text).begins_with("—") and ch._buttons[0].get_theme_stylebox("normal") is StyleBoxFlat, str(ch._buttons[0].text))
	_audit(q, "escolha", ch, vp)
	await q._shot("gui_kit_escolha")
	ch._pick(0)
	await q._w(0.25)
	q.main.hud.visible = true
	var opts2: Array[String] = ["Rebobinar a fita", "Sair da gravação"]
	ch.open("SINAL PERDIDO", "A fita corrompeu. Ele chegou perto demais.\nSua última lembrança é o corredor.", opts2, true, 0)
	await q._w(0.45)
	q._check("Morte: botões 'Rebobinar a fita' e 'Sair da gravação' em sentence case, sem '—'", str(ch._buttons[0].text) == "Rebobinar a fita" and str(ch._buttons[1].text) == "Sair da gravação" and not str(ch._buttons[0].text).begins_with("—") and str(ch._buttons[0].get_meta("label")) == "rebobinar a fita", str(ch._buttons[0].text))
	_audit(q, "morte", ch, vp)
	var mh := ch._buttons[1] as UiButton
	mh.mouse_entered.emit()
	var m_sw: bool = mh._sweep_t >= 0.0
	await q._frames(2)
	await q._shot("gui_kit_morte_hover")
	q._check("Morte: hover em 'Sair da gravação' acende o botão (varredura ativa)", m_sw and mh.hover_amount > 0.0 and mh.has_focus(), "h=%.2f sweep=%s" % [mh.hover_amount, str(m_sw)])
	await q._w(0.25)
	q._check("Morte: hover assentado — 'Sair da gravação' aceso (hover_amount > 0,95) e 'Rebobinar a fita' apagado", mh.hover_amount > 0.95 and (ch._buttons[0] as UiButton).hover_amount < 0.05, "h1=%.2f h0=%.2f" % [mh.hover_amount, (ch._buttons[0] as UiButton).hover_amount])
	await q._shot("gui_kit_morte_hover_ok")
	mh.mouse_exited.emit()
	await q._frames(2)
	ch._pick(0)
	await q._w(0.25)
	q.main.hud.visible = true

	# ================================================= 8) limpeza
	layer.queue_free()
	await q._frames(2)
	Game.settings_changed.emit()
	await q._frames(2)
