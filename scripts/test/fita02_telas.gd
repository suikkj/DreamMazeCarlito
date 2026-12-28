extends Node
## Abre cada tela da Fita 02 e mexe nela com mouse e teclado de verdade (o robô dos andares pula as janelas).
##   bash g.sh 600 --resolution 1600x900 scenes/fita02.tscn -- --telas --saida=C:/pasta [--so=caderno,papeis,...]
## Partes: caderno, papeis, enigmas, carta, hud, pausa

var main: Node
var args := {}
var passos := 0
var falhas := 0
var saida := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	saida = str(args.get("saida", ""))
	if saida != "":
		DirAccess.make_dir_recursive_absolute(saida)
	_rodar.call_deferred()


func _ok(nome: String, certo: bool, extra := "") -> bool:
	passos += 1
	if not certo:
		falhas += 1
	print("[TELA] %s %s %s" % ["PASS" if certo else "FAIL", nome, extra])
	return certo


func _seg(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _ate(f: Callable, s: float) -> bool:
	var fim := Time.get_ticks_msec() + int(s * 1000.0)
	while Time.get_ticks_msec() < fim:
		if f.call():
			return true
		await get_tree().process_frame
	return bool(f.call())


func _foto(nome: String, espera := 0.3) -> void:
	if saida == "" or DisplayServer.get_name() == "headless":
		return
	await _seg(espera)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [saida, nome], 0.92)


# ------------------------------------------------------------------ mouse e teclado
func _px(p: Vector2) -> Vector2:
	return get_tree().root.get_final_transform() * p


var _mao := Vector2(960, 540)
var _aperta := 0

func _move(p: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = _px(p)
	ev.global_position = ev.position
	ev.relative = _px(p) - _px(_mao)
	ev.button_mask = _aperta
	_mao = p
	Input.parse_input_event(ev)
	await get_tree().process_frame


func _botao(on: bool, b := MOUSE_BUTTON_LEFT) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = b
	ev.pressed = on
	ev.position = _px(_mao)
	ev.global_position = ev.position
	_aperta = (MOUSE_BUTTON_MASK_LEFT if b == MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT) if on else 0
	ev.button_mask = _aperta
	Input.parse_input_event(ev)
	await get_tree().process_frame


var _sem_foco := 0


## Se outra janela abre entre apertar e soltar, esta perde o foco e o clique é cancelado: só nesse caso, clica de novo.
func _clica(p: Vector2, b := MOUSE_BUTTON_LEFT) -> void:
	if not get_window().focus_exited.is_connected(_perdeu_foco):
		get_window().focus_exited.connect(_perdeu_foco)
	for tenta in 3:
		await _move(p)
		await get_tree().process_frame
		var n := _sem_foco
		await _botao(true, b)
		await _seg(0.04)
		var cancelou := _sem_foco != n
		await _botao(false, b)
		await _seg(0.06)
		if not cancelou:
			return


func _perdeu_foco() -> void:
	_sem_foco += 1


func _arrasta(de: Vector2, ate: Vector2, passos_ := 14) -> void:
	await _move(de)
	await _botao(true)
	for i in passos_:
		await _move(de.lerp(ate, float(i + 1) / passos_))
	await _seg(0.05)
	await _botao(false)
	await _seg(0.1)


func _tecla(k: Key, u := 0) -> void:
	for on: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		ev.keycode = k
		ev.unicode = u if on else 0
		ev.pressed = on
		Input.parse_input_event(ev)
		await _seg(0.03)


func _escreve(t: String) -> void:
	for ch in t:
		await _tecla(ch.to_upper().unicode_at(0) as Key, ch.unicode_at(0))


func _centro(c: Control) -> Vector2:
	return c.get_global_transform() * (c.size * 0.5)


## A tela inteira cabe na janela? Diz quais controles visíveis com texto ou imagem saem da borda.
func _cabe(raiz: Node, nome: String, folga := 6.0) -> void:
	var tela := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).grow(folga)
	var fora := []
	for n: Node in raiz.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree() or not (c is Label or c is Button or c is TextureRect):
			continue
		if c is Label and (c as Label).text.strip_edges() == "":
			continue
		var clip := false                              # dentro de rolagem ou recorte: quem corta é a caixa
		var p := c.get_parent()
		while p != null and p != raiz:
			if p is ScrollContainer or (p is Control and (p as Control).clip_contents):
				clip = true
			p = p.get_parent()
		if clip:
			continue
		var r := c.get_global_transform() * Rect2(Vector2.ZERO, c.size)      # com a rotação
		if not tela.encloses(r):
			fora.append("%s %s '%s'" % [c.get_class(), r, str(c.get("text")).left(24) if "text" in c else ""])
	_ok(nome + ": tudo dentro da tela", fora.is_empty(), " | ".join(fora.slice(0, 4)))


