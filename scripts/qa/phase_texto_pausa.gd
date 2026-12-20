extends RefCounted
## Fase de QA `texto_pausa` — pedido do autor (20/12/2026): o texto de canto
## da tela de pausa saiu da UI e não pode voltar a nenhuma tela.
## Rode com:  bash C:/dm-work/agents/tools/qa_slot.sh <tag> texto_pausa
## A regra de fonte (tools/static_checks.py) também proíbe a frase nos scripts.


static func _textos_com(node: Node, needle: String) -> Array[String]:
	## Todo Label/Button/RichTextLabel do nó (inclusive escondidos) cujo texto contém `needle`.
	var out: Array[String] = []
	if node == null:
		return out
	for n in node.find_children("*", "Label", true, false):
		var t := str((n as Label).text)
		if t.to_lower().contains(needle):
			out.append("Label:" + t)
	for n in node.find_children("*", "Button", true, false):
		var t2 := str((n as Button).text)
		if t2.to_lower().contains(needle):
			out.append("Button:" + t2)
	for n in node.find_children("*", "RichTextLabel", true, false):
		var t3 := str((n as RichTextLabel).text)
		if t3.to_lower().contains(needle):
			out.append("RichText:" + t3)
	return out


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	var agulha := "não pausa"

	# 0) fonte: a frase e a variável da frase não existem mais em pause_ui.gd
	var src := FileAccess.get_file_as_string("res://scripts/asfitas/pause_ui.gd")
	q._check("pause_ui.gd sem 'não pausa' e sem _corner_lbl (fonte)", src != "" and not src.to_lower().contains(agulha) and not src.contains("_corner_lbl"), "len=%d" % src.length())

	# 1) pausa aberta com ESC, como o jogador vê
	Game.new_run(20261231)
	q.main._load_location("corredor", "", false)
	await q._w(1.0)
	q._connect_player()
	var p: AsFitasPause = q.main.pause
	await q._tap(KEY_ESCAPE)
	await q._w(0.5)
	q._check("ESC abre a pausa (árvore pausada)", p != null and p.visible and q.get_tree().paused, "")
	if p == null or not p.visible:
		return
	var achados := _textos_com(p, agulha)
	q._check("pausa aberta: sem a frase de canto em Label/Button/RichText e sem _corner_lbl", achados.is_empty() and p.get("_corner_lbl") == null, str(achados))
	var vp: Vector2 = q.get_viewport().get_visible_rect().size
	var vis := 0
	var rodape := 0
	for n in p.find_children("*", "Label", true, false):
		var l := n as Label
		if l.is_visible_in_tree() and l.text.strip_edges() != "":
			vis += 1
			if l.get_global_rect().position.y > vp.y * 0.80:
				rodape += 1
	q._check("pausa inteira: título/metadado/objetivo/REC visíveis, 4 opções e nenhum Label sobrando no rodapé", vis >= 4 and rodape == 0 and p._resume_button.is_visible_in_tree() and p._settings_button.is_visible_in_tree() and p._rewind_button.is_visible_in_tree() and p._quit_button.is_visible_in_tree(), "labels=%d rodape=%d" % [vis, rodape])
	await q._shot("texto_pausa_pausa")

	# 2) opções dentro da pausa
	p.open_settings()
	await q._w(0.4)
	var no_opts := _textos_com(p._options, agulha)
	q._check("opções abertas: nada da frase", no_opts.is_empty(), str(no_opts))
	p.close_options()
	await q._w(0.3)
	await q._tap(KEY_ESCAPE)
	await q._w(0.5)
	q._check("ESC na pausa retoma o jogo", not p.visible and not q.get_tree().paused, "")

	# 3) outras telas já construídas (acervo, mapa) e varredura do Main inteiro
	q.main.inventory.open(["mapa", "fusivel_1", "recado_cozinha", "doc_ramais"])
	await q._w(0.4)
	q.main.inventory.close()
	await q._frames(1)
	Game.add_item("mapa")
	q.main.toggle_map()
	await q._w(0.5)
	q.main.map.close()
	await q._w(0.3)
	var em_tudo := _textos_com(q.main, agulha)
	q._check("varredura do Main (pausa, opções, acervo, mapa, diário, HUD…): nenhum texto com 'não pausa'", em_tudo.is_empty(), str(em_tudo))

	# 4) menu principal (título): também sem a frase (por último: muda o modo para 'title')
	q.main._show_title()
	await q._w(0.6)
	var no_titulo := _textos_com(q.main, agulha)
	q._check("menu principal: nenhum Label/Button/RichText com 'não pausa'", no_titulo.is_empty(), str(no_titulo))
