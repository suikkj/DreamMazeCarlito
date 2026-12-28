extends Node
## A trilha entra e sai na hora certa? Abertura, passeio, medo, perseguição, captura, lugar que já canta e os dois finais.
##   bash g.sh 400 --resolution 640x360 scenes/fita02.tscn -- --trilha [--so=finais]
## Para medir o volume da mistura: --write-movie C:/pasta/t.avi --fixed-fps 30 (o AVI traz o som; as linhas [T] dizem os segundos).

var main: Node
var args: Dictionary
var _ok_n := 0
var _falhas := 0
var _t := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()


func _process(delta: float) -> void:
	_t += delta


func _ok(nome: String, passou: bool, extra := "") -> void:
	if passou:
		_ok_n += 1
	else:
		_falhas += 1
	print("[TRILHA] %s %s %s" % ["PASS" if passou else "FAIL", nome, extra])


func _marca(nome: String) -> void:
	print("[T] %.2f %s" % [Engine.get_process_frames() / 30.0, nome])      # segundo do filme, com --fixed-fps 30


## Segundos de jogo, somados quadro a quadro. O cronômetro do motor desconta de uma vez o engasgo da montagem do andar: com a
## máquina cheia, 1 s durava 0,02 e 16 s duravam 14,8, e a abertura era reprovada a 0,07 s de acabar.
func _seg(s: float) -> void:
	var fim := _t + s
	while _t < fim:
		await get_tree().process_frame


## Chama f a cada quadro durante s segundos (é assim que as criaturas avisam).
func _segura(s: float, f: Callable) -> void:
	var fim := _t + s
	while _t < fim:
		f.call()
		await get_tree().process_frame


func _db(nome: String) -> float:
	var tr: Fita02Trilha = main.trilha
	for i in 2:
		if tr._faixa[i] == nome and tr._vozes[i].playing:
			return tr._vozes[i].volume_db
	return -80.0


func _limpo() -> void:
	Fita02Save.apagar()
	main.save.d = Fita02Save.novo()
	main.save.d["aviso"] = true


func _rodar() -> void:
	main.pressa = false
	main.sem_ameacas = false
	var tr: Fita02Trilha = main.trilha
	for p: String in str(args.get("so", "abertura,estados,criaturas,finais")).split(","):
		_limpo()
		await call("_p_" + p, tr)
	_ok("nenhum som pedido faltou no disco", Fita02Som.faltando.is_empty(), str(Fita02Som.faltando.keys()))
	print("[TRILHA] FIM passos=%d falhas=%d" % [_ok_n + _falhas, _falhas])
	get_tree().quit(1 if _falhas > 0 else 0)


func _p_abertura(tr: Fita02Trilha) -> void:
	main._veu.color.a = 1.0
	await main.trocar_andar("a", "")
	_marca("abertura")
	main.andar.abertura()
	await _seg(1.0)
	_ok("a abertura toca no preto", tr.tocando == "mus_abertura" and _db("mus_abertura") > -3.0, "%s %.1f dB" % [tr.tocando, _db("mus_abertura")])
	await _seg(16.0)
	_ok("a abertura acaba sozinha", tr.tocando == "" and not tr.em_cena(), tr.tocando)
	await _seg(5.0)
	_ok("depois dela fica o silêncio do lugar", tr.tocando == "" and tr._espera > 100.0, "%s, próxima em %.0f s" % [tr.tocando, tr._espera])