## Texto que não cabe na própria caixa (Label com quebra e altura fixa).
func _transborda(raiz: Node, nome: String) -> void:
	var ruim := []
	for n: Node in raiz.find_children("*", "Label", true, false):
		var l := n as Label
		if not l.is_visible_in_tree() or l.text.strip_edges() == "":
			continue
		var total := l.get_line_count()
		var cabem := l.get_visible_line_count()
		if cabem < total and l.visible_characters < 0:
			ruim.append("'%s' %d de %d linhas" % [l.text.left(30), cabem, total])
	_ok(nome + ": nenhum texto cortado", ruim.is_empty(), " | ".join(ruim.slice(0, 4)))


# ------------------------------------------------------------------ roteiro
func _rodar() -> void:
	Fita02Save.apagar()
	main.save.novo() if main.save.has_method("novo") else null
	main.save.d["aviso"] = true
	main.save.d["abertura"] = true
	main.sem_ameacas = true
	await main.trocar_andar("a", "")
	main._veu.color.a = 0.0
	await _ate(func() -> bool: return main.livre(), 20.0)
	await _seg(0.5)
	var so: Array = Array(str(args.get("so", "caderno,papeis,enigmas,carta,hud,pausa")).split(","))
	for p: String in so:
		print("[TELA] ---- " + p)
		await call("_p_" + p)
		if main.janelas.ocupada():
			_ok(p + ": deixou janela aberta", false, str(main.janelas._atual.name))
			main.janelas.fechar_tudo()
			await _seg(0.3)
	print("[TELA] FIM passos=%d falhas=%d" % [passos, falhas])
	get_tree().quit(1 if falhas > 0 else 0)


