extends RefCounted
## Fase de QA "teclas": mapa em M, inventário/Acervo em TAB, diário em J.
## Rode com:  bash C:/dm-work/agents/tools/qa_slot.sh a13 teclas
## Primeiro tira as capturas de evidência (rodapé do Diário, dicas do
## inventário e do mapa) nas mesmas poses antes/depois da troca; depois
## exercita as teclas de verdade (Input.parse_input_event via q._tap) e o
## helper Game.key_label(action), que lê a tecla do InputMap em tempo de execução.


static func _evidencia(q) -> void:
	q.main.toggle_journal()
	await q._w(0.6)
	await q._shot("teclas_diario")
	q.main.toggle_journal()
	await q._w(0.4)
	q.main.toggle_inventory()
	await q._w(0.6)
	await q._shot("teclas_inventario")
	q.main.toggle_inventory()
	await q._w(0.4)
	q.main.toggle_map()
	await q._w(0.6)
	await q._shot("teclas_mapa")
	q.main.map.close()  # toggle_map() só abre (o main é quem fecha com M)
	await q._w(0.4)


static func _has_key(code: int, action: String) -> bool:
	if not InputMap.has_action(action):
		return false
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey and int((ev as InputEventKey).physical_keycode) == code:
			return true
	return false


static func _hint_texts(hints: Node) -> Array:
	var out: Array = []
	for n in hints.get_children():
		if n is Label:
			out.append(str((n as Label).text))
		elif n is Node:
			# a GUI v6 embrulha a tecla num keycap (PanelContainer com Label dentro)
			for l in n.find_children("*", "Label", true, false):
				out.append(str((l as Label).text))
	return out


static func _first_label_with(root: Node, needle: String) -> String:
	for n in root.find_children("*", "Label", true, false):
		var t := str((n as Label).text)
		if t.contains(needle):
			return t
	return ""