func _p_estados(tr: Fita02Trilha) -> void:
	main._veu.color.a = 0.0
	main.sem_ameacas = true                          # aqui só a trilha: as criaturas ficam quietas
	await main.trocar_andar("b", "")
	_marca("chegada")
	await _seg(6.5)
	_ok("primeira vez no andar: passada do piano", tr.tocando == "mus_andar" and _db("mus_andar") > 1.0, "%s %.1f dB" % [tr.tocando, _db("mus_andar")])
	get_tree().paused = true
	main.pausa.open()
	await _seg(0.8)
	_ok("na pausa ela abaixa e não para", tr.tocando == "mus_andar" and _db("mus_andar") < -4.0, "%.1f dB" % _db("mus_andar"))
	main.pausa.resume()
	await _seg(0.8)
	_ok("volta com o jogo", _db("mus_andar") > 1.0, "%.1f dB" % _db("mus_andar"))
	await _seg(8.0)
	_marca("perto")
	await _segura(4.5, func() -> void: main.ameaca(0.7))
	_ok("alguma coisa perto: tensão", tr.tocando == "mus_tensao" and _db("mus_tensao") > -7.0, "%s %.1f dB" % [tr.tocando, _db("mus_tensao")])
	_ok("e o coração bate", tr._coracao.playing and tr._coracao.volume_db > -18.0 and tr._coracao.pitch_scale > 1.1, "%.1f dB, tom %.2f" % [tr._coracao.volume_db, tr._coracao.pitch_scale])
	await _seg(8.0)
	_marca("caca")
	await _segura(5.0, main.caca)
	_ok("perseguição", tr.tocando == "mus_perseguicao" and _db("mus_perseguicao") > -13.0, "%s %.1f dB" % [tr.tocando, _db("mus_perseguicao")])
	_ok("o coração solto cala: ele já está na música", not tr._coracao.playing or tr._coracao.volume_db < -22.0)
	_marca("escapou")
	await _seg(2.0)
	_ok("dois segundos sem aviso: ainda não acabou", tr.tocando == "mus_perseguicao", tr.tocando)
	await _seg(11.0)
	_ok("escapou: silêncio, sem piano logo em seguida", tr.tocando == "" and _db("mus_andar") < -70.0, tr.tocando)
	# captura
	main.sem_ameacas = false
	await _segura(2.0, main.caca)
	main.capturar("teste")
	_ok("captura: a música para no mesmo instante", tr.tocando == "" and not tr._vozes[0].playing and not tr._vozes[1].playing and not tr._coracao.playing)
	await _seg(6.0)
	_ok("de volta à barraca, silêncio", tr.tocando == "", tr.tocando)
	# voltar a um andar já visitado
	main.sem_ameacas = true
	await main.trocar_andar("b", "")
	await _seg(7.0)
	_ok("andar já visto não repete a chegada", tr.tocando == "" and tr._espera > 100.0, "%s, próxima em %.0f s" % [tr.tocando, tr._espera])
	tr._calma = tr._espera - 0.5
	await _seg(3.0)
	_ok("depois do sossego o piano volta", tr.tocando == "mus_andar", tr.tocando)
	for b: String in "acefghjdikl":
		main.save.d["salas"] = []
		await main.trocar_andar(b, "")
		var lim := _t + 14.0
		while _t < lim and tr.tocando == "":
			await get_tree().process_frame
		var canta: bool = tr._lugar_canta() or main.andar.musica == ""
		_ok("andar %s: %s" % [b, "só o lugar" if canta else main.andar.musica], tr.tocando == ("" if canta else main.andar.musica), "%s | sossego %.1f de %.1f, ameaça %.2f, perto %.1f, sala %s, ambiência %s" % [tr.tocando, tr._calma, tr._espera, main._ameaca, tr._t_perto, main.sala, main.ambiencia_de_agora()])
	# o piano do Hotel e a trilha não tocam juntos
	main.save.d["salas"] = []
	await main.trocar_andar("h", "")
	tr._calma = 0.0
	tr._espera = 0.5
	await _seg(3.0)
	var toca := tr.tocando
	main.player.teleport(main.andar._piano_som.global_position + Vector3(0, -0.9, 3.0), 0.0)
	await _seg(1.0)
	_ok("perto do piano do Hotel a trilha se cala", tr._lugar_canta() and tr.tocando == "", "antes: %s, agora: %s" % [toca, tr.tocando])