# ------------------------------------------------------------------ caderno
func _p_caderno() -> void:
	var cad: CanvasLayer = main.caderno
	for k: String in ["camera", "mochila", "comunicador"]:
		main.ganhar(k, true)
	main.marcar("camera")
	await _tecla(KEY_TAB)
	_ok("TAB abre a mochila", cad.visible and cad.aba == "mochila")
	await _foto("cad_mochila_pouco")
	_cabe(cad, "mochila")
	await _tecla(KEY_TAB)
	_ok("TAB fecha a mochila", not cad.visible)
	# todos os objetos do jogo
	var ids: Array = []
	for s: Dictionary in Fita02Dados.salas()["salas"]:
		for g: String in s["da"]:
			if not g in ids:
				ids.append(g)
	var com := []
	for k: String in ids:
		if str(Fita02Dados.item(k).get("nome", "")) != "":
			com.append(k)
			main.ganhar(k, true)
	await _tecla(KEY_TAB)
	await _foto("cad_mochila_cheia")
	_cabe(cad, "mochila cheia")
	_transborda(cad, "mochila cheia")
	DirAccess.make_dir_recursive_absolute(saida + "/itens")
	for k: String in com:
		cad.item = k
		cad.mostrar("mochila")
		await get_tree().process_frame
		await get_tree().process_frame
		var gira: Node3D = cad._gira
		var malhas := gira.find_children("*", "MeshInstance3D", true, false).size() if gira != null else 0
		if malhas == 0:
			_ok("objeto %s tem modelo na mochila" % k, false)
		for n: Node in cad._cont.get_children():
			if n is Label and (n as Label).get_visible_line_count() < (n as Label).get_line_count():
				_ok("texto do objeto %s cabe" % k, false, "%d de %d linhas" % [(n as Label).get_visible_line_count(), (n as Label).get_line_count()])
		await _foto("itens/" + k, 0.12)
	_ok("passou por todos os objetos", com.size() >= 39, "%d objetos" % com.size())
	# álbum
	await _tecla(KEY_D)
	_ok("D vai ao álbum", cad.aba == "album", cad.aba)
	await _foto("cad_album_vazio")
	await _tecla(KEY_TAB)
	var im := get_viewport().get_texture().get_image() if DisplayServer.get_name() != "headless" else Image.create(64, 48, false, Image.FORMAT_RGB8)
	im.save_jpg("user://teste_album.jpg")
	for id: String in main.FOTOS:
		main.save.d["album"][id] = "user://teste_album.jpg"
	await _tecla(KEY_TAB)
	await _tecla(KEY_D)
	await _foto("cad_album_cheio")
	_cabe(cad, "álbum")
	_transborda(cad, "álbum")
	# diário
	for p in range(501, 513):
		main.save.d["diario"].append(str(p))
	for b in "abcdefghijk":
		main.save.d["notas"].append(["t_" + b, "Uma anotação de teste do andar, com o tamanho de uma frase comum do jogo, para ver a lista.", b])
	main.objetivo("Farol: subir até a lanterna e ler o que riscaram no vidro. Depois, voltar pela porta de baixo antes de o facho passar.")
	await _tecla(KEY_J)
	_ok("J vai ao diário", cad.aba == "diario")
	await _foto("cad_diario")
	_cabe(cad, "diário")
	_transborda(cad, "diário")
	for p in range(501, 513):
		cad.pagina = "d%d" % p
		cad.mostrar("diario")
		await _foto("cad_diario_%d" % p, 0.15)
	# a lista é maior que a página: nenhuma linha cortada, e clicar embaixo não joga a rolagem para o topo
	var rol: ScrollContainer = null
	for s: Node in cad._cont.find_children("*", "ScrollContainer", true, false):
		if (s as ScrollContainer).get_child(0).get_child(0) is Button:
			rol = s
	if _ok("lista do diário achada", rol != null):
		rol.scroll_vertical = 99999
		await _seg(0.1)
		var ult: Button = rol.get_child(0).get_child(rol.get_child(0).get_child_count() - 1)
		var nome := ult.text
		await _clica(_centro(ult))
		await _seg(0.15)
		for s: Node in cad._cont.find_children("*", "ScrollContainer", true, false):
			if (s as ScrollContainer).get_child(0).get_child(0) is Button:
				rol = s
		ult = rol.get_child(0).get_child(rol.get_child(0).get_child_count() - 1)
		_ok("clicar na última página abre ela", ult.text == "★ " + nome.trim_prefix("★ "), ult.text)
		_ok("e a lista continua mostrando ela", rol.get_global_rect().grow(2.0).encloses(ult.get_global_rect()), "%s em %s" % [ult.get_global_rect(), rol.get_global_rect()])
		await _foto("cad_diario_ultima")
		rol.scroll_vertical = 0
		await _seg(0.1)
		var cort := rol.get_child(0).get_children().filter(func(b: Control) -> bool:
			var a := b.get_global_rect()
			var g := rol.get_global_rect()
			return a.position.y < g.end.y - 1.0 and a.end.y > g.end.y + 1.0)
		_ok("nenhuma linha da lista cortada ao meio", cort.is_empty(), str(cort.map(func(b: Button) -> String: return b.text)))
	# mapa
	for s: Dictionary in Fita02Dados.salas()["salas"]:
		main.save.d["salas"].append(s["id"])
	for e: Dictionary in Fita02Dados.salas()["escadas"]:
		main.save.d["escadas"].append(e["codigo"])
	await _tecla(KEY_M)
	_ok("M vai ao mapa", cad.aba == "mapa")
	for b in "abcdefghijkl":
		cad.andar_mapa = b
		cad.mostrar("mapa")
		await _foto("cad_mapa_" + b, 0.15)
	_cabe(cad, "mapa")
	await _tecla(KEY_ESCAPE)
	await _seg(0.2)
	_ok("ESC fecha o caderno e não pausa", not cad.visible and not main.pausa.visible and main.livre())