static func run(q) -> void:
	Game.story_bypass = true
	Game.save_disabled = true
	q.main.debug_noai = true
	Game.new_run(20261220)
	Game.add_item("mapa")
	q.main._load_location("corredor", "", false)
	await q._w(1.5)
	q._connect_player()
	await _evidencia(q)

	# ---- 1) InputMap: mapa = M, inventário = TAB, diário = J; sem duplicidade
	q._check("InputMap: mapa ligado em M e não em TAB", _has_key(KEY_M, "map") and not _has_key(KEY_TAB, "map"), str(Game.ACTIONS.get("map", [])))
	q._check("InputMap: inventário ligado em TAB e não em I", _has_key(KEY_TAB, "inventory") and not _has_key(KEY_I, "inventory"), str(Game.ACTIONS.get("inventory", [])))
	q._check("InputMap: diário continua em J", _has_key(KEY_J, "journal"), str(Game.ACTIONS.get("journal", [])))
	q._check("Game.ACTIONS: map=[KEY_M], inventory=[KEY_TAB], journal=[KEY_J]", Game.ACTIONS.get("map", []) == [KEY_M] and Game.ACTIONS.get("inventory", []) == [KEY_TAB] and Game.ACTIONS.get("journal", []) == [KEY_J], str([Game.ACTIONS.get("map"), Game.ACTIONS.get("inventory"), Game.ACTIONS.get("journal")]))
	var col: Array = []
	for a in Game.ACTIONS.keys():
		if a == "map" or a == "inventory":
			continue
		for kc in Game.ACTIONS[a]:
			if int(kc) == KEY_M or int(kc) == KEY_TAB:
				col.append(a)
	q._check("M e TAB não colidem com outra ação do jogo (mic, música, pausa...)", col.is_empty(), str(col))
	q._check("nenhuma tecla repetida entre as ações do jogo", InputMap.action_get_events("pause").size() == 1 and InputMap.action_get_events("mic").size() == 1, "")

	# ---- 2) Game.key_label(action): rótulo da tecla lido do InputMap
	q._check("Game.key_label: map → M", Game.key_label("map") == "M", Game.key_label("map"))
	q._check("Game.key_label: inventory → TAB", Game.key_label("inventory") == "TAB", Game.key_label("inventory"))
	q._check("Game.key_label: journal → J", Game.key_label("journal") == "J", Game.key_label("journal"))
	q._check("Game.key_label: ação inexistente devolve o fallback", Game.key_label("acao_que_nao_existe", "?") == "?", Game.key_label("acao_que_nao_existe", "?"))
	# o rótulo não é cacheado: remapear (como Opções vai fazer) muda o texto na hora
	var map_evs: Array = []
	for ev in InputMap.action_get_events("map"):
		map_evs.append(ev)
	for ev in map_evs:
		InputMap.action_erase_event("map", ev)
	var kk := InputEventKey.new()
	kk.physical_keycode = KEY_K
	InputMap.action_add_event("map", kk)
	q._check("Game.key_label acompanha o remapeamento (map → K)", Game.key_label("map") == "K", Game.key_label("map"))
	for ev in InputMap.action_get_events("map"):
		InputMap.action_erase_event("map", ev)
	for ev in map_evs:
		InputMap.action_add_event("map", ev)
	q._check("InputMap restaurado: map volta a ser M", Game.key_label("map") == "M" and _has_key(KEY_M, "map"), Game.key_label("map"))

	# ---- 3) dicas e rodapés saem do InputMap (nada de letra fixa)
	var inv_label := ""
	for t in _hint_texts(q.main.inventory._hint_label):
		if t == "fechar":
			break
		inv_label = str(t)
	q._check("Acervo: rodapé de dicas mostra %s fechar (Game.key_label)" % Game.key_label("inventory"), inv_label == "TAB", inv_label)
	var map_hints := _hint_texts(q.main.map._hint_keys)
	q._check("Mapa: rodapé de dicas mostra %s fechar (Game.key_label)" % Game.key_label("map"), map_hints.size() >= 2 and str(map_hints[0]) == "M", str(map_hints))
	var jfoot := _first_label_with(q.main.journal, "rebobinar")
	q._check("Diário: rodapé mostra [M] mapa e [TAB] inventário (e não [Tab]/[I])", jfoot.contains("[M] mapa") and jfoot.contains("[TAB] inventário") and not jfoot.contains("[Tab] mapa") and not jfoot.contains("[I] inventário"), jfoot)
	var arch := str(q.main.hud._archive.text)
	q._check("HUD: linha de arquivo cita M MAPA (e não TAB MAPA)", arch.contains("M MAPA") and not arch.contains("TAB MAPA"), arch)

	# ---- 4) M abre e fecha o mapa
	await q._tap(KEY_M)
	await q._w(0.6)
	q._check("M abre o mapa", q.main.map.is_active(), "")
	await q._shot("teclas_m_abre")
	await q._tap(KEY_TAB)
	await q._w(0.4)
	q._check("TAB com o mapa aberto não fecha o mapa nem abre o Acervo", q.main.map.is_active() and not q.main.inventory.visible, "mapa=%s inv=%s" % [str(q.main.map.is_active()), str(q.main.inventory.visible)])
	await q._tap(KEY_M)
	await q._w(0.5)
	q._check("M fecha o mapa e devolve o controle", not q.main.map.is_active() and not bool(q.main.get("_modal")) and not q.main.get_tree().paused, "modal=%s" % str(q.main.get("_modal")))

	# ---- 5) TAB abre e fecha o inventário/Acervo
	await q._tap(KEY_TAB)
	await q._w(0.6)
	q._check("TAB abre o inventário/Acervo", q.main.inventory.visible and q.main.inventory.is_active(), "")
	await q._shot("teclas_tab_abre")
	await q._tap(KEY_TAB)
	await q._w(0.5)
	q._check("TAB fecha o inventário/Acervo e devolve o controle", not q.main.inventory.visible and not bool(q.main.get("_modal")) and not q.main.get_tree().paused, "")

	# ---- 6) I não faz mais nada; J abre/fecha o diário
	await q._tap(KEY_I)
	await q._w(0.5)
	q._check("I não abre mais o inventário nem o mapa", not q.main.inventory.visible and not q.main.map.is_active() and not bool(q.main.get("_modal")), "")
	await q._tap(KEY_J)
	await q._w(0.6)
	q._check("J abre o diário de missões", q.main.journal.is_active() and q.main.get_tree().paused, "")
	await q._tap(KEY_TAB)
	await q._w(0.6)
	q._check("TAB sobre o diário troca para o Acervo (inventário sempre acessível)", q.main.inventory.visible and not q.main.journal.is_active(), "inv=%s diario=%s" % [str(q.main.inventory.visible), str(q.main.journal.is_active())])
	await q._tap(KEY_TAB)
	await q._w(0.4)
	await q._tap(KEY_J)
	await q._w(0.6)
	q._check("J abre o diário de novo", q.main.journal.is_active(), "")
	await q._tap(KEY_J)
	await q._w(0.5)
	q._check("J fecha o diário e devolve modal/pausa", not q.main.journal.is_active() and not bool(q.main.get("_modal")) and not q.main.get_tree().paused, "")
