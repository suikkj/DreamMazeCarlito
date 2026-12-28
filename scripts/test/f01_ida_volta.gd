extends Node
## O caminho do jogador, com troca de cena de verdade: área de trabalho -> TOMADA_40 -> abertura -> sair -> continuar.
##   bash C:/dm-work/f02/g.sh 200 --headless scenes/test/f01_ida_volta.tscn

var falhas := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()


func _ok(nome: String, certo: bool, extra := "") -> void:
	if not certo:
		falhas += 1
	print("[IDA] %s %s %s" % ["PASS" if certo else "FAIL", nome, extra])


func _ate(cond: Callable, seg: float) -> bool:
	var fim := Time.get_ticks_msec() + int(seg * 1000.0)
	while Time.get_ticks_msec() < fim:
		if cond.call():
			return true
		await get_tree().process_frame
	return cond.call()


func _cena() -> Node:
	return get_tree().current_scene


func _na_fita() -> bool:
	return _cena() != null and _cena().scene_file_path.ends_with("fita01.tscn") and _cena().get("andar") != null and not _cena().get("trocando")


func _na_mesa() -> bool:
	return _cena() != null and _cena().scene_file_path.ends_with("asfitas.tscn") and _cena().get("desktop") != null


func _rodar() -> void:
	Game.qa_no_capture = true
	Fita01Save.limpar()
	var raiz := get_tree().root                              # sobrevive às trocas de cena
	get_parent().remove_child(self)
	raiz.add_child(self)
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/asfitas.tscn")
	await _ate(_na_mesa, 30.0)
	await get_tree().create_timer(1.0).timeout
	_cena()._show_desktop()
	await get_tree().create_timer(1.0).timeout
	var dk: AsFitasDesktop = _cena().desktop
	dk.open_app("files")
	dk.app_node("files").call("_go", "fitas")
	dk.app_node("files").call("activate", "tomada40")
	_ok("a TOMADA_40 abre pela pasta Fitas", await _ate(_na_fita, 40.0))
	var m := _cena()
	_ok("começa pela abertura, sentado na van", await _ate(func() -> bool: return m.andar.sentado and m.andar.dirigindo, 8.0))
	_ok("a abertura espera ele pegar a câmera", await _ate(func() -> bool: return m.andar.prompt_cena != "", 30.0), str(m.andar.prompt_cena))
	await get_tree().create_timer(0.4).timeout
	m.andar.apertou.emit()
	_ok("pegou a câmera e a cena devolve o olhar", await _ate(func() -> bool: return m.feito("camera") and not m.andar.dirigindo, 40.0))
	_ok("a câmera é a do jogador", m.get_viewport().get_camera_3d() == m.player.camera)
	m.marcar("fora_da_van")
	m.save.d["ponto"] = "nicho"
	m.sair()
	_ok("sair volta para a área de trabalho", await _ate(_na_mesa, 40.0))
	await get_tree().create_timer(1.6).timeout
	dk = _cena().desktop
	_ok("a mesa mostra a fita em curso", dk.visible and str(dk.app_node("files").call("tile_sub", "tomada40")).contains("em curso"), dk.toast_text())
	dk.app_node("files").call("activate", "tomada40")
	await get_tree().create_timer(0.4).timeout
	_ok("abrir de novo pergunta: continuar ou rebobinar", dk.tape2_dialog_open())
	(dk.get("_t2_dialog").find_child("Continuar", true, false) as Button).pressed.emit()
	_ok("CONTINUAR abre a fita outra vez", await _ate(_na_fita, 40.0))
	m = _cena()
	await get_tree().create_timer(2.0).timeout
	_ok("volta ao nicho, com a câmera e sem repetir a abertura", m.feito("camera") and not m.andar.sentado and m.player.global_position.distance_to(Vector3(8.2, 0.16, -60.0)) < 1.5, str(m.player.global_position))
	Fita01Save.limpar()
	print("[IDA] FIM falhas=%d" % falhas)
	get_tree().quit(1 if falhas > 0 else 0)