# ------------------------------------------------------------------ papéis e perguntas
func _p_papeis() -> void:
	var r := {}
	var j: CanvasLayer = main.janelas
	# só texto, curto
	_abre_papel(r, "Bilhete na geladeira", "Voltei tarde.\n\nTem comida no fogão. Não acorda a sua mãe.", [], {"papel": "papel_branco"})
	await _seg(0.4)
	await _foto("papel_texto")
	_cabe(j, "papel de texto")
	await _tecla(KEY_E)
	_ok("E guarda o papel", await _ate(func() -> bool: return r.get("leu", false), 2.0))
	# texto comprido: rola com a roda
	_abre_papel(r, "Texto comprido", "Uma linha qualquer, para encher a folha e passar do pé dela.\n\n".repeat(26), [], {})
	await _seg(0.4)
	var c: Node = j._atual
	await _foto("papel_texto_longo")
	await _move(Vector2(960, 500))
	for i in 8:
		await _botao(true, MOUSE_BUTTON_WHEEL_DOWN)
		await _botao(false, MOUSE_BUTTON_WHEEL_DOWN)
	await _seg(0.3)
	_ok("roda do mouse rola o texto", (c.get("_sc") as ScrollContainer).scroll_vertical > 80, str((c.get("_sc") as ScrollContainer).scroll_vertical))
	var onde: int = (c.get("_sc") as ScrollContainer).scroll_vertical
	await _move(Vector2(60, 300))                      # e com o ponteiro longe da folha
	for i in 3:
		await _botao(true, MOUSE_BUTTON_WHEEL_UP)
		await _botao(false, MOUSE_BUTTON_WHEEL_UP)
	await _seg(0.2)
	_ok("a roda vale fora da folha também", (c.get("_sc") as ScrollContainer).scroll_vertical < onde - 40, "%d -> %d" % [onde, (c.get("_sc") as ScrollContainer).scroll_vertical])
	await _tecla(KEY_ESCAPE)
	await _ate(func() -> bool: return r.get("leu", false), 2.0)
	_ok("ESC guarda o papel e não pausa", bool(r.get("leu", false)) and not main.pausa.visible)
	# imagem com ferramentas
	_abre_papel(r, "Placa 2 — as traduções no fundo", "Onze lousas. Parece tradução. Mas tradução de quê?", ["res://assets/fita02/setor05/504/RAM-504_placa_1.png", "res://assets/fita02/setor05/504/RAM-504_placa_2.png"], {"papel": "papel_velho", "letra": "mao"})
	await _seg(0.4)
	c = j._atual
	await _foto("papel_imagem")
	_cabe(j, "papel com imagem")
	await _move(Vector2(600, 500))
	for i in 5:
		await _botao(true, MOUSE_BUTTON_WHEEL_UP)
		await _botao(false, MOUSE_BUTTON_WHEEL_UP)
	_ok("roda aproxima", float(c.get("_zoom")) > 1.8, "%.2f" % float(c.get("_zoom")))
	var pan0: Vector2 = c.get("_pan")
	await _arrasta(Vector2(600, 500), Vector2(760, 640))
	_ok("arrastar move", ((c.get("_pan") as Vector2) - pan0).length() > 60.0, "%s" % ((c.get("_pan") as Vector2) - pan0))
	var m: ShaderMaterial = c.get("_mat")
	for n: Node in c.find_children("*", "Button", true, false):
		var b := n as Button
		await _clica(_centro(b))
		var certo := true
		match b.text:
			"girar": certo = int(c.get("_giro")) == 1
			"espelhar": certo = bool(c.get("_espelho"))
			"negativo": certo = m.get_shader_parameter("inverter") == true
			"só vermelho": certo = int(m.get_shader_parameter("canal")) == 1
			"só verde": certo = int(m.get_shader_parameter("canal")) == 2
			"só azul": certo = int(m.get_shader_parameter("canal")) == 3
			"só amarelo": certo = int(m.get_shader_parameter("canal")) == 4
			"limpar": certo = int(m.get_shader_parameter("canal")) == 0 and m.get_shader_parameter("inverter") == false and int(c.get("_giro")) == 0
		_ok("comunicador: " + b.text, certo)
		if b.text in ["negativo", "só amarelo"]:
			await _foto("papel_" + b.text.replace(" ", "_").replace("ó", "o"))
	for n: Node in c.find_children("*", "HSlider", true, false):
		var s := n as HSlider
		var v0 := s.value
		await _clica(s.global_position + s.size * Vector2(0.8, 0.5))
		_ok("comunicador: controle deslizante", absf(s.value - v0) > 0.1, "%.2f -> %.2f" % [v0, s.value])
	await _foto("papel_contraste")
	await _tecla(KEY_D)
	_ok("D troca a folha", int(c.get("_i")) == 1)
	await _foto("papel_imagem_2")
	await _tecla(KEY_E)
	await _ate(func() -> bool: return r.get("leu", false), 2.0)
	# digitar
	var dg := func() -> void: r["texto"] = await main.digitar("A lista pergunta: quem responde PRESENTE?", "Só responde quem está na sala. A foto da turma mostra quem é, e o prato servido no refeitório confirma.", {"max": 24, "exemplo": "nome"})
	dg.call()
	await _seg(0.4)
	await _foto("digitar_vazio")
	await _escreve("Fraque ")                          # F, R e Q são ações do jogo: já ficaram mudas nas janelas
	_ok("digitar: F, R e Q escrevem", str((j._atual.get("_le") as LineEdit).text) == "FRAQUE ", str((j._atual.get("_le") as LineEdit).text))
	for i in 7:
		await _tecla(KEY_BACKSPACE)
	await _escreve("Helena")
	await _foto("digitar")
	_cabe(j, "digitar")
	await _tecla(KEY_ENTER)
	await _seg(0.3)
	_ok("digitar: ENTER envia", str(r.get("texto", "")) == "HELENA", str(r.get("texto", "")))
	var dn := func() -> void: r["num"] = await main.digitar("Terminal do RH", "Senha de 4 dígitos: dia e mês do aviso de desligamento (DDMM).", {"max": 4, "numeros": true, "exemplo": "0000"})
	dn.call()
	await _seg(0.4)
	await _escreve("a1b2")
	_ok("digitar: campo de número recusa letra", str((j._atual.get("_le") as LineEdit).text) == "12", str((j._atual.get("_le") as LineEdit).text))
	await _tecla(KEY_ESCAPE)
	await _seg(0.3)
	_ok("digitar: ESC desiste", str(r.get("num", "?")) == "", str(r.get("num", "?")))
	# escolher
	var es := func() -> void: r["op"] = await main.escolher("De quem é a folha?", ["Máquina A", "Máquina B", "Máquina C, a que afunda a letra", "Máquina D", "Máquina E", "Largar"], {"texto": "Uma pergunta com texto de apoio, do tamanho que o jogo usa."})
	es.call()
	await _seg(0.4)
	await _foto("escolher")
	_cabe(j, "escolher")
	var bts: Array = j.get("_atual").find_children("*", "Button", true, false)
	await _clica(_centro(bts[2]))
	await _seg(0.3)
	_ok("escolher: clique", int(r.get("op", -9)) == 2, str(r.get("op")))
	es.call()
	await _seg(0.4)
	await _tecla(KEY_4)
	await _seg(0.3)
	_ok("escolher: tecla 4", int(r.get("op", -9)) == 3, str(r.get("op")))
	# telefone
	var lg := func() -> void:
		r["tel"] = false
		await main.ligacao([["voz", "Você não sente falta da sua mãe? Eu sei que você preferia estar com ela agora, no lugar de estar aqui, andando sozinha por um prédio que não acaba."], ["", "Peraí. Isso é gravação?"]], "voz")
		r["tel"] = true
	lg.call()
	await _seg(2.4)
	await _foto("telefone")
	_cabe(j, "telefone")
	for i in 6:
		if bool(r["tel"]):
			break
		await _tecla(KEY_E)
		await _seg(0.1)
	_ok("telefone: E avança até o fim", bool(r["tel"]))
	# aviso
	var av := func() -> void: await main.janelas.aviso()
	av.call()
	await _seg(0.5)
	await _foto("aviso")
	_cabe(j, "aviso")
	await _tecla(KEY_ENTER)
	await _seg(0.4)
	_ok("aviso: ENTER começa", not j.ocupada())