## As criaturas de verdade acendem a perseguição?
func _p_criaturas(tr: Fita02Trilha) -> void:
	main._veu.color.a = 0.0
	main.sem_ameacas = false
	main.dar_tudo_antes_de("f")
	await main.trocar_andar("f", "")
	await _seg(1.0)
	var ra: Fita02Ameaca = main.andar._ras if "_ras" in main.andar else null
	for n: Node in get_tree().get_nodes_in_group("fita02_ameaca"):
		if n.has_method("comecar") and n.has_method("parar_de_vez"):
			ra = n
	_ok("achei o Rasurado", ra != null)
	if ra != null:
		ra.casa = main.player.global_position + Vector3(0, 0, -9.0)
		ra.call("comecar", 0.0)
		await _seg(1.5)
		_ok("Rasurado vindo: perseguição", tr.tocando == "mus_perseguicao", tr.tocando)
		ra.call("parar_de_vez")
		ra.visible = false
	_limpo()
	main.dar_tudo_antes_de("k")
	await main.trocar_andar("k", "")
	await _seg(1.0)
	for n: Node in get_tree().get_nodes_in_group("fita02_ameaca"):
		if n.has_method("chamar_palco"):
			n.set("visto", main.player.global_position)
			n.call("mudar", "persegue", 4.0)
			n.visible = true
			await _seg(0.6)
			_ok("Bailarina vindo: perseguição", tr.tocando == "mus_perseguicao" or str(n.get("estado")) != "persegue", "%s, estado %s" % [tr.tocando, n.get("estado")])
	_limpo()
	main.dar_tudo_antes_de("h")
	await main.trocar_andar("h", "")
	await _seg(1.0)
	for n: Node in get_tree().get_nodes_in_group("fita02_ameaca"):
		if n.has_method("ir_atender"):
			n.visible = true
			n.global_position = main.player.global_position + Vector3(0, 0, 7.0)
			n.set("fase", "segue")
			n.set("t", 3.0)
			await _seg(0.6)
			_ok("Atendente vindo: perseguição", tr.tocando == "mus_perseguicao" or str(n.get("fase")) != "segue", "%s, fase %s" % [tr.tocando, n.get("fase")])


func _p_finais(tr: Fita02Trilha) -> void:
	main._veu.color.a = 0.0
	main.sem_ameacas = true
	main.dar_tudo_antes_de("l")
	await main.trocar_andar("l", "")
	await _seg(2.0)
	_ok("no Campo só a caixinha", tr.tocando == "", tr.tocando)
	_marca("maculada")
	main.andar.call("_maculada")
	await _seg(3.0)
	_ok("Maculada: a canção começa", tr.tocando == "mus_campo" and _db("mus_campo") > -1.0, "%.1f dB" % _db("mus_campo"))
	_ok("e a caixinha da Crisálida se cala", main.andar._caixinha.volume_db < -50.0)
	var t0 := _t
	var ate := 0.0
	while not main.andar._acabou and _t - t0 < 130.0:
		if tr.em_cena():
			ate = _t - t0
		await get_tree().process_frame
	_marca("fim de maculada")
	_ok("Maculada: a canção chega ao fim, em cima do cartão", ate > 80.0 and _t - t0 > ate - 0.1, "tocou até %.0f s; o final durou %.0f s" % [ate + 3.0, _t - t0 + 3.0])
	main.andar.call("_reabrir")
	await main.escurecer(0.0, 0.1)
	await main.trocar_andar("l", "")
	await _seg(1.0)
	_marca("sozinha")
	main.andar.call("_sozinha")
	t0 = _t
	ate = 0.0
	while not main.andar._acabou and _t - t0 < 130.0:
		if tr.tocando == "mus_campo":
			ate = _t - t0
		await get_tree().process_frame
	_marca("fim de sozinha")
	_ok("Sozinha: a fita acaba no meio da canção", ate > 20.0 and ate < _t - t0 - 15.0, "tocou até %.0f s; o final durou %.0f s" % [ate, _t - t0])