func _abre_papel(r: Dictionary, t: String, x: String, im: Array, o: Dictionary) -> void:
	r["leu"] = false
	await main.ler(t, x, im, o)
	r["leu"] = true


# ------------------------------------------------------------------ enigmas de janela
func _abre_janela(c: Control, r: Dictionary) -> void:
	r["v"] = "aberta"
	r["v"] = await main.janela(c)


func _p_enigmas() -> void:
	await _maquinas()
	await _glifos()
	await _cartoes()
	await _treino()
	await _lascas()
	await _esfrega()


func _maquinas() -> void:
	var r := {}
	var c := Fita02Maquinas.new()
	c.main = main
	_abre_janela(c, r)
	await _seg(0.5)
	await _move(_centro(c._folha) + Vector2(-120, -160))
	await _foto("eni_maquinas")
	_cabe(c, "máquinas")
	_ok("máquinas: a lupa segue o mouse", c._lupa.visible)
	# erra uma, acerta as seis: três com o mouse e três com o teclado
	await _clica(_centro(c._tiras[(int(c.FOLHAS[c._i][1]) + 1) % 6]))
	await _clica(_centro(c._bt))
	_ok("máquinas: resposta errada não marca", not main.marcado("maq_%d" % (c._i + 1)), c._msg.text)
	await _foto("eni_maquinas_erro")
	for v in 6:
		var k: int = c._i
		var alvo: int = int(c.FOLHAS[k][1])
		if v < 3:
			await _clica(_centro(c._tiras[alvo]))
			await _clica(_centro(c._bt))
		else:
			for t in 12:
				if c._sel == alvo:
					break
				await _tecla(KEY_RIGHT)
			await _tecla(KEY_ENTER)
		await _seg(0.15)
		_ok("máquinas: folha %d devolvida" % (k + 1), main.marcado("maq_%d" % (k + 1)))
	await _foto("eni_maquinas_fim")
	_ok("máquinas: fecha resolvida", await _ate(func() -> bool: return r["v"] is bool and r["v"], 5.0), str(r["v"]))


func _glifos() -> void:
	var r := {}
	var c := Fita02Glifos.new()
	c.main = main
	_abre_janela(c, r)
	await _seg(0.5)
	await _foto("eni_glifos")
	_cabe(c, "glifos")
	var onde := func(q: Vector2i) -> Vector2:
		var f: TextureRect = c._foto
		return f.get_global_transform() * ((c._origem + (Vector2(q) + Vector2(0.5, 0.5)) * c._passo) / c._tam * f.size)
	var errado := Vector2i(-1, -1)
	var certo := Vector2i(-1, -1)
	for q: Vector2i in c._casa:
		if c._casa[q] == c._certo:
			certo = q
		else:
			errado = q
	await _clica(onde.call(errado), MOUSE_BUTTON_RIGHT)
	_ok("glifos: botão direito pinta", c._cor.has(c._casa[errado]))
	await _clica(onde.call(errado))
	_ok("glifos: clique escolhe", c._escolhido == errado, "%s" % c._escolhido)
	await _foto("eni_glifos_escolhe")
	await _clica(_centro(c._bt))
	_ok("glifos: errado explica", "aparece" in c._msg.text, c._msg.text)
	await _clica(onde.call(certo))
	await _clica(_centro(c._bt))
	await _foto("eni_glifos_fim")
	_ok("glifos: certo fecha", await _ate(func() -> bool: return r["v"] is bool and r["v"], 6.0))


func _cartoes() -> void:
	var r := {}
	var c := Fita02Cartoes.new()
	c.main = main
	_abre_janela(c, r)
	await _seg(0.5)
	await _foto("eni_cartoes")
	_cabe(c, "cartões")
	for n in range(1, 18):
		var b: Button = null
		for x: Button in c._cartas:
			if int(x.get_meta("n")) == n:
				b = x
		if n == 13:                                    # o vencido primeiro: a máquina devolve
			for x: Button in c._cartas:
				if int(x.get_meta("n")) == -13:
					if x.get_meta("virado"):
						await _clica(_centro(x), MOUSE_BUTTON_RIGHT)
						await _seg(0.2)
					await _clica(_centro(x))
					_ok("cartões: o 13 vencido volta", c.lidos == 12, c._msg.text.replace("\n", " "))
					await _foto("eni_cartoes_13")
					await _seg(0.3)
		if b.get_meta("virado"):
			if n % 2 == 0:
				await _clica(_centro(b), MOUSE_BUTTON_RIGHT)
			else:
				b.grab_focus()
				await _tecla(KEY_R)
			await _seg(0.2)
		if n % 3 == 0:
			b.grab_focus()
			await _tecla(KEY_ENTER)
		else:
			await _clica(_centro(b))
		await _seg(0.45)
		if c.lidos != n:
			_ok("cartões: leu o %d" % n, false, "lidos %d  %s" % [c.lidos, c._msg.text.replace("\n", " ")])
			break
	await _foto("eni_cartoes_fim")
	_ok("cartões: os 17 abrem a rota", await _ate(func() -> bool: return r["v"] is bool and r["v"], 5.0))


func _treino() -> void:
	var r := {}
	var c := Fita02Leitura.new()
	c.main = main
	_abre_janela(c, r)
	await _seg(0.8)
	await _foto("eni_treino")
	_cabe(c, "treino")
	for v in 6:
		await _ate(func() -> bool: return c._pode, 12.0)
		if v == 0:
			await _clica(_centro(c._pal[0]))                 # erra a primeira
			_ok("treino: errar avisa e tenta de novo", c.rodada == 0 and "Não" in c._msg.text, c._msg.text)
			await _seg(0.3)
			await _ate(func() -> bool: return c._pode, 12.0)
		if v % 2 == 0:
			await _clica(_centro(c._alvo))
		else:
			c._alvo.grab_focus()
			await _tecla(KEY_ENTER)
		await _seg(0.2)
		if not _ok("treino: palavra %d" % (v + 1), c.rodada == v + 1, c._msg.text):
			break
	await _seg(2.8)
	await _foto("eni_treino_fim")
	_ok("treino: fecha sem erro", await _ate(func() -> bool: return r["v"] is bool and r["v"], 8.0))


func _lascas() -> void:
	var r := {}
	var c := Fita02Lascas.new()
	c.main = main
	c.tem = [1, 2, 3, 4, 5, 6, 7, 8]
	_abre_janela(c, r)
	await _seg(0.6)
	await _foto("eni_lascas")
	_cabe(c, "lascas")
	var certo: Array = c._lugar.keys()
	certo.sort_custom(func(a: int, b: int) -> bool: return c._lugar[a] < c._lugar[b])
	for i: int in certo:                               # vira com o clique
		if c.vira[i] != c._certa[i]:
			var antes: bool = c.vira[i]
			await _clica(_centro(c._no[i]))
			if c.vira[i] == antes:
				_ok("lascas: clique vira a %d" % i, false)
			await _seg(0.25)
	for k in 7:                                          # encosta cada uma na anterior, arrastando
		for t in 6:
			var g: Array = c._grupo_de(certo[k])
			if certo[k + 1] in g:
				break
			var a: Vector2 = _centro(c._no[certo[k + 1]])
			var b: Vector2 = _centro(c._no[g[-1]])
			await _arrasta(a, Vector2(b.x + 30.0, a.y))
			await _seg(0.35)
		if k == 3:
			await _foto("eni_lascas_meio")
	await _foto("eni_lascas_fim")
	_ok("lascas: arrastar monta a pedra", await _ate(func() -> bool: return r["v"] is bool and r["v"], 5.0), "%d grupos" % (c.grupos().size() if is_instance_valid(c) else 0))


func _esfrega() -> void:
	var r := {}
	var c := Fita02Esfrega.new()
	c.main = main
	_abre_janela(c, r)
	await _seg(0.5)
	await _foto("eni_esfrega")
	_cabe(c, "carbono")
	_ok("carbono: a dica aparece", get_viewport().get_visible_rect().encloses(c._dica.get_global_rect()), str(c._dica.get_global_rect()))
	var p: TextureRect = c._pag
	var linhas := 13
	for l in linhas:
		var y := p.size.y * (l + 0.5) / linhas
		await _move(p.get_global_transform() * Vector2(4.0, y))
		await _botao(true)
		for x in 26:
			await _move(p.get_global_transform() * Vector2(p.size.x * (x + 1) / 26.0 - 4.0, y))
		await _botao(false)
		if l == 5:
			await _foto("eni_esfrega_meio", 0.1)
		if c._fim:
			break
	await _foto("eni_esfrega_fim", 0.2)
	_ok("carbono: esfregar revela e fecha", await _ate(func() -> bool: return r["v"] is bool and r["v"], 5.0), "%.2f" % (c._completo() if is_instance_valid(c) else 1.0))


# ------------------------------------------------------------------ carta
func _p_carta() -> void:
	var r := {}
	var c := Fita02Carta.new()
	c.main = main
	_abre_janela(c, r)
	await _seg(0.7)
	_ok("carta: a dica aparece", get_viewport().get_visible_rect().encloses(c._dica.get_global_rect()), str(c._dica.get_global_rect()))
	await _foto("carta_vazia")
	for par in 3:
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_K
		ev.keycode = KEY_K
		ev.pressed = true
		Input.parse_input_event(ev)
		await _ate(func() -> bool: return c._pos >= c._total(), 40.0)
		ev = ev.duplicate()
		ev.pressed = false
		Input.parse_input_event(ev)
		await _seg(0.5)
		_ok("carta: par %d escrito" % (par + 1), c._pos >= c._total(), c._dica.text)
		await _foto("carta_%d" % (par + 1))
		_transborda(c, "carta %d" % (par + 1))
		await _ate(func() -> bool: return c._dica.text != "", 4.0)
		await _tecla(KEY_K)
		await _seg(0.3)
	_ok("carta: fecha o livro", await _ate(func() -> bool: return r["v"] is bool and r["v"], 3.0))


# ------------------------------------------------------------------ visor da câmera
func _p_hud() -> void:
	main.objetivo("Farol: subir até a lanterna e ler o que riscaram no vidro. Depois, voltar pela porta de baixo antes de o facho passar.")
	await _seg(0.4)
	main.legenda("Uma legenda comprida, do tamanho das maiores do jogo, para ver se cabe em duas linhas sem encostar na dica nem na bateria da câmera.", 6.0)
	main.dica([Game.key_label("foto", "Clique"), "foto com flash", "RODINHA", "zoom", Game.key_label("inventory", "TAB"), "mochila / álbum", Game.key_label("sprint", "Shift"), "correr"], 8.0)
	await _seg(0.6)
	await _foto("hud_cheio")
	_cabe(main.hud, "visor")
	await _seg(1.0)
	main.hud.toast("+ Chave da sala de projeção   ·   TAB")
	await _foto("hud_toast")
	await main.foto.tirar()
	await _foto("hud_foto", 0.6)
	await _seg(2.0)


# ------------------------------------------------------------------ pausa e opções
func _p_pausa() -> void:
	await _tecla(KEY_ESCAPE)
	_ok("ESC pausa", main.pausa.visible and get_tree().paused)
	await _foto("pausa")
	_cabe(main.pausa, "pausa")
	await _tecla(KEY_DOWN)
	await _tecla(KEY_ENTER)
	_ok("pausa: abre as opções", await _ate(func() -> bool: return main.pausa.options_open(), 2.0))
	await _foto("pausa_opcoes")
	await _tecla(KEY_ESCAPE)
	await _seg(0.3)
	_ok("opções: ESC volta para a pausa", main.pausa.visible and not main.pausa.options_open())
	await _tecla(KEY_ESCAPE)
	await _seg(0.3)
	_ok("pausa: ESC retoma", not main.pausa.visible and not get_tree().paused and main.livre())
